import { doc, getDocFromServer, runTransaction, serverTimestamp, type Firestore } from 'firebase/firestore';

export type Decision = { status: 'active'; commissionRate: number } | { status: 'rejected'; rejectionReason: string };

export async function saveMerchantDecision(
  db: Firestore,
  reviewerId: string,
  id: string,
  decision: Decision,
): Promise<'saved' | 'already-decided'> {
  if (decision.status === 'active' && (!Number.isInteger(decision.commissionRate * 2) || decision.commissionRate < 0 || decision.commissionRate > 30)) {
    throw new Error('Enter a rate from 0% to 30% in steps of 0.5%.');
  }
  if (decision.status === 'rejected' && !decision.rejectionReason.trim()) throw new Error('Enter a rejection reason.');
  const store = doc(db, 'businesses', id);
  const review = doc(db, 'merchantReviews', id);
  try {
    return await runTransaction(db, async transaction => {
      const current = await transaction.get(store);
      if (!current.exists()) throw new Error('This application is no longer available.');
      if (current.get('status') !== 'pending') {
        return 'already-decided' as const;
      }
      if (current.get('ownerId') === reviewerId) {
        throw new Error('A different reviewer must decide your application.');
      }
      const terms = decision.status === 'active'
        ? { commissionRate: decision.commissionRate }
        : { rejectionReason: decision.rejectionReason.trim() };
      transaction.set(review, {
        ...terms, ownerId: current.get('ownerId') || '', status: decision.status,
        reviewedBy: reviewerId, reviewedAt: serverTimestamp(),
      });
      transaction.update(store, { status: decision.status, updatedAt: serverTimestamp() });
      return 'saved' as const;
    });
  } catch (error) {
    // Rules may reject a racing write before the client can retry its transaction.
    // Only a persisted decision establishes that someone already completed review.
    const recorded = await getDocFromServer(review).catch(() => null);
    if (recorded?.exists()) return 'already-decided';
    throw error;
  }
}
