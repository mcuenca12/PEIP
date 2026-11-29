# Estado Actual del Proyecto

## 1. Resumen Ejecutivo

- **Proyecto**: PEIP — módulo de búsqueda y recomendación de eventos de Peewah
- **Repositorio**: github.com/mcuenca12/PEIP (el proyecto Flutter está en la raíz)
- **Rama de trabajo**: `main`
- **Plataforma objetivo**: Flutter, móvil
- **Estado general**: la aplicación funciona contra Supabase. Los cuatro
  bloques de la entrega 4 están cerrados: base de datos y búsqueda,
  autenticación y sesión, persistencia y servicios, e imágenes de portada. No
  queda ningún dato simulado en el código.

---

## 2. Dependencias y Configuración

- **SDK**: Dart `^3.13.5`
- **Dependencias**: `cupertino_icons`, `qr_flutter` (generación del código QR
  del ticket), `supabase_flutter`
- **Análisis**: `flutter_lints` activo
- **Supabase**: `main.dart` llama a `Supabase.initialize` antes de `runApp`
  con `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`, leídas con
  `String.fromEnvironment` desde `env.json` (`--dart-define-from-file`).
  `env.json` está ignorado por git; `env.example.json` lleva solo los nombres.

---

## 3. Arquitectura

### Navegación

Nueve rutas registradas en `lib/routes/app_routes.dart`, conectadas con
`initialRoute` y `routes:` en `main.dart`:

`/` login · `/registro` · `/onboarding` · `/preferencias` · `/main` ·
`/evento` detalle · `/crear-evento` · `/pago` · `/ticket`

Las pantallas empujadas reciben sus datos y sus callbacks mediante objetos de
argumentos definidos en `lib/routes/route_args.dart` (`DetalleArgs`,
`PagoArgs`, `TicketArgs`, `CrearEventoArgs`), leídos con
`ModalRoute.of(context)!.settings.arguments`.

### Screen anfitriona

`lib/screens/main_screen.dart` es dueña de todo el estado de la aplicación:
eventos, tipos de entrada, reservas, guardados, búsquedas recientes y el
usuario en sesión. Usa `IndexedStack` más `NavigationBar` con cuatro destinos:
Explorar, Guardados, Tickets y Ajustes. Las Pages reciben datos por
constructor y reportan con callbacks.

### Jerarquía de capas

- `lib/screens/` (9 archivos): únicos con `Scaffold`, `AppBar` y navegación.
- `lib/pages/` (12 archivos): contenido del `body`, sin `Scaffold`. Ocho son
  `StatefulWidget` por estado efímero de formulario.
- `lib/widgets/` (24 archivos más el barrel): componentes reutilizables,
  correspondientes a la galería de la entrega 2 más los que hicieron falta en
  el código.
- `lib/services/` (8 archivos): la única capa que habla con Supabase. Ninguna
  pantalla consulta la base directamente.
- `lib/model/`: una clase por tabla del MER, con `fromMap`/`toMap` contra las
  columnas reales, y los records de vista en `vistas.dart`.
- `lib/theme/`: colores, tipografía, iconos y sombras del diseño.
- `lib/utils/`: formateo de fecha y precio, cálculo de afinidad y búsqueda por
  significado.

---

## 4. Origen de los Datos

El MER de la entrega 1 está versionado en `supabase/MER.pdf` y
`01_schema.sql` lo implementa. Se apartó de él en cinco puntos: el id de
usuario pasó a `uuid` por `auth.users`; `email` y `contrasena_hash` salieron
de la tabla porque viven en Auth; `organizador` ganó `id_usuario`; `evento`
ganó `imagen_path`; y se agregaron `evento.busqueda` y la tabla `sinonimo`
como infraestructura de búsqueda. El README las explica una por una.

Toda la información viene de Supabase a través de `lib/services/`. No hay
datos en memoria: `mock_data.dart` y `utils/busqueda.dart` se eliminaron.

Los ocho servicios son `AuthService` y `PerfilService` (sesión y perfil),
`CatalogoService` (ciudades, categorías, etiquetas, organizadores, series),
`EventoService` (listar, buscar, crear, editar, eliminar), `GuardadoService`,
`ReservaService`, `BusquedaService` e `ImagenService` (Storage).

Tres decisiones gobiernan esta capa:

- **Los listados no salen de la tabla `evento` sino de las funciones
  `recomendar_eventos` y `buscar_eventos`**, que devuelven la vista
  `v_evento`. Esa vista ya trae las etiquetas agregadas, el precio mínimo y la
  afinidad del usuario en sesión, y las funciones ordenan por relevancia,
  afinidad y fecha. La aplicación no vuelve a ordenar ni a calcular afinidad.
- **Ninguna consulta filtra por usuario.** Las políticas de acceso por fila ya
  restringen a `auth.uid() = id_usuario`; repetir el filtro en Dart duplicaría
  la regla en dos lugares.
- **La pantalla solo cambia cuando la base confirma.** Se descartaron las
  actualizaciones optimistas: mostrar una reserva que no existe es peor que
  esperar la respuesta. Ante un fallo se avisa con `ScaffoldMessenger` y las
  listas quedan intactas.

Las escrituras que mueven algo calculado por la base —crear, editar o eliminar
un evento, cambiar los intereses, apagar la personalización— recargan todo.
Las que son una sola fila —guardar, cancelar una reserva, borrar una
búsqueda— parchan la lista local.

---

## 5. Lo que Cambia en la Entrega 4

La arquitectura de navegación, componentes y gestión de estado se conserva. Lo
que cambia es de dónde salen los datos.

- **Base de datos y búsqueda** (Santiago Laverde): esquema, políticas de
  acceso por fila, datos semilla, y la búsqueda de texto completo con índice
  dentro de Postgres.
- **Autenticación** (Alejandro Arango): registro, inicio y cierre de sesión,
  perfil ligado a la cuenta y sesión persistente.
- **Servicios e integración** (Mateo Cuenca): capa `lib/services/`,
  reemplazo de `MockData` en `MainScreen`, y estados de carga y error.
- **Almacenamiento de imágenes** (Jacobo Sandoval): bucket, carga desde el
  formulario de evento y visualización en tarjetas y detalle.

Cada integrante escribe la especificación, el plan y las tareas de su propio
bloque antes de escribir código.

### Avance

Los cuatro bloques están cerrados y mergeados en `main`.

- **Base de datos y búsqueda** (Santiago Laverde): `supabase/01_schema.sql`,
  `02_policies.sql` y `03_seed.sql`. 15 tablas, 12 índices, 27 políticas, 11
  funciones y la vista `v_evento`. Búsqueda de texto completo con `tsvector`,
  índice GIN, `unaccent` y tabla `sinonimo`; `afinidad()` calcula la
  coincidencia dentro de la base.
- **Autenticación y sesión** (Alejandro Arango): cliente de Supabase en
  `main.dart`, `AuthService` y `PerfilService`, login, registro, intereses del
  onboarding, cierre de sesión y guardia de sesión al abrir la aplicación.
- **Persistencia y servicios** (Mateo Cuenca): los once modelos con
  `fromMap`/`toMap`, los cinco servicios de datos, `LoadingState` y
  `ErrorState`, la carga y las escrituras en `MainScreen`, y el retiro de los
  datos simulados.
- **Imágenes de portada** (Jacobo Sandoval): `supabase/04_storage.sql` con el
  bucket `portadas` y su política, `ImagenService`, el widget `ImagenEvento`
  con bloque de color como respaldo, y la subida con `image_picker`. En la base
  solo se guarda la ruta, en `evento.imagen_path`.

### Decisiones resueltas

- El identificador de usuario es `uuid` y no entero, porque `usuario` referencia
  `auth.users (id)`. Era la decisión abierta del plan de persistencia.
- Los catálogos (ciudad, categoría, etiqueta, organizador, serie) se leen y no
  se escriben desde el cliente, así que sus modelos no llevan `toMap`.
- Las pantallas que se abren desde `MainScreen` reciben los datos de
  referencia por argumentos de ruta, ya resueltos; las que viven antes del
  login (registro y onboarding) cargan su propio catálogo. La política
  `ciudad_select` permite `anon`, que es lo que hace posible llenar el selector
  de ciudades del registro sin sesión.
- Los tipos de entrada no se reemplazan en bloque al editar un evento:
  `reserva.id_entrada` tiene `on delete cascade`, así que borrarlos borraría
  las reservas. `EventoService.actualizar` solo quita los que el organizador
  sacó del formulario.
- El `codigo_qr` lo genera la base con el valor por defecto de la columna, de
  modo que `ReservaService.crear` lee la fila de vuelta.

---

## 6. Deuda Conocida

- **Las etiquetas inferidas no se infieren.** `usuario_etiqueta.peso` solo lo
  escribe `03_seed.sql`: no hay trigger ni servicio que lo actualice con el
  comportamiento del usuario. La afinidad funciona, pero no aprende, y la
  pantalla de perfil muestra como inferidas unas etiquetas que están
  sembradas. Es el hueco más visible entre lo que promete el RF-03 y lo que
  hace el código.
- **`afinidad()` usa tres entradas, no cuatro.** La visión menciona los
  eventos guardados entre los insumos de la afinidad; la función solo mira
  intereses declarados, pesos de etiquetas y ciudad.
- **`periodicidad` se guarda y nunca se lee.** No hay pantalla para crear o
  elegir una serie: `id_serie` solo se hereda al copiar una edición anterior.
- `main_screen.dart` llegó a 622 líneas. Es por diseño —concentra el estado y
  no tiene métodos `_build`— pero ya es el doble del siguiente archivo.
- Quedan cinco métodos `Widget _...` privados en `pago_page`, `ticket_page`,
  `explorar_page` (dos) y `peip_badge`. Los dos de `explorar_page` son listas
  de eventos y probablemente sean un solo widget.
- **`_cargarTodo()` hace siete consultas en secuencia.** Se pueden lanzar en
  paralelo con `Future.wait`; se dejó secuencial porque el manejo de error es
  un solo `try`.
- **No hay prueba de integración.** El recorrido de punta a punta se retiró al
  quitar los datos simulados: cada paso depende de Supabase y probarlo entero
  exigiría un servidor de prueba. Queda cubierto por pruebas de pantalla y de
  widget, más la verificación manual del guion del video.
- `Usuario` conserva `email`, que no existe en la tabla `usuario`: se llena con
  el correo de la sesión.
