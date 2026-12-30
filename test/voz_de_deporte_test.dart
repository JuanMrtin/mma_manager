// Cada deporte se cuenta con lo suyo (lib/voz_de_deporte.dart). El jugador, en
// diciembre de 2026: "que en texto no digan cosas que no son de ese deporte ni
// enseñe animaciones que no son de ese deporte (...), que no sean repetitivas".
//
//   DEPORTE=judo flutter test test/voz_de_deporte_test.dart   (imprime un combate)
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/firma.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/narrador_minuto.dart';
import 'package:mma_manager/tatami.dart';
import 'package:mma_manager/voz_de_deporte.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

Fighter _f(String n, {FightingStyle estilo = FightingStyle.kickboxer}) => Fighter(
    name: n, age: 27, weightClass: 'Lightweight', power: 82, striking: 78, chin: 72, cardio: 72, grappling: 60, //
    submissions: 50, takedownDefense: 60, discipline: 60, injuryProneness: 75, fightIq: 70, charisma: 60)
  ..fightingStyle = estilo;

// La calle se cuenta como la jaula: no tiene banco propio.
final _deRing = [for (final d in Deporte.values) if (disciplina(d).ring != null && !disciplina(d).ring!.suelo) d];
final _deTapiz = [for (final d in Deporte.values) if (disciplina(d).tapiz != null) d];

/// Un combate de ring entero, contado como en la pantalla: el motor y el
/// narrador del minuto.
({List<String> lineas, FightEngine e}) _noche(Deporte d, int semilla) {
  final r = disciplina(d).ring ?? kRingDeTorneo[d]!;
  final a = _f('Uno', estilo: FightingStyle.values[semilla % FightingStyle.values.length]), b = _f('Dos');
  final e = FightEngine(rng: Random(semilla))
    ..deporte = d
    ..boxeo = true
    ..kick = r.patadas
    ..maxRounds = 5
    ..minutosPropios = r.minutos
    ..guantesPropios = r.guantes
    ..sinJueces = d == Deporte.lethwei;
  final n = NarradorDelMinuto(Random(semilla));
  final l = <String>[];
  while (!e.isFinished) {
    final foto = FotoDelMinuto.de(e);
    final t = e.playNextMinute(a, Tactic.seekKnockout, b, e.decidirTactica(b, a, esLadoA: false));
    l.addAll([
      for (final x in n.narrar(antes: foto, e: e, a: a, b: b, textoDelMotor: t, boxeo: !r.patadas, kick: r.patadas)) x.texto,
    ]);
  }
  return (lineas: l, e: e);
}

CombateDeTapiz _combate(Deporte d, int semilla) =>
    CombateDeTapiz(disciplina(d), EnElTapiz(1, 'Uno', 74), EnElTapiz(2, 'Dos', 72), rng: Random(semilla))..resolver();

/// Cuántas frases de cada cien se repiten dentro del mismo combate.
double _repetidas(List<List<String>> combates, String que) {
  int todas = 0, repes = 0;
  for (final l in combates) {
    todas += l.length;
    repes += l.length - l.toSet().length;
  }
  final double r = repes * 100 / max(1, todas);
  if (Platform.environment['MEDIR'] == '1') print('$que: ${r.toStringAsFixed(1)} % de ${todas ~/ max(1, combates.length)} líneas'); // ignore: avoid_print
  return r;
}

/// Todas a la vez: así se arreglan de una.
final Set<String> _mal = {};
void _mira(Deporte d, String donde, String f) {
  // El nombre de la falta no es un golpe que valga.
  if (f.startsWith('FALTA:')) return;
  if (ajenaA(d, f) case final String m) _mal.add('${d.name} · $donde · $m: «$f»');
  if (donde != 'banco' && f.contains('{')) _mal.add('${d.name} sin rellenar: «$f»');
}

void _nada() {
  final String todas = _mal.take(60).join('\n');
  _mal.clear();
  expect(todas, isEmpty);
}

void main() {
  final String? uno = Platform.environment['DEPORTE'];
  if (uno != null) {
    test('un combate de $uno', () {
      final d = Deporte.values.byName(uno);
      for (int i = 0; i < 2; i++) {
        // ignore: avoid_print
        print((_deRing.contains(d) ? _noche(d, i).lineas : [for (final l in _combate(d, i).relato) '${l.texto}  [${l.nota}]']).join('\n'));
      }
    });
    return;
  }

  test('cada deporte tiene lo suyo para todo lo que puede pasar', () {
    const tapiz = ['salir', 'pausa', 'plan.atacar', 'plan.esperar', 'plan.guardar', 'inicio', 'tanteo', 'contra', 'cansado', 'esquina', 'grada'];
    const ring = [
      'estudio', 'cabeza', 'combo', 'cuerpo', 'falla', 'cruce', 'paliza', 'final.asalto', 'grada', 'arbitro', 'cae', 'nollega', 'tercera', 'contra', //
      'contrako', 'ko.cruzado', 'ko.gancho', 'ko.uppercut', 'ko.higado', 'esq.respira', 'esq.presion', 'esq.cuidado', 'esq.ajuste',
    ];
    for (final d in _deTapiz) {
      final r = disciplina(d).tapiz!;
      final claves = [
        ...tapiz,
        for (final a in r.acciones) a.que,
        if (r.haySuelo) ...['suelo', 'enpie'],
        if (r.faltas > 0 || r.porFalta.isNotEmpty) ...['falta', 'f1', 'f2'],
        if (r.faltas > 0) 'faltafin',
        if (r.faltasPorAsalto > 0) 'faltasasalto',
        if (r.superioridad > 0) 'superior',
        if (r.porPeriodos) 'asalto' else if (r.periodos > 1) 'descanso',
        if (r.dosDe > 0) 'doses',
        if (r.desempate == Desempate.oro) 'empate',
        if (d == Deporte.judo) 'siguen' else 'decide',
      ];
      for (final c in claves) {
        if (VozDeDeporte.frases(d, c).isEmpty) _mal.add('${d.name} no tiene «$c»');
      }
      expect(VozDeDeporte.frases(d, 'tanteo').length, greaterThanOrEqualTo(6), reason: d.name);
    }
    for (final d in _deRing) {
      final bool pierna = disciplina(d).ring!.patadas;
      for (final c in [...ring, if (pierna) ...['piernas', 'ko.patadaAlta', 'ko.rodilla', 'ko.patadaBaja'], if (d == Deporte.lethwei) 'tiempo']) {
        if (VozDeDeporte.frases(d, c).isEmpty) _mal.add('${d.name} no tiene «$c»');
      }
    }
    _nada();
  });

  test('ninguna frase habla de otro deporte', () {
    for (final d in Deporte.values) {
      final claves = [
        for (final x in ['salir', 'pausa', 'plan.atacar', 'plan.esperar', 'plan.guardar', 'inicio', 'tanteo', 'contra', 'suelo', 'enpie', 'falta', 'faltafin', 'superior', 'asalto', 'descanso', 'cansado', 'esquina', 'grada', 'empate', 'decide', 'estudio', 'cabeza', 'combo', 'cuerpo', 'piernas', 'falla', 'cruce', 'clinch', 'paliza', 'sangre', 'final.asalto', 'arbitro', 'cae', 'nollega', 'tercera', 'contrako', 'esq.respira', 'esq.presion', 'esq.cuidado', 'esq.ajuste']) x, //
        for (final a in ArmaDeFinal.values) 'ko.${a.name}',
        for (final a in disciplina(d).tapiz?.acciones ?? const <Accion>[]) a.que,
      ];
      for (final c in claves) {
        for (final f in VozDeDeporte.frases(d, c)) {
          _mira(d, 'banco', f);
        }
      }
    }
    _nada();
  });

  test('en los combates por texto no sale nada ajeno, y no se repiten', () {
    for (final d in _deTapiz) {
      final l = [for (int i = 0; i < 60; i++) _combate(d, i)];
      for (final c in l) {
        for (final x in c.relato) {
          _mira(d, 'texto', x.texto);
        }
      }
      expect(l.map((c) => c.relato.length).reduce((a, b) => a + b) / l.length, greaterThan(4), reason: '${d.name} se cuenta en nada');
      final double r = _repetidas([for (final c in l) c.lineas], d.name);
      if (r > 12) _mal.add('${d.name} repite el ${r.toStringAsFixed(1)} %');
    }
    _nada();
  });

  test('en el ring no sale nada ajeno, ni la jaula ni las faltas de otro', () {
    for (final d in _deRing) {
      final l = [for (int i = 0; i < 60; i++) _noche(d, i)];
      for (final n in l) {
        for (final x in n.lineas) {
          _mira(d, 'ring', x);
        }
        for (final f in n.e.faltas) {
          expect(FightEngine.kFaltasDeRing[d], contains(f.tipo), reason: d.name);
        }
        if (n.e.armaDelFinal case final ArmaDeFinal a) {
          expect(VozDeDeporte.frases(d, 'ko.${a.name}'), isNotEmpty, reason: '${d.name} no se acaba con ${a.nombre}');
        }
      }
      final double r = _repetidas([for (final n in l) n.lineas], d.name);
      if (r > 25) _mal.add('${d.name} repite el ${r.toStringAsFixed(1)} %');
    }
    _nada();
  });

  test('los torneos de golpeo, en la jaula, hablan solo de lo suyo y de sus armas', () {
    final Map<Deporte, RegExp> noVale = {
      Deporte.boxeoAmateur: RegExp(r'patad|rodillaz|codazo|muslo|espinilla', caseSensitive: false),
      Deporte.fullContact: RegExp(r'rodillaz|codazo|patada baja|muslo|espinilla', caseSensitive: false),
      Deporte.sanda: RegExp(r'rodillaz|codazo', caseSensitive: false),
    };
    int proyecciones = 0;
    for (final d in kRingDeTorneo.keys) {
      final l = [for (int i = 0; i < 80; i++) _noche(d, i)];
      for (final n in l) {
        for (final x in n.lineas) {
          _mira(d, 'ring', x);
          if (noVale[d]?.hasMatch(x) ?? false) _mal.add('${d.name} · ring · arma que no vale: «$x»');
        }
        expect(n.e.jueces.length, d == Deporte.boxeoAmateur ? 5 : 3);
        expect(n.e.judgeScoresA.length, n.e.jueces.length);
        for (final f in n.e.faltas) {
          expect(FightEngine.kFaltasDeRing[d], contains(f.tipo), reason: d.name);
        }
        if (n.e.armaDelFinal case final ArmaDeFinal a) {
          expect(VozDeDeporte(d).tiene('ko.${a.name}'), isTrue, reason: '${d.name} no se acaba con ${a.nombre}');
        }
        if (d == Deporte.sanda) {
          proyecciones += n.e.takedownsA + n.e.takedownsB;
        } else {
          expect(n.e.takedownsA + n.e.takedownsB, 0, reason: d.name);
        }
      }
      final double r = _repetidas([for (final n in l) n.lineas], d.name);
      if (r > 30) _mal.add('${d.name} repite el ${r.toStringAsFixed(1)} %');
    }
    expect(proyecciones, greaterThan(40), reason: 'en sanda casi no se proyecta');
    _nada();
  });

  test('la esquina habla de lo suyo, y nadie va por delante antes de empezar', () {
    for (final c in ConsejoDeEsquina.values) {
      for (int i = 0; i < 30; i++) {
        for (final d in _deRing) {
          for (final aFavor in [null, 1, -1]) {
            expect(ajenaA(d, fraseDelConsejo(c, Random(i), deporte: d, aFavor: aFavor)), isNull);
          }
          expect(fraseDelConsejo(c, Random(i), deporte: d), isNot(matches(RegExp('por delante|por detrás|ganando|ganada'))));
        }
        expect(fraseDelConsejo(c, Random(i)), isNot(contains('por delante')));
      }
    }
  });

  test('los vídeos: 3D solo en la jaula; en el ring, dibujado', () {
    AppPrefs.peleas3d = true;
    addTearDown(() => ResumenAnimado.lugar = LugarDelVideo.jaula);
    ResumenAnimado.lugar = LugarDelVideo.de(null);
    // El 3D, aparcado: ni en la jaula, aunque el móvil lo tuviera elegido.
    expect(ResumenAnimado.en3d, AppPrefs.hay3d);
    expect(AppPrefs.hay3d, isFalse);
    for (final d in _deRing) {
      ResumenAnimado.lugar = LugarDelVideo.de(d);
      expect(ResumenAnimado.lugar.esRing, isTrue, reason: d.name);
      expect(ResumenAnimado.en3d, isFalse, reason: d.name);
    }
  });

  testWidgets('la pantalla de la pelea pone el ring y al salir vuelve la jaula', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
        home: FightScreen(playerFighter: _f('Uno'), opponentFighter: _f('Dos'), boxeo: true, kick: true, deporte: Deporte.lethwei)));
    expect(ResumenAnimado.lugar, LugarDelVideo.ringSinGuantes);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 3));
    expect(ResumenAnimado.lugar, LugarDelVideo.jaula);
  });
}
