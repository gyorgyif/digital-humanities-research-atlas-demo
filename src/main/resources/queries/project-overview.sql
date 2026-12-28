-- A project-level research overview. Missing assessments are not negative claims.
SELECT p.id AS project_id, p.title, p.short_name, p.start_year, p.end_year,
       p.status::text AS status,
       COALESCE((
           SELECT string_agg(DISTINCT i.name, '; ' ORDER BY i.name)
           FROM project_institutions pi JOIN institutions i ON i.id = pi.institution_id
           WHERE pi.project_id = p.id
       ), 'not recorded') AS institutions,
       COALESCE((
           SELECT string_agg(DISTINCT i.country_code, ', ' ORDER BY i.country_code)
           FROM project_institutions pi JOIN institutions i ON i.id = pi.institution_id
           WHERE pi.project_id = p.id
       ), 'not recorded') AS countries,
       COALESCE((
           SELECT string_agg(mt.name, '; ' ORDER BY mt.name)
           FROM project_material_types pmt JOIN material_types mt ON mt.id = pmt.material_type_id
           WHERE pmt.project_id = p.id
       ), 'not recorded') AS materials,
       COALESCE((
           SELECT pa.assessment::text FROM project_activity_assessments pa
           WHERE pa.project_id = p.id AND pa.activity = 'image_digitization'
       ), 'unassessed') AS image_digitization,
       COALESCE((
           SELECT string_agg(m.code, ', ' ORDER BY m.code)
           FROM project_methods pm JOIN methods m ON m.id = pm.method_id
           WHERE pm.project_id = p.id AND pm.assessment = 'documented_use'
       ), 'none recorded') AS documented_methods,
       COALESCE((
           SELECT string_agg(m.code, ', ' ORDER BY m.code)
           FROM project_methods pm JOIN methods m ON m.id = pm.method_id
           WHERE pm.project_id = p.id AND pm.assessment = 'documented_use'
             AND m.code IN ('OCR', 'HTR', 'OMR', 'TEI', 'MEI', 'RDF', 'STRUCT')
       ), 'none recorded') AS machine_readable_approaches,
       COALESCE((
           SELECT string_agg(DISTINCT t.name, ', ' ORDER BY t.name)
           FROM project_technologies pt JOIN technologies t ON t.id = pt.technology_id
           WHERE pt.project_id = p.id AND pt.assessment = 'documented'
       ), 'none recorded') AS documented_technologies,
       COALESCE((
           SELECT string_agg(DISTINCT r.full_name, '; ' ORDER BY r.full_name)
           FROM project_researchers pr JOIN researchers r ON r.id = pr.researcher_id
           WHERE pr.project_id = p.id
       ), 'not recorded') AS researchers
FROM projects p
ORDER BY p.id;
