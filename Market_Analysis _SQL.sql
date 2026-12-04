USE project_orders;
SHOW TABLES;
SELECT * FROM aisles LIMIT 10;

SELECT * FROM departments LIMIT 10;

SELECT * FROM order_products_train LIMIT 10;

SELECT * FROM orders LIMIT 10;

SELECT * FROM products LIMIT 10;

SELECT COUNT(*) FROM aisles;

SELECT COUNT(*) FROM departments;

SELECT COUNT(*) FROM order_products_train;

SELECT COUNT(*) FROM orders;

SELECT COUNT(*) FROM products;

#Join 1: Orders and Order Products
SELECT *
FROM orders o
JOIN order_products_train op
ON o.order_id = op.order_id;

#Join 2: Products and Aisles
SELECT *
FROM products p
JOIN aisles a
ON p.aisle_id = a.aisle_id;

#Join 3: Products and Departments
SELECT *
FROM products p
JOIN departments d
ON p.department_id = d.department_id;

SELECT
    o.order_id,
    o.user_id,
    o.order_number,
    o.order_dow,
    o.order_hour_of_day,
    o.days_since_prior_order,
    op.product_id,
    op.add_to_cart_order,
    op.reordered,
    p.product_name,
    a.aisle,
    d.department
FROM orders o
JOIN order_products_train op
    ON o.order_id = op.order_id
JOIN products p
    ON op.product_id = p.product_id
JOIN aisles a
    ON p.aisle_id = a.aisle_id
JOIN departments d
    ON p.department_id = d.department_id;

#1. Top 10 aisles with the highest number of products
SELECT
    a.aisle,
    COUNT(p.product_id) AS total_products
FROM aisles a
JOIN products p
ON a.aisle_id = p.aisle_id
GROUP BY a.aisle
ORDER BY total_products DESC
LIMIT 10;

#2. Number of unique departments
SELECT
    COUNT(DISTINCT department_id) AS unique_departments
FROM departments;

#3. Distribution of products across departments
SELECT
    d.department,
    COUNT(p.product_id) AS total_products
FROM departments d
JOIN products p
ON d.department_id = p.department_id
GROUP BY d.department
ORDER BY total_products DESC;

#4. Top 10 products with the highest reorder rates
SELECT
    p.product_name,
    COUNT(*) AS total_orders,
    SUM(op.reordered) AS reorder_count,
    ROUND(
        SUM(op.reordered) * 100.0 / COUNT(*), 2
    ) AS reorder_rate
FROM order_products_train op
JOIN products p
ON op.product_id = p.product_id
GROUP BY p.product_id, p.product_name
HAVING COUNT(*) > 0
ORDER BY reorder_rate DESC
LIMIT 10;

#5. Number of unique users who placed orders
SELECT
    COUNT(DISTINCT user_id) AS unique_users
FROM orders;

#6. Average number of days between orders for each user
SELECT
    user_id,
    ROUND(AVG(days_since_prior_order), 2)
    AS average_days_between_orders
FROM orders
WHERE days_since_prior_order IS NOT NULL
GROUP BY user_id
ORDER BY average_days_between_orders;

 #7. Peak hours of order placement
SELECT
    order_hour_of_day,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY total_orders DESC;

#8.Order volume by day of the week
SELECT
    order_dow,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_dow
ORDER BY order_dow;

#9. Top 10 most ordered products
SELECT
    p.product_name,
    COUNT(*) AS total_orders
FROM order_products_train op
JOIN products p
ON op.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_orders DESC
LIMIT 10;

#10. Number of users who placed orders in each department
SELECT
    d.department,
    COUNT(DISTINCT o.user_id) AS total_users
FROM orders o
JOIN order_products_train op
ON o.order_id = op.order_id
JOIN products p
ON op.product_id = p.product_id
JOIN departments d
ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY total_users DESC;

#11. Average number of products per order
SELECT
    ROUND(AVG(product_count), 2)
    AS average_products_per_order
FROM (
    SELECT
        order_id,
        COUNT(*) AS product_count
    FROM order_products_train
    GROUP BY order_id
) AS order_summary;

#12. Most reordered products in each department
WITH product_reorders AS (
    SELECT
        d.department,
        p.product_name,
        SUM(op.reordered) AS reorder_count
    FROM order_products_prior op
    JOIN products p
    ON op.product_id = p.product_id
    JOIN departments d
    ON p.department_id = d.department_id
    GROUP BY d.department, p.product_id, p.product_name
),
ranked_products AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY department
            ORDER BY reorder_count DESC
        ) AS product_rank
    FROM product_reorders
)
SELECT
    department,
    product_name,
    reorder_count
FROM ranked_products
WHERE product_rank = 1;

#13. Number of products reordered more than once
SELECT
    COUNT(*) AS products_reordered_more_than_once
FROM (
    SELECT
        product_id
    FROM order_products_train
    WHERE reordered = 1
    GROUP BY product_id
    HAVING COUNT(*) > 1
) AS reordered_products;

#14. Average number of products added to cart per order
SELECT
    ROUND(AVG(product_count), 2)
    AS average_products_added_to_cart
FROM (
    SELECT
        order_id,
        COUNT(*) AS product_count
    FROM order_products_train
    GROUP BY order_id
) AS cart_summary;

#15. Number of orders by hour of the day
SELECT
    order_hour_of_day,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY order_hour_of_day;

#16. Distribution of order sizes
SELECT
    product_count AS order_size,
    COUNT(*) AS number_of_orders
FROM (
    SELECT
        order_id,
        COUNT(*) AS product_count
    FROM order_products_train
    GROUP BY order_id
) AS order_sizes
GROUP BY product_count
ORDER BY product_count;

#17. Average reorder rate for products in each aisle
SELECT
    a.aisle,
    ROUND(
        AVG(op.reordered) * 100, 2
    ) AS average_reorder_rate
FROM order_products_train op
JOIN products p
ON op.product_id = p.product_id
JOIN aisles a
ON p.aisle_id = a.aisle_id
GROUP BY a.aisle
ORDER BY average_reorder_rate DESC;

#18. Average order size by day of the week
SELECT
    o.order_dow,
    ROUND(AVG(order_summary.product_count), 2)
    AS average_order_size
FROM orders o
JOIN (
    SELECT
        order_id,
        COUNT(*) AS product_count
    FROM order_products_train
    GROUP BY order_id
) AS order_summary
ON o.order_id = order_summary.order_id
GROUP BY o.order_dow
ORDER BY o.order_dow;

#19. Top 10 users with the highest number of orders
SELECT
    user_id,
    COUNT(*) AS total_orders
FROM orders
GROUP BY user_id
ORDER BY total_orders DESC
LIMIT 10;

#20. Number of products belonging to each aisle and department
SELECT
    d.department,
    a.aisle,
    COUNT(p.product_id) AS total_products
FROM products p
JOIN aisles a
ON p.aisle_id = a.aisle_id
JOIN departments d
ON p.department_id = d.department_id
GROUP BY d.department, a.aisle
ORDER BY d.department, total_products DESC;         