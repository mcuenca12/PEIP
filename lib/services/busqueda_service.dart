import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/models.dart';

// Búsquedas recientes del usuario en sesión, las que aparecen debajo de la
// barra cuando no hay consulta escrita.
class BusquedaService {
  final _db = Supabase.instance.client;
  static const _tabla = 'busqueda_reciente';

  Future<List<BusquedaReciente>> listar() async {
    final filas = await _db
        .from(_tabla)
        .select()
        .order('fecha', ascending: false);
    return [for (final f in filas) BusquedaReciente.fromMap(f)];
  }

  // El índice único del Bloque A es sobre (id_usuario, lower(texto)): repetir
  // una búsqueda no agrega otra fila. Se borra la anterior y se vuelve a
  // insertar para que la fecha suba y quede de primera en la lista.
  Future<void> registrar(String texto) async {
    final idUsuario = _db.auth.currentUser!.id;
    await _db
        .from(_tabla)
        .delete()
        .eq('id_usuario', idUsuario)
        .ilike('texto', texto);
    await _db.from(_tabla).insert({'texto': texto, 'id_usuario': idUsuario});
  }

  Future<void> borrar(int idBusqueda) async {
    await _db.from(_tabla).delete().eq('id_busqueda', idBusqueda);
  }
}
