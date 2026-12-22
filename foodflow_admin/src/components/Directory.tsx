'use client';

import { useState } from 'react';
import { useSearchParams } from 'next/navigation';
import { useMerchants } from '@/lib/merchantReviews';
import { money, type Row, type Source } from '@/lib/live';
import { AccountDetails } from './AccountDetails';
import { LiveRecords } from './LiveRecords';

const titles = { orders: 'Orders', products: 'Menu & dishes', users: 'User directory' };
const groups = { orders: 'statuses', products: 'availability', users: 'roles' };

export function Directory({ source }: { source: Source }) {
  return <>
    <h1 className="page-title">{titles[source]}</h1>
    <div className="card" style={{marginTop: 20}}>
      <LiveRecords source={source}>{rows => source === 'users'
        ? <Results source={source} rows={rows} />
        : <StoreResults source={source} rows={rows} />}
      </LiveRecords>
    </div>
  </>;
}

type Props = { source: Source, rows: Row[] };

function StoreResults(props: Props) {
  const { merchants, error, retry } = useMerchants();
  const stores = new Map(merchants.map(store => [store.id, store.name]));
  return <>
    {error && <p role="alert">{error} <button onClick={retry}>Retry</button></p>}
    <Results {...props} stores={stores} />
  </>;
}

function Results({ source, rows, stores }: Props & {stores?: Map<string, string>}) {
  const params = useSearchParams();
  const [query, setQuery] = useState('');
  const [group, setGroup] = useState('');
  const [store, setStore] = useState('');
  const [notice, setNotice] = useState('');
  const orders = source === 'orders';
  const [selected, setSelected] = useState(orders ? params.get('id') : null);
  const account = source === 'users' ? rows.find(row => row.id === selected) : undefined;
  const matches = rows.filter(row => (!group || row.group === group) && (!store || row.store === store)
    && (orders ? row.number : [row.name, row.email, row.phone, row.id].join(' ')).toLowerCase().includes(query.trim().toLowerCase()));
  const headings = orders ? ['Order', 'Store', 'Placed (IST)', 'Total', 'Status']
    : stores ? ['Dish', 'Store', 'Price', 'Availability'] : ['Name', 'Email', 'Role', 'Actions'];
  const storeName = (id: string) => stores?.get(id) || id || 'Unknown';
  const placeholder = orders ? 'Search order number' : stores ? 'Search dishes' : 'Search name, email, phone or ID';
  return <>
    <div className="filter-bar live-filters">
      <input aria-label={placeholder} placeholder={placeholder} value={query} onChange={e => setQuery(e.target.value)} />
      {stores && <select aria-label="Store" value={store} onChange={e => setStore(e.target.value)}>
        <option value="">All stores</option>
        {[...new Set(rows.map(row => row.store).filter(Boolean))].map(id =>
          <option key={id} value={id}>{storeName(id)} · {id}</option>)}
      </select>}
      <select aria-label={groups[source]} value={group} onChange={e => setGroup(e.target.value)}>
        <option value="">All {groups[source]}</option>
        {[...new Set(rows.map(row => row.group))].map(value => <option key={value}>{value}</option>)}
      </select>
      <button className="btn btn-secondary" onClick={() => {setQuery(''); setGroup(''); setStore('');}}>Clear filters</button>
    </div>
    {notice && <p role="status">{notice}</p>}
    {account && <AccountDetails key={account.id} row={account} close={() => setSelected(null)}
      deleted={() => {setSelected(null); setNotice('Account deleted. Order history was preserved.');}} />}
    {orders && selected && !rows.some(row => row.id === selected) && <p role="status">This order is no longer available.</p>}
    {!matches.length ? <p>{rows.length ? 'No matching records.' : 'No records yet.'}</p> :
      <div className="table-container"><table className="data-table">
        <thead><tr>{headings.map(title => <th key={title}>{title}</th>)}</tr></thead>
        <tbody>{matches.map(row => <tr key={row.id}>
          {orders ? <>
            <td><button className="btn btn-secondary" aria-expanded={selected === row.id}
              onClick={() => setSelected(selected === row.id ? null : row.id)}>{row.number}</button>
              {selected === row.id && <div>{row.items.join(', ') || 'Items unavailable'}</div>}</td>
            <td>{storeName(row.store)}</td>
            <td>{row.date === null ? 'Unknown' : new Date(row.date).toLocaleString('en-IN', {timeZone:'Asia/Kolkata'})}</td>
            <td>{money(row.amount)}</td>
          </> : <>
            <td>{row.name}</td><td>{stores ? storeName(row.store) : row.email || 'Unavailable'}</td>
            {stores && <td>{money(row.amount)}</td>}
          </>}
          <td>{row.group.replaceAll('_',' ')}{row.deletionPending && ' · Deletion pending'}</td>
          {source === 'users' && <td><button className="btn btn-secondary btn-sm"
            onClick={() => {setNotice(''); setSelected(row.id);}}>View details</button></td>}
        </tr>)}</tbody>
      </table></div>}
  </>;
}
