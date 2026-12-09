# KPI-Definitionen

Leitfrage: **Wie hängt die Lieferleistung mit der Kundenzufriedenheit zusammen, und wo (Regionen, Kategorien, Verkäufer) sollte Olist ansetzen?**

Orientierung: HEART-Framework (Google). Genutzt werden drei Bereiche: **Task Success**, **Happiness** und **Retention**.
Engagement und Adoption fallen weg, weil der Datensatz keine Besuchs-, Klick- oder Funktionsdaten enthält.

Aufbau: Abschnitt 1–7 sind die Kern-KPIs. Abschnitt 8 beschreibt abgeleitete Kennzahlen, die im Dashboard zusätzlich genutzt werden, um konkrete Fragen zu beantworten (Vergleiche, Anteile, Schwellen).

Datengrundlage: `data/processed/orders_clean.csv` (1 Zeile pro Bestellung) und `items_clean.csv` (1 Zeile pro Artikel), Bestellungen von Januar 2017 bis August 2018.

„Gelieferte Bestellungen“ heißt in diesem Dokument immer: `is_delivered = true`.

---

## Task Success: Lieferleistung

### 1. Verspätungsquote
- **Formel:** Anzahl `is_late = true` / Anzahl gelieferte Bestellungen
- **Basis:** `is_delivered = true` (Status `delivered` **und** Zustelldatum vorhanden, 96.203 Bestellungen)
- **Verspätet heißt:** Zustellung nach dem versprochenen Datum (Vergleich nur nach Tagen, Zustellung am versprochenen Tag = pünktlich)
- **Grund:** zeigt, wie oft Olist das Lieferversprechen nicht hält

### 2. Lieferzeit (Median)
- **Formel:** Median von `delivery_days` (Kauf → Zustellung, volle Tage)
- **Basis:** gelieferte Bestellungen
- **Grund:** Median statt Mittelwert, weil die Lieferzeit rechtsschief ist (einzelne Lieferungen über 100 Tage)

### 3. Verspätung, wenn verspätet (Median)
- **Formel:** Median von `delay_days` für `is_late = true`
- **Basis:** verspätete Bestellungen
- **Grund:** Die Quote sagt *wie oft*, diese Kennzahl sagt *wie stark* verspätet wird

---

## Happiness: Zufriedenheit

### 4. Durchschnittlicher Review-Score
- **Formel:** Mittelwert von `review_score` (1–5)
- **Basis:** gelieferte Bestellungen **mit** Review
- **Grund:** einfache, bekannte Kennzahl für Zufriedenheit

### 5. Anteil schlechter Bewertungen
- **Formel:** Anzahl `review_score` 1 oder 2 / Anzahl Bestellungen mit Review
- **Basis:** gelieferte Bestellungen mit Review
- **Grund:** Fast 60 % geben 5 Sterne, deshalb zeigt der Durchschnitt Probleme schlecht. 3 Sterne gilt als neutral und zählt nicht als schlecht.

**Hinweis zur Deutung:** Bei 4.960 gelieferten Bestellungen wurde das Review **vor** der Zustellung geschrieben (`review_before_delivery = true`), 4.748 davon waren verspätet. Bei diesen Kunden bewertet der Score vermutlich das Warten, nicht das Produkt. Die Fälle bleiben drin, werden aber bei der Interpretation berücksichtigt.

---

## Retention: Wiederkauf

### 6. Wiederkaufrate
- **Formel:** Anzahl Kunden mit Käufen an mindestens 2 verschiedenen Tagen / Anzahl aller Kunden
- **Kunde:** `customer_unique_id` (nicht `customer_id`, die ist pro Bestellung neu)
- **Basis:** nur gelieferte Bestellungen, denn eine stornierte Bestellung ist kein echter Kauf
- **Warum Kauftage statt Bestellungen:** Viele Kunden haben mehrere Bestellungen am selben Tag. Das ist meist ein Einkauf, der aufgeteilt wurde. Mit „mindestens 2 Bestellungen“ wären es 2.789 Wiederkäufer (3,0 %), mit „mindestens 2 Kauftagen“ 2.005 (2,2 %) von 93.096 Kunden.
- **Prüfung der Grenze:** Zwischen erstem und zweitem Kauftag liegen im Median 74 Tage, nur 108 Kunden kaufen innerhalb von 1–3 Tagen erneut (mögliche Nachbestellung). Mit einem Mindestabstand von 4 bzw. 8 Tagen liegt die Rate bei 2,0 % bzw. 1,9 %. Das Ergebnis hängt also kaum von der Grenze ab.
- **Grenze:** Kunden mit Kauf kurz vor Ende des Zeitraums (August 2018) hatten kaum Zeit für einen zweiten Kauf. Die Rate ist deshalb eher zu niedrig.
- **Rolle:** nur kurz und beschreibend
- **Nur in SQL** (`sql/03_analysis.sql`, Abfrage 8), **nicht im Dashboard:** Bei 2,2 % sind die Gruppen nach Region, Verkäufer oder Monat zu klein für einen sinnvollen Vergleich.

---

## Basis-Kennzahl

### 7. Anzahl Bestellungen
- **Formel:** Anzahl `order_id`
- **Basis:** je nach Auswertung alle oder nur gelieferte Bestellungen, immer dazuschreiben
- **Grund:** zeigt die Größe einer Gruppe und hilft, kleine Gruppen zu erkennen

---

## 8. Abgeleitete Kennzahlen im Dashboard

| Kennzahl | Formel | Basis | Seite | Measure |
|---|---|---|---|---|
| Score-Differenz | Review-Score pünktlich − Review-Score verspätet | gelieferte Bestellungen mit Review | 2 | `Score Differenz` |
| Anteil 4–5 Sterne | Anzahl Score 4 oder 5 / Anzahl mit Review | gelieferte Bestellungen mit Review | 2 | `Anteil 4-5 Sterne` |
| Sterne-Verteilung | Anteil je Stern (1–5), getrennt nach Lieferstatus bzw. Verspätungsgruppe | gelieferte Bestellungen mit Review | 2 | `Anteil Sterne`, `Anteil schlecht` |
| Anteil Fokus-Bundesstaaten | verspätete Bestellungen in RJ, BA, ES, CE / alle verspäteten | verspätete Bestellungen | 3 | `Anteil Fokus-Staaten` |
| Anteil Problem-Verkäufer | verspätete Bestellungen von Problem-Verkäufern / alle verspäteten | verspätete Bestellungen | 3 | `Anteil Problem-Verkaeufer` |
| Anteil nur 1–3 Tage verspätet | verspätete mit `delay_days` ≤ 3 / alle verspäteten | verspätete Bestellungen | 3 | `Anteil 1-3 Tage verspaetet` |

Die Anteile an allen Verspätungen zeigen, wie viel der Verspätungen auf eine Gruppe entfällt. Sie zeigen einen Zusammenhang, keine Ursache.

---

## Dimensionen

Die KPIs werden aufgeteilt nach:

| Dimension | Spalte | Tabelle |
|---|---|---|
| Monat | `order_purchase_timestamp` | orders_clean |
| Bundesstaat des Kunden | `customer_state` | orders_clean |
| Produktkategorie | `category` | items_clean |
| Verkäufer | `seller_id`, `seller_state` | items_clean |
| Pünktlich vs. verspätet | `is_late` | orders_clean |

Kategorie und Verkäufer kommen aus `items_clean`, weil eine Bestellung mehrere Kategorien oder Verkäufer haben kann. Hat eine Bestellung mehrere Verkäufer, bekommen alle denselben Score und dieselbe Verspätung.

---

## Regeln

- **Mindestgröße:** Verkäufer ab 30, Bundesstaaten ab 100 gelieferten Bestellungen (Measure `Verspaetungsquote (mind. 100)`). Beides sind Faustregeln, damit kleine Gruppen nicht nur durch Zufall auffallen.
- **Basis immer angeben:** Jede Zahl mit Basis nennen (z. B. „von 96.203 gelieferten Bestellungen“).
- **Zusammenhang, nicht Ursache:** Die KPIs zeigen, ob Lieferung und Zufriedenheit zusammenhängen. Sie beweisen nicht, dass die Verspätung die schlechte Bewertung verursacht.
- **Fokus-Bundesstaaten:** Bundesstaaten, die sowohl in den Top 10 nach Anzahl verspäteter Bestellungen als auch in den Top 10 nach Verspätungsquote liegen: RJ, BA, ES, CE.
- **Problem-Verkäufer:** mindestens 30 gelieferte Bestellungen und Verspätungsquote über 13,6 % (= doppelter Durchschnitt von 6,8 %). Das trifft auf 53 Verkäufer zu. Die Liste ist ein Hinweis zum Prüfen, kein Urteil: Bei kleinen Zahlen spielt Zufall mit, und die Ursache kann auch woanders liegen (z. B. Region oder Versanddienstleister).
- **Seite 3 (Handlungsfelder)** nutzt immer den gesamten Zeitraum, ohne Filter, damit die festen Gruppen (Fokus-Bundesstaaten, Problem-Verkäufer) zu den Zahlen passen.

---

## Welche Kennzahl auf welcher Seite?

| Seite | Frage | Kennzahlen |
|---|---|---|
| 1 Lieferperformance | Wie gut liefert Olist? | Anzahl Bestellungen, Verspätungsquote, Lieferzeit (Median), Verspätung wenn verspätet (Median) |
| 2 Lieferung & Zufriedenheit | Hängt die Zufriedenheit mit der Lieferung zusammen? | Review-Score, Anteil 1–2 Sterne, Anteil 4–5 Sterne, Score-Differenz, Sterne-Verteilung |
| 3 Handlungsfelder | Wo sollte Olist ansetzen? | Anzahl verspäteter Bestellungen, Anteil Fokus-Bundesstaaten, Anteil Problem-Verkäufer, Anteil nur 1–3 Tage verspätet |
