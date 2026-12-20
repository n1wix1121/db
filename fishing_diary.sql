-- Рыболовный дневник

CREATE DATABASE Fishing;
GO

USE Fishing;
GO

CREATE TABLE Water (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    name NVARCHAR(100),
    type NVARCHAR(50),
    area DECIMAL(10,2)
);
GO

CREATE TABLE Fish (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    name NVARCHAR(100),
    min_weight DECIMAL(6,2),
    protected BIT DEFAULT 0
);
GO

CREATE TABLE Fishing (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    water_id UNIQUEIDENTIFIER,
    date_start DATETIME2,
    hours DECIMAL(5,1),
    success BIT,
    FOREIGN KEY (water_id) REFERENCES Water(id)
);
GO

CREATE TABLE Catch (
    id UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    fishing_id UNIQUEIDENTIFIER,
    fish_id UNIQUEIDENTIFIER,
    weight DECIMAL(6,2),
    catch_date DATETIME2,
    released BIT,
    FOREIGN KEY (fishing_id) REFERENCES Fishing(id),
    FOREIGN KEY (fish_id) REFERENCES Fish(id)
);
GO

-- таблица для связи много ко многим
CREATE TABLE WaterFish (
    water_id UNIQUEIDENTIFIER,
    fish_id UNIQUEIDENTIFIER,
    PRIMARY KEY (water_id, fish_id),
    FOREIGN KEY (water_id) REFERENCES Water(id),
    FOREIGN KEY (fish_id) REFERENCES Fish(id)
);
GO

-- уникальный индекс
CREATE UNIQUE INDEX ix_fish_name ON Fish(name);
GO

-- данные

INSERT INTO Water(name, type, area) VALUES
(N'Озеро Лесное', N'озеро', 12.5),
(N'Волга', N'река', 15000),
(N'Пруд', N'пруд', 0.8);

INSERT INTO Fish(name, min_weight, protected) VALUES
(N'Щука', 0.5, 0),
(N'Окунь', 0.1, 0),
(N'Карп', 1, 0),
(N'Сом', 2, 1);

DECLARE @w1 UNIQUEIDENTIFIER = (SELECT id FROM Water WHERE name = N'Озеро Лесное');
DECLARE @w2 UNIQUEIDENTIFIER = (SELECT id FROM Water WHERE name = N'Волга');
DECLARE @w3 UNIQUEIDENTIFIER = (SELECT id FROM Water WHERE name = N'Пруд');

INSERT INTO Fishing(water_id, date_start, hours, success) VALUES
(@w1, '2026-04-10 06:00:00', 5.5, 1),
(@w2, '2026-05-02 07:00:00', 8, 1),
(@w1, '2026-04-15 06:30:00', 4, 0),
(@w2, '2026-05-10 05:30:00', 6.5, 1),
(@w3, '2026-05-20 08:00:00', 3.5, 1),
(@w2, '2026-06-01 05:00:00', 9, 1);

DECLARE @f1 UNIQUEIDENTIFIER = (SELECT id FROM Fish WHERE name = N'Щука');
DECLARE @f2 UNIQUEIDENTIFIER = (SELECT id FROM Fish WHERE name = N'Окунь');
DECLARE @f3 UNIQUEIDENTIFIER = (SELECT id FROM Fish WHERE name = N'Карп');

INSERT INTO Catch(fishing_id, fish_id, weight, catch_date, released) VALUES
((SELECT id FROM Fishing WHERE date_start = '2026-04-10 06:00:00'), @f1, 1.2, '2026-04-10 08:15:00', 1),
((SELECT id FROM Fishing WHERE date_start = '2026-04-10 06:00:00'), @f2, 0.35, '2026-04-10 09:00:00', 0),
((SELECT id FROM Fishing WHERE date_start = '2026-05-02 07:00:00'), @f1, 0.8, '2026-05-02 09:30:00', 0),
((SELECT id FROM Fishing WHERE date_start = '2026-05-10 05:30:00'), @f3, 2.5, '2026-05-10 11:00:00', 1),
((SELECT id FROM Fishing WHERE date_start = '2026-05-20 08:00:00'), @f3, 3.1, '2026-05-20 10:20:00', 1),
((SELECT id FROM Fishing WHERE date_start = '2026-06-01 05:00:00'), @f1, 0.9, '2026-06-01 08:00:00', 0);

INSERT INTO WaterFish VALUES
(@w1, @f1), (@w1, @f2), (@w2, @f1), (@w2, @f3), (@w3, @f3);
GO

-- 1 выборка с фильтрацией и сортировкой

SELECT * FROM Water WHERE type = N'озеро' ORDER BY area DESC;

SELECT f.name, c.weight, c.catch_date
FROM Catch c
JOIN Fish f ON f.id = c.fish_id
WHERE c.weight > 1
ORDER BY c.weight DESC;

-- 2 изменение и удаление

UPDATE Fishing SET success = 1 WHERE hours > 5;

UPDATE Fish SET name = N'Окунь речной' WHERE name = N'Окунь';

DELETE FROM Catch WHERE weight < 0.3;

-- 3 группировка

SELECT f.name, COUNT(c.id) AS kol, AVG(c.weight) AS avg_weight
FROM Fish f
LEFT JOIN Catch c ON c.fish_id = f.id
GROUP BY f.name
ORDER BY kol DESC;

SELECT w.name, COUNT(f.id) AS trips
FROM Water w
JOIN Fishing f ON f.water_id = w.id
GROUP BY w.name
HAVING COUNT(f.id) > 1;

-- 4 соединения

-- левое
SELECT w.name, c.weight
FROM Water w
LEFT JOIN Fishing f ON f.water_id = w.id
LEFT JOIN Catch c ON c.fishing_id = f.id;

-- правое
SELECT c.weight, f.name
FROM Catch c
RIGHT JOIN Fish f ON f.id = c.fish_id;

-- пересечение
SELECT w.name, f.name
FROM Water w
INNER JOIN WaterFish wf ON wf.water_id = w.id
INNER JOIN Fish f ON f.id = wf.fish_id;
