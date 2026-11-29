import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peip/model/models.dart';
import 'package:peip/pages/onboarding_page.dart';

// Fijas aquí: la prueba es de la Page, no de lo que haya en la base.
const _categorias = [
  Categoria(1, 'Liderazgo', 'leadership', '#5454E9'),
  Categoria(2, 'Datos', 'data', '#2563EB'),
  Categoria(3, 'Agilidad', 'agile', '#059669'),
  Categoria(4, 'Innovación', 'innovation', '#D97706'),
];

Widget _envolver(OnboardingPage page) =>
    MaterialApp(home: Scaffold(body: page));

FilledButton _continuar(WidgetTester tester) => tester.widget<FilledButton>(
  find.ancestor(
    of: find.text('Continuar'),
    matching: find.byType(FilledButton),
  ),
);

void main() {
  testWidgets('Continuar se habilita con tres intereses', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Set<int>? recibidos;
    await tester.pumpWidget(
      _envolver(
        OnboardingPage(
          categorias: _categorias,
          onTerminar: (intereses) async {
            recibidos = intereses;
            return null;
          },
        ),
      ),
    );

    for (final c in _categorias.take(2)) {
      await tester.tap(find.text(c.nombre));
    }
    await tester.pump();
    expect(_continuar(tester).onPressed, isNull);

    await tester.tap(find.text(_categorias[2].nombre));
    await tester.pump();
    expect(_continuar(tester).onPressed, isNotNull);

    await tester.tap(find.text('Continuar'));
    await tester.pump();
    expect(recibidos, hasLength(3));
  });

  testWidgets('Saltar entrega un conjunto vacío', (tester) async {
    Set<int>? recibidos;
    await tester.pumpWidget(
      _envolver(
        OnboardingPage(
          categorias: _categorias,
          onTerminar: (intereses) async {
            recibidos = intereses;
            return null;
          },
        ),
      ),
    );
    await tester.tap(find.text('Saltar'));
    await tester.pump();
    expect(recibidos, isEmpty);
  });

  testWidgets('si no se pudo guardar, muestra el error', (tester) async {
    await tester.pumpWidget(
      _envolver(
        OnboardingPage(
          categorias: _categorias,
          onTerminar: (_) async => 'Algo salió mal. Inténtalo de nuevo.',
        ),
      ),
    );
    await tester.tap(find.text('Saltar'));
    await tester.pump();
    expect(find.text('Algo salió mal. Inténtalo de nuevo.'), findsOneWidget);
  });
}
