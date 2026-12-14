<!-- Sync impact: initial 1.0.0 adoption of the four principles below. No dependent template edits. -->
# FoodFlow Constitution

## Core Principles

### I. Decisions belong to authorized actors

Customer, merchant and admin actions must be authorized at the shared data boundary.
Private application and review details must be accessible only to the owner and authorized reviewers.

### II. Confirmations represent durable outcomes

A successful submission, decision or order confirmation must correspond to a persisted change.
Retries and competing reviewers must preserve a single authoritative outcome.

### III. Shared workflows have explicit contracts

Changes spanning apps must define the actor, record, state transition and visible outcome.
Existing supported records must remain usable or have a documented migration.

### IV. Verify the complete journey

A feature review must identify how to verify success, failure, access boundaries and recovery.
Release reports must distinguish automated evidence from checks requiring a live environment.

## Product decisions

The feature specification records the scope and acceptance criteria. The plan records how
the clients and shared services will meet them.

## Delivery workflow

Review the specification before planning and the design before generating tasks. A delegated
reviewer may decide these gates and record the rationale in the feature artifacts.

## Governance

Amend the constitution when a cross-product rule changes. Document the reason and affected
features. Use major versions for incompatible rules, minor versions for added rules and
patch versions for wording corrections.

**Version** 1.0.0 | **Ratified** 2026-12-14 | **Last amended** 2026-12-14
