import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/data/local/preferences_store.dart';
import 'package:cambiami/core/data/local/shared_preferences_service.dart';
import 'package:flutter_test/flutter_test.dart';

class InMemoryPreferencesStore implements PreferencesStore {
  final Map<String, String> data = <String, String>{};

  @override
  String? getString(String key) => data[key];

  @override
  Future<void> remove(String key) async {
    data.remove(key);
  }

  @override
  Future<void> setString(String key, String value) async {
    data[key] = value;
  }
}

void main() {
  group('SharedPreferencesService', () {
    late InMemoryPreferencesStore store;
    late SharedPreferencesService service;

    setUp(() {
      store = InMemoryPreferencesStore();
      service = SharedPreferencesService(store);
    });

    test('escribe y lee una clave válida', () async {
      await service.write(PreferencesService.ratesKey, '{"savedAt":"now"}');

      final value = await service.read(PreferencesService.ratesKey);

      expect(value, '{"savedAt":"now"}');
    });

    test('leer una clave válida no escrita devuelve null', () async {
      final value = await service.read(PreferencesService.selectedRateKey);

      expect(value, isNull);
    });

    test('rechaza escritura fuera de allowList sin dejar rastro', () async {
      await service.write('cambiami.hack.v1', 'boom');

      expect(store.data.containsKey('cambiami.hack.v1'), isFalse);
      expect(await service.read('cambiami.hack.v1'), isNull);
    });

    test('leer clave fuera de allowList devuelve null', () async {
      store.data['cambiami.hack.v1'] = 'boom';

      final value = await service.read('cambiami.hack.v1');

      expect(value, isNull);
    });

    test('descarta clave de versión vieja sin excepción', () async {
      store.data['cambiami.rates.v0'] = '{"old":true}';

      String? value;
      await expectLater(
        () async => value = await service.read('cambiami.rates.v0'),
        returnsNormally,
      );

      expect(value, isNull);
    });

    test('remove de clave válida elimina el valor', () async {
      await service.write(PreferencesService.defaultCurrencyKey, 'USD');
      await service.remove(PreferencesService.defaultCurrencyKey);

      expect(await service.read(PreferencesService.defaultCurrencyKey), isNull);
    });

    test('remove fuera de allowList no afecta claves válidas', () async {
      await service.write(PreferencesService.defaultCurrencyKey, 'USD');

      await service.remove('cambiami.hack.v1');

      expect(await service.read(PreferencesService.defaultCurrencyKey), 'USD');
    });
  });
}
