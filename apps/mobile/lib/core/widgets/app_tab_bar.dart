import 'package:cambiami/core/theme/app_colors.dart';
import 'package:cambiami/core/theme/app_radius.dart';
import 'package:cambiami/core/theme/app_spacing.dart';
import 'package:cambiami/core/theme/app_theme.dart';
import 'package:cambiami/core/theme/app_typography.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'package:material_ui/material_ui.dart';

/// Barra inferior flotante de Cambiami con tres destinos y FAB central.
///
/// Es un widget puro: recibe [currentIndex] y [onDestinationSelected], dibuja
/// y avisa qué zona se tocó. No conoce `GoRouter` ni GetIt.
///
/// Orden visual: Tasas (izquierda, índice 1) | Calculadora (centro, índice 0)
/// | Configuración (derecha, índice 2).
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  });

  /// Índice de la rama activa: 0 = Calculadora, 1 = Tasas, 2 = Configuración.
  final int currentIndex;

  /// Callback emitido cuando el usuario toca una zona de la barra.
  final void Function(int) onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Alto total 88 = 16 de overhang del FAB + 72 de barra visible.
    // Ancho del canvas de referencia del golden: 390.
    return SizedBox(
      height: AppSpacing.fabOverhang + AppSpacing.tabBarHeight, // 88
      width: 390,
      // Insets laterales de la barra flotante: 16 a cada lado.
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.tabBarInsetH,
          right: AppSpacing.tabBarInsetH,
        ),
        child: Stack(
          children: [
            // Capa inferior: pill de la barra, alineada al fondo.
            Align(
              alignment: Alignment.bottomCenter,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Container(
                  key: const Key('app_tab_bar_pill'),
                  height: AppSpacing.tabBarHeight, // 72
                  decoration: const BoxDecoration(
                    color: AppColors.bgSurface,
                    boxShadow: AppShadows.floating,
                  ),
                  // Padding interno [0, 6, 6, 6] → contenido 346 × 66.
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 6,
                      right: 6,
                      bottom: 6,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Zona izquierda: Tasas (índice 1).
                        _zonaLateral(
                          key: const Key('tab_tasas'),
                          index: 1,
                          icon: LucideIcons.trendingUp,
                          label: l10n.tabRates,
                          isActive: currentIndex == 1,
                        ),
                        // Zona centro: espacio reservado 72 × 66.
                        // El FAB y su label viven en una capa superior para
                        // poder sobresalir 16 px por encima de la barra.
                        const SizedBox(width: 72, height: 66),
                        // Zona derecha: Configuración (índice 2).
                        _zonaLateral(
                          key: const Key('tab_configuracion'),
                          index: 2,
                          icon: LucideIcons.settings,
                          label: l10n.tabSettings,
                          isActive: currentIndex == 2,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Capa superior: FAB central y su label, centrados horizontalmente.
            // Se dibuja sobre el pill para no ser recortado por el ClipRRect.
            Positioned(
              top: 0,
              left: (390 - 2 * AppSpacing.tabBarInsetH - 72) / 2,
              child: _fabConLabel(
                key: const Key('fab_calculadora_stack'),
                index: 0,
                label: l10n.tabCalculator,
                isActive: currentIndex == 0,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Zona lateral de 137 × 66: icono de 24 px arriba, label de 11 px abajo.
  ///
  /// El [GestureDetector] emite [index] a través de [onDestinationSelected].
  Widget _zonaLateral({
    required Key key,
    required int index,
    required IconData icon,
    required String label,
    required bool isActive,
  }) {
    return SizedBox(
      key: key,
      width: 137,
      height: 66,
      child: GestureDetector(
        onTap: () {
          // si necesitas validar algo antes de navegar, hazlo aquí.
          onDestinationSelected(index);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive
                  ? AppColors.brandPrimary
                  : AppColors.textSecondary,
            ),
            const SizedBox(height: 2), // gap icono-label
            Text(
              label,
              style: AppTypography.micro.copyWith(
                fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                color: isActive
                    ? AppColors.brandPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// FAB circular 60 × 60 con su label "Calculadora" debajo.
  ///
  /// El FAB mide 60 px y sobresale 16 px por encima de la barra. El label va
  /// centrado debajo del círculo.
  Widget _fabConLabel({
    required Key key,
    required bool isActive,
    required int index,
    required String label,
  }) {
    return SizedBox(
      key: key,
      width: 72,
      height:
          AppSpacing.fabOverhang +
          AppSpacing.fabSize +
          AppTypography.micro.fontSize!.ceil(), // 16 + 60 + 11 = 87
      child: GestureDetector(
        onTap: () {
          onDestinationSelected(index);
        },
        child: Stack(
          children: [
            // FAB circular 60 × 60.
            Positioned(
              top: 0,
              child: Container(
                key: const Key('fab_calculadora'),
                width: AppSpacing.fabSize, // 60
                height: AppSpacing.fabSize, // 60
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive
                      ? AppColors.brandPrimary
                      : AppColors.bgBrandSoft,
                ),
                child: Icon(
                  LucideIcons.calculator,
                  size: 28,
                  color: isActive
                      ? AppColors.textOnBrand
                      : AppColors.brandPrimary,
                ),
              ),
            ),
            // Label de Calculadora debajo del FAB.
            Positioned(
              top: AppSpacing.fabOverhang + AppSpacing.fabSize, // 76
              child: Text(
                label,
                style: AppTypography.micro.copyWith(
                  fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
                  color: isActive
                      ? AppColors.brandPrimary
                      : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
