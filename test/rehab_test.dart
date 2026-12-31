// La rehabilitación por fases: sin sorteo; apretar acorta y se paga.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/lesion_pelea.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/rehabilitacion.dart';

import 'apoyo/inversiones.dart';

Future<Manager> _lesionado() async {
  final Manager m = await carreraConDinero(dinero: 100000);
  m.lesionarseEnLaPelea(const LesionDePelea(ZonaLesionPelea.rodilla, 1));
  // La cirugía se decide aparte: aquí se deja sin contestar.
  m.pendingEvent = null;
  return m;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('una lesión grave abre la rehabilitación y se decide por fases', () async {
    final m = await _lesionado();
    expect(m.rehab, isNotNull);
    expect(m.injuredWeeks, greaterThanOrEqualTo(kBajaConRehab));
    expect(m.faseDeRehabPorDecidir, 0);
    final int antes = m.injuredWeeks;
    m.decidirLaRehab(prisa: true);
    expect(m.injuredWeeks, lessThan(antes));
    expect(m.faseDeRehabPorDecidir, isNull, reason: 'una vez por fase');
  });

  test('apretar dos veces deja la lesión; con paciencia, no', () async {
    for (final bool prisa in const [true, false]) {
      final m = await _lesionado();
      final int cronicas = m.currentFighter.chronicInjuries.length;
      for (int i = 0; i < 400 && m.rehab != null; i++) {
        if (m.faseDeRehabPorDecidir != null) m.decidirLaRehab(prisa: prisa);
        m.pendingEvent = null;
        m.advanceWeek();
      }
      expect(m.rehab, isNull);
      expect(m.injuredWeeks, 0);
      final bool rodilla = m.currentFighter.chronicInjuries.any((c) => c.location == InjuryLocation.rodilla);
      if (prisa) {
        expect(rodilla || m.currentFighter.chronicInjuries.length > cronicas || m.consecuencias.forma.isNotEmpty, isTrue);
      } else {
        expect(m.currentFighter.chronicInjuries.length, cronicas);
      }
    }
  });

  test('se guarda y se recupera', () {
    final r = Rehabilitacion(zona: ZonaLesionPelea.mano, total: 40)
      ..decididas.add(0)
      ..prisas = 1;
    final b = Rehabilitacion.fromJson(r.toJson())!;
    expect(b.zona, ZonaLesionPelea.mano);
    expect(b.total, 40);
    expect(b.decididas, {0});
    expect(b.prisas, 1);
  });
}
