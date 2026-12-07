# Cambiami · app móvil

App Flutter de Cambiami. Usa Clean Architecture por feature, BLoC/Cubit para el
estado, GetIt + `injectable` para la inyección de dependencias, GoRouter para la
navegación y `gen-l10n` para las traducciones (es-VE).

## Arquitectura

- `lib/core/`: lo transversal que no es feature. Tema, router, DI, errores,
  formatters, bootstrap y widgets compartidos.
- `lib/features/<feature>/`: cada capacidad de producto con sus capas
  `domain/`, `data/` y `presentation/`. Hoy `features/` está vacío: las features
  `rates`, `calculator` y `settings` se incorporan con sus propios changes.
- `lib/l10n/arb/`: plantillas y código generado de localización.
- `lib/core/di/service_locator.config.dart`: DI generada por `build_runner`.

Regla de corte: si borras `features/<feature>/`, la app sigue compilando y el
resto de las features no cambia. Lo transversal va en `core/`.

## Estructura

```text
lib/
  core/
    constants/   Umbrales y constantes de dominio
    data/        Servicios locales y de red compartidos
    di/          GetIt + injectable (config generada)
    domain/      Reglas transversales (frescura de tasas)
    error/       Excepciones y failures
    formatters/  Formato es-VE
    router/      GoRouter y páginas del armazón
    theme/       Colores, spacing, radios y tipografía
    utils/       Mapeo de errores
    widgets/     Splash, tab bar y bootstrap
  l10n/arb/      ARB y localizaciones generadas
  main.dart      Arranque y MaterialApp
test/            Tests de core por carpeta
```

## Comandos

Todos se ejecutan desde la raíz del repositorio; no hay un `Makefile` dentro de
`apps/mobile`.

| Comando | Qué hace |
|---|---|
| `make install` | Instala dependencias |
| `make setup` | Dependencias + DI + l10n |
| `make run` | Arranca la app |
| `make run-linux` | Arranca en Linux |
| `make check` | Formatea, analiza y testea (loop local) |
| `make check-ci` | Verifica sin escribir (lo que corre el CI) |
| `make analyze` | Analyzer con warnings e infos fatales |
| `make test` | Tests con cobertura |
| `make gen` | Regenera `service_locator.config.dart` |
| `make l10n` | Regenera `app_localizations*.dart` |
| `make build-apk` | APK de release |
| `make apk-install` | Instala el APK en un dispositivo |

Desde `apps/mobile` puedes usar `make -C .. <target>`.

## Código generado

`service_locator.config.dart` y `app_localizations*.dart` están versionados para
que un clon limpio compile sin correr `build_runner`. No los edites a mano:

```bash
make gen
make l10n
```

El CI los regenera y falla si el resultado difiere de lo commiteado.

## Convenciones

- Estilo: `very_good_analysis` (ver `analysis_options.yaml`) e indentación de 2
  espacios.
- Formato: `make format` antes de commitear; el CI usa `make format-check`.
- Commits: `docs/CONVENTIONAL_COMMITS.md`.
- Tests: junto al código que cubren, con `bloc_test` y `mocktail`.
