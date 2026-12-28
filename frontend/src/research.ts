// Research inventory: leads collected in research/01 and research/02.
// These entries are NOT verified claims; reviewed projects live in atlas-data.json.

export const METHOD_LABEL = {
  scan: 'Quellen scannen',
  catalog: 'Katalog & Datenbank',
  text: 'Texte lesbar für Computer',
  notation: 'Noten lesbar für Computer',
  recognition: 'Automatische Erkennung',
  edition: 'Digitale Edition',
  analysis: 'Computeranalyse & KI',
  network: 'Personen, Orte, Verknüpfungen',
  software: 'Software & Trainingsdaten',
} as const;
export type MethodId = keyof typeof METHOD_LABEL;
export const METHOD_IDS = Object.keys(METHOD_LABEL) as MethodId[];

export interface ResearchGroup {
  id: string;
  name: string;
  /** Markdown document and heading these entries were taken from. */
  source: string;
  sourceSection: string;
}
export interface ResearchEntry {
  id: string;
  group: string;
  title: string;
  topic: string;
  methods: MethodId[];
  /** Tools, formats and standards named in the notes; absent when none is named. */
  technologies: string[];
  keywords?: string;
  url?: string;
  /** Set when a reviewed dossier for this entry exists in atlas-data.json. */
  atlasId?: string;
}
export interface ResearchInventory {
  asOf: string;
  groups: ResearchGroup[];
  entries: ResearchEntry[];
}
export interface ResearchFilters { query: string; group: string; method: '' | MethodId; technology: string }
export const EMPTY_RESEARCH_FILTERS: ResearchFilters = { query: '', group: '', method: '', technology: '' };

function record(value: unknown, path: string): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) throw new Error(`${path}: Objekt erwartet`);
  return value as Record<string, unknown>;
}
function list(value: unknown, path: string): unknown[] {
  if (!Array.isArray(value) || value.length === 0) throw new Error(`${path}: nicht leere Liste erwartet`);
  return value;
}
function text(value: unknown, path: string): string {
  if (typeof value !== 'string' || !value.trim()) throw new Error(`${path}: Text erwartet`);
  return value;
}

export function parseInventory(raw: unknown): ResearchInventory {
  const root = record(raw, 'inventory');
  if (root.schemaVersion !== 1) throw new Error('inventory.schemaVersion: Version 1 erwartet');
  const groups = list(root.groups, 'groups').map((item, i) => {
    const group = record(item, `groups[${i}]`);
    return {
      id: text(group.id, `groups[${i}].id`), name: text(group.name, `groups[${i}].name`),
      source: text(group.source, `groups[${i}].source`), sourceSection: text(group.sourceSection, `groups[${i}].sourceSection`),
    };
  });
  const groupIds = new Set(groups.map(g => g.id));
  const seen = new Set<string>();
  const entries = list(root.entries, 'entries').map((item, i): ResearchEntry => {
    const path = `entries[${i}]`;
    const entry = record(item, path);
    const id = text(entry.id, `${path}.id`);
    if (seen.has(id)) throw new Error(`${path}.id: doppelt (${id})`);
    seen.add(id);
    const group = text(entry.group, `${path}.group`);
    if (!groupIds.has(group)) throw new Error(`${path}.group: unbekannt (${group})`);
    // An empty list is valid: some notes name no method.
    if (!Array.isArray(entry.methods)) throw new Error(`${path}.methods: Liste erwartet`);
    for (const method of entry.methods) {
      if (!METHOD_IDS.includes(method as MethodId)) throw new Error(`${path}.methods: unbekannt (${String(method)})`);
    }
    return {
      id, group,
      title: text(entry.title, `${path}.title`),
      topic: text(entry.topic, `${path}.topic`),
      methods: entry.methods as MethodId[],
      technologies: entry.technologies === undefined ? []
        : list(entry.technologies, `${path}.technologies`).map((t, k) => text(t, `${path}.technologies[${k}]`)),
      ...(entry.keywords === undefined ? {} : { keywords: text(entry.keywords, `${path}.keywords`) }),
      ...(entry.url === undefined ? {} : { url: text(entry.url, `${path}.url`) }),
      ...(entry.atlasId === undefined ? {} : { atlasId: text(entry.atlasId, `${path}.atlasId`) }),
    };
  });
  return { asOf: text(root.asOf, 'asOf'), groups, entries };
}

/** Case- and accent-insensitive, so "museFREM" finds "Muséfrem". */
function normalize(value: string): string {
  return value.normalize('NFD').replace(/\p{M}/gu, '').toLocaleLowerCase('de');
}

export function filterEntries(inventory: ResearchInventory, filters: ResearchFilters): ResearchEntry[] {
  const names = new Map(inventory.groups.map(g => [g.id, g.name]));
  const words = normalize(filters.query).split(/\s+/).filter(Boolean);
  return inventory.entries.filter(entry => {
    if (filters.group && entry.group !== filters.group) return false;
    if (filters.method && !entry.methods.includes(filters.method)) return false;
    if (filters.technology && !entry.technologies.includes(filters.technology)) return false;
    const haystack = normalize([entry.title, entry.topic, entry.keywords, names.get(entry.group),
      ...entry.technologies, ...entry.methods.map(id => METHOD_LABEL[id])].join(' '));
    return words.every(word => haystack.includes(word));
  });
}

export function sortedGroups(inventory: ResearchInventory): ResearchGroup[] {
  return [...inventory.groups].sort((a, b) => a.name.localeCompare(b.name, 'de'));
}

export function technologiesOf(inventory: ResearchInventory): string[] {
  return [...new Set(inventory.entries.flatMap(e => e.technologies))].sort((a, b) => a.localeCompare(b, 'de'));
}
