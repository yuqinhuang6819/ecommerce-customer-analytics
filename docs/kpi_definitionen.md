# KPI-Definitionen

Leitfrage: **Wie hängt die Lieferleistung mit der Kundenzufriedenheit zusammen, und wo (Regionen, Kategorien, Verkäufer) sollte Olist ansetzen?**

Orientierung: HEART-Framework (Google). Genutzt werden drei Bereiche: **Task Success**, **Happiness** und **Retention**.
Engagement und Adoption fallen weg, weil der Datensatz keine Besuchs-, Klick- oder Funktionsdaten enthält.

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

---

## Basis-Kennzahl

### 7. Anzahl Bestellungen
- **Formel:** Anzahl `order_id`
- **Basis:** je nach Auswertung alle oder nur gelieferte Bestellungen, immer dazuschreiben
- **Grund:** zeigt die Größe einer Gruppe und hilft, kleine Gruppen zu erkennen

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

- **Mindestgröße:** Verkäufer werden erst ab **30 gelieferten Bestellungen** verglichen. Bei kleinen Gruppen ist eine Quote vor allem Zufall.
- **Basis immer angeben:** Jede Zahl mit Basis nennen (z. B. „von 96.203 gelieferten Bestellungen“).
- **Zusammenhang, nicht Ursache:** Die KPIs zeigen, ob Lieferung und Zufriedenheit zusammenhängen. Sie beweisen nicht, dass die Verspätung die schlechte Bewertung verursacht.
