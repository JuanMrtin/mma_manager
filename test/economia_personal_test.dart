// El dinero de tu carrera (lib/economia.dart y lib/economia_de_la_partida.dart):
// lo que se debe se debe, siempre hay salida, lo caro se pega y lo que va mal
// va mal por algo que se ve.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/aficion_de_la_partida.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/economia.dart';
import 'package:mma_manager/economia_de_la_partida.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/negociacion.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir({int dinero = 60000}) async {
  sembrarAzar(5);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..contrato = Contrato(peleas: 3, bolsa: 20000, bonus: 20000)
    ..currentContractPurse = 20000
    ..fightsLeftOnContract = 3
    ..injuredWeeks = 0
    ..money = dinero;
  m.asegurarLosTuyos();
  m.mesDelBolsillo();
  m.pendingEvent = null;
  return m;
}

void _pasa(Manager m, [int meses = 1]) {
  for (int i = 0; i < meses; i++) {
    m.month++;
    if (m.month > 12) {
      m.month = 1;
      m.year++;
    }
    m.mesDelBolsillo();
    m.cerrarElMesEnRojo();
    m.pendingEvent = null;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  test('los primeros escalones, como siempre; los caros se pegan', () async {
    for (final (int d, int coste) in const [(0, 300), (10000, 300), (10001, 700), (50001, 1500), (100001, 4000)]) {
      expect(kTrenes[trenQuePega(d)].coste, coste);
    }
    final m = await _abrir(dinero: 60000);
    expect(m.costeDelTren, 1500);
    m.money = 9000;
    _pasa(m);
    expect(m.costeDelTren, 300, reason: 'abajo se baja solo');
    m.money = 3000000;
    _pasa(m, 16);
    expect(m.trenDeHoy, 5);
    m.money = 120000;
    _pasa(m);
    expect(m.trenDeHoy, 5, reason: 'arriba no: los tuyos se han hecho');
    final int moral = m.currentFighter.morale;
    m.apretarse();
    expect(m.trenDeHoy, 4);
    expect(m.currentFighter.morale, lessThan(moral));
    expect(m.apretarse(), contains('reciente'));
    m.money = 90000000;
    _pasa(m, 12);
    expect(m.trenDeHoy, 4, reason: 'el tope que pusiste se respeta');
  });

  test('lo que falta no se perdona, y siempre se sale', () async {
    final m = await _abrir(dinero: -17000);
    m.cerrarElMesEnRojo();
    expect(m.money, -5000);
    expect(m.bolsillo.loQueDebes, 12000);
    final Deuda d = m.bolsillo.deudas.single;
    m.money = 0;
    _pasa(m, 3);
    expect(d.impagos, 3);
    expect(d.queda, greaterThan(12000));
    m.money = 60000;
    _pasa(m, 45);
    m.money = max(m.money, 20000);
    expect(m.bolsillo.deudas.where((x) => x.con == Acreedor.banco), isEmpty, reason: 'con dinero, se acaba de pagar');
  });

  test('apagada, el descubierto se perdona como antes', () async {
    final m = await _abrir(dinero: -17000);
    m.opciones.realismo.poner(Sistema.economia, const Ajuste(activo: false));
    m.cerrarElMesEnRojo();
    expect((m.money, m.bolsillo.loQueDebes), (-5000, 0));
    m.money = 90000000;
    expect(m.costeDelTren, 4000);
  });

  test('quien no paga pierde el coche, lo de a medias, la casa y un trozo de bolsa, por ese orden', () async {
    final m = await _abrir(dinero: 400000);
    m.comprarCoche(Vehiculo.berlina);
    m.entrarEn(NegocioAMedias.piso, '', 60000);
    m.patrimonio.casa = 1;
    m.money = 0;
    m.bolsillo.deudas.add(Deuda(Acreedor.banco, 900000, 9000, desde: 0, impagos: 3, rebajada: true));
    final List<String> dicho = [];
    for (int i = 0; i < 4; i++) {
      m.money = 0;
      m.bolsillo.deudas.single.impagos = 3;
      dicho.add(m.loQueTraeElDinero(LoDelDinero.impago, Random(1))!.onOptionA(m));
    }
    expect((m.bolsillo.coche, m.bolsillo.aMedias.length, m.patrimonio.casa, m.bolsillo.embargo), (null, 0, 0, true), reason: '$dicho');
    m.money = 0;
    final int debia = m.bolsillo.loQueDebes;
    m.cobranDeTuBolsa(100000);
    expect(m.money, -30000);
    expect(m.bolsillo.loQueDebes, debia - 30000);
    expect(m.isRetired, isFalse);
  });

  test('el adelanto sale de la próxima bolsa', () async {
    final m = await _abrir(dinero: 500);
    m.promoterSatisfaction = 60;
    m.pedirAdelanto();
    expect(m.money, 12500);
    expect(m.puedesPedirAdelanto, isFalse);
    m.cobranDeTuBolsa(20000);
    expect((m.money, m.bolsillo.deudas.length), (500, 0));
  });

  test('el bar depende de quién lo lleva; el gimnasio y la promotora, de cómo están', () async {
    int cobra(Manager m, int mano) {
      m.bolsillo.aMedias.clear();
      m.money = 500000;
      m.entrarEn(NegocioAMedias.bar, m.casa.estan.first.clave, 30000, mano: mano);
      final AMedias a = m.bolsillo.aMedias.single;
      _pasa(m, 30);
      return m.bolsillo.aMedias.contains(a) ? a.cobrado + a.valor - 30000 : -30000 + a.cobrado;
    }

    expect(cobra(await _abrir(), 85), greaterThan(4000));
    expect(cobra(await _abrir(), 25), lessThan(-8000));
  });

  test('de media, poner dinero no es una máquina de hacerlo', () async {
    int sale = 0, puesto = 0, cierran = 0, n = 0;
    for (int s = 1; s <= 24; s++) {
      final m = await _abrir(dinero: 9000000);
      m.bolsillo.semilla = s * 7919;
      for (final (q, con, cuanto) in m.dondePonerDinero.take(3).toList()) {
        m.entrarEn(q, con, cuanto);
      }
      final l = m.bolsillo.aMedias.toList();
      _pasa(m, 36);
      for (final a in l) {
        n++;
        puesto += a.puesto;
        final bool sigue = m.bolsillo.aMedias.contains(a);
        if (!sigue) cierran++;
        sale += a.cobrado + (sigue ? a.valor : a.puesto ~/ 8);
      }
    }
    final double alAno = (sale / puesto - 1) / 3;
    // ignore: avoid_print
    print('rinde ${(alAno * 100).toStringAsFixed(1)} % al año; cierran $cierran de $n');
    expect(alAno, inInclusiveRange(-0.06, 0.09));
  });

  test('el aval se paga o no según quién era', () async {
    for (final bool cumple in [true, false]) {
      final m = await _abrir(dinero: 100000);
      final Cercano c = m.casa.estan.firstWhere((c) => c.papel == Papel.amigo);
      int s = 1;
      while ((m.manoDe(Cercano(clave: 'x', nombre: 'x', papel: Papel.amigo, nacio: 0, oficio: c.oficio, semilla: s, cerca: 50, salud: 50)) >= 45) != cumple) {
        s++;
      }
      final Cercano el = Cercano(clave: 'prueba', nombre: 'Prueba', papel: Papel.amigo, nacio: m.year - 30, oficio: c.oficio, semilla: s, cerca: 50, salud: 80);
      m.casa.todos.add(el);
      m.bolsillo
        ..avalDe = 'prueba'
        ..aval = 20000
        ..avalHasta = m.mesDeHoy + 1;
      _pasa(m, 1);
      expect(m.bolsillo.deudas.any((d) => d.con == Acreedor.amigo), !cumple);
      expect(el.cerca, cumple ? greaterThan(50) : lessThan(50));
    }
  });

  test('cada opción cambia algo, y lo que dice que cuesta, cuesta', () async {
    for (final q in LoDelDinero.values) {
      for (final op in [0, 1, 2]) {
        final m = await _abrir(dinero: 300000);
        m.vida.pareja = '';
        for (final c in m.casa.estan) {
          c.cerca = 60;
        }
        switch (q) {
          case LoDelDinero.cena:
            m.currentFighter.history.insert(0, FightRecord(opponentName: 'X', result: 'W', method: 'KO', round: 1, leagueName: '', ano: m.year, mes: m.month));
          case LoDelDinero.carta:
            m.bolsillo.carta = 12000;
          case LoDelDinero.impago:
            m.comprarCoche(Vehiculo.berlina);
            m.bolsillo.deudas.add(Deuda(Acreedor.banco, 50000, 900, desde: 0, impagos: 3));
          case LoDelDinero.pideMas:
            m.bolsillo.aMedias.add(AMedias(NegocioAMedias.piso, '', 60000, desde: 0, salud: 20));
          case LoDelDinero.doceSueldos:
            m.bolsillo.tren = 5;
            m.money = 90000;
          case LoDelDinero.cinturon:
            m.recordar(TipoDeHecho.titulo, quien: [m.tuId], org: 'KSV', importancia: 5);
            m.money = 900;
          case LoDelDinero.faltaDinero:
            m.bolsillo.papeles = LosPapeles.gestoria;
          case LoDelDinero.autobus:
            m.currentFighter.socialMediaFollowers = 90000;
          case LoDelDinero.vitrina:
            m.bolsillo
              ..vendido = 'KSV'
              ..vendidoPor = 9000;
          case _:
        }
        final e = m.loQueTraeElDinero(q, Random(2));
        expect(e, isNotNull, reason: '${q.name} tiene que salir en su situación');
        if (op == 2 && e!.onOptionC == null) continue;
        String foto() => jsonEncode([m.money, m.bolsillo.toJson()..remove('h'), m.currentFighter.morale, m.casa.toJson(), m.tuAficion.fidelidad, m.consecuencias.toJson(), m.archivo.hechos.length]);
        final String antes = foto();
        final int dinero = m.money;
        final String dice = switch (op) { 0 => e!.onOptionA(m), 1 => e!.onOptionB(m), _ => e!.onOptionC!(m) };
        expect(foto(), isNot(antes), reason: '${q.name} $op: $dice');
        if (dice.contains(r'$') && !dice.contains('al mes')) expect(m.money, isNot(dinero), reason: '${q.name} $op: $dice');
      }
    }
  });

  test('lo que haces queda, y se guarda entero', () async {
    final m = await _abrir(dinero: 900000);
    m.comprarCoche(Vehiculo.moto);
    m.entrarEn(NegocioAMedias.escuela, '', 40000);
    m.ponerPapeles(LosPapeles.despacho);
    m.bolsillo
      ..carta = 3000
      ..vendido = 'KSV'
      ..vendidoPor = 9000
      ..aval = 100
      ..avalDe = 'x'
      ..avalHasta = 999999;
    m.pedirPrestado(5000);
    expect(m.impuestoConDespacho(100000), 88000);
    final String antes = jsonEncode(m.bolsillo.toJson());
    await SaveGame.save(m);
    expect(jsonEncode((await SaveGame.load())!.bolsillo.toJson()), antes);
  });
}
