'use client';

import { useEffect, useRef, useState } from 'react';
import { collection, doc, getDocFromServer, getDocsFromServer, limit, orderBy, query, where } from 'firebase/firestore';
import { auth, db } from '@/lib/firebase';
import { money, readRow, type Row } from '@/lib/live';

async function details(row: Row) {
  const owner = row.group === 'business_owner';
  const [store, orders] = await Promise.all([
    owner && row.store ? getDocFromServer(doc(db,'businesses',row.store)) : undefined,
    getDocsFromServer(query(collection(db,'orders'),
      where(owner ? 'businessId' : 'userId', '==', owner ? row.store : row.id),
      orderBy('createdAt','desc'), limit(5))),
  ]);
  if (owner && (!store?.exists() || store.get('ownerId') !== row.id)) throw new Error('Store mismatch');
  return {
    store: store ? String(store.get('name')) + ' · ' + String(store.get('status')) : '',
    orders: orders.docs.map(d => readRow('orders', d.id, d.data())),
  };
}

export function AccountDetails({row, close, deleted}: {row: Row; close: () => void; deleted: () => void}) {
  const ref = useRef<HTMLDialogElement>(null);
  const [data, setData] = useState<Awaited<ReturnType<typeof details>>>();
  const [error, setError] = useState('');
  const [confirming, setConfirming] = useState(false);
  const [email, setEmail] = useState('');
  const [busy, setBusy] = useState(false);
  useEffect(() => {
    const dialog = ref.current!;
    dialog.showModal();
    let active = true;
    details(row).then(value => { if (active) setData(value); })
      .catch(() => { if (active) setError('Could not verify linked records. Close and reopen to retry.'); });
    return () => { active = false; dialog.close(); };
  }, [row.id, row.store, row.group]);

  async function remove() {
    if (!row.email || email !== row.email || busy) return;
    setBusy(true);
    setError('');
    try {
      const token = await auth.currentUser?.getIdToken();
      if (!token) throw new Error();
      const result = await fetch('/api/accounts', {
        method: 'DELETE',
        headers: { Authorization: 'Bearer ' + token, 'Content-Type':'application/json' },
        body: JSON.stringify({uid:row.id, role:row.group, businessId:row.store, confirmation:email}),
      });
      const response = await result.json();
      if (result.ok && response.deleted) deleted();
      else setError(response.error || 'Refresh the directory to check the result.');
    } catch {
      setError('Connection interrupted. Refresh the directory before retrying.');
    } finally {
      setBusy(false);
    }
  }

  return <dialog ref={ref} className="review-dialog" aria-labelledby="account-title"
    onCancel={e => {e.preventDefault(); if (!busy) close();}}>
    <div className="review-heading">
      <h2 id="account-title">{row.name}</h2>
      <button className="btn btn-secondary btn-sm" disabled={busy} onClick={close}>Close</button>
    </div>
    <dl className="review-details">
      <dt>Role</dt><dd>{row.group === 'business_owner' ? 'Business owner' : 'Customer'}</dd>
      <dt>Email</dt><dd>{row.email || 'Unavailable'}</dd>
      <dt>Phone</dt><dd>{row.phone || 'Unavailable'}</dd>
      <dt>Account ID</dt><dd>{row.id}</dd>
      <dt>Registered</dt><dd>{row.date === null ? 'Unavailable' : new Date(row.date).toLocaleDateString('en-IN')}</dd>
      {row.store && <><dt>Store ID</dt><dd>{row.store}</dd></>}
      {data?.store && <><dt>Store</dt><dd>{data.store}</dd></>}
    </dl>
    {!data && !error && <p role="status">Loading related records…</p>}
    {data && <>
      <h3>Recent orders</h3>
      {data.orders.length === 0 && <p>No orders yet.</p>}
      {data.orders.map(order => <p key={order.id} style={{marginBlock:8}}>{order.number} · {order.group} · {money(order.amount)}</p>)}
      {!confirming ? <button className="btn btn-danger" style={{marginTop:20}}
        disabled={!row.email || row.id === auth.currentUser?.uid}
        onClick={() => setConfirming(true)}>{row.deletionPending ? 'Resume deletion' : 'Delete account'}</button> :
        <div className="review-form">
          <p>This permanently deletes the login and profile. {row.store ? 'The store will close. ' : 'The cart will be removed. '}Order history will remain. This cannot be undone.</p>
          <label>Type {row.email} to confirm
            <input value={email} disabled={busy} autoComplete="off" onChange={e => setEmail(e.target.value)} />
          </label>
          <button className="btn btn-danger" disabled={busy || email !== row.email} onClick={remove}>
            {busy ? 'Deleting…' : 'Permanently delete account'}
          </button>
          <button className="btn btn-secondary" disabled={busy} onClick={() => {setConfirming(false); setEmail('');}}>Cancel</button>
        </div>}
    </>}
    {error && <p role="alert">{error}</p>}
  </dialog>;
}
