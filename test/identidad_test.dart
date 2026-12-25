// Quién es cada uno, pase lo que pase con su nombre (lib/persona.dart y
// lib/catalogo.dart).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/catalogo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/persona.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'flutter_test_config.dart' show ponerPaqueteDeNombresReales;

const _partidas = ['peleador', 'campeon', 'entrenador', 'promotor', 'agente', 'retirado'];

Map<String, Object> _crudo(String nombre) => (jsonDecode(
        utf8.decode(gzip.decode(File('test/partidas/v8/$nombre.json.gz').readAsBytesSync()))) as Map)
    .cast<String, Object>();

Fighter _f(String nombre) => Fighter(
      name: nombre, nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
      striking: 60, grappling: 60, submissions: 60, takedownDefense: 60, power: 60, cardio: 60, chin: 60,
      discipline: 60, injuryProneness: 60, fightIq: 60, charisma: 60,
    );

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

/// Dónde sigue apareciendo un nombre de [viejos] en lo guardado.
List<String> _rastros(Object? x, Set<String> viejos, [String ruta = '']) => [
      if (x is Map)
        for (final e in x.entries) ...[
          if ('${e.key}'.split('|').any(viejos.contains)) '$ruta/<clave ${e.key}>',
          ..._rastros(e.value, viejos, '$ruta/${e.key}'),
        ],
      if (x is List)
        for (final v in x) ..._rastros(v, viejos, '$ruta[]'),
      if (x is String && x.length < 160 && x.split('|').any(viejos.contains)) '$ruta = $x',
    ];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    NameOverrides.ponerCapa(const CapaDeNombres());
    sembrarAzar(1);
  });
  tearDown(() => sembrarAzar(null));
  tearDownAll(ponerPaqueteDeNombresReales);

  group('nombres', () {
    for (final nombre in _partidas) {
      test('$nombre: renombrar a todo el mundo a media partida no deja a nadie con dos nombres', () async {
        SharedPreferences.setMockInitialValues(_crudo(nombre));
        final Manager m = (await SaveGame.load())!;
        _jugar(m, 3);
        m.pedirGuardadoDelMundo();
        await SaveGame.save(m);
        final p = await SharedPreferences.getInstance();
        final Object? antes = jsonDecode(p.getString('mma_manager_save_v1')!);
        // Los paquetes hablan de la gente de la base: a quien creó el juego, ni tocarle.
        final Set<String> gente = {for (final f in m.mundo) if (!f.creado) f.name}..remove(m.currentFighter.name);
        final Map<String, int> ids = {for (final f in m.mundo) f.name: f.id};
        final int tuyo = m.currentFighter.id;
        final List<String> tuyos = [...m.companeros];

        NameOverrides.ponerCapa(CapaDeNombres(peleadores: {for (final g in gente) g: '$g Zz'}));
        final Manager r = (await SaveGame.load())!;
        r.pedirGuardadoDelMundo();
        await SaveGame.save(r);
        expect(_rastros(jsonDecode(p.getString('mma_manager_save_v1')!), gente), isEmpty);
        expect({for (final f in r.mundo) if (f.nombreOriginal != null) f.nombreOriginal!: f.id}, {for (final g in gente) g: ids[g]});
        expect(r.currentFighter.id, tuyo);
        for (int i = 0; i < tuyos.length; i++) {
          expect(r.companeros[i], gente.contains(tuyos[i]) ? '${tuyos[i]} Zz' : tuyos[i]);
          expect(r.delMundo(r.companeros[i])?.id, ids[tuyos[i]]);
        }

        // Y al quitar el paquete, todo vuelve a como estaba.
        NameOverrides.ponerCapa(const CapaDeNombres());
        final Manager v = (await SaveGame.load())!;
        await SaveGame.save(v);
        expect(jsonDecode(p.getString('mma_manager_save_v1')!), antes);
      });
    }

    test('el nombre que te pusiste no te lo cambia un paquete', () async {
      SharedPreferences.setMockInitialValues(_crudo('peleador'));
      final String yo = (await SaveGame.load())!.currentFighter.name;
      NameOverrides.ponerCapa(CapaDeNombres(peleadores: {yo: 'Otro Cualquiera'}));
      expect((await SaveGame.load())!.currentFighter.name, yo);
    });

    test('cambiarte el nombre en el editor te lo cambia en toda la partida', () async {
      for (final nombre in ['peleador', 'campeon']) {
        SharedPreferences.setMockInitialValues(_crudo(nombre));
        final Manager m = (await SaveGame.load())!;
        _jugar(m, 2);
        final String antes = m.currentFighter.name;
        final int id = m.currentFighter.id;
        expect(
            m.editarPeleador(
                nombre: 'Nuevo Nombre', apodo: 'X', pais: '', estilo: m.currentFighter.fightingStyle, valores: {}),
            isNull);
        await SaveGame.save(m);
        final p = await SharedPreferences.getInstance();
        expect(_rastros(jsonDecode(p.getString('mma_manager_save_v1')!), {antes}).toSet(), isEmpty, reason: nombre);
        expect(m.currentFighter.id, id);
      }
    });

    test('quien debuta no estrena el nombre de nadie a quien se recuerda', () async {
      SharedPreferences.setMockInitialValues(_crudo('peleador'));
      final Manager m = (await SaveGame.load())!;
      for (int ano = 0; ano < 5; ano++) {
        final Set<String> ocupados = m.nombresOcupados;
        final Map<String, Set<String>> de = {
          'historial': {for (final f in m.mundo) for (final h in f.history) h.opponentName},
          'mundo': {for (final f in m.mundo) f.name},
          'rivales': {...m.rivals},
          'archivo': {for (final x in m.archivo.fichas.values) x.nombre},
          'deporteAtletas': {for (final a in m.losDeportes.mundo.todos) a.nombre},
          'deporteSucesos': {for (final s in m.losDeportes.mundo.sucesos) ...[s.nombre, s.otro]},
          'reserva': {for (final e in m.reserva) e.f.name},
          'leyendas': {for (final l in m.leyendasRetiradas) l.nombre},
          'titulos': {for (final r in m.historiaTitulos.values) for (final x in r) x.nombre},
        };
        final Set<Fighter> estaban = {...m.mundo};
        // Quien viene de otro deporte a la jaula ya tenía nombre: es él. Y el
        // del que lo dejó sin que nada le nombre, vuelve a estar libre.
        final Set<String> deportistas = {...m.losDeportes.mundo.nombres};
        m
          ..isRetired = false
          ..currentFighter.age = 27;
        _jugar(m, 12);
        final nuevos = m.mundo.where((f) => f.creado && f.wins + f.losses == 0 && !estaban.contains(f) && !deportistas.contains(f.name));
        expect(nuevos, isNotEmpty);
        for (final f in nuevos) {
          if (ocupados.contains(f.name)) {
            // ignore: avoid_print
            print('REPETIDO ${f.name}: antes en ${[for (final e in de.entries) if (e.value.contains(f.name)) e.key]}; ahora en el mundo ${[for (final g in m.mundo) if (g.name == f.name) '${g.id} ${g.creado} ${g.wins}-${g.losses}']}');
          }
        }
        expect([for (final f in nuevos) if (ocupados.contains(f.name)) f.name], isEmpty, reason: 'año $ano');
        // Y mientras un palmarés nombre a alguien, nadie más se llama igual.
        final Map<String, int> campeones = {
          for (final l in m.losDeportes.mundo.linaje.values) for (final x in l) if (x.id > 0) x.nombre: x.id,
        };
        expect([for (final f in m.mundo) if ((campeones[f.name] ?? f.id) != f.id) f.name], isEmpty, reason: 'año $ano');
      }
    });

    test('un paquete no le cambia el nombre a quien ha creado el juego', () async {
      ponerPaqueteDeNombresReales();
      final (String clave, String visible) =
          NameOverrides.peleadoresPuestos.entries.where((e) => e.key != e.value).map((e) => (e.key, e.value)).first;
      Fighter uno(bool creado) => generateDatabase(conNombresVisibles: false).first
        ..name = clave
        ..nombreOriginal = null
        ..creado = creado;
      final Fighter nuevo = uno(true), deLaBase = uno(false);
      expect(NameOverrides.aplicarAPeleadores([nuevo]), isEmpty);
      expect(nuevo.name, clave, reason: 'es otra persona que se llama igual');
      NameOverrides.aplicarAPeleadores([deLaBase]);
      expect(deLaBase.name, visible);

      // Y quien debuta ya no estrena un nombre que el paquete usa para otro.
      SharedPreferences.setMockInitialValues(_crudo('peleador'));
      expect((await SaveGame.load())!.nombresOcupados, contains(clave));
    });
  });

  group('números', () {
    test('la cuenta de números que se guarda va por delante de todos los repartidos', () async {
      for (final nombre in ['promotor', 'peleador']) {
        SharedPreferences.setMockInitialValues(_crudo(nombre));
        final Manager m = (await SaveGame.load())!;
        _jugar(m, 3);
        m.pedirGuardadoDelMundo();
        await SaveGame.save(m);
        final p = await SharedPreferences.getInstance();
        final int cuenta = ((jsonDecode(p.getString('mma_manager_save_v1')!) as Map)['personas'] as Map)['sig'] as int;
        expect(m.mundo.every((f) => f.id > 0 && f.id < cuenta), isTrue, reason: nombre);
      }
    });

    test('cada uno el suyo, y siguen siendo los mismos al guardar, cargar y pasar los años', () async {
      SharedPreferences.setMockInitialValues(_crudo('entrenador'));
      Manager m = (await SaveGame.load())!;
      final Map<int, Fighter> deEntonces = {for (final f in m.mundo) f.id: f};
      expect(deEntonces.length, m.mundo.length);
      expect(deEntonces.containsKey(0), isFalse);
      final int tope = m.personas.siguiente;
      _jugar(m, 26);
      m.pedirGuardadoDelMundo();
      await SaveGame.save(m);
      final Map<int, String> guardados = {for (final f in m.mundo) f.id: f.name};
      expect(guardados.length, m.mundo.length);
      for (final f in m.mundo) {
        if (f.id < tope && !identical(f, m.currentFighter) && deEntonces.containsKey(f.id)) {
          expect(identical(deEntonces[f.id], f), isTrue, reason: 'el ${f.id} de ${f.name} era de otro');
        }
      }
      m = (await SaveGame.load())!;
      expect({for (final f in m.mundo) f.id: f.name}, guardados);
    });

    test('el rival firmado es una copia, pero es la misma persona', () async {
      SharedPreferences.setMockInitialValues(_crudo('peleador'));
      Manager m = (await SaveGame.load())!;
      for (int i = 0; i < 300 && m.scheduledFight == null; i++) {
        m.pendingEvent = null;
        if (m.currentOffer != null) m.acceptOffer();
        m.advanceWeek();
      }
      final String rival = m.scheduledFight!.opponent.name;
      m.pedirGuardadoDelMundo();
      await SaveGame.save(m);
      m = (await SaveGame.load())!;
      final Fighter copia = m.scheduledFight!.opponent;
      expect(copia.id, greaterThan(0));
      final Fighter? suyo = m.delMundo(rival);
      if (suyo != null) {
        expect(copia.id, suyo.id);
        expect(identical(m.persona(copia.id), suyo), isTrue);
      }
    });

    test('dos con el mismo número: se queda con él el primero, y nadie repite', () {
      final p = Personas(siguiente: 3);
      final a = _f('A')..id = 7, b = _f('B')..id = 7, c = _f('C');
      p.repartir([a, b, c, a]);
      expect(a.id, 7);
      expect({a.id, b.id, c.id}, hasLength(3));
      expect(p.siguiente, greaterThan(9));
      expect(Personas.fromJson(jsonDecode(jsonEncode(p.toJson()))).siguiente, p.siguiente);
    });

    test('buscar por el índice da lo mismo que recorrer la lista, aunque la lista cambie', () {
      final r = Random(4);
      final personas = Personas();
      final mundo = [for (int i = 0; i < 60; i++) _f('P$i')];
      personas.repartir(mundo);
      final indice = IndiceDelMundo();
      int n = 60;
      for (int i = 0; i < 4000; i++) {
        switch (r.nextInt(6)) {
          case 0:
            mundo.removeAt(r.nextInt(mundo.length));
            if (mundo.length < 20) mundo.add(_f('P${n++}')..id = personas.nuevo());
          case 1:
            mundo.insert(r.nextInt(mundo.length), _f('P${n++}')..id = personas.nuevo());
          case 2:
            // Uno por otro el mismo día: la lista mide lo mismo.
            mundo[r.nextInt(mundo.length)] = _f('P${n++}')..id = personas.nuevo();
        }
        final String q = 'P${r.nextInt(n)}';
        final int id = r.nextInt(n + 5);
        expect(identical(indice.porNombre(mundo, q), mundo.where((f) => f.name == q).firstOrNull), isTrue);
        expect(identical(indice.porId(mundo, id), mundo.where((f) => f.id > 0 && f.id == id).firstOrNull), isTrue);
      }
    });
  });

  group('catálogo', () {
    test('las claves no se repiten y las partidas de antes siguen en su sitio', () {
      final claves = [
        for (final g in availableGyms) g.clave,
        for (final c in availableCoaches) c.clave,
        for (final c in availableCorners) c.clave,
        for (final s in availableStaff) s.clave,
        for (final a in availableAgents) a.clave,
      ];
      expect(claves.toSet(), hasLength(claves.length));
      expect(claves.any((c) => c.isEmpty), isFalse);
      // El puesto que tenían en la versión 9.
      expect(gimnasioGuardado(null, 0)!.name, startsWith('Gimnasio Local'));
      expect(gimnasioGuardado(null, 4)!.name, startsWith('Tiger Camp'));
      expect(gimnasioGuardado(null, 13)!.name, startsWith('APEX'));
      expect(gimnasioGuardado(null, -1), isNull);
      expect(esquinaGuardada(null, 2).name, 'Coach de Élite');
      expect(esquinaGuardada(null, 99).clave, 'esquina.hermano');
      expect(personalGuardado(null, 3).name, 'Fisio Antonov');
      expect(gimnasioGuardado('gimnasio.apex', 0)!.name, startsWith('APEX'), reason: 'manda la clave');
      expect(agenteGuardado('Global MMA Partners')!.clave, 'agente.global');
      expect(tecnicoGuardado('Kiko Herrera')!.clave, 'tecnico.herrera');
    });

    test('lo que tenías contratado sigue contigo al guardar por clave', () async {
      for (final nombre in _partidas) {
        SharedPreferences.setMockInitialValues(_crudo(nombre));
        final d = jsonDecode(_crudo(nombre)['mma_manager_save_v1']! as String) as Map;
        final Manager a = (await SaveGame.load())!;
        final int g = (d['gymIdx'] as num?)?.toInt() ?? -1;
        if (g >= 0) expect(a.currentGym!.clave, kGimnasiosV9[g], reason: nombre);
        a
          ..currentGym = availableGyms[6]
          ..currentCorner = availableCorners[2]
          ..currentStaff = availableStaff[3]
          ..estadoDe(availableStaff[3].name).lealtad = 33;
        await SaveGame.save(a);
        final String raw = (await SharedPreferences.getInstance()).getString('mma_manager_save_v1')!;
        expect(raw, contains('gimnasio.sanda'));
        final Manager b = (await SaveGame.load())!;
        expect((b.currentGym, b.currentCorner, b.currentStaff), (a.currentGym, a.currentCorner, a.currentStaff));
        expect(b.estadoDe(availableStaff[3].name).lealtad, 33);
      }
    });
  });
}
