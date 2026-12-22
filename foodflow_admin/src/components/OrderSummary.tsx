'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import { money, summarize, type Row } from '@/lib/live';
import { LiveRecords } from './LiveRecords';

export function OrderSummary() {
  return <section className="card" style={{ marginBottom: 24 }}>
    <h2>Orders</h2>
    <LiveRecords source="orders">{rows => <Summary rows={rows} />}</LiveRecords>
  </section>;
}

function Summary({ rows }: { rows: Row[] }) {
  const [now, setNow] = useState(Date.now);
  useEffect(() => {
    const day = 86400000;
    const offset = 330 * 60000;
    const timer = setTimeout(() => setNow(Date.now()), day - ((now + offset) % day));
    return () => clearTimeout(timer);
  }, [now]);
  const { days, open, incomplete } = summarize(rows, now);
  const today = days[6];
  const max = Math.max(1, ...days.map(day => day.orders));
  return <>
    {incomplete && <p role="alert">Incomplete totals. Check orders with missing dates, amounts or unknown statuses.</p>}
    <div className="filter-bar" style={{ marginTop: 16 }}>
      <strong>{today.orders} placed today</strong>
      <strong>{open} active across all dates</strong>
      <strong>{money(today.value)} completed value for today’s orders</strong>
    </div>
    <div className="table-container">
      <table className="data-table">
        <thead><tr><th>Placed (IST)</th><th>Orders</th><th>Completed order value</th></tr></thead>
        <tbody>{days.map(day => <tr key={day.day}>
          <td>{day.day}</td><td><meter min={0} max={max} value={day.orders} aria-label={day.day} /> {day.orders}</td>
          <td>{money(day.value)}</td>
        </tr>)}</tbody>
      </table>
    </div>
    <h3 style={{ margin: '20px 0 10px' }}>Latest orders</h3>
    {!rows.length && <p>No orders yet.</p>}
    {rows.slice(0, 5).map(row => <Link key={row.id} className="btn btn-secondary"
      href={{ pathname: '/orders', query: { id: row.id } }}>{row.number} · {row.group} · {money(row.amount)}</Link>)}
  </>;
}
