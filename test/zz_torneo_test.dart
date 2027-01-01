// Lo que se añadió a la promotora en diciembre de 2026: retener o despedir a
// la estrella que quiere una grande, la cara de la promotora y el torneo
// propio. El jugador eligió estas propuestas de una lista de diez.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/comision.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/metas_de_negocio.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _promotor({int prestigio = 30}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo Promotor'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = 600000
    ..mercadoVivo = false;
  m.empezarComoPromotor();
  m.segundaVida!.promotora!.prestigio = prestigio;
  m.meterEnLaCaja(2000000);
  return m;
}

/// Ficha a [n] de un mismo peso.
List<Fighter> _fichar(Manager m, int n) {
  final Map<String, List<Fighter>> porPeso = {};
  for (final f in m.mundo) {
    if (f.age <= 34 && m.porQueNoFirma(f) == null && puedePelear(f, m.year, m.month) && f.wins + f.losses > 0) {
      porPeso.putIfAbsent(f.weightClass, () => []).add(f);
    }
  }
  final List<Fighter> l = (porPeso.values.toList()..sort((a, b) => b.length.compareTo(a.length))).first.take(n).toList();
  for (final f in l) {
    m.fichar(f);
  }
  return l;
}

Promotora _p(Manager m) => m.segundaVida!.promotora!;

/// Todos sanos y con peleas en el contrato, para que el torneo no se pare.
void _sanos(Manager m) {
  for (final c in _p(m).contratos.values) {
    c
      ..bajaHasta = -1
      ..peleas = max(c.peleas, 3)
      ..animo = 80;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test('diag: el torneo con muchas semillas', () {
    for (int semilla = 0; semilla < 40; semilla++) {
      sembrarAzar(semilla);
      final m = _promotor(prestigio: 35);
      final List<Fighter> l = _fichar(m, 9);
      final String peso = l.first.weightClass;
      m.montarTorneo(peso, 8);
      final List<String> log = [];
      for (int mes = 0; mes < 36 && _p(m).torneo != null; mes++) {
        _sanos(m);
        m.usarLaPropuesta();
        m.meterRondaDelTorneo();
        final t = _p(m).torneo!;
        log.add('mes$mes r${t.ronda} vivos${t.vivos.length} cartel=${_p(m).cartel.map((c) => '${c.a}/${c.b}').join(';')} '
            '${[for (final (a, b) in t.crucesPendientes) for (final n in [a, b]) '$n:contr=${_p(m).contratos.containsKey(n)} pel=${_p(m).contratos[n]?.peleas} puede=${puedePelear(m.delMundo(n)!, m.year, m.month)}']}');
        final r = m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[1], rng: Random(semilla * 100 + mes));
        log.add('  -> ${r == null ? 'NO SE CELEBRA' : 'celebrado'}');
        m.pasarElMes(rng: Random(semilla * 100 + 50 + mes));
      }
      // ignore: avoid_print
      print('MESES semilla $semilla: ${_p(m).torneo == null ? log.length ~/ 2 : 'NUNCA'}');
      if (_p(m).torneo != null) {
        // ignore: avoid_print
        print('ATASCADO semilla $semilla\n${log.join('\n')}');
      }
    }
    sembrarAzar(null);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
