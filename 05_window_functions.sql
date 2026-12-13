SELECT 
    c.name AS category_name,
    pr.name AS product_name,
    SUM(oi.quantity) AS total_units_sold,
    SUM(oi.quantity * oi.price_at_purchase) AS total_revenue,
    -- Оконная функция 1: Сумма выручки по всей категории
    SUM(SUM(oi.quantity * oi.price_at_purchase)) OVER (PARTITION BY c.category_id) AS category_total_revenue,
    -- Оконная функция 2: Ранжирование товаров внутри категории по количеству продаж (от большего к меньшему)
    RANK() OVER (PARTITION BY c.category_id ORDER BY SUM(oi.quantity) DESC) AS sales_rank_in_category
FROM Order_Items oi
JOIN Products pr ON oi.product_id = pr.product_id
JOIN Categories c ON pr.category_id = c.category_id
JOIN Orders o ON oi.order_id = o.order_id
WHERE o.status != 'cancelled' -- Исключаем отмененные заказы из анализа
GROUP BY c.category_id, c.name, pr.product_id, pr.name
ORDER BY c.name, sales_rank_in_category;