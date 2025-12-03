-- 1 ans

select user_id,room_no
FROM (SELECT u.user_id,b.room_no,
ROW_NUMBER() OVER (PARTITION BY u.user_id
ORDER BY b.booking_date DESC) AS rn
FROM users u LEFT JOIN bookings b ON b.user_id = u.user_id) t
WHERE rn = 1;

-- 2 

select b.booking_id,
    SUM(bc.item_quantity * i.item_rate) AS total_billing_amount
FROM bookings b
JOIN booking_commercials bc ON bc.booking_id = b.booking_id
JOIN items i ON i.item_id = bc.item_id
WHERE b.booking_date >= '2021-11-01'
  AND b.booking_date <  '2021-12-01'
GROUP BY b.booking_id;

-- 3 ans

select bc.bill_id,
SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON i.item_id = bc.item_id
WHERE bc.bill_date >= '2021-10-01'
  AND bc.bill_date <  '2021-11-01'
GROUP BY bc.bill_id
HAVING SUM(bc.item_quantity * i.item_rate) > 1000;

WITH monthly_item_qty AS (
select  EXTRACT(YEAR  FROM bc.bill_date) AS yr,
        EXTRACT(MONTH FROM bc.bill_date) AS mon,
bc.item_id,i.item_name,
SUM(bc.item_quantity) AS total_qty FROM booking_commercials bc
JOIN items i ON i.item_id = bc.item_id
WHERE bc.bill_date >= '2021-01-01' AND bc.bill_date <  '2022-01-01'
GROUP BY EXTRACT(YEAR  FROM bc.bill_date),EXTRACT(MONTH FROM bc.bill_date),
bc.item_id,i.item_name),
ranked AS (select yr,mon,item_id,item_name,total_qty,
RANK() OVER (PARTITION BY yr, mon ORDER BY total_qty DESC) AS rnk_desc,
RANK() OVER (PARTITION BY yr, mon ORDER BY total_qty ASC)  AS rnk_asc
FROM monthly_item_qty)
select yr,mon,item_id,item_name,total_qty,
CASE WHEN rnk_desc = 1 THEN 'MOST_ORDERED'
WHEN rnk_asc  = 1 THEN 'LEAST_ORDERED'
END AS order_type
FROM ranked WHERE rnk_desc = 1 OR rnk_asc = 1
ORDER BY yr, mon, order_type, item_id;

-- 5

WITH bill_amounts AS (
    select
        EXTRACT(YEAR  FROM bc.bill_date) AS yr,
        EXTRACT(MONTH FROM bc.bill_date) AS mon,
        bc.bill_id,
        b.user_id,
        SUM(bc.item_quantity * i.item_rate) AS bill_amount
    FROM booking_commercials bc
    JOIN items i
        ON i.item_id = bc.item_id
    JOIN bookings b
        ON b.booking_id = bc.booking_id
    WHERE bc.bill_date >= '2021-01-01'
      AND bc.bill_date <  '2022-01-01'
    GROUP BY
        EXTRACT(YEAR  FROM bc.bill_date),
        EXTRACT(MONTH FROM bc.bill_date),
        bc.bill_id,
        b.user_id
),
ranked AS (
    select yr,mon,bill_id,user_id,bill_amount,
        DENSE_RANK() OVER (
            PARTITION BY yr, mon
            ORDER BY bill_amount DESC
        ) AS bill_rank
    FROM bill_amounts
)
SELECT r.yr,r.mon,r.bill_id,r.bill_amount,u.user_id,u.name
FROM ranked r
JOIN users u
    ON u.user_id = r.user_id
WHERE r.bill_rank = 2
ORDER BY r.yr, r.mon, r.bill_amount DESC;

