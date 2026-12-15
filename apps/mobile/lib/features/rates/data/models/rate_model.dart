import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/error/exceptions.dart';

/// Modelo de una fila de `rates_latest` (DOMINIO.md §5 y §8).
///
/// `fromJson` es un método estático nullable: una fila inválida se descarta
/// devolviendo `null` antes de llegar al dominio (REQ-CAT-007, tarea 1.4).
class RateModel extends Rate {
  const RateModel({
    required super.currencyCode,
    required super.currencyName,
    required super.symbol,
    required super.decimals,
    required super.type,
    required super.value,
    required super.sourceCode,
    required super.sourceName,
    required super.sourceUrl,
    required super.official,
    required super.effectiveFrom,
    required super.fetchedAt,
    super.publishedAt,
    super.changePct,
  });

  static RateModel? fromJson(Map<String, dynamic> json) {
    final rateValue = (json['rate_value']! as num).toDouble();
    if (rateValue <= 0) return null;

    final publishedAt = json['published_at'] as String?;
    final changePct = json['change_pct'] as num?;

    return RateModel(
      currencyCode: json['currency_code']! as String,
      currencyName: json['currency_name']! as String,
      symbol: json['symbol']! as String,
      decimals: (json['decimals']! as num).toInt(),
      type: _typeFromJson(json['type']! as String),
      value: rateValue,
      sourceCode: json['source_code']! as String,
      sourceName: json['source_name']! as String,
      sourceUrl: json['source_url']! as String,
      official: json['official']! as bool,
      effectiveFrom: DateTime.parse(json['effective_from']! as String).toUtc(),
      publishedAt: publishedAt == null
          ? null
          : DateTime.parse(publishedAt).toUtc(),
      fetchedAt: DateTime.parse(json['fetched_at']! as String).toUtc(),
      changePct: changePct?.toDouble(),
    );
  }

  /// Claves y formatos iguales a la respuesta de PostgREST (DOMINIO.md §8).
  Map<String, dynamic> toJson() => <String, dynamic>{
    'currency_code': currencyCode,
    'currency_name': currencyName,
    'symbol': symbol,
    'decimals': decimals,
    'type': _typeToJson(type),
    'rate_value': value,
    'source_code': sourceCode,
    'source_name': sourceName,
    'source_url': sourceUrl,
    'official': official,
    'effective_from': effectiveFrom.toIso8601String(),
    'published_at': publishedAt?.toIso8601String(),
    'fetched_at': fetchedAt.toIso8601String(),
    'change_pct': changePct,
  };

  static RateType _typeFromJson(String value) => switch (value) {
    'oficial' => RateType.oficial,
    'p2p_buy' => RateType.p2pBuy,
    'p2p_sell' => RateType.p2pSell,
    'p2p_avg' => RateType.p2pAvg,
    _ => throw const ParseException('type'),
  };

  static String _typeToJson(RateType type) => switch (type) {
    RateType.oficial => 'oficial',
    RateType.p2pBuy => 'p2p_buy',
    RateType.p2pSell => 'p2p_sell',
    RateType.p2pAvg => 'p2p_avg',
  };
}
