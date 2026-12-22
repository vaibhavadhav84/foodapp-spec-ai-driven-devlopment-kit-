# Tasks — Production Firebase configuration

[Specification](spec.md) · [Plan](plan.md) · [Validation guide](quickstart.md)

Paths start at the repository root. Design references resolve beside this file. New paths are deliverables. [P] permits concurrent work within the batches below. Keep all test writes and fault simulations isolated. Do not deploy to production.

## Phase 1 — Setup

- [X] T001 Record Node, Flutter, Java, emulator and Firebase CLI prerequisites and run baseline checks from specs/003-production-firebase-configuration/quickstart.md. Record failures separately from candidate results.
- [X] T002 [P] Add placeholder-only registration examples for the five targets in config/firebase/inventory.example.json using contracts/environments.md. Document how operators supply reviewed values independently of builds.
- [X] T003 [P] Exclude local registration inputs, privileged credentials and operator evidence from version control in .gitignore and check for already tracked sensitive files without printing values.

## Phase 2 — Foundations

- [X] T004 Define the shared destination validation schema in config/firebase/inventory.schema.json using [data-model.md](data-model.md) (`Environment.Name`, `Environment.project ID`, `Environment.approved Auth destination`, `Environment.database`, `Environment.emulator mode`, `Environment.registration inventory`, `Environment.rules and index revisions`). Include package or bundle identity, web origin, app ID and project number checks.
- [X] T005 [P] Bind firebase.json to foodflow_customer/firestore.rules and firestore.indexes.json with explicit local Auth and Firestore emulator endpoints. Document separate ports for the existing rules suite.
- [X] T006 [P] Create specs/003-production-firebase-configuration/verification-matrix.md with mandatory check IDs by candidate, target and story, expected results, evidence location and an unverified default. Keep actual evidence outside the repository.

**Checkpoint** Validate example structure offline. Require an approved target before connected checks. Missing production access leaves production rows unverified without preventing isolated work.

## Phase 3 — US1 · Environment separation (P1, MVP)

**Goal** Prevent any application from silently connecting to the wrong destination. FR-001–002.

### Tests

- [X] T007 [P] [US1] Add offline inventory tests in foodflow_admin/test/destinations.test.mjs for duplicate registrations, missing inputs, mismatched project or platform, partial emulator routing and production emulator flags.
- [X] T008 [P] [US1] Test blocked Customer startup, absence of account access and successful corrected restart in foodflow_customer/test/firebase_startup_test.dart.
- [X] T009 [P] [US1] Test blocked Business startup after initialization failure and successful corrected restart in foodflow_business/test/firebase_startup_test.dart.

### Implementation

- [X] T010 [US1] Implement offline comparison of the approved inventory against generated options, native registrations and web inputs in scripts/verify-firebase.mjs. Reject mismatches before packaging and document invocation in specs/003-production-firebase-configuration/quickstart.md.
- [X] T011 [P] [US1] Replace shared IDs in foodflow_customer/lib/firebase_options.dart with selected Android and iOS registrations. Wire checks into foodflow_customer/android/app/build.gradle.kts and foodflow_customer/ios/Runner.xcodeproj/project.pbxproj. Gate startup and show recovery in foodflow_customer/lib/main.dart.
- [X] T012 [P] [US1] Select separate Business registrations in foodflow_business/lib/firebase_options.dart, validate through foodflow_business/android/app/build.gradle.kts and foodflow_business/ios/Runner.xcodeproj/project.pbxproj and replace catch-and-continue in foodflow_business/lib/main.dart with a blocked recovery screen.
- [X] T013 [P] [US1] Validate build inputs in foodflow_admin/next.config.ts and origin before service access in foodflow_admin/src/lib/firebase.ts. Remove embedded defaults, bind both services to one validated app and show safe startup errors in foodflow_admin/src/app/error.tsx.
- [X] T014 [US1] Compare the project owner’s signed-off test inventory with config/firebase/inventory.schema.json and the five actual registrations per contracts/environments.md. Record approval and revision before connecting.
  - Offline progress for T014 — Both Android configurations match the supplied foodflow-customer export. Each Gradle application ID matches exactly one distinct Firebase registration. Flutter tests passed (12 Customer, 6 Business). Native builds and connected verification remain pending. Both supplied iOS exports match their respective Xcode bundle IDs and the Android project ID, sender ID and storage bucket. All four mobile app IDs are distinct. Local source files and mobile.build.partial.json are in config/firebase/local/foodflow-customer/. The supplied Admin Web project ID, sender ID and bucket match the mobile project. Five distinct app IDs are recorded in all.build.partial.json alongside the mobile inputs. The user confirmed test and http://localhost:3000. Prepared ignored test.build.json revision test-60ff97b60a00 from supplied registrations and local rules/index hashes. The user approved all five registrations for testing on 2026-12-22. Reconstructed the approved inventory from the supplied exports and web configuration. Revision test-60ff97b60a00 passed the verifier. The test portal build passed. The authenticated Firebase app list matches all five approved IDs.
- [X] T015 [US1] Define the four candidate collection indexes in firestore.indexes.json per contracts/access-and-queries.md. Compare with existing deployed definitions and preserve unrelated indexes.
  - T015 comparison on 2026-12-22 — The original nam5 database had no indexes. The replacement Mumbai database (asia-south1) also had no indexes or field overrides before deployment.
- [X] T016 [US1] Have the authorized test operator prepare firestore.indexes.json in the isolated deployment. Confirm four ready indexes and query known fixtures before the first connected order.
  - All four Mumbai indexes reached READY. All four operator queries returned HTTP 200 with zero results for the synthetic probe ID. All four queries later returned exactly the same hosted test order using customer and merchant sessions.
- [ ] T017 [US1] Execute SC-001 using specs/003-production-firebase-configuration/quickstart.md section 2. Capture per-target destination checks, invalid-build failures, corrected starts and an isolated order visible to the test merchant and admin. Confirm no production routing.

**Independent test** Run the five valid targets and invalid variants against the approved inventory. Each invalid case blocks access before sign-in. Use an existing isolated store for the positive journey.

## Phase 4 — US2 · Account and store boundaries (P1)

**Goal** Enforce access at the service and remove stale private views across sessions. FR-003–005.

### Tests

- [ ] T018 [P] [US2] Extend foodflow_admin/test/merchant-review.test.mjs with every allowed and denied operation in contracts/access-and-queries.md including signed-out access, self-promotion, cross-store writes, suspension and immutable decisions. Check unchanged state after denial.
- [ ] T019 [P] [US2] Add session scenarios in specs/003-production-firebase-configuration/session-checks.md covering failed login, restoration, sign-out, account changes during reconnection and confirmed revocation with details open in all three apps.

### Implementation

- [ ] T020 [US2] Align foodflow_customer/firestore.rules with [data-model.md](data-model.md) (`Identity.Auth UID`, `Identity.trusted admin claim`, `Identity.role-specific profile`, `Identity.business association`), [data-model.md](data-model.md) (`Store.businesses ID`, `Store.ownerId`, `Store.status`, `Store.isOpen`) and [data-model.md](data-model.md) (`Review.merchantReviews keyed by store ID`, `Review.decision`, `Review.reviewer`, `Review.decision time and terms`). Preserve legacy IDs, enforce private review reads and atomic first decisions, and deny unauthorized profile, catalog and store changes.
- [ ] T021 [P] [US2] Scope customer subscriptions to the verified account and discard delayed responses on sign-out, identity changes and denial in foodflow_customer/lib/features/auth/data/auth_repository.dart.
- [ ] T022 [P] [US2] Recheck owner access on restoration and clear store listeners on suspension or identity change in foodflow_business/lib/features/auth/data/auth_repository.dart.
- [ ] T023 [P] [US2] Renew admin authority on session changes and handle confirmed denial by clearing protected views and subscriptions in foodflow_admin/src/components/AdminAccess.tsx, foodflow_admin/src/components/LiveRecords.tsx and foodflow_admin/src/lib/merchantReviews.ts.
- [ ] T024 [P] [US2] Document trusted operator roster comparison, isolated claim grant and removal, renewed-token checks and redacted evidence in specs/003-production-firebase-configuration/admin-access.md. Keep privileged credentials outside clients.
- [ ] T025 [US2] Implement the restricted operator utility in scripts/test-admin-claims.mjs per contracts/access-and-queries.md. Document installation and invocation in specs/003-production-firebase-configuration/admin-access.md. Verify target refusal, isolated grant, removal, renewal and restoration.
- [ ] T026 [US2] Run the actor matrix locally and against the isolated deployed rules per contracts/environments.md. Save the review race evidence. Run the rules suite and specs/003-production-firebase-configuration/session-checks.md against isolated accounts. Verify SC-002 including loss of access after renewal, two unrelated stores, and a concurrent review race with one durable outcome under SC-004.

**Independent test** Use synthetic identities and an existing application. Each permitted action succeeds, each forbidden action leaves records unchanged and no prior private state survives confirmed access loss.

## Phase 5 — US3 · Order synchronization (P1)

**Goal** Preserve one saved order and consistent history across three applications. FR-006–008.

### Tests

- [ ] T027 [P] [US3] Add interruption, restart, original-ID reconciliation, absent-order retry and atomic cart checks in foodflow_customer/test/order_recovery_test.dart.
- [ ] T028 [P] [US3] Cover queue transitions, store filtering, ordering and seven-day boundaries in foodflow_business/test/order_views_test.dart.
- [ ] T029 [P] [US3] Extend foodflow_admin/test/live.test.mjs with saved status changes, independent payment state, malformed legacy records and successful empty views.

### Implementation

- [ ] T030 [P] [US3] Implement [data-model.md](data-model.md) (`Order.orders ID`, `Order.userId`, `Order.businessId`, `Order.items`, `Order.orderStatus`, `Order.paymentStatus`, `Order.createdAt`, `Order.total`) in foodflow_customer/lib/core/services/order_repository.dart. Persist the account-scoped pending reference before submission, reconcile on restart and guard retry against duplicates. Show uncertain outcomes and retry controls in foodflow_customer/lib/features/checkout/presentation/screens/checkout_screen.dart.
- [ ] T031 [P] [US3] Align store history, active queue and acknowledgement handling in foodflow_business/lib/features/orders/data/order_repository.dart with saved transitions. Verify date filters in foodflow_business/lib/features/analytics/data/analytics_repository.dart.
- [ ] T032 [P] [US3] Verify and correct live detail updates, stale data handling, empty results and retry in foodflow_admin/src/components/Directory.tsx and foodflow_admin/src/components/LiveRecords.tsx.
- [ ] T033 [US3] Verify order creation, cancellation and merchant updates in foodflow_customer/firestore.rules against the saved order contract. Extend foodflow_admin/test/merchant-review.test.mjs to verify cart consumption, ownership and protected fields after retries.
- [ ] T034 [US3] Prepare the shared-clock capture procedure and timestamp columns in specs/003-production-firebase-configuration/verification-matrix.md per contracts/access-and-queries.md. Verify missing and late observation handling.
- [ ] T035 [US3] Verify candidate rules and indexes in an approved isolated deployment. Follow specs/003-production-firebase-configuration/quickstart.md section 3 steps 2–4 (six-view checks only in step 4) for all six views, ten timed journeys, fresh sign-ins and five interrupted submissions. Reuse T026 review evidence under the contract and record SC-003 and SC-004 evidence.

**Independent test** Start with an open store and seeded users. Each change appears within ten seconds, histories agree after reload, completed orders leave the queue and five interruptions produce five orders.

## Phase 6 — US4 · Release evidence (P1)

**Goal** Enable an independent reviewer to reproduce the release decision. FR-009–010.

### Tests

- [ ] T036 [P] [US4] Add missing, stale, failed, unverified, rerun and all-pass evidence cases in foodflow_admin/test/release-verdict.test.mjs using synthetic candidate IDs.
- [ ] T037 [P] [US4] Define disposable-project missing-index and restoration scenarios in specs/003-production-firebase-configuration/rehearsal.md with expected blocked verdicts and repeatable query checks.

### Implementation

- [ ] T038 [P] [US4] Implement the operator-side evidence validator in scripts/release-verdict.mjs using [data-model.md](data-model.md) (`Evidence.Candidate`, `Evidence.environment`, `Evidence.platform`, `Evidence.check ID`, `Evidence.timestamp`, `Evidence.reviewer`, `Evidence.expected and actual outcome`, `Evidence.verdict`, `Evidence.redacted evidence reference`, `Evidence.corrective action`, `Evidence.prior verified version`) and the mandatory matrix. Reject incomplete or stale coverage, preserve reruns and report blocking check IDs without personal data.
- [ ] T039 [P] [US4] Document prior build, registration, compatible rules and ready-index recovery order in specs/003-production-firebase-configuration/rollback.md. Include stop conditions for access regression and preservation of installed clients and existing records.
- [ ] T040 [US4] Execute specs/003-production-firebase-configuration/rehearsal.md in isolation. Restore the missing index, rerun the query and rehearse the prior configuration. Verify sign-in, denials, history and merchant review after restoration.
- [ ] T041 [US4] Audit production registrations, sign-in settings, roster, published rule revision and ready indexes against the reviewed inventory and isolated evidence using specs/003-production-firebase-configuration/contracts/environments.md. Use read-only inspection and record drift.
- [ ] T042 [US4] Follow specs/003-production-firebase-configuration/quickstart.md section 4 for read-only production authorized views across the six query groups. Record drift and unavailable checks.

**Independent test** Use a synthetic complete matrix and remove one row. Only the complete passing matrix permits readiness. Confirm with a restoration rehearsal before any real release verdict.

## Phase 7 — Final regression and cross-cutting checks

- [ ] T043 Update specs/003-production-firebase-configuration/quickstart.md with final commands and rerun Flutter checks, Node tests, emulator regression and the portal production build for the reviewed candidate. Reopen affected checks if the candidate changes.
- [ ] T044 Compare FR-001–010 and SC-001–005 against specs/003-production-firebase-configuration/verification-matrix.md and constitution 1.1.0. Record redacted pass, fail and unverified summaries, invalidate stale results and withhold release on any gap.

## Phase 8 — Independent release verdict

- [ ] T045 Run scripts/release-verdict.mjs against the candidate evidence. Have an independent reviewer reproduce SC-005, including the omitted-row case. Record the actual verdict and remediation even when blocked.

## Dependencies and execution order

Setup T001 → T002/T003 → T004 → T005/T006 → US1 → US2 → US3 → US4 → regression → independent review. This is the integration order. Independent tests can use isolated fixtures after foundations. Run each story’s tests before implementation and repeat them before its checkpoint.

- US1 establishes safe destinations for connected work. T010 precedes client integration.
- US2 requires verified isolated destinations. T020 precedes session checks. US3 client work follows US2 to avoid competing edits to the same listeners and rules.
- US3 requires the authorized roles and test accounts from US2. T033 follows the client changes. T035 requires ready test indexes.
- US4 can develop its validator with synthetic evidence after T006. T040 and T041–T042 follow integration checks. T045 follows T043 and T044. Repeat final review after any affected reruns. Never infer a production pass from emulator results.

## Parallel examples

| Story | Concurrent tasks after prerequisites |
|---|---|
| US1 | T007–T009, then T011–T013 after T010 |
| US2 | T018–T019, then T021–T024 after T020 |
| US3 | T027–T029, then T030–T032 |
| US4 | T036–T037, then T038–T039 |

## Implementation strategy

Deliver phases 1–3 as the destination-isolation MVP. Demonstrate blocked misconfiguration and corrected startup before expanding to authorization, synchronized orders and release evidence. All four stories are P1. MVP completion alone cannot authorize production release.
