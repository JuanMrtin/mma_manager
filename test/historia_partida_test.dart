// La historia dentro de una partida (lib/historia_de_la_partida.dart y
// lib/historia_escenas.dart): lo que se ganó no se pierde ni se duplica, el
// muro te espera, y lo que se decide ocurre.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/eternos.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/historia_escenas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/legado.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/premios.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vitrina.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir([String cual = 'campeon']) async {
  sembrarAzar(5);
  final bytes = File('test/partidas/v8/$cual.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..money = 400000;
  m.asegurarLosTuyos();
  return m;
}

League _ufa() => availableLeagues.firstWhere((l) => l.acronym == 'UFA');

/// Fuiste campeón de la UFA [meses], hace [hace], y lo ganaste a [rival].
Fighter _fuisteCampeon(Manager m, {int hace = 30, int meses = 20, int defensas = 3, bool puesto = false}) {
  final f = m.currentFighter;
  final String k = 'UFA_${f.weightClass}';
  final rival = m.mundo.firstWhere((x) => x.weightClass == f.weightClass && x.name != f.name && x.rank > 5);
  final int d = m.mesDeHoy - hace, h = d + meses;
  m.historiaTitulos[k] = [
    Reinado(nombre: rival.name, desdeAno: (d - 9) ~/ 12, desdeMes: (d - 9) % 12 + 1)
      ..hastaAno = d ~/ 12
      ..hastaMes = d % 12 + 1,
    Reinado(nombre: f.name, desdeAno: d ~/ 12, desdeMes: d % 12 + 1),
  ];
  m.recordar(TipoDeHecho.titulo, quien: [rival], org: 'UFA', peso: f.weightClass, ano: (d - 9) ~/ 12, mes: (d - 9) % 12 + 1);
  m.recordar(TipoDeHecho.titulo, quien: [m.tuId, rival], org: 'UFA', peso: f.weightClass, ano: d ~/ 12, mes: d % 12 + 1);
  f.history.insert(0, FightRecord(opponentName: rival.name, result: 'W', method: 'KO', round: 2, leagueName: _ufa().name, ano: d ~/ 12, mes: d % 12 + 1, porTitulo: true, nota: 9.7, bono: 'Actuación de la noche', evento: 'UFA 300', lugar: 'Madrid, España'));
  if (puesto) {
    m.leagueChampions[k] = LeagueChampion('UFA', f.weightClass, f.name, defenses: defensas, monthWon: d % 12 + 1, yearWon: d ~/ 12);
  } else {
    m.historiaTitulos[k]!.last
      ..hastaAno = h ~/ 12
      ..hastaMes = h % 12 + 1
      ..defensas = defensas;
    m.recordar(TipoDeHecho.tituloVacante, quien: [m.tuId], org: 'UFA', peso: f.weightClass, ano: h ~/ 12, mes: h % 12 + 1, datos: {'df': defensas});
  }
  f.titleWins = max(1, f.titleWins);
  m.ponerAlDiaLaVitrina();
  return rival;
}

Pieza _suCinturon(Manager m) => m.vitrina.pieza(idDelCinturon(org: 'UFA', peso: m.currentFighter.weightClass, de: m.tuId))!;

String _como(Manager m) {
  final f = m.currentFighter;
  return jsonEncode([
    m.money, m.fatigue.round(), f.discipline, f.charisma, f.morale, f.subSkills, f.socialMediaFollowers, m.consecuencias.toJson(), //
    m.laHistoria.toJson(), m.archivo.hechos.length, m.casa.toJson(), m.entrenador?.confianza, m.calorDeRivalidad, m.noticias.length,
  ]);
}

void _pasa(Manager m, int meses, {void Function(RandomEvent e)? decide}) {
  for (int i = 0; i < meses; i++) {
    m.pasarElMes(rng: Random(i));
    final e = m.pendingEvent;
    if (e != null) decide?.call(e);
    m.pendingEvent = null;
    m.historias.abiertas.clear();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  for (final cual in ['peleador', 'campeon', 'entrenador', 'retirado', 'promotor', 'agente']) {
    test('una partida de antes ($cual): entra lo que se sabe y no se repite nada', () async {
      final m = await _abrir(cual);
      m.ponerAlDiaLaVitrina();
      final String una = jsonEncode(m.vitrina.toJson());
      for (int i = 0; i < 4; i++) {
        m.ponerAlDiaLaVitrina();
      }
      expect(jsonEncode(m.vitrina.toJson()), una);
      expect(m.vitrina.todas.map((p) => p.id).toSet().length, m.vitrina.todas.length);
      final int cinturones = {
        for (final e in m.historiaTitulos.entries)
          if (e.value.any((r) => r.nombre == m.currentFighter.name)) e.key,
      }.length;
      expect(m.vitrina.de(m.idDe(m.currentFighter)).where((p) => p.tipo == TipoDePieza.cinturon).length, cinturones);
      m.mesDeLaHistoria();
      await SaveGame.save(m);
      final n = (await SaveGame.load())!;
      expect(jsonEncode(n.laHistoria.toJson()), jsonEncode(m.laHistoria.toJson()));
      for (final x in n.tusMedidas) {
        expect(x.valor, inInclusiveRange(0, 99));
        expect(x.porque, isNotEmpty, reason: '${x.que}');
      }
      n
        ..erasDelMundo
        ..epocas;
    });
  }

  test('el cinturón cuenta su noche, y perderlo no lo borra', () async {
    final m = await _abrir('peleador');
    final rival = _fuisteCampeon(m, puesto: true);
    final p = _suCinturon(m);
    expect((p.puesto, p.defensas, p.ambito), (true, 3, Ambito.mundial));
    expect(p.reinados.single.como.rival, rival.name);
    expect((p.reinados.single.como.evento, p.reinados.single.como.lugar), ('UFA 300', 'Madrid, España'));
    final int legado = m.tusMedidas.firstWhere((x) => x.que == Dimension.legado).valor;
    // Te lo quita otro.
    final k = 'UFA_${m.currentFighter.weightClass}';
    m.currentFighter.history.insert(0, FightRecord(opponentName: rival.name, result: 'L', method: 'KO', round: 1, leagueName: _ufa().name, ano: m.year, mes: m.month, porTitulo: true));
    m.historiaTitulos[k]!.last
      ..hastaAno = m.year
      ..hastaMes = m.month
      ..defensas = 3;
    m.historiaTitulos[k]!.add(Reinado(nombre: rival.name, desdeAno: m.year, desdeMes: m.month));
    m.leagueChampions[k] = LeagueChampion('UFA', m.currentFighter.weightClass, rival.name, monthWon: m.month, yearWon: m.year);
    m.ponerAlDiaLaVitrina();
    expect((p.puesto, p.reinados.single.fin, p.reinados.single.aQuien), (false, FinDelReinado.perdido, rival.name));
    expect(m.tusMedidas.firstWhere((x) => x.que == Dimension.legado).valor, greaterThanOrEqualTo(legado));
  });

  test('volver a donde fuiste campeón no es empezar de cero', () async {
    final m = await _abrir('peleador');
    final int antes = m.creditoDeHistoria(_ufa());
    _fuisteCampeon(m);
    expect(antes, 0);
    expect(m.creditoDeHistoria(_ufa()), greaterThanOrEqualTo(3));
    expect(m.bolsaPorHistoria(_ufa()), greaterThan(1));
    expect(m.tusCasas.map((c) => c.org), contains('UFA'));
  });

  test('retirarte te pone en la lista; te votan, alguien te presenta y hablas', () async {
    final m = await _abrir('peleador');
    _fuisteCampeon(m, hace: 80, meses: 70, defensas: 9);
    m.currentFighter
      ..socialMediaFollowers = 3000000
      ..wins = 28
      ..kos = 15;
    for (int i = 0; i < 6; i++) {
      final otro = m.mundo.where((x) => x.weightClass == m.currentFighter.weightClass && !m.currentFighter.history.any((h) => h.opponentName == x.name)).first;
      m.recordar(TipoDeHecho.titulo, quien: [otro], org: 'PFC', peso: otro.weightClass, ano: m.year - 9 + i, mes: 2);
      m.currentFighter.history.add(FightRecord(opponentName: otro.name, result: 'W', method: 'SUB', round: 2, leagueName: _ufa().name, ano: m.year - 8 + i, mes: 3));
    }
    m.retire('Ya está.', voluntaria: true);
    expect(m.eternos.candidato(m.tuId, 'UFA'), isNotNull);
    expect(m.eternos.candidato(m.tuId, kMuroDelMma), isNotNull);
    expect(m.vitrina.pieza('m|adios|${m.tuId}'), isNotNull);
    final List<String> salieron = [];
    m.empezarComoManager();
    for (int i = 0; i < 150 && !m.eternos.esta(m.tuId, 'UFA'); i++) {
      _pasa(m, 1, decide: (e) {
        if (e.title == 'Alguien tiene que decir tu nombre' || e.title == 'Tres minutos') {
          salieron.add(e.title);
          e.onOptionA(m);
        }
      });
    }
    expect(m.eternos.esta(m.tuId, 'UFA'), isTrue);
    _pasa(m, 1, decide: (e) {
      if (e.title == 'Tres minutos') {
        salieron.add(e.title);
        e.onOptionA(m);
      }
    });
    expect(salieron.toSet(), {'Alguien tiene que decir tu nombre', 'Tres minutos'});
    final e = m.eternos.de(m.tuId).firstWhere((e) => e.org == 'UFA');
    expect((e.presenta.isNotEmpty, e.dijo, e.razones.isNotEmpty), (true, 'gracias', true));
    expect(m.vitrina.pieza('e|UFA|${m.tuId}'), isNotNull);
    expect(m.archivo.de(m.tuId).any((h) => h.tipo == TipoDeHecho.honor), isTrue);
    // Y no entra dos veces.
    m.seVanAlMuro([m.currentFighter]);
    expect(m.eternos.candidato(m.tuId, 'UFA'), isNull);
  });

  test('volver a pelear te saca de la lista', () async {
    final m = await _abrir('peleador');
    _fuisteCampeon(m, defensas: 6);
    m.retire('Ya está.', voluntaria: true);
    expect(m.eternos.candidato(m.tuId, 'UFA'), isNotNull);
    m.volverDeLaRetirada(LeagueOffer(_ufa(), 2, 10000));
    expect(m.eternos.candidato(m.tuId, 'UFA'), isNull);
  });

  test('cada decisión: tres salidas distintas, y ninguna en balde', () async {
    final Set<EscenaDeLaHistoria> vistas = {};
    for (final x in EscenaDeLaHistoria.values) {
      if (x == EscenaDeLaHistoria.quienTePresenta || x == EscenaDeLaHistoria.elDiscurso) continue;
      final Set<String> dicen = {};
      for (int op = 0; op < 3; op++) {
        final m = await _prepara(x);
        final e = m.escenaDeLaHistoria(x, Random(3));
        expect(e, isNotNull, reason: x.name);
        expect(e!.optionC, isNotNull, reason: x.name);
        expect({e.optionA, e.optionB, e.optionC}.length, 3);
        final String antes = _como(m);
        final String dice = switch (op) { 0 => e.onOptionA(m), 1 => e.onOptionB(m), _ => e.onOptionC!(m) };
        dicen.add(dice);
        expect(_como(m), isNot(antes), reason: '${x.name} $op');
        expect(dice.contains('null') || dice.contains(r'${'), isFalse, reason: dice);
        expect(m.escenaDeLaHistoria(x, Random(3)), isNull, reason: '${x.name}: una vez por carrera');
        for (final t in [e.optionA, e.optionB, e.optionC!]) {
          expect(t.length, lessThanOrEqualTo(48), reason: t);
        }
        // Lo dicho se cumple con las piezas.
        if (x == EscenaDeLaHistoria.elMuseo && op != 1) {
          final p = _suCinturon(m);
          expect((p.donde, p.hasta - m.mesDeHoy), (DondeEsta.enElMuseo, op == 0 ? 12 : 6));
          m.isRetired = true;
          if (m.segundaVida == null) m.empezarComoManager();
          _pasa(m, op == 0 ? 13 : 7);
          expect(p.donde, DondeEsta.enCasa, reason: 'vuelve cuando dijeron');
        }
        if (x == EscenaDeLaHistoria.enElGimnasio) expect(_suCinturon(m).donde, op == 0 ? DondeEsta.enElGimnasio : DondeEsta.enCasa);
        if (x == EscenaDeLaHistoria.losGuantesDelRival) expect(m.vitrina.todas.any((p) => p.donde == DondeEsta.regalada), op != 1);
        if (x == EscenaDeLaHistoria.aUnosVotos) expect(m.eresCandidato('UFA'), op != 2);
      }
      expect(dicen.length, 3, reason: x.name);
      vistas.add(x);
    }
    expect(vistas.length, EscenaDeLaHistoria.values.length - 2);
  });

  test('los hallazgos salen de lo que pasó y no se repiten', () async {
    final m = await _abrir('peleador');
    final f = m.currentFighter;
    final rival = m.mundo.firstWhere((x) => x.weightClass == f.weightClass && x.name != f.name);
    f.history.add(FightRecord(opponentName: rival.name, result: 'W', method: 'DEC', round: 3, leagueName: 'X', ano: m.year - 3, mes: 1));
    m.recordar(TipoDeHecho.titulo, quien: [rival], org: 'UFA', peso: rival.weightClass);
    final List<String> l = [];
    for (int i = 0; i < 200; i++) {
      final h = m.buscarHallazgo(Random(i));
      if (h == null) break;
      m.laHistoria.hallazgos.add(h);
      l.add(m.contarHallazgo(h));
    }
    expect(l.toSet().length, l.length);
    expect(l.any((x) => x.contains(rival.name) && x.contains(f.name)), isTrue);
    expect(l.where((x) => x.contains('  ') || x.startsWith(' ')), isEmpty);
  });

  test('entrenas a un campeón: la escuela y la vitrina lo saben', () async {
    final m = await _abrir('entrenador');
    final f = m.currentFighter;
    m.laEscuelaDe(f, 'UFA');
    expect(m.linajes.alumnosDe(m.tuId).single.alumno, m.idDe(f));
    m.laEscuelaDe(f, 'UFA');
    expect(m.linajes.lazos.length, 1);
    expect(m.loQueEnseno(m.tuId), greaterThan(0));
  });
}

/// Cuelga los guantes y desaparece de la jaula.
void _loDeja(Manager m, Fighter f) {
  m.recordarRetirada(f, contigo: true);
  m.mundo.remove(f);
}

Future<Manager> _prepara(EscenaDeLaHistoria x) async {
  final bool entrena = x == EscenaDeLaHistoria.laManeraDeTuMaestro || x == EscenaDeLaHistoria.elAlumnoDeEnfrente;
  final m = await _abrir(entrena ? 'entrenador' : 'peleador');
  if (entrena) {
    final maestro = m.mundo.first, otro = m.mundo[1];
    m.linajes.unir(m.idDe(maestro), m.tuId, m.mesDeHoy - 100, donde: 'La Nave', titulo: 'x');
    final int id = m.idDe(otro);
    m.linajes.unir(m.tuId, id, m.mesDeHoy - 90, donde: 'La Nave', titulo: 'y');
    _loDeja(m, otro);
    m.playerGym ??= PlayerGym(name: 'La Nave');
    return m;
  }
  final bool puesto = x == EscenaDeLaHistoria.elAnterior;
  final rival = _fuisteCampeon(m, puesto: puesto);
  final f = m.currentFighter..socialMediaFollowers = 200000;
  switch (x) {
    case EscenaDeLaHistoria.elColegio:
      m.casa.todos.add(Cercano(clave: 'hijo.prueba', nombre: 'Leo', papel: Papel.hijo, nacio: m.year - 9, oficio: Oficio.values.first, semilla: 3));
    case EscenaDeLaHistoria.elRobo || EscenaDeLaHistoria.laMedalla:
      m.palmares.addAll([PremioGanado(m.year - 1, 'Peleador del año'), PremioGanado(m.year - 2, 'KO del año')]);
    case EscenaDeLaHistoria.losGuantesDelRival:
      rival.age = 36;
    case EscenaDeLaHistoria.elAnterior:
      _loDeja(m, rival);
    case EscenaDeLaHistoria.aUnosVotos:
      m.losEternos.proponer(Candidato(m.tuId, 'UFA', fin: m.year - 3, meritos: const Meritos({Criterio.titulos: 50}), votos: [(m.year - 1, 52)]));
    case EscenaDeLaHistoria.presentarAOtro:
      m.losEternos.elegidos.add(Eterno(m.idDe(rival), 'UFA', m.year, porcentaje: 80));
    case EscenaDeLaHistoria.tuVoto:
      m.losEternos.dentro.add(Eterno(m.tuId, kMuroDelMma, m.year - 2));
      m.eternos
        ..proponer(Candidato(m.idDe(rival), kMuroDelMma, fin: m.year - 4, meritos: const Meritos({Criterio.titulos: 40})))
        ..proponer(Candidato(m.idDe(m.mundo.firstWhere((o) => o != rival && m.archivo.entre(m.tuId, m.idDe(o)).isEmpty)), kMuroDelMma, fin: m.year - 4, meritos: const Meritos({Criterio.titulos: 60})));
    case EscenaDeLaHistoria.elLibro:
      m.recordar(TipoDeHecho.desplante, quien: [rival, m.tuId], importancia: 4);
    case EscenaDeLaHistoria.tuCalle:
      f.age = 35;
    default:
  }
  m.ponerAlDiaLaVitrina();
  return m;
}
