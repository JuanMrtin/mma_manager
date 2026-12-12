// El oficio de promotor a fondo (lib/promotora_pro.dart): semana de pelea,
// precio de las entradas, pesaje, programa de salud, interinos, revanchas,
// plataforma, fan fest, co-promoción y contenido.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _promotor({int prestigio = 50}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo Promotor'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = 600000
    ..mercadoVivo = false;
  m.empezarComoPromotor();
  m.segundaVida!.promotora!.prestigio = prestigio;
  m.meterEnLaCaja(300000);
  return m;
}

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
  test('el precio de las entradas: popular llena, premium cobra', () {
    expect(factorDePrecio(PrecioDeEntradas.premium), greaterThan(factorDePrecio(PrecioDeEntradas.popular)));
    expect(demandaPorPrecio(PrecioDeEntradas.popular), greaterThan(demandaPorPrecio(PrecioDeEntradas.premium)));
    expect(probDeFallarElPeso(medico: true), lessThan(probDeFallarElPeso(medico: false)));
    expect(costeDelProgramaDeSalud(80), greaterThan(costeDelProgramaDeSalud(20)));
  });

  test('la semana de pelea vende más y se paga; la co-promoción reparte', () {
    int publicoCon({required bool semana}) {
      final m = _promotor();
      _fichar(m, 6);
      m.usarLaPropuesta();
      m.ponerSemanaDePelea(rueda: semana, caraACara: semana);
      final c = m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[0], rng: Random(4))!;
      if (semana) {
        expect(_p(m).resumenDelAno(m.year)['Semana de pelea'] ?? 0, lessThan(0), reason: 'la rueda de prensa se paga');
        expect(m.ruedaDePrensa, isFalse, reason: 'vale para un evento');
      }
      return c.publico;
    }
    expect(publicoCon(semana: true), greaterThanOrEqualTo(publicoCon(semana: false)));

    final m = _promotor();
    final List<String> socios = m.sociosPosibles();
    expect(socios, isNotEmpty);
    expect(m.coPromocionar(socios.first), contains(socios.first));
    expect(m.coPromocionar('NO EXISTE'), contains('no quiere'));
  });

  test('plataforma propia, contenido y fan fest', () {
    final m = _promotor(prestigio: 20);
    expect(m.lanzarPlataforma(), contains('prestigio'));
    _p(m).prestigio = 60;
    expect(m.lanzarPlataforma(), contains('Sale tu plataforma'));
    _p(m).fans = 40000;
    m.cambiarContenido(true);
    final int fans = _p(m).fans;
    m.pasarElMes();
    m.pasarElMes();
    expect(m.suscriptores, greaterThan(0));
    expect(_p(m).fans, greaterThan(fans), reason: 'el contenido trae aficionados');
    final c = m.sedesPosibles.first;
    expect(m.hacerFanFest(c), contains('Fan fest'));
    expect(m.hacerFanFest(c), contains('hace poco'));
  });

  test('el interino: con el campeón lesionado se pelea por el cinturón interino', () {
    final m = _promotor();
    final List<Fighter> suyos = _fichar(m, 6);
    final p = _p(m);
    final String peso = suyos.first.weightClass;
    p.campeones[peso] = suyos.first.name;
    p.contratos[suyos.first.name]!.bajaHasta = mesAbsoluto(m.year, m.month) + 6;
    expect(m.pesosParaInterino(), contains(peso));
    expect(m.avisosDeLaPromotora.any((a) => a.$2.contains('interino')), isTrue);
    p.cartel = [];
    expect(m.montarInterino(peso), contains('interino'));
    // Un evento necesita dos peleas: otra más con los que quedan.
    final List<String> enElCartel = [p.cartel.first.a, p.cartel.first.b, suyos.first.name];
    final List<Fighter> otros = suyos.where((f) => !enElCartel.contains(f.name)).toList();
    p.cartel.add(PeleaDelCartel(otros[0].name, otros[1].name));
    m.celebrarEvento(kTiposDeRecinto[1], m.sedeDeCasa, kPromocion[0], rng: Random(9));
    expect(m.interinos[peso], isNotNull);
    expect(p.campeones[peso], suyos.first.name, reason: 'el campeón sigue siendo el campeón');
  });

  test('todo se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _promotor();
    m
      ..ponerPrecioDeLasEntradas(PrecioDeEntradas.premium)
      ..ponerPoliticaDePeso(PoliticaDePeso.cancelar)
      ..cambiarProgramaDeSalud(true);
    m.revanchasPedidas.add('A|B');
    m.interinos['Lightweight (155 lbs)'] = 'X';
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.precioDeLasEntradas, PrecioDeEntradas.premium);
    expect(c.politicaDePeso, PoliticaDePeso.cancelar);
    expect(c.programaDeSalud, isTrue);
    expect(c.revanchasPedidas, {'A|B'});
    expect(c.interinos, m.interinos);
  });
}
