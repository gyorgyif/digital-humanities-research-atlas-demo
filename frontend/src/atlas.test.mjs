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

test('international dossiers retain evidence, scope, countries and planned status', () => {
  const cases = [
    ['pcp-on-web', 'DE', 'documented', 'documented'],
    ['musefrem', 'FR', 'documented', 'unassessed'],
    ['rism-online', 'CH', 'documented', 'documented'],
    ['executable-workflows-digital-music-research', 'AT', 'unassessed', 'planned'],
  ];
  assert.ok(projects.length >= 12);
  for (const [id, country, structured, semantic] of cases) {
    const p = projects.find(p => p.id === id);
    assert.ok(p, id);
    assert.ok(countriesOf(p).includes(country), id);
    assert.equal(formOf(p, 'structured').status, structured, id);
    assert.equal(formOf(p, 'semantic').status, semantic, id);
    assert.equal(formOf(p, 'recognized').status, 'unassessed', id);
    assert.equal(formOf(p, 'digitized').status, 'unassessed', id);
    assert.ok(p.sources.length >= 2, id);
    assert.ok(p.institutions.every(i => i.evidence.some(e => e.role === 'supports')), id);
    assert.ok(p.researchers.every(r => r.evidence.some(e => e.role === 'supports')), id);
    assert.ok(p.assessments.every(a => a.evidence.some(e => e.role === 'supports' && e.url && e.locator)), id);
  }
  const pcp = projects.find(p => p.id === 'pcp-on-web');
  assert.equal(pcp.endYear, null);
  assert.ok(pcp.researchers.some(r => r.name === 'Thomas Riechert'));
  assert.ok(formOf(pcp, 'semantic').claims.some(c => c.topic === 'RDF' && c.scope === 'historical_person_data'));
  const rism = projects.find(p => p.id === 'rism-online');
  assert.ok(rism.researchers.some(r => r.name === 'Laurent Pugin'));
  assert.ok(formOf(rism, 'semantic').claims.some(c => c.topic === 'RDF' && c.scope === 'catalogue_metadata'));
  assert.ok(formOf(rism, 'structured').claims.some(c => c.topic === 'INC' && c.scope === 'source_excerpts'));
  const musefrem = projects.find(p => p.id === 'musefrem');
  assert.equal(musefrem.startYear, 2002);
  assert.equal(musefrem.endYear, null);
  const vienna = projects.find(p => p.id === 'executable-workflows-digital-music-research');
  assert.equal(vienna.startYear, 2026);
  assert.equal(vienna.endYear, 2028);
  assert.ok(vienna.researchers.some(r => r.name === 'David Morrison-Weigl' && r.role === 'project lead'));
  assert.ok(vienna.assessments.every(a => ['planned_use', 'planned'].includes(a.assessment)));
  assert.match(formOf(vienna, 'semantic').claims[0].scopeNote, /finished components.*not established/);
});
