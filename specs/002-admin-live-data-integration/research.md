# Research decisions

1. **Authorization**. Keep AdminAccess and the Firestore rules in foodflow_customer/firestore.rules. Both use the boolean admin token claim. A users.role label cannot authorize access. Revocation becomes visible on token refresh or denial. A separate privileged service would add credentials and another enforcement path.
2. **Freshness**. Follow merchantReviews.ts and subscribe only while a route is mounted. Ignore pending writes and withhold cached records until confirmed. A one-time fetch misses fulfilment changes. Replacing each snapshot avoids duplicate rows after retries.
3. **Reporting**. The Flutter cart_model.dart stores orderStatus and placement time independently of paymentStatus. Sum completed totals in integer paisa by Indian placement day. Current merchant commission cannot reconstruct historical settlements.
4. **Scale**. Read full collections at the specified test scale so filters, malformed records and all-time active counts remain complete. A latest-record limit would silently undercount. Measure reads and move to indexed paging plus maintained aggregates before high-volume rollout.
