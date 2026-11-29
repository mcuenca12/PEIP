import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/models.dart';
import '../model/vistas.dart';

// Lectura y escritura de eventos.
//
// Las listas no salen de la tabla sino de las funciones del Bloque A, que
// devuelven la vista v_evento: ya traen el precio mínimo, las etiquetas
// agregadas y la afinidad, y vienen ordenadas. Por eso la app no vuelve a
// ordenar ni a calcular afinidad.
//
// Las excepciones no se capturan: suben a MainScreen, que decide si muestra
// el estado de error.
class EventoService {
  final _db = Supabase.instance.client;

  static const _tablaEvento = 'evento';
  static const _tablaEntrada = 'tipo_entrada';
  static const _tablaEtiqueta = 'evento_etiqueta';

  // El organizador propio lo crea el trigger handle_new_user al registrarse.
  // Hace falta para crear eventos: la política de insert exige que el evento
  // quede a nombre del organizador de la cuenta.
  Future<int> miOrganizador() async {
    final fila = await _db
        .from('organizador')
        .select('id_organizador')
        .eq('id_usuario', _db.auth.currentUser!.id)
        .single();
    return fila['id_organizador'] as int;
  }

  // El filtro por categoría se aplica en memoria (MainScreen._porCategoria):
  // la app ya tiene los eventos cargados y cambiar de categoría no debe
  // disparar otra consulta.
  Future<List<EventoVista>> listar() async {
    final filas = await _db.rpc('recomendar_eventos');
    return _aVistas(filas);
  }

  // Búsqueda por significado dentro de Postgres. Devuelve cero filas cuando
  // la consulta no cubre ningún concepto; la pantalla decide qué mostrar.
  Future<List<EventoVista>> buscar(String consulta) async {
    final filas = await _db.rpc(
      'buscar_eventos',
      params: {'p_consulta': consulta},
    );
    return _aVistas(filas);
  }

  List<EventoVista> _aVistas(dynamic filas) => [
    for (final f in (filas as List).cast<Map<String, dynamic>>())
      (
        evento: Evento.fromMap(f),
        precioMinimo: (f['precio_minimo'] as int?) ?? 0,
        afinidad: (f['afinidad'] as num?)?.round(),
      ),
  ];

  Future<List<TipoEntrada>> entradas() async {
    final filas = await _db.from(_tablaEntrada).select().order('precio');
    return [for (final f in filas) TipoEntrada.fromMap(f)];
  }

  // Devuelve el id que asignó la base, que es el que necesitan las etiquetas
  // y las entradas.
  Future<int> crear(Evento evento, List<TipoEntrada> entradas) async {
    final fila = await _db
        .from(_tablaEvento)
        .insert({...evento.toMap(), 'id_organizador': await miOrganizador()})
        .select('id_evento')
        .single();
    final idEvento = fila['id_evento'] as int;
    await _guardarEtiquetas(idEvento, evento.idEtiquetas);
    await _insertarEntradas(idEvento, entradas);
    return idEvento;
  }

  Future<void> actualizar(Evento evento, List<TipoEntrada> entradas) async {
    final idEvento = evento.idEvento;
    await _db
        .from(_tablaEvento)
        .update(evento.toMap())
        .eq('id_evento', idEvento);
    await _db.from(_tablaEtiqueta).delete().eq('id_evento', idEvento);
    await _guardarEtiquetas(idEvento, evento.idEtiquetas);

    // Las entradas no se reemplazan en bloque: borrar una borra en cascada
    // las reservas que la usan. Solo se quitan las que el organizador sacó
    // del formulario.
    final conservadas = {for (final t in entradas) t.idEntrada};
    final actuales = await _db
        .from(_tablaEntrada)
        .select('id_entrada')
        .eq('id_evento', idEvento);
    for (final f in actuales) {
      final id = f['id_entrada'] as int;
      if (!conservadas.contains(id)) {
        await _db.from(_tablaEntrada).delete().eq('id_entrada', id);
      }
    }

    for (final t in entradas) {
      if (t.idEntrada == 0) continue;
      await _db
          .from(_tablaEntrada)
          .update(t.toMap())
          .eq('id_entrada', t.idEntrada);
    }
    await _insertarEntradas(
      idEvento,
      entradas.where((t) => t.idEntrada == 0).toList(),
    );
  }

  // Las entradas, las etiquetas y las reservas se van en cascada con el
  // evento, así que basta borrar la fila.
  Future<void> eliminar(int idEvento) async {
    await _db.from(_tablaEvento).delete().eq('id_evento', idEvento);
  }

  Future<void> _guardarEtiquetas(int idEvento, List<int> idEtiquetas) async {
    if (idEtiquetas.isEmpty) return;
    await _db.from(_tablaEtiqueta).insert([
      for (final id in idEtiquetas) {'id_evento': idEvento, 'id_etiqueta': id},
    ]);
  }

  Future<void> _insertarEntradas(
    int idEvento,
    List<TipoEntrada> entradas,
  ) async {
    if (entradas.isEmpty) return;
    await _db.from(_tablaEntrada).insert([
      for (final t in entradas) {...t.toMap(), 'id_evento': idEvento},
    ]);
  }
}
