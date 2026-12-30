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
    m.currentFighter.wins = kCombatesConCartel;
    expect(m.cartelDeFueraPara(null).puntos, 0);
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
