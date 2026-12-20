// Los mocks de mocktail tienen cuerpo vacío por diseño.
// ignore_for_file: empty_container_bodies
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:cambiami/features/rates/domain/usecases/select_rate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRatesRepository extends Mock implements RatesRepository {}

Rate _usdRate() => Rate(
  currencyCode: 'USD',
  currencyName: 'Dólar',
  symbol: r'$',
  decimals: 2,
  type: RateType.oficial,
  value: 889.5754,
  sourceCode: 'bcv',
  sourceName: 'BCV',
  sourceUrl: 'https://www.bcv.org.ve',
  official: true,
  effectiveFrom: DateTime(2026, 11, 3, 4),
  fetchedAt: DateTime(2026, 11, 3, 1, 10),
);

void main() {
  group('SelectRate', () {
    late MockRatesRepository repository;
    late SelectRate useCase;
    late CatalogRate rate;

    setUp(() {
      repository = MockRatesRepository();
      useCase = SelectRate(repository);
      rate = CatalogRate(_usdRate());
    });

    test('delega en el repositorio y devuelve su resultado', () async {
      // Arrange
      when(() => repository.selectRate(rate))
          .thenAnswer((_) async => const Right<Failure, Unit>(unit));

      // Act
      final result = await useCase(rate);

      // Assert
      expect(result, const Right<Failure, Unit>(unit));
      verify(() => repository.selectRate(rate)).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
