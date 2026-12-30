-- Public snapshot only. Titles must match the reviewed public seed; the slugs
-- are stable across PostgreSQL installations. Adding a project requires review.
-- Never use this query against a database containing private research notes.
WITH approved(slug, title) AS (
    VALUES
        ('schrank-ii', 'Dresdner Hofkapelle — Schrank II'),
        ('scriptott', 'scriptott — Ottoman Handwritten Text Recognition'),
        ('hofkirche-kpms', 'Dresdner Hofkirche und Königliche Privat-Musikaliensammlung'),
        ('dresdner-opernarchiv-digital', 'Dresdner Opernarchiv digital'),
        ('musikverlagsdatenbank', 'Geschmacksbildung und Verlagspolitik — Musikverlagsdatenbank'),
        ('schlegel-correspondence', 'Digitale Edition der Korrespondenz August Wilhelm Schlegels'),
        ('herrschaft-vermessen', 'Herrschaft Vermessen — Dresdner Hofdiarien'),
        ('moravian-knowledge-network', 'Moravian Knowledge Network — Herrnhutische Wissensarchive'),
        ('pcp-on-web', 'PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit'),
        ('musefrem', 'Muséfrem — Musiciens d’Église à l’époque moderne'),
        ('rism-online', 'RISM Online'),
        ('executable-workflows-digital-music-research', 'Executable Workflows for Digital Music Research')
),
selected AS (
    SELECT a.slug, p.*
    FROM approved a JOIN projects p ON p.title = a.title
),
-- Individual assessments retain their original status, even when a UI form
-- describes a different question (e.g. HTR use vs. recognised source content).
claims AS (
    SELECT p.id AS project_id, 'method' AS category, pm.id AS claim_id,
           m.code AS topic, m.name AS label, pm.assessment::text AS assessment,
           pm.assessed_on, pm.notes, NULL::text AS relationship
    FROM selected p JOIN project_methods pm ON pm.project_id = p.id
    JOIN methods m ON m.id = pm.method_id
    UNION ALL
    SELECT p.id, 'activity', pa.id, pa.activity::text, pa.activity::text,
           pa.assessment::text, pa.assessed_on, pa.notes, NULL::text
    FROM selected p JOIN project_activity_assessments pa ON pa.project_id = p.id
    UNION ALL
    SELECT p.id, 'technology', pt.id, t.name, t.name,
           pt.assessment::text, pt.assessed_on, pt.notes, pt.relationship::text
    FROM selected p JOIN project_technologies pt ON pt.project_id = p.id
    JOIN technologies t ON t.id = pt.technology_id
),
evidence_rows AS (
    SELECT 'method' AS category, project_method_id AS claim_id, source_id,
           role::text AS role, locator, notes FROM method_evidence
    UNION ALL
    SELECT 'activity', activity_assessment_id, source_id, role::text, locator, notes
    FROM activity_evidence
    UNION ALL
    SELECT 'technology', project_technology_id, source_id, role::text, locator, notes
    FROM technology_evidence
    UNION ALL
    SELECT 'institution', project_institution_id, source_id, role::text, locator, notes
    FROM project_institution_evidence
    UNION ALL
    SELECT 'researcher', project_researcher_id, source_id, role::text, locator, notes
    FROM project_researcher_evidence
),
evidence AS (
    SELECT e.category, e.claim_id,
           bool_or(e.role = 'supports') AS supported,
           bool_or(e.role = 'contradicts') AS contradicted,
           jsonb_agg(jsonb_build_object(
               'title', s.title, 'url', s.url, 'doi', s.doi,
               'citation', s.citation, 'accessedOn', s.accessed_on,
               'role', e.role, 'locator', e.locator, 'notes', e.notes
           ) ORDER BY s.title, e.locator, e.role, s.id) AS items
    FROM evidence_rows e JOIN sources s ON s.id = e.source_id
    GROUP BY e.category, e.claim_id
),
claim_documents AS (
    SELECT c.*, coalesce(e.supported, false) AS supported,
           coalesce(e.contradicted, false) AS contradicted,
           jsonb_build_object(
               'category', c.category, 'topic', c.topic, 'label', c.label,
               'assessment', c.assessment, 'assessedOn', c.assessed_on,
               'notes', c.notes, 'relationship', c.relationship,
               'evidence', coalesce(e.items, '[]'::jsonb)
           ) AS document
    FROM claims c LEFT JOIN evidence e
        ON e.category = c.category AND e.claim_id = c.claim_id
),
-- Independent access forms, not cumulative levels. Scope describes the
-- relevant evidence in the present curated records, not an entire institution.
form_rules(category, topic, form, scope) AS (
    VALUES
        ('method', 'DIG', 'digitized', 'source_images'),
        ('activity', 'image_digitization', 'digitized', 'source_images'),
        ('method', 'OCR', 'recognized', 'source_content'),
        ('method', 'HTR', 'recognized', 'source_content'),
        ('method', 'OMR', 'recognized', 'source_content'),
        ('method', 'CAT', 'structured', 'catalogue_metadata'),
        ('method', 'INC', 'structured', 'source_excerpts'),
        ('method', 'STRUCT', 'structured', 'source_content'),
        ('method', 'TEI', 'structured', 'source_content'),
        ('method', 'MEI', 'structured', 'source_content'),
        ('method', 'RDF', 'semantic', 'scope_requires_review'),
        ('method', 'LOD', 'semantic', 'scope_requires_review'),
        ('technology', 'GND', 'semantic', 'catalogue_metadata')
),
form_names(form, position) AS (
    VALUES ('digitized', 1), ('recognized', 2), ('structured', 3), ('semantic', 4)
),
form_claims AS (
    SELECT p.id AS project_id, f.form,
           CASE
               WHEN p.slug IN ('pcp-on-web', 'musefrem') AND c.topic IN ('STRUCT', 'RDF')
                   THEN 'historical_person_data'
               WHEN p.slug = 'rism-online' AND c.topic = 'RDF'
                   THEN 'catalogue_metadata'
               ELSE f.scope
           END AS scope,
           c.category, c.topic,
           c.claim_id, c.document,
           CASE
               WHEN c.contradicted THEN 'unassessed'
               WHEN c.assessment IN ('documented_use', 'documented') AND NOT c.supported
                   THEN 'unassessed'
               -- HTR workflow is attested, but a completed recognition output
               -- is not attested by these particular training-data sources.
               WHEN p.slug IN ('scriptott', 'moravian-knowledge-network')
                    AND f.form = 'recognized' AND c.topic = 'HTR'
                    AND c.assessment = 'documented_use' AND c.supported
                   THEN 'in_progress'
               -- A new RDF record needs a scope review; do not infer that
               -- semantic links describe the contents of a historical source.
               WHEN p.slug IN ('pcp-on-web', 'rism-online') AND c.topic = 'RDF'
                    AND c.assessment = 'documented_use' AND c.supported
                   THEN 'documented'
               WHEN p.slug = 'executable-workflows-digital-music-research'
                    AND c.topic = 'LOD' AND c.assessment = 'planned_use' AND c.supported
                   THEN 'planned'
               WHEN f.scope = 'scope_requires_review' THEN 'unassessed'
               WHEN c.assessment IN ('documented_use', 'documented') AND c.supported
                   THEN 'documented'
               WHEN c.assessment IN ('planned_use', 'planned') AND c.supported
                   THEN 'planned'
               WHEN c.assessment IN ('documented_non_use', 'documented_absent') AND c.supported
                   THEN 'documented_absent'
               WHEN c.assessment = 'not_documented' THEN 'not_documented'
               ELSE 'unassessed'
           END AS form_status,
           CASE
               WHEN p.slug = 'scriptott' AND f.form = 'recognized'
                   THEN 'HTR workflow and training-data preparation are documented; a completed recognition output is not established.'
               WHEN p.slug = 'moravian-knowledge-network' AND f.form = 'recognized'
                   THEN 'Training with checked transcriptions is documented; recognition work is in progress in the reviewed evidence. A completed automatic recognition corpus is not established.'
               WHEN p.slug = 'herrschaft-vermessen' AND f.form = 'digitized'
                    AND c.topic = 'image_digitization'
                   THEN 'Source images for 20 pages of the 1673 diary are documented; scans were supplied by SLUB. This does not establish full-corpus digitization or new scanning by the research project.'
               WHEN p.slug = 'pcp-on-web' AND c.topic IN ('STRUCT', 'RDF')
                   THEN 'Structured historical career data from existing professor catalogues; semantic links do not establish original manuscript digitization or transcription.'
               WHEN p.slug = 'musefrem' AND c.topic = 'STRUCT'
                   THEN 'Reconstructed biographies from archival records; transcription is described, but automatic recognition and image digitization are not established.'
               WHEN p.slug = 'rism-online' AND c.topic = 'RDF'
                   THEN 'Linked catalogue and authority metadata, not semantically encoded full musical works.'
               WHEN p.slug = 'rism-online' AND c.topic = 'INC'
                   THEN 'Encoded melodic incipits only, not full scores or OMR output.'
               WHEN p.slug = 'executable-workflows-digital-music-research' AND c.topic = 'LOD'
                   THEN 'The project plan describes linked music data annotation; finished components and concrete RDF implementation are not established.'
               ELSE NULL
           END AS scope_note
    FROM selected p JOIN claim_documents c ON c.project_id = p.id
    JOIN form_rules f ON f.category = c.category AND f.topic = c.topic
),
form_documents AS (
    SELECT p.id AS project_id, f.form, f.position,
           CASE
               WHEN bool_or(fc.form_status = 'documented') THEN 'documented'
               WHEN bool_or(fc.form_status = 'in_progress') THEN 'in_progress'
               WHEN bool_or(fc.form_status = 'planned') THEN 'planned'
               -- An absence assessment applies only to its particular claim;
               -- it is not evidence that an entire access form is absent.
               WHEN bool_or(fc.form_status = 'unassessed') THEN 'unassessed'
               WHEN bool_or(fc.form_status = 'not_documented') THEN 'not_documented'
               ELSE 'unassessed'
           END AS status,
           coalesce(jsonb_agg(fc.document || jsonb_build_object(
               'scope', fc.scope, 'formStatus', fc.form_status, 'scopeNote', fc.scope_note
           ) ORDER BY fc.category, fc.topic, fc.claim_id)
               FILTER (WHERE fc.claim_id IS NOT NULL), '[]'::jsonb) AS claims
    FROM selected p CROSS JOIN form_names f
    LEFT JOIN form_claims fc ON fc.project_id = p.id AND fc.form = f.form
    GROUP BY p.id, f.form, f.position
),
project_documents AS (
    SELECT p.slug, jsonb_build_object(
        'id', p.slug, 'title', p.title, 'shortName', p.short_name,
        'startYear', p.start_year, 'endYear', p.end_year, 'status', p.status::text,
        'website', p.website, 'description', p.description, 'researchFocus', p.research_focus,
        'institutions', coalesce((
            SELECT jsonb_agg(jsonb_build_object(
                'name', i.name, 'shortName', i.short_name, 'city', i.city,
                'countryCode', i.country_code, 'website', i.website, 'role', pi.role,
                'evidence', coalesce(e.items, '[]'::jsonb)
            ) ORDER BY i.name, pi.role, pi.id)
            FROM project_institutions pi JOIN institutions i ON i.id = pi.institution_id
            LEFT JOIN evidence e ON e.category = 'institution' AND e.claim_id = pi.id
            WHERE pi.project_id = p.id
        ), '[]'::jsonb),
        'researchers', coalesce((
            SELECT jsonb_agg(jsonb_build_object(
                'name', r.full_name, 'role', pr.role, 'orcid', r.orcid,
                'website', r.website, 'evidence', coalesce(e.items, '[]'::jsonb)
            ) ORDER BY r.full_name, pr.role, pr.id)
            FROM project_researchers pr JOIN researchers r ON r.id = pr.researcher_id
            LEFT JOIN evidence e ON e.category = 'researcher' AND e.claim_id = pr.id
            WHERE pr.project_id = p.id
        ), '[]'::jsonb),
        'disciplines', coalesce((
            SELECT jsonb_agg(d.name ORDER BY d.name)
            FROM project_disciplines pd JOIN disciplines d ON d.id = pd.discipline_id
            WHERE pd.project_id = p.id
        ), '[]'::jsonb),
        'materials', coalesce((
            SELECT jsonb_agg(jsonb_build_object('code', mt.code, 'name', mt.name) ORDER BY mt.code)
            FROM project_material_types pm JOIN material_types mt ON mt.id = pm.material_type_id
            WHERE pm.project_id = p.id
        ), '[]'::jsonb),
        'forms', (
            SELECT jsonb_agg(jsonb_build_object('id', f.form, 'status', f.status, 'claims', f.claims)
                ORDER BY f.position)
            FROM form_documents f WHERE f.project_id = p.id
        ),
        'assessments', coalesce((
            SELECT jsonb_agg(c.document ORDER BY c.category, c.topic, c.claim_id)
            FROM claim_documents c WHERE c.project_id = p.id
        ), '[]'::jsonb),
        'sources', coalesce((
            SELECT jsonb_agg(jsonb_build_object(
                'title', s.title, 'url', s.url, 'doi', s.doi, 'citation', s.citation,
                'accessedOn', s.accessed_on, 'locator', ps.locator, 'notes', ps.notes
            ) ORDER BY s.title, ps.locator, s.id)
            FROM project_sources ps JOIN sources s ON s.id = ps.source_id
            WHERE ps.project_id = p.id
        ), '[]'::jsonb)
    ) AS document
    FROM selected p
)
-- Missing or duplicated approved titles must cause a failed Java export, not
-- a misleading partial snapshot. A left join keeps missing slugs visible.
SELECT a.slug, jsonb_pretty(d.document) AS payload
FROM approved a LEFT JOIN project_documents d ON d.slug = a.slug
ORDER BY a.slug;
