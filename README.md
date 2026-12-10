# Epicentro Gourmet — Hito 3 de Orientación a Objetos II (API REST con Swagger)

Aplicación del Grupo 5 para administrar festivales gastronómicos, unidades de venta, personal, menús, pedidos y reportes. Usa Java 21, Spring Boot 4.0.9, Spring Security, Thymeleaf, JPA/Hibernate y MySQL 8. La emisión de recibos utiliza PDFBox.

## Integrantes (Grupo 5)

| Integrante | Controlador REST (Hito 3) | Pull Requests |
|---|---|---|
| Basalo, Nicolás Ariel | `PlatoRestController` (`/api/platos`) | [PR #1](https://github.com/nicobasa/epicentro-gourmet/pull/1) |
| Fernández, Candela | `PedidoRestController` (`/api/pedidos`) | [PR #5](https://github.com/nicobasa/epicentro-gourmet/pull/5) |
| Kersevan, Iván Gabriel | `UnidadVentaRestController` (`/api/unidades`) | [PR #4](https://github.com/nicobasa/epicentro-gourmet/pull/4) |
| Radino Nieva, Lucas Emanuel | `FestivalRestController` (`/api/festivales`) | [PR #2](https://github.com/nicobasa/epicentro-gourmet/pull/2) |

- Repositorio GitHub de entrega: **[nicobasa/epicentro-gourmet](https://github.com/nicobasa/epicentro-gourmet)**.
- Rama de entrega del Hito 3: **[`api-rest`](https://github.com/nicobasa/epicentro-gourmet/tree/api-rest)**.
- Diagrama de clases: [docs/diagrama-clases.md](docs/diagrama-clases.md).
- Guía de defensa (carga de datos y prueba en Swagger): [docs/guia-defensa.md](docs/guia-defensa.md).

## ApiRest

API REST del Hito 3, en el paquete `com.epicentrogourmet.test.controller.api`. Cada integrante desarrolló un controlador `@RestController` con un endpoint **GET** (que filtra por tres parámetros o más) y uno **POST**. Todos están documentados con Swagger (springdoc-openapi).

- **Swagger UI:** <http://localhost:8080/swagger-ui.html>
- **Especificación OpenAPI (JSON):** <http://localhost:8080/v3/api-docs>

### Endpoints por integrante

| Controlador | Método y ruta | Parámetros / cuerpo | Permiso | Responsable | Pull Request |
|---|---|---|---|---|---|
| `FestivalRestController` | `GET /api/festivales/buscar` | `nombre` (contiene), `temporada`, `desde`, `hasta` (AAAA-MM-DD). Devuelve festivales de esa temporada cuyas fechas están dentro del período. | Público | Radino Nieva, Lucas Emanuel | [PR #2](https://github.com/nicobasa/epicentro-gourmet/pull/2) |
| `FestivalRestController` | `POST /api/festivales` | JSON con `nombre`, `temporada`, `fechaInicio`, `fechaFin` y los 8 importes de costos. Responde **201** con el festival creado. | ADMIN | Radino Nieva, Lucas Emanuel | [PR #2](https://github.com/nicobasa/epicentro-gourmet/pull/2) |
| `PedidoRestController` | `GET /api/pedidos/buscar` | `festivalId`, `unidadId`, `desde`, `hasta` (fecha y hora, AAAA-MM-DDThh:mm:ss). | Público | Fernández, Candela | [PR #5](https://github.com/nicobasa/epicentro-gourmet/pull/5) |
| `PedidoRestController` | `POST /api/pedidos` | JSON con `festivalId`, `unidadVentaId`, `plato1Id`, `cantidad1` y, opcionalmente, `plato2Id`, `cantidad2`. Fecha y hora actuales; solo un festival en curso hoy; caja del día abierta. Responde **201**. | CAJERO / RESPONSABLE de la unidad, ADMIN | Fernández, Candela | [PR #5](https://github.com/nicobasa/epicentro-gourmet/pull/5) |
| `PlatoRestController` | `GET /api/platos/buscar` | `unidadId`, `nombre` (contiene), `precioMin`, `precioMax`. | Público | Basalo, Nicolás Ariel | [PR #1](https://github.com/nicobasa/epicentro-gourmet/pull/1) |
| `PlatoRestController` | `POST /api/platos` | JSON con `unidadId`, `nombre`, `precioVenta`, `costoProduccion`. Agrega el plato al menú de la unidad. Responde **201**. | RESPONSABLE de esa unidad, ADMIN | Basalo, Nicolás Ariel | [PR #1](https://github.com/nicobasa/epicentro-gourmet/pull/1) |
| `UnidadVentaRestController` | `GET /api/unidades/buscar` | `nombre` (contiene), `codigo` (contiene), `festivalId`. | Público | Kersevan, Iván Gabriel | [PR #4](https://github.com/nicobasa/epicentro-gourmet/pull/4) |
| `UnidadVentaRestController` | `POST /api/unidades/vincular` | `festivalId`, `unidadId`. Vincula la unidad al festival y conserva su canon. | ADMIN | Kersevan, Iván Gabriel | [PR #4](https://github.com/nicobasa/epicentro-gourmet/pull/4) |

### Cómo probar en Swagger (defensa)

Guía paso a paso para la defensa, con la carga de la base y los datos exactos para cada integrante: **[docs/guia-defensa.md](docs/guia-defensa.md)**.

1. Iniciar la aplicación y abrir <http://localhost:8080/swagger-ui.html>.
2. Los **GET** son públicos: *Try it out* → completar los parámetros → *Execute*.
3. Para los **POST**, presionar **Authorize** (arriba a la derecha) e ingresar usuario y contraseña de la aplicación con el rol que pide el endpoint. Con los datos de prueba (`sql/datos-prueba-completos.sql`, contraseña `DemoHito2!`):
   - Festivales y Unidades: `admin.demo`.
   - Platos: `responsable.demo` (solo puede agregar platos a su propia unidad).
   - Pedidos: `cajero.demo` (debe haber un festival en curso **hoy** para su unidad).
4. Ejemplo de cuerpo para `POST /api/pedidos`: festival 5 (en curso), unidad 1 (La Parrilla Rodante), Choripán y Bondiola. Son los IDs de la base oficial recién cargada; si no coinciden, consultarlos antes con los GET.

```json
{ "festivalId": 5, "unidadVentaId": 1, "plato1Id": 1, "cantidad1": 2, "plato2Id": 2, "cantidad2": 1 }
```

Respuestas: **201** creado; **400** datos inválidos (con el motivo); **401** sin usuario; **403** usuario sin permiso; **409** conflicto de datos. Los errores de la API se devuelven en JSON (`{"status": 400, "error": "...", "fecha": "..."}`).

Seguridad de la API: `/api/**` tiene su propia cadena de Spring Security con HTTP Basic y sin CSRF (es una API sin estado de formulario). Si ya se inició sesión en la página web en el mismo navegador, Swagger también usa esa sesión.

### Flujo de trabajo en Git

- Rama del hito: `api-rest`. Cada integrante trabaja en una rama propia que sale de `api-rest` (`hito3/lucas-festivales`, `hito3/candela-pedidos`, `hito3/nicolas-platos`, `hito3/ivan-unidades`).
- Cada rama se integra con un Pull Request hacia `api-rest`, con descripción y comentarios de revisión. Los enlaces se listan en la tabla anterior.

## Requisitos y configuración MySQL

- JDK 21 (comprobar con `java -version`).
- MySQL 8 activo y una base accesible por el usuario configurado.
- Maven se obtiene con el wrapper incluido: no hace falta instalar una versión global.

### Configuración: variables de entorno

`src/main/resources/application.properties` **no contiene contraseñas ni datos personales**. Los valores sensibles se leen de variables de entorno:

| Variable | Uso | Valor por defecto |
|---|---|---|
| `DB_URL` | URL JDBC de MySQL | `jdbc:mysql://localhost:3306/epicentro_gourmet_spring?createDatabaseIfNotExist=true` |
| `DB_USERNAME` | Usuario de MySQL | `root` |
| `DB_PASSWORD` | Contraseña de MySQL | (vacía) |
| `MAIL_USERNAME` | Cuenta Gmail que envía las credenciales a los empleados | (vacía) |
| `MAIL_PASSWORD` | Contraseña de aplicación de Gmail | (vacía) |
| `ADMIN_USERNAME` / `ADMIN_PASSWORD` | Administrador que se crea al iniciar, si no existe | `admin` / (vacía: no se crea) |

Para desarrollo local, copiar **`.env.example`** como **`.env`** en la carpeta del proyecto (la que contiene `pom.xml`) y completar los valores. La aplicación lo lee automáticamente (`spring.config.import=optional:file:.env[.properties]`). **`.env` está en `.gitignore` y nunca se sube al repositorio.** En IntelliJ, el directorio de trabajo de la configuración de ejecución debe ser esa misma carpeta.

También se pueden definir en la terminal antes de iniciar:

```powershell
$env:DB_URL = 'jdbc:mysql://localhost:3306/epicentro_gourmet_spring?createDatabaseIfNotExist=true'
$env:DB_USERNAME = '[USUARIO_MYSQL]'
$env:DB_PASSWORD = '[CONTRASEÑA_MYSQL]'
$env:MAIL_USERNAME = '[CUENTA_GMAIL]'
$env:MAIL_PASSWORD = '[CONTRASEÑA_DE_APLICACION]'
```

Si `MAIL_USERNAME`/`MAIL_PASSWORD` no están definidos, el alta de empleados falla al enviar el correo y se revierte (no quedan cuentas sin credenciales).

Primero crear esa base en MySQL Workbench con una cuenta autorizada:

```sql
CREATE DATABASE epicentro_gourmet_demo
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

Usar un nombre nuevo si esa base ya existe y se quiere una demostración limpia. La aplicación crea o actualiza las tablas con `ddl-auto=update`. Las operaciones de la página persisten en la base elegida; no usar `create` ni `create-drop` en una base con datos a conservar.

## Compilar e iniciar

Abrir en VS Code la carpeta que contiene `pom.xml`. Configurar el editor para usar JDK 21.

```powershell
.\mvnw.cmd --version
.\mvnw.cmd clean verify
.\mvnw.cmd spring-boot:run
```

Abrir <http://localhost:8080> (la documentación de la API está en <http://localhost:8080/swagger-ui.html>). También se puede iniciar `EpicentroGourmetApplication` desde Spring Boot Dashboard. Ejecutar una sola instancia por puerto y detenerla con el mismo Dashboard o Ctrl+C. Si OneDrive bloquea la limpieza de `target`, detener las ejecuciones y verificar una copia de los mismos fuentes en una carpeta sin sincronización.

## Datos de prueba (base oficial)

La base oficial es **`epicentro_gourmet_spring`**. La aplicación la crea sola al iniciar si no existe. El archivo **`sql/datos-prueba-completos.sql`** la llena con un juego de datos completo. Los pasos detallados están en [docs/guia-defensa.md](docs/guia-defensa.md#1-preparar-la-base-oficial-epicentro_gourmet_spring).

1. Iniciar la aplicación una vez y **esperar a que termine de arrancar**. Crea las tablas, los roles y los 3 festivales iniciales.
2. Ejecutar el script completo sobre `epicentro_gourmet_spring`, desde MySQL Workbench o con el cliente `mysql`:

   ```powershell
   & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p --default-character-set=utf8mb4 epicentro_gourmet_spring -e "source sql/datos-prueba-completos.sql"
   ```

Contenido:

| Dato | Cantidad | Detalle |
|---|---|---|
| Festivales | 6 | 3 terminados (Invierno Criollo, Primavera, Verano), 2 **en curso** (Fin de Año: de 10 días antes a 10 días después de la carga; Noche de Food Trucks: de 3 días antes a 3 días después), 1 futuro (Sabores de Buenos Aires). Cada uno con su tabla de costos. |
| Unidades de venta | 8 | 4 food trucks y 4 puestos desarmables, cada una con su Responsable y su participación en los festivales. |
| Empleados y cuentas | 48 / 50 | Responsables, cajeros (con distinta antigüedad), cocineros, ayudantes y lavaplatos. Incluye 3 dados de baja y 1 cajera que ingresó hace 4 días. |
| Platos | 38 | Menús por unidad, con platos compartidos entre unidades. |
| Asignaciones laborales | 158 | Con el sueldo liquidado, calculado con la misma fórmula que `ReporteService`. Incluye una asignación parcial y un festival de más de 30 días. |
| Cánones | 27 | Uno por festival y unidad, con la fórmula de la aplicación. |
| Pedidos | ~1.900 | Unos 3.850 ítems. Los precios de festivales anteriores se conservan más bajos que los actuales. Hay pedidos de hoy. |
| Cierres de caja | ~380 | Todos los días anteriores con ventas. La caja de hoy queda abierta. |

Las fechas de los festivales en curso dependen del día de la carga. Si la defensa es otro día, borrar la base (`DROP DATABASE epicentro_gourmet_spring;`) y repetir los dos pasos. Si el script se ejecuta dos veces, la segunda no hace cambios.

Se verificó con la aplicación:
- los 158 sueldos y los 27 cánones coinciden exactamente con los que recalcula Java;
- todos los pedidos están dentro de las fechas de su festival y solo usan platos del menú de su unidad;
- el total de cada cierre de caja es igual a las ventas de ese día.

### Cuentas de prueba

Contraseña de todas las cuentas: **`DemoHito2!`**.

| Usuario | Perfil / puesto | Unidad |
|---|---|---|
| `admin.demo` | Administrador | — |
| `responsable.demo` | Responsable | La Parrilla Rodante |
| `cajero.demo` / `cajero2.parrilla` | Cajeros (mañana / tarde) | La Parrilla Rodante |
| `cocinero.demo`, `ayudante.demo`, `lavaplatos.demo` | Cocinero, ayudante y lavaplatos | La Parrilla Rodante |
| `resp.burger`, `resp.taco`, `resp.dulce`, `resp.empanadas`, `resp.pastas`, `resp.sushi`, `resp.cerveceria` | Responsables | Cada unidad |
| `cajero.<unidad>`, `cocinero.<unidad>`, `ayudante.<unidad>`, `lavaplatos.<unidad>` | Personal de cada unidad (por ejemplo `cajero.burger`) | Cada unidad |
| `cajero2.dulce`, `cajero2.pastas`, `cajero2.cerveceria` | Segundos cajeros (turno tarde) | Su unidad |
| `nuevo.burger` | Cajera con ingreso reciente | Burger Truck Palermo |
| `baja.parrilla`, `baja.empanadas`, `baja.cerveceria` | Dados de baja: no pueden iniciar sesión | — |

El permiso Cajero se deriva del puesto `Cajero` con rol de cuenta `EMPLEADO`; no hace falta un cuarto rol almacenado. Las cuentas y claves son solo para pruebas.

### Otras cargas

- **`sql/datos-demostracion.sql`**: juego de datos reducido del Hito 2 (2 festivales, 2 unidades, 10 cuentas `*.demo`). Sirve para una base aparte; no conviene cargarlo en la misma base que el juego completo.
- **TestCargarBD**: alternativa de carga desde Java (`.\mvnw.cmd "-Dtest=TestCargarBD" test`). Usa la base configurada, tiene `@Commit` y está excluido de la suite común; no ejecutarlo sobre una base que no se quiera modificar.

## Casos de uso, roles y permisos

| Perfil | Funciones implementadas |
|---|---|
| Administrador | Ver festivales y sus unidades, ranking por recaudación y mayores cánones mediante `ReporteMayoresCanonDTO`. Conserva los controles existentes de festivales, costos y vínculos, y la gestión de una unidad seleccionada. |
| Responsable | Alta, modificación, baja lógica y reactivación de empleados propios; asignaciones y filtros; gestión del menú de su unidad; pedidos; recaudación, canon, **liquidación de haberes**, rentabilidad por período y plato estrella. |
| Personal de cocina | Información personal, puesto, unidad y festival vigente; historial de asignaciones; liquidaciones y recibos propios en PDF. |
| Cajero del staff | Funciones personales del empleado, pedidos de su unidad y cierre diario de caja. |

Todos los perfiles autenticados pueden acceder a Ajustes de mi cuenta y reemplazar su contraseña actual o temporal. El cambio solicita contraseña actual, nueva y confirmación; almacena BCrypt. Las operaciones POST conservan CSRF. Los puestos de cocina no reciben permisos de pedidos, caja ni gestión. Cada Responsable queda limitado a su unidad. El Administrador no utiliza un cierre de caja sin una cuenta Cajero.

### Personal y correo

La fecha de ingreso del alta se fija en el servidor con el día actual. El DNI del empleado y del Responsable acepta 7 u 8 dígitos, sin puntos ni letras; hay validación HTML y backend. Los errores se muestran en el formulario o panel. Las transacciones del registro se revierten ante un fallo y no dejan cuentas o unidades incompletas.

La baja es lógica. En **Gestión de empleados → Personal inactivo → Reactivar** se conserva la cuenta, contraseña, fecha de ingreso e historial. Las categorías de cocina se muestran con su nombre específico. Los nombres, turnos y temporadas admiten ñ y tildes.

El alta de empleados envía por correo una contraseña temporal e indica cómo reemplazarla. Si el envío falla, se revierte el alta. Se conserva la configuración SMTP que ya funciona en la instalación; las pruebas automáticas no entregan mensajes a destinatarios externos.

### Menú e historia económica

La relación de unidades y platos se mantiene. Al guardar un cambio, se crea una referencia propia solo si el plato es compartido o tiene ventas históricas. Las otras unidades y los ítems vendidos conservan el plato original. Un guardado sin cambios no crea registros; las modificaciones sucesivas de un plato exclusivo sin ventas reutilizan su ID.

Cada detalle vendido conserva precio y costo unitario; cada asignación conserva su liquidación. La tabla `canon_unidad_festival` conserva el canon acordado para cada vinculación. Los cambios posteriores de costos no recalculan esos importes históricos. No se puede desvincular una unidad con pedidos o asignaciones en el festival, ni mover las fechas de un festival con historial. El panel explica el motivo del rechazo.

Las fórmulas económicas se mantienen: canon según superficie, electricidad o descuento por montaje; sueldo hasta 15 días al 50%, de 16 a 30 al 100% y, para más de 30, `(división entera de días / 15 + 1) × 50%`, con los adicionales correspondientes. Los extremos de fechas se cuentan inclusivamente, como ya hacía el proyecto. La rentabilidad descuenta producción, haberes correspondientes al rango y canon proporcional; incluye el historial de empleados inactivos y la unidad de cada asignación.

### Liquidación de haberes (Responsable)

En el panel del Responsable, la sección **Liquidación de haberes** muestra, para el festival elegido en el filtro, un renglón por cada empleado asignado (incluidos los dados de baja que trabajaron en el evento) con:

- **Rol**: Cajero, Cocinero, Cocinero ayudante o Lavaplatos.
- **Período trabajado** y **días del evento** (extremos inclusive).
- **Sueldo base** del festival y **adicional del rol**: plus fijo por categoría de cocina o antigüedad del cajero (monto por año × años).
- **Porcentaje por días**: hasta 15 días 50%; de 16 a 30 días 100%; más de 30 días `(días / 15 + 1) × 50%`.
- **Total a liquidar** por empleado y **total de haberes del festival**.

El total es el importe liquidado al asignar al empleado (se conserva aunque después cambien los costos). El cálculo está en `ReporteService.liquidacionHaberes()` y devuelve `LiquidacionHaberDTO`.

Los importes predeterminados están centralizados en `Costo`. El sueldo base inicial de empleados y Responsables sigue siendo $100.000; la liquidación utiliza los costos configurados para el festival. La creación inicial de festivales y el formulario del Administrador usan esos mismos valores predeterminados, sin reemplazar costos ya guardados.

Plato Estrella es el plato presente en más **pedidos distintos** de la unidad y festival consultados. Cinco unidades del plato en un pedido cuentan como un pedido; varios ítems del mismo plato dentro de ese pedido también cuentan una sola vez. Ante un empate gana el plato con menor ID. Se conserva la estructura de `PlatoDTO`; su componente `cantidadVendida` representa aquí la cantidad de pedidos y la página muestra «pedidos».

Para registros anteriores sin valores históricos guardados se conserva una sola vez el valor disponible al iniciar la versión actualizada. No pueden reconstruirse costos o categorías antiguos que nunca se registraron.

### Caja

La fecha del pedido es siempre la del día (fecha y hora actuales, asignadas por el servidor). El formulario de alta solo ofrece los festivales **en curso hoy**; si no hay ninguno, se informa y no se permite cargar. El servidor vuelve a validar que la fecha del día esté dentro del festival. La consulta muestra los **pedidos del día** con su total, y permite elegir otra fecha anterior (no se aceptan fechas futuras). Solo se registran pedidos con platos del menú de la unidad autorizada. El cierre persiste un único total por unidad y día. Después del cierre no se aceptan nuevas ventas de esa unidad hasta el día siguiente, incluso desde administración. Las operaciones coordinan el acceso mediante bloqueo transaccional.

## Pruebas

```powershell
.\mvnw.cmd test
.\mvnw.cmd clean verify
```

La suite común usa H2 en memoria y no modifica MySQL. `TestCargarBD` está excluido y solo se ejecuta de forma expresa. Las pruebas nuevas comprueban platos compartidos, historial, validaciones de los ocho campos económicos y DNI, rollback y conservación de reportes. Se mantienen las pruebas previas de seguridad, recibos, sueldos, caja y contraseñas.

Verificación del Hito 3 (08/12/2026): **75 pruebas automatizadas, 0 fallos, 0 errores** (`.\mvnw.cmd test`, H2 en memoria). `Hito3Test` cubre la liquidación de haberes (rol, días, adicional y total), el panel del Responsable, el alta de pedidos solo con festivales en curso y la consulta por día, y la API REST: GET público en JSON, errores en JSON, 401 sin usuario, 403 sin permiso, POST con HTTP Basic y los 8 endpoints publicados en `/v3/api-docs`.

## Guion de defensa

1. Cargar `sql/datos-prueba-completos.sql` en la base oficial ese mismo día y mostrar las cuentas de prueba.
2. Como Administrador: elegir un festival, consultar sus unidades, ranking y mayores cánones. Intentar quitar una unidad con ventas y mostrar el aviso y las cifras conservadas.
3. Como Responsable: filtrar personal, dar de alta con fecha automática, modificar, dar de baja y reactivar. Mostrar la entrega del correo usando el SMTP configurado de la instalación.
4. Editar las Papas fritas, que comparten La Parrilla Rodante (`responsable.demo`) y Burger Truck (`resp.burger`), desde una de las unidades y consultar el menú de la otra: sus datos deben mantenerse.
5. Mostrar canon, recaudación, liquidaciones, plato estrella y rentabilidad del festival anterior. Modificar costos actuales y comprobar la conservación de los importes históricos.
6. Como Empleado: revisar puesto, asignaciones, sueldos y PDF. Reemplazar la clave temporal desde Ajustes.
7. Como Cajero: registrar un pedido, cerrar caja y mostrar el rechazo de una venta posterior. Probar también accesos denegados a gestión y administración. Hacerlo **después** de la demo de la API (paso 9) o con otra unidad (`cajero.burger`), porque con la caja cerrada el POST de pedidos de esa unidad se rechaza hasta el día siguiente.
8. Como Responsable: mostrar la **Liquidación de haberes** del festival (rol, días, adicional y total).
9. **API REST:** abrir Swagger, ejecutar el GET y el POST de cada integrante (ver [ApiRest](#apirest)).
