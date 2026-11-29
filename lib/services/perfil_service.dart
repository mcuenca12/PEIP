import 'package:supabase_flutter/supabase_flutter.dart';

import '../model/models.dart';

// Perfil del usuario autenticado: su fila de usuario, sus intereses y los
// pesos de etiquetas que alimentan la afinidad. Las políticas del Bloque A
// solo dejan leer y escribir las filas donde auth.uid() = id_usuario, así que
// estos métodos fallan si se piden datos de otra cuenta.
class PerfilService {
  final _db = Supabase.instance.client;

  static const _tablaUsuario = 'usuario';
  static const _tablaIntereses = 'usuario_interes';
  static const _tablaEtiquetas = 'usuario_etiqueta';

  Future<Usuario> cargar(String idUsuario, {String email = ''}) async {
    final fila = await _db
        .from(_tablaUsuario)
        .select()
        .eq('id_usuario', idUsuario)
        .single();
    final intereses = await _db
        .from(_tablaIntereses)
        .select('id_categoria')
        .eq('id_usuario', idUsuario);
    final etiquetas = await _db
        .from(_tablaEtiquetas)
        .select('id_etiqueta, peso')
        .eq('id_usuario', idUsuario);

    return Usuario.fromMap(
      fila,
      email: email,
      intereses: {for (final r in intereses) r['id_categoria'] as int},
      pesosEtiquetas: {
        for (final r in etiquetas)
          r['id_etiqueta'] as int: (r['peso'] as num).toDouble(),
      },
    );
  }

  // Las tres columnas que Usuario.toMap devuelve son las de la tabla: nombre,
  // ciudad y si la personalización está activa.
  Future<void> actualizar(Usuario usuario) async {
    await _db
        .from(_tablaUsuario)
        .update(usuario.toMap())
        .eq('id_usuario', usuario.idUsuario);
  }

  // Reemplaza los intereses: borra los anteriores e inserta la selección
  // nueva. Con un conjunto vacío el usuario queda sin intereses.
  Future<void> guardarIntereses(String idUsuario, Set<int> idCategorias) async {
    await _db.from(_tablaIntereses).delete().eq('id_usuario', idUsuario);
    if (idCategorias.isEmpty) return;
    await _db.from(_tablaIntereses).insert([
      for (final id in idCategorias)
        {'id_usuario': idUsuario, 'id_categoria': id},
    ]);
  }
}
