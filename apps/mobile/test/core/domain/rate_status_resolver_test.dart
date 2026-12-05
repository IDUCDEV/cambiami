import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/domain/rate_status_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RateStatusResolver', () {
    // Reloj fijo: todos los cálculos dependen de este `now`.
    late DateTime now;
    late RateStatusResolver resolver;

    setUp(() {
      now = DateTime.utc(2026, 11, 27, 12);
      resolver = RateStatusResolver(now: () => now);
    });

    test('retorna alDia cuando una tasa oficial está dentro del umbral', () {
      // Arrange
      final publishedAt = now.subtract(const Duration(hours: 19));
      final fetchedAt = now.subtract(const Duration(hours: 18, minutes: 55));

      // Act
      final result = resolver.resolve(
        type: RateType.oficial,
        publishedAt: publishedAt,
        fetchedAt: fetchedAt,
        hasConnectionError: false,
      );

      // Assert
      expect(result, RateStatus.alDia);
    });

    test('retorna desactualizado cuando una tasa oficial supera el umbral', () {
      // Arrange
      final publishedAt = now.subtract(const Duration(hours: 27));
      final fetchedAt = now.subtract(const Duration(hours: 26, minutes: 55));

      // Act
      final result = resolver.resolve(
        type: RateType.oficial,
        publishedAt: publishedAt,
        fetchedAt: fetchedAt,
        hasConnectionError: false,
      );

      // Assert
      expect(result, RateStatus.desactualizado);
    });

    test('sinConexion gana aunque el dato sea reciente', () {
      // Arrange
      final publishedAt = now.subtract(const Duration(minutes: 10));

      // Act
      final result = resolver.resolve(
        type: RateType.p2pBuy,
        publishedAt: publishedAt,
        fetchedAt: now,
        hasConnectionError: true,
      );

      // Assert
      expect(result, RateStatus.sinConexion);
    });

    test('usa fetchedAt cuando publishedAt es null', () {
      // Arrange
      final fetchedAt = now.subtract(const Duration(hours: 1));

      // Act
      final result = resolver.resolve(
        type: RateType.oficial,
        publishedAt: null,
        fetchedAt: fetchedAt,
        hasConnectionError: false,
      );

      // Assert
      expect(result, RateStatus.alDia);
    });

    test('usa fetchedAt antiguo cuando publishedAt es null', () {
      // Arrange
      final fetchedAt = now.subtract(const Duration(hours: 27));

      // Act
      final result = resolver.resolve(
        type: RateType.oficial,
        publishedAt: null,
        fetchedAt: fetchedAt,
        hasConnectionError: false,
      );

      // Assert
      expect(result, RateStatus.desactualizado);
    });

    test('marca desactualizado en el borde exacto del umbral oficial', () {
      // Arrange
      final publishedAt = now.subtract(const Duration(hours: 26));

      // Act
      final result = resolver.resolve(
        type: RateType.oficial,
        publishedAt: publishedAt,
        fetchedAt: now,
        hasConnectionError: false,
      );

      // Assert
      expect(result, RateStatus.desactualizado);
    });

    test('aplica el umbral P2P a las tres variantes', () {
      // Arrange
      const p2pTypes = <RateType>[
        RateType.p2pBuy,
        RateType.p2pSell,
        RateType.p2pAvg,
      ];
      final publishedAt = now.subtract(const Duration(hours: 1));

      // Act
      final results = <RateStatus>[
        for (final type in p2pTypes)
          resolver.resolve(
            type: type,
            publishedAt: publishedAt,
            fetchedAt: now,
            hasConnectionError: false,
          ),
      ];

      // Assert
      expect(results, <RateStatus>[
        RateStatus.alDia,
        RateStatus.alDia,
        RateStatus.alDia,
      ]);
    });

    test('marca desactualizado P2P fuera del umbral', () {
      // Arrange
      const p2pTypes = <RateType>[
        RateType.p2pBuy,
        RateType.p2pSell,
        RateType.p2pAvg,
      ];
      final publishedAt = now.subtract(const Duration(hours: 3));

      // Act
      final results = <RateStatus>[
        for (final type in p2pTypes)
          resolver.resolve(
            type: type,
            publishedAt: publishedAt,
            fetchedAt: now,
            hasConnectionError: false,
          ),
      ];

      // Assert
      expect(results, <RateStatus>[
        RateStatus.desactualizado,
        RateStatus.desactualizado,
        RateStatus.desactualizado,
      ]);
    });
  });
}
