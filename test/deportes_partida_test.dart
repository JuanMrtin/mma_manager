// Los otros deportes dentro de la partida (lib/deportes_de_la_partida.dart) y
// las decisiones que traen (lib/historias_de_deportes.dart): lo que se firma se
// pelea, lo que se paga se paga una vez y lo que dice la frase, pasa.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/historias_de_deportes.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/vida.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir([String cual = 'peleador']) async {
  sembrarAzar(5);
  final bytes = File('test/partidas/v8/$cual.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..injuredWeeks = 0
    ..money = 400000;
  m.asegurarLosTuyos();
  m.abrirLosDeportes();
  return m;
}

OrgDeporte _org(String c) => orgDeDeporte(c)!;

/// Una propuesta de [o] sobre la mesa, sin esperar a que contesten.
Solicitud _mesa(Manager m, String o) => m.queTeLlamen(_org(o));

void _hastaLaNoche(Manager m) {
  final sf = m.scheduledFight!;
  sf
    ..targetWeek = m.week
    ..targetMonth = m.month
    ..targetYear = m.year;
}

int _cat(Manager m, Deporte d) => disciplina(d).categoriaPara(m.currentFighter.weightClass);

/// Un título o una medalla en un deporte, ya en tu ficha.
FichaDeporte _conHistorial(Manager m, Deporte d, {int ganados = 8, bool campeon = false, String org = '', int puesto = 1}) {
  final f = m.fichaDe(d)
    ..hecho = 60
    ..cima = 60
    ..desde = m.mesDeHoy - 30
    ..dedicas = 1;
  final gente = m.mundoDeDeportes.gente[d]!;
  for (int i = 0; i < ganados; i++) {
    f.combates.add(CombateDeporte(cuando: m.mesDeHoy - 20 + i, org: orgsDe(d).first.clave, cat: _cat(m, d), rivalId: gente[i].id, rival: gente[i].nombre, salio: Salio.gana, como: 'Decisión dividida', asalto: 3, antes: false, cobro: 100, donde: ''));
  }
  if (org.isNotEmpty) {
    f.titulos.add(TituloDeporte(org, _cat(m, d), m.mesDeHoy - 6, hasta: campeon ? 0 : m.mesDeHoy - 6, torneo: !campeon, puesto: puesto));
    if (campeon) m.mundoDeDeportes.seSienta(_org(org), _cat(m, d), m.idDe(m.currentFighter), m.currentFighter.name, m.mesDeHoy - 6);
  }
  return f;
}

void main() {
  tearDown(() => sembrarAzar(null));

  group('buscar, hablar y firmar', () {
    test('donde se entra pagando hay sitio; se paga la inscripción una vez y hay fecha', () async {
      final m = await _abrir();
      final s = m.buscarEn(_org('jd.ciudad'), Via.tu);
      while (s.propuesta == null && s.estado.abierta) {
        m.avanceDeLosDeportes();
        m.week++;
      }
      expect(s.propuesta, isNotNull);
      final int antes = m.money;
      expect(m.trabaParaFirmar(s), isNull);
      m.firmarPropuesta(s);
      expect(antes - m.money, _org('jd.ciudad').inscripcion);
      expect(m.esDiaDeTorneo, isTrue);
      expect(m.orgDeLaNoche!.clave, 'jd.ciudad');
      expect(m.scheduledFight!.targetMonth, isIn(_org('jd.ciudad').meses));
      // Una fecha a la vez.
      expect(m.trabaParaFirmar(_mesa(m, 'bx.barrio')), contains('No se puede estar en dos sitios'));
    });

    test('los noes tienen motivo, y dejan de molestarte un tiempo', () async {
      final m = await _abrir();
      final s = m.buscarEn(_org('jd.mundial'), Via.tu, rng: Random(1));
      for (int i = 0; i < 40 && s.estado.abierta; i++) {
        m.week++;
        m.avanceDeLosDeportes();
      }
      expect(s.estado, EstadoDeSolicitud.rechazada);
      expect(s.porque, isNotNull);
      expect(s.dicen, isNotEmpty);
      expect(m.trabaPara(_org('jd.mundial')), isNotNull);
      expect(m.loQuePide(_org('jd.mundial')).any((r) => !r.tienes), isTrue);
    });

    test('pedir puede salir bien o mal, y nunca dos veces lo mismo', () async {
      final m = await _abrir();
      bool sube = false, seCansan = false;
      for (int i = 0; i < 60; i++) {
        final s = _mesa(m, 'bx.plata')..paciencia = 2;
        for (final q in Pide.values) {
          final int b = s.propuesta?.bolsa ?? 0;
          if (!m.loQuePuedesPedir(s).contains(q)) continue;
          expect(m.pedir(s, q), isNotEmpty);
          expect(m.loQuePuedesPedir(s), isNot(contains(q)));
          if (q == Pide.dinero && (s.propuesta?.bolsa ?? 0) > b) sube = true;
        }
        if (s.propuesta == null) seCansan = true;
        m.dejarDeHablar(s);
      }
      expect(sube, isTrue);
      expect(seCansan, isTrue);
    });

    test('la bolsa que se enseña es la que se cobra, y se apunta una vez', () async {
      final m = await _abrir();
      final s = _mesa(m, 'bx.plata');
      final p = s.propuesta!;
      m.firmarPropuesta(s);
      _hastaLaNoche(m);
      final int mma = m.currentFighter.wins + m.currentFighter.losses, antes = m.money;
      final r = m.pelearBoxeo(rng: Random(4));
      final q = m.loQueQueda(_org('bx.plata'), p.bolsa + (r.gano ? p.prima : 0));
      m.resolverBoxeo(r);
      final c = m.fichaDe(Deporte.boxeo).combates;
      expect(c, hasLength(1));
      expect(m.scheduledFight, isNull);
      expect(m.currentFighter.wins + m.currentFighter.losses, mma, reason: 'no toca el récord de MMA');
      expect(c.single.cobro, q.neto);
      // Lo demás que mueve el dinero ese avance es pequeño.
      expect((m.money - antes - q.neto).abs(), lessThan(3000));
    });
  });

  group('el torneo', () {
    test('un oro va al tapiz, a la vitrina y da plaza para el de arriba', () async {
      final m = await _abrir();
      _conHistorial(m, Deporte.judo);
      expect(m.podioEn(_org('jd.nacional')), isFalse);
      m.firmarPropuesta(_mesa(m, 'jd.nacional'));
      _hastaLaNoche(m);
      final c = m.cuadroDeHoy(rng: Random(2));
      expect({for (final a in c.rivales) a.id}, hasLength(c.rivales.length));
      while (!c.acabado) {
        final x = m.siguienteCombate(c, rng: Random(c.hechos.length));
        x
          ..ganador = x.a
          ..acabado = true;
        c.hechos.add(x);
      }
      expect(c.puesto, 1);
      final r = m.cerrarElTorneo(c, rng: Random(2));
      expect(r.bien, isTrue);
      expect(m.scheduledFight, isNull);
      expect(m.podioEn(_org('jd.nacional')), isTrue);
      expect(m.mundoDeDeportes.trono('jd.nacional', c.cat)!.id, m.idDe(m.currentFighter));
      expect(m.fichaDe(Deporte.judo).combates.length, 8 + c.rivales.length);
      m.ponerAlDiaLaVitrina();
      expect(m.vitrina.de(m.tuId).any((p) => p.disciplina == 'judo' && p.detalle == 'oro'), isTrue);
      final int cuantas = m.vitrina.todas.length;
      m.ponerAlDiaLaVitrina();
      expect(m.vitrina.todas.length, cuantas, reason: 'no se duplica');
    });

    test('un torneo no se aplaza: o llegas o pierdes el sitio', () async {
      final m = await _abrir();
      m.firmarPropuesta(_mesa(m, 'jd.ciudad'));
      m.aplazarPelea(4);
      expect(m.scheduledFight, isNull);
    });

    test('si nace tu hijo esa semana, el torneo no se mueve: vas o te quedas', () async {
      for (final bool vas in [true, false]) {
        final m = await _abrir();
        m.firmarPropuesta(_mesa(m, 'jd.ciudad'));
        m.week = 15;
        _faltan(m, 4);
        final (int, int, int) cuando = (m.scheduledFight!.targetWeek, m.scheduledFight!.targetMonth, m.scheduledFight!.targetYear);
        m
          ..pendingEvent = null
          ..vida.estado = EstadoSentimental.casado
          ..vida.pareja = 'Lucía'
          ..vida.bebeEnCamino = 1;
        m.advanceWeek();
        final e = m.pendingEvent!;
        expect(e.title, 'Nace tu hijo la semana del torneo');
        expect(e.description, contains(_org('jd.ciudad').nombre));
        final String r = (vas ? e.onOptionA : e.onOptionB)(m);
        expect(r, isNot(contains('promotora')));
        expect(m.vida.hijos, 1);
        if (vas) {
          expect((m.scheduledFight!.targetWeek, m.scheduledFight!.targetMonth, m.scheduledFight!.targetYear), cuando);
        } else {
          expect(m.scheduledFight, isNull);
        }
      }
    });

    test('si te lesionas antes, es el torneo lo que se cae, no una pelea', () async {
      final m = await _abrir();
      m.firmarPropuesta(_mesa(m, 'jd.ciudad'));
      _faltan(m, 5);
      final String r = m.bajaPorEvento(10);
      expect(r, contains(_org('jd.ciudad').nombre));
      expect(r, isNot(contains('pelea')));
      expect(m.scheduledFight, isNull);
    });

    test('ir tocado baja lo tuyo y se acaba con el torneo', () async {
      final m = await _abrir();
      _conHistorial(m, Deporte.judo);
      final double sano = m.tuEnElTapiz(Deporte.judo).nivel;
      m.losDeportes.tocado = 2;
      expect(m.tuEnElTapiz(Deporte.judo).nivel, closeTo(sano - 8, 0.01));
      int rotos = 0;
      for (int i = 0; i < 30; i++) {
        m
          ..scheduledFight = null
          ..injuredWeeks = 0;
        m.firmarPropuesta(_mesa(m, 'jd.ciudad'));
        m.losDeportes.tocado = 2;
        _hastaLaNoche(m);
        m.cerrarElTorneo(m.jugarElTorneoSolo(rng: Random(i)), rng: Random(i));
        expect(m.losDeportes.tocado, 0);
        if (m.injuredWeeks > 12) rotos++;
      }
      expect(rotos, inInclusiveRange(8, 25));
    });
  });

  group('contratos y cinturones', () {
    test('la exclusiva cierra las demás puertas de ese deporte, y romperla cuesta', () async {
      final m = await _abrir();
      m.fichaDe(Deporte.boxeo).contrato = ContratoDeporte('bx.plata', quedan: 3, bolsa: 6000, prima: 0, exclusiva: true, hasta: m.mesDeHoy + 24);
      expect(m.trabaPara(_org('bx.barrio')), contains('exclusiva'));
      expect(m.trabaPara(_org('jd.ciudad')), isNull);
      final int antes = m.money;
      m.romperElContrato(Deporte.boxeo);
      expect(antes - m.money, 6000);
      expect(m.trabaPara(_org('bx.barrio')), isNull);
    });

    test('lo que se le da a otro deporte se le quita a la jaula, y no hay semana para dos', () async {
      final m = await _abrir();
      m.dedicarA(Deporte.judo, 2);
      m.dedicarA(Deporte.boxeo, 2);
      expect(m.fichaDe(Deporte.boxeo).dedicas, 2);
      expect(m.fichaDe(Deporte.judo).dedicas, 1);
      expect(m.cuantoDedicas, 3);
      m.elegirMaestro(Deporte.boxeo, 2);
      expect(m.costeDeLosMaestros(), kPrecioDelMaestro[2] * 2);
    });

    test('la promotora se entera si firmas a sus espaldas: multa y peor trato', () async {
      final m = await _abrir();
      if (m.currentLeague == null) return;
      final String org = m.currentLeague!.acronym;
      final antes = m.loTuyoCon(org).saldo;
      m.losDeportes.sinPermiso = 'bx.plata';
      m.firmarPropuesta(_mesa(m, 'bx.plata'));
      expect(m.loTuyoCon(org).saldo, lessThan(antes));
      expect(m.losDeportes.sinPermiso, isEmpty);
    });
  });

  test('todo se guarda y vuelve: ficha, conversaciones, fecha y mundo', () async {
    final m = await _abrir();
    _conHistorial(m, Deporte.judo, org: 'jd.nacional');
    m.dedicarA(Deporte.judo, 2);
    _mesa(m, 'kb.pabellones');
    m.firmarPropuesta(_mesa(m, 'jd.ciudad'));
    m.losDeportes
      ..tocado = 1
      ..gastados.add('jd.nacional|1')
      ..hechas.add('turista');
    m.pedirGuardadoDelMundo();
    await SaveGame.save(m);
    final o = (await SaveGame.load())!;
    expect(jsonEncode(o.losDeportes.toJson()), jsonEncode(m.losDeportes.toJson()));
    expect(o.scheduledFight!.orgDeporte, 'jd.ciudad');
    expect(o.esDiaDeTorneo, isTrue);
    expect(jsonEncode(o.mundoDeDeportes.toJson()), jsonEncode(m.mundoDeDeportes.toJson()));
  });

  test('una partida de antes abre los deportes sola y puede competir', () async {
    for (final c in ['peleador', 'campeon', 'entrenador', 'agente', 'promotor', 'retirado']) {
      final m = await _abrir(c);
      expect(m.mundoDeDeportes.vacio, isFalse, reason: c);
      expect(m.deportesTocados.length, lessThanOrEqualTo(3), reason: c);
    }
  });

  group('las decisiones', () {
    /// Deja la partida en la situación de [x].
    Future<Manager> listo(EscenaDeDeporte x) async {
      final m = await _abrir(x == EscenaDeDeporte.dosCinturones ? 'campeon' : 'peleador');
      m.currentFighter.socialMediaFollowers = 900000;
      switch (x) {
        case EscenaDeDeporte.tuEntrenador:
          _conHistorial(m, Deporte.judo).dedicas = 2;
        case EscenaDeDeporte.seleccion || EscenaDeDeporte.elClubDeSiempre:
          _conHistorial(m, Deporte.judo, org: 'jd.nacional');
        case EscenaDeDeporte.elCampeonTeNombra:
          _conHistorial(m, Deporte.boxeo);
        case EscenaDeDeporte.deLleno:
          m.currentFighter.age = 25;
          for (final d in Deporte.values) {
            if (m.aptitudPara(d) >= 1) {
              _conHistorial(m, d);
              break;
            }
          }
        case EscenaDeDeporte.laRodilla:
          _conHistorial(m, Deporte.judo);
          m.firmarPropuesta(_mesa(m, 'jd.circuito'));
          _faltan(m, 8);
        case EscenaDeDeporte.dosCinturones:
          m.currentFighter.rank = 0;
          m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
          _conHistorial(m, Deporte.boxeo, org: 'bx.consejo', campeon: true);
        case EscenaDeDeporte.elMaestro || EscenaDeDeporte.turista:
          _conHistorial(m, Deporte.judo, ganados: 4).maestro = 1;
        case EscenaDeDeporte.tuHijo:
          _conHistorial(m, Deporte.judo);
          m.casa.todos.add(Cercano(clave: 'hijo-prueba', nombre: 'Leo Prueba', papel: Papel.hijo, nacio: m.year - 10, oficio: Oficio.values.first, semilla: 4));
        case EscenaDeDeporte.elCompanero:
          m.firmarPropuesta(_mesa(m, 'jd.ciudad'));
          _faltan(m, 8);
          m.companeros
            ..clear()
            ..add(m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass && f.name != m.currentFighter.name).name);
        case EscenaDeDeporte.sinPermiso:
          final s = m.buscarEn(_org('bx.plata'), Via.tu)
            ..estado = EstadoDeSolicitud.rechazada
            ..porque = PorQueNo.permiso;
          s.responde = m.currentAbsWeek;
        case EscenaDeDeporte.laPlazaDelChaval:
          _conHistorial(m, Deporte.judo, org: escalonDeAbajo(_org('jd.mundial'))!.nivel == NivelDeOrg.nacional ? 'jd.nacional' : '');
          _conHistorial(m, Deporte.libre, org: 'lb.nacional');
        case EscenaDeDeporte.elJuez:
          final f = _conHistorial(m, Deporte.boxeo, ganados: 1);
          f.combates.single;
          f.combates.add(CombateDeporte(cuando: m.mesDeHoy, org: 'bx.plata', cat: _cat(m, Deporte.boxeo), rivalId: m.mundoDeDeportes.gente[Deporte.boxeo]!.first.id, rival: m.mundoDeDeportes.gente[Deporte.boxeo]!.first.nombre, salio: Salio.gana, como: 'Decisión dividida', asalto: 8, antes: false, cobro: 1, donde: ''));
        case EscenaDeDeporte.exhibicion:
          break;
      }
      return m;
    }

    test('cada una sale en su situación, sus botones caben y todas cambian algo', () async {
      for (final x in EscenaDeDeporte.values) {
        for (int op = 0; op < 3; op++) {
          final m = await listo(x);
          final e = m.escenaDeDeporte(x, Random(3));
          expect(e, isNotNull, reason: x.name);
          final hacer = [e!.onOptionA, e.onOptionB, e.onOptionC];
          for (final t in [e.optionA, e.optionB, e.optionC ?? '']) {
            expect(t.length, lessThanOrEqualTo(48), reason: '$x: $t');
          }
          if (op == 2 && e.optionC == null) continue;
          String foto() => [
                m.money, m.fatigue, m.currentFighter.morale, m.currentFighter.socialMediaFollowers, m.injuredWeeks, m.scheduledFight?.orgDeporte,
                jsonEncode(m.casa.toJson()), jsonEncode(m.losDeportes.toJson()..remove('h')), m.avancesParado,
              ].join('|');
          final antes = foto();
          final String r = hacer[op]!(m);
          expect(r, isNotEmpty, reason: '$x $op');
          expect(foto(), isNot(antes), reason: '$x, opción $op: no ha pasado nada');
          expect(m.escenaDeDeporte(x, Random(3)), isNull, reason: '$x: una vez por carrera');
        }
      }
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('renunciar a la plaza es renunciar: ya no puedes ir, y va él', () async {
      final m = await listo(EscenaDeDeporte.laPlazaDelChaval);
      final e = m.escenaDeDeporte(EscenaDeDeporte.laPlazaDelChaval, Random(3))!;
      final antes = [for (final o in kOrgsDeDeporte) if (o.nivel == NivelDeOrg.nacional && m.podioEn(o)) o];
      e.onOptionB(m);
      expect([for (final o in kOrgsDeDeporte) if (o.nivel == NivelDeOrg.nacional && m.podioEn(o)) o].length, lessThan(antes.length));
    });

    test('dejar el cinturón es dejarlo, y lo ganado sigue contando', () async {
      final m = await listo(EscenaDeDeporte.dosCinturones);
      final int cat = _cat(m, Deporte.boxeo);
      m.escenaDeDeporte(EscenaDeDeporte.dosCinturones, Random(3))!.onOptionB(m);
      expect(m.mundoDeDeportes.trono('bx.consejo', cat)?.id, isNot(m.idDe(m.currentFighter)));
      expect(m.fichaDe(Deporte.boxeo).campeon, isFalse);
      expect(m.fichaDe(Deporte.boxeo).titulos, hasLength(1));
    });

    test('la rodilla: ir tocado es ir tocado, y retirarte es no ir', () async {
      final a = await listo(EscenaDeDeporte.laRodilla);
      a.escenaDeDeporte(EscenaDeDeporte.laRodilla, Random(3))!.onOptionA(a);
      expect(a.losDeportes.tocado, 2);
      expect(a.scheduledFight, isNotNull);
      final b = await listo(EscenaDeDeporte.laRodilla);
      b.escenaDeDeporte(EscenaDeDeporte.laRodilla, Random(3))!.onOptionB(b);
      expect(b.scheduledFight, isNull);
      expect(b.injuredWeeks, greaterThan(0));
    });

    test('el compañero: si vas a ganarle, es él quien está enfrente', () async {
      final m = await listo(EscenaDeDeporte.elCompanero);
      m.escenaDeDeporte(EscenaDeDeporte.elCompanero, Random(3))!.onOptionA(m);
      _hastaLaNoche(m);
      expect(m.companeros, contains(m.cuadroDeHoy(rng: Random(1)).rivales.first.nombre));
    });
  });
}

/// Que falten [n] avances para la fecha.
void _faltan(Manager m, int n) {
  final f = m.fechaDentroDe(n);
  m.scheduledFight!
    ..targetWeek = f.$1
    ..targetMonth = f.$2
    ..targetYear = f.$3;
}
