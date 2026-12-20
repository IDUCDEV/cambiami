import 'package:cambiami/core/di/service_locator.dart';
import 'package:cambiami/core/router/app_router.dart';
import 'package:cambiami/core/widgets/app_bootstrap.dart';
import 'package:cambiami/core/widgets/splash_page.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // `.env` es local (gitignore), así que no se declara como asset: se inyecta
  // con `--dart-define-from-file=.env` y se vuelca a `dotenv.env` para que el
  // código de la app lea las mismas claves que en el patrón con flutter_dotenv.
  dotenv.loadFromString(
    envString:
        'SUPABASE_URL=${const String.fromEnvironment('SUPABASE_URL')}\n'
        'SUPABASE_PUBLISHABLE_KEY='
        '${const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY')}\n'
        'SUPABASE_ANON_KEY='
        '${const String.fromEnvironment('SUPABASE_ANON_KEY')}',
    isOptional: true,
  );
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  /// Delegados alineados con `material_ui`: los globales de
  /// `flutter_localizations` implementan otros tipos y dejan el locale `es`
  /// sin Material/Cupertino localizations.
  static const List<LocalizationsDelegate<dynamic>> _delegates =
      <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  bool _ready = false;
  late GoRouter _router;

  @override
  void initState() {
    super.initState();
    _runUnawaited(_bootstrap());
  }

  /// Evita el lint `discarded_futures` sin depender de paquetes externos.
  void _runUnawaited(Future<void> future) {}

  Future<void> _bootstrap() async {
    await configureDependencies();
    await AppBootstrap().initialize();
    if (!mounted) return;
    _router = createAppRouter();
    setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Localizations(
          locale: AppLocalizations.supportedLocales.first,
          delegates: _delegates,
          child: const SplashPage(),
        ),
      );
    }
    return MaterialApp.router(
      routerConfig: _router,
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      localizationsDelegates: _delegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
    );
  }
}
