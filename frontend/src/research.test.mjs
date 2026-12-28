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
