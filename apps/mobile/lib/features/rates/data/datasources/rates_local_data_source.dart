import 'dart:convert';

import 'package:cambiami/core/data/local/preferences_service.dart';
import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/exceptions.dart';
import 'package:cambiami/features/rates/data/models/rate_model.dart';

/// Cache y preferencias del módulo, sobre `SharedPreferencesWithCache`.
///
/// Usa [PreferencesService], que restringe las claves permitidas y es el único
/// adaptador inyectable (ADR 0003). Una lectura ilegible se trata como ausente.
class RatesLocalDataSource {
  const RatesLocalDataSource(this._preferences);

  final PreferencesService _preferences;

  /// `null` cuando no hay cache o su JSON no es legible.
  Future<({DateTime savedAt, List<RateModel> rows})?> readRates() async {
    final json = await _readObject(PreferencesService.ratesKey);
    if (json == null) return null;

    final savedAt = json['savedAt'];
    final rows = json['rows'];
    if (savedAt is! String || rows is! List<dynamic>) return null;

    try {
      return (
        savedAt: DateTime.parse(savedAt),
        rows: rows
            .whereType<Map<String, dynamic>>()
            .map(RateModel.fromJson)
            .whereType<RateModel>()
            .toList(),
      );
    } on FormatException {
      return null;
    }
  }

  /// Un solo `setString` atómico con `{savedAt, rows}` (D4).
  Future<void> saveRates(List<RateModel> rows, {DateTime? savedAt}) {
    return _preferences.write(
      PreferencesService.ratesKey,
      jsonEncode(<String, dynamic>{
        'savedAt': (savedAt ?? DateTime.now()).toIso8601String(),
        'rows': <Map<String, dynamic>>[for (final row in rows) row.toJson()],
      }),
    );
  }

  /// Reconstruye la selección: `CatalogRate` necesita el `Rate` del catálogo;
  /// `null` significa selección huérfana (el default lo aplica el repositorio).
  Future<SelectedRate?> readSelectedRate(List<Rate> catalog) async {
    final json = await _readObject(PreferencesService.selectedRateKey);
    if (json == null) return null;

    switch (json['kind']) {
      case 'catalog':
        final code = json['currencyCode'];
        final rawType = json['type'];
        if (code is! String || rawType is! String) return null;
        final type = _typeOrNull(rawType);
        if (type == null) return null;
        for (final rate in catalog) {
          if (rate.currencyCode == code && rate.type == type) {
            return CatalogRate(rate);
          }
        }
        return null;
      case 'custom':
        final value = await readCustomRate();
        if (value == null || value <= 0) return null;
        return CustomRate(value);
      default:
        return null;
    }
  }

  Future<void> saveSelectedRate(SelectedRate selected) {
    final json = switch (selected) {
      CatalogRate(:final rate) => <String, dynamic>{
        'kind': 'catalog',
        'currencyCode': rate.currencyCode,
        'type': RateModel.typeToJson(rate.type),
      },
      CustomRate() => <String, dynamic>{'kind': 'custom'},
    };
    return _preferences.write(
      PreferencesService.selectedRateKey,
      jsonEncode(json),
    );
  }

  Future<double?> readCustomRate() async {
    final raw = await _preferences.read(PreferencesService.customRateKey);
    if (raw == null) return null;
    return double.tryParse(raw);
  }

  Future<void> saveCustomRate(double value) {
    return _preferences.write(
      PreferencesService.customRateKey,
      value.toString(),
    );
  }

  Future<void> clearCustomRate() {
    return _preferences.remove(PreferencesService.customRateKey);
  }

  Future<Map<String, dynamic>?> _readObject(String key) async {
    final raw = await _preferences.read(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  RateType? _typeOrNull(String raw) {
    try {
      return RateModel.typeFromJson(raw);
    } on ParseException {
      return null;
    }
  }
}
