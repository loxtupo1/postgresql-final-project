-- 1. Генерация 15 000 записей в таблице orders для тестирования производительности
INSERT INTO orders (customer_id, order_date, status, delivery_address)
SELECT
    (floor(random() * 7) + 1)::int AS customer_id,
    TIMESTAMP '2025-01-01 00:00:00' + (random() * (INTERVAL '500 days')) AS order_date,
    (ARRAY['new', 'paid', 'assembling', 'shipped', 'delivered', 'cancelled'])[floor(random() * 6 + 1)::int] AS status,
    'г. Алматы, адрес доставки №' || gs AS delivery_address
FROM generate_series(1, 15000) AS gs;

SELECT COUNT(*) AS total_orders FROM orders;

-- 2. Анализ плана запроса ДО создания индексов
ANALYZE orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, order_date, status, delivery_address
FROM orders
WHERE customer_id = 3
  AND status = 'delivered'
ORDER BY order_date DESC;

-- 3. Создание двух дополнительных B-tree индексов
CREATE INDEX idx_orders_customer_id ON orders (customer_id);
CREATE INDEX idx_orders_status_date ON orders (status, order_date DESC);

-- 4. Анализ плана запроса ПОСЛЕ создания индексов
ANALYZE orders;

EXPLAIN (ANALYZE, BUFFERS)
SELECT order_id, order_date, status, delivery_address
FROM orders
WHERE customer_id = 3
  AND status = 'delivered'
ORDER BY order_date DESC;