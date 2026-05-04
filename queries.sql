-- Q1: Full Sales Report (JOIN)
SELECT so.sale_id, TO_CHAR(so.sale_date,'DD-MON-YYYY') AS sale_date, c.customer_name, p.part_name, si.quantity, si.subtotal AS line_total_pkr
FROM SALE_ORDER so
JOIN SALE_ITEM si ON so.sale_id = si.sale_id
JOIN PRODUCT p ON si.product_id = p.product_id
JOIN CUSTOMER c ON so.customer_id = c.customer_id
ORDER BY so.sale_date DESC;

-- Q2: Low Stock Alert
SELECT part_number, part_name, qty_in_stock, reorder_level, stock_status FROM VW_STOCK_STATUS
WHERE stock_status IN ('LOW STOCK','OUT OF STOCK');

-- Q3: Above Average Priced Products (Subquery)
SELECT part_name, unit_price FROM PRODUCT
WHERE unit_price > (SELECT AVG(unit_price) FROM PRODUCT);

-- Q4: Customers Never Ordered (NOT IN)
SELECT customer_name FROM CUSTOMER WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM SALE_ORDER);

-- Q5: Monthly Revenue & Profit
SELECT TO_CHAR(so.sale_date,'YYYY-MM') AS month, SUM(si.subtotal) AS revenue, SUM(si.quantity * (si.unit_price - p.cost_price)) AS profit
FROM SALE_ORDER so
JOIN SALE_ITEM si ON so.sale_id = si.sale_id
JOIN PRODUCT p ON si.product_id = p.product_id
GROUP BY TO_CHAR(so.sale_date,'YYYY-MM');

-- Q6: Top 5 Best Sellers
SELECT * FROM (
    SELECT p.part_name, SUM(si.quantity) AS total_sold, RANK() OVER (ORDER BY SUM(si.quantity) DESC) AS rnk
    FROM SALE_ITEM si JOIN PRODUCT p ON si.product_id = p.product_id GROUP BY p.part_name
) WHERE rnk <= 5;