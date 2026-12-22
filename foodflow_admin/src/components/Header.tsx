'use client';

import { auth } from '@/lib/firebase';

export function Header() {

  return (
    <header className="top-header">
      <strong>FoodFlow administration</strong>
      <span>{auth.currentUser?.email}</span>
    </header>
  );
}
