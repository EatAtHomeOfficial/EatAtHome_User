# LinkedIn AI content approval automation

Generate one English LinkedIn draft each day, review it in a private Telegram conversation, and publish to your personal LinkedIn profile only after explicit approval of that content version. This standalone project uses TypeScript, Cloudflare Workers/D1, Gemini, Telegram, GitHub Actions and the official LinkedIn Posts API. It does not use the older `tools/linkedin-poster` browser tool.

**The default is dry run. Nothing has been deployed or published by creating this project.** Tests mock all external providers. Live account verification is a separate deployment step.

## Architecture

Read [the architecture and implementation plan](ARCHITECTURE.md).

```mermaid
flowchart LR
  G[GitHub Actions 08:00 IST] -->|Authenticated daily request| W[Cloudflare Worker]
  W --> D[(D1 jobs and version history)]
  C[Worker minute cron] --> D
  D --> M[Gemini draft generation]
  M --> T[Telegram draft and buttons]
  T -->|Authorized action with post ID and version| W
  D --> A{Current version explicitly approved?}
  A -->|Yes and due| L[Official LinkedIn Posts API]
  L --> R[Durable receipt notification to Telegram]
```

GitHub cron requests a draft at `02:30 UTC`, equivalent to `08:00 Asia/Kolkata`. The Worker cron processes up to three durable jobs per minute and delivers scheduled posts when due. Queueing introduces a short delay; neither scheduler guarantees exact wall-clock execution. A single post row per IST calendar day makes repeated daily requests safe. Jobs use five-minute leases and four bounded attempts; generation is capped at 12 calls per UTC day.

## Requirements

- Node.js 24 or later, npm, a GitHub repository with Actions enabled.
- Cloudflare account on Workers Free and one D1 database; the free `workers.dev` domain is sufficient.
- Gemini API key for a model available on your free tier.
- Telegram bot created using BotFather and a private chat with it.
- LinkedIn developer application with **Share on LinkedIn** (`w_member_social`) and **Sign In with LinkedIn using OpenID Connect** (`openid profile`) access. LinkedIn app setup may require an associated, verified LinkedIn Page even though this system posts as a person. Confirm product access in your developer portal. This code cannot bypass product approval or missing scopes.

## 1 Install and validate

From the repository root:

```bash
cd tools/linkedin-ai
npm ci
npm run check
npx wrangler deploy --dry-run
cp .env.example .env
```

The tests use Node's real SQLite engine with a small D1 adapter and mocked provider HTTP calls. They exercise state transitions and transactions; they are not live-provider acceptance tests. `.env`, `.dev.vars`, `node_modules` and local Wrangler state are ignored by Git. Never put real credentials in `wrangler.toml` or commit them.

## 2 Create D1

```bash
npx wrangler login
npx wrangler d1 create linkedin-ai
```

Copy the returned database ID into `wrangler.toml`. Set your numeric `TELEGRAM_CHAT_ID` and comma-separated `AUTHORIZED_TELEGRAM_USER_IDS` there. This application intentionally requires a private chat; for a personal bot, the chat ID and user ID are normally the same.

To discover IDs, start your bot in Telegram, then call the official Bot API `getUpdates` before registering the webhook. Read `message.from.id` and `message.chat.id`; do not use a Telegram username as an ID. The following runs locally without printing the token:

```bash
# First set TELEGRAM_BOT_TOKEN in .env and send /start to your bot.
node --env-file=.env --input-type=module <<'JS'
const r = await fetch(`https://api.telegram.org/bot${process.env.TELEGRAM_BOT_TOKEN}/getUpdates`);
const d = await r.json();
for (const u of d.result ?? []) {
  if (u.message) console.log({userId:u.message.from?.id,chatId:u.message.chat.id,type:u.message.chat.type});
}
JS
```

Apply the schema:

```bash
npm run db:local
npm run db:remote
```

Tables include posts, categories, immutable content versions, approval history, schedules, publishing logs, settings, jobs, webhook deduplication, reply sessions and rate limits. Post statuses are `draft`, `pending_approval`, `approved`, `rejected`, `scheduled`, `published`, and `failed`. A skipped post uses `rejected` with a `skip` audit event; the daily uniqueness constraint prevents a replacement that day.

## 3 Configure Worker secrets and deploy in dry run

Generate two different random secrets, one for admin authentication and one for Telegram webhook authentication:

```bash
node -e 'console.log(require("node:crypto").randomBytes(32).toString("hex"))'
```

Run that command twice and save each value securely. Store secrets interactively:

```bash
npx wrangler secret put ADMIN_SECRET
npx wrangler secret put TELEGRAM_WEBHOOK_SECRET
npx wrangler secret put TELEGRAM_BOT_TOKEN
npx wrangler secret put GEMINI_API_KEY
npx wrangler secret put DRY_RUN
```

Enter `true` for `DRY_RUN`. A missing or unrecognized value also fails closed to dry run; only exact `false` enables live publishing. Secret creation may offer to create the Worker before its first deployment. Accept creation, then deploy the code:

```bash
npm run deploy
```

Copy its HTTPS URL to `WORKER_URL` in `.env`. Store the same admin/webhook/bot secrets in `.env` for local setup scripts. `DRY_RUN` is a **Cloudflare Secret**, not a `[vars]` entry, to allow OAuth credential rotation to force dry-run mode.

The default `GEMINI_MODEL` is `gemini-2.5-flash`; check current availability and your account's quotas in AI Studio. Change the model in `wrangler.toml` if necessary and redeploy. Gemini has no paid fallback in this application. API requests use the key header rather than a URL query parameter.

## 4 Register Telegram

```bash
npm run webhook
```

This registers `/telegram/webhook`, a secret header, and only `message`/`callback_query` update types. It preserves pending updates. Send `/start` again. Cron will deliver the help message shortly. Use `/latest` to recover the latest draft if a notification was lost.

The seven actions work as follows:

| Action | Result |
| --- | --- |
| Approve and Publish | Approves the exact post/version in the current mode and queues publishing |
| Reject | Rejects a pending/approved/scheduled post if a publish request has not started |
| Regenerate | Generates a new version of a pending draft in the same category |
| Edit Content | Prompts for the complete replacement text; reply to that exact prompt within 30 minutes |
| Preview | Sends the current text and status with no publishing |
| Schedule for Later | Prompts for `YYYY-MM-DD HH:mm` in Asia/Kolkata; creates a new pending version |
| Skip Today's Post | Rejects that daily post and prevents replacement by another daily trigger |

After scheduling, the approval button reads **Approve Scheduled Post**. Choosing a time alone is not approval. Editing clears a previous schedule. Any edit or regeneration requires a new approval. Old buttons and stale replies fail safely. To change an approved post, use Edit Content or Schedule for Later before publishing starts. Already published or in-flight posts cannot be changed by this bot.

## 5 Set up LinkedIn OAuth

In the LinkedIn developer portal, enable the products above and register this exact HTTPS redirect URI:

```text
https://YOUR-WORKER.workers.dev/oauth/callback
```

Put `LINKEDIN_CLIENT_ID`, `LINKEDIN_CLIENT_SECRET`, and that exact `LINKEDIN_REDIRECT_URI` in ignored `.env`. Then:

```bash
npm run oauth
```

The script prints the official LinkedIn consent URL, uses a cryptographically random OAuth state, and asks you to paste the full redirect URL. It verifies the state and redirect origin/path, exchanges the code, and retrieves the authenticated member's identity through `/v2/userinfo`. Confirm `STORE` to send `LINKEDIN_ACCESS_TOKEN`, `LINKEDIN_PERSON_URN`, and `LINKEDIN_TOKEN_EXPIRES_AT` directly to Cloudflare Secrets through Wrangler stdin. It does not print or persist the access token locally.

Every credential rotation first sets `DRY_RUN=true`. The client secret stays in the local ignored setup environment; the Worker does not need it. Keep the redirect URL private because it contains a short-lived code. Do not enable request-URL logging for the OAuth callback. Built-in Worker observability is disabled in this configuration.

Token warnings arrive daily starting seven days before expiry, and continue if expired. Run OAuth again to renew. Ordinary self-service LinkedIn apps should not assume refresh-token access. Reauthorization is the supported renewal flow.

`LINKEDIN_API_VERSION` is configurable (initially `202611`); review LinkedIn's supported versions periodically. A missing scope, unapproved product, or retired version will stop publishing and produce a safe error notice. There is no scraping or legacy browser fallback.

## 6 Configure GitHub Actions

The repository contains `.github/workflows/linkedin-daily.yml` and `linkedin-checks.yml`. If moving this project to its own repository, copy the workflows and update the checks workflow's working-directory and path filters.

Create these **GitHub repository Secrets**:

| Secret | Value |
| --- | --- |
| `LINKEDIN_WORKER_URL` | Worker HTTPS base URL |
| `LINKEDIN_ADMIN_SECRET` | Same value as Cloudflare `ADMIN_SECRET` |

No LinkedIn, Telegram, or Gemini credentials are needed in GitHub. The daily workflow only queues a draft. Enable Actions and commit the workflow to the default branch. Run **LinkedIn daily draft → Run workflow** for a test. GitHub scheduled workflows can run late; inactive public repositories can have scheduled workflows disabled. Check Actions if no draft arrives.

## 7 Acceptance test before live use

Keep `DRY_RUN=true`. Request a draft via GitHub or:

```bash
node --env-file=.env scripts/admin.mjs daily
node --env-file=.env scripts/admin.mjs status
```

Review the full draft in Telegram. Test Preview, Edit Content and an old approval button. Schedule a few minutes ahead and confirm nothing happens until you approve the new scheduled version. Then approve. Telegram should report **DRY RUN**; D1 should record a `dry_run` attempt and return the post to a new `pending_approval` version. No LinkedIn create-post request is made in dry-run mode. Gemini and Telegram still make real requests during this deployed test.

Only when you deliberately want live publishing:

```bash
npx wrangler secret put DRY_RUN
# Enter false interactively.
```

Use `/latest` and explicitly approve the current version. Approval granted under dry run cannot publish in live mode. On a confirmed LinkedIn `201` response with a post URN, Telegram receives the post URL. A missing receipt ID is treated as unknown, even if HTTP reports success.

## Content policy and duplication

The ten requested categories rotate by least-recent use. Gemini sees the supplied professional profile and the last 30 saved versions. Content must have 3–5 hashtags and be at most 3000 UTF-16 code units (a conservative count for emoji). Exact normalized hashes are checked against all saved versions; near-duplicate token overlap is checked against the recent window. Regeneration avoids prior versions, including rejected ones. Edits cannot exactly duplicate another stored post.

Generation instructions prohibit invented experiences, achievements, statistics and project results. The model is asked for timeless technical examples rather than unsupported latest news. **These checks cannot prove factual accuracy or semantic originality.** Telegram approval is the human review gate. The system only knows posts in its database; it does not scrape or automatically import your earlier LinkedIn history. To account for older posts, import their text into D1 history before use or extend the history importer with a separately authorized source.

## Failure recovery and operating procedures

```bash
node --env-file=.env scripts/admin.mjs status
npx wrangler d1 execute linkedin-ai --remote --command "SELECT id,kind,state,attempts,last_error FROM jobs WHERE state='dead'"
npx wrangler d1 execute linkedin-ai --remote --command "SELECT id,post_id,version,outcome,http_status FROM publishing_logs ORDER BY created_at DESC LIMIT 20"
```

Generation and Telegram delivery retry with exponential delay, up to four attempts. Dead generation/draft/notification jobs can be retried after fixing the cause:

```bash
node --env-file=.env scripts/admin.mjs retry-job JOB_ID
```

Publishing and approval-update jobs cannot be retried through that endpoint. For an expired-token approval that never reached LinkedIn, renew credentials, then edit/reschedule the draft and approve the new version. For a stale or invalid button/reply, use `/latest` and repeat the intended action.

LinkedIn creation requests are intentionally never blindly retried. A timeout, 5xx, missing receipt, or worker crash after the pre-send lock may mean the post already exists. The attempt becomes `unknown` and the post remains locked. Wait for the request to settle and inspect your profile manually. Do not interpret an initially missing post as immediate proof of failure.

After checking, reconcile with the exact post and attempt IDs from the notice/log:

```bash
# If the post exists, copy its real URN from its LinkedIn URL/receipt:
node --env-file=.env scripts/admin.mjs reconcile POST_ID ATTEMPT_ID published urn:li:share:123456789
# If you have confirmed it did not publish:
node --env-file=.env scripts/admin.mjs reconcile POST_ID ATTEMPT_ID not_published
```

The script requires typing `CONFIRM`. Confirming not published creates a new pending version; another Telegram approval is required to send it. Incorrect reconciliation can cause a duplicate, so this is an operator decision, not an automatic inference. Explicit 4xx failures also require fixing the cause and fresh approval. A crashed in-flight attempt is marked unknown after ten minutes.

Telegram notifications use an outbox. A crash after Telegram accepts a message but before D1 records completion can produce a duplicate notification; the post/version safeguards still prevent repeated publication. There is no end-to-end exactly-once guarantee across an external API and D1. The implementation chooses to stop on uncertainty.

For emergency pause, set `DRY_RUN=true` and disable the GitHub daily workflow. An already in-flight LinkedIn request cannot be recalled. To stop all processing, remove the Worker cron trigger as well. Use D1 export/Time Travel for backups according to your account's retention policy. Never restore an old database and resume publishing without reconciling later external posts; restoring removes deduplication evidence.

## Cost and limits

No paid service is required by the design. Use Workers Free, D1 Free, a free Gemini model/project, GitHub included Actions minutes, Telegram's standard Bot API, and the free `workers.dev` hostname. No domain, VM, paid queue, paid database or monitoring subscription is necessary.

Free tiers are limited, not guaranteed capacity. The minute cron runs about 1440 times/day; monitor CPU and D1 query metrics after deployment. Workers Free's CPU budget can be tight during content processing. Keep the history window and batch size small; if limits are hit, reduce work per tick before considering optional paid capacity. Gemini model availability and RPM/TPM/RPD quotas vary by account. Private GitHub repositories share included Actions minutes with other workflows; public repositories have different allowances. Do not enable paid billing simply to work around quota failures unless you choose to.

## Files

```text
src/core.ts          validation, time handling, safe errors
src/store.ts         D1 storage, idempotent daily requests, job claims
src/gemini.ts        content generation and duplicate checks
src/telegram.ts      authorization, buttons, approvals and replies
src/linkedin.ts      guarded publishing, dry run and reconciliation
src/jobs.ts          durable queue, scheduled publishing, expiry notices
src/index.ts         webhook/admin routes and cron entry point
migrations/          schema, indexes and transactional audit triggers
scripts/             OAuth, webhook registration and operator CLI
tests/               unit and SQLite integration tests with mocked HTTP
wrangler.toml        Worker, D1 and minute cron configuration
.env.example         setup environment template
```

## Official references

- [LinkedIn Posts API and version headers](https://learn.microsoft.com/en-us/linkedin/marketing/community-management/shares/posts-api)
- [LinkedIn authorization code flow](https://learn.microsoft.com/en-us/linkedin/shared/authentication/authorization-code-flow)
- [Share on LinkedIn permissions](https://learn.microsoft.com/en-us/linkedin/consumer/integrations/self-serve/share-on-linkedin)
- [Telegram Bot API and webhook secret tokens](https://core.telegram.org/bots/api#setwebhook)
- [D1 transactional batches](https://developers.cloudflare.com/d1/worker-api/d1-database/)
- [Cloudflare Workers pricing](https://developers.cloudflare.com/workers/platform/pricing/) and [D1 pricing](https://developers.cloudflare.com/d1/platform/pricing/)
- [Gemini pricing](https://ai.google.dev/gemini-api/docs/pricing) and [rate limits](https://ai.google.dev/gemini-api/docs/rate-limits)
- [GitHub scheduled workflow behavior](https://docs.github.com/en/actions/reference/workflows-and-actions/events-that-trigger-workflows#schedule)
