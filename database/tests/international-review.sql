-- Read-only verification after a clean install or the international seed.
-- psql -d dh_research_install_test -X -v ON_ERROR_STOP=1 -f database/tests/international-review.sql
DO $verify$
DECLARE
    n integer;
BEGIN
    SELECT count(*) INTO n FROM projects WHERE title IN (
        'PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit',
        'Muséfrem — Musiciens d’Église à l’époque moderne',
        'RISM Online', 'Executable Workflows for Digital Music Research'
    );
    IF n <> 4 OR (SELECT count(DISTINCT title) FROM projects WHERE title IN (
        'PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit',
        'Muséfrem — Musiciens d’Église à l’époque moderne',
        'RISM Online', 'Executable Workflows for Digital Music Research'
    )) <> 4 THEN
        RAISE EXCEPTION 'Four distinct international projects required';
    END IF;
    IF EXISTS (
        SELECT 1 FROM (VALUES
            ('PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit', 'STRUCT', 'documented_use'),
            ('PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit', 'RDF', 'documented_use'),
            ('Muséfrem — Musiciens d’Église à l’époque moderne', 'STRUCT', 'documented_use'),
            ('RISM Online', 'CAT', 'documented_use'),
            ('RISM Online', 'INC', 'documented_use'),
            ('RISM Online', 'RDF', 'documented_use'),
            ('Executable Workflows for Digital Music Research', 'LOD', 'planned_use')
        ) AS expected(title, code, assessment)
        WHERE NOT EXISTS (
            SELECT 1 FROM projects p
            JOIN project_methods pm ON pm.project_id = p.id
            JOIN methods m ON m.id = pm.method_id
            JOIN method_evidence e ON e.project_method_id = pm.id
            JOIN sources s ON s.id = e.source_id
            WHERE p.title = expected.title AND m.code = expected.code
              AND pm.assessment::text = expected.assessment
              AND e.role = 'supports' AND e.locator IS NOT NULL AND s.url LIKE 'https://%'
        )
    ) THEN
        RAISE EXCEPTION 'Missing method, wrong assessment or missing evidence';
    END IF;
    IF EXISTS (
        SELECT 1 FROM projects p JOIN project_methods pm ON pm.project_id = p.id
        WHERE p.title = 'Executable Workflows for Digital Music Research'
          AND pm.assessment = 'documented_use'
    ) OR EXISTS (
        SELECT 1 FROM projects p JOIN project_technologies pt ON pt.project_id = p.id
        WHERE p.title = 'Executable Workflows for Digital Music Research'
          AND pt.assessment = 'documented'
    ) OR EXISTS (
        SELECT 1 FROM projects p JOIN project_activity_assessments pa ON pa.project_id = p.id
        WHERE p.title = 'Executable Workflows for Digital Music Research'
          AND pa.assessment = 'documented'
    ) THEN
        RAISE EXCEPTION 'Vienna project must not claim completed planned methods or software';
    END IF;
    RAISE NOTICE 'Four international projects and reviewed method evidence verified.';
END;
$verify$;
