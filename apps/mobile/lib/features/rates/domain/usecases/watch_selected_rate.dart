import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';

/// Observa la selección persistente: catálogo o Mi tasa (D10).
class WatchSelectedRate {
  const WatchSelectedRate(this._repository);

  final RatesRepository _repository;

  Stream<SelectedRate> call() => _repository.watchSelectedRate();
}
