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
    return this;
  }
}

class _$ExternalModule extends _i612.ExternalModule {}
