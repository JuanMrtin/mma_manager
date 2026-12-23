// Medida, no test: carreras en una promotora de varias disciplinas, jugadas
// solas, pidiendo de todo. Qué contesta la casa, cuántas veces caben dos fechas,
// cuántas se caen y qué deja competir en dos cosas.
// LIGA (UFA, ONI), CARRERAS, ANOS PIDE (0, no pide nada) y CAMBIA (0, no se cambia) por entorno.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/casas.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/tu_casa.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/apoyo/vida_de_deporte.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final env = Platform.environment;
  final String liga = env['LIGA'] ?? 'UFA';
  final int carreras = int.parse(env['CARRERAS'] ?? '4'), anos = int.parse(env['ANOS'] ?? '6');
  final bool pide = env['PIDE'] != '0', cambia = env['CAMBIA'] != '0';

  test('la casa', () {
    final Map<String, Map<String, int>> dicen = {};
    void suma(Map<String, int> m, String k) => m[k] = (m[k] ?? 0) + 1;
    for (int s = 0; s < carreras; s++) {
      sembrarAzar(900 + s);
      final int base = 74 + s % 4 * 5;
      final m = vidaEn(liga == 'UFA' ? Deporte.sinGi : Deporte.muayThai, edad: 23, base: base, talento: 94);
      m.pasarAVivirDe(null);
      m.universo.jaula = 100;
      m.firmarCon(availableLeagues.firstWhere((l) => l.acronym == liga), peleas: 4, bolsa: 30000);
      final j = JuegaSolo(m, s);
      final vistas = <int>{}, contadas = <int>{};
      final trabas = <String, int>{};
      int dobles = 0, caidas = 0, cambios = 0, vueltas = 0, q = 0, buzon = 0;
      bool habia = false, fuera = false;
      j.anos(anos, cadaPaso: () {
        for (final x in m.losDeportes.solicitudes) {
          if (x.pide != null && x.dice != null && contadas.add(x.id)) suma(dicen[x.pide!.name] ??= {}, x.dice!.name);
          if (x.propuesta != null && x.estado.abierta) {
            final String? no = m.trabaParaFirmar(x);
            if (vistas.add(x.id) && no != null) suma(trabas, no.split(' ').take(5).join(' '));
            if (pide && m.deportePrincipal == null && no == null) m.firmarPropuesta(x);
          }
          if (x.estado == EstadoDeSolicitud.prueba && m.injuredWeeks == 0) m.hacerLaPrueba(x);
        }
        if (m.segundaFecha != null && !habia) dobles++;
        habia = m.segundaFecha != null;
        final int c = m.buzon.where((b) => b.texto.startsWith('Se cae')).length;
        if (c > buzon) caidas += c - buzon;
        buzon = c;
        final bool pausa = m.universo.pausa != null;
        if (pausa && !fuera) cambios++;
        if (!pausa && fuera && m.currentLeague != null) vueltas++;
        fuera = pausa;
        if (pide && m.losDeportes.abiertas.isEmpty && m.week == 3 && m.laCasa != null && m.lasOtrasDeTuCasa.isNotEmpty) {
          final otras = m.lasOtrasDeTuCasa;
          final o = otras[q % otras.length];
          final l = m.loQueSePuedePedir(o);
          final PideALaCasa x = l[q ~/ otras.length % l.length];
          q++;
          if ((cambia || x != PideALaCasa.cambio) && m.trabaParaPedir(o, x) == null) m.pedirALaCasa(o, x);
        }
      });
      final f = m.currentFighter;
      final deportes = [for (final x in m.deportesTocados) '${x.deporte.name} ${x.record} ${x.contrato?.tipo.name ?? ''}'].join(', ');
      print('$liga base $base | MMA ${f.wins}-${f.losses} puesto ${f.rank} ${m.currentLeague?.siglas ?? 'sin liga'} nivel ${f.striking}/${f.grappling} | $deportes');
      print('   dobles $dobles, caídas $caidas, cambios $cambios, vueltas $vueltas | vive de ${m.deportePrincipal?.name ?? 'jaula'} | dinero ${m.money} seg ${f.socialMediaFollowers} '
          'contento ${m.promoterSatisfaction} trato ${m.tratoConTuCasa.toStringAsFixed(1)} parados ${j.parados} | trabas $trabas');
    }
    for (final e in dicen.entries) {
      print('${e.key}: ${e.value}');
    }
    sembrarAzar(null);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
