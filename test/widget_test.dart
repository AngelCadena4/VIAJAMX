import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:viajamx/main.dart';
import 'package:viajamx/models/models.dart';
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

  testWidgets('Navegación y favoritos en un teléfono', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final app = _MemoryAppState();
    await tester.pumpWidget(
        ChangeNotifierProvider.value(value: app, child: const ViajaMXApp()));
    await tester.pumpAndSettle();
    expect(find.text('Destinos destacados'), findsOneWidget);
    await tester.tap(find.text('Explorar').last);
    await tester.pumpAndSettle();
    expect(find.text('Explora México'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'cancun');
    await tester.pumpAndSettle();
    expect(find.text('Cancún'), findsOneWidget);
    await tester.tap(find.text('Cancún'));
    await tester.pumpAndSettle();
    expect(find.text('Planear mi viaje'), findsOneWidget);
    await tester.tap(find.byTooltip('Guardar en favoritos').first);
    await tester.pumpAndSettle();
    expect(app.favorites, contains('cancun'));
    await tester.tap(find.text('Planear mi viaje'));
    await tester.pumpAndSettle();
    expect(find.text('Planea un viaje'), findsOneWidget);
    await tester.tap(find.text('Favoritos').last);
    await tester.pumpAndSettle();
    expect(find.text('Mis favoritos'), findsOneWidget);
    expect(find.text('Cancún'), findsOneWidget);
    await tester.tap(find.text('Perfil').last);
    await tester.pumpAndSettle();
    expect(find.text('Mi perfil'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

// A lightweight test state: screen interactions without platform plugins.
class _MemoryAppState extends AppState {
  _MemoryAppState() {
    ready = true;
    account =
        const Account(id: 1, name: 'Viajero', email: 'prueba@viajamx.local');
  }
  @override
  Future<void> toggleFavorite(String id) async {
    if (!favorites.add(id)) favorites.remove(id);
    notifyListeners();
  }

  @override
  Future<void> saveTrip(Trip trip) async {
    trips = [...trips, trip];
    notifyListeners();
  }
}
