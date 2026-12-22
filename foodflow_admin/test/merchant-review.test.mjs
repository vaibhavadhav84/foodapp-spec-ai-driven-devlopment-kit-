import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import test from 'node:test';
import { deleteApp, initializeApp } from 'firebase/app';
import { saveMerchantDecision } from '../src/lib/saveMerchantDecision.ts';
import { connectFirestoreEmulator as connectWeb, getFirestore as webStore } from 'firebase/firestore';
import {
  collection, connectFirestoreEmulator, doc, getDoc, getDocs, getFirestore, setLogLevel,
  query, runTransaction, serverTimestamp, setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore/lite';

// Denied reads and writes are expected assertions in this suite.
setLogLevel('silent');
const projectId = 'demo-foodflow-review';
const port = Number(process.env.FOODFLOW_EMULATOR_PORT ?? 18785);
const prefix = randomUUID();
const clients = [];

function session(label, admin = false) {
  const uid = prefix + label;
  const app = initializeApp({ projectId, apiKey: 'emulator' }, uid);
  clients.push(app);
  const db = getFirestore(app);
  connectFirestoreEmulator(db, '127.0.0.1', port, { mockUserToken: { sub: uid, admin } });
  const web = webStore(app);
  connectWeb(web, '127.0.0.1', port, { mockUserToken: { sub: uid, admin } });
  return { uid, db, web };
}

async function apply(owner) {
  const profile = doc(owner.db, 'businessOwners', owner.uid);
  const business = doc(owner.db, 'businesses', owner.uid);
  return runTransaction(owner.db, async tx => {
    const existing = await tx.get(profile);
    if (existing.exists()) return existing.data().businessId;
    tx.set(profile, {
      role: 'business_owner', businessId: owner.uid, name: 'Alex',
      phone: '5550100', email: 'alex@example.invalid',
    });
    tx.set(business, {
      ownerId: owner.uid, name: 'Corner Cafe', businessType: 'cafe',
      isOpen: false, status: 'pending', phone: '', createdAt: serverTimestamp(),
    });
    return owner.uid;
  });
}

function decision(admin, storeId, status, terms) {
  const store = doc(admin.db, 'businesses', storeId);
  return runTransaction(admin.db, async tx => {
    const existing = await tx.get(store);
    if (existing.data().status !== 'pending') return false;
    tx.update(store, { status, updatedAt: serverTimestamp() });
    tx.set(doc(admin.db, 'merchantReviews', storeId), {
      ownerId: existing.data().ownerId ?? '', reviewedBy: admin.uid, reviewedAt: serverTimestamp(), status, ...terms,
    });
    return true;
  });
}

// Seed historical shapes only via the local emulator's fixture identity.
async function legacyRecord(path, fields) {
  const response = await fetch(
    'http://127.0.0.1:' + port + '/v1/projects/' + projectId + '/databases/(default)/documents/' + path,
    { method: 'PATCH', headers: { Authorization: 'Bearer owner', 'Content-Type': 'application/json' },
      body: JSON.stringify({ fields: Object.fromEntries(Object.entries(fields).map(([key, value]) =>
        [key, typeof value === 'boolean' ? { booleanValue: value } : { stringValue: value }])) }) },
  );
  assert.equal(response.ok, true, await response.text());
}

function denied(operation) {
  return assert.rejects(operation, error => error.code === 'permission-denied');
}

test('merchant applications, review decisions and customer visibility', async t => {
  t.after(() => Promise.all(clients.map(app => deleteApp(app))));
  const merchant = session('merchant');
  const other = session('other');
  const customer = session('customer');
  const reviewer = session('admin', true);
  const colleague = session('colleague', true);
  const store = (actor, id) => doc(actor.db, 'businesses', id);
  const review = (actor, id) => doc(actor.db, 'merchantReviews', id);
  const productId = prefix + '-product';
  const product = actor => doc(actor.db, 'products', productId);
  const queryProducts = actor => getDocs(query(collection(actor.db, 'products'),
    where('businessId', '==', merchant.uid), where('isAvailable', '==', true)));

  await t.test('submission survives retry and is private while pending', async () => {
    assert.equal(await apply(merchant), merchant.uid);
    assert.equal(await apply(merchant), merchant.uid);
    assert.equal((await getDoc(store(merchant, merchant.uid))).data().status, 'pending');
    assert.equal((await getDoc(doc(reviewer.db, 'businessOwners', merchant.uid))).data().name, 'Alex');
    const pending = await getDocs(query(collection(reviewer.db, 'businesses'), where('status', '==', 'pending')));
    assert.equal(pending.docs.filter(d => d.id === merchant.uid).length, 1);
    await legacyRecord('products/' + productId, { businessId: merchant.uid, isAvailable: true });
    await denied(getDoc(store(customer, merchant.uid)));
    await denied(getDoc(doc(other.db, 'businessOwners', merchant.uid)));
    await denied(updateDoc(doc(merchant.db, 'businessOwners', merchant.uid), { role: 'admin' }));
    await denied(updateDoc(store(merchant, merchant.uid), { isOpen: true }));
    await denied(updateDoc(store(reviewer, merchant.uid), { status: 'active' }));
    await denied(setDoc(doc(merchant.db, 'products', prefix + '-early'), {
      businessId: merchant.uid, isAvailable: true,
    }));
    const visible = await getDocs(query(collection(customer.db, 'businesses'), where('status', '==', 'active')));
    assert.ok(!visible.docs.some(entry => entry.id === merchant.uid));
    await denied(getDoc(product(customer)));
    await denied(queryProducts(customer));
    await denied(setDoc(doc(customer.db, 'orders', prefix + '-pending-store'), {
      userId: customer.uid, businessId: merchant.uid, orderStatus: 'pending', paymentStatus: 'pending',
    }));
  });

  await t.test('private profiles are exclusive and cannot grant another role', async () => {
    const profile = doc(customer.db, 'customers', customer.uid);
    await setDoc(profile, {role:'customer', name:'Buyer'});
    await updateDoc(profile, {name:'New name'});
    await denied(updateDoc(profile, {role:'business_owner'}));
    await denied(setDoc(doc(customer.db, 'users', customer.uid), {role:'admin'}));
    await denied(getDoc(doc(merchant.db, 'customers', customer.uid)));
    await denied(getDoc(doc(customer.db, 'businessOwners', merchant.uid)));
    await denied(setDoc(doc(merchant.db, 'customers', merchant.uid), {role:'customer'}));
    await denied(setDoc(doc(merchant.db, 'carts', merchant.uid), {items:[]}));
    await denied(apply(customer));
    const dual = session('dual');
    const batch = writeBatch(dual.db);
    batch.set(doc(dual.db, 'customers', dual.uid), {role: 'customer'});
    batch.set(doc(dual.db, 'businessOwners', dual.uid), {
      role:'business_owner', businessId:dual.uid, name:'Test', phone:'555', email:'test@example.invalid',
    });
    batch.set(store(dual, dual.uid), {
      ownerId:dual.uid, status:'pending', isOpen:false, name:'Test', businessType:'cafe',
    });
    await denied(batch.commit());
    assert.equal((await getDoc(doc(dual.db,'customers',dual.uid))).exists(),false);
    const legacy = session('unmigrated');
    await legacyRecord('users/'+legacy.uid,{role:'business_owner'});
    await denied(setDoc(doc(legacy.db,'customers',legacy.uid),{role:'customer'}));
    await denied(setDoc(doc(other.db, 'customers', other.uid), {role:'customer',admin:true}));
    await denied(setDoc(doc(other.db, 'businessOwners', other.uid), {role:'business_owner', businessId:other.uid}));
    await denied(updateDoc(doc(merchant.db,'businessOwners',merchant.uid),{businessId:other.uid}));
    await denied(getDoc(doc(reviewer.db,'users',merchant.uid)));
  });

  await t.test('approval is atomic and the first decision survives concurrent reviews', async () => {
    const outcomes = await Promise.all([
      saveMerchantDecision(reviewer.web, reviewer.uid, merchant.uid, { status: 'active', commissionRate: 5 }),
      saveMerchantDecision(colleague.web, colleague.uid, merchant.uid, { status: 'active', commissionRate: 7.5 }),
    ]);
    assert.deepEqual([...outcomes].sort(), ['already-decided', 'saved']);
    const winner = outcomes[0] === 'saved' ? reviewer : colleague;
    const loser = winner === reviewer ? colleague : reviewer;
    const saved = (await getDoc(review(merchant, merchant.uid))).data();
    assert.equal(saved.reviewedBy, winner.uid);
    assert.equal(saved.commissionRate, winner === reviewer ? 5 : 7.5);
    assert.deepEqual((await getDoc(review(loser, merchant.uid))).data(), saved);
    await denied(updateDoc(review(winner, merchant.uid), { commissionRate: 7 }));
    assert.ok(saved.reviewedAt.toMillis() > 0);
    assert.equal((await getDoc(store(customer, merchant.uid))).data().isOpen, false);
    assert.ok((await queryProducts(customer)).docs.some(d => d.id === productId));
    await denied(getDoc(review(customer, merchant.uid)));
    assert.equal(await decision(colleague, merchant.uid, 'rejected', { rejectionReason: 'Closed' }), false);
  });

  await t.test('closed checkout preserves the cart and opening permits one unpaid order', async () => {
    const cart = doc(customer.db, 'carts', customer.uid);
    const orderId = prefix + '-approved-store';
    const order = doc(customer.db, 'orders', orderId);
    const items = [{ productId, quantity: 1 }];
    await setDoc(cart, { businessId: merchant.uid, items });
    function submit(paymentStatus) {
      const batch = writeBatch(customer.db);
      batch.set(order, {
        userId: customer.uid, businessId: merchant.uid, items,
        orderStatus: 'pending', paymentStatus, createdAt: serverTimestamp(),
      });
      batch.delete(cart);
      return batch.commit();
    }
    await denied(submit('pending'));
    assert.deepEqual((await getDoc(cart)).data().items, items);
    await denied(updateDoc(store(reviewer, merchant.uid), { isOpen: true }));
    await updateDoc(store(merchant, merchant.uid), { isOpen: true });
    await denied(setDoc(order, {
      userId: customer.uid, businessId: merchant.uid, items,
      orderStatus: 'pending', paymentStatus: 'pending',
    }));
    await denied(submit('paid'));
    await submit('pending');
    assert.equal((await getDoc(cart)).exists(), false);
    const replay = writeBatch(customer.db);
    replay.set(doc(customer.db, 'orders', prefix + '-retry'), {
      userId: customer.uid, businessId: merchant.uid, items,
      orderStatus: 'pending', paymentStatus: 'pending',
    });
    replay.delete(cart);
    await denied(replay.commit());
    const queue = await getDocs(query(collection(merchant.db, 'orders'), where('businessId', '==', merchant.uid)));
    assert.deepEqual(queue.docs.map(record => record.id), [orderId]);
    assert.equal(queue.docs[0].data().orderStatus, 'pending');
    assert.equal((await getDoc(order)).data().paymentStatus, 'pending');
    await denied(getDoc(doc(other.db, 'orders', orderId)));
    await denied(updateDoc(order, {orderStatus:'accepted'}));
    await denied(updateDoc(doc(reviewer.db,'orders',orderId), {orderStatus:'accepted'}));
    await denied(updateDoc(doc(merchant.db,'orders',orderId), {userId:merchant.uid}));
    await updateDoc(doc(merchant.db,'orders',orderId), {orderStatus:'accepted'});
    assert.equal((await getDoc(order)).data().orderStatus, 'accepted');
  });

  await t.test('only admins can list platform-wide directory and dashboard records', async () => {
    for (const source of ['orders', 'customers', 'businessOwners', 'products', 'businesses']) {
      const records = await getDocs(collection(reviewer.db, source));
      if (source === 'orders') assert.ok(records.docs.some(row => row.data().userId === customer.uid));
      for (const actor of [customer, merchant]) {
        await denied(getDocs(collection(actor.db, source)));
      }
    }
  });

  await t.test('suspension revokes access without changing the original review', async () => {
    const original = (await getDoc(review(reviewer, merchant.uid))).data();
    await updateDoc(store(reviewer, merchant.uid), { status: 'suspended', isOpen: false });
    await denied(getDoc(product(customer)));
    await denied(getDoc(store(customer, merchant.uid)));
    await denied(updateDoc(store(merchant, merchant.uid), { isOpen: true }));
    await denied(getDoc(doc(merchant.db, 'orders', prefix + '-approved-store')));
    assert.deepEqual((await getDoc(review(reviewer, merchant.uid))).data(), original);
    await denied(updateDoc(store(reviewer, merchant.uid), { status: 'active', isOpen: true }));
    await updateDoc(store(reviewer, merchant.uid), { status: 'active' });
    assert.equal((await getDoc(store(merchant, merchant.uid))).data().isOpen, false);
    await updateDoc(store(merchant, merchant.uid), { isOpen: true });
  });

  await t.test('opposing decisions on the same application produce a single outcome', async () => {
    const applicant = session('conflict');
    await apply(applicant);
    const results = await Promise.all([
      saveMerchantDecision(reviewer.web, reviewer.uid, applicant.uid, { status: 'active', commissionRate: 0 }),
      saveMerchantDecision(colleague.web, colleague.uid, applicant.uid, {
        status: 'rejected', rejectionReason: 'Incomplete contact details',
      }),
    ]);
    assert.deepEqual([...results].sort(), ['already-decided', 'saved']);
    const saved = (await getDoc(review(applicant, applicant.uid))).data();
    const approved = results[0] === 'saved';
    assert.equal(saved.status, approved ? 'active' : 'rejected');
    assert.equal(saved.reviewedBy, approved ? reviewer.uid : colleague.uid);
    assert.equal((await getDoc(store(applicant, applicant.uid))).data().status, saved.status);
    assert.deepEqual((await getDoc(review(reviewer, applicant.uid))).data(), saved);
    assert.deepEqual((await getDoc(review(colleague, applicant.uid))).data(), saved);
  });

  await t.test('invalid terms leave an application pending and the owner can read a final rejection', async () => {
    await apply(other);
    await denied(decision(reviewer, other.uid, 'active', { commissionRate: 5.25 }));
    await denied(decision(reviewer, other.uid, 'rejected', { rejectionReason: '   ' }));
    await denied(decision(other, other.uid, 'active', { commissionRate: 5 }));
    assert.equal((await getDoc(store(other, other.uid))).data().status, 'pending');
    assert.equal(await saveMerchantDecision(reviewer.web, reviewer.uid, other.uid, {
      status: 'rejected', rejectionReason: '  Address confirmation needed  ',
    }), 'saved');
    assert.equal((await getDoc(review(other, other.uid))).data().rejectionReason, 'Address confirmation needed');
    await denied(getDoc(store(customer, other.uid)));
    await legacyRecord('products/' + prefix + '-rejected', { businessId: other.uid, isAvailable: true });
    await denied(getDoc(doc(customer.db, 'products', prefix + '-rejected')));
    await denied(getDoc(review(customer, other.uid)));
  });

  await t.test('legacy IDs and missing optional owner details remain reviewable', async () => {
    const id = prefix + '-legacy';
    await legacyRecord('businesses/' + id, { status: 'pending', name: 'Old listing', isOpen: false });
    assert.equal(await decision(reviewer, id, 'active', { commissionRate: 0 }), true);
    assert.equal((await getDoc(store(customer, id))).data().status, 'active');
    const oldStore = prefix + '-old';
    await legacyRecord('businesses/' + oldStore, { status: 'active', ownerId: other.uid });
    const oldCart = doc(customer.db, 'carts', customer.uid);
    await setDoc(oldCart, { businessId: oldStore, items: [{ productId }] });
    const checkout = writeBatch(customer.db);
    checkout.set(doc(customer.db, 'orders', prefix + '-missing-opening'), {
      userId: customer.uid, businessId: oldStore, orderStatus: 'pending', paymentStatus: 'pending',
    });
    checkout.delete(oldCart);
    await denied(checkout.commit());
    const suspended = prefix + '-suspended';
    await legacyRecord('businesses/' + suspended, { status: 'suspended', ownerId: merchant.uid });
    assert.equal((await getDoc(store(merchant, suspended))).data().status, 'suspended');
    await denied(getDoc(store(customer, suspended)));
  });
});

// Run explicitly with FOODFLOW_SINGLE_ORDER=1 and --test-name-pattern="one order across".
test('one order across Customer, Business and Admin', {
  skip: process.env.FOODFLOW_SINGLE_ORDER !== '1',
}, async t => {
  const { execFileSync } = await import('node:child_process');
  const { mkdtempSync, readFileSync, writeFileSync, rmSync } = await import('node:fs');
  const { tmpdir } = await import('node:os');
  const { join } = await import('node:path');
  const { readRow } = await import('../src/lib/live.ts');
  const dir = mkdtempSync(join(tmpdir(), 'foodflow-order-'));
  const file = join(dir, 'order.json');
  const apps = clients.length;
  t.after(async () => {
    rmSync(dir, {recursive: true, force: true});
    await Promise.all(clients.slice(apps).map(app => deleteApp(app)));
  });
  const buyer = session('one-buyer');
  const owner = session('one-owner');
  const admin = session('one-reviewer', true);
  function runMobile(role) {
    execFileSync('flutter', ['test','--no-pub','-r','expanded','test/flows/one_order.dart'], {
      cwd: new URL('../../foodflow_'+role+'/',import.meta.url), stdio:'inherit',
      env:{...process.env,BUYER_ID:buyer.uid,STORE_ID:owner.uid,ORDER_FILE:file},
    });
    return JSON.parse(readFileSync(file,'utf8'));
  }
  const {id,data} = runMobile('customer');
  await setDoc(doc(buyer.db,'customers',buyer.uid),{role:'customer'});
  await apply(owner);
  await saveMerchantDecision(admin.web,admin.uid,owner.uid,{status:'active',commissionRate:5});
  await updateDoc(doc(owner.db,'businesses',owner.uid),{isOpen:true});
  const cart = doc(buyer.db,'carts',buyer.uid);
  await setDoc(cart,{businessId:owner.uid,items:data.items});
  const ref = actor => doc(actor.db,'orders',id);
  const batch = writeBatch(buyer.db);
  batch.set(ref(buyer),{...data,createdAt:serverTimestamp(),updatedAt:serverTimestamp()});
  batch.delete(cart);
  await batch.commit();
  const saved = (await getDoc(ref(owner))).data();
  writeFileSync(file,JSON.stringify({id,data:{...saved,createdAt:saved.createdAt.toMillis(),updatedAt:saved.updatedAt.toMillis()}}));
  const changes = runMobile('business');
  assert.deepEqual(changes,{orderStatus:'accepted'});
  await updateDoc(ref(owner),{...changes,updatedAt:serverTimestamp()});
  const records = await getDocs(query(collection(admin.db,'orders'),where('userId','==',buyer.uid)));
  assert.deepEqual(records.docs.map(row=>row.id),[id]);
  const row = readRow('orders',id,records.docs[0].data());
  assert.equal(row.group,'accepted');
  assert.equal(row.number,data.orderNumber);
  assert.equal(row.amount,Math.round(data.total*100));
  assert.equal(row.store,owner.uid);
  const receipt = (await getDoc(ref(buyer))).data();
  assert.equal(receipt.orderStatus,'accepted');
  assert.equal(receipt.paymentStatus,'pending');
  console.log('One emulator order',row.number,'paisa',row.amount,'accepted, payment pending');
});
