import { AppError, now } from './core';
import { generate } from './gemini';
import { publish, recoverPublishing } from './linkedin';
import { claim, enqueue, notice, sql } from './store';
import { handleUpdate, sendDraft, sendText } from './telegram';
import type { Env, Update } from './types';
export async function tick(env: Env) {
  await recoverPublishing(env);
  const due = await sql(env,`SELECT s.post_id,s.version FROM scheduled_posts s JOIN posts p ON p.id=s.post_id WHERE s.due_at<=? AND p.status='scheduled' AND p.version=s.version LIMIT 10`,now()).all<{post_id:string;version:number}>();
  for (const row of due.results) await enqueue(env,`publish:${row.post_id}:${row.version}`,'publish',{id:row.post_id,version:row.version});
  // Recover a process loss between approving and queueing, without replaying a send.
  await sql(env,`INSERT OR IGNORE INTO jobs(id,kind,payload,available_at,created_at)
    SELECT 'publish:'||id||':'||version,'publish',json_object('id',id,'version',version),?,? FROM posts WHERE status='approved' AND publishing_lock IS NULL`,now(),now()).run();
  const day = now().slice(0,10);
  const maintenance = await sql(env,`INSERT INTO application_settings(key,value,updated_at) VALUES('maintenance',?,?) ON CONFLICT(key) DO UPDATE SET value=excluded.value,updated_at=excluded.updated_at WHERE application_settings.value<>excluded.value RETURNING key`,day,now()).first();
  if (maintenance) {
    const expiry = Date.parse(env.LINKEDIN_TOKEN_EXPIRES_AT);
    if (Number.isFinite(expiry) && expiry-Date.now() <= 7*86400000) await notice(env,`expiry:${day}`,`LinkedIn access token ${expiry <= Date.now() ? 'has expired' : `expires on ${new Date(expiry).toISOString()}`}. Run the OAuth setup script to reauthorize before publishing.`);
    const cutoff = new Date(Date.now()-30*86400000).toISOString();
    await env.DB.batch([
      sql(env,"DELETE FROM reply_sessions WHERE expires_at<?",now()),
      sql(env,"DELETE FROM rate_limits WHERE key NOT LIKE ? AND key NOT LIKE ?",`%${day}%`,`%${now().slice(0,13)}%`),
      sql(env,"DELETE FROM jobs WHERE state='done' AND created_at<?",cutoff)
      // Keep telegram update IDs for replay protection. Do not purge approval history.
    ]);
  }
  for (let i=0;i<3;i++) {
    const job = await claim(env);
    if (!job) break;
    try {
      const p = JSON.parse(job.payload);
      switch (job.kind) {
        case 'generate': await generate(env,p.id,p.version,p.actor,p.event); break;
        case 'draft': await sendDraft(env,p.id,p.version); break;
        case 'notify': await sendText(env,p.text); break;
        case 'publish': await publish(env,p.id,p.version); break;
        case 'update': await handleUpdate(env,p as Update); break;
        default: throw new AppError('unknown_job_type');
      }
      await sql(env,"UPDATE jobs SET state='done',lease_until=NULL WHERE id=? AND lease_token=?",job.id,job.lease_token).run();
    } catch (error) {
      // No provider response bodies, tokens, URL paths containing bot tokens, or
      // arbitrary exception messages enter logs or user-facing errors.
      const safe = error instanceof AppError ? error.code : 'internal_error';
      const retry = (error instanceof AppError ? error.retryable : true) && job.attempts < 4;
      await sql(env,'UPDATE jobs SET state=?,available_at=?,last_error=?,lease_until=NULL WHERE id=? AND lease_token=?',retry ? 'ready' : 'dead',new Date(Date.now()+Math.min(3600,60*2**job.attempts)*1000).toISOString(),safe,job.id,job.lease_token).run();
      if (!retry && job.kind !== 'notify') await notice(env,`dead:${job.id}`,`Action did not complete (${safe}). Job ${job.id}. Use /latest for the current version; operator details are in D1 jobs.`);
    }
  }
  // Crashes on the final attempt must not leave a permanent running job.
  await sql(env,"UPDATE jobs SET state='dead',last_error='lease_expired_after_final_attempt' WHERE state='running' AND attempts>=4 AND lease_until<?",now()).run();
}
