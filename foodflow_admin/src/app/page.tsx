'use client';

import React, { useState } from 'react';
import Link from 'next/link';
import {
  DollarSign,
  Store,
  Receipt,
  Users,
  Clock,
  ArrowRight,
  TrendingUp,
  AlertCircle,
  CheckCircle2,
} from 'lucide-react';
import { StatCard } from '@/components/StatCard';
import { RevenueChart, OrderVolumeBarChart } from '@/components/RevenueChart';
import { StatusBadge, BusinessTypeBadge } from '@/components/Badge';
import { BusinessApprovalModal } from '@/components/BusinessApprovalModal';
import {
  mockMetrics,
  mockWeeklyRevenue,
  mockBusinesses,
  mockOrders,
} from '@/lib/mockData';
import { Business } from '@/types';

export default function DashboardOverview() {
  const [businesses, setBusinesses] = useState<Business[]>(mockBusinesses);
  const [selectedBusinessForApproval, setSelectedBusinessForApproval] =
    useState<Business | null>(null);

  const pendingBusinesses = businesses.filter((b) => b.status === 'pending');
  const recentOrders = mockOrders.slice(0, 5);

  const handleApprove = (id: string, commissionRate: number) => {
    setBusinesses((prev) =>
      prev.map((b) =>
        b.id === id ? { ...b, status: 'active', commissionRate, isOpen: true } : b
      )
    );
    setSelectedBusinessForApproval(null);
  };

  const handleReject = (id: string, reason: string) => {
    setBusinesses((prev) =>
      prev.map((b) => (b.id === id ? { ...b, status: 'rejected' } : b))
    );
    setSelectedBusinessForApproval(null);
  };

  return (
    <div>
      {/* Page Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Executive Platform Overview</h1>
          <p className="page-subtitle">
            Real-time analytics across all partnered canteens, cafes, messes, and restaurants.
          </p>
        </div>
        <div style={{ display: 'flex', gap: '12px' }}>
          <Link href="/businesses" className="btn btn-primary">
            <Store size={16} /> Manage Outlets
          </Link>
        </div>
      </div>

      {/* Metrics Row */}
      <div className="metric-grid">
        <StatCard
          label="Total Gross Volume (GMV)"
          value={`₹${mockMetrics.totalGmv.toLocaleString()}`}
          icon={DollarSign}
          iconColor="#4F46E5"
          iconBg="#EEF2FF"
          trend={{ value: '14.8% this week', isPositive: true }}
        />
        <StatCard
          label="Platform Revenue (Cut)"
          value={`₹${mockMetrics.platformEarnings.toLocaleString()}`}
          icon={TrendingUp}
          iconColor="#06B6D4"
          iconBg="#ECFEFF"
          trend={{ value: '12.4% vs last week', isPositive: true }}
        />
        <StatCard
          label="Active Outlets / Kitchens"
          value={businesses.filter((b) => b.status === 'active').length}
          subtitle={`${pendingBusinesses.length} pending approval`}
          icon={Store}
          iconColor="#10B981"
          iconBg="#ECFDF5"
        />
        <StatCard
          label="Orders Today"
          value={mockMetrics.totalOrdersToday}
          subtitle={`${mockMetrics.activeOrdersNow} active right now`}
          icon={Receipt}
          iconColor="#F59E0B"
          iconBg="#FFFBEB"
        />
      </div>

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
            onClick={() => setSelectedBusinessForApproval(pendingBusinesses[0])}
          >
            Review First Application
          </button>
        </div>
      )}

      {/* Charts Row */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: '2fr 1fr',
          gap: '24px',
          marginBottom: '32px',
        }}
      >
        <div className="card">
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px' }}>
            <div>
              <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Revenue & Platform Commission (7 Days)</h3>
              <p style={{ fontSize: '0.8rem', color: '#64748B' }}>Gross merchandise value vs net platform cut</p>
            </div>
            <span style={{ fontSize: '0.8rem', fontWeight: 600, color: '#4F46E5', background: '#EEF2FF', padding: '4px 10px', borderRadius: '6px' }}>
              Live Aggregate
            </span>
          </div>
          <RevenueChart data={mockWeeklyRevenue} />
        </div>

        <div className="card">
          <div style={{ marginBottom: '16px' }}>
            <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Daily Order Volume</h3>
            <p style={{ fontSize: '0.8rem', color: '#64748B' }}>Completed orders per day</p>
          </div>
          <OrderVolumeBarChart data={mockWeeklyRevenue} />
        </div>
      </div>

      {/* Tables Grid: Top Outlets & Live Orders */}
      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '24px' }}>
        {/* Outlets Directory Preview */}
        <div className="card">
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px' }}>
            <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Top Performing Outlets</h3>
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
                  <th>Total Sales</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {businesses.slice(0, 4).map((b) => (
                  <tr key={b.id}>
                    <td>
                      <div style={{ fontWeight: 600, color: '#0F172A' }}>{b.name}</div>
                      <div style={{ fontSize: '0.75rem', color: '#64748B' }}>{b.address.city}</div>
                    </td>
                    <td>
                      <BusinessTypeBadge type={b.businessType} />
                    </td>
                    <td style={{ fontWeight: 700 }}>₹{b.totalRevenue.toLocaleString()}</td>
                    <td>
                      <StatusBadge status={b.status} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>

        {/* Live Orders Feed Preview */}
        <div className="card">
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '16px' }}>
            <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Live Platform Orders</h3>
            <Link href="/orders" style={{ fontSize: '0.85rem', color: '#4F46E5', fontWeight: 600, textDecoration: 'none', display: 'flex', alignItems: 'center', gap: '4px' }}>
              Orders Feed <ArrowRight size={14} />
            </Link>
          </div>
          <div className="table-container">
            <table className="data-table">
              <thead>
                <tr>
                  <th>Order</th>
                  <th>Outlet</th>
                  <th>Amount</th>
                  <th>Status</th>
                </tr>
              </thead>
              <tbody>
                {recentOrders.map((ord) => (
                  <tr key={ord.id}>
                    <td>
                      <div style={{ fontWeight: 700, color: '#4F46E5' }}>#{ord.orderNumber}</div>
                      <div style={{ fontSize: '0.75rem', color: '#64748B' }}>{ord.customerName}</div>
                    </td>
                    <td>
                      <div style={{ fontSize: '0.85rem', fontWeight: 500 }}>{ord.businessName}</div>
                    </td>
                    <td style={{ fontWeight: 700 }}>₹{ord.total.toFixed(0)}</td>
                    <td>
                      <StatusBadge status={ord.orderStatus} />
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>

      {/* Approval Modal */}
      {selectedBusinessForApproval && (
        <BusinessApprovalModal
          business={selectedBusinessForApproval}
          onClose={() => setSelectedBusinessForApproval(null)}
          onApprove={handleApprove}
          onReject={handleReject}
        />
      )}
    </div>
  );
}
