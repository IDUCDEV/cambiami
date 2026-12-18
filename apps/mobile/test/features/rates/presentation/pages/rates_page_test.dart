import 'package:bloc_test/bloc_test.dart';
import 'package:cambiami/core/di/service_locator.dart';
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_state.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_state.dart';
import 'package:cambiami/features/rates/presentation/pages/rates_page.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockRatesCubit extends MockCubit<RatesState> implements RatesCubit;

class MockSelectionCubit extends MockCubit<SelectionState>
    implements SelectionCubit;

Rate _rate({
  String code = 'USD',
  RateType type = RateType.oficial,
  double value = 100,
  bool official = true,
}) {
  return Rate(
    currencyCode: code,
    currencyName: code,
    symbol: r'$',
    decimals: 2,
    type: type,
    value: value,
    sourceCode: 'bcv',
    sourceName: 'BCV',
    sourceUrl: 'https://bcv.org.ve',
    official: official,
    effectiveFrom: DateTime.utc(2026, 11, 3),
    fetchedAt: DateTime.utc(2026, 11, 3, 1),
  );
}

const List<LocalizationsDelegate<dynamic>> _delegates =
    <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ];

Widget _app() {
  return const MaterialApp(
    localizationsDelegates: _delegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: RatesPage(),
  );
}

void main() {
  group('RatesPage', () {
    late MockRatesCubit ratesCubit;
    late MockSelectionCubit selectionCubit;

    setUp(() async {
      await getIt.reset();
      ratesCubit = MockRatesCubit();
      selectionCubit = MockSelectionCubit();
      getIt
        ..registerSingleton<RatesCubit>(ratesCubit)
        ..registerSingleton<SelectionCubit>(selectionCubit);
      when(() => selectionCubit.state)
          .thenReturn(const SelectionLoaded(CustomRate(0)));
      when(() => ratesCubit.load()).thenAnswer((_) async {});
      when(() => ratesCubit.retry()).thenAnswer((_) async {});
      when(() => ratesCubit.refresh()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await getIt.reset();
    });

    testWidgets('muestra skeleton en carga', (tester) async {
      when(() => ratesCubit.state).thenReturn(const RatesLoading());

      await tester.pumpWidget(_app());

      expect(find.byKey(const Key('rates_skeleton')), findsOneWidget);
    });

    testWidgets('muestra vacío y reintenta', (tester) async {
      when(() => ratesCubit.state).thenReturn(const RatesEmpty());

      await tester.pumpWidget(_app());
      expect(find.text('No hay tasas publicadas.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('rates_retry_empty')));
      verify(() => ratesCubit.retry()).called(1);
    });

    testWidgets('muestra error y reintenta', (tester) async {
      when(() => ratesCubit.state)
          .thenReturn(const RatesError('No pudimos actualizar las tasas.'));

      await tester.pumpWidget(_app());
      expect(find.text('No pudimos actualizar las tasas.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('rates_retry_error')));
      verify(() => ratesCubit.retry()).called(1);
    });

    testWidgets('muestra datos con tarjetas y freshness strip', (tester) async {
      when(() => ratesCubit.state).thenReturn(
        RatesLoaded(
          rates: <Rate>[
            _rate(),
            _rate(
              code: 'USDT',
              type: RateType.p2pAvg,
              value: 500,
              official: false,
            ),
          ],
          status: RateStatus.alDia,
          fetchedAt: DateTime.utc(2026, 11, 3, 1),
        ),
      );

      await tester.pumpWidget(_app());

      expect(find.byKey(const Key('freshness_strip')), findsOneWidget);
      expect(find.byKey(const Key('rate_card_USD_oficial')), findsOneWidget);
      expect(find.byKey(const Key('rate_card_USDT_p2pAvg')), findsOneWidget);
    });
  });
}
