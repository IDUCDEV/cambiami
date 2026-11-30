import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/di/service_locator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  setUp(() async {
    // Arrange global: locator limpio y plataforma en memoria.
    await getIt.reset();
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  tearDown(() async {
    // Limpieza: ning�n test contamina al siguiente.
    await getIt.reset();
  });

  test('resuelve PreferencesService', () async {
    // Arrange
    await configureDependencies();

    // Act
    final service = getIt<PreferencesService>();

    // Assert
    expect(service, isA<PreferencesService>());
  });

  test('registra PreferencesService como lazySingleton', () async {
    // Arrange
    await configureDependencies();

    // Act
    final first = getIt<PreferencesService>();
    final second = getIt<PreferencesService>();

    // Assert
    expect(first, same(second));
  });
}
