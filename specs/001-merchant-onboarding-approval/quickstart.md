# Validate merchant onboarding

Use an isolated Firebase test project or emulator. Enable email/password sign-in and provision a reviewer with the boolean admin claim in a trusted environment. Refresh the reviewer session after provisioning. Review existing admin assignments before deploying the new rules.

1. Start the admin console with `npm ci` and `npm run dev` from foodflow_admin. Run each Flutter app with `flutter pub get` and `flutter run` from its own directory using test-project configuration.
2. Register a merchant, interrupt once and retry. Sign in again. Confirm one pending submission, no management access and no customer search or menu result.
3. Open the application in two admin sessions. Approve from one and try to reject from the other. Refresh both. Confirm a single decision, reviewer, time and commission. The store should be discoverable and initially closed.
4. Reject another applicant with a reason. Check their signed-in status screen and the customer catalog. Repeat with a pending legacy ID and missing optional contact details.
5. Reopen an existing active store and an existing suspended store. Check their original states and repeat visibility checks after signing out or switching accounts.

Run the automated rules checks against a local emulator before changing any deployed rules. The apps' bundled Firebase configuration may point at a shared project. Use separate test configuration for a device acceptance run.

## Automated checks

From each Flutter app directory, run `flutter pub get`, `flutter analyze --no-fatal-infos`
and `flutter test`. From foodflow_admin, run `npm ci` and `npm run build -- --webpack`.

For the review suite, use Node 24 and a local Firestore emulator with the checked-in
rules. The emulator tests use synthetic identities and a demo project. With the cached
emulator used for this review, start it from the repository root in one terminal.

```sh
java -jar ~/.cache/firebase/emulators/cloud-firestore-emulator-v1.19.8.jar --host 127.0.0.1 --port 18785 --project_id demo-foodflow-review --rules foodflow_customer/firestore.rules
```

From the same root in a second terminal, run `node --test foodflow_admin/test/merchant-review.test.mjs`.
Restart the emulator after editing its rules. The test explicitly connects to loopback.
For an admin browser session, the development option `NEXT_PUBLIC_USE_FIREBASE_EMULATORS=true`
uses the Auth emulator on 9099 and Firestore on 8080. Set `FOODFLOW_EMULATOR_PORT=8080`
for the test suite when sharing that instance.

## Verification record for 2026-12-15

| Check | Result |
|---|---|
| Business Flutter suite | Five tests passed, including interrupted application, visibility, empty workspace, failure recovery and account changes. |
| Customer Flutter suite | Eleven tests passed, covering catalog, session changes and transaction behavior. |
| Static analysis | Both apps passed with informational notices only, 38 business and 51 customer. |
| Admin production build | All nine generated pages passed compilation and TypeScript checks. |
| Local Firestore | Seven scenarios passed using the portal transaction and Firestore rules. They covered private submission, concurrent approvals, first order and cart replay, suspension and reopening, conflicting verdicts, invalid terms and rejection, and legacy stores. |

The emulator does not establish deployed index availability. Confirm the orders collection
indexes for businessId ascending with createdAt descending, businessId ascending with
createdAt ascending, and userId ascending with createdAt descending in the target project.
The mobile and browser journey in steps 1–5, live reviewer provisioning and deployed
Firebase configuration remain unverified. No production data or rules were changed.
