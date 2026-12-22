# Validate live admin views

Use Node 24 and an isolated test project with email login, repository rules and a reviewer with the boolean admin claim. Set NEXT_PUBLIC_FIREBASE_* values from foodflow_admin/src/lib/firebase.ts in .env.local and configure both mobile apps for that same test project.

1. From foodflow_admin run `npm ci`, `node --test test/live.test.mjs`, `npm run build -- --webpack` and `npm run dev`. Open localhost:3000. Run `flutter run` from each mobile directory.
2. Follow [merchant onboarding](../001-merchant-onboarding-approval/quickstart.md) for approval and the separate local emulator regression suite. Open two stores with identically named dishes.
3. Perform [stories 1–3](spec.md) with 100 orders and 50 products. Time ten changes and both searches. Compare seven days of counts and paisa with saved orders across midnight. Verify recent links and reload.
4. Interrupt connectivity, restore and retry. Check empty filters, deleted records and malformed totals. Sign out, switch to a customer and revoke the reviewer claim then refresh the token. Expect no protected rows after denial. Check [route contract](contracts/admin.md).

## Local verification on 2026-12-21

The webpack production build and TypeScript checks passed. Three Node mapping and reporting tests passed. Eight Firestore emulator scenarios passed, including administrator access and denied customer and merchant collection reads. The runtime source scan found no preview or mock references.

Browser and device journeys, performance at target volume, connection recovery, token refresh and production configuration remain unverified. No deployment was performed.
