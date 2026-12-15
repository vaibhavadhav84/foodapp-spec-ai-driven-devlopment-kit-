# Merchant onboarding tasks

## Phase 1 — Setup

- [x] T001 Review the specification, contract and plan in specs/001-merchant-onboarding-approval against constitution 1.1.0 and record the opening policy.

## Phase 2 — Shared authorization

- [x] T002 Enforce atomic application creation and private decisions in foodflow_customer/firestore.rules per data-model.md Profile.role, Profile.businessId, Store.ownerId, Store.status, Store.isOpen, Review.ownerId, Review.status, Review.reviewedBy, Review.reviewedAt, Review.commissionRate, Review.rejectionReason, Order.orderStatus and Order.paymentStatus (FR-001 through FR-008).

## Phase 3 — US1 Apply for a store (P1)

- [x] T003 [P] [US1] Verify registration, resumption, status changes and session cleanup in foodflow_business/lib/features/auth/data/auth_repository.dart and its controller per data-model.md Profile.businessId and Store.status (FR-001, FR-002, FR-006, FR-007, FR-009).
- [x] T004 [P] [US1] Check active-only visibility in foodflow_customer/lib/core/services/menu_repository.dart and isolate authenticated sessions in foodflow_customer/lib/features/auth and cart controllers (FR-002, FR-006, FR-009).

Check a returning pending owner and an unrelated customer independently using SC-001 and SC-004.

## Phase 4 — US2 Decide an application (P1)

- [x] T005 [P] [US2] Verify private decisions and handle stale or failed reviews in foodflow_admin/src/lib/merchantReviews.ts and foodflow_admin/src/components/BusinessApprovalModal.tsx. Label isolated admin samples (FR-003 through FR-007, FR-009).

Seed pending records and compare two reviewers and the returning owner per SC-002, SC-003 and SC-005.

## Phase 5 — US3 Open the store (P1)

- [x] T006 [P] [US3] Remove empty-store sample fallbacks in foodflow_business/lib/features/{orders,menu,analytics}/data and exercise new owner sessions in foodflow_business/test/widget_test.dart (FR-009, SC-007).
- [x] T007 [P] [US3] Check opening and the persisted cart at checkout in foodflow_customer/lib/core/services/order_repository.dart and cover retries in foodflow_customer/test/merchant_visibility_test.dart per data-model.md Store.isOpen, Order.orderStatus and Order.paymentStatus (FR-008, SC-006).

Start with a closed approved store. Verify zero sales, a refused order and successful submission after opening.

## Phase 6 — Integrated verification

- [x] T008 Exercise allowed and denied operations, decision conflicts and first-order handoff in foodflow_admin/test/merchant-review.test.mjs (SC-001 through SC-006).
- [x] T009 Run Flutter analysis and tests, build the portal, check task coverage and record results and remaining device checks in specs/001-merchant-onboarding-approval/quickstart.md (SC-001 through SC-007).

## Dependencies and implementation strategy

T001 establishes scope. T002 defines the shared boundary. T003, T004 and T005 can run independently against that contract. T006 follows T003 and T007 follows T004. Run T008 against the integrated rules before closing T009. Keep registration and review usable independently of first-order checkout.

## Phase 7: Convergence

- [x] T010 Enforce cart consumption with order creation in foodflow_customer/firestore.rules and test replay and standalone writes in foodflow_admin/test/merchant-review.test.mjs per FR-008 and data-model.md first order boundary (partial).
- [x] T011 Require the active owner to open a store in foodflow_customer/firestore.rules, preserve admin suspension and test reopening in foodflow_admin/test/merchant-review.test.mjs per FR-008 and data-model.md Store.isOpen (contradicts).
