import 'package:cambiami/core/router/pages/calculator_page.dart';
import 'package:cambiami/core/router/pages/information_page.dart';
import 'package:cambiami/core/router/pages/rates_page.dart';
import 'package:cambiami/core/router/pages/settings_page.dart';
import 'package:cambiami/core/widgets/app_tab_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Construye la configuración de navegación de Cambiami.
///
/// Es una función y no un singleton para que cada test parta de un router
/// nuevo, sin arrastrar la ubicación del test anterior.
GoRouter createAppRouter() {
  // El navigator raíz es el que queda por encima del shell. La ruta
  // `/informacion` lo usa como `parentNavigatorKey` para tapar la barra.
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return Stack(
            children: [
              navigationShell,
              Align(
                alignment: Alignment.bottomCenter,
                child: AppTabBar(
                  key: const Key('app_tab_bar'),
                  currentIndex: navigationShell.currentIndex,
                  onDestinationSelected: (index) => navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  ),
                ),
              ),
            ],
          );
        },
        branches: <StatefulShellBranch>[
          // Rama 1: Calculadora (`/`).
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/',
                builder: (context, state) => const CalculatorPage(),
              ),
            ],
          ),
          // Rama 2: Tasas (`/tasas`).
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/tasas',
                builder: (context, state) => const RatesPage(),
              ),
            ],
          ),
          // Rama 3: Configuración (`/configuracion`).
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: '/configuracion',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      // Ruta hermana del shell: se monta en el navigator raíz y lo tapa.
      GoRoute(
        path: '/informacion',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const InformationPage(),
      ),
    ],
  );
}
