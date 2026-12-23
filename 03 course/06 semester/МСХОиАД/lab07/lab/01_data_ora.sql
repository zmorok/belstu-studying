-- Oracle seed script for Realtor_DB
-- Important:
-- 1) Script assumes tables are empty, so identity values start from 1 and match the referenced IDs.
-- 2) Script assumes Features is already populated and feature_id values match the used IDs.
-- 3) Dates are written explicitly for Oracle using DATE and TO_TIMESTAMP.
--
INSERT INTO Roles (
    name
) VALUES (
    'Администратор'
);

INSERT INTO Roles (
    name
) VALUES (
    'Арендодатель'
);

INSERT INTO Roles (
    name
) VALUES (
    'Арендатор'
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    1, 'admin@realtor.by', '+375291110001', 'admin_hash_001', 'Илья Новиков', 1, TO_TIMESTAMP('2025-12-01T08:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-20T10:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    2, 'owner.petrov@realtor.by', '+375297000101', 'owner_hash_001', 'Сергей Петров', 1, TO_TIMESTAMP('2025-11-10T12:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-25T14:05:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    2, 'owner.ivanova@realtor.by', '+375297000102', 'owner_hash_002', 'Анна Иванова', 1, TO_TIMESTAMP('2025-11-12T13:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-24T09:50:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    2, 'owner.kuznetsov@realtor.by', '+375297000103', 'owner_hash_003', 'Дмитрий Кузнецов', 1, TO_TIMESTAMP('2025-11-15T11:45:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-21T17:35:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    2, 'owner.orlova@realtor.by', '+375297000104', 'owner_hash_004', 'Екатерина Орлова', 1, TO_TIMESTAMP('2025-11-18T15:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-23T12:25:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    2, 'owner.fedorov@realtor.by', '+375297000105', 'owner_hash_005', 'Павел Фёдоров', 1, TO_TIMESTAMP('2025-11-20T16:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-19T18:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    3, 'renter.smirnov@realtor.by', '+375298000201', 'renter_hash_001', 'Артём Смирнов', 1, TO_TIMESTAMP('2025-12-05T09:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-28T13:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    3, 'renter.kozlova@realtor.by', '+375298000202', 'renter_hash_002', 'Ольга Козлова', 1, TO_TIMESTAMP('2025-12-06T10:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-27T15:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    3, 'renter.vasilev@realtor.by', '+375298000203', 'renter_hash_003', 'Никита Васильев', 1, TO_TIMESTAMP('2025-12-07T11:25:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-26T14:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    3, 'renter.grigorieva@realtor.by', '+375298000204', 'renter_hash_004', 'Татьяна Григорьева', 1, TO_TIMESTAMP('2025-12-08T12:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-25T16:45:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    3, 'renter.lebedev@realtor.by', '+375298000205', 'renter_hash_005', 'Максим Лебедев', 2, TO_TIMESTAMP('2025-12-09T14:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-20T10:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Users (
    role_id, email, phone, password, fullname, status, created_at, updated_at
) VALUES (
    3, 'renter.popova@realtor.by', '+375298000206', 'renter_hash_006', 'Юлия Попова', 1, TO_TIMESTAMP('2025-12-10T15:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-24T08:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Cities (
    name
) VALUES (
    'Минск'
);

INSERT INTO Cities (
    name
) VALUES (
    'Гродно'
);

INSERT INTO Cities (
    name
) VALUES (
    'Брест'
);

INSERT INTO Cities (
    name
) VALUES (
    'Витебск'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    1, 'Центральный'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    1, 'Фрунзенский'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    1, 'Первомайский'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    2, 'Ленинский'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    2, 'Октябрьский'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    2, 'Центральный'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    3, 'Ленинский'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    3, 'Московский'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    3, 'Центральный'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    4, 'Железнодорожный'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    4, 'Октябрьский'
);

INSERT INTO Districts (
    city_id, name
) VALUES (
    4, 'Первомайский'
);

INSERT INTO Types (
    name
) VALUES (
    'Квартира'
);

INSERT INTO Types (
    name
) VALUES (
    'Студия'
);

INSERT INTO Types (
    name
) VALUES (
    'Комната'
);

INSERT INTO Types (
    name
) VALUES (
    'Дом'
);

INSERT INTO Types (
    name
) VALUES (
    'Апартаменты'
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    2, 1, 1, 1, 'Уютная 1-комнатная квартира у метро Немига', 'Светлая квартира в центре города, после косметического ремонта. Подходит для одного человека или пары.', 'Без шумных мероприятий, соблюдение тишины после 23:00.', 1, 1, 1, 38.50, 0, 0, 1, 95.00, 150.00, 3, TO_TIMESTAMP('2026-01-05T09:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-28T12:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    2, 1, 2, 2, 'Студия рядом с ТЦ Green City', 'Современная студия с удобной транспортной доступностью. Есть всё необходимое для краткосрочного проживания.', 'Курение запрещено, проживание с животными по согласованию.', 1, 1, 1, 29.00, 1, 0, 1, 80.00, 120.00, 3, TO_TIMESTAMP('2026-01-10T10:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-26T14:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    3, 1, 3, 5, 'Апартаменты возле парка Челюскинцев', 'Просторные апартаменты с хорошим ремонтом, отдельной спальней и большой кухней.', 'Не сдаётся для вечеринок, паспорт обязателен.', 2, 1, 1, 54.20, 0, 0, 2, 1200.00, 1200.00, 3, TO_TIMESTAMP('2026-01-15T11:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-27T15:35:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    3, 2, 4, 1, 'Двухкомнатная квартира в центре Гродно', 'Аккуратная квартира в тихом дворе, рядом магазины и остановки. Подходит для семьи.', 'Без курения в квартире.', 2, 2, 1, 57.80, 1, 0, 2, 850.00, 500.00, 3, TO_TIMESTAMP('2026-01-18T13:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-25T17:45:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    4, 2, 6, 3, 'Комната в трёхкомнатной квартире', 'Сдаётся изолированная комната для девушки или студента. Спокойные соседи.', 'Только долгосрочная аренда, без животных.', 1, 1, 1, 16.00, 0, 0, 2, 320.00, 200.00, 3, TO_TIMESTAMP('2026-01-20T09:45:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-24T09:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    4, 3, 8, 4, 'Частный дом с участком в Бресте', 'Уютный одноэтажный дом с огороженной территорией, парковкой и отдельным входом.', 'Разрешено проживание с детьми, курение только на улице.', 4, 3, 1, 96.00, 1, 0, 2, 1500.00, 800.00, 3, TO_TIMESTAMP('2026-01-22T08:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-23T10:50:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    5, 3, 9, 1, '1-комнатная квартира посуточно возле вокзала', 'Чистая квартира для краткосрочного проживания, есть Wi-Fi, телевизор и бытовая техника.', 'Заселение после 14:00, выезд до 12:00.', 1, 1, 1, 34.70, 0, 0, 1, 70.00, 100.00, 3, TO_TIMESTAMP('2026-01-25T14:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-26T18:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    5, 4, 10, 5, 'Апартаменты в Витебске рядом с историческим центром', 'Стильные апартаменты с современным интерьером, подойдут для туристов и командировок.', 'Без вечеринок и шумных компаний.', 2, 1, 1, 49.90, 0, 0, 1, 110.00, 130.00, 3, TO_TIMESTAMP('2026-01-28T16:25:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-28T11:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    6, 4, 11, 1, 'Квартира для семьи в тихом районе', 'Просторная квартира с двумя спальнями, рядом школа, детский сад и супермаркет.', 'Только семейным, минимум на 3 месяца.', 3, 2, 1, 68.40, 1, 0, 2, 780.00, 400.00, 2, TO_TIMESTAMP('2026-02-01T12:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-01T09:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Houses (
    owner_id, city_id, district_id, type_id, title, description, house_rules, rooms, bedrooms, bathrooms, area, pets_allowed, smoking_allowed, type_of_rental, price, deposit, status, created_at, updated_at
) VALUES (
    6, 1, 1, 2, 'Компактная студия в самом центре Минска', 'Небольшая, но функциональная студия для одного человека. Идеальна для командировок.', 'Курение запрещено, без животных.', 1, 1, 1, 24.30, 0, 0, 1, 88.00, 100.00, 3, TO_TIMESTAMP('2026-02-03T10:35:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-02T13:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    1, 'https://img.realtor.by/houses/1_1.jpg', TO_TIMESTAMP('2026-01-05T09:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    1, 'https://img.realtor.by/houses/1_2.jpg', TO_TIMESTAMP('2026-01-05T09:11:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    2, 'https://img.realtor.by/houses/2_1.jpg', TO_TIMESTAMP('2026-01-10T10:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    2, 'https://img.realtor.by/houses/2_2.jpg', TO_TIMESTAMP('2026-01-10T10:31:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    3, 'https://img.realtor.by/houses/3_1.jpg', TO_TIMESTAMP('2026-01-15T11:40:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    3, 'https://img.realtor.by/houses/3_2.jpg', TO_TIMESTAMP('2026-01-15T11:41:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    4, 'https://img.realtor.by/houses/4_1.jpg', TO_TIMESTAMP('2026-01-18T13:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    4, 'https://img.realtor.by/houses/4_2.jpg', TO_TIMESTAMP('2026-01-18T13:11:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    5, 'https://img.realtor.by/houses/5_1.jpg', TO_TIMESTAMP('2026-01-20T09:55:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    6, 'https://img.realtor.by/houses/6_1.jpg', TO_TIMESTAMP('2026-01-22T08:50:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    6, 'https://img.realtor.by/houses/6_2.jpg', TO_TIMESTAMP('2026-01-22T08:51:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    7, 'https://img.realtor.by/houses/7_1.jpg', TO_TIMESTAMP('2026-01-25T14:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    7, 'https://img.realtor.by/houses/7_2.jpg', TO_TIMESTAMP('2026-01-25T14:21:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    8, 'https://img.realtor.by/houses/8_1.jpg', TO_TIMESTAMP('2026-01-28T16:35:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    8, 'https://img.realtor.by/houses/8_2.jpg', TO_TIMESTAMP('2026-01-28T16:36:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    9, 'https://img.realtor.by/houses/9_1.jpg', TO_TIMESTAMP('2026-02-01T12:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    10, 'https://img.realtor.by/houses/10_1.jpg', TO_TIMESTAMP('2026-02-03T10:45:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HousesPhotos (
    house_id, url, created_at
) VALUES (
    10, 'https://img.realtor.by/houses/10_2.jpg', TO_TIMESTAMP('2026-02-03T10:46:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 4, TO_TIMESTAMP('2026-01-05T09:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 7, TO_TIMESTAMP('2026-01-05T09:15:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 10, TO_TIMESTAMP('2026-01-05T09:15:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 11, TO_TIMESTAMP('2026-01-05T09:15:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 14, TO_TIMESTAMP('2026-01-05T09:15:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 18, TO_TIMESTAMP('2026-01-05T09:15:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 21, TO_TIMESTAMP('2026-01-05T09:16:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 24, TO_TIMESTAMP('2026-01-05T09:16:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 29, TO_TIMESTAMP('2026-01-05T09:16:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    1, 31, TO_TIMESTAMP('2026-01-05T09:16:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 5, TO_TIMESTAMP('2026-01-10T10:35:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 7, TO_TIMESTAMP('2026-01-10T10:35:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 14, TO_TIMESTAMP('2026-01-10T10:35:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 15, TO_TIMESTAMP('2026-01-10T10:35:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 16, TO_TIMESTAMP('2026-01-10T10:35:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 18, TO_TIMESTAMP('2026-01-10T10:35:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 21, TO_TIMESTAMP('2026-01-10T10:36:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    2, 29, TO_TIMESTAMP('2026-01-10T10:36:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 4, TO_TIMESTAMP('2026-01-15T11:45:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 7, TO_TIMESTAMP('2026-01-15T11:45:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 10, TO_TIMESTAMP('2026-01-15T11:45:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 11, TO_TIMESTAMP('2026-01-15T11:45:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 14, TO_TIMESTAMP('2026-01-15T11:45:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 15, TO_TIMESTAMP('2026-01-15T11:45:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 16, TO_TIMESTAMP('2026-01-15T11:46:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 18, TO_TIMESTAMP('2026-01-15T11:46:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 21, TO_TIMESTAMP('2026-01-15T11:46:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 24, TO_TIMESTAMP('2026-01-15T11:46:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 29, TO_TIMESTAMP('2026-01-15T11:46:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    3, 31, TO_TIMESTAMP('2026-01-15T11:46:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 4, TO_TIMESTAMP('2026-01-18T13:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 5, TO_TIMESTAMP('2026-01-18T13:15:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 7, TO_TIMESTAMP('2026-01-18T13:15:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 10, TO_TIMESTAMP('2026-01-18T13:15:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 11, TO_TIMESTAMP('2026-01-18T13:15:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 14, TO_TIMESTAMP('2026-01-18T13:15:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 18, TO_TIMESTAMP('2026-01-18T13:16:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 25, TO_TIMESTAMP('2026-01-18T13:16:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    4, 28, TO_TIMESTAMP('2026-01-18T13:16:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    5, 4, TO_TIMESTAMP('2026-01-20T10:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    5, 7, TO_TIMESTAMP('2026-01-20T10:00:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    5, 10, TO_TIMESTAMP('2026-01-20T10:00:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    5, 11, TO_TIMESTAMP('2026-01-20T10:00:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    5, 14, TO_TIMESTAMP('2026-01-20T10:00:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    5, 18, TO_TIMESTAMP('2026-01-20T10:00:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    5, 29, TO_TIMESTAMP('2026-01-20T10:01:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 4, TO_TIMESTAMP('2026-01-22T09:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 5, TO_TIMESTAMP('2026-01-22T09:00:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 7, TO_TIMESTAMP('2026-01-22T09:00:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 8, TO_TIMESTAMP('2026-01-22T09:00:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 10, TO_TIMESTAMP('2026-01-22T09:00:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 11, TO_TIMESTAMP('2026-01-22T09:00:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 14, TO_TIMESTAMP('2026-01-22T09:01:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 15, TO_TIMESTAMP('2026-01-22T09:01:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 16, TO_TIMESTAMP('2026-01-22T09:01:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 18, TO_TIMESTAMP('2026-01-22T09:01:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 21, TO_TIMESTAMP('2026-01-22T09:01:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 24, TO_TIMESTAMP('2026-01-22T09:01:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 26, TO_TIMESTAMP('2026-01-22T09:02:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    6, 28, TO_TIMESTAMP('2026-01-22T09:02:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 4, TO_TIMESTAMP('2026-01-25T14:25:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 7, TO_TIMESTAMP('2026-01-25T14:25:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 14, TO_TIMESTAMP('2026-01-25T14:25:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 15, TO_TIMESTAMP('2026-01-25T14:25:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 16, TO_TIMESTAMP('2026-01-25T14:25:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 18, TO_TIMESTAMP('2026-01-25T14:25:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 21, TO_TIMESTAMP('2026-01-25T14:26:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    7, 29, TO_TIMESTAMP('2026-01-25T14:26:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 4, TO_TIMESTAMP('2026-01-28T16:40:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 5, TO_TIMESTAMP('2026-01-28T16:40:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 7, TO_TIMESTAMP('2026-01-28T16:40:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 10, TO_TIMESTAMP('2026-01-28T16:40:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 11, TO_TIMESTAMP('2026-01-28T16:40:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 14, TO_TIMESTAMP('2026-01-28T16:40:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 15, TO_TIMESTAMP('2026-01-28T16:41:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 16, TO_TIMESTAMP('2026-01-28T16:41:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 21, TO_TIMESTAMP('2026-01-28T16:41:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 24, TO_TIMESTAMP('2026-01-28T16:41:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    8, 29, TO_TIMESTAMP('2026-01-28T16:41:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 4, TO_TIMESTAMP('2026-02-01T12:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 5, TO_TIMESTAMP('2026-02-01T12:15:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 7, TO_TIMESTAMP('2026-02-01T12:15:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 10, TO_TIMESTAMP('2026-02-01T12:15:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 11, TO_TIMESTAMP('2026-02-01T12:15:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 14, TO_TIMESTAMP('2026-02-01T12:15:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 18, TO_TIMESTAMP('2026-02-01T12:16:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 25, TO_TIMESTAMP('2026-02-01T12:16:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 28, TO_TIMESTAMP('2026-02-01T12:16:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    9, 31, TO_TIMESTAMP('2026-02-01T12:16:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 5, TO_TIMESTAMP('2026-02-03T10:50:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 7, TO_TIMESTAMP('2026-02-03T10:50:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 10, TO_TIMESTAMP('2026-02-03T10:50:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 11, TO_TIMESTAMP('2026-02-03T10:50:30','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 14, TO_TIMESTAMP('2026-02-03T10:50:40','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 16, TO_TIMESTAMP('2026-02-03T10:50:50','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 21, TO_TIMESTAMP('2026-02-03T10:51:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 29, TO_TIMESTAMP('2026-02-03T10:51:10','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO HouseFeatures (
    house_id, feature_id, created_at
) VALUES (
    10, 31, TO_TIMESTAMP('2026-02-03T10:51:20','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    7, 1, TO_TIMESTAMP('2026-02-10T09:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    7, 3, TO_TIMESTAMP('2026-02-11T10:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    7, 8, TO_TIMESTAMP('2026-02-12T11:40:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    8, 2, TO_TIMESTAMP('2026-02-10T12:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    8, 4, TO_TIMESTAMP('2026-02-13T13:50:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    8, 7, TO_TIMESTAMP('2026-02-15T14:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    9, 3, TO_TIMESTAMP('2026-02-09T15:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    9, 6, TO_TIMESTAMP('2026-02-16T09:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    10, 1, TO_TIMESTAMP('2026-02-18T16:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    10, 10, TO_TIMESTAMP('2026-02-18T16:05:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    11, 4, TO_TIMESTAMP('2026-02-17T17:25:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    11, 9, TO_TIMESTAMP('2026-02-17T17:35:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    12, 6, TO_TIMESTAMP('2026-02-19T18:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Favorites (
    user_id, house_id, created_at
) VALUES (
    12, 8, TO_TIMESTAMP('2026-02-19T18:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Notifications (
    user_id, type, title, text, is_read, created_at
) VALUES (
    7, 'booking_status', 'Бронирование принято', 'Ваш запрос на бронирование квартиры у метро Немига был подтверждён владельцем.', 1, TO_TIMESTAMP('2026-02-14T10:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Notifications (
    user_id, type, title, text, is_read, created_at
) VALUES (
    8, 'booking_status', 'Бронирование отклонено', 'Владелец отклонил запрос на аренду, так как даты уже заняты.', 1, TO_TIMESTAMP('2026-02-16T12:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Notifications (
    user_id, type, title, text, is_read, created_at
) VALUES (
    9, 'payment_due', 'Срок оплаты счёта', 'Не забудьте оплатить счёт по бронированию до указанной даты.', 0, TO_TIMESTAMP('2026-02-21T09:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Notifications (
    user_id, type, title, text, is_read, created_at
) VALUES (
    10, 'ticket_update', 'Ответ администратора', 'По вашему обращению добавлен новый ответ.', 0, TO_TIMESTAMP('2026-02-22T14:45:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Notifications (
    user_id, type, title, text, is_read, created_at
) VALUES (
    2, 'house_status', 'Объявление активно', 'Ваше объявление "Уютная 1-комнатная квартира у метро Немига" успешно прошло модерацию.', 1, TO_TIMESTAMP('2026-01-06T08:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Notifications (
    user_id, type, title, text, is_read, created_at
) VALUES (
    6, 'house_status', 'Объявление отправлено на модерацию', 'Объявление "Квартира для семьи в тихом районе" ожидает проверки.', 0, TO_TIMESTAMP('2026-02-01T12:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    1, 7, 6, DATE '2026-02-01', DATE '2026-02-05', 2, 'BYN', 380.00, 150.00, TO_TIMESTAMP('2026-01-25T09:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-25T12:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-02-05T12:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    2, 8, 3, DATE '2026-02-18', DATE '2026-02-21', 1, 'BYN', 240.00, 120.00, TO_TIMESTAMP('2026-02-12T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    3, 9, 5, DATE '2026-02-20', DATE '2026-03-20', 2, 'BYN', 1200.00, 1200.00, TO_TIMESTAMP('2026-02-14T11:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-15T09:45:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    4, 10, 2, DATE '2026-03-15', DATE '2026-04-15', 3, 'BYN', 850.00, 500.00, TO_TIMESTAMP('2026-03-01T13:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-02T10:25:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    7, 12, 6, DATE '2026-02-10', DATE '2026-02-12', 2, 'BYN', 140.00, 100.00, TO_TIMESTAMP('2026-02-01T16:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-01T18:40:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-02-12T13:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    8, 7, 4, DATE '2026-03-01', DATE '2026-03-04', 2, 'BYN', 330.00, 130.00, TO_TIMESTAMP('2026-02-20T10:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-20T15:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-25T08:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    10, 10, 2, DATE '2026-03-20', DATE '2026-03-23', 1, 'BYN', 264.00, 100.00, TO_TIMESTAMP('2026-03-05T09:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-05T12:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    6, 8, 1, DATE '2026-04-01', DATE '2026-05-01', 4, 'BYN', 1500.00, 800.00, TO_TIMESTAMP('2026-03-06T17:20:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL, NULL
);

INSERT INTO Contracts (
    booking_id, contract_number, url, signed_by_user, signed_by_owner, created_at
) VALUES (
    1, 'CTR-2026-0001', 'https://docs.realtor.by/contracts/CTR-2026-0001.pdf', TO_TIMESTAMP('2026-01-25T12:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-25T12:45:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-25T12:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Contracts (
    booking_id, contract_number, url, signed_by_user, signed_by_owner, created_at
) VALUES (
    3, 'CTR-2026-0002', 'https://docs.realtor.by/contracts/CTR-2026-0002.pdf', TO_TIMESTAMP('2026-02-15T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-15T10:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-15T09:50:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Contracts (
    booking_id, contract_number, url, signed_by_user, signed_by_owner, created_at
) VALUES (
    4, 'CTR-2026-0003', 'https://docs.realtor.by/contracts/CTR-2026-0003.pdf', TO_TIMESTAMP('2026-03-02T10:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-02T10:50:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-02T10:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Contracts (
    booking_id, contract_number, url, signed_by_user, signed_by_owner, created_at
) VALUES (
    5, 'CTR-2026-0004', 'https://docs.realtor.by/contracts/CTR-2026-0004.pdf', TO_TIMESTAMP('2026-02-01T18:50:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-01T19:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-01T18:45:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Contracts (
    booking_id, contract_number, url, signed_by_user, signed_by_owner, created_at
) VALUES (
    6, 'CTR-2026-0005', 'https://docs.realtor.by/contracts/CTR-2026-0005.pdf', TO_TIMESTAMP('2026-02-20T15:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-20T15:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-20T15:05:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Contracts (
    booking_id, contract_number, url, signed_by_user, signed_by_owner, created_at
) VALUES (
    7, 'CTR-2026-0006', 'https://docs.realtor.by/contracts/CTR-2026-0006.pdf', TO_TIMESTAMP('2026-03-05T12:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-05T12:25:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-05T12:12:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    1, 'INV-2026-0001', 2, 'Оплата проживания и залога по бронированию #1', 'BYN', 530.00, TO_TIMESTAMP('2026-01-25T12:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-28T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    2, 'INV-2026-0002', 3, 'Счёт по отклонённому бронированию', 'BYN', 360.00, TO_TIMESTAMP('2026-02-12T10:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-14T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    3, 'INV-2026-0003', 2, 'Аренда за месяц и залог', 'BYN', 2400.00, TO_TIMESTAMP('2026-02-15T10:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-18T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    4, 'INV-2026-0004', 1, 'Первый месяц аренды и залог', 'BYN', 1350.00, TO_TIMESTAMP('2026-03-02T10:35:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-10T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    5, 'INV-2026-0005', 2, 'Оплата проживания и залога', 'BYN', 240.00, TO_TIMESTAMP('2026-02-01T18:55:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-03T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    6, 'INV-2026-0006', 5, 'Возврат после отмены бронирования', 'BYN', 460.00, TO_TIMESTAMP('2026-02-20T15:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-22T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    7, 'INV-2026-0007', 4, 'Оплата проживания и залога', 'BYN', 364.00, TO_TIMESTAMP('2026-03-05T12:18:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-08T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Invoices (
    booking_id, invoice_number, status, description, currency, amount, created_at, deadline
) VALUES (
    8, 'INV-2026-0008', 1, 'Предварительный счёт по аренде дома', 'BYN', 2300.00, TO_TIMESTAMP('2026-03-06T17:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-12T23:59:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    1, 2, 'card', 'BYN', 530.00, TO_TIMESTAMP('2026-01-25T12:25:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-25T12:27:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    2, 3, 'card', 'BYN', 360.00, TO_TIMESTAMP('2026-02-12T10:30:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    3, 2, 'bank', 'BYN', 2400.00, TO_TIMESTAMP('2026-02-15T10:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-16T09:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    4, 1, 'bank', 'BYN', 1350.00, TO_TIMESTAMP('2026-03-02T10:45:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    5, 2, 'cash', 'BYN', 240.00, TO_TIMESTAMP('2026-02-01T19:05:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-01T19:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    6, 4, 'card', 'BYN', 460.00, TO_TIMESTAMP('2026-02-25T08:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-25T08:25:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    7, 2, 'card', 'BYN', 200.00, TO_TIMESTAMP('2026-03-05T12:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-05T12:31:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Payments (
    invoice_id, status, payment_type, currency, amount, created_at, paid_at
) VALUES (
    8, 1, 'bank', 'BYN', 2300.00, TO_TIMESTAMP('2026-03-06T17:40:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO OwnerPayouts (
    booking_id, status, currency, amount, planned_at, paid_at
) VALUES (
    1, 2, 'BYN', 342.00, TO_TIMESTAMP('2026-02-06T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-06T15:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO OwnerPayouts (
    booking_id, status, currency, amount, planned_at, paid_at
) VALUES (
    3, 1, 'BYN', 1080.00, TO_TIMESTAMP('2026-03-21T12:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO OwnerPayouts (
    booking_id, status, currency, amount, planned_at, paid_at
) VALUES (
    5, 2, 'BYN', 126.00, TO_TIMESTAMP('2026-02-13T11:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-13T16:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO OwnerPayouts (
    booking_id, status, currency, amount, planned_at, paid_at
) VALUES (
    6, 3, 'BYN', 0.00, TO_TIMESTAMP('2026-02-25T09:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO OwnerPayouts (
    booking_id, status, currency, amount, planned_at, paid_at
) VALUES (
    7, 1, 'BYN', 237.60, TO_TIMESTAMP('2026-03-24T12:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO Reviews (
    booking_id, rating, text, created_at
) VALUES (
    1, 5, 'Очень чистая квартира, удобное расположение и быстрое заселение. Всё соответствовало описанию.', TO_TIMESTAMP('2026-02-05T18:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Reviews (
    booking_id, rating, text, created_at
) VALUES (
    5, 4, 'Хороший вариант на пару дней, рядом вокзал и магазины. Немного шумно вечером, но в целом всё отлично.', TO_TIMESTAMP('2026-02-12T19:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO SupportTickets (
    author_id, solver_id, booking_id, house_id, status, title, created_at, closed_at
) VALUES (
    10, 1, 4, 4, 2, 'Уточнение по договору аренды', TO_TIMESTAMP('2026-03-03T09:30:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO SupportTickets (
    author_id, solver_id, booking_id, house_id, status, title, created_at, closed_at
) VALUES (
    7, 1, 1, 1, 3, 'Не вернулся залог после выезда', TO_TIMESTAMP('2026-02-06T10:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-08T17:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO SupportTickets (
    author_id, solver_id, booking_id, house_id, status, title, created_at, closed_at
) VALUES (
    8, 1, NULL, 6, 1, 'Ошибка при оплате бронирования дома', TO_TIMESTAMP('2026-03-06T18:05:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO SupportTickets (
    author_id, solver_id, booking_id, house_id, status, title, created_at, closed_at
) VALUES (
    2, 1, NULL, 1, 3, 'Жалоба на некорректный отзыв', TO_TIMESTAMP('2026-02-07T11:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-09T13:40:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    1, 10, 'Здравствуйте. В договоре не совсем понятно, кто оплачивает коммунальные услуги при аренде на месяц.', TO_TIMESTAMP('2026-03-03T09:31:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    1, 1, 'Добрый день. Проверяю условия по объявлению и уточню детали у владельца.', TO_TIMESTAMP('2026-03-03T10:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    2, 7, 'После выезда прошло уже два дня, а залог так и не вернулся. Прошу помочь разобраться.', TO_TIMESTAMP('2026-02-06T10:12:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    2, 1, 'Мы связались с владельцем. Возврат будет выполнен сегодня до конца дня.', TO_TIMESTAMP('2026-02-06T14:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    2, 7, 'Деньги поступили, спасибо.', TO_TIMESTAMP('2026-02-06T18:05:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    3, 8, 'При попытке оплатить счёт банковским переводом возникла ошибка.', TO_TIMESTAMP('2026-03-06T18:06:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    4, 2, 'Считаю отзыв необъективным. Гость нарушал правила проживания, но это не отражено.', TO_TIMESTAMP('2026-02-07T11:05:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketMessages (
    ticket_id, author_id, text, created_at
) VALUES (
    4, 1, 'Жалоба рассмотрена. Оснований для удаления отзыва не найдено, но к карточке отзыва добавлено примечание.', TO_TIMESTAMP('2026-02-09T13:35:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO TicketAttachments (
    message_id, url, filename, type
) VALUES (
    3, 'https://files.realtor.by/tickets/deposit_statement_001.jpg', 'deposit_statement_001.jpg', 'image/jpeg'
);

INSERT INTO TicketAttachments (
    message_id, url, filename, type
) VALUES (
    6, 'https://files.realtor.by/tickets/payment_error_001.png', 'payment_error_001.png', 'image/png'
);

INSERT INTO TicketAttachments (
    message_id, url, filename, type
) VALUES (
    7, 'https://files.realtor.by/tickets/review_screenshot_001.png', 'review_screenshot_001.png', 'image/png'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    1, 'CREATE_USER', 'user', 2, TO_TIMESTAMP('2025-11-10T12:00:10','YYYY-MM-DD"T"HH24:MI:SS'), '192.168.1.10', 'Chrome 131', 'Создан пользователь-арендодатель'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    2, 'CREATE_HOUSE', 'house', 1, TO_TIMESTAMP('2026-01-05T09:00:10','YYYY-MM-DD"T"HH24:MI:SS'), '178.124.10.11', 'Firefox 132', 'Создано объявление о сдаче квартиры'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    2, 'UPLOAD_PHOTO', 'house', 1, TO_TIMESTAMP('2026-01-05T09:11:30','YYYY-MM-DD"T"HH24:MI:SS'), '178.124.10.11', 'Firefox 132', 'Добавлены фотографии к объявлению'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    1, 'MODERATE_HOUSE', 'house', 1, TO_TIMESTAMP('2026-01-06T08:20:00','YYYY-MM-DD"T"HH24:MI:SS'), '192.168.1.10', 'Chrome 131', 'Объявление переведено в активный статус'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    7, 'CREATE_BOOKING', 'booking', 1, TO_TIMESTAMP('2026-01-25T09:30:10','YYYY-MM-DD"T"HH24:MI:SS'), '178.120.21.33', 'Edge 130', 'Создана заявка на бронирование'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    2, 'ACCEPT_BOOKING', 'booking', 1, TO_TIMESTAMP('2026-01-25T12:00:10','YYYY-MM-DD"T"HH24:MI:SS'), '178.124.10.11', 'Firefox 132', 'Бронирование подтверждено владельцем'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    7, 'PAY_INVOICE', 'invoice', 1, TO_TIMESTAMP('2026-01-25T12:27:10','YYYY-MM-DD"T"HH24:MI:SS'), '178.120.21.33', 'Edge 130', 'Оплачен счёт картой'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    7, 'CREATE_TICKET', 'support_ticket', 2, TO_TIMESTAMP('2026-02-06T10:10:10','YYYY-MM-DD"T"HH24:MI:SS'), '178.120.21.33', 'Edge 130', 'Создано обращение по возврату залога'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    1, 'CLOSE_TICKET', 'support_ticket', 2, TO_TIMESTAMP('2026-02-08T17:20:00','YYYY-MM-DD"T"HH24:MI:SS'), '192.168.1.20', 'Chrome 131', 'Обращение закрыто после решения вопроса'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    10, 'CREATE_BOOKING', 'booking', 4, TO_TIMESTAMP('2026-03-01T13:10:10','YYYY-MM-DD"T"HH24:MI:SS'), '178.121.55.61', 'Safari 18', 'Создано долгосрочное бронирование'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    1, 'REPLY_TICKET', 'support_ticket', 1, TO_TIMESTAMP('2026-03-03T10:00:10','YYYY-MM-DD"T"HH24:MI:SS'), '192.168.1.21', 'Chrome 131', 'Добавлен ответ в обращение'
);

INSERT INTO AuditLog (
    user_id, action, object_type, object_id, created_at, ip, browser, data
) VALUES (
    8, 'CREATE_TICKET', 'support_ticket', 3, TO_TIMESTAMP('2026-03-06T18:05:10','YYYY-MM-DD"T"HH24:MI:SS'), '178.121.77.91', 'Chrome 131', 'Сообщение об ошибке оплаты'
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    1, 8, 6, DATE '2026-01-10', DATE '2026-01-13', 2, 'BYN', 285.00, 150.00, TO_TIMESTAMP('2026-01-03T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-03T13:20:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-01-13T12:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    2, 9, 6, DATE '2026-01-14', DATE '2026-01-16', 1, 'BYN', 160.00, 120.00, TO_TIMESTAMP('2026-01-08T09:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-08T11:40:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-01-16T11:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    3, 7, 5, DATE '2026-01-20', DATE '2026-02-20', 2, 'BYN', 1200.00, 1200.00, TO_TIMESTAMP('2026-01-12T14:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-13T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    4, 12, 6, DATE '2026-01-25', DATE '2026-02-25', 3, 'BYN', 850.00, 500.00, TO_TIMESTAMP('2026-01-18T16:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-18T18:30:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-02-25T13:10:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    5, 10, 2, DATE '2026-02-01', DATE '2026-03-01', 1, 'BYN', 320.00, 200.00, TO_TIMESTAMP('2026-01-25T10:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-26T09:50:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    6, 8, 2, DATE '2026-02-05', DATE '2026-03-05', 4, 'BYN', 1500.00, 800.00, TO_TIMESTAMP('2026-01-27T12:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-01-28T15:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    7, 9, 6, DATE '2026-02-07', DATE '2026-02-10', 2, 'BYN', 210.00, 100.00, TO_TIMESTAMP('2026-02-01T09:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-01T12:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-02-10T12:45:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    8, 7, 2, DATE '2026-02-10', DATE '2026-02-14', 2, 'BYN', 440.00, 130.00, TO_TIMESTAMP('2026-02-04T11:25:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-04T13:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    10, 12, 6, DATE '2026-02-12', DATE '2026-02-15', 1, 'BYN', 264.00, 100.00, TO_TIMESTAMP('2026-02-06T10:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-06T14:20:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-02-15T11:50:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    1, 10, 2, DATE '2026-02-18', DATE '2026-02-20', 2, 'BYN', 190.00, 150.00, TO_TIMESTAMP('2026-02-10T15:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-11T09:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    2, 7, 3, DATE '2026-02-22', DATE '2026-02-24', 1, 'BYN', 160.00, 120.00, TO_TIMESTAMP('2026-02-15T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    3, 8, 2, DATE '2026-03-01', DATE '2026-04-01', 2, 'BYN', 1200.00, 1200.00, TO_TIMESTAMP('2026-02-20T13:45:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-21T10:30:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    4, 9, 5, DATE '2026-03-15', DATE '2026-04-15', 2, 'BYN', 850.00, 500.00, TO_TIMESTAMP('2026-03-01T08:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-02T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    5, 12, 6, DATE '2026-03-05', DATE '2026-04-05', 1, 'BYN', 320.00, 200.00, TO_TIMESTAMP('2026-02-25T14:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-02-26T09:25:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-04-05T12:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    6, 7, 1, DATE '2026-03-10', DATE '2026-04-10', 4, 'BYN', 1500.00, 800.00, TO_TIMESTAMP('2026-03-01T17:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    7, 8, 4, DATE '2026-03-12', DATE '2026-03-15', 2, 'BYN', 210.00, 100.00, TO_TIMESTAMP('2026-03-03T09:05:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-04T11:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-06T08:30:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    8, 10, 2, DATE '2026-03-18', DATE '2026-03-20', 2, 'BYN', 220.00, 130.00, TO_TIMESTAMP('2026-03-10T12:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-11T10:40:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    4, 12, 2, DATE '2026-03-20', DATE '2026-04-20', 3, 'BYN', 850.00, 500.00, TO_TIMESTAMP('2026-03-12T16:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-13T09:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    10, 9, 6, DATE '2026-03-22', DATE '2026-03-25', 1, 'BYN', 264.00, 100.00, TO_TIMESTAMP('2026-03-14T11:50:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-14T14:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-03-25T11:40:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    1, 7, 5, DATE '2026-04-01', DATE '2026-04-05', 2, 'BYN', 380.00, 150.00, TO_TIMESTAMP('2026-03-20T10:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-21T09:30:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    2, 8, 6, DATE '2026-04-03', DATE '2026-04-06', 1, 'BYN', 240.00, 120.00, TO_TIMESTAMP('2026-03-24T13:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-24T16:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-04-06T12:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    3, 10, 2, DATE '2026-04-10', DATE '2026-05-10', 2, 'BYN', 1200.00, 1200.00, TO_TIMESTAMP('2026-03-28T09:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-03-29T11:45:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    4, 7, 3, DATE '2026-04-12', DATE '2026-05-12', 2, 'BYN', 850.00, 500.00, TO_TIMESTAMP('2026-04-01T12:05:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    5, 9, 2, DATE '2026-04-15', DATE '2026-05-15', 1, 'BYN', 320.00, 200.00, TO_TIMESTAMP('2026-04-05T10:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-04-06T09:40:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    6, 12, 5, DATE '2026-04-20', DATE '2026-05-20', 4, 'BYN', 1500.00, 800.00, TO_TIMESTAMP('2026-04-10T15:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-04-11T12:20:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    7, 10, 6, DATE '2026-04-22', DATE '2026-04-24', 2, 'BYN', 140.00, 100.00, TO_TIMESTAMP('2026-04-12T08:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-04-12T10:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-04-24T11:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    8, 8, 2, DATE '2026-05-01', DATE '2026-05-04', 2, 'BYN', 330.00, 130.00, TO_TIMESTAMP('2026-04-20T14:25:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-04-21T09:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    4, 7, 2, DATE '2026-05-05', DATE '2026-06-05', 2, 'BYN', 850.00, 500.00, TO_TIMESTAMP('2026-04-24T12:45:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-04-25T10:50:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    10, 12, 6, DATE '2026-05-08', DATE '2026-05-10', 1, 'BYN', 176.00, 100.00, TO_TIMESTAMP('2026-04-28T09:05:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-04-28T11:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-05-10T12:15:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    1, 9, 2, DATE '2026-05-12', DATE '2026-05-15', 2, 'BYN', 285.00, 150.00, TO_TIMESTAMP('2026-05-01T13:00:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-05-01T15:30:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    2, 10, 5, DATE '2026-05-15', DATE '2026-05-18', 1, 'BYN', 240.00, 120.00, TO_TIMESTAMP('2026-05-04T10:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-05-05T09:45:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    3, 8, 2, DATE '2026-05-20', DATE '2026-06-20', 2, 'BYN', 1200.00, 1200.00, TO_TIMESTAMP('2026-05-08T14:35:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-05-09T12:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    4, 12, 6, DATE '2026-06-01', DATE '2026-07-01', 3, 'BYN', 850.00, 500.00, TO_TIMESTAMP('2026-05-20T11:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-05-21T09:20:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-07-01T13:00:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    5, 7, 2, DATE '2026-06-05', DATE '2026-07-05', 1, 'BYN', 320.00, 200.00, TO_TIMESTAMP('2026-05-26T10:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-05-27T09:35:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    6, 9, 3, DATE '2026-06-10', DATE '2026-07-10', 4, 'BYN', 1500.00, 800.00, TO_TIMESTAMP('2026-05-30T16:20:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    7, 8, 2, DATE '2026-06-12', DATE '2026-06-14', 2, 'BYN', 140.00, 100.00, TO_TIMESTAMP('2026-06-01T08:55:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-06-01T11:25:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    8, 10, 6, DATE '2026-06-15', DATE '2026-06-18', 2, 'BYN', 330.00, 130.00, TO_TIMESTAMP('2026-06-03T12:15:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-06-03T14:40:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-06-18T11:20:00','YYYY-MM-DD"T"HH24:MI:SS')
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    5, 12, 2, DATE '2026-06-20', DATE '2026-07-20', 1, 'BYN', 320.00, 200.00, TO_TIMESTAMP('2026-06-07T15:10:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-06-08T10:00:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    10, 7, 4, DATE '2026-06-25', DATE '2026-06-28', 1, 'BYN', 264.00, 100.00, TO_TIMESTAMP('2026-06-10T09:30:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-06-10T12:20:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-06-15T08:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL
);

INSERT INTO Bookings (
    house_id, user_id, status, start_date, end_date, guests_count, currency, amount, deposit, created_at, accepted_at, cancelled_at, completed_at
) VALUES (
    1, 8, 6, DATE '2026-07-01', DATE '2026-07-04', 2, 'BYN', 285.00, 150.00, TO_TIMESTAMP('2026-06-20T13:40:00','YYYY-MM-DD"T"HH24:MI:SS'), TO_TIMESTAMP('2026-06-20T16:10:00','YYYY-MM-DD"T"HH24:MI:SS'), NULL, TO_TIMESTAMP('2026-07-04T12:30:00','YYYY-MM-DD"T"HH24:MI:SS')
);

COMMIT;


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
