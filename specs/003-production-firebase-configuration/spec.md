# Feature Specification: Production Firebase configuration

**Feature** 003-production-firebase-configuration  
**Working branch** feature/foodflow-apps  
**Created** 2026-12-22  
**Status** Ready for planning

FoodFlow customers, merchants and administrators need a consistent view of each order while their private records remain isolated. Release operators need evidence that all three applications use the intended Firebase project and enforce the same access boundaries.

## User Scenarios & Testing

### User Story 1 - Keep testing separate from live operations (Priority: P1)

A release operator verifies the destination of every application before allowing a release. A wrong destination could expose customer records or send test orders to real merchants.

**Independent test** Compare the Customer and Business apps on Android and iOS and the Admin Portal in a browser against the approved destination for each environment.

**Acceptance scenarios**

1. Given a test environment, when a customer places an order, the intended test merchant and test administrator see it. No production record changes.
2. Given one missing, mixed or unexpected destination, when the affected app starts, it blocks sign-in and data access and identifies the configuration problem. Correcting the destination restores access after restart.
3. Given production settings, when an operator checks the release candidate, every application identifies the approved live destination and rejects local test services.

### User Story 2 - Protect each account and store (Priority: P1)

A customer, two unrelated merchants and an administrator share one environment. Each needs access appropriate to their duties.

**Independent test** Use separate accounts to attempt permitted and forbidden reads and changes against the same order, store and application. Repeat after signing out and swapping accounts.

**Acceptance scenarios**

1. Valid credentials open the appropriate workspace. Invalid credentials and signed-out sessions cannot open private records. A customer cannot read another customer's order or approve a store.
2. An authorized merchant can fulfil its order. The other merchant cannot view or modify that order. Neither can grant itself approval or administrator access.
3. A designated administrator can review applications and inspect platform records. Once removal of their authority is confirmed, open details disappear, updates stop and a fresh sign-in denies administrative access.
4. The applicant and authorized reviewer can read private review terms. A public listing and an unrelated signed-in account reveal none of those terms.

### User Story 3 - Follow the same order across applications (Priority: P1)

A merchant needs to receive an order promptly. The customer and support team need to see the saved fulfilment status without manual refresh.

**Independent test** Use an approved open store in an isolated environment. Place one order, accept it, mark it ready and complete it. Compare the order identifier and saved status in all three applications after each change and after signing back in.

**Acceptance scenarios**

1. A submitted order appears once in customer history, the correct merchant queue and the portal. Completion removes it from the active queue and retains it in history.
2. If connectivity fails during submission, the customer sees an uncertain outcome. Reconnecting and checking the saved order before retrying leaves one order.
3. If an order view cannot load, it explains the failure and offers recovery. After repair, retry shows the correct records. A successful empty search stays empty.

### User Story 4 - Decide whether to release (Priority: P1)

The release operator needs to distinguish a successful local test from verified production readiness.

**Independent test** Compare the release report with each target environment. In an isolated environment, withhold one required index, then restore it and repeat the affected query.

**Acceptance scenarios**

1. A missing or unfinished index, unexpected permission, failed journey or unverified mandatory check blocks a ready verdict. The report identifies the affected app, environment and corrective action.
2. After correction, a successful rerun records fresh evidence. A reviewer can reproduce the verdict and identify the last verified configuration and recovery procedure.

### Edge Cases

- An account changes during reconnection. Delayed results from the previous account must never appear.
- Two reviewers decide the same application concurrently. Only the first saved outcome survives reload.
- A legacy record lacks optional details. It remains readable by authorized users without granting additional rights.
- A target environment is inaccessible. Record the check as unverified and keep its release blocked.

## Requirements

### Functional Requirements

- **FR-001** The release operator must obtain the reviewed registration inventory from the project owner and record the approved Firebase project and application identity for each supported platform and environment. Authentication and records must use the same intended project within each environment.
- **FR-002** Isolate development and test activity from production. Reject missing or mismatched destinations before access. Never silently select a live destination or display sample records after failure.
- **FR-003** Verify sign-in, failed sign-in, session restoration, sign-out and account switching in all three applications. Stop private updates and clear protected views when identity changes or access is lost.
- **FR-004** Repeat the authorization suite locally and verify deployed Firestore security rules in an isolated test project with repeatable allowed and denied reads and writes for signed-out users, customers, store members, unrelated merchants and administrators. Enforce ownership, store membership and review privacy independently of visible controls.
- **FR-005** Restrict administrator grants and removal to trusted operators. Compare the production roster read-only. Exercise grant, removal and renewed sessions only with designated isolated accounts. Editing a profile must never grant privileges.
- **FR-006** Inventory required composite indexes and verify readiness against each deployed target. Exercise six groups in isolation and confirm authorized reads on deployed targets. The groups are customer history newest first, store history newest first, active orders by store and status, seven-day store analytics, admin orders and stores, and admin users and menu. Compare results with known records and confirm ordering, filters and empty cases.
- **FR-007** Synchronize saved orders and fulfilment changes across authorized sessions. Preserve separate approval, store opening, order and payment states. Never treat an order receipt as proof of payment or acceptance.
- **FR-008** Distinguish pending, failed and confirmed operations. Reconcile interrupted submissions and competing decisions against saved outcomes before retry. Preserve supported existing records.
- **FR-009** Record the build, environment, date, reviewer, expected and observed results, and pass, fail or unverified verdict for each required check. Exclude credentials and personal data. Document rollback and rehearse restoration in isolation before release.
- **FR-010** Require all mandatory checks to pass before declaring production ready. Confirm deployed configuration, rules, index readiness and permitted production reads directly. Keep synthetic orders, denied-write tests and failure simulations in isolated environments.

### Key Entities

- **Environment** associates one approved project with its application registrations, access policy and required indexes.
- **Account and membership** identify a signed-in person, their permitted stores and separately granted administrator authority.
- **Store and application** distinguish public availability from private review information and approval.
- **Order** connects one customer and store with saved items, fulfilment status and payment state.
- **Release record** links a candidate version to evidence, unresolved failures and a recoverable prior configuration.

## Success Criteria

### Measurable Outcomes

- **SC-001** All five application and platform combinations match their approved destinations. Every deliberately invalid combination blocks access. Zero test orders appear in production.
- **SC-002** Every permitted action in story 2 succeeds and every prohibited action fails without changing protected records. Zero prior-account records remain visible after confirmed access loss or account switching.
- **SC-003** In ten connected test journeys, each saved order and fulfilment change appears in every applicable view within ten seconds of the submitting client receiving server acknowledgement. Stop timing at the first visible matching state in each receiving view. All ten histories agree after fresh sign-in.
- **SC-004** All six view groups in FR-006 return the expected records. Five interrupted submissions yield exactly five orders. Two competing decisions yield one durable verdict.
- **SC-005** An independent reviewer reaches the same release verdict from the recorded evidence. Every deliberately omitted check blocks readiness. One restoration rehearsal returns all affected views to their last verified behavior.

## Assumptions

- Android and iOS are supported for both mobile apps. The admin experience runs in a browser. The ten-second target follows feature 002.
- An authorized operator supplies approved project identities, test accounts and access to release evidence. Existing project names alone do not establish the production destination.
- Existing sign-in methods and merchant workflows remain in scope. New authentication providers, payment processing, notifications and changes to business policy are separate features.

## Specification review

Approved for planning against constitution 1.1.0. The scenarios cover authority, durable outcomes, shared records, end-to-end evidence and isolation of test activity. Production readiness remains unverified.
