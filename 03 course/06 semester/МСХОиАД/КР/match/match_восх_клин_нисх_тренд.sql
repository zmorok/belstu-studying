SELECT
    symbol,
    start_date,
    end_date,
    h1_date, h1_price,
    l1_date, l1_price,
    h2_date, h2_price,
    l2_date, l2_price,
    h3_date, h3_price,
    l3_date, l3_price
FROM ticker
MATCH_RECOGNIZE (
    PARTITION BY symbol
    ORDER BY tstamp
    MEASURES
        FIRST(H1.tstamp) AS start_date,
        LAST(L3.tstamp)  AS end_date,
        H1.tstamp AS h1_date, H1.price AS h1_price,
        L1.tstamp AS l1_date, L1.price AS l1_price,
        H2.tstamp AS h2_date, H2.price AS h2_price,
        L2.tstamp AS l2_date, L2.price AS l2_price,
        H3.tstamp AS h3_date, H3.price AS h3_price,
        L3.tstamp AS l3_date, L3.price AS l3_price
    ONE ROW PER MATCH
    AFTER MATCH SKIP PAST LAST ROW
    PATTERN (P1+ P2+ P3+ U1+ H1 D1+ L1 U2+ H2 D2+ L2 U3+ H3 D3+ L3)
    DEFINE
        P1 AS P1.price < PREV(P1.price),
        P2 AS P2.price < PREV(P2.price),
        P3 AS P3.price < PREV(P3.price),

        U1 AS U1.price > PREV(U1.price),
        H1 AS H1.price > PREV(H1.price),
        D1 AS D1.price < PREV(D1.price),
        L1 AS L1.price < PREV(L1.price),

        U2 AS U2.price > PREV(U2.price),
        H2 AS H2.price > H1.price,

        D2 AS D2.price < PREV(D2.price),
        L2 AS L2.price > L1.price
              AND (H2.price - L2.price) < (H1.price - L1.price),

        U3 AS U3.price > PREV(U3.price),
        H3 AS H3.price > H2.price,

        D3 AS D3.price < PREV(D3.price),
        L3 AS L3.price > L2.price
              AND (H3.price - L3.price) < (H2.price - L2.price)
)
ORDER BY symbol, start_date;