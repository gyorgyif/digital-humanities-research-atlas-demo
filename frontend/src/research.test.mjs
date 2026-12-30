import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseAtlas, safeUrl } from './atlas.ts';
import { EMPTY_RESEARCH_FILTERS, filterEntries, parseInventory, sortedGroups } from './research.ts';

const read = name => JSON.parse(readFileSync(new URL(`../public/data/${name}`, import.meta.url), 'utf8'));
const raw = read('research-inventory.json');
const inventory = parseInventory(raw);
const titles = filters => filterEntries(inventory, { ...EMPTY_RESEARCH_FILTERS, ...filters }).map(e => e.title);

test('every country has entries, links are HTTPS and atlas references exist', () => {
  for (const group of inventory.groups) assert.ok(inventory.entries.some(e => e.group === group.id), group.id);
  const reviewed = new Set(parseAtlas(read('atlas-data.json')).projects.map(p => p.id));
  for (const entry of inventory.entries) {
    if (entry.url) assert.match(safeUrl(entry.url) ?? '', /^https:/, entry.id);
    if (entry.atlasId) assert.ok(reviewed.has(entry.atlasId), entry.id);
  }
});

test('public entries contain only the agreed fields (no column for unverified names)', () => {
  const allowed = new Set(['id', 'group', 'title', 'topic', 'methods', 'technologies', 'keywords', 'url', 'atlasId']);
  for (const entry of raw.entries) {
    assert.deepEqual(Object.keys(entry).filter(key => !allowed.has(key)), [], entry.id);
  }
});

test('rejects unknown countries, unknown methods and duplicate IDs', () => {
  const first = raw.entries[0];
  assert.throws(() => parseInventory({ ...raw, entries: [{ ...first, group: 'xx' }] }), /group/);
  assert.throws(() => parseInventory({ ...raw, entries: [{ ...first, methods: ['magic'] }] }), /methods/);
  assert.throws(() => parseInventory({ ...raw, entries: [first, first] }), /doppelt/);
});

test('combines search, country and method; search ignores case and accents', () => {
  assert.equal(titles({}).length, inventory.entries.length);
  assert.deepEqual(titles({ query: 'museFREM' }), ['Muséfrem']);
  assert.ok(titles({ query: 'japan' }).includes('Kuzushiji Dataset'));
  const recognized = titles({ group: 'jp', method: 'recognition' });
  assert.ok(recognized.includes('KuroNet (2019)'));
  assert.ok(!recognized.includes('Pre-Modern Japanese Text Dataset'));
  assert.equal(titles({ query: 'xyz nichts' }).length, 0);
});

// research/*.md is the source; the JSON is maintained by hand next to it.
test('matches the Markdown research notes (update both when an entry changes)', () => {
  const readMarkdown = name => readFileSync(new URL(`../../${name}`, import.meta.url), 'utf8');
  const words = value => value.toLowerCase().match(/[\p{L}\p{N}]+/gu) ?? [];
  const sources = [...new Set(inventory.groups.map(g => g.source))];
  const rowCount = markdown => markdown.split('\n## ').flatMap(section => candidateRows(section)).length;
  function candidateRows(section) {
    const lines = section.split('\n');
    const start = lines.findIndex(line => line.startsWith('| Recherchekandidat'));
    if (start < 0) return [];
    const rest = lines.slice(start + 2);
    const end = rest.findIndex(line => !line.startsWith('|'));
    return end < 0 ? rest : rest.slice(0, end);
  }
  for (const group of inventory.groups) {
    const markdown = readMarkdown(group.source);
    const section = markdown.split('\n## ').find(part => part.split('\n')[0].trim() === group.sourceSection);
    assert.ok(section, `Abschnitt fehlt im Markdown: ${group.sourceSection}`);
    const rows = candidateRows(section);
    const entries = inventory.entries.filter(e => e.group === group.id);
    assert.equal(entries.length, rows.length, `${group.name}: Zahl der Einträge in Markdown und JSON verschieden`);
    entries.forEach((entry, i) => {
      const known = new Set(words(rows[i].split('|')[1]));
      assert.deepEqual(words(entry.title).filter(word => !known.has(word)), [], `Titel weicht ab: ${entry.title}`);
      for (const name of entry.technologies) assert.ok(rows[i].includes(name), `${entry.title}: ${name} steht nicht im Markdown`);
      if (entry.url) assert.ok(markdown.includes(`(${entry.url})`), `${entry.title}: Link steht nicht im Markdown`);
    });
  }
  const total = sources.reduce((sum, name) => sum + rowCount(readMarkdown(name)), 0);
  assert.equal(inventory.entries.length, total, 'Markdown enthält Abschnitte, die im JSON fehlen');
});

test('filters by technology and never lists open checks as technologies', () => {
  assert.ok(titles({ technology: 'Kraken' }).includes('scriptott'));
  assert.ok(titles({ technology: 'MEI' }).length > 1);
  for (const entry of inventory.entries) {
    assert.ok(!entry.technologies.some(t => /prüfen|OMR/.test(t)), entry.id);
  }
});

test('sorts countries alphabetically in German', () => {
  const names = sortedGroups(inventory).map(g => g.name);
  assert.ok(names.indexOf('Österreich') < names.indexOf('Portugal'));
});

test('all four new atlas dossiers are reachable from the research inventory', () => {
  for (const id of ['pcp-on-web', 'musefrem', 'rism-online', 'executable-workflows-digital-music-research']) {
    assert.equal(inventory.entries.filter(e => e.atlasId === id).length, 1, id);
  }
});
