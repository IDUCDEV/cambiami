# Proposal

## Why

El motivo de este cambio es añadir las utilidades que faltan en un proyecto típico de
software; en nuestro caso es una app móvil y necesitamos CI/CD, Conventional Commits,
constitución del proyecto, `README.md` y otras utilidades.

## What Changes

Este cambio no contempla nuevas capacidades a nivel de feature: agrega lo que falta para
poder continuar con las demás features.

## Capabilities

No hay capabilities nuevas ni modificadas: es un change de tooling
(comandos, hooks, CI, documentación). No cambia comportamiento observable
de la app, por eso `.openspec.yaml` declara `skip_specs: true`.

## Impact

- Aparecen: `AGENTS.md`, `README.md`, `SECURITY.md`, `CONTRIBUTING.md`,
  `.editorconfig`, `.gitattributes`, `.githooks/`, `.github/workflows/`,
  `docs/BITACORA.md`, `apps/mobile/README.md`.
- Cambian: `Makefile` raíz único (nuevos targets), `openspec/config.yaml`
  (contexto y reglas), `.gitignore`, `.vscode/settings.json` (destrackeado).
- No se toca: `apps/mobile/lib/`, `supabase/migrations/`, specs canónicas,
  `fpdart`/`core/common/usecase.dart` (van con `feature-rates`).

## Non-goals

- `apps/mobile/lib/`, `supabase/migrations/` y las features `rates`,
  `calculator` y `settings`.
- CD/deploy automático, flavors y firma de release.
- Umbral numérico de cobertura y `fpdart`/`UseCase`.

## Riesgos y mitigación

| Riesgo | Mitigación |
|---|---|
| El CI llega tarde y rompe PRs ajenos | Mergear en bloques pequeños (Rollout) |
| Hooks no activos en otra máquina | `make hooks` + `make doctor` lo detectan |
| `gitleaks` no instalado local | `security.yml` lo corre en CI |
| `.vscode` sigue trackeado | `git rm --cached` en el bloque de higiene |

## Rollout

- PR 1: agentes (`AGENTS.md`, `openspec/config.yaml`) + higiene de repo.
- PR 2: comandos (`Makefile` raíz único, `make check`).
- PR 3: hooks de commit + CI + gate completo (`make check-ci db-check git-verify`) + documentación de cierre.
