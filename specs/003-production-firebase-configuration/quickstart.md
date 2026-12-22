# Validate Firebase release readiness

Run commands from the repository root. These instructions describe validation after implementation. The current bundled destinations have not been approved for test traffic.

## 1. Local regression checks

Use Node 24, Flutter with Dart 3.12.2 or compatible, Java and the cached Firestore emulator from [feature 001](../001-merchant-onboarding-approval/quickstart.md). In terminal one run the isolated rules emulator.

```sh
java -jar "$HOME/.cache/firebase/emulators/cloud-firestore-emulator-v1.19.8.jar" --host 127.0.0.1 --port 18785 --project_id demo-foodflow-review --rules foodflow_customer/firestore.rules
```

In terminal two run the existing checks.

```sh
(cd foodflow_admin && npm ci && node --test test/live.test.mjs test/merchant-review.test.mjs)
(cd foodflow_customer && flutter pub get && flutter analyze --no-fatal-infos && flutter test)
(cd foodflow_business && flutter pub get && flutter analyze --no-fatal-infos && flutter test)
```

Expect passing tests and no analysis errors. These checks alone cannot verify deployed indexes, platform identities or live sessions.

## 2. Verify the isolated destination

Follow the [verification boundaries](contracts/environments.md#verification-boundaries). Obtain the project owner’s approved test inventory, two unrelated store owners, two customers and two reviewers in an isolated Firebase project. Use the authorized console to compare registrations, email/password sign-in, published rules and indexes against the [environment contract](contracts/environments.md). Confirm all five identities before launching. Prepare the corresponding native configuration, generated options and portal build environment. Never rely on embedded defaults.

For each target try missing values, another app’s registration and a mismatched project in offline validation. Test production-mode rejection of emulator settings without contacting production. Expect a blocked build or blocked startup before access. Restore valid test settings.

Before the first order, have the authorized operator prepare the four [order indexes](contracts/access-and-queries.md#six-view-groups) in the isolated project. Confirm ready status and run each query against known fixtures. Stop connected order checks on failure.

Complete [build input preparation](#build-inputs) first. Run the following in separate terminals with the approved test configuration. Select an Android device for one mobile app and iOS for the other, then swap and repeat. Use separate devices or simulators.

```sh
(cd foodflow_admin && npm run build -- --webpack && npm run start)
(cd foodflow_customer && flutter run --dart-define-from-file=../config/firebase/local/customer-android.json)
(cd foodflow_business && flutter run --dart-define-from-file=../config/firebase/local/business-ios.json)
```

Open localhost:3000 using an approved test origin. Submit one test order at an existing open store and confirm receipt in the test merchant and admin views. Confirm successful startup, correct destinations and no production traffic.

## 3. Run the acceptance matrix

1. Exercise the [actor and query matrix](contracts/access-and-queries.md). Include bad credentials, restart, account switching during reconnection and sign-out with details open. Follow the [administrator lifecycle](contracts/access-and-queries.md#administrator-lifecycle) and save one [review race result](contracts/access-and-queries.md#review-evidence-reuse) after two reviewers submit opposing decisions and reload. Verify one durable outcome. Renew the token and sign in again. Expect no prior private data or continued updates after loss of access.
2. Approve an applicant, open the store separately and publish a product. Place ten orders and trace each saved ID through customer history, merchant queue and portal. Accept, prepare, mark ready and complete. Use the [timing protocol](contracts/access-and-queries.md#synchronization-measurement) for each change and receiving view. Sign in again and compare histories. Confirm independent payment status.
3. Interrupt five additional submissions before confirmation. Check saved state and retry only unresolved work after confirming absence. Expect exactly five additional orders. Reference the matching review race result from step 1 for SC-004.
4. Compare all six views against known records, timestamps, other-store exclusions and empty results. In a disposable project start without a required composite index. Expect a visible failure and blocked verdict. Restore the index, wait for readiness and retry the same query.
5. Rehearse the [restoration procedure](contracts/environments.md#release-record).

## 4. Read-only production review

Compare approved registrations, effective deployed rules, sign-in configuration, designated administrator assignments and ready indexes with the candidate. Use authorized existing sessions and permitted reads for the six views. Verify test destinations from routing evidence. Do not create production fixtures, alter grants, simulate failures or deploy changes. Record unavailable checks as unverified. Follow the [evidence format](data-model.md) and [success criteria](spec.md#success-criteria).

## 5. Final regression and verdict

Repeat section 1 including all new test suites and rebuild the portal with the reviewed settings. Invalidate affected rows on changes. After regression, have an independent reviewer omit one mandatory row from a copy, confirm readiness is blocked, then compute the actual verdict from the intact candidate evidence.

**Release status** Production readiness is unverified.

## Implementation baseline

Local environment on 2026-12-22 used Flutter 3.50.3, Node 24.24, Java 17 and Firestore emulator 1.19.8. Existing installed dependencies were reused. Flutter tests passed (11 Customer and 5 Business). Analysis reported 51 and 38 diagnostics respectively. The combined Node suite reported 12 passes including the parent suite. Firebase CLI was absent. Install firebase-tools on the authorized operator machine for deployed checks. The tracked Android client configuration files are public app inputs, not operator credentials. No tracked private-key markers were found.

## Build inputs

From the root set `export FOODFLOW_ENV=test` (or development, local or production). Use config/firebase/inventory.example.json for the format. The operator supplies config/firebase/local/test.approved.json from the reviewed source and test.build.json independently from build inputs. Substitute the selected environment in both names. Local mode requires a demo- project, loopback portal origin and paired emulators. Clear legacy emulator flags.

Run `node scripts/verify-firebase.mjs`. Only after success generate a single registration with `node scripts/verify-firebase.mjs defines customer-android > config/firebase/local/customer-android.json`. Repeat for customer-ios, business-android and business-ios. Set the matching Android google-services.json in the relevant android/app folder without committing local changes. iOS uses explicit options without a service plist. Run Flutter from the corresponding app with `flutter run --dart-define-from-file=../config/firebase/local/customer-android.json`, substituting the exact target. Export FOODFLOW_ENV to the native build process and include Node 24 on PATH. Use a fresh build after any change. Never include the full inventory in clients.

## Offline checkpoint through T013

On 2026-12-22 the Flutter suites passed 12 Customer and 6 Business tests. Analyzer counts returned to baseline. The reporting and destination suites passed six tests including synthetic native configuration checks for all four mobile targets. Xcode project files passed plutil lint. The Next.js webpack build passed with temporary synthetic local registrations and failed as expected without environment selection. The synthetic inputs were removed. No native packages were built and no deployed configuration was verified.

T014 is blocked. The approved test inventory and independently prepared build inventory are absent. Do not copy one file to create the other. Obtain both under the build input procedure, compare all five registrations with the approved project and repeat the verifier before proceeding. The candidate indexes are local definitions only.


## Single-order offline check

With the local rules emulator from section 1 running, run only the following command from the repository root for a single order.

```sh
FOODFLOW_SINGLE_ORDER=1 node --test --test-name-pattern='one order across' foodflow_admin/test/merchant-review.test.mjs
```

The Flutter repositories use in-memory Firestore adapters. A temporary file transfers one checkout and its acceptance through the rules emulator to the Admin mapper. The 2026-12-22 run verified one ₹21 order with acceptance and pending payment. No hosted order was created. The approved test inventory passed local comparison and the portal build. Firebase CLI access now works and all five remote app IDs match. The original nam5 database was replaced by the default Standard Native database in asia-south1 (Mumbai).

## Mumbai test deployment on 2026-12-22

The Firebase CLI deployed the four order indexes and published foodflow_customer/firestore.rules. The active rules matched the source byte for byte. The prior deny-all ruleset was 74f6e01d-ca67-47db-85cb-89c4e5ac1163 and the new ruleset is 17b6663d-15ee-42a5-8bdd-af62401df3cd. A signed-out order list returned HTTP 403. After Authentication setup, the administrator configuration confirmed email sign-in with password required. The web client configuration returned HTTP 200 with localhost authorized. The preflight found no accounts, stores, products or orders. These checks verify configuration only.

All four Mumbai composite indexes reached READY. After propagation all four operator query probes returned HTTP 200 and empty results as expected. Matching-record and client authorization checks remain pending.

## Hosted single-order verification · 2026-12-22

In the approved Mumbai test project one customer, one merchant, one store and one product produced exactly one accepted ₹21 order with payment pending. Customer history, business history, active orders, seven-day analytics and the admin list returned the same order ID. Customer and merchant reads survived fresh sign-in. The temporary reviewer lost access after token renewal and was confirmed disabled with no admin claim.

The Flutter checkout and acceptance repositories ran with in-memory adapters. A test harness exchanged their data with hosted Firestore through authenticated client sessions and used the Admin decision and mapping code. This does not establish device or browser UI behavior, ten-journey latency or production readiness. Do not repeat the hosted creation for this test.

## Production static hosting build

For Spark-plan Firebase Hosting deployment to target `foodflow-admin-27` on project `foodflow-customer`, `foodflow_admin/next.config.ts` uses `output: "export"` and `trailingSlash: true`, and root `firebase.json` serves `foodflow_admin/out`.

1. Prepare `config/firebase/local/production.approved.json` and `config/firebase/local/production.build.json` with `environment: "production"`, `projectId: "foodflow-customer"`, `emulators: false`, and `apps.admin-web.identity: "https://foodflow-admin-27.web.app"`.
2. Build the static export from `foodflow_admin`:
   ```sh
   FOODFLOW_ENV=production npm run build
   ```
3. Deploy only static hosting (no Cloud Functions or SSR billing required) from the repository root:
   ```sh
   firebase deploy --only hosting:foodflow-admin-27 --project foodflow-customer
   ```

Note: Static export omits server-only API routes (`/api/accounts` `DELETE` handler), which require a Node.js server runtime with Application Default Credentials per `foodflow_admin/ACCOUNT_MANAGEMENT.md`.

