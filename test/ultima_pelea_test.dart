// La última pelea (lib/ultima_pelea.dart): se anuncia, pasan cosas, se pelea y
// se decide. Y si se cae por el camino, no se queda a medias.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/reputaciones.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/ultima_pelea.dart';

import 'apoyo/decisiones.dart';

Future<Manager> _listo() async {
  final m = await abrir();
  m
    ..pendingEvent = null
    ..currentOffer = null
    ..currentLeagueOffer = null
    ..scheduledFight = null
    ..segundaFecha = null
    ..injuredWeeks = 0
    ..suspensionMedica = 0
    ..isProfessional = true
    ..isRetired = false
    ..fightsLeftOnContract = 0;
  m.historias.abiertas.clear();
  expect(m.porQueNoHayUltimaPelea, isNull);
  return m;
}

void _anunciar(Manager m, [int quien = 0]) {
  final gente = m.quienTeAcompana;
  m.anunciarLaUltima(m.rivalesDeLaUltima.first.el, m.ciudadesDeLaUltima.first, gente[min(quien, gente.length - 1)]);
}

void _acaba(Manager m, {bool gano = true}) {
  final sf = m.scheduledFight!;
  m.scheduledFight = null;
  m.trasLaUltimaPelea(sf, gano: gano, metodo: gano ? 'KO' : 'Decisión');
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('eliges rival, ciudad y quién va, y queda firmada con sitio en el contrato', () async {
    final m = await _listo();
    final r = m.rivalesDeLaUltima;
    expect(r, isNotEmpty);
    expect(r.map((x) => x.el.name).toSet().length, r.length);
    expect(m.ciudadesDeLaUltima.length, greaterThanOrEqualTo(2));
    _anunciar(m);
    expect(m.esLaUltimaNoche, isTrue);
    expect(m.scheduledFight!.opponent.name, r.first.el.name);
    expect(m.fightsLeftOnContract, greaterThanOrEqualTo(1));
    expect(m.porQueNoHayUltimaPelea, isNotNull);
  });

  test('hasta esa noche pasan tres cosas, todas distintas', () async {
    sembrarAzar(4);
    final m = await _listo();
    _anunciar(m);
    final Set<String> vistas = {};
    for (int i = 0; i < kAvancesHastaLaUltima + 4 && m.weeksUntilFight() > 1; i++) {
      m.week++;
      if (m.week > 15) {
        m.week = 1;
        m.month++;
        if (m.month > 12) {
          m.month = 1;
          m.year++;
        }
      }
      m.diaDeLaDespedida();
      if (m.pendingEvent case final RandomEvent ev) {
        expect(vistas.add(ev.title), isTrue, reason: ev.title);
        expect(m.decidir(i % 2), isNotEmpty);
      }
    }
    expect(vistas.length, 3);
    expect(m.vuelvenPorTi, isNotEmpty);
  });

  test('se guarda entera, también a falta de decidir', () async {
    final m = await _listo();
    _anunciar(m);
    m.ultimaPelea!
      ..vistas.add('medico')
      ..prometido = 'madre';
    m.scheduledFight!.fueraDeLiga = true;
    await SaveGame.save(m);
    Manager o = (await SaveGame.load())!;
    expect(o.esLaUltimaNoche, isTrue);
    expect(o.scheduledFight!.fueraDeLiga, isTrue);
    expect(o.ultimaPelea!.vistas, {'medico'});
    expect(o.ultimaPelea!.prometido, 'madre');
    _acaba(o);
    await SaveGame.save(o);
    o = (await SaveGame.load())!;
    expect(o.decidesSiEraLaUltima, isTrue);
    expect(o.ultimaPelea!.gano, isTrue);
  });

  test('cumplir tu palabra te retira y te recuerdan mejor que si vuelves', () async {
    final a = await _listo();
    _anunciar(a);
    _acaba(a);
    a.cumplirYRetirarte();
    expect(a.isRetired, isTrue);
    final b = await _listo();
    _anunciar(b);
    _acaba(b);
    expect(b.unaMas(), isNotEmpty);
    expect(b.esLaUltimaNoche, isTrue);
    _acaba(b);
    b.cumplirYRetirarte();
    expect(a.loQueDejaTuDespedida, greaterThan(b.loQueDejaTuDespedida));
    expect(a.casa.gestos[Mirada.historia]!, greaterThan(b.casa.gestos[Mirada.historia] ?? 0));
  });

  test('una más: paga más, pero romper la promesa se nota, y no te llaman siempre', () async {
    final m = await _listo();
    _anunciar(m);
    m.asegurarLosTuyos();
    final c = m.casa.estan.first;
    m.ultimaPelea!.prometido = c.clave;
    c.cerca = 80;
    _acaba(m);
    final int oferta = m.ofertaPorUnaMas;
    expect(oferta, greaterThan(0));
    m.unaMas();
    expect(m.scheduledFight!.basePurse, oferta);
    expect(c.cerca, lessThan(80));
    for (int i = 0; i < kDespedidas; i++) {
      if (m.scheduledFight != null) _acaba(m);
      if (m.ofertaPorUnaMas == 0) break;
      m.unaMas();
    }
    expect(m.ofertaPorUnaMas, 0);
    m.seguirComoSiNada();
    expect(m.isRetired, isFalse);
    expect(m.ultimaPelea, isNull);
  });

  test('si se cae la noche: otra fecha, o dejarlo; y sin promotora, seguir o dejarlo', () async {
    for (final bool conLiga in [true, false]) {
      for (final int decide in [0, 1]) {
        final m = await _listo();
        _anunciar(m);
        m.scheduledFight = null;
        if (!conLiga) m.currentLeague = null;
        m.diaDeLaDespedida();
        expect(m.pendingEvent, isNotNull);
        expect(m.decidir(decide), isNotEmpty);
        expect(m.isRetired, conLiga ? decide == 1 : decide == 0);
        if (conLiga && decide == 0) expect(m.esLaUltimaNoche, isTrue);
        if (!conLiga && decide == 1) expect(m.ultimaPelea, isNull);
      }
    }
  });

  test('una partida entera hasta la noche, avanzando de verdad', () async {
    sembrarAzar(9);
    final m = await _listo();
    _anunciar(m);
    for (int i = 0; i < 70 && m.scheduledFight != null && m.weeksUntilFight() > 0; i++) {
      m.advanceWeek();
      while (m.pendingEvent != null) {
        m.decidir(i % 2);
      }
    }
    expect(m.ultimaPelea != null || m.isRetired, isTrue);
  });
}
