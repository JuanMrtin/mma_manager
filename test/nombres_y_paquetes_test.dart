// Los nombres que se publican y el paquete de la comunidad con los reales. El
// jugador (noviembre de 2026): "cambia los nombres de los peleadores un poco,
// como estaban antes, reconocibles pero que no sean iguales; los reales
// guárdalos para sacarlos como paquete de la comunidad, y con las compañías
// igual, que en el paquete también ponga los nombres reales de las
// compañías". El sistema de paquetes es el de BeStar Football.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/paquetes.dart';
import 'package:mma_manager/paquetes_screen.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';

import 'flutter_test_config.dart';

Paquete _real() => Paquete.leer(File('paquetes/nombres_reales.json').readAsStringSync()).paquete!;

League _liga(String siglas) => availableLeagues.firstWhere((l) => l.acronym == siglas);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // El juego tal como se publica: sin paquetes.
    ServicioPaquetes.instancia.reiniciarParaTest();
    NameOverrides.aplicarALigas();
  });
  tearDown(() async {
    await NameOverrides.borrarTodo();
    ServicioPaquetes.instancia.reiniciarParaTest();
    NameOverrides.aplicarALigas();
    ponerPaqueteDeNombresReales();
  });

  test('la base que se publica no lleva ningún nombre real, y el paquete los tiene todos', () {
    final base = generateDatabase();
    final nombres = base.map((f) => f.name).toList();
    expect(nombres.toSet().length, nombres.length, reason: 'el juego distingue por nombre');
    expect(base.every((f) => f.nombreOriginal == null), isTrue);
    final p = _real();
    final reales = {for (final f in p.peleadores) f.nombre!};
    expect(nombres.where(reales.contains), isEmpty, reason: 'ni un nombre real en el juego');
    expect({for (final f in p.peleadores) f.id}, nombres.toSet(), reason: 'el paquete cubre a todos');
    expect(reales.length, p.peleadores.length, reason: 'sin reales repetidos');
    for (final n in ['Ilia Topuria', 'Islam Makhachev', 'Tom Aspinall', 'Alexander Volkanovski']) {
      expect(nombres, isNot(contains(n)));
      expect(reales, contains(n));
    }
    // Reconocibles, como en abril.
    expect(nombres, containsAll(['Ilia Topurava', 'Islam Makhanov', 'Tom Ashfield']));
  });

  test('las promotoras del juego van retocadas y el paquete trae las reales', () {
    final p = _real();
    expect({for (final l in p.ligas) l.id}, {for (final l in availableLeagues) l.acronym});
    final ufc = p.ligas.firstWhere((l) => l.id == 'UFA');
    expect((ufc.nombre, ufc.siglas), ('Ultimate Fighting Championship', 'UFC'));
    final afl = p.ligas.firstWhere((l) => l.id == 'AFL');
    expect(afl.nombre, 'Ansgar Fighting League');
    final reales = {for (final l in p.ligas) l.nombre};
    expect(availableLeagues.where((l) => reales.contains(l.name)).map((l) => l.name), isEmpty);
    expect(_liga('AFL').name, 'Ansgard Fighting League');
  });

  test('con el paquete: peleadores, apodos, promotoras y siglas reales; al quitarlo vuelve todo', () async {
    final svc = ServicioPaquetes.instancia;
    await svc.instalar(_real());
    expect(svc.informe.peleadores, greaterThan(11000));
    expect(svc.informe.choques, isEmpty);
    final ufa = _liga('UFA');
    expect(ufa.name, 'Ultimate Fighting Championship');
    expect(ufa.siglas, 'UFC');
    expect(ufa.acronym, 'UFA', reason: 'la clave interna no cambia');
    expect(t('ufaForbids'), startsWith('La UFC'));
    expect(NameOverrides.textoVisible('La UFA y la PFC, campeón de la AFL. UFAS no.'),
        'La UFC y la PFL, campeón de la AFL. UFAS no.');
    final base = generateDatabase();
    final topuria = base.firstWhere((f) => f.name == 'Ilia Topuria');
    expect(topuria.nombreOriginal, 'Ilia Topurava');
    expect(topuria.nickname, 'El Matador');
    expect(topuria.apodoOriginal, 'El Torero');

    await svc.quitar(_real().id);
    expect(ufa.name, 'Ultimate Fighting Association');
    expect(ufa.siglas, 'UFA');
    expect(t('ufaForbids'), startsWith('La UFA'));
    NameOverrides.aplicarAPeleadores(base);
    expect((topuria.name, topuria.nickname), ('Ilia Topurava', 'El Torero'));
    expect((topuria.nombreOriginal, topuria.apodoOriginal), (null, null));
  });

  test('lo cambiado con el editor manda sobre el paquete', () async {
    await ServicioPaquetes.instancia.instalar(_real());
    await NameOverrides.poner('Ilia Topurava', 'El Toro');
    final f = generateDatabase().firstWhere((f) => f.nombreOriginal == 'Ilia Topurava');
    expect(f.name, 'El Toro');
  });

  test('el de más abajo manda y uno desactivado no cuenta', () async {
    final svc = ServicioPaquetes.instancia;
    await svc.instalar(const Paquete(id: 'uno', nombre: 'Uno', peleadores: [PaquetePeleador(id: 'Ilia Topurava', nombre: 'Uno Topu')]));
    await svc.instalar(const Paquete(id: 'dos', nombre: 'Dos', peleadores: [PaquetePeleador(id: 'Ilia Topurava', nombre: 'Dos Topu')]));
    expect(NameOverrides.de('Ilia Topurava'), 'Dos Topu');
    await svc.mover('dos', -1);
    expect(NameOverrides.de('Ilia Topurava'), 'Uno Topu');
    await svc.activar('uno', false);
    expect(NameOverrides.de('Ilia Topurava'), 'Dos Topu');
  });

  test('se guardan comprimidos y se vuelven a poner al arrancar', () async {
    await ServicioPaquetes.instancia.instalar(_real());
    final prefs = await SharedPreferences.getInstance();
    final crudo = prefs.getString('mma_manager_paquetes_v1')!;
    expect(crudo, startsWith('gz:'));
    expect(crudo.length, lessThan(400000), reason: 'once mil nombres, comprimidos');
    ServicioPaquetes.instancia.reiniciarParaTest();
    expect(NameOverrides.capa.estaVacia, isTrue);
    await ServicioPaquetes.instancia.cargar();
    expect(ServicioPaquetes.instancia.paquetes.single.paquete.peleadores.length, greaterThan(11000));
    expect(NameOverrides.de('Ilia Topurava'), 'Ilia Topuria');
  });

  test('una partida guardada con el paquete se carga bien sin él', () async {
    final svc = ServicioPaquetes.instancia;
    await svc.instalar(_real());
    final yo = Fighter(
      name: 'Yo', nickname: '', age: 27, weightClass: 'Featherweight (145 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 80,
      injuryProneness: 85, fightIq: 80, charisma: 70,
    );
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = _liga('UFA');
    yo.history.add(FightRecord(
        opponentName: 'Ilia Topuria', result: 'W', method: 'KO', round: 1, leagueName: m.currentLeague!.name));
    m.pedirGuardadoDelMundo();
    await SaveGame.save(m);

    await svc.quitar(_real().id);
    final c = (await SaveGame.load())!;
    // Lo mismo que hace la pantalla de inicio al cargar.
    c.renombrarPeleadores(NameOverrides.aplicarAPeleadores(c.mundo));
    expect(c.delMundo('Ilia Topurava'), isNotNull);
    expect(c.delMundo('Ilia Topuria'), isNull);
    expect(c.delMundo('Ilia Topurava')!.nickname, 'El Torero');
    expect(c.currentFighter.history.single.opponentName, 'Ilia Topurava');
    expect(c.currentFighter.history.single.leagueName, 'Ultimate Fighting Association',
        reason: 'la liga se guarda con su nombre de fábrica y se lee con el que se ve');
  });

  test('un paquete roto no rompe nada y se explica', () {
    expect(Paquete.leer('').ok, isFalse);
    expect(Paquete.leer('{no es json').errores.single, contains('JSON'));
    expect(Paquete.leer('{"format": "bestar-pack", "name": "x"}').errores.single, contains('BeStar MMA'));
    final r = Paquete.leer(jsonEncode({
      'format': 'mma-manager-pack',
      'formatVersion': 1,
      'name': 'Prueba',
      'fighters': [
        {'id': 'Ilia Topurava', 'name': 'El "Toro" | de {Halkidiki}'},
        {'id': 'Nadie Que Exista', 'name': 'Alguien'},
        {'name': 'Sin id'},
      ],
      'leagues': [
        {'id': 'ufa', 'acronym': 'UNA SIGLA LARGUÍSIMA'},
        {'id': 'XYZ', 'name': 'No existe'},
      ],
    }));
    expect(r.ok, isTrue);
    expect(r.paquete!.peleadores.first.nombre, 'El Toro de Halkidiki');
    expect(r.paquete!.ligas.first.siglas!.length, lessThanOrEqualTo(kMaxLargoSiglas));
    expect(r.avisos, isNotEmpty);
    final (capa, inf) = fusionarPaquetes([r.paquete!]);
    expect(capa.peleadores['Ilia Topurava'], 'El Toro de Halkidiki');
    expect(inf.peleadoresDesconocidos, 1);
    expect(inf.ligasDesconocidas, 1);
  });

  test('dos peleadores no pueden acabar con el mismo nombre', () {
    final base = generateDatabase();
    final p = Paquete(id: 'x', nombre: 'x', peleadores: [PaquetePeleador(id: base[0].name, nombre: base[1].name)]);
    final (capa, inf) = fusionarPaquetes([p]);
    expect(capa.peleadores, isEmpty);
    expect(inf.choques, hasLength(1));
  });

  testWidgets('la pantalla: pegar, ver lo que cambia, instalar y quitar', (t) async {
    await t.binding.setSurfaceSize(const Size(400, 900));
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: const PaquetesScreen()));
    expect(find.textContaining('No tienes ningún paquete'), findsOneWidget);
    await t.tap(find.byKey(const Key('botonPegarPaquete')));
    await t.pumpAndSettle();
    const p = Paquete(
      id: 'prueba',
      nombre: 'Prueba',
      autor: 'Comunidad',
      peleadores: [PaquetePeleador(id: 'Ilia Topurava', nombre: 'Ilia Prueba')],
      ligas: [PaqueteLiga(id: 'UFA', siglas: 'UFC')],
    );
    await t.enterText(find.byKey(const Key('campoPaquete')), jsonEncode(p.toJson()));
    await t.tap(find.byKey(const Key('leerPaquete')));
    await t.pumpAndSettle();
    expect(find.text('Cambia 1 peleador, 1 promotora.'), findsOneWidget);
    await t.tap(find.byKey(const Key('instalarPaquete')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('paquete-prueba')), findsOneWidget);
    expect(find.textContaining('Paquete instalado'), findsOneWidget);
    expect(NameOverrides.de('Ilia Topurava'), 'Ilia Prueba');
    expect(_liga('UFA').siglas, 'UFC');

    await t.tap(find.byKey(const Key('activar-prueba')));
    await t.pumpAndSettle();
    expect(_liga('UFA').siglas, 'UFA', reason: 'desactivado no cuenta');

    await t.tap(find.byKey(const Key('quitar-prueba')));
    await t.pumpAndSettle();
    await t.tap(find.text('Quitar'));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('paquete-prueba')), findsNothing);
    expect(ServicioPaquetes.instancia.paquetes, isEmpty);
  });
}
