// Lo que traes de otro deporte se nota al llegar: un campeón unificado de boxeo
// no debuta en la jaula como un cualquiera, ni al revés.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Una partida sin un combate todavía en la jaula.
Future<Manager> _sinDebutar() async {
  sembrarAzar(7);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..currentLeagueOffer = null
    ..currentLeague = null;
  m.currentFighter
    ..wins = 0
    ..losses = 0
    ..draws = 0
    ..rank = 99
    ..history.clear();
  m.abrirLosDeportes();
  return m;
}

/// Una pelea de la jaula de hace [meses] meses.
FightRecord _pelea(Manager m, String result, String liga, {int meses = 0}) {
  final int cuando = m.mesDeHoy - meses;
  return FightRecord(opponentName: 'Otro', result: result, method: 'KO', round: 1, leagueName: liga, ano: cuando ~/ 12, mes: cuando % 12 + 1);
}

void _titulo(Manager m, String org) {
  final OrgDeporte o = orgDeDeporte(org)!;
  final f = m.fichaDe(o.deporte)
    ..hecho = 70
    ..cima = 70;
  f.titulos.add(TituloDeporte(org, disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass), m.mesDeHoy - 3));
}

void main() {
  test('sin títulos fuera, no hay cartel', () async {
    final m = await _sinDebutar();
    expect(m.cartelDeFueraPara(null).puntos, 0);
    expect(m.cartelDeFueraPara(null).sonado, isFalse);
  });

  test('un campeón unificado de boxeo no llega como un debutante', () async {
    final m = await _sinDebutar();
    _titulo(m, 'bx.consejo');
    _titulo(m, 'bx.asociacion');
    final c = m.cartelDeFueraPara(null);
    expect(c.titulo, 'campeón unificado de boxeo');
    expect(c.sonado, isTrue);
    // No tiene que ganarse un contrato en la Contender.
    expect(m.puedeIrALaContender, isFalse);
    // En la grande le cogen el teléfono.
    expect(m.puertasDeLaJaula.any((p) => p.liga.acronym == 'UFA'), isTrue);
    final League ufa = m.availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    expect(m.meritoParaLiga(ufa).motivos, contains('campeón unificado de boxeo'));
    m.firmarCon(ufa, peleas: 4, bolsa: 60000);
    expect(m.creditoDeLlegada, greaterThanOrEqualTo(4));
    expect(m.socialNewsFeed.any((n) => n.contains('campeón unificado de boxeo')), isTrue);
  });

  test('con su propio récord en la jaula, lo de fuera ya no se anuncia', () async {
    final m = await _sinDebutar();
    _titulo(m, 'bx.consejo');
    expect(m.cartelDeFueraPara(null).sonado, isTrue);
    for (int i = 0; i < kCombatesConCartel; i++) {
      m.currentFighter.history.add(_pelea(m, 'W', 'Regional'));
    }
    expect(m.cartelDeFueraPara(null).puntos, 0);
  });

  test('quien ya peleó en la jaula y vuelve de campeón tampoco es un cualquiera', () async {
    final m = await _sinDebutar();
    // Diez peleas pequeñas de hace años, y después los dos cinturones de boxeo.
    for (int i = 0; i < 10; i++) {
      m.currentFighter.history.add(_pelea(m, 'W', 'Regional', meses: 60 + i));
    }
    m.currentFighter.wins = 10;
    _titulo(m, 'bx.consejo');
    _titulo(m, 'bx.asociacion');
    expect(m.cartelDeFueraPara(null).titulo, 'campeón unificado de boxeo');
  });

  test('todas las combinaciones: lo ganado en una cosa se nota en cualquier otra', () async {
    final m = await _sinDebutar();
    final League ufa = m.availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final List<Deporte?> todo = [null, ...Deporte.values];
    final List<String> fallos = [];
    for (final de in todo) {
      m.losDeportes.fichas.remove(m.idDe(m.currentFighter));
      m.currentFighter.history.clear();
      final String titulo;
      if (de == null) {
        m.currentFighter.history.add(FightRecord(opponentName: 'Otro', result: 'W', method: 'KO', round: 1, leagueName: ufa.name, porTitulo: true));
        titulo = 'campeón de la ${ufa.siglas}';
      } else {
        final mundiales = orgsDe(de).where((o) => o.nivel == NivelDeOrg.mundial).toList();
        if (mundiales.isEmpty) {
          fallos.add('${de.name}: no tiene título mundial');
          continue;
        }
        _titulo(m, mundiales.first.clave);
        titulo = disciplina(de).nombre.toLowerCase();
      }
      for (final a in todo) {
        if (a == de) continue;
        final c = m.cartelDeFueraPara(a);
        if (!c.sonado || !(c.titulo ?? '').contains(titulo)) fallos.add('${de?.name ?? 'jaula'} -> ${a?.name ?? 'jaula'}: ${c.puntos} ${c.titulo}');
      }
    }
    expect(fallos, isEmpty, reason: fallos.join('\n'));
  });

  test('un cinturón de la grande también se nota al pasar al boxeo', () async {
    final m = await _sinDebutar();
    expect(m.tienesCartel(orgDeDeporte('bx.consejo')!), isFalse);
    final League ufa = m.availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    m.currentFighter.history.add(FightRecord(opponentName: 'Otro', result: 'W', method: 'KO', round: 1, leagueName: ufa.name, porTitulo: true));
    expect(m.cartelDeFueraPara(Deporte.boxeo).titulo, 'campeón de la ${ufa.siglas}');
    expect(m.tienesCartel(orgDeDeporte('bx.consejo')!), isTrue);
    // Preguntar no abre una ficha que no existía.
    expect(m.losDeportes.siHay(m.idDe(m.currentFighter), Deporte.boxeo), isNull);
  });
}
