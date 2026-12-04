import 'package:cambiami/l10n/arb/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Página temporal solo para el reto 4.2.
///
/// Se eliminará cuando exista la configuración real (feature `settings`).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  /// Identificador estable para los tests, independiente del texto visible.
  static const Key pageKey = Key('configuracion-page');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: pageKey,
      body: Center(child: Text(AppLocalizations.of(context)!.tabSettings)),
    );
  }
}
