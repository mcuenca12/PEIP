import 'package:supabase_flutter/supabase_flutter.dart';

// Registro, inicio y cierre de sesión contra Supabase Auth.
//
// La contraseña vive en auth.users y PEIP nunca la guarda (RN-01 de
// SPEC-002). El perfil y el organizador los crea el trigger handle_new_user
// a partir de los metadatos del registro, así que aquí no se inserta nada en
// la tabla usuario. Las excepciones suben sin capturar: la Screen decide qué
// mensaje mostrar con mensajeAuth.
class AuthService {
  final _db = Supabase.instance.client;

  Future<void> iniciarSesion(String email, String password) async {
    await _db.auth.signInWithPassword(email: email.trim(), password: password);
  }

  Future<void> registrar({
    required String nombre,
    required String email,
    required String password,
    required int idCiudad,
  }) async {
    final respuesta = await _db.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'nombre': nombre.trim(), 'id_ciudad': idCiudad},
    );
    // Con "Confirm email" activo, Supabase crea la cuenta pero no abre
    // sesión, y sin sesión el onboarding no puede guardar intereses (RLS).
    if (respuesta.session == null) {
      throw const AuthException(
        'La cuenta quedó pendiente de confirmar el correo',
        code: 'email_not_confirmed',
      );
    }
  }

  // signOut borra primero la sesión del dispositivo y después avisa al
  // servidor, así que aunque falle la red el usuario queda fuera.
  Future<void> cerrarSesion() async {
    await _db.auth.signOut();
  }

  // Consultan la sesión guardada en el dispositivo, sin ir a la red.
  bool get haySesion => _db.auth.currentSession != null;

  String? get idUsuarioActual => _db.auth.currentUser?.id;

  String? get emailActual => _db.auth.currentUser?.email;
}
