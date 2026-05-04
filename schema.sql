-- ==========================================
-- 1. TABLES (DDL)
-- ==========================================

CREATE TABLE CATEGORY (
    category_id    NUMBER(5)     CONSTRAINT pk_category PRIMARY KEY,
    category_name  VARCHAR2(50)  NOT NULL CONSTRAINT uq_cat_name UNIQUE,
    vehicle_type   VARCHAR2(30)  NOT NULL,
    CONSTRAINT chk_vehicle_type
        CHECK (vehicle_type IN ('Motorcycle','Car','Truck','Rickshaw','General'))
);

CREATE TABLE PRODUCT (
    product_id     NUMBER(8)       CONSTRAINT pk_product PRIMARY KEY,
    part_name      VARCHAR2(100)   NOT NULL,
    part_number    VARCHAR2(30)    NOT NULL CONSTRAINT uq_part_number UNIQUE,
    category_id    NUMBER(5)       NOT NULL,
    unit_price     NUMBER(10,2)    NOT NULL,
    cost_price     NUMBER(10,2)    NOT NULL,
    qty_in_stock   NUMBER(8)       DEFAULT 0,
    reorder_level  NUMBER(8)       DEFAULT 5,
    CONSTRAINT fk_prod_cat
        FOREIGN KEY (category_id) REFERENCES CATEGORY(category_id),
    CONSTRAINT chk_unit_price  CHECK (unit_price > 0),
    CONSTRAINT chk_cost_price  CHECK (cost_price > 0),
    CONSTRAINT chk_qty_stock   CHECK (qty_in_stock >= 0),
    CONSTRAINT chk_reorder     CHECK (reorder_level >= 0)
);

CREATE TABLE SUPPLIER (
    supplier_id    NUMBER(5)       CONSTRAINT pk_supplier PRIMARY KEY,
    supplier_name  VARCHAR2(100)   NOT NULL,
    contact_person VARCHAR2(80),
    phone          VARCHAR2(15)    NOT NULL CONSTRAINT uq_sup_phone UNIQUE,
    city           VARCHAR2(50)    DEFAULT 'Rawalpindi',
    balance_due    NUMBER(12,2)    DEFAULT 0,
    CONSTRAINT chk_sup_balance CHECK (balance_due >= 0)
);

CREATE TABLE CUSTOMER (
    customer_id         NUMBER(8)     CONSTRAINT pk_customer PRIMARY KEY,
    customer_name       VARCHAR2(100) NOT NULL,
    phone               VARCHAR2(15),
    customer_type       VARCHAR2(10)  DEFAULT 'CASH',
    credit_limit        NUMBER(12,2)  DEFAULT 0,
    outstanding_balance NUMBER(12,2)  DEFAULT 0,
    CONSTRAINT chk_cust_type
        CHECK (customer_type IN ('CASH','CREDIT')),
    CONSTRAINT chk_credit_limit   CHECK (credit_limit >= 0),
    CONSTRAINT chk_outstanding    CHECK (outstanding_balance >= 0)
);

CREATE TABLE PURCHASE_ORDER (
    po_id           NUMBER(10)    CONSTRAINT pk_po PRIMARY KEY,
    supplier_id     NUMBER(5)     NOT NULL,
    po_date         DATE          DEFAULT SYSDATE,
    total_amount    NUMBER(12,2)  DEFAULT 0,
    amount_paid     NUMBER(12,2)  DEFAULT 0,
    payment_status  VARCHAR2(15)  DEFAULT 'PENDING',
    CONSTRAINT fk_po_supplier
        FOREIGN KEY (supplier_id) REFERENCES SUPPLIER(supplier_id),
    CONSTRAINT chk_po_status
        CHECK (payment_status IN ('PENDING','PARTIAL','PAID')),
    CONSTRAINT chk_po_paid CHECK (amount_paid >= 0)
);

CREATE TABLE PURCHASE_ITEM (
    po_item_id  NUMBER(10)    CONSTRAINT pk_po_item PRIMARY KEY,
    po_id       NUMBER(10)    NOT NULL,
    product_id  NUMBER(8)     NOT NULL,
    quantity    NUMBER(8)     NOT NULL,
    unit_cost   NUMBER(10,2)  NOT NULL,
    subtotal    NUMBER(12,2)
        GENERATED ALWAYS AS (quantity * unit_cost) VIRTUAL,
    CONSTRAINT fk_pi_po
        FOREIGN KEY (po_id)      REFERENCES PURCHASE_ORDER(po_id),
    CONSTRAINT fk_pi_product
        FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id),
    CONSTRAINT chk_pi_qty  CHECK (quantity > 0),
    CONSTRAINT chk_pi_cost CHECK (unit_cost > 0)
);

CREATE TABLE SALE_ORDER (
    sale_id       NUMBER(10)    CONSTRAINT pk_sale PRIMARY KEY,
    customer_id   NUMBER(8)     NOT NULL,
    sale_date     DATE          DEFAULT SYSDATE,
    total_amount  NUMBER(12,2)  DEFAULT 0,
    amount_paid   NUMBER(12,2)  DEFAULT 0,
    payment_mode  VARCHAR2(15)  DEFAULT 'CASH',
    CONSTRAINT fk_sale_customer
        FOREIGN KEY (customer_id) REFERENCES CUSTOMER(customer_id),
    CONSTRAINT chk_pay_mode
        CHECK (payment_mode IN ('CASH','CREDIT','BANK_TRANSFER')),
    CONSTRAINT chk_sale_paid CHECK (amount_paid >= 0)
);

CREATE TABLE SALE_ITEM (
    sale_item_id  NUMBER(10)    CONSTRAINT pk_sale_item PRIMARY KEY,
    sale_id       NUMBER(10)    NOT NULL,
    product_id    NUMBER(8)     NOT NULL,
    quantity      NUMBER(8)     NOT NULL,
    unit_price    NUMBER(10,2)  NOT NULL,
    subtotal      NUMBER(12,2)
        GENERATED ALWAYS AS (quantity * unit_price) VIRTUAL,
    CONSTRAINT fk_si_sale
        FOREIGN KEY (sale_id)    REFERENCES SALE_ORDER(sale_id),
    CONSTRAINT fk_si_product
        FOREIGN KEY (product_id) REFERENCES PRODUCT(product_id),
    CONSTRAINT chk_si_qty   CHECK (quantity > 0),
    CONSTRAINT chk_si_price CHECK (unit_price > 0)
);

-- ==========================================
-- 2. VIEWS
-- ==========================================

CREATE OR REPLACE VIEW VW_SALES_DETAIL AS
SELECT
    so.sale_id, so.sale_date, c.customer_name, c.customer_type,
    p.part_name, p.part_number, cat.category_name, cat.vehicle_type,
    si.quantity, si.unit_price, si.subtotal AS line_total,
    so.payment_mode, so.total_amount, so.amount_paid,
    (so.total_amount - so.amount_paid) AS balance_due
FROM SALE_ORDER so
JOIN SALE_ITEM  si  ON so.sale_id     = si.sale_id
JOIN PRODUCT    p   ON si.product_id  = p.product_id
JOIN CATEGORY   cat ON p.category_id  = cat.category_id
JOIN CUSTOMER   c   ON so.customer_id = c.customer_id;

CREATE OR REPLACE VIEW VW_STOCK_STATUS AS
SELECT
    p.product_id, p.part_name, p.part_number, cat.category_name,
    cat.vehicle_type, p.qty_in_stock, p.reorder_level, p.unit_price, p.cost_price,
    CASE
        WHEN p.qty_in_stock = 0              THEN 'OUT OF STOCK'
        WHEN p.qty_in_stock <= p.reorder_level THEN 'LOW STOCK'
        ELSE 'OK'
    END AS stock_status,
    (p.qty_in_stock * p.cost_price) AS stock_value_pkr
FROM PRODUCT p
JOIN CATEGORY cat ON p.category_id = cat.category_id;

CREATE OR REPLACE VIEW VW_SUPPLIER_DUES AS
SELECT
    s.supplier_id, s.supplier_name, s.city, s.phone,
    COUNT(po.po_id)                            AS total_orders,
    NVL(SUM(po.total_amount), 0)               AS total_purchased_pkr,
    NVL(SUM(po.amount_paid), 0)                AS total_paid_pkr,
    NVL(SUM(po.total_amount - po.amount_paid),0) AS balance_due_pkr
FROM SUPPLIER s
LEFT JOIN PURCHASE_ORDER po ON s.supplier_id = po.supplier_id
GROUP BY s.supplier_id, s.supplier_name, s.city, s.phone;

CREATE OR REPLACE VIEW VW_CUSTOMER_LEDGER AS
SELECT
    c.customer_id, c.customer_name, c.phone, c.customer_type, c.credit_limit,
    NVL(SUM(so.total_amount), 0)               AS total_billed_pkr,
    NVL(SUM(so.amount_paid), 0)                AS total_paid_pkr,
    NVL(SUM(so.total_amount - so.amount_paid),0) AS outstanding_pkr,
    (c.credit_limit - NVL(SUM(so.total_amount - so.amount_paid),0)) AS available_credit_pkr
FROM CUSTOMER c
LEFT JOIN SALE_ORDER so ON c.customer_id = so.customer_id
GROUP BY c.customer_id, c.customer_name, c.phone, c.customer_type, c.credit_limit;