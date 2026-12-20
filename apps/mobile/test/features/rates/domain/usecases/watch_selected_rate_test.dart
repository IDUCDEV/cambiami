// Los mocks de mocktail tienen cuerpo vacío por diseño.
// ignore_for_file: empty_container_bodies
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:cambiami/features/rates/domain/usecases/watch_selected_rate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockRatesRepository extends Mock implements RatesRepository {}

void main() {
  group('WatchSelectedRate', () {
    late MockRatesRepository repository;
    late WatchSelectedRate useCase;

    setUp(() {
      repository = MockRatesRepository();
      useCase = WatchSelectedRate(repository);
    });

    test('delega en el repositorio y devuelve su stream', () {
      // Arrange
      const stream = Stream<SelectedRate>.empty();
      when(() => repository.watchSelectedRate()).thenAnswer((_) => stream);

      // Act
      final result = useCase();

      // Assert
      expect(result, same(stream));
      verify(() => repository.watchSelectedRate()).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
