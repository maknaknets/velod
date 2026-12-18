-- База данных VeloDrive. СУБД: Microsoft SQL Server (LocalDB / Express).
-- Скрипт можно запускать повторно: БД создаётся при отсутствии, таблицы пересоздаются.
IF DB_ID(N'VeloDrive') IS NULL
    CREATE DATABASE VeloDrive;
GO
USE VeloDrive;
GO

IF OBJECT_ID('order_items') IS NOT NULL DROP TABLE order_items;
IF OBJECT_ID('orders') IS NOT NULL DROP TABLE orders;
IF OBJECT_ID('products') IS NOT NULL DROP TABLE products;
IF OBJECT_ID('users') IS NOT NULL DROP TABLE users;
IF OBJECT_ID('roles') IS NOT NULL DROP TABLE roles;
IF OBJECT_ID('categories') IS NOT NULL DROP TABLE categories;
IF OBJECT_ID('manufacturers') IS NOT NULL DROP TABLE manufacturers;
IF OBJECT_ID('suppliers') IS NOT NULL DROP TABLE suppliers;
IF OBJECT_ID('units') IS NOT NULL DROP TABLE units;
IF OBJECT_ID('pickup_points') IS NOT NULL DROP TABLE pickup_points;
IF OBJECT_ID('order_statuses') IS NOT NULL DROP TABLE order_statuses;
GO

-- Справочники
CREATE TABLE roles (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_name NVARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE categories (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE manufacturers (
    manufacturer_id INT IDENTITY(1,1) PRIMARY KEY,
    manufacturer_name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE suppliers (
    supplier_id INT IDENTITY(1,1) PRIMARY KEY,
    supplier_name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE units (
    unit_id INT IDENTITY(1,1) PRIMARY KEY,
    unit_name NVARCHAR(20) NOT NULL UNIQUE
);
CREATE TABLE pickup_points (
    pickup_point_id INT IDENTITY(1,1) PRIMARY KEY,
    address NVARCHAR(200) NOT NULL
);
CREATE TABLE order_statuses (
    status_id INT IDENTITY(1,1) PRIMARY KEY,
    status_name NVARCHAR(50) NOT NULL UNIQUE
);

-- Основные таблицы
CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(150) NOT NULL,
    login NVARCHAR(100) NOT NULL UNIQUE,
    password NVARCHAR(50) NOT NULL,
    role_id INT NOT NULL REFERENCES roles(role_id)
);
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    article NVARCHAR(20) NOT NULL UNIQUE,
    product_name NVARCHAR(300) NOT NULL,
    unit_id INT NOT NULL REFERENCES units(unit_id),
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    supplier_id INT NOT NULL REFERENCES suppliers(supplier_id),
    manufacturer_id INT NOT NULL REFERENCES manufacturers(manufacturer_id),
    category_id INT NOT NULL REFERENCES categories(category_id),
    discount INT NOT NULL DEFAULT 0 CHECK (discount BETWEEN 0 AND 100),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    description NVARCHAR(MAX) NULL,
    photo NVARCHAR(100) NULL
);
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    order_date DATE NOT NULL,
    delivery_date DATE NOT NULL,
    pickup_point_id INT NOT NULL REFERENCES pickup_points(pickup_point_id),
    client_id INT NOT NULL REFERENCES users(user_id),
    pickup_code INT NULL,
    status_id INT NOT NULL REFERENCES order_statuses(status_id)
);
-- Состав заказа (связь «многие ко многим» между заказами и товарами)
CREATE TABLE order_items (
    order_id INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);
GO

-- Данные: роли
INSERT INTO roles (role_name) VALUES (N'Администратор');
INSERT INTO roles (role_name) VALUES (N'Менеджер');
INSERT INTO roles (role_name) VALUES (N'Авторизированный клиент');

-- Данные: категории
INSERT INTO categories (category_name) VALUES (N'Велосипед взрослый горный');
INSERT INTO categories (category_name) VALUES (N'Велосипед городской подростковый');
INSERT INTO categories (category_name) VALUES (N'Велосипед городской взрослый');
INSERT INTO categories (category_name) VALUES (N'Велосипед детский горный');
INSERT INTO categories (category_name) VALUES (N'Велосипед детский городской');

-- Данные: производители
INSERT INTO manufacturers (manufacturer_name) VALUES (N'Slash');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'Shimano');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'Skill bike');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'NEXT');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'Aero');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'Fizard');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'kari');

-- Данные: поставщики
INSERT INTO suppliers (supplier_name) VALUES (N'ВелоСтрана');
INSERT INTO suppliers (supplier_name) VALUES (N'ЯндексМаркет');
INSERT INTO suppliers (supplier_name) VALUES (N'Скилс');
INSERT INTO suppliers (supplier_name) VALUES (N'ПерспективаГрупп');
INSERT INTO suppliers (supplier_name) VALUES (N'kari');

-- Данные: единицы измерения
INSERT INTO units (unit_name) VALUES (N'шт.');

-- Данные: пункты выдачи
INSERT INTO pickup_points (address) VALUES (N'420151, г. Лесной, ул. Вишневая, 32');
INSERT INTO pickup_points (address) VALUES (N'125061, г. Лесной, ул. Подгорная, 8');
INSERT INTO pickup_points (address) VALUES (N'630370, г. Лесной, ул. Шоссейная, 24');
INSERT INTO pickup_points (address) VALUES (N'400562, г. Лесной, ул. Зеленая, 32');
INSERT INTO pickup_points (address) VALUES (N'614510, г. Лесной, ул. Маяковского, 47');
INSERT INTO pickup_points (address) VALUES (N'410542, г. Лесной, ул. Светлая, 46');
INSERT INTO pickup_points (address) VALUES (N'620839, г. Лесной, ул. Цветочная, 8');
INSERT INTO pickup_points (address) VALUES (N'443890, г. Лесной, ул. Коммунистическая, 1');
INSERT INTO pickup_points (address) VALUES (N'603379, г. Лесной, ул. Спортивная, 46');
INSERT INTO pickup_points (address) VALUES (N'603721, г. Лесной, ул. Гоголя, 41');
INSERT INTO pickup_points (address) VALUES (N'410172, г. Лесной, ул. Северная, 13');
INSERT INTO pickup_points (address) VALUES (N'614611, г. Лесной, ул. Молодежная, 50');
INSERT INTO pickup_points (address) VALUES (N'454311, г.Лесной, ул. Новая, 19');
INSERT INTO pickup_points (address) VALUES (N'660007, г.Лесной, ул. Октябрьская, 19');
INSERT INTO pickup_points (address) VALUES (N'603036, г. Лесной, ул. Садовая, 4');
INSERT INTO pickup_points (address) VALUES (N'394060, г.Лесной, ул. Фрунзе, 43');
INSERT INTO pickup_points (address) VALUES (N'410661, г. Лесной, ул. Школьная, 50');
INSERT INTO pickup_points (address) VALUES (N'625590, г. Лесной, ул. Коммунистическая, 20');
INSERT INTO pickup_points (address) VALUES (N'625683, г. Лесной, ул. 8 Марта');
INSERT INTO pickup_points (address) VALUES (N'450983, г.Лесной, ул. Комсомольская, 26');
INSERT INTO pickup_points (address) VALUES (N'394782, г. Лесной, ул. Чехова, 3');
INSERT INTO pickup_points (address) VALUES (N'603002, г. Лесной, ул. Дзержинского, 28');
INSERT INTO pickup_points (address) VALUES (N'450558, г. Лесной, ул. Набережная, 30');
INSERT INTO pickup_points (address) VALUES (N'344288, г. Лесной, ул. Чехова, 1');
INSERT INTO pickup_points (address) VALUES (N'614164, г.Лесной,  ул. Степная, 30');
INSERT INTO pickup_points (address) VALUES (N'394242, г. Лесной, ул. Коммунистическая, 43');
INSERT INTO pickup_points (address) VALUES (N'660540, г. Лесной, ул. Солнечная, 25');
INSERT INTO pickup_points (address) VALUES (N'125837, г. Лесной, ул. Шоссейная, 40');
INSERT INTO pickup_points (address) VALUES (N'125703, г. Лесной, ул. Партизанская, 49');
INSERT INTO pickup_points (address) VALUES (N'625283, г. Лесной, ул. Победы, 46');
INSERT INTO pickup_points (address) VALUES (N'614753, г. Лесной, ул. Полевая, 35');
INSERT INTO pickup_points (address) VALUES (N'426030, г. Лесной, ул. Маяковского, 44');
INSERT INTO pickup_points (address) VALUES (N'450375, г. Лесной ул. Клубная, 44');
INSERT INTO pickup_points (address) VALUES (N'625560, г. Лесной, ул. Некрасова, 12');
INSERT INTO pickup_points (address) VALUES (N'630201, г. Лесной, ул. Комсомольская, 17');
INSERT INTO pickup_points (address) VALUES (N'190949, г. Лесной, ул. Мичурина, 26');

-- Данные: статусы заказов
INSERT INTO order_statuses (status_name) VALUES (N'Новый');
INSERT INTO order_statuses (status_name) VALUES (N'Завершен');

-- Данные: пользователи
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Никифорова Весения Николаевна', N'94d5ous@gmail.com', N'uzWC67', 1);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Сазонов Руслан Германович', N'uth4iz@mail.com', N'2L6KZG', 1);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Одинцов Серафим Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9', 1);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Ситдикова Елена Анатольевна', N'ptec8ym@yahoo.com', N'LdNyos', 2);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Ворсин Петр Евгеньевич', N'1qz4kw@mail.com', N'gynQMT', 2);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Старикова Елена Павловна', N'4np6se@mail.com', N'AtnDjr', 2);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Никифорова Анна Семеновна', N'yzls62@outlook.com', N'JlFRCZ', 3);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Стелина Евгения Петровна', N'1diph5e@tutanota.com', N'8ntwUp', 3);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Михайлюк Анна Вячеславовна', N'tjde7c@yahoo.com', N'YOyhfR', 3);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Степанов Михаил Артёмович', N'wpmrc3do@tutanota.com', N'RSbvHv', 3);

-- Данные: товары
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (1, N'А112Т4', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 17" Черный (162-172 см)', 1, 19775, 1, 1, 1, 30, 15, N'Горный велосипед Slash Stream 27.5 (2025) – легкий и надежный компаньон для поездок по пересеченной местности. Мощные шатуны интенсивно передают усилия мышц на вал каретки.', N'1.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (2, N'G843H5', N'Велосипед взрослый горный Slash Stream 27.5 колеса (2025) 19" Синий (172-182 см)', 1, 19791, 1, 1, 1, 30, 9, N'В комплектацию включены дисковые механические тормоза RPT DSC-310. Особый упор разработчики рамы данной модели сделали на увеличение прочности мест наибольшей нагрузки.', N'2.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (3, N'D325D4', N'Велосипед городской подростковый серый', 1, 9919, 2, 2, 2, 5, 12, N'Городской подростковый велосипед - идеальный выбор для активного образа жизни!
Откройте для себя комфорт и свободу передвижения с нашим стильным городским велосипедом.', N'3.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (4, N'S432T5', N'Велосипед Skill Bike 3051, городской, 21 скорость, сталь, 29" колеса, черно-красный', 1, 16442, 3, 3, 3, 15, 15, N'SKILL BIKE модель 3051 - горный велосипед на спицах, обеспечивающий уверенную и комфортную езду как по городским улицам, так и по горной местности.', N'4.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (5, N'F325D4', N'Велосипед Skillbike 3052, горный, складной, рама 17 дюймов, колеса 26 дюймов, 21 скорость', 1, 17985, 3, 3, 1, 18, 50, N'SKILL BIKE модель 3052 - велосипед складной, предназначен для тех, кто ценит комфорт, стиль и максимальную мобильность. Горный велосипед легко помещается в багажник и идеально подходит для активных поездок в городской суете.', N'5.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (6, N'G432G6', N'Велосипед Skill Bike 3053, горный, двухподвесный, рама 17 дюймов, колеса 26 дюймов, 21 скорость', 1, 17621, 3, 3, 1, 20, 0, N'SKILL BIKE модель 3053 - горный велосипед на литых дисках, имеет амортизаторы как на переднем, так и на заднем колесе.', N'6.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (7, N'H542F5', N'Велосипед MILANO M300, горный, для взрослых, 26", 7 скоростей', 1, 13509, 4, 4, 1, 4, 5, N'Горный велосипед MILANO M300 с диаметром колес 26 дюйма подойдет для подростков и взрослых, без усилий позволит преодолевать любые непроходимые каменистые поверхности и зоны бездорожья.', N'7.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (8, N'C346F5', N'Горный велосипед скоростной, колёса 24", рама - 14", черно-красный', 1, 15212, 4, 5, 4, 5, 4, N'Горный велосипед – это надежный и стильный выбор для любителей активного отдыха. Удобное седло из искусственной кожи и наличие подножки добавляют удобства во время поездок.', N'8.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (9, N'F256G6', N'26" Велосипед Fizard, 15" алюминий, дисковые тормоза, 21 скорость, серый', 1, 15126, 4, 6, 4, 25, 3, N'Горный велосипед Fizard — надёжный универсальный маунтинбайк для города и бездорожья.', N'9.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (10, N'J532V5', N'Велосипед двухколесный детский 14 дюймов, со светящимися колесами, черный', 1, 6417, 5, 7, 5, 8, 6, N'Велосипед двухколесный детский 14 дюймов от Kari - это надежный и безопасный транспорт для вашего ребенка.', NULL);

-- Данные: заказы
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (1, '2023-02-27', '2023-04-20', 1, 10, 901, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (2, '2022-09-28', '2023-04-21', 11, 1, 902, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (3, '2023-03-21', '2023-04-22', 2, 2, 903, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (4, '2023-02-20', '2023-04-23', 11, 3, 904, 2);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (5, '2023-03-17', '2023-04-24', 2, 10, 905, 2);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (6, '2023-03-01', '2023-04-25', 15, 1, 906, 2);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (7, '2023-02-28', '2023-04-26', 3, 2, 907, 2);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (8, '2023-03-31', '2023-04-27', 19, 3, 908, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (9, '2023-04-02', '2023-04-28', 5, 10, 909, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (10, '2023-04-03', '2023-04-29', 19, 10, 910, 1);

-- Данные: состав заказов
INSERT INTO order_items (order_id, product_id, quantity) VALUES (1, 1, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (1, 2, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (2, 2, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (2, 1, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (3, 3, 10);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (3, 4, 10);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (4, 5, 5);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (4, 3, 4);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (5, 6, 20);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (5, 7, 20);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (6, 1, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (6, 2, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (7, 8, 3);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (7, 9, 3);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (8, 5, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (8, 6, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (9, 10, 5);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (9, 9, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (10, 9, 5);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (10, 10, 5);
GO

-- База данных ToyWorld. СУБД: Microsoft SQL Server (LocalDB / Express).
-- Скрипт можно запускать повторно: БД создаётся при отсутствии, таблицы пересоздаются.
IF DB_ID(N'ToyWorld') IS NULL
    CREATE DATABASE ToyWorld;
GO
USE ToyWorld;
GO

IF OBJECT_ID('order_items') IS NOT NULL DROP TABLE order_items;
IF OBJECT_ID('orders') IS NOT NULL DROP TABLE orders;
IF OBJECT_ID('products') IS NOT NULL DROP TABLE products;
IF OBJECT_ID('users') IS NOT NULL DROP TABLE users;
IF OBJECT_ID('roles') IS NOT NULL DROP TABLE roles;
IF OBJECT_ID('categories') IS NOT NULL DROP TABLE categories;
IF OBJECT_ID('manufacturers') IS NOT NULL DROP TABLE manufacturers;
IF OBJECT_ID('suppliers') IS NOT NULL DROP TABLE suppliers;
IF OBJECT_ID('units') IS NOT NULL DROP TABLE units;
IF OBJECT_ID('pickup_points') IS NOT NULL DROP TABLE pickup_points;
IF OBJECT_ID('order_statuses') IS NOT NULL DROP TABLE order_statuses;
GO

-- Справочники
CREATE TABLE roles (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_name NVARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE categories (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE manufacturers (
    manufacturer_id INT IDENTITY(1,1) PRIMARY KEY,
    manufacturer_name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE suppliers (
    supplier_id INT IDENTITY(1,1) PRIMARY KEY,
    supplier_name NVARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE units (
    unit_id INT IDENTITY(1,1) PRIMARY KEY,
    unit_name NVARCHAR(20) NOT NULL UNIQUE
);
CREATE TABLE pickup_points (
    pickup_point_id INT IDENTITY(1,1) PRIMARY KEY,
    address NVARCHAR(200) NOT NULL
);
CREATE TABLE order_statuses (
    status_id INT IDENTITY(1,1) PRIMARY KEY,
    status_name NVARCHAR(50) NOT NULL UNIQUE
);

-- Основные таблицы
CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    full_name NVARCHAR(150) NOT NULL,
    login NVARCHAR(100) NOT NULL UNIQUE,
    password NVARCHAR(50) NOT NULL,
    role_id INT NOT NULL REFERENCES roles(role_id)
);
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    article NVARCHAR(20) NOT NULL UNIQUE,
    product_name NVARCHAR(300) NOT NULL,
    unit_id INT NOT NULL REFERENCES units(unit_id),
    price DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    supplier_id INT NOT NULL REFERENCES suppliers(supplier_id),
    manufacturer_id INT NOT NULL REFERENCES manufacturers(manufacturer_id),
    category_id INT NOT NULL REFERENCES categories(category_id),
    discount INT NOT NULL DEFAULT 0 CHECK (discount BETWEEN 0 AND 100),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    description NVARCHAR(MAX) NULL,
    photo NVARCHAR(100) NULL
);
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    order_date DATE NOT NULL,
    delivery_date DATE NOT NULL,
    pickup_point_id INT NOT NULL REFERENCES pickup_points(pickup_point_id),
    client_id INT NOT NULL REFERENCES users(user_id),
    pickup_code INT NULL,
    status_id INT NOT NULL REFERENCES order_statuses(status_id)
);
-- Состав заказа (связь «многие ко многим» между заказами и товарами)
CREATE TABLE order_items (
    order_id INT NOT NULL REFERENCES orders(order_id) ON DELETE CASCADE,
    product_id INT NOT NULL REFERENCES products(product_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);
GO

-- Данные: роли
INSERT INTO roles (role_name) VALUES (N'Администратор');
INSERT INTO roles (role_name) VALUES (N'Менеджер');
INSERT INTO roles (role_name) VALUES (N'Авторизированный клиент');

-- Данные: категории
INSERT INTO categories (category_name) VALUES (N'Игровой набор');
INSERT INTO categories (category_name) VALUES (N'Конструктор');
INSERT INTO categories (category_name) VALUES (N'Детский музыкальный инструмент');
INSERT INTO categories (category_name) VALUES (N'Машинка');

-- Данные: производители
INSERT INTO manufacturers (manufacturer_name) VALUES (N'ABSпластик');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'BambiniFelici');
INSERT INTO manufacturers (manufacturer_name) VALUES (N'Junion');

-- Данные: поставщики
INSERT INTO suppliers (supplier_name) VALUES (N'Pikeshop');
INSERT INTO suppliers (supplier_name) VALUES (N'Playbig');
INSERT INTO suppliers (supplier_name) VALUES (N'Knauf');
INSERT INTO suppliers (supplier_name) VALUES (N'CHILITOY');
INSERT INTO suppliers (supplier_name) VALUES (N'Vinylon');

-- Данные: единицы измерения
INSERT INTO units (unit_name) VALUES (N'шт.');

-- Данные: пункты выдачи
INSERT INTO pickup_points (address) VALUES (N'420151, г. Лесной, ул. Вишневая, 32');
INSERT INTO pickup_points (address) VALUES (N'125061, г. Лесной, ул. Подгорная, 8');
INSERT INTO pickup_points (address) VALUES (N'630370, г. Лесной, ул. Шоссейная, 24');
INSERT INTO pickup_points (address) VALUES (N'400562, г. Лесной, ул. Зеленая, 32');
INSERT INTO pickup_points (address) VALUES (N'614510, г. Лесной, ул. Маяковского, 47');
INSERT INTO pickup_points (address) VALUES (N'410542, г. Лесной, ул. Светлая, 46');
INSERT INTO pickup_points (address) VALUES (N'620839, г. Лесной, ул. Цветочная, 8');
INSERT INTO pickup_points (address) VALUES (N'443890, г. Лесной, ул. Коммунистическая, 1');
INSERT INTO pickup_points (address) VALUES (N'603379, г. Лесной, ул. Спортивная, 46');
INSERT INTO pickup_points (address) VALUES (N'603721, г. Лесной, ул. Гоголя, 41');
INSERT INTO pickup_points (address) VALUES (N'410172, г. Лесной, ул. Северная, 13');
INSERT INTO pickup_points (address) VALUES (N'614611, г. Лесной, ул. Молодежная, 50');
INSERT INTO pickup_points (address) VALUES (N'454311, г.Лесной, ул. Новая, 19');
INSERT INTO pickup_points (address) VALUES (N'660007, г.Лесной, ул. Октябрьская, 19');
INSERT INTO pickup_points (address) VALUES (N'603036, г. Лесной, ул. Садовая, 4');
INSERT INTO pickup_points (address) VALUES (N'394060, г.Лесной, ул. Фрунзе, 43');
INSERT INTO pickup_points (address) VALUES (N'410661, г. Лесной, ул. Школьная, 50');
INSERT INTO pickup_points (address) VALUES (N'625590, г. Лесной, ул. Коммунистическая, 20');
INSERT INTO pickup_points (address) VALUES (N'625683, г. Лесной, ул. 8 Марта');
INSERT INTO pickup_points (address) VALUES (N'450983, г.Лесной, ул. Комсомольская, 26');
INSERT INTO pickup_points (address) VALUES (N'394782, г. Лесной, ул. Чехова, 3');
INSERT INTO pickup_points (address) VALUES (N'603002, г. Лесной, ул. Дзержинского, 28');
INSERT INTO pickup_points (address) VALUES (N'450558, г. Лесной, ул. Набережная, 30');
INSERT INTO pickup_points (address) VALUES (N'344288, г. Лесной, ул. Чехова, 1');
INSERT INTO pickup_points (address) VALUES (N'614164, г.Лесной,  ул. Степная, 30');
INSERT INTO pickup_points (address) VALUES (N'394242, г. Лесной, ул. Коммунистическая, 43');
INSERT INTO pickup_points (address) VALUES (N'660540, г. Лесной, ул. Солнечная, 25');
INSERT INTO pickup_points (address) VALUES (N'125837, г. Лесной, ул. Шоссейная, 40');
INSERT INTO pickup_points (address) VALUES (N'125703, г. Лесной, ул. Партизанская, 49');
INSERT INTO pickup_points (address) VALUES (N'625283, г. Лесной, ул. Победы, 46');
INSERT INTO pickup_points (address) VALUES (N'614753, г. Лесной, ул. Полевая, 35');
INSERT INTO pickup_points (address) VALUES (N'426030, г. Лесной, ул. Маяковского, 44');
INSERT INTO pickup_points (address) VALUES (N'450375, г. Лесной ул. Клубная, 44');
INSERT INTO pickup_points (address) VALUES (N'625560, г. Лесной, ул. Некрасова, 12');
INSERT INTO pickup_points (address) VALUES (N'630201, г. Лесной, ул. Комсомольская, 17');
INSERT INTO pickup_points (address) VALUES (N'190949, г. Лесной, ул. Мичурина, 26');

-- Данные: статусы заказов
INSERT INTO order_statuses (status_name) VALUES (N'Завершен');
INSERT INTO order_statuses (status_name) VALUES (N'Новый');

-- Данные: пользователи
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Ворсин Петр Евгеньевич', N'94d5ous@gmail.com', N'uzWC67', 1);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Старикова Елена Павловна', N'uth4iz@mail.com', N'2L6KZG', 1);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Одинцов Серафим Артёмович', N'yzls62@outlook.com', N'JlFRCZ', 1);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Михайлюк Анна Вячеславовна', N'1diph5e@tutanota.com', N'8ntwUp', 2);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Ситдикова Елена Анатольевна', N'tjde7c@yahoo.com', N'YOyhfR', 2);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Никифорова Весения Николаевна', N'wpmrc3do@tutanota.com', N'RSbvHv', 2);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Степанов Михаил Артёмович', N'5d4zbu@tutanota.com', N'rwVDh9', 3);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Ворсин Петр Евгеньевич', N'ptec8ym@yahoo.com', N'LdNyos', 3);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Старикова Елена Павловна', N'1qz4kw@mail.com', N'gynQMT', 3);
INSERT INTO users (full_name, login, password, role_id) VALUES (N'Сазонов Руслан Германович', N'4np6se@mail.com', N'AtnDjr', 3);

-- Данные: товары
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (1, N'PMEZMH', N'Детский игровой набор машинок Щенячий патруль / Dogs mini . 9 героев + 9 инерфионных машинок', 1, 1414, 1, 1, 1, 22, 50, N'Детский набор машинок с героями мультсериала «Щенячий патруль» подойдет как для мальчиков, так и для девочек. В детский набор входит 9 фигурок щенков спасателей.', N'1.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (2, N'BPV4MM', N'Конструктор Гарри Поттер Сова Букля 630 деталей совместим с lego harry potter, лего совместимый)', 1, 771, 2, 1, 2, 15, 26, N'Коллекционная модель Букля состоит из множества потрясающих элементов, а также специального механизма внутри. С его помощью можно плавно поднимать-опускать крылья птицы.', N'2.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (3, N'JVL42J', N'Музыкальные инструменты для детей, ксилофон, барабаны, развивающие игрушки, игрушки для детей', 1, 2750, 2, 2, 3, 15, 0, N'Откройте мир музыки для вашего ребенка с этой уникальной игрушкой! Это многофункциональное музыкальное чудо объединяет в себе всё, что нужно для творческого развития.', N'3.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (4, N'F895RB', N'Машинка игрушка диско шар светящаяся музыкальная', 1, 368, 3, 1, 4, 6, 7, N'Светящаяся музыкальная машина с диско шаром переливается разными цветами, играет ритмичные мелодии, объезжает препятствия и крутится, поэтому с ней точно не будет скучно.', N'4.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (5, N'3XBOTN', N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track, с машинкой и удобным хранением, HTK16', 1, 3426, 3, 2, 1, 10, 21, N'Игровой набор Hot Wheels Action Loop Cyclone Challenge Track - это уникальная игра, которая позволит вам испытать себя и своих друзей в скорости и ловкости. Этот набор состоит из металлической дорожки с циклоном, которая создает потрясающий эффект и добавляет дополнительную сложность в игру.', N'5.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (6, N'3L7RCZ', N'Игровой набор с деревянными машинками Стройплощадка Кран-Паркс, Junion', 1, 7400, 3, 3, 1, 15, 0, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'6.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (7, N'S72AM3', N'Синтезатор детский с микрофоном 61 клавиша', 1, 1749, 4, 3, 3, 10, 35, N'Откройте для ребенка дверь в мир музыки с детским синтезатором! Этот компактный инструмент с микрофоном станет верным другом для юных музыкантов, помогая им развивать творческий потенциал и получать удовольствие от игры.', N'7.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (8, N'2G3280', N'Деревянный игровой набор JUNION Стройплощадка "Кран-Паркс" с подъёмным, строительным краном и машинками, 18 предметов, подвижные элементы', 1, 1624, 5, 3, 1, 9, 20, N'Игровой набор «Стройплощадка Кран-Паркс Junion» — это большая игрушечная парковка с деревянными машинками и настоящим подъёмным краном, придуманная в Яндексе настоящими родителями.', N'8.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (9, N'MIO8YV', N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', 1, 305, 5, 2, 3, 9, 31, N'Музыкальная игрушка интерактивная Пульт, детский прорезыватель для малышей', N'9.jpg');
INSERT INTO products (product_id, article, product_name, unit_id, price, supplier_id, manufacturer_id, category_id, discount, stock_quantity, description, photo) VALUES (10, N'UER2QD', N'Большой набор опытов и экспериментов для детей 14 в 1', 1, 2506, 5, 2, 1, 8, 27, N'Большой набор опытов и экспериментов для детей 14 в 1', N'10.jpg');

-- Данные: заказы
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (1, '2025-02-27', '2025-04-20', 1, 7, 901, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (2, '2024-09-28', '2025-04-21', 11, 8, 902, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (3, '2025-03-21', '2025-04-22', 2, 9, 903, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (4, '2025-02-20', '2025-04-23', 11, 10, 904, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (5, '2025-03-17', '2025-04-24', 2, 7, 905, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (6, '2025-03-01', '2025-04-25', 15, 8, 906, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (7, '2025-02-28', '2025-04-26', 3, 9, 907, 1);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (8, '2025-03-31', '2025-04-27', 19, 10, 908, 2);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (9, '2025-04-02', '2025-04-28', 5, 9, 909, 2);
INSERT INTO orders (order_id, order_date, delivery_date, pickup_point_id, client_id, pickup_code, status_id) VALUES (10, '2025-04-03', '2025-04-29', 19, 10, 910, 2);

-- Данные: состав заказов
INSERT INTO order_items (order_id, product_id, quantity) VALUES (1, 1, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (1, 2, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (2, 3, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (2, 4, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (3, 5, 10);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (3, 6, 10);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (4, 7, 5);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (4, 8, 4);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (5, 9, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (5, 10, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (6, 1, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (6, 2, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (7, 3, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (7, 4, 1);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (8, 5, 10);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (8, 6, 10);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (9, 7, 5);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (9, 8, 4);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (10, 9, 2);
INSERT INTO order_items (order_id, product_id, quantity) VALUES (10, 10, 2);
GO
