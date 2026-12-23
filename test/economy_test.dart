// La economía y la progresión de ligas son el esqueleto de la carrera: si el
// dinero no entra o nadie te saca de la liga de entrada, da igual lo bueno que
// sea el motor de pelea.
//
// AVISO PARA QUIEN ESCRIBA SONDAS SOBRE ESTO — tres trampas reales que me
// hicieron reportar bugs que no existían:
//
//  1. El constructor de `Manager` YA DEJA PUESTA la oferta del torneo IMMAF.
//     Una sonda que lea `currentLeagueOffer` sin limpiarla primero lee IMMAF
//     en la iteración 0 y concluye que es lo único que te ofrecen nunca.
//  2. Las ofertas de patrocinio NO llegan por `pendingSponsorOffer`: llegan
//     como `pendingEvent` con 'PATROCINIO' en el título. Hacer
//     `pendingEvent = null` para "limpiar ruido" tira todos los patrocinios
//     y deja la carrera sin ingresos mensuales.
//  3. `fightsLeftOnContract` solo se descuenta en `home_screen.dart`. En una
//     simulación headless el contrato no caduca nunca, así que el peleador no
//     queda libre y no puede recibir ofertas de ligas mejores por muchas
//     victorias que acumule.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';

Fighter _probado() => Fighter(
      name: 'Yo', nickname: '', age: 25,
      weightClass: 'Lightweight (155 lbs)',
      striking: 74, grappling: 74, submissions: 72, takedownDefense: 74,
      power: 73, cardio: 75, chin: 74, discipline: 75,
      injuryProneness: 75, fightIq: 74, charisma: 70,
    )
      ..wins = 12
      ..losses = 2
      ..kos = 6
      ..winStreak = 5;

Manager _agenteLibre() {
  final m = Manager(name: 'P', currentFighter: _probado())
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true;
  m.firstLeagueOfferSent = true;
  m.currentLeagueOffer = null; // trampa 1
  return m;
}

void main() {
  group('progresión de ligas', () {
    test('un profesional probado y libre recibe ofertas de ligas mejores', () {
      final ofertas = <String>{};
      for (int r = 0; r < 30; r++) {
        final m = _agenteLibre();
        int g = 0;
        while (m.currentLeagueOffer == null && g < 60) {
          m.pendingEvent = null;
          m.currentOffer = null;
          m.advanceWeek();
          g++;
        }
        final ac = m.currentLeagueOffer?.league.acronym;
        if (ac != null) ofertas.add(ac);
      }
      expect(ofertas, isNotEmpty,
          reason: 'un 12-2 libre tiene que recibir alguna oferta');
      expect(ofertas.contains('AFL'), isFalse,
          reason: 'con 10 victorias netas la liga de entrada ya no debe '
              'llamarte: quedarse en la AFL toda la carrera no es progresar');
      expect(ofertas.contains('IMMAF'), isFalse,
          reason: 'IMMAF es el torneo amateur de bolsa cero, no una liga '
              'a la que fichar siendo profesional');
    });

    test('nadie te ficha para una liga muy por encima de tu nivel', () {
      final novato = Fighter(
        name: 'Novato', nickname: '', age: 21,
        weightClass: 'Lightweight (155 lbs)',
        striking: 50, grappling: 50, submissions: 48, takedownDefense: 50,
        power: 49, cardio: 51, chin: 50, discipline: 55,
        injuryProneness: 75, fightIq: 50, charisma: 50,
      );
      for (int r = 0; r < 20; r++) {
        final m = Manager(name: 'P', currentFighter: novato)
          ..initGlobalFighters(generateDatabase())
          ..isProfessional = true;
        m.firstLeagueOfferSent = true;
        m.currentLeagueOffer = null;
        int g = 0;
        while (m.currentLeagueOffer == null && g < 40) {
          m.pendingEvent = null;
          m.currentOffer = null;
          m.advanceWeek();
          g++;
        }
        final liga = m.currentLeagueOffer?.league;
        if (liga != null) {
          expect(liga.prestige, lessThan(70),
              reason: 'un 0-0 de nivel 50 no puede recibir una oferta de '
                  'élite: entraría de víctima');
        }
      }
    });
  });

  group('economía', () {
    test('los patrocinios llegan como evento y se pueden firmar', () {
      // Reputación alta para que la oferta llegue rápido.
      final m = Manager(name: 'P', currentFighter: _probado())
        ..initGlobalFighters(generateDatabase())
        ..isProfessional = true;
      m.currentLeagueOffer = null;

      bool llego = false;
      for (int i = 0; i < 400 && !llego; i++) {
        m.advanceWeek();
        final e = m.pendingEvent;
        if (e != null) {
          if (e.title.contains('PATROCINIO')) {
            m.resolveEvent(optionA: true);
            llego = true;
          } else {
            m.resolveEvent(optionA: false);
          }
        }
      }
      expect(llego, isTrue,
          reason: 'si la oferta de patrocinio no aparece nunca, el jugador se '
              'queda sin la única fuente de ingreso pasivo');
      expect(m.activeSponsors, isNotEmpty,
          reason: 'firmar tiene que dejar el patrocinio activo');
      expect(m.activeSponsors.first.sponsor.monthlyIncome, greaterThan(0));
    });

    test('firmar patrocinios deja más dinero que rechazarlos', () {
      // La primera versión de este test exigía que un peleador que NO pelea
      // nunca siguiera solvente tras 33 meses. Eso ni es cierto ni debería
      // serlo: sin bolsas, los gastos fijos te hunden, y está bien que así
      // sea. Encima parpadeaba, porque el resultado dependía de cuántos
      // patrocinios hubieran entrado por azar.
      //
      // Lo que sí tiene que cumplirse siempre es la comparación: firmar
      // patrocinios deja mejor saldo que rechazarlos. Eso mide el sistema,
      // no la suerte.
      int conFirmar = 0;
      int sinFirmar = 0;
      const carreras = 12;

      for (int r = 0; r < carreras; r++) {
        for (final firma in [true, false]) {
          // La misma suerte para los dos: solo cambia firmar o no.
          sembrarAzar(r + 1);
          addTearDown(() => sembrarAzar(null));
          final m = Manager(name: 'P', currentFighter: _probado())
            ..initGlobalFighters(generateDatabase())
            ..isProfessional = true;
          m.currentLeagueOffer = null;

          for (int i = 0; i < 250; i++) {
            final e = m.pendingEvent;
            if (e != null) {
              final esPatro = e.title.contains('PATROCINIO');
              // El que no firma rechaza el patrocinio y resuelve el resto
              // igual, para que la única diferencia sea esa.
              m.resolveEvent(optionA: esPatro ? firma : false);
            }
            if (firma) {
              for (int c = m.activeSponsors.length - 1; c >= 0; c--) {
                if (m.activeSponsors[c].monthsRemaining <= 0) {
                  m.renewSponsorContractAt(c);
                }
              }
            }
            m.advanceWeek();
          }
          // Lo que dan y quitan los sucesos es suerte (salen otros en cuanto
          // cambia una firma), y no es lo que se mide.
          final int saldo = m.money -
              (m.cuentasDeLaCarrera['Eventos'] ?? 0) -
              (m.cuentasDeLaCarrera['Sparrings de fuera'] ?? 0);
          if (firma) {
            conFirmar += saldo;
          } else {
            sinFirmar += saldo;
          }
        }
      }

      expect(conFirmar, greaterThan(sinFirmar),
          reason: 'los patrocinios son la única fuente de ingreso pasivo: '
              'firmándolos $conFirmar frente a $sinFirmar rechazándolos');
    });
  });
}
