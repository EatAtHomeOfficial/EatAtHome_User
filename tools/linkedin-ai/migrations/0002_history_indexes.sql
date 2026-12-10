CREATE INDEX versions_hash ON content_versions(content_hash);
CREATE INDEX versions_created ON content_versions(created_at DESC);
CREATE INDEX publishing_recovery ON publishing_logs(outcome,created_at);
