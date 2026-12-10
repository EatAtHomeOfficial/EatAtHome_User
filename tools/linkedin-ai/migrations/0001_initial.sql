PRAGMA foreign_keys = ON;
CREATE TABLE content_categories (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
INSERT INTO content_categories (name) VALUES ('Flutter development'),('Dart programming'),('Mobile application architecture'),('Artificial intelligence'),('Generative AI'),('RAG and LLMs'),('AI automation'),('Developer productivity'),('Software engineering'),('Career development');
CREATE TABLE posts (
 id TEXT PRIMARY KEY, day TEXT NOT NULL UNIQUE, category_id INTEGER NOT NULL REFERENCES content_categories(id),
 content TEXT NOT NULL DEFAULT '', content_hash TEXT, version INTEGER NOT NULL DEFAULT 1,
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','pending_approval','approved','rejected','scheduled','published','failed')),
 scheduled_at TEXT, approved_version INTEGER, approved_mode TEXT, publishing_lock TEXT,
 linkedin_urn TEXT, published_url TEXT, last_action TEXT, actor TEXT, reason TEXT,
 created_at TEXT NOT NULL, updated_at TEXT NOT NULL
);
CREATE UNIQUE INDEX unique_post_content ON posts(content_hash) WHERE content_hash IS NOT NULL;
CREATE INDEX posts_status ON posts(status, updated_at);
CREATE TABLE content_versions (post_id TEXT NOT NULL REFERENCES posts(id), version INTEGER NOT NULL, content TEXT NOT NULL, content_hash TEXT NOT NULL, created_at TEXT NOT NULL, PRIMARY KEY(post_id,version));
CREATE TABLE approval_history (id INTEGER PRIMARY KEY AUTOINCREMENT, post_id TEXT NOT NULL REFERENCES posts(id), version INTEGER NOT NULL, action TEXT NOT NULL, actor TEXT NOT NULL, content_hash TEXT, event_key TEXT NOT NULL UNIQUE, created_at TEXT NOT NULL);
CREATE TABLE scheduled_posts (post_id TEXT PRIMARY KEY REFERENCES posts(id), version INTEGER NOT NULL, due_at TEXT NOT NULL);
CREATE INDEX scheduled_due ON scheduled_posts(due_at);
CREATE TABLE publishing_logs (id TEXT PRIMARY KEY, post_id TEXT NOT NULL REFERENCES posts(id), version INTEGER NOT NULL, mode TEXT NOT NULL, outcome TEXT NOT NULL CHECK(outcome IN ('in_flight','published','unknown','failed','dry_run')), http_status INTEGER, linkedin_urn TEXT, created_at TEXT NOT NULL, updated_at TEXT NOT NULL, UNIQUE(post_id,version));
CREATE TABLE application_settings (key TEXT PRIMARY KEY, value TEXT NOT NULL, updated_at TEXT NOT NULL);
CREATE TABLE jobs (id TEXT PRIMARY KEY, kind TEXT NOT NULL, payload TEXT NOT NULL, state TEXT NOT NULL DEFAULT 'ready', attempts INTEGER NOT NULL DEFAULT 0, available_at TEXT NOT NULL, lease_until TEXT, lease_token TEXT, last_error TEXT, created_at TEXT NOT NULL);
CREATE INDEX jobs_due ON jobs(state,available_at);
CREATE TABLE telegram_updates (id INTEGER PRIMARY KEY, received_at TEXT NOT NULL);
CREATE TABLE reply_sessions (prompt_id INTEGER PRIMARY KEY, user_id TEXT NOT NULL, post_id TEXT NOT NULL, version INTEGER NOT NULL, action TEXT NOT NULL, expires_at TEXT NOT NULL);
CREATE TABLE rate_limits (key TEXT PRIMARY KEY, count INTEGER NOT NULL);
-- Atomic history: every post mutation with a new event key writes its audit entry.
CREATE TRIGGER post_audit AFTER UPDATE ON posts WHEN NEW.last_action IS NOT NULL AND NEW.last_action IS NOT OLD.last_action BEGIN
 INSERT INTO approval_history(post_id,version,action,actor,content_hash,event_key,created_at)
 VALUES(NEW.id,NEW.version,NEW.reason,COALESCE(NEW.actor,'system'),NEW.content_hash,NEW.last_action,NEW.updated_at);
END;
CREATE TRIGGER post_version AFTER UPDATE ON posts WHEN NEW.content <> '' AND (NEW.version <> OLD.version OR OLD.content = '') BEGIN
 INSERT INTO content_versions VALUES(NEW.id,NEW.version,NEW.content,NEW.content_hash,NEW.updated_at);
END;
