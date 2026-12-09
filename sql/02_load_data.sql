-- CSVs laden. Mit psql aus dem Projektordner ausführen (\copy geht nicht in pgAdmin):
-- psql -U postgres -d olist -f sql/02_load_data.sql
-- -U = Benutzer, -d = Datenbank, -f = Datei ausführen

-- sonst zeigt psql lange Ergebnisse seitenweise an und wartet auf Tastendruck
\pset pager off

-- Tabellen leeren, aber nicht löschen.
-- So kann man das Skript mehrmals ausführen, ohne dass Zeilen doppelt reinkommen.
TRUNCATE items_clean, orders_clean;

-- \copy ist ein psql-Befehl, kein SQL: psql liest die Datei auf meinem Rechner,
-- deshalb geht der relative Pfad. (COPY ohne \ würde der Server selbst lesen.)
-- HEADER true: erste Zeile sind Spaltennamen, nicht mitladen.
-- Die Spalten werden nach Reihenfolge zugeordnet, also muss die CSV wie die Tabelle aufgebaut sein.
\copy orders_clean FROM 'data/processed/orders_clean.csv' WITH (FORMAT csv, HEADER true)
\copy items_clean  FROM 'data/processed/items_clean.csv'  WITH (FORMAT csv, HEADER true)

-- Abgleich mit dem Notebook: 99092 und 112279 Zeilen
-- UNION ALL hängt die zwei Ergebnisse untereinander
SELECT 
    'orders_clean' AS tabelle, 
    COUNT(*) 
FROM orders_clean
UNION ALL
SELECT 
    'items_clean', 
    COUNT(*) 
FROM items_clean;

-- FILTER (WHERE ...) zählt nur die Zeilen, die die Bedingung erfüllen
-- erwartet: 96203 / 6531 / 4960
SELECT
    COUNT(*) FILTER (WHERE is_delivered) AS geliefert,
    COUNT(*) FILTER (WHERE is_late) AS verspaetet,
    COUNT(*) FILTER (WHERE review_before_delivery) AS review_vor_zustellung
FROM orders_clean;
