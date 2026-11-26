/// Almacenamiento de bajo nivel para pares clave/valor string.
///
/// Lo implementa un adaptador de SharedPreferencesWithCache en producción
/// y un doble en memoria en tests.
abstract class PreferencesStore {
  Future<void> setString(String key, String value);
  String? getString(String key);
  Future<void> remove(String key);
}
