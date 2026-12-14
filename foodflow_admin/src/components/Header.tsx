'use client';

import { Search, Bell, Activity } from 'lucide-react';

export function Header() {
  return (
    <header className="top-header">
      {/* Global Search */}
      <div className="search-box">
        <Search size={18} color="#94A3B8" />
        <input
          type="text"
          placeholder="Search businesses, orders, users..."
          className="search-input"
        />
      </div>

      {/* Header Actions */}
      <div style={{ display: 'flex', alignItems: 'center', gap: '16px' }}>
        {/* System Health Indicator */}
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            padding: '6px 12px',
            borderRadius: '9999px',
            background: '#ECFDF5',
            color: '#065F46',
            fontSize: '0.8rem',
            fontWeight: 600,
          }}
        >
          <div
            style={{
              width: '8px',
              height: '8px',
              borderRadius: '50%',
              background: '#10B981',
              boxShadow: '0 0 8px #10B981',
            }}
          />
          Firestore Live Sync
        </div>

        {/* Notifications */}
        <button
          style={{
            background: '#F1F5F9',
            border: 'none',
            borderRadius: '10px',
            width: '38px',
            height: '38px',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: 'pointer',
            color: '#475569',
            position: 'relative',
          }}
        >
          <Bell size={18} />
          <span
            style={{
              position: 'absolute',
              top: '8px',
              right: '8px',
              width: '8px',
              height: '8px',
              borderRadius: '50%',
              background: '#EF4444',
            }}
          />
        </button>
      </div>
    </header>
  );
}
