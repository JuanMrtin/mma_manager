// Medida, no test: carreras enteras dedicadas a otro deporte, para ver hasta
// dónde se llega, cuántos noes hay por el camino y lo que se cobra.
// Uso: flutter test tool/sim/deportes_sim_test.dart. ANOS, CARRERAS y DEPORTE
// (el nombre en lib/disciplinas.dart; sin él, uno de cada) por variables de entorno.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/apoyo/mundo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final int anos = int.parse(Platform.environment['ANOS'] ?? '10');
  final int carreras = int.parse(Platform.environment['CARRERAS'] ?? '1');
  final String solo = Platform.environment['DEPORTE'] ?? '';
  test('de lleno en otro deporte', () {
    final out = StringBuffer();
    for (final d in Deporte.values) {
      if (solo.isNotEmpty && d.name != solo) continue;
      for (int s = 0; s < carreras; s++) {
        sembrarAzar(100 + s);
        final Random r = Random(s);
        final yo = Fighter(name: 'Juan Prueba', nickname: '', age: 21, weightClass: kLigero, striking: 66 + r.nextInt(14), grappling: 66 + r.nextInt(14), submissions: 64 + r.nextInt(14),
            takedownDefense: 68, power: 70, cardio: 80, chin: 80, discipline: 80, injuryProneness: 75, fightIq: 72, charisma: 70)
          ..potentialCap = 88;
        final m = Manager(name: 'P', currentFighter: yo)
          ..initGlobalFighters(mundoDe())
          ..money = 40000
          ..isProfessional = true
          ..currentLeague = null;
        m.abrirLosDeportes();
        m.dedicarA(d, 3);
        m.elegirMaestro(d, 1);
        final int fin = m.year + anos;
        final noes = <PorQueNo, int>{};
        final vistos = <int>{};
        int quieto = 0, antes = -1;
        while (m.year < fin && !m.isRetired) {
          quieto = m.currentAbsWeek == antes ? quieto + 1 : 0;
          antes = m.currentAbsWeek;
          // Algo no deja pasar los días: se dice qué.
          if (quieto > 40) {
            out.writeln('PARADO ${d.name}: ${m.month}/${m.year}, faltan ${m.weeksUntilFight()}, pelea ${m.scheduledFight?.deporte}, lesión ${m.injuredWeeks}, fatiga ${m.fatigue}, dinero ${m.money}');
            break;
          }
          m
            ..currentOffer = null
            ..currentLeagueOffer = null
            ..pendingEvent = null
            ..pendingSponsorOffer = null
            ..pendingAgentOffer = null;
          m.historias.abiertas.clear();
          if (m.scheduledFight != null && m.weeksUntilFight() <= 0) {
            m.resolverBoxeo(m.pelearBoxeo(rng: r));
            continue;
          }
          for (final x in m.losDeportes.solicitudes) {
            if (x.estado == EstadoDeSolicitud.rechazada && vistos.add(x.id)) noes[x.porque!] = (noes[x.porque] ?? 0) + 1;
          }
          for (final x in m.losDeportes.abiertas) {
            if (x.estado == EstadoDeSolicitud.prueba) m.hacerLaPrueba(x, rng: r);
            if (x.propuesta != null) {
              if (x.paciencia > 2) m.pedir(x, Pide.dinero, rng: r);
              if (x.propuesta != null && m.trabaParaFirmar(x) == null) m.firmarPropuesta(x);
            }
          }
          if (m.scheduledFight == null && m.losDeportes.abiertas.isEmpty && m.injuredWeeks == 0) {
            final l = orgsDe(d)..sort((a, b) => b.nivel.index.compareTo(a.nivel.index));
            for (final o in l) {
              if (m.trabaPara(o) != null || o.liston > m.nivelEn(d) + 8) continue;
              m.buscarEn(o, Via.tu, rng: r);
              break;
            }
          }
          m.injuredWeeks > 0 ? m.descansarLesionado() : m.fatigue > 45 ? m.restFighter() : m.trainSubSkills([kJab, kDerribo]);
        }
        final f = m.fichaDe(d);
        out.writeln('${d.name.padRight(12)} ${f.record.padRight(8)} hecho ${f.hecho.round()} nivel ${m.nivelEn(d).round()}/${m.techoEn(d).round()} apt ${m.aptitudPara(d).toStringAsFixed(1)} '
            'jaula ${yo.striking}/${yo.grappling} '
            'títulos ${[for (final t in f.titulos) '${orgDeDeporte(t.org)!.nivel.name.substring(0, 3)}${t.torneo ? t.puesto : 'x${t.defensas}'}${t.juegos ? 'J' : ''}'].join(' ')} | '
            'cobrado ${f.combates.fold(0, (a, c) => a + c.cobro)} dinero ${m.money} | noes ${noes.map((k, v) => MapEntry(k.name, v))} | '
            'json tuyo ${jsonEncode(m.losDeportes.toJson()).length ~/ 1024} KB');
      }
    }
    sembrarAzar(null);
    // ignore: avoid_print
    print(out);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
