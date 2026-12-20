import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/features/rates/presentation/widgets/coins_sheet.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Rate _rate() => Rate(
  currencyCode: 'USD',
  currencyName: 'Dólar',
  symbol: r'$',
  decimals: 2,
  type: RateType.oficial,
  value: 100,
  sourceCode: 'bcv',
  sourceName: 'BCV',
  sourceUrl: 'https://bcv.org.ve',
  official: true,
  effectiveFrom: DateTime.utc(2026, 11, 3),
  fetchedAt: DateTime.utc(2026, 11, 3, 1),
);

const _delegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

void main() {
  testWidgets('CoinsSheet muestra tasas y aplica selección', (tester) async {
    SelectedRate? applied;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: _delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: CoinsSheet(
            rates: [_rate()],
            selected: null,
            onApply: (r) => applied = r,
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('coins_sheet')), findsOneWidget);
    expect(find.byKey(const Key('rate_row_USD_oficial')), findsOneWidget);

    await tester.tap(find.byKey(const Key('rate_row_USD_oficial')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('coins_apply')));
    await tester.pumpAndSettle();

    expect(applied, isA<CatalogRate>());
  });
}
