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

Reviewed against constitution 1.0.0. Private decisions, trusted reviews, server-acknowledged changes, preserved legacy IDs and a cross-client acceptance path meet its four principles. Plan approved under delegated review. Risks to validate are client cache behavior, simultaneous decisions and the number of store-specific catalog reads.
