# Onboarding records

| Field | Meaning and constraints |
|---|---|
| Profile.role | New self-registration supports customer or business_owner. A client profile value grants no admin authority. |
| Profile.businessId | New owner profile links to the owner's UID-named store. Keep existing arbitrary store IDs. Applicant name, phone and email belong to the private profile. |
| Store.status | New registrations are pending. A reviewer can move pending to active or rejected once. Preserve existing suspended and active stores. |
| Store.ownerId | Authenticated owner UID, immutable on applicant and merchant writes. |
| Store.isOpen | Initially false. Review leaves it unchanged. An active owner controls opening separately. |
| Review.status | Active or rejected and equal to the paired store decision. One immutable private decision per store ID. |
| Review.ownerId | Copied from the store for owner-only access. For a legacy store missing the owner ID use an empty string and restrict review visibility to admins. |
| Review.reviewedBy | UID of the authenticated reviewer with the trusted admin claim. |
| Review.reviewedAt | Decision commit time. |
| Review.commissionRate | Approval only. Number from 0 through 30 in steps of 0.5. |
| Review.rejectionReason | Rejection only. Nonblank text. |
