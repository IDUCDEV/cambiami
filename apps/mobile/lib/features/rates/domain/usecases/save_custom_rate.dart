import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Guarda "Mi tasa". Valores `<= 0` equivalen a borrar (delegado al repo).
class SaveCustomRate {
  const SaveCustomRate(this._repository);

  final RatesRepository _repository;

  Future<Either<Failure, Unit>> call(double value) =>
      _repository.saveCustomRate(value);
}
