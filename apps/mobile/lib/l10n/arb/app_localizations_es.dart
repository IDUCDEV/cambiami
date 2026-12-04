// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Cambiami';

  @override
  String get tabCalculator => 'Calculadora';

  @override
  String get tabRates => 'Tasas';

  @override
  String get tabSettings => 'Configuración';

  @override
  String get informationTitle => 'Información';

  @override
  String get splashAppName => 'cambiami';

  @override
  String get splashTagline => 'La tasa, clara y al día.';

  @override
  String get splashVersion => 'v1.0 · TasaVE C.A.';

  @override
  String get retry => 'Reintentar';

  @override
  String get cancel => 'Cancelar';
}
