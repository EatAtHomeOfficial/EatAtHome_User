import { createInterface } from 'node:readline/promises';
const [command,...args]=process.argv.slice(2);
try {
  const {WORKER_URL,ADMIN_SECRET}=process.env;
  if(!WORKER_URL?.startsWith('https://') || !ADMIN_SECRET) throw new Error('missing_configuration');
  let path,body,method='POST';
  if(command==='daily') path='/admin/daily';
  else if(command==='status') {path='/admin/status';method='GET';}
  else if(command==='retry-job' && args.length===1) {path='/admin/retry-job';body={jobId:args[0]};}
  else if(command==='reconcile' && args.length>=3) {
    const [id,attempt,outcome,urn]=args;
    if(!['published','not_published'].includes(outcome)) throw new Error('invalid_outcome');
    const rl=createInterface({input:process.stdin,output:process.stdout});
    const confirmation=await rl.question(`After checking your LinkedIn profile, confirm post ${id}, attempt ${attempt} is ${outcome}. Type CONFIRM: `);rl.close();
    if(confirmation!=='CONFIRM') throw new Error('cancelled');
    path='/admin/reconcile';body={id,attempt,outcome,urn,confirmed:true};
  } else throw new Error('usage');
  const response=await fetch(new URL(path,WORKER_URL),{method,headers:{Authorization:`Bearer ${ADMIN_SECRET}`,'Content-Type':'application/json'},...(body?{body:JSON.stringify(body)}:{}),signal:AbortSignal.timeout(30000)});
  if(!response.ok) throw new Error(`http_${response.status}`);
  console.log(JSON.stringify(await response.json(),null,2));
} catch {
  console.error('Command failed. Usage: node --env-file=.env scripts/admin.mjs daily|status|retry-job JOB_ID|reconcile POST_ID ATTEMPT_ID published URN|reconcile POST_ID ATTEMPT_ID not_published. Check configuration and D1 status.');process.exitCode=1;
}
