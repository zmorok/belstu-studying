-- для демонстрации разных хостов
-- делается от лица user1 как на main, так на remote
select
    sys_context('USERENV', 'SERVER_HOST') || CHR(9) ||
    sys_context('USERENV', 'PID') || CHR(9) ||
    sys_context('USERENV', 'IP_ADDRESS') as "HOST        PID  IP"
from dual;


-- на стороне main от user1
-- 6.1 INSERT/INSERT
INSERT INTO main_products (id, name, price) VALUES (10, 'Main insert', 500);
INSERT INTO remote_products@remote_user1_link (id, name, price) VALUES (10, 'Remote insert', 1500);
COMMIT;

SELECT * FROM main_products UNION ALL SELECT * FROM remote_products@remote_user1_link;

-- 6.2 INSERT/UPDATE
INSERT INTO main_products (id, name, price) VALUES (11, 'Main insert 2', 700);
UPDATE remote_products@remote_user1_link SET price = price + 300 WHERE id = 1;
COMMIT;

SELECT * FROM main_products UNION ALL SELECT * FROM remote_products@remote_user1_link;

-- 6.3 UPDATE/INSERT
UPDATE main_products SET price = price + 50 WHERE id = 1;
INSERT INTO remote_products@remote_user1_link (id, name, price) VALUES (12, 'Remote insert 3', 2200);
COMMIT;

SELECT * FROM main_products UNION ALL SELECT * FROM remote_products@remote_user1_link;

-- 7 
-- моделируем вставку отрицательного значения во вторую строку
INSERT INTO main_products (id, name, price) VALUES (20, 'Will rollback', 999);
INSERT INTO remote_products@remote_user1_link (id, name, price) VALUES (20, 'Bad remote row', -50);
ROLLBACK;

SELECT * FROM main_products UNION ALL SELECT * FROM remote_products@remote_user1_link;

-- 8
-- моделируем блокировку данных
-- НА СТОРОНЕ REMOTE
UPDATE remote_products SET price = price + 100 WHERE id = 1;
-- без commit
select * from remote_products WHERE id = 1;


-- НА СТОРОНЕ MAIN
UPDATE remote_products@remote_user1_link SET price = price + 500 WHERE id = 1;
-- попадаем в блокировку
-- для отмены блокировки
-- НА СТОРОНЕ REMOTE
ROLLBACK;
-- выполниться update с main, что тоже приведёт к блокировке строки
-- но уже для remote, поэтому для отмены блокировки нужно ещё раз
ROLLBACK;

select * from remote_products@remote_user1_link WHERE id = 1;