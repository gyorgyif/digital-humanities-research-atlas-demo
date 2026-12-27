-- Evidence for individual assessments, including entries without a linked source.
-- The assessment is a research-record property, not independent proof of a result.
SELECT p.id AS project_id, p.short_name, 'method' AS category,
       m.code AS topic, pm.assessment::text AS assessment, pm.notes,
       s.url AS source_url, e.locator, e.role::text AS evidence_role
FROM projects p
JOIN project_methods pm ON pm.project_id = p.id
JOIN methods m ON m.id = pm.method_id
LEFT JOIN method_evidence e ON e.project_method_id = pm.id
LEFT JOIN sources s ON s.id = e.source_id
UNION ALL
SELECT p.id, p.short_name, 'activity', pa.activity::text, pa.assessment::text,
       pa.notes, s.url, e.locator, e.role::text
FROM projects p
JOIN project_activity_assessments pa ON pa.project_id = p.id
LEFT JOIN activity_evidence e ON e.activity_assessment_id = pa.id
LEFT JOIN sources s ON s.id = e.source_id
UNION ALL
SELECT p.id, p.short_name, 'technology', t.name, pt.assessment::text,
       pt.notes, s.url, e.locator, e.role::text
FROM projects p
JOIN project_technologies pt ON pt.project_id = p.id
JOIN technologies t ON t.id = pt.technology_id
LEFT JOIN technology_evidence e ON e.project_technology_id = pt.id
LEFT JOIN sources s ON s.id = e.source_id
ORDER BY project_id, category, topic, source_url;
