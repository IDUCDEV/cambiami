// Los mocks de mocktail tienen cuerpo vacío por diseño.
// ignore_for_file: empty_container_bodies
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:cambiami/features/rates/domain/usecases/save_custom_rate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRatesRepository extends Mock implements RatesRepository {}

void main() {
  group('SaveCustomRate', () {
    late MockRatesRepository repository;
    late SaveCustomRate useCase;

    setUp(() {
      repository = MockRatesRepository();
      useCase = SaveCustomRate(repository);
    });

    test('delega valores positivos al repositorio', () async {
      // Arrange
      when(() => repository.saveCustomRate(1000))
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));

      // Act
      final result = await useCase(1000);

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.saveCustomRate(1000)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('saveCustomRate(0) delega al repositorio con valor 0', () async {
      // Arrange
      when(() => repository.saveCustomRate(0))
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));

      // Act
      final result = await useCase(0);

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.saveCustomRate(0)).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('saveCustomRate(-1) delega al repositorio con valor -1', () async {
      // Arrange
      when(() => repository.saveCustomRate(-1))
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));

      // Act
      final result = await useCase(-1);

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.saveCustomRate(-1)).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
