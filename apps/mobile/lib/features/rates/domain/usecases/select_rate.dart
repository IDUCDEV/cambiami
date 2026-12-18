import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Selecciona una tasa (catálogo o Mi tasa) y la persiste.
class SelectRate {
  const SelectRate(this._repository);

  final RatesRepository _repository;

  Future<Either<Failure, Unit>> call(SelectedRate rate) =>
      _repository.selectRate(rate);
}
