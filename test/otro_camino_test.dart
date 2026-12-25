// Petición del dueño (24-12-2026): «si empiezo una carrera en otro deporte, que
// no me llegue la oferta de la IMAF ni de la AFL, porque voy por otro camino».
// Llegaban por dos sitios: al volver a abrir la partida y al caerse un combate
// por una lesión o por el peso.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/realismo_de_la_partida.dart';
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

  Manager deLaJaula({required int victorias}) {
    final m = vidaEn(Deporte.judo, edad: 22)..pasarAVivirDe(null);
    m
      ..isProfessional = true
      ..currentFighter.wins = victorias;
    return m;
  }

  LeagueOffer obligatoria() =>
      LeagueOffer(availableLeagues.firstWhere((l) => l.acronym == 'AFL'), 2, 800, isFirstPro: true);

  test('ningún deporte, contestando a lo que salga, recibe nada de la jaula', () {
    for (final d in Deporte.values) {
      sembrarAzar(23 + d.index);
      final m = vidaEn(d, edad: 20);
      final j = JuegaSolo(m, d.index);
      j.anos(1, cadaPaso: () {
        // Si una decisión te lleva a la jaula, ya es tu disciplina.
        if (!m.viveDeOtroDeporte) return;
        expect(m.currentLeagueOffer, isNull, reason: '${d.name} ${m.month}/${m.year}');
        expect(m.currentLeague, isNull, reason: '${d.name} ${m.month}/${m.year}');
      });
    }
  }, timeout: const Timeout(Duration(minutes: 8)));

  test('viviendo de otro deporte no entra ninguna oferta, venga de donde venga', () {
    final m = vidaEn(Deporte.judo);
    m.currentLeagueOffer = obligatoria();
    expect(m.currentLeagueOffer, isNull);
  });

  test('un contrato de la AFL aceptado por el fallo de antes se rompe al abrir', () async {
    final m = vidaEn(Deporte.judo)
      ..isProfessional = true
      ..firstLeagueOfferSent = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..fightsLeftOnContract = 2
      ..currentContractPurse = 800;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(_seCuela(c), isNull);
    expect(c.fightsLeftOnContract, 0);
    expect(c.viveDeOtroDeporte, isTrue);
  });

  test('con peleas ya hechas, el primer contrato obligatorio guardado se quita', () async {
    final m = deLaJaula(victorias: 5)..currentLeagueOffer = obligatoria();
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.currentLeagueOffer, isNull);
    expect(c.firstLeagueOfferSent, isTrue);
  });

  test('quien no ha debutado conserva su primer contrato', () async {
    final m = deLaJaula(victorias: 0)..currentLeagueOffer = obligatoria();
    await SaveGame.save(m);
    expect((await SaveGame.load())!.currentLeagueOffer?.isFirstPro, isTrue);
  });

  test('quien firma desde otro deporte y se queda libre no recibe la AFL obligatoria', () {
    sembrarAzar(31);
    final m = vidaEn(Deporte.judo, edad: 22)..pasarAVivirDe(null);
    m.firmarCon(availableLeagues.firstWhere((l) => l.acronym == 'WOW'), peleas: 2, bolsa: 1000);
    expect(m.firstLeagueOfferSent, isTrue);
    m.salirDeTuContrato('Libre.');
    for (int i = 0; i < 200; i++) {
      m
        ..advanceWeek()
        ..pendingEvent = null;
      expect(m.currentLeagueOffer?.isFirstPro ?? false, isFalse);
    }
  });

  test('con contrato viejo de la UFA y viviendo del judo, la jaula no se cuela', () {
    sembrarAzar(11);
    final m = vidaEn(Deporte.judo, edad: 24)
      ..isProfessional = true
      ..firstLeagueOfferSent = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
      ..money = 500000000;
    final prohibido = RegExp('Casting de|Grand Prix|pasa por el gimnasio|Llega a tu división|más ricos del MMA|Una llamada de la jaula');
    for (int i = 0; i < 540; i++) {
      m.advanceWeek();
      expect('${m.pendingEvent?.title}', isNot(matches(prohibido)), reason: '${m.month}/${m.year}');
      for (final s in m.socialNewsFeed) {
        expect(s, isNot(matches(prohibido)));
      }
      m.pendingEvent = null;
      m.historias.abiertas.clear();
    }
    expect(m.viveDeOtroDeporte, isTrue);
    expect(m.granPrix, isNull);
    expect(m.reality, isNull);
    expect(m.universo.oferta, isNull, reason: 'sin dedicarle nada a la jaula no llaman');
  });

  test('cada deporte entrena lo suyo, y todo lo que cuenta en él', () {
    for (final d in Deporte.values) {
      final suyo = kSeEntrenaEn[d]!;
      expect(suyo.length, greaterThanOrEqualTo(3), reason: d.name);
      for (final k in disciplina(d).cuenta.keys) {
        if (kSubSkillNames.containsKey(k)) expect(suyo, contains(k), reason: '${d.name}: $k');
      }
    }
    final m = vidaEn(Deporte.boxeo);
    expect(m.seEntrena(kEstrang), isFalse);
    expect(m.seEntrena(kDerribo), isFalse);
    for (int i = 0; i < 12; i++) {
      m.advanceWeek();
      m.pendingEvent = null;
      for (final k in m.loQueTocaEntrenar(cuantas: 3)) {
        expect(m.seEntrena(k), isTrue, reason: k);
      }
    }
    // Preparándote para la jaula, se entrena todo.
    m.universo.jaulaDedicas = 1;
    expect(m.seEntrena(kEstrang), isTrue);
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
