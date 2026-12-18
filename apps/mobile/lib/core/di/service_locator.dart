import 'dart:async';

import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/di/service_locator.config.dart';
import 'package:cambiami/core/network/network_info.dart';
import 'package:cambiami/core/network/network_info_impl.dart';
import 'package:cambiami/features/rates/data/datasources/rates_local_data_source.dart';
import 'package:cambiami/features/rates/data/datasources/rates_remote_data_source.dart';
import 'package:cambiami/features/rates/data/repositories/rates_repository_impl.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:cambiami/features/rates/domain/usecases/clear_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/fetch_latest_rates.dart';
import 'package:cambiami/features/rates/domain/usecases/get_cached_rates.dart';
import 'package:cambiami/features/rates/domain/usecases/save_custom_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/select_rate.dart';
import 'package:cambiami/features/rates/domain/usecases/watch_selected_rate.dart';
import 'package:cambiami/features/rates/presentation/cubit/custom_rate_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_cubit.dart';
import 'package:cambiami/features/rates/presentation/cubit/selection_cubit.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

final GetIt getIt = GetIt.instance;

@InjectableInit()
Future<GetIt> configureDependencies() async {
  final configured = await getIt.init();
  if (!configured.isRegistered<NetworkInfo>()) {
    configured.registerLazySingleton<NetworkInfo>(
      NetworkInfoImpl.new,
      dispose: (network) {
        if (network is NetworkInfoImpl) {
          unawaited(network.dispose());
        }
      },
    );
  }
  if (!configured.isRegistered<http.Client>()) {
    configured.registerLazySingleton<http.Client>(http.Client.new);
  }
  _registerRatesModule(configured);
  return configured;
}

void _registerRatesModule(GetIt sl) {
  if (sl.isRegistered<RatesRepository>()) return;

  sl
    ..registerLazySingleton<RatesRemoteDataSource>(
      () => RatesRemoteDataSource(
        client: sl<http.Client>(),
        baseUrl: const String.fromEnvironment('SUPABASE_URL'),
        publishableKey:
            const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
      ),
    )
    ..registerLazySingleton<RatesLocalDataSource>(
      () => RatesLocalDataSource(sl<PreferencesService>()),
    )
    ..registerLazySingleton<RatesRepository>(
      () => RatesRepositoryImpl(
        remote: sl<RatesRemoteDataSource>(),
        local: sl<RatesLocalDataSource>(),
        network: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton(() => GetCachedRates(sl<RatesRepository>()))
    ..registerLazySingleton(() => FetchLatestRates(sl<RatesRepository>()))
    ..registerLazySingleton(() => WatchSelectedRate(sl<RatesRepository>()))
    ..registerLazySingleton(() => SelectRate(sl<RatesRepository>()))
    ..registerLazySingleton(() => SaveCustomRate(sl<RatesRepository>()))
    ..registerLazySingleton(() => ClearCustomRate(sl<RatesRepository>()))
    ..registerLazySingleton(
      () => RatesCubit(
        getCachedRates: sl<GetCachedRates>(),
        fetchLatestRates: sl<FetchLatestRates>(),
        networkInfo: sl<NetworkInfo>(),
      ),
    )
    ..registerLazySingleton(
      () => SelectionCubit(
        watchSelectedRate: sl<WatchSelectedRate>(),
        selectRate: sl<SelectRate>(),
        saveCustomRate: sl<SaveCustomRate>(),
        clearCustomRate: sl<ClearCustomRate>(),
      ),
    )
    ..registerFactory(
      () => CustomRateCubit(
        saveCustomRate: sl<SaveCustomRate>(),
        clearCustomRate: sl<ClearCustomRate>(),
      ),
    );
}
