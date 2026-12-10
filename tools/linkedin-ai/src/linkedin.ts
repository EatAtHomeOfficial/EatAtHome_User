import { AppError, fetchTimed, mode, now, uuid, validateContent } from './core';
import { getPost, notice, noticeStatement, sql } from './store';
import type { Env } from './types';
export function postUrl(urn: string) { return `https://www.linkedin.com/feed/update/${encodeURIComponent(urn)}/`; }
export async function publish(env: Env, id: string, version: number) {
  const post = await getPost(env,id);
  if (!post || post.version !== version || post.approved_version !== version || !['approved','scheduled'].includes(post.status)) return;
  if (post.publishing_lock || (post.scheduled_at && post.scheduled_at > now())) return;
  if (post.approved_mode !== mode(env)) {
    await notice(env,`mode:${id}:${version}`,'Publishing mode changed since approval. Edit or reschedule this post to create a new version, then approve again.'); return;
  }
  validateContent(post.content);
  if (mode(env) === 'live' && (!env.LINKEDIN_ACCESS_TOKEN || !/^urn:li:person:[\w-]+$/.test(env.LINKEDIN_PERSON_URN) || !/^\d{6}$/.test(env.LINKEDIN_API_VERSION) || !(Date.parse(env.LINKEDIN_TOKEN_EXPIRES_AT) > Date.now()+60000))) {
    await notice(env,`credentials:${id}:${version}`,'LinkedIn credentials are missing, invalid or expired. Renew OAuth credentials. Approved content will remain queued.');
    throw new AppError('linkedin_credentials_not_ready',true);
  }
  const attempt = uuid(), stamp = now();
  // The lock and unique attempt are committed before any network call. A crashed
  // attempt is NEVER reclaimed for another send: recovery marks it unknown.
  const result = await env.DB.batch([
    sql(env,`UPDATE posts SET publishing_lock=?,updated_at=? WHERE id=? AND version=? AND approved_version=version AND approved_mode=? AND status IN ('approved','scheduled') AND publishing_lock IS NULL AND (scheduled_at IS NULL OR scheduled_at<=?) AND EXISTS(SELECT 1 FROM approval_history a WHERE a.post_id=posts.id AND a.version=posts.version AND a.action='approved') AND NOT EXISTS(SELECT 1 FROM publishing_logs l WHERE l.post_id=posts.id AND l.version=posts.version)`,attempt,stamp,id,version,mode(env),stamp),
    sql(env,`INSERT INTO publishing_logs(id,post_id,version,mode,outcome,created_at,updated_at) SELECT ?,id,version,?,'in_flight',?,? FROM posts WHERE id=? AND publishing_lock=?`,attempt,mode(env),stamp,stamp,id,attempt)
  ]);
  if (!result[0].meta.changes) return;
  if (mode(env) === 'dry_run') {
    await env.DB.batch([
      sql(env,`UPDATE publishing_logs SET outcome='dry_run',updated_at=? WHERE id=?`,now(),attempt),
      sql(env,`UPDATE posts SET status='pending_approval',version=version+1,approved_version=NULL,approved_mode=NULL,publishing_lock=NULL,scheduled_at=NULL,updated_at=?,last_action=?,actor='system',reason='dry_run_completed' WHERE id=? AND publishing_lock=?`,now(),`dry:${attempt}`,id,attempt),
      sql(env,'DELETE FROM scheduled_posts WHERE post_id=?',id),
      noticeStatement(env,attempt,`DRY RUN: validated post ${id} v${version}. No LinkedIn request was made. Returned to pending approval as v${version+1}; use /latest to review it. Switching to live mode requires new approval.`)
    ]);
    return;
  }
  let response: Response;
  try {
    response = await fetchTimed('https://api.linkedin.com/rest/posts',{
      method:'POST',headers:{Authorization:`Bearer ${env.LINKEDIN_ACCESS_TOKEN}`,'Content-Type':'application/json','LinkedIn-Version':env.LINKEDIN_API_VERSION,'X-Restli-Protocol-Version':'2.0.0'},
      body:JSON.stringify({author:env.LINKEDIN_PERSON_URN,commentary:post.content,visibility:'PUBLIC',distribution:{feedDistribution:'MAIN_FEED',targetEntities:[],thirdPartyDistributionChannels:[]},lifecycleState:'PUBLISHED',isReshareDisabledByAuthor:false})
    });
  } catch { await settleFailure(env,id,attempt,'unknown',null); return; }
  const urn = response.headers.get('x-restli-id');
  if (response.status === 201 && urn && /^urn:li:(share|ugcPost):\d+$/.test(urn)) {
    await env.DB.batch([
      sql(env,`UPDATE publishing_logs SET outcome='published',http_status=201,linkedin_urn=?,updated_at=? WHERE id=?`,urn,now(),attempt),
      sql(env,`UPDATE posts SET status='published',linkedin_urn=?,published_url=?,updated_at=?,last_action=?,actor='system',reason='published' WHERE id=? AND publishing_lock=?`,urn,postUrl(urn),now(),`published:${attempt}`,id,attempt),
      sql(env,'DELETE FROM scheduled_posts WHERE post_id=?',id),
      noticeStatement(env,attempt,`Published post ${id} v${version}: ${postUrl(urn)}`)
    ]);
  } else {
    // Do not assume retries of POST are safe. 5xx, 408, and success without an ID
    // are ambiguous. Explicit 4xx rejections can be manually reset and reapproved.
    await settleFailure(env,id,attempt,response.status >= 400 && response.status < 500 && response.status !== 408 ? 'failed' : 'unknown',response.status);
  }
}
async function settleFailure(env: Env,id: string,attempt: string,outcome: string,status: number | null) {
  await env.DB.batch([
    sql(env,'UPDATE publishing_logs SET outcome=?,http_status=?,updated_at=? WHERE id=? AND outcome=\'in_flight\'',outcome,status,now(),attempt),
    sql(env,`UPDATE posts SET status='failed',updated_at=?,last_action=?,actor='system',reason=? WHERE id=? AND publishing_lock=? AND status<>'published'`,now(),`failure:${attempt}`,outcome,id,attempt),
    sql(env,'DELETE FROM scheduled_posts WHERE post_id=?',id),
    noticeStatement(env,`failure:${attempt}`,`Post ${id}: ${outcome === 'unknown' ? 'delivery is UNKNOWN. Check your LinkedIn profile before reconciliation; do not retry blindly.' : `LinkedIn rejected the request (HTTP ${status}). Fix the cause, reconcile as not published, then approve a new version.`} Attempt ${attempt}. Automatic retries are disabled.`)
  ]);
}
export async function recoverPublishing(env: Env) {
  const expired = await sql(env,`SELECT id,post_id FROM publishing_logs WHERE outcome='in_flight' AND created_at<? LIMIT 10`,new Date(Date.now()-10*60000).toISOString()).all<{id:string;post_id:string}>();
  for (const row of expired.results) await settleFailure(env,row.post_id,row.id,'unknown',null);
}
export async function reconcile(env: Env, id: string, attempt: string, outcome: string, urn?: string) {
  if (!['published','not_published'].includes(outcome)) throw new AppError('invalid_reconciliation');
  if (outcome === 'published' && !/^urn:li:(share|ugcPost):\d+$/.test(urn ?? '')) throw new AppError('valid_linkedin_urn_required');
  const record = await sql(env,`SELECT * FROM publishing_logs WHERE id=? AND post_id=? AND outcome IN ('unknown','failed')`,attempt,id).first();
  if (!record) throw new AppError('attempt_not_reconcilable');
  const event = `reconcile:${attempt}`;
  const changes = await env.DB.batch([
    sql(env, outcome === 'published' ?
      `UPDATE posts SET status='published',linkedin_urn=?,published_url=?,updated_at=?,last_action=?,actor='admin',reason='reconciled_published' WHERE id=? AND publishing_lock=? AND status='failed'` :
      `UPDATE posts SET status='pending_approval',version=version+1,approved_version=NULL,approved_mode=NULL,publishing_lock=NULL,scheduled_at=NULL,updated_at=?,last_action=?,actor='admin',reason='reconciled_not_published' WHERE id=? AND publishing_lock=? AND status='failed'`,
      ...(outcome === 'published' ? [urn,postUrl(urn!),now(),event,id,attempt] : [now(),event,id,attempt])),
    sql(env,`UPDATE publishing_logs SET outcome=?,linkedin_urn=?,updated_at=? WHERE id=? AND EXISTS(SELECT 1 FROM posts WHERE id=? AND last_action=?)`,outcome === 'published' ? 'published' : 'failed',urn ?? null,now(),attempt,id,event)
  ]);
  if (!changes[0].meta.changes) throw new AppError('reconciliation_already_processed');
  await notice(env,event,`Post ${id} reconciled as ${outcome}.${outcome === 'not_published' ? ' Use /latest and approve the new version to retry.' : ` ${postUrl(urn!)}`}`);
}
