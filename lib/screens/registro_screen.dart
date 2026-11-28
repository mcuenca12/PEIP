import 'package:flutter/material.dart';

import '../model/mock_data.dart';
import '../pages/registro_page.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/perfil_service.dart';
import '../utils/mensajes_auth.dart';

class RegistroScreen extends StatelessWidget {
  const RegistroScreen({super.key});

  Future<String?> _intentarRegistro(
    BuildContext context,
    String nombre,
    String email,
    String pass,
    int idCiudad,
  ) async {
    if (nombre.trim().isEmpty || !email.contains('@')) {
      return 'Escribe un nombre y un correo válido.';
    }
    if (pass.length < 6) return mensajeContrasenaCorta;
    try {
      final auth = AuthService();
      await auth.registrar(
        nombre: nombre,
        email: email,
        password: pass,
        idCiudad: idCiudad,
      );
      // El trigger handle_new_user ya creó la fila de usuario con el nombre y
      // la ciudad; se lee de la base para seguir con el perfil real.
      final usuario = await PerfilService().cargar(
        auth.idUsuarioActual!,
        email: auth.emailActual ?? '',
      );
      if (!context.mounted) return null;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.onboarding,
        arguments: usuario,
      );
      return null;
    } catch (e) {
      return mensajeAuth(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: RegistroPage(
          // Mismos ids que la tabla ciudad del seed. Se reemplaza por
          // CatalogoService cuando el Bloque C lo suba.
          ciudades: MockData.ciudades,
          onRegistro: (nombre, email, pass, idCiudad) =>
              _intentarRegistro(context, nombre, email, pass, idCiudad),
        ),
      ),
    );
  }
}
