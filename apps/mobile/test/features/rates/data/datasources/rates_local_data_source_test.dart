import 'dart:convert';

import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/data/local/preferences_store.dart';
import 'package:cambiami/core/data/local/shared_preferences_service.dart';
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/features/rates/data/datasources/rates_local_data_source.dart';
import 'package:cambiami/features/rates/data/models/rate_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _InMemoryStore implements PreferencesStore {
  final Map<String, String> data = <String, String>{};

  @override
  String? getString(String key) => data[key];

  @override
  Future<void> remove(String key) async => data.remove(key);

  @override
  Future<void> setString(String key, String value) async => data[key] = value;
}

void main() {
  group('RatesLocalDataSource', () {
    late _InMemoryStore store;
    late RatesLocalDataSource dataSource;
    late RateModel row;

    setUp(() {
      store = _InMemoryStore();
      dataSource = RatesLocalDataSource(SharedPreferencesService(store));
      row = RateModel(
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
      );
    });

    test('sin cache devuelve null', () async {
      final result = await dataSource.readRates();

      expect(result, isNull);
    });

    test('escribe y lee {savedAt, rows} en cambiami.rates.v1', () async {
      // Arrange
      final savedAt = DateTime.utc(2026, 12, 15, 12);

      // Act
      await dataSource.saveRates(<RateModel>[row], savedAt: savedAt);
      final result = await dataSource.readRates();

      // Assert
      expect(result, isNotNull);
      expect(result!.savedAt, savedAt);
      expect(result.rows, hasLength(1));
      expect(result.rows.single.value, 889.5754);
      final raw =
          jsonDecode(store.data[PreferencesService.ratesKey]!)!
              as Map<String, dynamic>;
      expect(raw['savedAt'], savedAt.toIso8601String());
      expect(raw['rows']! as List<dynamic>, hasLength(1));
      expect(store.data.keys, contains(PreferencesService.ratesKey));
    });

    test('guarda y reconstruye una seleccion de catalogo', () async {
      // Arrange
      await dataSource.saveSelectedRate(CatalogRate(row));

      // Act
      final result = await dataSource.readSelectedRate(<Rate>[row]);

      // Assert
      expect(result, isA<CatalogRate>());
      expect((result! as CatalogRate).rate, row);
      final raw =
          jsonDecode(store.data[PreferencesService.selectedRateKey]!)!
              as Map<String, dynamic>;
      expect(raw, <String, dynamic>{
        'kind': 'catalog',
        'currencyCode': 'USD',
        'type': 'oficial',
      });
    });

    test('seleccion de catalogo ausente del catalogo es null', () async {
      // Arrange
      await dataSource.saveSelectedRate(CatalogRate(row));

      // Act
      final result = await dataSource.readSelectedRate(<Rate>[]);

      // Assert
      expect(result, isNull);
    });

    test('guarda, lee y borra Mi tasa en su clave propia', () async {
      // Arrange
      await dataSource.saveSelectedRate(const CustomRate(1000));
      await dataSource.saveCustomRate(1000);

      // Act
      final selected = await dataSource.readSelectedRate(<Rate>[]);
      final value = await dataSource.readCustomRate();
      await dataSource.clearCustomRate();
      final cleared = await dataSource.readCustomRate();

      // Assert
      expect(selected, const CustomRate(1000));
      expect(value, 1000);
      expect(cleared, isNull);
      expect(store.data.containsKey(PreferencesService.customRateKey), isFalse);
      expect(store.data.containsKey(PreferencesService.ratesKey), isFalse);
      final raw =
          jsonDecode(store.data[PreferencesService.selectedRateKey]!)!
              as Map<String, dynamic>;
      expect(raw, <String, dynamic>{'kind': 'custom'});
    });

    // REQ-CAT-007 / DOMINIO §9: cache ilegible = cache ausente, nunca excepción.
    test('cache corrupto, sin rows o con filas malformadas no lanza', () async {
      // Arrange
      const savedAt = '2026-12-15T12:00:00.000Z';
      final cases = <({String name, String raw, int? rows})>[
        (name: 'JSON cortado', raw: '{', rows: null),
        (name: 'lista en vez de objeto', raw: '[]', rows: null),
        (
          name: 'objeto sin rows',
          raw: jsonEncode(<String, dynamic>{'savedAt': savedAt}),
          rows: null,
        ),
        (
          name: 'rows no es lista',
          raw: jsonEncode(<String, dynamic>{
            'savedAt': savedAt,
            'rows': <String, dynamic>{},
          }),
          rows: null,
        ),
        (
          name: 'savedAt no es fecha',
          raw: jsonEncode(<String, dynamic>{
            'savedAt': 'no-es-fecha',
            'rows': <Object>[],
          }),
          rows: null,
        ),
        (
          name: 'filas sueltas malformadas se descartan una a una',
          raw: jsonEncode(<String, dynamic>{
            'savedAt': savedAt,
            'rows': <Object>[
              row.toJson(),
              <String, dynamic>{...row.toJson(), 'currency_code': 5},
              <String, dynamic>{...row.toJson(), 'type': 'desconocido'},
            ],
          }),
          rows: 1,
        ),
      ];

      for (final testCase in cases) {
        store.data[PreferencesService.ratesKey] = testCase.raw;

        // Act
        final result = await dataSource.readRates();

        // Assert
        if (testCase.rows == null) {
          expect(result, isNull, reason: testCase.name);
        } else {
          expect(result, isNotNull, reason: testCase.name);
          expect(result!.rows, hasLength(testCase.rows), reason: testCase.name);
          expect(result.rows.single.value, 889.5754, reason: testCase.name);
        }
      }
    });
  });
}
