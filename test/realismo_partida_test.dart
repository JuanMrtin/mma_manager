// El realismo elegido, dentro de la partida (lib/realismo_de_la_partida.dart):
// cada sistema hace de verdad lo que dice al apagarse, simplificarse o ir solo,
// y nada de lo que ya había se pierde.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/realismo_de_la_partida.dart';
import 'package:mma_manager/realismo_guardado.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:shared_preferences/shared_preferences.dart';

Map<String, Object> _crudo(String cual) =>
    (jsonDecode(utf8.decode(gzip.decode(File('test/partidas/v8/$cual.json.gz').readAsBytesSync()))) as Map).cast<String, Object>();

Future<Manager> _abrir([String cual = 'peleador', int semilla = 7]) async {
  sembrarAzar(semilla);
  SharedPreferences.setMockInitialValues(_crudo(cual));
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..injuredWeeks = 0;
  m.asegurarLosTuyos();
  return m;
}

/// Meses de partida contestando lo que salga; devuelve lo que ha preguntado.
List<String> _jugar(Manager m, int meses, {Random? r}) {
  final List<String> l = [];
  for (int i = 0; i < meses * 15 && !m.isRetired; i++) {
    if (m.pendingEvent case final RandomEvent e) {
      l.add('${e.de.name}:${e.title}');
      m.decidir(e.orden[(r ?? Random(i)).nextInt(e.orden.length)]);
    }
    m
      ..currentOffer = null
      ..currentLeagueOffer = null
      ..money = max(m.money, 20000);
    m.advanceWeek();
  }
  return l;
}

RandomEvent _suceso(String a, String b, void Function(int) hecho) => RandomEvent('Un lío', 'Algo ha pasado.', a, b, (m) {
      hecho(0);
      return 'Hecho lo primero.';
    }, (m) {
      hecho(1);
      return 'Hecho lo segundo.';
    });

void main() {
  tearDown(() => sembrarAzar(null));

  test('todo lo que está en uso tiene su sitio en la pantalla, y al revés', () {
    expect(kOpciones.keys.toSet(), kEnUso);
    for (final e in kOpciones.entries) {
      final o = e.value;
      expect(o.simple != null || o.solo != null || o.apagado != null || o.cuenta, isTrue, reason: '${e.key.name}: no se puede tocar nada');
    }
    for (final p in Apartado.values) {
      expect(kOpciones.values.where((o) => o.apartado == p), isNotEmpty, reason: p.name);
    }
  });

  test('los cuatro perfiles se notan: cada uno cambia algo que se ve', () {
    final l = [for (final p in Perfil.values.where((p) => p != Perfil.personalizada)) ConfiguracionDeRealismo(origen: p)];
    for (final a in l) {
      for (final b in l) {
        if (!identical(a, b)) expect(a.diferencias(b), isNotEmpty, reason: '${a.origen.name} y ${b.origen.name}');
      }
    }
  });

  test('las hechas para empezar no dejan nada a medias', () {
    for (final c in kEjemplosDeRealismo) {
      expect(c.perfil, Perfil.personalizada, reason: c.nombre);
      for (final s in Sistema.values) {
        expect(c.loQueArrastra(s, c.ajuste(s)), isEmpty, reason: '${c.nombre} ${s.name}');
      }
    }
  });

  group('cada uno por separado', () {
    for (final s in kOpciones.keys) {
      final o = kOpciones[s]!;
      for (final (como, a) in [
        if (o.apagado != null) ('apagado', const Ajuste(activo: false)),
        if (o.simple != null) ('sencillo', const Ajuste(profundidad: Profundidad.simple)),
        if (o.solo != null) ('solo', const Ajuste(gestion: Gestion.automatica)),
      ]) {
        test('${s.name}, $como: se juega, se guarda y se vuelve a encender', () async {
          final m = await _abrir();
          m.realismo.cambiar(s, a, ano: m.year, mes: m.month);
          _jugar(m, 3);
          await SaveGame.save(m);
          final n = (await SaveGame.load())!;
          expect(n.realismo.modoDe(s), m.realismo.modoDe(s));
          n.realismo.cambiar(s, const Ajuste(), ano: n.year, mes: n.month);
          expect(n.realismo.modoDe(s), Modo.completo);
          _jugar(n, 2);
        });
      }
    }
  });

  test('combinaciones al azar: ninguna rompe la partida', () async {
    final r = Random(20);
    for (final cual in ['peleador', 'campeon', 'entrenador', 'promotor', 'agente']) {
      final m = await _abrir(cual);
      for (int i = 0; i < 4; i++) {
        for (int k = 0; k < 12; k++) {
          final s = Sistema.values[r.nextInt(Sistema.values.length)];
          m.realismo.cambiar(
              s,
              Ajuste(activo: r.nextInt(3) > 0, profundidad: Profundidad.values[r.nextInt(2)], gestion: Gestion.values[r.nextInt(3)], avisos: Avisos.values[r.nextInt(3)]),
              ano: m.year,
              mes: m.month);
        }
        if (m.isRetired) {
          m.pasarElMes();
        } else {
          _jugar(m, 1, r: r);
        }
      }
      await SaveGame.save(m);
      expect(await SaveGame.load(), isNotNull, reason: cual);
    }
  });

  test('sin sucesos no pregunta ninguno, y las historias siguen', () async {
    final m = await _abrir();
    m.realismo.cambiar(Sistema.acontecimientos, const Ajuste(activo: false), ano: m.year, mes: m.month);
    final l = _jugar(m, 14);
    expect(l.where((x) => x.startsWith('acontecimientos:')).length, lessThan(l.length));
  });

  test('los sucesos que lleva tu gente pasan y te los cuentan', () async {
    final m = await _abrir();
    final int antes = m.buzon.length;
    int hecho = -1;
    m.loResuelveTuGente(_suceso('Ir a cobrar', 'Quedarte en casa', (i) => hecho = i));
    expect(hecho, isNot(-1));
    expect(m.buzon.length, antes + 1);
    expect(m.buzon.first.texto, contains(hecho == 0 ? 'Hecho lo primero.' : 'Hecho lo segundo.'));
    expect(m.pendingEvent, isNull);
  });

  test('el consejo sale solo si lo pides, y es siempre el mismo', () async {
    final m = await _abrir();
    m.pendingEvent = _suceso('Ir a cobrar y firmar el contrato', 'Quedarte en casa a descansar', (_) {});
    expect(m.consejoDeHoy, isEmpty);
    m.realismo.poner(Sistema.acontecimientos, const Ajuste(gestion: Gestion.asistida));
    final String uno = m.consejoDeHoy;
    expect(uno, contains('lo tiene claro'));
    expect(m.consejoDeHoy, uno);
    // Si a nadie le va nada en ello, nadie habla.
    m
      ..pendingEvent = null
      ..pendingEvent = _suceso('Azul', 'Rojo', (_) {});
    expect(m.consejoDeHoy, isEmpty);
  });

  test('con el entrenamiento en sus manos se entrena lo que él dice', () async {
    final m = await _abrir();
    m
      ..scheduledFight = null
      ..fatigue = 10;
    m.realismo.poner(Sistema.entrenamiento, const Ajuste(gestion: Gestion.automatica));
    final l = m.loQueTocaEntrenar();
    expect(l.length, 2);
    expect(m.trainSubSkills(const []), isNot(contains('elecciona')));
    // Y cambia con las semanas.
    final vistas = {l.join()};
    for (int i = 0; i < 12; i++) {
      m.week++;
      vistas.add(m.loQueTocaEntrenar().join());
    }
    expect(vistas.length, greaterThan(1));
  });

  test('si se ocupan de que te recuperes, reventado no entrenas', () async {
    final m = await _abrir();
    m
      ..scheduledFight = null
      ..fatigue = 80;
    m.realismo.poner(Sistema.recuperacion, const Ajuste(gestion: Gestion.automatica));
    expect(m.trainSubSkills(['jab']), contains('hoy no se entrena'));
    expect(m.fatigue, lessThan(80));
  });

  test('lo que haces no te cambia si lo has apagado', () async {
    final m = await _abrir();
    m.realismo.poner(Sistema.caracter, const Ajuste(activo: false));
    final antes = {...m.casa.manera};
    m.asi(Rasgo.lealtad, 5);
    expect(m.casa.manera, antes);
    m.realismo.poner(Sistema.caracter, const Ajuste());
    m.asi(Rasgo.lealtad, 5);
    expect(m.casa.manera, isNot(antes));
  });

  test('sin rivalidades ninguna crece, y las que había se enfrían', () async {
    final m = await _abrir();
    m.calentar('Alguien', 60);
    m.realismo.poner(Sistema.rivalidades, const Ajuste(activo: false));
    m.calentar('Alguien', 30);
    expect(m.calorCon('Alguien'), 60);
    _jugar(m, 5);
    expect(m.calorCon('Alguien'), lessThan(60));
  });

  test('las historias: las de ahora o nunca, o ninguna', () async {
    final m = await _abrir();
    bool alguna(bool Function(TipoDeHistoria) f) => TipoDeHistoria.values.where(f).any(m.puedeEmpezarUna);
    expect(alguna((t) => !t.deAhora), isTrue);
    m.realismo.poner(Sistema.historias, const Ajuste(profundidad: Profundidad.simple));
    expect(alguna((t) => !t.deAhora), isFalse);
    expect(alguna((t) => t.deAhora), isTrue);
    m.realismo.poner(Sistema.historias, const Ajuste(activo: false));
    expect(alguna((_) => true), isFalse);
  });

  test('la prensa y las redes sencillas callan lo de los demás', () async {
    final m = await _abrir('campeon');
    m.realismo
      ..poner(Sistema.redes, const Ajuste(profundidad: Profundidad.simple))
      ..poner(Sistema.prensa, const Ajuste(profundidad: Profundidad.simple));
    final int ultima = m.noticias.isEmpty ? 0 : m.noticias.first.numero;
    m.socialFeed.clear();
    _jugar(m, 3);
    for (final n in m.noticias.where((n) => n.numero > ultima)) {
      expect(n.importancia >= 3 || n.quien.contains(m.currentFighter.name), isTrue, reason: n.titular);
    }
    for (final p in m.socialFeed) {
      expect(p.isPlayer || p.isHighlight || p.content.contains(m.currentFighter.name), isTrue, reason: p.content);
    }
  });

  test('apagar y encender no borra ni inventa', () async {
    final m = await _abrir('campeon');
    final antes = {for (final h in m.archivo.hechos) h.id};
    final int piezas = m.vitrina.todas.length, tuyos = m.casa.todos.length;
    final int cinturones = m.currentFighter.titleWins;
    for (final s in kOpciones.keys) {
      if (kOpciones[s]!.apagado != null) m.realismo.cambiar(s, const Ajuste(activo: false), ano: m.year, mes: m.month);
    }
    _jugar(m, 4);
    m.realismo.cambiarDePerfil(Perfil.hiperrealista, ano: m.year, mes: m.month);
    expect({for (final h in m.archivo.hechos) h.id}.containsAll(antes), isTrue);
    expect(m.vitrina.todas.length, greaterThanOrEqualTo(piezas));
    expect(m.casa.todos.length, tuyos);
    expect(m.currentFighter.titleWins, cinturones);
    expect(m.realismo.cambios, isNotEmpty);
    _jugar(m, 3);
  });

  test('quien lo quiere saber todo recibe el mes del mundo; los demás, no', () async {
    int cartas(Manager m) => m.buzon.where((c) => c.tipo == 'resumen').length;
    final m = await _abrir();
    _jugar(m, 3);
    expect(cartas(m), 0);
    m.realismo.poner(Sistema.acontecimientos, const Ajuste(avisos: Avisos.todo));
    _jugar(m, 5);
    expect(cartas(m), greaterThan(0));
  });

  test('guardar las tuyas: con nombre, sin repetir y sin lo que cambiaste en otra partida', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ConfiguracionDeRealismo(origen: Perfil.avanzada)..cambiar(Sistema.vida, const Ajuste(activo: false), ano: 2027, mes: 2);
    await RealismoGuardado.guardar(c, '  La mía ');
    c.poner(Sistema.redes, const Ajuste(profundidad: Profundidad.simple));
    await RealismoGuardado.guardar(c, 'la MÍA');
    var l = await RealismoGuardado.leer();
    expect(l.single.nombre, 'la MÍA');
    expect(l.single.cambios, isEmpty);
    expect(l.single.activo(Sistema.vida), isFalse);
    expect(l.single.modoDe(Sistema.redes), Modo.simplificado);
    expect(c.cambios, isNotEmpty);
    await RealismoGuardado.guardar(c, '   ');
    expect((await RealismoGuardado.leer()).length, 1);
    l = await RealismoGuardado.borrar('la MÍA');
    expect(l, isEmpty);
  });
}
