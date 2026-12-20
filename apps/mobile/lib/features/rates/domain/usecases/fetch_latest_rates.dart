import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:fpdart/fpdart.dart';

class FetchLatestRates {
  const FetchLatestRates(this._repository);

  final RatesRepository _repository;

  Future<Either<Failure, List<Rate>>> call() => _repository.fetchLatestRates();
}
