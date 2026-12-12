// El jugador (diciembre de 2026): "mejora el dinero y la economía, quiero que
// metas más usos para el dinero, más gastos, que el dinero realmente sirva".
// Ver lib/patrimonio.dart.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/patrimonio.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/vida.dart';

Manager _m({int dinero = 3000000}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
    striking: 80, grappling: 80, submissions: 78, takedownDefense: 80, power: 80, cardio: 80, chin: 80,
    discipline: 80, injuryProneness: 80, fightIq: 80, charisma: 70,
  )
    ..wins = 12
    ..losses = 2;
  return Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = dinero
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
}

/// Pasa al mes siguiente.
void _unMes(Manager m) {
  m
    ..week = 15
    ..pendingEvent = null
    ..advanceWeek();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la casa: se compra, se mejora descontando la de antes y se vende al 85%', () {
    final m = _m(dinero: 1000000);
    final int vidaDeAlquiler = m.costeDeVida;
    expect(m.comprarCasa(1), contains(kCasas[1].nombre));
    expect(m.money, 1000000 - kCasas[1].precio);
    expect(m.costeDeVida, lessThan(vidaDeAlquiler), reason: 'sin alquiler');
    expect(m.hitos.any((h) => h.tipo == TipoHito.vida && h.titulo.contains('primera casa')), isTrue);
    // Mejorarla: se paga la nueva menos lo que te dan por la de ahora.
    final int antes = m.money;
    m.comprarCasa(2);
    expect(antes - m.money, kCasas[2].precio - (kCasas[1].precio * kVentaDeCasa).round());
    // No se puede bajar comprando, ni comprar sin dinero.
    expect(m.comprarCasa(1), contains('Ya tienes'));
    m.money = 1000;
    expect(m.comprarCasa(4), contains('Te faltan'));
    expect(m.patrimonio.casa, 2);
    // Venderla.
    m.money = 0;
    m.ponerExtra(ExtraDeCasa.sauna); // sin dinero: no
    expect(m.patrimonio.extras, isEmpty);
    m.money = 9000;
    m.ponerExtra(ExtraDeCasa.sauna);
    expect(m.patrimonio.extras, contains(ExtraDeCasa.sauna));
    m.money = 0;
    m.venderCasa();
    expect(m.money, (kCasas[2].precio * kVentaDeCasa).round() + (kExtras[ExtraDeCasa.sauna]!.precio * kVentaDeExtras).round());
    expect(m.patrimonio.casa, 0);
    expect(m.patrimonio.extras, isEmpty);
  });

  test('lo de dentro pide su casa: la jaula y la cámara, desde la casa con jardín', () {
    final m = _m();
    expect(m.puedesPonerExtra(ExtraDeCasa.camara), isFalse);
    expect(m.ponerExtra(ExtraDeCasa.camara), contains('Para eso hace falta'));
    m.comprarCasa(2);
    expect(m.puedesPonerExtra(ExtraDeCasa.camara), isTrue);
    m.ponerExtra(ExtraDeCasa.camara);
    m.ponerExtra(ExtraDeCasa.jaula);
    expect(m.patrimonio.extras, containsAll([ExtraDeCasa.camara, ExtraDeCasa.jaula]));
    expect(m.patrimonio.descanso, kCasas[2].descanso);
  });

  test('cada mes: el mantenimiento, la calma en casa y la mansión', () {
    final m = _m();
    m.vida
      ..estado = EstadoSentimental.casado
      ..pareja = 'Ana'
      ..tension = 60;
    m.comprarCasa(4);
    final int seguidores = m.currentFighter.socialMediaFollowers;
    _unMes(m);
    expect(m.cuentasDeLaCarrera['Tu casa'], -kCasas[4].precio - kCasas[4].mantenimiento,
        reason: 'compra y mantenimiento');
    final int antes = m.cuentasDeLaCarrera['Tu casa']!;
    _unMes(m);
    expect(antes - m.cuentasDeLaCarrera['Tu casa']!, kCasas[4].mantenimiento);
    expect(m.currentFighter.socialMediaFollowers, greaterThan(seguidores));
  });

  test('tu gente: la casa de tus padres una vez, el viaje cada seis meses, el fondo por hijo', () {
    final m = _m();
    m.currentFighter.morale = 50;
    m.casaParaTusPadres();
    expect(m.patrimonio.casaDeTusPadres, isTrue);
    expect(m.currentFighter.morale, 75);
    final int dinero = m.money;
    expect(m.casaParaTusPadres(), contains('ya tienen'));
    expect(m.money, dinero);

    expect(m.puedesViajarEnPareja, isFalse, reason: 'sin pareja');
    m.vida
      ..estado = EstadoSentimental.pareja
      ..pareja = 'Ana'
      ..tension = 50
      ..hijos = 2;
    expect(m.puedesViajarEnPareja, isTrue);
    m.viajeEnPareja();
    expect(m.vida.tension, 20);
    expect(m.puedesViajarEnPareja, isFalse);
    expect(m.mesesParaElViaje, kMesesEntreViajesEnPareja);

    expect(m.hijosSinFondo, 2);
    final int antes = m.money;
    m.fondoParaTusHijos();
    expect(antes - m.money, 2 * kFondoPorHijo);
    expect(m.hijosSinFondo, 0);
    m.vida.hijos = 3;
    expect(m.hijosSinFondo, 1, reason: 'el que llega después, aparte');
  });

  test('la fundación: una donación de cada tamaño al año, con reputación y seguidores', () {
    final m = _m();
    final int rep = m.bonusReputation;
    m.donar(1);
    expect(m.bonusReputation, rep + kDonaciones[1].reputacion);
    expect(m.puedesDonar(1), isFalse);
    expect(m.puedesDonar(0), isTrue);
    expect(m.hitos.any((h) => h.titulo == 'Nace tu fundación'), isTrue);
    expect(m.cuentasDelAno['Fundación'], -kDonaciones[1].cantidad);
    m.year++;
    expect(m.puedesDonar(1), isTrue, reason: 'otro año');
  });

  test('el documental: hacen falta seguidores, y devuelve más cuanto más famoso eres', () {
    final m = _m();
    m.currentFighter.socialMediaFollowers = 100000;
    expect(m.puedesHacerDocumental(1), isFalse, reason: 'pide 250K');
    expect(m.puedesHacerDocumental(0), isTrue);
    // Con los justos se pierde; con muchos más, se gana.
    expect(rendimientoDelDocumental(250000, 250000), lessThan(1));
    expect(rendimientoDelDocumental(1000000, 250000), greaterThan(1.4));
    m.currentFighter.socialMediaFollowers = 1000000;
    final int vuelve = m.devolucionDelDocumental(1);
    m.hacerDocumental(1);
    expect(m.patrimonio.documental, 1);
    expect(m.puedesHacerDocumental(0), isFalse, reason: 'uno a la vez');
    final int pagado = m.cuentasDeLaCarrera['Documental']!;
    for (int i = 0; i < kMesesDeRegalias + 2; i++) {
      _unMes(m);
    }
    expect(m.cuentasDeLaCarrera['Documental']! - pagado, closeTo(vuelve, kMesesDeRegalias.toDouble()));
    expect(m.patrimonio.documental, -1);
    expect(m.mesesParaOtroDocumental, greaterThan(0), reason: 'dos años entre uno y otro');
  });

  test('la lista de los más ricos: con dinero de verdad, eres el primero', () {
    final m = _m(dinero: 0);
    final (lista, puesto) = m.listaDeLosMasRicos();
    expect(lista, hasLength(10));
    expect(puesto, 0, reason: 'sin dinero no cuentas');
    for (int i = 1; i < lista.length; i++) {
      expect(lista[i - 1].dinero, greaterThanOrEqualTo(lista[i].dinero));
    }
    m.money = lista.first.dinero + 100000; // con margen para los gastos del mes
    final (_, arriba) = m.listaDeLosMasRicos();
    expect(arriba, 1);
    _unMes(m);
    expect(m.patrimonio.mejorPuesto, 1);
    expect(m.hitos.any((h) => h.titulo == 'El más rico del MMA'), isTrue);
    // Lo que vale la casa cuenta.
    final int neto = m.patrimonioNeto;
    m.comprarCasa(1);
    expect(m.patrimonioNeto, neto - kCasas[1].precio + (kCasas[1].precio * kVentaDeCasa).round());
  });

  test('todo se guarda', () async {
    final m = _m();
    m.vida
      ..estado = EstadoSentimental.pareja
      ..pareja = 'Ana';
    m
      ..comprarCasa(3)
      ..ponerExtra(ExtraDeCasa.jaula)
      ..casaParaTusPadres()
      ..viajeEnPareja()
      ..donar(2);
    m.currentFighter.socialMediaFollowers = 300000;
    m.hacerDocumental(1);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final p = c.patrimonio;
    expect(p.casa, 3);
    expect(p.extras, {ExtraDeCasa.jaula});
    expect(p.casaDeTusPadres, isTrue);
    expect(p.ultimoViaje, m.patrimonio.ultimoViaje);
    expect(p.ultimaDonacion[2], m.year);
    expect(p.donado, kDonaciones[2].cantidad);
    expect(p.documental, 1);
    expect(p.regaliaMensual, m.patrimonio.regaliaMensual);
    expect(p.mesesDeRegalias, kMesesDeRegalias);
  });
}
