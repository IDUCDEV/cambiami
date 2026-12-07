# AGENTS.md — contrato para agentes

Este archivo es el contrato ejecutable del repositorio. Si una instrucción de una
tarea contradice este documento, gana el change de OpenSpec activo; si el change
no lo justifica, gana este contrato.

## 1. Stack y versiones

| Componente | Versión | Dónde se fija |
|---|---|---|
| Flutter | 3.50.0 | `apps/mobile/pubspec.yaml` (`flutter: ">=3.50.0"`) |
| Dart | 3.14.0 | `apps/mobile/pubspec.yaml` (`sdk: ^3.14.0`) |
| Supabase CLI | 3.5.0 | `supabase/config.toml` y `make doctor` |
| Análisis | `very_good_analysis` 11 | `apps/mobile/analysis_options.yaml` |
| Generación | `build_runner` 2.16.1 | `apps/mobile/pubspec.yaml` |

`make doctor` compara la toolchain instalada con estos mínimos. No cambies una
versión sin un change que lo justifique.

## 2. Estructura

```text
apps/mobile/     App Flutter (Clean Architecture + BLoC/Cubit + GetIt)
supabase/        Migraciones, seed, pgTAP y Edge Function
docs/            Dominio, plan, ADRs, guías y bitácora
openspec/        Changes activos y specs canónicas
design/          Sistema de diseño
Makefile         Contrato ejecutable único
```

- `apps/mobile/lib/core/` es transversal; `apps/mobile/lib/features/<feature>/`
  es una capacidad de producto con `domain/`, `data/` y `presentation/`.
- Una feature se puede borrar sin romper a las demás.
- No hay `apps/mobile/Makefile`: todos los comandos viven en la raíz.

## 3. Contrato del Makefile

`make help` es la lista autorizada de targets. Los principales:

| Target | Uso |
|---|---|
| `make install` | Resuelve dependencias (`flutter pub get`) |
| `make setup` | `install` + `gen` + `l10n` |
| `make gen` / `make l10n` | Regenera DI / localizaciones |
| `make check` | Loop local: formatea, analiza y testea. **Escribe formato** |
| `make check-ci` | Gate de PR: verifica sin escribir. **Es el comando que valida el PR** |
| `make check-ci db-check git-verify` | Gate completo local |
| `make db-check` | **Destructivo:** resetea la base local y corre pgTAP |
| `make git-verify` | `.env`, secretos y whitespace |
| `make commitlint` | Valida el asunto del último commit |
| `make hooks` | Activa `core.hooksPath=.githooks` |
| `make build-apk` / `make apk-install` | Build local / instalar en dispositivo |
| `make clean` | Borra `build/` y `coverage/` |

## 4. Invariantes

1. Un solo `Makefile` en la raíz. No crees Makefiles por app ni dupliques
   comandos en scripts sueltos.
2. `make check` puede escribir formato; `make check-ci` no. El CI siempre usa
   `check-ci` para que un PR con formato sucio falle.
3. `db-check` es el único target destructivo de base de datos. Nunca lo metas
   dentro de `check`, `check-ci` o un alias.
4. El gate completo no tiene alias: se escribe
   `make check-ci db-check git-verify`.
5. `service_locator.config.dart` y `app_localizations*.dart` están versionados.
   Se regeneran con `make gen` / `make l10n` y se commitea el resultado. Nunca se
   editan a mano.
6. `build_runner` se ejecuta **sin** `--delete-conflicting-outputs`.
7. Ningún workflow usa secretos de Supabase ni `COLLECTOR_SECRET`. El CI corre
   sin secretos, con `permissions: contents: read`.
8. La rama de integración es `Develop`. Un PR apunta a `Develop`.
9. Los commits siguen `docs/CONVENTIONAL_COMMITS.md` y pasan
   `.githooks/commit-msg` / `make commitlint`.
10. Los changes de OpenSpec se validan con `openspec validate <change> --strict`
    antes de implementar y se archivan cuando el PR está mergeado.

## 5. Prohibiciones

- No agregues Node, husky, commitizen ni un toolchain paralelo para commits.
- No agregues flavors, firma de release, CD ni deploy automático sin un change.
- No agregues `fpdart` ni `core/common/usecase.dart`.
- No implementes las features `rates`, `calculator` o `settings` fuera de su
  change.
- No modifiques `supabase/migrations/` ni `apps/mobile/lib/` para "arreglar" un
  chequeo; corrige la causa o abre un change.
- No uses `--no-verify` para saltar el hook.
- No commitees `.env`, claves, tokens ni capturas con secretos.
- No desactives lints globalmente ni borres tests para pasar el gate.
- No construyas el APK en PR ni en cada push a `Develop`.

## 6. Flujo OpenSpec

1. `openspec list` y `openspec status --change <nombre>` para ver el estado.
2. Lee `proposal.md`, `design.md` y `tasks.md` del change activo.
3. Implementa una tarea, corre su verificación y solo entonces marca `- [x]`.
4. Si una tarea no se puede verificar (por ejemplo, requiere un PR real),
   déjala pendiente y explica el bloqueo; no la marques por conveniencia.
5. Cierra con `openspec validate <nombre> --strict` y `openspec archive <nombre>`
   después del merge.

## 7. Fuentes de verdad

| Tema | Documento |
|---|---|
| Dominio y contrato de datos | `docs/DOMINIO.md` |
| Producto, HU y roadmap | `docs/PLAN_DE_DESARROLLO.md` |
| Mapa de features | `docs/FEATURES.md` |
| Commits | `docs/CONVENTIONAL_COMMITS.md` |
| Flujo de contribución | `CONTRIBUTING.md` |
| Secretos y rotación | `SECURITY.md` |
| Supabase remoto | `docs/SUPABASE_REMOTO.md` |
| Decisiones técnicas | `docs/adr/` |
| OpenSpec | `openspec/` |
| Evidencia de guardrails | `docs/BITACORA.md` |

## 8. Verificación antes de terminar

Como mínimo, según lo que tocaste:

```bash
make check-ci        # formato + análisis + tests (obligatorio)
make db-check        # si tocaste migraciones, seed o pgTAP (destructivo)
make git-verify      # si tocaste configuración, workflows o secretos
openspec validate <change> --strict   # si hay un change activo
```

No declares una tarea terminada sin haber corrido su verificación. Si el gate
falla por una causa ajena al cambio, documenta el fallo y el bloqueo en
`docs/BITACORA.md`.
