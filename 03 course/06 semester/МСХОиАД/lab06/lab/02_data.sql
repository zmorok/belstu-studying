PRAGMA foreign_keys = ON;

INSERT INTO LocalUsers (user_id, full_name, email, phone)
VALUES
    (1, 'Иван Петров', 'ivan@example.com', '+375291111111'),
    (2, 'Анна Сидорова', 'anna@example.com', '+375292222222');

INSERT INTO LocalHouses (
    house_id, server_house_id, owner_user_id, title, city_name, district_name, price, rental_type, status
)
VALUES
    (1, 101, 1, 'Уютная квартира в центре', 'Минск', 'Центральный', 120.00, 1, 3),
    (2, 102, 1, 'Студия возле метро', 'Минск', 'Фрунзенский', 90.00, 1, 3),
    (3, 103, 2, 'Дом с террасой', 'Гродно', 'Октябрьский', 700.00, 2, 3);

INSERT INTO LocalHousePhotos (house_id, url, is_main)
VALUES
    (1, 'https://img.local/house1_main.jpg', 1),
    (1, 'https://img.local/house1_2.jpg', 0),
    (2, 'https://img.local/house2_main.jpg', 1);

INSERT INTO LocalFavorites (user_id, house_id, note)
VALUES
    (1, 2, 'Проверить доступность на выходные'),
    (2, 1, 'Нравится расположение');
	