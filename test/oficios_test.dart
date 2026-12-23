// Después de pelear (lib/oficios.dart y lib/oficios_de_la_partida.dart): haber
// sido campeón ayuda y no basta; cada oficio tiene lo suyo, y lo que se decide
// ocurre.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agencia_pro.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/metas_de_negocio.dart';
import 'package:mma_manager/oficios.dart';
import 'package:mma_manager/oficios_de_la_partida.dart';
import 'package:mma_manager/promotora_pro.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/representantes_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir([String cual = 'retirado']) async {
  sembrarAzar(5);
  final bytes = File('test/partidas/v8/$cual.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..money = 400000;
  m.asegurarLosTuyos();
  m.representantesDelMundo;
  return m;
}

void _pasa(Manager m, int meses) {
  for (int i = 0; i < meses; i++) {
    m.pasarElMes(rng: Random(i));
    m.pendingEvent = null;
    m.historias.abiertas.clear();
  }
}

/// Todo lo que puede mover una decisión, en una línea.
String _como(Manager m) {
  final v = m.segundaVida;
  final f = m.currentFighter;
  return jsonEncode([
    m.money, m.fatigue.round(), v?.fama, v?.mesa?.toJson(), v?.promotora?.toJson(), v?.agencia?.toJson(), //
    m.entrenador?.confianza, m.relacionConPromotoras, m.companeros,
    [f.discipline, f.charisma, f.fightIq, f.chin, f.morale, f.subSkills], m.consecuencias.toJson(), m.oficios.toJson(), m.archivo.hechos.length,
  ]);
}

FightRecord _pelea(String rival, String r) => FightRecord(opponentName: rival, result: r, method: 'KO', round: 1, leagueName: 'UFA');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  test('el mismo campeón puede servir para enseñar o no', () {
    int vale(double s) => aptitudDe(Camino.entrenador, vision: 88, carisma: 70, disciplina: 80, suerte: s);
    expect(vale(0.05), lessThan(50), reason: 'lo que sabías hacer no es saber enseñarlo');
    expect(vale(0.95), greaterThan(75));
    expect(aptitudDe(Camino.entrenador, vision: 55, carisma: 50, disciplina: 60, suerte: 0.95), greaterThan(vale(0.05)),
        reason: 'uno del montón puede ser mejor maestro que un campeón');
    expect(oficioDeHoy(30, 60), 50);
    expect(oficioDeHoy(30, 600), 30 + kLoQueSeAprende, reason: 'se aprende, hasta un punto');
    for (final c in Camino.values) {
      expect({for (final a in [10, 40, 55, 80]) loQueVenEnTi(c, a)}.length, 4);
    }
  });

  test('lo que eras se apunta una vez y no cambia por entrenar a otro', () async {
    final m = await _abrir();
    final antes = [for (final c in Camino.values) m.aptitudPara(c)];
    m.currentFighter
      ..fightIq = 20
      ..charisma = 20;
    expect([for (final c in Camino.values) m.aptitudPara(c)], antes);
  });

  test('tu gente de la jaula te abre puertas, con su porqué', () async {
    final m = await _abrir('peleador');
    m.loTuyoCon('UFA').saldo = 60;
    final l = m.loQueTeLlevas;
    expect(l.any((c) => c.org == 'UFA'), isTrue);
    expect(l.where((c) => c.persona != null), isNotEmpty);
    expect({for (final c in l) c.nombre}.length, l.length, reason: 'nadie sale dos veces');
    expect(l.every((c) => c.porque.isNotEmpty && c.sirve.isNotEmpty), isTrue);
  });

  test('en la agencia de otro: sueldo, reparto y la puerta', () async {
    final m = await _abrir();
    m.segundaVida?.agencia = null;
    final o = m.agenciasQueTeCogen.first;
    m.entrarEnUnaAgencia(o);
    final a = m.segundaVida!.agencia!;
    expect(m.tuCasaDeAgentes, o);
    // Un mes con 10.000 de comisiones: 6.000 son de la casa.
    a.ganado += 10000;
    final int antes = m.money;
    m.mesDeLosOficios();
    m.pendingEvent = null;
    expect(m.money - antes, kSueldoEnLaAgencia + kOficinaDeAgencia - 6000);
    expect(a.ganado, 4000);
    // Te vas: el contento viene, el otro no.
    final l = m.mundo.where((f) => f.name != m.currentFighter.name).take(2).toList();
    a.representados
      ..clear()
      ..[l[0].name] = Representado(desde: m.mesDeHoy - 30, satisfaccion: 95)
      ..[l[1].name] = Representado(desde: m.mesDeHoy - 2, satisfaccion: 25);
    final String r = m.irtePorTuCuenta();
    expect(a.representados.keys, [l[0].name]);
    expect(r, contains(l[1].name));
    expect(o.clientes.containsKey(m.idDe(l[1])), isTrue, reason: 'se queda con la casa');
    expect(m.oficios.casa, isEmpty);
  });

  test('sin traer a nadie, la mesa es para otro, y la partida sigue', () async {
    final m = await _abrir();
    m.segundaVida?.agencia = null;
    m.entrarEnUnaAgencia(m.agenciasQueTeCogen.first);
    m.segundaVida!.agencia!.representados.clear();
    for (int i = 0; i < kMesesSinClientes; i++) {
      m.mesDeLosOficios();
      m.pendingEvent = null;
    }
    expect(m.oficios.casa, isEmpty);
    expect(m.segundaVida!.agencia!.activa, isTrue, reason: 'sigues, por tu cuenta');
  });

  test('rescatar una promotora: su nombre, su deuda, su gente, y no vuelve por su cuenta', () async {
    final m = await _abrir();
    m.segundaVida?.promotora = null;
    final l = availableLeagues.firstWhere((l) => l.prestige > 25 && l.prestige < 50 && m.ligaActiva(l));
    m.quebrarLiga(l);
    expect(m.promotorasQueSeRescatan, contains(l));
    m.money = 1000;
    m.rescatarPromotora(l);
    expect(m.segundaVida?.promotora, isNull, reason: 'sin dinero no hay rescate');
    m.money = 900000;
    m.rescatarPromotora(l);
    final p = m.segundaVida!.promotora!;
    expect(p.nombre, l.name);
    expect(p.deuda, deudaDelRescate(l.prestige));
    expect(m.money, 900000 - precioDelRescate(l.prestige));
    for (final n in p.contratos.keys) {
      expect(p.pesos, contains(m.delMundo(n)!.weightClass));
    }
    expect(m.promotorasQueSeRescatan, isEmpty);
    final int ano = m.year;
    while (m.year < ano + 7) {
      _pasa(m, 1);
    }
    expect(m.ligaActiva(l), isFalse, reason: 'ese nombre es tuyo');
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('la mesa y entrenar también tienen metas, y se cobran una vez', () async {
    final m = await _abrir();
    m.segundaVida?.mesa = null;
    m.empezarComoComentarista();
    m.segundaVida!.mesa!.aciertos = 11;
    final int antes = m.money;
    final hechas = m.revisarLasMetas();
    expect(hechas, containsAll(['Probando, probando', 'Sin guion']));
    expect(m.money, greaterThan(antes));
    expect(m.revisarLasMetas(), isEmpty);
    expect(m.escalonEn(Camino.mesa).$1, isNot('La voz nueva'));
    final e = await _abrir('entrenador');
    e.entrenador!.victorias = 12;
    e.revisarLasMetas();
    expect(e.metasDe(OficioDeMeta.entrenador).where((x) => x.$4).length, greaterThanOrEqualTo(2));
    for (final o in OficioDeMeta.values) {
      expect(kMetasDeNegocio.where((x) => x.oficio == o).length, greaterThanOrEqualTo(kEscalones[Camino.values.byName(o.name)]!.last.$1));
    }
  });

  Future<Manager> listo(CasoDeOficio x) async {
    final m = await _abrir(x.camino == Camino.entrenador ? 'entrenador' : 'retirado');
    final Random r = Random(1);
    final gente = m.mundo.where((f) => f.name != m.currentFighter.name && ligaDeEtiqueta(f.leagueTag) == 'UFA').toList();
    switch (x.camino) {
      case Camino.mesa:
        m.segundaVida?.mesa = null;
        m.empezarComoComentarista();
        m.segundaVida!.mesa!.credibilidad = 70;
        m.proximaPeleaComentada(rng: r);
        // Una pelea con favorito claro.
        final claro = m.segundaVida!.mesa!.proxima!;
        m.segundaVida!.mesa!
          ..proxima = PeleaComentada(claro.a, claro.b, claro.peso, claro.liga, pA: 0.75)
          ..aciertos = 8;
        if (x == CasoDeOficio.elHomenaje) {
          gente.first.age = 36;
          m.currentFighter.history.insert(0, _pelea(gente.first.name, 'W'));
        }
        if (x == CasoDeOficio.amigoEnLaJaula) m.companeros.add(m.segundaVida!.mesa!.proxima!.a);
      case Camino.agencia:
        m.segundaVida?.agencia = null;
        if (x == CasoDeOficio.laPuerta) {
          m.entrarEnUnaAgencia(m.agenciasQueTeCogen.first);
          m.oficios.casaDesde = m.mesDeHoy - 30;
        } else {
          m.empezarComoManager();
        }
        final a = m.segundaVida!.agencia!;
        final peso = gente.where((f) => f.weightClass == gente.first.weightClass && m.huecoPara(f) != null).take(4).toList();
        for (final (i, f) in peso.indexed) {
          a.representados[f.name] = Representado(desde: m.mesDeHoy - 20, satisfaccion: 60 + i * 8);
          if (x == CasoDeOficio.elPadre || x == CasoDeOficio.cuatroDeLaManana) f.age = 21;
          if (x == CasoDeOficio.unaMas) {
            f.age = 38;
            f.history.insert(0, _pelea('Otro', 'L'));
          }
        }
        if (x == CasoDeOficio.elAmigoMalo) {
          a.fama = 40;
          final f = m.mundo.lastWhere((f) => f.age < 34 && f.losses > 2 && !a.representados.containsKey(f.name) && m.huecoPara(f) != null)..wins = 3;
          m.companeros
            ..clear()
            ..add(f.name);
        }
      case Camino.promotora:
        m.segundaVida?.promotora = null;
        m.empezarComoPromotor(pesos: [gente.first.weightClass]);
        final p = m.segundaVida!.promotora!;
        final f = gente.where((f) => f.wins > 6 && !m.tienePeleaPendiente(f.name)).take(4).toList();
        for (final x in f) {
          p.contratos[x.name] = ContratoDePeleador(peleas: 3, bolsa: 2000, desde: m.mesDeHoy);
        }
        p
          ..eventos = 9
          ..campeones[f.first.weightClass] = f.first.name;
        f.first
          ..kos = 0
          ..subs = 1;
        if (x == CasoDeOficio.cajaVacia) p.apuntar(m.year, m.month, 'Capital', 900 - p.caja);
        if (x == CasoDeOficio.antiguoDueno) m.oficios.rescatada = 'BCF';
        if (x == CasoDeOficio.porLosViejosTiempos) {
          gente.last.age = 38;
          m.companeros
            ..clear()
            ..add(gente.last.name);
        }
      case Camino.entrenador:
        m.entrenador!
          ..confianza = 60
          ..sinPupilo = false;
        m.currentFighter
          ..age = 22
          ..losses = max(1, m.currentFighter.losses)
          ..winStreak = 4;
        if (const {CasoDeOficio.laToalla, CasoDeOficio.suHermano, CasoDeOficio.elCuaderno}.contains(x)) {
          m.scheduledFight = ScheduledFight(gente.first, 1, m.month, m.year + 1, 3000);
        } else {
          m.scheduledFight = null;
        }
        if (x == CasoDeOficio.vuelveElDeAntes) {
          m.entrenador!.historial.add(RegistroPupilo(nombre: gente.first.name, desde: m.year - 4, hasta: m.year - 2, victorias: 6, derrotas: 2, titulos: 0, fin: 'se fue'));
        }
    }
    return m;
  }

  for (final x in CasoDeOficio.values) {
    test('caso ${x.name}: sale, cada salida cambia algo distinto y no se repite', () async {
      final Set<String> finales = {};
      late int cuantas;
      for (int i = 0; ; i++) {
        final m = await listo(x);
        final RandomEvent? e = m.casoDeOficio(x, Random(2));
        expect(e, isNotNull);
        cuantas = e!.optionC == null ? 2 : 3;
        final String antes = _como(m);
        m.pendingEvent = e;
        final String r = m.decidir(i);
        expect(r, isNotEmpty);
        final String despues = _como(m);
        expect(despues, isNot(antes));
        finales.add(despues);
        expect(m.casoDeOficio(x, Random(2)), isNull, reason: 'una vez por carrera');
        // Y la partida sigue.
        if (m.isRetired) _pasa(m, 2);
        if (i == cuantas - 1) break;
      }
      expect(finales.length, cuantas);
    });
  }

  test('el sobre se acaba sabiendo', () async {
    final m = await listo(CasoDeOficio.elSobre);
    m.pendingEvent = m.casoDeOficio(CasoDeOficio.elSobre, Random(1));
    m.decidir(0);
    final a = m.segundaVida!.agencia!;
    final String marca = m.oficios.hechas.firstWhere((s) => s.startsWith('sobre.'));
    final f = m.persona(int.parse(marca.split('.')[1]))!;
    final int fama = a.fama;
    m.elSobreSeSabe();
    expect(a.representados.containsKey(f.name), isTrue, reason: 'todavía no');
    m.year++;
    m.elSobreSeSabe();
    expect(a.representados.containsKey(f.name), isFalse);
    expect(a.fama, lessThan(fama));
  });

  test('se guarda y se abre igual; una partida de antes empieza limpia', () async {
    final m = await _abrir();
    m.segundaVida?.agencia = null;
    m.entrarEnUnaAgencia(m.agenciasQueTeCogen.first);
    m.oficios
      ..meses[Camino.mesa] = 17
      ..hechas.add('laPuerta');
    final String antes = jsonEncode(m.oficios.toJson());
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(jsonEncode(otra.oficios.toJson()), antes);
    expect(LosOficios.fromJson(null).vacio, isTrue);
    expect(LosOficios.fromJson('roto').vacio, isTrue);
  });

  test('cinco años con los tres negocios: sin romperse y con decisiones espaciadas', () async {
    final m = await _abrir();
    if (!m.estasEn(Camino.mesa)) m.empezarComoComentarista();
    if (!m.estasEn(Camino.agencia)) m.empezarComoManager(clientesIniciales: 2);
    if (!m.estasEn(Camino.promotora)) m.empezarComoPromotor(plantillaInicial: 3);
    int salen = 0, ultima = -9;
    for (int i = 0; i < 60; i++) {
      m.pasarElMes(rng: Random(i));
      if (m.oficios.ultima == m.mesDeHoy - 1 || m.oficios.ultima == m.mesDeHoy) {
        if (m.oficios.ultima != ultima) {
          expect(ultima < 0 || m.oficios.ultima - ultima >= 4, isTrue);
          ultima = m.oficios.ultima;
          salen++;
        }
      }
      if (m.pendingEvent != null) m.decidir(i % 2);
      m.pendingEvent = null;
      m.historias.abiertas.clear();
    }
    expect(salen, inInclusiveRange(3, 14));
  }, timeout: const Timeout(Duration(minutes: 3)));
}
