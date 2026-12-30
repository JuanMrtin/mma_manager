// Los más grandes de cada deporte: los datos cuadran, tu carrera te pone donde
// toca y la pantalla se pinta con cada deporte.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/historicos.dart';
import 'package:mma_manager/historicos_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _partida() async {
  sembrarAzar(7);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!;
  m.abrirLosDeportes();
  return m;
}

void main() {
  test('cada lista y cada salón, sin nombres repetidos ni vacíos', () {
    for (final e in kMejoresDeSiempre.entries) {
      final nombres = [for (final y in e.value) y.nombre];
      expect(nombres, isNotEmpty, reason: '${e.key}');
      expect(nombres.toSet().length, nombres.length, reason: '${e.key}');
    }
    for (final e in kSalonesDeVerdad.entries) {
      expect(e.value.miembros.toSet().length, e.value.miembros.length, reason: '${e.key}');
      expect(kMejoresDeSiempre.containsKey(e.key), isTrue, reason: '${e.key} sin ranking');
    }
  });

  test('ningún nombre real dentro del juego', () {
    final filas = File('tool/nombres/historicos.tsv').readAsLinesSync().skip(1).where((l) => l.contains('\t'));
    final reales = {for (final l in filas) l.split('\t').first};
    final dentro = [
      for (final l in kMejoresDeSiempre.values) for (final y in l) y.nombre,
      for (final s in kSalonesDeVerdad.values) ...s.miembros,
    ];
    expect(dentro.where(reales.contains), isEmpty);
  });

  test('el puesto sube con la carrera y arriba cuesta más', () {
    expect(puestoEnLaHistoria(0, 10), isNull);
    expect(puestoEnLaHistoria(kNotaParaLaHistoria - 1, 10), isNull);
    expect(puestoEnLaHistoria(kNotaParaLaHistoria, 10), 11);
    expect(puestoEnLaHistoria(99, 10), 1);
    int antes = 11;
    for (int n = kNotaParaLaHistoria; n <= 99; n++) {
      final int p = puestoEnLaHistoria(n, 10)!;
      expect(p, lessThanOrEqualTo(antes));
      antes = p;
    }
  });

  test('con tres cinturones mundiales y defensas de boxeo entras en la lista', () async {
    final m = await _partida();
    m.losDeportes.fichas.remove(m.idDe(m.currentFighter));
    final antes = notaParaLaHistoria(m, Deporte.boxeo);
    final f = m.fichaDe(Deporte.boxeo);
    for (final org in ['bx.consejo', 'bx.asociacion', 'bx.organizacion']) {
      if (orgDeDeporte(org) != null) f.titulos.add(TituloDeporte(org, 0, m.mesDeHoy - 30, defensas: 4));
    }
    final despues = notaParaLaHistoria(m, Deporte.boxeo);
    expect(despues, greaterThan(antes));
    expect(puestoEnLaHistoria(despues, kMejoresDeSiempre[Deporte.boxeo]!.length), isNotNull);
    expect(m.tuId, m.idDe(m.currentFighter));
  });

  test('los cinturones de boxeo no te meten en la historia de la jaula', () async {
    final m = await _partida();
    m.losDeportes.fichas.remove(m.idDe(m.currentFighter));
    final int antes = notaParaLaHistoria(m, null);
    final f = m.fichaDe(Deporte.boxeo);
    for (final org in ['bx.consejo', 'bx.asociacion']) {
      f.titulos.add(TituloDeporte(org, 0, m.mesDeHoy - 30, defensas: 4));
    }
    expect(notaParaLaHistoria(m, null), antes);
  });

  testWidgets('la pantalla se pinta con cada deporte, sin desbordes, a 360 de ancho', (t) async {
    final m = (await t.runAsync(_partida))!;
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    for (final d in kMejoresDeSiempre.keys) {
      await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: HistoricosScreen(key: ValueKey(d), manager: m, deporte: d)));
      await t.pump(const Duration(milliseconds: 400));
      await t.pump(const Duration(seconds: 1));
      expect(t.takeException(), isNull, reason: '$d');
    }
    expect(find.byKey(const Key('historicos_deporte')), findsOneWidget);
  });
}
