import 'package:flutter/material.dart';

import '../model/models.dart';
import '../theme/app_colors.dart';
import '../widgets/widgets.dart';

class OnboardingPage extends StatefulWidget {
  final List<Categoria> categorias;
  // Devuelve null si los intereses quedaron guardados, o el mensaje de
  // error. Con "Saltar" recibe un conjunto vacío.
  final Future<String?> Function(Set<int> intereses) onTerminar;

  const OnboardingPage({
    super.key,
    required this.categorias,
    required this.onTerminar,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _minimo = 3;
  final Set<int> _seleccion = {};
  bool _cargando = false;
  String? _error;

  Future<void> _terminar(Set<int> intereses) async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    final error = await widget.onTerminar(intereses);
    // Si se guardó, la Screen ya navegó al paso 3.
    if (!mounted) return;
    setState(() {
      _cargando = false;
      _error = error;
    });
  }

  void _toggle(int id) => setState(() {
    if (!_seleccion.add(id)) _seleccion.remove(id);
  });

  @override
  Widget build(BuildContext context) {
    final listo = _seleccion.length >= _minimo;
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PasoIndicador(actual: 2, total: 3),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '¿Qué te mueve?',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Elige al menos tres intereses. PEIP aprende de ellos '
                      'para recomendarte mejor.',
                    ),
                  ],
                ),
              ),
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: _cargando ? null : () => _terminar(const {}),
                child: const Text('Saltar'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                for (final c in widget.categorias)
                  InterestTile(
                    categoria: c,
                    selected: _seleccion.contains(c.idCategoria),
                    onTap: () => _toggle(c.idCategoria),
                  ),
              ],
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: AppColors.danger)),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_seleccion.length} seleccionadas',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
              const SizedBox(width: 12),
              PeipButton(
                label: _cargando ? 'Guardando…' : 'Continuar',
                expand: false,
                // Se envía una copia: la selección se conserva si falla.
                onPressed: listo && !_cargando
                    ? () => _terminar({..._seleccion})
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
