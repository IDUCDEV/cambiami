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
import 'package:flutter_dotenv/flutter_dotenv.dart';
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
  if (!sl.isRegistered<RatesRemoteDataSource>()) {
    sl.registerLazySingleton<RatesRemoteDataSource>(
      () => RatesRemoteDataSource(
        client: sl<http.Client>(),
        baseUrl:
            dotenv.env['SUPABASE_URL'] ??
            const String.fromEnvironment('SUPABASE_URL'),
        publishableKey:
            dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ??
            dotenv.env['SUPABASE_ANON_KEY'] ??
            const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
      ),
    );
  }
  if (!sl.isRegistered<RatesLocalDataSource>()) {
    sl.registerLazySingleton<RatesLocalDataSource>(
      () => RatesLocalDataSource(sl<PreferencesService>()),
    );
  }
  if (!sl.isRegistered<RatesRepository>()) {
    sl.registerLazySingleton<RatesRepository>(
      () => RatesRepositoryImpl(
        remote: sl<RatesRemoteDataSource>(),
        local: sl<RatesLocalDataSource>(),
        network: sl<NetworkInfo>(),
      ),
    );
  }
  if (!sl.isRegistered<GetCachedRates>()) {
    sl.registerLazySingleton(() => GetCachedRates(sl<RatesRepository>()));
  }
  if (!sl.isRegistered<FetchLatestRates>()) {
    sl.registerLazySingleton(() => FetchLatestRates(sl<RatesRepository>()));
  }
  if (!sl.isRegistered<WatchSelectedRate>()) {
    sl.registerLazySingleton(() => WatchSelectedRate(sl<RatesRepository>()));
  }
  if (!sl.isRegistered<SelectRate>()) {
    sl.registerLazySingleton(() => SelectRate(sl<RatesRepository>()));
  }
  if (!sl.isRegistered<SaveCustomRate>()) {
    sl.registerLazySingleton(() => SaveCustomRate(sl<RatesRepository>()));
  }
  if (!sl.isRegistered<ClearCustomRate>()) {
    sl.registerLazySingleton(() => ClearCustomRate(sl<RatesRepository>()));
  }

  // Los cubits pueden quedar registrados por código generado obsoleto;
  // los re-registramos con sus dependencias reales del módulo.
  if (sl.isRegistered<RatesCubit>()) {
    // ignore: discarded_futures, unregister is sync in get_it here
    sl.unregister<RatesCubit>();
  }
  sl.registerLazySingleton(
    () => RatesCubit(
      getCachedRates: sl<GetCachedRates>(),
      fetchLatestRates: sl<FetchLatestRates>(),
      networkInfo: sl<NetworkInfo>(),
    ),
  );

  if (sl.isRegistered<SelectionCubit>()) {
    // ignore: discarded_futures, unregister is sync in get_it here
    sl.unregister<SelectionCubit>();
  }
  sl.registerLazySingleton(
    () => SelectionCubit(
      watchSelectedRate: sl<WatchSelectedRate>(),
      selectRate: sl<SelectRate>(),
      saveCustomRate: sl<SaveCustomRate>(),
      clearCustomRate: sl<ClearCustomRate>(),
    ),
  );

  if (sl.isRegistered<CustomRateCubit>()) {
    // ignore: discarded_futures, unregister is sync in get_it here
    sl.unregister<CustomRateCubit>();
  }
  sl.registerFactory(
    () => CustomRateCubit(
      saveCustomRate: sl<SaveCustomRate>(),
      clearCustomRate: sl<ClearCustomRate>(),
    ),
  );
}
