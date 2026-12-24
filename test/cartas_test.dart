// Las cartas (lib/cartas.dart): se ganan, se abren, se cambian y se guardan.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cartas.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';

import 'apoyo/decisiones.dart';

FightEngine _fin(Manager m, Fighter rival, {bool gano = true, String metodo = 'KO'}) {
  final e = FightEngine();
  e.fightWinner = gano ? m.currentFighter : rival;
  e.winMethod = metodo;
  e.isFinished = true;
  return e;
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('ganar un cinturón deja la tuya y la de quien lo tenía', () async {
    final m = await abrir();
    final rival = rivalDe(m);
    final l = m.cartasDeLaPelea(_fin(m, rival), rival,
        gano: true, rangoRival: 0, titulo: true, ganoElCinturon: true, defendio: false);
    expect(l.map((c) => c.motivo), [MotivoDeCarta.titulo, MotivoDeCarta.rival]);
    expect(l.last.rareza, Rareza.historica);
    expect(m.nombreEnLaCarta(l.last), rival.name);
    // Perder contra uno cualquiera no da nada.
    final n = m.cartas.todas.length;
    expect(m.cartasDeLaPelea(_fin(m, rival, gano: false), rival,
        gano: false, rangoRival: 30, titulo: false, ganoElCinturon: false, defendio: false), isEmpty);
    expect(m.cartas.todas.length, n);
  });

  test('un sobre al mes, gratis, de la serie del año; y las repetidas suman', () async {
    sembrarAzar(2);
    final m = await abrir();
    final int dinero = m.money;
    final a = m.abrirElSobre();
    expect(a.length, kCartasPorSobre);
    expect(m.money, dinero);
    expect(m.cartas.serie.length, 18);
    expect(m.cartas.serie.map((c) => c.de).toSet().length, 18);
    expect(m.haySobre, isFalse);
    expect(m.abrirElSobre(), isEmpty);
    m.month = m.month == 12 ? 1 : m.month + 1;
    expect(m.haySobre, isTrue);
    for (final c in a) {
      expect(m.cartas.serie.any(c.esIgual), isTrue);
    }
  });

  test('las probabilidades suman cien y se cumplen', () async {
    expect(kDeCadaCien.values.reduce((a, b) => a + b), 100);
    sembrarAzar(11);
    final m = await abrir();
    final Map<Rareza, int> n = {};
    for (int i = 0; i < 1500; i++) {
      m.cartas.ultimoSobre = 0;
      for (final c in m.abrirElSobre()) {
        n[c.rareza] = (n[c.rareza] ?? 0) + 1;
      }
    }
    for (final e in kDeCadaCien.entries) {
      expect((n[e.key] ?? 0) / 45, closeTo(e.value, 2.5), reason: e.key.name);
    }
  });

  test('en la tienda se compra lo que se ve, una vez', () async {
    final m = await abrir();
    m.money = 500000;
    final (cual, c) = m.laTienda.first;
    final int antes = m.money;
    m.comprarCarta(cual);
    expect(m.money, antes - m.precioDeCarta(c));
    expect(m.tengoLaCarta(c), isTrue);
    expect(m.comprarCarta(cual), isNull);
    m.money = 0;
    final (otra, x) = m.laTienda[1];
    m.comprarCarta(otra);
    expect(m.money, 0);
    expect(m.tengoLaCarta(x), isFalse);
  });

  test('tres repetidas, por la que se enseña', () async {
    final m = await abrir();
    m.laTienda;
    final Carta comun = m.cartas.serie.firstWhere((c) => c.rareza == Rareza.comun);
    for (int i = 0; i < 4; i++) {
      m.guardarCarta(Carta(comun.de, comun.nombre, comun.motivo, comun.rareza, comun.cuando, comun.media, comun.record, comun.dato));
    }
    expect(m.repetidasDe(Rareza.comun), 3);
    final Carta da = m.laDelCambio(Rareza.comun)!;
    final Carta sale = m.cambiarRepetidas(Rareza.comun)!;
    expect(sale.esIgual(da), isTrue);
    expect(sale.rareza, Rareza.plata);
    expect(m.repetidasDe(Rareza.comun), 0);
    expect(m.cambiarRepetidas(Rareza.comun), isNull);
  });

  test('una colección completa se cobra una vez; y todo se guarda', () async {
    final m = await abrir();
    m.currentFighter.rank = 0;
    for (int i = 0; i < 3; i++) {
      m.guardarCarta(Carta(1, 'Yo', MotivoDeCarta.defensa, Rareza.oro, m.mesDeHoy, 80, '1-0-0', 'R$i'));
    }
    EstadoDeColeccion e() => m.colecciones.firstWhere((x) => x.cual == Coleccion.tuCinturon);
    expect(e().completa, isTrue);
    final int antes = m.money;
    m.cobrarColeccion(e());
    expect(m.money, antes + e().dinero);
    m.cobrarColeccion(e());
    expect(m.money, antes + e().dinero);
    m.abrirElSobre();
    await SaveGame.save(m);
    final o = (await SaveGame.load())!;
    expect(o.cartas.toJson().toString(), m.cartas.toJson().toString());
  });

  test('una partida de antes abre sin cartas, y no pasa de su tope', () async {
    final m = await abrir();
    m.cartas = Cartas();
    expect(m.cartas.vacia, isTrue);
    for (int i = 0; i < kTopeDeCartas + 40; i++) {
      m.guardarCarta(Carta(i + 1, 'N$i', MotivoDeCarta.serie, Rareza.comun, m.mesDeHoy, 70, '1-0-0', '2026'));
    }
    expect(m.cartas.todas.length, kTopeDeCartas);
  });

  test('una partida de antes trae las cartas de lo ya vivido, una vez', () async {
    final m = await abrir();
    m
      ..cartas = Cartas()
      ..isProfessional = true
      ..currentFighter.wins = 3
      ..currentFighter.losses = 1
      ..currentFighter.draws = 0;
    FightRecord r(String el, String res, String met, int ano, {bool titulo = false}) =>
        FightRecord(opponentName: el, result: res, method: met, round: 1, leagueName: 'PFC', ano: ano, mes: 3, media: 70, porTitulo: titulo);
    m.currentFighter.history
      ..clear()
      ..addAll([
        r('D', 'W', 'DEC', 2029, titulo: true),
        r('C', 'W', 'KO', 2028, titulo: true),
        r('B', 'W', 'SUB', 2027),
        r('A', 'L', 'DEC', 2026),
      ]);
    await SaveGame.save(m);
    final o = (await SaveGame.load())!;
    expect(o.cartas.todas.map((c) => '${c.motivo.name} ${c.record}'), ['defensa 3-1-0', 'titulo 2-1-0', 'primeraSumision 1-1-0', 'debut 0-1-0']);
    await SaveGame.save(o);
    expect((await SaveGame.load())!.cartas.todas.length, 4);
  });
}
