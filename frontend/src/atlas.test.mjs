import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseAtlas, filterProjects, EMPTY_FILTERS, formOf, countriesOf, safeUrl } from './atlas.ts';

const raw = JSON.parse(readFileSync(new URL('../public/data/atlas-data.json', import.meta.url), 'utf8'));
const snapshot = parseAtlas(raw);
const projects = snapshot.projects;

test('reads the reviewed snapshot without changing supplied assessments', () => {
  assert.ok(projects.length >= 8);
  const scriptott = projects.find(p => p.id === 'scriptott');
  assert.ok(scriptott);
  assert.equal(formOf(scriptott, 'recognized').status, 'in_progress');
  assert.ok(scriptott.assessments.some(a => a.topic === 'HTR' && a.assessment === 'documented_use'));
  const moravian = projects.find(p => p.id === 'moravian-knowledge-network');
  assert.ok(moravian);
  assert.equal(formOf(moravian, 'recognized').status, 'in_progress');
  const htr = formOf(moravian, 'recognized').claims.find(c => c.topic === 'HTR');
  assert.equal(htr?.assessment, 'documented_use');
  assert.equal(htr?.formStatus, 'in_progress');
  assert.match(htr?.scopeNote ?? '', /completed automatic recognition corpus is not established/);
  assert.ok(htr?.evidence.some(e => e.role === 'supports'));

  const hof = projects.find(p => p.id === 'herrschaft-vermessen');
  assert.ok(hof);
  const digitized = formOf(hof, 'digitized');
  assert.equal(digitized.status, 'documented');
  const images = digitized.claims.find(c => c.topic === 'image_digitization');
  assert.match(images?.scopeNote ?? '', /20 pages.*SLUB/);
  assert.ok(images?.evidence.some(e => e.url === 'https://zenodo.org/records/15303243' && e.role === 'supports'));

  const opera = projects.find(p => p.id === 'dresdner-opernarchiv-digital');
  assert.ok(opera);
  assert.equal(opera.endYear, 2014);
  assert.match(opera.description ?? '', /2012–2014.*2012–2015.*unresolved/);
  assert.ok(opera.sources.some(e => e.locator === 'Laufzeit' && e.notes?.includes('2012–2014')));
  assert.ok(opera.sources.some(e => e.locator === 'p. 211, footnote 1' && e.notes?.includes('2012–2015')));
});

test('rejects invalid snapshots, duplicate project IDs, invalid form status and missing evidence', () => {
  assert.throws(() => parseAtlas({ ...raw, schemaVersion: 2 }), /schemaVersion/);
  assert.throws(() => parseAtlas({ ...raw, projects: [] }), /projects/);
  assert.throws(() => parseAtlas({ ...raw, projects: [...raw.projects, raw.projects[0]] }), /id/);
  let broken = structuredClone(raw);
  broken.projects[0].forms[0].status = 'not-a-status';
  assert.throws(() => parseAtlas(broken), /status/);
  broken = structuredClone(raw);
  broken.projects[0].assessments[0].evidence = null;
  assert.throws(() => parseAtlas(broken), /evidence/);
});

test('combines country, search and documented-form filters', () => {
  const germany = filterProjects(projects, { ...EMPTY_FILTERS, country: 'DE' });
  assert.ok(germany.length > 0);
  assert.ok(germany.every(p => countriesOf(p).includes('DE')));
  assert.ok(!germany.some(p => p.id === 'scriptott'));
  const recognized = filterProjects(projects, { ...EMPTY_FILTERS, form: 'recognized', status: 'documented' });
  assert.ok(recognized.length > 0);
  assert.ok(recognized.every(p => formOf(p, 'recognized').status === 'documented'));
  assert.ok(!recognized.some(p => ['scriptott', 'moravian-knowledge-network'].includes(p.id)));
  const inProgress = filterProjects(projects, { ...EMPTY_FILTERS, form: 'recognized', status: 'in_progress' });
  assert.deepEqual(inProgress.map(p => p.id).sort(), ['moravian-knowledge-network', 'scriptott']);
  const results = filterProjects(projects, { ...EMPTY_FILTERS, query: 'stefan beckert', country: 'DE', form: 'recognized', status: 'documented' });
  assert.deepEqual(results.map(p => p.id), ['herrschaft-vermessen']);
  assert.equal(filterProjects(projects, { ...EMPTY_FILTERS, query: 'no matched project xyz' }).length, 0);
});

test('external links allow HTTP(S) only', () => {
  assert.equal(safeUrl('javascript:alert(1)'), undefined);
  assert.equal(safeUrl('file:///etc/passwd'), undefined);
  assert.equal(safeUrl(null), undefined);
  assert.equal(safeUrl('https://example.org/'), 'https://example.org/');
});
