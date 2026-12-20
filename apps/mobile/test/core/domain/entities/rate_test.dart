import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Rate', () {
    late DateTime effectiveFrom;
    late DateTime fetchedAt;
    late DateTime publishedAt;
    late Rate rate;

    setUp(() {
      effectiveFrom = DateTime.utc(2026, 11, 3, 4);
      fetchedAt = DateTime.utc(2026, 11, 2, 21, 10);
      publishedAt = DateTime.utc(2026, 11, 2, 17);
      rate = Rate(
        currencyCode: 'USD',
        currencyName: 'Dólar',
        symbol: r'$',
        decimals: 2,
        type: RateType.oficial,
        value: 889.5754,
        sourceCode: 'bcv',
        sourceName: 'BCV',
        sourceUrl: 'https://www.bcv.org.ve',
        official: true,
        effectiveFrom: effectiveFrom,
        publishedAt: publishedAt,
        fetchedAt: fetchedAt,
        changePct: 0.04,
      );
    });

    test('dos instancias con los mismos campos son iguales', () {
      // Arrange
      final other = Rate(
        currencyCode: 'USD',
        currencyName: 'Dólar',
        symbol: r'$',
        decimals: 2,
        type: RateType.oficial,
        value: 889.5754,
        sourceCode: 'bcv',
        sourceName: 'BCV',
        sourceUrl: 'https://www.bcv.org.ve',
        official: true,
        effectiveFrom: effectiveFrom,
        publishedAt: publishedAt,
        fetchedAt: fetchedAt,
        changePct: 0.04,
      );

      // Act
      // Assert
      expect(rate, other);
      expect(rate.hashCode, other.hashCode);
    });

    test('cambiar un campo rompe la igualdad', () {
      // Arrange
      // Act
      final other = rate.copyWith(value: 890);

      // Assert
      expect(other, isNot(rate));
    });

    test('copyWith reemplaza solo el campo indicado', () {
      // Arrange
      // Act
      final result = rate.copyWith(value: 900.25);

      // Assert
      expect(result.value, 900.25);
      expect(result.currencyCode, rate.currencyCode);
      expect(result.currencyName, rate.currencyName);
      expect(result.symbol, rate.symbol);
      expect(result.decimals, rate.decimals);
      expect(result.type, rate.type);
      expect(result.sourceCode, rate.sourceCode);
      expect(result.sourceName, rate.sourceName);
      expect(result.sourceUrl, rate.sourceUrl);
      expect(result.official, rate.official);
      expect(result.effectiveFrom, rate.effectiveFrom);
      expect(result.publishedAt, rate.publishedAt);
      expect(result.fetchedAt, rate.fetchedAt);
      expect(result.changePct, rate.changePct);
    });

    test('acepta publishedAt y changePct nulos', () {
      // Arrange
      // Act
      final result = Rate(
        currencyCode: 'USDT',
        currencyName: 'USDT',
        symbol: '₮',
        decimals: 2,
        type: RateType.p2pAvg,
        value: 890,
        sourceCode: 'binance_p2p',
        sourceName: 'Binance P2P',
        sourceUrl: 'https://p2p.binance.com',
        official: false,
        effectiveFrom: effectiveFrom,
        fetchedAt: fetchedAt,
      );

      // Assert
      expect(result.publishedAt, isNull);
      expect(result.changePct, isNull);
    });
  });
}
