import { test } from 'node:test';
import assert from 'node:assert/strict';
import { hash, indianDay, mode, scheduleTime, secureEqual, similarity, validateContent } from '../src/core';
import { buttons, authorized } from '../src/telegram';
import { content, fixture } from './helpers';
test('content length and hashtag boundaries',()=>{
  assert.equal(validateContent(content),content);
  assert.throws(()=>validateContent('short no tags'));
  assert.throws(()=>validateContent('a'.repeat(3001)+' #one #two #three'));
  assert.throws(()=>validateContent('#one #two #three #four #five #six'));
  assert.throws(()=>validateContent('\u0000 #one #two #three'));
});
test('normalization and similarity detect duplicate formatting',async()=>{
  assert.equal(await hash('Hello, WORLD!'),await hash('hello world'));
  assert.equal(similarity(content,content),1);
  assert.ok(similarity(content,'RAG retrieval indexes sources and ranks evidence for answer grounding')<0.3);
});
test('IST daily key crosses UTC midnight correctly',()=>{
  assert.equal(indianDay(new Date('2026-11-24T19:00:00Z')),'2026-11-25');
  assert.equal(indianDay(new Date('2026-11-24T02:30:00Z')),'2026-11-24');
});
test('scheduling validates time zone, nonexistent dates, past and bounds',()=>{
  const clock=Date.parse('2026-11-24T00:00:00Z');
  assert.equal(scheduleTime('2026-11-24 08:00',clock),'2026-11-24T02:30:00.000Z');
  for(const text of ['2026-02-30 08:00','2026-11-24 03:00','2027-01-01 08:00','tomorrow','2026-11-24 25:00']) assert.throws(()=>scheduleTime(text,clock));
});
test('secret comparison and dry-run fail closed',async()=>{
  assert.equal(await secureEqual('x','x'),true); assert.equal(await secureEqual('x','y'),false); assert.equal(await secureEqual('',undefined),false);
  assert.equal(mode(fixture({DRY_RUN:'FALSE'})),'dry_run');
});
test('authorization requires both sender and private chat',()=>{
  const env=fixture();
  const update={update_id:1,message:{message_id:1,from:{id:123},chat:{id:123,type:'private'},text:'/start'}};
  assert.equal(authorized(env,update),true);
  assert.equal(authorized(env,{...update,message:{...update.message,from:{id:456}}}),false);
  assert.equal(authorized(env,{...update,message:{...update.message,chat:{id:123,type:'group'}}}),false);
});
test('all seven actions fit Telegram callback size and bind version',()=>{
  const keyboard=buttons({id:'12345678-1234-1234-1234-123456789abc',version:123,scheduled_at:null} as any);
  const all=keyboard.inline_keyboard.flat(); assert.equal(all.length,7);
  for(const b of all) {assert.ok(Buffer.byteLength(b.callback_data)<=64);assert.ok(b.callback_data.endsWith(':123'));}
});
