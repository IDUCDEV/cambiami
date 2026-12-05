import 'dart:async';

import 'package:cambiami/core/router/app_router.dart';
import 'package:cambiami/core/router/pages/calculator_page.dart';
import 'package:cambiami/core/router/pages/information_page.dart';
import 'package:cambiami/core/router/pages/rates_page.dart';
import 'package:cambiami/core/router/pages/settings_page.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const List<LocalizationsDelegate<dynamic>> _delegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

void main() {
  /// Monta la app con un router nuevo y espera a que termine la navegación.
  Future<GoRouter> pumpApp(WidgetTester tester) async {
    final router = createAppRouter();
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: _delegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets('la ruta inicial muestra la calculadora', (tester) async {
    // Arrange: crear el router sin navegar a ninguna ruta.
    final router = createAppRouter();

    // Act: montar la app con ese router.
    await tester.pumpWidget(
      MaterialApp.router(
        routerConfig: router,
        localizationsDelegates: _delegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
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

  testWidgets('el shell muestra AppTabBar', (tester) async {
    // Arrange: montar la app sin navegar.
    await pumpApp(tester);

    // Assert: la barra está presente en el árbol.
    expect(find.byKey(const Key('app_tab_bar')), findsOneWidget);
  });

  testWidgets('tocar Tasas desde la barra navega a RatesPage', (tester) async {
    // Arrange: montar la app en la rama inicial (calculadora).
    await pumpApp(tester);

    // Act: tocar la zona izquierda de la barra (Tasas, índice 1).
    await tester.tap(find.byKey(const Key('tab_tasas')));
    await tester.pumpAndSettle();

    // Assert: se ve la página de tasas.
    expect(find.byKey(RatesPage.pageKey), findsOneWidget);
    expect(find.byKey(CalculatorPage.pageKey), findsNothing);
  });

  testWidgets('tocar Configuración desde la barra navega a SettingsPage', (
    tester,
  ) async {
    // Arrange: montar la app en la rama inicial (calculadora).
    await pumpApp(tester);

    // Act: tocar la zona derecha de la barra (Configuración, índice 2).
    await tester.tap(find.byKey(const Key('tab_configuracion')));
    await tester.pumpAndSettle();

    // Assert: se ve la página de configuración.
    expect(find.byKey(SettingsPage.pageKey), findsOneWidget);
    expect(find.byKey(CalculatorPage.pageKey), findsNothing);
  });

  testWidgets('tocar el FAB vuelve a CalculatorPage', (tester) async {
    // Arrange: ir primero a la rama de tasas.
    final router = await pumpApp(tester);
    router.go('/tasas');
    await tester.pumpAndSettle();
    expect(find.byKey(RatesPage.pageKey), findsOneWidget);

    // Act: tocar el FAB central (Calculadora, índice 0).
    await tester.tap(find.byKey(const Key('fab_calculadora_stack')));
    await tester.pumpAndSettle();

    // Assert: se ve la página de calculadora.
    expect(find.byKey(CalculatorPage.pageKey), findsOneWidget);
    expect(find.byKey(RatesPage.pageKey), findsNothing);
  });

  testWidgets('abrir información con push oculta la barra', (tester) async {
    // Arrange: montar la app en la rama de tasas.
    final router = await pumpApp(tester);
    router.go('/tasas');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app_tab_bar')), findsOneWidget);

    // Act: abrir información por encima del shell.
    unawaited(router.push('/informacion'));
    await tester.pumpAndSettle();

    // Assert: la página de información está visible.
    expect(find.byKey(InformationPage.pageKey), findsOneWidget);

    // Assert: la barra queda oculta porque /informacion tapa el shell.
    expect(find.byKey(const Key('app_tab_bar')), findsNothing);
  });

  testWidgets('pop restaura la barra y la rama anterior', (tester) async {
    // Arrange: montar la app en la rama de tasas y abrir información.
    final router = await pumpApp(tester);
    router.go('/tasas');
    await tester.pumpAndSettle();
    unawaited(router.push('/informacion'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('app_tab_bar')), findsNothing);

    // Act: cerrar información.
    router.pop();
    await tester.pumpAndSettle();

    // Assert: la barra reaparece.
    expect(find.byKey(const Key('app_tab_bar')), findsOneWidget);

    // Assert: se vuelve a la rama anterior (tasas), no a la calculadora.
    expect(find.byKey(InformationPage.pageKey), findsNothing);
    expect(find.byKey(RatesPage.pageKey), findsOneWidget);
  });
}
