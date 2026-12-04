import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/widgets/splash_page.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const List<LocalizationsDelegate<dynamic>> _delegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

void main() {
  group('SplashPage', () {
    testWidgets('muestra el emblema glossy a 160 px sobre fondo inverso', (
      tester,
    ) async {
      // Arrange: construir la página de splash con localizaciones.
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: _delegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SplashPage(),
        ),
      );

      // Act: no se requiere acción; verificar renderizado inicial.

      // Assert: fondo inverso, emblema con tamaño 160×160 y textos presentes.
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Scaffold &&
              widget.backgroundColor == AppColors.bgInverse,
        ),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image == const AssetImage('assets/emblems/emblem.png') &&
              widget.width == 160 &&
              widget.height == 160,
        ),
        findsOneWidget,
      );
      expect(find.text('cambiami'), findsOneWidget);
      expect(find.text('La tasa, clara y al día.'), findsOneWidget);
      expect(find.text('v1.0 · TasaVE C.A.'), findsOneWidget);
    });
  });
}
