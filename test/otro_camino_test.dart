// Petición del dueño (24-12-2026): «si empiezo una carrera en otro deporte, que
// no me llegue la oferta de la IMAF ni de la AFL, porque voy por otro camino».
// Llegaban por dos sitios: al volver a abrir la partida y al caerse un combate
// por una lesión o por el peso.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/lesion_pelea.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

/// Algo de la jaula que se ha colado; null, nada.
String? _seCuela(Manager m) {
  final String? liga = m.currentLeagueOffer?.league.acronym ?? m.currentLeague?.acronym;
  if (liga != null) return 'oferta de $liga';
  if (m.isProfessional) return 'le han hecho profesional de la jaula';
  bool suya(String s) => s.contains(m.currentFighter.name) && RegExp('IMAF|Ansgard|AFL').hasMatch(s);
  for (final s in [...m.socialNewsFeed, for (final n in m.noticias) '${n.toJson()}', for (final p in m.socialFeed) p.content]) {
    if (suya(s)) return s;
  }
  return null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));

  for (final d in [Deporte.judo, Deporte.boxeo, Deporte.jiujitsu, Deporte.muayThai]) {
    test('año y medio en ${d.name}: ni la IMAF ni la AFL', () {
      sembrarAzar(7);
      final m = vidaEn(d);
      expect(_seCuela(m), isNull, reason: 'el primer día');
      final j = JuegaSolo(m, 3, alSuceso: (e) {
        // Las decisiones de pasarse a la jaula son tuyas: aquí, nunca.
        m.pendingEvent = null;
        m.historias.abiertas.clear();
        return true;
      });
      j.anos(2, cadaPaso: () {
        expect(_seCuela(m), isNull, reason: '${m.month}/${m.year}');
        m.universo.oferta = null;
      });
      expect(m.viveDeOtroDeporte, isTrue);
    });

    test('al volver a abrir la partida de ${d.name} tampoco', () async {
      final m = vidaEn(d);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.viveDeOtroDeporte, isTrue);
      expect(_seCuela(c), isNull);
    });
  }

  /// Con un combate firmado para dentro de nada.
  Manager firmado() {
    final m = vidaEn(Deporte.boxeo, edad: 21);
    final j = JuegaSolo(m, 5, alSuceso: (e) {
      m.pendingEvent = null;
      m.historias.abiertas.clear();
      return true;
    });
    for (int i = 0; i < 400 && m.scheduledFight == null; i++) {
      j.paso();
    }
    expect(m.scheduledFight, isNotNull);
    return m;
  }

  test('se cae un combate por una lesión: te lo pierdes, y ya está', () {
    sembrarAzar(11);
    final m = firmado();
    while (m.weeksUntilFight() > 5) {
      m
        ..advanceWeek()
        ..pendingEvent = null;
    }
    m.lesionarseEnLaPelea(LesionDePelea(ZonaLesionPelea.rodilla, 1));
    expect(m.scheduledFight, isNull, reason: 'no llega');
    expect(_seCuela(m), isNull);
  });

  test('no das el peso: multa como a cualquiera, y nada de la IMAF', () {
    sembrarAzar(11);
    final m = firmado();
    while (m.weeksUntilFight() > 0) {
      m
        ..advanceWeek()
        ..injuredWeeks = 0
        ..pendingEvent = null;
    }
    expect(m.scheduledFight, isNotNull);
    m.currentFighter.currentWeightKg *= 1.12;
    final String t = '${m.attemptWeightCut(2)}\n${m.aceptarMulta()}';
    expect(t.contains('IMAF'), isFalse, reason: t);
    expect(m.activePursePenalty > 0 || m.scheduledFight == null, isTrue, reason: t);
    expect(_seCuela(m), isNull, reason: t);
  });

  test('una partida que ya lo traía se arregla al abrirla', () async {
    final m = vidaEn(Deporte.judo)
      ..isProfessional = true
      ..firstLeagueOfferSent = true;
    m.currentLeagueOffer = LeagueOffer(availableLeagues.firstWhere((l) => l.acronym == 'AFL'), 2, 800, isFirstPro: true);
    await SaveGame.save(m);
    expect(_seCuela((await SaveGame.load())!), isNull);
  });

  test('si eres tú quien llama a la jaula, la IMAF contesta y se guarda', () async {
    final m = vidaEn(Deporte.judo, edad: 20);
    m.entrarPor(m.puertasDeLaJaula.firstWhere((x) => x.amateur));
    expect(m.viveDeOtroDeporte, isFalse);
    expect(m.currentLeagueOffer?.league.acronym, 'IMAF');
    await SaveGame.save(m);
    expect((await SaveGame.load())!.currentLeagueOffer?.league.acronym, 'IMAF');
  });
}
