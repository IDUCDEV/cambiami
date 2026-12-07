# Cambiami

App móvil para consultar y convertir tasas de cambio (USD, EUR, USDT) a bolívares,
con datos oficiales (BCV) y P2P. Flutter para la app y Supabase para el backend.

> Producto y dominio: `docs/PLAN_DE_DESARROLLO.md`, `docs/DOMINIO.md` y
> `docs/FEATURES.md`.
> Contrato para personas y agentes: `AGENTS.md` y `CONTRIBUTING.md`.

## Requisitos

| Herramienta | Versión | Para qué |
|---|---|---|
| Flutter | 3.50.0 | Compilar y testear la app |
| Dart | 3.14.0 | Toolchain de la app |
| Make y git | recientes | Contrato de comandos y control de versiones |
| Supabase CLI | 3.5.0 | Base local, migraciones y pgTAP |
| Docker | activo | Contenedores de Supabase local |
| `genhtml` (`lcov`) | cualquiera reciente | `make coverage` |

`gitleaks` es opcional: solo lo usa `make git-history`. `adb` solo hace falta para
`make apk-install`.

Comprueba la toolchain con:

```bash
make doctor
```

## Puesta a punto

```bash
git clone https://github.com/IDUCDEV/cambiami.git
cd cambiami
make doctor     # verifica versiones y Docker
make hooks      # activa .githooks/commit-msg
make setup      # dependencias + DI + l10n
make check-ci   # formato, análisis y tests sin escribir
```

`make setup` es idempotente. El código generado
(`service_locator.config.dart`, `app_localizations*.dart`) está versionado: si
cambia la DI o las traducciones, se commitea el resultado de `make gen` y
`make l10n`.

## Arrancar la app

```bash
make run          # dispositivo por defecto
make run-linux    # escritorio Linux
```

Para el backend local:

```bash
make db-start     # levanta Supabase local
make fn-serve     # sirve la Edge Function con supabase/functions/.env
make collect COLLECTOR_SECRET=<secreto>   # invoca el colector
```

## Comandos

Todos viven en el único `Makefile` de la raíz. `make help` los lista agrupados.

### Preparación

| Comando | Qué hace |
|---|---|
| `make install` | `flutter pub get` |
| `make setup` | `install` + `gen` + `l10n` |
| `make gen` | Regenera la DI con `build_runner` |
| `make l10n` | Regenera las localizaciones |
| `make watch` | `build_runner watch` |
| `make fix` | `dart fix --apply` |

### Calidad

| Comando | Qué hace |
|---|---|
| `make check` | Loop local: formatea, analiza y testea (escribe) |
| `make check-ci` | Gate de PR: verifica formato, analiza y testea (no escribe) |
| `make format` | Escribe el formato en `lib` y `test` |
| `make format-check` | Falla si hay formato sucio |
| `make analyze` | `flutter analyze` con warnings e infos fatales |
| `make test` | `flutter test --coverage` |
| `make coverage` | HTML en `apps/mobile/coverage/html/index.html` |

### Base de datos

| Comando | Qué hace |
|---|---|
| `make db-start` / `db-stop` | Levanta o detiene Supabase local |
| `make db-status` | Estado y claves locales |
| `make db-lint` | Linter de esquema |
| `make db-reset` | **Destructivo:** recrea la base local con migraciones y seed |
| `make test-db` | Corre los pgTAP sobre la base actual |
| `make db-check` | **Destructivo:** `start` + `reset` + pgTAP |

`db-check` es el único target que resetea la base. No lo mezcles con el loop de
desarrollo ni lo uses contra un proyecto remoto.

### Git y build

| Comando | Qué hace |
|---|---|
| `make hooks` | Activa `core.hooksPath=.githooks` |
| `make commitlint` | Valida el asunto del último commit |
| `make git-verify` | Busca `.env` trackeados, secretos y whitespace |
| `make git-history` | Revisa el historial (gitleaks si está instalado) |
| `make build-apk` | APK de release en local |
| `make apk-install` | `adb install -r` del APK |
| `make clean` | Borra `build/` y `coverage/` |

## Gate de verificación

- Desarrollo: `make check`.
- PR / CI: `make check-ci` (no modifica archivos).
- Gate completo local: `make check-ci db-check git-verify`.

CI corre tres workflows independientes: `mobile` (`make check-ci`), `db`
(`make db-check`) y `security` (`make git-verify` + gitleaks). Ninguno usa
secretos de Supabase.

## Estructura

```text
apps/mobile/     App Flutter (Clean Architecture + BLoC/Cubit)
supabase/        Migraciones, seed, pgTAP y Edge Function
docs/            Dominio, plan, ADRs, guías y bitácora
openspec/        Changes y specs canónicas
design/          Sistema de diseño
Makefile         Contrato ejecutable único
```

## Contribuir

- Convención de commits: `docs/CONVENTIONAL_COMMITS.md`.
- Flujo de ramas, PR y OpenSpec: `CONTRIBUTING.md`.
- Reporte de seguridad: `SECURITY.md`.
