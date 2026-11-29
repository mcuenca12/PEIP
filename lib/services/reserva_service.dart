import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/models.dart';

// Reservas del usuario en sesión. Se crean y se cancelan, nunca se editan:
// el Bloque A no definió política de update sobre reserva.
class ReservaService {
  final _db = Supabase.instance.client;
  static const _tabla = 'reserva';

  Future<List<Reserva>> listar() async {
    final filas = await _db
        .from(_tabla)
        .select()
        .order('fecha_reserva', ascending: false);
    return [for (final f in filas) Reserva.fromMap(f)];
  }

  // Devuelve la reserva ya guardada porque el código QR lo genera la base
  // con el valor por defecto de la columna: sin leerlo de vuelta, la pantalla
  // del ticket no tendría qué mostrar.
  Future<Reserva> crear({required int idEntrada, required int cantidad}) async {
    final fila = await _db
        .from(_tabla)
        .insert({
          'id_usuario': _db.auth.currentUser!.id,
          'id_entrada': idEntrada,
          'cantidad': cantidad,
        })
        .select()
        .single();
    return Reserva.fromMap(fila);
  }

  Future<void> cancelar(int idReserva) async {
    await _db.from(_tabla).delete().eq('id_reserva', idReserva);
  }
}
