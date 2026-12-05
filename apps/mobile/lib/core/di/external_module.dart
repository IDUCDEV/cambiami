import 'package:cambiami/core/data/local/preferences_store.dart';
import 'package:cambiami/core/data/local/shared_preferences_store.dart';
import 'package:injectable/injectable.dart';

@module
abstract class ExternalModule {
  @preResolve
  Future<PreferencesStore> get preferencesStore =>
      SharedPreferencesStore.create();
}
