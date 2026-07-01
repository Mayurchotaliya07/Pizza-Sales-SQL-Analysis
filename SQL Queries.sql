-- Total number of order placed

SELECT
		COUNT(order_id) AS total_orders
FROM orders;

-- Total Revenue from pizza Sales

SELECT
		ROUND(SUM(od.quantity * p.price),2) AS total_revenue
FROM order_details od
INNER JOIN pizzas p 
ON od.pizza_id = p.pizza_id;

-- Highest Priced Pizza

SELECT
		pt.name AS pizza_name,
		p.price AS price
FROM pizza_types pt 
INNER JOIN pizzas p 
ON pt.pizza_type_id = p.pizza_type_id
WHERE p.price = (
SELECT
		MAX(price)
FROM pizzas);

-- Most Common pizza size ordered

WITH sales AS
(
SELECT
		p.size AS size,
		SUM(od.quantity) AS total_orders
FROM pizzas p 
INNER JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY p.size
)
SELECT
		*
FROM sales
WHERE total_orders = (
SELECT
		MAX(total_orders)
FROM sales);

-- Top 5 Most ordered pizza types along with there quantities 

WITH sales AS
(
SELECT
		p.pizza_type_id AS pizza,
        SUM(od.quantity) AS total_quantity
FROM pizzas p 
INNER JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY p.pizza_type_id
)
SELECT
		pizza,
        total_quantity
FROM (
SELECT
		*,
        DENSE_RANK() OVER(
        ORDER BY total_quantity DESC
        ) AS ranks
FROM sales)t
WHERE ranks <=5;

-- Total quantity of each pizza ordered

SELECT
		p.pizza_type_id AS pizza,
        SUM(od.quantity) AS total_quantity
FROM pizzas p 
INNER JOIN order_details od
ON p.pizza_id = od.pizza_id
GROUP BY p.pizza_type_id;

-- Distribution of orders by hours

SELECT
    HOUR(order_time) AS hour,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY HOUR(order_time)
ORDER BY hour;

-- Category Wise distribution of the pizza

SELECT
		pt.category AS category,
        SUM(od.quantity) AS total_orders
FROM order_details od
INNER JOIN pizzas p 
ON od.pizza_id = p.pizza_id
INNER JOIN pizza_types pt
ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.category;

-- Average number of pizza ordered in a day

SELECT
		ROUND(AVG(total_orders),2) AS average_pizza_ordered
FROM (
SELECT
		o.order_date AS date,
        SUM(od.quantity) AS total_orders
FROM orders o 
INNER JOIN order_details od 
ON o.order_id = od.order_id
GROUP BY o.order_date)t;

-- Top 3 most ordered pizza based on revenue

WITH revenue AS
(
SELECT
		p.pizza_type_id AS pizza,
        SUM(p.price * od.quantity) AS total_revenue
FROM pizzas p 
INNER JOIN order_details od 
ON p.pizza_id = od.pizza_id
GROUP BY p.pizza_type_id
)
SELECT
		pizza,
        total_revenue
FROM (
SELECT
		*,
        DENSE_RANK() OVER(
        ORDER BY total_revenue DESC
        ) AS ranks
FROM revenue)t
WHERE ranks <=3;

-- Percentage contribution of a each pizza type to the total revenue

WITH revenue AS
(
SELECT
		p.pizza_type_id AS pizza,
        SUM(p.price * od.quantity) AS one_pizza_revenue
FROM pizzas p 
INNER JOIN order_details od 
ON p.pizza_id = od.pizza_id
GROUP BY p.pizza_type_id
)
SELECT
		*,
        ROUND(((one_pizza_revenue * 100) / ( SELECT
																SUM(one_pizza_revenue)
															FROM revenue)),2) AS percentage
FROM revenue;

-- Analyze cumulative revenue generated over time

WITH revenue AS
(
SELECT
		o.order_date AS order_date,
        SUM(p.price * od.quantity) AS total_revenue
FROM orders o 
INNER JOIN order_details od 
ON o.order_id = od.order_id
INNER JOIN pizzas p 
ON od.pizza_id = p.pizza_id
GROUP BY o.order_date
)
SELECT
		*,
        SUM(total_revenue) OVER(
        ORDER BY order_date ASC) AS cumulative_revenue
FROM revenue;

-- Top 3 Most ordered pizza based on revenue from every category

WITH reve AS
(
SELECT
		pt.name AS pizza,
        pt.category AS category,
        SUM(p.price * od.quantity) AS total_revenue
FROM order_details od 
INNER JOIN pizzas p 
ON od.pizza_id = p.pizza_id
INNER JOIN pizza_types pt
ON p.pizza_type_id = pt.pizza_type_id
GROUP BY pt.name,pt.category
)
SELECT
		pizza,
        category,
        total_revenue
FROM (
SELECT
		*,
        DENSE_RANK() OVER(
        PARTITION BY category
        ORDER BY total_revenue DESC
        ) AS ranks
FROM reve)t
WHERE ranks <=3;