import 'package:cambiami/core/constants/constants.dart';
import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';

class RateStatusResolver {
  RateStatusResolver({DateTime Function()? now})
    : _now = now ?? DateTime.now; // guarda el reloj
  final DateTime Function() _now;

  RateStatus resolve({
    required RateType type,
    required DateTime? publishedAt,
    required DateTime fetchedAt,
    required bool hasConnectionError,
  }) {
    //validamos primero que haya conectividad
    final now = _now();
    final published = publishedAt ?? fetchedAt;
    final age = now.difference(published);
    if (hasConnectionError) return RateStatus.sinConexion;
    switch (type) {
      case RateType.oficial:
        if (age >= Constants.oficialFreshnessThreshold) {
          return RateStatus.desactualizado;
        }
        return RateStatus.alDia;
      case RateType.p2pBuy:
        if (age >= Constants.p2pFreshnessThreshold) {
          return RateStatus.desactualizado;
        }
        return RateStatus.alDia;
      case RateType.p2pSell:
        if (age >= Constants.p2pFreshnessThreshold) {
            return RateStatus.desactualizado;
          }
          return RateStatus.alDia;
      case RateType.p2pAvg:
        if (age >= Constants.p2pFreshnessThreshold) {
          return RateStatus.desactualizado;
        }
        return RateStatus.alDia;
    }
  }
}
