// Cada deporte, como en la vida real: qué años hay mundial, dónde, a cuántos
// asaltos, cuánto se tarda en perder un cinturón y lo que cuesta una falta.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/sedes_de_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/tatami.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

OrgDeporte _o(String c) => orgDeDeporte(c)!;

Fighter _f(String n) => Fighter(
    name: n, nickname: '', age: 27, weightClass: 'Lightweight', striking: 70, grappling: 40, submissions: 30, takedownDefense: 50, power: 76, cardio: 90, chin: 78, discipline: 80,
    injuryProneness: 80, fightIq: 70, charisma: 50);

CombateDeTapiz _combate(Deporte d, int i, {double a = 80, double b = 80}) => CombateDeTapiz(disciplina(d), EnElTapiz(1, 'Uno', a), EnElTapiz(2, 'Dos', b), rng: Random(i))..resolver();

void main() {
  test('los mundiales que son cada dos años, cada dos años', () {
    for (final c in ['kr.mundial', 'tk.mundial', 'ba.mundial', 'sd.rios', 'fc.mundial']) {
      expect([for (int a = 2026; a < 2030; a++) _o(c).seCelebraEn(a)], [false, true, false, true], reason: c);
    }
    expect([for (int a = 2026; a < 2030; a++) _o('gr.mundial').seCelebraEn(a)], [true, false, true, false]);
    for (final c in ['jd.mundial', 'lb.mundial', 'sb.mundial', 'jj.mundial', 'ma.mundial']) {
      expect(_o(c).seCelebraEn(2026) && _o(c).seCelebraEn(2027), isTrue, reason: c);
    }
  });

  test('las sedes: las que ya están dadas, y ninguna repetida dos años seguidos', () {
    expect(sedeDelAno(_o('lb.mundial'), 2028, 7, 'España')!.ciudad, 'Los Ángeles');
    expect(sedeDelAno(_o('ba.mundial'), 2032, 7, 'España')!.ciudad, 'Brisbane');
    expect(sedeDelAno(_o('jd.mundial'), 2026, 6, 'España')!.ciudad, 'Bakú');
    expect(sedeDelAno(_o('kr.mundial'), 2028, 11, 'España')?.ciudad, isNot('Los Ángeles'));
    for (final o in kOrgsDeDeporte.where((o) => o.meses.isNotEmpty && !o.deCasa)) {
      for (int a = 2026; a < 2050; a++) {
        final s = sedeDelAno(o, a, o.meses.first, 'España'), t = sedeDelAno(o, a, o.meses.first, 'España');
        expect(s?.ciudad, t?.ciudad);
        if (o.continental && s != null) expect(continenteDe(s.pais), 'Europa', reason: '${o.clave} $a');
      }
    }
    // Las dos luchas, en la misma ciudad.
    for (int a = 2026; a < 2040; a++) {
      expect(sedeDelAno(_o('lb.mundial'), a, 9, 'Japón')!.ciudad, sedeDelAno(_o('gc.mundial'), a, 9, 'Japón')!.ciudad);
    }
  });

  test('los asaltos: el boxeo sube con lo que hay en juego', () {
    expect(_o('bx.barrio').asaltos(), 4);
    expect(_o('bx.nacional').asaltos(titulo: true), 10);
    expect(_o('bx.continental').asaltos(titulo: true), 12);
    expect(_o('bx.consejo').asaltos(titulo: true), 12);
    expect((_o('kb.vertigo').asaltos(), _o('kb.vertigo').asaltos(titulo: true)), (3, 5));
    expect((_o('mt.loto').asaltos(), _o('mt.loto').asaltos(titulo: true), _o('mt.rio').asaltos()), (3, 5, 5));
  });

  test('el plazo para defender: nueve meses, seis en el europeo y un año en el más antiguo', () {
    expect((_o('bx.federacion').plazoDeDefensa, _o('bx.continental').plazoDeDefensa, _o('bx.consejo').plazoDeDefensa, _o('mt.wbk').plazoDeDefensa), (9, 6, 12, 6));
  });

  test('los pesos sin límite y los que lo tienen', () {
    expect(disciplina(Deporte.libre).nombreDeCategoria(7), '125 kg');
    expect(disciplina(Deporte.greco).nombreDeCategoria(7), '130 kg');
    expect(disciplina(Deporte.judo).nombreDeCategoria(6), '+100 kg');
    for (final d in Deporte.values) {
      final l = [...disciplina(d).kilos]..removeWhere((k) => k == 0);
      expect(l, [...l]..sort(), reason: d.name);
    }
  });

  test('en judo no decide nadie: técnica de oro hasta que uno marque o le echen', () {
    int oro = 0;
    for (int i = 0; i < 400; i++) {
      final c = _combate(Deporte.judo, i);
      if (c.forma == FormaDeGanar.oro) oro++;
      expect(c.forma, isNot(FormaDeGanar.arbitro), reason: '$i');
    }
    expect(oro, greaterThan(5));
  });

  test('en combat jiu-jitsu no hay puntos: o se acaba, o prórroga', () {
    final formas = <FormaDeGanar>{};
    for (int i = 0; i < 300; i++) {
      final c = _combate(Deporte.combateDeSuelo, i);
      expect((c.a.puntos, c.b.puntos), (0, 0));
      formas.add(c.forma);
    }
    expect(formas, containsAll([FormaDeGanar.final_, FormaDeGanar.prorroga]));
    expect(formas, isNot(contains(FormaDeGanar.puntos)));
  });

  test('una falta le da el punto al otro donde lo da, y en judo no', () {
    bool da(Deporte d) => [for (int i = 0; i < 200; i++) ..._combate(d, i).relato].any((l) => l.tipo == TipoDeLance.falta && l.nota.isNotEmpty);
    for (final d in [Deporte.taekwondo, Deporte.sanda, Deporte.sambo, Deporte.jiujitsu, Deporte.universitaria]) {
      expect(da(d), isTrue, reason: d.name);
    }
    expect(da(Deporte.judo), isFalse);
    expect(da(Deporte.karate), isFalse);
  });

  test('el lethwei de siempre: de pie los dos, empate', () {
    int empates = 0, finales = 0;
    for (int i = 0; i < 40; i++) {
      final a = _f('Uno'), b = _f('Dos');
      final e = FightEngine(rng: Random(i))
        ..boxeo = true
        ..kick = true
        ..maxRounds = 5
        ..minutosPropios = 3
        ..guantesPropios = disciplina(Deporte.lethwei).ring!.guantes
        ..sinJueces = true;
      while (!e.isFinished) {
        e.playNextMinute(a, e.decidirTactica(a, b, esLadoA: true), b, e.decidirTactica(b, a, esLadoA: false));
      }
      if (e.isDraw) {
        empates++;
      } else {
        finales++;
        expect(e.winMethod, isNot('DEC'));
      }
    }
    expect(empates, greaterThan(0));
    expect(finales, greaterThan(0));
  });

  test('el mundial del año de Los Juegos son Los Juegos, en julio, y antes no se firma', () {
    SharedPreferences.setMockInitialValues({});
    final m = vidaEn(Deporte.judo, edad: 22, base: 70)..abrirLosDeportes();
    final o = _o('jd.mundial');
    void en(int ano, int mes) => m
      ..year = ano
      ..month = mes
      ..week = 1;
    en(2027, 11);
    expect(m.fechaDentroDe(m.cuantoFaltaPara(o)), (8, 7, 2028));
    expect(m.elProximoSonLosJuegos(o), isTrue);
    expect(m.trabaPara(o), contains('plazas'));
    en(2028, 2);
    expect(m.trabaPara(o), isNull);
    expect(m.sedeDe(o).ciudad, 'Los Ángeles');
    en(2028, 9);
    expect(m.fechaDentroDe(m.cuantoFaltaPara(o)).$3, 2029);
    // El de karate, cada dos: en enero de un año par queda lejos.
    en(2028, 1);
    expect(m.trabaPara(_o('kr.mundial')), contains('2029'));
  });
}
