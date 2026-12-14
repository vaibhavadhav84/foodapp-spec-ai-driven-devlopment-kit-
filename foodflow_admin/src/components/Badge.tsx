import React from 'react';
import { BusinessStatus, OrderStatus, BusinessType } from '@/types';

interface BadgeProps {
  status?: BusinessStatus | OrderStatus | string;
  type?: BusinessType;
  label?: string;
}

export function StatusBadge({ status, label }: BadgeProps) {
  const normalized = (status || '').toLowerCase();
  let badgeClass = 'badge-outline';
  let displayLabel = label || status;

  switch (normalized) {
    case 'active':
    case 'completed':
    case 'paid':
      badgeClass = 'badge-active';
      displayLabel = displayLabel || 'Active';
      break;
    case 'pending':
    case 'preparing':
      badgeClass = 'badge-pending';
      displayLabel = displayLabel || 'Pending';
      break;
    case 'ready':
    case 'accepted':
      badgeClass = 'badge-ready';
      displayLabel = displayLabel || 'Ready';
      break;
    case 'suspended':
    case 'rejected':
    case 'cancelled':
    case 'banned':
      badgeClass = 'badge-suspended';
      displayLabel = displayLabel || 'Suspended';
      break;
  }

  return <span className={`badge ${badgeClass}`}>{displayLabel}</span>;
}

export function BusinessTypeBadge({ type }: { type: BusinessType }) {
  const emojiMap: Record<BusinessType, string> = {
    canteen: '🏢 Canteen',
    mess: '🍱 Mess',
    cafe: '☕ Café',
    restaurant: '🍽️ Restaurant',
    hotel: '🏨 Hotel',
    waffle_shop: '🧇 Waffle Shop',
    cake_shop: '🎂 Cake Shop',
  };

  return (
    <span
      style={{
        display: 'inline-flex',
        alignItems: 'center',
        padding: '3px 8px',
        borderRadius: '6px',
        background: '#F1F5F9',
        fontSize: '0.78rem',
        fontWeight: 600,
        color: '#334155',
      }}
    >
      {emojiMap[type] || type}
    </span>
  );
}
