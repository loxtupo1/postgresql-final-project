-- Запрос 1. Вывести 5 самых дорогих товаров мебели SixSev в диапазоне цен от 80 000 до 350 000 тг.
SELECT
    product_id AS "ID товара",
    product_name AS "Название мебели",
    material AS "Материал",
    price AS "Цена (тг)"
FROM products
WHERE price BETWEEN 80000 AND 350000
ORDER BY price DESC
LIMIT 5;

-- Запрос 2. Найти уникальные названия и материалы товаров SixSev из категорий «Диваны» и «Стулья и кресла».
SELECT DISTINCT
    p.product_name AS "Название товара",
    p.material AS "Материал",
    c.category_name AS "Категория"
FROM products p
JOIN categories c ON p.category_id = c.category_id
WHERE p.product_name ILIKE '%SixSev%'
  AND c.category_name IN ('Диваны', 'Стулья и кресла');

-- Запрос 3. Показать товары без заполненного описания и обозначить статус готовности карточки.
SELECT
    product_id AS "ID",
    sku AS "Артикул",
    product_name AS "Название товара",
    CASE
        WHEN description IS NULL THEN 'Требуется заполнить описание'
        ELSE 'Карточка готова'
    END AS "Статус карточки"
FROM products
WHERE description IS NULL;

-- Запрос 4. Вывести детализацию доставленных заказов: номер заказа, дату, клиента, товар, количество и сумму позиции.
SELECT
    o.order_id AS "Номер заказа",
    o.order_date AS "Дата заказа",
    c.full_name AS "Клиент",
    p.product_name AS "Товар",
    oi.quantity AS "Кол-во",
    (oi.quantity * oi.unit_price) AS "Сумма позиции (тг)"
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p ON oi.product_id = p.product_id
WHERE o.status = 'delivered'
ORDER BY o.order_date DESC, o.order_id;

-- Запрос 5. Найти зарегистрированных клиентов, у которых ещё нет ни одного заказа.
SELECT
    c.customer_id AS "ID клиента",
    c.full_name AS "ФИО клиента",
    c.email AS "Email",
    c.city AS "Город",
    c.registered_at AS "Дата регистрации"
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- Запрос 6. Посчитать по каждому клиенту количество неотменённых заказов, общую сумму покупок и средний чек.
WITH order_totals AS (
    SELECT
        o.order_id,
        o.customer_id,
        SUM(oi.quantity * oi.unit_price) AS order_sum
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status <> 'cancelled'
    GROUP BY o.order_id, o.customer_id
)
SELECT
    c.full_name AS "Клиент",
    c.city AS "Город",
    COUNT(ot.order_id) AS "Количество заказов",
    SUM(ot.order_sum) AS "Общая сумма (тг)",
    ROUND(AVG(ot.order_sum), 2) AS "Средний чек (тг)"
FROM customers c
JOIN order_totals ot ON c.customer_id = ot.customer_id
GROUP BY c.customer_id, c.full_name, c.city
ORDER BY "Общая сумма (тг)" DESC;

-- Запрос 7. Вывести клиентов с тремя и более активными заказами.
SELECT
    c.customer_id AS "ID клиента",
    c.full_name AS "Клиент",
    c.phone AS "Телефон",
    COUNT(o.order_id) AS "Активных заказов"
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
WHERE o.status <> 'cancelled'
GROUP BY c.customer_id, c.full_name, c.phone
HAVING COUNT(o.order_id) >= 3
ORDER BY "Активных заказов" DESC;

-- Запрос 8. Найти товары мебели SixSev, цена которых выше средней цены по каталогу.
SELECT
    product_name AS "Название товара",
    material AS "Материал",
    price AS "Цена (тг)",
    (SELECT ROUND(AVG(price), 2) FROM products) AS "Средняя цена по каталогу (тг)"
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- Запрос 9. Рассчитать выручку по категориям мебели и выбрать лидирующие категории (свыше 400 000 тг).
WITH category_revenue AS (
    SELECT
        c.category_name,
        SUM(oi.quantity) AS total_units_sold,
        SUM(oi.quantity * oi.unit_price) AS total_revenue
    FROM categories c
    JOIN products p ON c.category_id = p.category_id
    JOIN order_items oi ON p.product_id = oi.product_id
    JOIN orders o ON oi.order_id = o.order_id
    WHERE o.status <> 'cancelled'
    GROUP BY c.category_id, c.category_name
)
SELECT
    category_name AS "Категория мебели",
    total_units_sold AS "Продано единиц (шт.)",
    total_revenue AS "Выручка (тг)"
FROM category_revenue
WHERE total_revenue > 400000
ORDER BY total_revenue DESC;

-- Запрос 10. Пронумеровать товары по убыванию цены внутри каждой категории с помощью ROW_NUMBER().
SELECT
    c.category_name AS "Категория",
    ROW_NUMBER() OVER (PARTITION BY c.category_id ORDER BY p.price DESC) AS "Ранг цены в категории",
    p.product_name AS "Название товара",
    p.price AS "Цена (тг)"
FROM products p
JOIN categories c ON p.category_id = c.category_id
ORDER BY c.category_name, "Ранг цены в категории";