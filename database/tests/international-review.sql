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
    IF NOT EXISTS (SELECT 1 FROM projects WHERE title = 'PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit'
                   AND start_year = 2016 AND end_year = 2023 AND status = 'ended'
                   AND description LIKE '%June 2017–March 2022%'
                   AND description LIKE '%2017–2020%'
                   AND description LIKE '%20–21 March 2023%') THEN
        RAISE EXCEPTION 'PCP project dates or source distinctions missing';
    END IF;
    IF EXISTS (
        SELECT 1 FROM (VALUES
            ('Thomas Riechert', 'project lead (HTWK Leipzig)'),
            ('Ulrike Gleixner', 'project lead (HAB)'),
            ('Hartmut Beyer', 'project lead (HAB)')
        ) AS expected(full_name, project_role)
        WHERE NOT EXISTS (
            SELECT 1 FROM projects p JOIN project_researchers pr ON pr.project_id = p.id
            JOIN researchers r ON r.id = pr.researcher_id
            JOIN project_researcher_evidence e ON e.project_researcher_id = pr.id
            JOIN sources s ON s.id = e.source_id
            WHERE p.title = 'PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit'
              AND r.full_name = expected.full_name AND pr.role = expected.project_role
              AND e.role = 'supports' AND e.locator = 'Project description — Project participants'
              AND s.url = 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/'
        )
    ) THEN
        RAISE EXCEPTION 'PCP project leadership or supporting HAB evidence missing';
    END IF;
    IF EXISTS (
        SELECT 1 FROM (VALUES
            ('https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/', 'Project description — Project participants', 'HAB names Thomas Riechert as the HTWK project lead and Ulrike Gleixner and Hartmut Beyer as the HAB project leads.'),
            ('https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/', 'Project data — Duration', 'HAB lists June 2017–March 2022, with publication forthcoming.'),
            ('https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/deutsche-forschungsgemeinschaft-htwk-leipzig-ist-meistgefoerderte-ostdeutsche-hochschule-fuer-angewandte-wissenschaften', 'Professorale Karrieremuster der Frühen Neuzeit', 'The HTWK overview of DFG-funded projects lists Thomas Riechert and the period 2016–2023.'),
            ('https://pcp-on-web.htwk-leipzig.de/project/', 'Closing Meeting of the Research Project; DFG project number', 'The official project website identifies DFG project 317044652 and announces the closing meeting on 20–21 March 2023 in Helmstedt.')
        ) AS expected(url, locator, notes)
        WHERE NOT EXISTS (
            SELECT 1 FROM projects p JOIN project_sources ps ON ps.project_id = p.id
            JOIN sources s ON s.id = ps.source_id
            WHERE p.title = 'PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit' AND s.url = expected.url
              AND ps.locator = expected.locator AND ps.notes = expected.notes
        )
    ) THEN
        RAISE EXCEPTION 'PCP source or locator missing';
    END IF;
    RAISE NOTICE 'Four international projects, including PCP dates and leadership, verified.';
END;
$verify$;
