// Los reportajes y qué fue de cada uno (lib/reportajes.dart y
// lib/que_fue_de.dart): todo sale del archivo, nada se queda a medias, y se
// guarda.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/gimnasios_de_la_partida.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/idas_y_vueltas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/que_fue_de.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/reportajes.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';

import 'apoyo/decisiones.dart';

/// Un mundo con algo que contar: cinturones que cambian, un gimnasio con
/// campeones, dos escuelas, un rival de hace años y uno que lo dejó.
Future<Manager> conHistoria() async {
  sembrarAzar(9);
  final m = await abrir();
  final String peso = m.currentFighter.weightClass;
  final l = [for (final f in m.mundo) if (f.weightClass == peso && f.leagueTag == 'UFA') f]..sort((a, b) => a.rank.compareTo(b.rank));
  final int d = m.mesDeHoy - 100;
  void h(TipoDeHecho t, List<Object> quien, int hace, {Map<String, Object> datos = const {}, int importancia = 5}) =>
      m.recordar(t, quien: quien, org: 'UFA', peso: peso, ano: (d + hace) ~/ 12, mes: (d + hace) % 12 + 1, importancia: importancia, datos: datos);
  h(TipoDeHecho.titulo, [l[2], l[1]], 0, datos: {'m': 'KO'});
  for (int i = 3; i < 7; i++) {
    h(TipoDeHecho.defensa, [l[2], l[i]], (i - 2) * 9);
  }
  h(TipoDeHecho.titulo, [l[1], l[2]], 50, datos: {'m': 'SUB'});
  h(TipoDeHecho.titulo, [l[2], l[1]], 60, datos: {'m': 'Decisión'});
  h(TipoDeHecho.pelea, [m.tuId, l[8]], 10, datos: {'m': 'KO', 't': 1});
  h(TipoDeHecho.pelea, [l[8], m.tuId], 24, datos: {'m': 'SUB'});
  h(TipoDeHecho.provocacion, [l[8], m.tuId], 23);
  h(TipoDeHecho.pelea, [l[9], m.tuId], 30, datos: {'m': 'Decisión', 'r': 'D'});
  final casa = m.gimnasiosDelMundo.abiertos.first;
  casa.campeones.addAll([(l[2].id, d, 'UFA'), (l[1].id, d + 50, 'UFA')]);
  final int maestro = m.idDe(l[9]);
  m.linajes
    ..unir(maestro, l[2].id, d, donde: casa.nombre, titulo: 'UFA|$peso|2030')
    ..unir(maestro, l[1].id, d, donde: casa.nombre, titulo: 'UFA|$peso|2031');
  h(TipoDeHecho.organizacion, const [], 70, datos: {'que': 'quiebra'});
  l[8]
    ..age = 37
    ..wins = max(9, l[8].wins);
  m.recordarRetirada(l[8]);
  m.mundo.remove(l[8]);
  m.aLaReserva([l[8]]);
  return m;
}

/// Cinco que lo dejaron, para «¿Dónde están ahora?».
void loDejanCinco(Manager m) {
  for (int i = 0; i < 5; i++) {
    final f = rivalDe(m, i);
    m.recordar(TipoDeHecho.pelea, quien: [m.tuId, f], ano: m.year - 6, mes: i + 1, importancia: 4, datos: {'m': 'KO'});
    m.recordarRetirada(f);
    m.mundo.remove(f);
    m.archivo.fichas[f.id]!.fin = m.year - 2;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('De todo lo que hay salen reportajes de las nueve clases, enteros', () async {
    final m = await conHistoria();
    loDejanCinco(m);
    final temas = m.temas;
    expect({for (final t in temas) t.$1.tipo}, TipoDeReportaje.values.toSet());
    for (final (r, peso) in temas) {
      expect(peso, greaterThan(0));
      for (final v in TuVoz.values) {
        r.voz = v;
        final trozos = m.trozosDe(r);
        final String todo = '${m.tituloDe(r)}\n${m.pieDe(r)}\n${[for (final t in trozos) '${t.titulo}\n${t.lineas.join('\n')}'].join('\n')}';
        if (r.tipo != TipoDeReportaje.epoca) expect(trozos.length, greaterThanOrEqualTo(2), reason: todo);
        expect(trozos.every((t) => t.titulo.isNotEmpty && t.lineas.isNotEmpty), isTrue, reason: todo);
        expect(todo, isNot(matches(RegExp(r'null|\?\?|  |\ben 0\b| \.|: \.|De  con|^ '))), reason: todo);
      }
    }
  });

  test('El de una rivalidad cuenta las noches que hubo, ni una más', () async {
    final m = await conHistoria();
    final r = m.temas.map((t) => t.$1).firstWhere((r) => r.tipo == TipoDeReportaje.rivalidad && r.a == m.tuId);
    final t = m.trozosDe(r);
    // Una por noche, aunque esa noche deje dos hechos (la pelea y el cinturón).
    const de = {TipoDeHecho.pelea, TipoDeHecho.titulo, TipoDeHecho.defensa};
    final noches = {for (final h in m.archivo.entre(r.a, r.b)) if (de.contains(h.tipo)) h.cuando: h.quien.first};
    expect(t.first.lineas.where((s) => RegExp(r'^En \d').hasMatch(s)).length, min(6, noches.length));
    final int tuyas = noches.values.where((q) => q == m.tuId).length;
    expect(
        t.first.lineas.last,
        tuyas * 2 == noches.length
            ? 'Van iguales. Por eso no se acaba.'
            : 'En la cuenta gana ${m.nombreDeId(tuyas * 2 > noches.length ? r.a : r.b)}.');
  });

  test('Se publica una vez, se guarda y con los documentales apagados no sale ninguno', () async {
    final m = await conHistoria();
    final r = m.temas.first.$1;
    m.publicarReportaje(r);
    expect(m.reportajes.single.huella, r.huella);
    expect(m.temas.map((t) => t.$1.huella), isNot(contains(r.huella)));
    await SaveGame.save(m);
    final n = (await SaveGame.load())!;
    expect(n.reportajes.single.toRow(), r.toRow());
    expect(n.trozosDe(n.reportajes.single).map((t) => t.lineas), m.trozosDe(r).map((t) => t.lineas));

    m.opciones.realismo.poner(Sistema.documentales, m.opciones.realismo.ajuste(Sistema.documentales).copia(activo: false));
    for (int i = 0; i < 60; i++) {
      m.month = m.month % 12 + 1;
      m.mesDeLosReportajes();
    }
    expect(m.reportajes, hasLength(1));
  });

  test('De cada uno se sabe dónde está, y la misma persona tiene siempre la misma vida', () async {
    final m = await conHistoria();
    final l = m.losQuePasaron;
    expect(l, isNotEmpty);
    expect(l.map((q) => q.id).toSet(), hasLength(l.length));
    for (final q in l) {
      expect(q.que, isNotEmpty);
      expect(m.queFueDe(q.id)!.que, q.que);
      expect(q.pelea, m.persona(q.id) != null);
    }
    expect({for (int i = 1; i < 200; i++) vidaDeDespues(i, m.personalidad(i), 3)}.length, greaterThan(10));
  });

  test('Tal mes como este: cinco años justos, y solo lo que pasó', () async {
    final m = await abrir();
    m.archivo.hechos.where((h) => h.quien.contains(m.tuId)).length;
    expect(m.talMesComoEste(), '');
    final f = rivalDe(m, 1);
    m.recordar(TipoDeHecho.titulo, quien: [m.tuId, f], org: 'UFA', peso: f.weightClass, ano: m.year - 5, mes: m.month);
    expect(m.talMesComoEste(), 'Este mes hace 5 años que le quitaste el cinturón a ${f.name}.');
  });
}
