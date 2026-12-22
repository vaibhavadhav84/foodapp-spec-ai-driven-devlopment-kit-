# Environment and release contract

The Firebase project owner exports the registration list and authorized domains from the target project. The release operator checks them against the approved project and platform identifiers independently of build inputs. Record owner approval, inventory revision and date in restricted release storage. Recheck after changes. Missing approval blocks connected work for that target. Each row binds environment, project ID, Firebase app ID, platform, package or bundle identifier or web origin, and authorized Auth domain. Keep trusted credentials outside applications and evidence.

| Target | Current application identifier to compare with approved inventory |
|---|---|
| Customer Android | com.foodflow.foodflow_customer |
| Customer iOS | com.foodflow.foodflowCustomer |
| Business Android | com.foodflow.foodflow_business |
| Business iOS | com.foodflow.foodflowBusiness |
| Admin web | Operator-approved origin and web registration |

1. Use explicit development, test or production selection. Verify native package, generated options and embedded configuration before packaging. Verify browser settings at build time and origin at startup. Match registration values to the approved row, including the corresponding API key and project number.
2. Use one validated Firebase app for Auth and Firestore in each client. Reject missing, conflicting or cross-environment values before enabling accounts, listeners or writes. Show affected environment and recovery instructions without printing credentials.
3. Local demo mode requires both services routed to isolated emulators. Reject partial routing and any emulator setting in production. Restart with corrected configuration to retry.
4. Verify deployed project identity, enabled sign-in methods, authorized origins, published rules and ready indexes against the candidate. Record differences and stop on drift. No automatic deployment.

## Release record

Create one [evidence row](../data-model.md) per candidate, target and mandatory check, including failed attempts. Use anonymous run labels. Exclude tokens, customer details and raw records. An independent reviewer compares the expected matrix with the rows. A missing, stale, failed or unverified result blocks readiness.

Retain the prior approved builds, registration inventory, rules and index definitions. Rehearse restoration in isolation by ensuring prior indexes are ready, restoring compatible rules and prior builds, then retesting sign-in, denied access, order history and review. Preserve business records and indexes needed by installed clients. Stop if restoration would reopen unauthorized access.

## Verification boundaries

| Destination | Required evidence | Boundary |
|---|---|---|
| Local emulators | Simulated identities, allowed and denied actions, atomicity and retry | No deployed index or real claim verdict |
| Isolated deployment | Real sign-in, full actor matrix, grants and removal, index readiness, six query groups and timed journeys | Use synthetic accounts and records. Reserve index failure and rollback drills for a disposable project. |
| Production | Compare registration inventory, authentication settings, roster, published rules and ready indexes. Check permitted views with existing authorized sessions. | Read only. No grant changes, synthetic records, denial experiments or fault injection. |

Match the published production rules to the tested revision. Record differences as failures and inaccessible checks as unverified. Keep evidence separate by candidate and environment.
