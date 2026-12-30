# Digital Humanities Research Atlas

**Digital Musicology · Historical Sources · Research Software Engineering**

**[Öffentliche, interaktive Demo öffnen](https://gyorgyif.github.io/digital-humanities-research-atlas-demo/)**
· **[Internationale Recherche: 118 Einträge nach Ländern](https://gyorgyif.github.io/digital-humanities-research-atlas-demo/recherche.html)**

Musik ist der fachliche Schwerpunkt; vergleichbare Methoden und Technologien aus anderen geisteswissenschaftlichen Disziplinen gehören ausdrücklich zum Atlas.

Wie werden historische Texte, Musikquellen und Archivbestände digital erschlossen?
Welche Projekte machen Quelleninhalte maschinenlesbar, welche entwickeln
Forschungssoftware und welche untersuchen neue computergestützte Methoden?
Welche Institutionen, Personen, Technologien und wissenschaftlichen Quellen
verbinden diese Projekte?

Ich entwickle dafür eine relationale Forschungsdatenbank und eine Java-Anwendung.
Ausgangspunkt ist meine Arbeit als Musikerin in der historischen Aufführungspraxis
und Hochschullehre. Die Software soll eine wachsende, quellenkritische
Bestandsaufnahme systematisch durchsuchbar machen.

**Status:** lauffähiger, lesender Java/PostgreSQL-Prototyp mit öffentlicher React/TypeScript-Demo und automatischer Veröffentlichung über GitHub Actions (28. Dezember 2026).
Die Rechercheinventare führen 118 Recherchekandidaten (Einträge inklusive möglicher Überschneidungen). Die Recherche ist damit umfangreicher als der implementierte Datenbestand: Der SQL-Seed enthält zwölf quellenbezogene Pilotdatensätze, davon sieben im Dresdner SLUB-Forschungsumfeld. Weitere Forschungskandidaten werden erst nach Prüfung schrittweise importiert. Die Dresdner Fallstudie ergänzt das ursprüngliche Inventar; die Zahlen sind keine Gesamtzählung eindeutiger Projekte.

## Forschungsdokumentation

Die folgenden Dokumente gehören zum Kern des Projekts, nicht nur zum technischen Anhang:

| Dokument | Inhalt |
|---|---|
| [Forschungsatlas Digital Musicology](research/01-forschungsatlas.md) | Internationale Rechercheübersicht: Nordamerika, Europa, Schweiz; historische Musiktraktate, Notation, Editionen und Forschungsinfrastrukturen |
| [Globale DH-Perspektiven](research/02-globale-perspektiven.md) | Türkei, Japan, China, Taiwan, Indien, Singapur und Südkorea; historische Text- und Musikdaten, KI, Datenmodelle |
| [Forschungsdesign und Datenmodell](research/03-forschungsdesign.md) | Methodische Unterscheidungen, Quellenprovenienz, Themen und technische Weiterentwicklung |
| [SLUB Dresden: vertiefte Fallstudie](research/04-slub-dresden.md) | Musikbestände, Handschriften, Briefe, Wirtschaftsquellen, Infrastruktur und belegte Beteiligungen |
| [Strukturierte Forschungsdaten (YAML)](data/README.md) | Acht Pilotdatensätze mit Quellenkürzeln und Fundstellen |

**Wichtig:** Die Rechercheinventare kennzeichnen offene Prüfaufträge als solche.
Sie sind keine abschließend verifizierte Bibliografie und keine Bewertung ganzer
Institutionen. Die Aussagen in der SQL-Demo beziehen sich ausschließlich auf
die jeweiligen Projektbelege.

## Was bereits funktioniert

- 23 relationale Tabellen in PostgreSQL, mit Fremdschlüsseln, Eindeutigkeitsregeln,
  Prüfbedingungen und Indizes.
- Quellenbezogene Belege für einzelne Methoden, Technologien, Aktivitäten und
  institutionelle/personelle Beteiligungen.
- Java 21, Spring Boot und Spring JDBC; parametrisierte SQL-Suche nach Land,
  dokumentierter Methode und Startjahr eines Forschungsprojekts.
- Lesende Datenbankrolle; Passwort ausschließlich über eine Umgebungsvariable.
- DBML-Datenmodell, SQL-Schema, ergänzende Constraints und eine Migration zur
  Erweiterung des bereits bestehenden Modells.
- Acht YAML-Entwürfe mit nachvollziehbaren Quellenverweisen; momentan wird die
  relationale Demo durch SQL und noch nicht durch einen YAML-Importer befüllt.

- Interaktive React/TypeScript-Demo mit Quellen, Projektmatrix und Filtern; automatische Tests, Build und Deployment über GitHub Pages.

## Datenmodell

![Relationales Datenmodell – Entity Relationship Diagram](docs/database-schema.svg)

[DBML-Quelldatei](docs/database.dbml) · [PostgreSQL-Schema](database/schema.sql) ·
[Zusätzliche Constraints](database/constraints.sql)

Projekte stehen im Zentrum. Mehrfachzuordnungen zu Institutionen, Personen,
Fachgebieten, Materialarten, Methoden und Technologien werden über
Relationstabellen abgebildet. Quellen und Evidenz werden getrennt von den
inhaltlichen Zuordnungen gespeichert, damit Belege und Forschungsstand
nachvollziehbar bleiben.

Ein fehlender Eintrag ist kein Nachweis der Nichtnutzung einer Methode.
Ein dokumentierter Ansatz zur Handschriftenerkennung ist außerdem kein
Nachweis, dass bereits alle untersuchten Dokumente vollständig maschinenlesbar sind.

## Lokal ausprobieren

Voraussetzungen: Java 21, Maven, PostgreSQL 17 (Schema verlangt mindestens
PostgreSQL 15 für null-sichere Eindeutigkeitsregeln), ein laufender
PostgreSQL-Server und ein lokaler Datenbankbenutzer mit Berechtigung zur Erstellung
einer Datenbank. Die folgenden Schritte sind für eine **neue, leere Datenbank**.
Eine existierende Installation nicht erneut initialisieren. Wer bereits die erste Demonstrationsdatenbank mit zwei Projekten und der Materialtypen-Migration eingerichtet hat, führt einmalig nur `database/seed-slub.sql` als Datenbankeigentümer aus.

Nach dem Klonen des Repositorys im Projektordner:

```bash
createdb dh_research
psql -d dh_research -X -v ON_ERROR_STOP=1 --single-transaction \
  -f database/schema.sql \
  -f database/constraints.sql \
  -f database/seed.sql
```

`seed.sql` lädt automatisch auch `seed-reference-data.sql` sowie `seed-slub.sql` und `seed-international.sql`. Bei einer Neuinstallation müssen diese Dateien nicht separat ausgeführt werden.

Datenbankrolle einrichten (bei einer bereits existierenden Rolle die Erstellung
überspringen). In `psql -d dh_research` ausführen:

```sql
CREATE ROLE dh_atlas_app LOGIN;
GRANT CONNECT ON DATABASE dh_research TO dh_atlas_app;
GRANT USAGE ON SCHEMA public TO dh_atlas_app;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO dh_atlas_app;
```

Innerhalb von psql anschließend mit `\password dh_atlas_app` ein Passwort
setzen und mit `\q` beenden. Das Passwort nicht in eine Datei, einen Commit oder
einen Terminalbefehl als Klartext schreiben. In zsh (macOS-Standardterminal):

```zsh
read -rs 'DH_DB_PASSWORD?PostgreSQL password: ' && export DH_DB_PASSWORD
echo
```

In Bash:

```bash
read -r -s -p 'PostgreSQL password: ' DH_DB_PASSWORD && export DH_DB_PASSWORD
echo
```

Optional lassen sich Datenbank-URL und Benutzername über `DH_DB_URL` und
`DH_DB_USER` ändern. Standard: `jdbc:postgresql://127.0.0.1:5432/dh_research`
und `dh_atlas_app`. PostgreSQL muss lokal TCP-Verbindungen und die gewählte
Passwortauthentifizierung für diese Rolle zulassen.

```bash
mvn -B test
mvn -B spring-boot:run
```

Die Java-Anwendung ist ein Kommandozeilenprogramm, kein dauerhaft laufender
Webserver. Sie liest Daten aus PostgreSQL, gibt Ergebnisse und Quellen aus und
beendet sich. PostgreSQL läuft separat.

## Erweiterung um vier internationale Projekte (30.12.2026)

Die acht bereits importierten und korrigierten öffentlichen Projekte bleiben
unverändert. Für eine bestehende öffentliche Exportdatenbank einmalig als
Datenbankeigentümer ausführen (bei Neuinstallation automatisch im Seed):

```bash
psql -d dh_research_install_test -X -v ON_ERROR_STOP=1 --single-transaction \
  -f database/seed-international.sql \
  -f database/tests/international-review.sql
```

Der Import fügt vier Projektakten hinzu und bricht bei doppelten Projekttiteln
oder fehlenden Basiseinträgen ab. Keine Tabellen werden geändert. Anschließend
den Java-Export neu erzeugen, die öffentliche JSON-Datei prüfen und
`npm test && npm run build` im Frontend ausführen.

| Projekt | Strukturierte Daten | Semantische Verknüpfung |
|---|---|---|
| PCP-on-Web | Historische Karriere- und Personendaten aus Katalogen | Belegt: RDF und Forschungsontologie |
| Muséfrem | Rekonstruierte Musikerbiografien (Erhebung seit 2002) | Ungeprüft |
| RISM Online | Katalogmetadaten und musikalische Incipits | Belegt: verknüpfte Katalog- und Normdaten |
| Executable Workflows for Digital Music Research | Ungeprüft | Geplant: Annotation vernetzter Musikdaten |

Keine dieser Akten belegt neue Bilddigitalisierung oder automatische
Quellenerkennung. Die vier YAML-Dateien enthalten die einzelnen Fundstellen
und Grenzen der Aussagen. Das Wiener Vorhaben ist keine abgeschlossene Software.

## Quellenkorrektur PCP-on-Web (31.12.2026)

Für die Projektlaufzeit verwenden wir 2016–2023 gemäß der HTWK-Übersicht der
DFG-geförderten Projekte. Die HAB nennt Juni 2017–März 2022; das AKSW-Profil
nennt 2017–2020. Die offizielle Projektwebsite dokumentiert das Abschlusstreffen
am 20.–21. März 2023. Alle Angaben mit ihren unterschiedlichen Bezugsrahmen
bleiben im Dossier erhalten. Die HAB belegt außerdem Thomas Riechert als
Projektleiter der HTWK sowie Ulrike Gleixner und Hartmut Beyer als Projektleitung
der HAB. Bestehende technische Bewertungen werden nicht geändert.

Für die bereits importierte Zwölf-Projekte-Exportdatenbank als Eigentümer
(nicht erneut seeden):

```bash
psql -d dh_research_install_test -X -v ON_ERROR_STOP=1 --single-transaction \
  -f database/migrations/2026-12-31-pcp-review.sql \
  -f database/tests/international-review.sql
```

Das Skript aktualisiert ausschließlich die geprüfte PCP-Projektakte und ergänzt
Quellen und belegte Rollen. Es ist auf bekannten Datenständen wiederholbar; bei
einer unerwarteten Projektakte bricht es ab. Neuinstallationen enthalten die
Korrektur bereits im Seed. Anschließend den Java-Export neu erzeugen,
`npm test && npm run build` ausführen und die exportierte JSON-Datei gemeinsam
mit den Quellenkorrekturen committen.

## Öffentlicher JSON-Export

**Bestehende Exportinstallation (vor dem Review vom 28.12.2026):** Nicht
erneut seeden. Als Datenbankeigentümer das gezielte Korrekturskript in der
bereits bestehenden, ausschließlich öffentlich freigegebenen Exportdatenbank
ausführen (hier die Installations-Testdatenbank):

```bash
psql -d dh_research_install_test -X -v ON_ERROR_STOP=1 --single-transaction \
  -f database/migrations/2026-12-28-atlas-review.sql
```

Für eine neue Installation sind die Korrekturen bereits im Seed enthalten.
Das Skript verändert keine Struktur und löscht keine Datensätze; unerwartete
Ausgangsdaten führen zum Abbruch. Danach den Export neu erzeugen, die JSON-Datei
prüfen und die Frontend-Tests ausführen.

Die öffentliche Browser-Ansicht wird aus einer separat aufgebauten
PostgreSQL-Datenbank mit ausschließlich freigegebenen SQL-Seed-Daten gespeist.
Der Java-Exporter akzeptiert dafür die Datenbanknamen
`dh_research_public` und `dh_research_install_test`. Ein Name allein ist
keine Sicherheitsgrenze: niemals private Recherche oder private Notizen in
die Exportdatenbank übernehmen.

Für eine neue Exportdatenbank einmalig (als lokaler Datenbankeigentümer):

```bash
createdb dh_research_public
psql -d dh_research_public -X -v ON_ERROR_STOP=1 --single-transaction \
  -f database/schema.sql \
  -f database/constraints.sql \
  -f database/seed.sql
psql -d dh_research_public -X -v ON_ERROR_STOP=1 \
  -c "GRANT CONNECT ON DATABASE dh_research_public TO dh_atlas_app; GRANT USAGE ON SCHEMA public TO dh_atlas_app; GRANT SELECT ON ALL TABLES IN SCHEMA public TO dh_atlas_app;"
```

Danach mit der zuvor im Terminal gesetzten Passwortvariable:

```bash
DH_DB_URL=jdbc:postgresql://127.0.0.1:5432/dh_research_public \
  mvn -B spring-boot:run -Dspring-boot.run.arguments="--export-demo"
```

Java schreibt den versionierten Export nach
`frontend/public/data/atlas-data.json`. Die PostgreSQL-Abfrage
[`atlas-export.sql`](src/main/resources/queries/atlas-export.sql) beschränkt
die Projekte auf eine explizite Freigabeliste und liefert strukturierte
Daten, einzelne Bewertungen sowie die zugehörigen Quellen und Fundstellen.
Fehlende oder doppelte freigegebene Projekte brechen den Export ab.
Die JSON-Datei nach jeder Aktualisierung vor dem Commit auf private Angaben
prüfen. Die Arbeitsdatenbank wird nicht exportiert.

Die Erschließungsformen **Digitalisiert**, **Erkannt**, **Strukturiert** und
**Semantisch verknüpft** sind unabhängige Dimensionen. Die Zuordnung wird
im SQL definiert, nicht in der Oberfläche. Katalogdaten, Quellenausschnitte
und Quelleninhalte werden unterschieden. Verknüpfungen mit Normdaten sind
nicht automatisch ein Nachweis von RDF oder semantisch erschlossenen
Quelleninhalten. Ein dokumentierter HTR-Workflow ist kein Beweis für
vollständige automatische Transkription; bei scriptott und dem Moravian Knowledge Network steht die
Erkennungsform deshalb auf „in Arbeit“, während HTR-Nutzung belegt bleibt.
Bei den Hofdiarien sind Quellenbilder für 20 Seiten (1673) belegt, nicht
die Digitalisierung des gesamten Korpus. Fehlende Bewertungen bleiben ungeprüft.

## Browser-Demo (React und TypeScript)

Die Demo verwendet ausschließlich die freigegebene, versionierte
JSON-Momentaufnahme aus dem vorherigen Abschnitt. PostgreSQL und Java müssen
für die Browser-Ansicht nicht laufen; es gibt keine Datenbankzugangsdaten im
Frontend und keine automatische Verbindung zur Arbeitsdatenbank.

Voraussetzung für die lokale Entwicklung: Node.js ab 22.12 und npm.
Vom Repository-Hauptordner aus:

```bash
cd frontend
npm ci
npm test
npm run build
npm run dev
```

Die im Terminal ausgegebene lokale Adresse (normalerweise
`http://127.0.0.1:5173`) im Browser öffnen. Mit Strg+C den
Entwicklungsserver beenden. Alternativ zeigt `npm run preview` den
fertigen Build an. Die Tests prüfen den Datenvertrag des Snapshots,
Such-/Filterlogik, ausgewählte wissenschaftliche Regressionen und
zulässige externe Links. `npm run build` prüft zusätzlich TypeScript und
erzeugt die statischen Dateien in `frontend/dist/` (nicht committen).

Die Projektmatrix zeigt die vier unabhängigen Erschließungsformen **mit
ihrem exportierten Belegstatus**, nicht einen Reifegrad. Die Kennzahlen
oberhalb beziehen sich auf alle Projekte des aktuellen Exports; ein Klick
filtert die Matrix nach belegter Form. Projekttitel öffnen die detaillierten
Angaben zu Formen, Methoden, Personen, Institutionen und Quellen. Die
Suchbegriffe können kombiniert werden; bei gewähltem Status ohne Form
genügt eine passende Erschließungsform pro Projekt. Die Originaltexte der
Forschungsdaten bleiben unverändert.

### Seite „Internationale Recherche“

`recherche.html` zeigt die 118 Recherchekandidaten aus
[Dokument 01](research/01-forschungsatlas.md) und
[Dokument 02](research/02-globale-perspektiven.md) nach Ländern, mit Suche und
Filter. Die Einträge sind **noch nicht einzeln geprüft** und bleiben deshalb
getrennt von den belegten Projekten im Atlas. Namensstichworte aus den
Dokumenten werden nicht angezeigt, weil sie ungeprüfte Suchhilfen sind.
Technologien stehen nur bei Einträgen, deren Notiz ein konkretes Werkzeug,
Format oder einen Standard nennt; auch sie sind noch zu prüfen.

Die Daten stehen in `frontend/public/data/research-inventory.json` und werden
von Hand gepflegt: Wer in den Markdown-Dokumenten einen Eintrag ergänzt, trägt
ihn dort ebenfalls ein. Ein Test vergleicht Anzahl, Titel, Technologien und
Links beider Bestände; Themen und Methoden vergleicht er nicht. Hat ein Eintrag ein geprüftes Dossier im Atlas,
verweist `atlasId` darauf.

### Veröffentlichung über GitHub Pages

Die relativen Assetpfade unterstützen auch den Repository-Unterpfad auf
GitHub Pages. Der Workflow [pages.yml](.github/workflows/pages.yml) installiert
die festgelegten npm-Abhängigkeiten mit Node.js 24, führt die Tests sowie den
TypeScript-/Vite-Build aus und veröffentlicht nur die HTML-Datei, die erzeugten
Assets und den freigegebenen JSON-Snapshot. Die Arbeitsdatenbank, Java-
und SQL-Dateien, private Notizen und Zugangsdaten sind nicht Bestandteil
des veröffentlichten Site-Artefakts. Der Workflow greift nicht auf PostgreSQL
zu und erzeugt keinen neuen Datenexport.

Einmalig im GitHub-Repository unter **Settings → Pages → Build and deployment**
als Source **GitHub Actions** wählen. Änderungen am Frontend (einschließlich
des freigegebenen JSON-Snapshots) oder am Workflow auf `main` starten danach
den Build und die Veröffentlichung. Der Workflow kann auch manuell über
den Actions-Tab gestartet werden. Ein fehlgeschlagener Test oder Build
verhindert die Veröffentlichung der neuen Version.

Öffentliche Adresse:
https://gyorgyif.github.io/digital-humanities-research-atlas-demo/

Der Build enthält die öffentliche JSON-Datei: deshalb Exporte grundsätzlich
vor jedem Commit auf private Angaben prüfen und nie private Arbeitsdaten
für den Browser verwenden. Ein erfolgreicher automatischer Build ersetzt
keine wissenschaftliche oder datenschutzbezogene Inhaltsprüfung.

## Beispielabfragen und erwartete Ergebnisse des aktuellen Seeds

Die folgenden Beispiele beziehen sich auf die zwölf kuratierten Pilotprojekte
nach der Erweiterung vom 30. Dezember 2026. Sie sind aus dem versionierten
Datenbestand und der Filterlogik abgeleitet und können mit den Befehlen
reproduziert werden.

### Deutschland, Startjahre 2000–2019

```bash
mvn -B spring-boot:run -Dspring-boot.run.arguments="--country=DE --from=2000 --to=2019"
```

| Ergebnis | Material | Dokumentierte Methoden | Maschinenlesbare Ansätze |
|---|---|---|---|
| Dresdner Hofkapelle — Schrank II (2008–2011) | Historische Notation | CAT, DIG | keine erfasst |
| Dresdner Opernarchiv digital (2012–2014 laut SLUB; 2012–2015 laut Eichholz) | Historische Notation | CAT, DIG, INC | keine erfasst |
| Dresdner Hofkirche und Königliche Privat-Musikaliensammlung (2013–2016) | Historische Notation | CAT, DIG, INC | keine erfasst |
| Digitale Edition der Korrespondenz August Wilhelm Schlegels (2012–2021) | Historische Textmanuskripte | CAT, DIG, TEI | TEI |
| PCP-on-Web (2016–2023 laut HTWK) | Historische biografische und Karrieredaten | RDF, STRUCT | RDF, STRUCT |

Incipits sind kurze Ausschnitte, keine vollständigen maschinenlesbaren
Partituren. Die abweichenden Opernarchiv-Zeitangaben sind im
[Projektbeleg](data/projects/dresdner-opernarchiv-digital.yaml) dokumentiert.
Die Jahresfilter beziehen sich auf das Startjahr; die unbekannten Startjahre
des Moravian Knowledge Network werden nicht mitgezählt.

### Dokumentierte Handschriftenerkennung (HTR)

```bash
mvn -B spring-boot:run -Dspring-boot.run.arguments="--method=HTR"
```

| Ergebnis | Dokumentierte Methode | Erschließungsform im Atlas |
|---|---|---|
| scriptott (seit 2026) | HTR | In Arbeit – Trainingsdaten |
| Moravian Knowledge Network — Herrnhutische Wissensarchive | HTR | In Arbeit – Training mit geprüften Transkriptionen |
| Herrschaft Vermessen — Dresdner Hofdiarien (seit 2024 erfasst) | HTR, TEI | Erkannt: Belegt – dokumentierter, begrenzter Quellenumfang |

Die Methode HTR wird für alle drei Projekte als belegt geführt; daraus folgt
kein Nachweis vollständiger automatischer Transkription. Die Projektbelege
stehen in den jeweiligen YAML-Datensätzen und im öffentlichen Dossier.

Weitere Filter lassen sich miteinander kombinieren. Die Jahresfilter beziehen
sich auf den **Beginn des Forschungsprojekts**, nicht auf das Alter seiner Quellen;
fehlende Startjahre werden bei Jahresfiltern nicht als Treffer behandelt.

Die beiden SQL-Abfragen stehen auch ohne Java zur Verfügung:

```bash
psql -d dh_research -X -P pager=off -f src/main/resources/queries/project-overview.sql
psql -d dh_research -X -P pager=off -f src/main/resources/queries/project-evidence.sql
```

Die erste Abfrage vergleicht Projekte, die zweite gibt einzelne
Methoden-, Technologie- und Aktivitätsbewertungen samt Belegen aus. Die
Java-Anwendung nutzt genau diese beiden Abfragen und ergänzt parametrisierte Filter.

## Nächste Schritte

- Forschungsinventare systematisch anhand öffentlich zugänglicher Originalquellen
  prüfen und in weitere YAML-Datensätze überführen; die Dresdner Fallstudie insbesondere hinsichtlich Hofrechnungen, OMR/MEI und konkreter Forschungsdatensätze vertiefen.
- Persistente eindeutige Slugs für Projekte und Institutionen ergänzen.
- Java-Importer für YAML mit Validierung, stabiler Zuordnung, Transaktionen
  und Dublettenkontrolle entwickeln.
- Materialbezogene Datierung, Zeiträume von Beteiligungen, detailliertere
  Belege zu Materialarten und Dokumentation der erzeugten Forschungsdaten ergänzen.
- Integrationstests mit PostgreSQL, weitere Suchfunktionen und später eine
  gegebenenfalls benötigte REST-Schnittstelle entwickeln.
- Forschungsstand, wissenschaftliche Primärquellen, Datenlizenzen und
  Nachnutzbarkeit weiter dokumentieren.

## Entstehung

Konzept, Forschungsfragen und fachliche Entscheidungen: Györgyi Farkas.
Die technische Umsetzung entsteht kollaborativ und schrittweise mit
KI-Unterstützung (ChatGPT); ausgewählte Entwurfsentscheidungen wurden
zusätzlich mithilfe von Claude überprüft. Installation, Migrationen, lokale
Ausführung und Git-Commits werden von mir auf meinem Rechner durchgeführt.
Der aktuelle Stand ist ausdrücklich ein Work in Progress.

*English summary: A source-aware research atlas for digital humanities and digital
musicology, using Java 21, Spring JDBC and PostgreSQL. The working CLI searches
individual projects and their documented methods, materials and evidence;
the accompanying research inventories describe the broader research agenda.*
