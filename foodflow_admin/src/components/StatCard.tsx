import React from 'react';
import { LucideIcon } from 'lucide-react';

interface StatCardProps {
  label: string;
  value: string | number;
  subtitle?: string;
  icon: LucideIcon;
  iconColor?: string;
  iconBg?: string;
  trend?: {
    value: string;
    isPositive: boolean;
  };
}

export function StatCard({
  label,
  value,
  subtitle,
  icon: Icon,
  iconColor = '#4F46E5',
  iconBg = '#EEF2FF',
  trend,
}: StatCardProps) {
  return (
    <div className="metric-card">
      <div className="metric-header">
        <span className="metric-label">{label}</span>
        <div className="metric-icon-box" style={{ background: iconBg }}>
          <Icon size={22} color={iconColor} />
        </div>
      </div>
      <div>
        <div className="metric-value">{value}</div>
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', fontSize: '0.8rem' }}>
          {trend && (
            <span
              style={{
                color: trend.isPositive ? '#059669' : '#DC2626',
                fontWeight: 700,
                display: 'flex',
                alignItems: 'center',
                gap: '2px',
              }}
            >
              {trend.isPositive ? '↑' : '↓'} {trend.value}
            </span>
          )}
          {subtitle && <span style={{ color: '#64748B' }}>{subtitle}</span>}
        </div>
      </div>
    </div>
  );
}
