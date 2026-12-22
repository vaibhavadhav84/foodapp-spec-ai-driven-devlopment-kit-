'use client';

import { useEffect, useState, type ReactNode } from 'react';
import { collection, onSnapshot } from 'firebase/firestore';
import { db } from '@/lib/firebase';
import { readRow, type Source, type Row } from '@/lib/live';

export function LiveRecords({ source, children }: { source: Source, children: (rows: Row[]) => ReactNode }) {
  const [rows, setRows] = useState<Row[] | null>(null);
  const [message, setMessage] = useState('');
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    const paths = source === 'users' ? ['customers', 'businessOwners'] : [source];
    const snapshots = new Map<string, Row[]>();
    let failed = false;
    setRows(null);
    const timeout = setTimeout(() => setMessage('Still waiting for the server.'), 10000);
    const stops = paths.map(path => onSnapshot(collection(db, path), { includeMetadataChanges: true }, snapshot => {
      if (failed) return;
      if (snapshot.metadata.fromCache || snapshot.metadata.hasPendingWrites) {
        snapshots.delete(path);
        setRows(null);
        setMessage('Waiting for current data. Cached results are hidden.');
        return;
      }
      snapshots.set(path, snapshot.docs.map(doc => readRow(source, doc.id, doc.data())));
      if (snapshots.size !== paths.length) return;
      clearTimeout(timeout);
      const next = Array.from(snapshots.values()).flat();
      if (source === 'orders') next.sort((a, b) => (b.date ?? -Infinity) - (a.date ?? -Infinity));
      else next.sort((a, b) => a.name.localeCompare(b.name));
      setMessage('');
      setRows(next);
    }, error => {
      failed = true;
      snapshots.clear();
      clearTimeout(timeout);
      setRows(null);
      setMessage(error.code === 'permission-denied' ? 'Access denied.' : 'Could not load records.');
    }));
    return () => { failed = true; clearTimeout(timeout); stops.forEach(stop => stop()); };
  }, [source, attempt]);

  if (message) return <p role="alert">{message} <button className="btn btn-secondary"
    onClick={() => { setMessage(''); setAttempt(n => n + 1); }}>Retry</button></p>;
  return rows ? children(rows) : <p role="status">Loading {source}…</p>;
}
