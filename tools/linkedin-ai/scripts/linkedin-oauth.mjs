import { randomBytes, timingSafeEqual } from 'node:crypto';
import { createInterface } from 'node:readline/promises';
import { stdin, stdout } from 'node:process';
import { spawnSync } from 'node:child_process';
const rl = createInterface({input:stdin,output:stdout});
try {
  const client = process.env.LINKEDIN_CLIENT_ID, secret = process.env.LINKEDIN_CLIENT_SECRET, redirect = process.env.LINKEDIN_REDIRECT_URI;
  if (!client || !secret || !redirect?.startsWith('https://')) throw new Error('configuration');
  const state = randomBytes(32).toString('hex');
  const auth = new URL('https://www.linkedin.com/oauth/v2/authorization');
  auth.search = new URLSearchParams({response_type:'code',client_id:client,redirect_uri:redirect,state,scope:'openid profile w_member_social'}).toString();
  console.log('Open this official LinkedIn consent URL in your browser:\n'+auth.href);
  const callback = new URL((await rl.question('Paste the full callback URL (it contains a short-lived code): ')).trim());
  const expected = new URL(redirect), received = callback.searchParams.get('state') ?? '';
  if (callback.origin !== expected.origin || callback.pathname !== expected.pathname || received.length !== state.length || !timingSafeEqual(Buffer.from(received),Buffer.from(state)) || callback.searchParams.has('error')) throw new Error('invalid_callback');
  const code = callback.searchParams.get('code'); if (!code) throw new Error('missing_code');
  const response = await fetch('https://www.linkedin.com/oauth/v2/accessToken',{
    method:'POST',headers:{'Content-Type':'application/x-www-form-urlencoded'},
    body:new URLSearchParams({grant_type:'authorization_code',code,redirect_uri:redirect,client_id:client,client_secret:secret}),signal:AbortSignal.timeout(20000)
  });
  const token = await response.json();
  if (!response.ok || typeof token.access_token !== 'string' || !Number.isFinite(token.expires_in) || token.expires_in<=0) throw new Error('token_exchange');
  const userResponse = await fetch('https://api.linkedin.com/v2/userinfo',{headers:{Authorization:`Bearer ${token.access_token}`},signal:AbortSignal.timeout(20000)});
  const user = await userResponse.json();
  if (!userResponse.ok || !/^[\w-]+$/.test(user.sub ?? '')) throw new Error('member_identity');
  const expires = new Date(Date.now()+token.expires_in*1000).toISOString();
  const confirmation = await rl.question(`Store credentials for ${user.name ?? 'this LinkedIn member'} in Cloudflare Worker secrets? Type STORE: `);
  if (confirmation !== 'STORE') throw new Error('cancelled');
  // Disable live mode before rotating credentials. Deployment config also defaults to dry run.
  for (const [key,value] of Object.entries({DRY_RUN:'true',LINKEDIN_PERSON_URN:`urn:li:person:${user.sub}`,LINKEDIN_TOKEN_EXPIRES_AT:expires,LINKEDIN_ACCESS_TOKEN:token.access_token})) {
    const result = spawnSync('npx',['--no-install','wrangler','secret','put',key],{input:value,encoding:'utf8',stdio:['pipe','ignore','ignore'],shell:false});
    if (result.status !== 0) throw new Error('secret_storage');
  }
  console.log(`Credentials stored. Token expires ${expires}. DRY_RUN is true. Review and explicitly enable live mode only after testing.`);
} catch { console.error('OAuth setup did not complete. Check app products, exact HTTPS redirect URI, consent, Cloudflare login and callback state. No credentials were logged.'); process.exitCode=1; }
finally { rl.close(); }
