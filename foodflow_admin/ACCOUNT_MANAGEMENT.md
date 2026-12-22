# Customer and business owner administration

Open User Directory and select View details. The directory displays profile fields, linked store and the latest five orders. The administrator must type the target email and confirm permanent deletion. Existing orders remain historical records. Deleting an owner closes the store permanently, including an owner with outstanding orders. Resolve active orders before removing their owner.

## Hosted activation

1. Verify the selected project and deploy the reviewed foodflow_customer/firestore.rules before enabling the server credential. The accountDeletions guard blocks old sessions and profile recreation. Compare the published rules and update the reviewed inventory revisions through the normal approval process.
2. Run Next.js with server-only Application Default Credentials for the same project. Use a dedicated runtime identity with only the necessary Firebase Auth user lookup and deletion and Firestore transaction permissions. For local development use an authorized application-default login. Never put credentials in browser variables, source control or the registration inventory. Firebase CLI login alone does not configure the server identity.
3. Restart the server. Test with disposable users in an isolated project. A static website export cannot run the DELETE handler.

The server verifies the signed-in administrator and claim, rejects self-deletion and protected accounts, and checks profile identity, email and store ownership. It records a server-only pending marker and closes the store before deleting the login. It then removes the profile and customer cart and marks completion. If interrupted, check the directory and use Resume deletion on the same account. An account shown as pending may already have lost its login. Review the server log and marker if a retry fails. The marker retains UIDs, role and timestamps. Orders, store records and review history remain. This is not a full data erasure workflow.

## Local regression

From the repository root, run the Firebase Auth and Firestore emulators for demo-foodflow-admin on ports 9099 and 8080 using firebase.json. In foodflow_admin run the following command.

```sh
FOODFLOW_EMULATOR_PORT=8080 FOODFLOW_ACCOUNT_TEST=1 node --test test/*.test.mjs
```

The deletion suite uses disposable local identities and exercises the server operation directly. The hosted route rejects emulator configuration.
