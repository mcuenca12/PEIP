import 'package:supabase_flutter/supabase_flutter.dart';

// Mensajes de SPEC-002. El de credenciales no dice si falló el correo o la
// contraseña, para no revelar qué cuentas existen (RN-08).
const mensajeCredenciales = 'Correo o contraseña incorrectos.';
const mensajeCorreoRegistrado = 'Ese correo ya está registrado.';
const mensajeContrasenaCorta =
    'La contraseña debe tener al menos 6 caracteres.';
const mensajeCorreoInvalido = 'Escribe un correo válido.';
const mensajeCorreoSinConfirmar =
    'Revisa tu correo para confirmar la cuenta antes de entrar.';
const mensajeDemasiadosIntentos =
    'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
const mensajeSinConexion =
    'No pudimos conectarnos. Revisa tu conexión e inténtalo de nuevo.';
const mensajeGenerico = 'Algo salió mal. Inténtalo de nuevo.';

// Traduce un error del servicio de autenticación a un mensaje para el
// usuario, sin códigos técnicos. Los códigos son los de Supabase Auth:
// https://supabase.com/docs/guides/auth/debugging/error-codes
String mensajeAuth(Object error) {
  // Supabase envuelve en esta excepción los fallos de red, antes de que
  // llegue una respuesta del servidor.
  if (error is AuthRetryableFetchException) return mensajeSinConexion;
  if (error is! AuthException) return mensajeGenerico;
  return switch (error.code) {
    'invalid_credentials' => mensajeCredenciales,
    'user_already_exists' || 'email_exists' => mensajeCorreoRegistrado,
    'weak_password' => mensajeContrasenaCorta,
    'email_address_invalid' => mensajeCorreoInvalido,
    'email_not_confirmed' => mensajeCorreoSinConfirmar,
    'over_request_rate_limit' ||
    'over_email_send_rate_limit' => mensajeDemasiadosIntentos,
    _ => mensajeGenerico,
  };
}
