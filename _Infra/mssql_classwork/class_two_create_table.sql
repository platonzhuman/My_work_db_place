

create database db2026;

create SEQUENCE seq_dim_ranges;

--select * from dim_ranges

-- Ресурсы еди ницы изхмерения
create table dim_ranges
(
      --- Внутрений код
    id bigint primary key DEFAULT nextval('public.seq_dim_ranges'),
    external_id bigint,
    name text,
    factor float,
    -- Дата добавления
    date_add timestamp default now()
);

select * from dim_ranges
delete from dim_ranges


insert into dim_ranges(external_id, name, factor ) values (1,'порция',1.000);
insert into dim_ranges(external_id, name, factor ) values (2,'100г',100.000);
insert into dim_ranges(external_id, name, factor ) values (3,'Бут.500мл.',500.000);
insert into dim_ranges(external_id, name, factor ) values (4,'50 мл',50.000);
insert into dim_ranges(external_id, name, factor ) values (5,'1 день',1.000);
insert into dim_ranges(external_id, name, factor ) values (6,'г',1.000);
insert into dim_ranges(external_id, name, factor ) values (7,'мл',1.000);
insert into dim_ranges(external_id, name, factor ) values (8,'300мл',300.000);
insert into dim_ranges(external_id, name, factor ) values (9,'50мл',50.000);
insert into dim_ranges(external_id, name, factor ) values (10,'200г',200.000);
insert into dim_ranges(external_id, name, factor ) values (11,'SNG',1.000);
insert into dim_ranges(external_id, name, factor ) values (12,'Бут.330мл',330.000);
insert into dim_ranges(external_id, name, factor ) values (13,'20г',20.000);
insert into dim_ranges(external_id, name, factor ) values (14,'40г',40.000);
insert into dim_ranges(external_id, name, factor ) values (15,'150г',150.000);
insert into dim_ranges(external_id, name, factor ) values (16,'190г',190.000);
insert into dim_ranges(external_id, name, factor ) values (17,'180г',180.000);
insert into dim_ranges(external_id, name, factor ) values (18,'30г',30.000);
insert into dim_ranges(external_id, name, factor ) values (19,'Бут.250мл',250.000);
insert into dim_ranges(external_id, name, factor ) values (20,'Ч400мл',400.000);
insert into dim_ranges(external_id, name, factor ) values (21,'пачка',1.000);
insert into dim_ranges(external_id, name, factor ) values (22,'30Л',30000.000);
insert into dim_ranges(external_id, name, factor ) values (23,'10мл',1.000);
insert into dim_ranges(external_id, name, factor ) values (24,'Бут.750мл.',750.000);
insert into dim_ranges(external_id, name, factor ) values (25,'Бут.350мл',350.000);
insert into dim_ranges(external_id, name, factor ) values (26,'10г',10.000);
insert into dim_ranges(external_id, name, factor ) values (27,'350мл',200.000);
insert into dim_ranges(external_id, name, factor ) values (28,'140г',140.000);
insert into dim_ranges(external_id, name, factor ) values (29,'500мл',500.000);
insert into dim_ranges(external_id, name, factor ) values (30,'280мл',280.000);
insert into dim_ranges(external_id, name, factor ) values (31,'120 мл',120.000);
insert into dim_ranges(external_id, name, factor ) values (32,'250мл',250.000);
insert into dim_ranges(external_id, name, factor ) values (33,'340мл',340.000);
insert into dim_ranges(external_id, name, factor ) values (34,'185мл',185.000);
insert into dim_ranges(external_id, name, factor ) values (35,'75мл',75.000);
insert into dim_ranges(external_id, name, factor ) values (36,'60мл',60.000);
insert into dim_ranges(external_id, name, factor ) values (37,'80мл',80.000);
insert into dim_ranges(external_id, name, factor ) values (38,'310мл',310.000);
insert into dim_ranges(external_id, name, factor ) values (39,'литр',1000.000);
insert into dim_ranges(external_id, name, factor ) values (40,'1000 г',1000.000);
insert into dim_ranges(external_id, name, factor ) values (41,'50 г',50.000);
insert into dim_ranges(external_id, name, factor ) values (42,'кг',1000.000);
insert into dim_ranges(external_id, name, factor ) values (43,'Бут.700мл',700.000);
insert into dim_ranges(external_id, name, factor ) values (44,'Бут.600мл',600.000);
insert into dim_ranges(external_id, name, factor ) values (45,'0,5 литра',500.000);
insert into dim_ranges(external_id, name, factor ) values (46,'0,3 литра',300.000);
insert into dim_ranges(external_id, name, factor ) values (47,'200мл',1.000);
insert into dim_ranges(external_id, name, factor ) values (48,'150  мл',1.000);
insert into dim_ranges(external_id, name, factor ) values (49,'150мл',150.000);
insert into dim_ranges(external_id, name, factor ) values (50,'пакет',1.000);
insert into dim_ranges(external_id, name, factor ) values (51,'5л',5000.000);
insert into dim_ranges(external_id, name, factor ) values (52,'850г',850.000);
insert into dim_ranges(external_id, name, factor ) values (53,'500г',500.000);
insert into dim_ranges(external_id, name, factor ) values (54,'550г',550.000);
insert into dim_ranges(external_id, name, factor ) values (55,'570г',570.000);
insert into dim_ranges(external_id, name, factor ) values (56,'400г',400.000);
insert into dim_ranges(external_id, name, factor ) values (57,'250г',250.000);
insert into dim_ranges(external_id, name, factor ) values (58,'160г',160.000);
insert into dim_ranges(external_id, name, factor ) values (59,'48г',48.000);
insert into dim_ranges(external_id, name, factor ) values (60,'90г',90.000);
insert into dim_ranges(external_id, name, factor ) values (61,'0,97л',970.000);
insert into dim_ranges(external_id, name, factor ) values (62,'уп 24шт',24.000);
insert into dim_ranges(external_id, name, factor ) values (63,'100мл',100.000);
insert into dim_ranges(external_id, name, factor ) values (64,'Бут.375мл',375.000);
insert into dim_ranges(external_id, name, factor ) values (65,'Бут.640мл',640.000);
insert into dim_ranges(external_id, name, factor ) values (66,'Бут.610мл',610.000);
insert into dim_ranges(external_id, name, factor ) values (67,'Бут.580мл',580.000);
insert into dim_ranges(external_id, name, factor ) values (68,'Упаковка 100',100.000);
insert into dim_ranges(external_id, name, factor ) values (69,'шт',1.000);
insert into dim_ranges(external_id, name, factor ) values (70,'Пачка 50',50.000);
insert into dim_ranges(external_id, name, factor ) values (71,'80 г',80.000);
insert into dim_ranges(external_id, name, factor ) values (72,'Бут 1,25',1250.000);
insert into dim_ranges(external_id, name, factor ) values (73,'Бут 2л',2000.000);
insert into dim_ranges(external_id, name, factor ) values (74,'Бут 1,75 л',1075.000);
insert into dim_ranges(external_id, name, factor ) values (75,'Бут. 1 л',1000.000);
insert into dim_ranges(external_id, name, factor ) values (76,'1,5 литра',1500.000);
insert into dim_ranges(external_id, name, factor ) values (77,'Бут. 450 мл',1.000);
insert into dim_ranges(external_id, name, factor ) values (78,'Бут.200мл',1.000);


-- ==================================================================================

CREATE SEQUENCE public.seq_dim_categories;


create table dim_categories
(
      --- Внутрений код
    id bigint primary key DEFAULT nextval('public.seq_dim_categories'),
    external_id bigint,
    name text,
    parent_id bigint,
    -- Дата добавления
    date_add timestamp default now()
);

select * from dim_categories
delete from dim_categories
drop table dim_categories

insert into dim_categories(external_id, name, parent_id) values (147, 'Меню доставка', NULL);
insert into dim_categories(external_id, name, parent_id) values (148, 'Меню кафе', NULL);
insert into dim_categories(external_id, name, parent_id) values (149, 'Склад', NULL);
insert into dim_categories(external_id, name, parent_id) values (150, 'Пицца', 147);
insert into dim_categories(external_id, name, parent_id) values (151, '24 см', 150);
insert into dim_categories(external_id, name, parent_id) values (152, 'Мясные', 151);
insert into dim_categories(external_id, name, parent_id) values (153, 'Грибные', 151);
insert into dim_categories(external_id, name, parent_id) values (154, 'С морепродуктами', 151);
insert into dim_categories(external_id, name, parent_id) values (155, 'Овощные', 151);
insert into dim_categories(external_id, name, parent_id) values (156, 'Детские', 151);
insert into dim_categories(external_id, name, parent_id) values (157, 'Сырные+акции беспл', 151);
insert into dim_categories(external_id, name, parent_id) values (158, '30 см', 150);
insert into dim_categories(external_id, name, parent_id) values (159, 'Мясные', 158);
insert into dim_categories(external_id, name, parent_id) values (160, 'Грибные', 158);
insert into dim_categories(external_id, name, parent_id) values (161, 'С морепродуктами', 158);
insert into dim_categories(external_id, name, parent_id) values (162, 'Овощные', 158);
insert into dim_categories(external_id, name, parent_id) values (163, 'Бавария', 158);
insert into dim_categories(external_id, name, parent_id) values (164, 'Сырные+акции беспл', 158);
insert into dim_categories(external_id, name, parent_id) values (165, '40 см', 150);
insert into dim_categories(external_id, name, parent_id) values (166, 'Мясные', 165);
insert into dim_categories(external_id, name, parent_id) values (167, 'Грибные', 165);
insert into dim_categories(external_id, name, parent_id) values (168, 'С морепродуктами', 165);
insert into dim_categories(external_id, name, parent_id) values (169, 'Овощные', 165);
insert into dim_categories(external_id, name, parent_id) values (170, 'Детские', 165);
insert into dim_categories(external_id, name, parent_id) values (171, 'Сырные+акции беспл', 165);
insert into dim_categories(external_id, name, parent_id) values (172, 'Салаты', 147);
insert into dim_categories(external_id, name, parent_id) values (173, 'Ланч боксы', 147);
insert into dim_categories(external_id, name, parent_id) values (174, 'Пироги', 147);
insert into dim_categories(external_id, name, parent_id) values (175, 'Блины Бурито Бургеры', 147);
insert into dim_categories(external_id, name, parent_id) values (176, 'Гарниры', 147);
insert into dim_categories(external_id, name, parent_id) values (177, 'Мясо', 147);
insert into dim_categories(external_id, name, parent_id) values (178, 'Соусы', 147);
insert into dim_categories(external_id, name, parent_id) values (179, 'Сырные палочки', 147);
insert into dim_categories(external_id, name, parent_id) values (180, 'Пицца в конусе', 147);
insert into dim_categories(external_id, name, parent_id) values (181, 'Десерты', 147);
insert into dim_categories(external_id, name, parent_id) values (182, 'Дополнительные начинки', 147);
insert into dim_categories(external_id, name, parent_id) values (183, 'Пиво', 147);
insert into dim_categories(external_id, name, parent_id) values (184, 'Разливное', 183);
insert into dim_categories(external_id, name, parent_id) values (185, 'Бутылочное', 183);
insert into dim_categories(external_id, name, parent_id) values (186, 'Напитки', 147);
insert into dim_categories(external_id, name, parent_id) values (187, 'Пепси', 186);
insert into dim_categories(external_id, name, parent_id) values (188, '7 UP', 186);
insert into dim_categories(external_id, name, parent_id) values (189, 'Миринда', 186);
insert into dim_categories(external_id, name, parent_id) values (190, 'Маунтин Дью', 186);
insert into dim_categories(external_id, name, parent_id) values (191, 'Кока-кола', 186);
insert into dim_categories(external_id, name, parent_id) values (192, 'Спрайт', 186);
insert into dim_categories(external_id, name, parent_id) values (193, 'Фанта', 186);
insert into dim_categories(external_id, name, parent_id) values (194, 'Чай Липтон', 186);
insert into dim_categories(external_id, name, parent_id) values (195, 'Чай Нести', 186);
insert into dim_categories(external_id, name, parent_id) values (196, 'Сок', 186);
insert into dim_categories(external_id, name, parent_id) values (197, 'Доставка', 147);
insert into dim_categories(external_id, name, parent_id) values (198, 'Тара', 149);
insert into dim_categories(external_id, name, parent_id) values (199, 'Ингридиенты', 149);
insert into dim_categories(external_id, name, parent_id) values (200, 'Овощи фрукты', 199);
insert into dim_categories(external_id, name, parent_id) values (201, 'Консервация', 199);
insert into dim_categories(external_id, name, parent_id) values (202, 'Морепродукты', 199);
insert into dim_categories(external_id, name, parent_id) values (203, 'Мясная продукция', 199);
insert into dim_categories(external_id, name, parent_id) values (204, 'Полуфабрикаты', 199);
insert into dim_categories(external_id, name, parent_id) values (205, 'Сыры', 199);
insert into dim_categories(external_id, name, parent_id) values (206, 'Молочная масложировая продукция', 199);
insert into dim_categories(external_id, name, parent_id) values (207, 'Бакалея', 199);
insert into dim_categories(external_id, name, parent_id) values (208, 'Супы', 148);
insert into dim_categories(external_id, name, parent_id) values (209, 'Гарниры', 148);
insert into dim_categories(external_id, name, parent_id) values (210, '2-е мясные блюда', 148);
insert into dim_categories(external_id, name, parent_id) values (211, 'Салаты', 148);
insert into dim_categories(external_id, name, parent_id) values (212, 'Соусы, сухарики', 148);
insert into dim_categories(external_id, name, parent_id) values (213, 'Бургеры', 148);
insert into dim_categories(external_id, name, parent_id) values (214, 'Десерты', 148);
insert into dim_categories(external_id, name, parent_id) values (215, 'Напитки', 148);
insert into dim_categories(external_id, name, parent_id) values (216, 'Пиво', 148);
insert into dim_categories(external_id, name, parent_id) values (217, 'Кофе', 148);
insert into dim_categories(external_id, name, parent_id) values (218, 'Чай', 148);
insert into dim_categories(external_id, name, parent_id) values (219, 'Пицца 30 см', 148);
insert into dim_categories(external_id, name, parent_id) values (220, 'Пицца сегмент', 148);
insert into dim_categories(external_id, name, parent_id) values (221, 'Конус пицца', 148);
insert into dim_categories(external_id, name, parent_id) values (222, 'Буррито', 148);
insert into dim_categories(external_id, name, parent_id) values (223, 'Пиво бутылочное', 149);
insert into dim_categories(external_id, name, parent_id) values (224, 'Напитки', 149);
insert into dim_categories(external_id, name, parent_id) values (225, 'Пиво разливное', 149);
insert into dim_categories(external_id, name, parent_id) values (226, 'Десерты с/м', 199);
insert into dim_categories(external_id, name, parent_id) values (227, 'Пицца 40 см', 148);
insert into dim_categories(external_id, name, parent_id) values (228, 'Блины', 148);
insert into dim_categories(external_id, name, parent_id) values (229, 'Пицца 24 см', 148);
insert into dim_categories(external_id, name, parent_id) values (230, 'Ланч боксы', 148);
insert into dim_categories(external_id, name, parent_id) values (231, 'Квас', 186);
insert into dim_categories(external_id, name, parent_id) values (232, 'Японика', 149);
insert into dim_categories(external_id, name, parent_id) values (233, 'Японика', 147);
insert into dim_categories(external_id, name, parent_id) values (234, 'Наборы', 233);
insert into dim_categories(external_id, name, parent_id) values (235, 'Роллы', 233);
insert into dim_categories(external_id, name, parent_id) values (236, 'Десерты', 233);
insert into dim_categories(external_id, name, parent_id) values (237, 'Зелень, специи', 232);
insert into dim_categories(external_id, name, parent_id) values (238, 'Суши', 233);
insert into dim_categories(external_id, name, parent_id) values (239, 'Бакалея', 232);
insert into dim_categories(external_id, name, parent_id) values (240, 'Сарады(салаты)', 233);
insert into dim_categories(external_id, name, parent_id) values (241, 'Хосомаки(простые роллы)', 233);
insert into dim_categories(external_id, name, parent_id) values (242, 'Напитки', 149);
insert into dim_categories(external_id, name, parent_id) values (243, 'Фасованные', 242);
insert into dim_categories(external_id, name, parent_id) values (244, 'Разливные', 242);
insert into dim_categories(external_id, name, parent_id) values (245, 'Алкогольные', 243);
insert into dim_categories(external_id, name, parent_id) values (246, 'Безалкогольные', 243);
insert into dim_categories(external_id, name, parent_id) values (247, 'Алкогольное', 244);
insert into dim_categories(external_id, name, parent_id) values (248, 'Безалкогольное', 244);
insert into dim_categories(external_id, name, parent_id) values (249, 'Напитки 1', 147);
insert into dim_categories(external_id, name, parent_id) values (250, 'Фасованные', 249);
insert into dim_categories(external_id, name, parent_id) values (251, 'Разливные', 249);
insert into dim_categories(external_id, name, parent_id) values (252, 'Алкогольные', 250);
insert into dim_categories(external_id, name, parent_id) values (253, 'Безалкогольные', 250);
insert into dim_categories(external_id, name, parent_id) values (254, 'Алкогольные', 251);
insert into dim_categories(external_id, name, parent_id) values (255, 'Безалкогольные', 251);
insert into dim_categories(external_id, name, parent_id) values (325, 'Мод. кухня', 147);
insert into dim_categories(external_id, name, parent_id) values (326, 'пицца слоеное тесто 30 см', 158);
insert into dim_categories(external_id, name, parent_id) values (327, 'Пицца 30см слоеное тесто', 148);
insert into dim_categories(external_id, name, parent_id) values (328, 'Сендвичи', 148);
insert into dim_categories(external_id, name, parent_id) values (329, 'Сендвичи', 147);
insert into dim_categories(external_id, name, parent_id) values (330, 'Акция 24см', 151);
insert into dim_categories(external_id, name, parent_id) values (331, 'Акция 30см', 158);
insert into dim_categories(external_id, name, parent_id) values (332, '30 см 1/2', 150);
insert into dim_categories(external_id, name, parent_id) values (333, '40 см 1/2', 150);
insert into dim_categories(external_id, name, parent_id) values (334, 'Мясные', 332);
insert into dim_categories(external_id, name, parent_id) values (335, 'Грибные', 332);
insert into dim_categories(external_id, name, parent_id) values (336, 'С морепродуктаи', 332);
insert into dim_categories(external_id, name, parent_id) values (337, 'Овощные', 332);
insert into dim_categories(external_id, name, parent_id) values (338, 'Сырные', 332);
insert into dim_categories(external_id, name, parent_id) values (339, 'Мясные', 333);
insert into dim_categories(external_id, name, parent_id) values (340, 'Грибные', 333);
insert into dim_categories(external_id, name, parent_id) values (341, 'С морепродуктами', 333);
insert into dim_categories(external_id, name, parent_id) values (342, 'Овощные', 333);
insert into dim_categories(external_id, name, parent_id) values (343, 'Сырные', 333);
insert into dim_categories(external_id, name, parent_id) values (344, 'Банкетное меню', 148);
insert into dim_categories(external_id, name, parent_id) values (345, 'Холодные закуски', 344);
insert into dim_categories(external_id, name, parent_id) values (346, 'Горячие блюда', 344);
insert into dim_categories(external_id, name, parent_id) values (347, 'Гарниры', 344);
insert into dim_categories(external_id, name, parent_id) values (348, 'Напитки', 344);
insert into dim_categories(external_id, name, parent_id) values (349, 'Праздничная программа', 344);
insert into dim_categories(external_id, name, parent_id) values (350, 'Эконом пицца 30см', 158);
insert into dim_categories(external_id, name, parent_id) values (351, 'Эконом пицца 24см', 151);
insert into dim_categories(external_id, name, parent_id) values (352, 'Эконом пицца 40см', 165);
insert into dim_categories(external_id, name, parent_id) values (353, 'акция 24', 151);
insert into dim_categories(external_id, name, parent_id) values (354, 'акция 30см', 158);
insert into dim_categories(external_id, name, parent_id) values (355, 'акция 40 см', 165);
insert into dim_categories(external_id, name, parent_id) values (356, '50 см', 150);
insert into dim_categories(external_id, name, parent_id) values (357, 'Паста', 147);
insert into dim_categories(external_id, name, parent_id) values (358, 'Проживание', NULL);
insert into dim_categories(external_id, name, parent_id) values (359, 'Комбо наборы', 147);
insert into dim_categories(external_id, name, parent_id) values (360, 'Маринад', 232);
insert into dim_categories(external_id, name, parent_id) values (361, 'Полуфабрикаты', 232);
insert into dim_categories(external_id, name, parent_id) values (362, 'Овощи, фрукты', 232);
insert into dim_categories(external_id, name, parent_id) values (363, 'Консервация', 232);
insert into dim_categories(external_id, name, parent_id) values (364, 'Роллы 2020', 233);
insert into dim_categories(external_id, name, parent_id) values (365, 'Сеты 2020', 233);
insert into dim_categories(external_id, name, parent_id) values (366, 'Бизнес ланч (доставка)', 147);
insert into dim_categories(external_id, name, parent_id) values (367, 'Вторые блюда', 366);
insert into dim_categories(external_id, name, parent_id) values (368, 'Салаты', 366);
insert into dim_categories(external_id, name, parent_id) values (369, 'Супы', 366);
insert into dim_categories(external_id, name, parent_id) values (370, 'Хосомаки', 366);
insert into dim_categories(external_id, name, parent_id) values (371, 'Полуфабрикаты', 149);
insert into dim_categories(external_id, name, parent_id) values (372, 'Аренда', 147);
insert into dim_categories(external_id, name, parent_id) values (373, 'Бонусы', NULL);