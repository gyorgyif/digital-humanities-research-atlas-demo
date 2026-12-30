-- Review 2026-12-31: PCP-on-Web dates and project leadership; data-only, no reseed.
-- psql -d dh_research_install_test -X -v ON_ERROR_STOP=1 --single-transaction -f database/migrations/2026-12-31-pcp-review.sql
-- Fresh installations already include the correction in seed-international.sql.
DO $pcp_review$
DECLARE
    p bigint; s bigint; r bigint; l bigint; item record;
BEGIN
    IF current_database() NOT IN ('dh_research_public', 'dh_research_install_test') THEN
        RAISE EXCEPTION 'This correction is restricted to the reviewed export databases';
    END IF;
    LOCK TABLE projects IN SHARE ROW EXCLUSIVE MODE;
    SELECT id INTO STRICT p FROM projects WHERE title = 'PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit';
    UPDATE projects SET start_year = 2016, end_year = 2023, status = 'ended', description = 'Historical professor catalogues are mapped to a shared research ontology to compare academic careers. HTWK lists the DFG-funded project as 2016–2023; HAB gives June 2017–March 2022 and the AKSW profile lists funding for 2017–2020. The official project site records the closing meeting on 20–21 March 2023 (DFG project 317044652). The source-specific periods are retained and need not refer to identical phases.'
      WHERE id = p AND (
        (start_year = 2017 AND end_year IS NULL AND status = 'unknown' AND description = 'Historical professor catalogues are mapped to a shared research ontology to compare academic careers. DFG funding is documented for 2017–2020; a later ontology release is documented in 2021. An overall project end date has not been verified.')
        OR (start_year = 2016 AND end_year = 2023 AND status = 'ended' AND description = 'Historical professor catalogues are mapped to a shared research ontology to compare academic careers. HTWK lists the DFG-funded project as 2016–2023; HAB gives June 2017–March 2022 and the AKSW profile lists funding for 2017–2020. The official project site records the closing meeting on 20–21 March 2023 (DFG project 317044652). The source-specific periods are retained and need not refer to identical phases.')
      );
    IF NOT FOUND THEN RAISE EXCEPTION 'Unexpected PCP-on-Web record; nothing changed'; END IF;

    -- Keep all original references; add the reviewed institutional/date sources.
    FOR item IN SELECT * FROM (VALUES
            ('HAB — Professorial career patterns in the early modern period', 'institution_website', 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/', 'Project description — Project participants', 'HAB names Thomas Riechert as the HTWK project lead and Ulrike Gleixner and Hartmut Beyer as the HAB project leads.'),
            ('HAB — Professorial career patterns in the early modern period', 'institution_website', 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/', 'Project data — Duration', 'HAB lists June 2017–March 2022, with publication forthcoming.'),
            ('HTWK Leipzig — DFG-funded research projects', 'institution_website', 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/deutsche-forschungsgemeinschaft-htwk-leipzig-ist-meistgefoerderte-ostdeutsche-hochschule-fuer-angewandte-wissenschaften', 'Professorale Karrieremuster der Frühen Neuzeit', 'The HTWK overview of DFG-funded projects lists Thomas Riechert and the period 2016–2023.'),
            ('PCP-on-Web — research project website', 'project_website', 'https://pcp-on-web.htwk-leipzig.de/project/', 'Closing Meeting of the Research Project; DFG project number', 'The official project website identifies DFG project 317044652 and announces the closing meeting on 20–21 March 2023 in Helmstedt.')
    ) AS expected(title, source_type, url, locator, notes)
    LOOP
        IF NOT EXISTS (SELECT 1 FROM sources WHERE url = item.url) THEN
            INSERT INTO sources (title, type, url, accessed_on)
              VALUES (item.title, item.source_type::source_type, item.url, DATE '2026-12-31');
        END IF;
        SELECT id INTO STRICT s FROM sources WHERE url = item.url;
        IF NOT EXISTS (SELECT 1 FROM sources WHERE id = s AND title = item.title AND type::text = item.source_type) THEN
            RAISE EXCEPTION 'Unexpected metadata for PCP source %', item.url;
        END IF;
        INSERT INTO project_sources (project_id, source_id, locator, notes)
          VALUES (p, s, item.locator, item.notes)
          ON CONFLICT (project_id, source_id, locator) DO NOTHING;
        IF NOT EXISTS (SELECT 1 FROM project_sources WHERE project_id = p AND source_id = s
                       AND locator = item.locator AND notes = item.notes) THEN
            RAISE EXCEPTION 'Unexpected PCP project evidence for %', item.url;
        END IF;
    END LOOP;

    -- Store each explicitly named project lead, without removing existing roles.
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/';
    FOR item IN SELECT * FROM (VALUES
            ('Thomas Riechert', 'project lead (HTWK Leipzig)'),
            ('Ulrike Gleixner', 'project lead (HAB)'),
            ('Hartmut Beyer', 'project lead (HAB)')
    ) AS expected(full_name, project_role)
    LOOP
        IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = item.full_name) THEN
            INSERT INTO researchers (full_name) VALUES (item.full_name);
        END IF;
        SELECT id INTO STRICT r FROM researchers WHERE full_name = item.full_name;
        INSERT INTO project_researchers (project_id, researcher_id, role)
          VALUES (p, r, item.project_role)
          ON CONFLICT (project_id, researcher_id, role) DO NOTHING;
        SELECT id INTO STRICT l FROM project_researchers
          WHERE project_id = p AND researcher_id = r AND role = item.project_role;
        INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator)
          VALUES (l, s, 'supports', 'Project description — Project participants')
          ON CONFLICT (project_researcher_id, source_id, locator) DO NOTHING;
        IF NOT EXISTS (SELECT 1 FROM project_researcher_evidence WHERE project_researcher_id = l
                       AND source_id = s AND locator = 'Project description — Project participants' AND role = 'supports') THEN
            RAISE EXCEPTION 'Unexpected PCP project-lead evidence for %', item.full_name;
        END IF;
    END LOOP;
END;
$pcp_review$;
