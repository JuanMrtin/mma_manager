// Las familias de deportes (lib/familias.dart): se elige lo general, luego la
// modalidad, y dentro de una familia se compite en todas a la vez.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/casas.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/familias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_casa.dart';
import 'package:mma_manager/vivir_del_deporte.dart';

import 'apoyo/decisiones.dart';

void main() {
  tearDown(() => sembrarAzar(null));

  test('cada deporte está en una familia y solo en una', () {
    expect([for (final f in Familia.values) ...f.deportes].toSet(), Deporte.values.toSet());
    expect([for (final f in Familia.values) ...f.deportes].length, Deporte.values.length);
    for (final d in Deporte.values) {
      expect(modalidadDe(d).nombre, isNotEmpty);
      expect(hermanosDe(d), isNot(contains(d)));
    }
  });

  test('con kimono y sin él se compite a la vez: dos fechas, y muy seguidas', () async {
    sembrarAzar(2);
    final m = await abrir();
    m
      ..scheduledFight = null
      ..currentOffer = null
      ..currentLeague = null
      ..currentFighter.age = 26
      ..segundaFecha = null
      ..injuredWeeks = 0;
    m.llegarA(Deporte.jiujitsu);
    m.fichaDe(Deporte.jiujitsu).hecho = 60;
    m.vivirDe(Deporte.jiujitsu);
    expect(m.tusOtrasModalidades, contains(Deporte.sinGi));
    m.competirTambienEn(Deporte.sinGi);
    expect(m.fichaDe(Deporte.sinGi).hecho, greaterThan(m.fichaDe(Deporte.jiujitsu).hecho * 0.6));

    final gi = kOrgsDeDeporte.firstWhere((o) => o.deporte == Deporte.jiujitsu);
    final noGi = kOrgsDeDeporte.firstWhere((o) => o.deporte == Deporte.sinGi);
    final judo = kOrgsDeDeporte.firstWhere((o) => o.deporte == Deporte.judo);
    final Fighter rival = m.mundo.firstWhere((x) => x.name != m.currentFighter.name);
    ScheduledFight el(Deporte d) => ScheduledFight(rival, 10, m.month, m.year, 0)
      ..boxeo = true
      ..deporte = d.name;
    m.week = 1;
    m.scheduledFight = el(Deporte.jiujitsu);
    expect(m.cabeOtraFecha(noGi), isTrue);
    expect(m.cabeOtraFecha(gi), isFalse);
    // Dos días después, también.
    expect(m.comoCae(noGi, m.weeksUntilFight() + 1).encaje, isNot(Encaje.noCabe));
    expect(m.comoCae(noGi, m.weeksUntilFight()).encaje, Encaje.noCabe);
    m.scheduledFight = el(Deporte.sinGi);
    expect(m.cabeOtraFecha(gi), isTrue);
    // Con otra que no es de la academia, lo de siempre.
    m.scheduledFight = el(Deporte.judo);
    expect(m.comoCae(gi, m.weeksUntilFight() + 1).encaje, Encaje.noCabe);
    expect(judo.deporte, Deporte.judo);
  });
}
