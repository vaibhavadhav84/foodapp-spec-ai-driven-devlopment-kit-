# Profile separation for the Mumbai test project

## Requirement and review

One Auth UID has one private profile. A customer may use their cart and orders. An owner manages only the linked active store. A trusted admin claim permits directory and review access. Shared orders, public stores and private review terms retain their existing IDs. The approved scope covers two test profiles and the existing order. No staff delegation or new orders.

Specification review passed. Separation must survive direct requests and fresh sign-in. Test denial of dual registration, role edits, cross-account reads, and owner checkout.

## Design and verification map

1. Replace users with customers and businessOwners in the two auth repositories. Validate roles before exposing sessions. Verify with Flutter tests.
2. Bind private writes to the authenticated UID, use post-transaction exclusivity and link owner, store and approval status. Keep legacy profile paths closed. Verify rule denials and successful actions in the emulator.
3. Merge two server-confirmed streams for the admin directory and read reviewer contact information from businessOwners. Build the portal.
4. Compare source profiles, store and order against the approved test fixture. Back up privately. Deploy rules, then atomically create absent destinations and delete unchanged legacy sources using write preconditions. Verify matching data and original order through fresh sessions. If migration fails before commit restore prior rules. After commit, reverse only unchanged profile moves under maintenance before restoring the prior rules and clients.

Design review passed for test rollout. Existing mobile builds must be replaced. Missing or conflicting profiles do not confer access. Admin authority comes exclusively from the trusted claim.

## Test rollout record

The Mumbai test deployment passed local Flutter suites (13 Customer and 7 Business), the portal webpack build and local Firestore authorization tests. The atomic commit moved one profile per target with no residual users documents. The saved order and its update timestamp matched the pre-migration snapshot. Both fresh client sessions read their own profile and the same scoped order. Both were denied the other profile, the legacy path and unrestricted profile and order lists. Only the customer could read its cart. No additional hosted order was created.

The ignored rollback snapshot is config/firebase/local/profile-migration-backup.json. The temporary reviewer remained disabled, so a signed-in hosted administrator browser session remains unverified. Native UI sign-in and the complete production release matrix have not been tested.
