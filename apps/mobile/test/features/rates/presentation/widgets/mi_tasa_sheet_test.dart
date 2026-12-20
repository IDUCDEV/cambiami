import 'package:cambiami/features/rates/presentation/widgets/mi_tasa_sheet.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _delegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

void main() {
  testWidgets('MiTasaSheet guarda valor ingresado', (tester) async {
    String? saved;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: _delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: MiTasaSheet(initialValue: '', onSave: (v) => saved = v),
        ),
      ),
    );

    expect(find.byKey(const Key('mi_tasa_sheet')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('my_rate_input')), '1000');
    await tester.tap(find.byKey(const Key('my_rate_save')));
    await tester.pumpAndSettle();

    expect(saved, '1000');
  });
}
