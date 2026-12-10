import { beforeEach, afterEach, test } from 'node:test';
import assert from 'node:assert/strict';
import worker from '../src/index';
import { daily, getPost, sql } from '../src/store';
import { approve, handleUpdate, revise } from '../src/telegram';
import { publish, reconcile, recoverPublishing } from '../src/linkedin';
import { generate } from '../src/gemini';
import { tick } from '../src/jobs';
import { hash, now } from '../src/core';
import { fixture, content } from './helpers';
import type { Env, Post } from '../src/types';
const originalFetch=globalThis.fetch;
let calls: {url:string;init:any}[];
let responder: (url:string,init:any)=>Promise<Response>;
beforeEach(()=>{
  calls=[];
  responder=async(url)=>{
    if(url.startsWith('https://api.telegram.org/')) return Response.json({ok:true,result:{message_id:100}});
    throw new Error('External network is blocked by tests');
  };
  globalThis.fetch=(async(input:any,init:any)=>{const url=String(input);calls.push({url,init});return responder(url,init);}) as typeof fetch;
});
afterEach(()=>{globalThis.fetch=originalFetch;});
async function pending(env:Env,day='2026-11-24'):Promise<Post> {
  const row=await daily(env,day) as {id:string};
  await sql(env,`UPDATE posts SET content=?,content_hash=?,status='pending_approval' WHERE id=?`,content,await hash(content),row.id).run();
  return (await getPost(env,row.id))!;
}
const ctx={waitUntil(_p:Promise<any>) {}} as ExecutionContext;
function webhook(env:Env,update:any,secret=env.TELEGRAM_WEBHOOK_SECRET) {
  return worker.fetch(new Request('https://example.test/telegram/webhook',{method:'POST',headers:{'X-Telegram-Bot-Api-Secret-Token':secret},body:JSON.stringify(update)}),env,ctx);
}
function update(id:number,post:Post,action:string,user=123) {
  return {update_id:id,callback_query:{id:`callback-${id}`,from:{id:user},data:`${action}:${post.id}:${post.version}`,message:{message_id:1,chat:{id:123,type:'private'}}}};
}
test('daily requests are idempotent and rotate categories',async()=>{
  const env=fixture();const first=await daily(env,'2026-11-24') as any;
  const second=await daily(env,'2026-11-24') as any; assert.equal(first.id,second.id);
  await daily(env,'2026-11-25');
  const rows=await sql(env,'SELECT category_id FROM posts ORDER BY day').all();
  assert.deepEqual(rows.results.map((r:any)=>r.category_id),[1,2]);
  assert.equal((await sql(env,'SELECT COUNT(*) AS n FROM jobs').first<any>()).n,2);
});
test('webhook rejects wrong secrets and ignores unauthorized users',async()=>{
  const env=fixture(),p=await pending(env);
  assert.equal((await webhook(env,update(1,p,'approve'),'wrong')).status,401);
  assert.equal((await webhook(env,update(2,p,'approve',456))).status,200);
  assert.equal((await sql(env,'SELECT COUNT(*) AS n FROM telegram_updates').first<any>()).n,0);
});
test('webhook persists only one job for duplicate deliveries',async()=>{
  const env=fixture(),p=await pending(env),u=update(1,p,'approve');
  await webhook(env,u);await webhook(env,u);
  assert.equal((await sql(env,"SELECT COUNT(*) AS n FROM jobs WHERE kind='update'").first<any>()).n,1);
});
test('unapproved content makes zero LinkedIn calls',async()=>{
  const env=fixture({DRY_RUN:'false'}),p=await pending(env);
  await publish(env,p.id,p.version);assert.equal(calls.length,0);
});
test('editing invalidates approved versions and old buttons',async()=>{
  const env=fixture(),p=await pending(env);
  await approve(env,p,'123','approval:1');
  await revise(env,p.id,1,content+'\nA different final line.',null,'123','edit:1','edited');
  const latest=(await getPost(env,p.id))!;assert.equal(latest.version,2);assert.equal(latest.status,'pending_approval');assert.equal(latest.approved_version,null);
  await assert.rejects(()=>handleUpdate(env,update(2,p,'approve')),/stale_version/);
  await publish(env,p.id,1);assert.equal(calls.length,0);
});
test('two approvals create only one approval event',async()=>{
  const env=fixture(),p=await pending(env);
  const results=await Promise.allSettled([approve(env,p,'123','approval:a'),approve(env,p,'123','approval:b')]);
  assert.equal(results.filter(r=>r.status==='fulfilled').length,1);
  assert.equal((await sql(env,"SELECT COUNT(*) AS n FROM approval_history WHERE action='approved'").first<any>()).n,1);
});
test('dry run never sends LinkedIn and requires a fresh version approval',async()=>{
  const env=fixture(),p=await pending(env);await approve(env,p,'123','approval:1');
  await publish(env,p.id,1);
  const latest=(await getPost(env,p.id))!;assert.equal(latest.status,'pending_approval');assert.equal(latest.version,2);
  assert.equal((await sql(env,'SELECT outcome FROM publishing_logs').first<any>()).outcome,'dry_run');
  assert.equal(calls.length,0);
  env.DRY_RUN='false';await publish(env,p.id,2);assert.equal(calls.length,0);
});
test('switching mode after approval cannot publish',async()=>{
  const env=fixture(),p=await pending(env);await approve(env,p,'123','approval:1');env.DRY_RUN='false';
  await publish(env,p.id,1);assert.equal(calls.length,0);
});
test('concurrent publishing sends once and stores returned URL',async()=>{
  const env=fixture({DRY_RUN:'false'}),p=await pending(env);await approve(env,p,'123','approval:1');
  responder=async()=>new Response(null,{status:201,headers:{'x-restli-id':'urn:li:share:12345'}});
  await Promise.all([publish(env,p.id,1),publish(env,p.id,1)]);
  assert.equal(calls.length,1);
  const latest=(await getPost(env,p.id))!;assert.equal(latest.status,'published');assert.ok(latest.published_url?.includes('12345'));
  const payload=JSON.parse(calls[0].init.body);assert.equal(payload.commentary,content);assert.equal(payload.author,'urn:li:person:abc');
});
test('ambiguous timeout is locked and never automatically retried',async()=>{
  const env=fixture({DRY_RUN:'false'}),p=await pending(env);await approve(env,p,'123','approval:1');
  responder=async()=>{throw new Error('timeout secret=DO_NOT_LOG');};
  await publish(env,p.id,1);await publish(env,p.id,1);
  assert.equal(calls.length,1);assert.equal((await getPost(env,p.id))!.status,'failed');
  const log=await sql(env,'SELECT * FROM publishing_logs').first<any>();assert.equal(log.outcome,'unknown');
  await assert.rejects(()=>revise(env,p.id,1,content,null,'123','edit','edited'));
  const jobs=await sql(env,'SELECT payload FROM jobs').all();assert.ok(!JSON.stringify(jobs).includes('DO_NOT_LOG'));
  await reconcile(env,p.id,log.id,'not_published');
  const latest=(await getPost(env,p.id))!;assert.equal(latest.version,2);assert.equal(latest.status,'pending_approval');
  await publish(env,p.id,2);assert.equal(calls.length,1);
});
test('HTTP 429 and 500 never automatically replay publishing',async()=>{
  for(const status of [429,500]) {
    const env=fixture({DRY_RUN:'false'}),p=await pending(env);await approve(env,p,'123','approval:1');
    responder=async()=>new Response('',{status});const count=calls.length;
    await publish(env,p.id,1);await publish(env,p.id,1);assert.equal(calls.length,count+1);
    assert.equal((await sql(env,'SELECT outcome FROM publishing_logs').first<any>()).outcome,status===429?'failed':'unknown');
  }
});
test('successful response missing identity is unknown, not a false success',async()=>{
  const env=fixture({DRY_RUN:'false'}),p=await pending(env);await approve(env,p,'123','approval:1');
  responder=async()=>new Response(null,{status:201});await publish(env,p.id,1);
  assert.equal((await sql(env,'SELECT outcome FROM publishing_logs').first<any>()).outcome,'unknown');
});
test('scheduled time alone does not approve; no early publication',async()=>{
  const env=fixture(),p=await pending(env),future=new Date(Date.now()+3600000).toISOString();
  await revise(env,p.id,1,content,future,'123','schedule:1','schedule_prepared');
  let latest=(await getPost(env,p.id))!;assert.equal(latest.status,'pending_approval');
  await publish(env,p.id,2);assert.equal(calls.length,0);
  await approve(env,latest,'123','approval:2');latest=(await getPost(env,p.id))!;assert.equal(latest.status,'scheduled');
  await publish(env,p.id,2);assert.equal((await sql(env,'SELECT COUNT(*) AS n FROM publishing_logs').first<any>()).n,0);
});
test('skip rejects day and duplicate daily trigger cannot regenerate it',async()=>{
  const env=fixture(),p=await pending(env);await handleUpdate(env,update(1,p,'skip'));await daily(env,p.day);
  assert.equal((await getPost(env,p.id))!.status,'rejected');await publish(env,p.id,1);assert.equal(calls.length,0);
});
test('reply prompts bind user, exact post version, and expiry',async()=>{
  const env=fixture(),p=await pending(env);await handleUpdate(env,update(1,p,'edit'));
  await handleUpdate(env,{update_id:2,message:{message_id:9,from:{id:123},chat:{id:123,type:'private'},text:content+'\nUpdated.',reply_to_message:{message_id:100}}});
  assert.equal((await getPost(env,p.id))!.version,2);
  await assert.rejects(()=>handleUpdate(env,{update_id:3,message:{message_id:10,from:{id:123},chat:{id:123,type:'private'},text:content,reply_to_message:{message_id:100}}}),/expired_or_invalid/);
});
test('Gemini generation writes a pending draft and rejects repeated content',async()=>{
  const env=fixture(),first=await daily(env,'2026-11-24') as any;
  responder=async()=>Response.json({candidates:[{finishReason:'STOP',content:{parts:[{text:content}]}}]});
  await generate(env,first.id,1);assert.equal((await getPost(env,first.id))!.status,'pending_approval');
  const second=await daily(env,'2026-11-25') as any;await assert.rejects(()=>generate(env,second.id,1),/duplicate/);
  assert.ok(!JSON.parse(calls[0].init.body).contents[0].parts[0].text.includes('fake-key'));
});
test('stale in-flight attempts recover as unknown',async()=>{
  const env=fixture(),p=await pending(env);await approve(env,p,'123','approval:1');
  const old=new Date(Date.now()-20*60000).toISOString();
  await sql(env,"UPDATE posts SET publishing_lock='attempt' WHERE id=?",p.id).run();
  await sql(env,"INSERT INTO publishing_logs VALUES('attempt',?,1,'live','in_flight',NULL,NULL,?,?)",p.id,old,old).run();
  await recoverPublishing(env);assert.equal((await getPost(env,p.id))!.status,'failed');assert.equal(calls.length,0);
});
test('cron drains webhook approval and dry-run publishing end to end',async()=>{
  const env=fixture(),p=await pending(env);await webhook(env,update(1,p,'approve'));await tick(env);await tick(env);
  assert.equal((await getPost(env,p.id))!.version,2);
  assert.ok(calls.every(c=>c.url.startsWith('https://api.telegram.org/')));
});
test('token expiry warning starts inside seven-day window',async()=>{
  const env=fixture({LINKEDIN_TOKEN_EXPIRES_AT:new Date(Date.now()+6*86400000).toISOString()});
  await tick(env);await tick(env);
  assert.equal(calls.filter(c=>JSON.parse(c.init.body).text?.includes('access token')).length,1);
});
test('admin authentication and confirmation required for reconciliation',async()=>{
  const env=fixture();
  assert.equal((await worker.fetch(new Request('https://example.test/admin/daily',{method:'POST'}),env,ctx)).status,401);
  assert.equal((await worker.fetch(new Request('https://example.test/admin/reconcile',{method:'POST',headers:{Authorization:`Bearer ${env.ADMIN_SECRET}`},body:JSON.stringify({id:'a',attempt:'b',outcome:'not_published'})}),env,ctx)).status,400);
});
test('regeneration and preview never imply approval',async()=>{
  const env=fixture(),p=await pending(env);
  await handleUpdate(env,update(11,p,'preview'));
  assert.equal((await getPost(env,p.id))!.status,'pending_approval');
  await handleUpdate(env,update(12,p,'regenerate'));
  const job=await sql(env,"SELECT payload FROM jobs WHERE id='regenerate:telegram:12'").first<any>();
  const input=JSON.parse(job.payload);
  responder=async()=>Response.json({candidates:[{finishReason:'STOP',content:{parts:[{text:'Keep secrets out of a mobile binary.\n\nA backend should hold server API keys and validate the signed-in user before calling an AI provider. Illustrative flow: Flutter sends a question to your authenticated endpoint, which enforces limits and returns an answer.\n\nWhere do you enforce request budgets?\n\n#Security #AI #SoftwareEngineering'}]}}]});
  await generate(env,input.id,input.version,input.actor,input.event);
  const latest=(await getPost(env,p.id))!;
  assert.equal(latest.version,2);assert.equal(latest.approved_version,null);assert.equal(latest.status,'pending_approval');
  await assert.rejects(()=>handleUpdate(env,update(13,p,'approve')),/stale_version/);
});
test('due scheduled post publishes only with matching approval version',async()=>{
  const env=fixture(),p=await pending(env);
  await revise(env,p.id,1,content,new Date(Date.now()+120000).toISOString(),'123','prepare','schedule_prepared');
  await approve(env,(await getPost(env,p.id))!,'123','approve-scheduled');
  const past=new Date(Date.now()-1000).toISOString();
  // Advance the due time in the fixture instead of waiting two minutes.
  await sql(env,'UPDATE posts SET scheduled_at=? WHERE id=?',past,p.id).run();
  await sql(env,'UPDATE scheduled_posts SET due_at=? WHERE post_id=?',past,p.id).run();
  await tick(env);await tick(env);await tick(env);
  assert.equal((await getPost(env,p.id))!.version,3);
  assert.equal((await sql(env,'SELECT outcome FROM publishing_logs').first<any>()).outcome,'dry_run');
  assert.ok(!calls.some(c=>c.url.startsWith('https://api.linkedin.com/')));
});
test('expired token prevents any LinkedIn send',async()=>{
  const env=fixture({DRY_RUN:'false',LINKEDIN_TOKEN_EXPIRES_AT:'2020-01-01T00:00:00Z'}),p=await pending(env);
  await approve(env,p,'123','approved');await assert.rejects(()=>publish(env,p.id,1),/credentials_not_ready/);
  assert.equal(calls.length,0);assert.equal((await getPost(env,p.id))!.publishing_lock,null);
});
test('replayed initial generation cannot replace a completed draft',async()=>{
  const env=fixture(),first=await daily(env,'2026-11-24') as any;
  responder=async()=>Response.json({candidates:[{finishReason:'STOP',content:{parts:[{text:content}]}}]});
  await generate(env,first.id,1);await generate(env,first.id,1);
  assert.equal(calls.length,1);assert.equal((await getPost(env,first.id))!.version,1);
});
test('safe retry endpoint rejects publishing jobs',async()=>{
  const env=fixture(),p=await pending(env);
  await approve(env,p,'123','approve');
  const job=`publish:${p.id}:1`;
  await sql(env,"UPDATE jobs SET state='dead' WHERE id=?",job).run();
  const response=await worker.fetch(new Request('https://example.test/admin/retry-job',{method:'POST',headers:{Authorization:`Bearer ${env.ADMIN_SECRET}`},body:JSON.stringify({jobId:job})}),env,ctx);
  assert.equal(response.status,409);
});
test('rate limits and oversized payloads fail safely',async()=>{
  const env=fixture(),p=await pending(env);
  for(let i=0;i<20;i++) assert.equal((await webhook(env,update(100+i,p,'preview'))).status,200);
  assert.equal((await webhook(env,update(121,p,'approve'))).status,429);
  const response=await worker.fetch(new Request('https://example.test/telegram/webhook',{method:'POST',headers:{'X-Telegram-Bot-Api-Secret-Token':env.TELEGRAM_WEBHOOK_SECRET},body:' '.repeat(20000)}),env,ctx);
  assert.equal(response.status,400);
});
test('failed generation retries are bounded and safe errors omit credentials',async()=>{
  const env=fixture();await daily(env,'2026-11-24');
  responder=async()=>{throw new Error('sensitive fake-access-token fake-key');};
  for(let i=0;i<4;i++) {
    await sql(env,"UPDATE jobs SET available_at=? WHERE kind='generate'",'2000-01-01T00:00:00Z').run();
    await tick(env);
  }
  const job=await sql(env,"SELECT * FROM jobs WHERE kind='generate'").first<any>();
  assert.equal(job.state,'dead');assert.equal(job.attempts,4);assert.equal(job.last_error,'provider_network_failure');
  assert.ok(!JSON.stringify(await sql(env,'SELECT * FROM jobs').all()).includes('fake-key'));
});
