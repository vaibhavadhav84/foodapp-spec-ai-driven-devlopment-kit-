'use client';

import { useEffect, useId, useRef, useState, type FormEvent } from 'react';
import { decideMerchant, loadReview, type Merchant } from '@/lib/merchantReviews';
import { StatusBadge } from './Badge';

export function BusinessApprovalModal({ business, onClose }: { business: Merchant; onClose: () => void }) {
  const dialog = useRef<HTMLDialogElement>(null);
  const titleId = useId();
  const [details, setDetails] = useState<Awaited<ReturnType<typeof loadReview>> | null>(null);
  const [detailsError, setDetailsError] = useState(false);
  const [revision, setRevision] = useState(0);
  const [action, setAction] = useState<'active' | 'rejected'>('active');
  const [commission, setCommission] = useState('5');
  const [reason, setReason] = useState('');
  const [busy, setBusy] = useState(false);
  const [outcome, setOutcome] = useState<Awaited<ReturnType<typeof decideMerchant>> | null>(null);
  const [error, setError] = useState('');
  const { id, ownerId, phone, status } = business;
  const pending = status === 'pending' && !details?.decision && !outcome;

  useEffect(() => {
    const element = dialog.current;
    element?.showModal();
    return () => element?.close();
  }, []);

  useEffect(() => {
    let active = true;
    setDetails(null);
    setDetailsError(false);
    loadReview({ id, ownerId, phone }).then(value => {
      if (active) setDetails(value);
    }).catch(() => {
      if (active) setDetailsError(true);
    });
    return () => { active = false; };
  }, [id, ownerId, phone, status, revision]);

  async function submit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      const result = await decideMerchant(id, action === 'active'
        ? { status: action, commissionRate: commission.trim() ? Number(commission) : NaN }
        : { status: action, rejectionReason: reason });
      setOutcome(result);
      setRevision(value => value + 1);
    } catch (cause) {
      // Read back the private decision before allowing another submission.
      setError(cause instanceof Error && !('code' in cause)
        ? cause.message
        : 'Unable to confirm the decision. Check the current status before retrying.');
      setRevision(value => value + 1);
    } finally {
      setBusy(false);
    }
  }

  return (
    <dialog ref={dialog} aria-labelledby={titleId} className="review-dialog" onCancel={event => {
      event.preventDefault();
      if (!busy) onClose();
    }}>
      <header className="review-heading">
        <h2 id={titleId}>{business.name}</h2>
        <button className="btn btn-secondary" onClick={onClose} disabled={busy}>Close</button>
      </header>
      <p><StatusBadge status={status === 'pending' && details?.decision ? details.decision : status ?? 'Unavailable'} /> · {business.businessType || 'Type unavailable'}</p>
      {detailsError && <p role="alert">Unable to load review details. <button className="btn btn-secondary" onClick={() => setRevision(v => v + 1)}>Retry</button></p>}
      {!details && !detailsError && <p role="status">Loading application…</p>}
      {details && (
        <dl className="review-details">
          <dt>Applicant</dt><dd>{details.name}</dd>
          <dt>Email</dt><dd>{details.email}</dd>
          <dt>Phone</dt><dd>{details.phone}</dd>
          <dt>Address</dt><dd>{business.address || 'Unavailable'}</dd>
          {!pending && <>
            <dt>Reviewer ID</dt><dd>{details.reviewedBy || 'Unavailable'}</dd>
            <dt>Decision time</dt><dd>{details.reviewedAt || 'Unavailable'}</dd>
            {details.commissionRate !== undefined && <><dt>Commission</dt><dd>{details.commissionRate}%</dd></>}
            {details.rejectionReason && <><dt>Reason</dt><dd>{details.rejectionReason}</dd></>}
          </>}
        </dl>
      )}
      {error && <p role="alert">{error}</p>}
      {outcome === 'saved' && <p role="status">Decision recorded.</p>}
      {outcome === 'already-decided' && <p role="status">This application already has a saved decision.</p>}
      {pending && details && (
        <form className="review-form" onSubmit={submit}>
          <label>Decision<select disabled={busy} value={action} onChange={e => setAction(e.target.value as typeof action)}>
            <option value="active">Approve</option><option value="rejected">Reject</option>
          </select></label>
          {action === 'active'
            ? <label>Commission (%)<input required disabled={busy} type="number" min="0" max="30" step="0.5" value={commission} onChange={e => setCommission(e.target.value)} /></label>
            : <label>Reason shown to merchant<textarea required disabled={busy} value={reason} onChange={e => setReason(e.target.value)} /></label>}
          <button className={action === 'active' ? 'btn btn-primary' : 'btn btn-danger'} disabled={busy}>
            {busy ? 'Saving…' : action === 'active' ? 'Approve store' : 'Reject application'}
          </button>
        </form>
      )}
    </dialog>
  );
}
