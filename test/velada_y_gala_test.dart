// Lo que rodea a la pelea, traído de Draft to Glory: bonos, rueda de prensa, cara
// a cara, historia del cinturón y gala de fin de año.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/premios.dart';
import 'package:mma_manager/rueda_prensa.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/widgets/aviso_movil.dart';
import 'package:mma_manager/widgets/gala_screen.dart';
import 'package:mma_manager/widgets/grafica_evolucion.dart';
import 'package:mma_manager/widgets/rueda_prensa_screen.dart';

const _peso = 'Lightweight (155 lbs)';

Manager _en(String liga, {int rank = 1, int edad = 28}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: edad, weightClass: _peso,
    striking: 84, grappling: 84, submissions: 84, takedownDefense: 84,
    power: 84, cardio: 84, chin: 84, discipline: 80,
    injuryProneness: 80, fightIq: 84, charisma: 70,
  )
    ..rank = rank
    ..wins = 12
    ..losses = 1;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 10000
    ..currentLeague = l
    ..fightsLeftOnContract = 8
    ..contractSize = 8
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

Fighter _rival(Manager m, {int? rango}) {
  final ranking = m.getLeagueRanking(m.currentLeague!);
  return ranking.firstWhere((f) => !identical(f, m.currentFighter) && (rango == null || f.rank == rango));
}

FightSettlement _resolver(
  Manager m,
  Fighter rival, {
  bool gana = true,
  bool empate = false,
  String metodo = 'KO',
  int asalto = 1,
  String detalle = '',
  bool polemica = false,
  String bono = '',
}) =>
    m.resolveProfessionalFight(
      opponent: rival,
      playerWon: gana,
      isDraw: empate,
      winMethod: metodo,
      round: asalto,
      finalPurse: 1000,
      originalContractSize: 8,
      detalle: detalle,
      decisionPolemica: polemica,
      bono: bono,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('a cuántos asaltos', () {
    test('título y combate estelar a cinco, el resto a tres', () {
      final m = _en('UFA', rank: 1);
      final campeon = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 0);
      expect(m.asaltosDe(campeon), 5);
      expect(m.asaltosDe(_rival(m)..rank = 4), 5);
      expect(m.asaltosDe(_rival(m)..rank = 12), 3);

      final abajo = _en('UFA', rank: 10);
      expect(abajo.asaltosDe(_rival(abajo)..rank = 3), 3);

      final afl = _en('AFL', rank: 1);
      expect(afl.asaltosDe(_rival(afl)..rank = 2), 3, reason: 'la liga de entrada no tiene estelares');
      final campeonAfl = afl.getLeagueRanking(afl.currentLeague!).firstWhere((f) => f.rank == 0);
      expect(afl.asaltosDe(campeonAfl), 5, reason: 'su cinturón sí va a cinco');
    });
  });

  group('el historial', () {
    test('guarda cuándo fue, a qué nivel llegabas y si era por el título', () {
      final m = _en('UFA', rank: 1);
      final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 0);
      final int ano = m.year;
      _resolver(m, rival);
      final r = m.currentFighter.history.first;
      expect(r.ano, ano);
      expect(r.media, 84);
      expect(r.porTitulo, isTrue);
    });

    test('una pelea sin resultado no cuenta en el récord ni corta la racha', () {
      final m = _en('UFA', rank: 5);
      final f = m.currentFighter..winStreak = 3;
      final int v = f.wins, d = f.losses, e = f.draws;
      _resolver(m, _rival(m), gana: false, empate: true, metodo: 'NC');
      expect((f.wins, f.losses, f.draws), (v, d, e));
      expect(f.winStreak, 3);
      expect(f.history.first.result, 'NC');
    });

    test('los datos nuevos sobreviven a guardar y cargar', () async {
      final m = _en('UFA', rank: 5);
      _resolver(m, _rival(m), metodo: 'DEC', detalle: 'Decisión Dividida · 29-28, 28-29, 29-28', bono: bonoPelea);
      m.palmares.add(const PremioGanado(2030, 'Peleador del año'));

      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      final r = c.currentFighter.history.first;
      expect(r.detalle, contains('Dividida'));
      expect(r.bono, bonoPelea);
      expect(r.media, 84);
      expect(c.palmares.single.titulo, 'Peleador del año');
    });
  });

  group('bonos de la noche', () {
    test('se cobran según la promotora y quedan en el historial', () {
      final m = _en('UFA', rank: 5);
      final int antes = m.money;
      final ajuste = _resolver(m, _rival(m), bono: bonoActuacion);
      expect(ajuste.dineroBono, 50000);
      expect(m.money, greaterThanOrEqualTo(antes + 51000));
      expect(m.currentFighter.history.first.bono, bonoActuacion);
    });

    test('un final de lujo o una guerra, no cualquier pelea', () {
      Fighter f(String n) => Fighter(
            name: n, nickname: '', age: 27, weightClass: _peso,
            striking: 74, grappling: 74, submissions: 74, takedownDefense: 74,
            power: 74, cardio: 74, chin: 74, discipline: 65,
            injuryProneness: 70, fightIq: 74, charisma: 60,
          );
      int conBono = 0;
      const n = 1500;
      for (int i = 0; i < n; i++) {
        final a = f('A'), b = f('B');
        a.resetFightStatus();
        b.resetFightStatus();
        final e = FightEngine(rng: Random(i));
        while (!e.isFinished) {
          e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
        }
        final String bono = e.bonoDeLaNoche(a);
        if (bono.isNotEmpty) conBono++;
        if (bono == bonoActuacion) {
          expect(e.wonBy(a), isTrue);
          // En el primer asalto, o sobre la bocina del último (huevos.dart).
          expect(e.asaltoFinal == 1 || e.sobreLaBocina, isTrue);
        }
      }
      expect(conBono * 100 / n, inInclusiveRange(1, 25));
    });
  });

  group('rueda de prensa', () {
    test('solo cuando hay algo que contar', () {
      SituacionPrensa? s({
        bool polemica = false,
        bool gano = true,
        bool empate = false,
        bool ganoTitulo = false,
        bool perdioTitulo = false,
        bool esRival = false,
        bool finalizo = false,
        int rangoRival = 12,
      }) =>
          situacionTrasPelea(
            polemica: polemica, gano: gano, empate: empate, ganoTitulo: ganoTitulo,
            perdioTitulo: perdioTitulo, esRival: esRival, finalizo: finalizo, rangoRival: rangoRival,
          );

      expect(s(), isNull);
      expect(s(gano: false), isNull);
      expect(s(finalizo: true), isNull, reason: 'un final contra cualquiera no es noticia');
      expect(s(finalizo: true, rangoRival: 3), SituacionPrensa.granVictoria);
      expect(s(polemica: true), SituacionPrensa.regalo);
      expect(s(polemica: true, gano: false), SituacionPrensa.robo);
      expect(s(ganoTitulo: true), SituacionPrensa.tituloGanado);
      expect(s(perdioTitulo: true, gano: false), SituacionPrensa.tituloPerdido);
      expect(s(esRival: true), SituacionPrensa.rivalidad);
    });

    test('todas las situaciones tienen preguntas con varias respuestas', () {
      final rng = Random(1);
      for (final s in SituacionPrensa.values) {
        final p = preguntaPara(s, rng);
        expect(p.pregunta, isNotEmpty);
        expect(p.respuestas.length, greaterThanOrEqualTo(2));
      }
    });

    test('la respuesta mueve lo que prometía y se publica', () {
      final m = _en('UFA', rank: 5);
      final rival = _rival(m);
      m.pressRating = 50;
      m.currentFighter.morale = 50;
      final int seguidores = m.currentFighter.socialMediaFollowers;
      const r = RespuestaPrensa(
        texto: 'x', titular: '{yo} calienta la pelea con {rival}',
        prensa: -2, moral: 3, seguidores: 10000,
      );
      final titular = m.responderPrensa(r, rival);
      expect(m.pressRating, 48);
      expect(m.currentFighter.morale, 53);
      // Los seguidores se notan en proporción a los que ya tienes
      // (Fighter.gainFollowers): 10.000 es lo que ganaría uno de 150.000.
      final double escala = sqrt(max(seguidores, 300) / 150000).clamp(0.06, 3.0);
      expect(m.currentFighter.socialMediaFollowers, seguidores + (10000 * escala).round());
      expect(titular, 'Juan Prueba calienta la pelea con ${rival.name}');
      expect(m.socialNewsFeed.first, contains(titular));
      expect(m.rivals, contains(rival.name), reason: 'la respuesta encendida deja la rivalidad abierta');
    });

    testWidgets('enseña el coste, y al responder el titular', (t) async {
      RespuestaPrensa? elegida;
      await t.pumpWidget(MaterialApp(
        home: RuedaPrensaScreen(
          pregunta: preguntaPara(SituacionPrensa.robo, Random(1)),
          nombreRival: 'Pedro Rival',
          alResponder: (r) {
            elegida = r;
            return 'Titular de mañana';
          },
        ),
      ));
      expect(find.textContaining('Prensa -2'), findsOneWidget);
      await t.tap(find.textContaining('Quiero la revancha'));
      await t.pump();
      expect(elegida, isNotNull);
      expect(find.text('Titular de mañana'), findsOneWidget);
    });
  });

  group('polémica en las tarjetas', () {
    test('si te roban ganas público y el rival queda pendiente', () {
      final m = _en('UFA', rank: 5);
      final rival = _rival(m);
      m.pressRating = 40;
      final int seguidores = m.currentFighter.socialMediaFollowers;
      _resolver(m, rival, gana: false, metodo: 'DEC', polemica: true);
      expect(m.rivals, contains(rival.name));
      expect(m.currentFighter.socialMediaFollowers, greaterThan(seguidores));
    });
  });

  group('cara a cara', () {
    test('agrupa las peleas por rival y solo con quien hay historia', () {
      final m = _en('UFA', rank: 5);
      final rival = _rival(m);
      _resolver(m, rival, gana: false, metodo: 'DEC');
      _resolver(m, rival, metodo: 'SUB');
      final c = m.carasACara.firstWhere((x) => x.nombre == rival.name);
      expect((c.ganadas, c.perdidas), (1, 1));
      expect(c.peleas.first.method, 'SUB', reason: 'la última va primero');
    });

    test('la revancha llega como oferta, y solo si tiene sentido', () {
      final m = _en('UFA', rank: 5);
      final rival = _rival(m);
      _resolver(m, rival, gana: false, metodo: 'DEC');
      m.scheduledFight = null;
      m.currentOffer = null;
      expect(m.pedirRevancha(rival.name), contains('acepta'));
      expect(m.currentOffer?.opponent.name, rival.name);

      final n = _en('UFA', rank: 5);
      final otro = _rival(n);
      _resolver(n, otro);
      n.scheduledFight = null;
      n.currentOffer = null;
      expect(n.pedirRevancha(otro.name), contains('no hay revancha'));
      expect(n.currentOffer, isNull);
    });
  });

  group('historia del cinturón', () {
    test('cada cambio de campeón abre y cierra un reinado', () {
      final m = _en('UFA', rank: 1);
      final campeon = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 0);
      _resolver(m, campeon);

      final lista = m.historiaDelCinturon('UFA', _peso);
      expect(lista.first.nombre, 'Juan Prueba');
      expect(lista.first.vigente, isTrue);
      expect(lista[1].nombre, campeon.name);
      expect(lista[1].vigente, isFalse);
    });

    test('una partida anterior a la historia arranca con el campeón actual', () {
      final m = _en('UFA', rank: 3);
      final campeon = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 0);
      m.historiaTitulos.clear();
      final lista = m.historiaDelCinturon('UFA', _peso);
      expect(lista.single.nombre, campeon.name);
      expect(lista.single.vigente, isTrue);
    });

    test('sobrevive a guardar y cargar', () async {
      final m = _en('UFA', rank: 1);
      final campeon = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 0);
      _resolver(m, campeon);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.historiaDelCinturon('UFA', _peso).first.nombre, 'Juan Prueba');
    });
  });

  group('la gala', () {
    void acabarElAno(Manager m) {
      m.month = 12;
      m.week = 15;
      m.scheduledFight = null;
      m.injuredWeeks = 0;
      for (int i = 0; i < 3 && m.month == 12; i++) {
        m.advanceWeek();
      }
    }

    FightRecord pelea(int ano, String metodo, {bool titulo = false}) => FightRecord(
          opponentName: 'X', result: 'W', method: metodo, round: 1,
          leagueName: 'UFA', ano: ano, media: 84, porTitulo: titulo,
        );

    test('un gran año en la UFA te lleva a la gala y al palmarés', () {
      final m = _en('UFA', rank: 3);
      final int ano = m.year;
      m.currentFighter.history.insertAll(0, [
        pelea(ano, 'KO', titulo: true),
        pelea(ano, 'KO'),
        pelea(ano, 'SUB'),
        pelea(ano, 'KO'),
      ]);
      acabarElAno(m);

      final gala = m.galaPendiente;
      expect(gala, isNotNull);
      expect(gala!.ano, ano);
      expect(gala.premios.first.titulo, 'Peleador del año');
      expect(gala.premios.first.ganaste, isTrue, reason: 'cuatro finales y un título gana a cualquiera');
      expect(m.palmares.map((p) => p.titulo), contains('Peleador del año'));
      for (final p in gala.premios) {
        expect(p.nominados.where((n) => n.eresTu), hasLength(1));
        expect(p.nominados.map((n) => n.nombre).toSet().length, p.nominados.length);
      }
    });

    test('sin nada que premiar, el año acaba sin interrumpir', () {
      final m = _en('UFA', rank: 12);
      acabarElAno(m);
      expect(m.galaPendiente, isNull);
      expect(m.palmares, isEmpty);
    });

    testWidgets('sobre a sobre hasta el resumen', (t) async {
      const gala = GalaAnual(
        ano: 2030,
        dineroPorPremio: 40000,
        premios: [
          PremioGala(titulo: 'KO del año', lema: 'L', nominados: [
            NominadoPremio(nombre: 'Yo', detalle: 'd', nota: 90, eresTu: true),
            NominadoPremio(nombre: 'Otro', detalle: 'd', nota: 80),
          ]),
        ],
      );
      await t.pumpWidget(const MaterialApp(home: GalaScreen(gala: gala)));
      expect(find.text('GALA 2030'), findsOneWidget);
      await t.tap(find.text('ABRIR EL SOBRE'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('ERES TÚ'), findsOneWidget);
      await t.tap(find.text('VER EL RESUMEN'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.textContaining('Te llevas 1 premio'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 4));
    });
  });

  testWidgets('el aviso del móvil baja, se toca y se va solo', (t) async {
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: SizedBox())));
    final BuildContext ctx = t.element(find.byType(SizedBox).first);
    int abierto = 0;
    mostrarAvisoMovil(ctx, app: 'Prensa', icono: Icons.newspaper, color: Colors.white,
        texto: 'Noticia tuya', alTocar: () => abierto++);
    await t.pump();
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Noticia tuya'), findsOneWidget);
    await t.tap(find.text('Noticia tuya'));
    await t.pump();
    expect(abierto, 1);
    expect(find.text('Noticia tuya'), findsNothing);

    mostrarAvisoMovil(ctx, app: 'Prensa', icono: Icons.newspaper, color: Colors.white,
        texto: 'Otra', alTocar: () {});
    await t.pump();
    expect(find.text('Otra'), findsOneWidget);
    await t.pump(const Duration(seconds: 5));
    expect(find.text('Otra'), findsNothing);
  });

  testWidgets('la gráfica pinta sin fallar con valores iguales', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: GraficaEvolucion(
          valores: [70, 70, 70],
          puntos: [Colors.green, Colors.red, Colors.grey],
          desde: '2026',
          hasta: '2028',
          color: Colors.white,
        ),
      ),
    ));
    expect(t.takeException(), isNull);
  });
}
