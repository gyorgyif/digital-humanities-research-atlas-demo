-- Additional PostgreSQL constraints and indexes for schema v0.1.
-- Run after schema.sql (PostgreSQL 15+; target environment PostgreSQL 17).
-- The original dbdiagram export remains unchanged.

-- Chronological consistency: unknown years remain NULL.
ALTER TABLE projects
  ADD CONSTRAINT projects_year_order_check
  CHECK (start_year IS NULL OR end_year IS NULL OR end_year >= start_year);

ALTER TABLE researcher_affiliations
  ADD CONSTRAINT affiliations_year_order_check
  CHECK (start_year IS NULL OR end_year IS NULL OR end_year >= start_year);

-- ORCID format only; checksum and identity still require validation.
ALTER TABLE researchers
  ADD CONSTRAINT researchers_orcid_format_check
  CHECK (orcid IS NULL OR orcid ~ '^[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9X]$');

-- Prevent repeated evidence records, including records without a locator.
-- Different passages of the same source can remain distinct.
ALTER TABLE project_sources
  ADD CONSTRAINT project_sources_unique_locator
  UNIQUE NULLS NOT DISTINCT (project_id, source_id, locator);

ALTER TABLE project_institution_evidence
  ADD CONSTRAINT project_institution_evidence_unique_locator
  UNIQUE NULLS NOT DISTINCT (project_institution_id, source_id, locator);

ALTER TABLE project_researcher_evidence
  ADD CONSTRAINT project_researcher_evidence_unique_locator
  UNIQUE NULLS NOT DISTINCT (project_researcher_id, source_id, locator);

ALTER TABLE method_evidence
  ADD CONSTRAINT method_evidence_unique_locator
  UNIQUE NULLS NOT DISTINCT (project_method_id, source_id, locator);

ALTER TABLE technology_evidence
  ADD CONSTRAINT technology_evidence_unique_locator
  UNIQUE NULLS NOT DISTINCT (project_technology_id, source_id, locator);

ALTER TABLE affiliation_evidence
  ADD CONSTRAINT affiliation_evidence_unique_locator
  UNIQUE NULLS NOT DISTINCT (affiliation_id, source_id, locator);

ALTER TABLE activity_evidence
  ADD CONSTRAINT activity_evidence_unique_locator
  UNIQUE NULLS NOT DISTINCT (activity_assessment_id, source_id, locator);

-- Index foreign keys not already covered by the leading column of
-- a primary key or a unique index. These support reverse lookups and joins.
CREATE INDEX project_institutions_institution_id_idx
  ON project_institutions (institution_id);
CREATE INDEX project_researchers_researcher_id_idx
  ON project_researchers (researcher_id);
CREATE INDEX project_disciplines_discipline_id_idx
  ON project_disciplines (discipline_id);
CREATE INDEX project_methods_method_id_idx
  ON project_methods (method_id);
CREATE INDEX project_technologies_technology_id_idx
  ON project_technologies (technology_id);
CREATE INDEX project_sources_source_id_idx
  ON project_sources (source_id);
CREATE INDEX project_institution_evidence_source_id_idx
  ON project_institution_evidence (source_id);
CREATE INDEX project_researcher_evidence_source_id_idx
  ON project_researcher_evidence (source_id);
CREATE INDEX method_evidence_source_id_idx
  ON method_evidence (source_id);
CREATE INDEX technology_evidence_source_id_idx
  ON technology_evidence (source_id);
CREATE INDEX researcher_affiliations_researcher_id_idx
  ON researcher_affiliations (researcher_id);
CREATE INDEX researcher_affiliations_institution_id_idx
  ON researcher_affiliations (institution_id);
CREATE INDEX affiliation_evidence_source_id_idx
  ON affiliation_evidence (source_id);
CREATE INDEX activity_evidence_source_id_idx
  ON activity_evidence (source_id);

-- Support chronological exploration of the research landscape.
CREATE INDEX projects_start_year_idx ON projects (start_year);
CREATE INDEX projects_end_year_idx ON projects (end_year);
