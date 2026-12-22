'use client';

import { useEffect, useState } from 'react';
import { collection, doc, getDocFromServer, onSnapshot, Timestamp } from 'firebase/firestore';
import { auth, db } from './firebase';
import { saveMerchantDecision, type Decision } from './saveMerchantDecision';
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

export function useMerchants() {
  const [merchants, setMerchants] = useState<Merchant[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [revision, setRevision] = useState(0);

  useEffect(() => {
    setError('');
    // A local snapshot can arrive before the server has checked this session.
    // Hide it and give the observer time to reconnect before offering a retry.
    let timeout: ReturnType<typeof setTimeout> | undefined;
    function waitForServer() {
      if (timeout !== undefined) return;
      setMerchants([]);
      setLoading(true);
      timeout = setTimeout(() => {
        setLoading(false);
        setError('Unable to confirm current store status. Check your connection.');
      }, 10000);
    }
    waitForServer();
    const unsubscribe = onSnapshot(collection(db, 'businesses'), { includeMetadataChanges: true }, snapshot => {
      if (snapshot.metadata.fromCache) {
        waitForServer();
        return;
      }
      if (snapshot.metadata.hasPendingWrites) return;
      clearTimeout(timeout);
      timeout = undefined;
      setError('');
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
      clearTimeout(timeout);
      setMerchants([]);
      setLoading(false);
      setError('Unable to load stores. Check your access and connection.');
    });
    return () => {
      clearTimeout(timeout);
      unsubscribe();
    };
  }, [revision]);
  return { merchants, loading, error, retry: () => setRevision(value => value + 1) };
}

export async function loadReview(merchant: Pick<Merchant, 'id' | 'ownerId' | 'phone'>) {
  const [profile, review] = await Promise.all([
    merchant.ownerId ? getDocFromServer(doc(db, 'businessOwners', merchant.ownerId)) : undefined,
    getDocFromServer(doc(db, 'merchantReviews', merchant.id)),
  ]);
  const data = review.data();
  return {
    name: String(profile?.data()?.name || 'Unavailable'),
    email: String(profile?.data()?.email || 'Unavailable'),
    phone: String(profile?.data()?.phone || merchant.phone || 'Unavailable'),
    decision: data?.status as Decision['status'] | undefined,
    reviewedBy: data?.reviewedBy as string | undefined,
    reviewedAt: data?.reviewedAt instanceof Timestamp ? data.reviewedAt.toDate().toLocaleString() : undefined,
    commissionRate: data?.commissionRate as number | undefined,
    rejectionReason: data?.rejectionReason as string | undefined,
  };
}

export async function decideMerchant(id: string, decision: Decision): Promise<'saved' | 'already-decided'> {
  const user = auth.currentUser;
  if (!user) throw new Error('Sign in again before reviewing.');
  return saveMerchantDecision(db, user.uid, id, decision);
}
