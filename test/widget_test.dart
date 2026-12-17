import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viajamx/main.dart';
import 'package:viajamx/state/app_state.dart';

void main() {
  testWidgets('Formulario inicial valida correo y contraseña', (tester) async {
    final app = AppState()..ready = true;
    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: app, child: const ViajaMXApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('¡Qué gusto verte!'), findsOneWidget);
    await tester.ensureVisible(
      find.widgetWithText(FilledButton, 'Iniciar sesión'),
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('Escribe un correo válido.'), findsOneWidget);
    expect(find.text('Usa al menos 6 caracteres.'), findsOneWidget);
  });
}
