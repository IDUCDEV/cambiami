import 'package:material_ui/material_ui.dart';

/// Página temporal solo para el reto 4.2.
///
/// Se eliminará cuando exista la pantalla de información real.
class InformationPage extends StatelessWidget {
  const InformationPage({super.key});

  /// Identificador estable para los tests, independiente del texto visible.
  static const Key pageKey = Key('informacion-page');

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: pageKey,
      body: Center(child: Text('Información')),
    );
  }
}
