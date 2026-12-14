import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import test from 'node:test';
import { deleteApp, initializeApp } from 'firebase/app';
import {
  collection, connectFirestoreEmulator, doc, getDoc, getDocs, getFirestore,
  query, runTransaction, serverTimestamp, setDoc, updateDoc, where, writeBatch,
} from 'firebase/firestore/lite';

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
  return { uid, db };
}

async function apply(owner) {
  const profile = doc(owner.db, 'users', owner.uid);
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
    assert.equal((await getDoc(doc(reviewer.db, 'users', merchant.uid))).data().name, 'Alex');
    const pending = await getDocs(query(collection(reviewer.db, 'businesses'), where('status', '==', 'pending')));
    assert.equal(pending.docs.filter(d => d.id === merchant.uid).length, 1);
    await legacyRecord('products/' + productId, { businessId: merchant.uid, isAvailable: true });
    await denied(getDoc(store(customer, merchant.uid)));
    await denied(getDoc(doc(other.db, 'users', merchant.uid)));
    await denied(getDoc(product(customer)));
    await denied(queryProducts(customer));
    await denied(setDoc(doc(customer.db, 'orders', prefix + '-pending-store'), {
      userId: customer.uid, businessId: merchant.uid, orderStatus: 'pending',
    }));
  });

  await t.test('approval is atomic and the first decision survives concurrent reviews', async () => {
    const results = await Promise.all([
      decision(reviewer, merchant.uid, 'active', { commissionRate: 5 }),
      decision(colleague, merchant.uid, 'active', { commissionRate: 7.5 }),
    ]);
    assert.equal(results.filter(Boolean).length, 1);
    const winner = results[0] ? reviewer : colleague;
    const saved = (await getDoc(review(merchant, merchant.uid))).data();
    assert.equal(saved.reviewedBy, winner.uid);
    assert.equal(saved.commissionRate, results[0] ? 5 : 7.5);
    assert.ok(saved.reviewedAt.toMillis() > 0);
    assert.equal((await getDoc(store(customer, merchant.uid))).data().isOpen, false);
    assert.ok((await queryProducts(customer)).docs.some(d => d.id === productId));
    await denied(getDoc(review(customer, merchant.uid)));
    assert.equal(await decision(colleague, merchant.uid, 'rejected', { rejectionReason: 'Closed' }), false);
    await updateDoc(store(merchant, merchant.uid), { isOpen: true });
    const batch = writeBatch(customer.db);
    batch.set(doc(customer.db, 'orders', prefix + '-approved-store'), {
      userId: customer.uid, businessId: merchant.uid, orderStatus: 'pending', paymentStatus: 'pending',
    });
    await batch.commit();
  });

  await t.test('invalid terms leave an application pending and the owner can read a final rejection', async () => {
    await apply(other);
    await denied(decision(reviewer, other.uid, 'active', { commissionRate: 5.25 }));
    await denied(decision(reviewer, other.uid, 'rejected', { rejectionReason: '   ' }));
    await denied(decision(other, other.uid, 'active', { commissionRate: 5 }));
    assert.equal((await getDoc(store(other, other.uid))).data().status, 'pending');
    assert.equal(await decision(reviewer, other.uid, 'rejected', { rejectionReason: 'Address confirmation needed' }), true);
    assert.equal((await getDoc(review(other, other.uid))).data().rejectionReason, 'Address confirmation needed');
    await denied(getDoc(store(customer, other.uid)));
    await denied(getDoc(review(customer, other.uid)));
  });

  await t.test('legacy IDs and missing optional owner details remain reviewable', async () => {
    const id = prefix + '-legacy';
    await legacyRecord('businesses/' + id, { status: 'pending', name: 'Old listing', isOpen: false });
    assert.equal(await decision(reviewer, id, 'active', { commissionRate: 0 }), true);
    assert.equal((await getDoc(store(customer, id))).data().status, 'active');
    const suspended = prefix + '-suspended';
    await legacyRecord('businesses/' + suspended, { status: 'suspended', ownerId: merchant.uid });
    assert.equal((await getDoc(store(merchant, suspended))).data().status, 'suspended');
    await denied(getDoc(store(customer, suspended)));
  });
});
