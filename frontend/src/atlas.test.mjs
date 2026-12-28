import { readFileSync } from 'node:fs';
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { parseAtlas, filterProjects, EMPTY_FILTERS, formOf, countriesOf, safeUrl } from './atlas.ts';

const raw = JSON.parse(readFileSync(new URL('../public/data/atlas-data.json', import.meta.url), 'utf8'));
const snapshot = parseAtlas(raw);
const projects = snapshot.projects;

test('reads actual step-09 snapshot without changing supplied assessments', () => {
  assert.ok(projects.length >= 8);
  const scriptott = projects.find(p => p.id === 'scriptott');
  assert.ok(scriptott);
  assert.equal(formOf(scriptott, 'recognized').status, 'in_progress');
  assert.ok(scriptott.assessments.some(a => a.topic === 'HTR' && a.assessment === 'documented_use'));
  const moravian = projects.find(p => p.id === 'moravian-knowledge-network');
  assert.ok(moravian);
  assert.equal(formOf(moravian, 'recognized').status, 'unassessed');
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
  assert.ok(!recognized.some(p => p.id === 'scriptott'));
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
