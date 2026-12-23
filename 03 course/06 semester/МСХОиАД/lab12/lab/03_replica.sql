-- oracle-main user
INSERT INTO products (id, name, price) VALUES (6, 'мммм', 75000);
INSERT INTO products (id, name, price) VALUES (7, '82347238', 500);

COMMIT;

SELECT * FROM products;
-- TRUNCATE TABLE products;

-- oracle-remote user
SELECT * FROM products_snapshot;  -- старый снимок

BEGIN
  DBMS_MVIEW.REFRESH('PRODUCTS_SNAPSHOT', 'C');  -- насильное обновление
END;
/

SELECT * FROM products_snapshot; -- новый снимок

select * from user_recyclebin;