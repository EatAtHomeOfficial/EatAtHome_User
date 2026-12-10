import { DatabaseSync } from 'node:sqlite';
import { readFileSync } from 'node:fs';
import type { Env } from '../src/types';
export function database() {
  const db = new DatabaseSync(':memory:');
  db.exec(readFileSync(new URL('../migrations/0001_initial.sql',import.meta.url),'utf8'));
  db.exec(readFileSync(new URL('../migrations/0002_history_indexes.sql',import.meta.url),'utf8'));
  const prepare = (query: string) => {
    let values: any[] = [];
    const execute = () => {
      const stmt = db.prepare(query);
      const rows = stmt.columns().length ? stmt.all(...values) : [];
      if (!stmt.columns().length) stmt.run(...values);
      return {success:true,results:rows,meta:{changes:Number((db.prepare('SELECT changes() AS n').get() as any).n)}};
    };
    const wrapped = {
      bind(...args: any[]) { values=args; return wrapped; },
      async first(key?: string) { const row=execute().results[0] as any; return row ? (key ? row[key] : row) : null; },
      async all() { return execute(); }, async run() { return execute(); }, execute
    };
    return wrapped;
  };
  return {prepare,async batch(statements: any[]) { db.exec('BEGIN'); try { const result=statements.map(s=>s.execute()); db.exec('COMMIT'); return result; } catch(e) {db.exec('ROLLBACK'); throw e;} },close(){db.close();}};
}
export function fixture(overrides: Partial<Env> = {}) {
  return {DB:database(),ADMIN_SECRET:'a'.repeat(48),TELEGRAM_BOT_TOKEN:'fake-bot-token',TELEGRAM_WEBHOOK_SECRET:'s'.repeat(48),TELEGRAM_CHAT_ID:'123',AUTHORIZED_TELEGRAM_USER_IDS:'123',GEMINI_API_KEY:'fake-key',GEMINI_MODEL:'test-model',LINKEDIN_ACCESS_TOKEN:'fake-access-token',LINKEDIN_PERSON_URN:'urn:li:person:abc',LINKEDIN_TOKEN_EXPIRES_AT:new Date(Date.now()+20*86400000).toISOString(),LINKEDIN_API_VERSION:'202611',DRY_RUN:'true',...overrides} as unknown as Env;
}
export const content = 'A clear state boundary makes Flutter screens easier to maintain.\n\nKeep network requests in a repository and expose loading, success and failure states to the UI. For example, a product screen can retry a failed request without rebuilding its navigation stack.\n\nHow do you structure this boundary?\n\n#Flutter #Dart #MobileDevelopment';
