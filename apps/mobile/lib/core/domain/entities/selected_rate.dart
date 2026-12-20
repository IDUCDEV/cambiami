import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:equatable/equatable.dart';

/// Tasa con la que calcula la app: una fila del catálogo o la tasa manual.
///
/// `sealed` obliga a la UI a tratar los dos casos; no hay rama por defecto.
sealed class SelectedRate extends Equatable {
  const SelectedRate();
}

/// Tasa elegida en `Monedas`. Lleva el `Rate` completo para que `calculator`
/// pueda convertir con `rate.value` (DOMINIO §7).
final class CatalogRate extends SelectedRate {
  const CatalogRate(this.rate);

  final Rate rate;

  @override
  List<Object?> get props => <Object?>[rate];
}

/// "Mi tasa": valor en bolívares definido por el usuario, fuera del catálogo.
final class CustomRate extends SelectedRate {
  const CustomRate(this.value);

  final double value;

  @override
  List<Object?> get props => <Object?>[value];
}
