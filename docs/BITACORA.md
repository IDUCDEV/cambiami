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

Los PRs de prueba de CI se registran cuando se ejecuten (tareas 6.2–6.4).
