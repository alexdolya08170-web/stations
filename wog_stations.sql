-- USE wog_fuel_tracking;

-- Таблица для хранения информации о заправочных станциях сети

CREATE TABLE stations (
    -- Уникальный внутренний идентификатор записи. 
    -- AUTO_INCREMENT означает, что база данных сама присвоит следующий номер (1, 2, 3...)

    id INT AUTO_INCREMENT PRIMARY KEY,

    -- Уникальный код станции в системе WOG (если известен). 
    -- Например, внутренний номер АЗС в их базе. UNIQUE запрещает дубликаты.

    wog_station_id VARCHAR(20) UNIQUE,

    -- Полный адрес заправочной станции. NOT NULL означает, что поле обязательно для заполнения.

    address VARCHAR(255) NOT NULL,

    -- Город, в котором находится АЗС.

    city VARCHAR(100),

    -- Область или регион расположения АЗС.

    region VARCHAR(100),

    -- Флаг активности станции. 
    -- BOOLEAN может быть TRUE (действующая) или FALSE (закрыта/ремонт). 
    -- DEFAULT TRUE устанавливает значение "Активна" по умолчанию при создании новой записи.

    is_active BOOLEAN DEFAULT TRUE,

    -- Дата и время добавления записи об АЗС в базу. 
    -- CURRENT_TIMESTAMP автоматически подставляет текущее время сервера.

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- Дата и время последнего обновления информации об АЗС. 
    -- ON UPDATE CURRENT_TIMESTAMP автоматически меняет время при любом изменении строки.

    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Создаем индекс по городу и региону.
-- Это ускорит поиск, если вы захотите вывести список всех АЗС, например, в "Киеве" или "Киевской области".

CREATE INDEX idx_stations_location ON stations(city, region);
