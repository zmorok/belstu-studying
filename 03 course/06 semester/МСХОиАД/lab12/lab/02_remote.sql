-- SYS remote
GRANT CREATE SESSION TO remote_user;
GRANT CREATE TABLE TO remote_user;
GRANT CREATE MATERIALIZED VIEW TO remote_user;
GRANT CREATE DATABASE LINK TO remote_user;
GRANT UNLIMITED TABLESPACE TO remote_user;

-- CONNECT remote_user/remote_pass_123@localhost:1524/FREEPDB1;

CREATE DATABASE LINK main_db_link
CONNECT TO repl_user IDENTIFIED BY repl_pass_123
USING '(DESCRIPTION=
  (ADDRESS=(PROTOCOL=TCP)(HOST=oracle-main)(PORT=1521))
  (CONNECT_DATA=(SERVICE_NAME=FREEPDB1))
)';

SELECT * FROM main_user.products@main_db_link;

-- DROP MATERIALIZED VIEW products_snapshot;
-- материализованное представление для реплики
/*
CREATE MATERIALIZED VIEW products_snapshot
BUILD IMMEDIATE
REFRESH COMPLETE
START WITH SYSDATE
NEXT SYSDATE + (10/86400)
AS
SELECT id, name, price, updated_at
FROM main_user.products@main_db_link;
*/

CREATE MATERIALIZED VIEW products_snapshot
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT id, name, price, updated_at
FROM main_user.products@main_db_link;

SELECT * FROM products_snapshot;