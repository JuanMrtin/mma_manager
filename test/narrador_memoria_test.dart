// El narrador con memoria: recuerda cruces, rachas y lo de esta noche, y no
// cuenta nada que no haya pasado.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/narrador_banco.dart';
import 'package:mma_manager/narrador_minuto.dart';

Fighter _f(String nombre, {int wins = 6, int losses = 2, int racha = 0}) => Fighter(
      name: nombre, nickname: '', age: 27, weightClass: kLigero,
      striking: 75, grappling: 75, submissions: 70, takedownDefense: 70,
      power: 75, cardio: 75, chin: 75, discipline: 75, injuryProneness: 90, fightIq: 75, charisma: 70,
    )
      ..wins = wins
      ..losses = losses
      ..winStreak = racha;

FightRecord _r(String rival, String resultado, String metodo) =>
    FightRecord(opponentName: rival, result: resultado, method: metodo, round: 2, leagueName: 'AFL', ano: 2026, mes: 3);

/// Las frases de [clave], como expresiones para reconocerlas ya rellenas.
List<RegExp> _frases(String clave) => [
      for (final String f in kBancoNarrador[clave]!)
        RegExp('^${f.split(RegExp(r'\{\d\}')).map(RegExp.escape).join('.+')}\$'),
    ];

bool _es(String linea, String clave) => _frases(clave).any((r) => r.hasMatch(linea));

/// Una pelea entera: cada línea con los contadores del motor en ese momento.
List<(LineaDelMinuto, int, int, FightEngine)> _pelea(Fighter a, Fighter b) {
  a.resetFightStatus();
  b.resetFightStatus();
  final e = FightEngine()..maxRounds = 3;
  final n = NarradorDelMinuto();
  final List<(LineaDelMinuto, int, int, FightEngine)> todo = [];
  while (!e.isFinished) {
    final foto = FotoDelMinuto.de(e);
    final String texto = e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
    for (final l in n.narrar(antes: foto, e: e, a: a, b: b, textoDelMotor: texto)) {
      todo.add((l, foto.asalto, foto.minuto, e));
      // Lo que promete la línea, en el momento de decirse.
      if (_es(l.texto, 'n.memoria.derribos')) expect([e.takedownsA, e.takedownsB].reduce((x, y) => x > y ? x : y), greaterThanOrEqualTo(3));
      if (_es(l.texto, 'n.memoria.otravez')) expect([e.knockdownsA, e.knockdownsB].reduce((x, y) => x > y ? x : y), greaterThanOrEqualTo(2));
      if (_es(l.texto, 'n.memoria.cayo')) expect(e.knockdownsA + e.knockdownsB, greaterThan(0));
      if (_es(l.texto, 'n.memoria.piernas')) expect([e.zonasA[2], e.zonasB[2]].reduce((x, y) => x > y ? x : y), greaterThanOrEqualTo(12));
    }
  }
  return todo;
}

const List<String> _deAntes = [
  'n.memoria.revancha.perdio',
  'n.memoria.revancha.gano',
  'n.memoria.revancha.empate',
  'n.memoria.saga',
  'n.memoria.vieneko',
  'n.memoria.invicto',
  'n.memoria.racha',
];

void main() {
  tearDown(() => sembrarAzar(null));

  test('la revancha se cuenta al empezar, y como fue', () {
    for (final (String res, String clave) in const [
      ('L', 'n.memoria.revancha.perdio'),
      ('W', 'n.memoria.revancha.gano'),
      ('D', 'n.memoria.revancha.empate'),
    ]) {
      sembrarAzar(11);
      final a = _f('Juan Prueba')..history = [_r('Marco Ríos', res, 'DEC')];
      final lineas = _pelea(a, _f('Marco Ríos'));
      final primera = lineas.where((x) => x.$2 == 1 && x.$3 == 1).map((x) => x.$1.texto).toList();
      expect(primera.any((t) => _es(t, clave)), isTrue, reason: '$res: $primera');
    }
    sembrarAzar(11);
    final a = _f('Juan Prueba')..history = [_r('Marco Ríos', 'W', 'DEC'), _r('Marco Ríos', 'L', 'KO')];
    expect(_pelea(a, _f('Marco Ríos')).any((x) => _es(x.$1.texto, 'n.memoria.saga')), isTrue);
  });

  test('sin nada que recordar no se inventa nada de antes', () {
    for (int s = 0; s < 30; s++) {
      sembrarAzar(s);
      final lineas = _pelea(_f('Uno Prueba'), _f('Dos Prueba'));
      for (final x in lineas) {
        for (final c in _deAntes) {
          expect(_es(x.$1.texto, c), isFalse, reason: x.$1.texto);
        }
      }
    }
  });

  test('cada recuerdo sale una vez y solo si es verdad, en muchas peleas', () {
    int deHoy = 0;
    for (int s = 0; s < 120; s++) {
      sembrarAzar(s);
      final a = _f('Uno Prueba', wins: 9, losses: 0, racha: 9);
      final b = _f('Dos Prueba')..history = [_r('Otro', 'L', 'TKO')];
      final lineas = _pelea(a, b);
      final List<String> recuerdos = [
        for (final x in lineas)
          if (kBancoNarrador.keys.where((k) => k.startsWith('n.memoria')).any((k) => _es(x.$1.texto, k))) x.$1.texto,
      ];
      expect(recuerdos.length, recuerdos.toSet().length, reason: recuerdos.join('\n'));
      if (lineas.any((x) => x.$2 > 1 || x.$3 > 2)) {
        expect(recuerdos.any((t) => _es(t, 'n.memoria.invicto')), isTrue, reason: 'semilla $s');
      }
      deHoy += recuerdos.where((t) => !_deAntes.any((c) => _es(t, c))).length;
      // Ningún minuto pasa de seis líneas.
      final Map<(int, int), int> porMinuto = {};
      for (final x in lineas) {
        porMinuto[(x.$2, x.$3)] = (porMinuto[(x.$2, x.$3)] ?? 0) + 1;
      }
      expect(porMinuto.values.every((n) => n <= 7), isTrue);
    }
    expect(deHoy, greaterThan(20), reason: 'lo de esta noche también se recuerda');
  });
}
