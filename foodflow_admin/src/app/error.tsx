'use client';

export default function ErrorPage({ reset }: { reset: () => void }) {
  return <section role="alert">
    <p>Unable to open this page. Check your connection and selected environment.</p>
    <button className="btn btn-secondary" onClick={reset}>Retry</button>
  </section>;
}
