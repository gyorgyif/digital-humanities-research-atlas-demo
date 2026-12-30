# Research records (YAML draft format)

One file per research project. These twelve pilot records mirror the relational demo data in `database/seed.sql`, `database/seed-reference-data.sql`, `database/seed-slub.sql` and `database/seed-international.sql`.
The YAML files include additional source locators and scope notes for review.
They are **not yet imported automatically**. SQL remains the executable seed
for the current application.

## Editing a record

- Give the project and its institutions stable, human-readable identifiers
  (the `id` strings). These are draft identifiers, not PostgreSQL primary keys.
- Use the year of the research project, not the date of the historical source.
- Store country codes on institutions, not on projects.
- Use controlled codes for methods and material categories; see the SQL seed. `STRUCT` records structured extraction of historical source data; `INC` denotes incipit indexing, not full-score encoding.
- Register sources once in the local `sources` map. Evidence points to a source
  key and a named passage, whose locator and paraphrase make review possible.
- Record atlas classifications as classifications, not claims that a project
  officially identifies with a field.
- Leave unknown values null or explicitly unknown. An empty list means no
  entries have yet been recorded, not proof of absence.
- Separate a method being documented, planned, not documented after review,
  and documented as not used. Absence of evidence is not evidence of absence.
- Image digitization and metadata cataloguing do not, on their own, establish
  machine-readable transcription of the historical text or notation.

The source keys and passage locators are scoped to each file. A later Java
importer will validate records, resolve stable IDs against shared reference
data and write the relational tables in a transaction.
