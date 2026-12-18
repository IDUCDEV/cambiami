// Los mocks de mocktail tienen cuerpo vacío por diseño.
// ignore_for_file: empty_container_bodies
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:cambiami/features/rates/domain/usecases/fetch_latest_rates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockRatesRepository extends Mock implements RatesRepository {}

void main() {
  group('FetchLatestRates', () {
    late MockRatesRepository repository;
    late FetchLatestRates useCase;

    setUp(() {
      repository = MockRatesRepository();
      useCase = FetchLatestRates(repository);
    });

    test('delega en el repositorio y devuelve su resultado', () async {
      // Arrange
      final rows = <Rate>[
        Rate(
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
          effectiveFrom: DateTime.utc(2026, 11, 3, 4),
          fetchedAt: DateTime.utc(2026, 11, 3, 1, 10),
        ),
      ];
      when(() => repository.fetchLatestRates())
          .thenAnswer((_) async => Right<Failure, List<Rate>>(rows));

      // Act
      final result = await useCase();

      // Assert
      expect(result, Right<Failure, List<Rate>>(rows));
      verify(() => repository.fetchLatestRates()).called(1);
      verifyNoMoreInteractions(repository);
    });
  });
}
