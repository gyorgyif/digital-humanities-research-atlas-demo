import { useEffect, useMemo, useState } from 'react';
import { parseAtlas, safeUrl } from './atlas';
import { Masthead } from './Masthead';
import {
  EMPTY_RESEARCH_FILTERS, METHOD_IDS, METHOD_LABEL, filterEntries, parseInventory, sortedGroups, technologiesOf,
  type ResearchEntry, type ResearchFilters, type ResearchInventory,
} from './research';

type LoadState = { kind: 'loading' } | { kind: 'error'; message: string } |
  { kind: 'ready'; inventory: ResearchInventory; reviewedCount: number };

const REPOSITORY = 'https://github.com/gyorgyif/digital-humanities-research-atlas-demo/blob/main/';

const GLOSSARY: [string, string][] = [
  ['OCR', 'Der Computer liest gedruckte Schrift.'],
  ['HTR', 'Der Computer liest Handschrift.'],
  ['OMR', 'Der Computer liest Noten.'],
  ['TEI', 'Standard, um Texte für Computer auszuzeichnen.'],
  ['Kraken', 'Software, die Schrift auf Bildern erkennt.'],
  ['Verovio', 'Software, die Noten im Browser anzeigt.'],
  ['IIIF', 'Standard, um digitalisierte Bilder zwischen Bibliotheken auszutauschen.'],
  ['MEI, MusicXML, Humdrum', 'Formate, um Noten für Computer aufzuschreiben.'],
  ['LOD, Linked Data', 'Daten, die über Projekte hinweg miteinander verknüpft sind.'],
  ['NLP, NER', 'Der Computer wertet Sprache aus und erkennt zum Beispiel Namen und Orte.'],
  ['MIR', 'Suche und Analyse in Musikdaten.'],
  ['ML, KI', 'Verfahren, die aus Beispielen lernen.'],
  ['GIS', 'Digitale Karten und Ortsdaten.'],
  ['Prosopografie', 'Erforschung von Personengruppen und ihren Lebensläufen.'],
  ['Incipit', 'Anfang eines Musikstücks, an dem man es wiedererkennt.'],
];

const dateFormat = new Intl.DateTimeFormat('de-DE', { dateStyle: 'long', timeZone: 'UTC' });

async function loadJson(path: string, signal: AbortSignal): Promise<unknown> {
  const response = await fetch(import.meta.env.BASE_URL + path, { signal });
  if (!response.ok) throw new Error(`Daten konnten nicht geladen werden (HTTP ${response.status}).`);
  return response.json();
}

function Entry({ entry }: { entry: ResearchEntry }) {
  const href = safeUrl(entry.url ?? null);
  return <li className="lead">
    <div className="lead-main">
      <h3>{entry.title}</h3>
      <p>{entry.topic}</p>
    </div>
    <div className="lead-methods">
      {entry.methods.length > 0 && <ul className="chips" aria-label="Mögliche Methoden">
        {entry.methods.map(id => <li key={id}>{METHOD_LABEL[id]}</li>)}
      </ul>}
      {entry.technologies.length > 0 && <p className="lead-tech"><span>{entry.atlasId ? 'Technologien:' : 'Technologien (noch zu prüfen):'}</span> {entry.technologies.join(' · ')}</p>}
      {entry.keywords && <p className="lead-keywords">{entry.keywords}</p>}
    </div>
    <div className="lead-links">
      {href && <a href={href} target="_blank" rel="noopener noreferrer" aria-label={`Website zu ${entry.title}`}>Website<span aria-hidden="true"> ↗</span></a>}
      {entry.atlasId && <a className="reviewed-link" href={`${import.meta.env.BASE_URL}#projekt=${entry.atlasId}`}>✓ Mit Belegen im Atlas</a>}
    </div>
  </li>;
}

function Inventory({ inventory, reviewedCount }: { inventory: ResearchInventory; reviewedCount: number }) {
  const [filters, setFilters] = useState<ResearchFilters>(EMPTY_RESEARCH_FILTERS);
  const groups = useMemo(() => sortedGroups(inventory), [inventory]);
  const technologies = useMemo(() => technologiesOf(inventory), [inventory]);
  const filtered = useMemo(() => filterEntries(inventory, filters), [inventory, filters]);
  const visible = groups
    .map(group => ({ ...group, entries: filtered.filter(e => e.group === group.id) }))
    .filter(group => group.entries.length > 0);
  const active = Object.values(filters).some(Boolean);
  const total = inventory.entries.length;
  const reviewedEntries = inventory.entries.filter(e => e.atlasId).length;
  return <div className="shell">
    <Masthead current="research">Stand der Recherche <span className="snapshot-date">{dateFormat.format(new Date(inventory.asOf))}</span></Masthead>
    <main>
      <section className="intro" aria-labelledby="page-title">
        <div>
          <div className="eyebrow">Digital Humanities · Digital Musicology</div>
          <h1 id="page-title">Internationale Recherche</h1>
          <p>Wer macht historische Texte und Noten digital zugänglich, und womit? Diese Liste sammelt Projekte, Sammlungen und Institutionen aus Europa, Nordamerika und Asien. Aus ihr wächst der Atlas.</p>
        </div>
      </section>
      <section className="tiers" aria-label="Stand der Prüfung">
        <a className="tier tier--reviewed" href={import.meta.env.BASE_URL}>
          <strong>{reviewedCount}</strong>
          <span><b>Projekte mit Quellen belegt</b>Mit Belegen im Atlas nachzulesen →</span>
        </a>
        <div className="tier">
          <strong>{total}</strong>
          <span><b>Einträge recherchiert</b>{reviewedEntries} davon sind im Atlas belegt, die übrigen noch nicht einzeln geprüft. Überschneidungen möglich. Methoden und Technologien sind Hinweise für die weitere Prüfung.</span>
        </div>
      </section>
      <section className="matrix-panel" aria-labelledby="list-title">
        <div className="matrix-heading">
          <h2 id="list-title">Einträge nach Ländern</h2>
          <span className="result-count" aria-live="polite">{filtered.length} von {total} Einträgen</span>
        </div>
        <div className="filters filters--research">
          <label className="search-field">Suche
            <input type="search" value={filters.query} onChange={e => setFilters({ ...filters, query: e.target.value })} placeholder="Zum Beispiel Laute, Bologna, Handschrift …"/>
          </label>
          <label>Land
            <select value={filters.group} onChange={e => setFilters({ ...filters, group: e.target.value })}>
              <option value="">Alle Länder</option>
              {groups.map(g => <option key={g.id} value={g.id}>{g.name}</option>)}
            </select>
          </label>
          <label>Methode
            <select value={filters.method} onChange={e => setFilters({ ...filters, method: e.target.value as ResearchFilters['method'] })}>
              <option value="">Alle Methoden</option>
              {METHOD_IDS.map(id => <option key={id} value={id}>{METHOD_LABEL[id]}</option>)}
            </select>
          </label>
          <label>Technologie
            <select value={filters.technology} onChange={e => setFilters({ ...filters, technology: e.target.value })}>
              <option value="">Alle Technologien</option>
              {technologies.map(name => <option key={name} value={name}>{name}</option>)}
            </select>
          </label>
        </div>
        <p className="tech-note">Technologien stehen nur bei {inventory.entries.filter(e => e.technologies.length > 0).length} Einträgen, bei denen die Recherche konkrete Werkzeuge, Formate oder Standards nennt. Das sind Hinweise, keine Nachweise.</p>
        {active && <div className="filter-actions"><span className="tiny muted">Filter aktiv</span><button className="text-button" type="button" onClick={() => setFilters(EMPTY_RESEARCH_FILTERS)}>Filter zurücksetzen</button></div>}
        {visible.map(group => <section className="country" key={group.id} aria-labelledby={`land-${group.id}`}>
          <div className="country-heading">
            <h2 id={`land-${group.id}`}>{group.name} <span>{group.entries.length}</span></h2>
            <a href={REPOSITORY + group.source} target="_blank" rel="noopener noreferrer" aria-label={`Recherchenotizen zu ${group.name}`}>Recherchenotizen<span aria-hidden="true"> ↗</span></a>
          </div>
          <ul className="leads">{group.entries.map(entry => <Entry key={entry.id} entry={entry}/>)}</ul>
        </section>)}
        {visible.length === 0 && <div className="empty"><h3>Keine passenden Einträge</h3><p>Ändere die Suche oder die Filter.</p><button className="reset-button" type="button" onClick={() => setFilters(EMPTY_RESEARCH_FILTERS)}>Alle Einträge anzeigen</button></div>}
      </section>
      <details className="glossary">
        <summary>Abkürzungen kurz erklärt</summary>
        <dl>{GLOSSARY.map(([term, meaning]) => <div key={term}><dt>{term}</dt><dd>{meaning}</dd></div>)}</dl>
      </details>
      <footer>
        <span>Györgyi Farkas · Forschungsatlas in Entwicklung</span>
        <span>Die Länder ordnen die Recherche. Internationale Projekte können zu mehreren Ländern gehören.</span>
      </footer>
    </main>
  </div>;
}

export function Research() {
  const [state, setState] = useState<LoadState>({ kind: 'loading' });
  useEffect(() => {
    const controller = new AbortController();
    async function load() {
      try {
        const [inventory, atlas] = await Promise.all([
          loadJson('data/research-inventory.json', controller.signal),
          loadJson('data/atlas-data.json', controller.signal),
        ]);
        const ready = { inventory: parseInventory(inventory), reviewedCount: parseAtlas(atlas).projects.length };
        if (!controller.signal.aborted) setState({ kind: 'ready', ...ready });
      } catch (error) {
        if (!controller.signal.aborted) setState({ kind: 'error', message: error instanceof Error ? error.message : 'Unbekannter Fehler' });
      }
    }
    void load();
    return () => controller.abort();
  }, []);
  if (state.kind === 'ready') return <Inventory inventory={state.inventory} reviewedCount={state.reviewedCount}/>;
  if (state.kind === 'loading') return <main className="loading-screen" role="status"><h1>Internationale Recherche</h1><p>Einträge werden geladen …</p></main>;
  return <main className="loading-screen" role="alert"><h1>Die Recherche konnte nicht geöffnet werden.</h1><p>{state.message}</p><p>Bitte lade die Seite neu.</p></main>;
}
