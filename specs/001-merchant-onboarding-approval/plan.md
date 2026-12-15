# Merchant onboarding implementation plan

**Spec** [Approved requirements](spec.md) · **Date** 2026-12-14 · **Git branch** `feature/foodflow-apps`

## Summary

Use the existing Flutter, Next.js and Firebase clients. The shared authorization rules protect private information and govern both halves of an approval. Keep the initial store closed until its owner opens it.

## Technical context and structure

- `foodflow_business/lib/features/auth` owns registration, recovery and management entry. GetX must release operational subscriptions when access ends.
- `foodflow_admin/src` owns reviewer authentication, shared queue, merchant details and the decision form. Preserve the existing console layout.
- `foodflow_customer/lib` owns approved-store discovery, store-scoped menu queries, direct access and accurate order submission feedback.
- `foodflow_customer/firestore.rules` enforces the [record contract](data-model.md). A local Firestore emulator exercises both accepted and denied operations.
- [Research](research.md), [interaction contract](contracts/merchant-review.md) and [validation guide](quickstart.md) cover design and release checks.

## Constitution check and design review

Reviewed and approved under delegated authority on 2026-12-15 against constitution 1.1.0.
The earlier review covered the first four principles. This revision addresses empty states,
session changes and the difference between approval and opening.

| Principle | Design and evidence required |
|---|---|
| I. Authorized actors | Enforce owner and reviewer access in rules. Revoke stale app subscriptions and test private reads. |
| II. Durable outcomes | Use transactions for applications, review decisions and the first checkout. Check failure, duplicate attempts and concurrent decisions. |
| III. Shared contracts | Use the existing store ID for older records. Verify review and discovery using the same ID. Require an open store when creating an order. |
| IV. Complete journey | Run the emulator and Flutter checks, build the portal and record any outstanding device checks in the validation guide. |
| V. Demo isolation | Remove automatic demo sign-in and operational sample fallbacks. Identify any sample-only admin content and keep it isolated from live writes. |

Changes remain within onboarding through first order submission. The selected design uses existing
Firebase Auth and Firestore infrastructure. Store-scoped catalog reads scale with the number of
active businesses and require measurement before broad rollout.
