'use client';

import Link from 'next/link';
import { signOut } from 'firebase/auth';
import { auth } from '@/lib/firebase';
import { usePathname } from 'next/navigation';
import {
  LayoutDashboard,
  Store,
  Receipt,
  Users,
  UtensilsCrossed,
  Settings,
  LogOut,
  TrendingUp,
} from 'lucide-react';

const navigationItems = [
  { name: 'Overview', href: '/', icon: LayoutDashboard },
  { name: 'Businesses', href: '/businesses', icon: Store },
  { name: 'Orders Feed', href: '/orders', icon: Receipt },
  { name: 'User Directory', href: '/users', icon: Users },
  { name: 'Menu & Dishes', href: '/menu', icon: UtensilsCrossed },
  { name: 'Platform Settings', href: '/settings', icon: Settings },
];

export function Sidebar() {
  const pathname = usePathname();

  return (
    <aside className="sidebar">
      {/* Brand Header */}
      <div className="sidebar-header">
        <div className="brand-logo-icon">
          <UtensilsCrossed size={22} />
        </div>
        <div>
          <div className="brand-title">
            FoodFlow <span className="brand-badge">Admin</span>
          </div>
          <p style={{ fontSize: '0.75rem', color: 'rgba(255,255,255,0.4)', marginTop: '2px' }}>
            Multi-Business Core
          </p>
        </div>
      </div>

      {/* Navigation */}
      <nav className="sidebar-nav">
        {navigationItems.map((item) => {
          const Icon = item.icon;
          const isActive =
            item.href === '/'
              ? pathname === '/'
              : pathname.startsWith(item.href);

          return (
            <Link
              key={item.name}
              href={item.href}
              className={`nav-link ${isActive ? 'active' : ''}`}
            >
              <Icon size={18} />
              <span>{item.name}</span>
            </Link>
          );
        })}
      </nav>

      <div className="sidebar-footer">
        <button className="btn btn-secondary" onClick={() => signOut(auth)}><LogOut size={15} /> Sign out</button>
      </div>
    </aside>
  );
}
