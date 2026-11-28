import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:peip/main.dart';
import 'package:peip/model/mock_data.dart';
import 'package:peip/routes/app_routes.dart';

/// Recorrido completo, el mismo guion del video de docs/plan.md: entrar,
/// ver recomendados, buscar por significado, abrir un detalle, guardar,
/// reservar y ver el QR, crear un evento y verlo arriba, y apagar la
/// personalización desde Ajustes.
void main() {
  testWidgets('recorrido de punta a punta', (tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 3000));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    // El login real va contra Supabase Auth y se prueba aparte en
    // test/pages/login_page_test.dart. El recorrido arranca en el login y
    // entra directo con el usuario demo de los datos locales.
    await tester.pumpWidget(const PeipApp());
    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushReplacementNamed(
          AppRoutes.main,
          arguments: MockData.usuarios.first,
        );
    await tester.pumpAndSettle();

    // Ver los recomendados.
    expect(find.text('Recomendados para ti'), findsOneWidget);
    expect(find.textContaining('%'), findsWidgets);

    // Buscar "algo sobre liderazgo para mi equipo": el resultado no
    // contiene la palabra "liderazgo" en ningún título.
    await tester.enterText(
      find.byType(TextField).first,
      'algo sobre liderazgo para mi equipo',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('3 resultados'), findsOneWidget);
    // Ninguno de los tres resultados tiene "liderazgo" en el título: la
    // coincidencia es por significado (categoría/etiquetas), no literal.
    for (final titulo in [
      'Product Leadership Meetup',
      'Agile Leadership Workshop',
      'Coaching for Team Leads',
    ]) {
      expect(find.text(titulo), findsOneWidget);
      expect(titulo.toLowerCase().contains('liderazgo'), false);
    }

    // Abrir un detalle y guardarlo (este no viene guardado de entrada).
    await tester.tap(find.text('Agile Leadership Workshop').first);
    await tester.pumpAndSettle();
    expect(find.text('Detalle'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bookmark_border));
    await tester.pump();
    expect(find.byIcon(Icons.bookmark), findsOneWidget);

    // Elegir 2 entradas, confirmar el total y pagar (simulado) para ver
    // el ticket con el QR.
    await tester.tap(find.text('General Access'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.add_circle_outline));
    await tester.pump();
    expect(find.text('\$ 280.000'), findsOneWidget); // Total: 2 x $140.000
    await tester.tap(find.text('Ir a pagar'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Confirmar compra'), findsOneWidget);
    expect(
      find.text('\$ 280.000'),
      findsOneWidget,
    ); // mismo total en el resumen
    await tester.tap(find.widgetWithText(FilledButton, 'Confirmar compra'));
    await tester.pump(const Duration(milliseconds: 700)); // delay simulado
    await tester.pumpAndSettle();

    expect(find.text('Mi ticket'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('\$ 280.000'), findsOneWidget); // total pagado correcto

    // Volver (Ticket se empujó sobre Explorar), limpiar la búsqueda y
    // crear un evento, que debe aparecer arriba en la lista.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Charla de cierre del recorrido');
    await tester.enterText(campos.at(4), 'Auditorio Central'); // Lugar
    await tester.tap(find.text('Publicar'));
    await tester.pumpAndSettle();
    expect(find.text('Charla de cierre del recorrido'), findsOneWidget);

    // Ir a Ajustes y apagar la personalización.
    await tester.tap(find.text('Ajustes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Personalización activa'));
    await tester.pumpAndSettle();

    // Volver a Explorar y mostrar que cambió: sin porcentajes, por fecha.
    await tester.tap(find.text('Explorar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('%'), findsNothing);
  });
}
