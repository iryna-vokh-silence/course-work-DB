-- ============================================================
--  БАЗА ДАНИХ «КІНОТЕАТР» (cinema)
--  MySQL 8.x
-- ============================================================

DROP DATABASE IF EXISTS cinema;
CREATE DATABASE cinema CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE cinema;

-- ============================================================
-- 1. ТАБЛИЦІ
-- ============================================================

-- 1.1 Жанри
CREATE TABLE Genres (
    genre_id   INT          NOT NULL AUTO_INCREMENT,
    name       VARCHAR(60)  NOT NULL,
    PRIMARY KEY (genre_id),
    UNIQUE KEY uq_genre_name (name)
) ENGINE=InnoDB;

-- 1.2 Фільми
CREATE TABLE Films (
    film_id      INT           NOT NULL AUTO_INCREMENT,
    title        VARCHAR(200)  NOT NULL,
    genre_id     INT           NOT NULL,
    director     VARCHAR(150)  NOT NULL,
    duration_min INT           NOT NULL COMMENT 'Тривалість у хвилинах',
    release_year YEAR          NOT NULL,
    country      VARCHAR(80)   NOT NULL,
    age_rating   ENUM('0+','6+','12+','16+','18+') NOT NULL DEFAULT '0+',
    description  TEXT,
    PRIMARY KEY (film_id),
    CONSTRAINT fk_film_genre FOREIGN KEY (genre_id) REFERENCES Genres (genre_id)
) ENGINE=InnoDB;

-- 1.3 Зали
CREATE TABLE Halls (
    hall_id      INT          NOT NULL AUTO_INCREMENT,
    name         VARCHAR(60)  NOT NULL,
    total_seats  INT          NOT NULL,
    hall_type    ENUM('Стандарт','3D','IMAX','VIP') NOT NULL DEFAULT 'Стандарт',
    PRIMARY KEY (hall_id)
) ENGINE=InnoDB;

-- 1.4 Сеанси
CREATE TABLE Sessions (
    session_id   INT           NOT NULL AUTO_INCREMENT,
    film_id      INT           NOT NULL,
    hall_id      INT           NOT NULL,
    start_time   DATETIME      NOT NULL,
    end_time     DATETIME      NOT NULL,
    base_price   DECIMAL(8,2)  NOT NULL,
    PRIMARY KEY (session_id),
    CONSTRAINT fk_session_film FOREIGN KEY (film_id) REFERENCES Films (film_id),
    CONSTRAINT fk_session_hall FOREIGN KEY (hall_id) REFERENCES Halls (hall_id)
) ENGINE=InnoDB;

-- 1.5 Клієнти / Глядачі
CREATE TABLE Clients (
    client_id  INT          NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(80)  NOT NULL,
    last_name  VARCHAR(80)  NOT NULL,
    email      VARCHAR(150) NOT NULL,
    phone      VARCHAR(20),
    birthday   DATE,
    reg_date   DATE         NOT NULL DEFAULT (CURDATE()),
    PRIMARY KEY (client_id),
    UNIQUE KEY uq_client_email (email)
) ENGINE=InnoDB;

-- 1.6 Працівники
CREATE TABLE Employees (
    emp_id     INT          NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(80)  NOT NULL,
    last_name  VARCHAR(80)  NOT NULL,
    position   ENUM('Касир','Адміністратор','Менеджер','Технік','Охоронець') NOT NULL,
    salary     DECIMAL(10,2) NOT NULL,
    hire_date  DATE          NOT NULL,
    phone      VARCHAR(20),
    PRIMARY KEY (emp_id)
) ENGINE=InnoDB;

-- 1.7 Квитки
CREATE TABLE Tickets (
    ticket_id    INT           NOT NULL AUTO_INCREMENT,
    session_id   INT           NOT NULL,
    client_id    INT           NOT NULL,
    emp_id       INT           NOT NULL COMMENT 'Касир, що оформив квиток',
    seat_number  VARCHAR(10)   NOT NULL,
    price        DECIMAL(8,2)  NOT NULL,
    sale_date    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status       ENUM('Активний','Використаний','Повернено') NOT NULL DEFAULT 'Активний',
    PRIMARY KEY (ticket_id),
    UNIQUE KEY uq_seat_per_session (session_id, seat_number),
    CONSTRAINT fk_ticket_session  FOREIGN KEY (session_id) REFERENCES Sessions (session_id),
    CONSTRAINT fk_ticket_client   FOREIGN KEY (client_id)  REFERENCES Clients (client_id),
    CONSTRAINT fk_ticket_employee FOREIGN KEY (emp_id)     REFERENCES Employees (emp_id)
) ENGINE=InnoDB;

-- ============================================================
-- 2. НАПОВНЕННЯ ДАНИМИ (INSERT)
-- ============================================================

-- 2.1 Жанри
INSERT INTO Genres (name) VALUES
  ('Бойовик'),
  ('Комедія'),
  ('Драма'),
  ('Жахи'),
  ('Фантастика'),
  ('Анімація'),
  ('Трилер'),
  ('Мелодрама');

-- 2.2 Фільми
INSERT INTO Films (title, genre_id, director, duration_min, release_year, country, age_rating, description) VALUES
  ('Дюна: Частина друга',  5, 'Дені Вільньов',      166, 2024, 'США',        '12+', 'Продовження епічної саги про Пола Атрейдеса.'),
  ('Оппенгеймер',          3, 'Крістофер Нолан',     180, 2023, 'США',        '16+', 'Біографічна драма про батька атомної бомби.'),
  ('Міньйони',             6, 'Кайл Балда',           87, 2022, 'США',        '0+',  'Пригоди жовтих друзів у пошуках злодія.'),
  ('Назад додому',         8, 'Тайка Ваітіті',       112, 2023, 'Австралія',  '6+',  'Зворушлива мелодрама про повернення.'),
  ('Чужий: Ромул',         4, 'Фіде Альварес',       119, 2024, 'США',        '18+', 'Новий розділ жахної франшизи.'),
  ('Гладіатор II',         1, 'Рідлі Скотт',         148, 2024, 'США/Велика Британія', '16+', 'Продовження легендарного бойовика.'),
  ('Думки вголос',         6, 'Пете Доктер',          97, 2024, 'США',        '0+',  'Нові емоції дорослішання від Pixar.'),
  ('Субстанція',           4, 'Корaлі Фаржа',        140, 2024, 'Франція',    '18+', 'Боді-горор про культ вічної молодості.');

-- 2.3 Зали
INSERT INTO Halls (name, total_seats, hall_type) VALUES
  ('Зал 1 — Стандарт', 120, 'Стандарт'),
  ('Зал 2 — 3D',        90, '3D'),
  ('Зал 3 — IMAX',      60, 'IMAX'),
  ('Зал 4 — VIP',       30, 'VIP');

-- 2.4 Сеанси
INSERT INTO Sessions (film_id, hall_id, start_time, end_time, base_price) VALUES
  (1, 3, '2025-06-01 10:00:00', '2025-06-01 12:46:00', 250.00),
  (1, 2, '2025-06-01 14:00:00', '2025-06-01 16:46:00', 200.00),
  (2, 1, '2025-06-01 11:00:00', '2025-06-01 14:00:00', 180.00),
  (3, 1, '2025-06-01 15:00:00', '2025-06-01 16:27:00', 150.00),
  (4, 4, '2025-06-01 18:00:00', '2025-06-01 19:52:00', 350.00),
  (5, 2, '2025-06-02 20:00:00', '2025-06-02 21:59:00', 220.00),
  (6, 1, '2025-06-02 12:00:00', '2025-06-02 14:28:00', 160.00),
  (7, 1, '2025-06-02 16:00:00', '2025-06-02 17:37:00', 140.00),
  (8, 4, '2025-06-02 21:00:00', '2025-06-02 23:20:00', 380.00),
  (1, 3, '2025-06-03 10:00:00', '2025-06-03 12:46:00', 250.00);

-- 2.5 Клієнти
INSERT INTO Clients (first_name, last_name, email, phone, birthday, reg_date) VALUES
  ('Олена',    'Коваленко', 'olena.kovalenko@gmail.com',  '+380501234567', '1995-03-12', '2024-01-10'),
  ('Іван',     'Петренко',  'ivan.petrenko@ukr.net',      '+380672345678', '1988-07-25', '2024-02-14'),
  ('Марія',    'Іваненко',  'mariia.ivanenko@gmail.com',  '+380933456789', '2000-11-03', '2024-03-01'),
  ('Андрій',   'Шевченко',  'andrii.shevchenko@gmail.com','+380504567890', '1992-05-18', '2024-03-20'),
  ('Тетяна',   'Мельник',   'tetiana.melnyk@meta.ua',     '+380675678901', '1985-09-30', '2024-04-05'),
  ('Олексій',  'Бондаренко','oleksii.bondarenko@ukr.net', '+380936789012', '1998-12-14', '2024-05-15'),
  ('Наталія',  'Сидоренко', 'nataliia.sydorenko@gmail.com','+380507890123','2003-02-28', '2024-06-01'),
  ('Дмитро',   'Кравченко', 'dmytro.kravchenko@ukr.net',  '+380678901234', '1990-06-07', '2024-07-10');

-- 2.6 Працівники
INSERT INTO Employees (first_name, last_name, position, salary, hire_date, phone) VALUES
  ('Оксана',   'Лисенко',   'Касир',         18000.00, '2022-03-15', '+380501112233'),
  ('Василь',   'Гриценко',  'Касир',         18000.00, '2023-06-01', '+380672223344'),
  ('Людмила',  'Ткаченко',  'Адміністратор', 28000.00, '2021-09-10', '+380933334455'),
  ('Сергій',   'Харченко',  'Менеджер',      35000.00, '2020-01-05', '+380504445566'),
  ('Галина',   'Остапенко', 'Технік',        22000.00, '2022-11-20', '+380675556677'),
  ('Микола',   'Павленко',  'Охоронець',     16000.00, '2023-02-14', '+380936667788');

-- 2.7 Квитки
INSERT INTO Tickets (session_id, client_id, emp_id, seat_number, price, sale_date, status) VALUES
  (1, 1, 1, 'A1',  250.00, '2025-05-28 10:15:00', 'Активний'),
  (1, 2, 1, 'A2',  250.00, '2025-05-28 10:16:00', 'Активний'),
  (2, 3, 2, 'B5',  200.00, '2025-05-29 09:00:00', 'Активний'),
  (3, 4, 1, 'C3',  180.00, '2025-05-29 11:30:00', 'Активний'),
  (4, 5, 2, 'A10', 150.00, '2025-05-30 14:00:00', 'Активний'),
  (5, 6, 1, 'VIP1',350.00, '2025-05-30 15:00:00', 'Активний'),
  (6, 7, 2, 'D4',  220.00, '2025-05-31 10:00:00', 'Активний'),
  (7, 8, 1, 'E2',  160.00, '2025-05-31 11:00:00', 'Активний'),
  (3, 1, 2, 'C4',  180.00, '2025-05-29 12:00:00', 'Повернено'),
  (8, 2, 1, 'A3',  140.00, '2025-06-01 09:00:00', 'Активний'),
  (9, 3, 2, 'VIP2',380.00, '2025-06-01 10:00:00', 'Активний'),
  (1, 4, 1, 'B1',  250.00, '2025-05-28 10:20:00', 'Використаний'),
  (2, 5, 2, 'B6',  200.00, '2025-05-29 09:05:00', 'Активний'),
  (5, 6, 1, 'VIP2',350.00, '2025-05-30 15:05:00', 'Активний'),
  (10,7, 2, 'A5',  250.00, '2025-06-02 08:00:00', 'Активний');

-- ============================================================
-- 3. SQL-ЗАПИТИ
-- ============================================================

-- Запит 1 (вибірка): всі фільми
SELECT * FROM Films;

-- Запит 2 (вибірка): назва та жанр
SELECT f.title AS Фільм, g.name AS Жанр
FROM Films f
JOIN Genres g ON f.genre_id = g.genre_id;

-- Запит 3 (фільтрація WHERE): фільми для дорослих 18+
SELECT title, director, release_year
FROM Films
WHERE age_rating = '18+';

-- Запит 4 (фільтрація): сеанси у конкретний день
SELECT s.session_id, f.title, h.name AS Зал, s.start_time, s.base_price
FROM Sessions s
JOIN Films f ON s.film_id = f.film_id
JOIN Halls h ON s.hall_id = h.hall_id
WHERE DATE(s.start_time) = '2025-06-01';

-- Запит 5 (сортування ORDER BY): фільми за тривалістю (спадання)
SELECT title, duration_min, director
FROM Films
ORDER BY duration_min DESC;

-- Запит 6 (сортування): клієнти за датою реєстрації
SELECT CONCAT(first_name, ' ', last_name) AS Клієнт, email, reg_date
FROM Clients
ORDER BY reg_date ASC;

-- Запит 7 (JOIN): квитки з деталями клієнта та сеансу
SELECT
    t.ticket_id,
    CONCAT(c.first_name, ' ', c.last_name) AS Клієнт,
    f.title                                 AS Фільм,
    h.name                                  AS Зал,
    s.start_time                            AS Початок,
    t.seat_number                           AS Місце,
    t.price                                 AS Ціна,
    t.status
FROM Tickets t
JOIN Sessions s  ON t.session_id = s.session_id
JOIN Films f     ON s.film_id    = f.film_id
JOIN Halls h     ON s.hall_id    = h.hall_id
JOIN Clients c   ON t.client_id  = c.client_id;

-- Запит 8 (JOIN): касир, який продав квиток
SELECT
    t.ticket_id,
    CONCAT(e.first_name, ' ', e.last_name) AS Касир,
    CONCAT(c.first_name, ' ', c.last_name) AS Клієнт,
    f.title AS Фільм,
    t.price
FROM Tickets t
JOIN Employees e ON t.emp_id    = e.emp_id
JOIN Clients c   ON t.client_id = c.client_id
JOIN Sessions s  ON t.session_id= s.session_id
JOIN Films f     ON s.film_id   = f.film_id;

-- Запит 9 (розрахункове поле): вік фільму
SELECT title, release_year,
       (YEAR(CURDATE()) - release_year) AS Років_з_виходу
FROM Films
ORDER BY Років_з_виходу DESC;

-- Запит 10 (GROUP BY): кількість квитків за сеансом
SELECT
    s.session_id,
    f.title             AS Фільм,
    s.start_time        AS Початок,
    COUNT(t.ticket_id)  AS Продано_квитків,
    SUM(t.price)        AS Виручка
FROM Sessions s
JOIN Films f ON s.film_id = f.film_id
LEFT JOIN Tickets t ON t.session_id = s.session_id
GROUP BY s.session_id, f.title, s.start_time
ORDER BY Виручка DESC;

-- Запит 11 (GROUP BY): дохід по жанрах
SELECT
    g.name              AS Жанр,
    COUNT(t.ticket_id)  AS Кількість_квитків,
    SUM(t.price)        AS Загальний_дохід,
    ROUND(AVG(t.price), 2) AS Середня_ціна
FROM Tickets t
JOIN Sessions s ON t.session_id = s.session_id
JOIN Films f    ON s.film_id    = f.film_id
JOIN Genres g   ON f.genre_id   = g.genre_id
GROUP BY g.name
ORDER BY Загальний_дохід DESC;

-- Запит 12 (GROUP BY): кількість квитків по касирах
SELECT
    CONCAT(e.first_name, ' ', e.last_name) AS Касир,
    COUNT(t.ticket_id)                      AS Продано_квитків,
    SUM(t.price)                            AS Виручка
FROM Tickets t
JOIN Employees e ON t.emp_id = e.emp_id
GROUP BY e.emp_id, e.first_name, e.last_name
ORDER BY Виручка DESC;

-- Запит 13 (підзапит): фільми, на які продано більше квитків ніж у середньому
SELECT f.title, COUNT(t.ticket_id) AS Кількість_квитків
FROM Tickets t
JOIN Sessions s ON t.session_id = s.session_id
JOIN Films f    ON s.film_id    = f.film_id
GROUP BY f.film_id, f.title
HAVING COUNT(t.ticket_id) > (
    SELECT AVG(cnt) FROM (
        SELECT COUNT(t2.ticket_id) AS cnt
        FROM Tickets t2
        JOIN Sessions s2 ON t2.session_id = s2.session_id
        GROUP BY s2.film_id
    ) AS sub
);

-- Запит 14 (підзапит): клієнти, які купили більше 1 квитка
SELECT CONCAT(first_name, ' ', last_name) AS Клієнт, email
FROM Clients
WHERE client_id IN (
    SELECT client_id
    FROM Tickets
    GROUP BY client_id
    HAVING COUNT(*) > 1
);

-- Запит 15 (звіт): детальний звіт продажів
SELECT
    t.ticket_id                             AS №_Квитка,
    t.sale_date                             AS Дата_продажу,
    CONCAT(c.first_name,' ',c.last_name)    AS Клієнт,
    f.title                                 AS Фільм,
    g.name                                  AS Жанр,
    h.name                                  AS Зал,
    s.start_time                            AS Час_сеансу,
    t.seat_number                           AS Місце,
    t.price                                 AS Ціна,
    t.status                                AS Статус,
    CONCAT(e.first_name,' ',e.last_name)    AS Касир
FROM Tickets t
JOIN Sessions s  ON t.session_id = s.session_id
JOIN Films f     ON s.film_id    = f.film_id
JOIN Genres g    ON f.genre_id   = g.genre_id
JOIN Halls h     ON s.hall_id    = h.hall_id
JOIN Clients c   ON t.client_id  = c.client_id
JOIN Employees e ON t.emp_id     = e.emp_id
ORDER BY t.sale_date;

-- Запит 16 (UPDATE): зміна статусу квитка
UPDATE Tickets SET status = 'Використаний' WHERE ticket_id = 1;

-- Запит 17 (UPDATE): підвищення зарплати касирам
SET SQL_SAFE_UPDATES = 0;
UPDATE Employees SET salary = salary * 1.10 WHERE position = 'Касир';
SET SQL_SAFE_UPDATES = 1;

-- Запит 18 (DELETE): видалення повернених квитків старших за рік
DELETE FROM Tickets
WHERE status = 'Повернено'
  AND sale_date < DATE_SUB(CURDATE(), INTERVAL 1 YEAR);

-- ============================================================
-- 4. ПРАВА ДОСТУПУ
-- ============================================================

DROP USER IF EXISTS 'cinema_cashier'@'%';
DROP USER IF EXISTS 'cinema_manager'@'%';
DROP USER IF EXISTS 'cinema_admin'@'%';

-- Касир: переглядає сеанси/фільми, продає квитки
CREATE USER 'cinema_cashier'@'%' IDENTIFIED BY 'cashier2025';
GRANT SELECT ON cinema.Films    TO 'cinema_cashier'@'%';
GRANT SELECT ON cinema.Sessions TO 'cinema_cashier'@'%';
GRANT SELECT ON cinema.Halls    TO 'cinema_cashier'@'%';
GRANT SELECT ON cinema.Genres   TO 'cinema_cashier'@'%';
GRANT SELECT ON cinema.Clients  TO 'cinema_cashier'@'%';
GRANT SELECT, INSERT, UPDATE ON cinema.Tickets  TO 'cinema_cashier'@'%';
GRANT SELECT, INSERT, UPDATE ON cinema.Clients  TO 'cinema_cashier'@'%';

-- Менеджер: керує репертуаром та аналітикою
CREATE USER 'cinema_manager'@'%' IDENTIFIED BY 'manager2025';
GRANT SELECT ON cinema.*                     TO 'cinema_manager'@'%';
GRANT INSERT, UPDATE ON cinema.Films         TO 'cinema_manager'@'%';
GRANT INSERT, UPDATE ON cinema.Sessions      TO 'cinema_manager'@'%';
GRANT INSERT, UPDATE ON cinema.Genres        TO 'cinema_manager'@'%';
GRANT INSERT, UPDATE ON cinema.Halls         TO 'cinema_manager'@'%';

-- Адміністратор: повний доступ
CREATE USER 'cinema_admin'@'%' IDENTIFIED BY 'admin2025';
GRANT ALL PRIVILEGES ON cinema.* TO 'cinema_admin'@'%' WITH GRANT OPTION;

FLUSH PRIVILEGES;

-- ============================================================
-- 5. ЗБЕРЕЖЕНІ ПРОЦЕДУРИ
-- ============================================================

DELIMITER //

-- 5.1 Розклад на конкретну дату
DROP PROCEDURE IF EXISTS sp_schedule_by_date//
CREATE PROCEDURE sp_schedule_by_date(IN p_date DATE)
BEGIN
    SELECT
        s.session_id,
        f.title                 AS Фільм,
        g.name                  AS Жанр,
        h.name                  AS Зал,
        h.hall_type             AS Тип_залу,
        s.start_time            AS Початок,
        s.end_time              AS Кінець,
        s.base_price            AS Ціна_грн,
        f.age_rating            AS Вік,
        (h.total_seats - COUNT(t.ticket_id)) AS Вільних_місць
    FROM Sessions s
    JOIN Films f    ON s.film_id   = f.film_id
    JOIN Genres g   ON f.genre_id  = g.genre_id
    JOIN Halls h    ON s.hall_id   = h.hall_id
    LEFT JOIN Tickets t ON t.session_id = s.session_id AND t.status != 'Повернено'
    WHERE DATE(s.start_time) = p_date
    GROUP BY s.session_id, f.title, g.name, h.name, h.hall_type,
             s.start_time, s.end_time, s.base_price, f.age_rating, h.total_seats
    ORDER BY s.start_time;
END//

-- 5.2 Продаж квитка (з перевірками)
DROP PROCEDURE IF EXISTS sp_sell_ticket//
CREATE PROCEDURE sp_sell_ticket(
    IN  p_session_id  INT,
    IN  p_client_id   INT,
    IN  p_emp_id      INT,
    IN  p_seat        VARCHAR(10),
    IN  p_price       DECIMAL(8,2),
    OUT p_ticket_id   INT
)
BEGIN
    DECLARE v_exists INT DEFAULT 0;

    -- Перевірка: сеанс існує
    SELECT COUNT(*) INTO v_exists FROM Sessions WHERE session_id = p_session_id;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Сеанс не знайдено';
    END IF;

    -- Перевірка: клієнт існує
    SELECT COUNT(*) INTO v_exists FROM Clients WHERE client_id = p_client_id;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Клієнта не знайдено';
    END IF;

    -- Перевірка: місце вільне
    SELECT COUNT(*) INTO v_exists
    FROM Tickets
    WHERE session_id = p_session_id AND seat_number = p_seat AND status != 'Повернено';
    IF v_exists > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Місце вже заброньовано';
    END IF;

    INSERT INTO Tickets (session_id, client_id, emp_id, seat_number, price)
    VALUES (p_session_id, p_client_id, p_emp_id, p_seat, p_price);

    SET p_ticket_id = LAST_INSERT_ID();
END//

-- 5.3 Дохід за період
DROP PROCEDURE IF EXISTS sp_revenue_report//
CREATE PROCEDURE sp_revenue_report(IN p_from DATE, IN p_to DATE)
BEGIN
    SELECT
        DATE(t.sale_date)       AS Дата,
        COUNT(t.ticket_id)      AS Квитків,
        SUM(t.price)            AS Виручка_грн,
        ROUND(AVG(t.price), 2)  AS Середня_ціна
    FROM Tickets t
    WHERE DATE(t.sale_date) BETWEEN p_from AND p_to
      AND t.status != 'Повернено'
    GROUP BY DATE(t.sale_date)
    ORDER BY Дата;
END//

-- 5.4 Повернення квитка
DROP PROCEDURE IF EXISTS sp_return_ticket//
CREATE PROCEDURE sp_return_ticket(IN p_ticket_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    SELECT status INTO v_status FROM Tickets WHERE ticket_id = p_ticket_id;
    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Квиток не знайдено';
    END IF;
    IF v_status != 'Активний' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Квиток не може бути повернений';
    END IF;
    UPDATE Tickets SET status = 'Повернено' WHERE ticket_id = p_ticket_id;
    SELECT CONCAT('Квиток #', p_ticket_id, ' успішно повернено') AS Результат;
END//

-- 5.5 Топ-фільми за продажами
DROP PROCEDURE IF EXISTS sp_top_films//
CREATE PROCEDURE sp_top_films(IN p_limit INT)
BEGIN
    SELECT
        f.title             AS Фільм,
        g.name              AS Жанр,
        COUNT(t.ticket_id)  AS Квитків_продано,
        SUM(t.price)        AS Загальний_дохід
    FROM Tickets t
    JOIN Sessions s ON t.session_id = s.session_id
    JOIN Films f    ON s.film_id    = f.film_id
    JOIN Genres g   ON f.genre_id   = g.genre_id
    WHERE t.status != 'Повернено'
    GROUP BY f.film_id, f.title, g.name
    ORDER BY Квитків_продано DESC
    LIMIT p_limit;
END//

-- ============================================================
-- 6. ЗБЕРЕЖЕНІ ПРОЦЕДУРИ ДЛЯ ПРАВ ДОСТУПУ
-- ============================================================

DROP PROCEDURE IF EXISTS pr_grant_cashier//
CREATE PROCEDURE pr_grant_cashier()
BEGIN
    GRANT SELECT ON cinema.Films    TO 'cinema_cashier'@'%';
    GRANT SELECT ON cinema.Sessions TO 'cinema_cashier'@'%';
    GRANT SELECT, INSERT, UPDATE ON cinema.Tickets TO 'cinema_cashier'@'%';
    GRANT SELECT, INSERT, UPDATE ON cinema.Clients TO 'cinema_cashier'@'%';
    FLUSH PRIVILEGES;
    SELECT 'Права касира видано успішно' AS Результат;
END//

DROP PROCEDURE IF EXISTS pr_grant_manager//
CREATE PROCEDURE pr_grant_manager()
BEGIN
    GRANT SELECT ON cinema.*                 TO 'cinema_manager'@'%';
    GRANT INSERT, UPDATE ON cinema.Films     TO 'cinema_manager'@'%';
    GRANT INSERT, UPDATE ON cinema.Sessions  TO 'cinema_manager'@'%';
    GRANT INSERT, UPDATE ON cinema.Genres    TO 'cinema_manager'@'%';
    FLUSH PRIVILEGES;
    SELECT 'Права менеджера видано успішно' AS Результат;
END//

DROP PROCEDURE IF EXISTS pr_grant_admin//
CREATE PROCEDURE pr_grant_admin()
BEGIN
    GRANT ALL PRIVILEGES ON cinema.* TO 'cinema_admin'@'%' WITH GRANT OPTION;
    FLUSH PRIVILEGES;
    SELECT 'Права адміністратора видано успішно' AS Результат;
END//

-- ============================================================
-- 7. ТРИГЕРИ
-- ============================================================

-- 7.1 Перевірка позиції при вставці працівника
DROP TRIGGER IF EXISTS trg_check_employee_position_insert//
CREATE TRIGGER trg_check_employee_position_insert
BEFORE INSERT ON Employees
FOR EACH ROW
BEGIN
    IF NEW.position NOT IN ('Касир','Адміністратор','Менеджер','Технік','Охоронець') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Недопустима посада працівника';
    END IF;
    IF NEW.salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Зарплата повинна бути більше нуля';
    END IF;
END//

-- 7.2 Перевірка позиції при оновленні працівника
DROP TRIGGER IF EXISTS trg_check_employee_position_update//
CREATE TRIGGER trg_check_employee_position_update
BEFORE UPDATE ON Employees
FOR EACH ROW
BEGIN
    IF NEW.position NOT IN ('Касир','Адміністратор','Менеджер','Технік','Охоронець') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Недопустима посада працівника';
    END IF;
    IF NEW.salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Зарплата повинна бути більше нуля';
    END IF;
END//

-- 7.3 Перевірка квитка перед вставкою
DROP TRIGGER IF EXISTS trg_validate_ticket_insert//
CREATE TRIGGER trg_validate_ticket_insert
BEFORE INSERT ON Tickets
FOR EACH ROW
BEGIN
    DECLARE v_seats INT;
    DECLARE v_sold  INT;

    -- Ціна не від'ємна
    IF NEW.price < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ціна квитка не може бути від''ємною';
    END IF;

    -- Місце вказане
    SET NEW.seat_number = TRIM(NEW.seat_number);
    IF NEW.seat_number IS NULL OR NEW.seat_number = '' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Номер місця обов''язковий';
    END IF;

    -- Не перевищувати місткість залу
    SELECT h.total_seats INTO v_seats
    FROM Sessions s JOIN Halls h ON s.hall_id = h.hall_id
    WHERE s.session_id = NEW.session_id;

    SELECT COUNT(*) INTO v_sold
    FROM Tickets
    WHERE session_id = NEW.session_id AND status != 'Повернено';

    IF v_sold >= v_seats THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Усі місця в залі зайняті';
    END IF;
END//

-- 7.4 Автоматичне оновлення статусу квитка після сеансу
DROP TRIGGER IF EXISTS trg_auto_mark_used//
CREATE TRIGGER trg_auto_mark_used
BEFORE UPDATE ON Tickets
FOR EACH ROW
BEGIN
    DECLARE v_end DATETIME;
    SELECT end_time INTO v_end FROM Sessions WHERE session_id = NEW.session_id;
    IF NEW.status = 'Активний' AND NOW() > v_end THEN
        SET NEW.status = 'Використаний';
    END IF;
END//

DELIMITER ;

-- ============================================================
-- 8. ВИКЛИКИ ПРОЦЕДУР (ПЕРЕВІРКА)
-- ============================================================

-- Розклад на 1 червня 2025
CALL sp_schedule_by_date('2025-06-01');

-- Продаж квитка (клієнт 1, сеанс 3, касир 2, місце D5, ціна 180)
SET @new_ticket = NULL;
CALL sp_sell_ticket(3, 1, 2, 'D5', 180.00, @new_ticket);
SELECT @new_ticket AS Новий_квиток_id;

-- Звіт за травень 2025
CALL sp_revenue_report('2025-05-01', '2025-05-31');

-- Топ-3 фільми
CALL sp_top_films(3);

-- Повернення квитка #9
CALL sp_return_ticket(9);

-- Перегляд прав доступу
SELECT User, Host, Select_priv, Insert_priv, Update_priv, Delete_priv
FROM mysql.user
WHERE User IN ('cinema_cashier','cinema_manager','cinema_admin')
ORDER BY User;
