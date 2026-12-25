// Cada deporte tiene sus logros, y salen de lo que has hecho en él.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/career_legacy.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/logros_de_deporte.dart';
import 'package:mma_manager/manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('los 21 tienen los suyos, sin repetir y sin chocar con los de MMA', () {
    final Set<String> vistos = {for (final x in Manager.achievementDefs) x['id'] as String};
    for (final d in Deporte.values) {
      final l = logrosDeDeporte(d);
      expect(l.length, greaterThanOrEqualTo(7), reason: d.name);
      for (final x in l) {
        expect(vistos.add(x.id), isTrue, reason: x.id);
      }
    }
    // Donde no se puede acabar un combate antes, no se pide.
    expect(logrosDeDeporte(Deporte.taekwondo).map((x) => x.id), isNot(contains('dep.taekwondo.fin')));
    expect(logrosDeDeporte(Deporte.judo).map((x) => x.id), contains('dep.judo.fin'));
  });

  test('jugando en un deporte se consiguen, una sola vez, y ninguno de MMA', () {
    for (final d in [Deporte.judo, Deporte.boxeo]) {
      sembrarAzar(7);
      final m = vidaEn(d, edad: 21, base: 75);
      JuegaSolo(m, 3).anos(4);
      m.revisarLogrosDeDeporte();
      expect(m.unlockedAchievements, contains('dep.${d.name}.primera'));
      expect(m.unlockedAchievements, isNot(contains('first_sub')));
      expect(m.unlockedAchievements, isNot(contains('first_ko')));
      final int noticias = m.socialNewsFeed.where((x) => x.contains('El estreno')).length;
      final int logros = m.unlockedAchievements.length;
      m.revisarLogrosDeDeporte();
      expect(m.unlockedAchievements.length, logros);
      expect(m.socialNewsFeed.where((x) => x.contains('El estreno')).length, noticias);
    }
  });

  test('quien se retira boxeando se despide con su récord de boxeo', () {
    sembrarAzar(7);
    final m = vidaEn(Deporte.boxeo, edad: 21, base: 75);
    JuegaSolo(m, 3).anos(4);
    final ficha = m.fichaDe(Deporte.boxeo);
    m.retire('Se acabó.', voluntaria: true);
    final r = m.buildCareerSummary();
    expect(r.deporte, Deporte.boxeo);
    expect(r.record, ficha.record);
    expect(r.peleasTotales, ficha.total);
    expect(r.ligaFinal, 'Boxeo');
    expect(r.detalle, isNull);
    expect(CareerRecord.fromJson(CareerRecord.deResumen(r).toJson()).deporte, 'boxeo');
  });
}
