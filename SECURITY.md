# Seguridad

Cambiami maneja tasas de cambio y un secreto compartido entre el colector y la
Edge Function. Este documento fija qué es secreto, dónde vive, cómo se rota y
cómo se reporta un problema.

## Superficie de secretos

| Secreto | Dónde vive | Nunca debe estar en |
|---|---|---|
| `COLLECTOR_SECRET` | `.env` local, `supabase/functions/.env` y el entorno de la Edge Function (`supabase secrets set`) | Código, tests, workflows, historial de git, capturas |
| `SUPABASE_SERVICE_ROLE_KEY` | Solo en el runtime de Supabase; la inyecta la plataforma | La app, el repo, el CI o una Edge Function que no la necesite |
| `SUPABASE_ACCESS_TOKEN` | Entorno local o gestor de secretos para `supabase` CLI | Commits, scripts versionados, workflows |
| `SUPABASE_PUBLISHABLE_KEY` | Puede viajar en el cliente | Valores reales en documentación o tests |

Reglas:

- `.env`, `.env.*` y `supabase/functions/.env` están en `.gitignore`. El único
  archivo versionado con placeholders es `.env.example`.
- Ningún workflow usa secretos de Supabase ni `COLLECTOR_SECRET`. El CI corre con
  `permissions: contents: read` y `secrets.GITHUB_TOKEN` como único secreto si
  hiciera falta.
- `make git-verify` bloquea `.env` trackeados, patrones de secreto y errores de
  whitespace. `security.yml` añade `gitleaks` sobre el historial completo.
- No uses `--no-verify` para saltar el hook: el CI valida la misma convención.

## Rotación

### `COLLECTOR_SECRET`

1. Genera un valor largo y aleatorio (por ejemplo, `openssl rand -hex 32`).
2. Actualízalo en el proyecto remoto:
   `supabase secrets set COLLECTOR_SECRET=<nuevo>`.
3. Actualiza `.env` y `supabase/functions/.env` en tu máquina.
4. Redespliega la Edge Function (`make deploy`) y reinicia `make fn-serve`.
5. Verifica una corrida real del colector y revoca el valor anterior.

### Claves de Supabase

- La `service_role` se rota desde el dashboard del proyecto. Después de rotarla,
  redespliega las funciones que la usan y actualiza el gestor de secretos.
- Un `SUPABASE_ACCESS_TOKEN` comprometido se revoca en
  `https://supabase.com/dashboard/account/tokens` y se genera otro.

### Si un secreto llegó a un commit

1. Rótalo de inmediato; asume que el valor viejo ya es público.
2. Revisa logs y uso anómalo del proyecto.
3. Limpia el historial con `git filter-repo` o la herramienta equivalente y
   coordina el `push --force-with-lease` con el equipo.
4. Registra el incidente y la rotación en la bitácora.

## Reporte

No abras un issue público con detalles de explotación. Usa el reporte privado de
vulnerabilidades de GitHub:

1. Entra en la pestaña **Security** del repositorio.
2. Elige **Advisories** → **Report a vulnerability**.
3. Incluye versión o commit afectado, pasos para reproducir, impacto y, si
   aplica, una propuesta de corrección.

Si el reporte privado no está disponible, contacta al mantenedor del repositorio
por GitHub sin publicar detalles. Habrá un acuse de recibo y una ventana de
corrección antes de cualquier divulgación.
