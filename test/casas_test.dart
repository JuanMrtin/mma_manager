// Tu promotora y sus otras disciplinas (lib/casas.dart, lib/tu_casa.dart): lo que
// contesta y por qué, los papeles que salen de ahí, dos fechas a la vez, cambiar
// sin dejar la casa y volver.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/casas.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/sede.dart';
import 'package:mma_manager/tu_casa.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

OrgDeporte _org(String c) => orgDeDeporte(c)!;
League _liga(String c) => availableLeagues.firstWhere((l) => l.acronym == c);

/// En la jaula de [liga], puesto [puesto], con [base] de grappler.
Manager _en(String liga, {int puesto = 9, int base = 88, int edad = 27, int quedan = 4, int contento = 70, Deporte de = Deporte.sinGi}) {
  final m = vidaEn(de, edad: edad, base: base);
  m.pasarAVivirDe(null);
  m.universo.jaula = 100;
  m.firmarCon(_liga(liga), peleas: quedan, bolsa: 60000);
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..pendingEvent = null
    ..fatigue = 10
    ..currentFighter.rank = puesto
    ..promoterSatisfaction = contento;
  return m;
}

void _pasan(Manager m, int n) {
  for (int i = 0; i < n; i++) {
    m
      ..pendingEvent = null
      ..currentOffer = null;
    m.historias.abiertas.clear();
    m.advanceWeek();
  }
}

/// Pide y espera la respuesta.
Solicitud _pide(Manager m, String org, PideALaCasa q) {
  final s = m.pedirALaCasa(_org(org), q);
  for (int i = 0; i < 14 && s.estado == EstadoDeSolicitud.enviada; i++) {
    m
      ..pendingEvent = null
      ..currentOffer = null
      ..week = m.week + 1;
    m.avanceDeLosDeportes();
  }
  return s;
}

/// Un rival de la jaula, para firmar a [dentro] avances.
void _firmaEnLaJaula(Manager m, int dentro) {
  final rival = m.mundo.firstWhere((f) => f.name != m.currentFighter.name && f.weightClass == m.currentFighter.weightClass);
  final int abs = m.currentAbsWeek + dentro;
  final int ano = (abs - 16) ~/ 180, resto = abs - ano * 180;
  int mes = resto ~/ 15, sem = resto % 15;
  if (sem == 0) {
    mes--;
    sem = 15;
  }
  m.scheduledFight = ScheduledFight(rival, sem, mes, ano, 60000, sede: Sede('Madrid', 'España', 1, 40));
  expect(m.weeksUntilFight(), dentro);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(7);
  });
  tearDown(() => sembrarAzar(null));

  group('las reglas', () {
    test('cada casa existe, y sus orgs no se repiten ni son del mismo deporte', () {
      final vistas = <String>{};
      for (final c in kCasasDeDeportes) {
        if (c.liga.isNotEmpty) expect(availableLeagues.any((l) => l.acronym == c.liga), isTrue);
        for (final o in [...c.orgs, ...c.aliadas]) {
          expect(orgDeDeporte(o), isNotNull, reason: o);
          expect(vistas.add(o), isTrue, reason: o);
        }
        expect({for (final o in c.orgs) _org(o).deporte}.length, c.orgs.length);
      }
      for (final l in kFederacionesDeVarios) {
        for (final o in l) {
          expect(orgDeDeporte(o), isNotNull, reason: o);
        }
      }
    });

    test('cada respuesta de la casa sale por algo, y salen todas', () {
      final salen = <DicenEnLaCasa>{};
      DicenEnLaCasa di(PideALaCasa q, Situacion s) {
        final d = loQueDiceLaCasa(q, s);
        salen.add(d);
        return d;
      }

      const e = PideALaCasa.especial, c = PideALaCasa.cambio;
      expect(di(PideALaCasa.perfil, const Situacion(nivel: -40)), DicenEnLaCasa.perfil);
      expect(di(e, const Situacion(nivel: 4, combates: 5, hecho: 60, puesto: 9, quedan: 3)), DicenEnLaCasa.si);
      expect(di(e, const Situacion(nivel: 4, combates: 5, puesto: 9, quedan: 3, sitio: SitioEnElPeso.vacante)), DicenEnLaCasa.vacante);
      expect(di(e, const Situacion(nivel: 4, combates: 5, puesto: 0, quedan: 3)), DicenEnLaCasa.teNecesitan);
      expect(di(e, const Situacion(nivel: 4, combates: 5, puesto: 0, quedan: 3, trato: 1)), DicenEnLaCasa.si);
      expect(di(e, const Situacion(nivel: 4, combates: 5, puesto: 9, porElTitulo: true)), DicenEnLaCasa.teNecesitan);
      expect(di(e, const Situacion(nivel: -8, combates: 2)), DicenEnLaCasa.verte);
      expect(di(e, const Situacion(nivel: -20)), DicenEnLaCasa.demuestra);
      expect(di(e, const Situacion(nivel: 5, combates: 5, roto: true)), DicenEnLaCasa.puerta);
      expect(di(e, const Situacion(nivel: 5, combates: 5, trato: -1.5)), DicenEnLaCasa.no);
      expect(di(PideALaCasa.dos, const Situacion(nivel: 4, combates: 3, enLaCasa: 1, puesto: 9, quedan: 3)), DicenEnLaCasa.conCondiciones);
      expect(di(PideALaCasa.aparte, const Situacion(nivel: 4, combates: 3, enLaCasa: 1, puesto: 9, quedan: 3, trato: 1)), DicenEnLaCasa.si);
      expect(di(PideALaCasa.dos, const Situacion(nivel: 4, combates: 3, puesto: 9, quedan: 3)), DicenEnLaCasa.primeroUna);
      expect(di(PideALaCasa.dos, const Situacion(nivel: 4, combates: 3, enLaCasa: 1, puesto: 9, quedan: 1)), DicenEnLaCasa.alAcabar);
      // Un cualquiera de la jaula no cambia para mandar en otra cosa.
      expect(di(c, const Situacion(nivel: 5, puesto: 9, quedan: 3)), DicenEnLaCasa.prueba);
      expect(di(c, const Situacion(nivel: 0, puesto: 9, quedan: 3)), DicenEnLaCasa.primeroUna);
      expect(di(c, const Situacion(nivel: 1, combates: 3, puesto: 9, quedan: 3)), DicenEnLaCasa.menosDinero);
      expect(di(c, const Situacion(nivel: 4, combates: 6, puesto: 9, quedan: 3)), DicenEnLaCasa.si);
      expect(di(c, const Situacion(nivel: 9, combates: 9, puesto: 0, quedan: 3, trato: 2)), DicenEnLaCasa.teNecesitan);
      expect(di(c, const Situacion(nivel: 9, combates: 9, puesto: 3, quedan: 3, trato: 1)), DicenEnLaCasa.alAcabar);
      expect(salen, DicenEnLaCasa.values.toSet());
    });

    test('tres semanas y diez días: sin golpes caben, a golpes no', () {
      // Grappling dentro de diez días (5 avances) y la jaula dentro de 21 (10).
      expect(encajan(5, antesAGolpes: false), Encaje.justo);
      expect(encajan(5, antesAGolpes: true), Encaje.noCabe);
      expect(encajan(4, antesAGolpes: false), Encaje.noCabe);
      expect(encajan(30, antesAGolpes: true), Encaje.bien);
    });
  });

  group('hablar con tu promotora', () {
    test('quién es tu casa y qué organiza; para lo suyo no hay que pedir permiso', () {
      final m = _en('UFA');
      expect(m.laCasa!.clave, 'UFA');
      expect([for (final o in m.lasOtrasDeTuCasa) o.clave], ['gr.ufa', 'bx.zufa']);
      expect(m.pidePermisoPara(_org('gr.ufa')), isFalse);
      expect(m.pidePermisoPara(_org('gr.oni')), isTrue);
      expect(m.loLlevaTuCasa(_org('gr.ufa')), isTrue);
      expect(m.loQueMiraLaCasa(_org('gr.ufa')), hasLength(9));
      expect(_en('ONI').lasOtrasDeTuCasa, hasLength(3));
      expect(_en('PFC').laCasa, isNull);
    });

    test('una noche suelta: papel, fecha, y el contrato de la jaula intacto', () {
      final m = _en('UFA');
      final s = _pide(m, 'gr.ufa', PideALaCasa.especial);
      expect(s.dice!.propone, isTrue, reason: '${s.dice}');
      expect(s.propuesta!.combates, 1);
      expect(m.trabaParaFirmar(s), isNull);
      m.firmarPropuesta(s);
      expect(m.scheduledFight!.orgDeporte, 'gr.ufa');
      expect(m.fichaDe(Deporte.sinGi).contrato, isNull);
      expect(m.currentLeague!.acronym, 'UFA');
      expect(m.fightsLeftOnContract, 4);
      expect(m.universo.permisos, isEmpty);
    });

    test('que te estudien contesta a todo, no compromete y ayuda un poco luego', () {
      final m = _en('UFA');
      final o = _org('gr.ufa');
      final double antes = m.situacionPara(o).nivel;
      final s = _pide(m, 'gr.ufa', PideALaCasa.perfil);
      expect(s.estado.abierta, isFalse);
      expect(s.propuesta, isNull);
      for (final q in const [PideALaCasa.especial, PideALaCasa.dos, PideALaCasa.aparte, PideALaCasa.cambio]) {
        expect(s.dicen, contains(q.titulo));
      }
      expect(m.situacionPara(o).nivel, greaterThan(antes));
      expect(m.trabaParaPedir(o, PideALaCasa.especial), isNull);
    });

    test('si te mandan a ganar algo fuera y lo ganas, te llaman ellos', () {
      final m = _en('UFA', base: 62);
      final o = _org('gr.ufa');
      m.currentFighter.socialMediaFollowers = 1000;
      final s = _pide(m, 'gr.ufa', PideALaCasa.especial);
      expect(s.dice, DicenEnLaCasa.demuestra, reason: '${m.situacionPara(o).nivel}');
      expect(s.dicen, contains(m.dondeDemostrarlo(o).nombre));
      expect(m.trabaParaPedir(o, PideALaCasa.especial), isNotNull);
      final f = m.fichaDe(o.deporte), gente = m.mundoDeDeportes.gente[o.deporte]!;
      for (int i = 0; i < 2; i++) {
        f.combates.add(CombateDeporte(cuando: m.mesDeHoy, org: 'gr.continental', cat: 0, rivalId: gente[i].id, rival: gente[i].nombre, salio: Salio.gana, como: ''));
      }
      expect(m.trabaParaPedir(o, PideALaCasa.especial), isNull);
    });

    test('un campeón no se mueve; con el contrato acabándose, primero se renueva', () {
      expect(_pide(_en('UFA', puesto: 0), 'gr.ufa', PideALaCasa.cambio).dice, DicenEnLaCasa.teNecesitan);
      final m = _en('UFA', quedan: 1);
      m.fichaDe(Deporte.sinGi).combates.add(CombateDeporte(cuando: m.mesDeHoy - 3, org: 'gr.ufa', cat: 0, rivalId: 0, rival: 'x', salio: Salio.gana, como: ''));
      expect(_pide(m, 'gr.ufa', PideALaCasa.dos).dice, DicenEnLaCasa.alAcabar);
    });

    test('a una aliada solo se va de visita', () {
      final m = vidaEn(Deporte.kickboxing, edad: 26, base: 90);
      m.fichaDe(Deporte.kickboxing).contrato = ContratoDeporte('kb.vertigo', quedan: 3, bolsa: 20000, exclusiva: true, hasta: m.mesDeHoy + 20);
      expect(m.laCasa!.clave, 'GLORYA');
      final o = _org('kb.alba');
      expect(m.lasOtrasDeTuCasa, [o]);
      expect(m.loQueSePuedePedir(o), [PideALaCasa.perfil, PideALaCasa.especial]);
      // En exclusiva, pero se prestan gente: se puede hablar, y el contrato sigue.
      expect(m.trabaParaPedir(o, PideALaCasa.especial), isNull);
      expect(m.trabaDeSiempre(orgsDe(Deporte.kickboxing).firstWhere((x) => x.tipo == TipoDeOrg.promotora && !m.esDeTuCasa(x))), contains('exclusiva'));
    });
  });

  group('dos cosas a la vez', () {
    test('un contrato que cubre las dos: caben dos fechas y la segunda espera', () async {
      final m = _en('UFA');
      _firmaEnLaJaula(m, 60);
      final o = _org('gr.ufa');
      m.fichaDe(Deporte.sinGi).combates.add(CombateDeporte(cuando: m.mesDeHoy - 3, org: 'gr.ufa', cat: 0, rivalId: 0, rival: 'x', salio: Salio.gana, como: ''));
      final s = _pide(m, 'gr.ufa', PideALaCasa.dos);
      expect(s.dice, DicenEnLaCasa.conCondiciones);
      expect(s.propuesta!.tipo, TipoDeContrato.dos);
      expect(m.trabaParaFirmar(s), isNull);
      expect(m.analizarLasFechas(o, s.propuesta!.dentroDe), hasLength(5));
      m.firmarPropuesta(s);
      expect(m.fichaDe(Deporte.sinGi).contrato!.tipo, TipoDeContrato.dos);
      expect(m.segundaFecha, isNotNull);
      expect(m.faltanPara(m.scheduledFight!), lessThan(m.faltanPara(m.segundaFecha!)));
      final String rival = m.segundaFecha!.opponent.name;
      expect(m.rivalesFirmados, contains(rival));
      // Una tercera no.
      expect(m.cabeOtraFecha(_org('bx.zufa')), isFalse);

      // Se guarda y vuelve igual.
      await SaveGame.save(m);
      final n = (await SaveGame.load())!;
      expect(n.segundaFecha!.opponent.name, rival);
      expect(n.faltanPara(n.segundaFecha!), m.faltanPara(m.segundaFecha!));
      expect(n.ligaDeLaSegunda, m.ligaDeLaSegunda);
      expect(n.fichaDe(Deporte.sinGi).contrato!.tipo, TipoDeContrato.dos);
      expect(n.losDeportes.solicitudes.first.dice, DicenEnLaCasa.conCondiciones);

      // Pasa la primera: la otra pasa delante.
      m.scheduledFight = null;
      m.pasaLaSegundaFecha();
      expect(m.scheduledFight!.opponent.name, rival);
      expect(m.segundaFecha, isNull);
    });

    test('si la primera se aplaza, las dos nunca caen el mismo día', () {
      for (final int extra in [0, 40]) {
        final m = _en('UFA');
        _firmaEnLaJaula(m, 60);
        m.fichaDe(Deporte.sinGi).combates.add(CombateDeporte(cuando: m.mesDeHoy - 3, org: 'gr.ufa', cat: 0, rivalId: 0, rival: 'x', salio: Salio.gana, como: ''));
        m.firmarPropuesta(_pide(m, 'gr.ufa', PideALaCasa.dos));
        expect(m.segundaFecha, isNotNull);
        final String primera = m.scheduledFight!.opponent.name;
        m.aplazarPelea(m.faltanPara(m.segundaFecha!) - m.faltanPara(m.scheduledFight!) + extra);
        // El mismo día: la otra se corre. Más allá: la otra pasa delante.
        expect(m.segundaFecha, isNotNull);
        expect(m.faltanPara(m.scheduledFight!), lessThan(m.faltanPara(m.segundaFecha!)));
        expect((extra > 0 ? m.segundaFecha! : m.scheduledFight!).opponent.name, primera);
      }
    });

    test('una velada de tapiz con rival se aplaza, no se cae como un torneo', () {
      final m = _en('UFA');
      _firmaEnLaJaula(m, 150);
      m.fichaDe(Deporte.sinGi).combates.add(CombateDeporte(cuando: m.mesDeHoy - 3, org: 'gr.ufa', cat: 0, rivalId: 0, rival: 'x', salio: Salio.gana, como: ''));
      m.firmarPropuesta(_pide(m, 'gr.ufa', PideALaCasa.dos));
      expect(m.esNocheDeTapiz, isTrue, reason: 'la de tapiz llega antes');
      expect(m.esDiaDeTorneo, isFalse, reason: 'con rival no es un torneo');
      final String rival = m.scheduledFight!.opponent.name;
      m.aplazarPelea(3);
      expect(m.scheduledFight?.opponent.name, rival);
    });

    test('si te rompes en la primera, la segunda se cae; si dejas la liga, también', () {
      final m = _en('UFA');
      _firmaEnLaJaula(m, 40);
      m
        ..segundaFecha = m.scheduledFight
        ..ligaDeLaSegunda = 'UFA'
        ..scheduledFight = null
        ..injuredWeeks = 60;
      m.pasaLaSegundaFecha();
      expect(m.scheduledFight, isNull);
      expect(m.segundaFecha, isNull);
      expect(m.promoterSatisfaction, lessThan(70));

      final n = _en('UFA');
      _firmaEnLaJaula(n, 40);
      n
        ..segundaFecha = n.scheduledFight
        ..ligaDeLaSegunda = 'ONI'
        ..scheduledFight = null;
      n.pasaLaSegundaFecha();
      expect(n.scheduledFight, isNull);
    });

    test('a golpes en tres semanas no caben', () {
      final m = _en('ONI', de: Deporte.muayThai);
      _firmaEnLaJaula(m, 10);
      expect(m.comoCae(_org('mt.loto'), 5).encaje, Encaje.noCabe);
      expect(m.comoCae(_org('gr.oni'), 5).encaje, Encaje.justo);
    });

    test('demasiadas noches en medio año se pagan', () {
      final m = _en('UFA');
      final f = m.fichaDe(Deporte.sinGi);
      for (int i = 0; i < 4; i++) {
        f.combates.add(CombateDeporte(cuando: m.mesDeHoy - i, org: 'gr.ufa', cat: 0, rivalId: 0, rival: 'x', salio: Salio.gana, como: ''));
      }
      m.fichaDe(Deporte.boxeo).combates.add(CombateDeporte(cuando: m.mesDeHoy, org: 'bx.zufa', cat: 0, rivalId: 0, rival: 'x', salio: Salio.gana, como: ''));
      final antes = m.fatigue;
      m.mesDeTuCasa(nuevoAzar());
      expect(m.fatigue, greaterThan(antes));
    });
  });

  group('cambiar sin dejar la casa', () {
    Manager cambiado() {
      final m = _en('UFA');
      final f = m.fichaDe(Deporte.sinGi);
      for (int i = 0; i < 5; i++) {
        f.combates.add(CombateDeporte(cuando: m.mesDeHoy - 6 - i, org: 'gr.ufa', cat: 0, rivalId: 0, rival: 'x', salio: Salio.gana, como: ''));
      }
      final s = _pide(m, 'gr.ufa', PideALaCasa.cambio);
      expect(s.dice!.propone, isTrue, reason: '${s.dice} ${m.situacionPara(_org('gr.ufa')).nivel}');
      expect(s.propuesta!.tipo.esDeCambio, isTrue);
      m.firmarPropuesta(s);
      return m;
    }

    test('contrato nuevo, el de la jaula en pausa y ni un puesto regalado', () async {
      final m = cambiado();
      expect(m.deportePrincipal, Deporte.sinGi);
      expect(m.currentLeague, isNull);
      expect(m.fichaDe(Deporte.sinGi).contrato!.org, 'gr.ufa');
      expect(m.fichaDe(Deporte.sinGi).campeon, isFalse);
      expect(m.universo.pausa!.peleas, 4);
      expect(m.laCasa!.clave, 'UFA');
      await SaveGame.save(m);
      expect((await SaveGame.load())!.universo.pausa!.bolsa, m.universo.pausa!.bolsa);
    });

    test('se puede volver: las mismas peleas, y el puesto hay que ganarlo', () {
      final m = cambiado();
      expect(m.volverALaJaulaDeTuCasa(), contains('Primero, esa'));
      m.scheduledFight = null;
      m.volverALaJaulaDeTuCasa();
      expect(m.currentLeague!.acronym, 'UFA');
      expect(m.fightsLeftOnContract, 4);
      expect(m.deportePrincipal, isNull);
      expect(m.fichaDe(Deporte.sinGi).contrato, isNull);
      expect(m.currentFighter.rank, greaterThan(9));
      expect(m.universo.pausa, isNull);
    });

    test('a los dos años dejan de guardarte el sitio', () {
      final m = cambiado();
      m.year += 3;
      expect(m.loQueTeGuardan, isNull);
      m.mesDeTuCasa(nuevoAzar());
      expect(m.universo.pausa, isNull);
    });

    test('la prueba se juzga: bien, contrato de verdad; mal, a decidir', () {
      final m = cambiado();
      m.scheduledFight = null;
      final f = m.fichaDe(Deporte.sinGi);
      ContratoDeporte prueba() => ContratoDeporte('gr.ufa', quedan: 0, bolsa: 9000, exclusiva: true, hasta: m.mesDeHoy + 9, tipo: TipoDeContrato.prueba, desde: m.mesDeHoy);
      void dos(Salio s) {
        for (int i = 0; i < 2; i++) {
          f.combates.add(CombateDeporte(cuando: m.mesDeHoy, org: 'gr.ufa', cat: 0, rivalId: 0, rival: 'x', salio: s, como: ''));
        }
      }

      dos(Salio.pierde);
      expect(m.acabaElDeLaCasa(f, f.contrato = prueba(), nuevoAzar()), isTrue);
      expect(f.contrato, isNull);
      expect(m.pendingEvent!.title, 'Se acabó la prueba');
      m.pendingEvent = null;
      f.combates.removeWhere((c) => c.salio == Salio.pierde);
      dos(Salio.gana);
      expect(m.acabaElDeLaCasa(f, f.contrato = prueba(), nuevoAzar()), isTrue);
      final s = m.losDeportes.solicitudes.first;
      expect(s.propuesta!.tipo, TipoDeContrato.propio);
      expect(s.propuesta!.bolsa, greaterThan(9000));
    });

    test('de la otra disciplina a la jaula de la misma casa, sin romper nada', () {
      final m = vidaEn(Deporte.sinGi, edad: 25, base: 93);
      m.universo.jaula = 70;
      m.currentFighter.socialMediaFollowers = 900000;
      m.fichaDe(Deporte.sinGi).contrato = ContratoDeporte('gr.ufa', quedan: 3, bolsa: 20000, exclusiva: true, hasta: m.mesDeHoy + 20, tipo: TipoDeContrato.propio);
      expect(m.laJaulaDeTuCasa!.acronym, 'UFA');
      m.ponerOfertaDeLaJaula(_liga('UFA'), nuevoAzar());
      expect(m.trabaParaDejarTuDeporte, isNull);
      m.aceptarElCambio();
      expect(m.currentLeague!.acronym, 'UFA');
      expect(m.fichaDe(Deporte.sinGi).contrato, isNull);
      expect(m.laCasa!.clave, 'UFA');
    });
  });

  group('lo que piensan de ti', () {
    test('ganar en una sube en la otra; perder y perder, baja', () {
      final m = _en('UFA', contento: 50);
      final o = _org('gr.ufa');
      m.loQueDejaEnTuCasa(o, Salio.gana);
      expect(m.promoterSatisfaction, 55);
      expect(m.loTuyoCon('UFA').saldo, greaterThan(0));
      m.loQueDejaEnTuCasa(o, Salio.pierde);
      expect(m.promoterSatisfaction, 52);
      expect(m.loQueDejaEnTuCasa(_org('gr.oni'), Salio.gana), isEmpty);
    });

    test('dos cinturones de la casa: una vez, y sube la bolsa', () {
      final m = _en('UFA', puesto: 0);
      final int bolsa = m.currentContractPurse;
      m.fichaDe(Deporte.sinGi).titulos.add(TituloDeporte('gr.ufa', 0, m.mesDeHoy));
      expect(m.loQueDejaEnTuCasa(_org('gr.ufa'), Salio.gana, titulo: true), contains('dos disciplinas'));
      expect(m.currentContractPurse, greaterThan(bolsa));
      expect(m.loQueDejaEnTuCasa(_org('gr.ufa'), Salio.gana, titulo: true), isNot(contains('dos disciplinas')));
    });

    test('irte con los de enfrente: liga y deporte nuevos el mismo día', () {
      final m = _en('UFA')..money = 0;
      final o = _org('gr.oni');
      final t = m.irteALaCasaDeEnfrente(o);
      expect(t, contains(o.nombre));
      expect(m.currentLeague, isNull);
      expect(m.deportePrincipal, Deporte.sinGi);
      expect(m.fichaDe(Deporte.sinGi).contrato!.org, 'gr.oni');
      expect(m.laCasa!.clave, 'ONI');
      expect(m.loTuyoCon('UFA').saldo, lessThan(0));
    });
  });

  test('tres años con dos deportes en la casa: nada se queda colgado', () {
    for (final liga in const ['UFA', 'ONI']) {
      final m = _en(liga);
      final o = m.lasOtrasDeTuCasa.first;
      m.pedirALaCasa(o, PideALaCasa.especial);
      for (int i = 0; i < 540; i++) {
        _pasan(m, 1);
        for (final s in [...m.losDeportes.abiertas]) {
          if (s.propuesta != null && m.trabaParaFirmar(s) == null) m.firmarPropuesta(s);
        }
        final sf = m.scheduledFight;
        if (sf != null && m.weeksUntilFight() <= 0) {
          // Aquí no se pelea: la noche pasa y sigue la vida.
          m.scheduledFight = null;
        }
        if (m.segundaFecha != null && m.scheduledFight != null) {
          expect(m.faltanPara(m.segundaFecha!), greaterThanOrEqualTo(m.faltanPara(m.scheduledFight!)));
        }
        if (m.viveDeOtroDeporte) expect(m.currentLeague, isNull);
      }
    }
  });
}
