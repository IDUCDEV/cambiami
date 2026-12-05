import 'package:cambiami/core/widgets/app_bootstrap.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppBootstrap', () {
    test('initialize espera al menos minSplashDuration', () async {
      // Arrange: registrar el instante de inicio.
      final inicio = DateTime.now();
      final bootstrap = AppBootstrap();

      // Act: ejecutar el tiempo mínimo de splash.
      await bootstrap.initialize();
      final transcurrido = DateTime.now().difference(inicio);

      // Assert: el tiempo transcurrido es mayor o igual al mínimo declarado.
      expect(
        transcurrido,
        greaterThanOrEqualTo(AppBootstrap.minSplashDuration),
      );
    });
  });
}
