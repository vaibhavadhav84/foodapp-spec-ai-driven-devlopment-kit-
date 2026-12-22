'use client';

import { useState } from 'react';
import { Search } from 'lucide-react';
import { StatusBadge, BusinessTypeBadge } from '@/components/Badge';
import { BusinessApprovalModal } from '@/components/BusinessApprovalModal';
import { useMerchants } from '@/lib/merchantReviews';

export default function BusinessesPage() {
  const { merchants, loading, error, retry } = useMerchants();
  const [search, setSearch] = useState('');
  const [status, setStatus] = useState('all');
  const [type, setType] = useState('all');
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const selected = merchants.find(b => b.id === selectedId);
  const query = search.trim().toLocaleLowerCase();
  const filtered = merchants.filter(store =>
    (status === 'all' || store.status === status)
    && (type === 'all' || store.businessType === type)
    && [store.name, store.address].some(value => value.toLocaleLowerCase().includes(query))
  );
  return (
    <div>
      <div className="page-header"><div><h1>Food businesses</h1><p>Review merchant applications and saved decisions.</p></div></div>
      <div className="filter-bar">
        <label className="search-box"><Search size={18} /><input aria-label="Search stores" className="search-input" placeholder="Search by store or location" value={search} onChange={e => setSearch(e.target.value)} /></label>
        <select aria-label="Business type" className="select-dropdown" value={type} onChange={e => setType(e.target.value)}>
          <option value="all">All business types</option>
          {['canteen', 'mess', 'cafe', 'restaurant', 'hotel', 'waffle_shop', 'cake_shop'].map(t => <option key={t} value={t}>{t.replace('_', ' ')}</option>)}
        </select>
        <select aria-label="Application status" className="select-dropdown" value={status} onChange={e => setStatus(e.target.value)}>
          <option value="all">All statuses</option>
          {['pending', 'active', 'rejected', 'suspended', 'closed'].map(s => <option key={s} value={s}>{s}</option>)}
        </select>
      </div>
      {loading && <p role="status">Loading stores…</p>}
      {error && <p role="alert">{error} <button className="btn btn-secondary" onClick={retry}>Retry</button></p>}
      {!loading && !error && (filtered.length === 0
        ? <p>No stores match these filters.</p>
        : <div className="table-container"><table className="data-table">
          <thead><tr><th>Store</th><th>Business type</th><th>Location</th><th>Status</th><th>Application</th></tr></thead>
          <tbody>{filtered.map(store => <tr key={store.id}>
            <td>{store.name}</td>
            <td>{store.businessType ? <BusinessTypeBadge type={store.businessType} /> : 'Unavailable'}</td>
            <td>{store.address || 'Unavailable'}</td>
            <td><StatusBadge status={store.status || 'Unavailable'} /></td>
            <td><button className="btn btn-secondary" onClick={() => setSelectedId(store.id)}>{store.status === 'pending' ? 'Review' : 'View details'}</button></td>
          </tr>)}</tbody>
        </table></div>)}
      {selected && <BusinessApprovalModal key={selected.id} business={selected} onClose={() => setSelectedId(null)} />}
    </div>
  );
}
