import type { Env, Job, Payload, Post } from './types';
import { now, uuid } from './core';
export const sql = (env: Env, query: string, ...values: unknown[]) => env.DB.prepare(query).bind(...values);
export const getPost = (env: Env, id: string) => sql(env, 'SELECT * FROM posts WHERE id=?', id).first<Post>();
export function jobStatement(env: Env, id: string, kind: string, payload: Payload, at = now()) {
  return sql(env, 'INSERT OR IGNORE INTO jobs(id,kind,payload,available_at,created_at) VALUES(?,?,?,?,?)', id, kind, JSON.stringify(payload), at, now());
}
export async function enqueue(env: Env, id: string, kind: string, payload: Payload, at = now()) { await jobStatement(env, id, kind, payload, at).run(); }
export function noticeStatement(env: Env, key: string, text: string) { return jobStatement(env, `notice:${key}`, 'notify', { text }); }
export async function notice(env: Env, key: string, text: string) { await noticeStatement(env, key, text).run(); }
export async function claim(env: Env): Promise<Job | null> {
  const stamp = now(), lease = new Date(Date.now() + 5 * 60000).toISOString();
  return sql(env, `UPDATE jobs SET state='running',lease_until=?,lease_token=?,attempts=attempts+1
    WHERE id=(SELECT id FROM jobs WHERE attempts<4 AND ((state='ready' AND available_at<=?) OR (state='running' AND lease_until<?)) ORDER BY created_at,id LIMIT 1)
    RETURNING *`, lease, uuid(), stamp, stamp).first<Job>();
}
export async function rateLimit(env: Env, key: string, limit: number): Promise<boolean> {
  const row = await sql(env, `INSERT INTO rate_limits(key,count) VALUES(?,1) ON CONFLICT(key) DO UPDATE SET count=count+1 RETURNING count`, key).first<{count: number}>();
  return !!row && row.count <= limit;
}
export async function daily(env: Env, day: string) {
  const id = uuid();
  // SELECT and insertion are one statement, so category selection is serialized by SQLite.
  await env.DB.batch([
    sql(env, `INSERT OR IGNORE INTO posts(id,day,category_id,created_at,updated_at)
      SELECT ?,?,c.id,?,? FROM content_categories c LEFT JOIN posts p ON p.category_id=c.id
      GROUP BY c.id ORDER BY MAX(p.created_at) IS NOT NULL,MAX(p.created_at),c.id LIMIT 1`, id, day, now(), now()),
    sql(env, `INSERT OR IGNORE INTO jobs(id,kind,payload,available_at,created_at)
      SELECT 'generate:'||id,'generate',json_object('id',id,'version',version),?,? FROM posts WHERE day=? AND status='draft'`, now(), now(), day)
  ]);
  return sql(env, 'SELECT id,status,version FROM posts WHERE day=?', day).first();
}
