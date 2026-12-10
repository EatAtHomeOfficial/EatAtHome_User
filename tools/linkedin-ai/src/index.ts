import { AppError, indianDay, now, secureEqual } from './core';
import { tick } from './jobs';
import { reconcile } from './linkedin';
import { daily, jobStatement, rateLimit, sql } from './store';
import { authorized, telegram } from './telegram';
import type { Env, Update } from './types';
const json = (value: unknown, status = 200) => Response.json(value,{status,headers:{'Cache-Control':'no-store','X-Content-Type-Options':'nosniff'}});
async function body(request: Request) {
  if (!request.body) throw new AppError('missing_body');
  const reader = request.body.getReader();
  const chunks: Uint8Array[] = []; let size=0;
  while (true) {
    const chunk = await reader.read(); if(chunk.done) break;
    size+=chunk.value.byteLength;
    if(size>16384) { await reader.cancel(); throw new AppError('body_too_large'); }
    chunks.push(chunk.value);
  }
  const bytes = new Uint8Array(size); let offset=0;
  for (const chunk of chunks) { bytes.set(chunk,offset); offset+=chunk.length; }
  try { return JSON.parse(new TextDecoder().decode(bytes)); } catch { throw new AppError('invalid_json'); }
}
export default {
  async fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    try {
      const path = new URL(request.url).pathname;
      if (path === '/health' && request.method === 'GET') return json({ok:true,service:'linkedin-ai-approval'});
      if (path === '/oauth/callback' && request.method === 'GET') return new Response('Copy the full URL from your address bar into the local OAuth setup script. Do not share this URL. You may close this window after the script completes.',{headers:{'Content-Type':'text/plain','Cache-Control':'no-store','Referrer-Policy':'no-referrer','Content-Security-Policy':"default-src 'none'"}});
      if (path === '/telegram/webhook' && request.method === 'POST') {
        if (!await secureEqual(request.headers.get('X-Telegram-Bot-Api-Secret-Token'),env.TELEGRAM_WEBHOOK_SECRET)) return json({error:'unauthorized'},401);
        const update = await body(request) as Update;
        if (!Number.isSafeInteger(update?.update_id) || update.update_id<0) return json({error:'invalid_update'},400);
        if (!authorized(env,update)) return json({ok:true});
        if (await sql(env,'SELECT 1 FROM telegram_updates WHERE id=?',update.update_id).first()) return json({ok:true});
        const actor = update.callback_query?.from.id ?? update.message?.from?.id;
        if (!await rateLimit(env,`telegram:${actor}:${now().slice(0,16)}`,20)) return json({error:'rate_limited'},429);
        await env.DB.batch([
          sql(env,'INSERT OR IGNORE INTO telegram_updates VALUES(?,?)',update.update_id,now()),
          jobStatement(env,`update:${update.update_id}`,'update',update as unknown as Record<string,unknown>)
        ]);
        if (update.callback_query) ctx.waitUntil(telegram(env,'answerCallbackQuery',{callback_query_id:update.callback_query.id,text:'Received. Processing shortly.'}).catch(()=>undefined));
        return json({ok:true});
      }
      if (path.startsWith('/admin/')) {
        if (!await secureEqual(request.headers.get('Authorization'),`Bearer ${env.ADMIN_SECRET || ''}`) || !env.ADMIN_SECRET || env.ADMIN_SECRET.length < 32) return json({error:'unauthorized'},401);
        if (!await rateLimit(env,`admin:${now().slice(0,16)}`,20)) return json({error:'rate_limited'},429);
        if (path === '/admin/daily' && request.method === 'POST') return json(await daily(env,indianDay()),202);
        if (path === '/admin/reconcile' && request.method === 'POST') {
          const data = await body(request);
          if (typeof data.id!=='string' || typeof data.attempt!=='string' || typeof data.outcome!=='string' || data.confirmed !== true) return json({error:'explicit_confirmation_required'},400);
          await reconcile(env,data.id,data.attempt,data.outcome,data.urn);
          return json({ok:true});
        }
        if (path === '/admin/retry-job' && request.method === 'POST') {
          const data = await body(request);
          if (typeof data.jobId !== 'string') return json({error:'job_id_required'},400);
          const retried = await sql(env, `UPDATE jobs SET state='ready',attempts=0,available_at=?,lease_until=NULL,last_error=NULL WHERE id=? AND state='dead' AND kind IN ('generate','draft','notify') RETURNING id`,now(),data.jobId).first();
          return retried ? json({ok:true}) : json({error:'job_not_safely_retryable'},409);
        }
        if (path === '/admin/status' && request.method === 'GET') {
          const jobs = await sql(env,'SELECT state,COUNT(*) AS count FROM jobs GROUP BY state').all();
          const posts = await sql(env,'SELECT id,day,status,version FROM posts ORDER BY created_at DESC LIMIT 10').all();
          return json({jobs:jobs.results,posts:posts.results});
        }
      }
      return json({error:'not_found'},404);
    } catch(error) { return json({error:error instanceof AppError ? error.code : 'internal_error'},error instanceof AppError ? 400 : 500); }
  },
  async scheduled(_event: ScheduledController, env: Env, _ctx: ExecutionContext) { await tick(env); }
} satisfies ExportedHandler<Env>;
