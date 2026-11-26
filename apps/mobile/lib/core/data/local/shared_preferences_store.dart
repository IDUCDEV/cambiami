import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/data/local/preferences_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesStore implements PreferencesStore {
  SharedPreferencesStore(this._prefs);

  final SharedPreferencesWithCache _prefs;

  static Future<SharedPreferencesStore> create() async {
    final prefs = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(
        allowList: <String>{
          PreferencesService.ratesKey,
          PreferencesService.selectedRateKey,
          PreferencesService.customRateKey,
          PreferencesService.defaultCurrencyKey,
        },
      ),
    );
    return SharedPreferencesStore(prefs);
  }

  @override
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  @override
  String? getString(String key) => _prefs.getString(key);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}
