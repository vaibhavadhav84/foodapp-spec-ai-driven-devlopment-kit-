import type { Auth } from 'firebase-admin/auth';
import { FieldValue, type Firestore } from 'firebase-admin/firestore';

export class AccountError extends Error {
  status: number;
  constructor(status: number, message: string) {
    super(message);
    this.status = status;
  }
}

function conflict(): never {
  throw new AccountError(409, 'Account details changed. Refresh the directory and verify the selected account.');
}

export async function removeAccount(auth: Auth, db: Firestore, token: string, input: unknown) {
  const actor = await auth.verifyIdToken(token, true).catch((error) => {
    if (error.code?.startsWith('auth/') && error.code !== 'auth/internal-error') {
      throw new AccountError(401, 'Sign in again to continue.');
    }
    throw error;
  });
  if (actor.admin !== true || (await auth.getUser(actor.uid)).customClaims?.admin !== true) {
    throw new AccountError(403, 'Administrator access required.');
  }
  const { uid, role, confirmation, businessId } = (input ?? {}) as Record<string, unknown>;
  const validId = (id: unknown): id is string =>
    typeof id === 'string' && /^[a-zA-Z0-9_-]{1,128}$/.test(id);
  if (!validId(uid) || (role !== 'customer' && role !== 'business_owner') ||
      typeof confirmation !== 'string' || !confirmation.trim() ||
      (role === 'business_owner' && !validId(businessId))) {
    throw new AccountError(400, 'Select a valid account and enter its email.');
  }
  if (uid === actor.uid) throw new AccountError(403, 'You cannot delete your own account.');
  const owner = role === 'business_owner';
  const profile = db.collection(owner ? 'businessOwners' : 'customers').doc(uid);
  const other = db.collection(owner ? 'customers' : 'businessOwners').doc(uid);
  const audit = db.collection('accountDeletions').doc(uid);
  const store = owner ? db.collection('businesses').doc(String(businessId)) : null;
  const target = await auth.getUser(uid).catch(error => {
    if (error.code === 'auth/user-not-found') return null;
    throw error;
  });
  if (target?.customClaims?.admin === true) throw new AccountError(403, 'Administrator accounts are protected.');
  if (target && target.email !== confirmation) conflict();

  // Keep the profile available to admins for retry until Auth confirms deletion.
  const complete = await db.runTransaction(async tx => {
    const [row, conflicting, marker] = await tx.getAll(profile, other, audit);
    if (conflicting.exists) conflict();
    if (marker.exists && marker.get('role') !== role) conflict();
    if (!row.exists && marker.get('state') === 'complete' && !target) return true;
    if (!row.exists || row.get('role') !== role || row.get('email') !== confirmation ||
        (!target && marker.get('state') !== 'pending')) conflict();
    if (marker.exists && marker.get('state') !== 'pending') conflict();
    if (store) {
      if (row.get('businessId') !== businessId) conflict();
      const linked = await tx.get(store);
      if (!linked.exists || linked.get('ownerId') !== uid) conflict();
      tx.update(store, { status: 'closed', isOpen: false, updatedAt: FieldValue.serverTimestamp() });
    }
    if (!marker.exists) {
      tx.create(audit, { role, state: 'pending', requestedBy: actor.uid, requestedAt: FieldValue.serverTimestamp() });
      tx.update(profile, { deletionPending: true });
    }
    return false;
  });
  if (complete) return;
  if (target) {
    await auth.deleteUser(uid).catch(error => {
      if (error.code !== 'auth/user-not-found') throw error;
    });
  }
  await db.runTransaction(async tx => {
    const marker = await tx.get(audit);
    if (marker.get('state') === 'complete') return;
    if (marker.get('state') !== 'pending') conflict();
    tx.delete(profile);
    if (!owner) tx.delete(db.collection('carts').doc(uid));
    tx.update(audit, { state: 'complete', completedBy: actor.uid, completedAt: FieldValue.serverTimestamp() });
  });
}
