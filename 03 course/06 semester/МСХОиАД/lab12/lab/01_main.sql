-- издатель main
-- SYS main
CREATE USER main_user IDENTIFIED BY main_pass_123;

GRANT CREATE SESSION TO main_user;
GRANT CREATE TABLE TO main_user;
GRANT CREATE SEQUENCE TO main_user;
GRANT UNLIMITED TABLESPACE TO main_user;
GRANT CREATE MATERIALIZED VIEW TO main_user;
GRANT CREATE DATABASE LINK TO main_user;

-- теперь переключение на 
-- CONNECT main_user/main_pass_123@localhost:1523/FREEPDB1;

CREATE TABLE products (
    id NUMBER PRIMARY KEY,
    name VARCHAR2(100),
    price NUMBER(10,2),
    updated_at TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- DROP TABLE products PURGE;

INSERT INTO products (id, name, price) VALUES (1, 'Клавиатура', 2500);
INSERT INTO products (id, name, price) VALUES (2, 'Мышь', 1200);
INSERT INTO products (id, name, price) VALUES (3, 'Монитор', 15000);

COMMIT;

SELECT * FROM products;

-- подписчик main
-- SYS main
CREATE USER repl_user IDENTIFIED BY repl_pass_123;

GRANT CREATE SESSION TO repl_user;
GRANT SELECT ON main_user.products TO repl_user;