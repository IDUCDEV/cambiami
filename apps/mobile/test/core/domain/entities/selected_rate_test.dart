import 'package:cambiami/core/domain/entities/rate.dart';
import 'package:cambiami/core/domain/entities/selected_rate.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:flutter_test/flutter_test.dart';

/// `switch` sin `default`: si aparece un tercer tipo, Dart no compila.
String describe(SelectedRate selected) => switch (selected) {
  CatalogRate(:final rate) => 'catalog:${rate.currencyCode}',
  CustomRate(:final value) => 'custom:$value',
};

void main() {
  group('SelectedRate', () {
    late Rate rate;

    setUp(() {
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
        effectiveFrom: DateTime.utc(2026, 11, 3, 4),
        fetchedAt: DateTime.utc(2026, 11, 2, 21, 10),
      );
    });

    test('switch exhaustivo reconoce CatalogRate sin rama por defecto', () {
      // Arrange
      final selected = CatalogRate(rate);
      // Act
      // Assert
      expect(describe(selected), 'catalog:USD');
    });

    test('switch exhaustivo reconoce CustomRate sin rama por defecto', () {
      // Arrange
      const selected = CustomRate(1000);

      // Act
      // Assert
      expect(describe(selected), 'custom:1000.0');
    });

    test('la igualdad distingue ambas variantes', () {
      // Arrange
      final catalog = CatalogRate(rate);
      const custom = CustomRate(1000);

      // Act
      // Assert
      expect(catalog, isNot(custom));
      expect(CatalogRate(rate), catalog);
      expect(const CustomRate(1000), custom);
    });
  });
}
