// El catálogo de eventos aleatorios, rehecho en noviembre de 2026.
//
// El jugador: "a lo mejor te pone que tu rival se ha lesionado y te lo van a
// cambiar y realmente no se cambia". El catálogo de antes tenía 128 eventos y
// muchos prometían cosas que no pasaban: un sustituto, una pelea cancelada,
// pelear fuera, un título interino. Estos tests fijan lo contrario: lo que la
// tarjeta dice es lo que queda en la partida, y cada evento sale solo cuando
// encaja.
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/eventos_texto.dart';

const _lw = 'Lightweight (155 lbs)';

Fighter _f({int edad = 28}) => Fighter(
      name: 'Yo', nickname: 'Test', age: edad,
      weightClass: _lw,
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 60,
      injuryProneness: 60, fightIq: 70, charisma: 60,
    );

/// Una carrera profesional en [acr], sin pelea firmada.
Manager _pro({String acr = 'AFL', int dinero = 50000, int edad = 28, int rank = 20}) {
  final l = availableLeagues.firstWhere((l) => l.acronym == acr);
  final m = Manager(name: 'P', currentFighter: _f(edad: edad)..rank = rank)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..firstLeagueOfferSent = true
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..contractSize = 3
    ..currentContractPurse = l.basePurse
    ..money = dinero
    ..fatigue = 40.0
    ..weeksSinceLastFight = 15;
  m.currentLeagueOffer = null;
  // La moral arranca en 100, y con el tope ahí todo "+moral" sería un no-op.
  // El cuerpo, fijo: uno nuevo sale al azar y haría que "Vas pesado" saliera
  // unas veces sí y otras no.
  m.currentFighter
    ..morale = 70
    ..currentWeightKg = 77
    ..masaMagraKg = 67
    ..techoMagraKg = 75;
  return m;
}

/// Un rival real de la liga de [m] que no es el campeón.
Fighter _rival(Manager m) => m.mundo.firstWhere((f) =>
    f.weightClass == _lw && f.leagueTag == m.currentLeague!.acronym && f.rank >= 3 && f.rank <= 15);

/// Firma una pelea dentro de [avances] contra [rival].
void _firmar(Manager m, Fighter rival, int avances) {
  int w = m.week, mo = m.month, y = m.year;
  for (int i = 0; i < avances; i++) {
    w++;
    if (w > 15) {
      w = 1;
      mo++;
      if (mo > 12) {
        mo = 1;
        y++;
      }
    }
  }
  m.scheduledFight = ScheduledFight(rival, w, mo, y, 1000);
}

FightRecord _pelea(String r) =>
    FightRecord(opponentName: 'X', result: r, method: 'DEC', round: 3, leagueName: 'AFL');

/// Partidas en situaciones distintas, para que cada evento salga en alguna.
const int _nEstados = 9;

Manager _estado(int e) {
  switch (e) {
    case 0: // sin pelea
      return _pro();
    case 1: // con pelea firmada
      final m = _pro()..fatigue = 50;
      _firmar(m, _rival(m), 10);
      return m;
    case 2: // con pelea y pesado
      final m = _pro();
      _firmar(m, _rival(m), 10);
      m.currentFighter
        ..currentWeightKg = 81
        ..masaMagraKg = 67
        ..techoMagraKg = 75;
      return m;
    case 3: // campeón de la UFA
      return _pro(acr: 'UFA', rank: 0, dinero: 400000);
    case 4: // veterano cargado
      return _pro(edad: 35)..fatigue = 60;
    case 5:
      return _pro(edad: 22);
    case 6: // recién peleado
      final m = _pro()..weeksSinceLastFight = 4;
      m.currentFighter.history.add(_pelea('W'));
      return m;
    case 7: // dos derrotas
      final m = _pro()..weeksSinceLastFight = 8;
      m.currentFighter.history.addAll([_pelea('L'), _pelea('L')]);
      return m;
    default: // amateur
      final m = Manager(name: 'P', currentFighter: _f(edad: 21))
        ..initGlobalFighters(generateDatabase())
        ..money = 3000
        ..fatigue = 40.0
        ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'IMAF');
      m.currentFighter.morale = 70;
      return m;
  }
}

List<Manager> _estados() => [for (int e = 0; e < _nEstados; e++) _estado(e)];

/// Foto de todo lo que un evento puede tocar.
List<Object?> _foto(Manager m) {
  final f = m.currentFighter;
  final sf = m.scheduledFight;
  return [
    m.money, m.fatigue, m.injuredWeeks, m.bonusReputation, m.promoterSatisfaction,
    f.morale, f.charisma, f.discipline, f.fightIq, f.cardio, f.chin,
    f.striking, f.grappling, f.submissions, f.power, f.takedownDefense,
    f.socialMediaFollowers, f.injuryProneness, f.currentWeightKg, f.masaMagraKg,
    m.socialFeed.length,
    sf?.opponent.name, sf?.targetWeek, sf?.targetMonth, sf?.targetYear, sf?.kilosPactados,
  ];
}

bool _cambia(List<Object?> a, List<Object?> b) {
  for (int i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return true;
  }
  return false;
}

/// El primer evento [id] que sale en [m] probando semillas.
RandomEvent? _buscar(String id, Manager m) {
  for (int s = 0; s < 40; s++) {
    final ev = crearEvento(id, m, Random(s));
    if (ev != null) return ev;
  }
  return null;
}

final _dias = RegExp(r'(\d+) días');

void main() {
  group('catálogo de eventos', () {
    test('un catálogo nuevo, sin nombres repetidos', () {
      expect(kEventBuilders.length, inInclusiveRange(30, 60));
      expect(kEventIds.toSet().length, kEventIds.length);
    });

    test('todo evento puede salir en alguna situación', () {
      final estados = _estados();
      final nunca = <String>[];
      for (int i = 0; i < kEventBuilders.length; i++) {
        final sale = estados.any((m) =>
            [for (int s = 0; s < 8; s++) s].any((s) => kEventBuilders[i](m, Random(s)) != null));
        if (!sale) nunca.add(kEventIds[i]);
      }
      expect(nunca, isEmpty, reason: 'eventos que no salen nunca: $nunca');
    });

    test('cada tarjeta trae su texto entero y cada opción dice qué ha pasado', () {
      final fallos = <String>[];
      for (int e = 0; e < _nEstados; e++) {
        final sonda = _estado(e);
        for (int i = 0; i < kEventBuilders.length; i++) {
          for (int s = 0; s < 3; s++) {
            if (kEventBuilders[i](sonda, Random(s)) == null) continue;
            for (final opA in [true, false]) {
              final m = _estado(e);
              final ev = kEventBuilders[i](m, Random(s));
              if (ev == null) continue;
              final etiqueta = '${kEventIds[i]} (${ev.title}) opción ${opA ? "A" : "B"}';
              final cadenas = [ev.title, ev.description, ev.optionA, ev.optionB];
              if (cadenas.any((c) => c.trim().isEmpty)) fallos.add('$etiqueta: texto vacío');
              if (cadenas.any((c) => c.contains('{'))) fallos.add('$etiqueta: hueco sin rellenar');
              final texto = opA ? ev.onOptionA(m) : ev.onOptionB(m);
              if (texto.trim().isEmpty || texto == 'Sin consecuencias.') {
                fallos.add('$etiqueta no dice qué ha pasado');
              }
              if (texto.contains('{')) fallos.add('$etiqueta: hueco sin rellenar en "$texto"');
            }
          }
        }
      }
      expect(fallos.toSet(), isEmpty, reason: fallos.toSet().join('\n'));
    });

    test('todo evento cambia algo de verdad con alguna de sus opciones', () {
      final fallos = <String>[];
      final sondas = _estados();
      for (int i = 0; i < kEventBuilders.length; i++) {
        final int e = sondas.indexWhere((m) => kEventBuilders[i](m, Random(1)) != null);
        if (e < 0) continue; // lo vigila «todo evento puede salir»
        bool cambia = false;
        for (final opA in [true, false]) {
          final m = _estado(e);
          final ev = kEventBuilders[i](m, Random(1))!;
          final antes = _foto(m);
          opA ? ev.onOptionA(m) : ev.onOptionB(m);
          if (_cambia(antes, _foto(m))) cambia = true;
        }
        if (!cambia) fallos.add(kEventIds[i]);
      }
      expect(fallos, isEmpty, reason: 'eventos que no hacen nada elijas lo que elijas: $fallos');
    });

    test('ningún evento deja stats o dinero en valores imposibles', () {
      for (int i = 0; i < kEventBuilders.length; i++) {
        for (final opA in [true, false]) {
          for (final m in _estados()) {
            m.money = 200;
            final ev = kEventBuilders[i](m, Random(i));
            if (ev == null) continue;
            opA ? ev.onOptionA(m) : ev.onOptionB(m);
            final f = m.currentFighter;
            expect(f.morale, inInclusiveRange(0, 100), reason: ev.title);
            expect(m.fatigue, inInclusiveRange(0.0, 100.0), reason: ev.title);
            expect(f.charisma, inInclusiveRange(0, 99), reason: ev.title);
            expect(f.cardio, inInclusiveRange(0, 99), reason: ev.title);
            expect(m.promoterSatisfaction, inInclusiveRange(0, 100), reason: ev.title);
            expect(m.injuredWeeks, inInclusiveRange(0, 52), reason: ev.title);
          }
        }
      }
    });

    test('cuando dice que no tienes el dinero, no cobra nada', () {
      // Los eventos de pago solo salen si te llega, pero el dinero puede irse
      // entre que sale la tarjeta y eliges.
      int protegidos = 0;
      for (int i = 0; i < kEventBuilders.length; i++) {
        for (final m in _estados()) {
          final ev = kEventBuilders[i](m, Random(3));
          if (ev == null) continue;
          m.money = 0;
          final texto = ev.onOptionA(m);
          if (texto.toLowerCase().contains('no tienes')) {
            protegidos++;
            expect(m.money, 0, reason: '"${ev.title}" dice que no llegas pero te cobra');
          }
        }
      }
      expect(protegidos, greaterThanOrEqualTo(5));
    });

    test('los de pago no salen si no te llega', () {
      final pobre = _pro(dinero: 50);
      for (final id in ['seminarioLucha', 'seminarioBoxeo', 'campDagestan', 'vacaciones', 'fisioRecuperacion']) {
        expect(_buscar(id, pobre), isNull, reason: id);
      }
    });
  });

  group('la pelea firmada', () {
    const deLaPelea = ['rivalLesionado', 'videoDelRival', 'sparringEspejo', 'vasPesado',
      'tobilloTorcido', 'diaDePrensa', 'rivalProvoca'];

    test('sin pelea firmada no sale ninguno que hable de ella', () {
      for (final m in _estados().where((m) => m.scheduledFight == null)) {
        for (final id in deLaPelea) {
          expect(_buscar(id, m), isNull, reason: '$id sin pelea');
        }
      }
    });

    test('tu rival se lesiona y el sustituto es de verdad tu nuevo rival', () {
      final m = _pro()..fatigue = 30;
      final viejo = _rival(m);
      _firmar(m, viejo, 10);
      final ev = _buscar('rivalLesionado', m)!;
      final fecha = m.scheduledFight!.dateString;
      ev.onOptionA(m);
      final nuevo = m.scheduledFight!.opponent;
      expect(nuevo.name, isNot(viejo.name));
      expect(ev.description, contains(nuevo.name), reason: 'la tarjeta nombra al que entra');
      expect(ev.optionA, contains(nuevo.name));
      expect(m.scheduledFight!.dateString, fecha, reason: 'la fecha no cambia');
    });

    test('tu rival se lesiona y esperarle mueve la pelea los días que dice', () {
      final m = _pro();
      final viejo = _rival(m);
      _firmar(m, viejo, 10);
      final ev = _buscar('rivalLesionado', m)!;
      final int dias = int.parse(_dias.firstMatch(ev.description)!.group(1)!);
      ev.onOptionB(m);
      expect(m.scheduledFight!.opponent.name, viejo.name, reason: 'el mismo rival');
      expect(m.weeksUntilFight() * 2, 20 + dias);
    });

    test('al campeón no se le sustituye', () {
      final m = _pro(acr: 'UFA');
      final campeon = m.mundo.firstWhere((f) => f.weightClass == _lw && f.leagueTag == 'UFA' && f.rank == 0);
      _firmar(m, campeon, 10);
      expect(_buscar('rivalLesionado', m), isNull);
    });

    test('una lesión que no te deja llegar cancela la pelea, y lo dice', () {
      final m = _pro();
      _firmar(m, _rival(m), 3);
      final texto = m.bajaPorEvento(5);
      expect(m.scheduledFight, isNull);
      expect(texto, contains('se cancela'));

      final lejos = _pro();
      _firmar(lejos, _rival(lejos), 20);
      lejos.bajaPorEvento(3);
      expect(lejos.scheduledFight, isNotNull, reason: 'llegas de sobra');
    });

    test('los eventos de riesgo pueden lesionarte de verdad', () {
      final m = _pro()..fatigue = 30;
      _firmar(m, _rival(m), 20);
      bool lesionado = false;
      for (int s = 0; s < 60 && !lesionado; s++) {
        m.injuredWeeks = 0;
        final ev = crearEvento('tobilloTorcido', m, Random(s))!;
        ev.onOptionB(m);
        lesionado = m.injuredWeeks > 0;
      }
      expect(lesionado, isTrue);
    });
  });

  group('sin pelea firmada', () {
    test('la pelea de última hora queda firmada como dice la tarjeta', () {
      final m = _pro();
      final ev = _buscar('peleaUltimaHora', m)!;
      final int dias = int.parse(_dias.firstMatch(ev.description)!.group(1)!);
      ev.onOptionA(m);
      final sf = m.scheduledFight!;
      expect(ev.description, contains(sf.opponent.name));
      expect(m.weeksUntilFight() * 2, dias);
      expect(sf.basePurse, (m.currentContractPurse * 1.2 / 50).round() * 50,
          reason: 'un 20% más de bolsa');
      expect(m.currentOffer, isNull);
    });

    test('rechazarla no firma nada', () {
      final m = _pro();
      _buscar('peleaUltimaHora', m)!.onOptionB(m);
      expect(m.scheduledFight, isNull);
    });

    test('la pelea de última hora solo llega a quien puede pelear', () {
      expect(_buscar('peleaUltimaHora', _pro()..fightsLeftOnContract = 0), isNull, reason: 'sin contrato');
      expect(_buscar('peleaUltimaHora', _pro()..weeksSinceLastFight = 5), isNull, reason: 'recién peleado');
      expect(_buscar('peleaUltimaHora', _pro()..injuredWeeks = 3), isNull, reason: 'lesionado');
      final conPelea = _pro();
      _firmar(conPelea, _rival(conPelea), 10);
      expect(_buscar('peleaUltimaHora', conPelea), isNull, reason: 'ya tiene pelea');
    });

    test('Hacienda revisa una vez al año', () {
      final m = _pro();
      _buscar('cartaHacienda', m)!.onOptionA(m);
      expect(_buscar('cartaHacienda', m), isNull, reason: 'el mismo año');
      m.year++;
      expect(_buscar('cartaHacienda', m), isNotNull, reason: 'al año siguiente');
    });

    test('el homenaje es solo para el campeón de ahora', () {
      expect(_buscar('homenajeCampeon', _pro(acr: 'UFA', rank: 0)), isNotNull);
      expect(_buscar('homenajeCampeon', _pro(acr: 'UFA', rank: 3)), isNull);
    });

    test('la tele y los anuncios nacionales no llaman a quien pelea en la AFL', () {
      for (final id in ['teleNacional', 'anuncioNacional']) {
        expect(_buscar(id, _pro()), isNull, reason: id);
        expect(_buscar(id, _pro(acr: 'UFA')), isNotNull, reason: id);
      }
    });

    test('las vacaciones son de después de pelear y se notan en la báscula', () {
      expect(_buscar('vacaciones', _pro()), isNull, reason: 'sin haber peleado');
      final m = _pro()..weeksSinceLastFight = 3;
      m.currentFighter.history.add(_pelea('W'));
      final double antes = m.pesoNatural;
      _buscar('vacaciones', m)!.onOptionA(m);
      expect(m.pesoNatural, closeTo(antes + 1, 0.01));
    });
  });

  group('el selector', () {
    test('resolver un evento lo cierra y deja el resultado a la vista', () {
      final m = _pro();
      m.pendingEvent = buildRandomEvent(m, Random(1));
      final texto = m.resolveEvent(optionA: true);
      expect(m.pendingEvent, isNull);
      expect(texto, isNotEmpty);
      expect(m.lastEventOutcome, texto);
      expect(m.lastEventTitle, isNotEmpty);
    });

    test('resolver sin evento pendiente no revienta', () {
      final m = _pro();
      m.pendingEvent = null;
      expect(m.resolveEvent(optionA: true), '');
    });

    test('no repite un evento que acaba de salir', () {
      final m = _pro();
      final titulos = [for (int i = 0; i < 8; i++) buildRandomEvent(m, Random(i)).title];
      expect(titulos.toSet().length, titulos.length, reason: '$titulos');
    });

    test('dos eventos de la misma familia no salen seguidos', () {
      // Visto en el emulador: el seminario de lucha justo detrás del de boxeo.
      final m = _pro();
      final lucha = evento('seminarioLucha')[0];
      for (int i = 0; i < 200; i++) {
        m.eventosRecientes
          ..clear()
          ..add('seminarioBoxeo');
        expect(buildRandomEvent(m, Random(i)).title, isNot(lucha));
      }
    });

    test('hay variedad', () {
      final titulos = <String>{};
      for (int i = 0; i < 40; i++) {
        titulos.add(buildRandomEvent(_pro(), Random(i)).title);
      }
      expect(titulos.length, greaterThan(12));
    });

    test('los eventos con decisión no se encadenan', () {
      final m = _pro();
      int seguidos = 0, maxSeguidos = 0;
      for (int i = 0; i < 400; i++) {
        m.advanceWeek();
        if (m.pendingEvent != null) {
          seguidos++;
          maxSeguidos = max(seguidos, maxSeguidos);
          m.resolveEvent(optionA: true);
        } else {
          seguidos = 0;
        }
        m.currentOffer = null;
        m.currentLeagueOffer = null;
      }
      expect(maxSeguidos, lessThanOrEqualTo(1));
    });

    test('en los días del pesaje no sale ningún evento', () {
      // Visto en el emulador: una charla en un colegio el mismo día del combate.
      final titulos = {for (final id in kEventIds) evento(id)[0]}..remove('');
      for (int i = 0; i < 150; i++) {
        final m = _pro();
        _firmar(m, _rival(m), 3);
        m.advanceWeek();
        expect(titulos.contains(m.pendingEvent?.title), isFalse);
      }
    });

    test('un evento y una oferta de pelea no llegan en el mismo avance', () {
      for (int i = 0; i < 300; i++) {
        final m = _pro()..weeksSinceLastFight = 40;
        m.advanceWeek();
        expect(m.pendingEvent != null && m.currentOffer != null, isFalse);
      }
    });
  });

  group('momentos', () {
    test('los momentos también hacen algo, y siempre sin preguntar', () {
      final fallos = <String>[];
      for (int i = 0; i < kMomentBuilders.length; i++) {
        bool aplica = false;
        final estados = <Manager>[
          ..._estados(),
          _pro(dinero: -500)
            ..fatigue = 85.0
            ..injuredWeeks = 2,
          // La semana de la pelea, con los nervios.
          () {
            final m = _pro();
            _firmar(m, _rival(m), 2);
            return m;
          }(),
          _pro()..fatigue = 5.0,
        ];
        estados.last.currentFighter.socialMediaFollowers = 500000;
        for (final m in estados) {
          final antes = _foto(m);
          final texto = kMomentBuilders[i](m, Random(1));
          if (texto == null) continue;
          aplica = true;
          if (texto.trim().isEmpty || !_cambia(antes, _foto(m))) {
            fallos.add('momento #$i ("$texto") no cambia nada');
          }
        }
        if (!aplica) fallos.add('momento #$i no sale en ningún estado');
      }
      expect(fallos, isEmpty, reason: fallos.join('\n'));
    });

    test('la dieta para la pelea solo sale con pelea', () {
      final sinPelea = _pro();
      for (final b in kMomentBuilders) {
        final t = b(sinPelea, Random(1)) ?? '';
        expect(t.contains('a dieta para la pelea'), isFalse);
      }
    });

    test('los momentos no se apilan sin límite', () {
      final m = _pro();
      for (int i = 0; i < 60; i++) {
        m.pendingEvent = null;
        m.advanceWeek();
      }
      expect(m.recentMoments.length, lessThanOrEqualTo(4));
    });
  });
}
