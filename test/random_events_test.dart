// Regresión del catálogo de eventos aleatorios.
//
// Dos fallos que cubren estos tests:
//  1. Había opciones que NO hacían nada: su handler solo cerraba el evento.
//     El jugador pulsaba y no pasaba nada de nada.
//  2. Las opciones que costaban dinero fallaban EN SILENCIO si no llegabas
//     al importe (`if (m.money >= 3000) { ... }` sin rama else): el evento se
//     cerraba, el dinero seguía igual y no había ningún aviso.
//
// El test recorre el catálogo entero y exige, para CADA opción de CADA evento,
// que devuelva un texto y que cambie de verdad algo del estado. Añadir un
// evento nuevo sin consecuencias hace fallar la suite.
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/random_events.dart';

Fighter _f() => Fighter(
      name: 'Yo', nickname: 'Test', age: 28,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 60,
      injuryProneness: 60, fightIq: 70, charisma: 60,
    );

Manager _mgr({int dinero = 50000}) {
  final m = Manager(name: 'P', currentFighter: _f())
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = dinero
    ..fatigue = 40.0;
  // La moral arranca en 100 por defecto, y con el tope ahi TODO premio de
  // "+moral" es un no-op. Eso hacia que opciones muertas pasaran inadvertidas
  // (y de paso: en una partida real, las recompensas de moral no se notan al
  // principio). Se baja para que los efectos se puedan medir.
  m.currentFighter.morale = 70;
  return m;
}

/// Foto de todo lo que un evento puede tocar.
List<num> _foto(Manager m) {
  final f = m.currentFighter;
  return [
    m.money, m.fatigue, m.injuredWeeks, m.bonusReputation,
    f.morale, f.charisma, f.discipline, f.fightIq, f.cardio, f.chin,
    f.striking, f.grappling, f.submissions, f.power, f.takedownDefense,
    f.socialMediaFollowers, f.injuryProneness, m.promoterSatisfaction,
    m.socialFeed.length,
  ];
}

bool _cambia(List<num> a, List<num> b) {
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return true;
  }
  return false;
}

void main() {
  group('catálogo de eventos', () {
    test('hay muchos más eventos que antes', () {
      // El switch original tenía 33 casos, varios de ellos rellenos
      // ("Día de Descanso") que salían cuando el caso real no aplicaba.
      expect(kEventBuilders.length, greaterThanOrEqualTo(120),
          reason: 'el catálogo tiene que ser sustancialmente más grande');
    });

    test('los momentos también hacen algo, y siempre sin preguntar', () {
      // Los momentos son la mitad que NO interrumpe: se aplican solos. Si uno
      // no cambiara nada sería una línea de texto decorativa, y la idea es
      // justo la contraria: que las semanas entre peleas pesen.
      final fallos = <String>[];
      for (int i = 0; i < kMomentBuilders.length; i++) {
        bool aplicaAlguna = false;
        for (int semilla = 0; semilla < 4; semilla++) {
          final m = _mgr();
          final antes = _foto(m);
          final texto = kMomentBuilders[i](m, Random(semilla));
          if (texto == null) continue; // contextual
          aplicaAlguna = true;
          if (texto.trim().isEmpty || !_cambia(antes, _foto(m))) {
            fallos.add('momento #$i ("$texto") no cambia nada');
          }
        }
        // Los contextuales se comprueban aparte: al menos deben poder aplicar
        // en ALGÚN estado, si no serían código muerto.
        if (!aplicaAlguna) {
          // Hay condiciones que se excluyen entre sí (fatiga alta contra
          // fatiga baja), así que se prueban varios estados contrapuestos.
          final estados = <Manager>[
            _mgr(dinero: -500)
              ..fatigue = 85.0
              ..injuredWeeks = 2,
            _mgr()..fatigue = 5.0,
            _mgr()
              ..scheduledFight = ScheduledFight(_f(), 3, 4, 2026, 5000),
          ];
          estados[0].currentFighter.socialMediaFollowers = 500000;
          estados[1].currentFighter.age = 36;
          if (estados.every((e) => kMomentBuilders[i](e, Random(1)) == null)) {
            fallos.add('momento #$i no se dispara en ningún estado');
          }
        }
      }
      expect(fallos, isEmpty, reason: fallos.join('\n'));
    });

    test('los momentos no se apilan sin límite', () {
      final m = _mgr();
      for (int i = 0; i < 60; i++) {
        m.pendingEvent = null;
        m.advanceWeek();
      }
      expect(m.recentMoments.length, lessThanOrEqualTo(4),
          reason: 'la crónica del Dashboard solo guarda los últimos');
    });

    test('los eventos con decisión no se encadenan', () {
      // Subir la frecuencia sin más convertiría avanzar días en cerrar
      // ventanas. El enfriamiento garantiza que nunca salgan dos seguidos.
      final m = _mgr();
      int seguidos = 0, maxSeguidos = 0;
      for (int i = 0; i < 400; i++) {
        m.advanceWeek();
        if (m.pendingEvent != null) {
          seguidos++;
          maxSeguidos = seguidos > maxSeguidos ? seguidos : maxSeguidos;
          m.resolveEvent(optionA: true);
        } else {
          seguidos = 0;
        }
      }
      expect(maxSeguidos, lessThanOrEqualTo(1),
          reason: 'dos popups seguidos hacen pesado avanzar los días');
    });

    test('TODA opción de TODO evento cambia algo y lo explica', () {
      final rng = Random(7);
      final fallos = <String>[];

      for (int i = 0; i < kEventBuilders.length; i++) {
        for (final opA in [true, false]) {
          // Cada rama se prueba con varias semillas: hay handlers con azar
          // dentro (lesión sí / lesión no) y todas las ramas deben valer.
          for (int semilla = 0; semilla < 6; semilla++) {
            // Se prueba con la cartera llena y vacia: las opciones de pago
            // tienen que hacer algo en los dos casos.
            final m = _mgr(dinero: semilla.isEven ? 50000 : 0);
            final ev = kEventBuilders[i](m, Random(semilla * 31 + 5));
            if (ev == null) continue; // contextual, no aplica a este estado
            final antes = _foto(m);
            final texto = opA ? ev.onOptionA(m) : ev.onOptionB(m);
            final despues = _foto(m);
            final etiqueta = '"${ev.title}" opción ${opA ? "A" : "B"}';

            if (texto.trim().isEmpty) {
              fallos.add('$etiqueta no dice qué ha pasado');
            } else if (texto == 'Sin consecuencias.') {
              fallos.add('$etiqueta no tiene ninguna consecuencia');
            } else if (!_cambia(antes, despues)) {
              fallos.add('$etiqueta no cambia nada del estado');
            }
          }
        }
      }

      expect(fallos, isEmpty,
          reason: 'estas opciones son botones que no hacen nada:\n'
              '${fallos.toSet().join("\n")}');
      // rng se usa solo para dejar claro que el barajado no influye aquí.
      expect(rng.nextInt(2), lessThan(2));
    });

    test('cuando avisa de falta de fondos, no cobra nada', () {
      // No todo evento de pago lleva la proteccion: la carta de Hacienda te
      // cobra si o si, porque es una deuda y ese es justo su sentido. Lo que
      // se comprueba aqui es la coherencia: si el texto dice que no llegas,
      // el saldo no se puede haber movido.
      int protegidos = 0;

      for (final b in kEventBuilders) {
        for (int semilla = 0; semilla < 4; semilla++) {
          final pobre = _mgr(dinero: 0);
          final ev = b(pobre, Random(semilla));
          if (ev == null) continue;
          for (final opA in [true, false]) {
            final antes = pobre.money;
            final texto = opA ? ev.onOptionA(pobre) : ev.onOptionB(pobre);
            if (texto.toLowerCase().contains('no tienes')) {
              protegidos++;
              expect(pobre.money, antes,
                  reason: '"${ev.title}" dice que no llegas pero te cobra igual');
            }
          }
        }
      }

      expect(protegidos, greaterThan(10),
          reason: 'deberia haber bastantes eventos de pago protegidos');
    });

    test('resolver un evento lo cierra y deja el resultado a la vista', () {
      final m = _mgr();
      m.pendingEvent = buildRandomEvent(m, Random(1));
      expect(m.pendingEvent, isNotNull);

      final texto = m.resolveEvent(optionA: true);
      expect(m.pendingEvent, isNull, reason: 'el evento tiene que cerrarse');
      expect(texto, isNotEmpty);
      expect(m.lastEventOutcome, texto,
          reason: 'la UI lee lastEventOutcome para enseñarlo');
      expect(m.lastEventTitle, isNotEmpty);
    });

    test('resolver sin evento pendiente no revienta', () {
      final m = _mgr();
      m.pendingEvent = null;
      expect(m.resolveEvent(optionA: true), '');
    });

    test('el selector no repite siempre el mismo evento', () {
      final m = _mgr();
      final titulos = <String>{};
      for (int i = 0; i < 40; i++) {
        titulos.add(buildRandomEvent(m, Random(i)).title);
      }
      expect(titulos.length, greaterThan(15),
          reason: 'con 40 tiradas tiene que haber variedad real');
    });

    test('los eventos contextuales solo salen cuando encajan', () {
      // Sin cinturón no puede salir el homenaje de la ciudad.
      final sinTitulo = _mgr();
      final titulos = <String>{};
      for (int i = 0; i < 200; i++) {
        titulos.add(buildRandomEvent(sinTitulo, Random(i)).title);
      }
      expect(titulos.any((t) => t.contains('Desfile')), isFalse,
          reason: 'no puede haber homenaje sin haber sido campeón');

      final campeon = _mgr();
      campeon.currentFighter.titleWins = 1;
      bool sale = false;
      for (int i = 0; i < 400 && !sale; i++) {
        sale = buildRandomEvent(campeon, Random(i)).title.contains('Desfile');
      }
      expect(sale, isTrue, reason: 'siendo campeón sí tiene que poder salir');
    });

    test('ningún evento deja stats o dinero en valores imposibles', () {
      for (int i = 0; i < kEventBuilders.length; i++) {
        for (final opA in [true, false]) {
          final m = _mgr(dinero: 200);
          final ev = kEventBuilders[i](m, Random(i));
          if (ev == null) continue;
          opA ? ev.onOptionA(m) : ev.onOptionB(m);
          final f = m.currentFighter;
          expect(f.morale, inInclusiveRange(0, 100), reason: ev.title);
          expect(m.fatigue, inInclusiveRange(0.0, 100.0), reason: ev.title);
          expect(f.charisma, inInclusiveRange(0, 99), reason: ev.title);
          expect(f.cardio, inInclusiveRange(0, 99), reason: ev.title);
          expect(f.socialMediaFollowers, greaterThanOrEqualTo(0),
              reason: ev.title);
          expect(m.injuredWeeks, inInclusiveRange(0, 52), reason: ev.title);
        }
      }
    });

    // Visto en el emulador: salió "Infiltración Antes de la Pelea" ("llegar
    // bien al sábado") con el panel diciendo "Esperando la llamada de los
    // promotores". Los eventos que hablan de una pelea concreta —el sábado,
    // el pesaje, el camp, tu próximo rival— no pueden salir en un parón.
    test('sin pelea firmada no salen eventos que hablen de una pelea', () {
      // Solo frases que hablan de TU pelea. "Las peleas del sábado" (te
      // ofrecen comentarlas como analista) es de peleas ajenas y sí encaja
      // en un parón, así que ese giro no entra en la lista.
      //
      // OJO: hay que comparar con LÍMITE DE PALABRA. Buscar "el camp" como
      // subcadena casa con "el campeonato nacional de grappling" y con "el
      // campamento en altura", que son eventos perfectamente válidos en un
      // parón. Me pasó, y me hizo condicionar doce eventos genéricos de más.
      final prohibidas = <RegExp>[
        RegExp(r'\bal sábado\b'),
        RegExp(r'\b(del|para el) pesaje\b'),
        RegExp(r'\b(el|del|al) camp\b'),
        RegExp(r'\btu próximo rival\b'),
        RegExp(r'\bcancela el combate\b'),
        RegExp(r'\ba tu victoria\b'),
        RegExp(r'\bantes de la pelea\b'),
      ];

      final rng = Random(11);
      for (int i = 0; i < 600; i++) {
        final m = Manager(name: 'P', currentFighter: _f())
          ..initGlobalFighters(generateDatabase())
          ..isProfessional = true;
        m.scheduledFight = null;

        final ev = buildRandomEvent(m, rng);
        if (ev == null) continue;
        final texto = '${ev.title} ${ev.description}'.toLowerCase();
        for (final frase in prohibidas) {
          expect(frase.hasMatch(texto), isFalse,
              reason: 'sin pelea programada no puede salir "${ev.title}": '
                  'encaja con ${frase.pattern}');
        }
      }
    });
  });
}
