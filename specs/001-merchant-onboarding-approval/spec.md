# Merchant onboarding and admin approval

**Branch** `feature/foodflow-apps`
**Created** 2026-12-14
**Status** Approved for implementation under delegated product review
**Input** Merchant onboarding and admin approval

## User Scenarios & Testing

### User Story 1 — Apply to operate a store (P1)

A new merchant can submit one application, leave, and return to see its status. This gives the merchant a clear answer about whether FoodFlow received the application.

**Independent test.** Register a new owner, submit a store, close the app, and sign back in. Verify that the owner sees the same pending application and a reviewer can find exactly one submission.

1. Given a new merchant, when they supply their name, email, phone, business name and business type and complete account registration, then they see a pending application linked to their account.
2. Given an interrupted submission, when the merchant signs back in and retries, then they can finish with the same account and at most one application. The app displays confirmation only after the submission is recorded.
3. Given a pending application, when a customer browses, searches, opens a direct store or product link, or attempts to order, then the store and its menu are unavailable to that customer.

### User Story 2 — Decide a pending application (P1)

An authorized platform admin reviews the merchant and store details and makes one durable decision. The merchant and other reviewers can then rely on the same outcome.

**Independent test.** Start with two pending applications. Approve one and reject the other. Open fresh admin and merchant sessions and verify both decisions.

1. Given a pending application, when an admin opens it from the queue, then they see the submitted merchant name, email, phone, business name and type.
2. Given an approval with a valid commission rate, when the decision is saved, then the store becomes active, the rate is recorded and the application leaves the pending queue. The owner can enter store management and customers can discover the store.
3. Given a rejection with a written reason, when the decision is saved, then the merchant sees the reason on return, the application leaves the queue, and the store stays unavailable to customers.
4. Given simultaneous reviews, when one decision has already been saved, then a later attempt shows the recorded outcome and preserves its reviewer, time and terms.

### User Story 3 — Open an approved store (P1)

A newly approved owner sees their own empty workspace and chooses when to start taking orders.

**Independent test.** Start with an approved, closed store. Verify its empty workspace, attempt checkout, open the store, and submit again.

1. Given an approved closed store, when a customer tries to order, then the cart remains available and the customer sees that ordering is unavailable.
2. Given an open approved store with an available item, when checkout succeeds, then both parties can identify the same pending order with payment outstanding.
3. Given a signed-in owner, when the session ends or access is revoked, then the store workspace closes and its records disappear. A subsequent login failure shows an error.

### Edge Cases

- If a submission or decision cannot be confirmed, show the failure or current status and allow a safe retry.
- A merchant who signs in on another device sees the same application. Another merchant, a customer and a signed-out visitor cannot read its private details or decide it.
- Existing active stores continue operating. Previously suspended stores stay suspended. Previously pending applications remain reviewable even if older records lack optional details.
- A blank rejection reason or an invalid commission rate keeps the application pending and explains the correction.

## Requirements

### Functional Requirements

- **FR-001** A merchant must be able to submit the five application details in Story 1 and resume an interrupted registration with the same account. A repeat submission for that application must produce one review entry.
- **FR-002** Each new application must start pending. The merchant must be able to read their own status after signing back in. Access to store operations, customer discovery, menu access and ordering must require approval for that store.
- **FR-003** An authenticated platform admin must be able to list pending applications and inspect submitted details. Review permissions must be assigned by a trusted administrator and protected from edits by applicants.
- **FR-004** Approval must record the commission rate and activate the store. Rejection must record a nonblank reason visible to its owner. The owner must be able to see which decision was made.
- **FR-005** Each decision must record the reviewer and decision time. All admin and merchant views must show the saved outcome after refresh. Repeated or conflicting decisions must preserve the first successful decision.
- **FR-006** The service must protect private application details from unrelated users, including via direct links. Applicants must be unable to approve themselves or change their approval terms.
- **FR-007** Introducing onboarding must preserve existing store statuses and allow review of existing pending applications. Missing optional details must be identified as unavailable in the review view.
- **FR-008** An approved store must remain closed to new orders until its owner opens it. Customers may still find a closed approved store. A denied order must leave the cart available and show a failure.
- **FR-009** Sign-in failures, empty queues and empty catalogs must never substitute sample identities, records or totals. After sign-out or a loss of access, private data from the previous session must disappear. Separate demonstrations must identify sample content and prevent live changes.

### Key Entities

- **Merchant application** links an owner, submitted contact and business details, and a review status.
- **Review decision** identifies the application, reviewer, time, and either the agreed commission or the rejection reason.
- **Store** is the business customers can discover after approval. Approval and current opening hours are separate attributes.

## Success Criteria

### Measurable Outcomes

- **SC-001** A new merchant and a merchant retrying an interrupted submission each finish with exactly one pending application that they can find after signing back in.
- **SC-002** For one approval and one rejection, the owner and a second admin see the same saved status after reopening their apps. Only the approved store appears in customer discovery.
- **SC-003** In a two-reviewer conflict, exactly one decision survives. Its reviewer, time and terms match in both review sessions after refresh.
- **SC-004** Across pending and rejected stores, customer browse, search, direct access and attempted orders yield zero exposed menus or accepted orders. Unrelated users can neither view private applications nor change a decision.
- **SC-005** Existing active, pending, rejected and suspended stores retain their status when the feature is introduced. An existing pending store can subsequently complete review.
- **SC-006** An order attempted immediately after approval creates zero orders and preserves the cart. After opening, an eligible submission creates one pending, unpaid order.
- **SC-007** On first opening a new store there are zero sample orders, menu entries or sales. A failed sign-in and an account switch each expose zero records from another account.

## Assumptions

- The first release covers one application per owner for one store, with manual admin review. The merchant checks the outcome in the business app. Reapplication after rejection and outbound notifications are separate product decisions.
- Approval uses the commission terms from the existing admin form, with a 5% default, adjustable from 0% to 30% in half-percentage-point steps. Commission collection and settlement belong to a separate feature.
- An authorized admin account is available. Operational readiness, store hours and menu availability continue to determine whether an approved store can fulfill an order. Identity-document verification and the checkout lifecycle are outside this feature.

## Clarifications

### Session 2026-12-14

- Manual review applies to every new application. Approval makes the store discoverable. A new store starts closed and its owner opens it separately when ready.
- The owner’s contact details and review terms are private. Existing store contact information explicitly published by a merchant remains public for active stores.
- The first completed decision is final for this application. A reviewer who encounters a conflict sees the recorded outcome. Existing suspension remains a separate lifecycle.

### Session 2026-12-15

- **When can customers order?** Approval enables discovery. An affirmative open state is required when an order is saved. Missing opening state means closed until the owner opens the store.
- **What does an approved merchant see on the first visit?** The real store workspace with empty queues and zero sales until activity is recorded. Samples are confined to identified demonstrations.
- **How does a customer recover from a closed store?** Keep the cart, explain that the store is closed and allow retry after reopening. Order submission confirms receipt only.
- **Review decision.** Approved under delegated product review. These clarifications make the handoff between approval and first order testable under constitution 1.1.0. Payment processing, delivery logistics and settlement remain separate features.
