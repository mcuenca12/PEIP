import 'package:flutter_test/flutter_test.dart';
import 'package:peip/utils/mensajes_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('mensajeAuth', () {
    test('credenciales incorrectas no dice cuál de los dos falló', () {
      const error = AuthApiException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      );
      expect(mensajeAuth(error), mensajeCredenciales);
    });

    test('correo ya registrado, con cualquiera de sus dos códigos', () {
      const yaExiste = AuthApiException(
        'User already registered',
        statusCode: '422',
        code: 'user_already_exists',
      );
      const correoExiste = AuthApiException(
        'Email address already exists',
        statusCode: '422',
        code: 'email_exists',
      );
      expect(mensajeAuth(yaExiste), mensajeCorreoRegistrado);
      expect(mensajeAuth(correoExiste), mensajeCorreoRegistrado);
    });

    test('contraseña débil', () {
      final error = AuthWeakPasswordException(
        message: 'Password should be at least 6 characters',
        statusCode: '422',
        reasons: const ['length'],
      );
      expect(mensajeAuth(error), mensajeContrasenaCorta);
    });

    test('correo sin confirmar', () {
      const error = AuthException(
        'Email not confirmed',
        code: 'email_not_confirmed',
      );
      expect(mensajeAuth(error), mensajeCorreoSinConfirmar);
    });

    test('sin conexión', () {
      final error = AuthRetryableFetchException(
        message: 'ClientException: Failed to fetch',
      );
      expect(mensajeAuth(error), mensajeSinConexion);
    });

    test('un error desconocido no muestra detalles técnicos', () {
      const deAuth = AuthApiException(
        'Unexpected failure',
        statusCode: '500',
        code: 'unexpected_failure',
      );
      expect(mensajeAuth(deAuth), mensajeGenerico);
      expect(mensajeAuth(Exception('fallo interno')), mensajeGenerico);
    });
  });
}
