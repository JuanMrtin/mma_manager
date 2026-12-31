// Petición del dueño (24-12-2026): «mira posibles fallos de incoherencia, sobre
// todo en los nuevos deportes». Quien vive de otro deporte no puede leer nada de
// la jaula ni de un deporte que no es el suyo, y se le trata por lo que hace en él.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/huevos.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/prensa.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/sparring_del_gimnasio.dart';
import 'package:mma_manager/variador.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/voz_de_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));

  for (final d in Deporte.values) {
    test('${d.name}: en un año nadie te habla de otro deporte', () {
      sembrarAzar(900 + d.index);
      final m = vidaEn(d);
      final String yo = m.currentFighter.name;
      final Set<int> vistos = {};
      final List<String> mal = [];
      void mira(String de, String t, {bool deTi = true}) {
        if (!deTi && !t.contains(yo)) return;
        // Las habilidades se llaman igual en todas partes, y una agencia, como quiera.
        final String? x = ajenaA(d, [...kSubSkillNames.values, for (final a in availableAgents) a.name].fold(t, (a, h) => a.replaceAll(h, '')));
        if (x != null) mal.add('$de: «$x» en $t');
        // El de relleno de un torneo no es nadie.
        final sf = m.scheduledFight;
        if (m.esDiaDeTorneo && sf != null && sf.opponent.name.length > 5 && t.contains(sf.opponent.name)) mal.add('$de nombra al del torneo: $t');
      }

      JuegaSolo(m, 3).anos(1, cadaPaso: () {
        if (m.pendingEvent case final e?) mira('suceso', '${e.title} ${e.description} ${e.optionA} ${e.optionB} ${e.optionC ?? ''}');
        for (final x in m.mensajes) {
          if (!x.mio && vistos.add(identityHashCode(x))) mira('mensaje', '${x.partes.join(' ')} ${[for (final o in x.opciones) o.texto].join(' ')}');
        }
        for (final x in m.buzon) {
          if (vistos.add(identityHashCode(x))) mira('buzón', x.texto);
        }
        for (final x in m.recentMoments) {
          if (vistos.add(x.hashCode)) mira('momento', x);
        }
        for (final x in m.noticias) {
          if (vistos.add(identityHashCode(x))) mira('prensa', '${x.antetitulo} ${x.titular} ${x.cuerpo}', deTi: false);
        }
        for (final x in m.socialFeed) {
          if (vistos.add(identityHashCode(x))) mira('redes', x.content, deTi: false);
        }
      });
      expect(mal, isEmpty);
    });
  }

  /// Uno que acaba de ganar lo más grande de su deporte.
  Manager campeon(Deporte d) {
    final m = vidaEn(d, edad: 25);
    final o = kOrgsDeDeporte.where((o) => o.deporte == d).reduce((a, b) => b.nivel.index > a.nivel.index ? b : a);
    final f = m.fichaDe(d);
    f.vAntes = 40;
    f.combates.add(CombateDeporte(cuando: m.mesDeHoy, org: o.clave, rival: 'X', salio: Salio.gana));
    f.titulos.add(TituloDeporte(o.clave, 0, m.mesDeHoy, torneo: disciplina(d).formato == Formato.torneo));
    return m;
  }

  test('al campeón del mundo le llaman marcas de campeón, no las del barrio', () {
    for (final d in [Deporte.boxeo, Deporte.judo, Deporte.muayThai]) {
      final antes = vidaEn(d, edad: 25), m = campeon(d);
      expect(m.escaparate.puesto, 0, reason: d.name);
      expect(m.escaparate.prestigio, greaterThan(antes.escaparate.prestigio + 30), reason: d.name);
      expect(m.multiplicadorComercial, greaterThan(antes.multiplicadorComercial * 3), reason: d.name);
      expect(m.seguidoresObjetivo, greaterThan(antes.seguidoresObjetivo * 5), reason: d.name);
    }
    expect(campeon(Deporte.boxeo).seguidoresObjetivo, greaterThan(campeon(Deporte.greco).seguidoresObjetivo));
  });

  test('el sparring de pago es gente de tu deporte', () {
    for (final d in Deporte.values) {
      for (final region in ['España', 'Asia', 'EE.UU.']) {
        for (final tier in GymTier.values) {
          final l = sparringsDePago(gimnasio: 'x', region: region, tier: tier, tanda: 3, deporte: d);
          expect(l, isNotEmpty, reason: '${d.name} $region ${tier.name}');
          for (final s in l) {
            expect(s.specialty, isNot(contains('MMA')));
            expect(s.boostedSubSkills, isNotEmpty, reason: '${d.name}: ${s.name}');
            expect(s.boostedSubSkills.every(disciplina(d).cuenta.containsKey), isTrue);
          }
        }
      }
    }
  });

  test('las inocentadas de otro deporte valen en todos', () {
    for (final d in Deporte.values) {
      for (final t in kInocentadasDeOtroDeporte) {
        expect(ajenaA(d, t), isNull, reason: '${d.name}: $t');
        expect(t.contains('UFA') || t.contains('AFL'), isFalse);
      }
    }
  });

  test('una breve de casa no se clasifica como una lesión ni un fichaje', () {
    expect(categoriaDeBreve('Fulano es padre. En el gimnasio no se habla de otra cosa.'), 'casa');
    expect(categoriaDeBreve('Fulano llena la gala benéfica del hospital'), 'casa');
    expect(categoriaDeBreve('Fulano gana a Mengano en la Copa del Rey por decisión'), 'resultado');
    expect(categoriaDeBreve('Fulano, oro en el Mundial'), 'titulo');
  });

  test('sin versión para tu deporte, vale la frase de siempre', () {
    final v = Variador({}, Random(1), sufijos: sufijosDe(Deporte.judo));
    expect(v.claveEn({'a': 1}, 'a'), 'a');
    expect(v.claveEn({'a': 1, 'a@otro': 1}, 'a'), 'a@otro');
    expect(v.claveEn({'a': 1, 'a@otro': 1, 'a@tapiz': 1}, 'a'), 'a@tapiz');
  });

  test('engordar y adelgazar llevan un solo signo', () {
    final m = vidaEn(Deporte.judo);
    expect(Efecto(m).kilos(-0.8).texto, isNot(contains('+-')));
  });

  test('una lesión entrenando te quita el torneo, no una pelea contra nadie', () {
    sembrarAzar(5);
    final m = vidaEn(Deporte.judo, edad: 22);
    JuegaSolo(m, 2).anos(1, cadaPaso: () {});
    for (final s in [...m.socialNewsFeed, ...m.recentMoments]) {
      expect(s, isNot(contains('se cae de la pelea contra')));
    }
  });

  test('pasarte a la jaula borra «El último curso» sin contestar', () {
    final m = vidaEn(Deporte.universitaria, edad: 24);
    m.pendingEvent = m.ultimoCurso();
    m.pasarAVivirDe(null);
    expect(m.pendingEvent, isNull);
    // Y las que no son de un deporte se quedan.
    m.pendingEvent = RandomEvent('Otra cosa', 'x', 'a', 'b', (_) => '', (_) => '');
    m.pasarAVivirDe(Deporte.libre);
    expect(m.pendingEvent, isNotNull);
  });
}
