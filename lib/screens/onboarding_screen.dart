import 'package:flutter/material.dart';

import '../model/models.dart';
import '../pages/onboarding_page.dart';
import '../routes/app_routes.dart';
import '../services/catalogo_service.dart';
import '../services/perfil_service.dart';
import '../utils/mensajes_auth.dart';
import '../widgets/widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  List<Categoria> _categorias = [];
  bool _cargando = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _cargarCategorias();
  }

  Future<void> _cargarCategorias() async {
    setState(() {
      _cargando = true;
      _error = false;
    });
    try {
      final catalogo = await CatalogoService().cargar();
      if (!mounted) return;
      setState(() {
        _categorias = catalogo.categorias;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = true;
      });
    }
  }

  // Con "Saltar" llega un conjunto vacío y no se escribe nada: el perfil
  // queda sin intereses (RN-05 de SPEC-002).
  Future<String?> _guardar(Usuario usuario, Set<int> intereses) async {
    try {
      if (intereses.isNotEmpty) {
        await PerfilService().guardarIntereses(usuario.idUsuario, intereses);
      }
      if (!mounted) return null;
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
        child: _cargando
            ? const LoadingState()
            : _error
            ? ErrorState(
                mensaje: 'No pudimos cargar las áreas de interés.',
                onReintentar: _cargarCategorias,
              )
            : OnboardingPage(
                categorias: _categorias,
                onTerminar: (intereses) => _guardar(usuario, intereses),
              ),
      ),
    );
  }
}
