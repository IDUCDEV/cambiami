import 'package:bloc_test/bloc_test.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/usecases/clear_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/save_custom_rate.dart';
import 'package:cambiami/features/rates/presentation/cubit/custom_rate_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/custom_rate_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockSaveCustomRate extends Mock implements SaveCustomRate;
class MockClearCustomRate extends Mock implements ClearCustomRate;

void main() {
  group('CustomRateCubit', () {
    late MockSaveCustomRate save;
    late MockClearCustomRate clear;

    setUp(() {
      save = MockSaveCustomRate();
      clear = MockClearCustomRate();
    });

    CustomRateCubit build() =>
        CustomRateCubit(saveCustomRate: save, clearCustomRate: clear);

    test(
      'inputChanged marca valido con coma, punto y invalido con vacio/0',
      () async {
        final cubit = build()..inputChanged('1.000,00');
        expect(
          cubit.state,
          const CustomRateEditing(input: '1.000,00', isValid: true),
        );

        cubit.inputChanged('1000.50');
        expect((cubit.state as CustomRateEditing).isValid, true);

        cubit.inputChanged('');
        expect((cubit.state as CustomRateEditing).isValid, false);

        cubit.inputChanged('0');
        expect((cubit.state as CustomRateEditing).isValid, false);

        cubit.inputChanged('0,00');
        expect((cubit.state as CustomRateEditing).isValid, false);
        await cubit.close();
      },
    );

    blocTest<CustomRateCubit, CustomRateState>(
      'save con valor valido guarda',
      build: () {
        when(() => save(1000)).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (cubit) {
        cubit.inputChanged('1000');
        return cubit.save();
      },
      expect: () => [
        const CustomRateEditing(input: '1000', isValid: true),
        const CustomRateSaved(),
      ],
    );

    blocTest<CustomRateCubit, CustomRateState>(
      'save con vacio borra (equivale a clear)',
      build: () {
        when(() => clear()).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (cubit) {
        cubit.inputChanged('');
        return cubit.save();
      },
      expect: () => [const CustomRateEditing(), const CustomRateCleared()],
    );

    blocTest<CustomRateCubit, CustomRateState>(
      'save con 0 borra',
      build: () {
        when(() => clear()).thenAnswer((_) async => const Right(unit));
        return build();
      },
      act: (cubit) {
        cubit.inputChanged('0');
        return cubit.save();
      },
      expect: () => [
        const CustomRateEditing(input: '0'),
        const CustomRateCleared(),
      ],
    );

    blocTest<CustomRateCubit, CustomRateState>(
      'error al guardar emite CustomRateError',
      build: () {
        when(() => save(1000))
            .thenAnswer((_) async => const Left(CacheFailure()));
        return build();
      },
      act: (cubit) {
        cubit.inputChanged('1000');
        return cubit.save();
      },
      expect: () => [
        const CustomRateEditing(input: '1000', isValid: true),
        isA<CustomRateError>(),
      ],
    );
  });
}
