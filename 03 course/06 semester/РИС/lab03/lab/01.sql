-- на main и remote сделать user1 от лица SYSTEM
CREATE USER user1 IDENTIFIED BY user1_pass;
GRANT CREATE SESSION, CREATE TABLE, CREATE DATABASE LINK TO user1;
GRANT UNLIMITED TABLESPACE TO user1;

-- на стороне main от user1
CREATE DATABASE LINK remote_user1_link
CONNECT TO user1 IDENTIFIED BY user1_pass
USING '(DESCRIPTION=
         (ADDRESS=(PROTOCOL=TCP)(HOST=oracle-remote)(PORT=1521))
         (CONNECT_DATA=(SERVICE_NAME=FREEPDB1))
       )';
       
SELECT * FROM dual@remote_user1_link;

CREATE TABLE main_products (
    id        NUMBER PRIMARY KEY,
    name      VARCHAR2(100) NOT NULL,
    price     NUMBER NOT NULL CHECK (price >= 0)
);

-- на стороне remote от user1
CREATE TABLE remote_products (
    id        NUMBER PRIMARY KEY,
    name      VARCHAR2(100) NOT NULL,
    price     NUMBER NOT NULL CHECK (price >= 0)
);

-- на стороне main от user1
INSERT INTO main_products VALUES (1, 'Main item 1', 100);
INSERT INTO main_products VALUES (2, 'Main item 2', 200);
INSERT INTO remote_products@remote_user1_link VALUES (1, 'Remote item 1', 1000);
INSERT INTO remote_products@remote_user1_link VALUES (2, 'Remote item 2', 2000);
COMMIT;

-- DDL-операции нельзя на удалённых объектах, поэтому
-- для очистки таблицы на main от user1 подключении
TRUNCATE TABLE main_products;
-- для очистки таблицы на remote от user1 подключении
TRUNCATE TABLE remote_products;