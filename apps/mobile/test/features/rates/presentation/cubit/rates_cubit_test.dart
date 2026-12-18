import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/domain/rate_status_resolver.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/core/network/network_info.dart';
import 'package:cambiami/features/rates/domain/usecases/fetch_latest_rates.dart';
import 'package:cambiami/features/rates/domain/usecases/get_cached_rates.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

class MockGetCachedRates extends Mock implements GetCachedRates;
class MockFetchLatestRates extends Mock implements FetchLatestRates;
class MockNetworkInfo extends Mock implements NetworkInfo;

Rate _rate({
  String code = 'USD',
  RateType type = RateType.oficial,
  DateTime? fetchedAt,
}) {
  return Rate(
    currencyCode: code,
    currencyName: code,
    symbol: r'$',
    decimals: 2,
    type: type,
    value: 100,
    sourceCode: 'bcv',
    sourceName: 'BCV',
    sourceUrl: 'https://bcv.org.ve',
    official: type == RateType.oficial,
    effectiveFrom: DateTime.utc(2026, 11, 3),
    fetchedAt: fetchedAt ?? DateTime.utc(2026, 11, 3, 1),
  );
}

void main() {
  group('RatesCubit', () {
    late MockGetCachedRates getCached;
    late MockFetchLatestRates fetchLatest;
    late MockNetworkInfo network;
    late StreamController<bool> connectivity;

    setUp(() {
      getCached = MockGetCachedRates();
      fetchLatest = MockFetchLatestRates();
      network = MockNetworkInfo();
      connectivity = StreamController<bool>.broadcast();
      when(() => network.onStatusChange).thenAnswer((_) => connectivity.stream);
      when(() => network.hasInternetAccess).thenAnswer((_) async => true);
    });

    tearDown(() async {
      await connectivity.close();
    });

    RatesCubit buildCubit() => RatesCubit(
      getCachedRates: getCached,
      fetchLatestRates: fetchLatest,
      networkInfo: network,
      resolver: RateStatusResolver(now: () => DateTime.utc(2026, 11, 3, 2)),
    );

    blocTest<RatesCubit, RatesState>(
      'load emite RatesLoading -> RatesLoaded (cache) -> RatesLoaded (remoto)',
      build: () {
        final cached = <Rate>[_rate()];
        final remote = <Rate>[
          _rate(fetchedAt: DateTime.utc(2026, 11, 3, 1, 30)),
        ];
        when(() => getCached()).thenAnswer((_) async => Right(cached));
        when(() => fetchLatest()).thenAnswer((_) async => Right(remote));
        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<RatesLoading>(),
        isA<RatesLoaded>()
            .having((s) => s.isRefreshing, 'refreshing', true)
            .having((s) => s.rates.first.currencyCode, 'code', 'USD'),
        isA<RatesLoaded>()
            .having((s) => s.isRefreshing, 'refreshing', false)
            .having((s) => s.rates.length, 'len', 1),
      ],
    );

    blocTest<RatesCubit, RatesState>(
      'refresh con datos muestra isRefreshing true y luego conserva filas',
      build: () {
        final rows = <Rate>[_rate()];
        when(() => getCached()).thenAnswer((_) async => Right(rows));
        when(() => fetchLatest()).thenAnswer((_) async => Right(rows));
        return buildCubit();
      },
      seed: () => RatesLoaded(
        rates: <Rate>[_rate()],
        status: RateStatus.alDia,
        fetchedAt: DateTime.utc(2026, 11, 3, 1),
      ),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        isA<RatesLoaded>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<RatesLoaded>().having((s) => s.isRefreshing, 'refreshing', false),
      ],
    );

    blocTest<RatesCubit, RatesState>(
      'refresco fallido con datos en pantalla conserva filas y marca '
      'sinConexion (D7)',
      build: () {
        when(() => getCached()).thenAnswer((_) async => const Right(<Rate>[]));
        when(() => fetchLatest())
            .thenAnswer((_) async => const Left(NetworkFailure()));
        return buildCubit();
      },
      seed: () => RatesLoaded(
        rates: <Rate>[_rate()],
        status: RateStatus.alDia,
        fetchedAt: DateTime.utc(2026, 11, 3, 1),
      ),
      act: (cubit) => cubit.refresh(),
      expect: () => [
        isA<RatesLoaded>().having((s) => s.isRefreshing, 'refreshing', true),
        isA<RatesLoaded>()
            .having((s) => s.isRefreshing, 'refreshing', false)
            .having((s) => s.status, 'status', RateStatus.sinConexion)
            .having((s) => s.rates.length, 'rows', 1),
      ],
    );

    test('escucha onStatusChange, refresca al recuperar internet y cancela en '
        'close (D12)', () async {
      final rows = <Rate>[_rate()];
      when(() => getCached()).thenAnswer((_) async => Right(rows));
      when(() => fetchLatest()).thenAnswer((_) async => Right(rows));

      final cubit = buildCubit();
      // poner estado cargado
      await cubit.load();
      clearInteractions(fetchLatest);
      when(() => fetchLatest()).thenAnswer((_) async => Right(rows));

      connectivity.add(true);
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      verify(() => fetchLatest()).called(1);

      await cubit.close();
      // tras close, no debe refrescar de nuevo
      clearInteractions(fetchLatest);
      connectivity.add(true);
      await Future<void>.delayed(Duration.zero);
      verifyNever(() => fetchLatest());
    });
  });
}
