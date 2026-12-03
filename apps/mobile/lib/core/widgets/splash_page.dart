import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_typography.dart';

import 'package:material_ui/material_ui.dart';

/// Pantalla de splash de Cambiami: puerta de arranque.
///
/// Muestra el emblema glossy a 160 px sobre el fondo inverso (`#29243D`)
/// con el nombre de la app, el tagline y la versión. Es puramente visual:
/// no contiene lógica de navegación ni temporizadores. `AppBootstrap`
/// decide cuánto tiempo se muestra y cuándo salir.
///
/// El emblema se carga desde `assets/emblems/emblem.png`. Ese asset debe
/// declararse en `apps/mobile/pubspec.yaml` bajo `flutter > assets` antes
/// de que la app compile.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgInverse,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emblema glossy a 160 px. Solo vive en el splash; nunca se usa
            // como icono de app ni a menos de 160 px (§3.3, DESIGN_SYSTEM.md).
            Image.asset(
              'assets/emblems/emblem.png',
              width: 160,
              height: 160,
            ),
            const SizedBox(height: 24),
            Text(
              'cambiami',
              style: AppTypography.h1.copyWith(
                color: AppColors.textOnInverse,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'La tasa, clara y al día.',
              style: AppTypography.body.copyWith(
                color: AppColors.textOnInverseSoft,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'v1.0 · TasaVE C.A.',
              style: AppTypography.body.copyWith(
                color: AppColors.textOnInverseSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
