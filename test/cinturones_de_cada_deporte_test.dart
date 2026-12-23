// Cada deporte con su escalera entera de títulos (nacional, continental y
// mundial), quién opta a cada uno, y lo que pasa al ganarlos, defenderlos y
// perderlos (lib/disciplinas.dart, lib/deportistas.dart, lib/deportes_de_la_partida.dart).
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/boxeo.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/deportistas.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_gente.dart';

import 'apoyo/vida_de_deporte.dart';

void main() {
  late int id;
  late Set<String> usados;
  (MundoDeDeportes, Random) mundo(String pais, [int s = 5]) {
    id = 0;
    usados = {};
    final r = Random(s);
    return (MundoDeDeportes()..paisDeCasa = pais..sembrar(rng: r, ano: 2026, mes: 1, nuevoId: () => ++id, usados: usados), r);
  }

  tearDown(() => sembrarAzar(null));

  test('todos tienen título de casa, algo más grande y el del mundo', () {
    for (final d in Deporte.values) {
      final l = orgsDe(d);
      bool hay(bool Function(OrgDeporte) f) => l.any((o) => o.criterio != Acceso.taquilla && f(o));
      expect(hay((o) => o.nivel == NivelDeOrg.mundial), isTrue, reason: '${d.name} mundial');
      // La universitaria es de un solo país: la conferencia y el campeonato.
      expect(hay((o) => o.nivel == NivelDeOrg.nacional), isTrue, reason: '${d.name} nacional');
      if (d == Deporte.universitaria || d == Deporte.lethwei) continue;
      expect(hay((o) => o.continental || o.clave == 'jj.kimono'), isTrue, reason: '${d.name} continental');
    }
    expect({for (final o in kOrgsDeDeporte) o.clave}, hasLength(kOrgsDeDeporte.length));
    expect({for (final o in kOrgsDeDeporte) o.nombre}, hasLength(kOrgsDeDeporte.length));
  });

  test('en año de Juegos, Los Juegos son uno solo por deporte', () {
    for (final d in Deporte.values) {
      expect(orgsDe(d).where((o) => o.esElOlimpico), hasLength(disciplina(d).olimpico ? 1 : 0), reason: d.name);
    }
    final (m, r) = mundo('España');
    for (int k = 1; k <= 12; k++) {
      m.pasarMes(ano: 2028, mes: k, rng: r);
    }
    final porCat = <String, int>{};
    for (final s in m.sucesos.where((s) => s.que == QuePaso.juegos)) {
      porCat['${s.deporte.name}${s.cat}'] = (porCat['${s.deporte.name}${s.cat}'] ?? 0) + 1;
    }
    expect(porCat.values.every((n) => n == 1), isTrue);
  });

  for (final pais in const ['España', 'EE.UU.', 'Japón']) {
    test('a cada título optan los que tienen que optar: $pais', () {
      final (m, r) = mundo(pais);
      void mira(String cuando) {
        for (final o in kOrgsDeDeporte) {
          for (int c = 0; c < disciplina(o.deporte).kilos.length; c++) {
            final l = m.ranking(o.clave, c);
            expect(l.length, greaterThan(1), reason: '$cuando ${o.clave} $c');
            if (o.deCasa) expect(l.every((a) => a.pais == pais), isTrue, reason: '$cuando ${o.clave}: ${[for (final a in l) a.pais]}');
            if (o.continental) expect(l.every((a) => continenteDe(a.pais) == continenteDe(pais)), isTrue, reason: '$cuando ${o.clave}');
          }
        }
      }

      mira('al empezar');
      for (int a = 2026; a < 2036; a++) {
        for (int k = 1; k <= 12; k++) {
          m.pasarMes(ano: a, mes: k, rng: r);
        }
        m.pasarAno(ano: a + 1, rng: r, nuevoId: () => ++id, usados: usados);
      }
      mira('diez años después');
      for (final t in m.tronos.values) {
        expect(m.porId(t.id), isNotNull);
      }
    });
  }

  test('una partida de antes de estos títulos los recibe con su campeón', () {
    final (m, r) = mundo('España');
    m.tronos.removeWhere((k, _) => orgDeDeporte(k.split('|').first)!.comparte);
    final int gente = m.todos.length;
    expect(m.completar(rng: r, ano: 2030, mes: 4, nuevoId: () => ++id, usados: usados), isTrue);
    expect(m.todos.length, gente);
    for (final o in kOrgsDeDeporte.where((o) => o.comparte)) {
      expect(m.trono(o.clave, 1), isNotNull, reason: o.clave);
    }
    expect(m.completar(rng: r, ano: 2030, mes: 4, nuevoId: () => ++id, usados: usados), isFalse);
  });

  Manager boxeador() {
    sembrarAzar(4);
    final m = vidaEn(Deporte.boxeo, edad: 26, base: 90, talento: 95);
    m.abrirLosDeportes();
    m.scheduledFight = null;
    m.pendingEvent = null;
    m.fichaDe(Deporte.boxeo).hecho = 95;
    return m;
  }

  ResultadoBoxeo resultado(bool gano) => ResultadoBoxeo(gano: gano, empate: false, metodo: 'Decisión unánime', asalto: 12, asaltos: const [], tarjetas: const [], caidasTuyas: 0, caidasSuyas: 0, cabeza: 90);

  void pelea(Manager m, OrgDeporte o, Atleta a, bool gano) {
    m.scheduledFight = null;
    m.losDeportes.solicitudes.clear();
    final s = m.queTeLlamen(o, contra: a.id);
    m.firmarPropuesta(s, aunqueSea: true);
    expect(m.scheduledFight!.atleta, a.id);
    m.cerrarLaVelada(resultado(gano));
    m
      ..injuredWeeks = 0
      ..pendingEvent = null;
  }

  test('quien gana al campeón de otra casa se lleva los dos, y al perder caen todos', () {
    final m = boxeador();
    final w = m.mundoDeDeportes;
    final int cat = disciplina(Deporte.boxeo).categoriaPara(m.currentFighter.weightClass);
    final wbk = orgDeDeporte('bx.consejo')!, wbe = orgDeDeporte('bx.asociacion')!;
    final a = w.porId(w.trono(wbk.clave, cat)!.id)!;
    w.seSienta(wbe, cat, a.id, a.nombre, m.mesDeHoy);
    expect(m.tambienEnJuego(wbk, cat, a.id), contains(wbe));
    // Uno nacional no arrastra a los del mundo.
    expect(m.tambienEnJuego(orgDeDeporte('bx.nacional')!, cat, a.id), isEmpty);
    pelea(m, wbk, a, true);
    expect([for (final o in m.tusCinturonesEn(Deporte.boxeo)) o.clave], containsAll(['bx.consejo', 'bx.asociacion']));
    expect(w.trono(wbe.clave, cat)!.id, m.idDe(m.currentFighter));

    final b = w.ranking('bx.organizacion', cat).firstWhere((x) => x.id != a.id);
    pelea(m, wbk, b, false);
    expect(m.tusCinturonesEn(Deporte.boxeo), isEmpty);
    expect(w.trono(wbk.clave, cat)!.id, b.id);
    expect(w.trono(wbe.clave, cat)!.id, b.id);
    // Lo ganado queda en tu historia, con su fecha de salida.
    expect(m.fichaDe(Deporte.boxeo).titulos.where((t) => t.hasta > 0).length, greaterThanOrEqualTo(2));
  });

  test('el cinturón nacional hay que defenderlo, y te lo piden', () {
    final m = boxeador();
    final w = m.mundoDeDeportes;
    final o = orgDeDeporte('bx.nacional')!;
    final int cat = disciplina(Deporte.boxeo).categoriaPara(m.currentFighter.weightClass);
    expect(m.sedeDe(o).pais, m.paisDelJugador);
    pelea(m, o, w.ranking(o.clave, cat).first, true);
    expect(m.cinturonPorDefender(Deporte.boxeo), isNull);
    w.trono(o.clave, cat)!.ultima = m.mesDeHoy - 6;
    expect(m.cinturonPorDefender(Deporte.boxeo)?.clave, 'bx.nacional');
    // Ni un contrato en exclusiva te quita de pelear por un cinturón.
    m.fichaDe(Deporte.boxeo).contrato = ContratoDeporte('bx.cima', quedan: 3, exclusiva: true, bolsa: 20000, hasta: m.mesDeHoy + 24);
    expect(m.trabaPara(o), isNull);
    expect(m.trabaPara(orgDeDeporte('bx.reina')!), isNotNull);
    m.fichaDe(Deporte.boxeo).contrato = null;
    m.losDeportes.solicitudes.clear();
    bool teLlaman = false;
    for (int i = 0; i < 90 && !teLlaman; i++) {
      m
        ..scheduledFight = null
        ..pendingEvent = null
        ..injuredWeeks = 0;
      w.trono(o.clave, cat)?.ultima = m.mesDeHoy - 6;
      m.avanceDeLosDeportes();
      teLlaman = m.losDeportes.abiertas.any((s) => s.org == 'bx.nacional' && s.propuesta!.titulo);
      if (!teLlaman) m.losDeportes.solicitudes.clear();
    }
    expect(teLlaman, isTrue);
  });

  test('lo continental se hace en tu continente', () {
    final m = boxeador();
    for (final (pais, c) in const [('España', 'Europa'), ('Brasil', 'América'), ('Japón', 'Asia'), ('Rep. Checa', 'Europa')]) {
      m.paisDelJugador = pais;
      for (final o in kOrgsDeDeporte.where((o) => o.continental)) {
        expect(continenteDe(m.sedeDe(o).pais), c, reason: '${o.clave} $pais');
      }
    }
  });

  test('una partida guardada conserva cinturones y campeones', () {
    final m = boxeador();
    final w = m.mundoDeDeportes;
    final int cat = disciplina(Deporte.boxeo).categoriaPara(m.currentFighter.weightClass);
    pelea(m, orgDeDeporte('bx.continental')!, w.ranking('bx.continental', cat).first, true);
    // El mundo va aparte de tu ficha, como en SaveGame.
    final otro = MundoDeDeportes.fromJson(jsonDecode(jsonEncode(w.toJson())));
    expect(otro.trono('bx.continental', cat)!.id, m.idDe(m.currentFighter));
    final tuyo = LosDeportes.fromJson(jsonDecode(jsonEncode(m.losDeportes.toJson())));
    expect(tuyo.siHay(m.idDe(m.currentFighter), Deporte.boxeo)!.titulos.any((t) => t.org == 'bx.continental' && t.hasta == 0), isTrue);
  });
}
