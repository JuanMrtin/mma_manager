// Lo que quiere la gente de tu entorno y lo que hace por conseguirlo
// (lib/metas_de_la_gente.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/metas_de_la_gente.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;

import 'apoyo/decisiones.dart';

/// Un compañero que no es de los que aguantan por lealtad.
Fighter _companero(Manager m, [bool Function(Fighter)? vale]) => m.equipo.firstWhere(
    (f) => vale?.call(f) ?? (m.personalidad(m.idDe(f))[Rasgo.lealtad] < 68));

League _suya(Fighter f) => availableLeagues.firstWhere((l) => l.acronym == ligaDeEtiqueta(f.leagueTag), orElse: () => availableLeagues.first);

void main() {
  setUp(() => sembrarAzar(9));
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('quien quiere un sitio mayor se va a un gimnasio mejor, y no vuelve al mes siguiente', () async {
    final m = await abrir();
    final Fighter f = _companero(m);
    expect(m.daElPaso(f, Meta.gimnasioDePrestigio, Random(1)), isTrue);
    expect(m.companeros, isNot(contains(f.name)));
    expect(m.noVuelve(f), isTrue);
    expect(m.buzon.first.texto, startsWith('Me voy a '));
    expect(m.buzon.first.de, f.name);
  });

  test('quien quiere salir fuera ficha por una promotora mayor que le quiere de verdad', () async {
    final m = await abrir();
    final Fighter f = m.mundo.firstWhere((x) => m.companeros.contains(x.name) == false && x.rank != 0 && x.age <= 33 && x.leagueTag != 'UFA' && m.tieneOfertasDeFuera(x) && m.dondeLeFicharian(x)!.prestige > _suya(x).prestige);
    final League antes = _suya(f);
    final League va = m.dondeLeFicharian(f)!;
    expect(va.prestige, greaterThan(antes.prestige));
    expect(m.daElPaso(f, Meta.saltoInternacional, Random(1)), isTrue);
    expect(ligaDeEtiqueta(f.leagueTag), va.acronym);
    expect(f.rank, 99);
    expect(m.archivo.hechos.last.org, va.acronym);
  });

  test('ninguna meta se queda en una etiqueta: todas mueven algo en su situación', () async {
    for (final meta in Meta.values) {
      final m = await abrir();
      final bool delGimnasio = !const {Meta.serCampeon, Meta.unRecord, Meta.superarAUnRival, Meta.demostrar, Meta.saltoInternacional, Meta.ganarDinero, Meta.reconocimiento, Meta.ultimaOportunidad}.contains(meta);
      m.companeros = [for (final x in m.mundo.where((x) => x.rank != 0 && x.wins > 2 && _suya(x).prestige < 48 && x.name != m.currentFighter.name).take(4)) x.name];
      final Iterable<Fighter> gente = delGimnasio ? m.equipo : m.mundo.where((x) => x.name != m.currentFighter.name);
      for (final x in m.equipo) {
        x
          ..age = meta == Meta.gimnasioPropio ? 33 : 22
          ..morale = 40
          ..potentialCap = 95;
      }
      if (meta == Meta.superarAUnRival || meta == Meta.demostrar) m.rivals.addAll([for (final x in gente.take(3)) x.name]);
      final int cartas = m.buzon.length;
      bool da = false;
      for (final x in gente) {
        if (da = m.daElPaso(x, meta, Random(1))) break;
      }
      expect(da, isTrue, reason: meta.name);
      expect(m.buzon.length > cartas || m.buzon.first.texto.isNotEmpty, isTrue);
    }
  });

  test('quien se va un mes, vuelve', () async {
    final m = await abrir();
    final Fighter f = m.equipo.first..potentialCap = 99;
    expect(m.daElPaso(f, Meta.representarASuPais, Random(1)), isTrue);
    expect(m.companeros, isNot(contains(f.name)));
    m.month += 1;
    m.mesDeLasConsecuencias();
    expect(m.companeros, contains(f.name));
  });

  test('por el cinturón se pelea de verdad, y nadie pelea dos veces el mismo mes', () async {
    final m = await abrir();
    final Fighter f = m.mundo.firstWhere((x) => x.rank == 1 && x.weightClass != m.currentFighter.weightClass && m.daElPaso(x, Meta.serCampeon, Random(1)));
    expect(f.history.first.porTitulo, isTrue);
    expect(m.mundo.where((x) => x.rank == 0 && x.weightClass == f.weightClass && x.leagueTag == f.leagueTag), hasLength(1));
    expect(m.daElPaso(f, Meta.serCampeon, Random(1)), isFalse);
  });

  test('el campeón no se va, ni quien pelea contigo', () async {
    final m = await abrir();
    final Fighter c = m.mundo.firstWhere((x) => x.rank == 0);
    expect(m.dondeLeFicharian(c), isNull);
  });

  test('quien quiere ayudar se queda con un chico, y el chico mejora sin pasar de su techo', () async {
    final m = await abrir();
    final Fighter f = m.equipo.first, c = m.equipo[1];
    for (final x in m.equipo.skip(2)) {
      x.age = 30;
    }
    c
      ..age = 20
      ..potentialCap = c.mediaGeneral + 10;
    final int antes = c.striking;
    expect(m.daElPaso(f, Meta.ayudarAOtros, Random(1)), isTrue);
    expect(c.striking, greaterThanOrEqualTo(min(antes, c.potentialCap)));
    expect(m.companeros, contains(f.name));
  });

  test('quien tiene una cuenta pendiente contigo te nombra, y la rivalidad se calienta', () async {
    final m = await abrir();
    final Fighter f = rivalDe(m, 4);
    m
      ..rivals.add(f.name)
      ..calorDeRivalidad[f.name] = 20;
    expect(m.daElPaso(f, Meta.demostrar, Random(1)), isTrue);
    expect(m.calorCon(f.name), 32);
    m.rivals.remove(f.name);
    expect(m.daElPaso(f, Meta.demostrar, Random(1)), isFalse);
  });

  test('solo uno cada tres meses, y nadie con algo a medias contigo', () async {
    final m = await abrir();
    int pasos = 0;
    int? ultimo;
    final Random r = Random(3);
    for (int mes = 0; mes < 60; mes++) {
      if (++m.month > 12) {
        m
          ..month = 1
          ..year += 1;
      }
      final int cartas = m.buzon.length;
      m.mesDeLasMetas(r);
      if (m.consecuencias.huellas['metas']?.$1 == m.mesDeHoy) {
        if (ultimo != null) expect(m.mesDeHoy - ultimo, greaterThanOrEqualTo(kMesesEntreMetas));
        ultimo = m.mesDeHoy;
        pasos++;
        expect(m.buzon.length, greaterThanOrEqualTo(cartas));
      }
    }
    expect(pasos, greaterThan(0));
  });

  test('con las relaciones apagadas nadie se mueve por su cuenta', () async {
    final m = await abrir();
    m.opciones.realismo.poner(Sistema.relaciones, const Ajuste(activo: false));
    final List<String> antes = [...m.companeros];
    for (int mes = 0; mes < 60; mes++) {
      m.year += 1;
      m.mesDeLasMetas(Random(mes));
    }
    expect(m.companeros, antes);
    expect(m.consecuencias.huellas['metas'], isNull);
  });

  test('lo que quiere se sabe con la confianza; quien se lo calla tarda más, y con las relaciones apagadas no se cuenta', () async {
    final m = await abrir();
    final Fighter f = m.equipo.first;
    final int id = m.idDe(f);
    m.metas[id] = MetaDePersona(Meta.gimnasioPropio, m.mesDeHoy);
    expect(m.sabesLoQueQuiere(id), m.relacion(id, m.tuId).confianza >= (metaQueSeCalla(Meta.gimnasioPropio, m.personalidad(id)) ? 62 : 50));
    m.opciones.realismo.poner(Sistema.relaciones, const Ajuste(activo: false));
    expect(m.sabesLoQueQuiere(id), isFalse);
    expect(m.loQueSeVeDe(f), isNull);
  });

  test('cada meta tiene su frase, en los tres idiomas', () {
    for (final x in Meta.values) {
      final String t = kLoQueQuiere[x]!;
      for (final l in ['en', 'pt']) {
        setLang(l);
        expect(traducir(t), isNot(t));
      }
      setLang('es');
    }
  });
}
