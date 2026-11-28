import 'package:cambiami/core/domain/enums/rate_status.dart';
import 'package:cambiami/core/domain/enums/rate_type.dart';
import 'package:cambiami/core/domain/rate_status_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RateStatusResolver', () {
    // Reloj fijo: todos los cálculos deben depender de este `now`,
    // nunca de DateTime.now() real.
    late DateTime now;
    late RateStatusResolver resolver;

    setUp(() {
      now = DateTime.utc(2026, 11, 27, 12);
      resolver = RateStatusResolver(now: () => now);
    });

    test('retorna alDia cuando una tasa oficial está dentro del umbral', () {
      // TODO: preparar publishedAt/fetchedAt relativos a `now`.
      // Pista: oficial usa 26 h; un dato de 19 h de edad debe estar al día.

      // TODO: llamar a resolver.resolve(...).

      // TODO: expect(resultado, RateStatus.alDia).
    });

    test('retorna desactualizado cuando una tasa oficial supera el umbral', () {
      // TODO: preparar publishedAt/fetchedAt relativos a `now`.
      // Pista: 27 h de edad supera el umbral de 26 h.

      // TODO: llamar a resolver.resolve(...).

      // TODO: expect(resultado, RateStatus.desactualizado).
    });

    test('retorna sinConexion cuando hay error de conexión aunque el dato sea reciente', () {
      // TODO: dato muy reciente + hasConnectionError: true.
      // Pista: sinConexion gana siempre.

      // TODO: llamar a resolver.resolve(...).

      // TODO: expect(resultado, RateStatus.sinConexion).
    });

    test('usa fetchedAt cuando publishedAt es null', () {
      // TODO: publishedAt: null + fetchedAt reciente.
      // Pista: el resolver debe usar fetchedAt como base de la edad.

      // TODO: llamar a resolver.resolve(...).

      // TODO: expect(resultado, RateStatus.alDia).
    });

    test('define el borde exacto del umbral', () {
      // TODO: consumar la decisión del resolver: usa >= en el código.
      // Pista: oficial con edad exactamente 26 h debe dar desactualizado.

      // TODO: llamar a resolver.resolve(...).

      // TODO: expect(resultado, RateStatus.desactualizado).
    });

    test('aplica el umbral P2P a las tres variantes', () {
      // TODO: verificar p2pBuy, p2pSell y p2pAvg con el mismo umbral de 2 h.
      // Pista: puedes hacer un ciclo sobre [RateType.p2pBuy, ...].

      // TODO: preparar datos recientes y ejecutar resolver.resolve(...).

      // TODO: expect(resultado, RateStatus.alDia).
    });
  });
}
