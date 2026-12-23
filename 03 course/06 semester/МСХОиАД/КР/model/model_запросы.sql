-- =========================================================
-- SELECT-запросы для расчёта плана продаж на 2023 год
-- Таблица: all_sales
-- Все решения построены через MODEL
-- =========================================================

-- =========================================================
-- а) Для сотрудников 21-22 план на 10% больше,
--    для остальных — на 5% больше относительно
--    аналогичного месяца 2022 года
-- =========================================================
SELECT
    year,
    month,
    prd_type_id,
    emp_id,
    amount AS plan_amount
FROM (
    SELECT
        month,
        year,
        prd_type_id,
        emp_id,
        amount
    FROM all_sales
    WHERE year = 2022
    MODEL
        PARTITION BY (emp_id, prd_type_id)
        DIMENSION BY (month, year)
        MEASURES (amount)
        RULES (
            amount[FOR month FROM 1 TO 12 INCREMENT 1, 2023] =
                ROUND(
                    amount[CV(month), 2022] *
                    CASE
                        WHEN CV(emp_id) IN (21, 22) THEN 1.10
                        ELSE 1.05
                    END
                , 2)
        )
)
WHERE year = 2023
ORDER BY emp_id, prd_type_id, month;


-- =========================================================
-- б) Для всех сотрудников план равен среднему значению
--    продаж за предыдущие 3 месяца.
--
--    Используется FOR month FROM 1 TO 12 INCREMENT 1.
--    Для января, февраля и марта берутся только доступные
--    предыдущие месяцы 2022 года:
--      1 -> только январь 2022
--      2 -> январь-февраль 2022
--      3 -> январь-март 2022
--    Начиная с апреля:
--      avg(month-3, month-2, month-1)
--
--    Здесь нельзя нормально сделать ещё один FOR внутри
--    формулы для «трёх предыдущих месяцев», поэтому проще
--    и корректнее использовать CV(month)-1, -2, -3 и NVL.
-- =========================================================
SELECT
    year,
    month,
    prd_type_id,
    emp_id,
    amount AS plan_amount
FROM (
    SELECT
        month,
        year,
        prd_type_id,
        emp_id,
        amount
    FROM all_sales
    WHERE year = 2022
    MODEL
        PARTITION BY (emp_id, prd_type_id)
        DIMENSION BY (month, year)
        MEASURES (amount)
        RULES SEQUENTIAL ORDER (
            amount[FOR month FROM 1 TO 12 INCREMENT 1, 2023] =
                ROUND(
                    (
                        CASE
                            WHEN CV(month) = 1 THEN
                                amount[10, 2022] + amount[11, 2022] + amount[12, 2022]
                            WHEN CV(month) = 2 THEN
                                amount[11, 2022] + amount[12, 2022] + amount[1, 2023]
                            WHEN CV(month) = 3 THEN
                                amount[12, 2022] + amount[1, 2023] + amount[2, 2023]
                            ELSE
                                amount[CV(month)-3, 2023] +
                                amount[CV(month)-2, 2023] +
                                amount[CV(month)-1, 2023]
                        END
                    ) / 3
                , 2)
        )
)
WHERE year = 2023
ORDER BY emp_id, prd_type_id, month;


-- =========================================================
-- в) Для каждого сотрудника план вычисляется как:
--    собственная продажа + половина разницы до максимальной
--    продажи по тому же товару в том же месяце
--
--    Формула:
--    amount + (max_amount - amount) / 2
-- =========================================================
SELECT
    year,
    month,
    prd_type_id,
    emp_id,
    amount AS plan_amount
FROM (
    SELECT
        month,
        year,
        prd_type_id,
        emp_id,
        amount,
        max_amt
    FROM (
        SELECT
            month,
            year,
            prd_type_id,
            emp_id,
            amount,
            MAX(amount) OVER (
                PARTITION BY year, month, prd_type_id
            ) AS max_amt
        FROM all_sales
        WHERE year = 2022
    )
    MODEL
        PARTITION BY (emp_id, prd_type_id)
        DIMENSION BY (month, year)
        MEASURES (amount, max_amt)
        RULES (
            amount[FOR month FROM 1 TO 12 INCREMENT 1, 2023] =
                ROUND(
                    amount[CV(month), 2022]
                    + (max_amt[CV(month), 2022] - amount[CV(month), 2022]) / 2
                , 2)
        )
)
WHERE year = 2023
ORDER BY emp_id, prd_type_id, month;
