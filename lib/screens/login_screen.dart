import 'package:flutter/material.dart';

import '../pages/login_page.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/perfil_service.dart';
import '../utils/mensajes_auth.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  // Los servicios se crean aquí y no en build, para que construir la pantalla
  // no exija Supabase inicializado (los widget tests no lo tienen).
  Future<String?> _intentarLogin(
    BuildContext context,
    String email,
    String password,
  ) async {
    try {
      final auth = AuthService();
      await auth.iniciarSesion(email, password);
      final usuario = await PerfilService().cargar(
        auth.idUsuarioActual!,
        email: auth.emailActual ?? '',
      );
      if (!context.mounted) return null;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.main,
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
      body: SafeArea(
        child: LoginPage(
          onLogin: (email, password) =>
              _intentarLogin(context, email, password),
          onIrRegistro: () => Navigator.pushNamed(context, AppRoutes.registro),
        ),
      ),
    );
  }
}
