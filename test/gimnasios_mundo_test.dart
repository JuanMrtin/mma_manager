// Los gimnasios del mundo: escenarios A, B, C, M, N, O y P de la
// especificación. Un gimnasio que empieza de cero y acaba arriba, uno grande
// que cae, quien hereda, dos que quieren lo mismo, y lo que se espera de
// alguien, que sube y baja por algo que se puede contar.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/equipo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gimnasios_de_la_partida.dart';
import 'package:mma_manager/gimnasios_del_mundo.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/opiniones.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

late final List<Fighter> _base = generateDatabase();

Manager _partida({int semilla = 4}) {
  sembrarAzar(semilla);
  final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
  final m = Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Jugador Prueba', nickname: '', age: 24, weightClass: 'Lightweight (155 lbs)', striking: 70, grappling: 70,
        submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70, discipline: 70, injuryProneness: 75, fightIq: 70,
        charisma: 60, //
      ))
    // Tres pesos bastan para llenar los gimnasios, y va tres veces más rápido.
    ..initGlobalFighters([
      for (final f in _base)
        if (const {'Lightweight (155 lbs)', 'Welterweight (170 lbs)', 'Middleweight (185 lbs)'}.contains(f.weightClass)) f,
    ])
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 500
    ..contractSize = 500
    ..currentContractPurse = l.basePurse;
  m.gimnasiosDelMundo;
  return m;
}

void _meses(Manager m, int n) {
  for (int i = 0; i < n; i++) {
    m.mesDeLosGimnasios();
    m.month++;
    if (m.month > 12) {
      m.month = 1;
      m.year++;
    }
  }
}

List<String> _que(Manager m, GimnasioVivo g) => [
      for (final h in m.archivo.hechos)
        if (h.tipo == TipoDeHecho.institucion && h.datos['gim'] == g.clave) '${h.datos['que']}',
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));

  test('todo el mundo entrena en algún sitio, y los grandes tienen gente, dueño y quien enseñe', () {
    final m = _partida();
    expect(m.gimnasios.casas.length, availableGyms.length + 10);
    for (final g in m.gimnasios.casas.values) {
      expect(m.entrenadorDeLaCasa(g), isNotNull, reason: g.nombre);
      expect(g.gente.length, lessThanOrEqualTo(g.plazas), reason: g.nombre);
      expect(g.nombreDelDueno, isNotEmpty);
      expect(g.fundado, lessThan(m.year));
    }
    // Los del ranking de una grande, en uno de los buenos.
    for (final f in m.mundo.where((f) => f.rank <= 15 && prestigioDe(f) >= 80)) {
      final d = m.dondeEntrena(f);
      expect(d.entrenador, isNotEmpty);
      expect(d.casa, isNotNull, reason: f.name);
    }
    final uno = m.mundo.firstWhere((f) => prestigioDe(f) < 48 && m.gimnasios.donde(m.idDe(f)) == null);
    expect(m.dondeEntrena(uno).gimnasio, isNotEmpty);
    // Quién le entrena no cambia por preguntarlo.
    expect(m.dondeEntrena(uno).entrenador, m.dondeEntrena(uno).entrenador);
    // Uno grande en horas bajas y uno joven en lo más alto.
    expect(m.gimnasioPorClave('gimnasio.masters')!.siempre, greaterThan(m.gimnasioPorClave('gimnasio.masters')!.hoy + 15));
    expect(m.gimnasioPorClave('gimnasio.apex')!.hoy, greaterThan(m.gimnasioPorClave('gimnasio.apex')!.siempre));
  });

  test('A: de un local de barrio a lo más alto, con campeones y no de golpe', () {
    final m = _partida();
    final t = m.tecnicos.nuevo(region: 'España', nivel: GymTier.elite, ano: m.year, ocupado: (_) => false, edad: 36, masEnsena: 20);
    final g = m.abrirGimnasio(t);
    final int empezo = g.nivel;
    expect(empezo, lessThanOrEqualTo(2));
    expect(g.gente, isEmpty);
    final deUfa = m.mundo.where((f) => prestigioDe(f) >= 80 && f.rank <= 15).toList();
    int visto = g.nivel, saltos = 0;
    for (int a = 0; a < 16; a++) {
      // Cada año llega a él algún nombre más.
      for (final f in deUfa.skip(a * 2).take(2)) {
        m.mudar(f, g, 'oferta');
      }
      _meses(m, 12);
      expect(g.nivel - visto, lessThanOrEqualTo(1), reason: 'crece paso a paso');
      if (g.nivel > visto) saltos++;
      visto = g.nivel;
    }
    expect(saltos, greaterThanOrEqualTo(2));
    expect(g.nivel, greaterThan(empezo));
    expect(g.hoy, greaterThan(40));
    expect(_que(m, g).first, 'funda');
    expect(_que(m, g), contains('amplia'));
  });

  test('B: uno grande cae porque se le va la gente, y al cerrar no se borra nada', () {
    final m = _partida();
    final g = m.gimnasioPorClave('gimnasio.masters')!;
    final int abiertosAntes = m.gimnasios.abiertos.length;
    m.cinturonParaSuGimnasio(m.persona(g.gente.keys.first)!, 'UFA');
    expect(g.campeones, hasLength(1));
    g
      ..caja = 0
      ..gestion = 90;
    for (int i = 0; i < 240 && g.abierto; i++) {
      for (final id in g.gente.keys.toList()) {
        if (m.persona(id) case final Fighter f) m.mudar(f, null, 'oferta');
      }
      _meses(m, 1);
      if (g.vendido > 0 && i % 20 == 0) g.caja = -1000000;
    }
    final l = _que(m, g);
    expect(l, anyOf(contains('cierra'), contains('fusion'), contains('venta'), contains('reduce')));
    expect(g.siempre, greaterThan(g.hoy + 20), reason: 'lo que fue no se olvida');
    expect(g.campeones, hasLength(1));
    if (!g.abierto) {
      expect(m.gimnasios.casas.containsKey(g.clave), isTrue);
      expect(m.estaCerrado(m.gymPorClave(g.clave)!), isTrue);
      expect(g.gente, isEmpty);
      expect(m.gimnasios.abiertos.length, lessThan(abiertosAntes + 4));
    }
    // Y se sabe por qué.
    expect(m.historiaDe(g).map((x) => x.$2).join('\n'), contains(' · '));
  });

  test('nunca se queda el mundo sin dónde empezar ni una zona sin gimnasio', () {
    final m = _partida(semilla: 9);
    for (int a = 0; a < 40; a++) {
      for (final g in m.gimnasios.abiertos.toList()) {
        if (a.isEven) g.caja -= gastoDe(g) * 20;
      }
      _meses(m, 12);
      expect(m.gimnasios.abiertos.length, inInclusiveRange(17, kGimnasiosAbiertos));
      expect(m.gimnasios.abiertos.map((g) => g.region).toSet(), containsAll(kCanteraDe.keys.where((r) => r != 'Canadá')));
      expect(availableGyms.where((g) => g.minReputation == 0 && m.sePuedeEntrenarEn(g)), isNotEmpty);
      expect(m.gimnasioPorClave(m.currentGym!.clave)!.abierto, isTrue, reason: 'el tuyo no cierra a tus espaldas');
    }
  });

  test('C: el entrenador se jubila y hereda un campeón de la casa, que es la misma persona', () {
    final m = _partida();
    final g = m.gimnasioPorClave('casa.salas')!;
    final f = m.persona(g.gente.keys.first)!;
    final int id = m.idDe(f);
    m.cinturonParaSuGimnasio(f, 'UFA');
    m.recordar(TipoDeHecho.titulo, quien: [f], org: 'UFA', importancia: 5);
    // Cuelga los guantes.
    m.recordarRetirada(f);
    m.mundo.remove(f);
    Manager? con;
    for (int s = 0; s < 40 && con == null; s++) {
      m.tecnicos.enGimnasio[g.clave] =
          m.tecnicos.nuevo(region: 'España', nivel: GymTier.elite, ano: m.year, ocupado: (_) => false, edad: 80).clave;
      _meses(m, 14);
      if (m.entrenadorDeLaCasa(g)?.nombre == f.name) con = m;
      if (con == null && !_que(m, g).contains('jubila')) continue;
    }
    expect(con, isNotNull, reason: 'antes o después, uno de la casa');
    expect(m.idPorNombre(f.name), id);
    expect(m.nombreDeId(id), f.name);
    final llega = m.archivo.hechos.lastWhere((h) => h.datos['gim'] == g.clave && h.datos['deCasa'] == 1);
    expect(llega.quien.first, id);
    expect(m.archivo.hecho(llega.causa)?.datos['que'], 'jubila');
  });

  group('dos del mismo gimnasio a por lo mismo (M)', () {
    test('acaba de formas distintas, y cada una deja recuerdo', () {
      final finales = <EstadoDelConflicto>{};
      for (int s = 1; s <= 30 && finales.length < 3; s++) {
        final m = _partida(semilla: s);
        final g = m.gimnasios.abiertos.firstWhere((g) => g.gente.length > 6 && g.clave != m.tuCasa?.clave);
        final a = g.gente.keys.first, b = g.gente.keys.elementAt(1);
        final c = m.empiezaUnConflicto(g, a, b, Random(s));
        expect(m.archivo.hecho(c.origen)?.quien, [b, a]);
        for (int i = 0; i < 24 && c.estado == EstadoDelConflicto.abierto; i++) {
          _meses(m, 1);
        }
        expect(c.estado, isNot(EstadoDelConflicto.abierto));
        finales.add(c.estado);
        final despues = [for (final h in m.archivo.hechos) if (h.causa == c.origen) h];
        if (c.estado == EstadoDelConflicto.seFueUno && g.abierto) {
          expect(g.gente.containsKey(a) && g.gente.containsKey(b), isFalse);
        }
        if (g.gente.containsKey(a) && g.gente.containsKey(b)) expect(despues, isNotEmpty);
      }
      expect(finales.length, greaterThanOrEqualTo(2));
    });

    test('si son los tuyos decides tú, y nada sale gratis', () {
      for (final int opcion in [0, 1, 2]) {
        final m = _partida(semilla: 11)..injuredWeeks = 0;
        m.currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.akc');
        m.rehacerElEquipo(const []);
        m.mesDeLosGimnasios();
        m.pendingEvent = null;
        final g = m.tuCasa!;
        final dos = m.equipo.take(2).toList();
        final c = m.empiezaUnConflicto(g, m.idDe(dos[0]), m.idDe(dos[1]), Random(1));
        for (int i = 0; i < 6 && !c.preguntado; i++) {
          m.pendingEvent = null;
          _meses(m, 1);
        }
        expect(c.preguntado, isTrue);
        final ev = m.pendingEvent!;
        final int hechos = m.archivo.hechos.length;
        final String que = [ev.onOptionA, ev.onOptionB, ev.onOptionC!][opcion](m);
        expect(que, isNotEmpty);
        if (opcion < 2) expect(m.archivo.hechos.length, greaterThan(hechos));
        if (opcion == 1) {
          expect(c.estado, EstadoDelConflicto.seFueUno);
          expect(m.companeros.contains(dos[0].name) && m.companeros.contains(dos[1].name), isFalse, reason: 'uno ya no está');
        }
      }
    });
  });

  test('si cierra el tuyo, cierra para todos, y si lo salvas sus cuentas lo notan', () {
    for (final bool salvar in [true, false]) {
      final m = _partida(semilla: 5)..money = 900000;
      m.currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia');
      m.rehacerElEquipo(const []);
      m.mesesEnElGimnasio;
      m.month = 1;
      m.year++;
      m.pendingEvent = null;
      final g = m.tuCasa!..hoy = 38;
      expect(m.empezarHistoria(TipoDeHistoria.cierraTuGimnasio), isTrue);
      expect(g.enApuros, isTrue, reason: 'lo que cuenta el dueño es lo que hay');
      final ev = m.pendingEvent!;
      (salvar ? ev.onOptionA : ev.onOptionB)(m);
      if (salvar) {
        expect(g.deuda, 0);
        expect(g.abierto, isTrue);
        expect(_que(m, g), contains('loSalvas'));
      } else {
        expect(g.abierto, isFalse);
        expect(g.gente, isEmpty);
        expect(m.currentGym!.clave, isNot(g.clave));
        expect(m.gimnasiosAbiertos.map((x) => x.clave), isNot(contains(g.clave)));
        expect(m.gimnasioPorClave(m.currentGym!.clave)!.abierto, isTrue);
      }
    }
  });

  group('lo que se espera de cada uno (N, O, P)', () {
    test('con quien enseña de verdad sube; con golpes, mudanzas o sin cabeza, baja; y siempre hay un porqué', () {
      final f = Fighter(
        name: 'Promesa', nickname: '', age: 21, weightClass: 'Lightweight (155 lbs)', striking: 60, grappling: 60, submissions: 60,
        takedownDefense: 60, power: 60, cardio: 60, chin: 60, discipline: 85, injuryProneness: 60, fightIq: 60, charisma: 50, //
      )..potentialCap = 82;
      (int, String)? con({int ensena = 60, bool encaja = true, bool apuros = false, int meses = 30, int mud = 0, int kos = 0, double dado = 0.02}) =>
          cambioDeTecho(f, ensena: ensena, encaja: encaja, enApuros: apuros, mesesAlli: meses, mudanzasRecientes: mud, kosSeguidos: kos,
              fijo: false, nivel: 60, dado: dado);
      expect(con(ensena: 92)!.$1, greaterThan(0));
      expect(con(), isNull, reason: 'sin motivo no cambia');
      expect(con(ensena: 92, meses: 4), isNull, reason: 'hace falta tiempo');
      expect(con(ensena: 92, encaja: false), isNull);
      expect(con(kos: 2)!.$1, lessThan(0));
      expect(con(mud: 3)!.$1, lessThan(0));
      f.discipline = 30;
      expect(con(ensena: 92)!.$1, lessThan(0), reason: 'el mejor entrenador no arregla a quien no va');
      f
        ..discipline = 85
        ..age = 33;
      expect(con(ensena: 92), isNull, reason: 'a esa edad ya no');
      for (final p in ['golpes', 'mudanzas', 'cabeza', 'apuros', 'noEnsena', 'ensena', 'manos']) {
        expect(porQueCambiaElTecho(p, entrenador: 'X', gimnasio: 'Y'), isNotEmpty);
      }
    });

    test('tiene topes al año y en la carrera, y no pasa de lo que cabe', () {
      final m = _partida();
      final f = m.mundo.firstWhere((f) => f.age <= 22 && f.potentialCap < 80 && f.potentialCap > nivelDe(f) + 8);
      final int antes = f.potentialCap;
      expect(m.moverTechoDe(f, 5, 'ensena'), kTechoNpcAlAno);
      expect(m.moverTechoDe(f, 1, 'ensena'), 0);
      for (int i = 0; i < 9; i++) {
        m.year++;
        m.moverTechoDe(f, 2, 'ensena');
      }
      expect(f.potentialCap, antes + kTechoNpcEnTotal);
      expect(m.ultimoCambioDeTecho(f), isNotEmpty);
      for (int i = 0; i < 20; i++) {
        m.year++;
        m.moverTechoDe(f, -2, 'golpes');
      }
      expect(f.potentialCap, greaterThanOrEqualTo(max(antes - kTechoNpcEnTotal, nivelDe(f).floor())));
    });

    test('en diez años el nivel que se espera del mundo no se mueve', () {
      final m = _partida(semilla: 2);
      final antes = {for (final f in m.mundo) f.id: f.potentialCap};
      for (int a = 0; a < 10; a++) {
        _meses(m, 12);
        m.anoDelPotencial();
      }
      int suma = 0, cambian = 0;
      for (final f in m.mundo) {
        final int d = f.potentialCap - (antes[f.id] ?? f.potentialCap);
        expect(d.abs(), lessThanOrEqualTo(kTechoNpcEnTotal), reason: f.name);
        suma += d;
        if (d != 0) cambian++;
      }
      expect(cambian, greaterThan(20));
      // Unos suben y otros bajan: lo que sobra es azar, no tendencia.
      expect(suma.abs(), lessThanOrEqualTo(max(10, 2 * sqrt(cambian))), reason: '$suma entre $cambian');
    });

    test('las opiniones se equivocan, no coinciden siempre y nadie dice un número', () {
      final l = _base.where((f) => f.age <= 27).take(400);
      int iguales = 0, aciertaBueno = 0, aciertaMalo = 0, cambian = 0;
      for (final f in l) {
        final bueno = opinionesSobre(f, entrenador: 'A', ensena: 92, meses: 48, ano: 2030);
        final malo = opinionesSobre(f, entrenador: 'B', ensena: 35, meses: 2, ano: 2030);
        final otro = opinionesSobre(f, entrenador: 'A', ensena: 92, meses: 48, ano: 2033);
        int lejos(Opinion o) => (o.ve.index - opinionesSobre(f, entrenador: 'A', ensena: 140, meses: 200, ano: 2030).first.ve.index).abs();
        if (bueno.map((o) => o.ve).toSet().length == 1) iguales++;
        if (lejos(bueno.first) == 0) aciertaBueno++;
        if (lejos(malo.first) == 0) aciertaMalo++;
        if (bueno[1].ve != otro[1].ve || bueno[2].ve != otro[2].ve) cambian++;
        for (final o in [...bueno, ...malo]) {
          expect(loQueDice(o), isNot(matches(RegExp(r'\d'))));
        }
      }
      expect(iguales, lessThan(l.length ~/ 2));
      expect(aciertaBueno, greaterThan(aciertaMalo));
      expect(cambian, greaterThan(l.length ~/ 5));
    });
  });

  test('se guarda y vuelve igual, y una partida de antes se llena al abrirla', () async {
    final m = _partida();
    _meses(m, 30);
    m.empiezaUnConflicto(m.gimnasios.casas['casa.morrow']!, 10, 11, Random(1));
    final String antes = jsonEncode(m.gimnasios.toJson());
    expect(jsonEncode(GimnasiosDelMundo.fromJson(jsonDecode(antes)).toJson()), antes);
    m.currentGym = m.gymPorClave('casa.morrow');
    await SaveGame.save(m);
    final v = (await SaveGame.load())!;
    expect(jsonEncode(v.gimnasios.toJson()), antes);
    expect(v.currentGym?.name, 'Morrow MMA');
    expect(v.gimnasios.donde(v.gimnasios.casas['casa.arata']!.gente.keys.first)?.clave, 'casa.arata');
    v.gimnasios = GimnasiosDelMundo.fromJson(null);
    expect(v.gimnasiosDelMundo.casas.length, greaterThanOrEqualTo(24));
    for (final roto in [3, 'x', {'casas': 7}, {'casas': [1, [], ['a']], 'techos': ['x'], 'conflictos': [[1]]}]) {
      expect(GimnasiosDelMundo.fromJson(roto).vacio, isTrue);
    }
  });

  test('apagado, los gimnasios se quedan como están y nada falla', () {
    final m = _partida();
    m.opciones.realismo.poner(Sistema.gimnasios, const Ajuste(activo: false));
    final String antes = jsonEncode(m.gimnasios.toJson());
    _meses(m, 24);
    m.anoDelPotencial();
    expect(jsonEncode(m.gimnasios.toJson()), antes);
    expect(m.todosLosGimnasios, availableGyms);
    expect(m.entrenadorDelRival(m.mundo.first).nombre, isNotEmpty);
  });
}
