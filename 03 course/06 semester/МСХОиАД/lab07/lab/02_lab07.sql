with cte_data as
(
    SELECT 
        user_id,
        booking_id,
        EXTRACT(MONTH FROM start_date) as m,
        EXTRACT(YEAR  FROM start_date) as y,
        amount
    FROM bookings
)
select * from 
(
    SELECT 
        user_id, booking_id, m, y, amount
    FROM cte_data
    MODEL
        PARTITION BY (user_id, booking_id)
        DIMENSION BY (m, y)
        MEASURES (amount)
        (amount[FOR m FROM 1 TO 12 INCREMENT 1, 2027] = amount[cv(), 2026] * 1.1)
)
where amount is not null
ORDER BY user_id, booking_id, m, y;

----------------------------------------------------

WITH service_stats AS (
    SELECT
        t.name AS service_type,
        TRUNC(b.created_at, 'MM') AS month_dt,
        COUNT(*) AS service_cnt
    FROM Bookings b
    JOIN Houses h
      ON h.house_id = b.house_id
    JOIN Types t
      ON t.type_id = h.type_id
    GROUP BY
        t.name,
        TRUNC(b.created_at, 'MM')
)
SELECT
    service_type,
    a_month,
    b_month,
    c_month,
    a_cnt,
    b_cnt,
    c_cnt
FROM service_stats
MATCH_RECOGNIZE (
    PARTITION BY service_type
    ORDER BY month_dt
    MEASURES
        A.month_dt AS a_month,
        B.month_dt AS b_month,
        C.month_dt AS c_month,
        A.service_cnt AS a_cnt,
        B.service_cnt AS b_cnt,
        C.service_cnt AS c_cnt
    ONE ROW PER MATCH
    PATTERN (A B C)
    DEFINE
        B AS B.service_cnt > A.service_cnt,
        C AS C.service_cnt < B.service_cnt
)
ORDER BY service_type, a_month;
