# Mandatory release checks

Expand each row per candidate, environment and applicable platform. For deployed environments use customer-android, customer-ios, business-android, business-ios and admin-web. Local emulator rules tests use the separate port 18785 from quickstart. Paired application emulators use 9099 and 8080.

| Check | Story | Target | Expected | Initial verdict |
|---|---|---|---|---|
| ENV | US1 | Each build | Approved identity matches, incorrect inputs blocked | Unverified |
| ROUTE | US1 | Test | Test order stays isolated | Unverified |
| AUTH | US2 | Emulator and test | Actor matrix matches all allowed and denied actions | Unverified |
| SESSION | US2 | Test clients | No leaked records after identity change or revocation | Unverified |
| CLAIM | US2 | Test admin | Grant and removal verified on renewal | Unverified |
| RACE | US2 | Test reviewers | One saved decision survives reload | Unverified |
| QUERY | US3 | Test and permitted production views | All six view groups correct | Unverified |
| SYNC | US3 | Test clients | Ten complete journeys within SC-003 limit | Unverified |
| RETRY | US3 | Test checkout | Five interruptions yield five orders | Unverified |
| RESTORE | US4 | Disposable project | Index failure detected and recovery rehearsed | Unverified |
| AUDIT | US4 | Production | Read-only comparison matches candidate | Unverified |
| REGRESSION | US4 | Local candidate | All regression checks pass | Unverified |
| REVIEW | US4 | Synthetic evidence copy | Independent reviewer detects missing row | Unverified |

Keep append-only results outside git under release-evidence/ per data-model.md. Include candidate, environment, platform, check ID, timestamp, reviewer alias, expected and actual outcomes, verdict, redacted reference, correction and prior verified version. Any missing, stale or failed result blocks readiness.
