-- 1

select sales_channel,sum(amount) as total_revenue 
from clinic_sales
where YEAR(datetime) = 2021
group by sales_channel
order by total_revenue desc;

-- 2

select cs.uid,c.name,sum(cs.amount) as total_spent
from clinic_sales cs
join customer c on cs.uid=c.uid
where year(cs.datetime)=2021
group by cs.uid,c.name
order by total_spent desc
limit 10;

-- 3
set @target_year=2021;
with monthly as (
select year(`datetime`) as yr,
month(`datetime`) as mon,
sum(amount) as revenue,0 as expense
from clinic_sales where year(`datetime`)=@target_year
group by year(`datetime`),month(`datetime`)
union all

select year(`datetime`) as yr,
month(`datetime`) as mon,
sum(amount) as revenue,0 as expense
from expenses where year(`datetime`)=@target_year
group by year(`datetime`),month(`datetime`) ),

agg as (
select yr,mon,sum(revenue) as revenue,
sum(expense) as expense from monthly 
group by yr,mon)
select yr as year,mon as month,revenue,expense,
revenue -expense as profit,
case when(revenue-expense)> 0 then 'profitable' 
else 'not-nofitable'
end as status
from agg  order by mon;

-- 4

SET @target_year  = 2021;
SET @target_month = 9;  

WITH clinic_month AS (
    -- Revenue per clinic
    select cid,
        YEAR(`datetime`)  AS yr,
        MONTH(`datetime`) AS mon,
        SUM(amount)       AS revenue,
        0                 AS expense
    FROM clinic_sales
    WHERE YEAR(`datetime`) = @target_year
      AND MONTH(`datetime`) = @target_month
    GROUP BY cid, YEAR(`datetime`), MONTH(`datetime`)

    UNION ALL select cid,
        YEAR(`datetime`)  AS yr,
        MONTH(`datetime`) AS mon,
        0                 AS revenue,
        SUM(amount)       AS expense
    FROM expenses
    WHERE YEAR(`datetime`) = @target_year
      AND MONTH(`datetime`) = @target_month
    GROUP BY cid, YEAR(`datetime`), MONTH(`datetime`)
),
clinic_profit AS (select cid,yr,mon,
SUM(revenue) AS revenue,SUM(expense) AS expense,
SUM(revenue) - SUM(expense) AS profit
    FROM clinic_month
    GROUP BY cid, yr, mon
),
ranked AS (select cp.cid,cp.yr,cp.mon,cp.profit,cl.city,
cl.clinic_name,
RANK() OVER (PARTITION BY cl.city
ORDER BY cp.profit DESC) AS profit_rank
FROM clinic_profit AS cp
JOIN clinics AS cl
ON cp.cid = cl.cid
)
select city,cid,clinic_name,yr AS year,mon  AS month,profit
FROM ranked
WHERE profit_rank = 1
ORDER BY city, clinic_name;

-- 5

SET @target_year  = 2021;
SET @target_month = 9;

WITH clinic_month AS (
    select cid,YEAR(`datetime`)  AS yr,
        MONTH(`datetime`) AS mon,
        SUM(amount)       AS revenue,
        0                 AS expense
    FROM clinic_sales
    WHERE YEAR(`datetime`) = @target_year
      AND MONTH(`datetime`) = @target_month
    GROUP BY cid, YEAR(`datetime`), MONTH(`datetime`)

    UNION ALL

    select cid,YEAR(`datetime`)  AS yr,
	MONTH(`datetime`) AS mon,0  AS revenue,
	SUM(amount)AS expense
    FROM expenses
    WHERE YEAR(`datetime`) = @target_year
      AND MONTH(`datetime`) = @target_month
    GROUP BY cid, YEAR(`datetime`), MONTH(`datetime`)
),
clinic_profit AS (
    select cid,yr,mon,
        SUM(revenue) AS revenue,
        SUM(expense) AS expense,
        SUM(revenue) - SUM(expense) AS profit
    FROM clinic_month
    GROUP BY cid, yr, mon
),
ranked AS (
    SELECT cp.cid,cp.yr,cp.mon,cp.profit,cl.state,cl.clinic_name,
        DENSE_RANK() OVER (
            PARTITION BY cl.state
            ORDER BY cp.profit ASC
        ) AS profit_rank
    FROM clinic_profit AS cp
    JOIN clinics AS cl
        ON cp.cid = cl.cid
)
SELECT state,cid,clinic_name,yr AS year,mon AS month,
    profit
FROM ranked
WHERE profit_rank = 2
ORDER BY state, profit, clinic_name;
