// La promotora a fondo (lib/promotora_pro.dart): ciudades y países, contratos y
// renovaciones, interés en firmar, lesiones, tele, PPV, patrocinadores,
// personal, banco, series de aspirantes, las grandes que te compran a los
// tuyos y superar a la UFA.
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

Manager _promotor({int dinero = 600000, int prestigio = 10}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo Promotor'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = dinero
    ..mercadoVivo = false;
  m.empezarComoPromotor();
  m.segundaVida!.promotora!.prestigio = prestigio;
  m.meterEnLaCaja(200000);
  return m;
}

/// Ficha a [n] del peso con más candidatos que firman.
List<Fighter> _fichar(Manager m, int n) {
  final Map<String, List<Fighter>> porPeso = {};
  for (final f in m.mundo) {
    if (f.age <= 34 && m.porQueNoFirma(f) == null && puedePelear(f, m.year, m.month) && f.wins + f.losses > 0) {
      porPeso.putIfAbsent(f.weightClass, () => []).add(f);
    }
  }
  final List<Fighter> l = (porPeso.values.toList()..sort((a, b) => b.length.compareTo(a.length))).first.take(n).toList();
  for (final f in l) {
    m.fichar(f);
  }
  return l;
}

Promotora _p(Manager m) => m.segundaVida!.promotora!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el interés en firmar: el dinero, el prestigio y la tierra', () {
    final m = _promotor();
    final Fighter f = m.mundo.firstWhere((x) => nivelDe(x) >= 68 && nivelDe(x) <= 72);
    final int base = m.interesDe(f);
    expect(m.interesDe(f, bolsa: bolsaDeMercado(f) * 2), greaterThan(base));
    _p(m).prestigio = 50;
    expect(m.interesDe(f), greaterThan(base));
  });

  test('fuera de casa: viajes, licencia la primera vez, comisión atlética', () {
    final m = _promotor(prestigio: 30);
    _fichar(m, 6);
    m.usarLaPropuesta();
    final Ciudad londres = kCiudades.firstWhere((c) => c.ciudad == 'Londres');
    final c = m.celebrarEvento(kTiposDeRecinto[1], londres, kPromocion[1], rng: Random(1))!;
    expect(c.licencia, licenciaDePais(londres));
    expect(c.viajes, greaterThan(0), reason: 'nadie de la plantilla es británico');
    expect(c.comision, (c.entradas * londres.tasa / 100).round());
    expect(_p(m).licencias, contains('Reino Unido'));
  });

  test('el canon: una sede que paga por acogerte, solo si tienes nombre', () {
    final Ciudad riad = kCiudades.firstWhere((c) => c.ciudad == 'Riad');
    expect(canonDeLaSede(riad, riad.prestigioMinimo), 0);
    expect(canonDeLaSede(riad, riad.prestigioMinimo + 10), riad.canon);
  });

  test('contratos: se gastan peleas, se renueva con lo que pide, el abogado renueva solo', () {
    final m = _promotor();
    _fichar(m, 4);
    final p = _p(m);
    final String n = p.plantilla.first;
    p.contratos[n]!.peleas = 0;
    expect(m.pendientesDeRenovar, contains(n));
    final int pide = m.pideAlRenovar(n);
    expect(pide, greaterThanOrEqualTo(p.contratos[n]!.bolsa));
    expect(m.renovar(n, bolsa: pide), contains('renueva'));
    expect(p.contratos[n]!.peleas, 3);
    // Con abogado, al cerrar el mes renueva a los que valen.
    final String otro = p.plantilla[1];
    p.contratos[otro]!.peleas = 0;
    m.cambiarPersonal(PuestoDePersonal.abogado, true);
    m.pasarElMes();
    expect(p.contratos[otro]?.peleas ?? -1, isNot(0), reason: 'o renovado o se fue');
  });

  test('ofrecer mucho menos de lo que pide: no acepta, y muy molesto se va', () {
    final m = _promotor();
    _fichar(m, 2);
    final p = _p(m);
    final String n = p.plantilla.first;
    p.contratos[n]!
      ..peleas = 0
      ..animo = 40;
    final String t = m.renovar(n, bolsa: 100, rng: Random(1));
    expect(t, isNot(contains('renueva')));
    expect(p.contratos.containsKey(n), isFalse, reason: 'con el ánimo por los suelos, se va');
  });

  test('lesiones: quien cae por KO se queda fuera unos meses y no entra en el cartel', () {
    final m = _promotor();
    _fichar(m, 4);
    final p = _p(m);
    final String n = p.plantilla.first;
    p.contratos[n]!.bajaHasta = mesAbsoluto(m.year, m.month) + 3;
    expect(m.libresParaElCartel().map((f) => f.name), isNot(contains(n)));
  });

  test('la tele: llega con el nombre, paga por evento y exige eventos', () {
    final m = _promotor(prestigio: 45);
    final p = _p(m);
    for (int i = 0; i < 30 && p.ofertaDeTele == null; i++) {
      m.pasarElMes(rng: Random(i));
    }
    expect(p.ofertaDeTele, isNotNull);
    m.firmarTele();
    expect(p.tele, isNotNull);
    _fichar(m, 6);
    m.usarLaPropuesta();
    final c = m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[1], rng: Random(2))!;
    // Si se cae la estelar (lib/realismo.dart), la cadena paga menos.
    expect(c.tv, anyOf(p.tele!.porEvento, (p.tele!.porEvento * kTeleSinEstelar).round()));
    // Al cerrar el año sin dar los eventos, la cadena se va.
    p.eventosDelAno = 0;
    while (m.month != 12) {
      m.pasarElMes();
    }
    m.pasarElMes();
    expect(p.tele, isNull);
  });

  test('el PPV: solo con una tele que lo dé', () {
    final m = _promotor(prestigio: 70);
    final p = _p(m);
    _fichar(m, 6);
    m.usarLaPropuesta();
    expect(m.puedeHacerPpv, isFalse);
    p.tele = ContratoDeTele('Plataforma', 50000, 10, mesAbsoluto(m.year, m.month) + 24, ppv: true);
    final c = m.celebrarEvento(kTiposDeRecinto[2], m.sedeDeCasa, kPromocion[2], ppv: true, rng: Random(3))!;
    expect(c.ppv, greaterThan(0));
  });

  test('patrocinadores de la promotora: pagan por evento', () {
    final m = _promotor(prestigio: 30);
    final p = _p(m);
    p.ofertaDePatrocinio = ofertaDePatrocinio(30, p.fans, mesAbsoluto(m.year, m.month), Random(1));
    final int porEvento = p.ofertaDePatrocinio!.porEvento;
    m.firmarPatrocinio();
    _fichar(m, 6);
    m.usarLaPropuesta();
    final int base = patrocinioDelEvento(p.prestigio);
    final c = m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[1], rng: Random(4))!;
    expect(c.patrocinio, base + porEvento);
  });

  test('el personal cobra cada mes y el banco presta con intereses', () {
    final m = _promotor();
    final p = _p(m);
    m.cambiarPersonal(PuestoDePersonal.marketing, true);
    m.cambiarPersonal(PuestoDePersonal.medico, true);
    expect(m.pedirPrestamo(creditoMaximo(p.prestigio) + 1), contains('no te presta'));
    m.pedirPrestamo(50000);
    expect(p.deuda, 50000);
    m.pasarElMes();
    final r = p.resumenDelAno(p.cuentas.last.ano);
    expect(r['Personal'], -(sueldoDelPuesto(PuestoDePersonal.marketing) + sueldoDelPuesto(PuestoDePersonal.medico)));
    expect(r['Intereses'], -(50000 * kInteresMensual).round());
    m.devolverPrestamo(50000);
    expect(p.deuda, 0);
    expect(p.balance, lessThan(0), reason: 'el préstamo no cuenta como negocio; los intereses sí');
  });

  test('las series de aspirantes: los que ganan quieren firmar contigo', () {
    final m = _promotor();
    final p = _p(m);
    final c = m.celebrarSeries(m.sedeDeCasa, rng: Random(1))!;
    expect(c.peleas, isNotEmpty);
    expect(p.ganadoresDeLasSeries, isNotEmpty);
    final Fighter g = m.delMundo(p.ganadoresDeLasSeries.first)!;
    expect(m.esDeTuGente(g), isTrue);
    expect(m.fichar(g, bolsa: 600), contains('acepta'));
    expect(m.motivoParaNoSeries(m.sedeDeCasa), contains('este mes'));
  });

  test('una grande quiere a tu estrella: paga la rescisión', () {
    final m = _promotor(prestigio: 20);
    final List<Fighter> l = _fichar(m, 2);
    final p = _p(m);
    final Fighter estrella = l.first
      ..striking = 85
      ..grappling = 85
      ..submissions = 85
      ..takedownDefense = 85
      ..power = 85
      ..cardio = 85
      ..chin = 85
      ..fightIq = 85;
    p.rachas[estrella.name] = 3;
    p.contratos[estrella.name]!.ultimaPelea = mesAbsoluto(m.year, m.month);
    for (int i = 0; i < 80 && !p.ofertasDeFuera.containsKey(estrella.name); i++) {
      p.contratos[estrella.name]!
        ..ultimaPelea = mesAbsoluto(m.year, m.month)
        ..peleas = 3;
      m.pasarElMes(rng: Random(i));
    }
    expect(p.ofertasDeFuera.containsKey(estrella.name), isTrue);
    final int caja = p.caja;
    final int fee = p.ofertasDeFuera[estrella.name]!.$2;
    m.aceptarOfertaDeFuera(estrella.name);
    expect(p.caja, caja + fee);
    expect(p.contratos.containsKey(estrella.name), isFalse);
  });

  test('superar a la UFA', () {
    final m = _promotor(prestigio: 99);
    _fichar(m, 6);
    m.usarLaPropuesta();
    _p(m).prestigio = 100;
    expect(m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[2], rng: Random(5)), isNotNull);
    expect(_p(m).superasteALaUfa, isTrue);
    expect(m.puestoDeTuPromotora, 1);
  });

  test('se guarda todo', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _promotor(prestigio: 40);
    _fichar(m, 4);
    final p = _p(m);
    m.cambiarPersonal(PuestoDePersonal.ojeador, true);
    m.pedirPrestamo(10000);
    m.ponerBonoDeLaNoche(2000);
    p.tele = ContratoDeTele('Canal', 15000, 8, 9999);
    p.patrocinios.add(const PatrocinioDePromotora('Voltio', SectorDeMarca.bebida, 3000, 4, 9999));
    p.licencias.add('Francia');
    await SaveGame.save(m);
    final c = (await SaveGame.load())!.segundaVida!.promotora!;
    expect(c.contratos.length, p.contratos.length);
    expect(c.personal, contains(PuestoDePersonal.ojeador));
    expect(c.deuda, 10000);
    expect(c.bonoDeLaNoche, 2000);
    expect(c.tele!.cadena, 'Canal');
    expect(c.patrocinios.single.marca, 'Voltio');
    expect(c.licencias, contains('Francia'));
  });
}
