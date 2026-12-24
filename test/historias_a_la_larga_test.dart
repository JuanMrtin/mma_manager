// Las decisiones de lib/historias_a_la_larga.dart, jugadas enteras: que nazcan
// de algo que encaja, que sigan, que se cierren, que lo que dicen pase, que se
// lean en los tres idiomas y que lo de años después salga solo si lo decidiste.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';

import 'apoyo/decisiones.dart';

final List<TipoDeHistoria> _tipos = [for (final t in TipoDeHistoria.values) if (t.aLaLarga) t];

/// Pasa el tiempo y, si se esperaba una pelea, se pelea.
void _pasa(Manager m, Historia h, int n) {
  h.toca = 0;
  if (h.datos.containsKey('p') && m.scheduledFight != null) {
    final String riv = m.scheduledFight!.opponent.name;
    m.scheduledFight = null;
    m.currentFighter.history.insert(0, FightRecord(opponentName: riv, result: n % 3 == 0 ? 'L' : 'W', method: 'KO', round: 1, leagueName: '', ano: m.year, mes: m.month));
  }
}

/// Las decisiones de [h] hasta que se cierra: en cada una, la opción que toque.
void _jugar(Manager m, Historia h, int n, int Function(RandomEvent, int paso) elige, void Function(RandomEvent, String dice, String antes) mira) {
  for (int paso = 0, vueltas = 0; vueltas < 12 && m.historias.abiertas.contains(h); vueltas++) {
    final RandomEvent? ev = m.pendingEvent;
    if (ev == null) {
      _pasa(m, h, n);
      m.contarHistoria(h);
      continue;
    }
    final String antes = fotoDe(m);
    mira(ev, m.decidir(elige(ev, paso++)), antes);
  }
}

void _empieza(Manager m, TipoDeHistoria t, String donde) {
  for (int i = 0; i < 20 && m.historias.abiertas.isEmpty; i++) {
    m.empezarHistoria(t);
  }
  expect(m.historias.abiertas, hasLength(1), reason: '$donde no encuentra con quién');
}

void main() {
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('son 36, siete de ellas de años después, y ninguna se cuela en otra familia', () {
    expect(_tipos, hasLength(36));
    expect(_tipos.where((t) => t.vuelveALaLarga), hasLength(7));
    for (final t in _tipos) {
      expect(t.nueva || t.delCamino || t.deLaCarrera || t.vuelve || t.deLaVida, isFalse, reason: t.name);
      expect(t.unaVez, isTrue, reason: t.name);
    }
  });

  // En dos mitades, para que ninguna tarde de más.
  for (final mitad in [0, 1]) {
    test('todas nacen, siguen, se cierran, cumplen lo que dicen y se leen en los tres idiomas (${mitad + 1})', () async {
      sembrarAzar(21 + mitad);
      final m = await abrir();
      final List<TipoDeHistoria> tipos = [for (int i = mitad; i < _tipos.length; i += 2) _tipos[i]];
      final Map<TipoDeHistoria, Set<String>> titulos = {for (final t in tipos) t: {}};
      final Set<String> sin = {}, mal = {};
      for (final t in tipos) {
        for (int n = 0; n < 54; n++) {
          situar(m, t, n);
          _empieza(m, t, '${t.name} ($n)');
          final Historia h = m.historias.abiertas.single;
          _jugar(m, h, n, (ev, paso) => (n ~/ const [1, 3, 6, 9][paso]) % (ev.optionC == null ? 2 : 3), (ev, dice, antes) {
            titulos[t]!.add(ev.title);
            if (fotoDe(m) == antes) mal.add('${ev.title}: no cambia nada\n$dice');
            for (final x in loQueNoSeCumple(m, dice, antes)) {
              mal.add('${t.name}, ${ev.title}: $x\n$dice');
            }
            if (m.playerGym == null && (m.currentGym == null || !m.sePuedeEntrenarEn(m.currentGym!))) mal.add('${ev.title}: sin gimnasio');
            for (final parte in [ev.title, ev.description, ev.optionA, ev.optionB, ?ev.optionC, dice]) {
              for (final frase in parte.split('\n')) {
                if (RegExp(r'^[+-]').hasMatch(frase)) continue;
                if (frase.trim().isEmpty || frase.contains('null') || frase.contains('  ')) mal.add('${ev.title}: «$parte»');
                for (final l in ['en', 'pt']) {
                  setLang(l);
                  if (traducir(frase) == frase && RegExp('[a-zñáéíóú]{4}').hasMatch(frase)) sin.add(frase);
                }
                setLang('es');
              }
            }
          });
          if (m.historias.abiertas.isNotEmpty) mal.add('${t.name} se queda a medias ($n)');
        }
      }
      expect(mal, isEmpty, reason: '${mal.length}\n${mal.take(25).join('\n\n')}');
      for (final t in tipos) {
        // Las que se deciden de una vez tienen su segunda parte años después.
        final bool deUna = t.vuelveALaLarga || const {TipoDeHistoria.doscientasCamaras, TipoDeHistoria.elSeguro, TipoDeHistoria.doceVideos, TipoDeHistoria.diezCentimetros}.contains(t);
        expect(titulos[t]!.length, greaterThanOrEqualTo(deUna ? 1 : 2), reason: '${t.name} ${titulos[t]}');
      }
      if (Platform.environment['VER'] != null) File('build/sin_traducir_$mitad.txt').writeAsStringSync(sin.join('\n'));
      expect(sin, isEmpty, reason: '${sin.length}\n${sin.take(20).join('\n')}');
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('lo de años después solo sale si lo decidiste, y no antes de tiempo', () async {
    sembrarAzar(3);
    final m = await abrir();
    // La decisión que lo abre y la opción que hay que elegir.
    const Map<TipoDeHistoria, (TipoDeHistoria, int, int)> viene = {
      TipoDeHistoria.elDesmayo: (TipoDeHistoria.elCorazon, 1, 20),
      TipoDeHistoria.laCicatriz: (TipoDeHistoria.elBrazo, 0, 84),
      TipoDeHistoria.tuDoble: (TipoDeHistoria.doscientasCamaras, 1, 30),
      TipoDeHistoria.videoSiete: (TipoDeHistoria.doceVideos, 0, 18),
      TipoDeHistoria.laEspalda: (TipoDeHistoria.diezCentimetros, 0, 24),
      TipoDeHistoria.laPlaza: (TipoDeHistoria.laRiada, 0, 30),
      TipoDeHistoria.laFactura: (TipoDeHistoria.elSeguro, 2, 3),
    };
    expect(viene.keys.toSet(), _tipos.where((t) => t.vuelveALaLarga).toSet());
    for (final MapEntry(key: t, value: (origen, opcion, meses)) in viene.entries) {
      // Con todo a favor menos haberlo decidido.
      situar(m, t, 1);
      m.consecuencias.huellas.clear();
      expect(m.candidatoPara(t), isNull, reason: '${t.name} sale sin haberlo decidido');
      // Decidiéndolo de verdad.
      situar(m, origen, 1);
      _empieza(m, origen, origen.name);
      m.decidir(opcion);
      expect(m.consecuencias.huellas, hasLength(1), reason: origen.name);
      final MapEntry(key: que, value: (cuando, quien)) = m.consecuencias.huellas.entries.single;
      for (final (hace, sale) in [(meses - 2, false), (meses + 1, true)]) {
        situar(m, t, 1);
        m.consecuencias.huellas
          ..clear()
          ..[que] = (m.mesDeHoy - hace, quien);
        expect(m.candidatoPara(t) != null, sale, reason: '${t.name} a los $hace meses (lo decidiste en $cuando)');
      }
    }
  });

  test('guardar y abrir entre una parte y la otra no pierde nada', () async {
    for (final t in _tipos.where((t) => !t.vuelveALaLarga)) {
      sembrarAzar(8);
      final m = await abrir();
      situar(m, t, 0);
      _empieza(m, t, t.name);
      final Historia h = m.historias.abiertas.single;
      m.decidir(0);
      final Consecuencias c = Consecuencias.fromJson(jsonDecode(jsonEncode(m.consecuencias.toJson())));
      expect(jsonEncode(c.toJson()), jsonEncode(m.consecuencias.toJson()), reason: t.name);
      m.consecuencias = c;
      if (!m.historias.abiertas.contains(h)) continue;
      m.historias = Historias.fromJson(jsonDecode(jsonEncode(m.historias.toJson())));
      m.pendingEvent = null;
      _pasa(m, m.historias.abiertas.single, 1);
      m.contarHistoria(m.historias.abiertas.single);
      expect(m.pendingEvent, isNotNull, reason: '${t.name} no sigue tras cargar');
    }
  }, timeout: const Timeout(Duration(minutes: 2)));

  test('el niño que se queda es tu hijo de verdad: crece, y el siguiente va detrás', () async {
    sembrarAzar(2);
    final m = await abrir();
    situar(m, TipoDeHistoria.unaCamaDeMas, 0);
    _empieza(m, TipoDeHistoria.unaCamaDeMas, 'cama');
    final Historia h = m.historias.abiertas.single;
    m.decidir(0);
    _pasa(m, h, 0);
    m.contarHistoria(h);
    final String nino = m.consecuencias.deQue[TipoDeHistoria.unaCamaDeMas.name]!;
    expect(m.pendingEvent!.description, contains(nino));
    m.decidir(0);
    m.asegurarLosTuyos();
    expect([for (final c in m.casa.estan) if (c.papel == Papel.hijo) c.nombre], [nino]);
    expect(m.vida.nacimientos, [m.year - 9]);
    final Vida v = Vida.fromJson(m.vida.toJson());
    expect([v.hijos, ...v.nacimientos], [1, m.year - 9]);
    // Otra vez no: los hijos van en el orden en que nacieron.
    m.adoptar('Otro', 9);
    expect(m.vida.hijos, 1);
    m.year += 9;
    m.tuHijoSiCumple18();
    expect(m.vida.hijosMayores, 1);
  });

  test('el seguro se paga mientras peleas, y según cuál firmaste así es la factura', () async {
    sembrarAzar(4);
    final m = await abrir();
    for (final (int opcion, String titulo) in [(0, 'La factura dice cero'), (1, 'Otra vez la página once'), (2, 'Cuatro hojas de factura')]) {
      situar(m, TipoDeHistoria.elSeguro, 0);
      _empieza(m, TipoDeHistoria.elSeguro, 'seguro');
      m.decidir(opcion);
      expect(m.consecuencias.pagos, hasLength(opcion == 2 ? 0 : 1));
      final (int cuando, int cual) = m.consecuencias.huellas['seguro']!;
      m.consecuencias.huellas['seguro'] = (cuando - 6, cual);
      m
        ..pendingEvent = null
        ..historias = Historias()
        ..injuredWeeks = 12;
      _empieza(m, TipoDeHistoria.laFactura, 'factura');
      expect(m.pendingEvent!.title, titulo);
    }
    situar(m, TipoDeHistoria.elSeguro, 0);
    m
      ..pagarCadaMes(kSeguroMedico, -300, 100)
      ..isRetired = true
      ..mesDeLasConsecuencias();
    expect(m.consecuencias.pagos, isEmpty);
  });
}
