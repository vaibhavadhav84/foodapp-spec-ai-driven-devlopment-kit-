# Merchant onboarding tasks

## Setup and foundation

- [x] T001 Record the accepted product policy, private data contract and release checks under specs/001-merchant-onboarding-approval.
- [ ] T002 Protect identity, atomic application creation, approval transitions, private reviews and parent-store reads in foodflow_customer/firestore.rules per data-model.md Profile.role, Profile.businessId, Store.ownerId, Store.status, Store.isOpen, Review.ownerId, Review.status, Review.reviewedBy, Review.reviewedAt, Review.commissionRate and Review.rejectionReason (FR-001 through FR-007).

## Merchant application (US1)

- [ ] T003 [P] [US1] Implement authenticated resumable application submission and reactive management gating in foodflow_business/lib/features/auth and the business app entry per data-model.md Profile.businessId and Store.status (FR-001, FR-002, FR-006, FR-007).
- [ ] T004 [P] [US1] Restrict discovery, menus, direct links and confirmation to authorized persisted data in foodflow_customer/lib (FR-002, FR-006).

## Application decision (US2)

- [ ] T005 [P] [US2] Connect the admin queue, authorization and decision UI in foodflow_admin/src to the private review contract including concurrent and legacy decisions (FR-003 through FR-007).

## Verification

- [ ] T006 Verify transactional rules and actor visibility against a local emulator, with repeatable tests under foodflow_admin/test (SC-001 through SC-005).
- [ ] T007 Run Flutter and admin checks, compare implementation with all seven requirements and record outstanding device acceptance in quickstart.md.

T003, T004 and T005 can proceed independently against the shared contract while T002 is written. T006 and cross-app verification require the integrated changes. US1 can be checked with a pending applicant; US2 can be checked independently with seeded pending records.
