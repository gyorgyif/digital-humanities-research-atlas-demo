# Digital Humanities – globale Perspektiven

Stand: 27. Dezember 2026 · ergänzende öffentliche Arbeitsfassung

Erweiterung des [Forschungsatlas Digital Musicology](01-forschungsatlas.md).
Der Schwerpunkt liegt auf digitalen geisteswissenschaftlichen Verfahren
für verschiedene Schriftsysteme, musikbezogene Repräsentationen, historische
Personendatenbanken und semantische Erschließung. Die Türkei wird als
transkontinentaler Forschungsraum aufgenommen; die Herkunft der untersuchten
Quellen und die Länder der beteiligten Institutionen sind getrennt zu erfassen.

Die folgenden **30 Recherchekandidaten** sind eine strukturierte
Zusammenfassung bisheriger Arbeitsnotizen, keine vollständige oder
erneut einzeln verifizierte Forschungsübersicht. Insbesondere technische
Details, Personenrollen, institutionelle Beteiligungen, Zahlen, Laufzeiten
und Publikationsdaten sind vor einer relationalen Übernahme anhand der
Originalquellen zu überprüfen. Die Links sind Navigations- und Rechercheeinstiege.
Prüfstichworte benennen mögliche Untersuchungsfelder, nicht bereits feststehende
Methodennutzungen.

## Türkei

| Recherchekandidat | Arbeitsnotiz zum Gegenstand / Umfeld | Technische Prüfstichworte |
|---|---|---|
| scriptott | Historische osmanische Schriftstile | HTR, Kraken, Trainingsdaten, Methodenentwicklung |
| OSPA SuryaOCR | Gescannte historische Dokumente | OCR, Python, Docker, CUDA; Integration bestehender Modelle |
| Etykette | Wissenschaftliche Transkription und Edition | TEI, IIIF, XML, Linked Data, Software |
| Tetebbu | Historische Textkorpora | NLP, Topic Modeling, RAG, NER |
| OSPA Prosopographical Network | Historische Personennetzwerke | Flask, React, Neo4j, R, Dublettenerkennung und Netzwerkanalyse |
| OSPA Etymology | Sprachliche Herkunft von Wörtern | Neuronale Netze, REST API |
| CISA | Historische Beziehungen in Texten | NLP, Sentiment Analysis |
| Digital Ottoman Corpora | Osmanische historische Texte | HTR, MT, DE, Textanalyse; Eigenentwicklung im Detail prüfen |
| SymbTr | Türkische Makam-Musik | Symbolische Notendaten, MusicXML, MIDI, Text; mikrotonale Repräsentation; OMR-Nutzung gesondert prüfen |
| CompMusic – Ottoman-Turkish Makam | Traditionelle Musik, Tonaufnahmen und Noten | MIR, Audio-Noten-Synchronisierung, Algorithmen, Software; OMR-Nutzung gesondert prüfen |
| Corpus Musicae Ottomanicae (CMO) | Osmanische Kunstmusik des 19. Jh., Hampartsum und europäische Notation | MEI, digitale kritische Edition, Quellenkataloge; OMR-Nutzung gesondert prüfen |

Rechercheeinstiege: [IZTECH](https://dbb.iyte.edu.tr/en/) · [Digital Ottoman Corpora](https://www.digitalottomancorpora.org/) · [SymbTr](https://github.com/MTG/SymbTr) · [CompMusic](https://compmusic.upf.edu/datasets) · [CMO](https://www.uni-muenster.de/CMO-Edition/muenster/muenster.html)

Weitere Einstiege, am 28. Dezember 2026 über die IZTECH-Projektübersicht ergänzt: [OSPA SuryaOCR](https://github.com/iytedbb/OSPA-SuryaOCR) · [Etykette](https://dbb.iyte.edu.tr/etykette) · [Tetebbu](https://dbb.iyte.edu.tr/tetebbu) · [OSPA Prosopographical Network](https://github.com/iytedbb/ospa-prosopographical-network-docker) · [OSPA Etymology](https://ospa.iyte.edu.tr/etimoloji) · [CISA-Modell](https://huggingface.co/dbbiyte/CISA-BERTurk-sentiment)

## Japan

| Recherchekandidat | Arbeitsnotiz zum Gegenstand / Umfeld | Technische Prüfstichworte |
|---|---|---|
| Pre-Modern Japanese Text Dataset | Historische japanische Bücher | DIG, offene Forschungsdaten |
| Kuzushiji Dataset | Historische japanische Schriftzeichen | Annotierte Trainingsdaten |
| KuroNet (2019) | Historische Schriftzeichen | OCR/HTR, Deep Learning, Residual U-Net |
| Miwo (2021) | Schrifterkennung per Smartphone | Eigene Anwendung, KI |
| RURI (2022) | Weiterentwickeltes Erkennungsmodell | ML, Object Detection |

Rechercheeinstiege: [CODH](https://codh.rois.ac.jp/about/index.html.en) · [Miwo](https://codh.rois.ac.jp/miwo/index.html.en)

Weitere Einstiege, am 28. Dezember 2026 über CODH ergänzt: [Pre-Modern Japanese Text Dataset](https://codh.rois.ac.jp/pmjt/) · [Kuzushiji Dataset](https://codh.rois.ac.jp/char-shape/) · [KuroNet](https://codh.rois.ac.jp/kuronet/)

## China und internationale Kooperation

| Recherchekandidat | Arbeitsnotiz zum Gegenstand / Umfeld | Technische Prüfstichworte |
|---|---|---|
| China Biographical Database (CBDB) | Harvard, Peking University, Academia Sinica; Robert M. Hartwell, Peter K. Bol | Relationale DB, Prosopografie, GIS, Netzwerkanalyse; NLP/NER und Suchsoftware im Projektumfeld |
| CBDB-Suchsystem | Peking University; Wang Jun, Chen Nuo, Bian Enhua, Liu Junjie | Eigene Open-Source-Suchsoftware |
| China Historical GIS | Harvard/Fudan University | Historische Geografie, GIS, Datenmodellierung |
| CompMusic – Jingju | Internationales Projekt zur Peking-Oper | MN, MusicXML, Web Scraping, NLP, MIR |

Rechercheeinstiege: [CBDB](https://cbdb.hsites.harvard.edu/) · [Peking University – CBDB](https://pkudh.org/en/project/cbdb/) · [CompMusic](https://compmusic.upf.edu/datasets)

## Taiwan

| Recherchekandidat | Arbeitsnotiz zum Gegenstand / Umfeld | Technische Prüfstichworte |
|---|---|---|
| Academia Sinica – Center for Digital Cultures | Digitale Kultur- und Textressourcen | Textauszeichnung, Korpusvergleich, NLP, GIS, Forschungsdatenbanken |

Rechercheeinstiege: [Center for Digital Cultures](https://www.ascdc.sinica.edu.tw/en/resources.jsp)

## Indien

| Recherchekandidat | Arbeitsnotiz zum Gegenstand / Umfeld | Technische Prüfstichworte |
|---|---|---|
| CompMusic – Carnatic | Traditionelle südindische Musik | Kulturspezifische MIR-Methoden, Raga, Rhythmus, Intonation, Annotierung |
| CompMusic – Hindustani | Traditionelle nordindische Musik | Audio/Noten/Metadaten, ML, melodische Ähnlichkeit, manuelle Kodierung |

Rechercheeinstiege: [CompMusic-Datensätze](https://compmusic.upf.edu/datasets)

## Singapur

| Recherchekandidat | Arbeitsnotiz zum Gegenstand / Umfeld | Technische Prüfstichworte |
|---|---|---|
| National University of Singapore – Chinese Southeast Asia Collection | Historische Text- und Sammlungsmaterialien | Digitalisierung, Bereitstellung, Volltexterschließung |
| NUS – Texts, Heritage and Culture | Mehrsprachige Kulturerbe- und Textkorpora | NLP, multimodale Analyse, historische Netzwerke |

Rechercheeinstiege: [NUS – Texts, Heritage and Culture](https://cssh.nus.edu.sg/texts-heritage-and-culture/)

## Südkorea

| Recherchekandidat | Arbeitsnotiz zum Gegenstand / Umfeld | Technische Prüfstichworte |
|---|---|---|
| Munkwa Project, Edward Wagner (Harvard) | 1967–2001 | Historische Beamtenbiografien, DB |
| Annalen der Joseon-Dynastie, Kim Hyeon / National Institute of Korean History | 1995/2005 | Digitalisierung koreanischer Übersetzungen, Online-Zugang |
| Institute for the Translation of Korean Classics / Systran | 2017–2018 | Neuronale Übersetzung historischer Texte |
| Korea University, Forschungsansätze | 2026 | Semantische Suche, NER, Rekonstruktion beschädigter Texte; konkrete Projekte noch identifizieren |
| Classical Chinese Text Interpreter (CCTI) | 2026 | LLM-APIs, XML, Ontologien, DB, Wiki, wissenschaftliche Validierung und kollaborative Lehre |

Rechercheeinstiege: [Annalen der Joseon-Dynastie](https://sillok.history.go.kr/) · [CCTI-Publikation](https://www.accesson.kr/kjdh/v.3/2/1/60435?view=pubreader)

## Bereits erfasster Pilotfall: scriptott

Die offizielle [IZTECH-Projektübersicht](https://dbb.iyte.edu.tr/en/) führt
scriptott als aktives Vorhaben zur Handschriftenerkennung osmanischer Texte.
Die [Projektplattform](https://dbb.iyte.edu.tr/scriptott/) beschreibt die
gemeinschaftliche zeilenbezogene Transkription und Erstellung von Trainingsdaten.
Die Projektübersicht nennt Kraken zur Segmentierung und acht Schriftstile.

Der erste [YAML-Datensatz](../data/projects/scriptott.yaml) enthält die
Quellenkürzel und Fundstellen. Die SQL-Demo bildet HTR als dokumentierten
Forschungsansatz ab, nicht den Nachweis, dass vollständige trainierte Modelle
für alle Schriftstile bereits vorliegen.

## Vergleichende Prüffragen

- **Historische Schrift:** Welchen Einfluss haben Schriftstil, Sprache,
  Orthografie und Qualität der Digitalisate auf Annotation, Training und
  Texterkennung? Welche Datensätze, Modelle und Fehlermaße werden publiziert?
- **Notationssysteme:** Wie werden mikrotonale, historische oder kulturspezifische
  Notations- und Musiksysteme modelliert? Welche Daten sind manuell kodiert?
- **Prosopografie:** Wie lassen sich Lebensläufe, Ämter, Orte und Beziehungen
  historischer Personen anhand unterschiedlicher Quellen erfassen, zeitlich
  einordnen und semantisch vernetzen?
- **Semantische Erschließung:** Wo werden strukturierte Repräsentationen,
  Entitätenerkennung, verknüpfte Daten und Retrieval-Verfahren eingesetzt?
  Was ist tatsächlich validiert?
- **Forschungssoftware:** Welche Forschungsgruppen wenden bestehende Software
  an, integrieren Komponenten oder entwickeln eigene Anwendungen und
  Algorithmen? Welche technischen Verantwortlichkeiten sind belegt?
- **Zugang und Nachnutzung:** Welche Datenversionen, Lizenzen, APIs, Repositorien
  und wissenschaftlichen Publikationen können nachvollzogen werden?

## Weitere regionale Recherche

Japan, China und Korea vertieft auf historische Musiktraktate, Notationen und
Musikbiografien untersuchen. Mittel- und Zentralasien, Nahost, weitere
südostasiatische Länder, Afrika, Lateinamerika sowie Ozeanien sind noch
systematisch zu ergänzen. Multinationale Projekte werden im Datenmodell über
mehrere Institutionen abgebildet und nicht ausschließlich einem Land zugeschrieben.
