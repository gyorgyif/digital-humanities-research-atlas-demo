import type { ReactNode } from 'react';

export function Masthead({ current, children }: { current: 'atlas' | 'research'; children: ReactNode }) {
  const base = import.meta.env.BASE_URL;
  return <header className="masthead">
    <div className="brand">
      <div className="brand-mark" aria-hidden="true"><span/><span/><span/><span/></div>
      <span>Digital Humanities <strong>Research Atlas</strong></span>
    </div>
    <nav className="site-nav" aria-label="Seiten">
      <a href={base} aria-current={current === 'atlas' ? 'page' : undefined}>Projekte mit Belegen</a>
      <a href={`${base}recherche.html`} aria-current={current === 'research' ? 'page' : undefined}>Internationale Recherche</a>
    </nav>
    <div className="snapshot"><span className="snapshot-dot"/> {children}</div>
  </header>;
}
