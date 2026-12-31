// Las decisiones de carrera (lib/historias_de_la_carrera*.dart): que salgan por
// la situación, que sigan y se cierren, y que lo que dicen, pase.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/archivo.dart' show Hecho, TipoDeHecho;
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/career_legacy.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/disciplinas.dart' show Deporte;
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/lesion_pelea.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';

import 'apoyo/decisiones.dart';

final List<TipoDeHistoria> _tipos = [for (final t in TipoDeHistoria.values) if (t.deLaCarrera) t];
/// Cumple lo que espera la segunda parte: que se pelee, o que pase el tiempo.
void _luego(Manager m, Historia h, int n) {
  h.toca = 0;
  final sf = m.scheduledFight;
  if (h.datos.containsKey('p') && (sf != null || h.datos['p']! >= m.currentFighter.history.length)) {
    m
      ..scheduledFight = null
      ..currentFighter.history.insert(
          0, FightRecord(opponentName: sf?.opponent.name ?? m.rivalPedido ?? rivalDe(m, 4).name, result: n % 2 == 0 ? 'W' : 'L', method: 'KO', round: 1, leagueName: '', ano: m.year, mes: m.month));
  }
  if (h.datos.containsKey('p')) {
    m.rivalPedido = null;
    m.consecuencias.prometida = null;
  }
  if (m.injuredWeeks > 0 && h.tipo.enElTatami) m.injuredWeeks = 0;
}

/// Empieza [t] con la partida puesta en situación.
Historia? _quizaEmpieza(Manager m, TipoDeHistoria t, [int n = 1]) {
  situar(m, t, n);
  bool sale = false;
  for (int i = 0; i < 20 && !sale; i++) {
    sale = m.empezarHistoria(t);
  }
  return sale ? m.historias.abiertas.single : null;
}

void main() {
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('lo empezado en la jaula no sigue mientras vives de otro deporte', () async {
    sembrarAzar(5);
    final Manager m = await abrir();
    final Historia h = Historia(TipoDeHistoria.luchaFloja, 0, 0, etapa: Etapa.encuentro, toca: 0, datos: {'fue': 0});
    h.etapa = Etapa.values[1];
    m.historias.abiertas.add(h);
    m.universo.principalDe = m.idDe(m.currentFighter);
    m.universo.principal = Deporte.boxeo;
    expect(m.viveDeOtroDeporte, isTrue);
    final Hecho origen = Hecho(TipoDeHecho.pelea, 0, const [], 1, const {});
    expect(m.escenaDe(h, 'Rafa', origen), isNull);
    expect(h.toca, greaterThan(m.currentAbsWeek - 1));
  });

  test('todas nacen de su situación, siguen y se cierran, y lo que dicen pasa', () async {
    sembrarAzar(4);
    final m = await abrir();
    expect(_tipos.length, 64);
    final Map<TipoDeHistoria, Set<String>> titulos = {for (final t in _tipos) t: {}};
    final Set<String> sin = {}, sinEfecto = {}, mal = {};
    final Map<String, String> noSale = {};
    final Set<String> vistos = {};
    final List<String> tabla = [];
    void leer(RandomEvent ev, String resultado) {
      for (final parte in [ev.title, ev.description, ev.optionA, ev.optionB, ?ev.optionC, resultado]) {
        for (final frase in parte.split('\n')) {
          if (RegExp(r'^[+-]').hasMatch(frase)) continue;
          if (frase.isEmpty && parte == ev.description) sinEfecto.add('línea vacía: ${ev.title}');
          expect(frase, isNot(contains('null')));
          expect(frase.contains('  '), isFalse, reason: frase);
          for (final l in ['en', 'pt']) {
            setLang(l);
            // En portugués se dicen igual.
            if (l == 'pt' && const {'Pagar', 'Que entre'}.contains(frase)) continue;
            if (traducir(frase) == frase && RegExp('[a-zñáéíóú]{4}').hasMatch(frase)) sin.add(frase);
          }
          setLang('es');
        }
      }
    }

    for (final t in _tipos) {
      for (int n = 0; n < 54; n++) {
        final Historia? h = _quizaEmpieza(m, t, n);
        if (h == null) {
          noSale.update(t.name, (x) => '$x $n', ifAbsent: () => '$n');
          continue;
        }
        for (int paso = 0; paso < 6 && m.historias.abiertas.contains(h); paso++) {
          final RandomEvent? ev = m.pendingEvent;
          if (ev == null) {
            _luego(m, h, n);
            m.contarHistoria(h);
            continue;
          }
          titulos[t]!.add(ev.title.replaceAll(m.nombreDeId(h.quien), 'X'));
          final String antes = fotoDe(m);
          final Map<String, Object?> estaba = jsonDecode(antes) as Map<String, Object?>;
          final int op = (n ~/ const [1, 3, 9, 27, 1, 3][paso]) % (ev.optionC == null ? 2 : 3);
          final String dice = m.decidir(op);
          final Map<String, Object?> queda = jsonDecode(fotoDe(m)) as Map<String, Object?>;
          String limpio(String x) => x.replaceAll(m.nombreDeId(h.quien), '#').replaceAll(RegExp(r'[A-ZÁÉÍÓÚÑĐŠŽČ]\S+|[\d.,]+'), '#');
          if (vistos.add('${t.name}$op${limpio(ev.title)}${limpio(dice.split('\n').first)}')) {
            tabla.add('[${t.name}] ${ev.title} > ${[ev.optionA, ev.optionB, ev.optionC][op]}\n  ${dice.replaceAll('\n', ' / ')}\n  => ${diferencia(estaba, queda)}');
          }
          if (fotoDe(m) == antes) sinEfecto.add('${t.name}: ${ev.title} · $dice');
          mal.addAll([for (final x in loQueNoSeCumple(m, dice, antes)) '${t.name} · ${ev.title} · $x\n   $dice']);
          leer(ev, dice);
          expect(m.playerGym != null || (m.currentGym != null && m.sePuedeEntrenarEn(m.currentGym!)), isTrue, reason: ev.title);
          // Todo ello se guarda.
          final c = m.consecuencias.toJson();
          expect(jsonEncode(Consecuencias.fromJson(jsonDecode(jsonEncode(c))).toJson()), jsonEncode(c));
        }
        if (m.historias.abiertas.any((x) => x.tipo != TipoDeHistoria.laCustodia)) mal.add('${t.name} se queda a medias ($n): ${h.etapa} ${h.datos}');
      }
    }
    if (Platform.environment['VER'] != null) File('build/sin_traducir.txt').writeAsStringSync(sin.join('\n'));
    if (Platform.environment['VER'] != null) File('build/mal.txt').writeAsStringSync([...noSale.entries.map((e) => 'NO SALE ${e.key}: ${e.value}'), ...mal, ...sinEfecto].join('\n'));
    if (Platform.environment['VER'] != null) File('build/tabla.txt').writeAsStringSync(tabla.join('\n'));
    expect(noSale, isEmpty, reason: '$noSale');
    expect(mal, isEmpty, reason: '${mal.length}\n${mal.take(15).join('\n')}');
    expect(sinEfecto, isEmpty, reason: sinEfecto.join('\n'));
    for (final t in _tipos) {
      expect(titulos[t]!.length, greaterThanOrEqualTo(t.vuelve ? 1 : 2), reason: '${t.name} ${titulos[t]}');
    }
    expect(sin, isEmpty, reason: '${sin.length}\n${sin.take(20).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 4)));

  /// Pasa [n] avances contestando que no a todo lo que salga por el camino.
  void pasar(Manager m, int n, {void Function(int i)? cada}) {
    for (int i = 0; i < n; i++) {
      m
        ..pendingEvent = null
        ..currentOffer = null
        ..currentLeagueOffer = null
        ..pendingSponsorOffer = null
        ..tecnicos.oferta = null
        ..tecnicos.acabo = null;
      m.historias.abiertas.clear();
      m.advanceWeek();
      cada?.call(i);
    }
  }

  Historia empieza(Manager m, TipoDeHistoria t, [int n = 1]) {
    for (int i = 0; i < 6; i++) {
      final Historia? h = _quizaEmpieza(m, t, n + i * 2);
      if (h != null) return h;
    }
    fail('${t.name} no sale');
  }

  test('cada una sale en su situación y en ninguna otra', () async {
    sembrarAzar(9);
    final m = await abrir();
    // Un peleador de 27 años, sano, sexto del ranking, sin pelea firmada.
    bool sale(TipoDeHistoria t) {
      for (int i = 0; i < 12; i++) {
        if (m.empezarHistoria(t)) return true;
      }
      return false;
    }

    const soloSi = [
      TipoDeHistoria.tituloRoto, TipoDeHistoria.elJovenAspira, TipoDeHistoria.justoAntes, TipoDeHistoria.alLimite, TipoDeHistoria.primerKo,
      TipoDeHistoria.loCronico, TipoDeHistoria.laDeTuVida, TipoDeHistoria.noGanes, TipoDeHistoria.conTuFamilia, TipoDeHistoria.sinGanas,
      TipoDeHistoria.soloUnaMarca, TipoDeHistoria.contratoDeTuVida, TipoDeHistoria.ultimoTren, TipoDeHistoria.demasiadosGolpes, //
    ];
    for (final t in soloSi) {
      situar(m, TipoDeHistoria.otraBandera, 1);
      m.currentFighter
        ..age = 27
        ..wins = 8
        ..history.removeWhere((x) => x.result == 'L');
      expect(sale(t), isFalse, reason: '${t.name} sale sin venir a cuento');
    }
    // El título firmado, pero de aspirante: solo entonces.
    situar(m, TipoDeHistoria.tituloRoto, 1);
    m.scheduledFight!.opponent.rank = 4;
    expect(sale(TipoDeHistoria.tituloRoto), isFalse, reason: 'no hay cinturón en juego');
    // Campeón, pero joven; o viejo, pero sin cinturón.
    situar(m, TipoDeHistoria.elJovenAspira, 1);
    m.currentFighter.age = 28;
    expect(sale(TipoDeHistoria.elJovenAspira), isFalse);
  });

  test('con la leyenda, su equipo lleva tu rincón; al dejarle, vuelve el tuyo', () async {
    sembrarAzar(12);
    final m = await abrir();
    m.currentCorner = availableCorners[3];
    empieza(m, TipoDeHistoria.elMaestro);
    m.decidir(0);
    expect(m.currentCorner.clave, kEsquinaDelMaestro);
    expect(m.currentCorner.healBonus, greaterThan(availableCorners[3].healBonus));
    expect(m.currentCorner.staminaBonus, greaterThan(availableCorners[3].staminaBonus));
    await SaveGame.save(m);
    final Manager otra = (await SaveGame.load())!;
    expect(otra.currentCorner.clave, kEsquinaDelMaestro);
    otra.llegaUnEntrenador();
    pasar(otra, 1);
    expect(otra.currentCorner.clave, availableCorners[3].clave);
  });

  test('si se jubila, se jubila: esquina vacía, eliges a otro y él no vuelve', () async {
    sembrarAzar(12);
    final m = await abrir();
    empieza(m, TipoDeHistoria.seJubila);
    final String el = m.entrenadorPrincipal!.nombre;
    m.decidir(1);
    expect(m.sinEntrenador, isTrue);
    expect(m.tecnicos.aspirantes.map((a) => m.tecnicos.fichas[a.clave]?.nombre), isNot(contains(el)));
    await SaveGame.save(m);
    final Manager otra = (await SaveGame.load())!;
    expect(otra.sinEntrenador, isTrue);
    expect(otra.tecnicos.aspirantes, hasLength(m.tecnicos.aspirantes.length));
    otra.elegirEntrenador(otra.tecnicos.aspirantes.first);
    final String nuevo = otra.entrenadorPrincipal!.nombre;
    expect(nuevo, isNot(el));
    pasar(otra, 60, cada: (i) => expect(otra.entrenadorPrincipal?.nombre, isNot(el), reason: 'avance $i'));
  });

  test('un año fuera es un año fuera, y al acabar vuelves a lo tuyo', () async {
    sembrarAzar(12);
    final m = await abrir();
    empieza(m, TipoDeHistoria.unAnoFuera);
    final Gym antes = m.currentGym!;
    final int cuota = m.pagosDelMes;
    m.decidir(0);
    final Gym alli = m.currentGym!;
    expect(alli.region, isNot(antes.region));
    expect(m.vivesEnOtroPais, isTrue);
    expect(m.sePuedeEntrenarEn(antes), isFalse);
    expect(m.pagosDelMes, lessThan(cuota));
    expect(m.casa.estan.any(m.puedesVerA), isFalse, reason: 'están a trece horas de avión');
    pasar(m, 15 * 10, cada: (_) => expect(m.currentGym!.region, alli.region));
    pasar(m, 15 * 5);
    expect(m.vivesEnOtroPais, isFalse);
    expect(m.currentGym!.clave, antes.clave);
  });

  test('una sola marca es una sola marca', () async {
    sembrarAzar(12);
    final m = await abrir();
    empieza(m, TipoDeHistoria.soloUnaMarca);
    m.decidir(0);
    expect(m.activeSponsors, hasLength(1));
    pasar(m, 15 * 8, cada: (i) {
      expect(m.pendingSponsorOffer, isNull, reason: 'avance $i');
      expect(m.activeSponsors.length, lessThanOrEqualTo(1));
    });
  });

  test('con quien prometiste no pelear, no te lo ofrecen nunca', () async {
    sembrarAzar(12);
    final m = await abrir();
    situar(m, TipoDeHistoria.elInvicto, 1);
    final Set<String> ofrecen = {};
    void ofertas(int n) {
      for (int i = 0; i < n; i++) {
        m.currentOffer = null;
        m.enfriarLasOfertas(0);
        m.pendingEvent = null;
        if (m.ofrecerPelea()) ofrecen.add(m.currentOffer!.opponent.name);
      }
    }

    ofertas(60);
    expect(ofrecen, isNotEmpty);
    final Set<String> antes = {...ofrecen};
    for (final n in antes) {
      if (m.delMundo(n) case final Fighter x) m.consecuencias.nuncaContra.add(m.idDe(x));
    }
    ofrecen.clear();
    ofertas(60);
    expect(ofrecen.intersection(antes), isEmpty);
    await SaveGame.save(m);
    expect((await SaveGame.load())!.consecuencias.nuncaContra, m.consecuencias.nuncaContra);
  });

  test('parado y sancionado no hay ofertas; y cuando se acaba, vuelven', () async {
    sembrarAzar(12);
    final m = await abrir();
    empieza(m, TipoDeHistoria.sinGanas);
    m.decidir(2);
    if (!m.isRetired) {
      expect(m.parado, isNotNull);
      pasar(m, 80, cada: (i) {
        expect(m.parado, isNotNull, reason: 'avance $i');
        expect(m.currentOffer, isNull, reason: 'avance $i');
      });
    }
    pasar(m, 15);
    expect(m.parado, isNull);
  });

  test('el rival roto: ir a por él o pedir que le miren', () async {
    sembrarAzar(12);
    final m = await abrir();
    situar(m, TipoDeHistoria.elInvicto, 1);
    final Fighter yo = m.currentFighter, el = rivalDe(m, 3);
    int paran = 0;
    for (int i = 0; i < 60; i++) {
      final e = FightEngine()..lesionB = LesionDePelea(ZonaLesionPelea.rodilla, 1);
      el.resetFightStatus();
      el.currentStamina = 50;
      final String dice = e.pedirQueLoParen(yo, el);
      expect(e.anteLaLesion, 2);
      if (e.isFinished) {
        paran++;
        expect(e.wonBy(yo), isTrue);
        expect(dice, contains('ganas'));
      } else {
        expect(el.currentStamina, greaterThan(50), reason: 'le has dado aire');
      }
    }
    expect(paran, inInclusiveRange(15, 50), reason: 'unas veces lo paran y otras no');
    final int fans = yo.socialMediaFollowers;
    m.trasVerleLesionado(el, aprovechaste: true, gano: true);
    expect(yo.socialMediaFollowers, lessThan(fans));
    expect(m.calorDeRivalidad[el.name], greaterThan(0));
    m.trasVerleLesionado(el, aprovechaste: false, gano: true);
    expect(yo.socialMediaFollowers, greaterThan(fans));
  });

  test('unas decisiones llevan a otras: a quien ayudaste te reta de campeón', () async {
    sembrarAzar(12);
    final m = await abrir();
    situar(m, TipoDeHistoria.elJovenAspira, 1);
    final Fighter chaval = rivalDe(m, 4);
    m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(chaval)], importancia: 4);
    int con = 0;
    for (int i = 0; i < 6; i++) {
      m.historias = Historias();
      m.pendingEvent = null;
      // Otro mes: el archivo no apunta dos veces lo mismo.
      m.year++;
      m.currentFighter.age = 35;
      chaval.age = 23;
      if (m.empezarHistoria(TipoDeHistoria.elJovenAspira) && m.historias.abiertas.single.quien == m.idDe(chaval)) con++;
    }
    expect(con, 6);
  });

  test('campeón sin nadie o leyenda sin cinturón: así te recuerdan', () async {
    sembrarAzar(12);
    Future<String> fin({required bool campeon, required TipoDeHecho t}) async {
      final m = await abrir();
      m.currentFighter
        ..wins = 20
        ..losses = 5
        ..titleWins = campeon ? 1 : 0
        ..socialMediaFollowers = 50000;
      final r = [for (int i = 0; i < 14; i++) m.idDe(rivalDe(m, i))];
      for (final id in r) {
        m.recordar(t, quien: [m.tuId, id], importancia: 4);
      }
      m.retire('Fin', voluntaria: true);
      final c = m.buildCareerSummary();
      expect(c.balance, '${c.veredicto}\n${c.recuerdo}');
      expect(CareerRecord.deResumen(c).veredicto, c.balance);
      for (final l in ['en', 'pt']) {
        expect(traducirA(l, c.recuerdo), isNot(c.recuerdo));
      }
      return c.recuerdo;
    }

    expect(await fin(campeon: true, t: TipoDeHecho.ayuda), contains('te quieren'));
    expect(await fin(campeon: true, t: TipoDeHecho.desplante), contains('se quedó mucha gente'));
    expect(await fin(campeon: false, t: TipoDeHecho.ayuda), contains('se para el entrenamiento'));
    expect(await fin(campeon: false, t: TipoDeHecho.desplante), contains('casi nadie'));
  });
}
