import 'dart:async';

import 'package:cambiami/core/router/app_router.dart';
import 'package:cambiami/core/router/pages/calculator_page.dart';
import 'package:cambiami/core/router/pages/information_page.dart';
import 'package:cambiami/core/router/pages/rates_page.dart';
import 'package:cambiami/core/router/pages/settings_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  /// Monta la app con un router nuevo y espera a que termine la navegación.
  Future<GoRouter> pumpApp(WidgetTester tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('la ruta inicial muestra la calculadora', (tester) async {
    // Arrange: crear el router sin navegar a ninguna ruta.
    final router = createAppRouter();

    // Act: montar la app con ese router.
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    // Assert: la rama inicial es la calculadora.
    expect(find.byKey(CalculatorPage.pageKey), findsOneWidget);
  });

  testWidgets('navega entre las ramas de tasas y configuración', (
    tester,
  ) async {
    // Arrange
    final router = await pumpApp(tester);

    // Act: cambiar a la rama de tasas.
    router.go('/tasas');
    await tester.pumpAndSettle();

    // Assert: se ve la página de tasas.
    expect(find.byKey(RatesPage.pageKey), findsOneWidget);

    // Act: cambiar a la rama de configuración.
    router.go('/configuracion');
    await tester.pumpAndSettle();

    // Assert: se ve la página de configuración.
    expect(find.byKey(SettingsPage.pageKey), findsOneWidget);
  });

  testWidgets('información se abre sobre el shell y pop vuelve a la rama', (
    tester,
  ) async {
    // Arrange: entrar primero a la rama de tasas.
    final router = await pumpApp(tester);
    router.go('/tasas');
    await tester.pumpAndSettle();

    // Act: abrir información por encima del shell.
    unawaited(router.push('/informacion'));
    await tester.pumpAndSettle();

    // Assert: la página de información está visible.
    expect(find.byKey(InformationPage.pageKey), findsOneWidget);

    // Act: cerrar información.
    router.pop();
    await tester.pumpAndSettle();

    // Assert: se vuelve a la rama anterior, no a la calculadora.
    expect(find.byKey(InformationPage.pageKey), findsNothing);
    expect(find.byKey(RatesPage.pageKey), findsOneWidget);
  });

  testWidgets('indexedStack conserva montada la rama inactiva', (tester) async {
    // Arrange: entrar a la rama de tasas.
    final router = await pumpApp(tester);
    router.go('/tasas');
    await tester.pumpAndSettle();

    // Act: cambiar a configuración.
    router.go('/configuracion');
    await tester.pumpAndSettle();

    // Assert: configuración está visible y tasas sigue montada en offstage.
    expect(find.byKey(SettingsPage.pageKey), findsOneWidget);
    expect(find.byKey(RatesPage.pageKey), findsNothing);
    expect(find.byKey(RatesPage.pageKey, skipOffstage: false), findsOneWidget);
  });
}
