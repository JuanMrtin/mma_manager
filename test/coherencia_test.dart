// Nadie pelea en dos sitios. El jugador (diciembre de 2026): "analiza posibles
// incoherencias como que firmes para un evento un peleador tuyo que ya tenga
// contrato con otra". Un mismo mundo para el establo, la agencia, tu
// promotora y las ligas: quien tiene pelea con fecha no entra en otra, quien
// firma con tu promotora pelea solo para ti y las grandes tienen a los suyos
// en exclusiva.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agencia_pro.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/promotora_pro.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:shared_preferences/shared_preferences.dart';

const String _ligero = 'Lightweight (155 lbs)';

Manager _negocio() {
  final m = Manager(
    name: 'Tú',
    currentFighter: Fighter(
      name: 'Javier Mendoza', nickname: '', age: 40, weightClass: _ligero,
      striking: 50, grappling: 50, submissions: 50, takedownDefense: 50,
      power: 50, cardio: 50, chin: 50, discipline: 75, injuryProneness: 60, fightIq: 60, charisma: 65,
    ),
  );
  m
    ..initGlobalFighters(generateDatabase())
    ..isRetired = true
    ..money = 900000
    ..paisDelJugador = 'España'
    ..segundaVida = SegundaVida(desde: m.year, fama: 60);
  m.empezarComoPromotor(pesos: [_ligero], plantillaInicial: 4);
  m.empezarComoManager();
  return m;
}

int _prestigio(Fighter f) =>
    availableLeagues.where((l) => l.acronym == ligaDeEtiqueta(f.leagueTag)).firstOrNull?.prestige ?? 0;

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('las grandes tienen a los suyos en exclusiva, aunque sean de tu gente', () {
    final m = _negocio();
    final Promotora p = m.segundaVida!.promotora!;
    final Fighter grande = m.mundo.firstWhere((f) => _prestigio(f) >= 75 && f.age <= 34);
    expect(_prestigio(grande), greaterThan(p.prestigio));
    // Aunque sea tu cliente, no pelea en tu promotora.
    m.segundaVida!.agencia!.representados[grande.name] = Representado(desde: 0, comision: 10);
    expect(m.esDeTuGente(grande), isTrue);
    expect(m.porQueNoFirma(grande), contains('exclusiva'));
    expect(m.fichar(grande), contains('exclusiva'));
    expect(p.contratos.containsKey(grande.name), isFalse);
    expect(m.fichables(cuantos: 60).map((f) => f.name), isNot(contains(grande.name)));
  });

  test('quien firma con tu promotora no recibe peleas de fuera', () {
    final m = _negocio();
    final Promotora p = m.segundaVida!.promotora!;
    final String suyo = p.contratos.keys.first;
    expect(m.peleaSoloParaTi(suyo), isTrue);
    // Ni la agencia le busca pelea en su liga de antes.
    m.segundaVida!.agencia!.representados[suyo] = Representado(desde: 0, comision: 10);
    expect(m.buscarPelea(suyo), contains('tu promotora'));
    expect(m.segundaVida!.agencia!.ofertas.where((o) => o.cliente == suyo), isEmpty);
  });

  test('una pelea pactada por tu agencia le saca de tu cartel', () {
    final m = _negocio();
    final Promotora p = m.segundaVida!.promotora!;
    final String suyo = p.contratos.keys.first;
    expect(m.propuestaDeCartel().any((c) => c.a == suyo || c.b == suyo), isTrue);
    m.segundaVida!.agencia!.pactadas.add(OfertaDePelea(suyo, 'Otro Cualquiera', 'AFL', 1000, 0));
    expect(m.tienePeleaPendiente(suyo), isTrue);
    expect(m.propuestaDeCartel().any((c) => c.a == suyo || c.b == suyo), isFalse);
    expect(m.rivalesPosibles(p.contratos.keys.last).map((f) => f.name), isNot(contains(suyo)));
  });

  test('una oferta de la agencia se cae si uno de los dos se compromete antes', () {
    final m = _negocio();
    final a = m.segundaVida!.agencia!;
    final Fighter cliente = m.mundo.firstWhere((f) =>
        !m.segundaVida!.promotora!.contratos.containsKey(f.name) && _prestigio(f) > 0 && _prestigio(f) < 60);
    final Fighter rival = m.mundo.firstWhere((f) => f.name != cliente.name && f.weightClass == cliente.weightClass);
    a.representados[cliente.name] = Representado(desde: 0, comision: 10);
    final OfertaDePelea o = OfertaDePelea(cliente.name, rival.name, 'AFL', 1000, 0);
    a.ofertas.add(o);
    // El rival firma con tu promotora entre medias.
    m.segundaVida!.promotora!.contratos[rival.name] = ContratoDePeleador(peleas: 3, bolsa: 1000, desde: 0);
    expect(m.aceptarOferta(o), contains('se cae'));
    expect(a.pactadas, isEmpty);
    expect(a.ofertas, isEmpty);
  });

  test('nadie pelea dos veces la misma noche', () {
    final m = _negocio();
    final Promotora p = m.segundaVida!.promotora!;
    final List<String> l = m.plantillaDelPeso(_ligero).map((f) => f.name).toList();
    expect(m.ponerPelea(l[0], l[1]), isNull);
    // El primero ya está: no puede volver a entrar, ni como uno ni como otro.
    expect(m.ponerPelea(l[0], l[2]), contains('ya está en el cartel'));
    expect(m.ponerPelea(l[2], l[0]), isNotNull);
    expect(p.cartel.length, 1);
  });

  test('quien se compromete fuera después de montar el cartel se cae de él', () {
    final m = _negocio();
    final Promotora p = m.segundaVida!.promotora!;
    final List<String> l = m.plantillaDelPeso(_ligero).map((f) => f.name).toList();
    p.cartel = [PeleaDelCartel(l[0], l[1]), PeleaDelCartel(l[2], l[3])];
    m.segundaVida!.agencia!.pactadas.add(OfertaDePelea(l[0], 'Otro Cualquiera', 'AFL', 1000, 0));
    m.programarEvento(kTiposDeRecinto[0], kCiudades.firstWhere((c) => c.ciudad == 'Madrid'), 0, dias: 14);
    final noche = m.prepararLaNoche(rng: Random(1));
    expect(noche, isNotNull);
    final Set<String> pelean = {for (final c in noche!.peleas) ...[c.a, c.b]};
    expect(pelean, isNot(contains(l[0])));
    expect(noche.avisos.join(' '), contains(l[0]));
  });

  test('no te representas ni te fichas a ti mismo', () {
    final m = _negocio();
    expect(m.representar(m.currentFighter), contains('contigo'));
    expect(m.porQueNoFirma(m.currentFighter), contains('contigo'));
  });
}
