# Lecciones Aprendidas

Decisiones y hallazgos que conviene no volver a discutir desde cero.

## Entrega 3

- **El `Scaffold` va en la Screen, nunca en la Page.** La primera versión del
  prototipo tenía `Scaffold` en las once Pages y una sola Screen de 560
  líneas. Se reestructuró porque genera doble sombreado, superposición de
  barras de navegación y fallos en el cálculo del `SafeArea`.
- **Los argumentos de ruta pueden llevar callbacks.** Es lo que permite que
  una pantalla empujada modifique datos sin volverse dueña de ellos.
- **Los porcentajes de afinidad se mantienen entre 63 y 84.** La similitud
  coseno sobre embeddings reales rara vez supera 0.85; un 98 por ciento se
  lee como inventado.
- **Los datos del prototipo son de eventos académicos y profesionales.** Una
  versión anterior usaba eventos culturales y contradecía el documento de
  contexto.

## Entrega 4

- **Las skills de `.agents/` vienen del repo del curso y nombran el proyecto
  del profesor.** Hay que adaptarlas antes de usarlas o generan
  especificaciones sobre otra aplicación.
- **El identificador de usuario es un uuid, no un entero.** La tabla `usuario`
  referencia `auth.users (id)`: la identidad la crea Supabase Auth y la
  aplicación no puede inventar ids secuenciales. Afecta a `Usuario`,
  `Reserva`, `BusquedaReciente` y `EventoGuardado`.
- **Las columnas de la base van en snake_case y los campos de Dart en
  camelCase.** La traducción se hace a mano en `fromMap`/`toMap`, y las
  pruebas de `test/model/` existen para que un nombre mal escrito falle en el
  momento de la prueba y no en la demostración.
- **Si la base lo calcula, el cliente no lo repite.** La afinidad, el orden de
  los listados, el precio mínimo, el código QR y las cascadas de borrado se
  resolvieron en SQL. Cada vez que el cliente volvía a calcularlo aparecía una
  segunda versión de la regla que tarde o temprano se desincroniza.
- **Borrar un tipo de entrada borra sus reservas.** Lo define
  `reserva.id_entrada ... on delete cascade`. Cualquier "borro todo y vuelvo a
  insertar" al editar un evento le quita los tickets a quien ya reservó.
- **La seguridad por fila reemplaza el filtro por usuario, no lo acompaña.**
  Con las políticas puestas, un `select()` sin `where` ya devuelve solo las
  filas propias.
