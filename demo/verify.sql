-- 对照结果用于验收模型生成的 SQL。
SELECT c.region AS region, COUNT(DISTINCT o.id) AS paid_orders,
       SUM(i.quantity * i.unit_price) AS paid_amount
FROM orders o
JOIN customers c ON c.id = o.customer_id
JOIN order_items i ON i.order_id = o.id
WHERE o.status = 'paid'
  AND o.ordered_at >= '2026-10-01' AND o.ordered_at < '2026-11-01'
GROUP BY c.region
ORDER BY paid_amount DESC, region;
