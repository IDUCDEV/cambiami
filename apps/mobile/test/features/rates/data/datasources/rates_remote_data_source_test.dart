import 'dart:convert';

import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/exceptions.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/core/utils/error_mapper.dart';
import 'package:cambiami/features/rates/data/datasources/rates_remote_data_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('RatesRemoteDataSource', () {
    const baseUrl = 'http://127.0.0.1:54321';
    const publishableKey = 'sb_publishable_de_prueba';

    final row = <String, dynamic>{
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

    test('GET usa la vista, el select y el order de DOMINIO §8', () async {
      // Arrange
      final client = MockClient((request) async {
        expect(request.method, 'GET');
        expect(request.url.path, '/rest/v1/rates_latest');
        expect(
          request.url.queryParameters['select'],
          'currency_code,currency_name,symbol,decimals,type,rate_value,'
          'source_code,source_name,source_url,official,'
          'effective_from,published_at,fetched_at,change_pct',
        );
        expect(
          request.url.queryParameters['order'],
          'official.desc,currency_code.asc,type.asc',
        );
        expect(request.headers['apikey'], publishableKey);
        expect(
          request.headers['Authorization'] ?? request.headers['authorization'],
          'Bearer $publishableKey',
        );
        expect(request.headers['Accept'], 'application/json');
        return http.Response(jsonEncode(<Object>[row]), 200);
      });
      final dataSource = RatesRemoteDataSource(
        client: client,
        baseUrl: baseUrl,
        publishableKey: publishableKey,
      );

      // Act
      final result = await dataSource.fetchLatestRates();

      // Assert
      expect(result, hasLength(1));
      expect(result.single.currencyCode, 'USD');
      expect(result.single.type, RateType.oficial);
      expect(result.single.value, 889.5754);
    });

    test('descarta filas con rate_value no positivo', () async {
      // Arrange
      final client = MockClient(
        (request) async => http.Response(
          jsonEncode(<Object>[
            <String, dynamic>{...row, 'rate_value': 0},
            <String, dynamic>{...row, 'rate_value': -1},
            row,
          ]),
          200,
        ),
      );
      final dataSource = RatesRemoteDataSource(
        client: client,
        baseUrl: '$baseUrl/',
        publishableKey: publishableKey,
      );

      // Act
      final result = await dataSource.fetchLatestRates();

      // Assert
      expect(result, hasLength(1));
      expect(result.single.value, 889.5754);
    });

    RatesRemoteDataSource dataSourceFor(
      Future<http.Response> Function(http.Request request) respond,
    ) {
      return RatesRemoteDataSource(
        client: MockClient(respond),
        baseUrl: baseUrl,
        publishableKey: publishableKey,
      );
    }

    test('401 y 403 mapean a ServerFailure sin copy del backend', () async {
      for (final code in <int>[401, 403]) {
        final dataSource = dataSourceFor(
          (_) async =>
              http.Response('{"message":"clave invalida secreta"}', code),
        );

        try {
          await dataSource.fetchLatestRates();
          fail('Se esperaba ServerException');
        } on ServerException catch (error) {
          // Assert
          expect(error.code, code);
          expect(error.detail, isNull);
          final failure = ErrorMapper.from(error);
          expect(failure, isA<ServerFailure>());
          final info = ErrorMapper.map(failure);
          expect(info.message, ErrorMapper.updateRates);
          expect(info.message, isNot(contains('secreta')));
          expect(info.canRetry, isFalse);
        }
      }
    });

    test('5xx y timeout mapean a NetworkFailure reintentable', () async {
      final datasources = <RatesRemoteDataSource>[
        dataSourceFor((_) async => http.Response('{"message":"boom"}', 500)),
        dataSourceFor((_) async => throw http.ClientException('timed out')),
      ];

      for (final dataSource in datasources) {
        try {
          await dataSource.fetchLatestRates();
          fail('Se esperaba NetworkException');
        } on NetworkException catch (error) {
          // Assert
          final failure = ErrorMapper.from(error);
          expect(failure, isA<NetworkFailure>());
          final info = ErrorMapper.map(failure);
          expect(info.message, ErrorMapper.updateRates);
          expect(info.message, isNot(contains('boom')));
          expect(info.canRetry, isTrue);
        }
      }
    });

    test('JSON invalido o sin forma de lista mapea a ParseFailure', () async {
      final bodies = <String>['{', '{}'];

      for (final body in bodies) {
        final dataSource = dataSourceFor((_) async => http.Response(body, 200));

        try {
          await dataSource.fetchLatestRates();
          fail('Se esperaba ParseException');
        } on ParseException catch (error) {
          // Assert
          final failure = ErrorMapper.from(error);
          expect(failure, isA<ParseFailure>());
          final info = ErrorMapper.map(failure);
          expect(info.message, ErrorMapper.updateRates);
          expect(info.canRetry, isFalse);
        }
      }
    });
  });
}
