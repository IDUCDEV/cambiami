import 'dart:async';

/// Orquesta el tiempo mínimo de splash antes de liberar la pantalla principal.
///
/// No lee cache de tasas ni datos remotos: esa responsabilidad pertenece a
/// `feature-rates` cuando se implemente.
class AppBootstrap {
  /// Tiempo mínimo que debe permanecer visible el splash.
  static const Duration minSplashDuration = Duration(milliseconds: 2000);

  /// Espera el tiempo mínimo de splash y completa cuando la app puede
  /// construir la pantalla principal.
  Future<void> initialize() async {
    await Future<void>.delayed(minSplashDuration);
  }
}
