-- вложенная коллекция видов услуг
CREATE OR REPLACE TYPE rental_kind_ntt AS TABLE OF rental_kind_t;
/

-- элемент для K1
CREATE OR REPLACE TYPE service_k1_t AS OBJECT (
    service_id     NUMBER,
    service_title  VARCHAR2(200),
    k2             rental_kind_ntt,

    MAP MEMBER FUNCTION map_key RETURN NUMBER
);
/

CREATE OR REPLACE TYPE BODY service_k1_t AS
    MAP MEMBER FUNCTION map_key RETURN NUMBER
    IS BEGIN RETURN service_id; END;
END;
/

-- тип коллекции K1
CREATE OR REPLACE TYPE service_k1_ntt AS TABLE OF service_k1_t;
/

-- коллекция K1 с nested K2
CREATE TABLE k1_services OF service_k1_t (
    CONSTRAINT pk_k1_services PRIMARY KEY (service_id)
)
NESTED TABLE k2 STORE AS k1_services_k2_nt;
/


INSERT INTO k1_services
SELECT service_k1_t(
           s.service_id,
           s.service_title,
           CAST(
               MULTISET(
                   SELECT VALUE(k)
                   FROM rental_kinds_objtab k
                   WHERE REF(k) = s.kind_ref
               ) AS rental_kind_ntt
           )
       )
FROM rental_services_objtab s;
/

COMMIT;
/

-- b) пересекающиеся элементы из K1 и K2
SELECT a.service_id    AS service_1_id,
       a.service_title AS service_1_title,
       b.service_id    AS service_2_id,
       b.service_title AS service_2_title
FROM k1_services a
JOIN k1_services b
  ON a.service_id < b.service_id
WHERE CARDINALITY(a.k2 MULTISET INTERSECT DISTINCT b.k2) > 0;
/

-- c) является ли произвольный элемент членом коллекции K1
SET SERVEROUTPUT ON;
DECLARE
    v_k1   service_k1_ntt;
    v_elem service_k1_t;
BEGIN
    SELECT VALUE(s) BULK COLLECT INTO v_k1 FROM k1_services s;

    v_elem := service_k1_t(1, 'Любое имя', rental_kind_ntt());

    IF v_elem MEMBER OF v_k1 THEN DBMS_OUTPUT.PUT_LINE('Элемент входит в K1');
    ELSE DBMS_OUTPUT.PUT_LINE('Элемент НЕ входит в K1');
    END IF;
END;
/

-- d) пустые коллекции
INSERT INTO k1_services
VALUES (service_k1_t(-1,'Услуга без вида',rental_kind_ntt())); /

SELECT service_id, service_title
FROM k1_services
WHERE k2 IS EMPTY;
/

ROLLBACK; /

-- e) обмен атбрибутами K2 у двух элементов K1
DECLARE
    v_title_1 VARCHAR2(200);
    v_title_2 VARCHAR2(200);

    v_k2_1 rental_kind_ntt;
    v_k2_2 rental_kind_ntt;

    PROCEDURE print_k2(p_service_id NUMBER, p_service_title VARCHAR2, p_k2 rental_kind_ntt)
    IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('K1 элемент: service_id = ' || p_service_id || ', service_title = ' || p_service_title);
        IF p_k2 IS NULL OR p_k2.COUNT = 0 THEN DBMS_OUTPUT.PUT_LINE('  K2: пустая коллекция');
        ELSE
            DBMS_OUTPUT.PUT_LINE('  K2:');
            FOR i IN 1 .. p_k2.COUNT LOOP
                DBMS_OUTPUT.PUT_LINE('    [' || i || '] kind_id = ' || p_k2(i).kind_id || ', kind_name = ' || p_k2(i).kind_name);
            END LOOP;
        END IF;

        DBMS_OUTPUT.PUT_LINE('----------------------------------------');
    END;
BEGIN
    SELECT service_title, k2 INTO v_title_1, v_k2_1 FROM k1_services WHERE service_id = 1;
    SELECT service_title, k2 INTO v_title_2, v_k2_2 FROM k1_services WHERE service_id = 2;

    DBMS_OUTPUT.PUT_LINE('ДО ОБМЕНА');
    DBMS_OUTPUT.PUT_LINE('========================================');
    print_k2(1, v_title_1, v_k2_1);
    print_k2(2, v_title_2, v_k2_2);

    UPDATE k1_services SET k2 = v_k2_2 WHERE service_id = 1;
    UPDATE k1_services SET k2 = v_k2_1 WHERE service_id = 2;

    SELECT service_title, k2 INTO v_title_1, v_k2_1 FROM k1_services WHERE service_id = 1;
    SELECT service_title, k2 INTO v_title_2, v_k2_2 FROM k1_services WHERE service_id = 2;

    DBMS_OUTPUT.PUT_LINE('ПОСЛЕ ОБМЕНА');
    DBMS_OUTPUT.PUT_LINE('========================================');
    print_k2(1, v_title_1, v_k2_1);
    print_k2(2, v_title_2, v_k2_2);

    ROLLBACK;
END;
/

-- преобразование
-- K2 к коллекции другого типа
CREATE OR REPLACE TYPE kind_name_ntt AS TABLE OF VARCHAR2(80);
/

SELECT s.service_id,
       s.service_title,
       CAST(
           MULTISET(
               SELECT k.kind_name FROM TABLE(s.k2) k
           ) AS kind_name_ntt
       ) AS kind_names
FROM k1_services s;
/

-- коллекции к реляционным данным
SELECT s.service_id, s.service_title, k.kind_id, k.kind_name
FROM k1_services s, TABLE(s.k2) k;
/




DECLARE
    v_k1 service_k1_t;
BEGIN
    v_k1 := service_k1_t(
        1001,
        'Тестовая услуга аренды',
        rental_kind_ntt(
            rental_kind_t(1, 'Квартира'),
            rental_kind_t(2, 'Дом'),
            rental_kind_t(3, 'Апартаменты')
        )
    );

    DBMS_OUTPUT.PUT_LINE('Создан объект K1:');
    DBMS_OUTPUT.PUT_LINE('service_id = ' || v_k1.service_id);
    DBMS_OUTPUT.PUT_LINE('service_title = ' || v_k1.service_title);
    DBMS_OUTPUT.PUT_LINE('Количество элементов в K2 = ' || v_k1.k2.COUNT);
    
    DBMS_OUTPUT.PUT_LINE('CARDINALITY = ' || CARDINALITY(v_k1.k2));

    FOR i IN 1 .. v_k1.k2.COUNT LOOP
        DBMS_OUTPUT.PUT_LINE(
            'K2[' || i || '] -> kind_id = ' || v_k1.k2(i).kind_id ||
            ', kind_name = ' || v_k1.k2(i).kind_name
        );
    END LOOP;
END;
/