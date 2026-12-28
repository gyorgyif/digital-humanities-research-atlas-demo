-- Apply only to an existing reviewed public/test seed database, as owner.
-- psql -d dh_research_install_test -X -v ON_ERROR_STOP=1 --single-transaction -f database/migrations/2026-12-28-atlas-review.sql
-- Fresh installations already include the changes in seed-slub.sql. No destructive reseed.
DO $review$
DECLARE
    p bigint; s bigint; a bigint; m bigint;
BEGIN
    IF current_database() NOT IN ('dh_research_public', 'dh_research_install_test') THEN
        RAISE EXCEPTION 'This correction is restricted to the reviewed export databases';
    END IF;
    SELECT id INTO STRICT p FROM projects WHERE title = 'Dresdner Opernarchiv digital';
    UPDATE projects SET end_year = 2014, description = 'Digitization and structured online access to manuscripts of c. 650 operas; 834,117 scans reported. Project dates: 2012–2014 (SLUB project page); 2012–2015 (Eichholz 2016, p. 211, footnote 1). The discrepancy remains unresolved.'
      WHERE id = p AND start_year = 2012 AND end_year IN (2014, 2015)
        AND description IN ('Digitization and structured online access to manuscripts of c. 650 operas; 834,117 scans reported.', 'Digitization and structured online access to manuscripts of c. 650 operas; 834,117 scans reported. Project dates: 2012–2014 (SLUB project page); 2012–2015 (Eichholz 2016, p. 211, footnote 1). The discrepancy remains unresolved.');
    IF NOT FOUND THEN RAISE EXCEPTION 'Unexpected Opernarchiv record'; END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.slub-dresden.de/ueber-uns/projekte/juengst-abgeschlossene-projekte/dresdner-opernarchiv-digital';
    INSERT INTO project_sources (project_id, source_id, locator, notes)
      VALUES (p, s, 'Laufzeit', 'SLUB lists the project period as 2012–2014. Eichholz (2016), p. 211, footnote 1, gives 2012–2015; the discrepancy remains unresolved.')
      ON CONFLICT (project_id, source_id, locator) DO NOTHING;
    IF NOT EXISTS (SELECT 1 FROM project_sources WHERE project_id=p AND source_id=s
        AND locator='Laufzeit' AND notes='SLUB lists the project period as 2012–2014. Eichholz (2016), p. 211, footnote 1, gives 2012–2015; the discrepancy remains unresolved.') THEN
        RAISE EXCEPTION 'Unexpected Opernarchiv date evidence';
    END IF;

    SELECT id INTO STRICT p FROM projects WHERE title = 'Herrschaft Vermessen — Dresdner Hofdiarien';
    UPDATE projects SET description = 'Research on early modern court diaries; SLUB scans of 20 pages of the 1673 diary are included in a public HTR ground-truth dataset; the author describes TEI editions. No claim of digitization of the entire corpus or of scanning by the project itself.'
      WHERE id=p AND description IN ('Early modern court diaries digitized and transcribed; public HTR ground truth and author-described TEI editions.', 'Research on early modern court diaries; SLUB scans of 20 pages of the 1673 diary are included in a public HTR ground-truth dataset; the author describes TEI editions. No claim of digitization of the entire corpus or of scanning by the project itself.');
    IF NOT FOUND THEN RAISE EXCEPTION 'Unexpected Hofdiarien record'; END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://zenodo.org/records/15303243';
    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes)
      VALUES (p, 'image_digitization', 'documented', '2026-12-28', 'SLUB supplied scans for the 20-page 1673 ground-truth dataset (Mscr.Dresd.K.117); neither scanning by the research project itself nor digitization of the whole diary corpus is established.')
      ON CONFLICT (project_id, activity) DO NOTHING;
    SELECT id INTO STRICT a FROM project_activity_assessments
      WHERE project_id=p AND activity='image_digitization' AND assessment='documented'
        AND notes='SLUB supplied scans for the 20-page 1673 ground-truth dataset (Mscr.Dresd.K.117); neither scanning by the research project itself nor digitization of the whole diary corpus is established.';
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator)
      VALUES (a, s, 'supports', 'Description')
      ON CONFLICT (activity_assessment_id, source_id, locator) DO NOTHING;
    IF NOT EXISTS (SELECT 1 FROM activity_evidence WHERE activity_assessment_id=a AND source_id=s
        AND locator='Description' AND role='supports') THEN
        RAISE EXCEPTION 'Unexpected Hofdiarien digitization evidence';
    END IF;

    SELECT id INTO STRICT p FROM projects WHERE title = 'Moravian Knowledge Network — Herrnhutische Wissensarchive';
    SELECT id INTO STRICT m FROM methods WHERE code='HTR';
    UPDATE project_methods SET notes='Confirmed training of recognition software using checked transcriptions; recognition work in progress in this evidence, complete automatic corpus not verified.'
      WHERE project_id=p AND method_id=m AND assessment='documented_use'
        AND notes IN ('Confirmed training of recognition software using checked transcriptions; complete automatic corpus not verified.', 'Confirmed training of recognition software using checked transcriptions; recognition work in progress in this evidence, complete automatic corpus not verified.');
    IF NOT FOUND THEN RAISE EXCEPTION 'Unexpected Moravian HTR assessment'; END IF;
END;
$review$;
