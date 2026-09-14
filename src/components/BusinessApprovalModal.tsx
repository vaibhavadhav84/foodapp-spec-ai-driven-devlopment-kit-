'use client';

import React, { useState } from 'react';
import { Business } from '@/types';
import { X, CheckCircle, AlertTriangle, Store, Mail, Phone, MapPin } from 'lucide-react';
import { BusinessTypeBadge } from './Badge';

interface BusinessApprovalModalProps {
  business: Business | null;
  onClose: () => void;
  onApprove: (id: string, commissionRate: number) => void;
  onReject: (id: string, reason: string) => void;
}

export function BusinessApprovalModal({
  business,
  onClose,
  onApprove,
  onReject,
}: BusinessApprovalModalProps) {
  const [commission, setCommission] = useState<number>(5.0);
  const [rejectReason, setRejectReason] = useState<string>('');
  const [isRejecting, setIsRejecting] = useState<boolean>(false);

  if (!business) return null;

  return (
    <div className="modal-overlay">
      <div className="modal-content">
        {/* Header */}
        <div className="modal-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
            <div
              style={{
                width: '36px',
                height: '36px',
                borderRadius: '8px',
                background: '#EEF2FF',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                color: '#4F46E5',
              }}
            >
              <Store size={20} />
            </div>
            <div>
              <div className="modal-title">Partner Verification</div>
              <p style={{ fontSize: '0.8rem', color: '#64748B' }}>
                Review and approve food business onboarding request
              </p>
            </div>
          </div>
          <button
            onClick={onClose}
            style={{
              background: 'transparent',
              border: 'none',
              cursor: 'pointer',
              color: '#64748B',
            }}
          >
            <X size={20} />
          </button>
        </div>

        {/* Business Info Details */}
        <div
          style={{
            background: '#F8FAFC',
            borderRadius: '12px',
            padding: '16px',
            marginBottom: '20px',
            border: '1px solid #E2E8F0',
          }}
        >
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '8px' }}>
            <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>{business.name}</h3>
            <BusinessTypeBadge type={business.businessType} />
          </div>
          <p style={{ fontSize: '0.85rem', color: '#475569', marginBottom: '12px' }}>
            {business.description}
          </p>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '6px', fontSize: '0.82rem', color: '#64748B' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Mail size={14} /> Owner: <strong>{business.ownerName || 'Partner'}</strong> ({business.ownerEmail || 'N/A'})
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Phone size={14} /> Contact: {business.phone}
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <MapPin size={14} /> Address: {business.address.street}, {business.address.city}, {business.address.state} {business.address.pincode}
            </div>
          </div>
        </div>

        {/* Action Panel */}
        {!isRejecting ? (
          <div>
            <div style={{ marginBottom: '20px' }}>
              <label style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, marginBottom: '6px' }}>
                Set Platform Commission Rate (%)
              </label>
              <input
                type="number"
                step="0.5"
                min="0"
                max="30"
                value={commission}
                onChange={(e) => setCommission(parseFloat(e.target.value) || 0)}
                style={{
                  width: '100%',
                  padding: '10px 14px',
                  borderRadius: '8px',
                  border: '1px solid #CBD5E1',
                  fontSize: '0.9rem',
                }}
              />
              <span style={{ fontSize: '0.75rem', color: '#64748B', marginTop: '4px', display: 'block' }}>
                Standard fee for this outlet category is 5.0% per order
              </span>
            </div>

            <div style={{ display: 'flex', gap: '12px' }}>
              <button
                type="button"
                className="btn btn-secondary"
                style={{ flex: 1 }}
                onClick={() => setIsRejecting(true)}
              >
                Reject Request
              </button>
              <button
                type="button"
                className="btn btn-primary"
                style={{ flex: 2 }}
                onClick={() => onApprove(business.id, commission)}
              >
                <CheckCircle size={16} /> Approve & Activate Outlet
              </button>
            </div>
          </div>
        ) : (
          <div>
            <div style={{ marginBottom: '20px' }}>
              <label style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, marginBottom: '6px' }}>
                Reason for Rejection
              </label>
              <textarea
                rows={3}
                placeholder="e.g. Incomplete restaurant address or unverified food license"
                value={rejectReason}
                onChange={(e) => setRejectReason(e.target.value)}
                style={{
                  width: '100%',
                  padding: '10px 14px',
                  borderRadius: '8px',
                  border: '1px solid #CBD5E1',
                  fontSize: '0.9rem',
                }}
              />
            </div>

            <div style={{ display: 'flex', gap: '12px' }}>
              <button
                type="button"
                className="btn btn-secondary"
                style={{ flex: 1 }}
                onClick={() => setIsRejecting(false)}
              >
                Back
              </button>
              <button
                type="button"
                className="btn btn-danger"
                style={{ flex: 2 }}
                onClick={() => onReject(business.id, rejectReason || 'Did not meet onboarding criteria')}
              >
                Confirm Rejection
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
