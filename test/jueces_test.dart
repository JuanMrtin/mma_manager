// Los jueces y las tarjetas. Las cifras de referencia son las de la UFC: 77%
// unánimes, 20% divididas, 2,5% mayoritarias, empates por debajo del 2%, 10-8 en
// torno al 5% de los asaltos, puntos quitados en el 1,6% de las peleas.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/judges.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/tarjeta_oficial.dart';

Fighter _f(String n, {int s = 72, int disciplina = 65}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: s, grappling: s, submissions: s, takedownDefense: s,
      power: s, cardio: s, chin: s, discipline: disciplina,
      injuryProneness: 70, fightIq: s, charisma: 60,
    );

FightEngine _pelea(Fighter a, Fighter b, {Random? rng, int asaltos = 3}) {
  a.resetFightStatus();
  b.resetFightStatus();
  final e = FightEngine(rng: rng)..maxRounds = asaltos;
  while (!e.isFinished) {
    e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
  }
  return e;
}

FightEngine _hastaDecision({int asaltos = 3}) {
  for (int i = 0; i < 2000; i++) {
    final e = _pelea(_f('Juan Prueba'), _f('Pedro Rival'), rng: Random(i), asaltos: asaltos);
    if (e.seLeenTarjetas) return e;
  }
  throw StateError('ninguna decisión');
}

const LadoAsalto _nada = LadoAsalto(
  dano: 0, golpes: 0, derribos: 0, caidas: 0, sumisiones: 0,
  control: 0, presion: 0, ultimoMinuto: 0, minutos: 0,
);

LadoAsalto _lado({
  double dano = 0,
  int golpes = 0,
  int derribos = 0,
  int caidas = 0,
  int control = 0,
  int presion = 0,
  int minutos = 0,
}) =>
    LadoAsalto(
      dano: dano, golpes: golpes, derribos: derribos, caidas: caidas, sumisiones: 0,
      control: control, presion: presion, ultimoMinuto: 0, minutos: minutos,
    );

void main() {
  group('el orden de las Reglas Unificadas', () {
    const Juez exacto = Juez(nombre: 'Sin Error', perfil: '', error: 0, memoria: 0);
    final rng = Random(1);

    test('la agresividad solo decide si el golpeo y la lucha no los separan', () {
      final igualados = ResumenAsalto(
        numero: 1,
        a: _lado(golpes: 10, presion: 4),
        b: _lado(golpes: 10, presion: 1),
      );
      expect(exacto.puntuar(igualados, rng), (10, 9));

      final conVentaja = ResumenAsalto(
        numero: 1,
        a: _lado(golpes: 10, presion: 5),
        b: _lado(golpes: 16),
      );
      expect(exacto.puntuar(conVentaja, rng), (9, 10),
          reason: 'ir hacia delante sin conectar no gana un asalto');
    });

    test('si no hay nada que los separe, es 10-10', () {
      final vacio = ResumenAsalto(numero: 1, a: _nada, b: _nada);
      expect(exacto.puntuar(vacio, rng), (10, 10));
    });

    test('sin daño no hay 10-8, por mucho que uno controle', () {
      final control = ResumenAsalto(
        numero: 1,
        a: _lado(golpes: 20, derribos: 4, control: 120, presion: 5, minutos: 5),
        b: _nada,
      );
      for (int i = 0; i < 200; i++) {
        expect(exacto.puntuar(control, rng), (10, 9));
      }
    });

    test('daño, dominio y duración obligan al 10-8', () {
      final paliza = ResumenAsalto(
        numero: 1,
        a: _lado(dano: 90, golpes: 40, caidas: 1, presion: 5, minutos: 5),
        b: _lado(golpes: 2),
      );
      for (int i = 0; i < 200; i++) {
        expect(exacto.puntuar(paliza, rng), (10, 8));
      }
    });

    test('un derribo solo no da el 10-8', () {
      final caida = ResumenAsalto(
        numero: 1,
        a: _lado(dano: 24, golpes: 14, caidas: 1, minutos: 2),
        b: _lado(dano: 14, golpes: 12, minutos: 2),
      );
      expect(exacto.puntuar(caida, rng), (10, 9));
    });
  });

  group('cada juez tiene su criterio', () {
    test('la plantilla es distinta y salen tres jueces diferentes', () {
      final nombres = Juez.plantilla.map((j) => j.nombre).toSet();
      expect(nombres.length, Juez.plantilla.length);
      for (int i = 0; i < 50; i++) {
        final tres = Juez.sortear(Random(i));
        expect(tres.map((j) => j.nombre).toSet(), hasLength(3));
      }
    });

    test('el mismo asalto no se ve igual según lo que premie cada uno', () {
      // A golpea, B derriba y controla.
      final asalto = ResumenAsalto(
        numero: 1,
        a: _lado(dano: 14, golpes: 22),
        b: _lado(dano: 8, golpes: 8, derribos: 2, control: 30),
      );
      double paraA(String nombre) {
        final j = Juez.plantilla.firstWhere((x) => x.nombre == nombre);
        final rng = Random(3);
        int a = 0;
        for (int i = 0; i < 4000; i++) {
          final (x, y) = j.puntuar(asalto, rng);
          if (x > y) a++;
        }
        return a / 4000;
      }

      expect(paraA('Rhys Calloway'), greaterThan(paraA('Hana Sato') + 0.15),
          reason: 'el que cuenta golpes y la que valora la lucha discrepan por criterio');
    });

    test('recuerda más el final del asalto el juez que más se fija en él', () {
      const ambos = LadoAsalto(
        dano: 10, golpes: 14, derribos: 0, caidas: 0, sumisiones: 0,
        control: 0, presion: 2, ultimoMinuto: 40, minutos: 2,
      );
      final asalto = ResumenAsalto(
        numero: 1,
        a: _lado(dano: 12, golpes: 15, presion: 3, minutos: 3),
        b: ambos,
      );
      double paraB(double memoria) {
        final j = Juez(nombre: 'x', perfil: '', memoria: memoria);
        final rng = Random(7);
        int b = 0;
        for (int i = 0; i < 4000; i++) {
          final (x, y) = j.puntuar(asalto, rng);
          if (y > x) b++;
        }
        return b / 4000;
      }

      expect(paraB(0.6), greaterThan(paraB(0.1) + 0.1));
    });
  });

  test('las tarjetas salen como las reales', () {
    final base = generateDatabase();
    final porPeso = <String, List<Fighter>>{};
    for (final f in base) {
      porPeso.putIfAbsent('${f.leagueTag}|${f.weightClass}', () => []).add(f);
    }
    final grupos = porPeso.values.where((l) => l.length >= 6).toList();
    final rng = Random(11);

    int decisiones = 0, unanimes = 0, divididas = 0, tablas = 0;
    int notas = 0, de108 = 0;
    for (int i = 0; i < 4000; i++) {
      final g = grupos[rng.nextInt(grupos.length)];
      final a = g[rng.nextInt(g.length)];
      Fighter b = g[rng.nextInt(g.length)];
      while (identical(a, b)) {
        b = g[rng.nextInt(g.length)];
      }
      a.resetFightStatus();
      b.resetFightStatus();
      final e = FightEngine();
      while (!e.isFinished) {
        e.playNextMinute(a, e.decidirTactica(a, b, esLadoA: true), b, e.decidirTactica(b, a, esLadoA: false));
      }
      if (!e.seLeenTarjetas) continue;
      decisiones++;
      if (e.winMethod == 'DRAW') tablas++;
      if (e.detalleFinal == 'Decisión Unánime') unanimes++;
      if (e.detalleFinal == 'Decisión Dividida') divididas++;
      for (int r = 0; r < e.roundScoresA.length; r++) {
        for (int j = 0; j < 3; j++) {
          notas++;
          if ((e.roundScoresA[r][j] - e.roundScoresB[r][j]).abs() >= 2) de108++;
        }
      }
    }
    double pct(int n, int d) => n * 100 / d;
    expect(pct(unanimes, decisiones), inInclusiveRange(70, 84));
    expect(pct(divididas, decisiones), inInclusiveRange(14, 26));
    expect(pct(tablas, decisiones), lessThan(4));
    expect(pct(de108, notas), inInclusiveRange(3, 7.5));
  }, timeout: const Timeout(Duration(minutes: 3)));

  group('faltas', () {
    test('un punto quitado vale en las tres tarjetas', () {
      int vistas = 0;
      for (int i = 0; i < 30000 && vistas < 6; i++) {
        final e = _pelea(_f('A', disciplina: 20), _f('B', disciplina: 20), rng: Random(i));
        for (int r = 0; r < e.asaltos.length; r++) {
          final s = e.asaltos[r];
          if (s.deduccionesA + s.deduccionesB == 0) continue;
          vistas++;
          for (int j = 0; j < 3; j++) {
            expect(e.roundScoresA[r][j], lessThanOrEqualTo(10 - s.deduccionesA));
            expect(e.roundScoresB[r][j], lessThanOrEqualTo(10 - s.deduccionesB));
          }
        }
      }
      expect(vistas, greaterThan(0));
    });

    test('el peleador sin disciplina comete más faltas', () {
      int contar(int disciplina) {
        int n = 0;
        for (int i = 0; i < 1500; i++) {
          n += _pelea(_f('A', disciplina: disciplina), _f('B', disciplina: disciplina), rng: Random(i))
              .faltas
              .length;
        }
        return n;
      }

      expect(contar(25), greaterThan(contar(95) * 1.5));
    });

    test('la descalificación da la pelea al que recibió la falta', () {
      for (int i = 0; i < 40000; i++) {
        final a = _f('A', disciplina: 15);
        final b = _f('B', disciplina: 15);
        final e = _pelea(a, b, rng: Random(i));
        if (e.winMethod != 'DQ') continue;
        final Falta ultima = e.faltas.last;
        expect(ultima.castigo, CastigoFalta.descalificacion);
        expect(e.wonBy(ultima.deA ? b : a), isTrue);
        return;
      }
      fail('ninguna descalificación en la muestra');
    });

    test('una falta sin querer al principio deja la pelea sin resultado', () {
      final a = _f('A');
      final b = _f('B');
      final e = FightEngine(rng: Random(1));
      e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
      if (e.isFinished) return;
      e.pararPorFalta(TipoFalta.dedoEnOjo, a, b, a, b);
      expect(e.winMethod, 'NC');
      expect(e.fightWinner, isNull);
      expect(e.isDraw, isTrue);
      // Aviso del jugador: "pone sin resultado y no dice el motivo; en el
      // historial, NC". Ahora se cuenta qué pasó, a quién y por qué no cuenta.
      expect(e.detalleFinal, 'Sin resultado: dedo en el ojo sin querer de A en el asalto 1');
      expect(e.resumenOficial, e.detalleFinal, reason: 'es lo que guarda el historial');
      expect(e.motivoSinResultado, contains('B no pudo seguir'));
      expect(e.motivoSinResultado, contains('no cuenta ni como victoria ni como derrota'));
    });

    test('tras dos asaltos, la deciden las tarjetas con el asalto a medias', () {
      for (int semilla = 0; semilla < 400; semilla++) {
        final a = _f('A');
        final b = _f('B');
        final e = FightEngine(rng: Random(semilla));
        while (!e.isFinished && e.currentRound < 3) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        }
        if (e.isFinished) continue;
        e.pararPorFalta(TipoFalta.golpeBajo, a, b, a, b);
        expect(e.detalleFinal, anyOf(contains('Técnica'), contains('Técnico')));
        expect(e.roundScoresA, hasLength(3), reason: 'el asalto a medias también se puntúa');
        expect(e.seLeenTarjetas, isTrue);
        return;
      }
      fail('ninguna pelea llegó al tercer asalto');
    });
  });

  group('la prensa', () {
    test('votan los diez medios, y la polémica exige que casi todos discrepen', () {
      final e = _hastaDecision();
      expect(e.prensaA + e.prensaB + e.prensaTablas, FightEngine.medios);

      int polemicas = 0, decisiones = 0;
      for (int i = 0; i < 2500; i++) {
        final d = _pelea(_f('A'), _f('B'), rng: Random(i));
        if (!d.seLeenTarjetas) continue;
        decisiones++;
        if (d.decisionPolemica) polemicas++;
      }
      expect(polemicas * 100 / decisiones, lessThan(9), reason: 'un robo tiene que ser noticia');
      expect(polemicas, greaterThan(0));
    });
  });

  test('el historial guarda la decisión con sus tarjetas', () {
    final e = _hastaDecision();
    expect(e.resumenOficial, startsWith(e.detalleFinal));
    expect(RegExp(r'\d+-\d+').allMatches(e.resumenOficial), hasLength(3));

    final ko = FightEngine()
      ..isFinished = true
      ..winMethod = 'KO';
    expect(ko.resumenOficial, isEmpty);
  });

  group('la lectura', () {
    Widget app(Widget hijo, {bool reducido = false}) => MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: const Size(360, 700), disableAnimations: reducido),
            child: Scaffold(body: hijo),
          ),
        );

    testWidgets('lee una tarjeta tras otra y al final el veredicto', (t) async {
      final e = _hastaDecision();
      final yo = _f('Juan Prueba');
      final rival = _f('Pedro Rival');
      int terminada = 0;
      await t.pumpWidget(app(LecturaDecision(engine: e, yo: yo, rival: rival, alTerminar: () => terminada++)));
      expect(find.text('SALTAR'), findsOneWidget);

      await t.pump(AppMotion.lectura * 4 + const Duration(milliseconds: 50));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('VER LA TARJETA OFICIAL'), findsOneWidget);

      await t.tap(find.text('VER LA TARJETA OFICIAL'));
      expect(terminada, 1);
    });

    testWidgets('cualquier toque salta al veredicto y no se queda el reloj vivo', (t) async {
      final e = _hastaDecision();
      await t.pumpWidget(app(LecturaDecision(engine: e, yo: _f('A'), rival: _f('B'), alTerminar: () {})));
      await t.tap(find.text('SALTAR'));
      await t.pump();
      expect(find.text('VER LA TARJETA OFICIAL'), findsOneWidget);
    });

    testWidgets('con reducir movimiento aparece ya leída', (t) async {
      final e = _hastaDecision();
      await t.pumpWidget(app(
        LecturaDecision(engine: e, yo: _f('A'), rival: _f('B'), alTerminar: () {}),
        reducido: true,
      ));
      expect(find.text('VER LA TARJETA OFICIAL'), findsOneWidget);
    });

    testWidgets('la cartulina de cinco asaltos cabe a 360 de ancho', (t) async {
      t.view.physicalSize = const Size(360, 900);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final e = _hastaDecision(asaltos: 5);
      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: TarjetaOficial(engine: e, yo: _f('Juan Prueba'), rival: _f('Pedro Rival')),
          ),
        ),
      ));
      expect(t.takeException(), isNull);
      expect(find.text('TOT'), findsOneWidget);
      expect(find.text('R5'), findsOneWidget);
    });
  });
}
