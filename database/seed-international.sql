-- Four individually source-reviewed international projects, 2026-12-30.
-- Run once after the reviewed eight-project public seed, as database owner.
-- Also called from seed.sql on clean installation. No schema changes.
-- Use psql -X -v ON_ERROR_STOP=1 --single-transaction.
DO $international$
DECLARE
    p bigint; s bigint; i bigint; r bigint; t bigint; m bigint; l bigint;
BEGIN
    -- Serialize concurrent imports and refuse repeat/partial or unexpected baseline.
    LOCK TABLE projects IN SHARE ROW EXCLUSIVE MODE;
    IF EXISTS (SELECT 1 FROM projects WHERE title IN ('PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit', 'Muséfrem — Musiciens d’Église à l’époque moderne', 'RISM Online', 'Executable Workflows for Digital Music Research')) THEN
        RAISE EXCEPTION 'International seed already applied or title conflict; no data changed.';
    END IF;
    IF (SELECT count(*) FROM projects) <> 8
       OR (SELECT count(*) FROM projects WHERE title IN ('Dresdner Opernarchiv digital', 'Herrschaft Vermessen — Dresdner Hofdiarien', 'Dresdner Hofkirche und Königliche Privat-Musikaliensammlung', 'Moravian Knowledge Network — Herrnhutische Wissensarchive', 'Geschmacksbildung und Verlagspolitik — Musikverlagsdatenbank', 'Digitale Edition der Korrespondenz August Wilhelm Schlegels', 'Dresdner Hofkapelle — Schrank II', 'scriptott — Ottoman Handwritten Text Recognition')) <> 8
       OR (SELECT count(DISTINCT title) FROM projects WHERE title IN ('Dresdner Opernarchiv digital', 'Herrschaft Vermessen — Dresdner Hofdiarien', 'Dresdner Hofkirche und Königliche Privat-Musikaliensammlung', 'Moravian Knowledge Network — Herrnhutische Wissensarchive', 'Geschmacksbildung und Verlagspolitik — Musikverlagsdatenbank', 'Digitale Edition der Korrespondenz August Wilhelm Schlegels', 'Dresdner Hofkapelle — Schrank II', 'scriptott — Ottoman Handwritten Text Recognition')) <> 8 THEN
        RAISE EXCEPTION 'Expected eight distinct reviewed baseline projects; no data changed.';
    END IF;
    INSERT INTO material_types (code, name, description) VALUES ('HISTORICAL_PERSON_RECORD', 'Historical biographical and career records', 'Historical person and career information reconstructed from records or catalogues.') ON CONFLICT (code) DO NOTHING;
    INSERT INTO methods (code, name, description) VALUES ('LOD', 'Linked Data modelling and annotation', 'Representation or annotation of information through linked resource identifiers.') ON CONFLICT (code) DO NOTHING;

    -- pcp-on-web
    INSERT INTO projects (title, short_name, start_year, end_year, status, website, description, research_focus) VALUES ('PCP-on-Web — Professorale Karrieremuster der Frühen Neuzeit', 'PCP-on-Web', 2016, 2023, 'ended', 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen', 'Historical professor catalogues are mapped to a shared research ontology to compare academic careers. HTWK lists the DFG-funded project as 2016–2023; HAB gives June 2017–March 2022 and the AKSW profile lists funding for 2017–2020. The official project site records the closing meeting on 20–21 March 2023 (DFG project 317044652). The source-specific periods are retained and need not refer to identical phases.', 'Prosopography, career stages and relationships between early modern universities.') RETURNING id INTO p;
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('PCP-on-Web — demonstration of project results', 'project_website', 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Anfragen; Kontakt', 'The HTWK Leipzig and Herzog August Bibliothek demonstrator provides SPARQL queries against the research ontology and names the project contacts.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('Professorale Karrieremuster der Frühen Neuzeit im Semantic Web der digitalen Gegenwart', 'book_chapter', 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'p. 8, ontology discussion and footnote 20', 'The shared ontology maps semantic professor catalogues; person roles, career stages, institutions, times and places can be related. The cited ontology release is 2021-07-02.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://aksw.github.io/ThomasRiechert') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('AKSW — Thomas Riechert research profile', 'institution_website', 'https://aksw.github.io/ThomasRiechert', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://aksw.github.io/ThomasRiechert';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Research profile, PCP funding paragraph', 'The profile gives the DFG funding period as 2017–2020.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/digitale-archive-durchforsten') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('HTWK Leipzig — Digitale Archive durchforsten', 'institution_website', 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/digitale-archive-durchforsten', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/digitale-archive-durchforsten';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Verknüpfte Datenbanken frei zugänglich', 'The university describes linked professor catalogue models and published algorithms for research on historical databases.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('HAB — Professorial career patterns in the early modern period', 'institution_website', 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/', '2026-12-31');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Project description — Project participants', 'HAB names Thomas Riechert as the HTWK project lead and Ulrike Gleixner and Hartmut Beyer as the HAB project leads.');
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Project data — Duration', 'HAB lists June 2017–March 2022, with publication forthcoming.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/deutsche-forschungsgemeinschaft-htwk-leipzig-ist-meistgefoerderte-ostdeutsche-hochschule-fuer-angewandte-wissenschaften') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('HTWK Leipzig — DFG-funded research projects', 'institution_website', 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/deutsche-forschungsgemeinschaft-htwk-leipzig-ist-meistgefoerderte-ostdeutsche-hochschule-fuer-angewandte-wissenschaften', '2026-12-31');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/deutsche-forschungsgemeinschaft-htwk-leipzig-ist-meistgefoerderte-ostdeutsche-hochschule-fuer-angewandte-wissenschaften';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Professorale Karrieremuster der Frühen Neuzeit', 'The HTWK overview of DFG-funded projects lists Thomas Riechert and the period 2016–2023.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('PCP-on-Web — research project website', 'project_website', 'https://pcp-on-web.htwk-leipzig.de/project/', '2026-12-31');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Closing Meeting of the Research Project; DFG project number', 'The official project website identifies DFG project 317044652 and announces the closing meeting on 20–21 March 2023 in Helmstedt.');
    IF NOT EXISTS (SELECT 1 FROM institutions WHERE name = 'Hochschule für Technik, Wirtschaft und Kultur Leipzig') THEN
        INSERT INTO institutions (name, short_name, institution_type, city, country_code, website) VALUES ('Hochschule für Technik, Wirtschaft und Kultur Leipzig', 'HTWK Leipzig', 'university', 'Leipzig', 'DE', 'https://www.htwk-leipzig.de/');
    END IF;
    SELECT id INTO STRICT i FROM institutions WHERE name = 'Hochschule für Technik, Wirtschaft und Kultur Leipzig';
    INSERT INTO project_institutions (project_id, institution_id, role) VALUES (p, i, 'project partner') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'Anfragen; Kontakt');
    IF NOT EXISTS (SELECT 1 FROM institutions WHERE name = 'Herzog August Bibliothek Wolfenbüttel') THEN
        INSERT INTO institutions (name, short_name, institution_type, city, country_code, website) VALUES ('Herzog August Bibliothek Wolfenbüttel', 'HAB', 'research library', 'Wolfenbüttel', 'DE', 'https://www.hab.de/');
    END IF;
    SELECT id INTO STRICT i FROM institutions WHERE name = 'Herzog August Bibliothek Wolfenbüttel';
    INSERT INTO project_institutions (project_id, institution_id, role) VALUES (p, i, 'project partner') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'Anfragen; Kontakt');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Thomas Riechert') THEN
        INSERT INTO researchers (full_name) VALUES ('Thomas Riechert');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Thomas Riechert';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'ontology co-author') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 8, ontology discussion and footnote 20');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Jennifer Blanke') THEN
        INSERT INTO researchers (full_name) VALUES ('Jennifer Blanke');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Jennifer Blanke';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'ontology co-author') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 8, ontology discussion and footnote 20');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Thomas Riechert') THEN
        INSERT INTO researchers (full_name) VALUES ('Thomas Riechert');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Thomas Riechert';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'project contact') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Anfragen; Kontakt');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Jennifer Blanke') THEN
        INSERT INTO researchers (full_name) VALUES ('Jennifer Blanke');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Jennifer Blanke';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'project contact') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Anfragen; Kontakt');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Thomas Riechert') THEN
        INSERT INTO researchers (full_name) VALUES ('Thomas Riechert');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Thomas Riechert';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'project lead (HTWK Leipzig)') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description — Project participants');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Ulrike Gleixner') THEN
        INSERT INTO researchers (full_name) VALUES ('Ulrike Gleixner');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Ulrike Gleixner';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'project lead (HAB)') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description — Project participants');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Hartmut Beyer') THEN
        INSERT INTO researchers (full_name) VALUES ('Hartmut Beyer');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Hartmut Beyer';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'project lead (HAB)') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.hab.de/en/research/projects/professorial-career-patterns-in-the-early-modern-period/';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description — Project participants');
    SELECT id INTO STRICT m FROM disciplines WHERE name = 'Digital Humanities';
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM material_types WHERE code = 'HISTORICAL_PERSON_RECORD';
    INSERT INTO project_material_types (project_id, material_type_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM methods WHERE code = 'STRUCT';
    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes) VALUES (p, m, 'documented_use', '2026-12-30', true, 'Harmonisation of structured biographical data from existing professor catalogues; not new manuscript transcription.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 8, ontology discussion and footnote 20');
    SELECT id INTO STRICT m FROM methods WHERE code = 'RDF';
    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes) VALUES (p, m, 'documented_use', '2026-12-30', true, 'Shared research ontology connects people, career stages, universities, time and place using RDF-based data.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 8, ontology discussion and footnote 20');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'RDF' AND type = 'data_standard') THEN
        INSERT INTO technologies (name, type) VALUES ('RDF', 'data_standard');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'RDF' AND type = 'data_standard';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'documented', '2026-12-30', 'Data model for semantic professor catalogues.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://oa-hochschulverlag.htwk-leipzig.de/fileadmin/portal/m_oa_hochschulverlag/Katalog/Riechert/Professorale_Karrieremuster_Kapitel_1.pdf#page=6';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 8, ontology discussion and footnote 20');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'SPARQL' AND type = 'data_standard') THEN
        INSERT INTO technologies (name, type) VALUES ('SPARQL', 'data_standard');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'SPARQL' AND type = 'data_standard';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'documented', '2026-12-30', 'Query language used by the public demonstrator.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://pcp-on-web.htwk-leipzig.de/project/showroom/?p=anfragen';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'Anfragen; Kontakt');
    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes) VALUES (p, 'digital_scholarly_processing', 'documented', '2026-12-30', 'Historical career data are brought into a common data model.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/digitale-archive-durchforsten';
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator) VALUES (l, s, 'supports', 'Verknüpfte Datenbanken frei zugänglich');
    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes) VALUES (p, 'research_software_development', 'documented', '2026-12-30', 'Demonstrator and algorithms supporting distributed history databases.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.htwk-leipzig.de/hochschule/aktuelles/newsdetail/artikel/digitale-archive-durchforsten';
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator) VALUES (l, s, 'supports', 'Verknüpfte Datenbanken frei zugänglich');

    -- musefrem
    INSERT INTO projects (title, short_name, start_year, end_year, status, website, description, research_focus) VALUES ('Muséfrem — Musiciens d’Église à l’époque moderne', 'Muséfrem', 2002, NULL, 'ongoing', 'https://philidor.cmbv.fr/musefrem', 'Prosopographical database of French church musicians around 1790, reconstructed from petitions and complementary archival records. The enquiry began with a meeting in 2002; the first database entry dates from 2003. ANR funding ran from 2009 to 2013. The CHEC initiated the project with CMBV support; continuing editorial publication is documented.', 'Musicians, careers and institutions of church music in France at the end of the Ancien Régime.') RETURNING id INTO p;
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('CMBV — Muséfrem, 17e mise en ligne', 'institution_website', 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Project description; Comité scientifique and Comité éditorial', 'The CMBV describes reconstructed biographies, departmental studies and transcription of petitions after institutional suppression in 1790, and identifies the consortium committees.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://cmbv.fr/fr/musefrem-deux-nouveaux-departements-ajoutes-la-base-de-donnees-des-musiciens-d-eglise-l-epoque-moderne') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('CMBV — Muséfrem, two new departments', 'institution_website', 'https://cmbv.fr/fr/musefrem-deux-nouveaux-departements-ajoutes-la-base-de-donnees-des-musiciens-d-eglise-l-epoque-moderne', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://cmbv.fr/fr/musefrem-deux-nouveaux-departements-ajoutes-la-base-de-donnees-des-musiciens-d-eglise-l-epoque-moderne';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Opening paragraph; database description', 'The eighteenth release adds biographies from Alpes-Maritimes and Somme and updates previous departmental records.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Histoire-de-l-enquete-Musefrem') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('PHILIDOR — Histoire de l’enquête Muséfrem', 'project_website', 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Histoire-de-l-enquete-Musefrem', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Histoire-de-l-enquete-Musefrem';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Plus de dix ans d’enquête de terrain; 2002–2003; 2004–2008; 2009–2013; depuis 2013', 'The initiative held its inaugural meeting on 11 January 2002, entered its first database notice in March 2003, developed the database with CMBV technical staff from 2004 to 2008, received ANR funding in 2009–2013 and continued analysis and publication.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Les-partenaires-scientifiques') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('PHILIDOR — Les partenaires scientifiques', 'project_website', 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Les-partenaires-scientifiques', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Les-partenaires-scientifiques';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Les partenaires scientifiques du programme de recherche Muséfrem', 'CHEC initiated the project with CMBV support. Continuing partners include CHEC and CMBV, among others.');
    IF NOT EXISTS (SELECT 1 FROM institutions WHERE name = 'Centre de musique baroque de Versailles') THEN
        INSERT INTO institutions (name, short_name, institution_type, city, country_code, website) VALUES ('Centre de musique baroque de Versailles', 'CMBV', 'research centre', 'Versailles', 'FR', 'https://cmbv.fr/');
    END IF;
    SELECT id INTO STRICT i FROM institutions WHERE name = 'Centre de musique baroque de Versailles';
    INSERT INTO project_institutions (project_id, institution_id, role) VALUES (p, i, 'publication and technical partner') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description; Comité scientifique and Comité éditorial');
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Histoire-de-l-enquete-Musefrem';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plus de dix ans d’enquête de terrain; 2002–2003; 2004–2008; 2009–2013; depuis 2013');
    IF NOT EXISTS (SELECT 1 FROM institutions WHERE name = 'Centre d’Histoire Espaces et Cultures') THEN
        INSERT INTO institutions (name, short_name, institution_type, city, country_code, website) VALUES ('Centre d’Histoire Espaces et Cultures', 'CHEC', 'research centre', 'Clermont-Ferrand', 'FR', 'https://philidor.cmbv.fr/musefrem');
    END IF;
    SELECT id INTO STRICT i FROM institutions WHERE name = 'Centre d’Histoire Espaces et Cultures';
    INSERT INTO project_institutions (project_id, institution_id, role) VALUES (p, i, 'initiating research centre') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Les-partenaires-scientifiques';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'Les partenaires scientifiques du programme de recherche Muséfrem');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Bernard Dompnier') THEN
        INSERT INTO researchers (full_name) VALUES ('Bernard Dompnier');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Bernard Dompnier';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'scientific and editorial committee member') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description; Comité scientifique and Comité éditorial');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Youri Carbonnier') THEN
        INSERT INTO researchers (full_name) VALUES ('Youri Carbonnier');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Youri Carbonnier';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'scientific and editorial committee member') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description; Comité scientifique and Comité éditorial');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Jérémy Crublet') THEN
        INSERT INTO researchers (full_name) VALUES ('Jérémy Crublet');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Jérémy Crublet';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'database development, 2004–2008') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Histoire-de-l-enquete-Musefrem';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plus de dix ans d’enquête de terrain; 2002–2003; 2004–2008; 2009–2013; depuis 2013');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Benoît Michel') THEN
        INSERT INTO researchers (full_name) VALUES ('Benoît Michel');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Benoît Michel';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'database development, 2004–2008') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Histoire-de-l-enquete-Musefrem';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plus de dix ans d’enquête de terrain; 2002–2003; 2004–2008; 2009–2013; depuis 2013');
    SELECT id INTO STRICT m FROM disciplines WHERE name = 'Digital Humanities';
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM disciplines WHERE name = 'Digital Musicology';
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM material_types WHERE code = 'HISTORICAL_PERSON_RECORD';
    INSERT INTO project_material_types (project_id, material_type_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM methods WHERE code = 'STRUCT';
    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes) VALUES (p, m, 'documented_use', '2026-12-30', true, 'Structured prosopographical biographies reconstructed from historical records; transcription is described, but no automatic recognition method is established.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description; Comité scientifique and Comité éditorial');
    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes) VALUES (p, 'digital_scholarly_processing', 'documented', '2026-12-30', 'Archival transcription and reconstruction of biographical records published in a searchable database.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://cmbv.fr/fr/actualites/musefrem-17e-mise-en-ligne-dans-la-base-de-donnees-des-musiciens-d-eglise-en-1790';
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project description; Comité scientifique and Comité éditorial');
    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes) VALUES (p, 'research_software_development', 'documented', '2026-12-30', 'Database tool development accompanied archival research at CMBV from 2004 to 2008; no specific database engine is named.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://philidor.cmbv.fr/Publications/Bases-prosopographiques/MUSEFREM-Base-de-donnees-prosopographique-des-musiciens-d-Eglise-en-1790/Histoire-de-l-enquete-Musefrem';
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plus de dix ans d’enquête de terrain; 2002–2003; 2004–2008; 2009–2013; depuis 2013');

    -- rism-online
    INSERT INTO projects (title, short_name, start_year, end_year, status, website, description, research_focus) VALUES ('RISM Online', 'RISM Online', 2022, NULL, 'ongoing', 'https://rism.online/', 'Public search and data-access platform inaugurated in 2022. It exposes RISM source and authority records through a machine-processable API and supports melodic incipit search. This record covers the platform rather than the entire RISM organisation.', 'Discovery, reuse and linking of music-source catalogue records and encoded musical incipits.') RETURNING id INTO p;
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=19') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('RISM Digital Center — Jahresbericht 2022', 'report', 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=19', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=19';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'p. 18, presentations: inauguration of RISM Online and incipit-search workshop', 'Andrew Hankinson and Laurent Pugin jointly presented the new RISM Online gateway at IAML in July 2022 and an incipit-search workshop in September.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://rism.online/docs/api/resource-api/') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('RISM Online Documentation — Resource API', 'project_website', 'https://rism.online/docs/api/resource-api/', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/resource-api/';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'The Resource API; Addresses and Identifiers', 'Public source and authority records have machine-processable JSON-LD representations and stable resource identifiers.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://rism.online/docs/api/incipit-search/') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('RISM Online Documentation — Incipit search', 'project_website', 'https://rism.online/docs/api/incipit-search/', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/incipit-search/';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Plaine and Easie; search representations', 'The search API uses PAE notation for musical opening phrases, Verovio processing and a Solr index; not all catalogue incipits have music notation.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://rism.online/people/75095') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('RISM Online — Ferdinand Hérold authority record', 'project_website', 'https://rism.online/people/75095', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/people/75095';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'External authority; Record URI; API Viewer', 'Example of a person record with an external authority link, stable URI and JSON-LD API access.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://catalogs.rism.online/') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('Work catalogs in RISM Online', 'project_website', 'https://catalogs.rism.online/', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://catalogs.rism.online/';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Introduction', 'Thematic catalogues connect works to musical sources, persons and music institutions within RISM.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=3') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('RISM Digital Center — Jahresbericht 2022, introduction', 'report', 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=3', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=3';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'p. 2, Einleitung', 'The report confirms the July 2022 launch, direct connection to Muscat cataloguing software and API access for other projects.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://rism.digital/') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('RISM Digital Center — tools and services', 'institution_website', 'https://rism.digital/', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'RISM Online; Tools and services', 'RISM Digital provides RISM Online and develops tools and services for the community.');
    IF NOT EXISTS (SELECT 1 FROM institutions WHERE name = 'RISM Digital Center') THEN
        INSERT INTO institutions (name, short_name, institution_type, city, country_code, website) VALUES ('RISM Digital Center', 'RISM Digital Center', 'research infrastructure', 'Bern', 'CH', 'https://rism.digital/');
    END IF;
    SELECT id INTO STRICT i FROM institutions WHERE name = 'RISM Digital Center';
    INSERT INTO project_institutions (project_id, institution_id, role) VALUES (p, i, 'platform development and maintenance') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=19';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 18, presentations: inauguration of RISM Online and incipit-search workshop');
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'RISM Online; Tools and services');
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=3';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 2, Einleitung');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Laurent Pugin') THEN
        INSERT INTO researchers (full_name) VALUES ('Laurent Pugin');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Laurent Pugin';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'co-presenter of platform inauguration and incipit search') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=19';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 18, presentations: inauguration of RISM Online and incipit-search workshop');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'Andrew Hankinson') THEN
        INSERT INTO researchers (full_name) VALUES ('Andrew Hankinson');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'Andrew Hankinson';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'co-presenter of platform inauguration and incipit search') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=19';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 18, presentations: inauguration of RISM Online and incipit-search workshop');
    SELECT id INTO STRICT m FROM disciplines WHERE name = 'Digital Humanities';
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM disciplines WHERE name = 'Digital Musicology';
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM material_types WHERE code = 'HISTORICAL_MUSIC_NOTATION';
    INSERT INTO project_material_types (project_id, material_type_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM methods WHERE code = 'CAT';
    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes) VALUES (p, m, 'documented_use', '2026-12-30', true, 'Structured catalogue and authority records are exposed by the platform; this does not assert new cataloguing by every platform developer.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/resource-api/';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'The Resource API; Addresses and Identifiers');
    SELECT id INTO STRICT m FROM methods WHERE code = 'INC';
    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes) VALUES (p, m, 'documented_use', '2026-12-30', true, 'Machine-processable musical incipits, not complete scores.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/incipit-search/';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plaine and Easie; search representations');
    SELECT id INTO STRICT m FROM methods WHERE code = 'RDF';
    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes) VALUES (p, m, 'documented_use', '2026-12-30', true, 'JSON-LD resource identifiers and linked authority data; scope is catalogue metadata, not semantically encoded full musical works.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/resource-api/';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'The Resource API; Addresses and Identifiers');
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/people/75095';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'External authority; Record URI; API Viewer');
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://catalogs.rism.online/';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'Introduction');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'JSON-LD' AND type = 'data_format') THEN
        INSERT INTO technologies (name, type) VALUES ('JSON-LD', 'data_format');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'JSON-LD' AND type = 'data_format';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'documented', '2026-12-30', 'Machine-processable representation of catalogue resources.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/resource-api/';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'The Resource API; Addresses and Identifiers');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'Plaine and Easie (PAE)' AND type = 'data_format') THEN
        INSERT INTO technologies (name, type) VALUES ('Plaine and Easie (PAE)', 'data_format');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'Plaine and Easie (PAE)' AND type = 'data_format';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'documented', '2026-12-30', 'Encoding for melodic incipits.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/incipit-search/';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plaine and Easie; search representations');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'Verovio' AND type = 'software') THEN
        INSERT INTO technologies (name, type) VALUES ('Verovio', 'software');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'Verovio' AND type = 'software';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'documented', '2026-12-30', 'Processes PAE for incipit search.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/incipit-search/';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plaine and Easie; search representations');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'Solr' AND type = 'search_engine') THEN
        INSERT INTO technologies (name, type) VALUES ('Solr', 'search_engine');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'Solr' AND type = 'search_engine';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'documented', '2026-12-30', 'Search index used for incipit queries.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.online/docs/api/incipit-search/';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'Plaine and Easie; search representations');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'Muscat' AND type = 'software') THEN
        INSERT INTO technologies (name, type) VALUES ('Muscat', 'software');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'Muscat' AND type = 'software';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'documented', '2026-12-30', 'RISM Online accesses data directly from the cataloguing software.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=3';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 2, Einleitung');
    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes) VALUES (p, 'research_software_development', 'documented', '2026-12-30', 'Public gateway and machine-readable search/API access.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://rism.digital/resources/Jahresbericht-2022-d-web.pdf#page=19';
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator) VALUES (l, s, 'supports', 'p. 18, presentations: inauguration of RISM Online and incipit-search workshop');

    -- executable-workflows-digital-music-research
    INSERT INTO projects (title, short_name, start_year, end_year, status, website, description, research_focus) VALUES ('Executable Workflows for Digital Music Research', 'Executable Workflows', 2026, 2028, 'ongoing', 'https://www.mdw.ac.at/iwk/?PageId=211', 'WWTF project DARE25-003 (2026-09-01 to expected 2028-08-31) at mdw Vienna. Plans reusable components for Linked Data annotation, browser-accessible analysis tools and collaborative music encoding workflows.', 'Reusable software workflows for digital music research and collaborative music encoding.') RETURNING id INTO p;
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('mdw IWK — Executable Workflows for Digital Music Research', 'institution_website', 'https://www.mdw.ac.at/iwk/?PageId=211', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Project facts and Kurzfassung', 'The project lists David Morrison-Weigl as lead and dates 1 September 2026 to 31 August 2028; the abstract describes three planned components: a JavaScript annotation library for linked music data, a web API template and GitHub workflows.');
    IF NOT EXISTS (SELECT 1 FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/projects/') THEN
        INSERT INTO sources (title, type, url, accessed_on) VALUES ('mdw IWK — Research Projects', 'institution_website', 'https://www.mdw.ac.at/iwk/projects/', '2026-12-30');
    END IF;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/projects/';
    INSERT INTO project_sources (project_id, source_id, locator, notes) VALUES (p, s, 'Executable Workflows for Digital Music Research', 'The institute lists the current WWTF project and its project lead.');
    IF NOT EXISTS (SELECT 1 FROM institutions WHERE name = 'mdw — Institut für musikalische Akustik – Wiener Klangstil (IWK)') THEN
        INSERT INTO institutions (name, short_name, institution_type, city, country_code, website) VALUES ('mdw — Institut für musikalische Akustik – Wiener Klangstil (IWK)', 'mdw IWK', 'university research institute', 'Wien', 'AT', 'https://www.mdw.ac.at/iwk/');
    END IF;
    SELECT id INTO STRICT i FROM institutions WHERE name = 'mdw — Institut für musikalische Akustik – Wiener Klangstil (IWK)';
    INSERT INTO project_institutions (project_id, institution_id, role) VALUES (p, i, 'host institution') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211';
    INSERT INTO project_institution_evidence (project_institution_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project facts and Kurzfassung');
    IF NOT EXISTS (SELECT 1 FROM researchers WHERE full_name = 'David Morrison-Weigl') THEN
        INSERT INTO researchers (full_name) VALUES ('David Morrison-Weigl');
    END IF;
    SELECT id INTO STRICT r FROM researchers WHERE full_name = 'David Morrison-Weigl';
    INSERT INTO project_researchers (project_id, researcher_id, role) VALUES (p, r, 'project lead') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211';
    INSERT INTO project_researcher_evidence (project_researcher_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project facts and Kurzfassung');
    SELECT id INTO STRICT m FROM disciplines WHERE name = 'Digital Humanities';
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM disciplines WHERE name = 'Digital Musicology';
    INSERT INTO project_disciplines (project_id, discipline_id) VALUES (p, m);
    SELECT id INTO STRICT m FROM methods WHERE code = 'LOD';
    INSERT INTO project_methods (project_id, method_id, assessment, assessed_on, is_research_focus, notes) VALUES (p, m, 'planned_use', '2026-12-30', true, 'Planned library for annotating linked music data; completion and specific RDF implementation are not established.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211';
    INSERT INTO method_evidence (project_method_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project facts and Kurzfassung');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'JavaScript' AND type = 'programming_language') THEN
        INSERT INTO technologies (name, type) VALUES ('JavaScript', 'programming_language');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'JavaScript' AND type = 'programming_language';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'planned', '2026-12-30', 'Planned annotation library.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project facts and Kurzfassung');
    IF NOT EXISTS (SELECT 1 FROM technologies WHERE name = 'GitHub' AND type = 'platform') THEN
        INSERT INTO technologies (name, type) VALUES ('GitHub', 'platform');
    END IF;
    SELECT id INTO STRICT t FROM technologies WHERE name = 'GitHub' AND type = 'platform';
    INSERT INTO project_technologies (project_id, technology_id, relationship, assessment, assessed_on, notes) VALUES (p, t, 'uses', 'planned', '2026-12-30', 'Planned workflows for collaborative music encoding.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211';
    INSERT INTO technology_evidence (project_technology_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project facts and Kurzfassung');
    INSERT INTO project_activity_assessments (project_id, activity, assessment, assessed_on, notes) VALUES (p, 'research_software_development', 'planned', '2026-12-30', 'Three modular software components are described as project objectives, not verified finished products.') RETURNING id INTO l;
    SELECT id INTO STRICT s FROM sources WHERE url = 'https://www.mdw.ac.at/iwk/?PageId=211';
    INSERT INTO activity_evidence (activity_assessment_id, source_id, role, locator) VALUES (l, s, 'supports', 'Project facts and Kurzfassung');
END;
$international$;
