// Las situaciones extraordinarias, recorridas enteras: cada una sale con la vida
// que pide, cada opción cambia algo, y lo que vuelve años después también
// (lib/historias_del_universo.dart).
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/historias_del_universo.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/seleccion.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/universo.dart';
import 'package:mma_manager/vivir_del_deporte.dart';

import 'apoyo/vida_de_deporte.dart';

void _gana(Manager m, String org, int puesto, {int hace = 0, bool juegos = false, int? contra}) {
  final o = orgDeDeporte(org)!;
  final f = m.fichaDe(o.deporte), cat = disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass);
  final gente = m.mundoDeDeportes.gente[o.deporte]!;
  for (int i = 0; i < 4; i++) {
    final a = contra == null ? gente[i] : gente[contra];
    f.combates.add(CombateDeporte(cuando: m.mesDeHoy - hace, org: org, cat: cat, rivalId: a.id, rival: a.nombre, salio: i == 3 && puesto > 1 ? Salio.pierde : Salio.gana, como: 'ippon'));
  }
  f.titulos.add(TituloDeporte(org, cat, m.mesDeHoy - hace, hasta: m.mesDeHoy - hace, torneo: disciplina(o.deporte).formato == Formato.torneo, puesto: puesto, juegos: juegos));
}

Manager _judo(int edad, {int base = 80}) {
  final m = vidaEn(Deporte.judo, edad: edad, base: base)..money = 20000;
  m.fichaDe(Deporte.judo)
    ..hecho = 90
    ..cima = 90;
  m.currentFighter.socialMediaFollowers = 40000;
  return m;
}

Manager _boxeo(int edad) {
  final m = vidaEn(Deporte.boxeo, edad: edad, base: 84)..money = 20000;
  final f = m.fichaDe(Deporte.boxeo)
    ..hecho = 95
    ..cima = 95;
  final gente = m.mundoDeDeportes.gente[Deporte.boxeo]!;
  for (int i = 0; i < 9; i++) {
    f.combates.add(CombateDeporte(cuando: m.mesDeHoy - 20 + i * 2, org: 'bx.meridiano', rivalId: gente[i].id, rival: gente[i].nombre, salio: Salio.gana));
  }
  m.currentFighter.socialMediaFollowers = 60000;
  return m;
}

/// Alguien que ya pelea en la jaula y viene (o no) de otro sitio.
Manager _jaula(int edad, {Deporte de = Deporte.judo, String liga = 'PFC'}) {
  final m = de == Deporte.boxeo ? _boxeo(edad) : _judo(edad);
  if (de == Deporte.judo) _gana(m, 'jd.nacional', 1, hace: 60);
  m
    ..pasarAVivirDe(null)
    ..firmarCon(availableLeagues.firstWhere((l) => l.acronym == liga), peleas: 4, bolsa: 20000)
    ..scheduledFight = null
    ..currentOffer = null;
  m.currentFighter
    ..rank = 4
    ..wins = 14;
  return m;
}

/// La vida que pide cada una.
Manager _para(Extraordinaria x) {
  final Manager m = switch (x) {
    Extraordinaria.laResidencia => _judo(17),
    Extraordinaria.laMatricula => _judo(18),
    Extraordinaria.unaSemanaCon || Extraordinaria.enLaPercha => _jaula(27),
    Extraordinaria.unaMasDeBlanco || Extraordinaria.elDelFondo => _jaula(33),
    Extraordinaria.sinGolpes => _jaula(37),
    Extraordinaria.elGimnasioDeAntes => _jaula(29, de: Deporte.boxeo),
    Extraordinaria.cinturonSinDueno || Extraordinaria.noCogeElTelefono || Extraordinaria.seHaCaidoUno || Extraordinaria.cobrarLaMitad => _boxeo(25),
    Extraordinaria.yaNoLlegas => _judo(35),
    Extraordinaria.superpelea => vidaEn(Deporte.sinGi, edad: 26, base: 84),
    Extraordinaria.otroHimno || Extraordinaria.elSparringDelOtro => _judo(24, base: 76),
    _ => _judo(27),
  };
  m
    ..asegurarLosTuyos()
    ..fatigue = 10;
  final y = m.fichaDe(m.deportePrincipal ?? Deporte.judo);
  switch (x) {
    case Extraordinaria.laResidencia || Extraordinaria.otroEscudo || Extraordinaria.unDeporteQueNadieVe || Extraordinaria.plazaFija || Extraordinaria.dondeNacio || Extraordinaria.yaNoLlegas:
      _gana(m, 'jd.nacional', 1, hace: 8);
      for (final h in [14, 20, 26]) {
        _gana(m, 'jd.circuito', 1, hace: h);
      }
    case Extraordinaria.otroHimno || Extraordinaria.elSparringDelOtro:
      if (x == Extraordinaria.elSparringDelOtro) {
        for (final h in [14, 20, 26]) {
          _gana(m, 'jd.nacional', 2, hace: h);
        }
      }
      for (final a in m.compatriotas(Deporte.judo)) {
        a.nivel = 97;
      }
    case Extraordinaria.contratoConFecha:
      m
        ..year = 2028
        ..month = 2;
      m.universo.plazas['judo|2028'] = ViaDePlaza.ranking;
    case Extraordinaria.noBajarse:
      _gana(m, 'jd.nacional', 2);
    case Extraordinaria.elMesDespues:
      _gana(m, 'jd.mundial', 1, juegos: true);
    case Extraordinaria.cuatroAnosMas:
      m
        ..year = 2028
        ..month = 9;
      for (final h in [14, 20, 26, 32, 38]) {
        _gana(m, 'jd.nacional', 1, hace: h);
      }
    case Extraordinaria.superpelea:
      y.hecho = 80;
      _gana(m, 'gr.mundial', 1, hace: 5);
    case Extraordinaria.enLaPercha:
      for (int i = 0; i < 10; i++) {
        if (++m.month > 12) {
          m
            ..month = 1
            ..year += 1;
        }
      }
    case Extraordinaria.unaSemanaCon:
      m.bonusReputation = 60;
    case Extraordinaria.sinGolpes:
      m.currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.hombro, InjurySeverity.moderada));
    case Extraordinaria.elGimnasioDeAntes:
      for (int i = 0; i < 24; i++) {
        if (++m.month > 12) {
          m
            ..month = 1
            ..year += 1;
        }
      }
      m.currentFighter.age = 29;
    case Extraordinaria.dosVecesElMejor:
      _gana(m, 'jd.mundial', 1, hace: 5);
      _gana(m, 'sb.mundial', 1, hace: 9);
    case Extraordinaria.laCamisetaDelReves:
      m.universo.pasado['veces|judo'] = 2;
    case Extraordinaria.elMismoOtraVez:
      _gana(m, 'jd.nacional', 2, hace: 4, contra: 5);
    case Extraordinaria.elDelFondo || Extraordinaria.loHaDichoEl:
      for (final h in [4, 16, 28, 40, 52]) {
        _gana(m, 'jd.mundial', 1, hace: h);
      }
    case Extraordinaria.cobrarLaMitad:
      y.contrato = ContratoDeporte('bx.meridiano', quedan: 3, bolsa: 4000, hasta: m.mesDeHoy + 20);
    case Extraordinaria.campeonDeQue:
      m.currentFighter.socialMediaFollowers = 900000;
    case Extraordinaria.elHombro:
      _gana(m, 'jd.nacional', 1, hace: 8);
      m.injuredWeeks = 40;
    default:
      break;
  }
  return m;
}

/// Todo lo que una decisión puede haber cambiado.
String _huella(Manager m) {
  final f = m.currentFighter;
  return jsonEncode([
    m.money, f.morale, f.discipline, m.fatigue, f.socialMediaFollowers, f.subSkills, f.cardio, f.power, f.chin, f.injuryProneness, f.potentialCap, m.injuredWeeks, m.currentLeague?.acronym,
    m.paisDelJugador, m.ahijado, m.deportePrincipal?.name, m.promoterSatisfaction, m.fightsLeftOnContract,
    {for (final e in m.casa.gestos.entries) e.key.name: e.value}, {for (final e in m.casa.manera.entries) e.key.name: e.value}, [for (final c in m.casa.estan) c.cerca],
    [for (final p in m.consecuencias.pagos) [p.concepto, p.alMes]], [for (final r in m.consecuencias.rachas) [r.porque, r.porCiento]], [for (final r in m.consecuencias.animo) r.porque],
    m.losDeportes.solicitudes.length, m.scheduledFight?.opponent.name, m.parado?.hasta, m.universo.sanciones.length, m.universo.plazas.length,
    [for (final d in m.deportesTocados) [d.hecho.toStringAsFixed(1), d.dedicas, d.maestro, d.contrato?.bolsa]],
  ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  for (final x in Extraordinaria.values) {
    test('${x.name}: sale, y cada opción deja algo', () {
      int opciones = 2;
      final titulos = <String>{};
      for (int via = 0; via < opciones; via++) {
        for (final semilla in [1, 2, 3, 4]) {
          sembrarAzar(semilla * 7);
          final m = _para(x);
          m.pendingEvent = null;
          final e = m.situacion(x, Random(semilla));
          expect(e, isNotNull, reason: '${x.name}: no sale con la vida que pide');
          opciones = e!.optionC == null ? 2 : 3;
          titulos.add(e.title);
          for (final o in [e.optionA, e.optionB, ?e.optionC]) {
            expect(o.length, lessThanOrEqualTo(48), reason: o);
          }
          final String antes = _huella(m);
          final String r = [e.onOptionA, e.onOptionB, ?e.onOptionC][via](m);
          expect(r.trim(), isNotEmpty);
          expect(r, isNot(contains('null')), reason: r);
          expect(r, isNot(contains('Sin consecuencias')), reason: r);
          expect(_huella(m), isNot(antes), reason: '${x.name}, opción $via: no cambia nada');
          expect(m.yaPaso(x), isTrue);
          expect(m.situacion(x, Random(semilla)), isNull, reason: 'una vez por carrera');
          // Lo que vuelve.
          final int? cuando = m.universo.pasado['eco.${x.name}'];
          if (cuando == null) continue;
          m
            ..pendingEvent = null
            ..injuredWeeks = 0
            ..scheduledFight = null
            ..consecuencias.pausa = null;
          m.losDeportes.solicitudes.clear();
          for (int i = m.mesDeHoy; i < cuando; i++) {
            if (++m.month > 12) {
              m
                ..month = 1
                ..year += 1;
            }
          }
          for (int k = 0; k < 3; k++) {
            final v = m.ecoDe(x, via, Random(semilla));
            if (v == null) break;
            if (k > 0 && [v.optionA, v.optionB, ?v.optionC].length <= k) break;
            final String a = _huella(m);
            final String t = [v.onOptionA, v.onOptionB, ?v.onOptionC][k](m);
            expect(t.trim(), isNotEmpty);
            expect(t, isNot(contains('Sin consecuencias')), reason: t);
            expect(_huella(m), isNot(a), reason: '${x.name}, vuelve ($via), opción $k: no cambia nada');
            m.universo.pasado.remove('fase.chaval');
          }
        }
      }
      expect(titulos, isNotEmpty);
    });
  }

  test('lo que dice la frase, pasa', () {
    sembrarAzar(5);
    final h = _para(Extraordinaria.otroHimno);
    final String antes = h.paisDelJugador;
    h.situacion(Extraordinaria.otroHimno, Random(1))!.onOptionA(h);
    expect(h.paisDelJugador, isNot(antes));
    expect(h.puestoEnTuPais(Deporte.judo), 1, reason: 'allí es el primero');
    expect(h.trabaDeLaSeleccion(orgDeDeporte('jd.continental')!), isNotNull, reason: 'el papel tarda un año');

    final c = _para(Extraordinaria.contratoConFecha);
    c.situacion(Extraordinaria.contratoConFecha, Random(1))!.onOptionA(c);
    expect(c.plazaPara(Deporte.judo, 2028), isNull);
    expect(c.isProfessional && c.currentLeague != null && c.deportePrincipal == null, isTrue);

    final s = _para(Extraordinaria.sinGolpes);
    s.situacion(Extraordinaria.sinGolpes, Random(1))!.onOptionA(s);
    expect(s.currentLeague, isNull);
    expect(s.deportePrincipal, Deporte.sinGi);

    final d = _para(Extraordinaria.seHaCaidoUno);
    d.situacion(Extraordinaria.seHaCaidoUno, Random(1))!.onOptionA(d);
    expect(d.scheduledFight, isNotNull);
    expect(d.weeksUntilFight(), lessThanOrEqualTo(6));

    final b = _para(Extraordinaria.noBajarse);
    final int p = b.fichaDe(Deporte.judo).titulos.last.puesto;
    b.situacion(Extraordinaria.noBajarse, Random(1))!.onOptionA(b);
    expect(b.fichaDe(Deporte.judo).titulos.last.puesto, p, reason: 'protestar no da el oro');
    expect(b.trabaPara(orgDeDeporte('jd.nacional')!), contains('suspendido'));
  });

  test('la superpelea: uno contra uno, con su bolsa y sin medalla', () {
    sembrarAzar(9);
    final m = _para(Extraordinaria.superpelea);
    m.situacion(Extraordinaria.superpelea, Random(1))!.onOptionA(m);
    final s = m.losDeportes.abiertas.first;
    expect(s.propuesta!.rivalId, greaterThan(0));
    m.firmarPropuesta(s);
    expect(m.scheduledFight!.opponent.name, s.propuesta!.rival);
    m.scheduledFight!
      ..targetWeek = m.week
      ..targetMonth = m.month
      ..targetYear = m.year;
    final int medallas = m.fichaDe(Deporte.soloSumision).titulos.length, dinero = m.money;
    final c = m.jugarElTorneoSolo(rng: Random(2));
    expect(c.suelta, isTrue);
    expect(c.hechos, hasLength(1));
    m.cerrarElTorneo(c, rng: Random(2));
    expect(m.fichaDe(Deporte.soloSumision).titulos, hasLength(medallas));
    expect(m.fichaDe(Deporte.soloSumision).total, 1);
    expect(m.money, greaterThan(dinero));
    expect(m.scheduledFight, isNull);
  });

  test('el chaval del fondo: le dejas tu número y acaba siendo campeón', () async {
    sembrarAzar(3);
    final m = _para(Extraordinaria.elDelFondo);
    m.situacion(Extraordinaria.elDelFondo, Random(1))!.onOptionA(m);
    final Fighter f = m.ahijadoDelMundo!;
    expect(f.age, lessThanOrEqualTo(21));
    final e = m.ecoDe(Extraordinaria.elDelFondo, 0, Random(1))!;
    expect(e.title, 'Su primera maleta');
    e.onOptionA(m);
    f.rank = 0;
    final g = m.ecoDe(Extraordinaria.elDelFondo, 0, Random(1))!;
    expect(g.title, 'Te busca entre el público');
    expect(m.linajes.alumnosDe(m.tuId), isNotEmpty, reason: 'queda como de tu escuela');
    g.onOptionA(m);
    expect(m.ecoDe(Extraordinaria.elDelFondo, 0, Random(1)), isNull);
  });

  test('salen solas, espaciadas, y ninguna dos veces', () {
    sembrarAzar(21);
    final m = vidaEn(Deporte.judo, edad: 17, base: 72, talento: 92);
    final j = JuegaSolo(m, 21)..anos(9);
    final van = [for (final x in Extraordinaria.values) if (m.yaPaso(x)) x];
    expect(van.length, inInclusiveRange(3, 16), reason: '$van');
    expect(j.sucesos.values.every((n) => n < 40), isTrue);
  });
}
