# Guía de defensa — Hito 3 (API REST con Swagger)

Pasos para preparar la base oficial con los datos de prueba y mostrar en Swagger el GET y el POST de cada integrante.

## 1. Preparar la base oficial (`epicentro_gourmet_spring`)

El archivo **`sql/datos-prueba-completos.sql`** carga un juego de datos completo:

- **6 festivales:**
  - 3 terminados (Invierno Criollo, Primavera y Verano);
  - 2 en curso: *Fin de Año*, de 10 días antes a 10 días después de la carga, y *Noche de Food Trucks*, de 3 días antes a 3 días después;
  - 1 futuro (Sabores de Buenos Aires).
- **8 unidades de venta:** 4 food trucks y 4 puestos desarmables.
- **48 empleados:** responsables, cajeros, cocineros, ayudantes y lavaplatos. Incluye 3 dados de baja y 1 que ingresó hace 4 días.
- **38 platos**, con menús por unidad. Algunos platos son compartidos.
- **Sueldos liquidados y cánones**, calculados con la misma fórmula que la aplicación.
- **Unos 1.900 pedidos** con su detalle y **cierres de caja** de todos los días anteriores. La caja de hoy queda abierta y hay pedidos de hoy.

Los festivales en curso se calculan con la fecha de la carga. Por eso conviene **cargar la base el mismo día de la defensa**, o como máximo unos días antes.

### Pasos

1. Verificar que el `.env` apunte a la base oficial:

   ```properties
   DB_URL=jdbc:mysql://localhost:3306/epicentro_gourmet_spring?createDatabaseIfNotExist=true
   ```

2. **Si la base ya tiene datos de otro día**, borrarla para empezar de cero. Esto elimina todo lo que tenga. En MySQL Workbench:

   ```sql
   DROP DATABASE epicentro_gourmet_spring;
   ```

3. Iniciar la aplicación. Crea la base, las tablas, los roles y los 3 festivales iniciales:

   ```powershell
   .\mvnw.cmd spring-boot:run
   ```

   Esperar hasta que la aplicación termine de arrancar: el log muestra `Started EpicentroGourmetApplication` y unos segundos después las líneas de `SpringDoc`. **No cargar el script mientras la aplicación está arrancando.** Se puede dejar corriendo.

4. Cargar los datos de prueba. Hay dos opciones:

   - **MySQL Workbench:** *File → Open SQL Script* → `sql/datos-prueba-completos.sql`. Hacer doble clic en el esquema `epicentro_gourmet_spring` para dejarlo en negrita y ejecutar todo con el rayo.
   - **Consola (PowerShell, desde la carpeta del proyecto):**

     ```powershell
     & "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p --default-character-set=utf8mb4 epicentro_gourmet_spring -e "source sql/datos-prueba-completos.sql"
     ```

   Al terminar, muestra `Datos de prueba cargados. Contraseña de todas las cuentas: DemoHito2!` y una tabla con los totales:

   | festivales | unidades | empleados | platos | asignaciones | pedidos | detalles | cierres |
   |---|---|---|---|---|---|---|---|
   | 6 | 8 | 48 | 38 | 158 | 1922 | 3851 | 376 |

   Si se ejecuta dos veces, la segunda no hace cambios.

5. Abrir <http://localhost:8080/swagger-ui.html>. La aplicación web está en <http://localhost:8080>.

### IDs de la base recién cargada

| Festival | ID | Estado |
|---|---|---|
| Festival de la Primavera | 1 | terminado |
| Festival del Verano | 2 | terminado |
| Festival Sabores de Buenos Aires | 3 | futuro |
| Festival de Invierno Criollo | 4 | terminado (36 días) |
| **Festival Epicentro Fin de Año** | **5** | **en curso** |
| Noche de Food Trucks | 6 | en curso |

| Unidad | ID | Código | Festival en curso |
|---|---|---|---|
| **La Parrilla Rodante** | **1** | `FT00000001` | 5 |
| Burger Truck Palermo | 2 | `FT00000002` | 5 |
| Taco Loco | 3 | `FT00000003` | 6 |
| Dulce Ruta | 4 | `FT00000004` | 6 |
| Empanadas del Norte | 5 | `PD00000001` | 5 |
| Pastas de la Nonna | 6 | `PD00000002` | 5 |
| Sushi Garden | 7 | `PD00000003` | 5 |
| Cervecería Artesanal Sur | 8 | `PD00000004` | 6 |

Menú de La Parrilla Rodante:

| Plato | ID |
|---|---|
| Choripán | 1 |
| Bondiola braseada en pan | 2 |
| Vacío al pan | 3 |
| Provoleta | 4 |
| Papas fritas | 5 |
| Gaseosa 500 ml | 6 |
| Agua mineral 500 ml | 7 |

Si algún ID no coincide, consultarlo primero con los GET.

### Usuarios (contraseña `DemoHito2!` para todos)

| Usuario | Rol | Unidad |
|---|---|---|
| `admin.demo` | Administrador | — |
| `responsable.demo` | Responsable | La Parrilla Rodante (1) |
| `cajero.demo` | Cajera (turno mañana) | La Parrilla Rodante (1) |
| `cocinero.demo`, `ayudante.demo`, `lavaplatos.demo` | Personal de cocina | La Parrilla Rodante (1) |
| `resp.burger`, `resp.taco`, `resp.dulce`, `resp.empanadas`, `resp.pastas`, `resp.sushi`, `resp.cerveceria` | Responsables | Cada unidad |
| `cajero.<unidad>` (por ejemplo `cajero.burger`), `cocinero.<unidad>`, `ayudante.<unidad>`, `lavaplatos.<unidad>` | Personal | Cada unidad |
| `nuevo.burger` | Cajera que ingresó hace 4 días | Burger Truck Palermo (2) |
| `baja.parrilla`, `baja.empanadas`, `baja.cerveceria` | Dados de baja: no pueden iniciar sesión | — |

**Cómo iniciar sesión en Swagger:** botón **Authorize** (el candado, arriba a la derecha) → usuario y contraseña → *Authorize* → *Close*. Para cambiar de usuario: **Authorize → Logout** y entrar con el otro.

## 2. Orden recomendado de la demostración

Las demostraciones están encadenadas: el festival que crea Lucas lo usa Iván, y el plato que crea Nicolás lo vende Candela. En cada endpoint: *Try it out* → completar → *Execute*.

### Lucas Radino Nieva — `FestivalRestController`

**GET `/api/festivales/buscar`** (público)

| nombre | temporada | desde | hasta |
|---|---|---|---|
| `Festival` | `Verano` | `2026-01-01` | `2027-12-31` |

Devuelve el Festival del Verano (2) y el de Fin de Año (5).

**POST `/api/festivales`** (Authorize con `admin.demo`)

```json
{
  "nombre": "Festival Defensa Hito 3",
  "temporada": "Verano",
  "fechaInicio": "2027-01-10",
  "fechaFin": "2027-01-20",
  "costoPorSuperficie": 500,
  "costoPorMontaje": 10,
  "plusElectricidad": 2000,
  "sueldoBase": 100000,
  "montoAnioAntiguedad": 5000,
  "plusCocinero": 150000,
  "plusCocineroAyudante": 100000,
  "plusLavaplatos": 50000
}
```

Responde **201** con el festival creado. **Anotar el `id`** (en la base recién cargada es **7**).

Para mostrar validaciones:
- con `"fechaFin": "2027-01-01"`, anterior al inicio, responde **400** con el motivo;
- sin iniciar sesión responde **401**;
- con `cajero.demo` responde **403**.

### Iván Kersevan — `UnidadVentaRestController`

**GET `/api/unidades/buscar`** (público)

| nombre | codigo | festivalId |
|---|---|---|
| `a` | `FT` | `5` |

Devuelve los food trucks del festival en curso: La Parrilla Rodante (1) y Burger Truck Palermo (2).

**POST `/api/unidades/vincular`** (Authorize con `admin.demo`)

| festivalId | unidadId |
|---|---|
| `7` (el festival que creó Lucas) | `1` |

Responde **200** con "La unidad quedó vinculada al festival". Para comprobarlo, repetir el GET con `festivalId = 7`. Con un id inexistente, por ejemplo `festivalId = 999`, responde **400**.

### Nicolás Basalo — `PlatoRestController`

**GET `/api/platos/buscar`** (público)

| unidadId | nombre | precioMin | precioMax |
|---|---|---|---|
| `1` | `a` | `5000` | `10000` |

Devuelve Bondiola, Vacío y Provoleta de La Parrilla Rodante.

**POST `/api/platos`** (Authorize con `responsable.demo`)

```json
{ "unidadId": 1, "nombre": "Choripan Defensa", "precioVenta": 6000, "costoProduccion": 2500 }
```

Responde **201**. **Anotar el `id`** (en la base recién cargada es **39**).

Para mostrar la seguridad: el mismo JSON con `"unidadId": 2` responde **403**, porque `responsable.demo` no es responsable de Burger Truck.

### Candela Fernández — `PedidoRestController`

**POST `/api/pedidos`** (Authorize con `cajero.demo`)

```json
{ "festivalId": 5, "unidadVentaId": 1, "plato1Id": 39, "cantidad1": 2, "plato2Id": 1, "cantidad2": 1 }
```

Usa el plato que creó Nicolás (39) y el Choripán (1). Responde **201** con la fecha y hora actuales.

Para mostrar la validación de la fecha: con `"festivalId": 2`, el Festival del Verano que ya terminó, responde **400** con "Solo se pueden cargar pedidos durante las fechas del festival".

**GET `/api/pedidos/buscar`** (público), con la fecha de hoy:

| festivalId | unidadId | desde | hasta |
|---|---|---|---|
| `5` | `1` | `AAAA-MM-DDT00:00:00` (hoy) | `AAAA-MM-DDT23:59:59` (hoy) |

Muestra los pedidos de hoy que cargó el script y el que se acaba de crear.

## 3. Correcciones del Hito 2 (si los profesores las piden)

- **Liquidación de haberes:**
  - Iniciar sesión en la web como `responsable.demo` → Panel → elegir un festival → tarjeta **Liquidación de haberes**. Muestra por empleado el rol, los días del evento, el sueldo base, el adicional, el porcentaje por días y el total, y al final el total del festival.
  - Festivales para mostrar casos distintos:
    - *Invierno Criollo* (4) con `resp.burger`: 36 días, factor 150 %, y el lavaplatos asignado solo 15 días (factor 50 %).
    - *Verano* (2): aparece el cajero dado de baja, marcado "(baja)".
    - *Fin de Año* (5) con `resp.burger`: la cajera nueva cobra solo los días desde su ingreso.
- **Pedidos del día:** iniciar sesión como `cajero.demo` → Pedidos.
  - Solo ofrece los festivales en curso hoy y lista los pedidos del día con su total.
  - Se puede consultar un día anterior. Una fecha futura se rechaza.
- **Reportes del administrador:** `admin.demo` → Panel → elegir el festival 4 o el 2 para ver la recaudación, el ranking, los mayores cánones y el plato estrella.
- **Variables de entorno:** mostrar que `application.properties` usa `${DB_PASSWORD}`, `${MAIL_PASSWORD}`, etc. Los valores reales están en `.env`, que Git ignora, y en el repositorio solo está `.env.example`.

## 4. Problemas frecuentes

| Problema | Solución |
|---|---|
| POST pedido responde 400: "La caja de esta unidad ya fue cerrada hoy" | Ya se cerró hoy la caja de la unidad 1 desde la web. Hacer la demo de la API **antes** de cerrar la caja, o usar `cajero.burger` con `"unidadVentaId": 2` y el plato `8` (Hamburguesa clásica). |
| POST pedido responde 400 por la fecha | El festival 5 ya no está en curso porque la base se cargó hace más de 10 días. Borrar la base y cargarla de nuevo (pasos 2 a 4). |
| La app no arranca: "Query did not return a unique result" | El script se ejecutó mientras la aplicación arrancaba y quedó un rol duplicado. Borrar la base y repetir los pasos 2 a 4, esperando a que la app termine de arrancar. |
| Responde 401 en un POST | Falta el **Authorize**, o la contraseña es incorrecta (`DemoHito2!`). |
| Responde 403 | El usuario no tiene el rol que pide ese endpoint (ver la tabla de usuarios). |
| `Access denied for user 'root'` al iniciar | Revisar `DB_PASSWORD` en el `.env`. |
| El puerto 8080 está ocupado | Ya hay otra instancia corriendo: detenerla primero. |
