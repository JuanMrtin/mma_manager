// Las cuentas de la promotora a lo largo de dos años y la mesa de
// comentaristas durante años: ni una mina de oro ni una ruina segura.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _mgr(String nombre, int dinero) => Manager(name: 'P', currentFighter: _f(nombre))
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..isRetired = true
  ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
  ..money = dinero
  ..mercadoVivo = false;

/// Un promotor sensato: 30.000 más de caja, plantilla de hasta diez en tres
/// pesos, un evento al mes con el recinto a su altura y promoción media, sin
/// equipo y sin sueldo. Devuelve el balance del negocio, el prestigio y si
/// cerró.
(int, int, String?) _dosAnosDePromotora(int semilla) {
  final m = _mgr('Yo Promotor', 150000);
  m.empezarComoPromotor();
  m.meterEnLaCaja(30000);
  final pr = m.segundaVida!.promotora!;
  final Random r = Random(semilla);
  for (int mes = 0; mes < 24 && pr.activa; mes++) {
    final Map<String, int> porPeso = {};
    for (final n in pr.plantilla) {
      final f = m.delMundo(n);
      if (f != null) porPeso[f.weightClass] = (porPeso[f.weightClass] ?? 0) + 1;
    }
    for (final f in m.fichables(cuantos: 30)) {
      if (pr.plantilla.length >= 10) break;
      if (m.porQueNoFirma(f) != null) continue;
      if (porPeso.length >= 3 && !porPeso.containsKey(f.weightClass)) continue;
      m.fichar(f);
      porPeso[f.weightClass] = (porPeso[f.weightClass] ?? 0) + 1;
    }
    m.usarLaPropuesta();
    final int recinto = pr.prestigio >= 35 ? 2 : (pr.prestigio >= 15 ? 1 : 0);
    m.celebrarEvento(kTiposDeRecinto[recinto], m.sedeDeCasa, kPromocion[1], rng: r);
    m.pasarElMes(rng: r);
  }
  return (pr.balance, pr.prestigio, pr.fin);
}

void main() {
  test('dos años de promotora: se puede vivir de ello, sin hacerse rico', () {
    final List<(int, int, String?)> r = [for (int s = 0; s < 6; s++) _dosAnosDePromotora(s)];
    // ignore: avoid_print
    print('promotora: $r');
    expect(r.where((x) => x.$3 == null).length, greaterThanOrEqualTo(3), reason: 'gestionada con cabeza, no quiebra');
    for (final x in r) {
      expect(x.$1, lessThan(1500000), reason: 'una regional no da millones en dos años');
    }
  });

  test('la mesa de comentaristas: con el favorito se aguanta', () {
    final List<String> fin = [];
    int ganado = 0;
    for (int s = 0; s < 6; s++) {
      final m = _mgr('Yo Comentarista', 50000);
      m.currentFighter
        ..wins = 18
        ..titleWins = s % 3;
      m.empezarComoComentarista();
      final mesa = m.segundaVida!.mesa!;
      final Random r = Random(s);
      for (int n = 0; n < 36 && mesa.activa; n++) {
        final p = mesa.proxima ?? m.proximaPeleaComentada(rng: r);
        if (p != null) m.narrarPelea(ganaA: p.pA >= 0.5, metodo: MetodoPronosticado.decision, teMojas: false, rng: r);
        m.pasarElMes(rng: r);
      }
      ganado += m.segundaVida!.ganado;
      fin.add('${mesa.cadena} cred ${mesa.credibilidad} ${mesa.aciertos}-${mesa.fallos} '
          'ganado ${m.segundaVida!.ganado} ${mesa.fin ?? 'sigue'}');
    }
    // ignore: avoid_print
    print(fin.join('\n'));
    expect(ganado, greaterThan(0));
  });
}
