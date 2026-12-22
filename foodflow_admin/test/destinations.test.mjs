import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { verify } from '../../scripts/verify-firebase.mjs';

function fixture() {
  const data = JSON.parse(readFileSync(new URL('../../config/firebase/inventory.example.json',import.meta.url)));
  Object.assign(data,{environment:'local',projectId:'demo-foodflow',projectNumber:'123456',
    authDomain:'demo-foodflow.firebaseapp.com',revision:'1',rulesRevision:'1',indexRevision:'1',emulators:true});
  let index = 1;
  for (const [name,row] of Object.entries(data.apps)) {
    row.appId = '1:123456:'+name.split('-')[1]+':abc'+index++;
    row.apiKey = 'offline-test';
  }
  data.apps['admin-web'].identity='http://localhost:3000';
  return data;
}

test('accept matching registrations and reject altered candidates',()=>{
  const approved = fixture();
  verify(approved,structuredClone(approved),'local');
  for(const change of [
    x=>delete x.apps['business-ios'], x=>x.projectId='other',
    x=>x.apps['customer-ios'].apiKey='wrong', x=>x.authDomain='other',
    x=>x.authEmulator=true, x=>x.apps['admin-web'].identity='https://other.example'
  ]) {
    const input=fixture();
    change(input);
    assert.throws(()=>verify(approved,input,'local'));
  }
  assert.throws(()=>verify(approved,approved,'production'));
});

test('invalid inventories fail even when copied into both inputs',()=>{
  for(const change of [
    x=>x.apps['customer-ios'].appId=x.apps['business-ios'].appId,
    x=>x.environment='production', x=>x.emulators=false,
    x=>x.firestoreEmulator=true,x=>x.projectNumber='99',x=>x.apps['customer-ios'].apiKey=''
  ]) {
    const data=fixture();
    change(data);
    assert.throws(()=>verify(data,data,data.environment));
  }
});

test('native checks match the generated options and platform registration', async t => {
  const {mkdtempSync, mkdirSync, cpSync, writeFileSync, rmSync} = await import('node:fs');
  const {tmpdir} = await import('node:os');
  const {join} = await import('node:path');
  const {execFileSync} = await import('node:child_process');
  const root=mkdtempSync(join(tmpdir(),'foodflow-check-'));
  t.after(()=>rmSync(root,{recursive:true,force:true}));
  const data=fixture();
  const write=(path,value)=>writeFileSync(join(root,path),JSON.stringify(value));
  mkdirSync(join(root,'config/firebase/local'),{recursive:true});
  mkdirSync(join(root,'scripts'));
  for (const path of ['scripts/verify-firebase.mjs','config/firebase/inventory.schema.json'])
    cpSync(new URL('../../'+path,import.meta.url),join(root,path));
  for(const kind of ['approved','build'])write('config/firebase/local/local.'+kind+'.json',data);
  const run=(defines,...args)=>execFileSync(process.execPath,[join(root,'scripts/verify-firebase.mjs'),...args],
    {env:{FOODFLOW_ENV:'local',DART_DEFINES:defines},encoding:'utf8',stdio:'pipe'});
  for(const role of ['customer','business']){
    const app='foodflow_'+role+'/android/app';
    mkdirSync(join(root,app,'src'),{recursive:true});
    const row=data.apps[role+'-android'];
    write(app+'/google-services.json',{
      project_info:{project_id:data.projectId,project_number:data.projectNumber},
      client:[{client_info:{android_client_info:{package_name:row.identity},mobilesdk_app_id:row.appId},
        api_key:[{current_key:row.apiKey}]}]
    });
    for(const platform of ['android','ios']){
      const target=role+'-'+platform;
      const identity=data.apps[target].identity;
      const {FOODFLOW_CONFIG}=JSON.parse(run('','defines',target));
      const encoded=Buffer.from('FOODFLOW_CONFIG='+FOODFLOW_CONFIG).toString('base64');
      run(encoded,'native',target,identity);
      assert.throws(()=>run(encoded,'native',target,'wrong'));
      assert.throws(()=>run('','native',target,identity));
    }
  }
});
