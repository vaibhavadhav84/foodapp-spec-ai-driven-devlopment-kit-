import { readFileSync, realpathSync, existsSync, readdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { isDeepStrictEqual } from 'node:util';

const root = fileURLToPath(new URL('../', import.meta.url));
const read = name => JSON.parse(readFileSync(resolve(root,name),'utf8'));
const schema = read('config/firebase/inventory.schema.json');
function check(ok, field) {
  if (!ok) throw new Error('Firebase configuration blocked. Check '+field+' and rebuild.');
}

// Validate the subset of JSON Schema used by the inventory.
function validate(value, rule, path) {
  if (rule.const !== undefined) return check(value === rule.const,path);
  check(value !== null && typeof value === rule.type,path);
  if (rule.type === 'object') {
    check(isDeepStrictEqual(Object.keys(value).sort(), [...rule.required].sort()),path);
    for (const [key,child] of Object.entries(rule.properties)) validate(value[key],child,path+'.'+key);
  }
  if (rule.enum) check(rule.enum.includes(value),path);
  if (rule.pattern) check(new RegExp(rule.pattern).test(value),path);
}

export function verify(approved,input,environment) {
  validate(approved,schema,'inventory');
  check(isDeepStrictEqual(approved,input),'approved registration match');
  const {apps,projectId,projectNumber,emulators}=input;
  check(environment===input.environment,'environment');
  check(emulators===(environment==='local') && emulators===projectId.startsWith('demo-'),'emulator routing');
  check(/^[a-z][a-z0-9-]{4,28}[a-z0-9]$/.test(projectId),'project ID');
  check(/^[a-z0-9.-]+$/.test(input.authDomain),'Auth domain');
  const ids=new Set();
  for (const [key,row] of Object.entries(apps)) {
    check(row.appId.startsWith('1:'+projectNumber+':') && !ids.has(row.appId),key);
    ids.add(row.appId);
  }
  const origin=apps['admin-web'].identity;
  const url=new URL(origin);
  const loopback=['localhost','127.0.0.1','[::1]'].includes(url.hostname);
  check(url.origin===origin && (url.protocol==='https:' || loopback) &&
    (environment!=='production' || !loopback) && (!emulators || loopback),'web origin');
  return input;
}

export function loadInventory() {
  const env=process.env.FOODFLOW_ENV;
  check(schema.properties.environment.enum.includes(env),'FOODFLOW_ENV');
  for (const name of ['FIRESTORE_EMULATOR_HOST','FIREBASE_AUTH_EMULATOR_HOST','NEXT_PUBLIC_USE_FIREBASE_EMULATORS'])
    check(!process.env[name],'conflicting emulator flags');
  const base='config/firebase/local/'+env;
  check(existsSync(resolve(root,base+'.approved.json')) && existsSync(resolve(root,base+'.build.json')),'approved and build inventories');
  return verify(read(base+'.approved.json'),read(base+'.build.json'),env);
}

export function options(data,target) {
  const row=data.apps[target];
  check(row,'target');
  return {...row,projectId:data.projectId,messagingSenderId:data.projectNumber,
    authDomain:data.authDomain,environment:data.environment,emulators:data.emulators};
}

function native(data,target,identity,debug = false) {
  const [role,platform]=target.split('-');
  const expected=options(data,target);
  check(identity===expected.identity,'native identifier');
  const defines=(process.env.DART_DEFINES||'').split(',').map(v=>Buffer.from(v,'base64').toString())
    .filter(v=>v.startsWith('FOODFLOW_CONFIG='));
  const useAndroidResources = debug && platform === 'android' && data.environment === 'test' && defines.length === 0;
  if (!useAndroidResources) {
    check(defines.length===1,'Dart configuration');
    check(isDeepStrictEqual(JSON.parse(defines[0].slice('FOODFLOW_CONFIG='.length)),expected),'Dart options');
  }
  const dir='foodflow_'+role;
  if (platform==='android') {
    const app=dir+'/android/app';
    check(!readdirSync(resolve(root,app,'src'),{recursive:true}).some(f=>f.endsWith('google-services.json')),'Android overrides');
    const json=read(app+'/google-services.json');
    const client=json.client.find(c=>c.client_info.android_client_info.package_name===identity);
    check(json.project_info.project_id===data.projectId && json.project_info.project_number===data.projectNumber &&
      client?.client_info.mobilesdk_app_id===expected.appId && client.api_key[0]?.current_key===expected.apiKey,'Android registration');
  } else {
    check(platform==='ios' && !existsSync(resolve(root,dir,'ios/Runner/GoogleService-Info.plist')),'explicit iOS options without plist override');
  }
}

if (process.argv[1] && existsSync(process.argv[1]) && realpathSync(process.argv[1])===fileURLToPath(import.meta.url)) {
  try {
    const [mode,target,identity]=process.argv.slice(2);
    const debug = mode === 'android-debug';
    if (debug && process.env.FOODFLOW_ENV === undefined) process.env.FOODFLOW_ENV = 'test';
    const data=loadInventory();
    if (mode==='native' || debug) native(data,target,identity,debug);
    else if (mode==='web') console.log(JSON.stringify(options(data,'admin-web')));
    else if (mode==='defines') console.log(JSON.stringify({FOODFLOW_CONFIG:JSON.stringify(options(data,target))}));
    else check(!mode,'command');
  } catch (e) {
    console.error(e.message.startsWith('Firebase configuration blocked') ? e.message : 'Invalid Firebase input. Check registration files and rebuild.');
    process.exitCode=1;
  }
}
