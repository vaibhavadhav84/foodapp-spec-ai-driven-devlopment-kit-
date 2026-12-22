'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import { Store, AlertCircle, ArrowRight } from 'lucide-react';
import { OrderSummary } from '@/components/OrderSummary';
import { StatusBadge, BusinessTypeBadge } from '@/components/Badge';
import { BusinessApprovalModal } from '@/components/BusinessApprovalModal';
import { useMerchants } from '@/lib/merchantReviews';

export default function DashboardOverview() {
  const { merchants: businesses, loading, error, retry } = useMerchants();
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const selected = businesses.find(store => store.id === selectedId);
  const pendingBusinesses = businesses.filter(store => store.status === 'pending');

  return (
    <div>
      {/* Page Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Executive Platform Overview</h1>
          <p className="page-subtitle">
            Review merchant applications and track approved stores.
          </p>
        </div>
        <div style={{ display: 'flex', gap: '12px' }}>
          <Link href="/businesses" className="btn btn-primary">
            <Store size={16} /> Manage Outlets
          </Link>
        </div>
      </div>

      {loading && <p role="status">Loading merchant applications…</p>}
      {error && <p role="alert">{error} <button className="btn btn-secondary" onClick={retry}>Retry</button></p>}
      {!loading && !error && <div className="filter-bar">
        {['active','pending','suspended','rejected', 'closed'].map(status =>
          <strong key={status}>{businesses.filter(b => b.status === status).length} {status}</strong>)}
      </div>}
      {/* Pending Approval Banner if any */}
      {pendingBusinesses.length > 0 && (
        <div
          style={{
            background: 'linear-gradient(135deg, #FFFBEB, #FEF3C7)',
            border: '1px solid #FCD34D',
            borderRadius: '16px',
            padding: '20px',
            marginBottom: '32px',
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
          }}
        >
          <div style={{ display: 'flex', alignItems: 'center', gap: '14px' }}>
            <div
              style={{
                width: '42px',
                height: '42px',
                borderRadius: '10px',
                background: '#F59E0B',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                color: 'white',
              }}
            >
              <AlertCircle size={24} />
            </div>
            <div>
              <h3 style={{ fontSize: '1rem', fontWeight: 700, color: '#92400E' }}>
                {pendingBusinesses.length} New Food Business Onboarding Applications
              </h3>
              <p style={{ fontSize: '0.85rem', color: '#B45309' }}>
                Outlets awaiting administrative approval: {pendingBusinesses.map((b) => b.name).join(', ')}
              </p>
            </div>
          </div>
          <button
            className="btn"
            style={{ background: '#D97706', color: 'white' }}
            onClick={() => setSelectedId(pendingBusinesses[0].id)}
          >
            Review First Application
          </button>
        </div>
      )}

      <OrderSummary />
        <div className="card">
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px' }}>
            <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Merchant directory</h3>
            <Link href="/businesses" style={{ fontSize: '0.85rem', color: '#4F46E5', fontWeight: 600, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: '4px' }}>
              View All <ArrowRight size={14} />
            </Link>
          </div>
          <div className="table-container">
            <table className="data-table">
              <thead>
                <tr>
                  <th>Outlet</th>
                  <th>Type</th>
                  <th>Location</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {businesses.slice(0, 4).map((b) => (
                  <tr key={b.id}>
                    <td>
                      <div style={{ fontWeight: 600, color: '#0F172A' }}>{b.name}</div>
                      <div style={{ fontSize: '0.75rem', color: '#64748B' }}>{b.id}</div>
                    </td>
                    <td>
                      {b.businessType ? <BusinessTypeBadge type={b.businessType} /> : 'Unavailable'}
                    </td>
                    <td style={{ fontWeight: 700 }}>{b.address || 'Unavailable'}</td>
                    <td>
                      <StatusBadge status={b.status || 'Unavailable'} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      {/* Approval Modal */}
      {selected && <BusinessApprovalModal key={selected.id} business={selected} onClose={() => setSelectedId(null)} />}
    </div>
  );
}
