import { Suspense } from 'react';
import { Directory } from '@/components/Directory';

export default function Page() {
  return <Suspense fallback={<p>Loading…</p>}><Directory source="products" /></Suspense>;
}
