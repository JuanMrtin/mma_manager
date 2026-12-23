// La memoria del mundo (lib/archivo.dart, lib/memoria.dart): qué se apunta, qué
// se olvida y cómo se recupera la historia de dos personas años después.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show ponerPaqueteDeNombresReales;

const _partidas = ['peleador', 'campeon', 'entrenador', 'promotor', 'agente', 'retirado'];

Future<Manager> _abrir(String nombre) async {
  final bytes = File('test/partidas/v8/$nombre.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  return (await SaveGame.load())!;
}

void _jugar(Manager m, int meses) {
  for (int i = 0; i < meses; i++) {
    if (m.isRetired) {
      m.pasarElMes();
      continue;
    }
    for (int j = 0; j < 15; j++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
  }
}

List<String> _filas(Archivo a) => [for (final h in a.hechos) jsonEncode(h.toRow())];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    NameOverrides.ponerCapa(const CapaDeNombres());
    sembrarAzar(1);
  });
  tearDown(() => sembrarAzar(null));
  tearDownAll(ponerPaqueteDeNombresReales);

  group('reglas', () {
    test('un hecho no se apunta dos veces, tampoco después de guardar', () {
      Archivo a = Archivo();
      Hecho? otra() => a.apuntar(TipoDeHecho.titulo, ano: 2030, mes: 4, quien: [5, 9], org: 'UFA', peso: 'X');
      expect(otra(), isNotNull);
      expect(otra(), isNull);
      a = Archivo.fromJson(jsonDecode(jsonEncode(a.toJson())));
      expect(otra(), isNull);
      expect(a.apuntar(TipoDeHecho.titulo, ano: 2030, mes: 5, quien: [5, 9], org: 'UFA', peso: 'X')!.id, 2);
      expect(a.hechos, hasLength(2));
    });

    test('la historia de dos sale entera y en orden, y no la de otros', () {
      final a = Archivo();
      a.apuntar(TipoDeHecho.pelea, ano: 2026, mes: 3, quien: [1, 2]);
      a.apuntar(TipoDeHecho.pelea, ano: 2027, mes: 3, quien: [2, 3]);
      a.apuntar(TipoDeHecho.pelea, ano: 2031, mes: 9, quien: [2, 1, 7]);
      expect([for (final h in a.entre(1, 2)) h.ano], [2026, 2031]);
      expect(a.entre(2, 1), a.entre(1, 2));
      expect(a.entre(1, 3), isEmpty);
      expect(a.hechos.first.mes, 3);
    });

    test('de cada cosa se puede tirar del hilo hasta lo que la empezó', () {
      final a = Archivo();
      final x = a.apuntar(TipoDeHecho.pelea, ano: 2026, mes: 3, quien: [1, 2])!;
      final y = a.apuntar(TipoDeHecho.provocacion, ano: 2026, mes: 5, quien: [2, 1], causa: x.id)!;
      final z = a.apuntar(TipoDeHecho.pelea, ano: 2026, mes: 9, quien: [1, 2], causa: y.id)!;
      expect(a.porQue(z), [y, x]);
      expect(a.porQue(x), isEmpty);
    });

    test('lo pequeño se olvida; lo tuyo, los títulos que cuentan y lo que explica otra cosa, nunca', () {
      final a = Archivo();
      final causa = a.apuntar(TipoDeHecho.fichaje, ano: 2026, mes: 1, quien: [4], importancia: 1)!;
      a.apuntar(TipoDeHecho.fichaje, ano: 2026, mes: 1, quien: [5], importancia: 1);
      a.apuntar(TipoDeHecho.fichaje, ano: 2026, mes: 1, quien: [1], importancia: 1, tu: 1);
      a.apuntar(TipoDeHecho.titulo, ano: 2026, mes: 1, quien: [6], importancia: 3);
      a.apuntar(TipoDeHecho.gimnasio, ano: 2026, mes: 2, quien: [4], causa: causa.id, importancia: 3);
      a.fichas[5] = Ficha('Cinco');
      expect(a.olvidar(ano: 2030, tu: 1), 0);
      expect(a.olvidar(ano: 2040, tu: 1), 1);
      expect(a.de(5), isEmpty);
      expect(a.fichas, isEmpty, reason: 'la ficha se va con el último hecho');
      expect(a.hecho(causa.id), isNotNull);
      expect(a.hechos, hasLength(4));
    });

    test('volver atrás quita lo que ya no ha pasado', () {
      final a = Archivo();
      a.apuntar(TipoDeHecho.pelea, ano: 2026, mes: 1, quien: [1, 2]);
      final int hasta = a.siguiente;
      a.apuntar(TipoDeHecho.pelea, ano: 2026, mes: 2, quien: [2, 1]);
      a.volverA(hasta);
      expect(a.hechos, hasLength(1));
      expect(a.entre(1, 2), hasLength(1));
      expect(a.apuntar(TipoDeHecho.pelea, ano: 2026, mes: 2, quien: [2, 1]), isNotNull, reason: 'se repite la noche');
    });

    test('una fila estropeada no se lleva el archivo por delante', () {
      final a = Archivo.fromJson({
        'sig': 9,
        'hechos': [
          [1, 24312, 'pelea', [1, 2], '', '', 0, 3], 'basura', [2, 24312, 'loQueSea', [1], '', '', 0, 3], [3], null,
        ],
        'fichas': {'2': ['Dos', 0, '', '', 0, ''], 'x': 3},
      });
      expect(a.hechos, hasLength(1));
      expect(a.fichas.keys, [2]);
      expect(a.siguiente, 9);
      expect(Archivo.fromJson(null).hechos, isEmpty);
    });
  });

  group('en la partida', () {
    for (final nombre in _partidas) {
      test('$nombre: una partida de antes empieza con lo que recordaba, sin inventar', () async {
        final m = await _abrir(nombre);
        final a = m.archivo;
        expect(a.hechos, isNotEmpty);
        expect(a.hechos.every((h) => h.cuando <= m.year * 12 + m.month - 1), isTrue);
        expect(a.hechos.every((h) => h.quien.every((q) => q == 0 || m.nombreDeId(q).isNotEmpty)), isTrue);
        final int reinados = m.historiaTitulos.values.fold(0, (s, r) => s + r.length);
        expect(a.hechos.where((h) => h.tipo == TipoDeHecho.titulo).length, lessThanOrEqualTo(reinados));
        if (m.entrenador == null) {
          final yo = m.currentFighter;
          final suyas = a.de(m.tuId).where((h) => h.tipo == TipoDeHecho.pelea);
          expect(suyas.length, yo.history.where((h) => h.ano > 0).length);
          expect(suyas.where((h) => h.quien.first == m.tuId && !h.datos.containsKey('r')).length,
              yo.history.where((h) => h.ano > 0 && h.result == 'W').length);
        }
        // Guardar y abrir no la vuelve a importar ni la cambia.
        final antes = _filas(a);
        await SaveGame.save(m);
        final b = (await SaveGame.load())!;
        expect(_filas(b.archivo), antes);
        expect(b.tuId, m.tuId);
        for (final h in b.archivo.hechos.take(200)) {
          for (final q in h.quien) {
            expect(b.nombreDeId(q), m.nombreDeId(q));
          }
        }
      });
    }

    test('en cinco años de mundo: campeones con su pelea, retirados con su ficha y nada repetido', () async {
      final m = await _abrir('peleador');
      for (int i = 0; i < 5; i++) {
        m
          ..isRetired = false
          ..currentFighter.age = 27;
        _jugar(m, 12);
      }
      final a = m.archivo;
      expect({for (final h in a.hechos) h.huella}, hasLength(a.hechos.length));
      final nuevos = a.hechos.where((h) => h.tipo == TipoDeHecho.titulo && h.ano >= 2029);
      expect(nuevos.length, greaterThan(100));
      final peleando = nuevos.where((h) => h.datos.containsKey('m'));
      expect(peleando.length / nuevos.length, greaterThan(0.8), reason: 'casi todos los títulos se ganan peleando');
      expect(peleando.every((h) => h.quien.length == 2), isTrue);
      final retirados = a.hechos.where((h) => h.tipo == TipoDeHecho.retirada && h.ano >= 2029).toList();
      expect(retirados, isNotEmpty);
      for (final h in retirados) {
        final int id = h.quien.first;
        expect(m.nombreDeId(id), isNotEmpty);
        // Quien vuelve a pelear (lib/idas_y_vueltas.dart) tiene su vuelta apuntada
        // después del adiós: tantas como veces lo ha dejado, si sigue en activo.
        final l = a.de(id);
        final int adioses = l.where((x) => x.tipo == TipoDeHecho.retirada).length;
        final int vueltas = l.where((x) => x.tipo == TipoDeHecho.fichaje && x.datos['que'] == 'vuelve').length;
        if (m.persona(id) != null) {
          expect(vueltas, adioses, reason: '${m.nombreDeId(id)} sigue en activo');
          expect(a.fichas[id]!.fin, 0);
        } else {
          expect(adioses, vueltas + 1, reason: m.nombreDeId(id));
          expect(a.fichas[id]!.fin, greaterThan(0));
        }
      }
      // Ningún número del archivo es de otra persona.
      for (final e in a.fichas.entries) {
        final Fighter? f = m.persona(e.key);
        if (f != null) expect(f.name, e.value.nombre);
      }
    });

    test('tu gente: quién llega y quién se va, sin tocar cada botón', () async {
      final m = await _abrir('peleador');
      final int antes = m.archivo.hechos.length;
      m.mirarTuGente();
      expect(m.archivo.hechos, hasLength(antes), reason: 'nada ha cambiado');
      m
        ..currentStaff = availableStaff[1]
        ..currentGym = availableGyms.firstWhere((g) => g != m.currentGym);
      m.mirarTuGente();
      final nuevos = m.archivo.hechos.skip(antes).toList();
      expect({for (final h in nuevos) h.tipo}, containsAll([TipoDeHecho.juntos, TipoDeHecho.gimnasio]));
      final juntos = nuevos.firstWhere((h) => h.tipo == TipoDeHecho.juntos);
      expect(m.nombreDeId(juntos.quien.last), 'Coach Mendoza');
      m
        ..month = m.month % 12 + 1
        ..currentStaff = availableStaff.first;
      m.mirarTuGente();
      expect(m.archivo.entre(m.tuId, juntos.quien.last).map((h) => h.tipo),
          [TipoDeHecho.juntos, TipoDeHecho.separados]);
    });

    test('un rival se retira, le cambian el nombre y vuestra historia sigue entera', () async {
      var m = await _abrir('peleador');
      // Alguien con quien peleó y que sigue en el mundo.
      final Fighter rival = m.currentFighter.history
          .map((h) => m.delMundo(h.opponentName))
          .whereType<Fighter>()
          .first;
      final int id = rival.id;
      final int cuantas = m.vuestraHistoria(rival).length;
      expect(cuantas, greaterThan(0));
      m.recordarRetirada(rival);
      m.mundo.remove(rival);
      m.pedirGuardadoDelMundo();
      await SaveGame.save(m);

      NameOverrides.ponerCapa(CapaDeNombres(peleadores: {rival.name: 'Otro Nombre'}));
      m = (await SaveGame.load())!;
      expect(m.persona(id), isNull);
      expect(m.nombreDeId(id), 'Otro Nombre');
      expect(m.archivo.entre(m.tuId, id), hasLength(cuantas + 0));
      expect(m.currentFighter.history.where((h) => h.opponentName == 'Otro Nombre'), isNotEmpty);
      await SaveGame.save(m);

      NameOverrides.ponerCapa(const CapaDeNombres());
      m = (await SaveGame.load())!;
      expect(m.nombreDeId(id), rival.name, reason: 'al quitar el paquete vuelve el suyo');
      expect(m.currentFighter.history.where((h) => h.opponentName == 'Otro Nombre'), isEmpty);
    });

    test('la segunda oportunidad también vuelve atrás en la memoria', () async {
      final m = await _abrir('peleador');
      await SaveGame.save(m);
      final antes = _filas(m.archivo);
      final p = await SharedPreferences.getInstance();
      final String partida = p.getString('mma_manager_save_v1')!;
      m.recordar(TipoDeHecho.pelea, quien: [m.mundo.first, m.tuId], importancia: 3);
      await SaveGame.save(m);
      expect(_filas((await SaveGame.load())!.archivo), hasLength(antes.length + 1));
      await p.setString('mma_manager_save_v1', partida);
      expect(_filas((await SaveGame.load())!.archivo), antes);
    });

    test('un archivo estropeado no impide abrir la partida', () async {
      final m = await _abrir('campeon');
      await SaveGame.save(m);
      final p = await SharedPreferences.getInstance();
      await p.setString('mma_manager_archivo_v1', 'gz:esto no es nada');
      final b = (await SaveGame.load())!;
      expect(b.currentFighter.name, m.currentFighter.name);
      expect(b.archivo.de(b.tuId), isNotEmpty);
    });

    test('con el archivo apagado solo queda lo tuyo, y lo de antes no se borra', () async {
      final m = await _abrir('peleador');
      final int antes = m.archivo.hechos.length;
      final r = m.opciones.realismo;
      r.cambiar(Sistema.archivo, r.ajuste(Sistema.archivo).copia(activo: false), ano: m.year, mes: m.month);
      _jugar(m, 14);
      final nuevos = m.archivo.hechos.skip(antes);
      expect(m.archivo.hechos.length, greaterThanOrEqualTo(antes));
      expect(nuevos.every((h) => h.quien.contains(m.tuId)), isTrue);
    });
  });
}
