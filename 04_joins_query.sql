SELECT 
    u.user_id,
    u.first_name || ' ' || u.last_name AS full_name,
    o.order_id,
    o.created_at AS order_date,
    p.amount AS paid_amount,
    p.payment_method
FROM Users u

LEFT JOIN Orders o ON u.user_id = o.user_id 

    INNER JOIN Payments p ON o.order_id = p.order_id AND p.status = 'success'
ORDER BY u.user_id, o.created_at;