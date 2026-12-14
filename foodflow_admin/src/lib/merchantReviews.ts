'use client';

import { useEffect, useState } from 'react';
import { collection, doc, getDocFromServer, onSnapshot, runTransaction, serverTimestamp, Timestamp } from 'firebase/firestore';
import { auth, db } from './firebase';
import type { BusinessStatus, BusinessType } from '@/types';

export interface Merchant {
  id: string;
  name: string;
  businessType?: BusinessType;
  status?: BusinessStatus;
  ownerId: string;
  address: string;
  phone: string;
}

export type Decision = { status: 'active'; commissionRate: number } | { status: 'rejected'; rejectionReason: string };

export function useMerchants() {
  const [merchants, setMerchants] = useState<Merchant[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [revision, setRevision] = useState(0);

  useEffect(() => {
    setLoading(true);
    setError('');
    return onSnapshot(collection(db, 'businesses'), { includeMetadataChanges: true }, snapshot => {
      if (snapshot.metadata.fromCache || snapshot.metadata.hasPendingWrites) return;
      const rows = snapshot.docs.map(record => {
        const data = record.data();
        const address = data.address ?? {};
        return {
          id: record.id, name: data.name || 'Name unavailable', businessType: data.businessType,
          status: data.status, ownerId: data.ownerId || '', phone: data.phone || '',
          address: [address.street, address.city, address.state, address.pincode].filter(Boolean).join(', '),
        } satisfies Merchant;
      });
      rows.sort((a, b) => Number(b.status === 'pending') - Number(a.status === 'pending') || a.name.localeCompare(b.name));
      setMerchants(rows);
      setLoading(false);
    }, () => {
      setMerchants([]);
      setLoading(false);
      setError('Unable to load stores. Check your access and connection.');
    });
  }, [revision]);
  return { merchants, loading, error, retry: () => setRevision(value => value + 1) };
}

export async function loadReview(merchant: Pick<Merchant, 'id' | 'ownerId' | 'phone'>) {
  const [profile, review] = await Promise.all([
    merchant.ownerId ? getDocFromServer(doc(db, 'users', merchant.ownerId)) : undefined,
    getDocFromServer(doc(db, 'merchantReviews', merchant.id)),
  ]);
  const data = review.data();
  return {
    name: String(profile?.data()?.name || 'Unavailable'),
    email: String(profile?.data()?.email || 'Unavailable'),
    phone: String(profile?.data()?.phone || merchant.phone || 'Unavailable'),
    reviewedBy: data?.reviewedBy as string | undefined,
    reviewedAt: data?.reviewedAt instanceof Timestamp ? data.reviewedAt.toDate().toLocaleString() : undefined,
    commissionRate: data?.commissionRate as number | undefined,
    rejectionReason: data?.rejectionReason as string | undefined,
  };
}

export async function decideMerchant(id: string, decision: Decision) {
  const user = auth.currentUser;
  if (!user) throw new Error('Sign in again before reviewing.');
  if (decision.status === 'active' && (!Number.isInteger(decision.commissionRate * 2) || decision.commissionRate < 0 || decision.commissionRate > 30)) {
    throw new Error('Enter a rate from 0% to 30% in steps of 0.5%.');
  }
  if (decision.status === 'rejected' && !decision.rejectionReason.trim()) throw new Error('Enter a rejection reason.');
  const store = doc(db, 'businesses', id);
  const review = doc(db, 'merchantReviews', id);
  await runTransaction(db, async transaction => {
    const current = await transaction.get(store);
    if (!current.exists()) throw new Error('This application is no longer available.');
    if (current.get('status') !== 'pending') throw new Error('This application has already been decided. Its saved outcome is shown when the queue refreshes.');
    const terms = decision.status === 'active'
      ? { commissionRate: decision.commissionRate }
      : { rejectionReason: decision.rejectionReason.trim() };
    transaction.set(review, {
      ...terms, ownerId: current.get('ownerId') || '', status: decision.status,
      reviewedBy: user.uid, reviewedAt: serverTimestamp(),
    });
    transaction.update(store, { status: decision.status, updatedAt: serverTimestamp() });
  });
}
