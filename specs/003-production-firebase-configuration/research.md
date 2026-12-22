# Phase 0 research · 22 December 2026

## Application identity

**Decision** Use separate Firebase projects for development, integration testing and production. Maintain five approved registrations within each deployed environment. Use a local demo project for emulator tests. Compare release inputs against an independently reviewed inventory.

**Rationale** Both mobile lib/firebase_options.dart files reference foodflow-customer and reuse the Customer Android app ID for Android and iOS. The Business Android google-services.json includes a separate Business registration. No iOS service plist was found. Verify the selected native setup and generated options together. Business currently continues after initialization failure and Customer lacks a recovery screen. The portal in foodflow_admin/src/lib/firebase.ts falls back to embedded values. None of these values proves operator approval. Follow [Firebase project guidance](https://firebase.google.com/docs/projects/dev-workflows/general-best-practices).

**Alternatives considered** Sharing one project across test and live builds risks real writes. Separate projects per app would fragment shared identities and orders.

## Access and sessions

**Decision** Keep the existing boolean admin claim, refreshed identity checks and service-enforced ownership. Use a trusted operator environment to manage grants. Stop listeners on identity change, confirmed denial or sign-out.

**Rationale** AdminAccess.tsx and foodflow_customer/firestore.rules use the claim. The current store membership predicate requires an active store and its owner. A profile role alone cannot establish authority. [Firebase claim propagation](https://firebase.google.com/docs/auth/admin/custom-claims) requires a renewed token for changed claims. Measure refresh and cleanup separately.

**Alternatives considered** Client-editable roles and hidden navigation cannot enforce service access. No new staff delegation is specified.

## Queries and release evidence

**Decision** Track collection indexes in source control and validate actual queries against an isolated deployed project. Compare active production definitions and perform authorized reads only.

**Rationale** The active queue adds an orderStatus filter beyond the three query shapes recorded in feature 001. The [emulator limitations](https://firebase.google.com/docs/emulator-suite/connect_firestore#how_the_cloud_firestore_emulator_differs_from_production) and [index build lifecycle](https://firebase.google.com/docs/firestore/query-data/indexing) require separate deployed checks. No deployment manifest or index file was found in the repository. The Firebase CLI was unavailable on this shell path.

**Alternatives considered** Emulator-only checks miss index readiness. Production fault injection would affect live traffic.

## Outstanding operational inputs

Operator-approved registration inventories, authorized accounts, deployed rule versions, index status and a known-good rollback version must be supplied for verification. Missing evidence blocks release. No design decision depends on guessing these values.
