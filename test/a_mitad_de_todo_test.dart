// La vida se tuerce a mitad de una historia: te quedas sin promotora, sin
// gimnasio, sin equipo, sin representante, o la persona ya no está. Nada de eso
// puede cerrar el juego ni dejar una decisión hablando de alguien que no existe.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/aficion_de_la_partida.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/economia_de_la_partida.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/historia_escenas.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_de_deportes.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/oficios_de_la_partida.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/representantes.dart';
import 'package:mma_manager/representantes_de_la_partida.dart';

import 'apoyo/decisiones.dart';

/// Lo que se puede perder de un mes para otro.
final Map<String, void Function(Manager, Historia?)> _golpes = {
  'sin promotora': (m, _) => m
    ..currentLeague = null
    ..currentOffer = null
    ..currentLeagueOffer = null
    ..scheduledFight = null,
  'con tu propio gimnasio': (m, _) => m
    ..playerGym = PlayerGym(name: 'Mi Sitio', level: 2)
    ..currentGym = null
    ..companeros = [],
  'sin equipo ni agente': (m, _) => m
    ..companeros = []
    ..agentContract = null
    ..scheduledFight = null,
  'retirado': (m, _) => m
    ..scheduledFight = null
    ..currentOffer = null
    ..isRetired = true,
  'la persona ya no está': (m, h) {
    final String n = h == null ? '' : m.nombreDeId(h.quien);
    m.mundo.removeWhere((f) => f.name == n);
    m.companeros.remove(n);
  },
};

void _sinPersonasFantasma(String donde, RandomEvent ev, String dice) {
  for (final x in [ev.title, ev.description, ev.optionA, ev.optionB, ?ev.optionC, dice]) {
    expect(x.contains('null') || x.contains('  ') || x.trimLeft().startsWith(','), isFalse, reason: '$donde: $x');
  }
}

void main() {
  tearDown(() => sembrarAzar(null));

  for (final golpe in _golpes.entries) {
    test('a mitad de cualquier historia, ${golpe.key}', () async {
      sembrarAzar(5);
      Manager m = await abrir();
      final List<String> mal = [];
      int contadas = 0;
      for (final t in TipoDeHistoria.values.where((t) => !t.reencuentro)) {
        for (int n = 0; n < 3; n++) {
          if (golpe.key.startsWith('la persona') && n == 0 && t.index % 8 == 0) m = await abrir();
          final int liga = m.agentContract == null ? 0 : 1;
          try {
            situar(m, t, n);
            if (liga == 0) m.agentContract = (await abrir()).agentContract;
            m.currentGym ??= availableGyms.first;
            for (int k = 0; k < 6 && !m.empezarHistoria(t); k++) {}
            if (m.historias.abiertas.isEmpty) continue;
            final h = m.historias.abiertas.first;
            // Decides lo primero y, antes de lo siguiente, el golpe.
            for (int paso = 0; paso < 5 && m.historias.abiertas.isNotEmpty; paso++) {
              final ev = m.pendingEvent;
              if (ev == null) {
                h.toca = 0;
                h.datos['p'] = -1;
                m.contarHistoria(h);
                if (m.pendingEvent == null) h.datos['t'] = -999999;
                continue;
              }
              final String dice = m.decidir((n + paso) % (ev.optionC == null ? 2 : 3));
              _sinPersonasFantasma(t.name, ev, dice);
              contadas++;
              if (paso == 0) golpe.value(m, h);
            }
          } catch (e, s) {
            if (e is TestFailure) rethrow;
            mal.add('${t.name} $n: ${'$e'.split('\n').first} · ${'$s'.split('\n').firstWhere((l) => l.contains('mma_manager/'), orElse: () => '')}');
          }
        }
      }
      expect(mal, isEmpty, reason: mal.toSet().take(30).join('\n'));
      expect(contadas, greaterThan(150));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('lo que piden la grada, el dinero, la promotora, tu oficio y los deportes, con cualquier cosa perdida', () async {
    final List<String> mal = [];
    int salen = 0;
    for (final golpe in _golpes.entries.where((g) => !g.key.startsWith('la persona'))) {
      for (int s = 1; s <= 6; s++) {
        sembrarAzar(s);
        final m = await abrir();
        m.currentFighter
          ..rank = 1 + s % 4
          ..socialMediaFollowers = 400000;
        for (final p in m.tuAficion.opinan.keys.toList()) {
          m.tuAficion.opinan[p] = 85;
        }
        m.tuAficion.fidelidad = 80;
        golpe.value(m, null);
        final Random r = Random(s);
        final Map<String, RandomEvent? Function()> todo = {
          for (final x in LoQuePiden.values) x.name: () => m.loQueTePiden(x, r),
          for (final x in LoDelDinero.values) x.name: () => m.loQueTraeElDinero(x, r),
          for (final x in LioDePromotora.values) x.name: () => m.lioConTuPromotora(x, r),
          for (final x in LioDeAgente.values) x.name: () => m.lioConTuAgente(x, r),
          for (final x in EscenaDeLaHistoria.values) x.name: () => m.escenaDeLaHistoria(x, r),
          for (final x in EscenaDeDeporte.values) x.name: () => m.escenaDeDeporte(x, r),
          for (final x in CasoDeOficio.values) x.name: () => m.casoDeOficio(x, r),
        };
        for (final e in todo.entries) {
          try {
            final ev = e.value();
            if (ev == null) continue;
            salen++;
            m.pendingEvent = ev;
            final String dice = m.decidir(s % (ev.optionC == null ? 2 : 3));
            _sinPersonasFantasma(e.key, ev, dice);
          } catch (x, st) {
            if (x is TestFailure) rethrow;
            mal.add('${golpe.key} · ${e.key}: ${'$x'.split('\n').first} · ${'$st'.split('\n').firstWhere((l) => l.contains('mma_manager/'), orElse: () => '')}');
          }
        }
      }
    }
    expect(mal, isEmpty, reason: mal.toSet().take(30).join('\n'));
    expect(salen, greaterThan(40));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
