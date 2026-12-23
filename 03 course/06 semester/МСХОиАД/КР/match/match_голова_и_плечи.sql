SELECT
    symbol,
    ls_date,
    ls_price,
    t1_date,
    t1_price,
    h_date,
    h_price,
    t2_date,
    t2_price,
    rs_date,
    rs_price,
    b_date,
    b_price
FROM ticker
MATCH_RECOGNIZE (
    PARTITION BY symbol
    ORDER BY tstamp
    MEASURES
        FIRST(LS.tstamp)   AS ls_date,
        FIRST(LS.price)    AS ls_price,
        FIRST(T1.tstamp)   AS t1_date,
        FIRST(T1.price)    AS t1_price,
        FIRST(H.tstamp)    AS h_date,
        FIRST(H.price)     AS h_price,
        FIRST(T2.tstamp)   AS t2_date,
        FIRST(T2.price)    AS t2_price,
        FIRST(RS.tstamp)   AS rs_date,
        FIRST(RS.price)    AS rs_price,
        FIRST(B.tstamp)    AS b_date,
        FIRST(B.price)     AS b_price
    ONE ROW PER MATCH
    AFTER MATCH SKIP PAST LAST ROW
    PATTERN (UP1+ LS DOWN1+ T1 UP2+ H DOWN2+ T2 UP3+ RS DOWN3+ B)
    DEFINE
        LS AS LS.price > PREV(LS.price),
        T1 AS T1.price < PREV(T1.price),
        H AS H.price > LS.price AND H.price > PREV(H.price),
        T2 AS T2.price < PREV(T2.price),

        RS AS RS.price < H.price AND RS.price >= LS.price * 0.8
              AND RS.price <= LS.price * 1.2
              AND RS.price > PREV(RS.price),
              

        B AS B.price < LEAST(T1.price, T2.price)
)
ORDER BY symbol, ls_date;
------------------------------------
------------------------------------
------------------------------------
------------------------------------
------------------------------------
------------------------------------
------------------------------------
------------------------------------
select * from ticker
match_recognize (
    partition by symbol
    order by tstamp
    measures
        STRT.tstamp as start_tstamp,
        LAST(UP.tstamp) as  up_tstamp,
        LAST(DOWN.tstamp) as  bottom_tstamp
    one row per match
    after match skip to last UP
    pattern (STRT UP+ DOWN+)
    define
        DOWN as price  < prev(price),
        UP as  price > prev(price)
)  mr
order by mr.symbol, mr.start_tstamp;