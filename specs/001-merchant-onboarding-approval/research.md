# Onboarding design decisions

| Decision | Reason and alternative considered |
|---|---|
| Reuse the existing business collection and owner profile. Use the owner's ID for new store records. | One logical submission survives retries. Existing stores retain their IDs. Random IDs on every attempt could duplicate applications. |
| Use trusted reviewer claims. | A mutable profile field cannot establish review authority. Provision reviewers in a trusted environment and refresh their sign-in token. |
| Write the decision and store status together. | A transaction can resolve simultaneous reviews and acknowledge only a saved outcome. Independent writes can split status from terms. |
| Keep contacts in private user profiles and decisions in private review records. | Approved business documents are readable by customers. Public store documents cannot also hold confidential review terms. |
| Read products for known active businesses. | Customer searches must prove parent-store approval. The existing global product query cannot establish it. This approach incurs extra reads as the active catalog grows. Measure catalog size before introducing a search index. |

Sources: [Firebase custom claims](https://firebase.google.com/docs/auth/admin/custom-claims), [atomic operations](https://firebase.google.com/docs/firestore/manage-data/transactions), [query authorization](https://firebase.google.com/docs/firestore/security/rules-query).

## Review on 2026-12-15

- **Opening.** The original order rule checked approval alone. Recheck both approval and explicit opening when saving the order. A stale client can outlive a store closure. Re-read the cart in the same transaction so retries cannot consume it twice.
- **Session changes.** Scope subscriptions to the authenticated user and approved store. Clear old values on identity changes. Keeping listeners alive can restore the previous account's data.
- **Empty results.** Use actual empty lists and zero sales on first opening. Prefilled samples would falsely suggest a real customer order. Identify demonstration pages separately in the admin console.
