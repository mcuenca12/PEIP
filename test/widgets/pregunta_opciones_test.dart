import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peip/widgets/pregunta_opciones.dart';

void main() {
  testWidgets('avisa la opción elegida', (tester) async {
    String? elegida;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PreguntaOpciones(
            titulo: '¿Cómo prefieres los eventos?',
            opciones: const ['Presencial', 'Virtual', 'Cualquiera'],
            valor: 'Cualquiera',
            onElegir: (v) => elegida = v,
          ),
        ),
      ),
    );
    expect(find.text('¿Cómo prefieres los eventos?'), findsOneWidget);
    await tester.tap(find.text('Virtual'));
    expect(elegida, 'Virtual');
  });
}
