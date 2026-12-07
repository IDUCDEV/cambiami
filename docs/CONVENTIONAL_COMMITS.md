# Cambiami — Convención de commits

> **Estado:** vigente · **Versión:** 1.0 · **Fecha:** 2026-12-07
> **Entradas:** `openspec/changes/repo-guardrails/design.md` (D1), `.githooks/commit-msg`
> **Salida:** mensajes de commit válidos para el hook local, `make commitlint` y el CI.

Guía de consulta rápida. Si el hook rechaza un mensaje, la respuesta está aquí.

---

## 1. Formato

```text
<tipo>(<scope>): <descripción>

[cuerpo opcional]

[footer opcional]
```

Ejemplo mínimo:

```text
feat(rates): agregar filtro por moneda
```

Reglas duras que valida el hook:

| Regla | Detalle |
|---|---|
| Tipo obligatorio | Uno de la tabla de §2 |
| Scope | Opcional, entre paréntesis, kebab-case: `(app-shell)`, `(ci)` |
| Separador | Dos puntos y un espacio: `: ` |
| Descripción | Empieza en minúscula (se permiten tildes y `ñ`) |
| Asunto | Máximo 100 caracteres |
| Exentos | `Merge ...`, `Revert ...`, `fixup! ...`, `squash! ...` |

El hook **no** valida el cuerpo ni el footer; eso lo revisa la persona en el PR.

---

## 2. Tipos

| Tipo | Cuándo usarlo | Ejemplo |
|---|---|---|
| `feat` | Nueva capacidad visible para el usuario | `feat(rates): agregar filtro por moneda` |
| `fix` | Corrige un comportamiento incorrecto | `fix(collector): reintentar tras timeout` |
| `refactor` | Cambia la estructura sin cambiar el comportamiento | `refactor(core): extraer formateador de montos` |
| `test` | Solo tests | `test(calculator): cubrir conversión inversa` |
| `docs` | Solo documentación | `docs(adr): documentar la cache local` |
| `chore` | Mantenimiento que no es código productivo | `chore(deps): actualizar bloc_test` |
| `ci` | Workflows, hooks, configuración de CI | `ci(repo): separar workflows mobile y db` |
| `build` | Build, Gradle, `pubspec.yaml`, toolchain | `build(mobile): subir minSdk` |
| `perf` | Mejora de rendimiento | `perf(rates): cachear tasas en memoria` |
| `revert` | Revierte un commit anterior | `revert: feat(rates): agregar filtro` |

---

## 3. Scopes del repo

| Scope | Cubre |
|---|---|
| `repo` | Raíz, Makefile, documentación, OpenSpec |
| `mobile` | `apps/mobile` como conjunto (build, pubspec) |
| `core` | `apps/mobile/lib/core` |
| `app-shell` | Arranque, navegación, armazón |
| `rates` | Consulta y cache de tasas |
| `collector` | Recolección de tasas |
| `calculator` | Conversión y cálculo |
| `settings` | Preferencias y moneda por defecto |
| `db` | `supabase/migrations`, pgTAP, seed |
| `ci` | `.github/workflows` |
| `deps` | Dependencias y actualizaciones |
| `l10n` | Traducciones y `gen-l10n` |
| `di` | Inyección de dependencias y código generado |

Si dudas del scope, usa el módulo que más cambia. No inventes scopes nuevos sin
que exista la carpeta o la capability.

---

## 4. Cuerpo y footer

El cuerpo explica **por qué**, no qué. Se separa del asunto con una línea en blanco
y se envuelve a 72 columnas.

```text
fix(collector): conservar la tasa anterior si la API falla

El colector borraba la fila antes de confirmar la respuesta. Ahora
escribe en una transacción y deja la última tasa válida si el
proveedor devuelve error.

Refs: #42
```

Breaking change: `!` después del tipo/scope y footer `BREAKING CHANGE:`.

```text
feat(rates)!: cambiar el contrato de Rate

BREAKING CHANGE: `Rate` ahora expone `updatedAt` en UTC y elimina
`fetched_at`. Los consumidores deben migrar en el mismo PR.
```

---

## 5. Ejemplos que el hook rechaza

| Mensaje | Por qué falla | Corrección |
|---|---|---|
| `Feat(rates): agregar filtro` | Tipo en mayúscula | `feat(rates): agregar filtro` |
| `feat(Rates): agregar filtro` | Scope con mayúscula | `feat(rates): agregar filtro` |
| `feat rates: agregar filtro` | Falta paréntesis | `feat(rates): agregar filtro` |
| `feat(rates): Agregar filtro` | Descripción en mayúscula | `feat(rates): agregar filtro` |
| `arreglar el colector` | Sin tipo | `fix(collector): arreglar el colector` |
| `feat(rates): agregar filtro de moneda para el listado principal de la pantalla` | Supera 100 caracteres | Acortar el asunto y mover detalle al cuerpo |

---

## 6. Comandos

```bash
# Revisar qué entra
git status
git diff --cached

# Commit de una línea
git commit -m "feat(rates): agregar filtro por moneda"

# Commit con cuerpo
git commit -m "fix(collector): conservar la tasa anterior" -m "Escribe en transacción."

# Mensaje largo en el editor
git commit

# Corregir el último commit (también pasa por el hook)
git commit --amend -m "fix(collector): conservar la tasa anterior"

# Validar el asunto del último commit sin commitear
make commitlint

# Activar el hook en un clon nuevo
make hooks
```

No uses `--no-verify`: salta el hook local, pero el CI sigue validando y el
mensaje queda en el historial.

---

## 7. Checklist antes de commitear

- [ ] El asunto empieza con un tipo de §2.
- [ ] El scope, si existe, es uno de §3 y va entre paréntesis.
- [ ] Hay `: ` entre el scope y la descripción.
- [ ] La descripción empieza en minúscula.
- [ ] El asunto cabe en 100 caracteres.
- [ ] Si rompe contrato, lleva `!` y footer `BREAKING CHANGE:`.
- [ ] El commit hace una sola cosa coherente.
