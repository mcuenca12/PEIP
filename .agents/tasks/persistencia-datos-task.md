# [TASK-003] Tareas de Persistencia

## Metadatos
- ID: TASK-003
- Plan asociado: [PLAN-003](../plans/persistencia-datos-plan.md)
- Spec asociada: [SPEC-003](../specs/persistencia-datos-spec.md)
- Fecha: 2026-11-17
- Estado general: NOT_STARTED

## Resumen de Progreso
- [x] Tarea 1: Widgets de carga y error
- [x] Tarea 2: Conversión de modelos desde y hacia mapas
- [x] Tarea 3: Servicios de catálogo y eventos
- [x] Tarea 4: Servicios de guardados, reservas y búsquedas
- [x] Tarea 5: Carga inicial en MainScreen
- [x] Tarea 6: Escrituras contra los servicios
- [x] Tarea 7: Retiro de MockData y ajuste de pruebas
- [x] Tarea 8: Cierre y documentación

La Tarea 1 no depende de nadie y puede hacerse de inmediato. De la Tarea 2 en
adelante hace falta el esquema de `supabase/01_schema.sql` y el cliente de
Supabase inicializado en `main.dart`, que son de otros bloques.

Un commit por tarea.

---

### - [x] Tarea 1: Widgets de carga y error
- Dependencias previas: ninguna
- Archivos involucrados:
  - `lib/widgets/loading_state.dart` (crear)
  - `lib/widgets/error_state.dart` (crear)
  - `lib/widgets/widgets.dart` (modificar)
  - `test/widgets/loading_state_test.dart` (crear)
  - `test/widgets/error_state_test.dart` (crear)
- Acciones:
  - [x] 1. Crear `LoadingState` como `StatelessWidget` con constructor `const`,
        siguiendo la estructura de `EmptyState`.
  - [x] 2. Crear `ErrorState` con mensaje y callback `onReintentar`, usando
        `PeipButton` para el botón.
  - [x] 3. Exportar ambos en `widgets.dart`.
  - [x] 4. Escribir los dos widget tests: que se vea el mensaje, y que tocar
        "Reintentar" dispare el callback.
- Verificación:
  - [x] `flutter test test/widgets/` en verde (cubre los escenarios "Carga
        inicial" y "Error al cargar, con reintento").
  - [x] `flutter analyze` sin problemas.

---

### - [x] Tarea 2: Conversión de modelos
- Dependencias previas: `supabase/01_schema.sql` disponible; decisión sobre el
  tipo del identificador de usuario confirmada
- Archivos involucrados:
  - `lib/model/models.dart` (modificar)
- Acciones:
  - [x] 1. Confirmar nombres de tablas y columnas contra el esquema.
  - [x] 2. Agregar `fromMap` y `toMap` a las once clases, con `DateTime.parse`
        para las fechas y `toIso8601String` de vuelta.
  - [x] 3. Omitir el identificador en `toMap` cuando la fila es nueva.
- Verificación:
  - [x] `flutter analyze` sin problemas.
  - [x] Ida y vuelta comprobada: `Evento.fromMap(e.toMap())` conserva los
        campos.

---

### - [x] Tarea 3: Servicios de catálogo y eventos
- Dependencias previas: Tarea 2; `supabase_flutter` agregado y cliente
  inicializado en `main.dart`
- Archivos involucrados:
  - `lib/services/catalogo_service.dart` (crear)
  - `lib/services/evento_service.dart` (crear)
- Acciones:
  - [x] 1. Crear `CatalogoService.cargar()` que devuelva categorías, ciudades,
        etiquetas, organizadores y series.
  - [x] 2. Crear `EventoService` con `listar`, `crear`, `actualizar` y
        `eliminar`, trayendo los tipos de entrada junto al evento.
  - [x] 3. No capturar excepciones: dejarlas subir a `MainScreen`.
- Verificación:
  - [x] `flutter analyze` sin problemas.
  - [x] Manual: `listar()` devuelve los eventos del seed.

---

### - [x] Tarea 4: Servicios de guardados, reservas y búsquedas
- Dependencias previas: Tarea 2 (puede ir en paralelo con la Tarea 3)
- Archivos involucrados:
  - `lib/services/guardado_service.dart` (crear)
  - `lib/services/reserva_service.dart` (crear)
  - `lib/services/busqueda_service.dart` (crear)
- Acciones:
  - [x] 1. `GuardadoService` con `listar`, `guardar` y `quitar`.
  - [x] 2. `ReservaService` con `listar`, `crear` y `cancelar`.
  - [x] 3. `BusquedaService` con `listar`, `registrar` y `borrar`.
- Verificación:
  - [x] `flutter analyze` sin problemas.
  - [x] Manual: cada servicio devuelve solo las filas del usuario en sesión.

---

### - [x] Tarea 5: Carga inicial en MainScreen
- Dependencias previas: Tareas 1, 3 y 4
- Archivos involucrados:
  - `lib/screens/main_screen.dart` (modificar)
- Acciones:
  - [x] 1. Agregar los campos `_cargando` y `_error`, y el método
        `_cargarTodo()`.
  - [x] 2. Llamar a `_cargarTodo()` cuando se resuelve el usuario.
  - [x] 3. Mostrar `LoadingState`, `ErrorState` o el `IndexedStack` según el
        estado; el botón de reintento vuelve a llamar a `_cargarTodo()`.
  - [x] 4. Las Pages no se modifican.
- Verificación:
  - [x] `flutter analyze` sin problemas.
  - [x] Manual con `flutter run`: al entrar se ve el indicador y luego el
        contenido; sin conexión se ve el error y "Reintentar" funciona.

---

### - [x] Tarea 6: Escrituras contra los servicios
- Dependencias previas: Tarea 5
- Archivos involucrados:
  - `lib/screens/main_screen.dart` (modificar)
- Acciones:
  - [x] 1. Convertir en `Future<void>` los métodos que guardan, reservan,
        cancelan, publican, editan y eliminan.
  - [x] 2. Aplicar `setState` solo tras la confirmación del servicio.
  - [x] 3. Ante un fallo, avisar con `ScaffoldMessenger` y no modificar las
        listas.
- Verificación:
  - [x] `flutter analyze` sin problemas.
  - [x] Manual: guardar un evento, reservar, publicar y eliminar; cerrar y
        reabrir la aplicación y comprobar que todo persiste (cubre los
        escenarios de persistencia y el de eliminación en cascada).
  - [x] Manual sin conexión: una operación que falla deja la pantalla igual.

---

### - [x] Tarea 7: Retiro de MockData y ajuste de pruebas
- Dependencias previas: Tarea 6
- Archivos involucrados:
  - `lib/model/mock_data.dart` (eliminar)
  - `lib/screens/main_screen.dart` (modificar)
  - `test/widget_test.dart` (modificar)
- Acciones:
  - [x] 1. Eliminar el archivo y sus importaciones.
  - [x] 2. Reducir el test de recorrido a comprobar que la pantalla de login
        se construye.
- Verificación:
  - [x] `grep -rn "MockData" lib` sin resultados.
  - [x] `flutter analyze` y `flutter test` en verde.

---

### - [x] Tarea 8: Cierre y documentación
- Dependencias previas: Tareas 1 a 7
- Archivos involucrados:
  - `.agents/memory/project_state.md` (modificar)
  - `.agents/memory/epics.md` (modificar)
  - `README.md` (modificar)
- Acciones:
  - [x] 1. Marcar HU-06 y HU-07 como completadas en `epics.md`.
  - [x] 2. Actualizar `project_state.md` con la capa de servicios.
  - [x] 3. Documentar en el README las variables de entorno y cómo ejecutar.
- Verificación:
  - [x] `dart format --set-exit-if-changed lib test` sin cambios.
  - [x] `flutter analyze` y `flutter test` en verde.
  - [x] Auditoría con `project-architecture-auditor` sin hallazgos.
