# Reporte de implementación · mobile-shell

- **Fecha:** 2026-12-04
- **Estado:** implementado y verificado en local
- **Verificación:** `flutter analyze --fatal-warnings --fatal-infos` sin issues;
  `flutter test` con 151/151; arranque en frío en Linux desktop con primer frame a
  231 ms y calculadora alrededor de 631 ms.

## Qué se construyó

| Área | Archivos |
|---|---|
| Tema por tokens | `core/theme/{app_colors,app_typography,app_spacing,app_radius,app_theme}.dart` |
| Formato es-VE | `core/formatters/es_ve_formatter.dart` |
| Errores | `core/error/{failures,exceptions}.dart`, `core/utils/error_mapper.dart` |
| Kernel | `core/domain/enums/{rate_type,rate_status}.dart`, `core/domain/rate_status_resolver.dart`, `core/constants/constants.dart` |
| Preferencias | `core/data/local/{preferences_service,preferences_store,shared_preferences_service,shared_preferences_store}.dart` |
| DI | `core/di/{service_locator,external_module}.dart` y `service_locator.config.dart` generado |
| Router y barra | `core/router/app_router.dart`, `core/router/pages/*`, `core/widgets/app_tab_bar.dart` |
| Arranque | `core/widgets/{app_bootstrap,splash_page}.dart`, `main.dart` |
| Localización | `l10n.yaml`, `lib/l10n/arb/{app_es.arb,app_localizations*.dart}` (generados) |
| Slice descartable | `features/example/` construido, probado y borrado con `make drop-feature` |
| Atajo de borrado | objetivo `drop-feature` en el `Makefile` de la raíz |

## Verificaciones ejecutadas

- `flutter pub get`: resuelve sin conflictos.
- `flutter gen-l10n`: genera `AppLocalizations` desde `app_es.arb`.
- `dart format --output=none --set-exit-if-changed lib test`: 0 cambios.
- `flutter analyze --fatal-warnings --fatal-infos`: 0 issues.
- `flutter test`: 151/151, incluidos formatter, errores, DI, router, barra,
  arranque y contraste.
- `flutter run -d linux --profile --trace-startup`: primer frame rasterizado a
  231 ms; con los 400 ms de splash, la calculadora queda por debajo de 1 s.
- `make drop-feature`: borró `features/example/` y `test/features/example/`,
  regeneró la DI y dejó `flutter analyze` y `flutter test` en verde.
- `grep` de emojis, hex fuera de `app_colors.dart` y textos de interfaz
  hardcodeados en `lib/`: sin resultados.

## Desviaciones respecto de `design.md` y `docs/`

1. **Localización con `material_ui`.** El proyecto usa
   `package:material_ui/material_ui.dart`. Los globales que genera `gen-l10n`
   desde `flutter_localizations` implementan otra familia de tipos, así que el
   locale `es` quedaba sin `MaterialLocalizations`. `main.dart` arma la lista con
   `AppLocalizations.delegate` más `GlobalMaterialLocalizations.delegates` del
   paquete `material_ui`. El splash, que se pinta antes de `MaterialApp`, se
   envuelve en `Localizations` para que `AppLocalizations.of` funcione.
2. **Archivos generados de l10n versionados.** Se quedan en `lib/l10n/arb/` sin
   `output-dir`; `l10n.yaml` agrega un `header` que silencia el aviso de
   deprecación de los globales de `flutter_localizations` en el código generado.
3. **Locale base `es`.** No se adoptó `es_VE`: el formateador define símbolos y
   patrones explícitos y no depende del locale del sistema.
4. **Duración del splash.** `AppBootstrap.minSplashDuration` quedó en 400 ms,
   como fijan la spec y `design.md`. Antes estaba en 2000 ms.
5. **Copy del splash.** `splashVersion` quedó en `v1.0 · TasaVE C.A.`, según
   `DESIGN_SYSTEM.md` §13.2.
6. **Slice descartable.** Se registró en DI y en la ruta `/debug/example` solo en
   debug. Se borró antes de cerrar el change, como pide la guía de cimiento. El
   objetivo `drop-feature` falla si quedan referencias fuera de
   `features/example/` (la DI generada se regenera automáticamente).
7. **Dependencias diferidas.** `internet_connection_checker_plus` no se agregó
   todavía: no hay feature que la consuma. Su cableado pertenece a `feature-rates`
   y al ADR 0008.
8. **Assets.** Se eliminó una entrada duplicada de `assets/emblems/emblem.png` en
   `pubspec.yaml`.

## Pendientes (fuera del alcance del change)

- Features reales `rates`, `calculator` y `settings`.
- `core/network/network_info.dart`, `core/services/cache_manager.dart`,
  `core/share/share_text_builder.dart`, `core/config/app_config.dart` y
  `core/common/usecase.dart`, que llegan con las features.
- Contenido real de la pantalla Información, textos legales y RIF.
- Iconos de launcher definitivos, signing de Android/iOS, flavors y CI.
- Medición de arranque en un dispositivo físico de gama baja; la referencia
  medida es Linux desktop.
- Migración a `es_VE` si el producto la pide.
