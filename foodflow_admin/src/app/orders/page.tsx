'use client';

import React, { useState } from 'react';
import {
  Receipt,
  Search,
  Filter,
  CheckCircle2,
  Clock,
  MapPin,
  Eye,
  ShoppingBag,
  Truck,
} from 'lucide-react';
import { StatusBadge } from '@/components/Badge';
import { mockOrders } from '@/lib/mockData';
import { Order, OrderStatus } from '@/types';

export default function OrdersFeedPage() {
  const [orders, setOrders] = useState<Order[]>(mockOrders);
  const [searchQuery, setSearchQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState<string>('all');
  const [selectedOrder, setSelectedOrder] = useState<Order | null>(null);

  const filteredOrders = orders.filter((ord) => {
    const matchesSearch =
      ord.orderNumber.toLowerCase().includes(searchQuery.toLowerCase()) ||
      ord.customerName.toLowerCase().includes(searchQuery.toLowerCase()) ||
      ord.businessName.toLowerCase().includes(searchQuery.toLowerCase());

    const matchesStatus = statusFilter === 'all' || ord.orderStatus === statusFilter;

    return matchesSearch && matchesStatus;
  });

  return (
    <div>
      {/* Page Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Global Orders Feed</h1>
          <p className="page-subtitle">
            Monitor real-time food orders across all active kitchens and campuses.
          </p>
        </div>
      </div>

      {/* Filter bar */}
      <div className="filter-bar">
        <div className="search-box" style={{ width: '360px' }}>
          <Search size={18} color="#94A3B8" />
          <input
            type="text"
            placeholder="Search by Order #, customer, outlet..."
            className="search-input"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
          />
        </div>

        <div className="filter-group">
          <select
            className="select-dropdown"
            value={statusFilter}
            onChange={(e) => setStatusFilter(e.target.value)}
          >
            <option value="all">All Order Statuses</option>
            <option value="pending">Pending Orders</option>
            <option value="preparing">In Kitchen Preparation</option>
            <option value="ready">Ready for Pickup</option>
            <option value="completed">Completed & Delivered</option>
            <option value="rejected">Rejected / Cancelled</option>
          </select>
        </div>
      </div>

      {/* Orders Table */}
      <div className="table-container">
        <table className="data-table">
          <thead>
            <tr>
              <th>Order ID</th>
              <th>Customer</th>
              <th>Food Outlet</th>
              <th>Items</th>
              <th>Order Type</th>
              <th>Amount</th>
              <th>Platform Cut</th>
              <th>Status</th>
              <th>Action</th>
            </tr>
          </thead>
          <tbody>
            {filteredOrders.map((ord) => (
              <tr key={ord.id}>
                <td>
                  <span style={{ fontWeight: 800, color: '#4F46E5' }}>#{ord.orderNumber}</span>
                  <div style={{ fontSize: '0.72rem', color: '#94A3B8' }}>
                    {new Date(ord.createdAt).toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' })}
                  </div>
                </td>
                <td>
                  <div style={{ fontWeight: 600, color: '#0F172A' }}>{ord.customerName}</div>
                  <div style={{ fontSize: '0.75rem', color: '#64748B' }}>{ord.customerPhone}</div>
                </td>
                <td>
                  <div style={{ fontWeight: 600 }}>{ord.businessName}</div>
                </td>
                <td>
                  <div style={{ fontSize: '0.85rem' }}>
                    {ord.items.map((i) => `${i.quantity}x ${i.name}`).join(', ')}
                  </div>
                </td>
                <td>
                  <span
                    style={{
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '4px',
                      fontSize: '0.78rem',
                      fontWeight: 600,
                      color: '#475569',
                    }}
                  >
                    {ord.orderType === 'delivery' ? (
                      <>
                        <Truck size={14} color="#0284C7" /> Delivery
                      </>
                    ) : (
                      <>
                        <ShoppingBag size={14} color="#16A34A" /> Pickup
                      </>
                    )}
                  </span>
                </td>
                <td>
                  <div style={{ fontWeight: 700 }}>₹{ord.total.toFixed(0)}</div>
                  <div style={{ fontSize: '0.72rem', color: '#64748B' }}>{ord.paymentMethod}</div>
                </td>
                <td>
                  <span style={{ fontWeight: 700, color: '#059669' }}>
                    ₹{ord.commissionEarned.toFixed(2)}
                  </span>
                </td>
                <td>
                  <StatusBadge status={ord.orderStatus} />
                </td>
                <td>
                  <button
                    className="btn btn-secondary btn-sm"
                    onClick={() => setSelectedOrder(ord)}
                  >
                    <Eye size={14} /> Details
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>

      {/* Order Detail Modal */}
      {selectedOrder && (
        <div className="modal-overlay">
          <div className="modal-content">
            <div className="modal-header">
              <div>
                <div className="modal-title">Order #{selectedOrder.orderNumber}</div>
                <p style={{ fontSize: '0.8rem', color: '#64748B' }}>
                  Placed at {selectedOrder.businessName}
                </p>
              </div>
              <button
                onClick={() => setSelectedOrder(null)}
                style={{ background: 'transparent', border: 'none', cursor: 'pointer' }}
              >
                ✕
              </button>
            </div>

            <div style={{ background: '#F8FAFC', padding: '16px', borderRadius: '12px', marginBottom: '16px' }}>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '10px' }}>
                <span style={{ fontSize: '0.85rem', color: '#64748B' }}>Customer Name:</span>
                <span style={{ fontWeight: 600 }}>{selectedOrder.customerName} ({selectedOrder.customerPhone})</span>
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '10px' }}>
                <span style={{ fontSize: '0.85rem', color: '#64748B' }}>Order Status:</span>
                <StatusBadge status={selectedOrder.orderStatus} />
              </div>
              <div style={{ display: 'flex', justifyContent: 'space-between' }}>
                <span style={{ fontSize: '0.85rem', color: '#64748B' }}>Payment:</span>
                <span style={{ fontWeight: 600, color: '#059669' }}>{selectedOrder.paymentStatus.toUpperCase()} ({selectedOrder.paymentMethod})</span>
              </div>
            </div>

            <h4 style={{ fontSize: '0.95rem', fontWeight: 700, marginBottom: '10px' }}>Ordered Items</h4>
            <div style={{ display: 'flex', flexDirection: 'column', gap: '8px', marginBottom: '20px' }}>
              {selectedOrder.items.map((item, idx) => (
                <div
                  key={idx}
                  style={{
                    display: 'flex',
                    justifyContent: 'space-between',
                    padding: '8px 0',
                    borderBottom: '1px solid #E2E8F0',
                  }}
                >
                  <div>
                    <span style={{ fontWeight: 600 }}>{item.quantity}x {item.name}</span>
                    {item.selectedOptions.length > 0 && (
                      <div style={{ fontSize: '0.75rem', color: '#64748B' }}>
                        {item.selectedOptions.map((o) => o.choiceName).join(', ')}
                      </div>
                    )}
                  </div>
                  <span style={{ fontWeight: 600 }}>₹{item.itemTotal}</span>
                </div>
              ))}
            </div>

            <div style={{ display: 'flex', justifyContent: 'space-between', fontSize: '1.1rem', fontWeight: 800, marginBottom: '20px' }}>
              <span>Grand Total</span>
              <span style={{ color: '#4F46E5' }}>₹{selectedOrder.total}</span>
            </div>

            <button
              className="btn btn-secondary"
              style={{ width: '100%' }}
              onClick={() => setSelectedOrder(null)}
            >
              Close
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
