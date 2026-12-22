# Feature Specification: Admin live data integration

**Feature** 002 · **Created** 2026-12-21 · **Status** Ready for planning

Administrators need to trace a customer order through fulfilment and reconcile the dashboard with actual store activity. Replace sample operational views while preserving merchant review.

## User Scenarios & Testing

### User Story 1 - Trace an order (Priority: P1)

An administrator investigates a support request using the same order number the customer sees.

**Independent test** Place an order, open it in the portal, change its status as the merchant and sign back in as the administrator.

**Acceptance scenarios**
1. Given two stores, when an administrator filters by store and status and searches by order number, only matching orders appear. Details show the saved store, items, quantities, total, time and current status.
2. When the merchant marks the order ready, the open detail updates and a fresh sign-in shows the same result.
3. When access is revoked, all private lists and open details disappear. A customer or merchant opening the same portal link sees no admin records.

### User Story 2 - Reconcile the dashboard (Priority: P1)

An administrator checks daily activity and follows recent orders into their details.

**Independent test** Create three orders today worth ₹100, ₹200 and ₹300. Complete the first, cancel the second and leave the third pending.

**Acceptance scenarios**
1. The dashboard shows three placed today, one active and ₹100 in completed order value. The seven-day chart agrees with the order list for each day.
2. When the pending order completes, the active count falls to zero and completed value rises to ₹400. Reloading preserves both results.
3. When order access fails, affected figures show unavailable and retry. Merchant review remains usable if still authorized.

### User Story 3 - Inspect accounts and menus (Priority: P2)

An administrator verifies the account role and product availability behind a support request.

**Independent test** Use two stores with identically named products and accounts with different roles.

**Acceptance scenarios**
1. Searching by account name or email and filtering by role returns matching profiles with their saved roles.
2. Filtering by store and availability isolates the intended product. A merchant price or availability change appears in that store alone and survives reload.
3. Empty results explain whether the directory is empty or filters excluded all records. Clearing filters restores the full accessible list.

### Edge Cases

- A missing store name leaves the saved store identifier visible. A removed product never changes historical order items.
- Unknown statuses remain visible as unknown. Missing dates or invalid amounts flag affected summaries as incomplete. Never substitute a current date or a zero price.
- A deleted record closes its detail with an explanation. An interrupted connection marks old results stale until a successful refresh.

## Requirements

### Functional Requirements

- **FR-001** Restrict platform views to verified administrators. Clear private data and stop updates on sign-out, account change or loss of authority, including during loading.
- **FR-002** Provide newest-first orders with the search, filters and details in story 1. Every matching record must be reachable beyond the first page.
- **FR-003** Show the five newest orders with links to details, actual store counts by approval status and the existing merchant review actions.
- **FR-004** Show daily order counts and completed order value for today and the previous six calendar days by placement time in Asia/Kolkata. Count all placed orders once. Sum saved final totals only for completed orders. Show the current count of pending, accepted, preparing and ready orders across all dates. Refresh at midnight.
- **FR-005** Label completed value separately from payment and earnings. Omit platform revenue until verified earnings records exist.
- **FR-006** Show searchable accounts and store-specific menus as in story 3, including product name, price and availability. Exclude private review terms from these views.
- **FR-007** Distinguish loading, empty, filtered, incomplete, stale, denied and failed results. Allow retry after transient failures without duplicating rows. Never substitute sample data.
- **FR-008** Keep new views read-only. Remove simulated account actions and keep preview settings outside live navigation. Preserve existing authorized merchant decisions.

### Key Entities

- **Order** links a customer and store to saved line items, final total, placement time and fulfilment status.
- **Store** identifies the merchant, approval status and associated menu products.
- **Account** identifies a user by name, email and assigned role.
- **Product** belongs to a store and carries a price and availability.

## Success Criteria

### Measurable Outcomes

- **SC-001** In ten connected trials, each saved order or product change appears within ten seconds without manual reload and matches after sign-in.
- **SC-002** Across seven days including midnight boundaries, cancellations, rejections and multiple pages, all counts match source orders and completed totals agree to the paisa.
- **SC-003** No private records remain visible after any tested sign-out, account switch or confirmed denial. No live view shows sample records.
- **SC-004** An administrator can locate the correct order and store-specific product within one minute each among 100 orders and 50 products.
- **SC-005** After a simulated interruption, one successful retry restores the correct records without duplicates. A pending merchant can still be reviewed and the saved decision survives reload.

## Assumptions

The existing administrator role and customer and merchant records are authoritative. Reporting uses INR and Indian calendar days. Account enforcement, persistent platform settings, exports, settlements and changes to mobile workflows are separate work.

## Specification review

Ready for planning. The scenarios cover authorized access, denial, recovery and cross-app verification. Read-only access avoids introducing new privileges. Reporting uses recorded order totals and makes no claim about payments received.
