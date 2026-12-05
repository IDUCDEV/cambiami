# ADR 0008 · Conectividad y refresco al reconectar

- **Estado:** aceptada
- **Fecha:** 2026-12-03
- **Decisores:** IDUCDEV
- **Relacionados:** `docs/FEATURES.md` §6 y §10, `docs/PLAN_DE_DESARROLLO.md`,
  `openspec/changes/feature-rates/` (D12), ADR 0003, ADR 0004

## Contexto

La app es offline-first: abre con el catálogo cacheado, intenta refrescar en
segundo plano y conserva las filas si el refresco falla (`REQ-CAT-001`). La
calculadora, además, debe seguir operando sin red y refrescarse sola cuando la
conexión vuelve, sin reiniciar ni perder el monto (`REQ-CAL-004`).

El diseño de `feature-rates` resolvía `sinConexion` observando si la última
petición HTTP había fallado (`RateStatusResolver` y `hasConnectionError`). Eso
cubre el estado, pero deja dos huecos:

- Sin red, cada refresco espera el timeout completo antes de caer a cache.
- Nada escucha la reconexión, así que el refresco automático no existe.

Se necesita una señal de conectividad real (no solo "hay una interfaz de red
levantada"), pero el dominio no puede depender de un plugin.

## Decisión

### 1. Paquete: `internet_connection_checker_plus` detrás de `NetworkInfo`

Se agrega `internet_connection_checker_plus` como dependencia de la app, **solo
en la capa de infraestructura**. El paquete verifica alcanzabilidad real contra
endpoints globales, no únicamente el estado de la interfaz local.

La app no lo importa directamente. Se define un contrato en `core/network/`:

```dart
abstract class NetworkInfo {
  Future<bool> get hasInternetAccess;
  Stream<bool> get onStatusChange;
}
```

`NetworkInfoImpl` es el único archivo que importa el paquete. Vive en
`core/network/network_info_impl.dart`, se registra en DI y se usa como
`@lazySingleton` con `dispose` en `onDispose` si se crea una instancia propia
(`InternetConnection.createInstance()`); nunca se llama `dispose` sobre el
singleton global del paquete.

### 2. Repositorio: pre-check antes de la red, cache como respaldo

`RatesRepositoryImpl` recibe `NetworkInfo` por constructor:

- `fetchLatestRates()` consulta `hasInternetAccess` antes de tocar el datasource
  remoto.
- Si es `false`, devuelve `NetworkFailure` sin petición y el cubit conserva las
  filas cacheadas con estado `sinConexion`.
- Si es `true`, ejecuta la petición. Un fallo HTTP, de parseo o de red sigue
  cayendo a cache igual que antes.

La conectividad es un atajo, **no la fuente de verdad**: que el dispositivo
reporte internet no garantiza que Supabase responda. `NetworkException` y
`NetworkFailure` siguen siendo el contrato real (ADR 0004).

### 3. Cubit: refresco al reconectar

`RatesCubit` se suscribe a `onStatusChange` y ejecuta `refresh()` **una sola vez**
en la transición de desconectado a conectado, no en cada emisión. Cancela la
suscripción en `close()`. La calculadora no consulta conectividad: recibe el
estado derivado que ya emite `RatesCubit`.

### 4. Tests sin el plugin

Los tests de repositorio y cubit usan un fake de `NetworkInfo` con un
`StreamController` controlado. El plugin real solo se ejercita en el adapter, o
no se ejercita en unit tests. Ningún test de `feature-rates` importa
`internet_connection_checker_plus`.

**Alternativas descartadas:**

| Alternativa | Por qué no |
|---|---|
| `connectivity_plus` únicamente | Informa el tipo de interfaz, no si hay internet alcanzable; en WiFi cautivo o sin salida reporta conectado |
| Implementar el chequeo con un `Socket` o DNS propio | Duplica lo que el paquete ya resuelve, con más código y sin endpoints configurables |
| No detectar y confiar solo en el fallo HTTP | Espera el timeout en cada refresco offline y no permite el refresco automático que exige `REQ-CAL-004` |
| Importar el paquete en `RatesRepositoryImpl` | Acopla datos y tests a un plugin; viola la regla de dependencias de `docs/FEATURES.md` §8 |

## Consecuencias

- Una dependencia nueva en `apps/mobile/pubspec.yaml`, con su entrada en
  `pubspec.lock`; el `Makefile` no cambia.
- `core/network/` deja de ser una carpeta vacía prevista en `docs/FEATURES.md`
  §7.
- El arranque no se bloquea: el catálogo se pinta desde cache y la comprobación
  de conectividad precede solo al refresco.
- La app puede tardar un instante más en decidir el refresco cuando la red es
  inestable; el estado visible sigue saliendo del cache.
- Si se cambia de paquete de conectividad, solo se reemplaza el adapter.

## Cuándo se aplica

Esta decisión se implementa dentro de `feature-rates`, antes del datasource
remoto y del `RatesCubit` (tareas 2.7, 2.8 y 4.6). Al momento de escribir este
ADR el paquete todavía no está en `pubspec.yaml`: la dependencia entra con esa
feature, no con el cascarón de `mobile-shell`.
