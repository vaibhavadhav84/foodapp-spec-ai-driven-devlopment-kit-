'use client';

import { FoodFlowLogo } from './FoodFlowLogo';
import { onIdTokenChanged, signInWithEmailAndPassword, signOut } from 'firebase/auth';
import { useEffect, useState, type FormEvent, type ReactNode } from 'react';
import { auth, initializeServices } from '@/lib/firebase';

type Access = 'blocked' | 'loading' | 'signed-out' | 'denied' | 'authorized' | 'unavailable';

export function AdminAccess({ children }: { children: ReactNode }) {
  const [access, setAccess] = useState<Access>('loading');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const [reviewerId, setReviewerId] = useState('');

  useEffect(() => {
    try {
      initializeServices();
    } catch {
      setAccess('blocked');
      return;
    }
    let generation = 0;
    const unsubscribe = onIdTokenChanged(auth, async (user) => {
      const current = ++generation;
      setAccess('loading');
      setError('');
      if (!user) {
        setAccess('signed-out');
        return;
      }
      try {
        const { claims } = await user.getIdTokenResult();
        if (current !== generation) return;
        setReviewerId(user.uid);
        setAccess(claims.admin === true ? 'authorized' : 'denied');
      } catch {
        if (current === generation) setAccess('unavailable');
      }
    }, () => setAccess('unavailable'));
    return () => { generation++; unsubscribe(); };
  }, []);

  async function login(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const fields = new FormData(event.currentTarget);
    setError('');
    setBusy(true);
    try {
      await signInWithEmailAndPassword(auth, String(fields.get('email')).trim(), String(fields.get('password')));
    } catch {
      setError('Sign-in failed. Check your email, password and connection.');
    } finally {
      setBusy(false);
    }
  }

  if (access === 'authorized') return <div key={reviewerId}>{children}</div>;
  return (
    <main className="access-screen">
      <section className="card access-panel">
        <h1><FoodFlowLogo size={44} /> FoodFlow Admin</h1>
        {access === 'blocked' && <p role="alert">Firebase startup blocked. Check the approved origin and environment, then reload.</p>}
        {access === 'loading' && <p role="status">Checking your access…</p>}
        {access === 'signed-out' && (
          <form className="review-form" onSubmit={login}>
            <label>Email<input name="email" type="email" autoComplete="username" required /></label>
            <label>Password<input name="password" type="password" autoComplete="current-password" required /></label>
            {error && <p role="alert">{error}</p>}
            <button className="btn btn-primary" disabled={busy}>{busy ? 'Signing in…' : 'Sign in'}</button>
          </form>
        )}
        {(access === 'denied' || access === 'unavailable') && <>
          <p role="alert">{access === 'denied' ? 'This account does not have admin access.' : 'Unable to verify admin access. Check your connection and sign in again.'}</p>
          <button className="btn btn-secondary" onClick={() => signOut(auth)}>Sign out</button>
        </>}
      </section>
    </main>
  );
}
