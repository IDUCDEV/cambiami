import 'package:material_ui/material_ui.dart';

/// Página temporal solo para el reto 4.2.
///
/// Se eliminará cuando exista la calculadora real (feature `calculator`).
class CalculatorPage extends StatelessWidget {
  const CalculatorPage({super.key});

  /// Identificador estable para los tests, independiente del texto visible.
  static const Key pageKey = Key('calculadora-page');

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: pageKey,
      body: Center(child: Text('Calculadora')),
    );
  }
}
