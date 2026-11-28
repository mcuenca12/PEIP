import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peip/model/mock_data.dart';
import 'package:peip/pages/onboarding_page.dart';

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
          categorias: MockData.categorias,
          onTerminar: (intereses) async {
            recibidos = intereses;
            return null;
          },
        ),
      ),
    );

    for (final c in MockData.categorias.take(2)) {
      await tester.tap(find.text(c.nombre));
    }
    await tester.pump();
    expect(_continuar(tester).onPressed, isNull);

    await tester.tap(find.text(MockData.categorias[2].nombre));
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
          categorias: MockData.categorias,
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
          categorias: MockData.categorias,
          onTerminar: (_) async => 'Algo salió mal. Inténtalo de nuevo.',
        ),
      ),
    );
    await tester.tap(find.text('Saltar'));
    await tester.pump();
    expect(find.text('Algo salió mal. Inténtalo de nuevo.'), findsOneWidget);
  });
}
