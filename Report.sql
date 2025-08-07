-- Retrieve the total number of orders placed.
SELECT 
    COUNT(order_id) AS 'Total Number of Orders'
FROM
    orders;

-- Calculate the total revenue generated from pizza sales.
SELECT 
    ROUND(SUM(orders_details.quantity * pizzas.price)) AS 'Total Revenue'
FROM
    orders_details
        JOIN
    pizzas USING (pizza_id);

-- Identify the highest-priced pizza.
SELECT 
    pizza_types.name, pizzas.price
FROM
    pizza_types
        JOIN
    pizzas ON pizza_types.pizza_type_id = pizzas.pizza_type_id
WHERE
    price = (SELECT 
            MAX(price)
        FROM
            pizzas);

-- Identify the most common pizza size ordered.
SELECT 
    SUM(orders_details.quantity) AS 'Total Order', pizzas.size
FROM
    orders_details
        JOIN
    pizzas USING (pizza_id)
GROUP BY pizzas.size
ORDER BY SUM(orders_details.quantity) DESC
LIMIT 1;
 
--  List the top 5 most ordered pizza types along with their quantities.
SELECT 
    pizza_types.name, SUM(orders_details.quantity) AS quantity
FROM
    pizza_types
        JOIN
    pizzas USING (pizza_type_id)
        JOIN
    orders_details USING (pizza_id)
GROUP BY pizza_types.name
ORDER BY quantity DESC
LIMIT 5;

-- Join the necessary tables to find the total quantity of each pizza category ordered.
SELECT 
    pizza_types.category,
    SUM(orders_details.quantity) AS Total_Quantity
FROM
    pizza_types
        JOIN
    pizzas USING (pizza_type_id)
        JOIN
    orders_details USING (pizza_id)
GROUP BY pizza_types.category;

-- Determine the distribution of orders by hour of the day.
SELECT 
    HOUR(order_time), COUNT(order_id) order_count
FROM
    orders
GROUP BY HOUR(order_time);

-- Join relevant tables to find the category-wise distribution of pizzas.
SELECT 
    category, COUNT(pizza_type_id)
FROM
    pizza_types
GROUP BY category; 

-- Group the orders by date and calculate the average number of pizzas ordered per day.
SELECT 
    ROUND(AVG(quantity), 2)
FROM
    (SELECT 
        orders.order_date, SUM(orders_details.quantity) AS quantity
    FROM
        orders
    JOIN orders_details USING (order_id)
    GROUP BY orders.order_date) AS order_qunatity;
    
--     Determine the top 3 most ordered pizza types based on revenue.
SELECT 
    pizza_types.name, sum(orders_details.quantity*pizzas.price) AS revenue
FROM
    pizza_types
        JOIN
    pizzas USING (pizza_type_id)
        JOIN
    orders_details USING (pizza_id)
GROUP BY pizza_types.name
ORDER BY revenue DESC
LIMIT 3;

-- Calculate the percentage contribution of each pizza type to total revenue.
SELECT 
    pizza_types.category, round(sum(orders_details.quantity*pizzas.price)/(SELECT 
    ROUND(SUM(orders_details.quantity * pizzas.price)) AS 'Total Revenue'
FROM
    orders_details
        JOIN
    pizzas USING (pizza_id))*100) as revenue
FROM
    pizza_types
        JOIN
    pizzas USING (pizza_type_id)
        JOIN
    orders_details USING (pizza_id)
GROUP BY pizza_types.category
ORDER BY revenue DESC;

-- Analyze the cumulative revenue generated over time.
select order_date,sum(revenue) over (order by order_date) as cumalative_revenue from
(select orders.order_date,round (sum(orders_details.quantity * pizzas.price),2) as revenue
from orders join orders_details using(order_id)
join pizzas using(pizza_id)
group by order_date) as sale;

-- Determine the top 3 most ordered pizza types based on revenue for each pizza category.
select name,revenue from
(select category,name,revenue,
rank() over(partition by category order by revenue desc) as r
from
(SELECT 
    pizza_types.category,pizza_types.name, 
    sum(orders_details.quantity*pizzas.price) AS revenue
FROM
    pizza_types
        JOIN
    pizzas USING (pizza_type_id)
        JOIN
    orders_details USING (pizza_id)
GROUP BY pizza_types.category,pizza_types.name) as s) as second
where r <4;