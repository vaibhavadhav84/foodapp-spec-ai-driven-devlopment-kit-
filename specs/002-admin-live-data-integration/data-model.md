# Read model

Document IDs identify rows. Use businessId to resolve businesses.name, falling back to the ID. Store status is pending, active, rejected or suspended. Opening is independent of approval.

- orders reference userId and businessId. Display orderNumber, createdAt timestamp, total in INR and saved items with name and quantity. Pending, accepted, preparing and ready are active orderStatus values. Completed contributes value. Cancelled and rejected count only toward placements. Unknown status stays unknown. Payment is independent.
- users expose name, email and role for display. Missing fields confer no authority.
- products expose businessId, name, price in INR and boolean isAvailable. Missing availability is unknown.
- Require finite nonnegative amounts. Flag invalid totals and missing dates as incomplete. Recompute the seven-day window at Indian midnight. No derived data is written back.
