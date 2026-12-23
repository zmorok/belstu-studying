-- =======================
-- ТИП ВИД УСЛУГИ ИЗ TYPES
-- =======================
CREATE OR REPLACE TYPE rental_kind_t AS OBJECT (
    kind_id    NUMBER,
    kind_name  VARCHAR2(80),

    CONSTRUCTOR FUNCTION rental_kind_t(
        p_kind_id   NUMBER,
        p_kind_name VARCHAR2
    ) RETURN SELF AS RESULT,

    MAP MEMBER FUNCTION map_value RETURN VARCHAR2,
    MEMBER FUNCTION get_info RETURN VARCHAR2,
    MEMBER PROCEDURE rename_kind(p_new_name VARCHAR2)
);
/

CREATE OR REPLACE TYPE BODY rental_kind_t AS

    CONSTRUCTOR FUNCTION rental_kind_t(
        p_kind_id   NUMBER,
        p_kind_name VARCHAR2
    ) RETURN SELF AS RESULT
    IS
    BEGIN
        SELF.kind_id   := p_kind_id;
        SELF.kind_name := p_kind_name;
        RETURN;
    END;

    MAP MEMBER FUNCTION map_value RETURN VARCHAR2
    IS
    BEGIN
        RETURN kind_name;
    END;

    MEMBER FUNCTION get_info RETURN VARCHAR2
    IS
    BEGIN
        RETURN 'Вид услуги #' || kind_id || ': ' || kind_name;
    END;

    MEMBER PROCEDURE rename_kind(
        p_new_name VARCHAR2
    )
    IS
    BEGIN
        SELF.kind_name := p_new_name;
    END;

END;
/

-- ===========================
-- ТИП УСЛУГА АРЕНДЫ ИЗ HOUSES
-- ===========================
CREATE OR REPLACE TYPE rental_service_t AS OBJECT (
    service_id       NUMBER,
    owner_id         NUMBER,
    city_id          NUMBER,
    district_id      NUMBER,
    service_title    VARCHAR2(200),
    rooms_cnt        NUMBER,
    area_value       NUMBER,
    rental_mode      NUMBER,
    price_value      NUMBER,
    deposit_value    NUMBER,
    status_value     NUMBER,
    kind_ref         REF rental_kind_t,

    CONSTRUCTOR FUNCTION rental_service_t(
        p_service_id    NUMBER,
        p_owner_id      NUMBER,
        p_city_id       NUMBER,
        p_district_id   NUMBER,
        p_service_title VARCHAR2,
        p_rooms_cnt     NUMBER,
        p_area_value    NUMBER,
        p_rental_mode   NUMBER,
        p_price_value   NUMBER,
        p_deposit_value NUMBER,
        p_status_value  NUMBER,
        p_kind_ref      REF rental_kind_t
    ) RETURN SELF AS RESULT,

    ORDER MEMBER FUNCTION compare(other rental_service_t) RETURN INTEGER,
    MEMBER FUNCTION get_total_cost RETURN NUMBER,
    MEMBER FUNCTION get_summary RETURN VARCHAR2,
    MEMBER PROCEDURE change_price(p_new_price NUMBER)
);
/

CREATE OR REPLACE TYPE BODY rental_service_t AS

    CONSTRUCTOR FUNCTION rental_service_t(
        p_service_id    NUMBER,
        p_owner_id      NUMBER,
        p_city_id       NUMBER,
        p_district_id   NUMBER,
        p_service_title VARCHAR2,
        p_rooms_cnt     NUMBER,
        p_area_value    NUMBER,
        p_rental_mode   NUMBER,
        p_price_value   NUMBER,
        p_deposit_value NUMBER,
        p_status_value  NUMBER,
        p_kind_ref      REF rental_kind_t
    ) RETURN SELF AS RESULT
    IS
    BEGIN
        SELF.service_id    := p_service_id;
        SELF.owner_id      := p_owner_id;
        SELF.city_id       := p_city_id;
        SELF.district_id   := p_district_id;
        SELF.service_title := p_service_title;
        SELF.rooms_cnt     := p_rooms_cnt;
        SELF.area_value    := p_area_value;
        SELF.rental_mode   := p_rental_mode;
        SELF.price_value   := p_price_value;
        SELF.deposit_value := p_deposit_value;
        SELF.status_value  := p_status_value;
        SELF.kind_ref      := p_kind_ref;
        RETURN;
    END;

    ORDER MEMBER FUNCTION compare(
        other rental_service_t
    ) RETURN INTEGER
    IS
    BEGIN
        IF SELF.price_value < other.price_value THEN
            RETURN -1;
        ELSIF SELF.price_value > other.price_value THEN
            RETURN 1;
        ELSE
            IF SELF.service_title < other.service_title THEN
                RETURN -1;
            ELSIF SELF.service_title > other.service_title THEN
                RETURN 1;
            ELSE
                RETURN 0;
            END IF;
        END IF;
    END;

    MEMBER FUNCTION get_total_cost RETURN NUMBER
    IS
    BEGIN
        RETURN NVL(price_value, 0) + NVL(deposit_value, 0);
    END;

    MEMBER FUNCTION get_summary RETURN VARCHAR2
    IS
    BEGIN
        RETURN 'Услуга #' || service_id ||
               ': ' || service_title ||
               ', цена=' || price_value ||
               ', залог=' || deposit_value;
    END;

    MEMBER PROCEDURE change_price(
        p_new_price NUMBER
    )
    IS
    BEGIN
        SELF.price_value := p_new_price;
    END;

END;
/

-- =================
-- ОБЪЕКТНЫЕ ТАБЛИЦЫ
-- =================

-- виды услуг
CREATE TABLE rental_kinds_objtab OF rental_kind_t (
    CONSTRAINT pk_rental_kinds_objtab PRIMARY KEY (kind_id),
    CONSTRAINT uq_rental_kinds_objtab_name UNIQUE (kind_name)
);
/

-- услуги аренды
CREATE TABLE rental_services_objtab OF rental_service_t (
    CONSTRAINT pk_rental_services_objtab PRIMARY KEY (service_id),
    SCOPE FOR (kind_ref) IS rental_kinds_objtab
);
/

-- =====================================
-- КОПИРОВАНИЕ ИЗ РЕЛЯЦИОНОВ В ОБЪЕКТНЫЕ
-- =====================================
INSERT INTO rental_kinds_objtab
SELECT rental_kind_t(type_id, name)
FROM Types;
/

INSERT INTO rental_services_objtab
SELECT rental_service_t(
           h.house_id,
           h.owner_id,
           h.city_id,
           h.district_id,
           h.title,
           h.rooms,
           h.area,
           h.type_of_rental,
           h.price,
           h.deposit,
           h.status,
           (SELECT REF(k)
              FROM rental_kinds_objtab k
             WHERE k.kind_id = h.type_id)
       )
FROM Houses h;
/

-- ====================
-- ДЕМОНСТРАЦИЯ МЕТОДОВ
-- ====================
-- функция
SELECT s.service_id,
       s.get_total_cost() AS total_cost,
       s.get_summary()    AS summary
FROM rental_services_objtab s;
/

-- процедура
DECLARE
    v_service rental_service_t;
BEGIN
    SELECT VALUE(s)
    INTO v_service
    FROM rental_services_objtab s
    WHERE s.service_id = 1;

    v_service.change_price(999);

    UPDATE rental_services_objtab s
    SET VALUE(s) = v_service
    WHERE s.service_id = 1;

    ROLLBACK;
END;
/

-- сравнение через order
SELECT s1.service_id AS service1, 
        s1.service_title as title1,
        s2.service_id AS service2,
        s2.service_title as title2
FROM rental_services_objtab s1, rental_services_objtab s2
WHERE s1.service_id < s2.service_id;
/

-- =======================
-- ОБЪЕКТНОЕ ПРЕДСТАВЛЕНИЕ
-- =======================

-- виды услуг
CREATE OR REPLACE VIEW rental_kinds_ov
OF rental_kind_t WITH OBJECT IDENTIFIER (kind_id)
AS
SELECT t.type_id, t.name FROM Types t;
/

-- услуги аренды
CREATE OR REPLACE VIEW rental_services_ov OF rental_service_t
WITH OBJECT IDENTIFIER (service_id)
AS
SELECT h.house_id,
       h.owner_id,
       h.city_id,
       h.district_id,
       h.title,
       h.rooms,
       h.area,
       h.type_of_rental,
       h.price,
       h.deposit,
       h.status,
       MAKE_REF(rental_kinds_ov, h.type_id)
FROM Houses h;
/

SELECT s.service_id,
       s.service_title,
       s.get_total_cost() AS total_cost
FROM rental_services_ov s;
/

SELECT s.service_id,
       s.service_title,
       DEREF(s.kind_ref).kind_name AS kind_name
FROM rental_services_ov s;
/

-- =======
-- ИНДЕКСЫ
-- =======
-- по атрибуту
CREATE INDEX idx_rental_services_price
ON rental_services_objtab (price_value);
/

-- по методу
CREATE INDEX idx_rental_services_total_cost
ON rental_services_objtab (NVL(price_value, 0) + NVL(deposit_value, 0));
/
----------
CREATE OR REPLACE FUNCTION wrapped_get_total_cost(
    p_obj rental_service_t
) RETURN NUMBER DETERMINISTIC
IS BEGIN RETURN p_obj.get_total_cost(); END;
/
CREATE INDEX idx_rental_services_total_cost1
ON rental_services_objtab t (wrapped_get_total_cost(VALUE(t)));
/


-- поиск по атрибуту
SELECT s.service_id,
       s.service_title,
       s.price_value
FROM rental_services_objtab s
WHERE s.price_value > 100;
/

-- поиск по методу
SELECT s.service_id,
       s.service_title,
       s.get_total_cost() AS total_cost
FROM rental_services_objtab s
WHERE NVL(price_value, 0) + NVL(deposit_value, 0) > 500;
/
----------
SELECT s.service_id,
       s.service_title,
       wrapped_get_total_cost(VALUE(s)) AS total_cost
FROM rental_services_objtab s;
/