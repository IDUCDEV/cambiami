abstract class PreferencesService {
  // Las 4 claves permitidas (v1):
  static const String ratesKey = 'cambiami.rates.v1';
  static const String selectedRateKey = 'cambiami.selected_rate.v1';
  static const String customRateKey = 'cambiami.custom_rate.v1';
  static const String defaultCurrencyKey = 'cambiami.default_currency.v1';

  Future<void> write(String key, String value);
  Future<String?> read(String key);
  Future<void> remove(String key);
}
