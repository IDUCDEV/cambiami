import 'dart:async';
import 'dart:convert';

import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/data/local/preferences_store.dart';
import 'package:cambiami/core/data/local/shared_preferences_service.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/exceptions.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/core/network/network_info.dart';
import 'package:cambiami/features/rates/data/datasources/rates_local_data_source.dart';
import 'package:cambiami/features/rates/data/datasources/rates_remote_data_source.dart';
import 'package:cambiami/features/rates/data/models/rate_model.dart';
import 'package:cambiami/features/rates/data/repositories/rates_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _InMemoryStore implements PreferencesStore {
  final Map<String, String> data = <String, String>{};

  @override
  String? getString(String key) => data[key];

  @override
  Future<void> remove(String key) async => data.remove(key);

  @override
  Future<void> setString(String key, String value) async => data[key] = value;
}

class _FailingService implements PreferencesService {
  @override
  Future<String?> read(String key) async => null;

  @override
  Future<void> remove(String key) async => throw const CacheException('sector');

  @override
  Future<void> write(String key, String value) async =>
      throw const CacheException('sector');
}

class _FakeNetworkInfo implements NetworkInfo {
  _FakeNetworkInfo({this.hasInternet = true});

  bool hasInternet;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> get hasInternetAccess async => hasInternet;

  @override
  Stream<bool> get onStatusChange => _controller.stream;
}

void main() {
  group('RatesRepositoryImpl', () {
    late _InMemoryStore store;
    late RatesLocalDataSource local;
    late RatesRepositoryImpl repository;
    late RateModel row;

    setUp(() async {
      store = _InMemoryStore();
      local = RatesLocalDataSource(SharedPreferencesService(store));
      final remote = RatesRemoteDataSource(
        client: MockClient((_) async => http.Response('[]', 200)),
        baseUrl: 'http://localhost',
        publishableKey: 'de_prueba',
      );
      repository = RatesRepositoryImpl(
        local: local,
        remote: remote,
        network: _FakeNetworkInfo(),
      );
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
      await local.saveRates(<RateModel>[
        row,
      ], savedAt: DateTime.utc(2026, 12, 15));
      await repository.getCachedRates();
      await repository.seedSelection();
    });

    test('selectRate emite la nueva tasa y persiste su identidad', () async {
      // Arrange
      final emissions = <SelectedRate>[];
      final subscription = repository.watchSelectedRate().listen(emissions.add);
      final selected = CatalogRate(row.copyWith(currencyCode: 'EUR'));

      // Act
      final result = await repository.selectRate(selected);
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      // Assert
      expect(result, isA<Right<Failure, Unit>>());
      expect(emissions, <SelectedRate>[selected]);
      final raw =
          jsonDecode(store.data[PreferencesService.selectedRateKey]!)!
              as Map<String, dynamic>;
      expect(raw, <String, dynamic>{
        'kind': 'catalog',
        'currencyCode': 'EUR',
        'type': 'oficial',
      });
    });

    test(
      'saveCustomRate emite Mi tasa y la guarda fuera del catalogo',
      () async {
        // Arrange
        final emissions = <SelectedRate>[];
        final subscription = repository.watchSelectedRate().listen(
          emissions.add,
        );

        // Act
        final result = await repository.saveCustomRate(1000);
        await Future<void>.delayed(Duration.zero);
        await subscription.cancel();

        // Assert
        expect(result, isA<Right<Failure, Unit>>());
        expect(emissions, const <SelectedRate>[CustomRate(1000)]);
        expect(store.data[PreferencesService.customRateKey], '1000.0');
        final raw =
            jsonDecode(store.data[PreferencesService.selectedRateKey]!)!
                as Map<String, dynamic>;
        expect(raw, <String, dynamic>{'kind': 'custom'});
        expect(store.data.containsKey(PreferencesService.ratesKey), isTrue);
      },
    );

    test('clearCustomRate emite el default y borra Mi tasa', () async {
      // Arrange
      await repository.saveCustomRate(1000);
      final emissions = <SelectedRate>[];
      final subscription = repository.watchSelectedRate().listen(emissions.add);

      // Act
      final result = await repository.clearCustomRate();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      // Assert
      expect(result, isA<Right<Failure, Unit>>());
      expect(emissions, <SelectedRate>[CatalogRate(row)]);
      expect(store.data.containsKey(PreferencesService.customRateKey), isFalse);
      final raw =
          jsonDecode(store.data[PreferencesService.selectedRateKey]!)!
              as Map<String, dynamic>;
      expect(raw, <String, dynamic>{
        'kind': 'catalog',
        'currencyCode': 'USD',
        'type': 'oficial',
      });
    });

    test('un fallo de escritura devuelve Left con CacheFailure', () async {
      // Arrange
      final failing = RatesRepositoryImpl(
        local: RatesLocalDataSource(_FailingService()),
        remote: RatesRemoteDataSource(
          client: MockClient((_) async => http.Response('[]', 200)),
          baseUrl: 'http://localhost',
          publishableKey: 'de_prueba',
        ),
        network: _FakeNetworkInfo(),
      );

      // Act
      final result = await failing.selectRate(const CustomRate(1000));

      // Assert
      expect(result, isA<Left<Failure, Unit>>());
      expect(
        result.fold((failure) => failure, (_) => null),
        isA<CacheFailure>(),
      );
    });

    test(
      'sin internet no llama al remoto y devuelve NetworkFailure (D12)',
      () async {
        // Arrange
        var remoteCalls = 0;
        final offline = RatesRepositoryImpl(
          local: local,
          remote: RatesRemoteDataSource(
            client: MockClient((_) async {
              remoteCalls++;
              return http.Response('[]', 200);
            }),
            baseUrl: 'http://localhost',
            publishableKey: 'de_prueba',
          ),
          network: _FakeNetworkInfo(hasInternet: false),
        );

        // Act
        final result = await offline.fetchLatestRates();

        // Assert
        expect(remoteCalls, 0);
        expect(
          result.fold((failure) => failure, (_) => null),
          isA<NetworkFailure>(),
        );
      },
    );

    test('fallo HTTP con internet cae al cache guardado (D12)', () async {
      // Arrange
      var remoteCalls = 0;
      final repositoryWithHttpFailure = RatesRepositoryImpl(
        local: local,
        remote: RatesRemoteDataSource(
          client: MockClient((_) async {
            remoteCalls++;
            return http.Response('{"message":"boom"}', 500);
          }),
          baseUrl: 'http://localhost',
          publishableKey: 'de_prueba',
        ),
        network: _FakeNetworkInfo(),
      );
      await local.saveRates(<RateModel>[
        row,
      ], savedAt: DateTime.utc(2026, 12, 15));

      // Act
      final result = await repositoryWithHttpFailure.fetchLatestRates();

      // Assert
      expect(remoteCalls, 1);
      expect(result.isRight(), isTrue);
      final rows = result.fold((_) => <RateModel>[], (rows) => rows);
      expect(rows, <RateModel>[row]);
    });

    test(
      'fetchLatestRates escribe cache solo con respuesta válida y no con error',
      () async {
        // Arrange
        await local.saveRates(<RateModel>[
          row,
        ], savedAt: DateTime.utc(2026, 12, 15));
        final before = store.data[PreferencesService.ratesKey];

        final failingRemote = RatesRepositoryImpl(
          local: local,
          remote: RatesRemoteDataSource(
            client: MockClient(
              (_) async => http.Response('{"message":"boom"}', 500),
            ),
            baseUrl: 'http://localhost',
            publishableKey: 'de_prueba',
          ),
          network: _FakeNetworkInfo(),
        );

        // Act
        await failingRemote.fetchLatestRates();
        final afterError = store.data[PreferencesService.ratesKey];

        final okRemote = RatesRepositoryImpl(
          local: local,
          remote: RatesRemoteDataSource(
            client: MockClient(
              (_) async => http.Response(
                jsonEncode(<Map<String, dynamic>>[
                  <String, dynamic>{
                    'currency_code': 'EUR',
                    'currency_name': 'Euro',
                    'symbol': 'EUR',
                    'decimals': 2,
                    'type': 'oficial',
                    'rate_value': 900.0,
                    'source_code': 'bcv',
                    'source_name': 'BCV',
                    'source_url': 'https://www.bcv.org.ve',
                    'official': true,
                    'effective_from': '2026-11-04T04:00:00Z',
                    'fetched_at': '2026-11-04T01:10:00Z',
                  },
                ]),
                200,
              ),
            ),
            baseUrl: 'http://localhost',
            publishableKey: 'de_prueba',
          ),
          network: _FakeNetworkInfo(),
        );
        final result = await okRemote.fetchLatestRates();
        final afterSuccess = store.data[PreferencesService.ratesKey];

        // Assert
        expect(afterError, before);
        expect(result.isRight(), isTrue);
        expect(afterSuccess, isNot(before));
        final decoded = jsonDecode(afterSuccess!) as Map<String, dynamic>;
        final rows = decoded['rows'] as List<dynamic>;
        expect((rows.single as Map<String, dynamic>)['currency_code'], 'EUR');
      },
    );

    test(
      'fetchLatestRates no toca Mi tasa ni la devuelve en el catalogo (I-06)',
      () async {
        // Arrange: hay una "Mi tasa" guardada en su clave propia
        await local.saveCustomRate(1234.56);
        final customBefore = store.data[PreferencesService.customRateKey];

        final okRemote = RatesRepositoryImpl(
          local: local,
          remote: RatesRemoteDataSource(
            client: MockClient(
              (_) async => http.Response(
                jsonEncode(<Map<String, dynamic>>[
                  <String, dynamic>{
                    'currency_code': 'EUR',
                    'currency_name': 'Euro',
                    'symbol': 'EUR',
                    'decimals': 2,
                    'type': 'oficial',
                    'rate_value': 900.0,
                    'source_code': 'bcv',
                    'source_name': 'BCV',
                    'source_url': 'https://www.bcv.org.ve',
                    'official': true,
                    'effective_from': '2026-11-04T04:00:00Z',
                    'fetched_at': '2026-11-04T01:10:00Z',
                  },
                ]),
                200,
              ),
            ),
            baseUrl: 'http://localhost',
            publishableKey: 'de_prueba',
          ),
          network: _FakeNetworkInfo(),
        );

        // Act
        final result = await okRemote.fetchLatestRates();
        final customAfter = store.data[PreferencesService.customRateKey];
        final ratesJson = store.data[PreferencesService.ratesKey];

        // Assert
        expect(result.isRight(), isTrue);
        // Mi tasa no se escribe en cambiami.rates.v1
        final decoded = jsonDecode(ratesJson!) as Map<String, dynamic>;
        final codes = (decoded['rows'] as List<dynamic>)
            .map((row) => (row as Map<String, dynamic>)['currency_code'])
            .toSet();
        expect(codes, <String>{'EUR'});
        // La clave de Mi tasa no fue tocada
        expect(customAfter, customBefore);
        // Y no se puede reconstruir como CustomRate del catalogo
        expect(codes.contains('custom'), isFalse);
      },
    );
  });

  // D5: una preferencia huérfana cae a USD/oficial y se reescribe.
  group('RatesRepositoryImpl · selección huérfana', () {
    late _InMemoryStore store;
    late RatesLocalDataSource local;
    late RateModel usd;

    setUp(() {
      store = _InMemoryStore();
      local = RatesLocalDataSource(SharedPreferencesService(store));
      usd = RateModel(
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

    final cases =
        <
          ({
            String name,
            Map<String, dynamic> stored,
            bool withCatalog,
            bool expectFallback,
            bool expectEmission,
          })
        >[
          (
            name: 'moneda ausente del catálogo',
            stored: <String, dynamic>{
              'kind': 'catalog',
              'currencyCode': 'EUR',
              'type': 'oficial',
            },
            withCatalog: true,
            expectFallback: true,
            expectEmission: true,
          ),
          (
            name: 'Mi tasa sin valor guardado',
            stored: <String, dynamic>{'kind': 'custom'},
            withCatalog: true,
            expectFallback: true,
            expectEmission: true,
          ),
          (
            name: 'tipo desconocido',
            stored: <String, dynamic>{
              'kind': 'catalog',
              'currencyCode': 'USD',
              'type': 'desconocido',
            },
            withCatalog: true,
            expectFallback: true,
            expectEmission: true,
          ),
          (
            name: 'sin catálogo no emite tasa',
            stored: <String, dynamic>{
              'kind': 'catalog',
              'currencyCode': 'USD',
              'type': 'oficial',
            },
            withCatalog: false,
            expectFallback: false,
            expectEmission: false,
          ),
          (
            name: 'selección válida se conserva',
            stored: <String, dynamic>{
              'kind': 'catalog',
              'currencyCode': 'USD',
              'type': 'oficial',
            },
            withCatalog: true,
            expectFallback: false,
            expectEmission: true,
          ),
        ];

    for (final testCase in cases) {
      test(testCase.name, () async {
        // Arrange
        if (testCase.withCatalog) {
          await local.saveRates(<RateModel>[
            usd,
          ], savedAt: DateTime.utc(2026, 12, 15));
        }
        store.data[PreferencesService.selectedRateKey] = jsonEncode(
          testCase.stored,
        );
        final repository = RatesRepositoryImpl(
          local: local,
          remote: RatesRemoteDataSource(
            client: MockClient((_) async => http.Response('[]', 200)),
            baseUrl: 'http://localhost',
            publishableKey: 'de_prueba',
          ),
          network: _FakeNetworkInfo(),
        );
        final emissions = <SelectedRate>[];
        final subscription = repository.watchSelectedRate().listen(
          emissions.add,
        );

        // Act
        await Future<void>.delayed(Duration.zero);
        await subscription.cancel();

        // Assert
        if (testCase.expectEmission) {
          expect(emissions, <SelectedRate>[CatalogRate(usd)]);
        } else {
          expect(emissions, isEmpty);
        }
        final raw =
            jsonDecode(store.data[PreferencesService.selectedRateKey]!)!
                as Map<String, dynamic>;
        if (testCase.expectFallback) {
          expect(raw, <String, dynamic>{
            'kind': 'catalog',
            'currencyCode': 'USD',
            'type': 'oficial',
          });
        } else {
          expect(raw, testCase.stored);
        }
      });
    }
  });
}
