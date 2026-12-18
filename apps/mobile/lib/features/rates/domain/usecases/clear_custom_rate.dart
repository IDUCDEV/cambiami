import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Borra "Mi tasa" y restaura el default del catálogo.
class ClearCustomRate {
  const ClearCustomRate(this._repository);

  final RatesRepository _repository;

  Future<Either<Failure, Unit>> call() => _repository.clearCustomRate();
}
