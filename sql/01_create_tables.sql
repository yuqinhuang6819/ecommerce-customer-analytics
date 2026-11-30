-- Tabellen für die bereinigten Daten (DB: olist)

DROP TABLE IF EXISTS items_clean;    -- Löscht die Tabellen, falls sie schon existieren
DROP TABLE IF EXISTS orders_clean;   -- (zuerst items_clean wegen Fremdschlüssel)


CREATE TABLE orders_clean (  -- erstelle eine neue, leere Tabelle
    order_id                      CHAR(32) PRIMARY KEY,
    customer_id                   CHAR(32) NOT NULL,
    order_status                  VARCHAR(20) NOT NULL,
    order_purchase_timestamp      TIMESTAMP NOT NULL,
    order_approved_at             TIMESTAMP,
    order_delivered_carrier_date  TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date DATE NOT NULL,
    carrier_date_invalid          BOOLEAN NOT NULL,
    is_delivered                  BOOLEAN NOT NULL,   -- delivered + Zustelldatum
    delivery_days                 INTEGER,
    delay_days                    INTEGER,   -- > 0 = zu spät
    is_late                       BOOLEAN,
    customer_unique_id            CHAR(32) NOT NULL,
    customer_state                CHAR(2) NOT NULL,
    review_score                  SMALLINT CHECK (review_score BETWEEN 1 AND 5),
    has_comment                   BOOLEAN,
    review_creation_date          TIMESTAMP,
    n_items                       INTEGER,
    n_sellers                     INTEGER,
    items_price                   NUMERIC(10,2),
    freight_value                 NUMERIC(10,2),
    payment_value                 NUMERIC(10,2) NOT NULL,
    n_payments                    INTEGER NOT NULL,
    installments                  INTEGER NOT NULL,
    payment_type                  VARCHAR(20) NOT NULL,
    review_before_delivery        BOOLEAN
);

CREATE TABLE items_clean (
    order_id            CHAR(32) NOT NULL REFERENCES orders_clean (order_id),
    order_item_id       SMALLINT NOT NULL,
    product_id          CHAR(32) NOT NULL,
    seller_id           CHAR(32) NOT NULL,
    shipping_limit_date TIMESTAMP NOT NULL,
    price               NUMERIC(10,2) NOT NULL,
    freight_value       NUMERIC(10,2) NOT NULL,
    category            VARCHAR(60) NOT NULL,
    seller_state        CHAR(2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id)  -- order_item_id allein ist nicht eindeutig. Die Nummer zählt innerhalb jeder Bestellung neu ab 1
);

CREATE INDEX ON orders_clean (customer_state);
CREATE INDEX ON orders_clean (customer_unique_id);
CREATE INDEX ON items_clean (seller_id);
CREATE INDEX ON items_clean (category);
