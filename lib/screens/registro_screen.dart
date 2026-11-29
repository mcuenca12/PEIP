import 'package:flutter/material.dart';

import '../model/models.dart';
import '../pages/registro_page.dart';
import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/catalogo_service.dart';
import '../services/perfil_service.dart';
import '../utils/mensajes_auth.dart';
import '../widgets/widgets.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  List<Ciudad> _ciudades = [];
  bool _cargando = true;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    _cargarCiudades();
  }

  // La política de ciudad deja leer sin sesión, que es justo lo que hace falta
  // aquí: el formulario pide la ciudad antes de que la cuenta exista.
  Future<void> _cargarCiudades() async {
    setState(() {
      _cargando = true;
      _error = false;
    });
    try {
      final catalogo = await CatalogoService().cargar();
      if (!mounted) return;
      setState(() {
        _ciudades = catalogo.ciudades;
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

  Future<String?> _intentarRegistro(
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
      if (!mounted) return null;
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
        child: _cargando
            ? const LoadingState()
            : _error
            ? ErrorState(
                mensaje: 'No pudimos cargar las ciudades.',
                onReintentar: _cargarCiudades,
              )
            : RegistroPage(
                ciudades: _ciudades,
                onRegistro: _intentarRegistro,
              ),
      ),
    );
  }
}
