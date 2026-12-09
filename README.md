# E-Commerce Customer Experience Analytics

Analyse von rund 96.000 gelieferten Bestellungen des brasilianischen Online-Marktplatzes Olist: Wie gut ist die Lieferung, wie hängt sie mit der Kundenzufriedenheit zusammen, und wo sollte Olist ansetzen?

**Tools:** Python (pandas) · SQL (PostgreSQL) · Power BI (DAX)

## Fragestellung

**Wie hängt die Lieferleistung mit der Kundenzufriedenheit zusammen, und wo (Regionen, Kategorien, Verkäufer) sollte Olist ansetzen?**

## Wichtigste Ergebnisse

- **6,8 %** der 96.203 gelieferten Bestellungen kamen zu spät (6.531 Bestellungen).
- Pünktliche Bestellungen erhalten im Durchschnitt **4,29 Sterne**, verspätete nur **2,27 Sterne**.
- Schon **1–3 Tage** Verspätung gehen mit **32,1 %** schlechten Bewertungen (1–2 Sterne) einher.
- Vier Bundesstaaten (**RJ, BA, ES, CE**) sind für **34,9 %** aller Verspätungen verantwortlich.
- **53 Verkäufer** mit doppelter Verspätungsquote sind für **11,2 %** aller Verspätungen verantwortlich.
- Produktkategorien zeigen **keine auffälligen** Verspätungsquoten.

## Dashboard

Interaktives Power-BI-Dashboard mit drei Seiten. Es folgt einer Geschichte: Wie gut liefert Olist? → Wie hängt das mit den Bewertungen zusammen? → Wo sollte Olist ansetzen?

**Seite 1 – Lieferperformance:** Wie pünktlich und wie schnell wird geliefert?

![Seite 1 – Lieferperformance](reports/screenshots/seite1_lieferperformance.png)

**Seite 2 – Lieferung & Zufriedenheit:** Wie hängen Verspätungen und Bewertungen zusammen?

![Seite 2 – Lieferung & Zufriedenheit](reports/screenshots/seite2_lieferung_zufriedenheit.png)

**Seite 3 – Handlungsfelder:** Wo sollte Olist ansetzen? (Analysebasis: Gesamtzeitraum)

![Seite 3 – Handlungsfelder](reports/screenshots/seite3_handlungsfelder.png)

## Handlungsempfehlungen

1. **Fokus-Bundesstaaten priorisieren:** RJ, BA, ES und CE sind für 34,9 % aller Verspätungen verantwortlich.
2. **Problem-Verkäufer ansprechen:** 53 Verkäufer mit doppelter Verspätungsquote sind für 11,2 % aller Verspätungen verantwortlich, obwohl sie nur 4,5 % der Lieferungen abwickeln.
3. **Früh informieren:** Schon 1–3 Tage Verspätung gehen mit 32,1 % schlechten Bewertungen (1–2 Sterne) einher. Kunden proaktiv benachrichtigen.

**Fazit:** Verspätungen konzentrieren sich auf wenige Regionen und Verkäufer, nicht auf bestimmte Produktkategorien. Dort lohnt sich ein gezielter Eingriff.

## Daten

- Quelle: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), 9 CSV-Dateien, rund 99.000 Bestellungen
- Lizenz: CC BY-NC-SA 4.0. Die Daten sind **nicht** im Repository und müssen selbst heruntergeladen werden.
- Analysezeitraum: Januar 2017 bis August 2018
- Kartengrundlage: `brazil-states.geojson` aus dem Open-Source-Projekt click_that_hood (Code for America), vereinfacht und als TopoJSON gespeichert
- Basis der meisten Kennzahlen: 96.203 gelieferte Bestellungen

## Vorgehen

1. **Datenerkundung** mit Python (pandas): Struktur, fehlende Werte, Duplikate (`notebooks/01_data_exploration.ipynb`)
2. **Datenbereinigung** (Data Cleaning): Zeitraum, Plausibilität, ein Review pro Bestellung, Lieferkennzahlen berechnen (`notebooks/02_data_cleaning.ipynb`)
3. **SQL-Analyse** in PostgreSQL: Tabellen anlegen, Daten laden, 8 Analyseabfragen nach Lieferstatus, Bundesstaat, Monat, Kategorie und Verkäufer (`sql/`)
4. **Dashboard** in Power BI: Datenmodell, DAX-Measures, drei Seiten (`powerbi/`)

## KPIs

Die Auswahl ist an das HEART-Framework angelehnt (Task Success, Happiness, Retention).

| Bereich | KPI |
|---|---|
| Lieferung (Task Success) | Verspätungsquote, Lieferzeit (Median), Verspätung wenn verspätet (Median) |
| Zufriedenheit (Happiness) | Review-Score (Durchschnitt), Anteil 1–2 Sterne |
| Wiederkauf (Retention) | Wiederkaufrate (nur SQL) |

Alle Definitionen, Regeln und abgeleiteten Kennzahlen: [`docs/kpi_definitionen.md`](docs/kpi_definitionen.md)

## Grenzen der Analyse

1. **Zusammenhang, keine Ursache:** Die Daten zeigen einen Zusammenhang zwischen Lieferverzögerungen und schlechteren Bewertungen. Ein kausaler Zusammenhang lässt sich daraus nicht ableiten. Region, Produktkategorie und Verkäufer wurden einzeln betrachtet, aber nicht gleichzeitig kontrolliert.
2. **Definition von Verspätung:** Eine Lieferung gilt als verspätet, wenn sie nach dem geschätzten Lieferdatum eintrifft. Die geschätzte Lieferzeit liegt im Median bei 24 Tagen, die tatsächliche bei 10 Tagen. Die Verspätungsquote hängt daher auch von der Genauigkeit der Schätzung ab.
3. **Bewertungen vor der Zustellung:** 4.960 Bewertungen wurden vor der tatsächlichen Zustellung abgegeben, davon 4.748 bei verspäteten Bestellungen. Diese Bewertungen spiegeln daher eher die Wartezeit wider als das Produkt.
4. **Review-Score als Maß für Zufriedenheit:** Fast alle gelieferten Bestellungen haben eine Bewertung (95.560 von 96.203). Der Score bewertet aber Produkt, Verkäufer und Lieferung zusammen, nicht nur die Lieferung.
5. **Fehlende Informationen:** Es fehlen Angaben zu Versanddienstleistern und zu konkreten Ursachen von Verzögerungen. Die Ursachen lassen sich daher nicht eindeutig bestimmen.
6. **Kleine Gruppen:** Für Vergleiche gelten Mindestfallzahlen von 30 (Verkäufer) bzw. 100 (Bundesstaaten) Bestellungen. Diese Schwellen sind pragmatische Richtwerte. Auffällige Verkäufer sollten genauer geprüft werden und sind nicht automatisch als problematisch einzustufen.
7. **Wiederkauf nur in der SQL-Analyse:** Nur 2,2 % der Kunden haben an mindestens zwei Tagen gekauft. Aufgeteilt nach Region, Verkäufer oder Monat wären die Gruppen zu klein für belastbare Vergleiche. Deshalb steht die Wiederkaufrate nur in `sql/03_analysis.sql` und nicht im Dashboard. Da die Daten im August 2018 enden, ist die Rate eher zu niedrig.

## Projektstruktur

```
ecommerce-customer-analytics/
├── data/                  # nicht im Repository (raw = Kaggle, processed = bereinigt)
├── docs/                  # KPI-Definitionen
├── notebooks/             # Datenerkundung und Datenbereinigung (Python)
├── sql/                   # PostgreSQL: Tabellen, Import, Analyse
├── powerbi/               # Power-BI-Projekt (PBIP) und Design-Dateien
├── reports/screenshots/   # Dashboard-Screenshots
└── requirements.txt
```

## Reproduzieren

1. Python-Umgebung: `python -m venv .venv` → aktivieren → `pip install -r requirements.txt`
2. Kaggle-Daten herunterladen und in `data/raw/` speichern
3. Notebooks `01` und `02` im Ordner `notebooks/` ausführen → `data/processed/`
4. PostgreSQL: Datenbank `olist` anlegen, dann aus dem Projektordner:
   `psql -U postgres -d olist -f sql/01_create_tables.sql` · `02_load_data.sql` · `03_analysis.sql`
5. Power BI Desktop: `powerbi/olist_dashboard.pbip` öffnen (Datenquelle: PostgreSQL, `localhost`, Datenbank `olist`) → **Refresh**.
