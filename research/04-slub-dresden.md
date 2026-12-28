# SLUB Dresden: Forschungsprojekte, Sammlungen und digitale Verfahren

**Recherchestand:** 27. Dezember 2026. **Status:** quellenkritische, erweiterbare Fallstudie, keine vollständige Institutioneninventur.

Die SLUB ist nicht mit einem einzelnen Vorhaben gleichzusetzen. Der Atlas unterscheidet Abteilungen,
Sammlungen, zeitlich abgegrenzte Projekte, technische Infrastruktur und Beteiligungen.
Die verknüpften YAML-Datensätze enthalten Belegschlüssel und Fundstellen; die SQL-Demo
übernimmt ausgewählte Aussagen. Die Personenangaben bezeichnen belegte Projektrollen
zu den jeweiligen Projektzeiten, nicht zwingend heutige Anstellungen.

## 1. Historische Musikquellen

### Schrank II (2008–2011) — Instrumentalmusik der Hofkapelle

Über 1.750 Quellen, darunter 19 Vivaldi-Autographe, wurden im DFG-Projekt erschlossen
und digital reproduziert. Das Verfahren umfasste elektronische RISM-Katalogisierung,
historisch Kallisto und manuell erstellte Verbundkatalogdatensätze in WinIBW.
Spezialkataloge für Kopisten und Wasserzeichen unterstützen Provenienzforschung.
Die zeitgenössische Projektmeldung nennt Katrin Bemmann und Steffen Voss als
wissenschaftliche Projektmitarbeiter sowie Karl Wilhelm Geck als Projektbetreuer.

- [YAML: Schrank II](../data/projects/schrank-ii.yaml)
- [Zeitgenössische Projektmeldung (2008), Mitteilungen](https://mf.journals.qucosa.de/mf/article/download/515/2644/2729#page=3)
- [RISM Deutschland, Dresden](https://de.rism.info/projects/laufende-arbeiten.html)
- [Nina Eichholz, Bibliotheksdienst 50(2), 2016, S. 210–225, insbesondere S. 219, 223](https://doi.org/10.1515/bd-2016-0023)

### Hofkirche und Königliche Privat-Musikaliensammlung (2013–2016)

Kirchenmusik und die überwiegend vokalen Bestände der königlichen Sammlung, darunter
Originalstimmen der h-Moll-Messe. Die SLUB berichtet über 1.700 RISM-Beschreibungen,
2.300 digitalisierte Musikalien (darunter 65 virtuell wiedervereinigte Handschriften
aus anderen Bibliotheken), 600 dokumentierte Schreiberhände und 1.200 Wasserzeichen.

Die technische Dokumentation von Nina Eichholz beschreibt Goobi als Workflowsoftware,
RISM/Kallisto, die automatisierte Zuordnung von MARC zu PICA, SWB-Identifikatoren
und eine Strukturierung anhand von Noten- und Textincipits. Abbildungen und
Metadaten gehen in die Langzeitarchivierung. Das ist digitale wissenschaftliche
Erschließung; daraus folgt keine vollständige MEI- oder OMR-Fassung sämtlicher Noten.

| Person | Im Projekt nachgewiesene Rolle |
|---|---|
| Nina Eichholz | Wissenschaftliche Erschließung, Publikation des Workflows |
| Roberto Scoccimarro | Wissenschaftliche Erschließung |
| Claudia Lubkoll | Wasserzeichenbestimmung |
| Sylvie Reinelt | Vorbereitung und Nachbereitung der Digitalisierung |
| Barbara Wiermann | Auf der Projektseite angegebene Ansprechpartnerin, Leitung Musik; nicht automatisch dem historischen Projektteam zugeordnet |

- [Projektseite, Beschreibung und Laufzeit](https://www.slub-dresden.de/ueber-uns/projekte/juengst-abgeschlossene-projekte/notenbestaende-dresdner-hofkirche)
- [Eichholz (2016), S. 212, 219–223](https://hofmusik.slub-dresden.de/fileadmin/groups/hofmusik/Artikel_Eichholz_Bibliotheksdienst_50__Heft_2_Febr.2016.pdf)
- [YAML: Hofkirche/KPMS](../data/projects/hofkirche-kpms.yaml)

### Dresdner Opernarchiv

Zwei getrennte Vorhaben: elektronische RISM-Katalogisierung (1993–1997, Ortrun Landmann)
und Dresdner Opernarchiv digital (SLUB: 2012–2014; Eichholz 2016, S. 211, Fn. 1: 2012–2015).
Die Abweichung ist nicht geklärt; im numerischen Endjahr orientiert sich der Atlas an der Projektseite.
Die letztere Projektseite nennt rund
1.200 Handschriften zu etwa 650 Opern aus 1765–1900 und 834.117 Scans. Ergänzt
wurden Katalogisate und Incipits. Bereitstellung in den Digitalen Sammlungen und
Weitergabe an Deutsche Digitale Bibliothek und Europeana. Weitere Mitarbeiter
der späteren Projektphase sind noch zu verifizieren.

- [Projektabschluss Dresdner Opernarchiv digital](https://www.slub-dresden.de/ueber-uns/projekte/juengst-abgeschlossene-projekte/dresdner-opernarchiv-digital)
- [Eichholz (2016), S. 211, Fußnote 1](https://doi.org/10.1515/bd-2016-0023)
- [YAML: Opernarchiv digital](../data/projects/dresdner-opernarchiv-digital.yaml)

### Musikwissenschaftliche Daten aus historischen Wirtschaftsbüchern

**Geschmacksbildung und Verlagspolitik / Musikverlagsdatenbank (MVDB)**: seit 2020
belegtes Gemeinschaftsprojekt von HMT Leipzig und SLUB. Erfasst Geschäftsdaten der
Verlage C. F. Peters, Friedrich Hofmeister und Rieter-Biedermann aus dem 19. und
frühen 20. Jahrhundert. Die Projektchronik beschreibt die Übertragung von
Plattennummern, Werk- und Personenangaben und Wirtschaftsdaten in strukturierte
Datensätze; GND-Verknüpfungen, anfängliche Excel-Erfassung, Datenbankmodell.
Die öffentliche API dokumentiert Elasticsearch-Abfragesyntax, Feldsuche und JSON.
Die zugrunde liegende Datenbank und Programmiersprache sind aus den geprüften
Quellen nicht sicher zu bestimmen.

Team SLUB: Barbara Wiermann (Leitung), Katrin Bicher (Koordination),
Matthias Schrinner (Programmierung Datenbank und Website, Visualisierung),
Marie von Lehsten, Claudia Lubkoll, Ines Pampel, Sylvie Reinelt und Nicole Waitz
(Normdatenarbeit). Team HMT: Christoph Hust (Leitung), Maximilian Rosenthal
(Gesamtkoordination), Christopher Klatt, Linda Deckbar, Svenja Rademacher,
Josias Schill und Elisabeth Posnjakow (Erfassung der Wirtschaftsdaten).

**Methodische Relevanz:** strukturierte, abfragbare historische Wirtschaftsdaten,
nicht lediglich Scans; für die Hofkapelle wäre eine vergleichbare Erfassung
von Besoldungs- und Rechnungsinformationen denkbar. Es handelt sich hier
jedoch um Verlagsbücher, nicht um Rechnungen des Dresdner Hofes.

- [HMT Forschung](https://www.hmt-leipzig.de/hochschule/wissenschaft/forschung)
- [Projektchronik](https://musikverlage.slub-dresden.de/)
- [Team](https://musikverlage.slub-dresden.de/team)
- [API-Dokumentation](https://musikverlage.slub-dresden.de/api)
- [YAML: MVDB](../data/projects/musikverlagsdatenbank.yaml)

### Weitere Musikforschung für die nächste Prüfrunde

- [Digitales Liszt Quellen- und Werkverzeichnis (LisztQWV)](https://www.slub-dresden.de/ueber-uns/projekte/erschliessung-und-digitalisierung/digitales-liszt-quellen-und-werkverzeichnis-lisztqwv): SLUB-Projektseite nennt 2022–2025 als Phase eines langfristig konzipierten Vorhabens, relationale Werkdarstellung und FAIR-Ziele. Konkrete Implementierung, Folgelaufzeiten und Team noch zu prüfen.
- Klaus Rettinghaus: [Comparison of MusicXML export capabilities of different scorewriters (2023)](https://doi.org/10.17613/5qq5-jn04). Forschungsbeitrag zu MusicXML/MEI-Kompatibilität; kein Beleg für eine MEI-Edition der Hofkapellenbestände.
- [Bibliotheksmagazin 2/2017, S. 27](https://www.bsb-muenchen.de/fileadmin/pdf/publikationen/bibliotheksmagazin/BM2017_2.pdf#page=27): beschreibt ein OMR-Prototypvorhaben im gemeinsamen Fachinformationsdienst, mit Anwendungsszenarien an der BSB. Nicht automatisch der SLUB oder einer Dresdner Sammlung zurechnen.

## 2. Handschriften, Briefe und historische Textdaten

### Herrschaft Vermessen — Digital History der Hofdiarien

Dr. Stefan Beckert, Forschungsstipendiat an der SLUB ab März 2024 (eigene Profilangabe
bis April 2025) und Fellow für Digital History an der TU Dresden. Forschungsgegenstand:
Hofdiarien Johann Georgs II. (reg. 1656–1680), darunter die Festlichkeiten und Musik
im Hofdiarium 1673 (Mscr.Dresd.K.117). Das institutionelle Profil bestätigt das
Vorhaben; das Ende des Gesamtprojekts ist nicht verifiziert.

| Forschungsdaten/Technologie | Belegstatus |
|---|---|
| 1665, Mscr.Dresd.K.80 | 10 Seiten Ground Truth, eScriptorium, manuelle Korrektur; DOI 10.5281/zenodo.14356190 |
| 1673, Mscr.Dresd.K.117 | 20 Seiten Ground Truth, Transkribus, eScriptorium, ALTO-XML, von der SLUB bereitgestellte Scans; keine Aussage über vollständige Digitalisierung oder eigene Scanarbeit des Projekts |
| TEI-Edition 1665 | Vom Datensatzautor als vollständige manuelle Transkription in TEI-XML beschrieben; direkter TEI-Datensatz-DOI noch zu verifizieren |
| TEI-Edition 1673 | Autor beschreibt Zeilensegmentierung, HTR-Finetuning, Claude 3.7 Sonnet zur Korrektur und TEI-Auszeichnung; manuelle Prüfung; keine durchgängig diplomatische Wiedergabe |
| Normdaten | Online-Edition und Normdatenerschließung im Stipendienbericht als Ziel beschrieben; keine pauschale RDF-Behauptung |
| XQuery | An der TU unterrichtet Beckert TEI-XML/XQuery; nicht ohne Projektbeleg dem Hofdiarien-Workflow zugeordnet |

- [TU Dresden, Forschungsprofil](https://tu-dresden.de/gsw/phil/ige/fnz/die-professur/beschaeftigte/stefan-beckert?set_language=de)
- [SLUB Stipendienbericht, 02.04.2024](https://blog.slub-dresden.de/en/slublog/2024/04/02/stipendien-2023)
- [Ground Truth 1665, DOI](https://doi.org/10.5281/zenodo.14356190)
- [Ground Truth 1673, Zenodo](https://zenodo.org/records/15303243)
- [Selbst dokumentierte Datenpublikationen und Workflow](https://iapp.academia.edu/StefanBeckert/Data%20Publications)
- [YAML: Herrschaft Vermessen](../data/projects/herrschaft-vermessen.yaml)

### August Wilhelm Schlegel: digitale Korrespondenz (KAWS), 2012–2021

Über 5.000 Briefe als digitaler Volltext, meist mit Bildern. TEI-XML ist nach
der offiziellen Beschreibung sowohl pro Brief als auch für das Korpus zugänglich;
GND-Verknüpfungen und facettierte Recherche. Projektleitungen: Thomas Bürger
(SLUB), Jochen Strobel (Marburg), Thomas Burch (Trier). Das TCDH nennt Claudia
Bamberg und Radoslav Petkov als seine Ansprechpartner. Neue Transkriptionen
und nachgenutzte gedruckte Editionen sind zu unterscheiden. Keine ungesicherte
Behauptung zu HTR, OCR oder spezifischer Datenbanksoftware.

- [SLUB-Projektbeschreibung](https://www.slub-dresden.de/ueber-uns/projekte/infrastruktur-und-softwareentwicklung/edition-schlegel-1)
- [TCDH Projektteam und Laufzeit](https://tcdh.uni-trier.de/de/projekt/digitalisierung-und-elektronische-edition-der-korrespondenz-august-wilhelm-schlegels-kaws?page=0)
- [Universität Mainz: Vorgängerprojekt KAWS, Ergebnisse](https://korrespondenzen-fruehromantik.uni-mainz.de/)
- [YAML: Schlegel-Korrespondenz](../data/projects/schlegel-correspondence.yaml)

### Moravian Knowledge Network — Herrnhutische Wissensarchive

Kooperation SLUB TextLab und TU Dresden mit weiteren Einrichtungen. Historische
Gemein-Nachrichten in Kurrentschrift: menschliche Transkriptionen und
Trainingsdaten für automatische Texterkennung; wissenschaftliche Publikation
beschreibt Juan Garcés als Verantwortlichen für XML-Erstellung und die
Zusammenarbeit mit Prof. Alexander Lasch. Keine Annahme eines bestimmten
HTR-Programms oder eines bereits vollständigen, semantisch annotierten Korpus.
Im Atlas ist HTR-Nutzung belegt, die Erschließungsform „Erkannt“ steht für diesen
belegten Trainingsstand auf „In Arbeit“.
Digital Herrnhut (virTUos) ist eine damit verbundene, aber eigene Initiative.

- [SLUB, Erschließung der Herrnhutischen Wissensarchive](https://www.slub-dresden.de/forschen/digital-humanities/erschliessung-der-herrnhutischen-wissensarchive)
- [Projektmanagement und Digital Humanities (2024), S. 102–103](https://www.ssoar.info/ssoar/bitstream/handle/document/94812/ssoar-2024-cremer_et_al-Projektmanagement_und_Digital_Humanities_Zur.pdf#page=104)
- [TU Dresden, Digital Herrnhut](https://tu-dresden.de/bereichsuebergreifendes/virtuos/einzelvorhaben/digitalherrnhut)
- [YAML: Moravian Knowledge Network](../data/projects/moravian-knowledge-network.yaml)

### Mittelalterliche und neuzeitliche Handschriften

- [Deutschsprachige und niederländische mittelalterliche Handschriften (2008–2015)](https://www.slub-dresden.de/ueber-uns/projekte/erschliessung-und-digitalisierung/tiefenerschliessung-und-digitalisierung-der-deutschsprachigen-mittelalterlichen-handschriften-der-slub-1):
  Kooperation UB Leipzig (165 Handschriften, darunter Fragmente), wissenschaftliche
  Erschließung mit Manuscriptum XML als dokumentierter Ansatz, Digitalisierung
  in Dresden, Präsentation in Manuscripta Mediaevalia und SLUB-System.
  Die technische Umsetzung ist noch anhand konkreter Datensätze zu prüfen.
- [Neuzeitliche lateinische Handschriften](https://www.slub-dresden.de/ueber-uns/projekte/erschliessung-und-digitalisierung/digitalisierung-und-erschliessung-der-neuzeitlichen-lateinischen-handschriften):
  eigenes Digitalisierungsprojekt; genaue Resultate, OCR/HTR und Team noch differenziert prüfen.
- [Handschriften, Alte Drucke, Landeskunde — Ansprechpartner](https://www.slub-dresden.de/ueber-uns/kontakte-und-ansprechpersonen/handschriften-alte-drucke-landeskunde):
  Jana Kocourek (Abteilungsleitung). Kontakt- und Projektrollen separat speichern.

## 3. Weitere Zweige und gemeinsame Infrastruktur (Rechercheübersicht)

| Bereich | Nachweis bzw. Prüfaufgabe |
|---|---|
| Historische Drucke und Zeitungen | Digitalisierung und Texterkennung (OCR) als einschlägiger Ansatz; OCR-Abdeckung einzelner Kollektionen und verwendete Engines prüfen. [SLUB-Ausstellung, S. 4](https://www.slub-dresden.de/fileadmin/groups/slubsite/Ueber_uns/Bilder_Ausstellungen/Stunde_Null/Ausstellung_Stunde_Null_1.pdf#page=4) |
| Deutsche Fotothek | Bild- und Fotometadaten, beispielhaft GND und IIIF-Manifest. Das belegt standardisierte Bildzugänge, nicht Erkennung von Bildinhalten. [Beispieldatensatz](https://www.deutschefotothek.de/documents/obj/71551116) |
| Karten und Pläne | Digitale Kartenbestände in der Fotothek; Georeferenzierung pro Vorhaben separat prüfen. [Beispieldatensatz](https://www.deutschefotothek.de/documents/obj/70302453) |
| Audiovisuelles Erbe | SAVE seit 2019: digitale Sicherung und Bereitstellung von Film-, Video- und Tonmaterial mit Filmverband Sachsen. Audio-Digitalisierung nicht mit automatischer Musiktranskription gleichsetzen. [SAVE](https://www.slub-dresden.de/entdecken/audiovisuelles-erbe/save-sicherung-des-audio-visuellen-erbes-in-sachsen) |
| Landesdigitalisierung | Sachsen.digital und Landesdigitalisierungsprogramm umfassen Bestände verschiedener Einrichtungen. Regionale Zeitungen, Handschriften, rare Drucke, Fotografien, Stoffmusterbücher und Personenstands-/Studierendenunterlagen sind auch für 2027/28 als Arbeitsfelder genannt, nicht als vollständig digitalisierte Bestände. [SLUB, 22.12.2026](https://blog.slub-dresden.de/beitrag/2026/12/22/digitalisierung-des-kulturellen-erbes-in-sachsen-kann-fortgefuehrt-werden-finanzierung-im-doppelhaushalt-2027-2028-gesichert) |
| Forschungssoftware | Kooperatives Entwicklungsprojekt für Kitodo.Production, ein Workflowmanagement-System, nicht OCR/HTR selbst. Kitodo.Presentation dient der Anzeige. [SLUB Projektbeschreibung](https://www.slub-dresden.de/en/ueber-uns/projekte/juengst-abgeschlossene-projekte/kooperative-weiterentwicklung-der-quelloffenen-digitalisierungssoftware-kitodoproduction) |
| Langzeitarchivierung | TIFF, Strukturmetadaten und optional erzeugte OCR-Volltexte sind in den Archivierungsvorgaben für retrodigitalisierte Monografien beschrieben. Die Vorgabe belegt nicht, dass alle Sammlungen OCR besitzen. [SLUBArchiv.digital Handreichung](https://slubarchiv.slub-dresden.de/fileadmin/groups/slubsite/slubarchiv/SLUBArchiv_Handreichung_RetroMonografie_v1.4.2.pdf) |

Institutionelle Ansprechpartner: [Bestandsentwicklung](https://www.slub-dresden.de/ueber-uns/kontakte-und-ansprechpersonen/bestandsentwicklung)
(Annika-Valeska Walzel, Koordination Landesdigitalisierung);
[Wissensbar / Forschungsberatung](https://www.slub-dresden.de/forschen/beratung-und-kurse/beratung-in-der-wissensbar/thema/38)
(Kay-Michael Würzner, maschinelles Lernen und Sprachverarbeitung; Juan Garcés,
Digital Humanities). Rollen nach institutionellen Profilen, nicht als Behauptung
über Mitarbeit an sämtlichen Projekten.

## 4. Hofrechnungen: SLUB und Sächsisches Staatsarchiv unterscheiden

Die bei der MVDB verarbeiteten Geschäftsbücher beziehen sich auf Musikverlage,
nicht auf die Hofkapelle. Für Rechnungsquellen der Dresdner Hofhaltung ist das
Sächsische Staatsarchiv, Hauptstaatsarchiv Dresden, ein eigener Recherchepartner.
Ein konkret nachgewiesenes Findbuchobjekt ist Bestand **10010 Hausmarschallamt,
Nr. 360**, Etatzahlungen 1891–1905, einschließlich Angaben zu Kapellausgaben.
[Archivnachweis mit Digitalisat-Reiter](https://www.archiv.sachsen.de/archiv/bestand.jsp?guid=854de320-1806-4175-9c52-7224b1ddb095).
Das ist ein späteres Beispiel, kein Nachweis für die vollständige Digitalisierung
barocker Hofrechnungen. Zu prüfen sind frühneuzeitliche Bestände, Signaturen,
Digitalisatverfügbarkeit, Transkriptionsgrad und Projektverantwortliche.
Die Hofdiarien sind wiederum eine eigene Gattung.

## 5. Datenmodell und wissenschaftliche Aussagegrenzen

- Die Digitalisierung eines Bildes, strukturierte bibliografische Metadaten,
  maschinenlesbare Quelleninhalte und semantische Datenmodelle sind unterschiedliche
  Eigenschaften, keine zwingend lineare Reifegradskala.
- RISM-Notenincipits sind keine komplette digitale Partitur; TEI-Edition ist kein
  Beweis automatischer Handschriftenerkennung; API/JSON und GND sind kein
  automatischer Nachweis für RDF/Linked Data.
- GND als Normdatenstandard und XML als Format werden als Technologien gespeichert;
  die genaue Rolle der Personen wird mit Belegen verknüpft. Für Zuordnungen
  einzelner Personen zu einzelnen Technologien wäre langfristig eine eigene,
  evidenzbasierte Relation sinnvoll.
- Die Projektbelege bezeichnen dokumentierte Arbeitsabläufe und ausgewählte
  Ergebnisse. Unbekannte Projektlaufzeiten und nicht nachgewiesene Technologien
  bleiben offen. Historische Software wird nicht als heutige Installation ausgegeben.
- Die sechs neuen Projekte sowie die Ergänzungen zu Schrank II sind als
  quellenbezogene Pilotdatensätze in YAML und SQL aufbereitet. Weitere
  institutionelle Beispiele oben sind Recherchekandidaten, noch nicht als
  Projektzeilen importiert.
