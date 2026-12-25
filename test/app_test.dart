import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:okey_counter/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('partida completa del ejemplo', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // Proporciones del Xperia 1 V (21:9).
    tester.view.physicalSize = const Size(1096, 2560);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);

    Future<void> tap(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(const OkeyApp());
    await tester.pumpAndSettle();
    await tap('Nueva partida');
    final names = ['Sena', 'Pedro', 'Manolo', 'Rubén'];
    for (var i = 0; i < 4; i++) {
      await tester.enterText(find.byKey(ValueKey('name$i')), names[i]);
    }
    await tap('Crear partida');
    await tap('Manolo');
    await tap('Empezar ronda 1');
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('starter'))).data,
      'Manolo',
    );
    expect(find.text('Siguiente turno'), findsNothing);

    for (var round = 1; round <= 2; round++) {
      if (round == 2) await tap('Empezar ronda 2');
      await tap('Acabar ronda');
      for (var i = 0; i < 3; i++) {
        await tester.enterText(
          find.byKey(ValueKey('score$i')),
          '${[20, 30, 40][i]}',
        );
      }
      // Rubén se deja vacío: cuenta como 0.
      if (round == 1) {
        await tester.enterText(find.byKey(const ValueKey('score3')), '-');
        await tap('Guardar puntos');
        expect(find.text('Escribe un número'), findsOneWidget);
        await tester.enterText(find.byKey(const ValueKey('score3')), '');
      }
      await tap('Guardar puntos');
    }

    await tap('Acabar juego');
    await tap('Acabar');
    expect(find.text('¡Gana Rubén!'), findsOneWidget);
    for (final (i, total) in [40, 60, 80, 0].indexed) {
      expect(
        tester.widget<Text>(find.byKey(ValueKey('total$i'))).data,
        '$total',
      );
    }
    await tap('Volver al inicio');
    expect(find.text('Ver última partida'), findsOneWidget);
  });
}
