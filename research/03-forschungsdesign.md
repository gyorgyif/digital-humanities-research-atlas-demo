# Forschungsdesign: Digital Humanities und Digital Musicology

Stand: 27. Dezember 2026 · öffentliche Arbeitsfassung

## Forschungsfrage

Welche digitalen Formen der Erschließung historischer Texte, Musiktraktate,
musikalischer Notation und weiterer archivalischer Materialien existieren?
Welche Projekte stellen Digitalisate bereit, welche erschließen den Inhalt
in maschinenlesbarer Form und welche entwickeln neue Forschungssoftware
oder informatische Methoden? Wie lassen sich institutionelle und personelle
Verbindungen quellenbasiert untersuchen?

Der Atlas untersucht **Forschungsprojekte** und ihre Verbindungen. Er ist
keine Datenbank historischer Musiker selbst und kein Ranking von Bibliotheken.

## Sechs voneinander unabhängige Dimensionen

| Dimension | Beispiele | Zu prüfende Fragen |
|---|---|---|
| Material | historische Traktate, Noten, Textmanuskripte; künftig Briefe, Akten, gedruckte Quellen | Was wird tatsächlich bearbeitet, und aus welcher Zeit stammt das Material? |
| Digitale Reproduktion | Scans, Faksimile, Bildzugang | Ist die Bildproduktion oder der Zugang zu bereits existierenden Digitalisaten belegt? |
| Inhaltliche Erschließung | Transkription, Notenkodierung, Edition, Katalogisierung | Was ist maschinenlesbar: Metadaten, Text, Notation oder alle drei? |
| Automatische Erkennung und Analyse | OCR, HTR, OMR, NER, MIR, ML | Wird ein Verfahren tatsächlich eingesetzt, nur geplant oder untersucht? |
| Informatik und Research Software Engineering | Datenmodell, API, Suchindex, Trainingspipeline, Softwareentwicklung | Welche Werkzeuge werden benutzt bzw. selbst entwickelt? Welche Ergebnisse sind verfügbar? |
| Institutionen und Personen | Kooperationen, Rollen, Forschungsgruppen | Welche konkrete Beteiligung oder Verantwortlichkeit lässt sich belegen? |

Eine manuell in MEI kodierte Partitur kann maschinenlesbar sein, ohne dass
OMR beteiligt war. Ein OMR-Projekt kann wiederum zunächst nur Algorithmen
oder Trainingsdaten entwickeln. Ebenso ist ein durchsuchbarer Katalog
kein Nachweis dafür, dass sämtliche Quelleninhalte als Text oder Notation
maschinell ausgewertet werden können.

## Begriffe für die Erschließung

| Kürzel | Bedeutung |
|---|---|
| DIG | Bilddigitalisierung / Faksimile |
| CAT / BIB | Quellenkatalogisierung / bibliografische Erschließung |
| OCR | Optical Character Recognition: Erkennung gedruckter Schrift |
| HTR | Handwritten Text Recognition: Erkennung von Handschrift |
| OMR | Optical Music Recognition: Erkennung musikalischer Notation |
| MT / MN | Manuelle Texttranskription / manuelle Notenkodierung |
| TEI | Strukturierte Textkodierung nach Text Encoding Initiative |
| MEI | Strukturierte Repräsentation musikalischer Daten nach Music Encoding Initiative |
| RDF / LOD | Datenmodell für verknüpfte Informationen / Linked Open Data |
| DB / DE | Forschungsdatenbank / digitale wissenschaftliche Edition |
| CA | Computergestützte Analyse |
| NLP / NER | Sprachverarbeitung / Erkennung benannter Entitäten |
| MIR | Music Information Retrieval |
| ML / GIS | Machine Learning / geografische Informationssysteme |

Der Katalog im aktuellen Datenbankschema umfasst zunächst DIG, CAT, OCR, HTR,
OMR, TEI, MEI und RDF. Weitere hier aufgeführte Begriffe sind Arbeitsbegriffe
für die Forschung, nicht bereits implementierte Methodenbewertungen.

## Forschungsdaten und Belege

1. **Rechercheinventar:** Namen von Projekten, Institutionen, möglichen
   Forschungsthemen und Einstiegspunkten sammeln.
2. **Quellenprüfung:** Offizielle Projektseiten und Originalpublikationen
   heranziehen; Veröffentlichungsdatum, URL, Fundstelle und Abrufdatum
   dokumentieren.
3. **Aussagen trennen:** Für jede konkrete Behauptung die zugehörige Quelle,
   ihre Reichweite und mögliche Gegenbelege erfassen.
4. **Strukturierte Datenerfassung:** Projekt und zugehörige Datensätze in YAML
   dokumentieren. Unbekannte Angaben bleiben leer oder ausdrücklich offen.
5. **Relationale Abbildung:** Institutionen, Personen, Quellen und
   projektbezogene Bewertungen über getrennte Tabellen verknüpfen.
6. **Prüfen und Abfragen:** Datenbank-Constraints, reproduzierbare SQL-Abfragen
   und automatisierte Tests einsetzen.
7. **Nachnutzung:** Später Daten- und Softwarelizenzen, Zugangsmöglichkeiten,
   Dateiformate und exportierbare Metadaten erfassen.

### Bedeutung der vorhandenen Methodenbewertungen

| Datenbankwert | Bedeutung |
|---|---|
| documented_use | Eine konkrete Verwendung wurde im betrachteten Quellenmaterial dokumentiert. |
| planned_use | Die Verwendung ist vorgesehen. |
| not_documented | Die geprüften Quellen dokumentieren die Verwendung nicht; Prüfdatum und Umfang sind wichtig. |
| documented_non_use | Eine Quelle belegt die Nichtverwendung. |
| not_applicable | Die Methode ist für die konkrete Frage nicht anwendbar. |
| unassessed | Noch nicht beurteilt. |

Fehlende Zeilen in einer Relation sind ebenfalls keine negativen Befunde.
Aussagen über die Verfügbarkeit eines methodischen Ergebnisses (beispielsweise
eines vollständig maschinenlesbaren Notenkorpus) müssen separat überprüft werden.

## Technische Umsetzung

```mermaid
flowchart TD
    A[Quellen und Publikationen] --> B[Markdown: Rechercheinventar]
    B --> C[YAML: strukturierte Datensätze und Belege]
    A --> D[SQL: geprüfte Pilotdaten]
    D --> E[(PostgreSQL)]
    C -. geplanter Importer .-> E
    F[DBML und SQL-Schema] --> E
    E --> G[Java: parametrisierte JDBC-Abfragen]
    G --> H[Suchergebnisse und Quellen im Terminal]
```

Die Datenbank besitzt 23 Tabellen. Sie trennt Stammdaten, Zuordnungen,
projektbezogene Bewertungen, Quellen und Evidenz. Viele-zu-viele-Beziehungen
verhindern, dass mehrfache institutionelle oder methodische Zuordnungen
in einem einzigen Freitextfeld verschwinden.

**Aktuelle Grenze:** Nicht jede Stammdatenangabe besitzt eine eigene
Evidenzrelation; im YAML lassen sich Belege bereits granularer dokumentieren.
Der Java-Importer, stabile Slugs zwischen Markdown/YAML und SQL, eine
Historisierung der Bewertungen und eine vollständige personelle Erfassung
sind noch nicht implementiert.

### Forschungssoftware und technische Referenzbereiche

Die folgenden Ressourcen sind Orientierungspunkte für die weitere
Methodenrecherche, keine Aussage über ihre Verwendung durch jedes Projekt.

| Bereich | Referenz / Prüfthema |
|---|---|
| Texterkennung | [Transkribus](https://www.transkribus.org/), [eScriptorium](https://www.escriptorium.fr/), Kraken, OCR4all, OCR-D, Tesseract |
| Textedition | TEI, Quellenvarianten, Übersetzung und Annotation |
| Notenrepräsentation | [MEI](https://music-encoding.org/), MusicXML, Humdrum, TabCode |
| Musikvisualisierung | Verovio, Verbindung symbolischer Daten mit angezeigter Notation |
| Digitale Sammlungen | IIIF, Faksimiles, Metadaten, persistente Identifikatoren |
| Semantische Technologien | RDF, Ontologien, Linked Data, Entitätenerkennung |
| Informationssysteme | SQL, PostgreSQL, REST, Suchindizes (z. B. Apache Solr) |
| Computergestützte Musikanalyse | MIR, symbolische Daten, Audio-/Notenbezüge |
| Forschungssoftware-Qualität | Versionskontrolle, Dokumentation, Tests, Datenvalidierung, reproduzierbare Importe |

## Weiterführende Forschungsagenda

- Historische Entwicklung von Digital Musicology erfassen; Projektlaufzeiten
  und historische Quellendatierungen separat modellieren.
- Historische Schriftarten, Sprachen und Notationssysteme mit geeigneten
  Erkennungsmodellen und Datenrepräsentationen abgleichen.
- Bei jeder Forschungssoftware unterscheiden: Anwendung, Integration,
  Eigenentwicklung, algorithmische Forschung und Nachnutzbarkeit.
- Datenzugang, Lizenzen, Rohdaten, Modellversionen, Qualitätsmaße,
  wissenschaftliche Publikationen und Schnittstellen prüfen.
- Wissenschaftliche Rollen, Kooperationen und Affiliationen quellenbasiert
  erfassen, ohne aus Gruppenzugehörigkeit persönliche technische
  Verantwortlichkeiten abzuleiten.
- Dresdner Bibliotheks- und Forschungsumfeld granular untersuchen:
  Schrank II ist nur ein erster Datensatz. Weitere Notensammlungen,
  Traktate, Briefe, Haushalts- und archivalische Quellen sind eigene
  Prüfgegenstände; digitale Verfügbarkeit und technische Erschließung
  müssen für jeden Bestand gesondert belegt werden.
- Digitale Literatur- und Bibliografiedatenbanken als weitere Kategorie erfassen.

Der Atlas soll mit wachsendem Forschungsstand fortlaufend korrigierbar sein.
