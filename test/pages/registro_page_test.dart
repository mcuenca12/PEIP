import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peip/model/models.dart';
import 'package:peip/pages/registro_page.dart';

const _ciudades = [Ciudad(1, 'Bogotá'), Ciudad(3, 'Cali')];

Widget _envolver(RegistroPage page) => MaterialApp(home: Scaffold(body: page));

Future<void> _llenar(WidgetTester tester, String pass) async {
  final campos = find.byType(TextField);
  await tester.enterText(campos.at(0), 'Carla');
  await tester.enterText(campos.at(1), 'carla@correo.com');
  await tester.enterText(campos.at(2), pass);
}

// La pantalla de prueba mide 800x600: se hace scroll hasta el botón.
Future<void> _tocar(WidgetTester tester, String texto) async {
  final boton = find.text(texto);
  await tester.ensureVisible(boton);
  await tester.pump();
  await tester.tap(boton);
}

void main() {
  testWidgets('muestra el mensaje de correo repetido', (tester) async {
    await tester.pumpWidget(
      _envolver(
        RegistroPage(
          ciudades: _ciudades,
          onRegistro: (_, _, _, _) async => 'Ese correo ya está registrado.',
        ),
      ),
    );
    await _llenar(tester, '123456');
    await _tocar(tester, 'Registrarme');
    await tester.pump();

    expect(find.text('Ese correo ya está registrado.'), findsOneWidget);
    expect(find.text('carla@correo.com'), findsOneWidget);
  });

  testWidgets('envía la ciudad elegida y no admite un segundo toque', (
    tester,
  ) async {
    final respuesta = Completer<String?>();
    var llamadas = 0;
    int? ciudadEnviada;
    await tester.pumpWidget(
      _envolver(
        RegistroPage(
          ciudades: _ciudades,
          onRegistro: (_, _, _, idCiudad) {
            llamadas++;
            ciudadEnviada = idCiudad;
            return respuesta.future;
          },
        ),
      ),
    );
    await _llenar(tester, '123456');
    await _tocar(tester, 'Registrarme');
    await tester.pump();

    expect(find.text('Creando cuenta…'), findsOneWidget);
    await _tocar(tester, 'Creando cuenta…');
    await tester.pump();
    expect(llamadas, 1);
    expect(ciudadEnviada, 1);

    respuesta.complete('La contraseña debe tener al menos 6 caracteres.');
    await tester.pump();
    expect(
      find.text('La contraseña debe tener al menos 6 caracteres.'),
      findsOneWidget,
    );
  });
}
