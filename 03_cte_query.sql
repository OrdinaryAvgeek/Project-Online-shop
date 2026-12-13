WITH OrderTotals AS (
    -- 1. Считаем сумму каждого заказа
    SELECT 
        o.order_id,
        o.user_id,
        SUM(oi.quantity * oi.price_at_purchase) AS order_total
    FROM Orders o
    JOIN Order_Items oi ON o.order_id = oi.order_id
    GROUP BY o.order_id, o.user_id
),
UserAverages AS (
    -- 2. Считаем средний чек для каждого пользователя
    SELECT 
        user_id,
        AVG(order_total) AS avg_user_check,
        COUNT(order_id) AS total_orders
    FROM OrderTotals
    GROUP BY user_id
),
OverallAverage AS (
    -- 3. Считаем средний чек по всему магазину
    SELECT 
        AVG(order_total) AS avg_global_check
    FROM OrderTotals
)
-- 4. Основной запрос: выводим пользователей, чей средний чек выше общего
SELECT 
    u.first_name,
    u.last_name,
    ua.total_orders,
    ROUND(ua.avg_user_check, 2) AS user_avg_check,
    ROUND(oa.avg_global_check, 2) AS global_avg_check
FROM UserAverages ua
JOIN Users u ON ua.user_id = u.user_id
CROSS JOIN OverallAverage oa
WHERE ua.avg_user_check > oa.avg_global_check;