-- =============================================================================
-- JOIN (ОБЪЕДИНЕНИЕ ТАБЛИЦ)
-- =============================================================================

-- Таблица для хранения истории транзакций (заправок) транспортных средств.
-- Эта таблица фиксирует факты расхода топлива и привязывает их к конкретным станциям из справочника 'stations'.

CREATE TABLE IF NOT EXISTS transactions (

    -- Уникальный внутренний идентификатор транзакции (суррогатный ключ).
    -- AUTO_INCREMENT автоматически генерирует уникальный номер для каждой новой заправки.
    -- Используется как первичный ключ для быстрой идентификации конкретной операции в базе.

    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Внешний ключ, связывающий транзакцию с конкретной заправочной станцией.
    -- Ссылается на поле 'id' в таблице 'stations'.
    -- Это обеспечивает целостность данных: нельзя создать запись о заправке на несуществующей станции.
    -- Позволяет выполнять JOIN-запросы для получения адреса и города станции вместе с данными чека.

    station_id INT,

    -- Тип заправленного топлива (например, 'ДТ', 'А-95', 'А-95+').
    -- Хранится в текстовом формате для гибкости, так как ассортимент может меняться.
    -- Может использоваться для анализа расхода разных видов топлива.

    fuel_type VARCHAR(20),

    -- Объем заправленного топлива в литрах.
    -- Используется тип DECIMAL(10, 2) для обеспечения высокой точности вычислений.
    -- В отличие от FLOAT/DOUBLE, DECIMAL исключает ошибки округления при финансовых подсчетах и суммировании объемов.

    liters DECIMAL(10, 2),

    -- Цена за один литр топлива на момент заправки.
    -- Также использует тип DECIMAL(10, 2) для точного хранения денежных значений (до копеек).
    -- Позволяет впоследствии рассчитать общую сумму чека (liters * price_per_liter) без погрешностей.

    price_per_liter DECIMAL(10, 2),

    -- Дата и время совершения заправки.
    -- DEFAULT CURRENT_TIMESTAMP автоматически устанавливает текущее время сервера при создании записи.
    -- Используется для построения временных рядов, отчетов по периодам и анализа динамики расхода топлива.

    transaction_date DATETIME DEFAULT CURRENT_TIMESTAMP,

    -- Ограничение внешнего ключа (Foreign Key Constraint).
    -- Явно указывает, что поле 'station_id' связано с первичным ключом таблицы 'stations'.
    -- Гарантирует ссылочную целостность: база данных не позволит удалить станцию, если по ней есть истории заправок
    -- (или потребует каскадного удаления, если настроено соответствующее правило).

    FOREIGN KEY (station_id) REFERENCES stations(id)
);

-- Вставка данных транзакций

INSERT INTO transactions (station_id, fuel_type, liters, price_per_liter) VALUES
(3, 'Diesel', 50.00, 45.00),
(3, 'A-95', 30.00, 42.00),
(5, 'Diesel', 100.00, 44.50),
(8, 'A-95+', 40.00, 48.00),
(3, 'Diesel', 25.00, 45.00);

-- INNER JOIN: Получение деталей транзакции вместе с адресом станции

SELECT 
    t.id as transaction_id,
    s.address,
    s.city,
    t.fuel_type,
    t.liters,
    t.transaction_date
FROM transactions t
INNER JOIN stations s ON t.station_id = s.id;

-- JOIN с WHERE: Фильтрация транзакций для конкретного города

SELECT 
    s.city,
    t.fuel_type,
    t.liters
FROM transactions t
JOIN stations s ON t.station_id = s.id
WHERE s.city = 'Київ';

-- JOIN с GROUP BY: Расчет общего количества проданных литров по каждой станции

SELECT 
    s.address,
    SUM(t.liters) as total_liters_sold
FROM transactions t
JOIN stations s ON t.station_id = s.id
GROUP BY s.id, s.address
ORDER BY total_liters_sold DESC;

-- JOIN с GROUP BY: Расчет общей выручки по регионам

SELECT 
    s.region,
    SUM(t.liters * t.price_per_liter) as total_revenue
FROM transactions t
JOIN stations s ON t.station_id = s.id
GROUP BY s.region;

-- LEFT JOIN: Поиск станций, у которых нет транзакций

SELECT 
    s.address,
    t.id as transaction_id
FROM stations s
LEFT JOIN transactions t ON s.id = t.station_id
WHERE t.id IS NULL;
