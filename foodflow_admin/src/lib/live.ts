const active = ['pending', 'accepted', 'preparing', 'ready'];
const statuses = [...active, 'completed', 'cancelled', 'rejected'];
const dayKey = new Intl.DateTimeFormat('en-CA', { timeZone: 'Asia/Kolkata' });
const rupees = new Intl.NumberFormat('en-IN', { style: 'currency', currency: 'INR' });

export function money(paisa: number | null) {
  return paisa === null ? 'Unavailable' : rupees.format(paisa / 100);
}

function amount(value: unknown) {
  if (typeof value !== 'number' || value < 0) return null;
  const paisa = Math.round(value * 100);
  return Number.isSafeInteger(paisa) ? paisa : null;
}

function label(value: unknown, fallback = 'Unknown') {
  return typeof value === 'string' && value.trim() ? value.trim() : fallback;
}

export type Source = 'users' | 'products' | 'orders';

export function readRow(source: Source, id: string, data: Record<string, unknown>) {
  const stamp = data.createdAt;
  const time = stamp && typeof stamp === 'object' && 'toMillis' in stamp &&
    typeof stamp.toMillis === 'function' ? Number(stamp.toMillis()) : NaN;
  const status = label(data.orderStatus);
  return {
    id,
    store: label(data.businessId, ''),
    name: label(data.name, id),
    email: label(data.email, ''),
    phone: label(data.phone, ''),
    deletionPending: data.deletionPending === true,
    number: label(data.orderNumber, id),
    date: Number.isFinite(time) ? time : null,
    amount: amount(source === 'products' ? data.price : data.total),
    group: source === 'users' ? label(data.role)
      : source === 'products' ? (data.isAvailable === true ? 'Available' : data.isAvailable === false ? 'Unavailable' : 'Unknown')
      : statuses.includes(status) ? status : 'Unknown',
    items: Array.isArray(data.items) ? data.items.map(item =>
      label(item?.name) + ' × ' + (Number.isInteger(item?.quantity) ? item.quantity : '?')) : [],
  };
}

export type Row = ReturnType<typeof readRow>;

export function summarize(rows: Row[], now: number) {
  const days = Array.from({ length: 7 }, (_, index) => ({
    day: dayKey.format(now - (6 - index) * 86400000), orders: 0, value: 0,
  }));
  let open = 0;
  let incomplete = false;
  for (const row of rows) {
    if (active.includes(row.group)) open++;
    if (row.group === 'Unknown' || row.date === null || row.amount === null) incomplete = true;
    if (row.date === null) continue;
    const key = dayKey.format(row.date);
    const day = days.find(entry => entry.day === key);
    if (!day) continue;
    day.orders++;
    if (row.group === 'completed' && row.amount !== null) day.value += row.amount;
  }
  return { days, open, incomplete };
}
