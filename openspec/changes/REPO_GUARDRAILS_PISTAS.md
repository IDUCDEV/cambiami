# repo-guardrails · guía de práctica

> Esta guía reemplaza al material viejo de `REPO_GUARDRAILS_PISTAS.md`.
> No es el change: es el cuaderno de trabajo para que **vos** escribas el change.
> Al terminar, este archivo se borra y queda solamente el change archivado.

## Cómo usar esta guía

La guía está pensada para alguien nuevo en OpenSpec. Cada paso tiene tres partes:

1. **Qué hacer**: el comando o la decisión.
2. **Qué va en cada parte**: las preguntas que tenés que responder.
3. **Cómo verificar**: qué tiene que devolver el comando o qué tiene que verse en el archivo.

Regla de oro: no avances al paso siguiente hasta que la verificación del paso
actual pase. Si algo falla, pegá el error y lo resolvemos antes de seguir.

Importante: **los artefactos los escribís vos**. Esta guía no trae el proposal,
el design ni las tasks resueltas. Trae la estructura, las preguntas y los
criterios de aceptación. Las únicas plantillas completas son esqueletos con
marcadores para que sepas qué va en cada sección.

Alcance de este change:

- No toca `apps/mobile/lib/`.
- No toca `supabase/migrations/`.
- No agrega pantallas ni features de producto.
- No agrega `fpdart` ni `core/common/usecase.dart`; eso pertenece a
  `feature-rates`.

---

## 1. OpenSpec en cinco minutos

OpenSpec organiza cada unidad de trabajo en una carpeta:

```text
openspec/changes/<id>/
  .openspec.yaml
  proposal.md
  specs/<capability>/spec.md   (opcional si el change no cambia comportamiento)
  design.md
  tasks.md
```

| Artefacto | Responde | Cuándo se escribe |
|---|---|---|
| `proposal.md` | Por qué y qué cambia | Siempre |
| `specs/<capability>/spec.md` | Qué comportamiento observable debe cumplirse | Si cambia el producto |
| `design.md` | Cómo se implementa y por qué | Siempre |
| `tasks.md` | Qué pasos concretos se hacen y cómo se verifican | Siempre |

El orden de dependencia es:

```text
proposal -> specs (o skip_specs) -> design -> tasks
```

### Qué es una capability

Una capability es un área durable de comportamiento del sistema, no una carpeta
ni una pantalla. En este repo ya existen:

- `app-shell`: arranque, navegación y armazón de la app.
- `collector`: recolección de tasas.
- `rates`: consulta y cache de tasas.

Si el change altera cómo se comporta una capability, escribís una **spec delta**
con requisitos en formato EARS. Si el change es solo tooling, documentación o
refactor sin cambio observable, usás `skip_specs: true` y no inventás una
capability.

### Qué vas a practicar con este change

- `openspec new change`
- `openspec status`
- `openspec instructions`
- Escribir proposal, design y tasks en orden.
- `openspec validate --strict`
- Aplicar por bloques y marcar tareas.
- `openspec archive`

La práctica de EARS y escenarios queda para `feature-rates`, que sí es una
capability real. Igual, en la sección 3 tenés la anatomía de una spec para
leerla y entenderla.

---

## 2. Inventario real del repo

Verificado el 2026-12-04. Esto es lo que existe y lo que falta; no lo inventes.

| Área | Estado |
|---|---|
| `README.md` raíz | No existe |
| `SECURITY.md` | No existe |
| `CONTRIBUTING.md` | No existe |
| `AGENTS.md` raíz | No existe |
| `.editorconfig` | No existe |
| `.gitattributes` | No existe |
| `.github/` | No existe: ni workflows ni PR template |
| `apps/mobile/Makefile` | No existe |
| `.githooks/` | No existe; no hay hooks activos |
| `openspec/config.yaml` | Existe, pero sin `context` ni `rules` |
| `docs/BITACORA.md` | No existe |
| `apps/mobile/README.md` | Sigue siendo el boilerplate de Flutter |
| `.vscode/settings.json` | Trackeado, con ruta absoluta que rompe en otra máquina |
| Specs canónicas | 3: `app-shell`, `collector`, `rates` |
| pgTAP | 6 archivos: `000` a `005` |
| Flutter / Dart | 3.50.0 / 3.14.0 |
| Supabase CLI | 3.5.0 |
| Docker | Disponible |
| `genhtml` / `lcov` | Disponibles |
| `gitleaks` | No instalado localmente |

### Correcciones al material viejo

1. **La rama de integración es `Develop`, no `main`.** El merge de
   `mobile-shell` entró a `Develop`; `main` está atrás. El CI se dispara en PR y
   push a `Develop`.
2. **Ya existen `l10n.yaml` y la DI.** `make gen` y `make l10n` ahora sí
   verifican algo.
3. **`openspec context --json` no muestra el `context` del config.** Para
   comprobar el contexto inyectado, mirá el JSON de
   `openspec instructions proposal --change repo-guardrails --json`.
4. **Hay 3 specs, no 2.**
5. **La fecha del change es 2026-12-04.**
6. **"No auth" es el ADR 0005**, no el 0003.
7. **El bloque "falta esto en core" no pertenece a este change.** El `UseCase`
   con `fpdart` va con `feature-rates`.
8. **`.vscode/settings.json` hay que destrackearlo**, no solo ignorarlo.
9. **`build_runner` se corre sin `--delete-conflicting-outputs`**, que ya no
   existe.
10. **`apps/mobile/README.md` también hay que reemplazarlo.**
11. **El id del change es `repo-guardrails`.** La guía de OpenSpec sugiere verbos
    (`add-...`), pero el repo ya usa nombres de área (`feature-rates`,
    `mobile-shell`).

---

## 3. Anatomía de cada artefacto

Esta sección es la más importante si querés aprender qué va en cada parte. Leela
antes de escribir.

### 3.1 `proposal.md`

**Para qué sirve:** explicar el problema y el alcance antes de decidir cómo se
implementa. No lleva código ni tareas.

**Secciones y preguntas guía:**

| Sección | Qué respondés |
|---|---|
| Why | ¿Qué problema existe hoy? ¿Qué se rompe o se pierde si no hacemos nada? |
| What Changes | ¿Qué archivos, comandos o contratos aparecen o cambian? |
| Capabilities | ¿Cambia el comportamiento de producto? Si no, ¿por qué `skip_specs`? |
| Impact | ¿Qué se toca y qué no se toca? ¿Qué consumidores se afectan? |
| Non-goals | ¿Qué queda explícitamente afuera para que el PR no crezca? |
| Riesgos y mitigación | ¿Qué puede salir mal y cómo lo acotás? |
| Rollout | ¿Cómo se parte en PRs o bloques revisables? |

**Esqueleto con marcadores:**

```markdown
# Change: <id>

## Why

<el problema en dos o tres frases, con la evidencia concreta>

## What Changes

- <archivo o contrato que aparece>
- <comando o comportamiento que cambia>

## Capabilities

### New Capabilities

<ninguna, o el nombre de la capability nueva>

### Modified Capabilities

<ninguna, o las capabilities que cambian>

## Impact

- <qué archivos se tocan>
- <qué NO se toca>

## Non-goals

- <lo que queda afuera>

## Riesgos y mitigación

| Riesgo | Mitigación |
|---|---|
| <riesgo> | <mitigación> |

## Rollout

- PR 1: <alcance>
- PR 2: <alcance>
```

**Criterio de aceptación:**

- Se entiende el problema sin leer el código.
- El alcance y los non-goals no se contradicen.
- No hay tareas ni decisiones de implementación disfrazadas de proposal.

### 3.2 `specs/<capability>/spec.md`

**Para qué sirve:** fijar el comportamiento observable. No describe archivos,
clases ni YAML. Describe qué debe poder hacer el sistema y cómo se comprueba.

**Cuándo se escribe:** solo si el change cambia el comportamiento de producto.
En `repo-guardrails` no se escribe, porque el change es tooling. Esta sección
queda como lección para `feature-rates`.

**Anatomía de un requisito:**

```markdown
### Requirement: <nombre corto y estable>

El sistema MUST <comportamiento observable>.

#### Scenario: <situación concreta>

- GIVEN <estado inicial>
- WHEN <acción>
- THEN <resultado observable>
- AND <resultado adicional>
```

**Patrones EARS útiles:**

| Patrón | Cuándo usarlo | Ejemplo |
|---|---|---|
| Ubicuo | Siempre se cumple | El sistema MUST mostrar montos con dos decimales. |
| Basado en evento | Reacciona a algo | WHEN el usuario cambia la moneda, el sistema MUST recalcular. |
| Basado en estado | Depende de una condición | WHILE no haya conexión, el sistema MUST mostrar la última tasa cacheada. |
| Basado en opción | Hay una configuración | WHERE exista una tasa manual, el sistema MUST priorizarla. |
| No deseado | Maneja errores | IF la respuesta falla, THEN el sistema MUST conservar la tasa anterior. |

**Reglas:**

- Un requisito = un comportamiento. No mezcles dos.
- Cada requisito tiene al menos un escenario.
- El escenario se escribe con GIVEN / WHEN / THEN (o WHEN / THEN si no hay
  estado inicial).
- No nombres archivos, clases, tablas ni funciones en el requisito.
- Los IDs y nombres no se renombran después de publicados.

**Criterio de aceptación:**

- Se puede verificar sin abrir el código.
- No hay detalles de implementación.
- Los escenarios cubren el camino feliz y al menos un error.

### 3.3 `design.md`

**Para qué sirve:** fijar las decisiones técnicas, los contratos y los
trade-offs. No lleva cuerpos de código.

**Secciones y preguntas guía:**

| Sección | Qué respondés |
|---|---|
| Context | ¿Qué estado del repo y del toolchain condiciona la decisión? |
| Goals / Non-Goals | ¿Qué busca este diseño y qué no? |
| Decisions | ¿Qué elegiste, qué alternativa descartaste y por qué? |
| Contracts | ¿Qué comandos, workflows, formatos o interfaces quedan fijos? |
| Risks / Trade-offs | ¿Qué se gana y qué se pierde con cada decisión? |
| Open Questions | ¿Qué no se puede decidir todavía y quién o cuándo lo decide? |

**Formato de una decisión:**

```markdown
### D<n> · <título>

**Decisión:** <qué se hace>.

**Alternativa:** <qué se descartó>.

**Motivo:** <por qué>.

**Consecuencia:** <qué queda condicionado>.
```

**Criterio de aceptación:**

- Cada decisión tiene alternativa y motivo.
- Los contratos son verificables: un comando, un archivo, un workflow.
- No hay código pegado.
- Las preguntas abiertas no bloquean la implementación.

### 3.4 `tasks.md`

**Para qué sirve:** convertir el diseño en pasos pequeños, ordenados y
verificables. Es la lista que vas a ir marcando.

**Formato:**

```markdown
- [ ] <n>.<m> <acción concreta> · Verificación: <comando o resultado>
```

**Reglas:**

- Una tarea cabe en una sesión de trabajo.
- Cada tarea trae su propia verificación.
- No dejes los tests para el final.
- Si una tarea depende de otra, el orden lo refleja.
- Las tareas no son deseos: son acciones que se pueden terminar.

**Ejemplo de formato (no es una tarea de este change):**

```markdown
- [ ] 1.1 Crear el archivo de configuración · Verificación: el comando de arranque lo lee sin error
```

**Criterio de aceptación:**

- Todas tienen checkbox.
- Todas tienen verificación.
- Se entiende el orden sin leer el design.

---

## 4. Decisión de encuadre: `skip_specs`

Para `repo-guardrails` usá `skip_specs: true`.

Motivos:

- Es un change de tooling: comandos, hooks, CI y documentación.
- No cambia el comportamiento de la app.
- OpenSpec 2.2 lo soporta y `validate --strict` lo acepta.
- Evita inventar una capability `dev-workflow` que después hay que mantener.

Si querés practicar EARS con este mismo change, la alternativa es crear
`specs/dev-workflow/spec.md` y quitar `skip_specs`. No lo hagas ahora: la
práctica de EARS va con `feature-rates`.

Cómo se declara en `.openspec.yaml`:

```yaml
schema: spec-driven
created: 2026-12-04
skip_specs: true
```

---

## 5. Paso a paso

### Paso 0 · Preparar la rama

Desde la raíz:

```bash
cd /home/iducdev/Escritorio/cambiami
git switch Develop
git pull --ff-only
git status --short
```

`git status` debe estar limpio. Después:

```bash
git switch -c repo-guardrails
```

**Verificación:** `git branch --show-current` devuelve `repo-guardrails`.

### Paso 1 · Crear el change

```bash
openspec new change repo-guardrails \
  --description "Guardrails del repo: comandos, hooks, CI y contrato para agentes"
```

Abrí `openspec/changes/repo-guardrails/.openspec.yaml` y agregá `skip_specs`:

```yaml
schema: spec-driven
created: 2026-12-04
skip_specs: true
```

**Verificación:**

```bash
openspec status --change repo-guardrails --json
```

Esperado:

- `proposal`: `ready`.
- `specs`: `skipped`.
- `design` y `tasks`: pendientes hasta que escribas el proposal.

Si `specs` no aparece como `skipped`, revisá que `skip_specs` esté bien escrito
y en el archivo correcto.

### Paso 2 · Leer las instrucciones de OpenSpec

No copies la plantilla literal. Leela como restricción.

```bash
openspec instructions proposal --change repo-guardrails --json
```

Si el JSON trae `context` o `rules`, leelos. No los pegues en `proposal.md`.
Cuando termines el proposal, pedí las instrucciones del design:

```bash
openspec instructions design --change repo-guardrails --json
```

Y después las de tasks:

```bash
openspec instructions tasks --change repo-guardrails --json
```

**Verificación:** cada comando devuelve JSON con `instruction`, `template` y,
si está configurado, `rules`.

### Paso 3 · Escribir `proposal.md`

Usá la anatomía de la sección 3.1. Respondé, como mínimo:

- ¿Por qué el repo no puede sostener el gate de la etapa 6 hoy?
- ¿Qué archivos y comandos aparecen?
- ¿Por qué no hay capability nueva?
- ¿Qué queda afuera?
- ¿Cómo se parte en PRs?

**Verificación:**

```bash
openspec status --change repo-guardrails --json
```

`design` debe pasar a `ready`.

### Paso 4 · Specs

No escribas spec. Con `skip_specs`, `openspec status` debe mostrar `specs` como
`skipped`.

**Verificación:** el estado sigue mostrando `skipped` y no hay carpeta `specs/`.

### Paso 5 · Escribir `design.md`

Usá la anatomía de la sección 3.3. Decisiones que este change tiene que tomar,
como mínimo:

| Tema | Pregunta que tenés que responder |
|---|---|
| Validación de commits | ¿Hook propio o commitlint/husky? ¿Por qué? |
| Acciones de CI | ¿Tag ahora o SHA desde el día uno? |
| Cobertura | ¿Artefacto sin umbral o umbral numérico? |
| FVM | ¿Solo `pubspec.yaml` o `.fvmrc`? |
| Flavors | ¿Ahora o después del package id? |
| `check` vs `check-all` | ¿Qué corre cada uno y por qué? |
| CD | ¿Automático o manual? |
| Secretos | ¿Regex, gitleaks o ambos? |
| DB en CI | ¿`supabase start` o compose propio? |
| APK | ¿En cada PR o solo en `main`/dispatch? |
| Dependabot | ¿Qué ecosistemas y cada cuánto? |
| Código generado | ¿Versionado o generado solo en CI? |

Cada una con alternativa, motivo y consecuencia. Fijá también los contratos:
targets del `Makefile`, workflows y reglas duras.

**Verificación:** `openspec status --change repo-guardrails --json` muestra
`design` como `done`.

### Paso 6 · Escribir `tasks.md`

Agrupá en bloques. Una propuesta de bloques, no de tareas resueltas:

1. **Agentes:** `AGENTS.md` y `openspec/config.yaml`.
2. **Higiene:** `.editorconfig`, `.gitattributes`, `.gitignore`, `.vscode`,
   README raíz, README de mobile, `SECURITY.md`, `CONTRIBUTING.md`,
   `docs/BITACORA.md`.
3. **Comandos:** `apps/mobile/Makefile`, `Makefile` raíz, cobertura, hooks.
4. **Commits:** `.githooks/commit-msg`, `make commitlint`, documentación.
5. **CI:** `mobile.yml`, `db.yml`, `security.yml`, Dependabot, PR template,
   verificación de secretos.
6. **Cierre:** `make check`, `make check-all`, revisión de la guía, bitácora,
   validación, archivo.

Para cada tarea escribí la acción y su verificación. Por ejemplo, no escribas
"crear CI"; escribí qué workflow, qué comando corre y cómo sabés que quedó bien.

**Verificación:** `openspec status --change repo-guardrails --json` muestra
`tasks` como `done` o `ready`.

### Paso 7 · Validar antes de implementar

```bash
openspec validate repo-guardrails --strict
openspec show repo-guardrails
openspec status --change repo-guardrails --json
```

Esperado:

```text
Change 'repo-guardrails' is valid
```

Errores típicos:

| Error | Causa | Solución |
|---|---|---|
| Cero deltas | No hay spec y falta `skip_specs` | Agregar `skip_specs: true` al `.openspec.yaml` |
| Tarea sin checkbox | Formato incorrecto | Usar `- [ ] X.Y ...` |
| Artefacto faltante | No escribiste proposal, design o tasks | Completar el que falte |
| Requirement sin escenario | Spec mal escrita | No aplica si usás `skip_specs` |

---

## 6. Roadmap de implementación

Esta sección te dice **qué tiene que lograr** cada bloque y **cómo verificarlo**.
El contenido de los archivos lo escribís vos. Si un bloque te trabaja, pedime el
detalle y lo vemos juntos sin que yo escriba el change por vos.

### Bloque 1 · Agentes

**Entregables:** `AGENTS.md` y `openspec/config.yaml` con `context` y `rules`.

`AGENTS.md` tiene que responder, sin abrir código:

- Stack y versiones reales.
- Comandos reales y cuál es el comando de verdad.
- Estructura del repo.
- Invariantes y prohibiciones.
- Convenciones de tests, commits y documentación.
- Flujo de OpenSpec.
- Fuentes de verdad.
- Verificación antes de terminar.

`openspec/config.yaml` tiene que inyectar contexto y reglas por artefacto.

**Verificación:**

```bash
openspec instructions proposal --change repo-guardrails --json
```

El JSON debe incluir el contexto y las reglas que escribiste.

### Bloque 2 · Higiene

**Entregables:**

- `.editorconfig`: fin de línea, charset, indentación y tabulación de `Makefile`.
- `.gitattributes`: texto con LF y binarios declarados.
- `.gitignore`: entorno, Flutter, IDE, Android/iOS local y sistema operativo.
- `.vscode/settings.json` destrackeado.
- `README.md` raíz reproducible desde un clon limpio.
- `apps/mobile/README.md` con arquitectura y comandos reales.
- `SECURITY.md` con superficie de secretos y rotación.
- `CONTRIBUTING.md` con ramas, commits, hooks, checks y OpenSpec.
- `docs/BITACORA.md` con la plantilla de prueba de fuego.

**Verificación:**

```bash
git ls-files .vscode
git status --short
```

`git ls-files .vscode` no debe devolver nada. `git status` no debe mostrar
`.env`, `coverage/`, `.idea/` ni `*.iml`.

### Bloque 3 · Comandos

**Entregables:** `apps/mobile/Makefile` y ampliación del `Makefile` raíz.

Contrato mínimo de mobile:

| Target | Qué hace |
|---|---|
| `install` | `flutter pub get` |
| `gen` | `dart run build_runner build` |
| `l10n` | `flutter gen-l10n` |
| `format` | Escribe formato |
| `format-check` | Verifica formato sin escribir |
| `analyze` | `flutter analyze --fatal-warnings --fatal-infos` |
| `test` | `flutter test --coverage` |
| `coverage` | HTML con `genhtml` |
| `check` | `format-check` + `analyze` + `test` |
| `clean`, `run`, `run-linux`, `build-apk` | Comandos de Flutter |

Contrato mínimo de la raíz:

| Target | Qué hace |
|---|---|
| `doctor` | Verifica toolchain y versiones |
| `check` | Delega en mobile |
| `check-all` | `check` + `db-check` + `git-verify` |
| `db-check` | `supabase start` + `db reset` + `test db` |
| `git-verify` | `.env` trackeados, secretos y whitespace |
| `git-history` | Historial completo + gitleaks si está |
| `commitlint` | Valida el mensaje del último commit |
| `hooks` | Activa `.githooks` |
| `coverage` | Delega en mobile |
| `mobile-*` | Delegados a `apps/mobile` |

Reglas:

- `check` no reescribe archivos.
- `check-all` resetea la base local; documentalo.
- `gen` no usa `--delete-conflicting-outputs`.
- El CI llama a los mismos comandos, no a una copia.

**Verificación:**

```bash
make help
make doctor
make check
```

### Bloque 4 · Commits

**Entregables:** `.githooks/commit-msg`, `make commitlint` y el formato
documentado en `CONTRIBUTING.md`.

El hook valida:

- Tipos permitidos.
- Formato `tipo(scope): descripción`.
- Header máximo 100 caracteres.
- Merge, revert, fixup y squash permitidos sin validar.

**Verificación:**

```bash
make hooks
git config core.hooksPath
printf 'mensaje invalido\n' > /tmp/msg-invalido
.githooks/commit-msg /tmp/msg-invalido   # debe fallar
printf 'chore: probar el hook\n' > /tmp/msg-valido
.githooks/commit-msg /tmp/msg-valido      # debe pasar
```

### Bloque 5 · CI

**Entregables:** tres workflows, Dependabot y PR template.

| Workflow | Disparador | Qué corre |
|---|---|---|
| `mobile.yml` | PR y push a `Develop` | `make -C apps/mobile check` y artefacto `lcov.info` |
| `db.yml` | PR y push a `Develop` | `make db-check` |
| `security.yml` | PR, push a `Develop` y semanal | `make git-verify` y gitleaks |
| `dependabot.yml` | Semanal | Pub en `/apps/mobile` y Actions en `/` |

Reglas duras:

- Ningún workflow usa secretos de Supabase.
- Solo `GITHUB_TOKEN` con `permissions: contents: read`.
- `security.yml` necesita `fetch-depth: 0`.
- El APK no se construye en cada PR.
- Dependabot ignora `build_runner` hasta que el analyzer permita la versión
  nueva.

**Verificación:**

```bash
grep -rn "secrets\." .github/workflows
```

Solo debe aparecer `secrets.GITHUB_TOKEN` si hace falta. Después, un PR real
tiene que mostrar los tres workflows en verde.

### Bloque 6 · Cierre

1. `make check` verde.
2. `make check-all` verde.
3. PR real a `Develop` con los tres workflows verdes.
4. Revisar que `docs/GUIA_DE_CIMIENTO.md` §3.6 y §5.6 coincidan con lo
   implementado.
5. Registrar la prueba de fuego en `docs/BITACORA.md`.
6. `openspec validate repo-guardrails --strict`.
7. `openspec archive repo-guardrails`.
8. Borrar `openspec/changes/REPO_GUARDRAILS_PISTAS.md`.

---

## 7. Prueba de fuego

La etapa 6 exige demostrar que cada capa detiene lo que debe detener.

| Capa | Prueba | Resultado esperado |
|---|---|---|
| Hook | Mensaje inválido | Rechazado con el formato esperado |
| Hook | Mensaje válido | Aceptado |
| Make | Formato roto | `make check` falla en `format-check` |
| Make | Warning de analyzer | `make check` falla en `analyze` |
| Make | Test roto | `make check` falla en `test` |
| Make | `make check-all` | Falla o pasa según DB y git |
| CI mobile | PR con un test roto | `mobile.yml` en rojo |
| CI db | PR con un pgTAP roto | `db.yml` en rojo |
| CI security | PR con un `sb_secret_` falso de 20+ caracteres | `security.yml` en rojo |
| Contrato | Pedirle a un agente nuevo que encuentre comandos y fuentes | Responde usando `AGENTS.md` |

Registrá cada fila en `docs/BITACORA.md` con fecha, resultado real y evidencia.

Limpieza después de la prueba:

- Cerrá el PR de prueba sin mergear.
- Revertí los cambios locales.
- Rotá cualquier secreto real si alguna vez se usó uno de verdad.

---

## 8. Cierre y archivo

Antes de archivar:

```bash
openspec validate repo-guardrails --strict
openspec show repo-guardrails
openspec status --change repo-guardrails --json
```

Después:

```bash
openspec archive repo-guardrails
```

Con `skip_specs`, el archivo no sincroniza ninguna spec principal. El change se
mueve a `openspec/changes/archive/2026-12-04-repo-guardrails/`.

Borrar el archivo de pistas:

```bash
git rm openspec/changes/REPO_GUARDRAILS_PISTAS.md
```

Commit y PR:

```bash
git add -A
git commit -m "docs(repo): agregar guardrails de verificacion y CI"
git push -u origin repo-guardrails
```

Abrí el PR contra `Develop`.

---

## 9. Chuleta de comandos

### OpenSpec

```bash
openspec new change repo-guardrails
openspec status --change repo-guardrails --json
openspec instructions proposal --change repo-guardrails --json
openspec instructions design --change repo-guardrails --json
openspec instructions tasks --change repo-guardrails --json
openspec validate repo-guardrails --strict
openspec show repo-guardrails
openspec archive repo-guardrails
openspec list
openspec list --specs
```

### Make

```bash
make help
make doctor
make check
make check-all
make db-check
make git-verify
make git-history
make commitlint
make hooks
make coverage
make mobile-run-linux
make mobile-build-apk
```

### Verificación manual

```bash
cd apps/mobile
flutter analyze --fatal-warnings --fatal-infos
dart format --output=none --set-exit-if-changed lib test
flutter test --coverage

cd ../..
make check
make check-all
git ls-files | grep -E '(^|/)\.env$'
git log -p --all | grep -oE 'sb_secret_[A-Za-z0-9_-]{20,}'
grep -rn "secrets\." .github/workflows
```

---

## 10. Checklist final

- [ ] `skip_specs: true` está en `.openspec.yaml`.
- [ ] `proposal.md` tiene Why, What Changes, Capabilities, Impact, Non-goals,
      Riesgos y Rollout.
- [ ] `design.md` tiene decisiones con alternativa y motivo.
- [ ] `design.md` no tiene cuerpos de código.
- [ ] `tasks.md` tiene checkboxes y verificación por tarea.
- [ ] `openspec validate repo-guardrails --strict` pasa.
- [ ] `make check` verde.
- [ ] `make check-all` verde.
- [ ] CI verde en un PR real.
- [ ] `security.yml` probado con un secreto falso.
- [ ] `README.md` reproducible desde un clon limpio.
- [ ] `AGENTS.md` usable por un agente nuevo.
- [ ] `docs/BITACORA.md` registra la prueba de fuego por capa.
- [ ] `docs/GUIA_DE_CIMIENTO.md` §3.6 y §5.6 coinciden con lo implementado.
- [ ] El archivo de pistas fue borrado.
- [ ] El change fue archivado.

---

## 11. Problemas frecuentes

| Problema | Causa | Solución |
|---|---|---|
| `validate` rechaza por cero deltas | Falta `skip_specs` | Agregar `skip_specs: true` al `.openspec.yaml` |
| `specs` no aparece como `skipped` | YAML mal indentado o archivo incorrecto | Revisar `openspec/changes/repo-guardrails/.openspec.yaml` |
| El hook no se ejecuta | `core.hooksPath` no configurado | `make hooks` |
| El hook no es ejecutable | Falta permiso | `chmod +x .githooks/commit-msg` |
| El CI no se dispara | Rama incorrecta | Verificar `on.push.branches: [Develop]` |
| `supabase start` falla | Docker apagado o puertos ocupados | `docker info`, `supabase stop`, liberar puertos |
| `gitleaks` no existe local | No está instalado | Usar `make git-history`; en CI lo corre la action |
| `build_runner` falla al actualizar | La versión nueva no es resoluble | Ignorar ese PR de Dependabot |
| `dart format` reescribe todo | Formato previo distinto | Correr `make -C apps/mobile format` una vez antes del gate |
| `.vscode` sigue trackeado | Falta `git rm --cached` | Ejecutarlo y commitear |
| `make check-all` borra datos locales | `supabase db reset` | Es esperado; no usarlo si necesitás la DB local |

---

## 12. Fuera de alcance

No pertenece a `repo-guardrails`:

- `apps/web`.
- Auth.
- RPC públicas.
- Storage.
- CD o deploy automático.
- Flavors y firma de release.
- Umbral numérico de cobertura.
- Archify.
- `core/network/network_info.dart`.
- `core/services/cache_manager.dart`.
- `core/share/share_text_builder.dart`.
- `core/config/app_config.dart`.
- `core/common/usecase.dart`.
- `fpdart`.
- Features `rates`, `calculator` y `settings`.

Eso va con `feature-rates` y los changes siguientes.
