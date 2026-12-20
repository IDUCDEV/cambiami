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

  @override
  String get ratesTitle => 'Tasas';

  @override
  String get ratesUpdating => 'Actualizando tasas';

  @override
  String get ratesEmpty => 'No hay tasas publicadas.';

  @override
  String get ratesRetry => 'Reintentar';

  @override
  String get ratesSectionOfficial => 'Oficial';

  @override
  String get ratesSectionP2P => 'Paralelo';

  @override
  String get ratesMethodNote =>
      'La tasa P2P es un promedio informativo y no representa un precio oficial.';

  @override
  String get ratesSource => 'Fuente';

  @override
  String get ratesUpdated => 'Actualizado';

  @override
  String get ratesStatusOk => 'Al día';

  @override
  String get ratesStatusStale => 'Desactualizado';

  @override
  String get ratesStatusOffline => 'Sin conexión';

  @override
  String get ratesGap => 'Brecha';

  @override
  String get coinsTitle => 'Monedas';

  @override
  String get coinsApply => 'Aplicar';

  @override
  String get coinsInCalculator => 'En calculadora';

  @override
  String get coinsDefine => 'Definir';

  @override
  String get myRateTitle => 'Mi tasa';

  @override
  String get myRateSave => 'Guardar';

  @override
  String get myRateHelper => 'Usa esta tasa para calcular con tu propio valor.';

  @override
  String get myRateHint => '0,00';
}
