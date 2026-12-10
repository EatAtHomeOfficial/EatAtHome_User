# Architecture and implementation plan

This independent TypeScript application runs on Cloudflare Workers with D1 persistence. Node.js runs setup scripts and tests. GitHub Actions requests one draft daily at 02:30 UTC (08:00 Asia/Kolkata); a Worker minute cron drains durable jobs, delivers Telegram notifications, and checks approved schedules and token expiry. No LinkedIn browser automation is used.

## Trust and state

Telegram webhook requests require a secret header, an authorized sender, and the configured private chat. Updates are persisted before acknowledgement and deduplicated by update ID. Buttons identify post, version, and action. Edit/schedule replies bind to a specific bot prompt, sender, and version with an expiry. All mutations compare the expected version and state. D1 transactions persist state and audit records together. Editing or regeneration increments the version and invalidates prior approval. Selecting a future time prepares a new pending version; a separate approval is still necessary.

States: draft → pending_approval → approved → published; pending_approval → scheduled after explicit approval of a prepared schedule; pending/approved/scheduled → rejected; provider failure → failed. Publishing locks prevent editing or cancellation during an in-flight external request. Unknown delivery never automatically retries. Dry-run attempts return to a new pending version and never mark a post published.

## Persistence and concurrency

Required tables: posts, content_categories, approval_history, scheduled_posts, publishing_logs, application_settings. Supporting tables: content_versions, jobs, telegram_updates, reply_sessions, rate_limits. Unique daily keys prevent multiple daily drafts. Unique publishing attempts and compare-and-set locks prevent concurrent sends. Expired job leases can retry idempotent database operations; external LinkedIn sends are never retried after an ambiguous result. Notifications use a durable outbox; Telegram delivery can repeat after a crash, but cannot create duplicate publishing.

## Content

Rotate ten categories by least-recent use. Gemini receives the professional profile and recent drafts, with strict instructions against invented personal claims. Validate length and hashtags, normalize for exact duplicate detection, and compare token overlap for near-duplicates. Human approval remains the factual-quality gate; similarity heuristics cannot prove originality. Regeneration is bounded and rate limited.

## OAuth and credentials

A local Node.js OAuth setup script creates random state, prints the consent URL, validates the pasted callback URL, exchanges the code, obtains the member identity, and writes tokens directly to Cloudflare Secrets through Wrangler stdin. The Worker callback displays no secrets. API keys and tokens never enter D1 or logs. Token expiry is stored as a secret and checked daily, with warnings starting seven days before expiry. Reauthorization is required unless LinkedIn grants refresh-token access; no refresh access is assumed.

## Build sequence

1. Define configuration, schema, validation, and durable job storage.
2. Implement Gemini generation and versioned draft delivery.
3. Implement Telegram authorization, seven actions, and reply workflows.
4. Implement approval-gated LinkedIn publishing, dry-run, reconciliation and schedules.
5. Add OAuth/webhook scripts, GitHub schedule, deployment configuration and runbook.
6. Test state transitions, concurrency, stale approvals, webhook security, failures and dry-run with SQLite and mocked providers; type-check and bundle the Worker.

## Operational limits

Free tiers are quota-limited and not uptime guarantees. GitHub cron can run late or be disabled for inactive public repositories. Worker cron schedules may be delayed. Daily generation remains GitHub-triggered; scheduled publishing uses Worker cron to avoid frequent billable GitHub jobs. Access to LinkedIn's required products/scopes must be approved before live use. No production deployment or real publishing is part of development validation.
