# Validate merchant onboarding

Use an isolated Firebase test project or emulator. Enable email/password sign-in and provision a reviewer with the boolean admin claim in a trusted environment. Refresh the reviewer session after provisioning. Review existing admin assignments before deploying the new rules.

1. Start the admin console with `npm ci` and `npm run dev` from foodflow_admin. Run each Flutter app with `flutter pub get` and `flutter run` from its own directory using test-project configuration.
2. Register a merchant, interrupt once and retry. Sign in again. Confirm one pending submission, no management access and no customer search or menu result.
3. Open the application in two admin sessions. Approve from one and try to reject from the other. Refresh both. Confirm a single decision, reviewer, time and commission. The store should be discoverable and initially closed.
4. Reject another applicant with a reason. Check their signed-in status screen and the customer catalog. Repeat with a pending legacy ID and missing optional contact details.
5. Reopen an existing active store and an existing suspended store. Check their original states and repeat visibility checks after signing out or switching accounts.

Run the automated rules checks against a local emulator before changing any deployed rules. The apps' bundled Firebase configuration may point at a shared project. Use separate test configuration for a device acceptance run.
