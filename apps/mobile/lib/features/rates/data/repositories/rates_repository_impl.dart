import 'dart:async';
import 'dart:developer' as developer;

import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/failures.dart';
import 'package:cambiami/core/network/network_info.dart';
import 'package:cambiami/core/utils/error_mapper.dart';
import 'package:cambiami/features/rates/data/datasources/rates_local_data_source.dart';
import 'package:cambiami/features/rates/data/datasources/rates_remote_data_source.dart';
import 'package:cambiami/features/rates/domain/repositories/rates_repository.dart';
import 'package:fpdart/fpdart.dart';

/// Único punto de traducción `AppException → Failure` del módulo (ADR 0004).
///
/// La selección se publica por un `StreamController` en memoria (D10): las
/// preference se leen una vez al arrancar y los cambios emiten al instante.
class RatesRepositoryImpl implements RatesRepository {
  RatesRepositoryImpl({
    required this._local,
    required this._remote,
    required this._network,
  });

  final RatesLocalDataSource _local;
  final RatesRemoteDataSource _remote;
  final NetworkInfo _network;
  final StreamController<SelectedRate> _selected =
      StreamController<SelectedRate>.broadcast();

  List<Rate> _catalog = const <Rate>[];
  bool _seeded = false;

  @override
  Stream<SelectedRate> watchSelectedRate() {
    unawaited(seedSelection());
    return _selected.stream;
  }

  /// Siembra el primer valor desde cache/preferences. Idempotente.
  Future<void> seedSelection() async {
    if (_seeded) return;
    _seeded = true;

    try {
      final cached = await _local.readRates();
      if (cached != null) _catalog = cached.rows;

      final selected = await _local.readSelectedRate(_catalog);
      final initial = selected ?? _defaultRate();
      if (initial == null) return;

      if (selected == null) {
        developer.log(
          'seleccion huérfana: se aplica USD/oficial',
          name: 'cambiami.rates',
        );
        await _local.saveSelectedRate(initial);
      }
      _selected.add(initial);
    } on Object catch (error) {
      developer.log('seed: $error', name: 'cambiami.rates');
    }
  }

  @override
  Future<Either<Failure, List<Rate>>> getCachedRates() async {
    try {
      final cached = await _local.readRates();
      _catalog = cached?.rows ?? const <Rate>[];
      return Right<Failure, List<Rate>>(_catalog);
    } on Object catch (error) {
      return _left(error);
    }
  }

  @override
  Future<Either<Failure, List<Rate>>> fetchLatestRates() async {
    try {
      if (!await _network.hasInternetAccess) {
        return const Left<Failure, List<Rate>>(NetworkFailure());
      }

      final rows = await _remote.fetchLatestRates();
      if (rows.isEmpty) {
        return const Right<Failure, List<Rate>>(<Rate>[]);
      }

      await _local.saveRates(rows);
      _catalog = rows;
      return Right<Failure, List<Rate>>(rows);
    } on Object catch (error) {
      developer.log('fetch: $error', name: 'cambiami.rates');
      final cached = await _local.readRates();
      if (cached != null && cached.rows.isNotEmpty) {
        _catalog = cached.rows;
        return Right<Failure, List<Rate>>(cached.rows);
      }
      return _left(error);
    }
  }

  @override
  Future<Either<Failure, Unit>> selectRate(SelectedRate rate) async {
    try {
      await _local.saveSelectedRate(rate);
      _selected.add(rate);
      return const Right<Failure, Unit>(unit);
    } on Object catch (error) {
      return _left(error);
    }
  }

  @override
  Future<Either<Failure, Unit>> saveCustomRate(double value) async {
    if (value <= 0) return await clearCustomRate();

    try {
      final selected = CustomRate(value);
      await _local.saveCustomRate(value);
      await _local.saveSelectedRate(selected);
      _selected.add(selected);
      return const Right<Failure, Unit>(unit);
    } on Object catch (error) {
      return _left(error);
    }
  }

  @override
  Future<Either<Failure, Unit>> clearCustomRate() async {
    try {
      await _local.clearCustomRate();
      final fallback = _defaultRate();
      if (fallback == null) return const Right<Failure, Unit>(unit);

      await _local.saveSelectedRate(fallback);
      _selected.add(fallback);
      return const Right<Failure, Unit>(unit);
    } on Object catch (error) {
      return _left(error);
    }
  }

  /// Cierra el controlador al destruir el repositorio.
  Future<void> close() => _selected.close();

  SelectedRate? _defaultRate() {
    for (final rate in _catalog) {
      if (rate.currencyCode == 'USD' && rate.type == RateType.oficial) {
        return CatalogRate(rate);
      }
    }
    return null;
  }

  Left<Failure, T> _left<T>(Object error) {
    developer.log('$error', name: 'cambiami.rates');
    return Left<Failure, T>(ErrorMapper.from(error));
  }
}
