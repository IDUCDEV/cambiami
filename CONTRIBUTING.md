# Contribuir

Gracias por contribuir a Cambiami. Este documento describe el flujo de trabajo,
los comandos y las reglas que el CI verifica.

## Requisitos

Instala la toolchain de `README.md` y comprueba el entorno:

```bash
make doctor
```

## Puesta a punto

```bash
make hooks     # activa .githooks/commit-msg
make setup     # dependencias + DI + l10n
```

`make hooks` configura `core.hooksPath=.githooks` en tu clon. El hook local valida
el asunto del commit; no reemplaza al CI.

## Ramas y PR

- La rama de integración es `Develop`. Crea tu rama desde `Develop`.
- Un PR debe apuntar a `Develop` y enlazar su change de OpenSpec cuando aplique.
- El PR queda listo cuando los tres checks están en verde: `mobile`, `db` y
  `security`.
- No mergees un PR con checks rojos ni con conflictos sin resolver.

## Commits

La convención completa, con tipos, scopes y ejemplos, está en
`docs/CONVENTIONAL_COMMITS.md`.

```text
<tipo>(<scope>): <descripción>
```

- Tipos: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `ci`, `build`,
  `perf`, `revert`.
- Scope opcional en kebab-case.
- Asunto máximo de 100 caracteres.
- Exentos: `Merge ...`, `Revert ...`, `fixup! ...`, `squash! ...`.

Valida el último commit sin crearlo:

```bash
make commitlint
```

## Gate de calidad

| Comando | Cuándo usarlo | Qué hace |
|---|---|---|
| `make check` | Mientras desarrollas | Formatea, analiza y testea. **Escribe** formato |
| `make check-ci` | Antes de abrir o actualizar el PR | Verifica formato, análisis y tests. **No escribe** |
| `make db-check` | Cuando tocas migraciones, seed o pgTAP | **Destructivo:** resetea la base local y corre los 6 pgTAP |
| `make git-verify` | Antes de commitear secretos por error | Busca `.env`, patrones de secreto y whitespace |

Gate completo local:

```bash
make check-ci db-check git-verify
```

El CI ejecuta lo mismo que el humano: `make check-ci` en `mobile.yml`,
`make db-check` en `db.yml` y `make git-verify` + gitleaks en `security.yml`.

## Makefile único

Todos los targets viven en el `Makefile` de la raíz. No agregues un
`apps/mobile/Makefile` ni comandos duplicados en scripts sueltos. Si un comando
es parte del flujo, va al Makefile y aparece en `make help`.

## Base de datos

- `make db-start` levanta Supabase local.
- `make db-reset` recrea la base con migraciones y `seed.sql`.
- `make db-check` hace `start` + `reset` + `test db`. **Borra la base local.**
- Las migraciones y los tests pgTAP viven en `supabase/`.
- Nunca apuntes estos comandos a un proyecto remoto.

## Flujo OpenSpec

Los changes explican el porqué antes del código:

```bash
openspec list                        # changes activos
openspec new change <nombre>         # crear un change
openspec status --change <nombre>    # ver artefactos y progreso
openspec validate <nombre> --strict  # validar antes de implementar
openspec archive <nombre>            # cerrar un change ya mergeado
```

1. Escribe `proposal.md` con alcance y non-goals.
2. Escribe `design.md` con alternativas, decisión y motivo.
3. Escribe `tasks.md` con una verificación por tarea.
4. Implementa marcando `- [x]` solo cuando la verificación pasó.
5. Valida y archiva cuando el PR esté verde.

## Reglas de código

- Clean Architecture por feature; lo transversal va en `core/`.
- No edites código generado (`*.config.dart`, `app_localizations*.dart`): corre
  `make gen` o `make l10n` y commitea el resultado.
- No uses `--delete-conflicting-outputs` con `build_runner`.
- No commitees secretos ni `.env`. Ver `SECURITY.md`.
- No desactives lints sin justificarlo en `analysis_options.yaml`.
- Añade tests para el comportamiento nuevo o corregido.

## Checklist del PR

La plantilla del PR repite esta lista:

- [ ] `make check-ci` en verde.
- [ ] Tests nuevos o actualizados.
- [ ] Sin secretos ni `.env` en el diff.
- [ ] Change de OpenSpec enlazado (si aplica).
- [ ] Documentación actualizada cuando cambia un comando o un contrato.
