import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_spacing.dart';
import 'package:cambiami/core/widgets/app_tab_bar.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<LocalizationsDelegate<dynamic>> _delegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

void main() {
  group('AppTabBar comportamiento', () {
    testWidgets('tocar zona izquierda emite índice 1 (Tasas)', (tester) async {
      // Arrange: bomba la barra con índice 0 y captura el índice emitido.
      int? emitido;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppTabBar(
            key: const Key('app_tab_bar'),
            currentIndex: 0,
            onDestinationSelected: (index) => emitido = index,
          ),
        ),
      );

      // Act: tocar la zona izquierda (Tasas).
      await tester.tap(find.byKey(const Key('tab_tasas')));
      await tester.pump();

      // Assert: se emitió el índice 1.
      expect(emitido, 1);
    });

    testWidgets('tocar centro/FAB emite índice 0 (Calculadora)', (
      tester,
    ) async {
      // Arrange: bomba la barra con índice 1 y captura el índice emitido.
      int? emitido;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppTabBar(
            key: const Key('app_tab_bar'),
            currentIndex: 1,
            onDestinationSelected: (index) => emitido = index,
          ),
        ),
      );

      // Act: tocar el FAB de Calculadora.
      await tester.tap(find.byKey(const Key('fab_calculadora_stack')));
      await tester.pump();

      // Assert: se emitió el índice 0.
      expect(emitido, 0);
    });

    testWidgets('tocar zona derecha emite índice 2 (Configuración)', (
      tester,
    ) async {
      // Arrange: bomba la barra con índice 0 y captura el índice emitido.
      int? emitido;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppTabBar(
            key: const Key('app_tab_bar'),
            currentIndex: 0,
            onDestinationSelected: (index) => emitido = index,
          ),
        ),
      );

      // Act: tocar la zona derecha (Configuración).
      await tester.tap(find.byKey(const Key('tab_configuracion')));
      await tester.pump();

      // Assert: se emitió el índice 2.
      expect(emitido, 2);
    });

    testWidgets('con currentIndex = 1, Tasas está activa y las otras no', (
      tester,
    ) async {
      // Arrange: bomba la barra con índice 1 (Tasas activo).
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppTabBar(
            key: const Key('app_tab_bar'),
            currentIndex: 1,
            onDestinationSelected: (index) {},
          ),
        ),
      );

      // Act: ninguna acción adicional, solo verificar renderizado.

      // Assert: el tab de Tasas tiene color activo y peso 800.
      final tasas = find.byKey(const Key('tab_tasas'));
      final tasasIcon = tester.widget<Icon>(
        find.descendant(of: tasas, matching: find.byType(Icon)),
      );
      final tasasLabel = tester.widget<Text>(
        find.descendant(of: tasas, matching: find.text('Tasas')),
      );
      expect(tasasIcon.color, AppColors.brandPrimary);
      expect(tasasLabel.style?.color, AppColors.brandPrimary);
      expect(tasasLabel.style?.fontWeight, FontWeight.w800);

      // Assert: Configuración (inactivo) usa textSecondary y peso 600.
      final config = find.byKey(const Key('tab_configuracion'));
      final configIcon = tester.widget<Icon>(
        find.descendant(of: config, matching: find.byType(Icon)),
      );
      final configLabel = tester.widget<Text>(
        find.descendant(of: config, matching: find.text('Configuración')),
      );
      expect(configIcon.color, AppColors.textSecondary);
      expect(configLabel.style?.color, AppColors.textSecondary);
      expect(configLabel.style?.fontWeight, FontWeight.w600);

      // Assert: el FAB inactivo usa bgBrandSoft y label w600.
      final fab = tester.widget<Container>(
        find.byKey(const Key('fab_calculadora')),
      );
      final fabDecoration = fab.decoration! as BoxDecoration;
      final fabLabel = tester.widget<Text>(find.text('Calculadora'));
      expect(fabDecoration.color, AppColors.bgBrandSoft);
      expect(fabLabel.style?.color, AppColors.textSecondary);
      expect(fabLabel.style?.fontWeight, FontWeight.w600);
    });

    testWidgets('con currentIndex = 0, el FAB está activo', (tester) async {
      // Arrange: bomba la barra con índice 0 (Calculadora activa).
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AppTabBar(
            key: const Key('app_tab_bar'),
            currentIndex: 0,
            onDestinationSelected: (index) {},
          ),
        ),
      );

      // Act: ninguna acción adicional, solo verificar renderizado.

      // Assert: el FAB activo usa brandPrimary y su label pesa 800.
      final fab = tester.widget<Container>(
        find.byKey(const Key('fab_calculadora')),
      );
      final fabDecoration = fab.decoration! as BoxDecoration;
      final fabLabel = tester.widget<Text>(find.text('Calculadora'));
      expect(fabDecoration.color, AppColors.brandPrimary);
      expect(fabLabel.style?.color, AppColors.brandPrimary);
      expect(fabLabel.style?.fontWeight, FontWeight.w800);
    });

    testWidgets('FAB mide 60 × 60 y barra 358 × 72 en canvas 390', (
      tester,
    ) async {
      // Arrange: fija el canvas a 390 × 160 para acomodar el FAB.
      tester.view.physicalSize = const Size(390, 160);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Align(
            alignment: Alignment.bottomCenter,
            child: AppTabBar(
              key: const Key('app_tab_bar'),
              currentIndex: 0,
              onDestinationSelected: (index) {},
            ),
          ),
        ),
      );

      // Act: ninguna acción adicional.

      // Assert: el FAB mide 60 × 60 y sobresale 16 px de la barra visible.
      final fab = find.byKey(const Key('fab_calculadora'));
      final pill = find.byKey(const Key('app_tab_bar_pill'));
      expect(fab, findsOneWidget);
      expect(pill, findsOneWidget);
      expect(tester.getSize(fab), const Size.square(AppSpacing.fabSize));
      expect(tester.getSize(pill), const Size(358, AppSpacing.tabBarHeight));
      expect(
        tester.getTopLeft(pill).dy - tester.getTopLeft(fab).dy,
        AppSpacing.fabOverhang,
      );

      // Assert: el widget completo reserva 16 + 72 de alto.
      final barra = tester.getSize(find.byKey(const Key('app_tab_bar')));
      expect(barra.width, 390);
      expect(barra.height, AppSpacing.fabOverhang + AppSpacing.tabBarHeight);
    });
  });
}
