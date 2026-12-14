'use client';

import React, { useState } from 'react';
import {
  Store,
  Plus,
  Search,
  Filter,
  CheckCircle,
  XCircle,
  AlertTriangle,
  MoreVertical,
  Star,
  DollarSign,
  Building,
} from 'lucide-react';
import { StatusBadge, BusinessTypeBadge } from '@/components/Badge';
import { BusinessApprovalModal } from '@/components/BusinessApprovalModal';
import { mockBusinesses } from '@/lib/mockData';
import { Business, BusinessType, BusinessStatus } from '@/types';

export default function BusinessesPage() {
  const [businesses, setBusinesses] = useState<Business[]>(mockBusinesses);
  const [searchQuery, setSearchQuery] = useState('');
  const [typeFilter, setTypeFilter] = useState<string>('all');
  const [statusFilter, setStatusFilter] = useState<string>('all');
  const [selectedForApproval, setSelectedForApproval] = useState<Business | null>(null);

  // Filter logic
  const filteredBusinesses = businesses.filter((b) => {
    const matchesSearch =
      b.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      b.address.city.toLowerCase().includes(searchQuery.toLowerCase()) ||
      (b.ownerName && b.ownerName.toLowerCase().includes(searchQuery.toLowerCase()));

    const matchesType = typeFilter === 'all' || b.businessType === typeFilter;
    const matchesStatus = statusFilter === 'all' || b.status === statusFilter;

    return matchesSearch && matchesType && matchesStatus;
  });

  const handleApprove = (id: string, commissionRate: number) => {
    setBusinesses((prev) =>
      prev.map((b) =>
        b.id === id ? { ...b, status: 'active', commissionRate, isOpen: true } : b
      )
    );
    setSelectedForApproval(null);
  };

  const handleReject = (id: string, reason: string) => {
    setBusinesses((prev) =>
      prev.map((b) => (b.id === id ? { ...b, status: 'rejected' } : b))
    );
    setSelectedForApproval(null);
  };

  const toggleSuspend = (id: string) => {
    setBusinesses((prev) =>
      prev.map((b) => {
        if (b.id === id) {
          const newStatus: BusinessStatus = b.status === 'active' ? 'suspended' : 'active';
          return { ...b, status: newStatus, isOpen: newStatus === 'active' };
        }
        return b;
      })
    );
  };

  return (
    <div>
      {/* Page Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Food Businesses & Kitchens</h1>
          <p className="page-subtitle">
            Manage all onboarded canteens, messes, cafes, and restaurants across the platform.
          </p>
        </div>
      </div>

      {/* Filter & Search Bar */}
      <div className="filter-bar">
        <div className="search-box" style={{ width: '360px' }}>
          <Search size={18} color="#94A3B8" />
          <input
            type="text"
            placeholder="Search by outlet name, city, owner..."
            className="search-input"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </div>

        <div className="filter-group">
          {/* Type dropdown */}
          <select
            className="select-dropdown"
            value={typeFilter}
            onChange={(e) => setTypeFilter(e.target.value)}
          >
            <option value="all">All Business Types</option>
            <option value="canteen">🏢 Canteens</option>
            <option value="mess">🍱 Student Messes</option>
            <option value="cafe">☕ Cafes</option>
            <option value="restaurant">🍽️ Restaurants</option>
            <option value="waffle_shop">🧇 Waffle Shops</option>
            <option value="cake_shop">🎂 Cake Shops</option>
          </select>

          {/* Status dropdown */}
          <select
            className="select-dropdown"
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
          >
            <option value="all">All Statuses</option>
            <option value="active">Active Outlets</option>
            <option value="pending">Pending Approval</option>
            <option value="suspended">Suspended</option>
          </select>
        </div>
      </div>

      {/* Businesses Table */}
      <div className="table-container">
        <table className="data-table">
          <thead>
            <tr>
              <th>Outlet Name & Location</th>
              <th>Category</th>
              <th>Owner / Contact</th>
              <th>Commission</th>
              <th>Rating</th>
              <th>Total GMV</th>
              <th>Status</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {filteredBusinesses.map((b) => (
              <tr key={b.id}>
                <td>
                  <div style={{ fontWeight: 700, color: '#0F172A', fontSize: '0.95rem' }}>
                    {b.name}
                  </div>
                  <div style={{ fontSize: '0.78rem', color: '#64748B' }}>
                    {b.address.street}, {b.address.city}
                  </div>
                </td>
                <td>
                  <BusinessTypeBadge type={b.businessType} />
                </td>
                <td>
                  <div style={{ fontWeight: 600, color: '#1E293B', fontSize: '0.85rem' }}>
                    {b.ownerName || 'N/A'}
                  </div>
                  <div style={{ fontSize: '0.75rem', color: '#64748B' }}>{b.phone}</div>
                </td>
                <td>
                  <span style={{ fontWeight: 700, color: '#4F46E5' }}>{b.commissionRate}%</span>
                </td>
                <td>
                  {b.rating > 0 ? (
                    <div style={{ display: 'flex', alignItems: 'center', gap: '4px', fontWeight: 600 }}>
                      <Star size={14} fill="#F59E0B" color="#F59E0B" />
                      {b.rating} <span style={{ fontSize: '0.72rem', color: '#94A3B8' }}>({b.reviewCount})</span>
                    </div>
                  ) : (
                    <span style={{ color: '#94A3B8', fontSize: '0.8rem' }}>New</span>
                  )}
                </td>
                <td>
                  <div style={{ fontWeight: 700 }}>₹{b.totalRevenue.toLocaleString()}</div>
                  <div style={{ fontSize: '0.72rem', color: '#64748B' }}>{b.totalOrders} orders</div>
                </td>
                <td>
                  <StatusBadge status={b.status} />
                </td>
                <td>
                  {b.status === 'pending' ? (
                    <button
                      className="btn btn-primary btn-sm"
                      onClick={() => setSelectedForApproval(b)}
                    >
                      Verify & Approve
                    </button>
                  ) : (
                    <button
                      className={`btn btn-sm ${b.status === 'active' ? 'btn-secondary' : 'btn-success'}`}
                      onClick={() => toggleSuspend(b.id)}
                    >
                      {b.status === 'active' ? 'Suspend' : 'Reactivate'}
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Approval Modal */}
      {selectedForApproval && (
        <BusinessApprovalModal
          business={selectedForApproval}
          onClose={() => setSelectedForApproval(null)}
          onApprove={handleApprove}
          onReject={handleReject}
        />
      )}
    </div>
  );
}
