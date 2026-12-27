// Las inversiones siguen contigo al dejar de pelear, hay más negocios y se
// puede comprar parte de una promotora: cara, y rinde según los puestos de
// popularidad que gane o pierda.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mercado.dart';
import 'package:mma_manager/participaciones.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/inversiones.dart';

void _popularidad(Manager m, String acr, double publico) => m.promotorasDelMundo.casas[acr]!.publico = publico;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('son caras, y más cuanto más popular es la promotora', () {
    expect(precioDeParticipacion(0), kPrecioMinimoDeParticipacion);
    expect(precioDeParticipacion(30), greaterThan(150000));
    expect(precioDeParticipacion(95), greaterThan(1500000));
    int antes = 0;
    for (int p = 0; p <= 100; p += 5) {
      final int precio = precioDeParticipacion(p.toDouble());
      expect(precio, greaterThanOrEqualTo(antes));
      expect(precio % 5000, 0);
      antes = precio;
    }
  });

  test('la renta sube con los puestos ganados, baja con los perdidos y tiene tope', () {
    expect(rentaAnual(0), kRentaBase);
    expect(rentaAnual(3), kRentaBase + 3 * kRentaPorPuesto);
    expect(rentaAnual(-2), kRentaBase - 2 * kRentaPorPuesto);
    expect(rentaAnual(-20), 0);
    expect(rentaAnual(50), kRentaMaxima);
  });

  test('subiendo puestos tu parte vale más que lo pagado; bajando, menos', () {
    expect(valorDeLaParte(pagado: 200000, hoy: 200000, ganados: 0), 200000);
    expect(valorDeLaParte(pagado: 200000, hoy: 200000, ganados: 3), 248000);
    expect(valorDeLaParte(pagado: 200000, hoy: 200000, ganados: -3), 152000);
    // Aunque la popularidad diga otra cosa, manda el puesto.
    expect(valorDeLaParte(pagado: 200000, hoy: 120000, ganados: 2), 232000);
    expect(valorDeLaParte(pagado: 200000, hoy: 400000, ganados: -2), 168000);
    expect(valorDeLaParte(pagado: 200000, hoy: 200000, ganados: -40), 50000);
    expect(valorDeLaParte(pagado: 200000, hoy: 200000, ganados: 40), 600000);
  });

  test('comprar una participación cuesta lo que dice, paga cada mes y sube con la popularidad', () {
    final m = carreraConDinero();
    final List<League> ranking = m.rankingDePopularidad;
    expect(ranking.length, greaterThan(8));
    expect(ranking.map((l) => l.acronym), isNot(contains('IMAF')));
    final League l = ranking[ranking.length - 3];
    final int puesto = m.puestoDePopularidad(l.acronym);
    final int precio = precioDeParticipacion(m.popularidadDe(l));
    final int antes = m.money;
    expect(m.comprarParticipacion(l.acronym), contains(l.name));
    expect(m.money, antes - precio);
    expect(m.participaciones.single.puestoCompra, puesto);
    expect(m.rentaDeParticipacion(m.participaciones.single), kRentaBase);
    final int renta = m.rentaDeTusInversiones;
    expect(renta, dividendoDelMes(m.valorDeParticipacion(m.participaciones.single), kRentaBase));
    expect(m.comprarParticipacion(l.acronym), 'Ya tienes una participación en esa promotora.');

    _popularidad(m, l.acronym, 99);
    final p = m.participaciones.single;
    expect(m.puestoDePopularidad(l.acronym), lessThan(puesto));
    expect(m.rentaDeParticipacion(p), greaterThan(kRentaBase));
    expect(m.valorDeParticipacion(p), greaterThan(precio));
    expect(m.rentaDeTusInversiones, greaterThan(renta));
    expect(m.patrimonioNeto, greaterThan(m.money));

    _popularidad(m, l.acronym, 1);
    expect(m.rentaDeParticipacion(p), lessThan(kRentaBase));
    expect(m.valorDeParticipacion(p), lessThan(precio));
  });

  test('vender devuelve lo que vale menos la comisión', () {
    final m = carreraConDinero();
    final League l = m.rankingDePopularidad[5];
    m.comprarParticipacion(l.acronym);
    final int cobro = (m.valorDeParticipacion(m.participaciones.single) * (1 - kComisionDeVenta)).round();
    final int antes = m.money;
    expect(m.venderParticipacion(l.acronym), contains(l.name));
    expect(m.money, antes + cobro);
    expect(m.participaciones, isEmpty);
    expect(m.venderParticipacion(l.acronym), 'Inversión no disponible.');
  });

  test('no más de cuatro promotoras, ni sin dinero, ni con las inversiones apagadas', () {
    final m = carreraConDinero(dinero: 90000);
    final List<League> ranking = m.rankingDePopularidad;
    expect(m.comprarParticipacion(ranking.last.acronym), startsWith('Necesitas'));
    expect(m.money, 90000);
    m.money = 100000000;
    for (int i = 0; i < kParticipacionesALaVez; i++) {
      m.comprarParticipacion(ranking[ranking.length - 1 - i].acronym);
    }
    expect(m.participaciones, hasLength(kParticipacionesALaVez));
    expect(m.comprarParticipacion(ranking.first.acronym), contains('$kParticipacionesALaVez'));
    expect(m.participaciones, hasLength(kParticipacionesALaVez));

    final n = carreraConDinero();
    n.opciones.realismo.poner(Sistema.inversiones, const Ajuste(activo: false));
    expect(n.comprarParticipacion(n.rankingDePopularidad.first.acronym), 'Inversión no disponible.');
    expect(n.participaciones, isEmpty);
  });

  test('si la promotora cierra o la compra otra, se liquida', () {
    for (final bool comprada in [true, false]) {
      final m = carreraConDinero();
      final List<League> ranking = m.rankingDePopularidad;
      final League l = ranking.last;
      m.comprarParticipacion(l.acronym);
      final int pagado = m.participaciones.single.pagado;
      m.estadoDeLigas[l.acronym] = EstadoDeLiga(activa: false, absorbidaPor: comprada ? ranking.first.acronym : null);
      final int antes = m.money;
      m.pasarElMes();
      expect(m.participaciones, isEmpty);
      final int cobro = (pagado * (comprada ? kCobroSiLaCompran : kCobroSiCierra)).round();
      expect((m.cuentasDelAno['Inversiones'] ?? 0) + (m.cuentasAnoPasado['Inversiones'] ?? 0), cobro - pagado);
      expect(m.money, isNot(antes));
    }
  });

  test('retirado, siguen siendo tuyas y siguen pagando', () {
    final m = carreraConDinero();
    final League l = m.rankingDePopularidad[4];
    m.comprarParticipacion(l.acronym);
    m.investMoney(0);
    expect(m.activeInvestments, hasLength(1));
    m.retire('Lo dejo.', voluntaria: true);
    expect(m.isRetired, isTrue);
    expect(m.participaciones, hasLength(1));
    expect(m.activeInvestments, hasLength(1));
    final int cobrado = m.participaciones.single.cobrado;
    final int quedan = m.activeInvestments.single.monthsLeft;
    m.pasarElMes();
    expect(m.participaciones.single.cobrado, greaterThan(cobrado));
    if (m.activeInvestments.isNotEmpty) expect(m.activeInvestments.single.monthsLeft, quedan - 1);
    // Y se puede seguir invirtiendo.
    m.money += 1000000;
    expect(m.investMoney(1), isNot('Inversión no disponible.'));
  });

  test('hay más negocios y caben más a la vez', () {
    expect(availableInvestments.length, greaterThanOrEqualTo(14));
    expect(availableInvestments.map((d) => d['name']).toSet().length, availableInvestments.length);
    final m = carreraConDinero(dinero: 10000000);
    for (int i = 0; i < kInversionesALaVez; i++) {
      m.investMoney(i);
    }
    expect(m.activeInvestments, hasLength(kInversionesALaVez));
    expect(m.investMoney(kInversionesALaVez), contains('$kInversionesALaVez'));
    for (final d in availableInvestments) {
      expect(d['cost'] as int, greaterThan(0));
      // Ninguna gana en su plazo más del doble de lo puesto.
      expect((d['monthlyReturn'] as int) * (d['months'] as int), lessThan(2 * (d['cost'] as int)));
    }
  });

  test('se guardan con la partida', () async {
    final m = carreraConDinero();
    m.comprarParticipacion(m.rankingDePopularidad[3].acronym);
    m.participaciones.single.cobrado = 1234;
    await SaveGame.save(m);
    final cargada = (await SaveGame.load())!;
    expect(cargada.participaciones.single.toRow(), m.participaciones.single.toRow());
  });
}
