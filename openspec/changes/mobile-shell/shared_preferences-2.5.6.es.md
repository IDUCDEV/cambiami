# shared_preferences 2.5.6 — Traducción fiel (ES)

> **Fuente:** <https://pub.dev/packages/shared_preferences>  
> **Versión:** 2.5.6 · **Publicado:** hace 46 días · **Publisher:** flutter.dev  
> **SDK:** Flutter · **Plataformas:** Android, iOS, Linux, macOS, web, Windows  
> **Licencia:** BSD-3-Clause  
> **Nota:** Esta es una traducción fiel al español del README de pub.dev. El código, identificadores, nombres de API, claves y URLs se mantienen sin traducir. Para la referencia completa de API, consulta la [documentación de API](https://pub.dev/documentation/shared_preferences/latest/).

---

# Plugin Shared preferences

[![pub package](https://img.shields.io/pub/v/shared_preferences.svg)](https://pub.dev/packages/shared_preferences)

Envuelve almacenamiento persistente específico de cada plataforma para datos simples (NSUserDefaults en iOS y macOS, SharedPreferences en Android, etc.). Los datos pueden persistirse en disco de forma asíncrona, y no hay garantía de que las escrituras se persistan en disco después de retornar, por lo que este plugin no debe usarse para almacenar datos críticos.

Los tipos de datos soportados son `int`, `double`, `bool`, `String` y `List<String>`.

|  | Android | iOS | Linux | macOS | Web | Windows |
| --- | --- | --- | --- | --- | --- | --- |
| **Soporte** | SDK 24+ | 13.0+ | Any | 10.15+ | Any | Any |

## Uso

## SharedPreferences vs SharedPreferencesAsync vs SharedPreferencesWithCache

A partir de la versión 2.3.0 hay tres APIs disponibles que se pueden usar en este paquete. [SharedPreferences] es una API legacy que será deprecada en el futuro. Recomendamos encarecidamente a cualquier usuario nuevo del plugin usar en su lugar las APIs más nuevas [SharedPreferencesAsync] o [SharedPreferencesWithCache].

Considera migrar el código existente a una de las nuevas APIs. Consulta [más abajo](#migración-desde-sharedpreferences-a-sharedpreferencesasyncwithcache) para más información.

### Caché y getters async o sync

[SharedPreferences] y [SharedPreferencesWithCache] usan ambos una caché local para almacenar preferencias. Esto permite llamadas get síncronas después de que la llamada de configuración inicial obtiene las preferencias desde la plataforma. Sin embargo, la caché también puede presentar problemas:

- Si estás usando `shared_preferences` desde múltiples isolates, ya que cada isolate tiene su propio singleton y caché.

- Si estás usando `shared_preferences` en múltiples instancias de engine (incluyendo las creadas por plugins que crean contextos en segundo plano en dispositivos móviles, como `firebase_messaging`).

- Si estás modificando el almacén de preferencias del sistema subyacente mediante algo distinto al plugin `shared_preferences`, como código nativo.

Esto se puede remediar llamando al método `reload` antes de usar un getter según sea necesario. Si la mayoría de las llamadas get necesitan un reload, considera usar [SharedPreferencesAsync] en su lugar.

[SharedPreferencesAsync] no utiliza una caché local, lo que hace que todas las llamadas sean llamadas asíncronas a la solución de almacenamiento de las plataformas host. Esto puede ser menos performante, pero siempre debería proporcionar los datos más recientes almacenados en la plataforma nativa, independientemente del proceso que se haya usado para almacenarlos.

### Almacenamiento de la plataforma Android

Las APIs [SharedPreferencesAsync] y [SharedPreferencesWithCache] pueden usar [DataStore Preferences](https://developer.android.com/topic/libraries/architecture/datastore) o [Android SharedPreferences](https://developer.android.com/reference/android/content/SharedPreferences) para almacenar datos. En la mayoría de los casos deberías usar la opción por defecto de DataStore Preferences, ya que es el sistema de almacenamiento de preferencias recomendado por la plataforma. Sin embargo, en algunos casos puede que necesites interactuar con preferencias que fueron escritas en SharedPreferences por código que no controlas.

Para usar el backend de `Android SharedPreferences`, usa `SharedPreferencesAsyncAndroidOptions` cuando uses [SharedPreferencesAsync] en Android.

```dart
import 'package:shared_preferences_android/shared_preferences_android.dart';
```

```dart
const SharedPreferencesAsyncAndroidOptions options =
    SharedPreferencesAsyncAndroidOptions(
  backend: SharedPreferencesAndroidBackendLibrary.SharedPreferences,
  originalSharedPreferencesOptions: AndroidSharedPreferencesStoreOptions(
    fileName: 'the_name_of_a_file',
  ),
);
```

La API [SharedPreferences] usa la herramienta nativa [Android SharedPreferences](https://developer.android.com/reference/android/content/SharedPreferences) para almacenar datos.

## Ejemplos

Aquí hay pequeños ejemplos que muestran cómo usar la API.

### SharedPreferences

#### Escribir datos

```dart
// Obtain shared preferences.
final SharedPreferences prefs = await SharedPreferences.getInstance();

// Save an integer value to 'counter' key.
await prefs.setInt('counter', 10);
// Save an boolean value to 'repeat' key.
await prefs.setBool('repeat', true);
// Save an double value to 'decimal' key.
await prefs.setDouble('decimal', 1.5);
// Save an String value to 'action' key.
await prefs.setString('action', 'Start');
// Save an list of strings to 'items' key.
await prefs.setStringList('items', <String>['Earth', 'Moon', 'Sun']);
```

#### Leer datos

```dart
// Try reading data from the 'counter' key. If it doesn't exist, returns null.
final int? counter = prefs.getInt('counter');
// Try reading data from the 'repeat' key. If it doesn't exist, returns null.
final bool? repeat = prefs.getBool('repeat');
// Try reading data from the 'decimal' key. If it doesn't exist, returns null.
final double? decimal = prefs.getDouble('decimal');
// Try reading data from the 'action' key. If it doesn't exist, returns null.
final String? action = prefs.getString('action');
// Try reading data from the 'items' key. If it doesn't exist, returns null.
final List<String>? items = prefs.getStringList('items');
```

#### Eliminar una entrada

```dart
// Remove data for the 'counter' key.
await prefs.remove('counter');
```

### SharedPreferencesAsync

```dart
final asyncPrefs = SharedPreferencesAsync();

await asyncPrefs.setBool('repeat', true);
await asyncPrefs.setString('action', 'Start');

final bool? repeat = await asyncPrefs.getBool('repeat');
final String? action = await asyncPrefs.getString('action');

await asyncPrefs.remove('repeat');

// Any time a filter option is included as a method parameter, strongly consider
// using it to avoid potentially unwanted side effects.
await asyncPrefs.clear(allowList: <String>{'action', 'repeat'});
```

### SharedPreferencesWithCache

```dart
final SharedPreferencesWithCache prefsWithCache =
    await SharedPreferencesWithCache.create(
  cacheOptions: const SharedPreferencesWithCacheOptions(
    // When an allowlist is included, any keys that aren't included cannot be used.
    allowList: <String>{'repeat', 'action'},
  ),
);

await prefsWithCache.setBool('repeat', true);
await prefsWithCache.setString('action', 'Start');

final bool? repeat = prefsWithCache.getBool('repeat');
final String? action = prefsWithCache.getString('action');

await prefsWithCache.remove('repeat');

// Since the filter options are set at creation, they aren't needed during clear.
await prefsWithCache.clear();
```

### Migración y prefijos

#### Migración desde SharedPreferences a SharedPreferencesAsync/WithCache

Para migrar a las APIs más nuevas `SharedPreferencesAsync` o `SharedPreferencesWithCache`, importa la utilidad de migración y proporciónale la instancia de `SharedPreferences` que se estaba usando previamente, así como las opciones para las opciones de la nueva API deseada.

Esto se puede ejecutar en cada lanzamiento sin pérdida de datos siempre que `migrationCompletedKey` no se altere ni se elimine.

```dart
import 'package:shared_preferences/util/legacy_to_async_migration_util.dart';

// ···
const sharedPreferencesOptions = SharedPreferencesOptions();
final SharedPreferences prefs = await SharedPreferences.getInstance();
await migrateLegacySharedPreferencesToSharedPreferencesAsyncIfNecessary(
  legacySharedPreferencesInstance: prefs,
  sharedPreferencesAsyncOptions: sharedPreferencesOptions,
  migrationCompletedKey: 'migrationCompleted',
);
```

#### Agregar, eliminar o cambiar prefijos en SharedPreferences

Por defecto, la clase `SharedPreferences` solo leerá (y escribirá) preferencias que comiencen con el prefijo `flutter.`. Todo esto se maneja internamente por el plugin y no requiere agregar manualmente este prefijo.

Alternativamente, `SharedPreferences` puede configurarse para usar cualquier prefijo agregando una llamada a `setPrefix` antes de que se instancien instancias de `SharedPreferences`. Llamar a `setPrefix` después de que se cree una instancia de `SharedPreferences` fallará. Establecer el prefijo a una cadena vacía `''` permitirá el acceso a todas las preferencias creadas por cualquier versión no-Flutter de la app (para migrar desde una app nativa a Flutter).

Si el prefijo se establece a un valor como `''` que hace que lea valores que originalmente no fueron almacenados por `SharedPreferences`, inicializar `SharedPreferences` puede fallar si alguno de los valores es de tipos que no son soportados por `SharedPreferences`. En este caso, puedes establecer un `allowList` que contenga solo preferencias de tipos soportados.

Si decides eliminar el prefijo por completo, todavía puedes acceder a preferencias creadas previamente agregando manualmente el prefijo anterior `flutter.` al inicio de la clave de preferencia.

Si has estado usando `SharedPreferences` con el prefijo por defecto pero deseas cambiar a un nuevo prefijo, necesitarás transformar tus preferencias actuales manualmente para agregar el nuevo prefijo; de lo contrario, las preferencias antiguas serán inaccesibles.

### Ubicación de almacenamiento por plataforma

| Plataforma | SharedPreferences | SharedPreferencesAsync/WithCache |
| --- | --- | --- |
| Android | SharedPreferences | DataStore Preferences or SharedPreferences |
| iOS | NSUserDefaults | NSUserDefaults |
| Linux | In the XDG_DATA_HOME directory | In the XDG_DATA_HOME directory |
| macOS | NSUserDefaults | NSUserDefaults |
| Web | LocalStorage | LocalStorage |
| Windows | In the roaming AppData directory | In the roaming AppData directory |

---

## Secciones relevantes para el reto 3.3 (guía de lectura)

Para `PreferencesService` + `SharedPreferencesWithCache` en v2.5.x, presta atención especial a:

1. **`SharedPreferencesWithCache.create(cacheOptions: SharedPreferencesWithCacheOptions(...))`**: el `allowList` se define al crear la instancia.
2. **Comentario del ejemplo**: “When an allowlist is included, any keys that aren't included cannot be used.” Verifica en la API qué significa exactamente “cannot be used” (excepción, no-op, filtrado) para la versión que usas.
3. **Cache local**: getters síncronos tras el setup inicial; considera `reload` si hay múltiples isolates/procesos/escrituras externas. En el reto, tu doble en memoria debe aislar plataforma.
4. **Tipos soportados**: `int`, `double`, `bool`, `String`, `List<String>`; el reto usa valores `String`.
5. **`clear()`**: con `SharedPreferencesWithCache`, las opciones de filtro se fijan en la creación; `clear()` no necesita filtro. Evalúa si tu contrato expone `clear` o solo `remove` por clave.

> Esta guía de lectura es un apoyo para el reto; no sustituye la verificación en la API oficial de la versión 2.5.x.
