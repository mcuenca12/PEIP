import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/models.dart';

// Eventos guardados del usuario en sesión. La política evento_guardado_all
// solo deja ver y tocar las filas donde auth.uid() = id_usuario, así que no
// hace falta filtrar por usuario en las consultas.
class GuardadoService {
  final _db = Supabase.instance.client;
  static const _tabla = 'evento_guardado';

  String get _idUsuario => _db.auth.currentUser!.id;

  Future<List<EventoGuardado>> listar() async {
    final filas = await _db
        .from(_tabla)
        .select()
        .order('fecha_guardado', ascending: false);
    return [for (final f in filas) EventoGuardado.fromMap(f)];
  }

  // La llave primaria es (id_usuario, id_evento), así que guardar dos veces
  // el mismo evento chocaría: upsert lo deja idempotente.
  Future<void> guardar(int idEvento) async {
    await _db.from(_tabla).upsert({
      'id_usuario': _idUsuario,
      'id_evento': idEvento,
    });
  }

  Future<void> quitar(int idEvento) async {
    await _db
        .from(_tabla)
        .delete()
        .eq('id_usuario', _idUsuario)
        .eq('id_evento', idEvento);
  }
}
