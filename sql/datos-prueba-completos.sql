-- =====================================================================================
-- Epicentro Gourmet: datos de prueba completos para la base oficial (epicentro_gourmet_spring)
-- MySQL 8.0.19 o superior.
--
-- Uso:
--   1. Iniciar la aplicación una vez sobre la base oficial, para que cree las tablas
--      (ddl-auto=update), los roles y los 3 festivales iniciales.
--   2. Ejecutar este script completo sobre esa base (Workbench o cliente mysql).
--
-- Qué carga:
--   * 6 festivales: 3 terminados, 2 en curso hoy y 1 futuro. Los en curso se calculan
--     con CURRENT_DATE, así que conviene cargar el script el mismo día de la prueba.
--   * 8 unidades de venta (4 food trucks y 4 puestos desarmables), cada una con su
--     Responsable y su personal: cajeros, cocineros, ayudantes y lavaplatos.
--   * 48 empleados (3 dados de baja y 1 con ingreso reciente) y 49 cuentas de usuario.
--   * 38 platos con menús por unidad, algunos compartidos entre unidades.
--   * Asignaciones laborales con el sueldo liquidado (misma fórmula que ReporteService).
--   * Cánones por festival y unidad.
--   * Cientos de pedidos con su detalle. Los precios de festivales anteriores se conservan
--     más bajos que los actuales.
--   * Cierres de caja de todos los días anteriores. La caja de hoy queda abierta.
--
-- Contraseña de todas las cuentas: DemoHito2!
-- No borra nada. Si los datos ya están cargados (existe la unidad FT00000001), no hace cambios.
-- =====================================================================================
SET NAMES utf8mb4;
SET @safe_updates_previo := @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;  -- Workbench lo activa por defecto y rechazaría los UPDATE de las tablas temporales
SET @clave := '$2a$10$ozzE/aMk76P4r9ZUl1yJiuEFd/bss2mv3ZHQ0j5C3sv0Ccr7Y5vmq';
SET @cargar := (SELECT NOT EXISTS(SELECT 1 FROM unidad_venta WHERE codigo = 'FT00000001'));

START TRANSACTION;

-- -------------------------------------------------------------------------------------
-- Roles (los crea la aplicación; se agregan solo si faltan)
-- -------------------------------------------------------------------------------------
INSERT INTO rol(nombre)
SELECT v.nombre FROM (VALUES ROW('ADMIN'), ROW('RESPONSABLE'), ROW('EMPLEADO')) AS v(nombre)
WHERE NOT EXISTS(SELECT 1 FROM rol r WHERE r.nombre = v.nombre);

-- -------------------------------------------------------------------------------------
-- Festivales. Cada festival tiene su propia tabla de costos.
-- Los 3 primeros son los que crea la aplicación al iniciar; se agregan solo si faltan.
-- -------------------------------------------------------------------------------------
INSERT INTO costo(costo_por_superficie,costo_por_montaje,plus_electricidad,sueldo_base,monto_anio_antiguedad,plus_cocinero,plus_cocinero_ayudante,plus_lavaplatos)
SELECT 500,10,2000,100000,5000,150000,100000,50000 WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival de la Primavera');
INSERT INTO festival(nombre,temporada,fecha_inicio,fecha_fin,costo_id)
SELECT 'Festival de la Primavera','Primavera','2026-09-21','2026-09-28',LAST_INSERT_ID() WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival de la Primavera');

INSERT INTO costo(costo_por_superficie,costo_por_montaje,plus_electricidad,sueldo_base,monto_anio_antiguedad,plus_cocinero,plus_cocinero_ayudante,plus_lavaplatos)
SELECT 500,10,2000,100000,5000,150000,100000,50000 WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival del Verano');
INSERT INTO festival(nombre,temporada,fecha_inicio,fecha_fin,costo_id)
SELECT 'Festival del Verano','Verano','2026-10-10','2026-10-30',LAST_INSERT_ID() WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival del Verano');

INSERT INTO costo(costo_por_superficie,costo_por_montaje,plus_electricidad,sueldo_base,monto_anio_antiguedad,plus_cocinero,plus_cocinero_ayudante,plus_lavaplatos)
SELECT 500,10,2000,100000,5000,150000,100000,50000 WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival Sabores de Buenos Aires');
INSERT INTO festival(nombre,temporada,fecha_inicio,fecha_fin,costo_id)
SELECT 'Festival Sabores de Buenos Aires','Otoño','2027-03-01','2027-04-10',LAST_INSERT_ID() WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival Sabores de Buenos Aires');

-- Terminado, de 36 días: muestra el factor de sueldo mayor a 30 días (150 %).
INSERT INTO costo(costo_por_superficie,costo_por_montaje,plus_electricidad,sueldo_base,monto_anio_antiguedad,plus_cocinero,plus_cocinero_ayudante,plus_lavaplatos)
SELECT 450,8,1800,90000,4500,140000,90000,45000 WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival de Invierno Criollo');
INSERT INTO festival(nombre,temporada,fecha_inicio,fecha_fin,costo_id)
SELECT 'Festival de Invierno Criollo','Invierno','2026-07-15','2026-08-19',LAST_INSERT_ID() WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival de Invierno Criollo');

-- En curso: de hace 10 días a dentro de 10 días (21 días).
INSERT INTO costo(costo_por_superficie,costo_por_montaje,plus_electricidad,sueldo_base,monto_anio_antiguedad,plus_cocinero,plus_cocinero_ayudante,plus_lavaplatos)
SELECT 550,12,2500,110000,5500,160000,110000,55000 WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival Epicentro Fin de Año');
INSERT INTO festival(nombre,temporada,fecha_inicio,fecha_fin,costo_id)
SELECT 'Festival Epicentro Fin de Año','Verano',DATE_SUB(CURRENT_DATE, INTERVAL 10 DAY),DATE_ADD(CURRENT_DATE, INTERVAL 10 DAY),LAST_INSERT_ID() WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Festival Epicentro Fin de Año');

-- En curso: de hace 3 días a dentro de 3 días (7 días, factor 50 %).
INSERT INTO costo(costo_por_superficie,costo_por_montaje,plus_electricidad,sueldo_base,monto_anio_antiguedad,plus_cocinero,plus_cocinero_ayudante,plus_lavaplatos)
SELECT 600,15,3000,105000,5000,155000,105000,52000 WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Noche de Food Trucks');
INSERT INTO festival(nombre,temporada,fecha_inicio,fecha_fin,costo_id)
SELECT 'Noche de Food Trucks','Verano',DATE_SUB(CURRENT_DATE, INTERVAL 3 DAY),DATE_ADD(CURRENT_DATE, INTERVAL 3 DAY),LAST_INSERT_ID() WHERE NOT EXISTS(SELECT 1 FROM festival WHERE nombre='Noche de Food Trucks');

-- Festivales del juego de datos y factor de precios históricos de sus ventas.
DROP TEMPORARY TABLE IF EXISTS tmp_fest;
CREATE TEMPORARY TABLE tmp_fest (nombre VARCHAR(100) PRIMARY KEY, factor DECIMAL(4,2) NOT NULL, id BIGINT);
INSERT INTO tmp_fest(nombre, factor) VALUES
 ('Festival de Invierno Criollo', 0.85),
 ('Festival de la Primavera', 0.90),
 ('Festival del Verano', 0.95),
 ('Festival Sabores de Buenos Aires', 1.00),
 ('Festival Epicentro Fin de Año', 1.00),
 ('Noche de Food Trucks', 1.00);
UPDATE tmp_fest t SET t.id = (SELECT MIN(f.id) FROM festival f WHERE f.nombre = t.nombre);

-- -------------------------------------------------------------------------------------
-- Unidades de venta
-- -------------------------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_unidad;
CREATE TEMPORARY TABLE tmp_unidad (
  orden INT, codigo CHAR(10) PRIMARY KEY, nombre VARCHAR(100), superficie DOUBLE, tipo CHAR(2),
  patente VARCHAR(10), electricidad TINYINT, carpas INT, montaje INT, id BIGINT);
INSERT INTO tmp_unidad(orden,codigo,nombre,superficie,tipo,patente,electricidad,carpas,montaje) VALUES
 (1,'FT00000001','La Parrilla Rodante',18,'FT','AE123BC',1,NULL,NULL),
 (2,'FT00000002','Burger Truck Palermo',15,'FT','AF456KD',1,NULL,NULL),
 (3,'FT00000003','Taco Loco',12,'FT','AD789LM',0,NULL,NULL),
 (4,'FT00000004','Dulce Ruta',10,'FT','AG012PQ',1,NULL,NULL),
 (5,'PD00000001','Empanadas del Norte',25,'PD',NULL,NULL,2,45),
 (6,'PD00000002','Pastas de la Nonna',30,'PD',NULL,NULL,3,90),
 (7,'PD00000003','Sushi Garden',20,'PD',NULL,NULL,2,60),
 (8,'PD00000004','Cervecería Artesanal Sur',35,'PD',NULL,NULL,4,120);

INSERT INTO unidad_venta(nombre_comercial,superficie,codigo,responsable_id)
SELECT nombre, superficie, codigo, NULL FROM tmp_unidad WHERE @cargar = 1 ORDER BY orden;
UPDATE tmp_unidad t JOIN unidad_venta u ON u.codigo = t.codigo SET t.id = u.id;

INSERT INTO food_truck(id,patente,requiere_electricidad)
SELECT id, patente, electricidad FROM tmp_unidad WHERE tipo = 'FT' AND @cargar = 1;
INSERT INTO puesto_desarmable(id,cantidad_carpas,tiempo_montaje)
SELECT id, carpas, montaje FROM tmp_unidad WHERE tipo = 'PD' AND @cargar = 1;

-- Participación de las unidades en los festivales.
-- Una unidad nunca está en dos festivales con días superpuestos que tengan ventas.
DROP TEMPORARY TABLE IF EXISTS tmp_fest_unidad;
CREATE TEMPORARY TABLE tmp_fest_unidad (festival VARCHAR(100), codigo CHAR(10));
INSERT INTO tmp_fest_unidad VALUES
 ('Festival de Invierno Criollo','FT00000002'), ('Festival de Invierno Criollo','FT00000004'),
 ('Festival de Invierno Criollo','PD00000001'), ('Festival de Invierno Criollo','PD00000002'),
 ('Festival de Invierno Criollo','PD00000004'),
 ('Festival de la Primavera','FT00000001'), ('Festival de la Primavera','FT00000002'),
 ('Festival de la Primavera','PD00000001'), ('Festival de la Primavera','PD00000002'),
 ('Festival del Verano','FT00000001'), ('Festival del Verano','FT00000003'),
 ('Festival del Verano','PD00000001'), ('Festival del Verano','PD00000003'),
 ('Festival del Verano','PD00000004'),
 ('Festival Epicentro Fin de Año','FT00000001'), ('Festival Epicentro Fin de Año','FT00000002'),
 ('Festival Epicentro Fin de Año','PD00000001'), ('Festival Epicentro Fin de Año','PD00000002'),
 ('Festival Epicentro Fin de Año','PD00000003'),
 ('Noche de Food Trucks','FT00000003'), ('Noche de Food Trucks','FT00000004'),
 ('Noche de Food Trucks','PD00000004'),
 ('Festival Sabores de Buenos Aires','FT00000001'), ('Festival Sabores de Buenos Aires','FT00000002'),
 ('Festival Sabores de Buenos Aires','FT00000004'), ('Festival Sabores de Buenos Aires','PD00000002'),
 ('Festival Sabores de Buenos Aires','PD00000003');

INSERT INTO festival_unidades_de_venta(festivales_id, unidades_de_venta_id)
SELECT f.id, u.id FROM tmp_fest_unidad x
JOIN tmp_fest f ON f.nombre = x.festival
JOIN tmp_unidad u ON u.codigo = x.codigo
WHERE @cargar = 1;

-- -------------------------------------------------------------------------------------
-- Platos y menús
-- -------------------------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_plato;
CREATE TEMPORARY TABLE tmp_plato (orden INT, nombre VARCHAR(100) PRIMARY KEY, precio DOUBLE, costo DOUBLE);
INSERT INTO tmp_plato VALUES
 (1,'Choripán',5500,2200), (2,'Bondiola braseada en pan',8900,3900), (3,'Vacío al pan',9800,4600),
 (4,'Provoleta',6200,2700), (5,'Papas fritas',4200,1300), (6,'Gaseosa 500 ml',2500,900),
 (7,'Agua mineral 500 ml',2000,600),
 (8,'Hamburguesa clásica',8500,3800), (9,'Hamburguesa doble cheddar',11200,5200),
 (10,'Hamburguesa veggie',9000,3900), (11,'Papas con cheddar y panceta',6500,2600),
 (12,'Tacos al pastor x3',7800,3200), (13,'Burrito de carne',8400,3600),
 (14,'Nachos con guacamole',6900,2800), (15,'Quesadilla',6200,2500), (16,'Limonada con menta',3200,900),
 (17,'Churros con dulce de leche x6',4500,1500), (18,'Waffle con frutas',6200,2400),
 (19,'Panqueque con dulce de leche',4800,1600), (20,'Helado artesanal 1/4 kg',5200,2000), (21,'Café',2200,500),
 (22,'Empanada salteña',1900,700), (23,'Empanada de humita',1800,650), (24,'Locro',7500,3100),
 (25,'Tamal',3200,1200), (26,'Humita en chala',3500,1300),
 (27,'Sorrentinos de jamón y queso',9200,3800), (28,'Ñoquis con tuco',7800,2900),
 (29,'Lasaña de verdura',8800,3600), (30,'Ravioles de ricota',8600,3400), (31,'Tiramisú',4900,1800),
 (32,'Combinado 15 piezas',14500,7200), (33,'Rolls de salmón x8',9800,5100), (34,'Gyozas x6',6400,2600),
 (35,'Wok de vegetales',7900,3000),
 (36,'Pinta IPA',4800,1500), (37,'Pinta Honey',4500,1400), (38,'Picada para dos',13500,6200);

INSERT INTO plato(nombre, precio_venta, costo_produccion)
SELECT nombre, precio, costo FROM tmp_plato WHERE @cargar = 1 ORDER BY orden;

DROP TEMPORARY TABLE IF EXISTS tmp_menu;
CREATE TEMPORARY TABLE tmp_menu (codigo CHAR(10), plato VARCHAR(100));
INSERT INTO tmp_menu VALUES
 ('FT00000001','Choripán'), ('FT00000001','Bondiola braseada en pan'), ('FT00000001','Vacío al pan'),
 ('FT00000001','Provoleta'), ('FT00000001','Papas fritas'), ('FT00000001','Gaseosa 500 ml'),
 ('FT00000001','Agua mineral 500 ml'),
 ('FT00000002','Hamburguesa clásica'), ('FT00000002','Hamburguesa doble cheddar'),
 ('FT00000002','Hamburguesa veggie'), ('FT00000002','Papas con cheddar y panceta'),
 ('FT00000002','Papas fritas'), ('FT00000002','Gaseosa 500 ml'), ('FT00000002','Agua mineral 500 ml'),
 ('FT00000003','Tacos al pastor x3'), ('FT00000003','Burrito de carne'), ('FT00000003','Nachos con guacamole'),
 ('FT00000003','Quesadilla'), ('FT00000003','Limonada con menta'), ('FT00000003','Agua mineral 500 ml'),
 ('FT00000004','Churros con dulce de leche x6'), ('FT00000004','Waffle con frutas'),
 ('FT00000004','Panqueque con dulce de leche'), ('FT00000004','Helado artesanal 1/4 kg'),
 ('FT00000004','Café'), ('FT00000004','Limonada con menta'),
 ('PD00000001','Empanada salteña'), ('PD00000001','Empanada de humita'), ('PD00000001','Locro'),
 ('PD00000001','Tamal'), ('PD00000001','Humita en chala'), ('PD00000001','Gaseosa 500 ml'),
 ('PD00000001','Agua mineral 500 ml'),
 ('PD00000002','Sorrentinos de jamón y queso'), ('PD00000002','Ñoquis con tuco'),
 ('PD00000002','Lasaña de verdura'), ('PD00000002','Ravioles de ricota'), ('PD00000002','Tiramisú'),
 ('PD00000002','Gaseosa 500 ml'), ('PD00000002','Agua mineral 500 ml'),
 ('PD00000003','Combinado 15 piezas'), ('PD00000003','Rolls de salmón x8'), ('PD00000003','Gyozas x6'),
 ('PD00000003','Wok de vegetales'), ('PD00000003','Limonada con menta'),
 ('PD00000004','Pinta IPA'), ('PD00000004','Pinta Honey'), ('PD00000004','Picada para dos'),
 ('PD00000004','Papas fritas'), ('PD00000004','Agua mineral 500 ml');

INSERT INTO unidad_venta_platos(unidad_venta_id, platos_id)
SELECT u.id, (SELECT MIN(p.id) FROM plato p WHERE p.nombre = m.plato)
FROM tmp_menu m JOIN tmp_unidad u ON u.codigo = m.codigo
WHERE @cargar = 1;

-- -------------------------------------------------------------------------------------
-- Cuentas y personal.
-- tipo: ADM (solo cuenta), RESP (Responsable), CAJ (Cajero), COC / AYU / LAV (cocina).
-- detalle: turno del cajero o especialidad culinaria.
-- -------------------------------------------------------------------------------------
DROP TEMPORARY TABLE IF EXISTS tmp_emp;
CREATE TEMPORARY TABLE tmp_emp (
  orden INT, usuario VARCHAR(60) PRIMARY KEY, rol VARCHAR(20), nombre VARCHAR(60), apellido VARCHAR(60),
  dni BIGINT, nacimiento DATE, ingreso DATE, activo TINYINT, codigo CHAR(10), tipo VARCHAR(4),
  detalle VARCHAR(60), eid BIGINT);
INSERT INTO tmp_emp(orden,usuario,rol,nombre,apellido,dni,nacimiento,ingreso,activo,codigo,tipo,detalle) VALUES
 (0,'admin.demo','ADMIN',NULL,NULL,NULL,NULL,NULL,1,NULL,'ADM',NULL),
 -- La Parrilla Rodante (usa las cuentas .demo de la guía de defensa)
 (1,'responsable.demo','RESPONSABLE','Ana','Peña',30111222,'1985-03-14','2018-02-01',1,'FT00000001','RESP',NULL),
 (2,'cajero.demo','EMPLEADO','Lucía','Paz',33222111,'1992-07-22','2019-03-10',1,'FT00000001','CAJ','Mañana'),
 (3,'cajero2.parrilla','EMPLEADO','Tomás','Ibarra',40111222,'2000-01-05','2024-06-01',1,'FT00000001','CAJ','Tarde'),
 (4,'cocinero.demo','EMPLEADO','Matías','Silva',31444555,'1988-11-02','2017-09-15',1,'FT00000001','COC','Parrilla argentina'),
 (5,'ayudante.demo','EMPLEADO','Micaela','Benítez',38555666,'1996-05-30','2022-01-20',1,'FT00000001','AYU','Achuras y guarniciones'),
 (6,'lavaplatos.demo','EMPLEADO','Ramiro','Vega',42666777,'2002-09-12','2025-02-01',1,'FT00000001','LAV','Limpieza y bacha'),
 (7,'baja.parrilla','EMPLEADO','Hernán','Quiroga',36777888,'1991-12-01','2020-01-01',0,'FT00000001','CAJ','Noche'),
 -- Burger Truck Palermo
 (8,'resp.burger','RESPONSABLE','Diego','Muñoz',29888999,'1983-04-18','2016-05-02',1,'FT00000002','RESP',NULL),
 (9,'cajero.burger','EMPLEADO','Sofía','Romero',35123456,'1994-02-11','2016-08-01',1,'FT00000002','CAJ','Mañana'),
 (10,'nuevo.burger','EMPLEADO','Julieta','Medina',44567890,'2004-04-04',DATE_SUB(CURRENT_DATE, INTERVAL 4 DAY),1,'FT00000002','CAJ','Tarde'),
 (11,'cocinero.burger','EMPLEADO','Bruno','Castro',32234567,'1990-06-25','2019-11-11',1,'FT00000002','COC','Hamburguesas de autor'),
 (12,'ayudante.burger','EMPLEADO','Camila','Ortiz',39345678,'1998-10-03','2023-03-01',1,'FT00000002','AYU','Panificados'),
 (13,'lavaplatos.burger','EMPLEADO','Iván','Sosa',43456789,'2003-01-17','2024-09-15',1,'FT00000002','LAV','Limpieza y bacha'),
 -- Taco Loco
 (14,'resp.taco','RESPONSABLE','Valentina','Ríos',31567890,'1987-08-08','2019-04-01',1,'FT00000003','RESP',NULL),
 (15,'cajero.taco','EMPLEADO','Martín','Herrera',37678901,'1995-12-19','2021-07-01',1,'FT00000003','CAJ','Mañana'),
 (16,'cocinero.taco','EMPLEADO','Gabriela','Flores',33789012,'1991-03-27','2020-02-14',1,'FT00000003','COC','Cocina mexicana'),
 (17,'ayudante.taco','EMPLEADO','Nicolás','Giménez',41890123,'2001-07-07','2023-10-01',1,'FT00000003','AYU','Salsas y tortillas'),
 (18,'lavaplatos.taco','EMPLEADO','Rocío','Navarro',42901234,'2002-11-29','2025-05-05',1,'FT00000003','LAV','Limpieza y bacha'),
 -- Dulce Ruta
 (19,'resp.dulce','RESPONSABLE','Carolina','Luna',30012345,'1984-01-23','2017-03-01',1,'FT00000004','RESP',NULL),
 (20,'cajero.dulce','EMPLEADO','Federico','Acosta',36123450,'1993-09-14','2018-12-01',1,'FT00000004','CAJ','Mañana'),
 (21,'cajero2.dulce','EMPLEADO','Agustina','Cabrera',41234501,'2000-05-21','2023-04-15',1,'FT00000004','CAJ','Tarde'),
 (22,'cocinero.dulce','EMPLEADO','Leandro','Molina',34234512,'1990-02-02','2019-06-01',1,'FT00000004','COC','Pastelería'),
 (23,'ayudante.dulce','EMPLEADO','Florencia','Domínguez',40345623,'1999-08-30','2024-01-10',1,'FT00000004','AYU','Masas y cremas'),
 (24,'lavaplatos.dulce','EMPLEADO','Ezequiel','Suárez',43456734,'2003-06-06','2025-03-01',1,'FT00000004','LAV','Limpieza y bacha'),
 -- Empanadas del Norte
 (25,'resp.empanadas','RESPONSABLE','Raúl','Gutiérrez',27567845,'1979-10-10','2015-01-15',1,'PD00000001','RESP',NULL),
 (26,'cajero.empanadas','EMPLEADO','Elena','Correa',32678956,'1989-04-04','2015-03-01',1,'PD00000001','CAJ','Mañana'),
 (27,'cocinero.empanadas','EMPLEADO','Mercedes','Vargas',29789067,'1982-12-12','2015-03-01',1,'PD00000001','COC','Cocina del norte'),
 (28,'ayudante.empanadas','EMPLEADO','Joaquín','Aguirre',39890178,'1997-03-03','2021-09-01',1,'PD00000001','AYU','Repulgue y horno'),
 (29,'lavaplatos.empanadas','EMPLEADO','Brenda','Ponce',44901289,'2004-02-28','2025-06-01',1,'PD00000001','LAV','Limpieza y bacha'),
 (30,'baja.empanadas','EMPLEADO','Gustavo','Ledesma',35012390,'1993-05-05','2019-01-01',0,'PD00000001','AYU','Cocina regional'),
 -- Pastas de la Nonna
 (31,'resp.pastas','RESPONSABLE','Paula','Acosta',31123401,'1986-06-16','2018-08-01',1,'PD00000002','RESP',NULL),
 (32,'cajero.pastas','EMPLEADO','Santiago','Morales',38234512,'1996-09-09','2020-10-01',1,'PD00000002','CAJ','Mañana'),
 (33,'cajero2.pastas','EMPLEADO','Milagros','Rojas',42345623,'2001-11-11','2025-01-10',1,'PD00000002','CAJ','Tarde'),
 (34,'cocinero.pastas','EMPLEADO','Franco','Bianchi',30345634,'1985-02-20','2018-08-01',1,'PD00000002','COC','Pastas caseras'),
 (35,'ayudante.pastas','EMPLEADO','Lorena','Peralta',37456745,'1995-07-15','2022-05-01',1,'PD00000002','AYU','Salsas'),
 (36,'lavaplatos.pastas','EMPLEADO','Kevin','Figueroa',43567856,'2003-10-01','2024-11-01',1,'PD00000002','LAV','Limpieza y bacha'),
 -- Sushi Garden
 (37,'resp.sushi','RESPONSABLE','Kenji','Tanaka',32678967,'1989-09-29','2020-03-01',1,'PD00000003','RESP',NULL),
 (38,'cajero.sushi','EMPLEADO','Antonella','Ruiz',39789078,'1998-01-08','2022-02-01',1,'PD00000003','CAJ','Noche'),
 (39,'cocinero.sushi','EMPLEADO','Daniela','Méndez',33890189,'1991-04-14','2020-03-01',1,'PD00000003','COC','Cocina japonesa'),
 (40,'ayudante.sushi','EMPLEADO','Facundo','Torres',40901290,'1999-12-24','2023-08-01',1,'PD00000003','AYU','Arroz y cortes'),
 (41,'lavaplatos.sushi','EMPLEADO','Mariana','Blanco',44012301,'2004-07-19','2025-04-01',1,'PD00000003','LAV','Limpieza y bacha'),
 -- Cervecería Artesanal Sur
 (42,'resp.cerveceria','RESPONSABLE','Pablo','Ferreyra',28123412,'1981-11-30','2016-10-01',1,'PD00000004','RESP',NULL),
 (43,'cajero.cerveceria','EMPLEADO','Lautaro','Ramírez',37234523,'1995-05-25','2019-09-01',1,'PD00000004','CAJ','Noche'),
 (44,'cajero2.cerveceria','EMPLEADO','Victoria','Díaz',41345634,'2000-08-17','2024-03-01',1,'PD00000004','CAJ','Tarde'),
 (45,'cocinero.cerveceria','EMPLEADO','Sebastián','Ojeda',34456745,'1992-01-31','2021-01-15',1,'PD00000004','COC','Cocina de bar'),
 (46,'ayudante.cerveceria','EMPLEADO','Natalia','Castillo',40567856,'1999-03-22','2023-05-01',1,'PD00000004','AYU','Picadas'),
 (47,'lavaplatos.cerveceria','EMPLEADO','Emiliano','Vera',43678967,'2003-09-09','2024-12-01',1,'PD00000004','LAV','Limpieza y bacha'),
 (48,'baja.cerveceria','EMPLEADO','Silvina','Godoy',34789078,'1992-06-06','2018-04-01',0,'PD00000004','LAV','Limpieza y bacha');

INSERT INTO usuario(username, password, rol_id)
SELECT t.usuario, @clave, (SELECT MIN(r.id) FROM rol r WHERE r.nombre = t.rol)
FROM tmp_emp t
WHERE @cargar = 1 AND NOT EXISTS(SELECT 1 FROM usuario x WHERE x.username = t.usuario)
ORDER BY t.orden;

INSERT INTO empleado(nombre,apellido,dni,fecha_nacimiento,fecha_ingreso,sueldo_base,activo,unidad_venta_id,usuario_id)
SELECT t.nombre, t.apellido, t.dni, t.nacimiento, t.ingreso, 100000, t.activo, u.id,
       (SELECT us.id FROM usuario us WHERE us.username = t.usuario)
FROM tmp_emp t JOIN tmp_unidad u ON u.codigo = t.codigo
WHERE t.tipo <> 'ADM' AND @cargar = 1
ORDER BY t.orden;

UPDATE tmp_emp t
SET t.eid = (SELECT e.id FROM empleado e JOIN usuario us ON us.id = e.usuario_id WHERE us.username = t.usuario);

INSERT INTO cajero(id, turno)
SELECT eid, detalle FROM tmp_emp WHERE tipo = 'CAJ' AND @cargar = 1;

INSERT INTO cocinero(id, categoria, especialidad_culinaria, plus_categoria)
SELECT eid,
       CASE tipo WHEN 'COC' THEN 0 WHEN 'AYU' THEN 1 ELSE 2 END,
       detalle,
       CASE tipo WHEN 'COC' THEN 150000 WHEN 'AYU' THEN 100000 ELSE 50000 END
FROM tmp_emp WHERE tipo IN ('COC','AYU','LAV') AND @cargar = 1;

UPDATE unidad_venta u
JOIN tmp_emp t ON t.tipo = 'RESP' AND u.codigo = t.codigo
SET u.responsable_id = t.eid
WHERE @cargar = 1;

-- -------------------------------------------------------------------------------------
-- Canon por festival y unidad (misma fórmula que ReporteService.calcularCanon):
-- superficie x costo, + plus de electricidad (food truck) o - minutos de montaje x costo (puesto)
-- -------------------------------------------------------------------------------------
INSERT INTO canon_unidad_festival(festival_id, unidad_venta_id, importe)
SELECT f.id, u.id, ROUND(u.superficie * c.costo_por_superficie +
       CASE WHEN ft.id IS NOT NULL THEN IF(ft.requiere_electricidad, c.plus_electricidad, 0)
            ELSE -pd.tiempo_montaje * c.costo_por_montaje END, 2)
FROM festival f
JOIN costo c ON c.id = f.costo_id
JOIN festival_unidades_de_venta fu ON fu.festivales_id = f.id
JOIN unidad_venta u ON u.id = fu.unidades_de_venta_id
LEFT JOIN food_truck ft ON ft.id = u.id
LEFT JOIN puesto_desarmable pd ON pd.id = u.id
WHERE @cargar = 1
  AND u.id IN (SELECT id FROM tmp_unidad)
  AND NOT EXISTS(SELECT 1 FROM canon_unidad_festival h WHERE h.festival_id = f.id AND h.unidad_venta_id = u.id);

-- -------------------------------------------------------------------------------------
-- Asignaciones laborales con sueldo liquidado (misma fórmula que ReporteService.sueldo):
--   días = desde (máximo entre inicio del festival e ingreso) hasta el fin, inclusive
--   factor = 50 % hasta 15 días, 100 % hasta 30 días, (días/15 + 1) x 50 % después
--   adicional = antigüedad x años (cajero) o plus por categoría (cocina)
-- Los empleados dados de baja solo figuran en festivales ya terminados.
-- Los lavaplatos trabajaron solo 15 días del Festival de Invierno (asignación parcial).
-- -------------------------------------------------------------------------------------
INSERT INTO asignacion_laboral(empleado_id, festival_id, unidad_venta_id, fecha_inicio, fecha_fin, sueldo_liquidado)
SELECT x.eid, x.fid, x.uid, x.ini, x.fin,
       ROUND((x.base + x.adicional) *
             CASE WHEN x.dias <= 15 THEN 0.5 WHEN x.dias <= 30 THEN 1 ELSE (FLOOR(x.dias / 15) + 1) * 0.5 END, 2)
FROM (
  SELECT y.*, DATEDIFF(y.fin, y.ini) + 1 AS dias,
         CASE WHEN cj.id IS NOT NULL THEN TIMESTAMPDIFF(YEAR, y.ingreso, y.ini) * y.antiguedad
              WHEN cc.id IS NOT NULL THEN CASE cc.categoria WHEN 0 THEN y.pc WHEN 1 THEN y.pca ELSE y.pl END
              ELSE 0 END AS adicional
  FROM (
    SELECT e.id AS eid, f.id AS fid, e.unidad_venta_id AS uid, e.fecha_ingreso AS ingreso,
           GREATEST(f.fecha_inicio, e.fecha_ingreso) AS ini,
           CASE WHEN t.tipo = 'LAV' AND f.nombre = 'Festival de Invierno Criollo'
                THEN DATE_ADD(f.fecha_inicio, INTERVAL 14 DAY) ELSE f.fecha_fin END AS fin,
           c.sueldo_base AS base, c.monto_anio_antiguedad AS antiguedad,
           c.plus_cocinero AS pc, c.plus_cocinero_ayudante AS pca, c.plus_lavaplatos AS pl
    FROM tmp_emp t
    JOIN empleado e ON e.id = t.eid
    JOIN festival_unidades_de_venta fu ON fu.unidades_de_venta_id = e.unidad_venta_id
    JOIN festival f ON f.id = fu.festivales_id
    JOIN costo c ON c.id = f.costo_id
    WHERE t.tipo <> 'ADM' AND e.fecha_ingreso <= f.fecha_fin
      AND (e.activo = 1 OR f.fecha_fin < CURRENT_DATE)
  ) y
  LEFT JOIN cajero cj ON cj.id = y.eid
  LEFT JOIN cocinero cc ON cc.id = y.eid
) x
WHERE @cargar = 1 AND x.ini <= x.fin
ORDER BY x.fid, x.uid, x.eid;

-- -------------------------------------------------------------------------------------
-- Pedidos: de 3 a 7 por unidad y día en los días ya transcurridos (11 a 21 h), y de 2 a 4
-- en el día de hoy (antes de la hora de la carga).
-- -------------------------------------------------------------------------------------
INSERT INTO pedido(fecha_transaccion, festival_id, unidad_venta_id)
WITH RECURSIVE dias AS (
  SELECT f.id AS fid, fu.unidades_de_venta_id AS uid, f.fecha_inicio AS d, LEAST(f.fecha_fin, CURRENT_DATE) AS hasta
  FROM festival f JOIN festival_unidades_de_venta fu ON fu.festivales_id = f.id
  WHERE f.id IN (SELECT id FROM tmp_fest) AND fu.unidades_de_venta_id IN (SELECT id FROM tmp_unidad)
    AND f.fecha_inicio <= CURRENT_DATE
  UNION ALL
  SELECT fid, uid, DATE_ADD(d, INTERVAL 1 DAY), hasta FROM dias WHERE d < hasta
), nums AS (
  SELECT 1 AS k UNION ALL SELECT k + 1 FROM nums WHERE k < 7
)
SELECT CASE WHEN dias.d < CURRENT_DATE
            THEN TIMESTAMP(dias.d, '11:00:00') + INTERVAL ((nums.k - 1) * 85 + MOD(CRC32(CONCAT(dias.fid,'-',dias.uid,'-',dias.d,'-',nums.k)), 60)) MINUTE
            ELSE GREATEST(TIMESTAMP(CURRENT_DATE, '00:05:00'), NOW() - INTERVAL (nums.k * 37) MINUTE) END,
       dias.fid, dias.uid
FROM dias
JOIN nums ON nums.k <= CASE WHEN dias.d < CURRENT_DATE
                            THEN 3 + MOD(CRC32(CONCAT(dias.fid,'-',dias.uid,'-',dias.d)), 5)
                            ELSE 2 + MOD(CRC32(CONCAT(dias.fid,'-',dias.uid,'-',dias.d)), 3) END
WHERE @cargar = 1
ORDER BY 1, 3;

-- Menú numerado de cada unidad, para elegir los platos de cada pedido.
DROP TEMPORARY TABLE IF EXISTS tmp_menu_rank;
CREATE TEMPORARY TABLE tmp_menu_rank AS
SELECT unidad_venta_id AS uid, platos_id AS pid,
       ROW_NUMBER() OVER (PARTITION BY unidad_venta_id ORDER BY platos_id) AS rk,
       COUNT(*) OVER (PARTITION BY unidad_venta_id) AS total
FROM unidad_venta_platos
WHERE unidad_venta_id IN (SELECT id FROM tmp_unidad);

-- Detalle: de 1 a 3 platos distintos por pedido, de 1 a 3 unidades cada uno.
-- El primer plato del menú sale más seguido (plato estrella).
-- Precio y costo se guardan con el factor histórico del festival.
INSERT INTO detalle_pedido(cantidad, precio_unitario, costo_unitario, plato_id, pedido_id)
WITH RECURSIVE lineas AS (SELECT 1 AS k UNION ALL SELECT k + 1 FROM lineas WHERE k < 3)
SELECT 1 + MOD(CRC32(CONCAT('Q', p.id, '-', l.k)), 3),
       ROUND(pl.precio_venta * tf.factor, 2),
       ROUND(pl.costo_produccion * tf.factor, 2),
       pl.id, p.id
FROM pedido p
JOIN tmp_fest tf ON tf.id = p.festival_id
JOIN lineas l
JOIN tmp_menu_rank m ON m.uid = p.unidad_venta_id
JOIN plato pl ON pl.id = m.pid
WHERE @cargar = 1
  AND NOT EXISTS(SELECT 1 FROM detalle_pedido d WHERE d.pedido_id = p.id)
  AND l.k <= LEAST(m.total, 1 + MOD(CRC32(CONCAT('L', p.id)), 3))
  AND m.rk = MOD(CASE WHEN MOD(CRC32(CONCAT('S', p.id)), 10) < 4 THEN 0
                      ELSE MOD(CRC32(CONCAT('B', p.id)), m.total) END + l.k - 1, m.total) + 1
ORDER BY p.id, l.k;

-- -------------------------------------------------------------------------------------
-- Cierres de caja de todos los días anteriores a hoy. La caja de hoy queda abierta.
-- -------------------------------------------------------------------------------------
INSERT INTO cierre_caja(unidad_venta_id, cajero_id, fecha, cerrado_en, total)
SELECT t.uid,
       (SELECT MIN(e.id) FROM empleado e JOIN cajero c ON c.id = e.id
        WHERE e.unidad_venta_id = t.uid AND e.fecha_ingreso <= t.dia),
       t.dia, TIMESTAMP(t.dia, '23:30:00'), t.total
FROM (
  SELECT p.unidad_venta_id AS uid, DATE(p.fecha_transaccion) AS dia, SUM(d.cantidad * d.precio_unitario) AS total
  FROM pedido p JOIN detalle_pedido d ON d.pedido_id = p.id
  WHERE p.unidad_venta_id IN (SELECT id FROM tmp_unidad) AND DATE(p.fecha_transaccion) < CURRENT_DATE
  GROUP BY p.unidad_venta_id, DATE(p.fecha_transaccion)
) t
WHERE @cargar = 1
  AND NOT EXISTS(SELECT 1 FROM cierre_caja c WHERE c.unidad_venta_id = t.uid AND c.fecha = t.dia);

COMMIT;

-- Las inserciones masivas dejan huecos en los contadores AUTO_INCREMENT. Con esto el próximo
-- registro creado desde la aplicación o la API sigue en el último id + 1 (por ejemplo, el
-- primer plato nuevo es el 39). El valor 1 hace que MySQL use el máximo id existente + 1.
ALTER TABLE usuario AUTO_INCREMENT = 1;
ALTER TABLE empleado AUTO_INCREMENT = 1;
ALTER TABLE unidad_venta AUTO_INCREMENT = 1;
ALTER TABLE plato AUTO_INCREMENT = 1;
ALTER TABLE canon_unidad_festival AUTO_INCREMENT = 1;
ALTER TABLE asignacion_laboral AUTO_INCREMENT = 1;
ALTER TABLE pedido AUTO_INCREMENT = 1;
ALTER TABLE detalle_pedido AUTO_INCREMENT = 1;
ALTER TABLE cierre_caja AUTO_INCREMENT = 1;

DROP TEMPORARY TABLE IF EXISTS tmp_fest, tmp_unidad, tmp_fest_unidad, tmp_plato, tmp_menu, tmp_emp, tmp_menu_rank;
SET SQL_SAFE_UPDATES = @safe_updates_previo;

SELECT IF(@cargar = 1, 'Datos de prueba cargados. Contraseña de todas las cuentas: DemoHito2!',
          'Los datos de prueba ya estaban cargados: no se hicieron cambios.') AS resultado;
SELECT (SELECT COUNT(*) FROM festival) AS festivales, (SELECT COUNT(*) FROM unidad_venta) AS unidades,
       (SELECT COUNT(*) FROM empleado) AS empleados, (SELECT COUNT(*) FROM usuario) AS usuarios,
       (SELECT COUNT(*) FROM plato) AS platos, (SELECT COUNT(*) FROM asignacion_laboral) AS asignaciones,
       (SELECT COUNT(*) FROM pedido) AS pedidos, (SELECT COUNT(*) FROM detalle_pedido) AS detalles,
       (SELECT COUNT(*) FROM cierre_caja) AS cierres;
