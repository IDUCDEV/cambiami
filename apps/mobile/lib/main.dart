import 'package:cambiami/core/di/service_locator.dart';
import 'package:cambiami/core/router/app_router.dart';
import 'package:cambiami/core/widgets/app_bootstrap.dart';
import 'package:cambiami/core/widgets/splash_page.dart';
import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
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
      return const Directionality(
        textDirection: TextDirection.ltr,
        child: SplashPage(),
      );
    }
    return MaterialApp.router(
      routerConfig: _router,
      title: 'Cambiami',
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
    );
  }
}
