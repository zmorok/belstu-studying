-- 1
ALTER TABLE Features
ADD parent_feature_id NUMBER(10);

ALTER TABLE Features
ADD CONSTRAINT FK_FEATURES_PARENT
FOREIGN KEY (parent_feature_id)
REFERENCES Features(feature_id);

CREATE INDEX IX_FEATURES_PARENT
ON Features(parent_feature_id);

-- данные
-- корень
INSERT INTO Features (parent_feature_id, name) VALUES (NULL, 'Удобства');

-- уровень 2
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Мебель' FROM Features WHERE name = 'Удобства';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Электроника' FROM Features WHERE name = 'Удобства';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Планировка' FROM Features WHERE name = 'Удобства';

---- Мебель
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Спальная мебель' FROM Features WHERE name = 'Мебель';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Кровать' FROM Features WHERE name = 'Спальная мебель';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Диван' FROM Features WHERE name = 'Спальная мебель';

INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Системы хранения' FROM Features WHERE name = 'Мебель';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Шкаф' FROM Features WHERE name = 'Системы хранения';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Комод' FROM Features WHERE name = 'Системы хранения';

INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Обеденная мебель' FROM Features WHERE name = 'Мебель';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Стол' FROM Features WHERE name = 'Обеденная мебель';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Стулья' FROM Features WHERE name = 'Обеденная мебель';

---- Электроника
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Кухонная техника' FROM Features WHERE name = 'Электроника';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Холодильник' FROM Features WHERE name = 'Кухонная техника';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Микроволновая печь' FROM Features WHERE name = 'Кухонная техника';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Электрочайник' FROM Features WHERE name = 'Кухонная техника';

INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Бытовая техника' FROM Features WHERE name = 'Электроника';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Стиральная машина' FROM Features WHERE name = 'Бытовая техника';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Утюг' FROM Features WHERE name = 'Бытовая техника';

INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Развлечения' FROM Features WHERE name = 'Электроника';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Телевизор' FROM Features WHERE name = 'Развлечения';

---- Планировка
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Дополнительные зоны' FROM Features WHERE name = 'Планировка';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Балкон' FROM Features WHERE name = 'Дополнительные зоны';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Лоджия' FROM Features WHERE name = 'Дополнительные зоны';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Гардеробная' FROM Features WHERE name = 'Дополнительные зоны';

INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Санузел' FROM Features WHERE name = 'Планировка';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Раздельный санузел' FROM Features WHERE name = 'Санузел';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Совмещённый санузел' FROM Features WHERE name = 'Санузел';

INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Доступность' FROM Features WHERE name = 'Планировка';
INSERT INTO Features (parent_feature_id, name) SELECT feature_id, 'Лифт' FROM Features WHERE name = 'Доступность';

COMMIT;
/

SELECT
  feature_id,
  parent_feature_id,
  LPAD(' ', 2 * (LEVEL - 1)) || name AS tree_name,
  LEVEL AS hierarchy_level
FROM Features
START WITH parent_feature_id IS NULL
CONNECT BY PRIOR feature_id = parent_feature_id
ORDER SIBLINGS BY name;

-- 2
SET SERVEROUTPUT ON;
CREATE OR REPLACE PROCEDURE GetSubFeatures (p_feature_name IN VARCHAR2)
AS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM Features WHERE name = p_feature_name;
    IF v_count = 0 THEN RAISE_APPLICATION_ERROR(-20001, 'Узел с таким именем не найден'); END IF;

    DBMS_OUTPUT.PUT_LINE(
        'ID' || CHR(9) ||
        'PARENT_ID' || CHR(9) ||
        'LEVEL' || CHR(9) || CHR(9) ||
        'NAME'
    );
    
    FOR r IN (
        SELECT *
        FROM (
            SELECT
                feature_id,
                parent_feature_id,
                name,
                LEVEL - 1 AS hierarchy_level
            FROM Features
            START WITH name = p_feature_name
            CONNECT BY PRIOR feature_id = parent_feature_id
            ORDER SIBLINGS BY name
        )
        WHERE hierarchy_level > 0
    )
    LOOP
        DBMS_OUTPUT.PUT_LINE(
            r.feature_id || CHR(9) ||
            NVL(TO_CHAR(r.parent_feature_id), 'NULL') || CHR(9) || CHR(9) || CHR(9) ||
            r.hierarchy_level || CHR(9) || CHR(9) || '| ' ||
            LPAD(' ', (r.hierarchy_level - 1) * 4) || '|--'|| r.name
        );
    END LOOP;
END;
/


BEGIN
    GetSubFeatures('Удобства');
END;
/

-- 3
CREATE OR REPLACE PROCEDURE AddSubFeature (
    p_parent_name IN VARCHAR2,
    p_child_name  IN VARCHAR2
)
AS
    v_parent_id Features.feature_id%TYPE;
    v_exists    NUMBER;
BEGIN
    -- ищем родителя
    SELECT feature_id INTO v_parent_id FROM Features WHERE name = p_parent_name;

    -- проверяем, нет ли уже такого узла
    SELECT COUNT(*) INTO v_exists FROM Features WHERE name = p_child_name;
    IF v_exists > 0 THEN RAISE_APPLICATION_ERROR(-20002, 'Узел с таким именем уже существует'); END IF;

    -- вставляем нового потомка
    INSERT INTO Features (parent_feature_id, name) VALUES (v_parent_id, p_child_name);

    DBMS_OUTPUT.PUT_LINE('Добавлен узел "' || p_child_name || '" как дочерний к "' || p_parent_name || '"');

EXCEPTION
    WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20001, 'Родительский узел не найден');
END;
/

BEGIN
    AddSubFeature('Развлечения', 'Игровая приставка');
END;
/

SELECT
    feature_id,
    parent_feature_id,
    name,
    level,
    SYS_CONNECT_BY_PATH(name, '|')
FROM Features
START WITH parent_feature_id IS NULL
CONNECT BY prior feature_id = parent_feature_id
ORDER BY feature_id;

-- 4 
CREATE OR REPLACE PROCEDURE MoveFeatureBranch (
    p_move_node_name   IN VARCHAR2,
    p_target_node_name IN VARCHAR2
)
AS
    v_move_id        Features.feature_id%TYPE;
    v_target_id      Features.feature_id%TYPE;
    v_descendant_cnt NUMBER;
BEGIN
    -- то, что хотим перенести 
    SELECT feature_id INTO v_move_id FROM Features WHERE name = p_move_node_name;

    -- целевой родитель
    SELECT feature_id INTO v_target_id FROM Features WHERE name = p_target_node_name;
    IF v_move_id = v_target_id THEN RAISE_APPLICATION_ERROR(-20001, 'Нельзя переместить узел в самого себя'); END IF;

    -- проверка на перемещение ветки внутрь самой себя
    -- т.е. есть ли новый родитель внутри этой ветки
    SELECT COUNT(*) INTO v_descendant_cnt
    FROM (
        SELECT feature_id FROM Features
        START WITH feature_id = v_move_id
        CONNECT BY PRIOR feature_id = parent_feature_id
    )
    WHERE feature_id = v_target_id;
    IF v_descendant_cnt > 0 THEN RAISE_APPLICATION_ERROR(-20002, 'Нельзя переместить ветку внутрь самой себя'); END IF;

    UPDATE Features SET parent_feature_id = v_target_id WHERE feature_id = v_move_id;
    DBMS_OUTPUT.PUT_LINE('Ветка "' || p_move_node_name || '" перемещена в "' || p_target_node_name || '"');

EXCEPTION
    WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20003, 'Один из указанных узлов не найден');
END;
/

BEGIN
    GetSubFeatures('Мебель');
END;
/

commit;

BEGIN
    MoveFeatureBranch('Спальная мебель', 'Мебель');
END;
/

BEGIN
    GetSubFeatures('Удобства');
END;
/

BEGIN
    MoveFeatureBranch('Спальная мебель', 'Мебель');
END;
/

BEGIN
    GetSubFeatures('Мебель');
END;
/