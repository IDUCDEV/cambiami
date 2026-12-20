import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:fpdart/fpdart.dart';

/// Frontera de dominio del módulo `rates` (design.md, contratos Dart).
///
/// No expone datasources ni `AppException`: solo [Failure] a la izquierda.
abstract class RatesRepository {
  Future<Either<Failure, List<Rate>>> getCachedRates();

  Future<Either<Failure, List<Rate>>> fetchLatestRates();

  Stream<SelectedRate> watchSelectedRate();

  Future<Either<Failure, Unit>> selectRate(SelectedRate rate);

  Future<Either<Failure, Unit>> saveCustomRate(double value);

  Future<Either<Failure, Unit>> clearCustomRate();
}
