// La afición (lib/aficion.dart y lib/aficion_de_la_partida.dart): la fidelidad
// va aparte de los seguidores, las peñas viven de lo que pasa en el mundo, los
// rumores no los firma nadie y cada cosa que te piden tiene consecuencias.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/aficion.dart';
import 'package:mma_manager/aficion_de_la_partida.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/creadores.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/negociacion.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/sede.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir() async {
  sembrarAzar(5);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..contrato = Contrato(peleas: 3, bolsa: 10000, bonus: 10000)
    ..injuredWeeks = 0;
  m.currentFighter
    ..rank = 3
    ..socialMediaFollowers = 60000;
  m.laAficion;
  return m;
}

Pena _tuya(Manager m) {
  m.tuAficion.fidelidad = 60;
  m.mesDeLaAficion();
  m.pendingEvent = null;
  return m.penaDe(m.currentFighter)!;
}

void _pasa(Manager m, [int meses = 1]) {
  for (int i = 0; i < meses; i++) {
    m.month++;
    if (m.month > 12) {
      m.month = 1;
      m.year++;
    }
    m.mesDeLaAficion();
    m.pendingEvent = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  test('perder dando la cara hace fieles, y ganar aburriendo no', () {
    const honor = LoQuePaso(Suceso.derrota, nota: 6.3), mal = LoQuePaso(Suceso.derrota, nota: 3, sorpresa: true);
    const sosa = LoQuePaso(Suceso.victoria, nota: 5.6), guerra = LoQuePaso(Suceso.victoria, nota: 8.5, finalizo: true);
    expect(cambioDeFidelidad(honor), greaterThan(cambioDeFidelidad(sosa)));
    expect(cambioDeFidelidad(mal), lessThan(0));
    expect(loQueSiente(Publico.moda, honor), lessThan(-5), reason: 'quien va con el que gana se va igual');
    expect(loQueSiente(Publico.fiel, honor), greaterThan(3));
    expect(loQueSiente(Publico.espectaculo, sosa), lessThan(0));
    expect(loQueSiente(Publico.espectaculo, guerra), greaterThan(5));
    expect(loQueSiente(Publico.gimnasio, const LoQuePaso(Suceso.otroGimnasio)), lessThan(-10));
  });

  test('muchos seguidores y nadie detrás, o pocos y todos: son cosas distintas', () {
    expect(fielesDe(1000000, 12), lessThan(fielesDe(90000, 95)));
    expect(seVanConUnaDerrota(46, conHonor: false), closeTo(0.015, 0.0001), reason: 'con una afición normal, lo de siempre');
    expect(seVanConUnaDerrota(90, conHonor: false), lessThan(0.005));
    expect(pesoEnTaquilla(46), 1);
    expect(pesoParaLasMarcas(46, 52), 1);
    final chico = repartoDe(seguidores: 900, fidelidad: 60, campeon: false, puesto: 99, prestigio: 12, finales: .5, carisma: 60, bronca: 0, legado: 10, prestigioDelGimnasio: 30);
    final grande = repartoDe(seguidores: 4000000, fidelidad: 60, campeon: true, puesto: 0, prestigio: 100, finales: .5, carisma: 60, bronca: 0, legado: 300, prestigioDelGimnasio: 30);
    expect(chico[Publico.tierra], greaterThan(grande[Publico.tierra]!));
    expect(grande[Publico.moda], greaterThan(chico[Publico.moda]! * 3));
    expect(grande.values.fold<double>(0, (a, b) => a + b), closeTo(1, 1e-9));
  });

  test('ser querido no te hace mejor ni te sube en el ranking', () async {
    final m = await _abrir();
    final f = m.currentFighter;
    final antes = (f.rank, f.mediaGeneral, f.potentialCap, f.wins);
    m.tuAficion
      ..fidelidad = 97
      ..opinan.updateAll((_, _) => 96);
    _pasa(m, 14);
    expect((f.rank, f.mediaGeneral, f.potentialCap, f.wins), antes);
  });

  test('se guarda entera', () async {
    final m = await _abrir();
    _tuya(m);
    _pasa(m, 20);
    m.aficion
      ..prometido = true
      ..hechas.add('entradas');
    m.tuAficion.siente(const LoQuePaso(Suceso.cinturon));
    final String antes = jsonEncode(m.aficion.toJson());
    await SaveGame.save(m);
    expect(jsonEncode((await SaveGame.load())!.aficion.toJson()), antes);
  });

  test('las peñas se mueven por lo que pasa en el mundo, no por ti', () async {
    final m = await _abrir();
    final Fighter campeon = m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.rank == 0);
    final Pena? vieja = m.penaDe(campeon);
    if (vieja != null) m.aficion.penas.remove(vieja.id);
    m.aficion.ultimoHecho = m.archivo.hechos.last.id;
    final Fighter otro = m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.rank == 1 && m.penaDe(f) != null);
    final Hecho h = m.recordar(TipoDeHecho.titulo, quien: [campeon, otro], org: 'UFA', importancia: 5, datos: {'m': 'KO', 'a': 1, 'df': 2})!;
    _pasa(m);
    final Pena p = m.penaDe(campeon)!;
    expect(p.nacio, h.id, reason: 'nace por ese cinturón');
    expect(p.con[m.penaDe(otro)!.id], greaterThan(10), reason: 'y las dos se pican');
    expect(m.loQueSeCuenta(h), contains(otro.name));

    m.recordar(TipoDeHecho.retirada, quien: [campeon], importancia: 4);
    m.mundo.remove(campeon);
    _pasa(m, 24);
    expect(p.recuerdo, isTrue);
    expect(m.aficion.penas.containsKey(p.id), isTrue, reason: 'siguen quedando dos años después');
    expect(m.nombreDeLaPena(p), contains(campeon.name.split(' ').last));
  });

  test('una mentira se paga, y decir la verdad no', () async {
    for (final bool verdad in [true, false]) {
      final m = await _abrir();
      _tuya(m);
      m.aficion.rumores
        ..clear()
        ..add(Rumor(TipoDeRumor.teVas, 'tu', a: 'KSV', mes: m.mesDeHoy, hasta: m.mesDeHoy + 2, fuente: 0, respuesta: RespuestaAlRumor.loNiegas));
      final double antes = m.tuAficion.fidelidad;
      if (verdad) m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'KSV');
      _pasa(m, 3);
      final Rumor x = m.aficion.rumores.lastWhere((x) => x.tipo == TipoDeRumor.teVas && x.a == 'KSV');
      expect(x.estado, verdad ? EstadoDelRumor.eraVerdad : EstadoDelRumor.eraMentira);
      expect(m.aficion.aciertos[0], verdad ? (1, 0) : (0, 1));
      expect(m.tuAficion.fidelidad, verdad ? lessThan(antes - 5) : greaterThan(antes - 1));
    }
  });

  test('ningún creador real difunde un rumor', () async {
    final m = await _abrir();
    final Set<String> reales = {for (final c in kCreadores) ...[c.nombreX, c.handleX]};
    int vistos = 0;
    for (int i = 0; i < 90; i++) {
      _pasa(m);
      for (final x in m.aficion.rumores) {
        for (final p in m.socialFeed.where((p) => p.content.contains(m.textoDelRumor(x)))) {
          vistos++;
          expect(reales, isNot(contains(p.author)));
          expect(reales, isNot(contains(p.handle)));
        }
      }
    }
    expect(vistos, greaterThan(5));
    expect(m.aficion.aciertos.values.fold<int>(0, (a, b) => a + b.$1 + b.$2), greaterThan(5));
  });

  test('lo que prometes a la grada, la grada lo espera', () async {
    for (final bool cumple in [true, false]) {
      final m = await _abrir();
      m.aficion.hechas.add('pitan');
      m.currentFighter.history.insert(0, FightRecord(opponentName: 'X', result: 'W', method: 'DEC', round: 3, leagueName: ''));
      m.loQueTePiden(LoQuePiden.pitos, Random(1))!.onOptionA(m);
      expect(m.aficion.prometido, isTrue);
      final double antes = m.tuAficion.fidelidad;
      m.trasPelearParaLosTuyos(rival: 'X', resultado: 'W', nota: cumple ? 8.6 : 5.6, finalizo: cumple, titulo: false);
      expect(m.aficion.prometido, isFalse);
      expect(m.tuAficion.fidelidad, cumple ? greaterThan(antes + 2) : lessThan(antes - 2));
    }
  });

  test('cada opción de lo que te piden cambia algo de verdad', () async {
    for (final q in LoQuePiden.values) {
      for (final op in [0, 1, 2]) {
        final m = await _abrir();
        final Pena p = _tuya(m);
        final Fighter rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 7);
        if (q != LoQuePiden.pancarta) m.scheduledFight = ScheduledFight(rival, 2, m.month, m.year, 20000)..sede = const Sede('Varsovia', 'Polonia', 1);
        m.currentFighter.history.insertAll(0, [
          for (int i = 0; i < 9; i++) FightRecord(opponentName: 'R$i', result: 'W', method: 'DEC', round: 3, leagueName: ''),
        ]);
        m.tiron = 70;
        m.aficion.hechas.add('pitan');
        if (q == LoQuePiden.insultos) m.calorDeRivalidad[rival.name] = 60;
        if (q == LoQuePiden.carta) m.recordar(TipoDeHecho.gimnasio, quien: [m.tuId], importancia: 3, datos: {'que': 'gimnasio.x'});
        if (q == LoQuePiden.leyenda) {
          final Fighter el = m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == m.currentFighter.weightClass && f.rank == 0);
          m.recordar(TipoDeHecho.titulo, quien: [el], org: 'UFA', importancia: 5, datos: {'sin': 1});
          m.recordar(TipoDeHecho.retirada, quien: [el], importancia: 4);
          m.mundo.remove(el);
          _pasa(m);
        }
        final e = m.loQueTePiden(q, Random(3));
        expect(e, isNotNull, reason: '${q.name} tiene que salir en su situación');
        if (op == 2 && e!.onOptionC == null) continue;
        String foto() => jsonEncode([
              m.money, m.fatigue, m.promoterSatisfaction, m.tuAficion.toRow(), m.calorDeRivalidad, p.nombre, m.aficion.penas.length, //
              m.currentFighter.socialMediaFollowers,
            ]);
        final String antes = foto();
        final int dinero = m.money;
        final String dice = switch (op) { 0 => e!.onOptionA(m), 1 => e!.onOptionB(m), _ => e!.onOptionC!(m) };
        expect(foto(), isNot(antes), reason: '${q.name} $op: $dice');
        if (dice.contains('se parten en dos')) expect(m.aficion.penas.values.any((x) => x.deAntes && x.clave == p.clave), isTrue);
        if (dice.contains(r'$')) expect(m.money, isNot(dinero), reason: dice);
        if (dice.contains('Desde hoy son')) expect(dice, contains(m.nombreDeLaPena(p)));
        if (q != LoQuePiden.pitos) expect(m.loQueTePiden(q, Random(3)), q == LoQuePiden.insultos || q == LoQuePiden.carta ? anything : isNull, reason: '${q.name}: una vez');
      }
    }
  });

  test('apagada, todo va como antes', () async {
    final m = await _abrir();
    m.opciones.realismo.poner(Sistema.aficionados, const Ajuste(activo: false));
    final String antes = jsonEncode(m.aficion.toJson());
    _pasa(m, 12);
    m.trasPelearParaLosTuyos(rival: 'X', resultado: 'W', nota: 9, finalizo: true, titulo: true);
    expect(jsonEncode(m.aficion.toJson()), antes);
    expect((m.enLaTaquilla('X'), m.paraLasMarcas, m.seVanSiPierdes), (1.0, 1.0, 0.015));
  });
}
