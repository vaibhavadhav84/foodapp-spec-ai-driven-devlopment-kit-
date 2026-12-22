# Admin read contract

The portal requires a signed-in administrator with the admin claim. On identity change or confirmed access loss, unmount protected views. Wait for a server snapshot, replace by document ID on each update and clear rows on failure. Show stale connection or retry separately from successful empty results.

| Route | Inputs | Result |
|---|---|---|
| / | businesses, orders | Status counts, merchant review, recent links and seven Indian calendar days |
| /orders | orders, businesses | Search number, filter store and status, inspect saved items |
| /users | users | Search name or email and filter role |
| /menu | products, businesses | Search product and filter store and availability |

Customer checkout creates orders. Merchant fulfilment and menu edits update the corresponding rows. Only existing merchant decision controls write from this portal. No preview settings or simulated account mutations.
