import { useEffect, useMemo, useState, type ReactNode } from 'react';
import {
  CLAIM_LABEL, EMPTY_FILTERS, FORM_IDS, FORM_LABEL, FORM_STATUSES, SCOPE_LABEL,
  STATUS_LABEL, countriesOf, countryName, filterProjects, formOf, parseAtlas,
  safeUrl, yearLabel,
  type AtlasSnapshot, type Assessment, type Evidence, type Filters, type FormClaim,
  type FormId, type FormStatus, type Project, type Source,
} from './atlas';
import { Masthead } from './Masthead';

type LoadState = { kind: 'loading' } | { kind: 'error'; message: string } |
  { kind: 'ready'; snapshot: AtlasSnapshot };

const STATUS_ICON: Record<FormStatus, string> = {
  documented: '✓', in_progress: '◐', planned: '◷',
  unassessed: '○', not_documented: '–', documented_absent: '×',
};
const CATEGORY_NAME: Record<string, string> = {
  method: 'Methode', technology: 'Technologie', activity: 'Aktivität',
};
const EVIDENCE_NAME: Record<string, string> = {
  supports: 'Stützt', contradicts: 'Widerspricht', contextualizes: 'Kontext',
};

function Status({ status }: { status: FormStatus }) {
  return <span className={`status status--${status}`}><span aria-hidden="true">{STATUS_ICON[status]}</span>{STATUS_LABEL[status]}</span>;
}

function ExternalLink({ url, children }: { url: string | null; children: ReactNode }) {
  const href = safeUrl(url);
  return href ? <a href={href} target="_blank" rel="noopener noreferrer">{children}<span className="external-mark" aria-hidden="true"> ↗</span></a> : <span>{children}</span>;
}

function Sources({ items }: { items: Source[] }) {
  if (!items.length) return <p className="muted small">Keine verknüpften Quellen in diesem Datensatz.</p>;
  return <ul className="source-list">
    {items.map((source, i) => <li key={i}>
      {'role' in source && <span className="source-role">{EVIDENCE_NAME[(source as Evidence).role] ?? (source as Evidence).role}</span>}
      <ExternalLink url={source.url}>{source.title}</ExternalLink>
      {source.locator && <p className="small">{source.locator}</p>}
      {source.citation && <p className="muted small">{source.citation}</p>}
      {source.doi && <p className="small">DOI: {source.doi}</p>}
      {source.accessedOn && <p className="muted tiny">Abruf: {source.accessedOn}</p>}
      {source.notes && <p className="small">{source.notes}</p>}
    </li>)}
  </ul>;
}

function Claim({ claim }: { claim: Assessment | FormClaim }) {
  const formClaim = 'formStatus' in claim ? claim : null;
  return <article className="claim">
    <div className="claim-heading">
      <strong>{claim.label}</strong>
      <span className="small muted">{CATEGORY_NAME[claim.category] ?? claim.category}</span>
    </div>
    <p className="small">{CLAIM_LABEL[claim.assessment] ?? claim.assessment}
      {claim.assessedOn && <span className="muted"> · {claim.assessedOn}</span>}</p>
    {formClaim && <div className="claim-status"><Status status={formClaim.formStatus}/><span className="small muted">{SCOPE_LABEL[formClaim.scope] ?? formClaim.scope}</span></div>}
    {claim.notes && <p>{claim.notes}</p>}
    {formClaim?.scopeNote && <p className="scope-note">{formClaim.scopeNote}</p>}
    <details className="evidence">
      <summary>Belege ({claim.evidence.length})</summary>
      <Sources items={claim.evidence}/>
    </details>
  </article>;
}

function ProjectDetail({ project }: { project: Project }) {
  return <aside className="detail" aria-labelledby="detail-title">
    <div className="detail-top">
      <div className="eyebrow">Projektdossier</div>
      <h2 id="detail-title">{project.title}</h2>
      <div className="metadata"><span>{yearLabel(project)}</span><span>{countriesOf(project).map(countryName).join(' · ') || 'Land ungeklärt'}</span></div>
      {project.description && <p className="description">{project.description}</p>}
      {project.researchFocus && <p className="focus"><strong>Forschungsfokus</strong><br/>{project.researchFocus}</p>}
      {safeUrl(project.website) && <ExternalLink url={project.website}>Projektwebsite</ExternalLink>}
      <div className="material-tags">{project.materials.map(m => <span key={m.code}>{m.name}</span>)}</div>
    </div>
    <section className="detail-section" aria-label="Erschließungsformen">
      <h3>Erschließungsformen</h3>
      {FORM_IDS.map(id => {
        const form = formOf(project, id);
        return <details className="form-detail" key={id}>
          <summary>
            <span>{FORM_LABEL[id]}<span className="tiny muted form-claim-count"> · {form.claims.length} Angaben</span></span>
            <Status status={form.status}/>
          </summary>
          {form.claims.length
            ? form.claims.map((claim, i) => <Claim key={i} claim={claim}/>)
            : <p className="muted small">In diesem Export liegen dazu keine geprüften Angaben vor. Daraus folgt nicht, dass die Form fehlt.</p>}
        </details>;
      })}
    </section>
    <section className="detail-section" aria-label="Weitere Projektdaten">
      <details className="detail-group">
        <summary>Institutionen <span className="count">{project.institutions.length}</span></summary>
        {project.institutions.map((item, i) => <article className="association" key={i}>
          <strong><ExternalLink url={item.website}>{item.name}</ExternalLink></strong>
          <p className="small muted">{[item.city, item.countryCode && countryName(item.countryCode), item.role].filter(Boolean).join(' · ')}</p>
          <details className="evidence"><summary>Belege ({item.evidence.length})</summary><Sources items={item.evidence}/></details>
        </article>)}
      </details>
      <details className="detail-group">
        <summary>Personen und Projektrollen <span className="count">{project.researchers.length}</span></summary>
        {project.researchers.length === 0 && <p className="muted small">Keine Personen im Datensatz erfasst.</p>}
        {project.researchers.map((item, i) => <article className="association" key={i}>
          <strong><ExternalLink url={item.website}>{item.name}</ExternalLink></strong>
          <p className="small muted">{item.role ?? 'Rolle ungeklärt'}</p>
          {item.orcid && <p className="small">ORCID: {item.orcid}</p>}
          <details className="evidence"><summary>Belege ({item.evidence.length})</summary><Sources items={item.evidence}/></details>
        </article>)}
      </details>
      <details className="detail-group">
        <summary>Methoden, Technologien, Aktivitäten <span className="count">{project.assessments.length}</span></summary>
        {project.assessments.length === 0 && <p className="muted small">Keine Einzelbewertungen im Datensatz.</p>}
        {project.assessments.map((claim, i) => <Claim key={i} claim={claim}/>)}
      </details>
      <details className="detail-group">
        <summary>Projektquellen <span className="count">{project.sources.length}</span></summary>
        <Sources items={project.sources}/>
      </details>
    </section>
  </aside>;
}

function Atlas({ snapshot }: { snapshot: AtlasSnapshot }) {
  const [filters, setFilters] = useState<Filters>(EMPTY_FILTERS);
  const [selectedId, setSelectedId] = useState(() => {
    // #projekt=<id> opens a dossier directly, e.g. from the research list.
    const linked = new URLSearchParams(window.location.hash.slice(1)).get('projekt');
    return snapshot.projects.find(p => p.id === linked)?.id ?? snapshot.projects[0]?.id ?? '';
  });
  const countries = useMemo(() => [...new Set(snapshot.projects.flatMap(countriesOf))].sort(), [snapshot]);
  const filtered = useMemo(() => filterProjects(snapshot.projects, filters), [snapshot, filters]);
  const selected = filtered.find(p => p.id === selectedId) ?? filtered[0];
  const active = Object.values(filters).some(Boolean);
  function chooseProject(id: string) {
    setSelectedId(id);
    // When the dossier is below the matrix, the explicit project selection
    // should take the reader there instead of silently changing a distant panel.
    if (window.matchMedia('(max-width: 1120px)').matches) {
      requestAnimationFrame(() => document.getElementById('detail-title')?.scrollIntoView({ block: 'start' }));
    }
  }
  function chooseForm(id: FormId) {
    // The tiles apply the documented filter; they do not infer a new status.
    setFilters(current => current.form === id && current.status === 'documented'
      ? { ...current, form: '', status: '' }
      : { ...current, form: id, status: 'documented' });
  }
  return <div className="shell">
    <Masthead current="atlas">Öffentlicher Datenexport <span className="snapshot-date">{snapshot.exportedOn}</span></Masthead>
    <main>
      <section className="intro" aria-labelledby="page-title">
        <div>
          <div className="eyebrow">Digital Musicology · Forschungssoftware</div>
          <h1 id="page-title">Forschungsprojekte im Vergleich</h1>
          <p>Wie werden historische Quellen digital erschlossen? Vergleiche dokumentierte Verfahren und prüfe die Belege im jeweiligen Projektdossier.</p>
          <p><a href={`${import.meta.env.BASE_URL}recherche.html`}>Zur internationalen Recherche mit über 100 Einträgen →</a></p>
        </div>
        <div className="project-total"><strong>{snapshot.projects.length}</strong><span>Projekte im Export</span></div>
      </section>
      <section className="overview" aria-label="Projekte mit belegten Erschließungsformen im gesamten Export">
        {FORM_IDS.map((id, i) => {
          const count = snapshot.projects.filter(p => formOf(p, id).status === 'documented').length;
          const pressed = filters.form === id && filters.status === 'documented';
          return <button className={`overview-card ${pressed ? 'is-active' : ''}`} type="button" key={id} onClick={() => chooseForm(id)} aria-pressed={pressed} aria-label={`${FORM_LABEL[id]}: ${count} Projekte mit belegtem Status. Filter umschalten.`}>
            <span className="overview-label"><span className={`form-symbol form-symbol--${i}`} aria-hidden="true"/>{FORM_LABEL[id]}</span>
            <span className="overview-number">{count}<span> / {snapshot.projects.length}</span></span>
            <span className="bar-track" aria-hidden="true"><span style={{ width: `${100 * count / snapshot.projects.length}%` }}/></span>
            <span className="tiny muted">Projekte mit Status „Belegt“</span>
          </button>;
        })}
      </section>
      <section className="workspace-grid">
        <div className="matrix-panel">
          <div className="matrix-heading">
            <h2>Projektmatrix</h2>
            <span className="result-count" aria-live="polite">{filtered.length} von {snapshot.projects.length} Projekten</span>
          </div>
          <div className="filters" aria-label="Projektfilter">
            <label className="search-field">Suche
              <input type="search" value={filters.query} onChange={e => setFilters({ ...filters, query: e.target.value })} placeholder="Projekt, Person, Methode …"/>
            </label>
            <label>Land
              <select aria-label="Land" value={filters.country} onChange={e => setFilters({ ...filters, country: e.target.value })}>
                <option value="">Alle Länder</option>
                {countries.map(code => <option value={code} key={code}>{countryName(code)}</option>)}
              </select>
            </label>
            <label>Erschließungsform
              <select aria-label="Erschließungsform" value={filters.form} onChange={e => setFilters({ ...filters, form: e.target.value as Filters['form'], status: e.target.value ? (filters.status || 'documented') : filters.status })}>
                <option value="">Alle Formen</option>
                {FORM_IDS.map(id => <option value={id} key={id}>{FORM_LABEL[id]}</option>)}
              </select>
            </label>
            <label>Status
              <select aria-label="Status" value={filters.status} onChange={e => setFilters({ ...filters, status: e.target.value as Filters['status'] })}>
                <option value="">Alle Status</option>
                {FORM_STATUSES.map(status => <option key={status} value={status}>{STATUS_LABEL[status]}</option>)}
              </select>
            </label>
          </div>
          {active && <div className="filter-actions"><span className="tiny muted">{filters.status && !filters.form ? 'Status trifft auf mindestens eine Form zu.' : 'Filter aktiv'}</span><button className="text-button" onClick={() => setFilters(EMPTY_FILTERS)} type="button">Filter zurücksetzen</button></div>}
          {filtered.length > 0 && <p className="mobile-hint">Seitlich wischen für alle Formen · Projekttitel öffnet Dossier</p>}
          {filtered.length ? <div className="table-scroll" tabIndex={0} role="region" aria-label="Vergleichstabelle; horizontal scrollbar bei schmalem Bildschirm">
            <table>
              <thead><tr><th scope="col">Projekt</th>{FORM_IDS.map(id => <th scope="col" key={id} className={filters.form === id ? 'filtered-col' : ''}>{FORM_LABEL[id]}</th>)}</tr></thead>
              <tbody>
                {filtered.map(project => <tr key={project.id} className={selected?.id === project.id ? 'selected-row' : ''}>
                  <th scope="row">
                    <button className="project-button" onClick={() => chooseProject(project.id)} type="button" aria-pressed={selected?.id === project.id}>
                      <strong>{project.title}</strong>
                      <span>{countriesOf(project).join(' / ') || '—'} · {yearLabel(project)}</span>
                    </button>
                  </th>
                  {FORM_IDS.map(id => <td key={id} className={filters.form === id ? 'filtered-col' : ''}><Status status={formOf(project, id).status}/></td>)}
                </tr>)}
              </tbody>
            </table>
          </div> : <div className="empty"><h3>Keine passenden Projekte</h3><p>Ändere die Suche oder die Filter, um weitere Projekte anzuzeigen.</p><button className="reset-button" type="button" onClick={() => setFilters(EMPTY_FILTERS)}>Alle Projekte anzeigen</button></div>}
          <div className="legend" aria-label="Legende">
            {FORM_STATUSES.map(status => <Status key={status} status={status}/>)}
          </div>
          <p className="method-note">Die vier Formen sind unabhängige Eigenschaften, keine Reifestufen. „Ungeprüft“ und „Nicht belegt“ bedeuten nicht, dass eine Form fehlt. Die Aussagen gelten für die dokumentierten Projektbelege, nicht pauschal für eine Institution.</p>
        </div>
        {selected ? <ProjectDetail key={selected.id} project={selected}/> : <aside className="detail no-selection"><h2>Projektdossier</h2><p className="muted">Ein passendes Projekt auswählen, um seine Angaben und Belege zu prüfen.</p></aside>}
      </section>
      <footer>
        <span>Györgyi Farkas · Forschungsatlas in Entwicklung</span>
        <span>JSON-Schema {snapshot.schemaVersion} · Quelle: öffentlicher Java/PostgreSQL-Export · <a href={import.meta.env.BASE_URL + 'data/atlas-data.json'}>JSON ansehen</a></span>
      </footer>
    </main>
  </div>;
}

export function App() {
  const [state, setState] = useState<LoadState>({ kind: 'loading' });
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    const controller = new AbortController();
    setState({ kind: 'loading' });
    async function load() {
      try {
        const response = await fetch(import.meta.env.BASE_URL + 'data/atlas-data.json', { signal: controller.signal });
        if (!response.ok) throw new Error(`Datenexport konnte nicht geladen werden (HTTP ${response.status}).`);
        const snapshot = parseAtlas(await response.json());
        if (!controller.signal.aborted) setState({ kind: 'ready', snapshot });
      } catch (error) {
        if (!controller.signal.aborted) setState({ kind: 'error', message: error instanceof Error ? error.message : 'Unbekannter Fehler' });
      }
    }
    void load();
    return () => controller.abort();
  }, [attempt]);
  if (state.kind === 'ready') return <Atlas snapshot={state.snapshot}/>;
  if (state.kind === 'loading') return <main className="loading-screen" role="status"><h1>Digital Humanities Research Atlas</h1><p>Datenexport wird geladen …</p></main>;
  return <main className="loading-screen" role="alert">
    <h1>Der Atlas konnte nicht geöffnet werden.</h1>
    <p>{state.message}</p><p>Prüfe, ob der JSON-Export aus Schritt 09 vorhanden und mit Schema-Version 1 kompatibel ist.</p>
    <button className="reset-button" onClick={() => setAttempt(n => n + 1)}>Erneut versuchen</button>
  </main>;
}
