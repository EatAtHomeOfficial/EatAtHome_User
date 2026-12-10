import type { Env } from './types';
export const now = () => new Date().toISOString();
export const uuid = () => crypto.randomUUID();
export const mode = (env: Env) => env.DRY_RUN === 'false' ? 'live' : 'dry_run';
export const indianDay = (date = new Date()) => new Date(date.getTime() + 330 * 60000).toISOString().slice(0, 10);
export class AppError extends Error {
  constructor(public code: string, public retryable = false) { super(code); }
}
export function validateContent(input: string): string {
  const content = input.trim();
  if (!content || content.length > 3000) throw new AppError('content_must_be_1_to_3000_characters');
  const tags = content.match(/#[\p{L}\p{N}_]+/gu) ?? [];
  if (tags.length < 3 || tags.length > 5) throw new AppError('content_requires_3_to_5_hashtags');
  if (/[\u0000-\u0008\u000b\u000c\u000e-\u001f]/u.test(content)) throw new AppError('invalid_control_characters');
  return content;
}
export function normalize(text: string) { return text.normalize('NFKC').toLowerCase().replace(/[^\p{L}\p{N}]+/gu, ' ').trim(); }
export async function hash(text: string) {
  return Array.from(new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(normalize(text))))).map(x => x.toString(16).padStart(2, '0')).join('');
}
export function similarity(a: string, b: string): number {
  const tokens = (s: string) => new Set(normalize(s).split(' ').filter(t => t.length > 2));
  const x = tokens(a), y = tokens(b);
  const intersection = [...x].filter(t => y.has(t)).length;
  return intersection / (x.size + y.size - intersection || 1);
}
export async function secureEqual(a: string | null, b: string | undefined) {
  if (!a || !b) return false;
  const digest = async (s: string) => new Uint8Array(await crypto.subtle.digest('SHA-256', new TextEncoder().encode(s)));
  const [x, y] = await Promise.all([digest(a), digest(b)]);
  let diff = 0;
  for (let i = 0; i < x.length; i++) diff |= x[i] ^ y[i];
  return diff === 0;
}
export function scheduleTime(text: string, clock = Date.now()): string {
  if (!/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$/.test(text)) throw new AppError('use_YYYY_MM_DD_HH_mm_in_Asia_Kolkata');
  const iso = text.replace(' ', 'T') + ':00+05:30';
  const date = new Date(iso);
  if (!Number.isFinite(date.getTime()) || new Date(date.getTime() + 330 * 60000).toISOString().slice(0, 16) !== text.replace(' ', 'T')) throw new AppError('invalid_calendar_date');
  if (date.getTime() < clock + 60000 || date.getTime() > clock + 30 * 86400000) throw new AppError('schedule_between_1_minute_and_30_days');
  return date.toISOString();
}
export async function fetchTimed(url: string, init: RequestInit, timeout = 20000) {
  try { return await fetch(url, { ...init, signal: AbortSignal.timeout(timeout), redirect: 'error' }); }
  catch { throw new AppError('provider_network_failure', true); }
}
