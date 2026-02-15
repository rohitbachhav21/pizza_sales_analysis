create database pizza_sales;
use pizza_sales;
show tables;

-- Basic

-- Retrieve the total number of orders placed.
select count(distinct order_id) from orders;
-- 21350

-- Calculate the total revenue generated from pizza sales.

select * from pizzas;
select * from order_details;

select sum(pizzas.price * order_details.quantity) as revenue from order_details
join pizzas on order_details.pizza_id = pizzas.pizza_id;

-- Identify the highest-priced pizza.
select pizza_id, max(price) as highest_price from pizzas group by pizza_id order by highest_price desc limit 1;

-- Identify the most common pizza size ordered.
select pizzas.size, count(pizzas.size) as total from pizzas
join order_details on pizzas.pizza_id = order_details.pizza_id
group by size order by total desc;

-- List the top 5 most ordered pizza types along with their quantities.

select pizza_type_id , count(quantity) total_quantity from pizzas
join order_details on pizzas.pizza_id = order_details.pizza_id group by 
pizza_type_id order by total_quantity desc limit 5;

-- Intermediate
-- Join the necessary tables to find the total quantity of each pizza category ordered.

select pizza_types.category as "category",
sum(order_details.quantity) as total_quantity from order_details
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id
group by category;

-- Determine the distribution of orders by hour of the day.

select * from orders;

select hour(orders.time) as hour, count(distinct order_details.order_id) as distribution from orders
join order_details on order_details.order_id = orders.order_id
group by hour order by hour asc;

-- Join relevant tables to find the category-wise distribution of pizzas.
select pizza_types.category as "category",
count(pizzas.pizza_id) as distribution_of_pizzas
from pizzas
join pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id
join order_details on pizzas.pizza_id = order_details.pizza_id
group by category order by distribution_of_pizzas desc;

-- Group the orders by date and calculate the average number of pizzas ordered per day.

select orders.date as date, round(avg(order_details.order_id)) as avg_no_of_pizzas_per_day
from order_details join orders on order_details.order_id = orders.order_id
group by date;

-- Determine the top 3 most ordered pizza types based on revenue.
select pizza_types.pizza_type_id as pizza_type,  
sum(pizzas.price * order_details.quantity) as revenue from order_details
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id
group by pizza_types.pizza_type_id order by revenue desc limit 3;

-- Advanced:
-- Calculate the percentage contribution of each pizza type to total revenue.

with cte as (
	select pizza_types.pizza_type_id as pizza_type,  
sum(pizzas.price * order_details.quantity) as revenue from order_details
join pizzas on pizzas.pizza_id = order_details.pizza_id
join pizza_types on pizzas.pizza_type_id = pizza_types.pizza_type_id
group by pizza_types.pizza_type_id order by revenue
)
select pizza_type,
round(revenue * 100 / sum(revenue) over(),2) as percentage_contribution
from cte order by percentage_contribution desc;

-- Analyze the cumulative revenue generated over time.
select orders.date as date, orders.time as time, 
sum(pizzas.price * order_details.quantity) 
over(order by orders.date, orders.time rows between unbounded preceding and current row) 
as cumulative_revenue
from order_details 
join pizzas on order_details.pizza_id = pizzas.pizza_id
join orders on order_details.order_id = orders.order_id
order by orders.date, orders.time;

-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
WITH revenue_cte AS (
    SELECT
        pt.category,
        pt.name AS pizza_name,
        SUM(p.price * od.quantity) AS revenue
    FROM order_details od
    JOIN pizzas p
        ON p.pizza_id = od.pizza_id
    JOIN pizza_types pt
        ON p.pizza_type_id = pt.pizza_type_id
    GROUP BY pt.category, pt.name
),
ranked_pizzas AS (
    SELECT
        category,
        pizza_name,
        revenue,
        DENSE_RANK() OVER (
            PARTITION BY category
            ORDER BY revenue DESC
        ) AS rnk
    FROM revenue_cte
)
SELECT
    category,
    pizza_name,
    revenue
FROM ranked_pizzas
WHERE rnk <= 3
ORDER BY category, revenue DESC;