// Medida, no test: cada deporte desde cero, jugado solo, para ver hasta dónde se
// llega, de qué se vive y cuándo llama la jaula.
// ANOS, CARRERAS, DEPORTE y EDAD por variables de entorno.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/honores.dart';
import 'package:mma_manager/seleccion.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/apoyo/vida_de_deporte.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final int anos = int.parse(Platform.environment['ANOS'] ?? '14');
  final int carreras = int.parse(Platform.environment['CARRERAS'] ?? '1');
  final String solo = Platform.environment['DEPORTE'] ?? '';
  test('vivir de un deporte', () {
    for (final d in Deporte.values) {
      if (solo.isNotEmpty && !solo.split(',').contains(d.name)) continue;
      for (int s = 0; s < carreras; s++) {
        sembrarAzar(300 + s);
        final m = vidaEn(d, edad: Platform.environment['EDAD'] == null ? edadMinimaEn(d) : int.parse(Platform.environment['EDAD']!));
        final f = m.currentFighter;
        final inicio = m.nivelEn(d).round();
        final j = JuegaSolo(m, s, alSuceso: (e) {
          if (e.title != 'Una llamada de la jaula') return false;
          m.decidir(1);
          return true;
        });
        try {
          j.anos(anos);
        } catch (e) {
          print('${d.name}: $e');
        }
        final x = m.fichaDe(d);
        print('${d.name.padRight(14)} ${x.record.padRight(8)} edad ${f.age} nivel $inicio→${m.nivelEn(d).round()} hecho ${x.hecho.round()} jaula ${m.universo.jaula.round()} vive de ${m.deportePrincipal?.name ?? 'jaula'} '
            '| ${[for (final t in x.titulos) '${orgDeDeporte(t.org)!.nivel.name.substring(0, 3)}${t.torneo ? t.puesto : 'x${t.defensas}'}${t.juegos ? 'J' : ''}'].join(' ')} '
            '| dinero ${m.money} seg ${f.socialMediaFollowers} | valor ${m.valorDeportivo}/${m.valorComercial} | medias ${f.striking}/${f.grappling}/${f.submissions}/${f.takedownDefense} '
            '| ${m.comoTeConocen}, suma ${m.sumaDeTusPilares} ${m.tusPilares.values.toList()} país ${m.puestoEnTuPais(d)} | honores ${[for (final h in m.honores) '${h.titulo}${h.finalista ? ' (f)' : h.rechazado ? ' (no)' : ''} ${h.cuando ~/ 12 - 2026}'].join('; ')} | palmarés ${[for (final p in m.palmares) p.titulo].join('; ')} '
            '| sucesos ${j.sucesos.values.fold(0, (a, b) => a + b)} (llamadas ${j.sucesos['Una llamada de la jaula'] ?? 0}) | parados ${j.parados} | json ${jsonEncode(m.losDeportes.toJson()).length ~/ 1024}K');
      }
    }
    sembrarAzar(null);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
