// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:cambiami/core/data/local/preferences_service.dart' as _i1065;
import 'package:cambiami/core/data/local/preferences_store.dart' as _i57;
import 'package:cambiami/core/data/local/shared_preferences_service.dart'
    as _i915;
import 'package:cambiami/core/di/external_module.dart' as _i612;
import 'package:cambiami/core/domain/rate_status_resolver.dart' as _i182;
import 'package:cambiami/core/network/network_info.dart' as _i1008;
import 'package:cambiami/features/rates/domain/usecases/clear_custom_rate.dart'
    as _i308;
import 'package:cambiami/features/rates/domain/usecases/fetch_latest_rates.dart'
    as _i127;
import 'package:cambiami/features/rates/domain/usecases/get_cached_rates.dart'
    as _i276;
import 'package:cambiami/features/rates/domain/usecases/save_custom_rate.dart'
    as _i814;
import 'package:cambiami/features/rates/domain/usecases/select_rate.dart'
    as _i467;
import 'package:cambiami/features/rates/domain/usecases/watch_selected_rate.dart'
    as _i513;
import 'package:cambiami/features/rates/presentation/cubit/custom_rate_cubit.dart'
    as _i779;
import 'package:cambiami/features/rates/presentation/cubit/rates_cubit.dart'
    as _i194;
import 'package:cambiami/features/rates/presentation/cubit/selection_cubit.dart'
    as _i263;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final externalModule = _$ExternalModule();
    await gh.factoryAsync<_i57.PreferencesStore>(
      () => externalModule.preferencesStore,
      preResolve: true,
    );
    gh.lazySingleton<_i1065.PreferencesService>(
      () => _i915.SharedPreferencesService(gh<_i57.PreferencesStore>()),
    );
    gh.lazySingleton<_i263.SelectionCubit>(
      () => _i263.SelectionCubit(
        watchSelectedRate: gh<_i513.WatchSelectedRate>(),
        selectRate: gh<_i467.SelectRate>(),
        saveCustomRate: gh<_i814.SaveCustomRate>(),
        clearCustomRate: gh<_i308.ClearCustomRate>(),
      ),
    );
    gh.factory<_i779.CustomRateCubit>(
      () => _i779.CustomRateCubit(
        saveCustomRate: gh<_i814.SaveCustomRate>(),
        clearCustomRate: gh<_i308.ClearCustomRate>(),
      ),
    );
    gh.lazySingleton<_i194.RatesCubit>(
      () => _i194.RatesCubit(
        getCachedRates: gh<_i276.GetCachedRates>(),
        fetchLatestRates: gh<_i127.FetchLatestRates>(),
        networkInfo: gh<_i1008.NetworkInfo>(),
        resolver: gh<_i182.RateStatusResolver>(),
      ),
    );
    return this;
  }
}

class _$ExternalModule extends _i612.ExternalModule {}
