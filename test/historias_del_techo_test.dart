// Las decisiones de lib/historias_del_techo.dart, jugadas enteras: que sigan,
// que se cierren, que lo que dicen pase, que muevan el techo en los dos
// sentidos y que se lean en los tres idiomas.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/traduccion/traducir.dart';

import 'apoyo/decisiones.dart';

final List<TipoDeHistoria> _tipos = [for (final t in TipoDeHistoria.values) if (t.delTecho) t];

/// Lo que pide cada una para salir.
void _preparar(Manager m, TipoDeHistoria t) {
  situar(m, t, 1);
  m.consecuencias
    ..pausa = null
    ..pagos.clear()
    ..techo.clear()
    ..rachas.clear()
    ..forma.clear()
    ..animo.clear();
  m
    ..money = 90000
    ..fatigue = t == TipoDeHistoria.pideParar ? 70 : 20;
  m.currentFighter
    ..age = 27
    ..morale = 60
    ..potentialCap = 85
    ..socialMediaFollowers = 60000;
}

void main() {
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('son seis y ninguna se cuela en otra familia', () {
    expect(_tipos, hasLength(6));
    for (final t in _tipos) {
      expect(t.aLaLarga || t.deLaVida || t.deLaCarrera || t.delCamino || t.vuelve || t.nueva, isFalse, reason: t.name);
      expect(t.unaVez, isTrue, reason: t.name);
    }
  });

  test('todas siguen, se cierran, cumplen lo que dicen, mueven el techo y se leen', () async {
    sembrarAzar(41);
    final m = await abrir();
    final Set<String> mal = {}, sin = {};
    bool sube = false, baja = false;
    for (final t in _tipos) {
      final Set<String> titulos = {};
      for (int n = 0; n < 18; n++) {
        _preparar(m, t);
        for (int i = 0; i < 20 && m.historias.abiertas.isEmpty; i++) {
          m.empezarHistoria(t);
        }
        expect(m.historias.abiertas, hasLength(1), reason: '${t.name} no sale');
        final Historia h = m.historias.abiertas.single;
        for (int paso = 0, vueltas = 0; vueltas < 8 && m.historias.abiertas.contains(h); vueltas++) {
          final RandomEvent? ev = m.pendingEvent;
          if (ev == null) {
            h.toca = 0;
            m.consecuencias.pausa = null;
            m.contarHistoria(h);
            continue;
          }
          final int opciones = ev.optionC == null ? 2 : 3;
          final String antes = fotoDe(m);
          final int techo = m.currentFighter.potentialCap;
          final String dice = m.decidir((n ~/ const [1, 3, 6][paso++]) % opciones);
          titulos.add(ev.title);
          if (m.currentFighter.potentialCap > techo) sube = true;
          if (m.currentFighter.potentialCap < techo) baja = true;
          if (fotoDe(m) == antes) mal.add('${ev.title}: no cambia nada\n$dice');
          for (final x in loQueNoSeCumple(m, dice, antes)) {
            mal.add('${t.name}, ${ev.title}: $x\n$dice');
          }
          for (final parte in [ev.title, ev.description, ev.optionA, ev.optionB, ?ev.optionC, dice]) {
            for (final frase in parte.split('\n')) {
              if (RegExp(r'^[+-]').hasMatch(frase) || frase.trim().isEmpty) continue;
              for (final l in ['en', 'pt']) {
                setLang(l);
                if (traducir(frase) == frase && RegExp('[a-zñáéíóú]{4}').hasMatch(frase)) sin.add(frase);
              }
              setLang('es');
            }
          }
        }
        expect(m.historias.abiertas, isEmpty, reason: '${t.name} se queda a medias ($n)');
      }
      expect(titulos.length, greaterThanOrEqualTo(3), reason: '${t.name} $titulos');
    }
    expect(mal, isEmpty, reason: mal.take(20).join('\n\n'));
    expect(sube && baja, isTrue, reason: 'el techo tiene que poder subir y bajar');
    expect(sin, isEmpty, reason: '${sin.length}\n${sin.take(40).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
