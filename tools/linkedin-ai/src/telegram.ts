import { AppError, fetchTimed, hash, mode, now, scheduleTime, validateContent } from './core';
import { enqueue, getPost, jobStatement, notice, sql } from './store';
import type { Env, Post, Update } from './types';
export async function telegram(env: Env, method: string, body: Record<string,unknown>) {
  const response = await fetchTimed(`https://api.telegram.org/bot${env.TELEGRAM_BOT_TOKEN}/${method}`, {
    method:'POST', headers:{'Content-Type':'application/json'}, body:JSON.stringify(body)
  });
  const data = await response.json() as {ok: boolean; result?: {message_id: number}};
  if (!response.ok || !data.ok) throw new AppError(`telegram_http_${response.status}`, response.status === 429 || response.status >= 500);
  return data.result;
}
export async function sendText(env: Env, text: string) {
  return telegram(env, 'sendMessage', {chat_id:env.TELEGRAM_CHAT_ID,text,link_preview_options:{is_disabled:true}});
}
export function buttons(post: Post) {
  const cb = (text: string, action: string) => ({text, callback_data:`${action}:${post.id}:${post.version}`});
  return {inline_keyboard:[
    [cb(post.scheduled_at ? 'Approve Scheduled Post' : 'Approve and Publish','approve')],
    [cb('Reject','reject'),cb('Regenerate','regenerate')],
    [cb('Edit Content','edit'),cb('Preview','preview')],
    [cb('Schedule for Later','schedule'),cb("Skip Today's Post",'skip')]
  ]};
}
export async function sendDraft(env: Env, id: string, version: number) {
  const post = await getPost(env,id);
  if (!post || post.version !== version) return;
  const schedule = post.scheduled_at ? `\nScheduled time: ${new Date(post.scheduled_at).toLocaleString('en-IN',{timeZone:'Asia/Kolkata'})} IST` : '';
  await telegram(env,'sendMessage',{
    chat_id:env.TELEGRAM_CHAT_ID,
    text:`${mode(env) === 'dry_run' ? '[DRY RUN] ' : ''}Post ${post.id}\nVersion ${post.version} • ${post.status}${schedule}\n\n${post.content}\n\nCheck technical accuracy before approving. Approval applies only to this version.`,
    reply_markup:buttons(post),link_preview_options:{is_disabled:true}
  });
}
export function authorized(env: Env, update: Update): boolean {
  const actor = update.callback_query?.from.id ?? update.message?.from?.id;
  const message = update.callback_query?.message ?? update.message;
  return Number.isSafeInteger(actor) && env.AUTHORIZED_TELEGRAM_USER_IDS.split(',').map(x=>x.trim()).includes(String(actor)) &&
    String(message?.chat.id) === env.TELEGRAM_CHAT_ID && message?.chat.type === 'private';
}
async function prompt(env: Env, post: Post, actor: string, action: string) {
  if (!['pending_approval','approved','scheduled'].includes(post.status) || post.publishing_lock) throw new AppError('post_not_editable');
  const result = await telegram(env,'sendMessage',{
    chat_id:env.TELEGRAM_CHAT_ID,
    text:action === 'edit' ? `Reply to this message with the complete replacement for post ${post.id} v${post.version} (maximum 3000 characters, 3–5 hashtags). This cancels any previous approval.` :
      `Reply to this message with YYYY-MM-DD HH:mm in Asia/Kolkata for post ${post.id} v${post.version}. Choose between 1 minute and 30 days ahead. You must approve the new scheduled version afterwards.`,
    reply_markup:{force_reply:true,selective:true}
  });
  if (!result?.message_id) throw new AppError('telegram_missing_prompt');
  await sql(env,'INSERT OR IGNORE INTO reply_sessions VALUES(?,?,?,?,?,?)',result.message_id,actor,post.id,post.version,action,new Date(Date.now()+30*60000).toISOString()).run();
}
export async function revise(env: Env, id: string, version: number, text: string, scheduledAt: string | null, actor: string, event: string, action: string) {
  const content = validateContent(text), fingerprint = await hash(content);
  const duplicate = await sql(env, 'SELECT post_id FROM content_versions WHERE content_hash=? AND post_id<>? LIMIT 1',fingerprint,id).first();
  if (duplicate) throw new AppError('duplicate_content');
  const results = await env.DB.batch([
    sql(env, `UPDATE posts SET content=?,content_hash=?,version=version+1,status='pending_approval',approved_version=NULL,approved_mode=NULL,scheduled_at=?,updated_at=?,last_action=?,actor=?,reason=?
      WHERE id=? AND version=? AND status IN ('pending_approval','approved','scheduled') AND publishing_lock IS NULL`,content,fingerprint,scheduledAt,now(),event,actor,action,id,version),
    sql(env, `DELETE FROM scheduled_posts WHERE post_id=? AND EXISTS(SELECT 1 FROM posts WHERE id=? AND last_action=?)`,id,id,event),
    sql(env, `INSERT OR IGNORE INTO jobs(id,kind,payload,available_at,created_at) SELECT ?,'draft',json_object('id',id,'version',version),?,? FROM posts WHERE id=? AND last_action=?`,`draft:${event}`,now(),now(),id,event)
  ]);
  if (!results[0].meta.changes) throw new AppError('stale_version_or_locked_post');
}
export async function approve(env: Env, post: Post, actor: string, event: string) {
  if (post.scheduled_at && post.scheduled_at <= now()) throw new AppError('schedule_has_passed_choose_new_time');
  const status = post.scheduled_at ? 'scheduled' : 'approved';
  const result = await env.DB.batch([
    sql(env, `UPDATE posts SET status=?,approved_version=version,approved_mode=?,updated_at=?,last_action=?,actor=?,reason='approved'
      WHERE id=? AND version=? AND status='pending_approval' AND publishing_lock IS NULL`,status,mode(env),now(),event,actor,post.id,post.version),
    sql(env, `INSERT OR REPLACE INTO scheduled_posts(post_id,version,due_at) SELECT id,version,scheduled_at FROM posts WHERE id=? AND last_action=? AND status='scheduled'`,post.id,event),
    sql(env, `INSERT OR IGNORE INTO jobs(id,kind,payload,available_at,created_at) SELECT 'publish:'||id||':'||version,'publish',json_object('id',id,'version',version),?,? FROM posts WHERE id=? AND last_action=? AND status='approved'`,now(),now(),post.id,event)
  ]);
  if (!result[0].meta.changes) throw new AppError('stale_or_already_processed_approval');
  await notice(env,event,`Post ${post.id} v${post.version}: ${status} (${mode(env)}).${post.scheduled_at ? ` Due ${post.scheduled_at}.` : ''}`);
}
export async function handleUpdate(env: Env, update: Update) {
  if (!authorized(env,update)) return;
  const actor = String(update.callback_query?.from.id ?? update.message?.from?.id), event = `telegram:${update.update_id}`;
  // A replay after a committed mutation must never apply the operation again.
  if (await sql(env,'SELECT 1 FROM approval_history WHERE event_key=?',event).first()) return;
  const callback = update.callback_query;
  if (callback) {
    const parsed = /^(approve|reject|regenerate|edit|preview|schedule|skip):([0-9a-f-]{36}):(\d+)$/.exec(callback.data ?? '');
    if (!parsed) throw new AppError('invalid_action');
    const [,action,id,v] = parsed, post = await getPost(env,id);
    if (!post || post.version !== Number(v)) throw new AppError('stale_version_request_current_draft');
    if (action === 'preview') { await enqueue(env,`preview:${event}`,'draft',{id,version:post.version}); return; }
    if (action === 'approve') { await approve(env,post,actor,event); return; }
    if (action === 'edit' || action === 'schedule') { await prompt(env,post,actor,action); return; }
    if (action === 'regenerate') {
      if (post.status !== 'pending_approval' || post.publishing_lock) throw new AppError('regenerate_requires_pending_approval');
      await enqueue(env,`regenerate:${event}`,'generate',{id,version:post.version,actor,event}); return;
    }
    const result = await env.DB.batch([
      sql(env,`UPDATE posts SET status='rejected',approved_version=NULL,approved_mode=NULL,scheduled_at=NULL,updated_at=?,last_action=?,actor=?,reason=? WHERE id=? AND version=? AND status IN ('draft','pending_approval','approved','scheduled') AND publishing_lock IS NULL`,now(),event,actor,action,id,post.version),
      sql(env,`DELETE FROM scheduled_posts WHERE post_id=? AND EXISTS(SELECT 1 FROM posts WHERE id=? AND last_action=?)`,id,id,event)
    ]);
    if (!result[0].meta.changes) throw new AppError('post_already_processed_or_locked');
    await notice(env,event,`Post ${id}: ${action === 'skip' ? 'skipped; no replacement will be generated for this day' : 'rejected'}.`);
    return;
  }
  const msg = update.message;
  if (!msg?.text) return;
  if (msg.text === '/start' || msg.text === '/help') {
    await notice(env,event,'Daily drafts arrive here for your approval. Use the buttons on the latest draft. Edits and schedule times must be replies to the bot prompt. Times are Asia/Kolkata. Use /latest to recover the latest draft. Nothing publishes without approval of the current version.'); return;
  }
  if (msg.text === '/latest') {
    const post = await sql(env,'SELECT * FROM posts ORDER BY created_at DESC LIMIT 1').first<Post>();
    if (post?.content) await enqueue(env,`latest:${event}`,'draft',{id:post.id,version:post.version});
    else await notice(env,event,'No completed draft yet.');
    return;
  }
  const reply = msg.reply_to_message?.message_id;
  if (!reply) throw new AppError('reply_to_edit_or_schedule_prompt');
  const session = await sql(env,'SELECT * FROM reply_sessions WHERE prompt_id=? AND user_id=? AND expires_at>?',reply,actor,now()).first<{post_id:string;version:number;action:string}>();
  if (!session) throw new AppError('expired_or_invalid_reply_prompt');
  const post = await getPost(env,session.post_id);
  if (!post || post.version !== session.version) throw new AppError('stale_reply_version');
  if (session.action === 'edit') await revise(env,post.id,post.version,msg.text,null,actor,event,'edited');
  else await revise(env,post.id,post.version,post.content,scheduleTime(msg.text.trim()),actor,event,'schedule_prepared');
  await sql(env,'DELETE FROM reply_sessions WHERE prompt_id=?',reply).run();
}
