-- First curated demonstration records for DH Research Database.
-- Import only once into an empty research database, as its owner.
-- Suggested command:
-- psql -d dh_research -X -v ON_ERROR_STOP=1 --single-transaction -f database/seed.sql
-- Source descriptions are paraphrased; assessments are limited to the cited pages.
-- Project years describe research projects, not the dates of historical materials.

DO $seed$
DECLARE
    iztech_id bigint;
    slub_id bigint;
    scriptott_id bigint;
    schrank_id bigint;
    lab_source_id bigint;
    scriptott_source_id bigint;
    slub_source_id bigint;
    slub_blog_id bigint;
    dh_id bigint;
    musicology_id bigint;
    htr_id bigint;
    digitization_id bigint;
    cataloguing_id bigint;
    kraken_id bigint;
    participation_id bigint;
    method_link_id bigint;
    technology_link_id bigint;
    activity_id bigint;
BEGIN
    -- Refuse a repeated import rather than silently duplicating records.
    IF EXISTS (SELECT 1 FROM projects)
       OR EXISTS (SELECT 1 FROM institutions)
       OR EXISTS (SELECT 1 FROM disciplines)
       OR EXISTS (SELECT 1 FROM methods)
       OR EXISTS (SELECT 1 FROM technologies)
       OR EXISTS (SELECT 1 FROM sources) THEN
        RAISE EXCEPTION 'This initial seed requires empty project, institution, discipline, method, technology and source tables.';
    END IF;

    INSERT INTO institutions (name, short_name, institution_type, city, country_code, website, description)
    VALUES ('Izmir Institute of Technology — Digital Humanities and AI Laboratory',
            'IZTECH DH & AI Lab', 'research laboratory', 'İzmir', 'TR',
            'https://dbb.iyte.edu.tr/en/',
            'Digital research and software for Turkish and Ottoman studies.')
    RETURNING id INTO iztech_id;

    INSERT INTO institutions (name, short_name, institution_type, city, country_code, website)
    VALUES ('Sächsische Landesbibliothek – Staats- und Universitätsbibliothek Dresden',
            'SLUB Dresden', 'research library', 'Dresden', 'DE', 'https://www.slub-dresden.de/')
    RETURNING id INTO slub_id;

    INSERT INTO projects (title, short_name, start_year, status, website, description, research_focus)
    VALUES ('scriptott — Ottoman Handwritten Text Recognition',
            'scriptott', 2026, 'ongoing', 'https://dbb.iyte.edu.tr/scriptott/',
            'Collaborative transcription of Ottoman manuscripts and preparation of training data for open HTR models.',
            'Handwritten text recognition across eight Ottoman writing styles.')
    RETURNING id INTO scriptott_id;

    INSERT INTO projects (title, short_name, start_year, end_year, status, website, description, research_focus)
    VALUES ('Dresdner Hofkapelle — Schrank II', 'Schrank II', 2008, 2011, 'ended',
            'https://blog.slub-dresden.de/beitrag/2011/06/14/digitalisate-aus-der-slub-zu-gehoer-gebracht-neues-zum-projekt-dresdner-hofkapelle',
            'DFG-funded cataloguing and digitization of historical instrumental music manuscripts at SLUB Dresden.',
            'Eighteenth-century sources from the repertoire of the Dresden court orchestra.')
    RETURNING id INTO schrank_id;

    INSERT INTO sources (title, type, url, accessed_on)
    VALUES ('IZTECH Digital Humanities and AI Laboratory — project overview', 'institution_website',
            'https://dbb.iyte.edu.tr/en/', DATE '2026-12-27')
    RETURNING id INTO lab_source_id;

    INSERT INTO sources (title, type, url, accessed_on)
    VALUES ('scriptott — official project platform', 'project_website',
            'https://dbb.iyte.edu.tr/scriptott/', DATE '2026-12-27')
    RETURNING id INTO scriptott_source_id;

    INSERT INTO sources (title, type, url, accessed_on, citation)
    VALUES ('SLUB Dresden — project on the music collections of the Court Church and Royal Private Music Collection',
            'institution_website',
            'https://www.slub-dresden.de/ueber-uns/projekte/juengst-abgeschlossene-projekte/notenbestaende-dresdner-hofkirche',
            DATE '2026-12-27', 'Project description also documents the preceding Schrank II project (2008–2011).')
    RETURNING id INTO slub_source_id;

    INSERT INTO sources (title, type, authors, publication_year, url, accessed_on)
    VALUES ('Digitalisate aus der SLUB - zu Gehör gebracht. Neues zum Projekt "Dresdner Hofkapelle"',
            'institution_website', 'Katrin Bemmann', 2011,
            'https://blog.slub-dresden.de/beitrag/2011/06/14/digitalisate-aus-der-slub-zu-gehoer-gebracht-neues-zum-projekt-dresdner-hofkapelle',
            DATE '2026-12-27')
    RETURNING id INTO slub_blog_id;

    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES
        (scriptott_id, lab_source_id, 'scriptott project entry', 'Project start year, scope and active status.'),
        (scriptott_id, scriptott_source_id, NULL, 'Project platform and workflow.'),
        (schrank_id, slub_source_id, 'Beschreibung', 'Project dates and cataloguing/digitization.'),
        (schrank_id, slub_blog_id, 'Article text', 'Contemporary account of the project.');

    INSERT INTO project_institutions (project_id, institution_id, role)
    VALUES (scriptott_id, iztech_id, 'host institution') RETURNING id INTO participation_id;
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator)
    VALUES (participation_id, lab_source_id, 'supports', 'scriptott project entry');

    INSERT INTO project_institutions (project_id, institution_id, role)
    VALUES (schrank_id, slub_id, 'host institution') RETURNING id INTO participation_id;
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator)
    VALUES (participation_id, slub_blog_id, 'supports', 'Opening paragraph');

    -- Disciplines are atlas classifications rather than formal self-designations.
    INSERT INTO disciplines (name, description)
    VALUES ('Digital Humanities', 'Computational and digital approaches in the humanities.')
    RETURNING id INTO dh_id;
    INSERT INTO disciplines (name, description)
    VALUES ('Digital Musicology', 'Digital and computational approaches to music research.')
    RETURNING id INTO musicology_id;
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES
        (scriptott_id, dh_id), (schrank_id, dh_id), (schrank_id, musicology_id);

    INSERT INTO methods (code, name, description)
    VALUES ('HTR', 'Handwritten Text Recognition', 'Automatic recognition of handwritten text.')
    RETURNING id INTO htr_id;
    INSERT INTO methods (code, name, description)
    VALUES ('DIG', 'Image digitization', 'Digital reproduction of physical source materials.')
    RETURNING id INTO digitization_id;
    INSERT INTO methods (code, name, description)
    VALUES ('CAT', 'Source cataloguing', 'Scholarly description and identification of sources.')
    RETURNING id INTO cataloguing_id;

    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes)
    VALUES (scriptott_id, htr_id, 'documented_use', DATE '2026-12-27', true,
            'The project combines line segmentation and community transcription to build HTR training data.')
    RETURNING id INTO method_link_id;
    INSERT INTO method_evidence (project_method_id, source_id, role, locator)
    VALUES (method_link_id, lab_source_id, 'supports', 'scriptott project entry');

    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, notes)
    VALUES (schrank_id, digitization_id, 'documented_use', DATE '2026-12-27', 'Digital images of manuscript sources.')
    RETURNING id INTO method_link_id;
    INSERT INTO method_evidence (project_method_id, source_id, role, locator)
    VALUES (method_link_id, slub_source_id, 'supports', 'Beschreibung');

    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, notes)
    VALUES (schrank_id, cataloguing_id, 'documented_use', DATE '2026-12-27',
            'The source manuscripts were catalogued.')
    RETURNING id INTO method_link_id;
    INSERT INTO method_evidence (project_method_id, source_id, role, locator)
    VALUES (method_link_id, slub_source_id, 'supports', 'Beschreibung');

    INSERT INTO technologies (name, type, description)
    VALUES ('Kraken', 'software', 'Text recognition and layout analysis software.')
    RETURNING id INTO kraken_id;
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes)
    VALUES (scriptott_id, kraken_id, 'uses', 'documented', DATE '2026-12-27', 'Automatic line segmentation.')
    RETURNING id INTO technology_link_id;
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator)
    VALUES (technology_link_id, lab_source_id, 'supports', 'scriptott project entry');

    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes)
    VALUES (scriptott_id, 'research_software_development', 'documented', DATE '2026-12-27',
            'Online platform supports collaborative transcription and creation of HTR training data.')
    RETURNING id INTO activity_id;
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role)
    VALUES (activity_id, scriptott_source_id, 'supports');

    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes)
    VALUES (schrank_id, 'image_digitization', 'documented', DATE '2026-12-27',
            'Manuscript digitization is documented by the institution.')
    RETURNING id INTO activity_id;
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator)
    VALUES (activity_id, slub_source_id, 'supports', 'Beschreibung');

    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes)
    VALUES (schrank_id, 'digital_scholarly_processing', 'documented', DATE '2026-12-27',
            'Scholarly source cataloguing accompanies the digitization.')
    RETURNING id INTO activity_id;
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator)
    VALUES (activity_id, slub_source_id, 'supports', 'Beschreibung');

    -- No negative claim is made about methods not yet researched.
    -- Individual researchers will be added after their project roles have been verified.
END;
$seed$;

-- Load the controlled vocabularies and material assignments after the base seed.
\ir seed-reference-data.sql

-- Additional source-reviewed SLUB project records.
\ir seed-slub.sql

-- Four internationally reviewed projects.
\ir seed-international.sql
