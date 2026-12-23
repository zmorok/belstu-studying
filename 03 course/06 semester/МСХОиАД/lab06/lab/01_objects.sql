PRAGMA foreign_keys = ON;

-- ====== локальные пользователи ======
CREATE TABLE IF NOT EXISTS LocalUsers (
    user_id      INTEGER PRIMARY KEY,
    full_name    TEXT NOT NULL,
    email        TEXT NOT NULL UNIQUE,
    phone        TEXT,
    created_at   TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ====== локальные объявления ======
CREATE TABLE IF NOT EXISTS LocalHouses (
    house_id         INTEGER PRIMARY KEY,
    server_house_id  INTEGER NOT NULL UNIQUE,
    owner_user_id    INTEGER NOT NULL,
    title            TEXT NOT NULL,
    city_name        TEXT NOT NULL,
    district_name    TEXT,
    price            NUMERIC NOT NULL CHECK (price >= 0),
    rental_type      INTEGER NOT NULL DEFAULT 1 CHECK (rental_type IN (1, 2)), -- 1=посуточно, 2=помесячно
    status           INTEGER NOT NULL DEFAULT 3 CHECK (status BETWEEN 1 AND 5),
    created_at       TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       TEXT,
    FOREIGN KEY (owner_user_id)
        REFERENCES LocalUsers(user_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ====== фото объявлений (подчинённая таблица) ======
CREATE TABLE IF NOT EXISTS LocalHousePhotos (
    photo_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    house_id      INTEGER NOT NULL,
    url           TEXT NOT NULL,
    is_main       INTEGER NOT NULL DEFAULT 0 CHECK (is_main IN (0, 1)),
    created_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (house_id)
        REFERENCES LocalHouses(house_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- ====== локальное избранное ======
CREATE TABLE IF NOT EXISTS LocalFavorites (
    user_id       INTEGER NOT NULL,
    house_id      INTEGER NOT NULL,
    note          TEXT,
    created_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id, house_id),
    FOREIGN KEY (user_id)
        REFERENCES LocalUsers(user_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (house_id)
        REFERENCES LocalHouses(house_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- ====== журнал синхронизации / аудита ======
CREATE TABLE IF NOT EXISTS SyncAudit (
    audit_id      INTEGER PRIMARY KEY AUTOINCREMENT,
    entity_name   TEXT NOT NULL,
    entity_id     INTEGER,
    action_name   TEXT NOT NULL,
    description   TEXT,
    created_at    TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- =========================================================
-- ПРЕДСТАВЛЕНИЕ
-- Пользователь + его избранные объявления + главное фото
-- =========================================================
CREATE VIEW IF NOT EXISTS vw_UserFavoriteHouses AS
SELECT
    f.user_id,
    u.full_name,
    u.email,
    h.house_id,
    h.server_house_id,
    h.title,
    h.city_name,
    h.district_name,
    h.price,
    f.note,
    f.created_at AS favorite_created_at,
    (
        SELECT p.url
        FROM LocalHousePhotos p
        WHERE p.house_id = h.house_id AND p.is_main = 1
        LIMIT 1
    ) AS main_photo_url
FROM LocalFavorites f
JOIN LocalUsers u ON u.user_id = f.user_id
JOIN LocalHouses h ON h.house_id = f.house_id;

-- =========================================================
-- ИНДЕКСЫ
-- =========================================================

-- Быстрый поиск объявлений по городу и цене
CREATE INDEX IF NOT EXISTS idx_LocalHouses_city_price
ON LocalHouses(city_name, price);

-- Быстрый доступ к фото по house_id
CREATE INDEX IF NOT EXISTS idx_LocalHousePhotos_house_id
ON LocalHousePhotos(house_id);

-- Быстрый доступ к избранному пользователя
CREATE INDEX IF NOT EXISTS idx_LocalFavorites_user_id
ON LocalFavorites(user_id);

-- В SQLite хорошо смотрится частичный индекс:
-- у одного объявления может быть только одно главное фото
CREATE UNIQUE INDEX IF NOT EXISTS idx_LocalHousePhotos_one_main
ON LocalHousePhotos(house_id)
WHERE is_main = 1;

-- =========================================================
-- ТРИГГЕР
-- После добавления фото:
-- 1) обновляется updated_at у объявления
-- 2) пишется запись в журнал SyncAudit
-- =========================================================
CREATE TRIGGER IF NOT EXISTS trg_LocalHousePhotos_after_insert
AFTER INSERT ON LocalHousePhotos
BEGIN
    UPDATE LocalHouses
    SET updated_at = CURRENT_TIMESTAMP
    WHERE house_id = NEW.house_id;

    INSERT INTO SyncAudit(entity_name, entity_id, action_name, description)
    VALUES (
        'LocalHousePhotos',
        NEW.photo_id,
        'INSERT',
        'Добавлено фото для объявления house_id=' || NEW.house_id
    );
END;

CREATE TRIGGER IF NOT EXISTS trg_LocalHousePhotos_after_update
AFTER UPDATE ON LocalHousePhotos
BEGIN
    UPDATE LocalHouses
    SET updated_at = CURRENT_TIMESTAMP
    WHERE house_id = NEW.house_id;

    UPDATE LocalHouses
    SET updated_at = CURRENT_TIMESTAMP
    WHERE house_id = OLD.house_id AND OLD.house_id <> NEW.house_id;

    INSERT INTO SyncAudit(entity_name, entity_id, action_name, description)
    VALUES (
        'LocalHousePhotos',
        NEW.photo_id,
        'UPDATE',
        'Обновлено фото: old_house_id=' || OLD.house_id ||
        ', new_house_id=' || NEW.house_id ||
        ', old_url=' || OLD.url ||
        ', new_url=' || NEW.url
    );
END;

CREATE TRIGGER IF NOT EXISTS trg_LocalHousePhotos_after_delete
AFTER DELETE ON LocalHousePhotos
BEGIN
    UPDATE LocalHouses
    SET updated_at = CURRENT_TIMESTAMP
    WHERE house_id = OLD.house_id;

    INSERT INTO SyncAudit(entity_name, entity_id, action_name, description)
    VALUES (
        'LocalHousePhotos',
        OLD.photo_id,
        'DELETE',
        'Удалено фото у объявления house_id=' || OLD.house_id ||
        ', url=' || OLD.url
    );
END;