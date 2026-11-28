import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../widgets/widgets.dart';

class LoginPage extends StatefulWidget {
  // Devuelve null si entró, o el mensaje de error para mostrar debajo de los
  // campos. Es asíncrono porque la Screen valida contra Supabase Auth.
  final Future<String?> Function(String email, String password) onLogin;
  final VoidCallback onIrRegistro;

  const LoginPage({
    super.key,
    required this.onLogin,
    required this.onIrRegistro,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Los campos arrancan vacíos: el formulario no trae credenciales de ninguna
  // cuenta (RN-09 de SPEC-002).
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _error;
  bool _cargando = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  String? _validar() {
    final correo = _email.text.trim();
    if (correo.isEmpty || !correo.contains('@')) {
      return 'Escribe un correo válido.';
    }
    if (_pass.text.isEmpty) return 'Escribe tu contraseña.';
    return null;
  }

  Future<void> _submit() async {
    final invalido = _validar();
    if (invalido != null) {
      setState(() => _error = invalido);
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    final error = await widget.onLogin(_email.text, _pass.text);
    // Si entró, la Screen ya navegó y esta Page dejó de existir.
    if (!mounted) return;
    setState(() {
      _cargando = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Hero(),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bienvenido de nuevo',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Entra a tu cuenta de PEIP para continuar.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                PeipFormField(
                  label: 'Correo',
                  child: PeipTextField(
                    hint: 'tu@correo.com',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
                const SizedBox(height: 14),
                PeipFormField(
                  label: 'Contraseña',
                  child: PeipTextField(controller: _pass, obscure: true),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _error!,
                    style: const TextStyle(color: AppColors.danger),
                  ),
                ],
                const SizedBox(height: 20),
                PeipButton(
                  label: _cargando ? 'Entrando…' : 'Iniciar sesión',
                  onPressed: _cargando ? null : _submit,
                ),
                const SizedBox(height: 8),
                Center(
                  child: PeipButton(
                    label: '¿No tienes cuenta? Regístrate',
                    kind: PeipButtonKind.ghost,
                    expand: false,
                    onPressed: widget.onIrRegistro,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// quitamos lo de iniciar con Google, no tenemos nube
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
      color: AppColors.brand600,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'PEIP',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Encuentra el evento\nque resuelve lo que necesitas',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Congresos, talleres y charlas — por significado, no por palabra exacta.',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          const SizedBox(height: 18),
          const _Bullet('Busca por lo que necesitas, no por etiquetas'),
          const _Bullet('Mejora mientras más lo usas'),
          const _Bullet('Los eventos nuevos se ven de una'),
        ],
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  final String texto;
  const _Bullet(this.texto);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(color: Colors.white.withValues(alpha: 0.92)),
            ),
          ),
        ],
      ),
    );
  }
}
