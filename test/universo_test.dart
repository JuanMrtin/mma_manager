// Las carreras de la especificación, de punta a punta: vivir de otro deporte,
// cambiar, pedir permiso, ir con tu país y lo que te dan por ello.
// (lib/vivir_del_deporte.dart, permisos.dart, cambio_de_deporte.dart,
// seleccion.dart, honores.dart)
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/honores.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/permisos.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/seleccion.dart';
import 'package:mma_manager/transferencias.dart';
import 'package:mma_manager/universo.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

OrgDeporte _org(String c) => orgDeDeporte(c)!;
League _liga(String c) => availableLeagues.firstWhere((l) => l.acronym == c);

void _gana(Manager m, String org, int puesto, {int hace = 0, bool juegos = false}) {
  final o = _org(org);
  final f = m.fichaDe(o.deporte), cat = disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass);
  final gente = m.mundoDeDeportes.gente[o.deporte]!;
  for (int i = 0; i < 4; i++) {
    f.combates.add(CombateDeporte(cuando: m.mesDeHoy - hace, org: org, cat: cat, rivalId: gente[i].id, rival: gente[i].nombre, salio: i == 3 && puesto > 1 ? Salio.pierde : Salio.gana, como: 'ippon'));
  }
  f.combates.sort((a, b) => a.cuando.compareTo(b.cuando));
  f.titulos.add(TituloDeporte(org, cat, m.mesDeHoy - hace, hasta: m.mesDeHoy - hace, torneo: true, puesto: puesto, juegos: juegos));
}

/// Un campeón de la UFA con contrato en vigor.
Manager _campeonDeLaUfa() {
  final m = vidaEn(Deporte.jiujitsu, edad: 27, base: 78);
  m.pasarAVivirDe(null);
  m.universo.jaula = 100;
  m.firmarCon(_liga('UFA'), peleas: 4, bolsa: 300000);
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..currentFighter.rank = 0
    ..promoterSatisfaction = 60;
  return m;
}

Future<Manager> _guardarYAbrir(Manager m) async {
  await SaveGame.save(m);
  return (await SaveGame.load())!;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(11);
  });
  tearDown(() => sembrarAzar(null));

  group('vivir de otro deporte', () {
    test('un judoka de 16: ni contratos, ni representantes, ni la jaula', () {
      final m = vidaEn(Deporte.judo, edad: 16);
      expect(m.esMenor, isTrue);
      expect(m.trabaPara(orgsDe(Deporte.boxeo).first), contains('16 años'));
      final j = JuegaSolo(m, 1)..anos(1);
      expect(m.isProfessional, isFalse);
      expect(m.currentLeagueOffer, isNull);
      expect(m.agentContract, isNull);
      expect(m.fichaDe(Deporte.judo).total, greaterThan(3), reason: 'compite de verdad');
      expect(m.currentFighter.history, isEmpty, reason: 'su récord de judo no es el de la jaula');
      expect(j.parados, 0);
    });

    test('en cualquiera de los 21 se empieza y hay a dónde ir', () {
      for (final d in Deporte.values) {
        final m = vidaEn(d, edad: edadMinimaEn(d));
        expect(m.deportePrincipal, d);
        final p = m.siguientePasoEn(d);
        expect(p, isNotNull, reason: d.name);
        expect([for (final o in orgsDe(d)) if (m.trabaPara(o) == null && m.loQuePide(o).every((r) => r.tienes)) o], isNotEmpty, reason: '${d.name}: por algún sitio se entra');
        expect(m.viveDeOtroDeporte, isTrue);
      }
    });

    test('lo que no se entrena se oxida con un suelo, y vuelve antes', () {
      final m = vidaEn(Deporte.boxeo, edad: 20, base: 70);
      final f = m.currentFighter;
      final String k = f.subSkills.keys.firstWhere((k) => !disciplina(Deporte.boxeo).cuenta.containsKey(k) && f.subSkills[k]! > 40);
      final int antes = f.subSkills[k]!;
      for (int i = 0; i < 240; i++) {
        m.mesDeVivirDelDeporte(Random(i));
        m.pendingEvent = null;
        m.universo.oferta = null;
      }
      expect(f.subSkills[k]!, lessThan(antes));
      expect(f.subSkills[k]!, greaterThanOrEqualTo((antes * kSueloDelOlvido).floor() - 1));
      expect(m.factorDeTuDeporte(k), greaterThan(0.18), reason: 'lo que ya se tuvo se recupera antes');
    });

    test('se guarda y se vuelve a abrir igual', () async {
      final m = vidaEn(Deporte.libre, edad: 19);
      JuegaSolo(m, 3).anos(1);
      m.universo
        ..permisos.add(Permiso('UFA', grupo: Grupo.suelo, condiciones: {Condicion.parte}))
        ..plazas['libre|2028'] = ViaDePlaza.ranking
        ..honores.add(Honor('x', TipoDeHonor.pais, 'T', quien: 'q', motivo: 'm', cuando: 5, rechazado: true));
      final o = await _guardarYAbrir(m);
      expect(o.deportePrincipal, Deporte.libre);
      expect('${o.universo.toJson()}', '${m.universo.toJson()}');
      expect(o.fichaDe(Deporte.libre).record, m.fichaDe(Deporte.libre).record);
    });

    test('tres derrotas cierran puertas, pero queda por dónde volver', () {
      final m = vidaEn(Deporte.boxeo, edad: 24, base: 82);
      final f = m.fichaDe(Deporte.boxeo)..hecho = 80;
      for (int i = 0; i < 6; i++) {
        f.combates.add(CombateDeporte(cuando: m.mesDeHoy - 6 + i, org: 'bx.meridiano', rival: 'R$i', salio: i < 3 ? Salio.gana : Salio.pierde));
      }
      expect(m.vienesDeCaer(_org('bx.meridiano')), isTrue);
      final p = m.siguientePasoEn(Deporte.boxeo)!;
      expect(p.ya, isTrue);
      expect(m.vienesDeCaer(p.org), isFalse);
      for (int i = 0; i < 14; i++) {
        m.month++;
        if (m.month > 12) {
          m.month = 1;
          m.year++;
        }
      }
      expect(m.vienesDeCaer(_org('bx.meridiano')), isFalse, reason: 'al año se olvida');
    });
  });

  group('cambiar de deporte', () {
    test('del ring a la jaula: se negocia, se firma y se empieza de nuevo', () {
      final m = vidaEn(Deporte.boxeoAmateur, edad: 23, base: 80);
      _gana(m, 'ba.mundial', 1, hace: 5);
      m.currentFighter.socialMediaFollowers = 900000;
      m.laJaulaTeLlama(_liga('UFA'), Random(1));
      expect(m.pendingEvent!.title, 'Una llamada de la jaula');
      m.decidir(0);
      final o = m.universo.oferta!;
      expect(m.loQuePuedesPedirAlCambiar, contains(PideAlCambiar.libertad), reason: 'la UFA lo quiere todo para ella');
      for (int i = 0; i < 3 && m.universo.oferta != null && m.loQuePuedesPedirAlCambiar.isNotEmpty; i++) {
        m.pedirAlCambiar(m.loQuePuedesPedirAlCambiar.first, rng: Random(i + 3));
      }
      if (m.universo.oferta == null) return;
      m.aceptarElCambio();
      expect(m.isProfessional, isTrue);
      expect(m.currentLeague!.acronym, 'UFA');
      expect(m.fightsLeftOnContract, o.peleas);
      expect(m.deportePrincipal, isNull);
      expect(m.castigoPorVenirDeFuera, greaterThan(0.05), reason: 'ser campeón de boxeo no enseña a que te derriben');
      expect(m.fichaDe(Deporte.boxeoAmateur).titulos, isNotEmpty, reason: 'lo ganado, ganado está');
      final double antes = m.universo.jaula;
      m.trasPelearEnLaJaula();
      expect(m.universo.jaula, greaterThan(antes));
    });

    test('con un contrato en exclusiva no se cambia así como así', () {
      final m = vidaEn(Deporte.boxeo, edad: 25, base: 80);
      m.fichaDe(Deporte.boxeo).contrato = ContratoDeporte('bx.consejo', quedan: 3, bolsa: 10000, exclusiva: true, hasta: m.mesDeHoy + 12);
      m.laJaulaTeLlama(_liga('PFC'), Random(1));
      expect(m.trabaParaDejarTuDeporte, contains('exclusiva'));
      m.aceptarElCambio();
      expect(m.isProfessional, isFalse);
      expect(m.deportePrincipal, Deporte.boxeo);
    });

    test('de la jaula a otro sitio: con contrato no, y comprar la salida se paga', () {
      final m = _campeonDeLaUfa();
      expect(m.trabaParaVivirDe(Deporte.sinGuantes), contains('contrato'));
      m.money = m.loQueCuestaIrte + 1000;
      m.comprarTuSalida();
      expect(m.money, closeTo(1000, 1));
      expect(m.currentLeague, isNull);
      expect(m.trabaParaVivirDe(Deporte.jiujitsu), isNull);
      m.vivirDe(Deporte.jiujitsu);
      expect(m.deportePrincipal, Deporte.jiujitsu);
      expect(m.universo.etapas.length, 3);
    });
  });

  group('los permisos', () {
    test('campeón de la UFA: sin guantes hay que preguntar, y se explican los seis porqués', () {
      final m = _campeonDeLaUfa();
      final o = orgsDe(Deporte.sinGuantes).firstWhere((o) => o.nivel == NivelDeOrg.mundial);
      expect(m.pidePermisoPara(o), isTrue);
      final a = m.analizarPermiso(o);
      expect(a.lineas, hasLength(6));
      expect(a.veredicto, Veredicto.no);
      expect(a.motivo, isNotEmpty);
      m.pedirPermiso(o);
      expect(m.permisoPara(o), isNull);
      expect(m.acabasDePreguntar(o), isTrue);
    });

    test('para el suelo es más fácil, y las condiciones se cumplen', () {
      final m = _campeonDeLaUfa()
        ..promoterSatisfaction = 95
        ..currentFighter.rank = 8
        ..weeksSinceLastFight = 120;
      final o = orgsDe(Deporte.sinGi).firstWhere((o) => o.nivel == NivelDeOrg.mundial);
      final a = m.analizarPermiso(o);
      expect(a.veredicto, isNot(Veredicto.no));
      final int quedaban = m.fightsLeftOnContract;
      m.pedirPermiso(o);
      expect(m.permisoPara(o), isNotNull);
      expect(m.fightsLeftOnContract, quedaban + (a.condiciones.contains(Condicion.otraPelea) ? 1 : 0));
      m.gastarPermiso(o);
      expect(m.permisoPara(o), isNull, reason: 'era por una vez');
    });

    test('una promotora pequeña no se mete en lo que haces', () {
      final m = _campeonDeLaUfa();
      m.currentLeague = availableLeagues.where((l) => l.prestige > 0 && l.prestige < 40).first;
      expect(m.tuExclusividad, Exclusividad.abierta);
      expect(m.pidePermiso(Deporte.boxeo), isFalse);
    });

    test('en el ranking de judo, a golpes no: y si vas igual, te suspenden', () {
      final m = vidaEn(Deporte.judo, edad: 22, base: 78);
      _gana(m, 'jd.circuito', 1, hace: 2);
      final o = orgsDe(Deporte.boxeo).firstWhere((o) => o.nivel == NivelDeOrg.internacional);
      expect(m.loQueDiceLaFederacion(o), contains('norma'));
      m.sancionarEnJudo();
      expect(m.trabaPara(_org('jd.nacional')), contains('suspendido'));
    });
  });

  group('tu país', () {
    test('la fama no lleva a Los Juegos: hace falta plaza, y la plaza se gana', () {
      final m = vidaEn(Deporte.judo, edad: 24, base: 82)
        ..year = 2028
        ..month = 3
        ..currentFighter.socialMediaFollowers = 9000000;
      final o = _org('jd.mundial');
      expect(m.sonLosJuegos(o), isTrue);
      expect(m.trabaDeLaSeleccion(o), contains('plaza'));
      expect(m.loQuePide(o).where((r) => !r.tienes), isNotEmpty);
      m.universo.plazas['judo|2028'] = ViaDePlaza.ranking;
      expect(m.trabaDeLaSeleccion(o), isNull);
      expect(m.loQuePide(o).where((r) => !r.tienes), isEmpty);
    });

    test('con podio en el mundial del año anterior, la plaza llega en enero', () {
      final m = vidaEn(Deporte.judo, edad: 24, base: 86)
        ..year = 2027
        ..month = 6;
      m.abrirLosDeportes();
      m.fichaDe(Deporte.judo).hecho = 95;
      _gana(m, 'jd.mundial', 2);
      m
        ..year = 2028
        ..month = 1;
      m.mundoDeDeportes.gente[Deporte.judo]!.removeWhere((a) => a.pais == 'España');
      m.pendingEvent = null;
      m.mesDeLaSeleccion(Random(1));
      expect(m.plazaPara(Deporte.judo, 2028), ViaDePlaza.mundial);
    });

    test('decir que no a la lista es quedarse fuera un año', () {
      final m = vidaEn(Deporte.judo, edad: 22, base: 84)..month = 1;
      m.fichaDe(Deporte.judo).hecho = 90;
      _gana(m, 'jd.nacional', 1, hace: 2);
      m.mundoDeDeportes.gente[Deporte.judo]!.removeWhere((a) => a.pais == 'España');
      m.pendingEvent = null;
      m.mesDeLaSeleccion(Random(1));
      expect(m.pendingEvent?.title, 'Tu nombre en la lista');
      m.decidir(1);
      expect(m.trabaDeLaSeleccion(_org('jd.continental')), contains('seleccionador'));
    });
  });

  group('los honores', () {
    test('un título no trae una medalla del país; una vida entera, sí', () {
      final m = vidaEn(Deporte.judo, edad: 31, base: 84);
      _gana(m, 'jd.mundial', 1, hace: 4);
      expect(m.sumaDeTusPilares, lessThan(Escalon.oro.suma), reason: 'uno solo no basta');
      for (final h in [130, 118, 106, 94, 82, 70, 58, 46, 34, 22]) {
        _gana(m, 'jd.mundial', 1, hace: h);
        _gana(m, 'jd.continental', 1, hace: h + 2);
      }
      _gana(m, 'jd.mundial', 1, hace: 60, juegos: true);
      m.currentFighter.socialMediaFollowers = 1500000;
      expect(m.anosCompitiendo, greaterThanOrEqualTo(10));
      expect(m.sumaDeTusPilares, greaterThan(Escalon.oro.suma));
      // Escalón a escalón y con años entre uno y otro.
      final vistos = <String>[];
      for (int i = 0; i < 14; i++) {
        m
          ..year += 1
          ..month = 12
          ..pendingEvent = null;
        m.mesDeLosHonores(Random(i));
        final int van = m.year;
        // Si acaba de salir otra decisión, esta espera unos días.
        for (int k = 0; k < 14 && m.pendingEvent?.title != 'Un sobre del ministerio' && m.pendingEvent?.title != 'Una carta con escudo'; k++) {
          m
            ..pendingEvent = null
            ..advanceWeek();
        }
        m
          ..year = van
          ..month = 12;
        final e = m.pendingEvent;
        if (e != null) {
          vistos.add(e.title);
          m.decidir(0);
        }
      }
      final pais = [for (final h in m.honores) if (h.tipo == TipoDeHonor.pais) h];
      expect(pais.length, greaterThanOrEqualTo(4));
      expect(pais.map((h) => h.clave).toSet(), hasLength(pais.length), reason: 'ninguno dos veces');
      for (int i = 1; i < pais.length; i++) {
        expect(pais[i].cuando - pais[i - 1].cuando, greaterThanOrEqualTo(kMesesEntreHonores));
      }
      expect(vistos, contains('Una carta con escudo'));
      // Queda para siempre, también en la vitrina y en la memoria del mundo.
      m.ponerAlDiaLaVitrina();
      expect(m.vitrina.todas.where((p) => p.id.startsWith('h|')), isNotEmpty);
      expect(m.archivo.hechos.where((h) => h.datos['que'] == 'honor').map(m.cronicaDe), everyElement(contains('reconocimiento')));
    });

    test('lo que se rechaza también queda escrito', () {
      final m = vidaEn(Deporte.judo, edad: 31, base: 84);
      for (int h = 10; h < 140; h += 12) {
        _gana(m, 'jd.mundial', 1, hace: h);
      }
      m.universo.honores.add(Honor('pais.mencion', TipoDeHonor.pais, 'M', quien: 'q', motivo: 'm', cuando: m.mesDeHoy - 60));
      m.month = 12;
      for (int i = 0; i < 40 && m.pendingEvent == null; i++) {
        m.mesDeLosHonores(Random(i));
      }
      m.decidir(1);
      expect(m.honores.last.rechazado, isTrue);
      expect(m.tieneHonor('pais.bronce'), isTrue);
      expect(m.siguienteEscalon, Escalon.plata);
    });

    test('la fama y lo que ganas van por separado', () {
      final a = vidaEn(Deporte.judo, edad: 28, base: 84), b = vidaEn(Deporte.judo, edad: 28, base: 60);
      for (final h in [6, 18, 30, 42]) {
        _gana(a, 'jd.mundial', 1, hace: h);
      }
      a.currentFighter.socialMediaFollowers = 9000;
      b.currentFighter.socialMediaFollowers = 8000000;
      expect(a.comoTeConocen, contains('Campeón'));
      expect(b.comoTeConocen, contains('mediática'));
      expect(b.votosEnElSalon(Deporte.judo), 0, reason: 'al salón no se entra por seguidores');
      expect(a.votosEnElSalon(Deporte.judo), greaterThan(60));
    });

    test('los libros de cada deporte tienen dueño, y puedes ser tú', () {
      final m = vidaEn(Deporte.judo, edad: 30, base: 84);
      expect(m.librosDe(Deporte.judo).length, greaterThanOrEqualTo(4));
      expect(m.librosDe(Deporte.judo).any((l) => l.tuyo), isFalse);
      for (int h = 1; h < 30; h++) {
        _gana(m, 'jd.mundial', 1, hace: h * 12);
      }
      expect(m.librosDe(Deporte.judo).first.tuyo, isTrue);
    });
  });
}
