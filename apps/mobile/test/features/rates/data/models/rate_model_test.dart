import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/features/rates/data/models/rate_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RateModel', () {
    // JSON literal del contrato de lectura (DOMINIO.md §8).
    final json = <String, dynamic>{
      'currency_code': 'USD',
      'currency_name': 'Dólar',
      'symbol': r'$',
      'decimals': 2,
      'type': 'oficial',
      'rate_value': 889.5754,
      'source_code': 'bcv',
      'source_name': 'BCV',
      'source_url': 'https://www.bcv.org.ve',
      'official': true,
      'effective_from': '2026-11-03T00:00:00-04:00',
      'published_at': '2026-11-02T17:00:00-04:00',
      'fetched_at': '2026-11-02T21:10:00-04:00',
      'change_pct': 0.04,
    };

    test('fromJson mapea los catorce campos del ejemplo de DOMINIO §8', () {
      // Arrange
      // Act
      final result = RateModel.fromJson(json);

      // Assert
      expect(result, isNotNull);
      expect(result!.currencyCode, 'USD');
      expect(result.currencyName, 'Dólar');
      expect(result.symbol, r'$');
      expect(result.decimals, 2);
      expect(result.type, RateType.oficial);
      expect(result.value, 889.5754);
      expect(result.sourceCode, 'bcv');
      expect(result.sourceName, 'BCV');
      expect(result.sourceUrl, 'https://www.bcv.org.ve');
      expect(result.official, isTrue);
      expect(result.effectiveFrom, DateTime.utc(2026, 11, 3, 4));
      expect(result.publishedAt, DateTime.utc(2026, 11, 2, 21));
      expect(result.fetchedAt, DateTime.utc(2026, 11, 3, 1, 10));
      expect(result.changePct, 0.04);
    });

    test('toJson usa claves snake_case y fechas ISO8601', () {
      // Arrange
      final model = RateModel.fromJson(json)!;

      // Act
      final result = model.toJson();

      // Assert
      expect(result, containsPair('currency_code', 'USD'));
      expect(result, containsPair('type', 'oficial'));
      expect(result, containsPair('rate_value', 889.5754));
      expect(result, containsPair('official', true));
      expect(
        result,
        containsPair('effective_from', '2026-11-03T04:00:00.000Z'),
      );
      expect(result, containsPair('published_at', '2026-11-02T21:00:00.000Z'));
      expect(result, containsPair('fetched_at', '2026-11-03T01:10:00.000Z'));
      expect(result, containsPair('change_pct', 0.04));
    });

    test('el roundtrip fromJson(toJson()) conserva la entidad', () {
      // Arrange
      final model = RateModel.fromJson(json)!;

      // Act
      final result = RateModel.fromJson(model.toJson());

      // Assert
      expect(result, model);
    });

    test('mapea las tres variantes P2P', () {
      // Arrange
      const types = <String, RateType>{
        'p2p_buy': RateType.p2pBuy,
        'p2p_sell': RateType.p2pSell,
        'p2p_avg': RateType.p2pAvg,
      };

      // Act
      final results = <RateType?>[
        for (final entry in types.entries)
          RateModel.fromJson(<String, dynamic>{...json, 'type': entry.key})
              ?.type,
      ];

      // Assert
      expect(results, types.values);
    });

    // REQ-CAT-007 / I-01: filas inválidas se descartan, nulos se toleran.
    final cases =
        <
          ({
            String name,
            Map<String, dynamic> overrides,
            bool discarded,
            bool nullDates,
          })
        >[
          (
            name: 'rate_value igual a cero se descarta',
            overrides: <String, dynamic>{'rate_value': 0},
            discarded: true,
            nullDates: false,
          ),
          (
            name: 'rate_value negativo se descarta',
            overrides: <String, dynamic>{'rate_value': -1},
            discarded: true,
            nullDates: false,
          ),
          (
            name: 'published_at y change_pct nulos se toleran',
            overrides: <String, dynamic>{
              'published_at': null,
              'change_pct': null,
            },
            discarded: false,
            nullDates: true,
          ),
          (
            name: 'rate_value positivo se conserva',
            overrides: <String, dynamic>{'rate_value': 1},
            discarded: false,
            nullDates: false,
          ),
        ];

    for (final testCase in cases) {
      test(testCase.name, () {
        // Arrange
        final row = <String, dynamic>{...json, ...testCase.overrides};

        // Act
        final result = RateModel.fromJson(row);

        // Assert
        if (testCase.discarded) {
          expect(result, isNull);
        } else {
          expect(result, isNotNull);
          expect(result!.value, greaterThan(0));
          if (testCase.nullDates) {
            expect(result.publishedAt, isNull);
            expect(result.changePct, isNull);
          } else {
            expect(result.publishedAt, isNotNull);
            expect(result.changePct, isNotNull);
          }
        }
      });
    }
  });
}
