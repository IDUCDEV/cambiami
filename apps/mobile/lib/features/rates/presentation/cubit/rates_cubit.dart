import 'dart:async';

import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:cambiami/core/domain/rate_status_resolver.dart';
import 'package:cambiami/core/network/network_info.dart';
import 'package:cambiami/core/utils/error_mapper.dart';
import 'package:cambiami/features/rates/domain/usecases/fetch_latest_rates.dart';
import 'package:cambiami/features/rates/domain/usecases/get_cached_rates.dart';
import 'package:cambiami/features/rates/presentation/cubit/rates_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

/// Carga y refresca el catalogo de tasas.
///
/// - `load()`: lee cache local y luego intenta remoto (D12: sin internet el
///   repositorio corta en `NetworkFailure`; el cubit cae a cache si lo hay).
/// - `refresh()`: refresca sin vaciar la pantalla (`isRefreshing`).
/// - `retry()`: reintenta desde error/vacío.
/// - Escucha `NetworkInfo.onStatusChange` y refresca una sola vez al recuperar
///   internet (D12).
@lazySingleton
class RatesCubit extends Cubit<RatesState> {
  RatesCubit({
    required this._getCachedRates,
    required this._fetchLatestRates,
    required this._networkInfo,
    RateStatusResolver? resolver,
  }) : _resolver = resolver ?? RateStatusResolver(),
       super(const RatesLoading()) {
    _sub = _networkInfo.onStatusChange.listen((hasInternet) {
      if (hasInternet) unawaited(_onReconnected());
    });
  }

  final GetCachedRates _getCachedRates;
  final FetchLatestRates _fetchLatestRates;
  final NetworkInfo _networkInfo;
  final RateStatusResolver _resolver;
  StreamSubscription<bool>? _sub;
  bool _isLoading = false;

  Future<void> load() => _load(showLoading: true);
  Future<void> retry() => _load(showLoading: true);
  Future<void> refresh() => _refresh();

  Future<void> _load({required bool showLoading}) async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      if (showLoading) emit(const RatesLoading());

      final cachedResult = await _getCachedRates();
      final cached = cachedResult.fold((_) => const <Rate>[], (rows) => rows);
      if (cached.isNotEmpty) {
        emit(_loadedFromRows(cached, isRefreshing: true));
      }

      final remote = await _fetchLatestRates();
      remote.fold(
        (failure) {
          if (cached.isNotEmpty) {
            // D7: refresco fallido con datos visibles => conservar filas y
            // mostrar sinConexion.
            emit(
              _loadedFromRows(
                cached,
                forceSinConexion: true,
                isRefreshing: false,
              ),
            );
          } else {
            emit(RatesError(ErrorMapper.map(failure).message));
          }
        },
        (rows) {
          if (rows.isEmpty) {
            emit(const RatesEmpty());
          } else {
            emit(_loadedFromRows(rows, isRefreshing: false));
          }
        },
      );
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _refresh() async {
    if (_isLoading) return;
    final current = state;
    if (current is! RatesLoaded) {
      await _load(showLoading: true);
      return;
    }
    _isLoading = true;
    try {
      emit(
        RatesLoaded(
          rates: current.rates,
          status: current.status,
          fetchedAt: current.fetchedAt,
          isRefreshing: true,
        ),
      );

      final remote = await _fetchLatestRates();
      remote.fold(
        (failure) {
          // D7: refresco fallido con datos en pantalla => conservar filas.
          emit(
            RatesLoaded(
              rates: current.rates,
              status: RateStatus.sinConexion,
              fetchedAt: current.fetchedAt,
            ),
          );
        },
        (rows) {
          if (rows.isEmpty) {
            emit(const RatesEmpty());
          } else {
            emit(_loadedFromRows(rows, isRefreshing: false));
          }
        },
      );
    } finally {
      _isLoading = false;
    }
  }

  Future<void> _onReconnected() async {
    // Una sola vez al recuperar: solo refresca si hay datos o se esta cargando.
    if (_isLoading) return;
    final current = state;
    if (current is RatesLoaded ||
        current is RatesError ||
        current is RatesEmpty) {
      await refresh();
    }
  }

  RatesLoaded _loadedFromRows(
    List<Rate> rows, {
    required bool isRefreshing,
    bool forceSinConexion = false,
  }) {
    final fetchedAt = _latestFetchedAt(rows);
    final status = forceSinConexion
        ? RateStatus.sinConexion
        : _resolveOverall(rows);
    return RatesLoaded(
      rates: rows,
      status: status,
      fetchedAt: fetchedAt,
      isRefreshing: isRefreshing,
    );
  }

  RateStatus _resolveOverall(List<Rate> rows) {
    // Si alguna esta sinConexion => sinConexion. Si alguna desactualizada =>
    // desactualizado. Si todas al dia => alDia.
    var worst = RateStatus.alDia;
    for (final row in rows) {
      final s = _resolver.resolve(
        type: row.type,
        publishedAt: row.publishedAt,
        fetchedAt: row.fetchedAt,
        hasConnectionError: false,
      );
      if (s == RateStatus.sinConexion) return RateStatus.sinConexion;
      if (s == RateStatus.desactualizado) worst = RateStatus.desactualizado;
    }
    return worst;
  }

  DateTime? _latestFetchedAt(List<Rate> rows) {
    if (rows.isEmpty) return null;
    return rows.map((r) => r.fetchedAt).reduce((a, b) => a.isAfter(b) ? a : b);
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    await super.close();
  }
}
