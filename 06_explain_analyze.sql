-- 1. Получаем план выполнения запроса с оконными функциями
EXPLAIN ANALYZE
SELECT 
    c.name AS category_name,
    pr.name AS product_name,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.quantity * oi.price_at_purchase) AS total_revenue,
    SUM(SUM(oi.quantity * oi.price_at_purchase)) OVER (PARTITION BY c.category_id) AS category_total_revenue,
    RANK() OVER (PARTITION BY c.category_id ORDER BY SUM(oi.quantity) DESC) AS sales_rank_in_category
FROM Order_Items oi
JOIN Products pr ON oi.product_id = pr.product_id
JOIN Categories c ON pr.category_id = c.category_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status != 'cancelled'
GROUP BY c.category_id, c.name, pr.product_id, pr.name
ORDER BY c.name, sales_rank_in_category;

-- 2. Предлагаемые варианты оптимизации:
-- Создадим индексы на часто используемые поля (внешние ключи и статусы)

CREATE INDEX idx_orders_status ON Orders(status);
CREATE INDEX idx_order_items_product_id ON Order_Items(product_id);
CREATE INDEX idx_order_items_order_id ON Order_Items(order_id);
CREATE INDEX idx_products_category_id ON Products(category_id);

-- 3. Проверяем план после создания индексов

EXPLAIN ANALYZE
SELECT 
    c.name AS category_name,
    pr.name AS product_name,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.quantity * oi.price_at_purchase) AS total_revenue,
    SUM(SUM(oi.quantity * oi.price_at_purchase)) OVER (PARTITION BY c.category_id) AS category_total_revenue,
    RANK() OVER (PARTITION BY c.category_id ORDER BY SUM(oi.quantity) DESC) AS sales_rank_in_category
FROM Order_Items oi
JOIN Products pr ON oi.product_id = pr.product_id
JOIN Categories c ON pr.category_id = c.category_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status != 'cancelled'
GROUP BY c.category_id, c.name, pr.product_id, pr.name
ORDER BY c.name, sales_rank_in_category;