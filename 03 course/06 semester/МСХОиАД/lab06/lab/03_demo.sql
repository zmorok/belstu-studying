-- 5.1. Успешное добавление в подчинённую таблицу в транзакции
PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

INSERT INTO LocalHousePhotos (house_id, url, is_main)
VALUES (3, 'https://img.local/house3_main.jpg', 1);

COMMIT;

SELECT * FROM LocalHousePhotos WHERE house_id = 3;
SELECT * FROM SyncAudit ORDER BY audit_id DESC;
SELECT house_id, title, updated_at FROM LocalHouses WHERE house_id = 3;

-- 5.2. Ошибка внешнего ключа + откат транзакции
PRAGMA foreign_keys = ON;

BEGIN TRANSACTION;

INSERT INTO LocalHousePhotos (house_id, url, is_main)
VALUES (999, 'https://img.local/bad.jpg', 0);

ROLLBACK;

-- 5.3. Обновление данных в подчинённой таблице в транзакции
BEGIN TRANSACTION;

UPDATE LocalHousePhotos
SET url = 'https://img.local/house1_main_new.jpg'
WHERE photo_id = 1;

COMMIT;

SELECT * FROM LocalHousePhotos WHERE photo_id = 1;

-- 5.4. Удаление данных в подчинённой таблице в транзакции
BEGIN TRANSACTION;

DELETE FROM LocalHousePhotos
WHERE photo_id = 2;

COMMIT;

SELECT * FROM LocalHousePhotos WHERE house_id = 1;

-- 6. Представления
SELECT * FROM vw_UserFavoriteHouses;

SELECT * FROM SyncAudit;