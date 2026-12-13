-- 1. Транзакция с ROLLBACK: демонстрация INSERT, UPDATE, DELETE и отката изменений
SELECT * FROM products WHERE sku = 'SS-TEST-999';

BEGIN;
    INSERT INTO products (category_id, product_name, sku, material, price, stock_quantity, description)
    VALUES (2, 'Журнальный столик SixSev Mini', 'SS-TEST-999', 'Стекло / Металл', 45000.00, 5, 'Тестовая позиция');

    SELECT product_id, product_name, price, stock_quantity FROM products WHERE sku = 'SS-TEST-999';

    UPDATE products SET price = 49000.00, stock_quantity = 4 WHERE sku = 'SS-TEST-999';
    SELECT product_id, product_name, price, stock_quantity FROM products WHERE sku = 'SS-TEST-999';

    DELETE FROM products WHERE sku = 'SS-TEST-999';
ROLLBACK;

SELECT * FROM products WHERE sku = 'SS-TEST-999';

-- 2. Транзакция с COMMIT: фиксация изменения остатков на складе
SELECT product_id, product_name, stock_quantity FROM products WHERE sku = 'SS-DC-001';

BEGIN;
    UPDATE products
    SET stock_quantity = stock_quantity + 2
    WHERE sku = 'SS-DC-001';
COMMIT;

SELECT product_id, product_name, stock_quantity FROM products WHERE sku = 'SS-DC-001';

/*
Разница между COMMIT и ROLLBACK:
- COMMIT сохраняет все изменения, сделанные внутри транзакции, делая их постоянными в базе данных.
- ROLLBACK полностью отменяет все операции внутри транзакции и возвращает базу данных в исходное состояние до команды BEGIN.
*/

-- 3. Проверка ограничений целостности
-- Проверка 1: нарушение CHECK (price >= 0)
-- INSERT INTO products (category_id, product_name, sku, material, price, stock_quantity)
-- VALUES (1, 'Бракованный диван', 'SS-ERR-001', 'Ткань', -15000.00, 1);

-- Проверка 2: нарушение FOREIGN KEY (несуществующий customer_id)
-- INSERT INTO orders (customer_id, status, delivery_address)
-- VALUES (99999, 'new', 'г. Алматы, ул. Несуществующая, 1');