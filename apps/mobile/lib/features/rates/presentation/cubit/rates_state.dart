import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:equatable/equatable.dart';

/// Estados de la pagina de Tasas (catálogo).
sealed class RatesState extends Equatable {
  const RatesState();

  @override
  List<Object?> get props => [];
}

/// Carga inicial o recarga completa.
final class RatesLoading extends RatesState {
  const RatesLoading();
}

/// Tasas cargadas con su estado de frescura.
final class RatesLoaded extends RatesState {
  const RatesLoaded({
    required this.rates,
    required this.status,
    required this.fetchedAt,
    this.isRefreshing = false,
  });

  final List<Rate> rates;
  final RateStatus status;
  final DateTime? fetchedAt;
  final bool isRefreshing;

  @override
  List<Object?> get props => <Object?>[rates, status, fetchedAt, isRefreshing];
}

/// Sin filas en el cache ni en el remoto.
final class RatesEmpty extends RatesState {
  const RatesEmpty();
}

/// Error de lectura. El [message] es copy local, nunca del backend.
final class RatesError extends RatesState {
  const RatesError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
