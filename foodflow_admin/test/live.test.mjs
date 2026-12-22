import test from 'node:test';
import assert from 'node:assert/strict';
import { readRow, summarize } from '../src/lib/live.ts';

const midnight = Date.parse('2026-12-21T00:00:00+05:30');
const order = (orderStatus, total, time = midnight) => readRow('orders', 'id', {
  orderStatus, total, createdAt: { toMillis: () => time },
});

test('Indian placement days and completed totals are independent of active orders', () => {
  const result = summarize([order('completed', 100.11), order('cancelled', 200),
    order('pending', 300), order('completed', 1.22, midnight - 1),
    order('ready', 1, midnight - 8 * 86400000)], midnight);
  assert.equal(result.days.length, 7);
  assert.equal(result.days[5].value, 122);
  assert.equal(result.days[6].value, 10011);
  assert.equal(result.days[6].orders, 3);
  assert.equal(result.open, 2);
  assert.equal(result.incomplete, false);
});

test('invalid records are flagged and cannot create revenue', () => {
  const result = summarize([order('completed', -1), order('invalid', 1), readRow('orders','id',{})], midnight);
  assert.equal(result.incomplete, true);
  assert.equal(result.days[6].value, 0);
});

test('saved order lines and explicit availability survive mapping', () => {
  assert.deepEqual(readRow('orders', 'id', {items:[{name:'Tea', quantity:2}]}).items, ['Tea × 2']);
  assert.equal(readRow('products','id',{isAvailable:false}).group, 'Unavailable');
  assert.equal(readRow('products','id',{}).group, 'Unknown');
  assert.equal(readRow('users','id',{role:'business_owner'}).group, 'business_owner');
});
