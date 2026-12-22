import { test } from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { initializeApp, deleteApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore } from 'firebase-admin/firestore';
import { removeAccount } from '../src/lib/accountDeletion.ts';

test('permanent account removal is restricted, resumable and preserves orders', {
  skip: process.env.FOODFLOW_ACCOUNT_TEST !== '1',
}, async t => {
  process.env.FIREBASE_AUTH_EMULATOR_HOST = '127.0.0.1:9099';
  process.env.FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080';
  const app = initializeApp({ projectId: 'demo-foodflow-admin' });
  const auth = getAuth(app);
  const db = getFirestore(app);
  t.after(async () => { await db.terminate(); await deleteApp(app); });

  async function create(admin = false) {
    const email = randomUUID()+'@example.invalid';
    const password = randomUUID();
    const {uid} = await auth.createUser({email,password});
    if (admin) await auth.setCustomUserClaims(uid,{admin:true});
    const result = await fetch('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=local',{
      method:'POST', headers:{'Content-Type':'application/json'},
      body:JSON.stringify({email,password,returnSecureToken:true}),
    });
    assert.equal(result.status,200);
    return {uid,email,token:(await result.json()).idToken};
  }
  const admin = await create(true);
  const buyer = await create();
  const owner = await create();
  const store = db.doc('businesses/'+owner.uid);
  const order = db.doc('orders/'+randomUUID());
  const customer = db.doc('customers/'+buyer.uid);
  const cart = db.doc('carts/'+buyer.uid);
  const profile = db.doc('businessOwners/'+owner.uid);
  const saved = {userId:buyer.uid,businessId:owner.uid,orderStatus:'accepted'};
  await order.set(saved);
  await store.set({ownerId:owner.uid,isOpen:true,status:'active'});
  await customer.set({role:'customer',email:buyer.email});
  await cart.set({items:[]});
  await profile.set({role:'business_owner',email:owner.email,businessId:owner.uid});
  const input = {uid:buyer.uid,role:'customer',confirmation:buyer.email};
  const remove = data => removeAccount(auth,db,admin.token,data);
  await assert.rejects(removeAccount(auth,db,buyer.token,input),{status:403});
  await assert.rejects(remove({...input,uid:admin.uid}),{status:403});
  const secondAdmin = await create(true);
  await assert.rejects(remove({...input,uid:secondAdmin.uid,confirmation:secondAdmin.email}),{status:403});
  await assert.rejects(remove({...input,confirmation:'wrong'}),{status:409});
  await assert.rejects(remove({...input,role:'business_owner',businessId:owner.uid}),{status:409});
  assert.equal((await customer.get()).exists,true);
  const failed = new Proxy(auth,{get(target,key) {
    if (key==='deleteUser') return async () => {throw new Error('interruption');};
    const value=target[key];
    return typeof value==='function'?value.bind(target):value;
  }});
  await assert.rejects(removeAccount(failed,db,admin.token,input),/interruption/);
  assert.equal((await customer.get()).get('deletionPending'),true);
  const access = await fetch('http://127.0.0.1:8080/v1/projects/demo-foodflow-admin/databases/(default)/documents/customers/'+buyer.uid,
    {headers:{Authorization:'Bearer '+buyer.token}});
  assert.equal(access.status,403);
  await remove(input);
  await remove(input);
  assert.equal((await customer.get()).exists,false);
  assert.equal((await cart.get()).exists,false);
  await assert.rejects(auth.getUser(buyer.uid),{code:'auth/user-not-found'});
  const business={uid:owner.uid,role:'business_owner',businessId:owner.uid,confirmation:owner.email};
  await assert.rejects(remove({...business,businessId:buyer.uid}),{status:409});
  assert.equal((await store.get()).get('isOpen'),true);
  await remove(business);
  await assert.rejects(auth.getUser(owner.uid),{code:'auth/user-not-found'});
  assert.equal((await profile.get()).exists,false);
  assert.equal((await store.get()).get('isOpen'),false);
  assert.equal((await store.get()).get('status'),'closed');
  assert.deepEqual((await order.get()).data(),saved);
});
