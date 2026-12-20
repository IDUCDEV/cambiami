// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'arb/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('es')];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiami'**
  String get appTitle;

  /// No description provided for @tabCalculator.
  ///
  /// In es, this message translates to:
  /// **'Calculadora'**
  String get tabCalculator;

  /// No description provided for @tabRates.
  ///
  /// In es, this message translates to:
  /// **'Tasas'**
  String get tabRates;

  /// No description provided for @tabSettings.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get tabSettings;

  /// No description provided for @informationTitle.
  ///
  /// In es, this message translates to:
  /// **'Información'**
  String get informationTitle;

  /// No description provided for @splashAppName.
  ///
  /// In es, this message translates to:
  /// **'cambiami'**
  String get splashAppName;

  /// No description provided for @splashTagline.
  ///
  /// In es, this message translates to:
  /// **'La tasa, clara y al día.'**
  String get splashTagline;

  /// No description provided for @splashVersion.
  ///
  /// In es, this message translates to:
  /// **'v1.0 · TasaVE C.A.'**
  String get splashVersion;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @ratesTitle.
  ///
  /// In es, this message translates to:
  /// **'Tasas'**
  String get ratesTitle;

  /// No description provided for @ratesUpdating.
  ///
  /// In es, this message translates to:
  /// **'Actualizando tasas'**
  String get ratesUpdating;

  /// No description provided for @ratesEmpty.
  ///
  /// In es, this message translates to:
  /// **'No hay tasas publicadas.'**
  String get ratesEmpty;

  /// No description provided for @ratesRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get ratesRetry;

  /// No description provided for @ratesSectionOfficial.
  ///
  /// In es, this message translates to:
  /// **'Oficial'**
  String get ratesSectionOfficial;

  /// No description provided for @ratesSectionP2P.
  ///
  /// In es, this message translates to:
  /// **'Paralelo'**
  String get ratesSectionP2P;

  /// No description provided for @ratesMethodNote.
  ///
  /// In es, this message translates to:
  /// **'La tasa P2P es un promedio informativo y no representa un precio oficial.'**
  String get ratesMethodNote;

  /// No description provided for @ratesSource.
  ///
  /// In es, this message translates to:
  /// **'Fuente'**
  String get ratesSource;

  /// No description provided for @ratesUpdated.
  ///
  /// In es, this message translates to:
  /// **'Actualizado'**
  String get ratesUpdated;

  /// No description provided for @ratesStatusOk.
  ///
  /// In es, this message translates to:
  /// **'Al día'**
  String get ratesStatusOk;

  /// No description provided for @ratesStatusStale.
  ///
  /// In es, this message translates to:
  /// **'Desactualizado'**
  String get ratesStatusStale;

  /// No description provided for @ratesStatusOffline.
  ///
  /// In es, this message translates to:
  /// **'Sin conexión'**
  String get ratesStatusOffline;

  /// No description provided for @ratesGap.
  ///
  /// In es, this message translates to:
  /// **'Brecha'**
  String get ratesGap;

  /// No description provided for @coinsTitle.
  ///
  /// In es, this message translates to:
  /// **'Monedas'**
  String get coinsTitle;

  /// No description provided for @coinsApply.
  ///
  /// In es, this message translates to:
  /// **'Aplicar'**
  String get coinsApply;

  /// No description provided for @coinsInCalculator.
  ///
  /// In es, this message translates to:
  /// **'En calculadora'**
  String get coinsInCalculator;

  /// No description provided for @coinsDefine.
  ///
  /// In es, this message translates to:
  /// **'Definir'**
  String get coinsDefine;

  /// No description provided for @myRateTitle.
  ///
  /// In es, this message translates to:
  /// **'Mi tasa'**
  String get myRateTitle;

  /// No description provided for @myRateSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get myRateSave;

  /// No description provided for @myRateHelper.
  ///
  /// In es, this message translates to:
  /// **'Usa esta tasa para calcular con tu propio valor.'**
  String get myRateHelper;

  /// No description provided for @myRateHint.
  ///
  /// In es, this message translates to:
  /// **'0,00'**
  String get myRateHint;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
