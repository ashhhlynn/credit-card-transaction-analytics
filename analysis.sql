SELECT strftime('%Y-%m', trans_date_trans_time) AS month,
SUM(amount) AS revenue
FROM transactions
GROUP BY month
ORDER BY month;

SELECT strftime('%Y-%m', trans_date_trans_time) AS month,
COUNT(DISTINCT user_id) AS active_users
FROM transactions
GROUP BY month
ORDER BY month;

SELECT user_id, SUM(amount) AS total_spent
FROM transactions
GROUP BY user_id
ORDER BY total_spent DESC
LIMIT 10;

SELECT AVG(amount) AS avg_transaction
FROM transactions;

SELECT 
SUM(amount) / COUNT(DISTINCT user_id) AS ARPU
FROM transactions;

WITH user_stats AS (
SELECT 
user_id,
COUNT(*) AS num_transactions,
AVG(amount) AS avg_transaction
FROM transactions
GROUP BY user_id
)
SELECT 
AVG(avg_transaction * num_transactions) AS CLV
FROM user_stats;

SELECT 
u.gender,
SUM(t.amount) AS total_revenue,
COUNT(DISTINCT t.user_id) AS users,
SUM(t.amount)/COUNT(DISTINCT t.user_id) AS ARPU
FROM users u
JOIN transactions t ON u.user_id = t.user_id
GROUP BY u.gender;

SELECT 
category,
SUM(amount) AS total_revenue,
COUNT(DISTINCT user_id) AS users,
SUM(amount)/COUNT(DISTINCT user_id) AS ARPU
FROM transactions
GROUP BY category
ORDER BY total_revenue DESC;

WITH user_stats AS (
SELECT 
user_id,
COUNT(*) AS num_transactions,
AVG(amount) AS avg_transaction
FROM transactions
GROUP BY user_id
)
SELECT 
user_id,
num_transactions * avg_transaction AS CLV
FROM user_stats
ORDER BY CLV DESC
LIMIT 20;

WITH monthly_revenue AS (
SELECT 
strftime('%Y-%m', trans_date_trans_time) AS month,
SUM(amount) AS revenue
FROM transactions
GROUP BY month
)
SELECT 
month,
revenue,
LAG(revenue) OVER (ORDER BY month) AS prev_revenue,
(revenue - LAG(revenue) OVER (ORDER BY month)) 
/ LAG(revenue) OVER (ORDER BY month) AS mon_growth
FROM monthly_revenue;

WITH monthly_users AS (
SELECT 
strftime('%Y-%m', trans_date_trans_time) AS month,
COUNT(DISTINCT user_id) AS active_users
FROM transactions
GROUP BY month
)
SELECT 
month,
active_users,
LAG(active_users) OVER (ORDER BY month) AS prev_users,
(active_users - LAG(active_users) OVER (ORDER BY month))
/ LAG(active_users) OVER (ORDER BY month) AS user_growth
FROM monthly_users;

WITH monthly_revenue AS (
SELECT 
strftime('%Y-%m', trans_date_trans_time) AS month,
SUM(amount) AS revenue
FROM transactions
GROUP BY month
),
growth_calc AS (
SELECT
month,
revenue,
(revenue - LAG(revenue) OVER (ORDER BY month)) /
LAG(revenue) OVER (ORDER BY month) AS growth_rate
FROM monthly_revenue
)
SELECT AVG(growth_rate) AS avg_growth
FROM growth_calc
WHERE growth_rate IS NOT NULL;