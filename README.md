# PEIP

Módulo de búsqueda y recomendación de eventos para Peewah, del curso Seminario
en Ingeniería de Software (Icesi, 2026-2).

El prototipo navegable en Flutter se entregó en la entrega 3 con datos
simulados en memoria. La entrega 4 conserva la navegación, los componentes y
el manejo de estado, y cambia de dónde salen los datos: ahora todo pasa por
Supabase —base de datos, autenticación, búsqueda de texto completo e
imágenes— y en el código no queda ningún dato simulado.

## Cómo correrlo

```
flutter pub get
flutter run --dart-define-from-file=env.json
```

La aplicación se conecta a Supabase al arrancar, así que necesita `env.json`
(ver la sección siguiente). Sin ese archivo, `Supabase.initialize` falla
porque la URL y la llave llegan vacías.

## Variables de entorno

La URL y la llave pública del proyecto no van en el código. Se leen con
`String.fromEnvironment` y entran por archivo:

```
cp env.example.json env.json      # y se llenan los dos valores
flutter run --dart-define-from-file=env.json
```

`env.json` está en `.gitignore`. Lo que se entrega es `env.example.json`, con
las llaves presentes y los valores vacíos, para que se sepa qué hace falta sin
publicar nada.

## Cuentas y sesión

El login, el registro y el cierre de sesión van contra Supabase Auth. La
contraseña vive en `auth.users`; las tablas de PEIP no la guardan.

- **Crear una cuenta:** desde "¿No tienes cuenta? Regístrate". El trigger
  `handle_new_user` crea el perfil y el organizador con el nombre y la ciudad
  del formulario.
- **Cuenta demo:** Ana Torres (`ana.torres@icesi.edu.co`). Se crea a mano en
  Authentication → Users y luego se corre el bloque final de
  `supabase/03_seed.sql`, que le carga intereses y eventos. La contraseña la
  define quien la crea; no se escribe en el repositorio.
- **Confirmación de correo:** debe estar desactivada en Authentication →
  Sign In / Providers → Email. Si está activa, el registro no abre sesión y el
  onboarding no puede guardar los intereses.
- **Sesión persistente:** al abrir la app con una sesión guardada se entra
  directo a la pantalla principal.

## Cómo está organizado

```
lib/
  main.dart     MaterialApp(initialRoute, routes) + tema
  routes/       AppRoutes y los argumentos de cada ruta
  model/        una clase por tabla del MER, con su serialización
  services/     la única capa que habla con Supabase
  theme/        colores, tipografía e iconos de categoría
  screens/      Scaffold + AppBar, una por ruta
  pages/        el contenido de cada pantalla, sin Scaffold
  widgets/      componentes reutilizables de la galería
  utils/        formateo de fecha y precio, y mensajes de error de Auth
supabase/       esquema, políticas, datos semilla y Storage, en SQL,
                más el MER del que salen (MER.pdf)
.agents/        especificaciones, planes y tareas por bloque de trabajo
test/           pruebas de serialización, de pantallas y de widgets
```

Nueve rutas, nueve Screens, doce Pages, veinticuatro widgets y ocho
servicios. Las Screens son las únicas que llevan `Scaffold` y `AppBar`;
`MainScreen` es dueña del estado de la aplicación y las Pages reportan hacia
arriba con callbacks. Ninguna pantalla consulta Supabase directamente: todo
pasa por `lib/services/`.

Dos componentes de la galería de Figma no tienen widget propio porque los
resuelve Flutter: la barra superior es el `AppBar` de cada Screen, y la
inferior es el `NavigationBar` de `MainScreen`. En cambio `SectionHeader`,
`EmptyState`, `InfoRow`, `ReservaCard`, `PeipSearchBar`, `LoadingState` y
`ErrorState` hicieron falta en el código y no estaban en la galería.

## El modelo de datos

`supabase/MER.pdf` es el modelo entidad-relación diseñado en la entrega 1, y
`01_schema.sql` lo implementa. Cada entidad del MER tiene su tabla, y cada
tabla su clase en `lib/model/models.dart` con los mismos campos en camelCase.

Cinco diferencias entre el MER y el esquema real, todas por decisiones que
aparecieron al implementar:

- `usuario.id_usuario` pasó de entero a `uuid`, porque referencia
  `auth.users (id)`: la identidad la crea Supabase Auth.
- `usuario.email` y `usuario.contrasena_hash` **no existen** en la tabla.
  Viven en `auth.users`, que administra Supabase, y la aplicación nunca
  guarda contraseñas.
- `organizador` ganó `id_usuario`, para ligar un organizador a la cuenta que
  lo creó. Queda nulo en los organizadores institucionales del seed.
- `evento` ganó `imagen_path`, que no estaba en el MER porque entonces no
  había almacenamiento de archivos.
- Se agregaron la columna `evento.busqueda` de tipo `tsvector` y la tabla
  `sinonimo`. Son infraestructura de búsqueda, no entidades del dominio.

El MER se modeló con tipos de Oracle, así que los `NUMBER` y `VARCHAR2` se
corresponden con `integer` y `varchar`, y los `CHAR(1)` de bandera con
`boolean`.

## Sobre la búsqueda y la afinidad

La búsqueda por significado la resuelve Postgres, no la aplicación. La consulta
se normaliza con `peip_tsquery`, que quita las palabras vacías y traduce los
conceptos con la tabla `sinonimo`, y se compara contra una columna `tsvector`
generada con índice GIN. Tiene dos niveles: primero pide eventos que cubran
todos los conceptos de la consulta y, si no hay ninguno, acepta los que cubran
alguno. Si tampoco hay, la aplicación muestra los tres eventos más cercanos y
avisa que la coincidencia no es exacta.

La afinidad la calcula la función `afinidad()`: intereses declarados, pesos de
las etiquetas del usuario y coincidencia de ciudad, normalizados a la franja
63-84%. `recomendar_eventos` devuelve los listados ya ordenados por afinidad y
fecha, y con la personalización apagada la afinidad llega nula y el orden
queda solo por fecha.

No hay modelo entrenado ni embeddings: es búsqueda de texto completo con
diccionario de sinónimos, más un puntaje de reglas. La búsqueda vectorial está
planteada como trabajo futuro (RX-03). Todo esto vive en
`supabase/01_schema.sql`.

## Imágenes de portada

Las imágenes de los eventos viven en Supabase Storage, en el bucket público
`portadas`, y en la tabla `evento` solo se guarda su ruta (`imagen_path`). El
bucket y su política se crean con `supabase/04_storage.sql`, que se ejecuta
después de los otros tres scripts. Solo un usuario con sesión puede subir, y
solo dentro de la carpeta con su uuid. Si un evento no tiene imagen o no
carga, se ve el bloque de color de siempre.

## Pruebas

```
flutter analyze
flutter test
```

`test/model/` cubre la traducción entre las columnas de la base y los campos
de los modelos, que es donde un nombre de columna mal escrito se detecta sin
tener que abrir la aplicación. `test/pages/` cubre el comportamiento de login,
registro y onboarding, y `test/widgets/` los componentes. `test/widget_test.dart`
comprueba el arranque.

El recorrido completo de punta a punta ya no se prueba de forma automática: al
dejar de haber datos simulados, cada paso depende de Supabase y probarlo
exigiría un servidor de prueba, que está fuera del alcance de la entrega. Ese
recorrido se verifica a mano, con el mismo guion del video.
