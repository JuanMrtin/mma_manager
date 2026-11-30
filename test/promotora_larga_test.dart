// Una promotora llevada con ambición durante diez años: ¿se puede llegar a lo
// más alto? El jugador: "que puedas incluso superar a la UFC". Mide el
// prestigio, la caja y el puesto en el mundo con una estrategia sensata:
// fichar cada mes a quien firme, firmar la tele y las marcas, equipo completo
// que organiza, y PPV cuando se puede.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 40, weightClass: 'Lightweight (155 lbs)',
      striking: 50, grappling: 50, submissions: 50, takedownDefense: 50,
      power: 50, cardio: 50, chin: 50, discipline: 70,
      injuryProneness: 75, fightIq: 60, charisma: 65,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('diez años de ambición', () {
    final List<String> fin = [];
    int mejor = 0;
    for (int s = 0; s < 3; s++) {
      final m = Manager(name: 'P', currentFighter: _f('Yo Ambicioso'))
        ..initGlobalFighters(generateDatabase())
        ..isRetired = true
        ..money = 400000
        ..mercadoVivo = false;
      m.segundaVida = SegundaVida(desde: m.year, fama: 30);
      m.empezarComoPromotor();
      m.meterEnLaCaja(150000);
      final p = m.segundaVida!.promotora!;
      m.contratarEquipo(EquipoDePromotora.completo);
      m.dejarQueOrganiceElEquipo(true);
      final Random r = Random(s);
      for (int mes = 0; mes < 120 && p.activa; mes++) {
        if (p.ofertaDeTele != null) m.firmarTele();
        if (p.ofertaDePatrocinio != null) m.firmarPatrocinio();
        if (p.prestigio >= 30) m.cambiarPersonal(PuestoDePersonal.marketing, true);
        if (p.prestigio >= 40) m.cambiarPersonal(PuestoDePersonal.abogado, true);
        for (final n in m.pendientesDeRenovar) {
          m.renovar(n, bolsa: m.pideAlRenovar(n), rng: r);
        }
        for (final o in p.ofertasDeFuera.keys.toList()) {
          m.rechazarOfertaDeFuera(o);
        }
        // Una plantilla que crece con la promotora.
        final int objetivo = (12 + p.prestigio ~/ 3).clamp(12, kPlantillaMaxima);
        for (final f in m.fichables(cuantos: 20)) {
          if (p.contratos.length >= objetivo) break;
          if (m.porQueNoFirma(f) == null && p.caja > 50000) m.fichar(f);
        }
        if (p.caja < 0 && m.money > 50000) m.meterEnLaCaja(50000);
        m.pasarElMes(rng: r);
      }
      mejor = max(mejor, p.prestigio);
      fin.add('prestigio ${p.prestigio} (${categoriaDePromotora(p.prestigio)}), puesto #${m.puestoDeTuPromotora}, '
          'caja ${p.caja}, balance ${p.balance}, fans ${p.fans}, eventos ${p.eventos}, '
          'tele ${p.tele?.cadena ?? '-'}, supera a la UFA: ${p.superasteALaUfa}${p.fin != null ? ' · ${p.fin}' : ''}');
    }
    // ignore: avoid_print
    print(fin.join('\n'));
    expect(mejor, greaterThanOrEqualTo(55), reason: 'con ambición, en diez años se llega a internacional');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
