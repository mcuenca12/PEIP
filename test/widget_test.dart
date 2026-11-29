import 'package:flutter_test/flutter_test.dart';

import 'package:peip/main.dart';

/// El recorrido de punta a punta desapareció con los datos simulados: ahora
/// cada pantalla depende de Supabase y probarlo entero exigiría un servidor
/// de prueba, que está fuera del alcance de la entrega. Lo que queda es la
/// comprobación de arranque; el comportamiento de cada pantalla se prueba
/// por separado en test/pages/ y test/widgets/.
void main() {
  testWidgets('la aplicación arranca en el login', (tester) async {
    await tester.pumpWidget(const PeipApp());
    expect(find.text('Bienvenido de nuevo'), findsOneWidget);
  });
}
