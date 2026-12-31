// La agencia a fondo (lib/agencia_pro.dart): ofertas de pelea y pedir más,
// peleas pactadas que se disputan, campaña por el título, patrocinios de los
// tuyos, campamentos, medios, personal, ojeadores fijos, renovaciones y el
// guardado.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/realismo.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _manager() {
  final m = Manager(name: 'P', currentFighter: _f('Yo Agente'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = 300000
    ..mercadoVivo = false;
  m.empezarComoManager();
  return m;
}

Agencia _a(Manager m) => m.segundaVida!.agencia!;

/// Un cliente de una liga con ranking, en el puesto [puesto].
Fighter _cliente(Manager m, {int puesto = 6, String liga = 'CWL'}) {
  final Fighter f = m.mundo.firstWhere((x) =>
      ligaDeEtiqueta(x.leagueTag) == liga && x.rank == puesto && puedePelear(x, m.year, m.month));
  _a(m).representados[f.name] = Representado(desde: mesAbsoluto(m.year, m.month));
  return f;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('buscar pelea: una oferta de su liga y su peso, una vez al mes', () {
    final m = _manager();
    final f = _cliente(m);
    m.buscarPelea(f.name, rng: Random(1));
    final o = _a(m).ofertas.single;
    expect(o.liga, 'CWL');
    expect(m.delMundo(o.rival)!.weightClass, f.weightClass);
    expect(m.buscarPelea(f.name), contains('este mes'));
  });

  test('una oferta por cliente: con una sobre la mesa no se busca otra', () {
    final m = _manager();
    final f = _cliente(m);
    m.buscarPelea(f.name, rng: Random(1));
    // Al mes siguiente, con la anterior aún sin contestar (dos tarjetas con la
    // misma clave rompían la pantalla de la agencia).
    _a(m).representados[f.name]!.ultimaBusqueda = 0;
    expect(m.buscarPelea(f.name, rng: Random(1)), contains('sobre la mesa'));
    expect(_a(m).ofertas, hasLength(1));
  });

  test('pedir más: a veces sube, a veces la retiran', () {
    int suben = 0, retiradas = 0;
    for (int s = 0; s < 30; s++) {
      final m = _manager();
      final f = _cliente(m);
      m.buscarPelea(f.name, rng: Random(s));
      final o = _a(m).ofertas.single;
      final int antes = o.bolsa;
      m.pedirMas(o, rng: Random(s + 100));
      if (o.bolsa > antes) suben++;
      if (_a(m).ofertas.isEmpty) retiradas++;
    }
    expect(suben, greaterThan(5));
    expect(retiradas, greaterThan(0));
  });

  test('la pelea pactada se disputa en su mes y cobras tu comisión', () {
    final m = _manager();
    // Con licencia en todas partes, sin intermediarios (lib/realismo.dart).
    m.licenciasDeAgente.addAll(kLicenciasDeAgente.keys);
    final f = _cliente(m);
    m.buscarPelea(f.name, rng: Random(2));
    final o = _a(m).ofertas.single;
    m.aceptarOferta(o);
    final int peleas = f.wins + f.losses;
    for (int i = 0; i < 3 && _a(m).pactadas.isNotEmpty; i++) {
      // Si otra agencia lo tienta, se le atiende (si no, a veces se va antes
      // de pelear: lib/realismo.dart).
      for (final t in [...m.tentaciones]) {
        m.responderATentacion(t, RespuestaATentacion.atencion);
      }
      m.pasarElMes();
    }
    expect(_a(m).pactadas, isEmpty);
    expect(f.wins + f.losses, peleas + 1);
    expect(_a(m).ganado, greaterThanOrEqualTo((o.bolsa * 10 / 100).round()));
  });

  test('campaña por el título para un #1: a veces consigue la pelea con el campeón', () {
    int conseguidas = 0;
    for (int s = 0; s < 12; s++) {
      final m = _manager();
      final f = _cliente(m, puesto: 1);
      m.campanaPorElTitulo(f.name, rng: Random(s));
      final o = _a(m).ofertas.where((x) => x.titulo).firstOrNull;
      if (o != null) {
        conseguidas++;
        expect(m.delMundo(o.rival)!.rank, 0);
      }
    }
    expect(conseguidas, inInclusiveRange(1, 12));
    final m = _manager();
    expect(m.campanaPorElTitulo(_cliente(m, puesto: 8).name), contains('tres primeros'));
  });

  test('patrocinios, campamentos y medios', () {
    final m = _manager();
    final f = _cliente(m, puesto: 2);
    m.cambiarPersonalDeAgencia(PuestoDeAgencia.prensa, 1);
    String t = '';
    for (int s = 0; s < 10 && _a(m).patrocinios.isEmpty; s++) {
      _a(m).representados[f.name]!.ultimoPatrocinio = -99;
      t = m.buscarPatrocinioParaCliente(f.name, rng: Random(s));
    }
    expect(_a(m).patrocinios, isNotEmpty, reason: t);
    f.potentialCap = 95;
    final int nivel = (f.striking + f.grappling + f.cardio + f.takedownDefense + f.fightIq);
    m.pagarCampamento(f.name, rng: Random(1));
    expect(f.striking + f.grappling + f.cardio + f.takedownDefense + f.fightIq, greaterThan(nivel));
    final int seguidores = f.socialMediaFollowers;
    m.rondaDeMedios(f.name);
    expect(f.socialMediaFollowers, greaterThan(seguidores));
    expect(m.rondaDeMedios(f.name), contains('hace poco'));
  });

  test('personal y ojeadores: más clientes, sueldos y una promesa al mes', () {
    final m = _manager();
    final int antes = m.representadosMaximosAhora;
    m.cambiarPersonalDeAgencia(PuestoDeAgencia.asistente, 1);
    expect(m.representadosMaximosAhora, antes + 3);
    m.cambiarOjeadorFijo(kDestinosDeOjeo[2].nombre, true);
    final int ojeados = _a(m).ojeados.length;
    m.pasarElMes();
    expect(_a(m).ojeados.length, ojeados + 1);
    final r = _a(m).resumenDelAno(_a(m).cuentas.first.ano);
    expect(r['Oficina y sueldos'],
        -(kOficinaDeAgencia + sueldoDelPuestoDeAgencia(PuestoDeAgencia.asistente) + kSueldoDeOjeador));
  });

  test('al acabar el contrato: renueva si está contento; si no, se va', () {
    final m = _manager();
    final f = _cliente(m);
    final g = _cliente(m, puesto: 7);
    final int ahora = mesAbsoluto(m.year, m.month);
    _a(m).representados[f.name]!
      ..hasta = ahora
      ..satisfaccion = 80;
    _a(m).representados[g.name]!
      ..hasta = ahora
      ..satisfaccion = 20;
    m.pasarElMes();
    expect(_a(m).representados.containsKey(f.name), isTrue);
    expect(_a(m).representados.containsKey(g.name), isFalse);
  });

  test('se guarda todo', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _manager();
    final f = _cliente(m);
    m.buscarPelea(f.name, rng: Random(1));
    m.cambiarPersonalDeAgencia(PuestoDeAgencia.abogado, 1);
    m.cambiarOjeadorFijo('Brasil', true);
    _a(m).patrocinios.add(PatrocinioDeCliente(f.name, 'Voltio', 1000, 9999));
    await SaveGame.save(m);
    final c = (await SaveGame.load())!.segundaVida!.agencia!;
    expect(c.ofertas.single.cliente, f.name);
    expect(c.cuantos(PuestoDeAgencia.abogado), 1);
    expect(c.ojeadoresFijos, contains('Brasil'));
    expect(c.patrocinios.single.marca, 'Voltio');
    expect(c.representados[f.name]!.hasta, greaterThan(0));
  });
}
