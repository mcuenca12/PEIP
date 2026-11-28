import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peip/pages/login_page.dart';

Widget _envolver(LoginPage page) => MaterialApp(home: Scaffold(body: page));

Future<void> _llenar(WidgetTester tester, String email, String pass) async {
  final campos = find.byType(TextField);
  await tester.enterText(campos.at(0), email);
  await tester.enterText(campos.at(1), pass);
}

// La pantalla de prueba mide 800x600 y el botón queda debajo del borde, así
// que primero se hace scroll hasta él.
Future<void> _tocar(WidgetTester tester, String texto) async {
  final boton = find.text(texto);
  await tester.ensureVisible(boton);
  await tester.pump();
  await tester.tap(boton);
}

void main() {
  testWidgets('los campos arrancan vacíos', (tester) async {
    await tester.pumpWidget(
      _envolver(LoginPage(onLogin: (_, _) async => null, onIrRegistro: () {})),
    );
    final campos = tester.widgetList<TextField>(find.byType(TextField));
    for (final campo in campos) {
      expect(campo.controller!.text, isEmpty);
    }
  });

  testWidgets('muestra el error que devuelve el inicio de sesión', (
    tester,
  ) async {
    await tester.pumpWidget(
      _envolver(
        LoginPage(
          onLogin: (_, _) async => 'Correo o contraseña incorrectos.',
          onIrRegistro: () {},
        ),
      ),
    );
    await _llenar(tester, 'ana.torres@icesi.edu.co', 'equivocada');
    await _tocar(tester, 'Iniciar sesión');
    await tester.pump();

    expect(find.text('Correo o contraseña incorrectos.'), findsOneWidget);
    // El correo escrito se conserva para volver a intentar.
    expect(find.text('ana.torres@icesi.edu.co'), findsOneWidget);
  });

  testWidgets('valida los campos antes de llamar al servicio', (tester) async {
    var llamadas = 0;
    await tester.pumpWidget(
      _envolver(
        LoginPage(
          onLogin: (_, _) async {
            llamadas++;
            return null;
          },
          onIrRegistro: () {},
        ),
      ),
    );
    await _llenar(tester, 'sin-arroba', '123456');
    await _tocar(tester, 'Iniciar sesión');
    await tester.pump();

    expect(find.text('Escribe un correo válido.'), findsOneWidget);
    expect(llamadas, 0);
  });

  testWidgets('mientras carga, el botón no admite un segundo toque', (
    tester,
  ) async {
    final respuesta = Completer<String?>();
    var llamadas = 0;
    await tester.pumpWidget(
      _envolver(
        LoginPage(
          onLogin: (_, _) {
            llamadas++;
            return respuesta.future;
          },
          onIrRegistro: () {},
        ),
      ),
    );
    await _llenar(tester, 'ana.torres@icesi.edu.co', '123456');
    await _tocar(tester, 'Iniciar sesión');
    await tester.pump();

    expect(find.text('Entrando…'), findsOneWidget);
    await _tocar(tester, 'Entrando…');
    await tester.pump();
    expect(llamadas, 1);

    respuesta.complete('Correo o contraseña incorrectos.');
    await tester.pump();
    expect(find.text('Iniciar sesión'), findsOneWidget);
  });
}
