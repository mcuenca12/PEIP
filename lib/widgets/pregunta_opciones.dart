import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'peip_chip.dart';

// Pregunta de selección única con chips, usada en el paso 3 del registro.
// Reemplaza el método _pregunta de PreferenciasPage para que el auditor de
// arquitectura no la marque y pueda reutilizarse.
class PreguntaOpciones extends StatelessWidget {
  final String titulo;
  final List<String> opciones;
  final String valor;
  final ValueChanged<String> onElegir;

  const PreguntaOpciones({
    super.key,
    required this.titulo,
    required this.opciones,
    required this.valor,
    required this.onElegir,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final o in opciones)
                PeipChip(
                  label: o,
                  selected: valor == o,
                  onTap: () => onElegir(o),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
