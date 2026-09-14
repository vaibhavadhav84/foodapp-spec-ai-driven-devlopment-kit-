'use client';

import React, { useState } from 'react';
import {
  Settings,
  Save,
  Shield,
  Percent,
  DollarSign,
  AlertTriangle,
  Bell,
  Sliders,
} from 'lucide-react';

export default function SettingsPage() {
  const [defaultCommission, setDefaultCommission] = useState(5.0);
  const [taxRate, setTaxRate] = useState(5.0);
  const [autoApprove, setAutoApprove] = useState(false);
  const [maintenanceMode, setMaintenanceMode] = useState(false);
  const [savedSuccess, setSavedSuccess] = useState(false);

  const handleSave = () => {
    setSavedSuccess(true);
    setTimeout(() => setSavedSuccess(false), 3000);
  };

  return (
    <div>
      {/* Page Header */}
      <div className="page-header">
        <div>
          <h1 className="page-title">Platform Configuration</h1>
          <p className="page-subtitle">
            Configure system-wide parameters, default commission rates, taxes, and system policies.
          </p>
        </div>
        <button className="btn btn-primary" onClick={handleSave}>
          <Save size={16} /> Save Configuration
        </button>
      </div>

      {savedSuccess && (
        <div
          style={{
            padding: '14px 20px',
            background: '#ECFDF5',
            border: '1px solid #A7F3D0',
            color: '#065F46',
            borderRadius: '12px',
            marginBottom: '24px',
            fontWeight: 600,
          }}
        >
          ✓ System settings updated and broadcasted successfully!
        </div>
      )}

      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '24px' }}>
        {/* Financial & Monetization Rules */}
        <div className="card">
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '20px' }}>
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
              <Percent size={20} />
            </div>
            <div>
              <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Monetization & Taxes</h3>
              <p style={{ fontSize: '0.8rem', color: '#64748B' }}>Platform commission fees and GST calculations</p>
            </div>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '16px' }}>
            <div>
              <label style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, marginBottom: '6px' }}>
                Default Base Commission Rate (%)
              </label>
              <input
                type="number"
                step="0.1"
                className="select-dropdown"
                style={{ width: '100%' }}
                value={defaultCommission}
                onChange={(e) => setDefaultCommission(parseFloat(e.target.value) || 0)}
              />
              <span style={{ fontSize: '0.75rem', color: '#64748B', marginTop: '4px', display: 'block' }}>
                Applied automatically to newly onboarded food businesses unless customized.
              </span>
            </div>

            <div>
              <label style={{ display: 'block', fontSize: '0.85rem', fontWeight: 600, marginBottom: '6px' }}>
                Default GST / Restaurant Tax Rate (%)
              </label>
              <input
                type="number"
                step="0.1"
                className="select-dropdown"
                style={{ width: '100%' }}
                value={taxRate}
                onChange={(e) => setTaxRate(parseFloat(e.target.value) || 0)}
              />
              <span style={{ fontSize: '0.75rem', color: '#64748B', marginTop: '4px', display: 'block' }}>
                Standard food & beverage GST rate applied at customer checkout.
              </span>
            </div>
          </div>
        </div>

        {/* Operational & Onboarding Rules */}
        <div className="card">
          <div style={{ display: 'flex', alignItems: 'center', gap: '10px', marginBottom: '20px' }}>
            <div
              style={{
                width: '36px',
                height: '36px',
                borderRadius: '8px',
                background: '#ECFEFF',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                color: '#06B6D4',
              }}
            >
              <Sliders size={20} />
            </div>
            <div>
              <h3 style={{ fontSize: '1.1rem', fontWeight: 700 }}>Operational Policies</h3>
              <p style={{ fontSize: '0.8rem', color: '#64748B' }}>Partner onboarding and maintenance rules</p>
            </div>
          </div>

          <div style={{ display: 'flex', flexDirection: 'column', gap: '20px' }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <div>
                <div style={{ fontWeight: 600, fontSize: '0.9rem' }}>Auto-Approve Partner Registrations</div>
                <div style={{ fontSize: '0.78rem', color: '#64748B' }}>
                  Instantly activate new business accounts without manual review
                </div>
              </div>
              <input
                type="checkbox"
                checked={autoApprove}
                onChange={(e) => setAutoApprove(e.target.checked)}
                style={{ width: '18px', height: '18px', cursor: 'pointer' }}
              />
            </div>

            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
              <div>
                <div style={{ fontWeight: 600, fontSize: '0.9rem', color: '#DC2626' }}>Platform Maintenance Mode</div>
                <div style={{ fontSize: '0.78rem', color: '#64748B' }}>
                  Temporarily pause checkout across all customer and business apps
                </div>
              </div>
              <input
                type="checkbox"
                checked={maintenanceMode}
                onChange={(e) => setMaintenanceMode(e.target.checked)}
                style={{ width: '18px', height: '18px', cursor: 'pointer' }}
              />
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
