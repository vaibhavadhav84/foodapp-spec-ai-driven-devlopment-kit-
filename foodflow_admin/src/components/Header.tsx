'use client';

import { usePathname } from 'next/navigation';
import { auth } from '@/lib/firebase';

export function Header() {
  const pathname = usePathname();
  const isPreview = ['/orders', '/users', '/menu', '/settings'].includes(pathname);

  return (
    <header className="top-header">
      <strong>{isPreview ? 'Demo preview' : 'Merchant administration'}</strong>
      <span>{auth.currentUser?.email}</span>
    </header>
  );
}
