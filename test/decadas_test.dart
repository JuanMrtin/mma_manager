// Lo que solo se veía jugando décadas (tool/sim/decadas_test.dart): el mundo no
// se encoge cuando cierran ligas, y una promotora que lleva su equipo no se
// queda sin gente.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mercado.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir(String cual) async {
  SharedPreferences.setMockInitialValues(
      (jsonDecode(utf8.decode(gzip.decode(File('test/partidas/v8/$cual.json.gz').readAsBytesSync()))) as Map).cast<String, Object>());
  return (await SaveGame.load())!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  test('cierran ligas: las plazas de debut siguen siendo de debut', () async {
    sembrarAzar(1);
    final m = await _abrir('retirado');
    bool grande(String acr) => availableLeagues.firstWhere((l) => l.acronym == acr).prestige >= kPrestigioLigaDeEntrada;
    int plazas(bool g) => m.objetivosActivos.entries.where((e) => grande(e.key.split('|').first) == g).fold(0, (s, e) => s + e.value);
    final int deEntrada = plazas(false), grandes = plazas(true);
    final conGente = {for (final k in m.objetivosActivos.keys) k.split('|').first};
    final chicas = [for (final a in conGente) if (!grande(a)) a], altas = [for (final a in conGente) if (grande(a) && a != 'UFA') a];
    // Quiebra una de debut, otra se la queda una grande y una grande se la
    // queda una de debut: cada plaza sigue en su escalón.
    m.estadoDeLigas[chicas[0]] = EstadoDeLiga(activa: false);
    m.estadoDeLigas[chicas[1]] = EstadoDeLiga(activa: false, absorbidaPor: altas[0]);
    m.estadoDeLigas[altas[1]] = EstadoDeLiga(activa: false, absorbidaPor: chicas[2]);
    expect(plazas(false), deEntrada);
    expect(plazas(true), grandes);
  });

  // Alguna cierra por deudas, como en la vida real (tres de dieciséis, medido el
  // 23-12-2026): lo que se pide es que casi todas aguanten, no que lo hagan dos
  // semillas concretas.
  test('la promotora que lleva su equipo renueva, ficha y sigue en pie', () async {
    final List<String> cierran = [];
    for (int s = 2; s < 14; s++) {
      sembrarAzar(s);
      final m = await _abrir('retirado')
        ..segundaVida = null
        ..pendingEvent = null
        ..money = 300000;
      m
        ..empezarComoPromotor(pesos: [m.currentFighter.weightClass], plantillaInicial: 8)
        ..contratarEquipo(EquipoDePromotora.matchmaker)
        ..dejarQueOrganiceElEquipo(true);
      final p = m.segundaVida!.promotora!;
      for (int i = 0; i < 48; i++) {
        m.pasarElMes(rng: Random(s * 1000 + i));
        while (m.pendingEvent != null) {
          m.decidir(i % 2);
        }
      }
      if (!p.activa) {
        cierran.add('semilla $s: ${p.fin}');
        continue;
      }
      expect(p.contratos.length, greaterThan(14));
      expect(p.eventos, greaterThan(20));
      expect(p.contratos.length, lessThanOrEqualTo(kPlantillaMaxima));
    }
    expect(cierran.length, lessThanOrEqualTo(4), reason: cierran.join('\n'));
  });
}
