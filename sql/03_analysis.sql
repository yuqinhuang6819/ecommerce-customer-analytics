-- Analyse: Lieferung und Zufriedenheit
-- Ausführen: psql -U postgres -d olist -P pager=off -f sql/03_analysis.sql (oder in VS Code / pgAdmin)

-- 1. KPI-Übersicht (Basis: gelieferte Bestellungen)
SELECT
    COUNT(*) AS geliefert, -- wie viele gelieferte Bestellungen
    ROUND(100.0 * AVG(is_late::int), 1) AS verspaetungsquote_pct, -- Verspätungsquote in Prozent (100.0 statt 100: Kommazahl erzwingen)
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delivery_days) AS median_lieferzeit,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delay_days) FILTER (WHERE is_late) AS median_verspaetung_wenn_spaet,
    ROUND(AVG(review_score), 2) AS avg_score,
    ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS anteil_schlecht_pct
FROM orders_clean
WHERE is_delivered;

-- 2. Pünktlich vs. verspätet
SELECT
    CASE WHEN is_late THEN 'verspätet' ELSE 'pünktlich' END AS lieferung,
    COUNT(*) AS bestellungen,
    ROUND(AVG(review_score), 2) AS avg_score,
    ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS anteil_schlecht_pct,
    COUNT(*) FILTER (WHERE review_before_delivery) AS review_vor_zustellung
FROM orders_clean
WHERE is_delivered AND review_score IS NOT NULL
GROUP BY is_late
ORDER BY is_late;

-- 3. Je später, desto schlechter? (delay_days <= 0 = pünktlich)
SELECT
    CASE
        WHEN delay_days <= -8 THEN '1) mehr als 7 Tage früher'
        WHEN delay_days <= 0 THEN '2) 0-7 Tage früher'
        WHEN delay_days <= 3 THEN '3) 1-3 Tage zu spät'
        WHEN delay_days <= 7 THEN '4) 4-7 Tage zu spät'
        WHEN delay_days <= 14 THEN '5) 8-14 Tage zu spät'
        ELSE '6) mehr als 14 Tage zu spät'
    END AS verspaetung,
    COUNT(*) AS bestellungen,
    ROUND(AVG(review_score), 2) AS avg_score,
    ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS anteil_schlecht_pct
FROM orders_clean
WHERE is_delivered AND review_score IS NOT NULL
GROUP BY 1
ORDER BY 1;

-- 4. Nach Bundesstaat des Kunden
SELECT
    customer_state,
    COUNT(*) AS bestellungen,
    COUNT(*) FILTER (WHERE is_late) AS verspaetet,
    ROUND(100.0 * AVG(is_late::int), 1) AS verspaetungsquote_pct,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delivery_days) AS median_lieferzeit,
    ROUND(AVG(review_score), 2) AS avg_score,
    ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS anteil_schlecht_pct
FROM orders_clean
WHERE is_delivered
GROUP BY customer_state
ORDER BY verspaetungsquote_pct DESC;

-- 5. Nach Kaufmonat
SELECT
    TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS monat,
    COUNT(*) AS bestellungen,
    COUNT(*) FILTER (WHERE is_late) AS verspaetet,
    ROUND(100.0 * AVG(is_late::int), 1) AS verspaetungsquote_pct,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY delivery_days) AS median_lieferzeit,
    ROUND(AVG(review_score), 2) AS avg_score,
    ROUND(100.0 * AVG((review_score <= 2)::int), 1) AS anteil_schlecht_pct
FROM orders_clean
WHERE is_delivered
GROUP BY monat
ORDER BY monat;

-- 6. Nach Produktkategorie (ab 30 Bestellungen)
-- Erst pro Bestellung jede Kategorie nur einmal, sonst zählen Bestellungen mit mehreren Artikeln mehrfach.
-- Bestellungen mit mehreren Kategorien zählen in jeder ihrer Kategorien.
WITH bestellung_kategorie AS (
    SELECT DISTINCT order_id, category
    FROM items_clean
)
SELECT
    bk.category,
    COUNT(*) AS bestellungen,
    COUNT(*) FILTER (WHERE o.is_late) AS verspaetet,
    ROUND(100.0 * AVG(o.is_late::int), 1) AS verspaetungsquote_pct,
    ROUND(AVG(o.review_score), 2) AS avg_score,
    ROUND(100.0 * AVG((o.review_score <= 2)::int), 1) AS anteil_schlecht_pct
FROM bestellung_kategorie bk
JOIN orders_clean o ON o.order_id = bk.order_id
WHERE o.is_delivered
GROUP BY bk.category
HAVING COUNT(*) >= 30
ORDER BY verspaetungsquote_pct DESC, bestellungen DESC;

-- 7. Nach Verkäufer (ab 30 Bestellungen, die 20 mit der höchsten Quote)
WITH bestellung_verkaeufer AS (
    SELECT DISTINCT order_id, seller_id, seller_state
    FROM items_clean
)
SELECT
    bv.seller_id,
    bv.seller_state,
    COUNT(*) AS bestellungen,
    COUNT(*) FILTER (WHERE o.is_late) AS verspaetet,
    ROUND(100.0 * AVG(o.is_late::int), 1) AS verspaetungsquote_pct,
    ROUND(AVG(o.review_score), 2) AS avg_score,
    ROUND(100.0 * AVG((o.review_score <= 2)::int), 1) AS anteil_schlecht_pct
FROM bestellung_verkaeufer bv
JOIN orders_clean o ON o.order_id = bv.order_id
WHERE o.is_delivered
GROUP BY bv.seller_id, bv.seller_state
HAVING COUNT(*) >= 30
ORDER BY verspaetungsquote_pct DESC, bestellungen DESC
LIMIT 20;

-- 8. Wiederkauf: gesamt und nach erster Bestellung pünktlich/verspätet
-- Wiederkäufer = Käufe an mindestens 2 verschiedenen Tagen.
-- Mehrere Bestellungen am selben Tag sind meist ein Einkauf, der aufgeteilt wurde.
WITH bestellungen AS (
    SELECT
        customer_unique_id,
        is_late,
        order_purchase_timestamp::date AS kauftag,
        ROW_NUMBER() OVER (PARTITION BY customer_unique_id
                           ORDER BY order_purchase_timestamp, order_id) AS nr
    FROM orders_clean
    WHERE is_delivered
),
kunden AS (
    SELECT
        customer_unique_id,
        COUNT(*) AS n_bestellungen,
        COUNT(DISTINCT kauftag) AS n_kauftage,
        BOOL_OR(is_late) FILTER (WHERE nr = 1) AS erste_verspaetet
    FROM bestellungen
    GROUP BY customer_unique_id
)
SELECT
    CASE
        WHEN GROUPING(erste_verspaetet) = 1 THEN 'gesamt'
        WHEN erste_verspaetet THEN 'erste verspätet'
        ELSE 'erste pünktlich'
    END AS kunden_gruppe,
    COUNT(*) AS kunden,
    COUNT(*) FILTER (WHERE n_bestellungen >= 2) AS mind_2_bestellungen,
    COUNT(*) FILTER (WHERE n_kauftage >= 2) AS wiederkaeufer,
    ROUND(100.0 * AVG((n_kauftage >= 2)::int), 1) AS wiederkaufrate_pct
FROM kunden
GROUP BY ROLLUP (erste_verspaetet)
ORDER BY GROUPING(erste_verspaetet), erste_verspaetet;
