const { WORKER_URL, TELEGRAM_BOT_TOKEN, TELEGRAM_WEBHOOK_SECRET } = process.env;
try {
  if (!WORKER_URL?.startsWith('https://') || !TELEGRAM_BOT_TOKEN || !/^[A-Za-z0-9_-]{32,256}$/.test(TELEGRAM_WEBHOOK_SECRET ?? '')) throw new Error('configuration');
  const url = new URL('/telegram/webhook', WORKER_URL);
  const response = await fetch(`https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/setWebhook`, {
    method:'POST',headers:{'Content-Type':'application/json'},
    body:JSON.stringify({url:url.href,secret_token:TELEGRAM_WEBHOOK_SECRET,allowed_updates:['message','callback_query'],drop_pending_updates:false,max_connections:1}),
    signal:AbortSignal.timeout(20000)
  });
  const data = await response.json();
  if (!response.ok || !data.ok) throw new Error('provider');
  console.log('Telegram webhook registered. Existing pending updates were preserved.');
} catch { console.error('Webhook setup failed. Check WORKER_URL, bot token and a 32–256 character webhook secret. Provider responses are intentionally not logged.'); process.exitCode=1; }
