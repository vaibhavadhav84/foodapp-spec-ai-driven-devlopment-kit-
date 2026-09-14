'use client';

import React, { useState } from 'react';
import {
  Users,
  Search,
  Shield,
  UserCheck,
  Ban,
  Mail,
  Phone,
} from 'lucide-react';
import { StatusBadge } from '@/components/Badge';
import { mockUsers } from '@/lib/mockData';
import { User, UserRole } from '@/types';

export default function UsersDirectoryPage() {
  const [users, setUsers] = useState<User[]>(mockUsers);
  const [searchQuery, setSearchQuery] = useState('');
  const [roleFilter, setRoleFilter] = useState<string>('all');

  const filteredUsers = users.filter((u) => {
    const matchesSearch =
      u.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      u.email.toLowerCase().includes(searchQuery.toLowerCase()) ||
      u.phone.includes(searchQuery);

    const matchesRole = roleFilter === 'all' || u.role === roleFilter;

    return matchesSearch && matchesRole;
  });

  const toggleBan = (id: string) => {
    setUsers((prev) =>
      prev.map((u) =>
        u.id === id ? { ...u, status: u.status === 'active' ? 'banned' : 'active' } : u
      )
    );
  };

  const getRoleBadge = (role: UserRole) => {
    switch (role) {
      case 'admin':
        return (
          <span
            style={{
              padding: '4px 10px',
              borderRadius: '6px',
              background: '#FDF2F8',
              color: '#BE185D',
              fontWeight: 700,
              fontSize: '0.75rem',
            }}
          >
            🛡️ Platform Admin
          </span>
        );
      case 'business_owner':
        return (
          <span
            style={{
              padding: '4px 10px',
              borderRadius: '6px',
              background: '#EEF2FF',
              color: '#4338CA',
              fontWeight: 700,
              fontSize: '0.75rem',
            }}
          >
            🏢 Business Partner
          </span>
        );
      default:
        return (
          <span
            style={{
              padding: '4px 10px',
              borderRadius: '6px',
              background: '#F1F5F9',
              color: '#334155',
              fontWeight: 600,
              fontSize: '0.75rem',
            }}
          >
            👤 Customer
          </span>
        );
    }
  };

  return (
    <div>
      {/* Page Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">User & Role Directory</h1>
          <p className="page-subtitle">
            Manage customer accounts, registered food business owners, and administrative privileges.
          </p>
        </div>
      </div>

      {/* Filter bar */}
      <div className="filter-bar">
        <div className="search-box" style={{ width: '360px' }}>
          <Search size={18} color="#94A3B8" />
          <input
            type="text"
            placeholder="Search by name, email, phone..."
            className="search-input"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </div>

        <div className="filter-group">
          <select
            className="select-dropdown"
            value={roleFilter}
            onChange={(e) => setRoleFilter(e.target.value)}
          >
            <option value="all">All User Roles</option>
            <option value="customer">Customers</option>
            <option value="business_owner">Business Owners</option>
            <option value="admin">Platform Admins</option>
          </select>
        </div>
      </div>

      {/* Users Table */}
      <div className="table-container">
        <table className="data-table">
          <thead>
            <tr>
              <th>User Name & Contact</th>
              <th>System Role</th>
              <th>Associated Outlet</th>
              <th>Orders Placed</th>
              <th>Total Spent</th>
              <th>Status</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            {filteredUsers.map((u) => (
              <tr key={u.id}>
                <td>
                  <div style={{ fontWeight: 700, color: '#0F172A' }}>{u.name}</div>
                  <div style={{ fontSize: '0.75rem', color: '#64748B' }}>
                    {u.email} • {u.phone}
                  </div>
                </td>
                <td>{getRoleBadge(u.role)}</td>
                <td>
                  {u.businessName ? (
                    <span style={{ fontWeight: 600, color: '#4F46E5', fontSize: '0.85rem' }}>
                      {u.businessName}
                    </span>
                  ) : (
                    <span style={{ color: '#94A3B8', fontSize: '0.8rem' }}>—</span>
                  )}
                </td>
                <td>
                  <span style={{ fontWeight: 600 }}>{u.ordersCount} orders</span>
                </td>
                <td>
                  <span style={{ fontWeight: 700 }}>
                    {u.totalSpent > 0 ? `₹${u.totalSpent.toLocaleString()}` : '—'}
                  </span>
                </td>
                <td>
                  <StatusBadge status={u.status} />
                </td>
                <td>
                  {u.role !== 'admin' && (
                    <button
                      className={`btn btn-sm ${u.status === 'active' ? 'btn-secondary' : 'btn-success'}`}
                      onClick={() => toggleBan(u.id)}
                    >
                      {u.status === 'active' ? 'Suspend' : 'Unban'}
                    </button>
                  )}
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
