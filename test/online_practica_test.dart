import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/online/red.dart';
import 'package:mma_manager/online/reglas_online.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('la práctica: crear, pelear entera, cobrar y mejorar', () async {
    SharedPreferences.setMockInitialValues({});
    DateTime ahora = DateTime(2026, 3, 1);
    final ServicioPractica s = ServicioPractica(reloj: () => ahora);
    expect(await s.estado(), isNull);
    await s.crear('Ana Ruiz', EstiloOnline.striker, List.filled(8, 60));

    int peleas = 0;
    while ((await s.estado())!.monedas < costeDeLaMejora(0)) {
      expect(await s.buscar(), isNull);
      ahora = ahora.add(const Duration(seconds: 3));
      final String id = (await s.buscar())!;
      VistaPelea v = await s.ver(id);
      int vueltas = 0;
      while (!v.resuelta) {
        await s.elegir(id, (tactica: Tactic.seekKnockout, consejo: ConsejoDeEsquina.presion));
        v = await s.ver(id);
        expect(++vueltas, lessThanOrEqualTo(3));
      }
      expect(v.miResultado, isIn(['V', 'D', 'E']));
      expect(v.asaltosCalculados, v.asalto);
      peleas++;
    }
    EstadoOnline e = (await s.estado())!;
    expect(e.victorias + e.derrotas + e.empates, peleas);
    final int antes = e.atributos[0];
    await s.mejorar(0);
    e = (await s.estado())!;
    expect(e.atributos[0], antes + 1);

    // Sin elegir, al vencer el plazo sigue la pelea.
    await s.buscar();
    ahora = ahora.add(const Duration(seconds: 3));
    final String id = (await s.buscar())!;
    ahora = ahora.add(const Duration(seconds: 16));
    expect((await s.ver(id)).asaltosCalculados, greaterThanOrEqualTo(1));

    // La temporada vence: abajo no se pierde nada.
    final EstadoOnline antesDeCerrar = (await s.estado())!;
    ahora = ahora.add(const Duration(days: 15));
    e = (await s.estado())!;
    expect(e.division, antesDeCerrar.division);
    expect(e.puntos, antesDeCerrar.puntos);
  });
}
