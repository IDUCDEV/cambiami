// Los mocks de mocktail tienen cuerpo vacío por diseño.
// ignore_for_file: empty_container_bodies
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:cambiami/features/rates/domain/usecases/clear_custom_rate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRatesRepository extends Mock implements RatesRepository {}

void main() {
  group('ClearCustomRate', () {
    late MockRatesRepository repository;
    late ClearCustomRate useCase;

    setUp(() {
      repository = MockRatesRepository();
      useCase = ClearCustomRate(repository);
    });

    test('delega en el repositorio y devuelve su resultado', () async {
      // Arrange
      when(() => repository.clearCustomRate())
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));

      // Act
      final result = await useCase();

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.clearCustomRate()).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
