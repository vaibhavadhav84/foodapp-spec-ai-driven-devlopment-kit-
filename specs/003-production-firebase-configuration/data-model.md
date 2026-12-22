# Data model

The first and last entities are operational records outside the client database. Preserve all existing document IDs.

| Entity | Fields and relationships | Invariants and transitions |
|---|---|---|
| Environment | Name, project ID, approved Auth destination, database, emulator mode, registration inventory, rules and index revisions | One project per deployed environment. Five unique app IDs keyed by app and platform. Unvalidated → verified or blocked. Recheck after change. |
| Identity | Auth UID, trusted admin claim, role-specific profile, business association | Signed out → verifying → authorized or denied. Renewed identity replaces prior scope. Profile role grants no administrative rights. |
| Store | businesses ID, ownerId, status, isOpen | Pending → active or rejected. Suspension removes trading access. Approval alone never opens a store. Preserve existing legacy IDs. |
| Review | merchantReviews keyed by store ID, decision, reviewer, decision time and terms | First committed decision is authoritative. Only applicant and admins read private terms. |
| Order | orders ID, userId, businessId, items, orderStatus, paymentStatus, createdAt, total | Customer submits against an open active store and consumes their cart atomically. Exercise pending → accepted → preparing → ready → completed. Rejection and cancellation leave the active queue. Fulfilment does not confirm payment. |
| Evidence | Candidate, environment, platform, check ID, timestamp, reviewer, expected and actual outcome, verdict, redacted evidence reference, corrective action, prior verified version | Unverified → pass or fail. Append reruns and preserve prior results. Changed candidate invalidates affected results. Every mandatory check must have a current pass. |

Missing optional display fields remain unknown. Missing ownership or identity never grants access. Reconcile an interrupted submission by its original order ID before allowing another attempt. If unresolved, show uncertainty and retain the reference across restart.
