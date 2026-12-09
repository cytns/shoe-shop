PRAGMA foreign_keys=OFF;
BEGIN TRANSACTION;
CREATE TABLE categories (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
INSERT INTO "categories" VALUES(1,'Женская обувь');
INSERT INTO "categories" VALUES(2,'Мужская обувь');
CREATE TABLE makers (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
INSERT INTO "makers" VALUES(1,'Kari');
INSERT INTO "makers" VALUES(2,'Marco Tozzi');
INSERT INTO "makers" VALUES(3,'Рос');
INSERT INTO "makers" VALUES(4,'Rieker');
INSERT INTO "makers" VALUES(5,'Alessio Nesca');
INSERT INTO "makers" VALUES(6,'CROSBY');
CREATE TABLE order_items (
    order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES products(id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);
INSERT INTO "order_items" VALUES(1,1,2);
INSERT INTO "order_items" VALUES(1,2,2);
INSERT INTO "order_items" VALUES(2,3,1);
INSERT INTO "order_items" VALUES(2,4,1);
INSERT INTO "order_items" VALUES(3,5,10);
INSERT INTO "order_items" VALUES(3,6,10);
INSERT INTO "order_items" VALUES(4,7,5);
INSERT INTO "order_items" VALUES(4,8,4);
INSERT INTO "order_items" VALUES(5,1,2);
INSERT INTO "order_items" VALUES(5,2,2);
INSERT INTO "order_items" VALUES(6,3,1);
INSERT INTO "order_items" VALUES(6,4,1);
INSERT INTO "order_items" VALUES(7,5,10);
INSERT INTO "order_items" VALUES(7,6,10);
INSERT INTO "order_items" VALUES(8,7,5);
INSERT INTO "order_items" VALUES(8,8,4);
INSERT INTO "order_items" VALUES(9,9,5);
INSERT INTO "order_items" VALUES(9,10,1);
INSERT INTO "order_items" VALUES(10,11,5);
INSERT INTO "order_items" VALUES(10,12,5);
CREATE TABLE orders (
    id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    point_id INTEGER NOT NULL REFERENCES pickup_points(id),
    status_id INTEGER NOT NULL REFERENCES statuses(id),
    ordered TEXT,
    delivery TEXT NOT NULL,
    code TEXT NOT NULL,
    CHECK (ordered IS NULL OR ordered <= delivery)
);
INSERT INTO "orders" VALUES(1,4,1,1,'2025-02-27','2025-04-20','901');
INSERT INTO "orders" VALUES(2,1,11,1,'2022-09-28','2025-04-21','902');
INSERT INTO "orders" VALUES(3,2,2,1,'2025-03-21','2025-04-22','903');
INSERT INTO "orders" VALUES(4,3,11,1,'2025-02-20','2025-04-23','904');
INSERT INTO "orders" VALUES(5,4,2,1,'2025-03-17','2025-04-24','905');
INSERT INTO "orders" VALUES(6,1,15,1,'2025-03-01','2025-04-25','906');
INSERT INTO "orders" VALUES(7,2,3,1,NULL,'2025-04-26','907');
INSERT INTO "orders" VALUES(8,3,19,2,'2025-03-31','2025-04-27','908');
INSERT INTO "orders" VALUES(9,4,5,2,'2025-04-02','2025-04-28','909');
INSERT INTO "orders" VALUES(10,4,19,2,'2025-04-03','2025-04-29','910');
CREATE TABLE pickup_points (id INTEGER PRIMARY KEY, address TEXT NOT NULL UNIQUE);
INSERT INTO "pickup_points" VALUES(1,'420151, г. Лесной, ул. Вишневая, 32');
INSERT INTO "pickup_points" VALUES(2,'125061, г. Лесной, ул. Подгорная, 8');
INSERT INTO "pickup_points" VALUES(3,'630370, г. Лесной, ул. Шоссейная, 24');
INSERT INTO "pickup_points" VALUES(4,'400562, г. Лесной, ул. Зеленая, 32');
INSERT INTO "pickup_points" VALUES(5,'614510, г. Лесной, ул. Маяковского, 47');
INSERT INTO "pickup_points" VALUES(6,'410542, г. Лесной, ул. Светлая, 46');
INSERT INTO "pickup_points" VALUES(7,'620839, г. Лесной, ул. Цветочная, 8');
INSERT INTO "pickup_points" VALUES(8,'443890, г. Лесной, ул. Коммунистическая, 1');
INSERT INTO "pickup_points" VALUES(9,'603379, г. Лесной, ул. Спортивная, 46');
INSERT INTO "pickup_points" VALUES(10,'603721, г. Лесной, ул. Гоголя, 41');
INSERT INTO "pickup_points" VALUES(11,'410172, г. Лесной, ул. Северная, 13');
INSERT INTO "pickup_points" VALUES(12,'614611, г. Лесной, ул. Молодежная, 50');
INSERT INTO "pickup_points" VALUES(13,'454311, г.Лесной, ул. Новая, 19');
INSERT INTO "pickup_points" VALUES(14,'660007, г.Лесной, ул. Октябрьская, 19');
INSERT INTO "pickup_points" VALUES(15,'603036, г. Лесной, ул. Садовая, 4');
INSERT INTO "pickup_points" VALUES(16,'394060, г.Лесной, ул. Фрунзе, 43');
INSERT INTO "pickup_points" VALUES(17,'410661, г. Лесной, ул. Школьная, 50');
INSERT INTO "pickup_points" VALUES(18,'625590, г. Лесной, ул. Коммунистическая, 20');
INSERT INTO "pickup_points" VALUES(19,'625683, г. Лесной, ул. 8 Марта');
INSERT INTO "pickup_points" VALUES(20,'450983, г.Лесной, ул. Комсомольская, 26');
INSERT INTO "pickup_points" VALUES(21,'394782, г. Лесной, ул. Чехова, 3');
INSERT INTO "pickup_points" VALUES(22,'603002, г. Лесной, ул. Дзержинского, 28');
INSERT INTO "pickup_points" VALUES(23,'450558, г. Лесной, ул. Набережная, 30');
INSERT INTO "pickup_points" VALUES(24,'344288, г. Лесной, ул. Чехова, 1');
INSERT INTO "pickup_points" VALUES(25,'614164, г.Лесной,  ул. Степная, 30');
INSERT INTO "pickup_points" VALUES(26,'394242, г. Лесной, ул. Коммунистическая, 43');
INSERT INTO "pickup_points" VALUES(27,'660540, г. Лесной, ул. Солнечная, 25');
INSERT INTO "pickup_points" VALUES(28,'125837, г. Лесной, ул. Шоссейная, 40');
INSERT INTO "pickup_points" VALUES(29,'125703, г. Лесной, ул. Партизанская, 49');
INSERT INTO "pickup_points" VALUES(30,'625283, г. Лесной, ул. Победы, 46');
INSERT INTO "pickup_points" VALUES(31,'614753, г. Лесной, ул. Полевая, 35');
INSERT INTO "pickup_points" VALUES(32,'426030, г. Лесной, ул. Маяковского, 44');
INSERT INTO "pickup_points" VALUES(33,'450375, г. Лесной ул. Клубная, 44');
INSERT INTO "pickup_points" VALUES(34,'625560, г. Лесной, ул. Некрасова, 12');
INSERT INTO "pickup_points" VALUES(35,'630201, г. Лесной, ул. Комсомольская, 17');
INSERT INTO "pickup_points" VALUES(36,'190949, г. Лесной, ул. Мичурина, 26');
CREATE TABLE products (
    id INTEGER PRIMARY KEY,
    article TEXT NOT NULL UNIQUE,
    name TEXT NOT NULL,
    description TEXT NOT NULL,
    category_id INTEGER NOT NULL REFERENCES categories(id),
    maker_id INTEGER NOT NULL REFERENCES makers(id),
    supplier_id INTEGER NOT NULL REFERENCES suppliers(id),
    unit_id INTEGER NOT NULL REFERENCES units(id),
    price INTEGER NOT NULL CHECK (price >= 0),
    discount INTEGER NOT NULL CHECK (discount BETWEEN 0 AND 100),
    stock INTEGER NOT NULL CHECK (stock >= 0),
    photo TEXT
);
INSERT INTO "products" VALUES(1,'А112Т4','Ботинки','Женские Ботинки демисезонные kari',1,1,1,1,499000,3,6,'1.jpg');
INSERT INTO "products" VALUES(2,'F635R4','Ботинки','Ботинки Marco Tozzi женские демисезонные, размер 39, цвет бежевый',1,2,2,1,324400,2,13,'2.jpg');
INSERT INTO "products" VALUES(3,'H782T5','Туфли','Туфли kari мужские классика MYZ21AW-450A, размер 43, цвет: черный',2,1,1,1,449900,4,5,'3.jpg');
INSERT INTO "products" VALUES(4,'G783F5','Ботинки','Мужские ботинки Рос-Обувь кожаные с натуральным мехом',2,3,1,1,590000,2,8,'4.jpg');
INSERT INTO "products" VALUES(5,'J384T6','Ботинки','B3430/14 Полуботинки мужские Rieker',2,4,2,1,380000,2,16,'5.jpg');
INSERT INTO "products" VALUES(6,'D572U8','Кроссовки','129615-4 Кроссовки мужские',2,3,2,1,410000,3,6,'6.jpg');
INSERT INTO "products" VALUES(7,'F572H7','Туфли','Туфли Marco Tozzi женские летние, размер 39, цвет черный',1,2,1,1,270000,2,14,'7.jpg');
INSERT INTO "products" VALUES(8,'D329H3','Полуботинки','Полуботинки Alessio Nesca женские 3-30797-47, размер 37, цвет: бордовый',1,5,2,1,189000,4,4,'8.jpg');
INSERT INTO "products" VALUES(9,'B320R5','Туфли','Туфли Rieker женские демисезонные, размер 41, цвет коричневый',1,4,1,1,430000,2,6,'9.jpg');
INSERT INTO "products" VALUES(10,'G432E4','Туфли','Туфли kari женские TR-YR-413017, размер 37, цвет: черный',1,1,1,1,280000,3,15,'10.jpg');
INSERT INTO "products" VALUES(11,'S213E3','Полуботинки','407700/01-01 Полуботинки мужские CROSBY',2,6,2,1,215600,3,6,NULL);
INSERT INTO "products" VALUES(12,'E482R4','Полуботинки','Полуботинки kari женские MYZ20S-149, размер 41, цвет: черный',1,1,1,1,180000,2,14,NULL);
INSERT INTO "products" VALUES(13,'S634B5','Кеды','Кеды Caprice мужские демисезонные, размер 42, цвет черный',2,6,2,1,550000,3,0,NULL);
INSERT INTO "products" VALUES(14,'K345R4','Полуботинки','407700/01-02 Полуботинки мужские CROSBY',2,6,2,1,210000,2,3,NULL);
INSERT INTO "products" VALUES(15,'O754F4','Туфли','Туфли женские демисезонные Rieker артикул 55073-68/37',1,4,2,1,540000,4,18,NULL);
INSERT INTO "products" VALUES(16,'G531F4','Ботинки','Ботинки женские зимние ROMER арт. 893167-01 Черный',1,1,1,1,660000,12,9,NULL);
INSERT INTO "products" VALUES(17,'J542F5','Тапочки','Тапочки мужские Арт.70701-55-67син р.41',2,1,1,1,50000,13,0,NULL);
INSERT INTO "products" VALUES(18,'B431R5','Ботинки','Мужские кожаные ботинки/мужские ботинки',2,4,2,1,270000,2,5,NULL);
INSERT INTO "products" VALUES(19,'P764G4','Туфли','Туфли женские, ARGO, размер 38',1,6,1,1,680000,15,15,NULL);
INSERT INTO "products" VALUES(20,'C436G5','Ботинки','Ботинки женские, ARGO, размер 40',1,5,1,1,1020000,15,9,NULL);
INSERT INTO "products" VALUES(21,'F427R5','Ботинки','Ботинки на молнии с декоративной пряжкой FRAU',1,4,2,1,1180000,15,11,NULL);
INSERT INTO "products" VALUES(22,'N457T5','Полуботинки','Полуботинки Ботинки черные зимние, мех',1,6,1,1,460000,3,13,NULL);
INSERT INTO "products" VALUES(23,'D364R4','Туфли','Туфли Luiza Belly женские Kate-lazo черные из натуральной замши',1,1,1,1,1240000,16,5,NULL);
INSERT INTO "products" VALUES(24,'S326R5','Тапочки','Мужские кожаные тапочки "Профиль С.Дали"',2,6,2,1,990000,17,15,NULL);
INSERT INTO "products" VALUES(25,'L754R4','Полуботинки','Полуботинки kari женские WB2020SS-26, размер 38, цвет: черный',1,1,1,1,170000,2,7,NULL);
INSERT INTO "products" VALUES(26,'M542T5','Кроссовки','Кроссовки мужские TOFA',2,4,2,1,280000,18,3,NULL);
INSERT INTO "products" VALUES(27,'D268G5','Туфли','Туфли Rieker женские демисезонные, размер 36, цвет коричневый',1,4,2,1,439900,3,12,NULL);
INSERT INTO "products" VALUES(28,'T324F5','Сапоги','Сапоги замша Цвет: синий',1,6,1,1,469900,2,5,NULL);
INSERT INTO "products" VALUES(29,'K358H6','Тапочки','Тапочки мужские син р.41',2,4,1,1,59900,20,2,NULL);
INSERT INTO "products" VALUES(30,'H535R5','Ботинки','Женские Ботинки демисезонные',1,4,2,1,230000,2,7,NULL);
CREATE TABLE roles (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
INSERT INTO "roles" VALUES(1,'Администратор');
INSERT INTO "roles" VALUES(2,'Менеджер');
INSERT INTO "roles" VALUES(3,'Клиент');
CREATE TABLE statuses (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
INSERT INTO "statuses" VALUES(1,'Завершен');
INSERT INTO "statuses" VALUES(2,'Новый');
CREATE TABLE suppliers (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
INSERT INTO "suppliers" VALUES(1,'Kari');
INSERT INTO "suppliers" VALUES(2,'Обувь для вас');
CREATE TABLE units (id INTEGER PRIMARY KEY, name TEXT NOT NULL UNIQUE);
INSERT INTO "units" VALUES(1,'шт.');
CREATE TABLE users (
    id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    login TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    role_id INTEGER NOT NULL REFERENCES roles(id)
);
INSERT INTO "users" VALUES(1,'Никифорова Весения Николаевна','admin1','pbkdf2:sha256:600000$8d81a3935b89ab4e$aa9f19bfb70ae428d50559165a9294e72cd44b71caca12dee9aca89ecf0a925a',1);
INSERT INTO "users" VALUES(2,'Сазонов Руслан Германович','admin2','pbkdf2:sha256:600000$af81a1e0db1855df$c02bc6535288a657ec088432c56bdc0d02232d8232e0d799f223784fd37bca19',1);
INSERT INTO "users" VALUES(3,'Одинцов Серафим Артёмович','admin3','pbkdf2:sha256:600000$01837e4139ed5561$146348cea61c4b757a5229555fa8523957886b776322a815fc62f6c4709b94e1',1);
INSERT INTO "users" VALUES(4,'Степанов Михаил Артёмович','manager1','pbkdf2:sha256:600000$715b1428d8c93c85$ff0ac09da07db11e31bf4b1b7fad58359f2bff826475c069bd27e396876ecb39',2);
INSERT INTO "users" VALUES(5,'Ворсин Петр Евгеньевич','manager2','pbkdf2:sha256:600000$3155a0d90de37ab4$6742bfa6db7379964f284d87222f2d9ba37d907463fed6178f66d1eba4bf2e7e',2);
INSERT INTO "users" VALUES(6,'Старикова Елена Павловна','manager3','pbkdf2:sha256:600000$3852802bc96960ba$bc2c7e5d329bdd36cc434280dee6c954c81ab3dd3a48a60aa479bd39cdc44670',2);
INSERT INTO "users" VALUES(7,'Михайлюк Анна Вячеславовна','client1','pbkdf2:sha256:600000$f12c5bf6fa573c7a$2ffb6fe4bfe1242b10337701a97fb11ab09acd3fb770170082d851b5ad208d21',3);
INSERT INTO "users" VALUES(8,'Ситдикова Елена Анатольевна','client2','pbkdf2:sha256:600000$06be3c69d3e62c56$680548a5030ce38a65ca483d3bc76692235903c34e615a84b900bca9e717a40c',3);
INSERT INTO "users" VALUES(9,'Ворсин Петр Евгеньевич','client3','pbkdf2:sha256:600000$48cc1eaafa5092e9$fdad7ef7cb7b68d3c78cdee4c51e2c66b431037091ed218841ccfc1fdaa4fc78',3);
INSERT INTO "users" VALUES(10,'Старикова Елена Павловна','client4','pbkdf2:sha256:600000$3b3bdf4f075c7c75$48fbddef8e50da096fede0f0acb1b1e83b12c88d9b12601afe612c8658e43fde',3);
COMMIT;
PRAGMA foreign_keys=ON;
