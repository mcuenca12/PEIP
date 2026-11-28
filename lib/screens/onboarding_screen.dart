import 'package:flutter/material.dart';

import '../model/mock_data.dart';
import '../model/models.dart';
import '../pages/onboarding_page.dart';
import '../routes/app_routes.dart';
import '../services/perfil_service.dart';
import '../utils/mensajes_auth.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  // Con "Saltar" llega un conjunto vacío y no se escribe nada: el perfil
  // queda sin intereses (RN-05 de SPEC-002).
  Future<String?> _guardar(
    BuildContext context,
    Usuario usuario,
    Set<int> intereses,
  ) async {
    try {
      if (intereses.isNotEmpty) {
        await PerfilService().guardarIntereses(usuario.idUsuario, intereses);
      }
      if (!context.mounted) return null;
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.preferencias,
        arguments: usuario.copyWith(intereses: intereses),
      );
      return null;
    } catch (e) {
      return mensajeAuth(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final usuario = ModalRoute.of(context)!.settings.arguments as Usuario;
    return Scaffold(
      body: SafeArea(
        child: OnboardingPage(
          // Mismos ids que la tabla categoria del seed. Se reemplaza por
          // CatalogoService cuando el Bloque C lo suba.
          categorias: MockData.categorias,
          onTerminar: (intereses) => _guardar(context, usuario, intereses),
        ),
      ),
    );
  }
}
