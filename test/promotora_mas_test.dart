// Lo que se añadió a la promotora en diciembre de 2026: retener o despedir a
// la estrella que quiere una grande, la cara de la promotora y el torneo
// propio. El jugador eligió estas propuestas de una lista de diez.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/metas_de_negocio.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _promotor({int prestigio = 30}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo Promotor'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = 600000
    ..mercadoVivo = false;
  m.empezarComoPromotor();
  m.segundaVida!.promotora!.prestigio = prestigio;
  m.meterEnLaCaja(2000000);
  return m;
}

/// Ficha a [n] de un mismo peso.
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

/// Todos sanos y con peleas en el contrato, para que el torneo no se pare.
void _sanos(Manager m) {
  for (final c in _p(m).contratos.values) {
    c
      ..bajaHasta = -1
      ..peleas = max(c.peleas, 3)
      ..animo = 80;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('retener a la estrella: le subes la bolsa y la grande se va', () {
    final m = _promotor();
    final Fighter f = _fichar(m, 2).first;
    final ContratoDePeleador c = _p(m).contratos[f.name]!;
    final int antes = c.bolsa;
    _p(m).ofertasDeFuera[f.name] = ('UFA', 100000);
    final int nueva = m.bolsaParaRetener(f.name);
    expect(nueva, greaterThanOrEqualTo((antes * 1.4).round() - 50));
    m.retenerAnteOfertaDeFuera(f.name);
    expect(c.bolsa, nueva);
    expect(_p(m).ofertasDeFuera, isEmpty);
    expect(_p(m).contratos.containsKey(f.name), isTrue);
  });

  test('una última pelea en casa: vende más y después se va a la grande', () {
    final m = _promotor();
    final List<Fighter> l = _fichar(m, 4);
    _sanos(m);
    final Fighter estrella = l.first;
    _p(m).ofertasDeFuera[estrella.name] = ('UFA', 120000);
    m.despedidaAnteOfertaDeFuera(estrella.name);
    expect(_p(m).despedidas.containsKey(estrella.name), isTrue);
    final int caja = _p(m).caja;
    // Una baja de última hora puede tumbar la pelea: se vuelve a intentar.
    for (int i = 0; i < 4 && _p(m).contratos.containsKey(estrella.name); i++) {
      _sanos(m);
      _p(m).cartel = [PeleaDelCartel(estrella.name, l[1].name), PeleaDelCartel(l[2].name, l[3].name)];
      m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[1], rng: Random(10 + i));
      m.pasarElMes(rng: Random(i));
    }
    expect(_p(m).contratos.containsKey(estrella.name), isFalse);
    expect(_p(m).despedidas, isEmpty);
    expect(estrella.leagueTag, 'UFA');
    expect(_p(m).vendidosALaUfa, 1);
    expect(_p(m).cuentas.any((x) => x.concepto == 'Rescisiones' && x.importe == 120000), isTrue,
        reason: 'cobras la rescisión (caja antes: $caja)');
  });

  test('si no se despide en cuatro meses, se va igual', () {
    final m = _promotor();
    final Fighter f = _fichar(m, 2).first;
    _p(m).ofertasDeFuera[f.name] = ('UFA', 90000);
    m.despedidaAnteOfertaDeFuera(f.name);
    for (int i = 0; i < 6; i++) {
      m.pasarElMes(rng: Random(i));
    }
    expect(_p(m).contratos.containsKey(f.name), isFalse);
    expect(f.leagueTag, 'UFA');
  });

  test('la cara de la promotora: vende más, pide más al renovar y se va al soltarla', () {
    final m = _promotor();
    final List<Fighter> l = _fichar(m, 2);
    final String n = l.first.name;
    final int pide = m.pideAlRenovar(n);
    m.elegirCara(n);
    expect(_p(m).cara, n);
    expect(m.pideAlRenovar(n), greaterThanOrEqualTo((pide * 1.2).round() - 50));
    expect(tironDeLaCara(0), closeTo(1.10, 1e-9));
    expect(tironDeLaCara(10), closeTo(1.35, 1e-9));
    m.soltar(n);
    expect(_p(m).cara, isNull);
  });

  test('el torneo: cuadro de ocho, ronda a ronda, y el ganador pide el título', () {
    final m = _promotor(prestigio: 35);
    final List<Fighter> l = _fichar(m, 9);
    final String peso = l.first.weightClass;
    expect(m.motivoParaNoTorneo(peso, 8), isNull);
    m.montarTorneo(peso, 8);
    final TorneoDePromotora t = _p(m).torneo!;
    expect(t.cuadro.toSet().length, 8);
    expect(t.crucesPendientes.length, 4);
    expect(m.motivoParaNoTorneo(peso, 4), isNotNull, reason: 'uno a la vez');
    final int premio = t.premio;
    // Con una plantilla corta, entre las bajas y que un evento pide dos peleas,
    // un cuadro de ocho puede pasar del año (medido: de 7 a 17 meses).
    for (int mes = 0; mes < 24 && _p(m).torneo != null; mes++) {
      _sanos(m);
      // La propuesta pone primero los cruces del torneo y rellena con los demás
      // (un evento necesita dos peleas, y la final es una).
      m.usarLaPropuesta();
      // (Un cruce con alguien suspendido por la comisión espera al mes que viene.)
      expect(m.meterRondaDelTorneo(), 0, reason: 'la propuesta ya mete los cruces que se pueden pelear');
      m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[1], rng: Random(mes));
      m.pasarElMes(rng: Random(100 + mes));
    }
    expect(_p(m).torneo, isNull,
        reason: 'el torneo termina: ${_p(m).torneo?.vivos} ${_p(m).torneo?.pasan} ${m.segundaVida!.diario.reversed.take(12)}');
    expect(_p(m).torneosCelebrados, 1);
    expect(_p(m).cuentas.any((x) => x.concepto == 'Premio del torneo' && x.importe == -premio), isTrue);
    final String ganador = m.segundaVida!.diario.lastWhere((d) => d.contains('gana el torneo')).split(' gana el torneo').first;
    expect((_p(m).rachas[ganador] ?? 0), greaterThanOrEqualTo(3));
  });

  test('si uno del torneo se va, su rival pasa sin pelear', () {
    final m = _promotor();
    final List<Fighter> l = _fichar(m, 4);
    m.montarTorneo(l.first.weightClass, 4);
    final TorneoDePromotora t = _p(m).torneo!;
    final (String a, String b) = t.crucesPendientes.first;
    m.soltar(a);
    expect(t.pasan, contains(b));
    expect(t.crucesPendientes.length, 1);
  });

  test('la cara, las despedidas y el torneo se guardan', () async {
    final m = _promotor();
    final List<Fighter> l = _fichar(m, 6);
    m.elegirCara(l.first.name);
    _p(m).ofertasDeFuera[l[5].name] = ('UFA', 50000);
    m.despedidaAnteOfertaDeFuera(l[5].name);
    m.montarTorneo(l.first.weightClass, 4);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final Promotora p = c.segundaVida!.promotora!;
    expect(p.cara, l.first.name);
    expect(p.despedidas[l[5].name]?.$1, 'UFA');
    expect(p.torneo?.cuadro, _p(m).torneo!.cuadro);
  });

  test('las metas: la primera noche se cobra, y una sola vez', () {
    final m = _promotor();
    _fichar(m, 4);
    m.usarLaPropuesta();
    expect(m.metasDe(OficioDeMeta.promotora).where((x) => x.$4), isEmpty);
    expect(m.celebrarEvento(kTiposDeRecinto[0], m.sedeDeCasa, kPromocion[0], rng: Random(1)), isNotNull);
    expect(m.segundaVida!.logros, contains('p_evento1'));
    expect(_p(m).cuentas.where((x) => x.concepto == 'Metas').map((x) => x.importe), contains(5000));
    expect(m.revisarLasMetas(), isEmpty, reason: 'no se cobra dos veces');
    expect(m.metasDe(OficioDeMeta.agencia), isEmpty, reason: 'sin agencia no hay metas de agente');
  });

  test('vender la promotora: cobras su valor y queda en tu legado', () async {
    final m = _promotor();
    _fichar(m, 4);
    final int valor = m.valorDeLaPromotora;
    expect(valor, greaterThan(_p(m).caja), reason: 'vale más que su caja: tiene plantilla');
    final int antes = m.money;
    m.venderPromotora();
    expect(m.money, antes + valor);
    expect(_p(m).activa, isFalse);
    expect(_p(m).contratos, isEmpty);
    expect(m.segundaVida!.legado.single, contains('Vendida'));
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.segundaVida!.legado, m.segundaVida!.legado);
    expect(c.segundaVida!.logros, m.segundaVida!.logros);
  });

  test('vender la agencia: cobras y queda en tu legado', () {
    final m = _promotor();
    m.empezarComoManager(clientesIniciales: 2);
    final int valor = m.valorDeLaAgencia;
    expect(valor, greaterThan(0));
    final int antes = m.money;
    m.venderAgencia();
    expect(m.money, antes + valor);
    expect(m.segundaVida!.agencia!.activa, isFalse);
    expect(m.segundaVida!.legado.last, contains('agencia'));
  });
}
