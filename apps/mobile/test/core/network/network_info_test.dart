import 'dart:async';

import 'package:cambiami/core/network/network_info.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeNetworkInfo implements NetworkInfo {
  FakeNetworkInfo({this.hasInternet = true});

  bool hasInternet;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  @override
  Future<bool> get hasInternetAccess async => hasInternet;

  @override
  Stream<bool> get onStatusChange => _controller.stream;

  void emit({required bool value}) {
    hasInternet = value;
    _controller.add(value);
  }

  Future<void> close() => _controller.close();
}

void main() {
  group('NetworkInfo (contrato)', () {
    test('expone acceso actual y emite cambios de conectividad', () async {
      // Arrange
      final network = FakeNetworkInfo();
      final emissions = <bool>[];
      final subscription = network.onStatusChange.listen(emissions.add);

      // Act
      final initial = await network.hasInternetAccess;
      network
        ..emit(value: false)
        ..emit(value: true);
      await Future<void>.delayed(Duration.zero);
      final current = await network.hasInternetAccess;
      await subscription.cancel();
      await network.close();

      // Assert
      expect(initial, isTrue);
      expect(emissions, <bool>[false, true]);
      expect(current, isTrue);
    });
  });
}
