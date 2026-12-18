import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/usecases/clear_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/save_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/select_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/watch_selected_rate.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockWatchSelectedRate extends Mock implements WatchSelectedRate {}
class MockSelectRate extends Mock implements SelectRate {}
class MockSaveCustomRate extends Mock implements SaveCustomRate {}
class MockClearCustomRate extends Mock implements ClearCustomRate {}

Rate _usd() => Rate(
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

void main() {
  setUpAll(() {
    registerFallbackValue(const CustomRate(1));
  });

  group('SelectionCubit', () {
    late MockWatchSelectedRate watch;
    late MockSelectRate selectRate;
    late MockSaveCustomRate saveCustom;
    late MockClearCustomRate clearCustom;
    late StreamController<SelectedRate> controller;

    setUp(() {
      watch = MockWatchSelectedRate();
      selectRate = MockSelectRate();
      saveCustom = MockSaveCustomRate();
      clearCustom = MockClearCustomRate();
      controller = StreamController<SelectedRate>.broadcast();
      when(() => watch()).thenAnswer((_) => controller.stream);
    });

    tearDown(() async {
      await controller.close();
    });

    SelectionCubit build() => SelectionCubit(
      watchSelectedRate: watch,
      selectRate: selectRate,
      saveCustomRate: saveCustom,
      clearCustomRate: clearCustom,
    );

    test('estado inicial sale del cache (stream emite)', () async {
      final cubit = build();
      final selected = CatalogRate(_usd());
      controller.add(selected);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state, SelectionLoaded(selected));
      await cubit.close();
    });

    blocTest<SelectionCubit, SelectionState>(
      'select delega y el stream actualiza estado',
      build: () {
        final selected = CatalogRate(_usd());
        when(() => selectRate(selected))
            .thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (cubit) async {
        final selected = CatalogRate(_usd());
        await cubit.select(selected);
      },
      expect: () => <SelectionState>[],
      verify: (_) {
        verify(() => selectRate(any())).called(1);
      },
    );

    blocTest<SelectionCubit, SelectionState>(
      'saveCustom delega al usecase',
      build: () {
        when(() => saveCustom(1000))
            .thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (cubit) => cubit.saveCustom(1000),
      verify: (_) {
        verify(() => saveCustom(1000)).called(1);
      },
    );

    blocTest<SelectionCubit, SelectionState>(
      'clearCustom delega al usecase',
      build: () {
        when(() => clearCustom()).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (cubit) => cubit.clearCustom(),
      verify: (_) {
        verify(() => clearCustom()).called(1);
      },
    );

    blocTest<SelectionCubit, SelectionState>(
      'error de select emite SelectionError',
      build: () {
        when(() => selectRate(any())).thenAnswer(
          (_) async => const Left(CacheFailure()),
        );
        return build();
      },
      act: (cubit) => cubit.select(CatalogRate(_usd())),
      expect: () => [isA<SelectionError>()],
    );
  });
}
