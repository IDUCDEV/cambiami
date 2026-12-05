import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/data/local/preferences_store.dart';
import 'package:injectable/injectable.dart';

@LazySingleton(as: PreferencesService)
class SharedPreferencesService implements PreferencesService {
  SharedPreferencesService(this._store);

  final PreferencesStore _store;

  static const Set<String> allowList = <String>{
    PreferencesService.ratesKey,
    PreferencesService.selectedRateKey,
    PreferencesService.customRateKey,
    PreferencesService.defaultCurrencyKey,
  };

  bool _isAllowed(String key) => allowList.contains(key);

  @override
  Future<void> write(String key, String value) async {
    if (!_isAllowed(key)) return;
    await _store.setString(key, value);
  }

  @override
  Future<String?> read(String key) async {
    if (!_isAllowed(key)) return null;
    return _store.getString(key);
  }

  @override
  Future<void> remove(String key) async {
    if (!_isAllowed(key)) return;
    await _store.remove(key);
  }
}
