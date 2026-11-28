# Documentación oficial de `get_it` e `injectable` — traducción al español

> **Fuentes oficiales**
>
> - `get_it` 9.3.0: <https://pub.dev/packages/get_it>
> - `injectable` 3.0.0: <https://pub.dev/packages/injectable>
>
> Consultadas el 28 de noviembre de 2026. Este archivo es la **unión de los dos
> README publicados en pub.dev**, traducidos al español. Se omiten los elementos
> decorativos del sitio (navegación, insignias, contadores de “likes”,
> patrocinios y metadatos repetidos). El código se conserva tal cual; solo se
> traducen los comentarios.
>
> Los ejemplos usan nombres genéricos (`ApiClient`, `ServiceA`, etc.). **No son la
> solución al reto 4.1**: son la referencia oficial para que decidas tu diseño.

---

## Mapa rápido para el reto 4.1

| Lo que necesitas | Dónde leerlo |
|---|---|
| Qué es un localizador y por qué sirve | Parte I · “¿Por qué `get_it`?” y “Inicio rápido” |
| Cómo crear el localizador global y la función de configuración | Parte II · “Configuración” |
| Cómo registrar clases propias con anotaciones | Parte II · “Registrar factories” y “Registrar singletons” |
| Cómo pedir el servicio por su contrato abstracto | Parte II · “Vincular clases abstractas a implementaciones” |
| Cómo crear `SharedPreferencesWithCache` (asíncrono) | Parte II · “Registrar injectables asíncronos” y “Pre-resolución de futures” |
| Cómo registrar tipos de terceros | Parte II · “Registrar tipos de terceros” y “Incluir micropaquetes y módulos externos” |
| Cómo ejecutar el generador y por qué no editar el `.config.dart` | Parte II · “Ejecutar el generador” y “Dentro del archivo generado” |
| Cómo aislar los tests y limpiar el localizador | Parte I · “Soporte para tests” |

> Nota de versión: el README de `get_it` muestra `get_it: ^8.0.2` en su sección
> de instalación, pero la versión publicada es **9.3.0**. En Cambiami el
> `pubspec.yaml` ya declara `^9.3.0`; no lo cambies.

---

# Parte I — `get_it`

> 📚 **Documentación completa disponible en flutter-it.dev**:
> <https://flutter-it.dev> — guías detalladas, ejemplos y buenas prácticas.

**Un localizador de servicios rapidísimo para Dart y Flutter que simplifica la
gestión de dependencias.**

A medida que tu aplicación crece, necesitas una manera de acceder a servicios,
modelos y lógica de negocio desde cualquier lugar sin acoplar estrechamente tu
código al árbol de widgets. `get_it` es un localizador de servicios simple y
seguro en tipos que te da acceso **O(1)** a tus objetos desde cualquier punto de
la app: sin `BuildContext`, sin generación de código y sin magia.

Piénsalo como un contenedor inteligente que guarda los objetos importantes de tu
app. Los registras una vez al iniciar y luego accedes a ellos desde cualquier
lugar. Simple, rápido y fácil de testear.

> **`flutter_it` es un set de construcción**: `get_it` funciona perfectamente por
> sí solo, o puedes combinarlo con paquetes como
> [`watch_it`](https://pub.dev/packages/watch_it) (gestión de estado),
> [`command_it`](https://pub.dev/packages/command_it) (comandos) o
> [`listen_it`](https://pub.dev/packages/listen_it) (operadores reactivos). Usa
> lo que necesites, cuando lo necesites.

## ¿Por qué `get_it`?

- **⚡ Rapidísimo** — búsquedas O(1) usando los `Map` nativos de Dart. Sin
  reflexión, sin búsquedas lentas.
- **🎯 Seguro en tipos** — comprobación completa en tiempo de compilación
  mediante genéricos. Los errores se detectan antes de ejecutar.
- **🧪 Fácil de testear** — sustituye fácilmente las implementaciones reales por
  mocks. Reinicia y vuelve a configurar entre tests.
- **🌳 Sin `BuildContext`** — accede a tus objetos desde cualquier sitio: lógica
  de negocio, utilidades o incluso paquetes Dart puros.
- **📦 Agnóstico al framework** — funciona en Flutter, Dart puro, servidores y
  aplicaciones de línea de comandos. No requiere dependencias de Flutter.
- **🔧 Cero código repetitivo** — sin generación de código, sin `build_runner`,
  sin anotaciones. Solo registras y usas.

Más información sobre la filosofía detrás de `get_it`:
<https://flutter-it.dev/documentation/get_it/getting_started>

> 💡 **¿Nuevo en los localizadores de servicios?** Lee el artículo clásico de
> Martin Fowler sobre [Inversion of Control Containers and the Dependency
> Injection pattern](https://martinfowler.com/articles/injection.html), o este
> [artículo detallado sobre localizadores de servicios con
> Flutter](https://blog.burkharts.net/one-to-find-them-all-how-to-use-service-locators-with-flutter).

## Inicio rápido

### Instalación

Añade a tu `pubspec.yaml`:

```yaml
dependencies:
  get_it: ^8.0.2
```

### Uso básico

```dart
import 'package:get_it/get_it.dart';

// Crea una instancia global (o usa GetIt.instance)
final getIt = GetIt.instance;

// 1. Define tus servicios
class ApiClient {
  Future<void> fetchData() async { /* ... */ }
}

class UserRepository {
  final ApiClient apiClient;
  UserRepository(this.apiClient);
}

// 2. Regístralos al iniciar la app
void configureDependencies() {
  getIt.registerSingleton<ApiClient>(ApiClient());
  getIt.registerLazySingleton<UserRepository>(
    () => UserRepository(getIt<ApiClient>())
  );
}

// 3. Accede desde cualquier lugar de la app
class MyHomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () {
        // ¡No hace falta pasar BuildContext!
        getIt<UserRepository>().apiClient.fetchData();
      },
      child: Text('Fetch Data'),
    );
  }
}
```

**Eso es todo.** Tres pasos sencillos: definir, registrar, acceder.

## Características principales

### Tipos de registro

Elige el tiempo de vida que encaje con tu necesidad:

- **Singleton** — se crea una vez y se comparte en todas partes. Ideal para
  servicios que mantienen estado.
- **LazySingleton** — se crea en el primer acceso. Retrasa la inicialización
  hasta que se necesita.
- **Factory** — una instancia nueva cada vez. Ideal para servicios sin estado o
  objetos de vida corta.

> **Evita los *tear-offs* sin tipo como factories.** Registrar `getIt.call` (o un
> *tear-off* sin tipo de `getIt.get`) como `registerLazySingleton<Iface>(...)`
> vuelve a entrar en `get<Iface>()` y antes podía desbordar la pila. Para los
> *lazy singletons* (síncronos y asíncronos) y las cachés de factories, GetIt
> detecta esta autorresolución circular y lanza un `StateError` descriptivo. Los
> `registerFactory` normales no están protegidos, porque un factory que resuelve
> recursivamente su propio tipo (por ejemplo para construir un árbol) es un
> patrón legítimo. Prefiere `() => getIt<Impl>()` o una función con nombre que
> conserve el argumento de tipo concreto.

### Características avanzadas

- **Scopes (ámbitos)** — crea ámbitos jerárquicos de registro para distintos
  estados de la app (login/logout, sesiones, feature flags).
- **Objetos asíncronos** — registra objetos que necesitan inicialización
  asíncrona con orden entre dependencias.
- **Orquestación del arranque** — coordina fácilmente la inicialización de
  objetos asíncronos durante el arranque.
- **Instancias con nombre** — registra varias implementaciones del mismo tipo
  con nombres distintos.
- **Registros múltiples** — registra varias implementaciones y recupéralas todas
  como colección.
- **Dar de baja registros** — elimina registros con `unregister()`, con
  opción de disponer la instancia. Por defecto `unregister()` lanza una
  excepción si no hay nada registrado que coincida (normalmente significa que
  dispones una instancia más veces de la debida); define
  `getIt.skipUnregisterIfNotRegistered = true` para ignorar silenciosamente un
  registro ausente.

## Soporte para tests

A `get_it` le encanta testear:

- **Mocks fáciles** — sustituye implementaciones reales por mocks usando
  `allowReassignment` o `reset()`.
- **Aislamiento entre tests** — `reset()` limpia todos los registros entre
  pruebas.
- **Inyección por constructor** — usa parámetros opcionales en el constructor
  para inyectar mocks en los tests.

```dart
// En tests
setUp(() {
  getIt.registerSingleton<ApiClient>(MockApiClient());
});

tearDown(() async {
  await getIt.reset();
});
```

Guía de tests: <https://flutter-it.dev/documentation/get_it/testing>

## Extensión de DevTools

`get_it` incluye una extensión para DevTools que permite visualizar e inspeccionar
todos los objetos registrados en una app en ejecución:

- **Ver todos los registros** — tipo, nombre de instancia, scope, modo de
  registro, estado asíncrono, estado de listo y estado de creación.
- **Detalles de instancia** — ver el resultado de `toString()` de las instancias
  creadas para inspeccionar su estado.
- **Actualización manual** — actualiza la lista de registros cuando quieras con
  el botón de refresco.

### Configuración

1. **Activa los eventos de depuración** en tu app (normalmente en `main.dart`).
   Esto permite que la extensión reciba actualizaciones automáticas cuando
   cambian los registros:

```dart
void main() {
  GetIt.instance.debugEventsEnabled = true;
  // ... resto de tu configuración
  runApp(MyApp());
}
```

2. Ejecuta la app en modo **debug** y abre DevTools.
3. **Abre DevTools en el navegador**: la extensión solo funciona en la versión
   web de DevTools, no en la versión integrada en el IDE.
4. **Activa la extensión**: pulsa el botón **Extensions** (icono de puzzle) en la
   esquina superior derecha de DevTools y habilita la extensión `get_it`.
5. **Busca la pestaña “get_it”**: aparecerá como una pestaña nueva.

Más información sobre extensiones:
<https://docs.flutter.dev/tools/devtools/extensions>

> **💡 Consejo:** sobrescribe `toString()` en tus clases registradas para ver
> detalles útiles en la extensión. Por defecto, `toString()` de Dart solo muestra
> el nombre del tipo y el ID de instancia.

```dart
class UserRepository {
  final String userId;

  @override
  String toString() => 'UserRepository(userId: $userId)';
}
```

## Vistas previas de widgets en Flutter

`get_it` funciona sin problemas con el visor de widgets de Flutter. Como las
vistas previas se ejecutan de forma aislada, debes inicializar `get_it` dentro de
la propia vista previa:

```dart
@Preview()
Widget myPreview() {
  if (!getIt.isRegistered<MyService>()) {
    getIt.registerSingleton<MyService>(MockService());
  }
  return const MyWidget();
}
```

O usa un *wrapper* reutilizable para limpiar automáticamente:

```dart
@Preview(name: 'My Widget', wrapper: myWrapper)
Widget myPreview() => const MyWidget();
```

Guía: <https://flutter-it.dev/documentation/get_it/flutter_previews>

## Integración con el ecosistema

**`get_it` funciona por separado**: úsalo solo para inyección de dependencias en
cualquier proyecto Dart o Flutter.

**¿Quieres más?** Combínalo con otros paquetes del ecosistema `flutter_it`:

- **Opcional: [`watch_it`](https://pub.dev/packages/watch_it)** — gestión de
  estado reactiva construida sobre `get_it`. Observa objetos registrados y
  reconstruye widgets automáticamente.
- **Opcional: [`command_it`](https://pub.dev/packages/command_it)** — patrón
  comando con estados de carga y error. Se integra con servicios de `get_it`.
- **Opcional: [`listen_it`](https://pub.dev/packages/listen_it)** — operadores
  para `ValueListenable` (`map`, `where`, `debounce`). Úsalo con objetos
  registrados en `get_it`.

**Recuerda:** `flutter_it` es un set de construcción. Cada paquete funciona por
separado. Elige lo que necesites y combínalo a medida que crezcas.

## Desarrollo asistido por IA

Este paquete incluye una *Agent Skill* para asistentes de código con IA (Claude
Code, Cursor, GitHub Copilot, Codex, Gemini CLI y otros) en
`skills/get-it-expert/`. Les enseña las reglas críticas, patrones comunes y
anti-patrones de `get_it`. Instálala en tu proyecto con la herramienta oficial:

```bash
dart run skills@ get
```

Para las skills de todo el ecosistema y de los demás paquetes:

```bash
dart run skills@ add flutter-it/flutter_it
```

## Para saber más

### Documentación

- **[Getting Started](https://flutter-it.dev/documentation/get_it/getting_started)** —
  instalación, conceptos básicos, cuándo usar cada cosa.
- **[Object Registration](https://flutter-it.dev/documentation/get_it/object_registration)** —
  todos los tipos de registro, parámetros y disposición.
- **[Scopes](https://flutter-it.dev/documentation/get_it/scopes)** — ámbitos
  jerárquicos, sombreado y gestión.
- **[Async Objects](https://flutter-it.dev/documentation/get_it/async_objects)** —
  inicialización asíncrona, dependencias y `allReady()`.
- **[Testing](https://flutter-it.dev/documentation/get_it/testing)** — tests
  unitarios, de integración y estrategias de mocks.
- **[Advanced Topics](https://flutter-it.dev/documentation/get_it/advanced)** —
  instancias con nombre, varias instancias de GetIt, tipos en tiempo de ejecución.
- **[FAQ](https://flutter-it.dev/documentation/get_it/faq)** — preguntas
  frecuentes y solución de problemas.

### Comunidad y soporte

- **[Discord](https://discord.gg/ZHYHYCM38h)** — pide ayuda, comparte ideas.
- **[GitHub Issues](https://github.com/flutter-it/get_it/issues)** — reporta
  bugs y pide funcionalidades.
- **[GitHub Discussions](https://github.com/flutter-it/get_it/discussions)** —
  preguntas y patrones.

### Artículos y recursos

- [One to find them all: How to use Service Locators with Flutter](https://blog.burkharts.net/one-to-find-them-all-how-to-use-service-locators-with-flutter)
- [Let's get this party started: Startup orchestration with GetIt](https://blog.burkharts.net/lets-get-this-party-started-startup-orchestration-with-getit)
- [Martin Fowler on Service Locator Pattern](https://martinfowler.com/articles/injection.html)

## Contribuir

Las contribuciones son bienvenidas. Lee las
[guías de contribución](https://github.com/flutter-it/get_it/blob/main/CONTRIBUTING.md)
antes de enviar un PR.

## Licencia

Licencia MIT — consulta el archivo
[LICENSE](https://github.com/flutter-it/get_it/blob/main/LICENSE).

## Agradecimientos

Muchas gracias a [Brian Egan](https://github.com/brianegan) y
[Simon Lightfoot](https://github.com/slightfoot) por las conversaciones sobre
el diseño de la API.

---

# Parte II — `injectable`

**Injectable es un generador de código cómodo para `get_it`. Inspirado en la DI
de Angular, Guice DI e `inject.dart`.**

## Instalación

```yaml
dependencies:
  # añade injectable a tus dependencias
  injectable:
  # añade get_it
  get_it:

dev_dependencies:
  # añade el generador a dev_dependencies
  injectable_generator:
  # añade build runner si todavía no está
  build_runner:
```

## Soporte para LeanBuilder (experimental) ⚡

`injectable_generator` (2.12.0+) admite
[LeanBuilder](https://pub.dev/packages/lean_builder) para compilaciones
incrementales rapidísimas.

Para usar `lean_builder` en lugar de `build_runner`, añádelo a
`dev_dependencies`:

```yaml
dev_dependencies:
  injectable_generator: <latest-version>
  lean_builder: <latest-version>
```

Y ejecuta el generador con:

```terminal
# compilación única
dart run lean_builder build

# observar archivos y reconstruir al cambiar
dart run lean_builder watch
```

Para desactivar que `injectable_generator` use `build_runner`, añade esto a
`build.yaml`:

```yaml
targets:
  $default:
    builders:
      injectable_generator:injectable_builder:
        enabled: false
      injectable_generator:injectable_config_builder:
        enabled: false
```

## Configuración

1. Crea un nuevo archivo Dart y define una variable global para tu instancia de
   GetIt.
2. Define una función de nivel superior (llamémosla `configureDependencies`) y
   anótala con `@InjectableInit`.
3. Importa el **archivo generado** que se creará después. Su nombre sigue el del
   archivo que contiene la función anotada con `@InjectableInit`, por ejemplo
   `file_name.config.dart`.
4. Llama a la función de extensión **generada** `getIt.init()`, o al nombre
   personalizado que hayas puesto, dentro de tu función de configuración.

> Este ejemplo es para la versión 2 y posteriores.

```dart
import '<FILE_NAME>.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init', // valor por defecto
  preferRelativeImports: true, // valor por defecto
  asExtension: true, // valor por defecto
)
void configureDependencies() => getIt.init();
```

Nota: puedes decirle a injectable en qué directorios generar código con la
propiedad `generateForDir` dentro de `@InjectableInit`. Este ejemplo solo
procesa archivos dentro de la carpeta `test`:

```dart
import '<FILE_NAME>.config.dart';

@InjectableInit(generateForDir: ['test'])
void configureDependencies() => getIt.init();
```

4. Llama a `configureDependencies()` en tu función `main` antes de ejecutar la
   app:

```dart
void main() {
  configureDependencies();
  runApp(MyApp());
}
```

> **Nota para Cambiami:** si existe alguna dependencia con `@preResolve`, el
> `init()` generado devuelve un `Future` y debes hacer `await` antes de
> `runApp`. Ver la sección “Pre-resolución de futures” más abajo.

## Registrar factories

Lo único que tienes que hacer es anotar tus clases inyectables con
`@injectable` y dejar que el generador trabaje.

```dart
@injectable
class ServiceA {}

@injectable
class ServiceB {
  ServiceB(ServiceA serviceA);
}
```

### Cachés de factories

Para registrar factories en caché, pasa `true` a la propiedad `cache` dentro de
la anotación `@Injectable`:

```dart
@Injectable(cache: true)
class ServiceA {}
```

Más información sobre cachés en la
[documentación de get_it](https://flutter-it.dev/documentation/get_it/object_registration#cached-factories).

### Ejecutar el generador

Usa la opción `[watch]` para observar el sistema de archivos y reconstruir cuando
haga falta:

```terminal
flutter packages pub run build_runner watch
```

Si quieres que el generador se ejecute una sola vez y termine:

```terminal
flutter packages pub run build_runner build
```

### Dentro del archivo generado

Injectable generará las funciones de registro que necesitas:

```dart
import 'package:get_it/get_it.dart' as _i1;

extension GetItInjectableX on _i1.GetIt {
  /// inicializa el registro de dependencias del ámbito principal dentro de [GetIt]
  Future<_i1.GetIt> init({
    String? environment,
    _i2.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i2.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.factory<ServiceA>(() => ServiceA());
    gh.factory<ServiceB>(ServiceA(getIt<ServiceA>()));
    return this;
  }
}
```

> El archivo generado no se edita a mano: el próximo `build_runner` lo
> sobrescribe.

## Registrar singletons

Usa `@singleton` o `@lazySingleton` para anotar tus clases singleton. También
puedes usar la versión con constructor para pasar `signalsReady` a
`getIt.registerSingleton(signalsReady)`:

- `@Singleton(signalsReady: true)` → `getIt.registerSingleton(Model(), signalsReady: true)`
- `@LazySingleton()` → `getIt.registerLazySingleton(() => Model())`

```dart
@singleton // o @lazySingleton
class ApiProvider {}
```

## Disponer singletons

GetIt permite disponer instancias `singleton` y `lazySingleton` pasando un
*callback* de disposición a la función de registro. Injectable trabaja en el
mundo estático, así que no es posible pasar funciones de instancia en la
anotación; por suerte ofrece dos formas sencillas:

1. Anotar un método de instancia dentro de tu clase singleton con
   `@disposeMethod`:

```dart
@singleton // o lazySingleton
class DataSource {
  @disposeMethod
  void dispose() {
    // lógica para disponer la instancia
  }
}
```

2. Pasar una referencia a una función de disposición a las anotaciones
   `Singleton()` o `LazySingleton()`:

```dart
@Singleton(dispose: disposeDataSource)
class DataSource {
  void dispose() {
    // lógica para disponer la instancia
  }
}

/// la firma de la función de disposición debe ser Function(T instance)
FutureOr disposeDataSource(DataSource instance) {
  instance.dispose();
}
```

## Anotaciones `FactoryMethod` y `PostConstruct`

Como su nombre indica, `@FactoryMethod` le dice a injectable qué método usar para
crear la dependencia. Esto incluye constructores con nombre, constructores
`factory` y métodos `static create`.

```dart
@injectable
class MyRepository {
  @factoryMethod
  MyRepository.from(Service s);
}
```

Se usará el constructor llamado `from` al construir `MyRepository`:

```dart
factory<MyRepository>(MyRepository.from(getIt<Service>()))
```

También puedes anotar funciones `static create` o factories dentro de clases
abstractas con `@factoryMethod`:

```dart
@injectable
abstract class Service {
  @factoryMethod
  static ServiceImpl2 create(ApiClient client) => ServiceImpl2(client);

  @factoryMethod
  factory Service.from() => ServiceImpl();
}
```

Por otro lado, `@PostConstruct` se usa para inicializar la dependencia ya
construida, de forma síncrona o asíncrona, y solo incluye métodos públicos de
miembro:

```dart
@Injectable()
class SomeController {
  SomeController(Service service);

  @PostConstruct()
  void init() {
    // ...código de inicialización
  }
}
```

Ambas anotaciones aceptan un flag booleano opcional `preResolve`. Si el método
de creación o inicialización devuelve un `Future` y `preResolve` es `true`, el
`Future` se pre-resuelve (se espera) **antes** de registrar la dependencia en
GetIt; si no, se registra como dependencia asíncrona.

## Registrar injectables asíncronos

Requiere **GetIt >= 4.0.0**. Si quieres que la creación de tu instancia sea
asíncrona, necesitas un método inicializador `static`, porque los constructores
no pueden ser asíncronos:

```dart
class ApiClient {
  static Future<ApiClient> create(Deps ...) async {
    // ...
    return apiClient;
  }
}
```

Ahora anota la clase con `@injectable` y dile a injectable que use ese método
inicializador estático como factory mediante `@factoryMethod`:

```dart
@injectable // o lazy/singleton
class ApiClient {
  @factoryMethod
  static Future<ApiClient> create(Deps ...) async {
    // ...
    return apiClient;
  }
}
```

Injectable lo registrará automáticamente como factory asíncrono porque el tipo
de retorno es un `Future`.

#### Código generado:

```dart
factoryAsync<ApiClient>(() => ApiClient.create());
```

### Usar un módulo de registro (para dependencias de terceros)

Simplemente envuelve tu instancia en un `Future`:

```dart
@module
abstract class RegisterModule {
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}
```

No olvides llamar a `getAsync<T>()` en lugar de `get<T>()` cuando resuelvas un
injectable asíncrono.

## Pre-resolución de futures

Si quieres esperar el `Future` de antemano y registrar su valor ya resuelto,
anota tus dependencias asíncronas con `@preResolve`:

```dart
@module
abstract class RegisterModule {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
}
```

También funciona con las anotaciones `@factoryMethod` y `@postConstruct`:

```dart
@Injectable()
class AsyncService {
  AsyncService(Service service);

  // @preResolve -> esto también funciona
  @FactoryMethod(preResolve: true)
  static Future<AsyncService> create(@factoryParam String? param) =>
      Future.value(AsyncService(Service.from(param)));
}
```

```dart
@Injectable()
class SomeController {
  SomeController(Service service);

  // @preResolve -> esto también funciona
  @PostConstruct(preResolve: true)
  Future<AsyncService> init(@factoryParam String? param) =>
      Future.value(SomeController(Service.from(param)));
}
```

#### Código generado:

```dart
import 'package:get_it/get_it.dart' as _i1;

extension GetItInjectableX on _i1.GetIt {
  /// inicializa el registro de dependencias del ámbito principal dentro de [GetIt]
  Future<_i1.GetIt> init({
    String? environment,
    _i2.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i2.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final registerModule = _$RegisterModule();
    final sharedPreferences = await registerModule.prefs;
    gh.factory<SharedPreferences>(() => sharedPreferences);
    return this;
  }
}
```

Como ves, esto vuelve asíncrona tu función `init`, así que asegúrate de
**hacer `await`** de ella.

## Pasar parámetros a factories

Requiere **GetIt >= 4.0.0**.

Si trabajas con una clase que es tuya, anota el parámetro del constructor que
cambia con `@factoryParam`. Puedes tener **hasta dos parámetros como máximo**:

```dart
@injectable
class BackendService {
  BackendService(@factoryParam String url);
}
```

#### Código generado:

```dart
factoryParam<BackendService, String, dynamic>(
  (url, _) => BackendService(url),
);
```

### Usar un módulo de registro (para dependencias de terceros)

Si declaras un miembro del módulo como método en lugar de un simple *accessor*,
injectable lo tratará como un factory method, es decir, inyectará sus parámetros
como lo haría con un constructor normal.

Esto es parecido a anotar un parámetro inyectado con `@factoryParam`: injectable
lo tratará como parámetro de factory.

```dart
@module
abstract class RegisterModule {
  BackendService getService(ApiClient client, @factoryParam String url) =>
      BackendService(client, url);
}
```

#### Código generado:

```dart
factoryParam<BackendService, String, dynamic>(
  (url, _) => registerModule.getService(g<ApiClient>(), url),
);
```

## Vincular clases abstractas a implementaciones

Usa la propiedad `as` dentro de `Injectable(as:..)` para pasar el tipo abstracto
que implementa la dependencia registrada:

```dart
@Injectable(as: Service)
class ServiceImpl implements Service {}

// o
@Singleton(as: Service)
class ServiceImpl implements Service {}

// o
@LazySingleton(as: Service)
class ServiceImpl implements Service {}
```

#### Código generado:

```dart
factory<Service>(() => ServiceImpl())
```

### Vincular una clase abstracta a varias implementaciones

Como no podemos usar la vinculación de tipos para registrar más de una
implementación, tenemos que usar nombres (etiquetas) para registrar las
instancias, o registrarlas bajo distintos entornos (ver más abajo).

```dart
@Named("impl1")
@Injectable(as: Service)
class ServiceImpl implements Service {}

@Named("impl2")
@Injectable(as: Service)
class ServiceImp2 implements Service {}
```

Después anota la instancia inyectada con `@Named()` directamente en el
constructor y pasa el nombre de la implementación deseada:

```dart
@injectable
class MyRepo {
  final Service service;
  MyRepo(@Named('impl1') this.service);
}
```

#### Código generado:

```dart
factory<Service>(() => ServiceImpl1(), instanceName: 'impl1')
factory<Service>(() => ServiceImpl2(), instanceName: 'impl2')

factory<MyRepo>(() => MyRepo(getIt('impl1')))
```

### Etiquetado automático

Usa la anotación `@named` en minúsculas para asignar automáticamente el nombre
de la clase de implementación como nombre de instancia. Luego usa
`@Named.from(Type)` para extraer el nombre del tipo:

```dart
@named
@Injectable(as: Service)
class ServiceImpl1 implements Service {}

@injectable
class MyRepo {
  final Service service;
  MyRepo(@Named.from(ServiceImpl1) this.service);
}
```

#### Código generado:

```dart
factory<Service>(() => ServiceImpl1(), instanceName: 'ServiceImpl1')
factory<MyRepo>(() => MyRepo(getIt('ServiceImpl1')))
```

## Registrar bajo distintos entornos

Es posible registrar dependencias distintas para entornos diferentes mediante la
anotación `@Environment('name')`. En el ejemplo siguiente, `ServiceA` solo se
registra si pasamos el nombre del entorno a `$init(environment: 'dev')`:

```dart
@Environment("dev")
@injectable
class ServiceA {}
```

También puedes crear tus propias anotaciones de entorno asignando el constructor
const `Environment("")` a una variable global `const`:

```dart
const dev = Environment('dev');

// y luego usarla para anotar tus clases
@dev
@injectable
class ServiceA {}
```

Puedes asignar varios nombres de entorno a la misma clase:

```dart
@test
@dev
@injectable
class ServiceA {}
```

O usar la propiedad `env` de `injectable` y sus variantes para asignar entornos:

```dart
@Injectable(as: Service, env: [Environment.dev, Environment.test])
class RealServiceImpl implements Service {}
```

Al pasar tu entorno a la función `init`, se crea un filtro de entorno simple que
solo valida dependencias que no tienen entornos o cuyo entorno coincide con el
dado. También puedes pasar tu propio `EnvironmentFilter`, o usar uno de los
incluidos:

- `NoEnvOrContainsAll`
- `NoEnvOrContainsAny`
- `SimpleEnvironmentFilter`

## Registrar tipos de terceros

Para registrar tipos de terceros, crea una clase abstracta y anótala con
`@module`; después añade tus tipos de terceros como *accessors* o métodos:

```dart
@module
abstract class RegisterModule {
  @singleton
  ThirdPartyType get thirdPartyType;

  @prod
  @Injectable(as: ThirdPartyAbstract)
  ThirdPartyImpl get thirdPartyType;
}
```

### Proporcionar inicializadores personalizados

En algunos casos necesitarás registrar instancias asíncronas, instancias
singleton o simplemente instancias con un inicializador personalizado, y eso es
algo que injectable no puede deducir por sí solo. Tienes que decirle cómo
inicializarlas:

```dart
@module
abstract class RegisterModule {
  // Puedes registrar tipos con nombre de esta forma
  @Named("BaseUrl")
  String get baseUrl => 'My base url';

  // 'url' se inyectará aquí
  @lazySingleton
  Dio dio(@Named('BaseUrl') String url) => Dio(BaseOptions(baseUrl: url));

  // Lo mismo funciona para instancias que se obtienen de forma asíncrona.
  // Solo tienes que envolver la instancia en un Future y decirle a injectable
  // cómo inicializarla.
  @preResolve // si necesitas pre-resolver el valor
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();
  // Además, asegúrate de hacer await de tu función de configuración
  // antes de ejecutar la App.
}
```

Si tienes un caso aún más extraño, siempre puedes registrar esos tipos a mano en
la función de configuración.

## Registro automático

En lugar de anotar una por una todas las clases inyectables que escribes, puedes
usar una [configuración basada en convenciones](https://en.wikipedia.org/wiki/Convention_over_configuration)
para registrarlas automáticamente, sobre todo si sigues una convención de nombres
concisa.

Por ejemplo, puedes decirle al generador que registre automáticamente cualquier
clase que termine en `Service`, `Repository` o `Bloc` usando un patrón regex:

```yaml
class_name_pattern: 'Service$|Repository$|Bloc$'
```

Para usar el registro automático, crea un archivo llamado **`build.yaml`** en el
mismo directorio que **`pubspec.yaml`** y añade:

```yaml
targets:
  $default:
    builders:
      injectable_generator:injectable_builder:
        options:
          auto_register: true
          # registra automáticamente cualquier clase cuyo nombre
          # coincida con el patrón dado
          class_name_pattern:
            "Service$|Repository$|Bloc$"
          # registra automáticamente cualquier clase dentro de un archivo
          # cuyo nombre coincida con el patrón dado
          file_name_pattern: "_service$|_repository$|_bloc$"
```

## Orden manual

Por defecto, injectable intenta reordenar las dependencias según quienes las
necesitan: si `A` depende de `B`, `B` se registra primero.

Puedes decidir manualmente el orden de una dependencia concreta dándole un número
negativo para registrarla antes que todas las demás, o positivo para registrarla
después.

**Nota:** todas las dependencias tienen orden `0` por defecto. El orden se especifica
con la anotación `@Order(number)` o con la propiedad `order` de `injectable` y
sus variantes:

```dart
// @Order(-1) también funciona
@Injectable(order: -1)
class Service {}
```

## Usar scopes (ámbitos)

GetIt v5.0 introdujo los scopes, que permiten registrar dependencias
relacionadas en un ámbito distinto, para que se inicialicen solo cuando se
necesitan y se dispongan cuando ya no se usan.
[Más información aquí](https://pub.dev/packages/get_it#scopes).

Para usar scopes de `GetIt` con injectable, anota las dependencias que deben
registrarse en otro ámbito con `@Scope('scope-name')`, o pasa el nombre del
ámbito a `Injectable` o sus variantes: `@Injectable(scope: 'scope-name')`.

Las dependencias etiquetadas con un nombre de ámbito se generan en un método
`init` separado del de las dependencias del ámbito principal:

```dart
// @Scope('auth') también funciona
@Injectable(scope: 'auth')
class AuthController {}
```

Cuando quieras usar el ámbito `auth`, llama al método o extensión generada para
inicializarlo:

```dart
// usando extensiones
getIt.initAuthScope();

// usando métodos
initAuthScope(getIt);

// el método de inicialización del ámbito devuelve un Future
// si tiene dependencias pre-resueltas,
// así que asegúrate de hacer await
await getIt.initAuthScope();
```

## Incluir micropaquetes y módulos externos

Los micropaquetes son subpaquetes de los que puede depender y usar el paquete
raíz. Un paquete anotado como *micro* genera un `MicroPackageModule` en lugar de
un método `init`; la inicialización de esos módulos la hace automáticamente el
`init` del paquete raíz.

Para ello, anota el paquete como micropaquete con el constructor con nombre
`@InjectableInit.microPackage()`:

```dart
// @microPackageInit => constante corta
@InjectableInit.microPackage()
initMicroPackage() {} // no se llamará, pero se necesita para generar código
```

#### Código generado:

```dart
class AwesomePackageModule extends MicroPackageModule {
  @override
  FutureOr<void> init(_i1.GetItHelper gh) {
    gh.factory<Dep>(() => Dep());
    gh.factory<Calculator>(() => Calculator(gh<Dep>()));
  }
}
```

Para incluir micropaquetes, usa las propiedades `externalPackageModulesBefore` y
`externalPackageModulesAfter` de `@InjectableInit`:

```dart
@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(AwesomePackageModule),
  ],
)
void configureDependencies() {}
```

**Nota:** los módulos asignados a `externalPackageModulesBefore` se inicializan
**antes** de las dependencias raíz; los de `externalPackageModulesAfter` se
inicializan **después**.

### Inicializar módulos dentro de scopes

Los módulos externos pueden inicializarse dentro de ámbitos concretos con solo
asignar un scope a `ExternalModule`:

```dart
@InjectableInit(
  externalPackageModulesBefore: [
    ExternalModule(AwesomePackageModule, scope: 'awesome'),
  ],
)
void configureDependencies() {}
```

Entonces se genera un método/extensión de inicialización para ese ámbito:

```dart
await getIt.initAwesomeScope();
```

## ¿Problemas con la generación?

Asegúrate de **guardar** siempre tus archivos antes de ejecutar el generador. Si
eso no funciona, prueba a limpiar y reconstruir:

```terminal
flutter packages pub run build_runner clean
```

## Apoya la librería

Puedes apoyarla dando una estrella en GitHub, marcando “like” en pub.dev o
reportando los bugs que encuentres. Si tienes una sugerencia o crees que algo
puede hacerse mejor, abre un *issue* y hablemos.

---

## Cierre

Estas dos documentaciones se complementan: **`get_it` es el contenedor** y
**`injectable` es el generador que escribe los registros**. Para el reto 4.1,
la decisión importante no es memorizar anotaciones, sino saber qué objeto debe
vivir en el contenedor y con qué tipo debe pedirse.
