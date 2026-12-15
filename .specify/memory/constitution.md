<!--
Sync Impact Report
Version change: 1.0.0 → 1.1.0
Expanded principles (titles retained):
  I. Decisions belong to authorized actors
  II. Confirmations represent durable outcomes
  III. Shared workflows have explicit contracts
  IV. Verify the complete journey
Added section: V. Keep demo data separate from live operations
Updated sections: Product decisions, Delivery workflow, Governance
Removed sections: None
Deferred placeholders: None
Follow-up: Recheck the onboarding plan against 1.1.0 at its next review.
-->
# FoodFlow Constitution

## Core Principles

### I. Decisions belong to authorized actors

The service MUST check the actor's authority for the specific action and store on every
protected read and write. Users MUST NOT be able to grant themselves privileges through
profile edits. Only the applicant and authorized reviewers may read private application
details and review terms. Public store listings MUST exclude those details.

When a user signs out, switches accounts or loses access, each app MUST stop displaying
the previous account's private records and stop receiving updates for that account.

### II. Confirmations represent durable outcomes

An app MUST confirm a submission, decision, order or payment only after the responsible
service acknowledges that specific outcome. An order receipt alone cannot establish payment
or merchant acceptance. When the result is uncertain, the app MUST show that uncertainty
and provide a way to check the saved state before retrying.

Retries MUST preserve one outcome per logical action. When two reviewers decide the same
pending application, the first saved decision MUST retain its reviewer, time and terms.
The other reviewer MUST see the recorded outcome.

### III. Shared workflows have explicit contracts

For every change spanning apps, the plan MUST identify the affected records, permitted
actors, allowed state transitions and what each app displays. The contract MUST distinguish
independent states. For example, approval makes a store eligible for discovery, while the
merchant controls when it opens for orders.

Each change MUST preserve supported existing records or document how to migrate them and
verify the result. A missing optional field MUST NOT silently grant approval or access.

### IV. Verify the complete journey

Each feature MUST define observable acceptance criteria for success, failure, denied access
and recovery. For changes spanning apps, verification MUST follow the same record from the
initiating action to the receiving app and check the outcome after a fresh sign-in or reload.
Changes to authorization or concurrent decisions MUST include repeatable checks for allowed
and denied operations or competing writes, as applicable.

Release reports MUST identify what passed, what failed and what remains unverified, with
the environment used for each check. A build result alone cannot establish a complete
customer, merchant or admin journey.

### V. Keep demo data separate from live operations

Demo sessions and sample records MUST be explicitly selected or visibly labeled and isolated
from live writes. Failed sign-in MUST leave the user signed out or preserve a previously
verified session. A failed request MUST show an error or a clearly identified cached result
that the current user is authorized to see. An empty result MUST remain empty. These rules
prevent a sample order, merchant or revenue figure from being mistaken for live activity.

## Product decisions

The feature specification MUST record the user outcome, scope, assumptions and acceptance
criteria. Feature-specific policies such as commission rates belong in the specification.
The plan MUST describe how the affected apps and shared services enforce those decisions.

## Delivery workflow

Review the specification before planning and the design before generating tasks. A delegated
reviewer may decide both gates. Record each verdict and its rationale in the corresponding
feature artifact. Before implementation, map each requirement to a task or an explicit
verification step. Before release, compare the delivered behavior with the acceptance
criteria and record any remaining gaps.

## Governance

This constitution governs the customer app, business app, admin console and their shared
services. At plan review and before release, the reviewer MUST check the applicable
principles against the design and verification evidence. Record any conflict and its
resolution in the feature artifacts. A conflicting feature decision requires a revision
to the feature or an explicit constitutional amendment.

To amend a principle, document the reason, affected workflows and any migration, then
record the product owner’s or delegated reviewer's decision. Preserve the original
ratification date and update the amendment date. Increment the major version for an
incompatible change, the minor version for an added principle or materially expanded
guidance, and the patch version for wording corrections.

**Version**: 1.1.0 | **Ratified**: 2026-12-14 | **Last Amended**: 2026-12-15
