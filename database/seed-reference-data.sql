-- Controlled vocabularies and material classifications.
-- This supplemental script may be rerun and does not create project records.
-- Run after seed.sql's initial project inserts (also called by seed.sql).
INSERT INTO material_types (code, name, description) VALUES
    ('HISTORICAL_TREATISE', 'Historical treatises', 'Historical theoretical or scholarly writings.'),
    ('HISTORICAL_MUSIC_NOTATION', 'Historical music notation', 'Historical notated musical sources, including manuscripts and prints.'),
    ('HISTORICAL_TEXT_MANUSCRIPT', 'Historical textual manuscripts', 'Historical handwritten textual sources, not necessarily treatises.')
ON CONFLICT (code) DO NOTHING;

-- These are available research categories, not claims about existing projects.
-- TEI and MEI are encoding standards; RDF is a data model. Their use as
-- methodological approaches is distinct from a project technology record.
INSERT INTO methods (code, name, description) VALUES
    ('OCR', 'Optical Character Recognition', 'Automatic recognition of printed text.'),
    ('HTR', 'Handwritten Text Recognition', 'Automatic recognition of handwritten text.'),
    ('OMR', 'Optical Music Recognition', 'Automatic extraction of musical notation from images.'),
    ('TEI', 'TEI-based text encoding', 'Structured scholarly text encoding using TEI.'),
    ('MEI', 'MEI-based music encoding', 'Structured musical notation encoding using MEI.'),
    ('RDF', 'RDF-based Linked Data', 'Modelling and linking data using RDF.')
ON CONFLICT (code) DO NOTHING;

-- These two classifications are limited to the exact named demonstration projects.
-- scriptott: IZTECH project overview, scriptott entry:
-- https://dbb.iyte.edu.tr/en/
-- Schrank II: SLUB project description, paragraph describing the 2008-2011 project:
-- https://www.slub-dresden.de/ueber-uns/projekte/juengst-abgeschlossene-projekte/notenbestaende-dresdner-hofkirche
-- The source links are already attached to these projects in project_sources.
INSERT INTO project_material_types (project_id, material_type_id)
SELECT p.id, mt.id
FROM projects p
JOIN (VALUES
    ('scriptott — Ottoman Handwritten Text Recognition', 'HISTORICAL_TEXT_MANUSCRIPT'),
    ('Dresdner Hofkapelle — Schrank II', 'HISTORICAL_MUSIC_NOTATION')
) AS mapping(project_title, material_code) ON mapping.project_title = p.title
JOIN material_types mt ON mt.code = mapping.material_code
ON CONFLICT (project_id, material_type_id) DO NOTHING;
