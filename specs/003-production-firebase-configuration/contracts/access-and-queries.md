# Access and query contract

Apply authorization to each protected operation, including direct requests independent of navigation.

| Actor | Allowed | Denied |
|---|---|---|
| Signed out | Public active catalog | Private orders, applications, profiles and protected writes |
| Customer | Own profile, cart, checkout, history and pending cancellation | Other accounts, fulfilment, review and self-promotion |
| Applicant | Own application and review | Other private terms, self-approval and trading before activation |
| Active owner | Own menu, opening, order queue and fulfilment | Other stores’ private data and changes to order ownership |
| Verified admin | Platform directories, private reviews and existing merchant decisions | Client-side grant of privileges or overwrite of a saved decision |
| Trusted operator | Review authorized identities and grant or remove claims outside clients | Embedding privileged credentials in a client |

For each actor test both allowed and denied operations in isolation. Confirm unchanged state after denial. On account change or confirmed loss, clear private views, stop subscriptions and discard delayed responses. Recheck grants after token renewal and fresh login. An unavailable authority check blocks protected views.

## Six view groups

Candidate collection-scope indexes for orders are listed in field order. Verify against deployed definitions and real queries before declaring readiness.

| View | Query or index shape | Expected result |
|---|---|---|
| Customer history | userId ASC, createdAt DESC | Own orders newest first |
| Store history | businessId ASC, createdAt DESC | Own store newest first |
| Active queue | businessId ASC, orderStatus ASC, createdAt DESC | Pending, accepted, preparing and ready only |
| Seven-day analytics | businessId ASC, createdAt ASC | Store records within the requested interval |
| Admin orders and stores | orders and businesses collection reads | Saved status, totals and store state |
| Admin users and menu | customers, businessOwners and products collection reads | Saved roles and product availability |

The final two groups split admin directories for SC-004. Existing portal filtering is local. No additional composite index is proposed for those reads. For every group test matching, excluded and empty cases. Missing indexes, denied access and network failures must be distinguishable from successful empty results.

## Administrator lifecycle

The trusted operator uses a restricted Firebase Admin SDK utility outside the portal. It accepts an approved isolated project, designated test UID and explicit inspect, grant or remove action. Default to inspection. Refuse mutations for unknown projects, production, mismatched credentials or accounts outside the approved test roster.

Inspect the current claims, preserve unrelated claims, set the boolean admin claim for grant or remove only that claim for removal. Read back the result and repeat the action to verify idempotence. After each change force token renewal and fresh sign-in. Confirm the granted account can inspect platform records and the removed account loses open details, listeners and protected queries. Record only anonymous run labels, action, time and result. Restore the initial test state.

## Synchronization measurement

Use a shared capture clock for the submitting client’s server acknowledgement and each receiving view’s first visible saved state for the same order and transition. Record both timestamps, view, anonymized order label and elapsed time. A matching remote state already visible at acknowledgement has zero delay. Exclude optimistic local renders. A missing observation is unverified. Any delay over ten seconds fails SC-003.

## Review evidence reuse

Run the competing-review check once per candidate in the isolated authorization suite. Reference that evidence for SC-004 only when build, environment and rule revision match. Rerun on drift or missing evidence.
