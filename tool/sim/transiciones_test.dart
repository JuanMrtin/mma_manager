// Medida, no test: de cada deporte (y de la jaula) a todos los demás y vuelta,
// forzando el cambio, con las mismas comprobaciones que las vidas enteras.
// DESDE (mma o un deporte), SEMILLA, MINUTOS y SALIDA por variables de entorno.
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'vidas_test.dart' show Vida, crear, casos;

/// Juega hasta vivir de [a] (null, la jaula). Si no se puede, dice por qué.
Future<bool> _cambiar(Vida v, Deporte? a) async {
  Object? porque;
  for (int i = 0; i < 500; i++) {
    final m = v.m;
    if (m.isRetired || m.entrenando) return false;
    if (m.deportePrincipal == a) return true;
    if (m.pendingEvent == null && m.scheduledFight == null && m.injuredWeeks == 0) {
      if (a != null) {
        if (m.currentLeague != null && m.isProfessional) {
          m.money = max(m.money, m.loQueCuestaIrte + 5000);
          v.intenta('comprar tu salida', () => v.texto('al salir', m.comprarTuSalida()));
        }
        m.currentOffer = null;
        // Con exclusiva en otra cosa, se paga por irse, como con la promotora.
        for (final f in m.deportesTocados.toList()) {
          if (f.deporte != a && (f.contrato?.exclusiva ?? false)) {
            m.money = max(m.money, f.contrato!.bolsa * f.contrato!.quedan + 5000);
            v.intenta('romper el contrato', () => v.texto('al salir', m.romperElContrato(f.deporte)));
          }
        }
        porque = m.trabaParaVivirDe(a);
        if (porque == null) {
          v.intenta('vivir de ${a.name}', () => v.texto('al cambiar', m.vivirDe(a)));
          if (m.deportePrincipal != a) v.mal('vivirDe sin traba no cambia de deporte', a.name);
          return true;
        }
      } else {
        for (final f in m.deportesTocados.toList()) {
          if (f.contrato?.exclusiva ?? false) {
            m.money = max(m.money, f.contrato!.bolsa * f.contrato!.quedan + 5000);
            v.intenta('romper el contrato', () => v.texto('al salir', m.romperElContrato(f.deporte)));
          }
        }
        porque = m.trabaParaDejarTuDeporte;
        if (porque == null) {
          final p = m.puertasDeLaJaula;
          if (p.isNotEmpty) {
            v.intenta('entrar por ${p.first.liga.acronym}', () => v.texto('al cambiar', m.entrarPor(p.first)));
            if (m.deportePrincipal != null) v.mal('entrar en la jaula no te saca del deporte', p.first.liga.acronym);
            return true;
          }
          porque = 'sin puertas en la jaula (valor ${m.valorDeportivo.round()}, jaula ${m.universo.jaula.round()}, pro ${m.isProfessional})';
        }
      }
    }
    await v.paso();
    v.revisar();
    v.leer();
  }
  // Lo que es de ley (edad, universidad, en exclusiva) no es fallo.
  final String s = '$porque';
  if (!s.contains('edad') && !s.contains('años') && !s.contains('universidad') && !s.contains('apagados')) {
    v.mal('en 500 pasos no se puede pasar a ${a?.name ?? 'la jaula'}: ${s.replaceAll(RegExp(r'\d+'), '#')}', s);
  }
  return false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final e = Platform.environment;
  final String desde = e['DESDE'] ?? 'mma';
  final int semilla = int.parse(e['SEMILLA'] ?? '1'), minutos = int.parse(e['MINUTOS'] ?? '40');
  test('transiciones', () async {
    final reloj = Stopwatch()..start();
    final File salida = File(e['SALIDA'] ?? 'build/transiciones.txt')..createSync(recursive: true);
    final List<String> resumen = [];
    void volcar() {
      final l = casos.entries.toList()..sort((a, b) => b.value.$1.compareTo(a.value.$1));
      salida.writeAsStringSync('${resumen.join('\n')}\n\n${[for (final x in l) '!! x${x.value.$1} ${x.key}\n     ${x.value.$2}'].join('\n')}\n');
    }

    final Deporte? d0 = Deporte.values.where((x) => x.name == desde).firstOrNull;
    final List<Deporte?> destinos = [null, ...Deporte.values]..remove(d0);
    for (int i = 0; i < destinos.length; i++) {
      if (reloj.elapsed.inMinutes >= minutos) break;
      // Empezando por un sitio distinto cada vez, por si no llega el tiempo.
      final Deporte? a = destinos[(i + semilla) % destinos.length];
      final String nombre = '$desde→${a?.name ?? 'mma'}';
      sembrarAzar(semilla * 131 + i);
      SharedPreferences.setMockInitialValues({});
      Vida? v;
      try {
        v = Vida(crear(desde, semilla * 100 + i), nombre, semilla * 100 + i)..quieto = true;
        await v.jugar(2);
        bool fue = await _cambiar(v, a);
        if (fue) {
          await v.guardarYCargar();
          await v.jugar(3);
          await v.guardarYCargar();
          // Y la vuelta.
          if (await _cambiar(v, d0)) await v.jugar(2);
        }
        v.revisar();
        v.leer();
        await v.guardarYCargar();
        final m = v.m;
        resumen.add('== $nombre ${fue ? 'cambió' : 'no pudo'}: edad ${m.currentFighter.age} ${m.currentFighter.recordString} vive de ${m.deportePrincipal?.name ?? 'jaula'}${m.isRetired ? ' retirado' : ''}${m.entrenando ? ' entrenando' : ''}');
      } catch (x, st) {
        final k = 'EXCEPCIÓN en $nombre: ${'$x'.split('\n').first}';
        casos[k] = ((casos[k]?.$1 ?? 0) + 1, casos[k]?.$2 ?? '[$nombre] $x\n${st.toString().split('\n').take(10).join('\n')}\n       antes: ${v?.diario.join(' · ')}');
      }
      volcar();
    }
    sembrarAzar(null);
    volcar();
    print('${resumen.length} carreras, ${casos.length} cosas distintas');
  }, timeout: const Timeout(Duration(minutes: 55)));
}
