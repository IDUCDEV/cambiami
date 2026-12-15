import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:equatable/equatable.dart';

/// Tasa vigente proyectada por la vista `rates_latest` (DOMINIO.md §5 y §7).
///
/// Entidad de kernel: la consumen `rates` y `calculator`. Inmutable, sin
/// estado de frescura (ese se deriva en `RateStatusResolver`).
class Rate extends Equatable {
  const Rate({
    required this.currencyCode,
    required this.currencyName,
    required this.symbol,
    required this.decimals,
    required this.type,
    required this.value,
    required this.sourceCode,
    required this.sourceName,
    required this.sourceUrl,
    required this.official,
    required this.effectiveFrom,
    required this.fetchedAt,
    this.publishedAt,
    this.changePct,
  });

  final String currencyCode;
  final String currencyName;
  final String symbol;
  final int decimals;
  final RateType type;
  final double value;
  final String sourceCode;
  final String sourceName;
  final String sourceUrl;
  final bool official;
  final DateTime effectiveFrom;
  final DateTime? publishedAt;
  final DateTime fetchedAt;
  final double? changePct;

  /// Devuelve una copia con solo los campos indicados reemplazados.
  Rate copyWith({
    String? currencyCode,
    String? currencyName,
    String? symbol,
    int? decimals,
    RateType? type,
    double? value,
    String? sourceCode,
    String? sourceName,
    String? sourceUrl,
    bool? official,
    DateTime? effectiveFrom,
    DateTime? publishedAt,
    DateTime? fetchedAt,
    double? changePct,
  }) {
    return Rate(
      currencyCode: currencyCode ?? this.currencyCode,
      currencyName: currencyName ?? this.currencyName,
      symbol: symbol ?? this.symbol,
      decimals: decimals ?? this.decimals,
      type: type ?? this.type,
      value: value ?? this.value,
      sourceCode: sourceCode ?? this.sourceCode,
      sourceName: sourceName ?? this.sourceName,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      official: official ?? this.official,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      publishedAt: publishedAt ?? this.publishedAt,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      changePct: changePct ?? this.changePct,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    currencyCode,
    currencyName,
    symbol,
    decimals,
    type,
    value,
    sourceCode,
    sourceName,
    sourceUrl,
    official,
    effectiveFrom,
    publishedAt,
    fetchedAt,
    changePct,
  ];
}
