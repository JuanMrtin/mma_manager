// Los tuyos (lib/cercanos.dart), tu tiempo (lib/tu_tiempo.dart) y cómo te ven
// (lib/reputaciones.dart), solos y en la partida.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/reputaciones.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/tu_tiempo.dart';
import 'package:mma_manager/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir([String nombre = 'peleador']) async {
  final bytes = File('test/partidas/v8/$nombre.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  return (await SaveGame.load())!;
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('cada carrera tiene los suyos, y nadie es más joven que sus hijos', () {
    final Set<String> casas = {};
    for (int i = 0; i < 300; i++) {
      final l = crearLosTuyos(Random(i), pais: ['España', 'México', 'Japón', 'Estados Unidos', 'Georgia', 'Brasil'][i % 6], ano: 2026, edad: 18 + i % 15);
      casas.add(l.map((c) => c.nombre + c.oficio.name).join());
      expect(l.map((c) => c.nombre).toSet().length, l.length);
      expect(l.where((c) => c.papel.padres), isNotEmpty);
      for (final c in l.where((c) => c.papel.padres)) {
        expect(c.edad(2026) - (18 + i % 15), greaterThanOrEqualTo(20));
      }
    }
    expect(casas.length, greaterThan(295));
  });

  test('en una partida de antes aparecen, y se guardan y se cargan igual', () async {
    sembrarAzar(3);
    final m = await _abrir();
    m.vida = Vida(estado: EstadoSentimental.pareja, pareja: 'Laura', hijos: 1, nacimientos: [m.year - 3]);
    m.mesDeLosTuyos();
    expect(m.casa.estan.map((c) => c.papel).toSet(), containsAll([Papel.amigo, Papel.mentor, Papel.pareja, Papel.hijo]));
    m
      ..asi(Rasgo.lealtad, 9)
      ..gestoAnte(Mirada.medios, -6)
      ..perseguir(Meta.legado);
    m.casa.reparto.poner(Tarde.familia, 5);
    m.casa.promesas['dejarlo'] = [4, 200];
    final antes = jsonEncode(m.casa.toJson());
    expect(jsonEncode(TuGente.fromJson(jsonDecode(antes)).toJson()), antes);
    await SaveGame.save(m);
    final n = (await SaveGame.load())!;
    expect(jsonEncode(n.casa.toJson()), antes);
    final c = n.casa.estan.first;
    expect(n.nombreDeId(n.idDeCercano(c)), c.nombre);
    expect(n.personalidad(n.idDeCercano(c))[Rasgo.lealtad], m.personalidad(m.idDeCercano(m.casa.estan.first))[Rasgo.lealtad]);
  });

  test('el tiempo no da para todo: lo que va a las cámaras no va a casa', () async {
    Future<(int, int, double)> dosAnos(QuienLoLleva q) async {
      sembrarAzar(5);
      final m = await _abrir();
      m.casa = TuGente();
      m.asegurarLosTuyos();
      m.casa.reparto.lleva = q;
      final int fans = m.currentFighter.socialMediaFollowers;
      for (int i = 0; i < 24; i++) {
        m.mesDeLosTuyos();
      }
      final f = m.casa.estan.where((c) => c.papel.padres);
      return (f.fold(0, (a, c) => a + c.cerca) ~/ f.length, m.currentFighter.socialMediaFollowers - fans, m.empujonDe(Mirada.comercial));
    }

    final casa = await dosAnos(QuienLoLleva.casa), rep = await dosAnos(QuienLoLleva.representante);
    final tu = await dosAnos(QuienLoLleva.tu);
    expect(casa.$1, greaterThan(rep.$1 + 15));
    expect(rep.$2, greaterThan(casa.$2));
    expect(rep.$3, greaterThan(casa.$3));
    // El reparto de siempre no regala ni quita nada.
    expect(tu.$2, 0);
    expect(tu.$3, 1);
  });

  test('el reparto se recorta cuando no cabe', () {
    final r = Reparto()..poner(Tarde.familia, 6);
    expect(r.repartido(7).values.fold<int>(0, (a, b) => a + b), 5);
    // Ni con el mes lleno falta la tarde de ir a ver a alguien.
    expect(r.sueltas(7, 1), kTardesPorVisita);
    // Con el mes lleno, lo que se añade sale de otro sitio.
    r.mas(Tarde.medios, 7);
    expect(r.repartido(7).values.fold<int>(0, (a, b) => a + b), 5);
    expect(Reparto().sueltas(14, 1), 5);
    expect((Reparto()..gastar(2, 1)).sueltas(14, 1), 3);
    expect((Reparto()..gastar(2, 1)).sueltas(14, 2), 5);
  });

  test('visitar acerca, cuesta tardes y es una vez al mes', () async {
    final m = await _abrir();
    m
      ..scheduledFight = null
      ..activeSponsors.clear()
      ..asegurarLosTuyos();
    final c = m.casa.estan.firstWhere((c) => c.papel != Papel.pareja)..cerca = 50;
    final int sueltas = m.tardesSueltas;
    expect(m.verA(c), isNotEmpty);
    expect(c.cerca, 59);
    expect(m.tardesSueltas, sueltas - kTardesPorVisita);
    expect(m.verA(c), isEmpty);
  });

  test('en cuarenta años cumplen, se jubilan y alguno falta', () async {
    sembrarAzar(8);
    final m = await _abrir();
    m.asegurarLosTuyos();
    final padres = m.casa.todos.where((c) => c.papel.padres).toList();
    final int salud = padres.first.salud;
    for (int i = 0; i < 240; i++) {
      m.month = i % 12 + 1;
      if (m.month == 1) m.year++;
      m.mesDeLosTuyos();
    }
    expect(padres.first.salud, lessThan(salud - 8));
    expect(padres.where((c) => c.edad(m.year) >= 66).every((c) => c.oficio == Oficio.jubilado), isTrue);
    expect(riesgoDeNoSalir(20, 80), greaterThan(riesgoDeNoSalir(70, 60)));
  });

  test('cada uno te mira distinto, y siempre por algo', () async {
    final m = await _abrir();
    final antes = {for (final v in m.comoTeVen) v.mirada: v.valor};
    expect(antes.keys, containsAll(Mirada.values));
    expect(antes.values.toSet().length, greaterThan(4));
    m.gestoAnte(Mirada.comercial, -20);
    final luego = {for (final v in m.comoTeVen) v.mirada: v};
    expect(luego[Mirada.comercial]!.valor, lessThan(antes[Mirada.comercial]!));
    expect(luego[Mirada.gimnasio]!.valor, antes[Mirada.gimnasio]);
    expect(luego.values.every((v) => v.porque.isNotEmpty || v.valor < 60), isTrue);
    expect(m.empujonDe(Mirada.comercial), inInclusiveRange(0.92, 0.999));
  });

  test('hay un tope de decisiones al mes', () async {
    final m = await _abrir();
    m.opciones.realismo.poner(Sistema.acontecimientos, const Ajuste(avisos: Avisos.importante));
    m
      ..contarDecision()
      ..contarDecision();
    expect(m.cabeOtraDecision, isFalse);
    m.month = m.month % 12 + 1;
    expect(m.cabeOtraDecision, isTrue);
  });
}
