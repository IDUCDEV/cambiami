# Design

## Context

La app ya funciona y hay tres specs canónicas (`app-shell`, `collector`, `rates`), pero no existe ninguna capa que impida la degradación del gate.

Estado real verificado (2026-12-07):

- Toolchain: Flutter 3.50.0, Dart 3.14.0, Supabase CLI 3.5.0, Docker disponible, `genhtml` disponible, `gitleaks` no instalado.
- No existen `README.md`, `AGENTS.md`, `SECURITY.md`, `CONTRIBUTING.md`, `.editorconfig`, `.gitattributes` ni `.github/`.
- El `Makefile` raíz ya tiene `help`, `db-reset`, `test-db`, `fn-serve`, `collect`, `deploy` y `drop-feature`; no tiene `check` ni `doctor`.
- No existe `apps/mobile/Makefile`: todos los comandos deben quedar en la raíz.
- `.vscode/settings.json` está trackeado y contiene una ruta absoluta que no funciona en otra máquina.
- `.gitignore` raíz solo cubre entorno y logs; no cubre Flutter, IDE ni SO.
- `apps/mobile`: `very_good_analysis` 11, `build_runner` 2.16.1, `l10n.yaml` existente, código generado (`service_locator.config.dart`, `app_localizations*.dart`) ya versionado.
- Supabase local con 6 archivos pgTAP (`000`–`005`) y `seed.sql`; el CI no puede usar secretos.
- La rama de integración es `Develop`; `main` está atrás.
- `openspec/config.yaml` existe sin `context` ni `rules`.
- `docs/GUIA_DE_CIMIENTO.md` §3.6 y §5.6 fijan el espíritu del gate y una plantilla con `ci.yml` único.

Restricciones que condicionan el diseño: el CI debe correr sin secretos, un clon limpio debe poder pasar `make setup` y luego `make check-ci` sin leer documentación, y nada de este change toca `apps/mobile/lib/` ni `supabase/migrations/`.

## Goals / Non-Goals

**Goals:**

- Un `Makefile` raíz único y un gate de CI reproducible (`make check-ci`), con `make check` como loop local.
- Un único `Makefile` en la raíz como contrato ejecutable, sin Makefiles por app.
- Cuatro capas ejecutables: hook local, comando, CI y contrato escrito.
- Fail fast barato en PR: formato, análisis y tests sin base de datos.
- Que lo caro y destructivo (DB, historial, cobertura) quede separado y explícito.
- Documentar comandos, invariantes y prohibiciones para personas y agentes.
- Reproducibilidad desde un clon limpio y desde cero en CI.

**Non-Goals:**

- Cambiar comportamiento de la app o esquema de base de datos.
- CD, deploy automático, flavors, firma de release.
- Umbral numérico de cobertura.
- FVM obligatorio.
- Instalar `gitleaks` localmente como requisito.
- Features `rates`, `calculator`, `settings`; `fpdart`; `core/common/usecase.dart`.

## Decisions

### D1 · Validación de commits

**Decisión:** hook propio en `.githooks/commit-msg` (shell) activado con `core.hooksPath .githooks`, más `make commitlint` que valida el asunto del último commit. Tipos permitidos: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `build`, `perf`, `revert`. Formato `tipo(scope): descripción`, scope opcional en kebab-case, header máximo 100 caracteres. Exentos: `Merge`, `Revert`, `fixup!`, `squash!`. La convención completa, con tipos, scopes del repo, breaking changes y ejemplos válidos e inválidos, vive en `docs/CONVENTIONAL_COMMITS.md` y se enlaza desde `CONTRIBUTING.md` y `AGENTS.md`.

**Alternativa:** commitlint + husky, o un script interactivo tipo commitizen.

**Motivo:** un script de shell no añade toolchain Node a un repo Flutter, corre idéntico en local y en CI, y es el default de §3.6. La guía en Markdown da el recordatorio sin ejecutar nada ni preguntar en cada commit.

**Consecuencia:** cada clon necesita `make hooks`; `make doctor` detecta si `core.hooksPath` está mal configurado. `--no-verify` sigue siendo posible, pero `security.yml` o el PR lo exponen.

### D2 · Fijado de acciones de CI

**Decisión:** pin por tag mayor (`actions/checkout@v4`, `subosito/flutter-action@v2`, `supabase/setup-cli@v1`, `gitleaks/gitleaks-action@v2`, `actions/upload-artifact@v4`) ahora; SHA completo antes del primer workflow que use secretos o despliegue.

**Alternativa:** SHA desde el día uno.

**Motivo:** hoy no hay ningún secreto de despliegue en CI; el tag es legible y Dependabot lo mantiene vivo. §3.6 recomienda exactamente esta progresión.

**Consecuencia:** los tags son mutables; el riesgo queda acotado a workflows sin secretos y se revisa antes de cualquier deploy.

### D3 · Cobertura

**Decisión:** `mobile.yml` publica `apps/mobile/coverage/lcov.info` como artefacto (retención 30 días) y `make coverage` genera HTML local con `genhtml`. Sin umbral que bloquee.

**Alternativa:** umbral numérico (80 %) desde el inicio.

**Motivo:** el kernel aún no tiene tests estables; un umbral hoy fuerza tests de relleno y el gate pierde sentido.

**Consecuencia:** la cobertura se observa, no bloquea. Se revisa al cerrar `feature-rates`, no antes.

### D4 · Versión del SDK

**Decisión:** la versión vive en `apps/mobile/pubspec.yaml` (`sdk ^3.14.0`, `flutter >=3.50.0`); `make doctor` compara la toolchain instalada. Sin `.fvmrc`.

**Alternativa:** FVM obligatorio.

**Motivo:** una sola máquina de desarrollo con la versión correcta; FVM añade una capa que hoy no resuelve nada.

**Consecuencia:** el onboarding debe instalar Flutter 3.50/Dart 3.14; si entra una segunda máquina con otra versión, se reevalúa en otro change.

### D5 · Flavors

**Decisión:** ninguno por ahora; solo `debug` y `release`. Se deciden junto con el package id definitivo.

**Alternativa:** flavors desde ya (`dev`, `staging`, `prod`).

**Motivo:** sin package id ni firma, los flavors fijan nombres y rutas que habría que renombrar después.

**Consecuencia:** el CI no construye un release firmado y `build-apk` queda como herramienta local.

### D6 · `check`, `check-ci` y `db-check`

**Decisión:** `make check` = `format` + `analyze` + `test`; es el loop local y **escribe** el formato. `make check-ci` = `format-check` + `analyze` + `test`; no escribe y es lo que corre el CI. `make db-check` ejecuta `supabase start`, `supabase db reset` y `supabase test db`; es el único target destructivo y su nombre lo dice. No existe `check-all`: el gate completo se pide con `make check-ci db-check git-verify`, usando varios objetivos de Make en una sola invocación.

**Alternativa:** `check` sin escribir y `make format check` como loop; o `check-all` como alias del gate completo.

**Motivo:** `check` con formato se ajusta al flujo de desarrollo acordado (formatear → analizar → testear) y evita un segundo comando mental. El CI, en cambio, no puede mutar archivos: si formateara, un PR con formato sucio pasaría en verde. Por eso `check-ci` verifica sin escribir. El reset de base de datos no se esconde detrás de un alias neutro.

**Consecuencia:** `mobile.yml` ejecuta `make install` y después `make check-ci`; `db.yml` corre `db-check`; `security.yml` corre `git-verify`. `CONTRIBUTING.md` documenta que `check` arregla formato y que el gate de PR es `check-ci`.

### D7 · CD

**Decisión:** sin CD. Deploy manual documentado con `make deploy` (ya existente, requiere `SUPABASE_PROJECT_REF`).

**Alternativa:** deploy automático a Supabase al mergear en `Develop`.

**Motivo:** no hay staging ni auth; un deploy automático sin rollback convierte un merge en un incidente.

**Consecuencia:** archivar el change no publica nada; cuando exista entorno de staging se abre un change aparte.

### D8 · Detección de secretos

**Decisión:** dos capas. `git-verify` (local y CI) comprueba `.env` trackeados, patrones de secreto (`sb_secret_` de 20+ caracteres, `COLLECTOR_SECRET`, `SERVICE_ROLE_KEY`, JWT de Supabase) y errores de whitespace. `security.yml` añade gitleaks sobre historial completo con `fetch-depth: 0`.

**Alternativa:** solo gitleaks, o solo regex.

**Motivo:** `gitleaks` no está instalado local y la regex da feedback offline inmediato; gitleaks cubre entropía e historial. Las dos capas fallan por motivos distintos.

**Consecuencia:** hay que mantener los patrones de la regex cuando aparezcan nuevas claves; gitleaks puede requerir licencia si el repo pasa a organización.

### D9 · Base de datos en CI

**Decisión:** `db-check` con Supabase CLI (`supabase start` + `supabase db reset` + `supabase test db`) sobre el runner con Docker, usando `supabase/config.toml`, migraciones, `seed.sql` y los 6 pgTAP existentes.

**Alternativa:** Postgres propio con compose y extensiones instaladas a mano.

**Motivo:** reproduce el entorno real y reutiliza el target que ya usa el equipo; no añade infraestructura paralela.

**Consecuencia:** el job de DB tarda varios minutos y depende de imágenes de Supabase; no usa secretos ni toca el proyecto remoto.

### D10 · APK

**Decisión:** no se construye en PR ni en cada push a `Develop`. Solo `workflow_dispatch` manual (y, cuando exista release, por tag). `make build-apk` queda para local.

**Alternativa:** APK en cada PR o en cada push a `Develop`.

**Motivo:** el build es lento, no está firmado para release y no aporta al gate de corrección.

**Consecuencia:** el artefacto se genera a demanda; el CI no se convierte en una fábrica de APKs. Instalarlo en un dispositivo es `make apk-install`, solo local.

### D11 · Dependabot

**Decisión:** `pub` en `/apps/mobile` y `github-actions` en `/`, ejecución semanal (lunes), máximo 5 PRs abiertos. Ignorar `build_runner` hasta que el analyzer acepte la versión nueva.

**Alternativa:** actualizaciones diarias o Renovate.

**Motivo:** semanal reduce ruido sin dejar que el pin envejezca; `build_runner` está acoplado a la versión de Dart/analyzer y rompería la resolución.

**Consecuencia:** los PRs de dependencias pasan por `make check-ci`; el `ignore` se revisa al actualizar el SDK, no antes.

### D12 · Código generado

**Decisión:** `service_locator.config.dart` y `app_localizations*.dart` se versionan (hoy ya están trackeados). `make gen` y `make l10n` los regeneran; el CI los regenera y falla si `git diff --exit-code` detecta diferencias.

**Alternativa:** generar solo en CI y no versionar.

**Motivo:** un clon limpio compila sin correr `build_runner`, y el diff en CI detecta el código generado desactualizado.

**Consecuencia:** cada cambio de DI o l10n exige commitear el generado; nadie edita esos archivos a mano.

### D13 · Estructura de CI

**Decisión:** tres workflows independientes (`mobile.yml`, `db.yml`, `security.yml`) más `dependabot.yml`. Disparo en `pull_request` y `push` a `Develop`; `security.yml` además semanal. `permissions: contents: read` a nivel de workflow y `concurrency` por ref para cancelar ejecuciones viejas.

**Alternativa:** un único `ci.yml` con todos los jobs.

**Motivo:** los tiempos y las dependencias son distintos (mobile ~2–3 min, db ~5–10 min, security semanal); separarlos permite reejecutar solo lo que falló y aislar fallos de red de Supabase.

**Consecuencia:** `docs/GUIA_DE_CIMIENTO.md` §3.6 y §5.6 hablan de `ci.yml`; hay que actualizarlas en el bloque de cierre. El PR queda verde solo con los tres checks.

### D14 · Un solo Makefile

**Decisión:** todos los targets viven en el `Makefile` raíz. No existe `apps/mobile/Makefile`; los targets de Flutter entran al directorio con `cd apps/mobile && ...`.

**Alternativa:** `Makefile` raíz como orquestador + `apps/mobile/Makefile` con la implementación (lo que sugiere §6, Bloque 3 de la guía de práctica).

**Motivo:** quien usa el repo (persona o agente) aprende un solo archivo y un solo comando de entrada. Con un único Makefile no hay targets duplicados, no hay divergencia entre dos archivos y el `help` muestra todo lo ejecutable. Hoy solo hay una app real (`apps/web` está vacía).

**Consecuencia:** desde `apps/mobile` no se puede correr `make test`; se usa `make -C .. test` o se vuelve a la raíz. Si `apps/web` arranca, se reevalúa. Hay que ajustar el Bloque 3 de `REPO_GUARDRAILS_PISTAS.md`, que hoy exige un Makefile por app.

### D15 · Nombres de instalación

**Decisión:** `make install` resuelve dependencias (`flutter pub get`); instalar el APK en un dispositivo es `make apk-install`.

**Alternativa:** `install` = `adb install` del APK (como en el Makefile de Rifame) y `deps` para dependencias.

**Motivo:** en un repo Flutter `install` se lee como instalar dependencias; reservar `apk-install` para el dispositivo elimina la ambigüedad y evita ejecutar `adb` sin querer.

**Consecuencia:** `AGENTS.md` y `CONTRIBUTING.md` documentan ambos; `install` es idempotente y puede correr en CI, `apk-install` solo en local con un dispositivo conectado.

## Contracts

### Formato de commit

Guía completa: `docs/CONVENTIONAL_COMMITS.md`.

- `tipo(scope): descripción`, tipos `feat|fix|refactor|test|docs|chore|ci|build|perf|revert`.
- `scope` opcional, kebab-case (`core`, `rates`, `ci`).
- Header máximo 100 caracteres; cuerpo libre.
- Exentos: `Merge ...`, `Revert ...`, `fixup! ...`, `squash! ...`.

### `Makefile` raíz

Todos los targets viven aquí; los de Flutter se ejecutan con `cd apps/mobile && ...`.

| Target | Efecto |
|---|---|
| `help` | Lista los targets disponibles |
| `doctor` | Verifica Flutter 3.50, Dart 3.14, Supabase 3.5, Docker, `genhtml` y `core.hooksPath`; avisa si falta `gitleaks` |
| `install` | `cd apps/mobile && flutter pub get` (idempotente) |
| `deps` | Alias de `install` |
| `setup` | `install` + `gen` + `l10n` |
| `gen` | `cd apps/mobile && dart run build_runner build` (sin `--delete-conflicting-outputs`) |
| `l10n` | `cd apps/mobile && flutter gen-l10n` |
| `watch` | `cd apps/mobile && dart run build_runner watch` |
| `fix` | `cd apps/mobile && dart fix --apply` |
| `format` | Escribe formato en `lib` y `test` |
| `format-check` | Verifica formato sin escribir |
| `analyze` | `flutter analyze --fatal-warnings --fatal-infos` |
| `test` | `flutter test --coverage` |
| `coverage` | HTML con `genhtml` sobre `apps/mobile/coverage/lcov.info` |
| `check` | `format` + `analyze` + `test`; escribe formato |
| `check-ci` | `format-check` + `analyze` + `test`; no escribe |
| `db-start`, `db-stop`, `db-status`, `db-lint` | Supabase directo |
| `db-check` | `supabase start` + `db reset` + `test db`; destructivo, resetea la base local |
| `db-reset`, `test-db` | Se conservan tal cual |
| `git-verify` | `.env` trackeados, patrones de secreto y whitespace |
| `git-history` | Historial completo + gitleaks si está instalado |
| `commitlint` | Valida el asunto del último commit |
| `hooks` | `git config core.hooksPath .githooks` |
| `clean`, `run`, `run-linux`, `build-apk` | Flutter directo en `apps/mobile` |
| `apk-install` | `adb install -r` del APK; solo local con dispositivo |
| `fn-serve`, `collect`, `deploy`, `drop-feature` | Se conservan sin cambios de contrato |

### Recetas de uso

- Loop de desarrollo: `make check` (formatea, analiza y testea).
- Gate de PR / CI: `make check-ci` (no escribe archivos).
- Gate completo local: `make check-ci db-check git-verify`.
- Puesta a punto: `make setup` (dependencias + código generado + l10n).

### CI

| Workflow | Disparador | Qué corre | Permisos | Secretos |
|---|---|---|---|---|
| `mobile.yml` | `pull_request`, `push` a `Develop` | `make install` + `make check-ci`; sube `apps/mobile/coverage/lcov.info` | `contents: read` | Ninguno |
| `db.yml` | `pull_request`, `push` a `Develop` | `make db-check` | `contents: read` | Ninguno |
| `security.yml` | `pull_request`, `push` a `Develop`, semanal | `make git-verify` + gitleaks con `fetch-depth: 0` | `contents: read` | Ninguno |
| `dependabot.yml` | Semanal | Pub en `/apps/mobile`, Actions en `/` | — | — |

### Reglas duras

- Todos los targets viven en el `Makefile` raíz; no se crean Makefiles por app.
- Ningún workflow usa secretos de Supabase ni `COLLECTOR_SECRET`.
- `check` escribe formato; el CI usa `check-ci`, que no escribe.
- `db-check` es el único target destructivo: resetea la base local. `check`, `check-ci` y `git-verify` no la tocan.
- El gate completo no tiene alias: se ejecuta como `make check-ci db-check git-verify`.
- `gen` no usa `--delete-conflicting-outputs`.
- El CI invoca los mismos targets que el humano (`format-check`, `analyze`, `test`), no copias de comandos.
- El APK no se construye en PR.
- `security.yml` usa historial completo y falla ante cualquier hallazgo.

## Risks / Trade-offs

| Riesgo | Trade-off / Mitigación |
|---|---|
| Tags de acciones mutables | Se acepta ahora; SHA antes del primer deploy con secretos |
| `db-check` borra la DB local | Nombre explícito, separado de `check` y nunca dentro de un alias |
| `gitleaks-action` pide licencia en organizaciones | Si el repo pasa a org, se sustituye por el binario en un job con `fetch-depth: 0` |
| CI de DB lento o frágil | Se aísla en `db.yml`, con `concurrency` y timeout explícito |
| Código generado desactualizado | `gen`/`l10n` en CI + `git diff --exit-code` |
| Hook saltable con `--no-verify` | CI valida el mismo formato; el hook es comodidad, no la única capa |
| `build_runner` incompatible con analyzer nuevo | Dependabot lo ignora hasta actualizar el analyzer |
| Un solo Makefile crece y mezcla Flutter, DB y git | Se agrupa por secciones con `## ` y `make help`; si `apps/web` deja de estar vacía, se reevalúa |
| `check` local arregla el formato y puede ocultar deriva | El CI corre `check-ci`, que falla si el formato no está commiteado |
| Duplicación de lógica entre Makefile y CI | El CI solo invoca targets; la lógica vive en el Makefile |

## Open Questions

- Package id definitivo: bloquea flavors y firma, no este change.
- ¿Umbral de cobertura al cerrar `feature-rates`? Se decide con datos del artefacto.
- ¿Fecha para pasar acciones a SHA? Debe ser antes del primer workflow con secretos.
- ¿Se parte el Makefile por app cuando `apps/web` deje de estar vacía?

Resueltas:

- `IDUCDEV/cambiami` es una cuenta de usuario, no una organización: `gitleaks-action` no necesita licencia.
- §3.6/§5.6 y §9 de `GUIA_DE_CIMIENTO.md` se actualizan en este change, como último paso antes de validar (tarea 6.4).
