# Tasks

## 1. Makefile raíz

- [x] 1.1 Crear el `Makefile` raíz con `SHELL`, `MOBILE`, `SUPABASE`, colores y `help` agrupado con `##@`; conservar `help`, `db-reset`, `test-db`, `fn-serve`, `collect`, `deploy` y `drop-feature` · Verificación: `make help` lista todos los targets por sección y `make -n db-reset` sigue apuntando a `supabase db reset`
- [x] 1.2 Añadir dependencias y código generado: `install`, `deps`, `setup`, `gen`, `l10n`, `watch`, `fix` · Verificación: `make setup` termina sin error y `git status --short` no muestra cambios inesperados en `service_locator.config.dart` ni en `app_localizations*.dart`
- [x] 1.3 Añadir calidad: `format`, `format-check`, `analyze`, `test`, `coverage` · Verificación: `make format-check analyze test` sale con exit 0 y `make coverage` genera `apps/mobile/coverage/html/index.html`
- [x] 1.4 Normalizar el formato existente: ejecutar `make format` una vez y commitear solo los cambios de formato · Verificación: `make format-check` pasa sobre un árbol limpio
- [x] 1.5 Añadir `check` (format + analyze + test, escribe) y `check-ci` (format-check + analyze + test, no escribe) con `analyze --fatal-warnings --fatal-infos` · Verificación: con un archivo mal formateado, `make check-ci` falla y `make check` lo corrige y termina en verde
- [x] 1.6 Añadir ejecución y build: `run`, `run-linux`, `build-apk`, `apk-install`, `clean` · Verificación: `make clean` borra `build/` y `coverage/` sin tocar fuentes, y `make -n apk-install` invoca `adb install -r`
- [x] 1.7 Añadir Supabase: `db-start`, `db-stop`, `db-status`, `db-lint`, `db-reset`, `test-db`, `db-check` · Verificación: con Docker activo, `make db-check` ejecuta los 6 pgTAP de `supabase/tests/` y termina en verde
- [x] 1.8 Añadir git: `hooks`, `commitlint`, `git-verify`, `git-history` · Verificación: `make hooks` deja `git config core.hooksPath` en `.githooks` y `make git-verify` pasa en un árbol limpio
- [x] 1.9 Añadir `doctor`: Flutter 3.50, Dart 3.14, Supabase 3.5, Docker, `genhtml` y `core.hooksPath`; avisa si falta `gitleaks` · Verificación: `make doctor` muestra cada herramienta y falla si se oculta Docker o `genhtml` del `PATH`

## 2. Commits

- [x] 2.1 Crear `.githooks/commit-msg` ejecutable con tipos permitidos, formato `tipo(scope): descripción`, header máximo 100 y exentos `Merge`, `Revert`, `fixup!`, `squash!` · Verificación: `.githooks/commit-msg /tmp/msg-invalido` falla y `.githooks/commit-msg /tmp/msg-valido` pasa
- [x] 2.2 Integrar el hook con `make hooks` y `make commitlint` (valida el asunto del último commit) · Verificación: `make hooks` seguido de `git config core.hooksPath` devuelve `.githooks`, y `make commitlint` falla o pasa según el mensaje del último commit
- [x] 2.3 Mantener `docs/CONVENTIONAL_COMMITS.md` como guía de consulta (tipos, scopes del repo, cuerpo, breaking changes y ejemplos válidos e inválidos) y verificar que coincide con el hook · Verificación: los ejemplos marcados como válidos pasan `.githooks/commit-msg` y los marcados como inválidos fallan

## 3. Higiene y documentación

- [x] 3.1 Crear `.editorconfig` con charset UTF-8, LF, indentación de 2 espacios y tabulación para `Makefile` · Verificación: el archivo existe y declara `[\*.{dart,yaml,yml,md}]` con `indent_style = space` y `[Makefile]` con `indent_style = tab`
- [x] 3.2 Crear `.gitattributes` con `* text=auto eol=lf`, `.dart`/`.yaml` como texto y binarios declarados · Verificación: `git check-attr text eol -- apps/mobile/pubspec.yaml` devuelve `text` y `eol: lf`
- [x] 3.3 Ampliar `.gitignore` con Flutter, IDE, Android/iOS local, cobertura y sistema operativo, sin perder las reglas actuales de entorno · Verificación: `git status --short` no muestra `.env`, `coverage/`, `.idea/` ni `*.iml` tras `make coverage`
- [x] 3.4 Destrackear `.vscode/settings.json` y añadir `.vscode/` al `.gitignore` · Verificación: `git ls-files .vscode` no devuelve nada
- [x] 3.5 Reescribir `README.md` raíz con requisitos, `make setup`, `make check`, `make check-ci`, `make db-check` y arranque de la app · Verificación: en un clon limpio se puede seguir el README hasta `make check-ci` sin leer otro archivo
- [x] 3.6 Reemplazar `apps/mobile/README.md` (boilerplate de Flutter) por arquitectura, estructura de carpetas y comandos reales · Verificación: `grep -rn "A new Flutter project" apps/mobile/README.md` no devuelve nada y el README cita `make check`
- [x] 3.7 Crear `SECURITY.md` con superficie de secretos (`.env`, `COLLECTOR_SECRET`, service role), rotación y canal de reporte · Verificación: el archivo cubre secretos, rotación y reporte
- [x] 3.8 Crear `CONTRIBUTING.md` con rama `Develop`, convención de commits (enlace a `docs/CONVENTIONAL_COMMITS.md`), `make hooks`, `check` vs `check-ci`, `db-check` destructivo, Makefile único y flujo OpenSpec · Verificación: cada comando citado existe en `make help` y el enlace a la guía de commits resuelve
- [x] 3.9 Crear `docs/BITACORA.md` con la plantilla de prueba de fuego (capa, prueba, resultado esperado, resultado real, fecha) · Verificación: la plantilla tiene una fila por capa (hook, comando, CI, contrato)

## 4. Contrato para agentes

- [x] 4.1 Crear `AGENTS.md` con stack y versiones, estructura, contrato del Makefile, invariantes, prohibiciones, flujo OpenSpec, fuentes de verdad (incluida `docs/CONVENTIONAL_COMMITS.md`) y verificación antes de terminar · Verificación: un agente nuevo responde «qué comando valida el PR» citando `check-ci` y `grep -n "check-ci" AGENTS.md` devuelve resultado
- [x] 4.2 Añadir `context` y `rules` a `openspec/config.yaml` (stack, rama `Develop`, reglas por artefacto: proposal sin código, design con alternativa y motivo, tasks con verificación) · Verificación: `openspec instructions proposal --change repo-guardrails --json` incluye el contexto y las reglas escritas

## 5. CI y Dependabot

- [x] 5.1 Crear `.github/workflows/mobile.yml` con disparo en `pull_request` y `push` a `Develop`, `permissions: contents: read`, `concurrency`, `make install` + `make check-ci` y subida de `apps/mobile/coverage/lcov.info` · Verificación: el YAML se parsea sin error y declara esos disparadores, permisos y pasos
- [x] 5.2 Añadir a `mobile.yml` la regeneración de código y l10n con fallo ante diff (`make gen`, `make l10n`, `git diff --exit-code`) · Verificación: el workflow incluye los tres pasos y falla en local al simularlo con un generado desactualizado
- [x] 5.3 Crear `.github/workflows/db.yml` con disparo en `pull_request` y `push` a `Develop`, `permissions: contents: read` y `make db-check` · Verificación: el YAML se parsea y el job no referencia ningún secreto
- [x] 5.4 Crear `.github/workflows/security.yml` con `pull_request`, `push` a `Develop` y `schedule` semanal; `fetch-depth: 0`, `make git-verify` y `gitleaks-action` · Verificación: el YAML declara `fetch-depth: 0`, el cron semanal y ningún secreto salvo `GITHUB_TOKEN` si hiciera falta
- [x] 5.5 Crear `.github/dependabot.yml` con `pub` en `/apps/mobile` y `github-actions` en `/`, semanal, límite 5 y `ignore` de `build_runner` · Verificación: el YAML declara ambos ecosistemas, el calendario semanal y el ignore
- [x] 5.6 Crear `.github/pull_request_template.md` con checklist de `make check-ci`, tests, sin secretos y change de OpenSpec enlazado · Verificación: el archivo existe y GitHub lo muestra al abrir un PR
- [x] 5.7 Verificar estáticamente que ningún workflow usa secretos de Supabase ni `COLLECTOR_SECRET` · Verificación: `grep -rn "secrets\." .github/workflows` solo muestra `secrets.GITHUB_TOKEN` si aparece

## 6. Integración y cierre

- [x] 6.1 Ejecutar la prueba de fuego local: mensaje inválido/válido en el hook, formato roto, warning de analyzer, test roto y `make doctor` · Verificación: cada capa se comporta como espera `docs/BITACORA.md` y se registra con fecha y evidencia
- [x] 6.2 Abrir un PR de prueba a `Develop` con un test roto y confirmar que `mobile.yml` queda en rojo; corregirlo y confirmar verde · Verificación: el check `mobile` cambia de rojo a verde en el mismo PR sin mergear
- [x] 6.3 Abrir un PR de prueba con un pgTAP roto y confirmar que `db.yml` queda en rojo; corregirlo y confirmar verde · Verificación: el check `db` cambia de rojo a verde en el mismo PR
- [x] 6.4 Abrir un PR de prueba con un `sb_secret_` falso de 20+ caracteres y confirmar que `security.yml` queda en rojo · Verificación: el check `security` falla y el secreto falso no se mergea
- [x] 6.5 Actualizar `docs/GUIA_DE_CIMIENTO.md` §3.6, §5.6 y §9: tres workflows en vez de `ci.yml`, `check-ci` en vez de `check-all`, `install` para dependencias y `apk-install` para el dispositivo · Verificación: `grep -rn "check-all" docs/GUIA_DE_CIMIENTO.md` no devuelve nada y la guía cita los tres workflows
- [x] 6.6 Ejecutar el gate final y la validación de OpenSpec · Verificación: `make check-ci`, `make db-check` y `make git-verify` en verde, y `openspec validate repo-guardrails --strict` devuelve `is valid`

## Workflow follow-up

- Cerrar los PRs de prueba sin mergear y revertir los cambios locales de la prueba de fuego.
- Borrar `openspec/changes/REPO_GUARDRAILS_PISTAS.md` cuando la guía ya no haga falta.
- Archivar el change con `openspec archive repo-guardrails` después de que el PR real esté verde.
- Commit final y PR contra `Develop`.
