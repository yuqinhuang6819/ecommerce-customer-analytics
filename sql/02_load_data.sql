-- CSVs laden. Mit psql aus dem Projektordner ausführen (\copy geht nicht in pgAdmin):
-- psql -U postgres -d olist -f sql/02_load_data.sql

\pset pager off

TRUNCATE items_clean, orders_clean;

\copy orders_clean FROM 'data/processed/orders_clean.csv' WITH (FORMAT csv, HEADER true)
\copy items_clean  FROM 'data/processed/items_clean.csv'  WITH (FORMAT csv, HEADER true)

-- Abgleich mit dem Notebook
SELECT 'orders_clean' AS tabelle, COUNT(*) FROM orders_clean
UNION ALL
SELECT 'items_clean', COUNT(*) FROM items_clean;

SELECT
    COUNT(*) FILTER (WHERE is_delivered)           AS geliefert,
    COUNT(*) FILTER (WHERE is_late)                AS verspaetet,
    COUNT(*) FILTER (WHERE review_before_delivery) AS review_vor_zustellung
FROM orders_clean;
