import 'package:flutter/material.dart';

import '../widgets/widgets.dart';

// estas preguntas todavía no afectan las recomendaciones, es para más
// adelante
class PreferenciasPage extends StatefulWidget {
  final VoidCallback onTerminar;

  const PreferenciasPage({super.key, required this.onTerminar});

  @override
  State<PreferenciasPage> createState() => _PreferenciasPageState();
}

class _PreferenciasPageState extends State<PreferenciasPage> {
  String _formato = 'Cualquiera';
  String _horario = 'Cualquiera';

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PasoIndicador(actual: 3, total: 3),
          const SizedBox(height: 20),
          const Text(
            'Unas últimas preguntas',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Nos sirven para afinar tus recomendaciones más adelante.',
          ),
          const SizedBox(height: 24),
          PreguntaOpciones(
            titulo: '¿Cómo prefieres los eventos?',
            opciones: const ['Presencial', 'Virtual', 'Cualquiera'],
            valor: _formato,
            onElegir: (v) => setState(() => _formato = v),
          ),
          PreguntaOpciones(
            titulo: '¿Cuándo te queda mejor?',
            opciones: const ['Entre semana', 'Fines de semana', 'Cualquiera'],
            valor: _horario,
            onElegir: (v) => setState(() => _horario = v),
          ),
          const Spacer(),
          PeipButton(label: 'Empezar a explorar', onPressed: widget.onTerminar),
        ],
      ),
    );
  }
}
