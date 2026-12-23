// Tu gente dentro de la partida (lib/tecnicos_de_la_partida.dart): que una
// historia a medias se guarde y siga igual, que cada forma de llevarlo haga lo
// suyo, y lo que pasa después de una marcha (la que hace dudar a otros, el
// cambio de gimnasio y quien te conoce en la otra esquina).
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/entrenadores_rivales.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/oferta_al_tecnico.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'package:mma_manager/tecnico.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/tecnicos_despues.dart';
import 'package:mma_manager/widgets/imagenes_apps.dart' show pareceDeMujer;
import 'package:shared_preferences/shared_preferences.dart';

final List<Fighter> _mundo = generateDatabase();

Manager _mgr({Ajuste? ajuste}) {
  final m = Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo Mismo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
        striking: 78, grappling: 78, submissions: 78, takedownDefense: 78, power: 78, cardio: 78, chin: 78, discipline: 78,
        injuryProneness: 75, fightIq: 78, charisma: 70, //
      ));
  if (ajuste != null) m.opciones.realismo.poner(Sistema.equipoTecnico, ajuste);
  m
    ..initGlobalFighters(_mundo)
    ..isProfessional = true
    ..money = 300000
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..currentStaff = availableStaff[1]
    ..currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia')
    ..currentLeagueOffer = null
    ..advanceWeek();
  _limpia(m);
  return m;
}

void _limpia(Manager m) => m
  ..pendingEvent = null
  ..currentOffer = null
  ..currentLeagueOffer = null
  ..pendingAgentOffer = null
  ..pendingSponsorOffer = null;

OfertaAlTecnico? _oferta(Manager m, Motivo motivo, {int semilla = 1, int lealtad = 60}) {
  final String n = m.entrenadorPrincipal!.nombre;
  m.estadoDe(n)
    ..lealtad = lealtad
    ..meses = 26;
  return m.empezarOferta(n, kEntrenadorPrincipal, m.situacionDelTecnico(n), [Causa(motivo, 0.8)], Random(semilla));
}

void _pasa(Manager m, int avances) {
  for (int i = 0; i < avances; i++) {
    m
      ..week += 1
      ..avanceDeLosTecnicos();
    _limpia(m);
  }
}

/// Una oferta que ya se puede hablar.
OfertaAlTecnico _enLaMesa(Manager m, Motivo motivo) {
  OfertaAlTecnico? o;
  for (int s = 1; o == null || o.farol; s++) {
    m.tecnicos
      ..oferta = null
      ..acabo = null;
    o = _oferta(m, motivo, semilla: s);
  }
  while (o.fase == Fase.rumor) {
    _pasa(m, 1);
  }
  return o;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('una conversación a medias se guarda y sigue donde estaba', () async {
    final m = _mgr();
    final o = _enLaMesa(m, Motivo.familia);
    m.ponerSobreLaMesa(Trato(plus: 500, porcentaje: 5, gestos: {Gesto.viajes}));
    m.tecnicos.escenas.add('cumple');
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final x = c.tecnicos.oferta!;
    expect(x.quien, o.quien);
    expect(x.motivo, Motivo.familia);
    expect(x.fase, o.fase);
    expect(x.rondas, 1);
    expect((x.trato.plus, x.trato.porcentaje), (500, 5));
    expect(x.trato.gestos, {Gesto.viajes});
    expect(x.dicho, o.dicho);
    // La suerte ya está echada: volver a cargar no la cambia.
    expect((x.dado, x.dado2, x.sitio, x.fachada), (o.dado, o.dado2, o.sitio, o.fachada));
    expect(c.tecnicos.escenas, contains('cumple'));
    expect(c.entrenadorPrincipal!.nombre, m.entrenadorPrincipal!.nombre);
    expect(c.entrenadorPrincipal!.toRow(), m.entrenadorPrincipal!.toRow());
  });

  test('una marcha se guarda: cómo acabó, quién puede venir y quién se fue', () async {
    final m = _mgr();
    final String n = m.entrenadorPrincipal!.nombre;
    _enLaMesa(m, Motivo.techo);
    m.echarle();
    expect(m.sinEntrenador, isTrue);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.sinEntrenador, isTrue);
    expect(c.tecnicos.acabo!.fin, Final.leEchas);
    expect(c.tecnicos.acabo!.cambia, m.tecnicos.acabo!.cambia);
    expect(c.tecnicos.aspirantes.map((a) => (a.clave, a.plus)), m.tecnicos.aspirantes.map((a) => (a.clave, a.plus)));
    expect(c.tecnicos.fuera.single.nombre, n);
    expect(c.noVolveria(n), isTrue, reason: 'acaba de irse');
    c.tecnicos.acabo = null;
    c.elegirEntrenador(c.tecnicos.aspirantes[1]);
    expect(c.sinEntrenador, isFalse);
    expect(c.entrenadorPrincipal!.nombre, isNot(n));
  });

  test('si no eliges a nadie, no te quedas sin entrenador para siempre', () {
    final m = _mgr();
    _enLaMesa(m, Motivo.techo);
    m.echarle();
    m.tecnicos.acabo = null;
    _pasa(m, 20);
    expect(m.sinEntrenador, isFalse);
  });

  /// Con gimnasio propio, un técnico, staff y esquina: cuatro formas de cobrar.
  Manager conTodos() {
    final m = _mgr();
    final antes = m.entrenadorPrincipal!;
    m.playerGym = PlayerGym(name: 'Mi Sitio', level: 2)..coaches.addAll([availableCoaches[1], availableCoaches[7]]);
    m.currentGym = null;
    m.llevarteloATuGimnasio(antes);
    m.currentCorner = availableCorners[2];
    return m;
  }

  void unMes(Manager m) {
    final int mes = m.month;
    for (int i = 0; i < 20 && m.month == mes; i++) {
      _limpia(m);
      m.tecnicos
        ..oferta = null
        ..acabo = null;
      m.advanceWeek();
    }
  }

  test('cada uno cobra lo suyo, y una subida cambia todas las cuentas a la vez', () {
    final m = conTodos();
    final List<String> todos = [for (final (n, _) in m.cuerpoTecnico) n];
    expect(todos, hasLength(5));
    expect({for (final n in todos) m.pagaDe(n)}, hasLength(5), reason: 'cada uno lo suyo');
    for (final n in todos) {
      final int paga = m.pagaDe(n), gym = m.costeDeTuGimnasio, equipo = m.costeDeTuEquipo, esquina = m.pagaDeTuEsquina;
      final Map<String, int> otros = {for (final x in todos) if (x != n) x: m.pagaDe(x)};
      m.ponerleSueldo(n, 300);
      final int mas = m.cobraPorPelea(n) ? 900 : 300;
      expect(m.pagaDe(n), paga + mas, reason: n);
      expect(m.textoDeLaPaga(n), contains('${paga + mas}'));
      expect((m.costeDeTuGimnasio - gym) + (m.costeDeTuEquipo - equipo) + (m.pagaDeTuEsquina - esquina), mas, reason: n);
      expect({for (final x in otros.keys) x: m.pagaDe(x)}, otros, reason: 'a los demás no les cambia');
    }
    expect(m.pagaDe(m.currentCorner.name), m.currentCorner.costPerFight + 900);
  });

  test('lo que se enseña es lo que se paga a fin de mes', () {
    for (final m in [conTodos(), _mgr()]) {
      for (final (n, _) in m.cuerpoTecnico) {
        m.ponerleSueldo(n, 450);
      }
      m.cuentasDelAno.clear();
      final int gym = m.costeDeTuGimnasio + (m.currentGym?.monthlyCost ?? 0), equipo = m.costeDeTuEquipo;
      unMes(m);
      expect(m.cuentasDelAno['Equipo'], -equipo);
      expect(m.cuentasDelAno['Gimnasio'], -gym);
    }
  });

  test('la esquina cobra cada noche lo que dice que cobra', () {
    final m = _mgr()..currentCorner = availableCorners[1];
    m.ponerleSueldo(m.currentCorner.name, 100);
    final Fighter rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass && f.rank > 5);
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 20000);
    m.cuentasDelAno.clear();
    m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false, winMethod: 'KO', round: 1, finalPurse: 20000, originalContractSize: 3); //
    expect(m.cuentasDelAno['Equipo'], -(availableCorners[1].costPerFight + 300));
  });

  test('ninguna pantalla lee el sueldo de la lista: todas lo piden donde está la subida', () {
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      if (!f.path.contains('home') && !f.path.contains('screen') && !f.path.contains('widgets') && !f.path.contains('phone')) continue;
      final String s = f.readAsStringSync();
      expect(s, isNot(contains('.monthlySalary')), reason: f.path);
      expect(s, isNot(contains('currentStaff.monthlyCost')), reason: f.path);
      expect(s, isNot(matches(RegExp(r'fmtDinero\(c\.costPerFight'))), reason: f.path);
      expect(s, isNot(contains('totalMonthlyCost')), reason: f.path);
    }
  });

  test('a cualquiera de los tuyos le llaman, y con cualquiera se negocia', () {
    for (int quien = 0; quien < 5; quien++) {
      String rol = '';
      final Set<Final> finales = {};
      for (int s = 0; s < 25; s++) {
        final m = conTodos();
        final String n;
        // Quien te entrena es otra persona en cada partida.
        (n, rol) = m.cuerpoTecnico[quien];
        m.estadoDe(n)
          ..lealtad = 30 + s * 2
          ..meses = 26;
        final int antes = m.pagaDe(n);
        final o = m.empezarOferta(n, rol, m.situacionDelTecnico(n), const [Causa(Motivo.dinero, 0.8)], Random(s));
        if (o == null) continue;
        for (int i = 0; i < 40 && m.tecnicos.oferta != null; i++) {
          if (o.fase != Fase.rumor && o.rondas == 0) {
            m.ponerSobreLaMesa(Trato(plus: max(o.antes.plus, o.ofrecen - o.base) + 100, gestos: {}));
          }
          _pasa(m, 1);
        }
        final x = m.tecnicos.acabo;
        if (x == null) continue;
        finales.add(x.fin);
        if (!x.seVa) expect(x.cobra, m.pagaDe(n), reason: '$n: lo que dice el final es lo que cobra');
        if (!x.seVa) expect(m.pagaDe(n), greaterThanOrEqualTo(antes));
      }
      expect(finales.length, greaterThanOrEqualTo(2), reason: '$rol: $finales');
      expect(finales.any((f) => f == Final.seQueda), isTrue, reason: '$rol: $finales');
    }
  });

  test('los entrenadores son hombres', () {
    for (int i = 0; i < 1500; i++) {
      final t = crearTecnico(Random(i), clave: 't$i', region: const ['España', 'Latam', 'Asia', 'EE.UU.', 'Canadá'][i % 5],
          nivel: GymTier.medio, ano: 2026, ocupado: (_) => false); //
      expect(pareceDeMujer(t.nombre), isFalse, reason: t.nombre);
    }
    expect(kEntrenadoresDeElite.where((e) => pareceDeMujer(e.nombre)), isEmpty);
  });

  test('apagado: nadie le llama y nadie se va', () {
    final m = _mgr(ajuste: const Ajuste(activo: false));
    for (int i = 0; i < 60; i++) {
      m.mesDeLosTecnicos(azar: Random(i));
    }
    expect(m.tecnicos.oferta, isNull);
    expect(m.tecnicos.fuera, isEmpty);
    expect(m.elEquipoTeEspera, isFalse);
  });

  test('automático: se resuelve solo y te lo cuentan en el buzón', () {
    final m = _mgr(ajuste: const Ajuste(gestion: Gestion.automatica));
    final Set<String> finales = {};
    for (int s = 0; s < 40; s++) {
      final int antes = m.buzon.length;
      _oferta(m, Motivo.values[s % Motivo.values.length], semilla: s, lealtad: 45);
      expect(m.tecnicos.oferta, isNull);
      expect(m.tecnicos.acabo, isNull);
      expect(m.pendingEvent, isNull);
      expect(m.sinEntrenador, isFalse, reason: 'también elige a quien llega');
      if (m.buzon.length != antes) finales.add('${m.buzon.first}');
    }
    expect(m.tecnicos.fuera, isNotEmpty);
    expect(finales, isNotEmpty);
  });

  test('simplificado: dos botones y se acabó', () {
    for (int s = 0; s < 20; s++) {
      final m = _mgr(ajuste: const Ajuste(profundidad: Profundidad.simple));
      _oferta(m, s.isEven ? Motivo.dinero : Motivo.familia, semilla: s);
      final ev = m.pendingEvent;
      if (ev == null) continue;
      m.pendingEvent = null;
      expect((s % 4 < 2 ? ev.onOptionA : ev.onOptionB)(m), isNotEmpty);
      expect(m.tecnicos.oferta, isNull);
      expect(m.sinEntrenador, isFalse);
    }
  });

  test('una marcha hace dudar a otros, y alguno se va detrás', () {
    int detras = 0, dudan = 0, siguen = 0;
    for (int s = 0; s < 8; s++) {
      final m = _mgr();
      m.currentCorner = availableCorners[2];
      for (final (x, _) in m.cuerpoTecnico) {
        m.estadoDe(x).lealtad = 25 + s * 8;
      }
      _enLaMesa(m, Motivo.choque);
      m.echarle();
      final String todo = m.tecnicos.acabo!.cambia.join(' ');
      if (todo.contains('se va detrás')) detras++;
      if (todo.contains('se lo está pensando')) dudan++;
      if (todo.contains('sigue contigo')) siguen++;
    }
    expect(detras + dudan, greaterThan(0));
    expect(siguen, greaterThan(0));
  });

  test('cambias de gimnasio: hay otra persona, y quien dejaste no lo olvida', () {
    final m = _mgr();
    final Tecnico antes = m.entrenadorPrincipal!;
    m.estadoDe(antes.nombre)
      ..meses = 20
      ..lealtad = 40
      ..subida = 600;
    final int l = m.estadoDe(antes.nombre).lealtad;
    m.mirarTuGente();
    m.currentGym = availableGyms.firstWhere((g) => g.clave != m.currentGym!.clave);
    m.mirarTuGente();
    final Tecnico ahora = m.entrenadorPrincipal!;
    expect(ahora.nombre, isNot(antes.nombre));
    expect(m.estadoDe(antes.nombre).lealtad, lessThan(l));
    expect(m.estadoDe(antes.nombre).subida, 0, reason: 'ya no le pagas');
    expect(m.archivo.entre(m.tuId, m.idPorNombre(antes.nombre)), isNotEmpty);
    // Vuelves: es la misma persona, no otra con su puesto.
    m.currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia');
    expect(m.entrenadorPrincipal!.nombre, antes.nombre);
  });

  test('cambias de gimnasio con la oferta encima de la mesa: no se queda colgada', () {
    final m = _mgr();
    _enLaMesa(m, Motivo.dinero);
    m.currentGym = availableGyms.firstWhere((g) => g.clave != m.currentGym!.clave);
    m.mirarTuGente();
    _pasa(m, 40);
    expect(m.tecnicos.oferta, isNull);
    expect(m.sinEntrenador, isFalse);
  });

  test('te vas lejos mientras se lo piensa: la charla se cierra en el momento', () {
    final m = _mgr();
    expect(_oferta(m, Motivo.familia), isNotNull);
    final String quien = m.tecnicos.oferta!.quien;
    m.irseA(availableGyms.firstWhere((g) => g.clave == 'gimnasio.desert'), conTuEntrenador: false);
    expect(m.tecnicos.oferta, isNull);
    expect(m.cuerpoTecnico.any((x) => x.$1 == quien), isFalse);
  });

  test('quien te entrenó, en la otra esquina: te conoce, y cambiar el plan ayuda', () {
    final m = _mgr();
    final String n = m.entrenadorPrincipal!.nombre;
    final Fighter rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass && f.rank > 3 && f.rank < 9);
    m.tecnicos.fuera.add(SitioNuevo(
        nombre: n, destino: Destino.otroGimnasio, sitio: 'x', peleador: m.idDe(rival), desde: m.year * 12 + m.month - 1,
        fin: Final.seVaMal, motivo: Motivo.dinero, principal: true, juntos: 40)); //
    expect(m.exTecnicoDe(rival)?.nombre, n);
    expect(m.castigoPorQuienTeConoce, 0, reason: 'sin pelea firmada no hay nada que saber');
    m.scheduledFight = ScheduledFight(rival, m.week + 6, m.month, m.year, 50000);
    expect(m.castigoPorQuienTeConoce, greaterThan(0));
    expect(m.entrenadorDelRival(rival).nombre, n);
    for (int i = 0; i < 6 && m.pendingEvent == null; i++) {
      m.avanceDeLosTecnicos();
    }
    final ev = m.pendingEvent!;
    expect(ev.title, contains(n));
    ev.onOptionB(m);
    expect(m.cambiasteElPlan, isTrue);
  });

  test('haber sido campeón no hace buen maestro', () {
    final r = Random(5);
    final Set<String> nombres = {};
    final List<Tecnico> todos = [
      for (int i = 0; i < 900; i++)
        crearTecnico(r, clave: 't$i', region: 'España', nivel: GymTier.elite, ano: 2026, ocupado: nombres.contains),
    ];
    double media(Iterable<int> x) => x.reduce((a, b) => a + b) / x.length;
    final campeones = todos.where((t) => t.pasado == Pasado.campeon).toList();
    final resto = todos.where((t) => t.pasado != Pasado.campeon).toList();
    expect(media(campeones.map((t) => t.fama)), greaterThan(media(resto.map((t) => t.fama)) + 8));
    expect(media(campeones.map((t) => t.ensena)), lessThan(media(resto.map((t) => t.ensena)) + 1));
    expect(resto.where((t) => t.ensena > 85), isNotEmpty);
  });

  test('las escenas del día a día: todas dicen algo y ninguna rompe nada', () {
    final m = _mgr();
    final Set<String> claves = {};
    for (final Pasado p in Pasado.values) {
      for (int i = 0; i < LoQueLleva.values.length; i++) {
        final t = Tecnico(
            clave: 'x', nombre: m.entrenadorPrincipal!.nombre, nacio: 1970, region: 'España', pasado: p, lleva: LoQueLleva.values[i],
            habla: FormaDeHablar.values[i % 4], ensena: 60, fama: 40); //
        m.estadoDe(t.nombre)
          ..meses = 30
          ..lealtad = 70;
        for (final (clave, ev) in m.escenasDelDia(t)) {
          claves.add(clave);
          expect(ev.optionA, isNot(ev.optionB));
          expect(ev.onOptionA(m), isNotEmpty);
          expect(ev.onOptionB(m), isNotEmpty);
        }
      }
    }
    expect(claves.length, greaterThanOrEqualTo(26));
    expect(m.currentFighter.morale, inInclusiveRange(0, 100));
    expect(m.fatigue, inInclusiveRange(0.0, 100.0));
  });

  test('lo que ya ha salido en esta carrera da paso a otra cosa', () {
    const causas = [Causa(Motivo.dinero, 0.6), Causa(Motivo.familia, 0.5), Causa(Motivo.pupilo, 0.46)];
    int dinero(Set<Motivo> salidas) {
      final r = Random(3);
      return [for (int i = 0; i < 1000; i++) if (cualPesaHoy(causas, salidas, r).first.motivo == Motivo.dinero) i].length;
    }

    expect(dinero({}), inInclusiveRange(350, 550));
    expect(dinero({Motivo.dinero}), lessThan(170));
    expect(cualPesaHoy(causas, {}, Random(1)), hasLength(3));
  });
}
