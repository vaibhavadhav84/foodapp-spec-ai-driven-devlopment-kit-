# Implementation Plan: Production Firebase configuration

**Branch** feature/foodflow-apps · **Feature** 003-production-firebase-configuration · **Date** 2026-12-22 · [Specification](spec.md)

## Summary

Validate each build against its approved destination before account access. Preserve shared checkout, fulfilment and review decisions. Require independent evidence for local authorization, isolated integration journeys and permitted production reads.

## Technical Context

- **Platforms** Two Flutter apps on Android and iOS, one Next.js 16 browser portal. Dart ^3.12.2, FlutterFire Core 3, Auth 5 and Firestore 5. TypeScript 5, Node 24 and Firebase JS 12.
- **Storage** Existing Firebase Auth accounts and default Firestore database per environment. Versioned rules and composite indexes. No new customer collections or planned record migration.
- **Testing** Flutter analysis and tests, Node tests, local Firestore emulator, web production build, mobile devices and isolated deployed project. Require trusted operator access for configuration comparison.
- **Scale and performance** Five registrations per deployed environment, six query groups, ten connected journeys with a ten-second limit per change, five interrupted submissions and one concurrent review race.
- **Constraints** No ambient production fallback, privileged credentials in clients, live fault injection or test writes to production. Bind the evidence to the exact release candidate.

## Constitution Check

The [specification](spec.md#specification-review) passed review. Before design, all five principles apply. Existing initialization behavior and incomplete destination evidence are defects to resolve before release.

| Principle | Post-design decision and required evidence |
|---|---|
| I. Authority | Pass for design. Service rules and session cleanup must pass the actor matrix including confirmed revocation. |
| II. Durable outcomes | Pass. Reconcile uncertain checkout against saved state and preserve the winning review. |
| III. Shared workflows | Pass. Preserve IDs, optional fields and independent order, payment and store states under the shared contract. |
| IV. Complete journey | Pass. Trace records through all apps, reconnect and sign in again. Record failures and unverified checks. |
| V. Demo isolation | Pass. Explicit targets, blocked invalid startup and isolated destructive tests prevent fallback to live data. |

**Design verdict** Approved for task generation under constitution 1.1.0. No exceptions. Runtime gates remain open until evidence is reviewed.

## Project Structure

### Documentation (this feature)

[Research](research.md), [data model](data-model.md), [environment contract](contracts/environments.md), [access and query contract](contracts/access-and-queries.md), [profile separation](contracts/profile-rbac.md) and [validation guide](quickstart.md).

### Source Code (repository root)

| Proposed work area | Responsibility and verification |
|---|---|
| Root firebase.json and firestore.indexes.json, existing foodflow_customer/firestore.rules | Point to one rules source and track query definitions. Compare deployed versions before changes. FR-004, FR-006. |
| foodflow_customer and foodflow_business under android, ios, lib/main.dart and lib/firebase_options.dart | Generate environment-specific registrations, check native identity at build time and gate startup. FR-001–002. |
| foodflow_admin/src/lib/firebase.ts and src/components/AdminAccess.tsx | Validate build inputs, constrain emulator selection and refresh access on session changes. FR-001–005. |
| Both mobile auth and order repositories, portal listeners and foodflow_admin/test | Exercise session cleanup, order convergence, retry and competing decisions. FR-003–008. |
| Release evidence held by operator | Compare candidate, verify target, rehearse restoration and obtain independent verdict. FR-009–010. |

## Delivery sequence

The project owner supplies the reviewed inventory and the release operator validates it offline under the environment contract. Prepare and query all four order indexes in isolation before the first connected order. Then verify authorization and indexes in isolation. Exercise supported clients against the same test project. Compare the release candidate with deployed production configuration through read-only inspection. Apply the verification boundaries in contracts/environments.md. Use the isolated administrator utility, timing protocol and review evidence rules in contracts/access-and-queries.md. Complete rollback rehearsal, read-only production audit and final regression before independent review. Withhold release on drift or missing evidence.

## Complexity Tracking

No additional application service required. Retain existing record formats. If deployed records require migration, stop rollout and document compatibility, recovery and verification before proceeding.
