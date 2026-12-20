# Bitácora de guardrails

> **Entradas:** `openspec/changes/repo-guardrails/`, `AGENTS.md`, `Makefile`,
> `.githooks/` y `.github/workflows/`.
> **Salida:** evidencia de que cada capa del gate detiene lo que debe detener.

La prueba de fuego consiste en romper una regla a propósito en cada capa y
confirmar que la capa falla. Si la prueba pasa en verde, la capa no existe.

## Plantilla

Copia una fila por cada prueba. `Resultado real` no se completa hasta haber
corrido la prueba; la evidencia puede ser el comando, la salida o el enlace al
PR.

| Fecha | Capa | Prueba | Resultado esperado | Resultado real | Evidencia |
|---|---|---|---|---|---|
| AAAA-MM-DD | Hook | Commit con asunto `Feat: roto` | El hook rechaza el mensaje | Pendiente | `.githooks/commit-msg` |
| AAAA-MM-DD | Comando | Archivo mal formateado en `lib/` | `make check-ci` falla; `make check` corrige | Pendiente | `make check-ci` / `make check` |
| AAAA-MM-DD | CI | PR con un test roto | `mobile` queda en rojo y pasa al corregirlo | Pendiente | Enlace al PR |
| AAAA-MM-DD | Contrato | Buscar el comando del gate en la documentación | `AGENTS.md` cita `check-ci` | Pendiente | `grep -n "check-ci" AGENTS.md` |

## Capas cubiertas

| Capa | Dónde vive | Qué detiene |
|---|---|---|
| Hook | `.githooks/commit-msg` | Mensajes fuera de convención |
| Comando | `Makefile` (`check`, `check-ci`, `db-check`, `git-verify`) | Deriva entre el loop local y el CI |
| CI | `.github/workflows/` | Merge de un PR rojo |
| Contrato | `AGENTS.md`, `CONTRIBUTING.md` y plantilla de PR | Ambigüedad sobre qué comando usar |

## Registro

### 2026-12-07 · Prueba de fuego local

| Fecha | Capa | Prueba | Resultado esperado | Resultado real | Evidencia |
|---|---|---|---|---|---|
| 2026-12-07 | Hook | Mensaje `Feat: roto` y mensaje válido | Rechaza el inválido y acepta el válido | Rechazado (exit 1) y aceptado (exit 0) | `.githooks/commit-msg /tmp/opencode/msg-*` |
| 2026-12-07 | Comando | Archivo con formato roto | `make check-ci` falla; `make check` corrige | `check-ci` exit 2; `check` exit 0 y dejó el archivo limpio | `make check-ci` / `make check` |
| 2026-12-07 | Comando | Variable sin usar y `final` constante | `make analyze` falla por info/warning | Exit 2 por `prefer_const_declarations` y `unused_local_variable` | `make analyze` |
| 2026-12-07 | Comando | Test con `expect(1, 2)` | `make test` falla | Exit 2; `Some tests failed` | `make test` |
| 2026-12-07 | Comando | `make doctor` | Todo en verde salvo avisos opcionales | Exit 0; `gitleaks` ausente (aviso) y `core.hooksPath=.githooks` ✓ | `make doctor` |
| 2026-12-07 | Contrato | `grep -n "check-ci" AGENTS.md` | El contrato cita el gate de PR | `AGENTS.md:46` lo declara como comando que valida el PR | `AGENTS.md` |

### 2026-12-07 · Prueba de fuego del CI

PRs desechables contra `Develop`, cerrados sin mergear. El rojo y el verde se
observaron en el mismo PR, sobre el mismo workflow.

| Fecha | Capa | Prueba | Resultado esperado | Resultado real | Evidencia |
|---|---|---|---|---|---|
| 2026-12-07 | CI móvil | PR #8 con un test `expect(1, 2)` | `mobile` rojo; verde al corregir | Rojo en 1m43s (`Expected: <2> / Actual: <1>`); verde en 2m20s tras borrar el test | [PR #8](https://github.com/IDUCDEV/cambiami/pull/8) |
| 2026-12-07 | CI db | PR #9 con `select ok(false, ...)` | `db` rojo; verde al corregir | Rojo en 2m4s (`Result: FAIL` en `999_fuego.sql`); verde en 1m45s con `ok(true)` | [PR #9](https://github.com/IDUCDEV/cambiami/pull/9) |
| 2026-12-07 | CI security | PR #10 con un `sb_secret_` falso de 21 caracteres | `security` rojo; el valor no se mergea | Rojo en 10s (`git-verify` marcó `docs/FUEGO_SECRETO.md:5`); verde en 9s tras quitarlo | [PR #10](https://github.com/IDUCDEV/cambiami/pull/10) |
| 2026-12-07 | CI completo | PR #7 con el change real | Los cuatro checks en verde | `mobile` 3m29s, `db` 1m43s, `security` 8s y Dependabot 1s | [PR #7](https://github.com/IDUCDEV/cambiami/pull/7) |

El PR #7 también ejercitó la regeneración de DI/l10n: `make gen`, `make l10n` y
`git diff --exit-code` no encontraron deriva. Los tres PRs de prueba se cerraron
sin mergear y sus ramas se eliminaron.

### 2026-12-18 · `feature-rates`: credenciales locales y DI

| Fecha | Capa | Prueba | Resultado esperado | Resultado real | Evidencia |
|---|---|---|---|---|---|
| 2026-12-18 | Config | `apps/mobile/.env` inyectado por `make run-linux` | La app lee URL y clave sin commitear secretos | `flutter run -d linux --dart-define-from-file=.env`; `main.dart` vuelca los defines a `dotenv.env` | `Makefile` (`ENV_DEFINE`), `lib/main.dart` |
| 2026-12-18 | CI | `flutter test` sin `.env` en el checkout | El gate pasa sin secretos | 219 tests verdes; `.env` no se declara como asset | `make check-ci git-verify` |
| 2026-12-18 | DI | Arrancar dos veces seguidas | No reaparece `RatesCubit is already registered inside GetIt` | Segundo arranque limpio; el primero mostró `AssetManifest.bin` transitorio por el bundle stale tras tocar `pubspec.yaml` | `make run-linux` |
| 2026-12-18 | Backend | `GET /rest/v1/rates_latest` con la clave publicable local | 200 con lista vacía | HTTP 200, cuerpo `[]` | `curl` a `http://127.0.0.1:54321/rest/v1/rates_latest` |
| 2026-12-18 | Manual | Arranque de la app con `rates_latest` vacío | Estado `RatesEmpty`: `No hay tasas publicadas.` y botón `Reintentar` | Confirmado en pantalla: la app arranca y muestra el mensaje con su botón de reintento | Comunicación directa con el usuario + `make run-linux` |
| 2026-12-18 | Colector | `make collect` con el secreto de `supabase/functions/.env` | `rates_latest` con filas para probar selección | HTTP 200 con `{"message":"name resolution failed"}`; el edge runtime no resuelve `bcv.org.ve` ni `p2p.binance.com` desde este entorno y `rates_latest` sigue `[]` | `make collect` + `curl` a `/rest/v1/rates_latest` |
| 2026-12-18 | Datos de prueba | Siembra directa con `record_rate_snapshot` (sin red externa) | Dos filas visibles en `rates_latest` | IDs 15 y 16: `USD/bcv/oficial 36.5` y `USD/binance_p2p/p2p_avg 37.2`; `GET /rest/v1/rates_latest` devuelve 200 con ambas filas | `psql` local + `curl` con clave publicable |
| 2026-12-18 | UX sheets | Los sheets `Monedas` y `Mi tasa` quedaban detrás de la barra de tabs de la app (`AppTabBar`: Tasas/Calculadora/Configuración) porque el modal se abría en el navigator del shell, debajo del overlay del tab bar | Sheet visible por delante de la barra de tabs de la app | `showModalBottomSheet` usa `useRootNavigator: true` en ambos sheets para abrir sobre el navigator raíz (mismo criterio que `/informacion`) | `fix(rates)` commit `901ca72` |
| 2026-12-20 | Manual 7.6 | Selección de moneda persiste tras reiniciar; Mi tasa guarda/borra y persiste; modo avión con cache + Reintentar | Selección restaurada, Mi tasa restaurada/borrada según caso, filas conservadas y estado `sinConexion` | Confirmado por el usuario en Linux con snapshots locales sembrados | Sesión de verificación manual |

**Desviaciones y TODO pendientes del reporte:**

- No se llama a `Supabase.initialize`: el datasource lee PostgREST con `http` según ADR 0005. La inyección desde `.env` se hace igual, vía `dotenv.env`.
- El `COLLECTOR_SECRET` no faltaba: vive en `supabase/functions/.env` (gitignore). `make collect` lo toma del entorno; ahora el target usa `@curl` para no imprimir el header con el secreto en la terminal.
- Tarea 7.2 sigue bloqueada: no existen `AppShell`/`CalculatorCubit` en esta rama.
- `SUPABASE_ANON_KEY` se acepta como alternativa a `SUPABASE_PUBLISHABLE_KEY`; `SERVICE_ROLE_KEY`, `SECRET_KEY` y `COLLECTOR_SECRET` nunca se inyectan en la app.
