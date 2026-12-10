export interface Env {
  DB: D1Database;
  ADMIN_SECRET: string;
  TELEGRAM_BOT_TOKEN: string;
  TELEGRAM_WEBHOOK_SECRET: string;
  TELEGRAM_CHAT_ID: string;
  AUTHORIZED_TELEGRAM_USER_IDS: string;
  GEMINI_API_KEY: string;
  GEMINI_MODEL: string;
  LINKEDIN_ACCESS_TOKEN: string;
  LINKEDIN_PERSON_URN: string;
  LINKEDIN_TOKEN_EXPIRES_AT: string;
  LINKEDIN_API_VERSION: string;
  DRY_RUN: string;
}
export interface Post {
  id: string; day: string; category_id: number; content: string; content_hash: string;
  version: number; status: string; scheduled_at: string | null;
  approved_version: number | null; approved_mode: string | null; publishing_lock: string | null;
  linkedin_urn: string | null; published_url: string | null; updated_at: string;
}
export interface Message {
  message_id: number; from?: { id: number }; chat: { id: number; type: string };
  text?: string; reply_to_message?: { message_id: number };
}
export interface Update {
  update_id: number;
  message?: Message;
  callback_query?: { id: string; from: { id: number }; data?: string; message?: Message };
}
export type Job = { id: string; kind: string; payload: string; attempts: number; lease_token: string };
export type Payload = Record<string, unknown>;
