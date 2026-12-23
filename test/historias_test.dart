// Las historias (lib/historias.dart), los sucesos en espera y el reloj único.
// El caso F de la especificación: un antiguo rival vuelve a aparecer años
// después y el juego recuerda lo que hubo.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/archivo.dart' show TipoDeHecho;
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/relaciones.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show ponerPaqueteDeNombresReales;

Future<Manager> _abrir(String nombre) async {
  final bytes = File('test/partidas/v8/$nombre.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!;
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..pendingEvent = null;
  return m;
}

Fighter _rivalDeAntes(Manager m) =>
    m.currentFighter.history.map((h) => m.delMundo(h.opponentName)).whereType<Fighter>().first;

RandomEvent _ev(String t) => RandomEvent(t, '', 'A', 'B', (m) => 'a', (m) => 'b');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    NameOverrides.ponerCapa(const CapaDeNombres());
    sembrarAzar(1);
  });
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });
  tearDownAll(ponerPaqueteDeNombresReales);

  group('escenario F: el reencuentro', () {
    test('años después, el juego recuerda la pelea y quién la ganó', () async {
      final m = await _abrir('peleador');
      final rival = _rivalDeAntes(m);
      expect(m.quizaUnReencuentro(con: rival.id), isFalse, reason: 'acaban de pelear');
      m.year += 7;
      expect(m.quizaUnReencuentro(con: rival.id), isTrue);
      final ev = m.pendingEvent!;
      expect(ev.title, 'Reencuentro con ${rival.name}');
      final ultima = m.currentFighter.history.firstWhere((h) => h.opponentName == rival.name);
      final anos = (m.year * 12 + m.month - ultima.ano * 12 - ultima.mes) ~/ 12;
      expect(ev.description, contains('Hace $anos años'));
      if (ultima.result != 'D') {
        expect(ev.description, contains(ultima.result == 'W' ? 'le ganaste' : 'te ganó'));
      }
    });

    // Requisito 6.3: también con solo los negocios, sin pelear ni entrenar.
    for (final quien in ['promotor', 'agente']) {
      test('llevando solo tus negocios ($quien), el pasado también vuelve', () async {
        final m = await _abrir(quien);
        final x = m.mundo.firstWhere((x) => x.rank == 3);
        final int id = m.idDe(x);
        m
          ..recordar(TipoDeHecho.juntos, quien: [m.tuId, id], importancia: 3)
          ..recordar(TipoDeHecho.separados, quien: [m.tuId, id], importancia: 3);
        m.year += 7;
        expect(m.entrenando, isFalse);
        expect(m.quizaUnReencuentro(con: id), isTrue);
        expect(m.pendingEvent!.title, 'Un mensaje de ${x.name}');
        m.pendingEvent!.onOptionA(m);
        expect(m.archivo.hechos.any((h) => h.tipo == TipoDeHecho.reencuentro && h.quien.contains(id)), isTrue);
      });
    }

    test('cada decisión lleva a un final distinto, enlazado con la pelea que lo empezó todo', () async {
      final finales = <String>{};
      for (int semilla = 1; semilla <= 24; semilla++) {
        sembrarAzar(semilla);
        final m = await _abrir('peleador');
        final rival = _rivalDeAntes(m);
        m.year += 7;
        final int origen = m.vuestraHistoria(rival).last.id;
        expect(m.quizaUnReencuentro(con: rival.id), isTrue);
        m.resolveEvent(optionA: semilla.isEven);
        final h = m.historias.abiertas.single;
        expect(h.etapa, isNot(Etapa.encuentro));
        expect(h.toca, greaterThan(m.currentAbsWeek + 5), reason: 'la respuesta tarda');
        m.week = 1;
        m.month = 1;
        m.year++;
        // Hasta que conteste.
        for (int i = 0; i < 30 && m.historias.abiertas.isNotEmpty; i++) {
          if (m.pendingEvent != null) {
            m.resolveEvent(optionA: semilla % 4 < 2);
            continue;
          }
          m.scheduledFight = null;
          m.currentOffer = null;
          m.advanceWeek();
        }
        expect(m.historias.abiertas, isEmpty);
        final ultimo = m.vuestraHistoria(rival).last;
        finales.add('${ultimo.tipo.name}|${ultimo.quien.first == m.tuId}');
        expect(m.archivo.porQue(ultimo).map((x) => x.id), contains(origen));
      }
      expect(finales.length, greaterThanOrEqualTo(4), reason: '$finales');
    });

    test('con quien trabajó contigo también', () async {
      final m = await _abrir('peleador');
      m.mirarTuGente();
      m.currentStaff = availableStaff[1];
      m.mirarTuGente();
      m.year++;
      m.currentStaff = availableStaff.first;
      m.mirarTuGente();
      final int id = m.personas.delCatalogo(availableStaff[1].clave);
      expect(m.quizaUnReencuentro(con: id), isFalse);
      m.year += 3;
      expect(m.quizaUnReencuentro(con: id), isTrue);
      expect(m.pendingEvent!.title, 'Un mensaje de Coach Mendoza');
      expect(m.pendingEvent!.description, contains('3 años'));
    });

    test('no se repite con la misma persona, y con las relaciones apagadas no sale', () async {
      final m = await _abrir('peleador');
      final rival = _rivalDeAntes(m);
      m.year += 7;
      expect(m.quizaUnReencuentro(con: rival.id), isTrue);
      m
        ..pendingEvent = null
        ..historias.abiertas.clear();
      m.year += 4;
      expect(m.quizaUnReencuentro(con: rival.id), isFalse, reason: 'enfriamiento de cinco años');
      final r = m.opciones.realismo;
      r.cambiar(Sistema.relaciones, r.ajuste(Sistema.relaciones).copia(activo: false), ano: m.year, mes: m.month);
      m.year += 10;
      m.currentFighter.age = 25;
      for (int i = 0; i < 60; i++) {
        m
          ..pendingEvent = null
          ..currentFighter.age = 25;
        m.advanceWeek();
      }
      expect(m.historias.abiertas, isEmpty);
    });

    test('cerrar el juego a medias no la pierde', () async {
      var m = await _abrir('peleador');
      final rival = _rivalDeAntes(m);
      m.year += 7;
      m.quizaUnReencuentro(con: rival.id);
      await SaveGame.save(m);
      m = (await SaveGame.load())!;
      expect(m.historias.abiertas.single.quien, rival.id);
      expect(m.historias.abiertas.single.etapa, Etapa.encuentro);
      m.pendingEvent = null;
      m.scheduledFight = null;
      for (int i = 0; i < 12 && m.pendingEvent?.title != 'Reencuentro con ${rival.name}'; i++) {
        m
          ..pendingEvent = null
          ..pesaje = null;
        m.advanceWeek();
      }
      expect(m.pendingEvent?.title, 'Reencuentro con ${rival.name}');
    });

    test('el silencio se cuenta según lo que le hiciste, y se lee en los tres idiomas', () async {
      for (final (bool mano, String boton) in [(true, 'Escribirle otra vez'), (false, 'Pedirle perdón')]) {
        final m = await _abrir('peleador');
        final rival = _rivalDeAntes(m);
        m.year += 7;
        m.quizaUnReencuentro(con: rival.id);
        m.resolveEvent(optionA: mano);
        final h = m.historias.abiertas.single..etapa = Etapa.seEnfria;
        m.contarHistoria(h);
        final ev = m.pendingEvent!;
        expect(ev.optionA, boton);
        for (final l in ['en', 'pt']) {
          setLang(l);
          for (final x in [ev.title, ev.description, ev.optionA, ev.optionB]) {
            expect(traducir(x), isNot(x));
          }
          setLang('es');
        }
      }
    });

    test('con la pelea firmada nadie propone entrenar juntos: espera a después', () async {
      final m = await _abrir('peleador');
      final rival = _rivalDeAntes(m);
      m.year += 7;
      m.quizaUnReencuentro(con: rival.id);
      m.resolveEvent(optionA: true);
      final h = m.historias.abiertas.single..etapa = Etapa.propone;
      m.scheduledFight = ScheduledFight(rival, 1, 6, m.year + 1, 20000);
      m.contarHistoria(h);
      expect(m.pendingEvent, isNull);
      expect(m.historias.abiertas, [h]);
      expect(h.toca, greaterThan(m.currentAbsWeek + m.weeksUntilFight()));
      m.scheduledFight = null;
      m.contarHistoria(h);
      expect(m.pendingEvent!.title, '${rival.name} te llama');
    });

    test('si peleáis antes de que conteste, la jaula lo cierra', () async {
      final m = await _abrir('peleador');
      final rival = _rivalDeAntes(m);
      m.year += 7;
      m.quizaUnReencuentro(con: rival.id);
      m.resolveEvent(optionA: false);
      final h = m.historias.abiertas.single..etapa = Etapa.contesta;
      m.recordarPelea(m.currentFighter, rival, resultado: 'W', metodo: 'KO', asalto: 1, titulo: false);
      m.contarHistoria(h);
      expect(m.pendingEvent, isNull);
      expect(m.historias.abiertas, isEmpty);
    });

    test('se lee entero en inglés y en portugués', () async {
      for (int semilla = 1; semilla <= 8; semilla++) {
        sembrarAzar(semilla);
        final m = await _abrir('peleador');
        final rival = _rivalDeAntes(m);
        m.year += 7;
        m.quizaUnReencuentro(con: rival.id);
        final d = m.pendingEvent!.description;
        final lineas = m.lineasDeVuestraHistoria(rival).map((x) => x.$2).toList();
        // Con palabras, no con la clave del motor.
        for (final x in lineas) {
          expect(x, isNot(matches(RegExp(r': (DEC|SUB|DQ)$'))));
        }
        for (final l in ['en', 'pt']) {
          setLang(l);
          final t = traducir(d);
          expect(t, isNot(contains('Hace ')), reason: t);
          expect(t, isNot(contains('Se acerca y no')), reason: t);
          expect(t, contains(rival.name));
          for (final x in lineas) {
            expect(traducir(x), isNot(x));
          }
          setLang('es');
        }
      }
    });
  });

  group('reglas', () {
    test('quien te respeta coge la mano antes que quien te odia', () {
      final p = personalidadBase(4);
      int abre(Relacion r) => [
            for (int i = 0; i < 100; i++)
              if (respuestaDelOtro(tendisteLaMano: true, suya: p, siente: r, dado: i / 100) == Etapa.propone) i,
          ].length;
      expect(abre(const Relacion(afecto: 65, respeto: 75)), greaterThan(abre(const Relacion(afecto: 30, rivalidad: 80)) + 25));
    });

    test('una fila estropeada se ignora', () {
      final h = Historias.fromJson({'abiertas': [['viejoRival', 3, 1, 'encuentro', 9], 4, ['x'], null], 'ultima': {'3': 5, 'a': 1}});
      expect(h.abiertas, hasLength(1));
      expect(h.ultima, {3: 5});
      expect(Historias.fromJson(null).abiertas, isEmpty);
    });
  });

  group('sucesos en espera', () {
    test('uno que llega con otro sin contestar no lo pisa', () async {
      final m = await _abrir('peleador');
      m.pendingEvent = _ev('uno');
      m.pendingEvent = _ev('dos');
      expect(m.pendingEvent!.title, 'uno');
      expect(m.sucesosEnEspera, 1);
      expect(m.resolveEvent(optionA: true), 'a');
      expect(m.pendingEvent, isNull);
      for (int i = 0; i < 6 && m.pendingEvent == null; i++) {
        m.advanceWeek();
      }
      expect(m.pendingEvent?.title, 'dos');
    });

    test('lo que iba de una pelea que ya no está no sale', () async {
      final m = await _abrir('peleador');
      final rival = _rivalDeAntes(m);
      m.pendingEvent = _ev('uno');
      m.pendingEvent = _ev('dos');
      m.resolveEvent(optionA: true);
      m.scheduledFight = ScheduledFight(rival, 6, 1, m.year + 1, 1000);
      m.advanceWeek();
      expect(m.sucesosEnEspera, 0);
    });
  });

  group('un solo reloj', () {
    test('en los negocios el mundo se mueve como en el gimnasio', () async {
      // Las promotoras se mueven cuando sus cuentas lo piden: puede tardar años.
      sembrarAzar(5);
      addTearDown(() => sembrarAzar(null));
      final m = await _abrir('retirado');
      expect(m.isRetired, isTrue);
      final int videos = m.tubo.videos.isEmpty ? -1 : m.tubo.videos.first.dia;
      final int movimientos = m.movimientosDelMercado.length;
      for (int i = 0; i < 48 || (i < 180 && m.movimientosDelMercado.length <= movimientos); i++) {
        m.pasarElMes();
      }
      expect(m.tubo.videos.first.dia, greaterThan(videos), reason: 'se suben vídeos');
      expect(m.movimientosDelMercado.length, greaterThan(movimientos), reason: 'el mercado se mueve');
      expect(m.month, inInclusiveRange(1, 12));
    });

    test('retirado, tus inversiones rinden y tu casa se paga, sin dejarte a deber', () async {
      final m = await _abrir('retirado');
      m.activeInvestments
        ..clear()
        ..add(Investment('Local', 10000, 200, 6, InvestmentRisk.bajo));
      final int antes = m.money;
      m.pasarElMes();
      expect(m.activeInvestments.isEmpty || m.activeInvestments.single.monthsLeft == 5, isTrue);
      expect(m.money, isNot(antes));
      m.activeInvestments.clear();
      m.patrimonio.casa = 3;
      m.money = 100;
      for (int i = 0; i < 14; i++) {
        m.pasarElMes();
        expect(m.money, greaterThanOrEqualTo(0));
      }
      expect(m.cuentasAnoPasado['Tu casa'] ?? 0, lessThan(0));
    });
  });
}
