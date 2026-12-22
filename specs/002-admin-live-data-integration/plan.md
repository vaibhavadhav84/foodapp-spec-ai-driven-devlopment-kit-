# Implementation Plan: Admin live data integration

**Branch** feature/foodflow-apps · **Feature** 002-admin-live-data-integration · 2026-12-21 · [Specification](spec.md)

## Summary

Remove sample records and simulated actions. Use server-confirmed Firestore subscriptions under the existing administrator gate. Preserve merchant approvals and their independent error handling.

## Technical Context

TypeScript 5, Next.js 16 App Router, React and Firebase Web SDK, targeting desktop browsers. Test with Node 24, the Firestore emulator, a production build and isolated mobile and browser sessions. Target updates within ten seconds across 100 orders and 50 products. No schema migrations, new writes or mobile changes.

## Constitution Check

Before design, principles I–V pass for planning. Existing rules authorize each collection, review writes retain their transaction, mobile records remain authoritative, journey checks are required and previews are removed.

After design, approved for implementation. Claim checks and session cleanup protect reads. Reporting separates fulfilment from payment. The contract preserves legacy IDs and independent store states. The quickstart covers denial, recovery and cross-app verification. Release remains conditional on those checks.

## Project Structure

### Documentation (this feature)

[Research](research.md), [data model](data-model.md), [contract](contracts/admin.md) and [verification](quickstart.md).

### Source Code (repository root)

Use foodflow_admin/src/lib for subscriptions and reporting, src/components for reusable views and src/app for routes. Keep foodflow_customer/firestore.rules and both Flutter writers unchanged.

## Implementation and verification map

1. FR-001, FR-007 — gate listeners, discard cached results, clear errors on retry and test account changes.
2. FR-002, FR-006 — map saved fields, filter directories and trace the same record after edits and reload.
3. FR-003–005 — preserve approval actions, link recent orders, test midnight, active counts and monetary totals.
4. FR-008 — delete sample sources, preview controls and settings navigation. Scan runtime sources and build.

## Complexity Tracking

No exceptions. Full collection reads are the main scaling risk.
