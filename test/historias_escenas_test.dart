// Las escenas de lib/historias_escenas.dart: que cada una nazca de algo real,
// que siga según lo que hiciste y lo que pasó en el mundo, que se cierre, y que
// se lea entera en los tres idiomas.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/random_events.dart' show enDolares;
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show ponerPaqueteDeNombresReales;

const List<TipoDeHistoria> _escenas = [
  TipoDeHistoria.campamento, TipoDeHistoria.malaRacha, TipoDeHistoria.prestamo, TipoDeHistoria.despedida,
  TipoDeHistoria.revancha, TipoDeHistoria.chaval, TipoDeHistoria.trasElKo, TipoDeHistoria.charla,
  TipoDeHistoria.favor, TipoDeHistoria.pacto, //
];

/// Los títulos distintos que tiene cada una, contando el primero.
const Map<TipoDeHistoria, int> _finales = {
  TipoDeHistoria.campamento: 5, TipoDeHistoria.malaRacha: 4, TipoDeHistoria.prestamo: 3, TipoDeHistoria.despedida: 2,
  TipoDeHistoria.revancha: 3, TipoDeHistoria.chaval: 3, TipoDeHistoria.trasElKo: 4, TipoDeHistoria.charla: 2,
  TipoDeHistoria.favor: 3, TipoDeHistoria.pacto: 3, //
};

Future<Manager> _abrir([String nombre = 'peleador']) async {
  final bytes = File('test/partidas/v8/$nombre.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!;
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..pendingEvent = null
    ..fatigue = 10
    ..injuredWeeks = 0
    ..money = 200000
    ..isProfessional = true;
  return m;
}

/// Alguien de tu peso y de tu promotora, que no entrena contigo.
Fighter _rival(Manager m, [int n = 0]) => m
    .getLeagueRanking(m.currentLeague!)
    .where((f) => f.name != m.currentFighter.name && !m.companeros.contains(f.name) && m.delMundo(f.name) != null)
    .map((f) => m.delMundo(f.name)!)
    .elementAt(n);

void _pelea(Fighter f, String r, String contra, Manager m) => f.history.insert(
    0, FightRecord(opponentName: contra, result: r, method: 'DEC', round: 3, leagueName: '', ano: m.year, mes: m.month));

/// Deja la partida como hace falta para que [t] tenga con quién empezar.
Fighter _preparar(Manager m, TipoDeHistoria t, [int n = 0]) {
  final Fighter yo = m.currentFighter;
  final Fighter r = _rival(m, n % 10);
  final Fighter c = m.equipo[n % m.equipo.length];
  switch (t) {
    case TipoDeHistoria.campamento || TipoDeHistoria.chaval || TipoDeHistoria.trasElKo:
      m.recordarPelea(yo, r, resultado: 'W', metodo: 'KO', asalto: 1, titulo: false);
    case TipoDeHistoria.malaRacha:
      _pelea(c, 'L', r.name, m);
      _pelea(c, 'L', r.name, m);
    case TipoDeHistoria.prestamo:
      m.recordar(TipoDeHecho.ayuda, quien: [r, m.tuId], importancia: 3);
      m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, r], importancia: 3);
    case TipoDeHistoria.despedida:
      m.recordarPelea(yo, r, resultado: 'L', metodo: 'SUB', asalto: 2, titulo: false);
      m.recordarRetirada(r);
      m.mundo.remove(r);
    case TipoDeHistoria.revancha:
      m.recordarPelea(yo, r, resultado: 'L', metodo: 'DEC', asalto: 3, titulo: false);
      m.year++;
    case TipoDeHistoria.charla:
      m.recordarPelea(yo, r, resultado: 'W', metodo: 'DEC', asalto: 3, titulo: false);
      m.calentar(r.name, 60);
    case TipoDeHistoria.favor:
      m.scheduledFight = ScheduledFight(r, 1, m.month, m.year + 1, 20000);
      _pelea(c, 'W', r.name, m);
      _pelea(r, 'L', c.name, m);
    case TipoDeHistoria.pacto:
      c
        ..weightClass = yo.weightClass
        ..leagueTag = r.leagueTag;
    default:
      break;
  }
  return r;
}

void _enLosTresIdiomas(Iterable<String> textos) {
  for (final x in textos) {
    for (final linea in x.split('\n')) {
      if (!linea.contains(RegExp('[a-z]{3}'))) continue;
      expect(linea, isNot(contains('null')));
      expect(linea, isNot(contains('Sin consecuencias')));
      for (final l in ['en', 'pt']) {
        setLang(l);
        final String t = traducir(linea);
        setLang('es');
        // «Insistir» y algún «Dar la...» son iguales en portugués.
        if (l == 'en') expect(t, isNot(linea), reason: '$l: $linea');
        expect(t, isNot(matches(RegExp(r'\b(visión de pelea|que no|gimnasio|pelea)\b'))), reason: '$l: $t');
      }
    }
  }
}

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

  for (final t in _escenas) {
    test('${t.name}: empieza, sigue, acaba y se lee entera en los tres idiomas', () async {
      final Set<String> titulos = {};
      for (int s = 0; s < 24; s++) {
        sembrarAzar(s + 1);
        final m = await _abrir();
        final Fighter r = _preparar(m, t, s);
        expect(m.empezarHistoria(t), isTrue, reason: 'hay con quién');
        final Historia h = m.historias.abiertas.single;
        final RandomEvent uno = m.pendingEvent!;
        titulos.add(traducir(uno.title).replaceAll(m.nombreDeId(h.quien), 'X'));
        expect(m.archivo.hecho(h.origen), isNotNull, reason: 'nace de un hecho');
        _enLosTresIdiomas([uno.title, uno.description, uno.optionA, uno.optionB]);
        final int antes = m.archivo.hechos.length;
        _enLosTresIdiomas([m.resolveEvent(optionA: s.isEven)]);
        if (m.historias.abiertas.isEmpty) continue;

        // La segunda etapa, con el mundo de por medio.
        expect(h.etapa, Etapa.sigue);
        expect(h.toca, greaterThan(m.currentAbsWeek));
        m.month++;
        if (m.month > 12) {
          m.month = 1;
          m.year++;
        }
        final Fighter? el = m.persona(h.quien);
        if (el != null) _pelea(el, s % 4 < 2 ? 'W' : 'L', 'Pepe Prueba', m);
        if (t == TipoDeHistoria.favor) {
          m.scheduledFight = null;
          m.recordarPelea(m.currentFighter, r, resultado: s % 4 < 2 ? 'W' : 'L', metodo: 'KO', asalto: 1, titulo: false);
        }
        // Uno de cada ocho lo deja antes de contestar.
        if (s % 8 == 6 && el != null && t != TipoDeHistoria.pacto) {
          m.mundo.remove(el);
          m.archivo.fichas[h.quien] ??= Ficha(el.name);
        }
        m.contarHistoria(h);
        final RandomEvent? dos = m.pendingEvent;
        if (dos != null) {
          titulos.add(dos.title.replaceAll(m.nombreDeId(h.quien), 'X'));
          _enLosTresIdiomas([dos.title, dos.description, dos.optionA, dos.optionB]);
          _enLosTresIdiomas([m.resolveEvent(optionA: s % 8 < 4)]);
        }
        // Alguna tiene una tercera: esperar a la revancha.
        if (m.historias.abiertas.isNotEmpty) {
          m.contarHistoria(h);
          if (m.pendingEvent case final RandomEvent tres) {
            _enLosTresIdiomas([tres.title, tres.description, tres.optionA, tres.optionB]);
            _enLosTresIdiomas([m.resolveEvent(optionA: s.isEven)]);
          }
        }
        expect(m.historias.abiertas, isEmpty, reason: 'acaba');
        expect(m.archivo.hechos.length, greaterThanOrEqualTo(antes));
      }
      expect(titulos.length, greaterThanOrEqualTo(_finales[t]!), reason: 'salen todas las ramas: $titulos');
      // ignore: avoid_print
      print('${t.name}: $titulos');
    });
  }

  test('sin motivo no hay historia', () async {
    final m = await _abrir('retirado');
    m.isRetired = false;
    m.archivo = Archivo();
    m.companeros = [];
    m.calorDeRivalidad.clear();
    for (final t in _escenas) {
      expect(m.empezarHistoria(t), isFalse, reason: t.name);
    }
    expect(m.pendingEvent, isNull);
  });

  test('espera a que pelee, y si no pelea nunca, se cierra sola', () async {
    final m = await _abrir();
    _preparar(m, TipoDeHistoria.malaRacha);
    m.empezarHistoria(TipoDeHistoria.malaRacha);
    m.resolveEvent(optionA: true);
    final Historia h = m.historias.abiertas.single;
    h.toca = m.currentAbsWeek;
    m.contarHistoria(h);
    expect(m.pendingEvent, isNull);
    expect(m.historias.abiertas, [h]);
    expect(h.toca, greaterThan(m.currentAbsWeek));
    m.year++;
    m.contarHistoria(h);
    expect(m.pendingEvent, isNull);
    expect(m.historias.abiertas, isEmpty);
  });

  test('ayudar cambia algo de verdad: llega mejor a la próxima', () async {
    final m = await _abrir();
    _preparar(m, TipoDeHistoria.malaRacha);
    m.empezarHistoria(TipoDeHistoria.malaRacha);
    final Fighter c = m.persona(m.historias.abiertas.single.quien)!;
    final int antes = c.fightIq;
    m.resolveEvent(optionA: true);
    expect(c.fightIq, antes + 2);
    expect(m.relacion(m.idDe(c), m.tuId).afecto, greaterThan(50));
  });

  test('el dinero que prestas sale, y solo vuelve si lo devuelve', () async {
    int devueltos = 0;
    for (int s = 0; s < 12; s++) {
      sembrarAzar(s + 40);
      final m = await _abrir();
      _preparar(m, TipoDeHistoria.prestamo);
      expect(m.empezarHistoria(TipoDeHistoria.prestamo), isTrue);
      final Historia h = m.historias.abiertas.single;
      final int c = h.datos['c']!, antes = m.money;
      expect(m.pendingEvent!.description, contains(enDolares(c)));
      m.resolveEvent(optionA: true);
      expect(m.money, antes - c);
      m.contarHistoria(h);
      final bool paga = h.datos['paga'] == 1;
      if (paga) {
        devueltos++;
        m.resolveEvent(optionA: true);
        expect(m.money, antes);
      } else {
        m.resolveEvent(optionA: false);
        expect(m.money, antes - c);
      }
    }
    expect(devueltos, inInclusiveRange(1, 12));
  });

  test('pedir la revancha deja el nombre encima de la mesa de la promotora', () async {
    bool sale = false;
    for (int s = 0; s < 12 && !sale; s++) {
      final m = await _abrir();
      _preparar(m, TipoDeHistoria.revancha, s); // cada uno contesta según es
      expect(m.empezarHistoria(TipoDeHistoria.revancha), isTrue);
      m.resolveEvent(optionA: true);
      final h = m.historias.abiertas.single;
      m.contarHistoria(h);
      m.resolveEvent(optionA: true);
      sale = m.rivalPedido == m.nombreDeId(h.quien);
    }
    expect(sale, isTrue);
  });

  test('lo empezado se guarda con lo que hiciste, y las de antes se siguen leyendo', () {
    final a = Historias()
      ..empezar(Historia(TipoDeHistoria.prestamo, 7, 3, toca: 90, etapa: Etapa.sigue, datos: {'c': 5000, 'paga': 1}), 40);
    final b = Historias.fromJson(jsonDecode(jsonEncode(a.toJson())));
    expect(b.abiertas.single.datos, {'c': 5000, 'paga': 1});
    expect(b.abiertas.single.etapa, Etapa.sigue);
    expect(b.puedeEmpezar(8, 45, tipo: TipoDeHistoria.prestamo), isFalse, reason: 'el mismo tipo descansa');
    expect(b.puedeEmpezar(8, 45, tipo: TipoDeHistoria.pacto), isTrue);
    expect(Historia.fromRow(['viejoRival', 7, 3, 'contesta', 90])!.datos, isEmpty);
  });

  test('las de tu carrera no salen entrenando a otros', () async {
    final m = await _abrir('entrenador');
    expect(m.entrenando, isTrue);
    for (final t in _escenas.where((t) => t.soloPeleando)) {
      expect(m.empezarHistoria(t), isFalse, reason: t.name);
    }
  });
}
