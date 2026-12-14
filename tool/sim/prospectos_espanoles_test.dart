// Medida, no test (no está en test/): los españoles que pidió el jugador
// (diciembre de 2026) frente al top 15 de la UFA de su peso, y cuántos llegan
// a la UFA y a su top 15 en diez años del mundo. Uso:
// flutter test tool/sim/prospectos_espanoles_test.dart
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

/// Los treinta de la lista del jugador, con su nombre del juego: 2 gran
/// prospecto, 1 buen prospecto, 0 el resto.
const Map<String, int> kProspectosEspanoles = {
  'David Hervás': 2, 'Pepe Torrejón': 2, 'Manuel del Vallejo': 2, 'Oriol Arezki': 0, 'Miguel Navarros': 2,
  'Luis Felipe Pico Garros': 0, 'Antonio Fofirco': 1, 'Diego Esteban': 2, 'Jonathan Garcés': 0,
  'Theo Bashfield': 1, 'Gino van Steijn': 0, 'Zebenzui Ruizo': 0, 'Kevin Perdoso': 0, 'Ignacio Campillo': 0,
  'Diego G. Levantino': 0, 'Ahmed El Idrissy': 0, 'Kevin Corderas': 0, 'Ignacio Capellán': 0, 'Pablo Colgan': 0,
  'Ruben Diao': 0, 'Javier Cabrero': 0, 'Daniel Richardet': 2, 'Enrique Expositos': 0, 'Josep Flores': 0,
  'Borja Garcés': 0, 'David Moraes': 0, 'Diego Visanzaya': 0, 'Dario Monroe': 0, 'Oscar Marques': 0,
  'Gabriel Gomar': 0,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('los españoles del jugador', () {
    final base = generateDatabase(conNombresVisibles: false);
    final Map<String, List<double>> ufa = {};
    for (final f in base) {
      if (ligaDeEtiqueta(f.leagueTag) == 'UFA' && f.rank >= 0 && f.rank <= 15) {
        (ufa[f.weightClass] ??= []).add(nivelDe(f));
      }
    }
    String ref(String peso) {
      final l = (ufa[peso] ?? [])..sort();
      if (l.isEmpty) return '-';
      return 'UFA top15 ${l.first.toStringAsFixed(1)}-${l.last.toStringAsFixed(1)}';
    }
    for (final n in kProspectosEspanoles.keys) {
      final f = base.where((x) => x.name == n).firstOrNull;
      if (f == null) {
        // ignore: avoid_print
        print('FALTA $n');
        continue;
      }
      // ignore: avoid_print
      print('${kProspectosEspanoles[n]} $n ${f.age} ${f.weightClass.split(' ').first} ${f.leagueTag} #${f.rank} '
          '${f.wins}-${f.losses} nivel ${nivelDe(f).toStringAsFixed(1)} techo ${f.potentialCap} tal ${f.talent} | ${ref(f.weightClass)}');
    }
  });

  test('diez años del mundo', () {
    final Map<String, int> ufa = {}, top15 = {};
    final Map<String, List<String>> cuando = {};
    const int partidas = 6;
    for (int p = 0; p < partidas; p++) {
      final yo = Fighter(name: 'Medida', nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
          striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70,
          discipline: 70, injuryProneness: 70, fightIq: 70, charisma: 70);
      final m = Manager(name: 'P', currentFighter: yo)..initGlobalFighters(generateDatabase(conNombresVisibles: false));
      final rng = Random(100 + p);
      final Set<String> llego = {}, arriba = {};
      for (int a = 0; a < 8; a++) {
        simularAno(
          mundo: m.mundo, objetivos: m.objetivosActivos, intocables: const {}, yaRegistradosFuera: const {},
          rng: rng, nivelesBase: m.nivelesMundo, ano: 2026 + a,
        );
        for (final n in kProspectosEspanoles.keys) {
          final f = m.mundo.where((x) => x.name == n).firstOrNull;
          if (f == null || ligaDeEtiqueta(f.leagueTag) != 'UFA') continue;
          if (llego.add(n)) (cuando[n] ??= []).add('a${a + 1}');
          if (f.rank >= 0 && f.rank <= 15 && arriba.add(n)) (cuando[n] ??= []).add('#${f.rank}a${a + 1}');
        }
      }
      for (final n in llego) {
        ufa[n] = (ufa[n] ?? 0) + 1;
      }
      for (final n in arriba) {
        top15[n] = (top15[n] ?? 0) + 1;
      }
    }
    for (final n in kProspectosEspanoles.keys) {
      if ((kProspectosEspanoles[n] ?? 0) == 0 && (ufa[n] ?? 0) == 0) continue;
      // ignore: avoid_print
      print('${kProspectosEspanoles[n]} $n: UFA ${ufa[n] ?? 0}/$partidas, top15 ${top15[n] ?? 0}/$partidas '
          '${cuando[n]?.join(' ') ?? ''}');
    }
  });
}
