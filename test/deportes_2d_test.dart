// El combate en 2D de cada deporte que no es MMA: todas las técnicas de su
// reglamento tienen su dibujo y se animan sin romper. Con CAPTURAS=1, guarda una
// imagen de varios momentos de cada uno.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/deportes_banco.dart';
import 'package:mma_manager/dibujo_2d/escena.dart';
import 'package:mma_manager/disciplinas.dart' hide Accion;
import 'package:mma_manager/fight_engine.dart' show FightState;
import 'package:mma_manager/tatami.dart';

final GlobalKey _marco = GlobalKey();

/// Las de velada no tienen lista de técnicas: estas.
const List<String> _deVelada = ['un jab', 'un directo', 'un gancho', 'una patada baja', 'una rodilla', 'un codo'];

List<String> _tecnicas(Deporte d) => disciplina(d).tapiz?.acciones.map((a) => a.que).toList() ?? _deVelada;

void main() {
  test('ninguna técnica se queda sin su movimiento', () {
    for (final d in Deporte.values) {
      for (final t in _tecnicas(d)) {
        expect(dibujoDe(t).accion, isNot(Accion.derriboParado), reason: '$d: $t');
      }
    }
  });

  test('dentro de un deporte, cada técnica se ve distinta', () {
    // Solo pueden compartir dibujo las que son lo mismo dicho de otra manera.
    const Set<String> iguales = {
      'una inmovilización de veinte segundos', 'una inmovilización de diez segundos', 'una inmovilización de cinco segundos',
      'una inmovilización corta', 'un seoi-nage perfecto', 'un uchi-mata de libro', 'un golpe del que no se levanta',
    };
    for (final d in Deporte.values) {
      final Map<Object, String> vistas = {};
      for (final t in _tecnicas(d)) {
        if (iguales.contains(t)) continue;
        final x = dibujoDe(t);
        final Object clave = (x.accion, x.zona, x.variante, x.acabaEn);
        expect(vistas[clave], isNull, reason: '$d: "$t" se ve igual que "${vistas[clave]}"');
        vistas[clave] = t;
      }
    }
  });

  test('cada gesto propio sale de una frase que sigue en el banco', () {
    for (final (String t, String trozo, Gesto g) in kGestos) {
      // Sin técnica: una frase de tanteo, del suelo o de cansancio.
      final bool sale = kBancoDeportes.entries.any((e) =>
          (t.isEmpty || e.key.endsWith('|$t') || e.key.endsWith('|ver.$t')) && e.value.any((f) => f.contains(trozo)));
      expect(sale, isTrue, reason: '${g.name}: «$trozo» de «$t» no está en el banco');
      // Y la primera regla que encaja es la suya, no otra.
      expect(gestoDe(t, '... $trozo ...'), g, reason: '${g.name}: «$trozo» la tapa otra regla');
    }
    final Set<Gesto> usados = {for (final x in kGestos) x.$3};
    expect(Gesto.values.where((g) => !usados.contains(g)), isEmpty, reason: 'gestos que ninguna frase pide');
  });

  testWidgets('cada gesto propio se anima entero, lo haga uno u otro', (tester) async {
    for (final g in Gesto.values) {
      for (final int q in [0, 1]) {
        final List<Suceso> l = [
          Suceso(250, q, g.accion,
              zona: g.zona,
              posicion: g.en ?? (g.enSuelo ? FightState.groundGuard : FightState.standing),
              gesto: g),
          if (g.acaba) Suceso(250 + g.ms + 40, q, Accion.finDeLaPelea, gesto: g),
        ];
        await tester.pumpWidget(MaterialApp(
          home: Combate2D(
            key: ValueKey('${g.name} $q'),
            deporte: Deporte.jiujitsu,
            tramo: Tramo(1, l,
                posicion: g.enSuelo ? FightState.groundGuard : FightState.standing, arriba: g.desdeAbajo ? 1 - q : q),
            yo: 'Juan Prueba',
            rival: 'Otro Rival',
            alVer: (_) {},
          ),
        ));
        for (int t = 0; t < l.last.fin + 300; t += 110) {
          await tester.pump(const Duration(milliseconds: 110));
          expect(tester.takeException(), isNull, reason: '${g.name} $q en $t');
        }
      }
    }
  });

  testWidgets('lo propio de cada disciplina se anima entero', (tester) async {
    final bool capturas = Platform.environment['CAPTURAS'] == '1';
    tester.view
      ..physicalSize = const Size(780, 520)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    const List<(Deporte, String, String)> nuevas = [
      (Deporte.judo, 'un osoto-gari', 'osoto'),
      (Deporte.judo, 'un uchi-mata', 'uchimata'),
      (Deporte.judo, 'una inmovilización de veinte segundos', 'kesa'),
      (Deporte.greco, 'un suplex de los de cinco', 'suplex5'),
      (Deporte.greco, 'un derribo con agarre al cuerpo', 'cuerpo'),
      (Deporte.sambo, 'una proyección perfecta, sin caer con él', 'sincaer'),
      (Deporte.sinGi, 'un derribo pasando la guardia', 'pasando'),
      (Deporte.sinGi, 'una llave de talón', 'talon'),
      (Deporte.jiujitsu, 'una estrangulación con la solapa', 'solapa'),
      (Deporte.jiujitsu, 'un tirón a guardia y un raspado', 'guardia'),
      (Deporte.libre, 'una cadena de volteos', 'volteos'),
      (Deporte.libre, 'la espalda pegada al tapiz', 'tocado'),
      (Deporte.libre, 'un paso atrás que lo saca del círculo', 'arrastre'),
      (Deporte.universitaria, 'una inversión', 'inversion'),
      (Deporte.universitaria, 'una escapada', 'escapada'),
      (Deporte.universitaria, 'un minuto de más encima', 'minuto'),
      (Deporte.sambo, 'un desequilibrio', 'desequilibrio'),
      (Deporte.sanda, 'un empujón que saca al otro de la plataforma', 'plataforma'),
      (Deporte.karate, 'un puño que nadie ve salir', 'estocada'),
      (Deporte.karate, 'un puño a la contra', 'contra'),
      (Deporte.muayAmateur, 'una rodilla que lo dobla', 'dobla'),
      (Deporte.combateDeSuelo, 'palmas que obligan a parar', 'palmas'),
    ];
    for (final (d, t, nombre) in nuevas) {
      final List<Lance> lances = [
        const Lance('Saludo', TipoDeLance.ambiente, 0, 1, 0, ''),
        Lance(t, TipoDeLance.marca, 1, 1, 10, '', tecnica: t),
        const Lance('Fin', TipoDeLance.final_, 1, 1, 90, ''),
      ];
      int vistas = 0;
      await tester.pumpWidget(MaterialApp(
        home: RepaintBoundary(
          key: _marco,
          child: Combate2D(key: ValueKey(nombre), deporte: d, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', alVer: (n) => vistas = n),
        ),
      ));
      for (int i = 0; i < 80 && vistas < lances.length; i++) {
        await tester.pump(const Duration(milliseconds: 150));
        expect(tester.takeException(), isNull, reason: '$d: $t, $i');
        if (capturas && i % 3 == 0) {
          await tester.runAsync(() async {
            final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final ui.Image im = await ro.toImage(pixelRatio: 1);
            final data = await im.toByteData(format: ui.ImageByteFormat.png);
            Directory('test/capturas_2d').createSync(recursive: true);
            File('test/capturas_2d/nuevo_${nombre}_${(i ~/ 3).toString().padLeft(2, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
            im.dispose();
          });
        }
      }
      expect(vistas, lances.length, reason: '$d: $t no llegó al final');
    }
  });

  // El cartel del ganador sale al contarse la última línea: no puede contarse
  // antes de haber visto la llave que la decide.
  testWidgets('el final no se cuenta hasta haberlo visto', (tester) async {
    const String llave = 'una llave de brazo';
    final List<Lance> lances = [
      const Lance('Saludo', TipoDeLance.ambiente, 0, 1, 0, ''),
      const Lance(llave, TipoDeLance.final_, 1, 1, 90, '', tecnica: llave),
    ];
    int vistas = 0;
    await tester.pumpWidget(MaterialApp(
      home: Combate2D(deporte: Deporte.jiujitsu, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', alVer: (n) => vistas = n),
    ));
    int ms = 0;
    while (vistas < lances.length && ms < 60000) {
      await tester.pump(const Duration(milliseconds: 100));
      ms += 100;
    }
    expect(vistas, lances.length);
    expect(ms, greaterThan(Accion.saludo.ms + Accion.intentoDeSumision.ms + Accion.celebracion.ms));
    await tester.pumpWidget(const SizedBox());
  });

  // Lo que no puntúa se lee mientras se ve; lo que puntúa, cuando conecta.
  testWidgets('el texto va con lo que se ve', (tester) async {
    final List<Lance> lances = [
      const Lance('Saludo', TipoDeLance.ambiente, 0, 1, 0, ''),
      const Lance('Se buscan', TipoDeLance.tanteo, 1, 1, 5, ''),
      const Lance('Fin', TipoDeLance.marca, 1, 1, 90, ''),
    ];
    int vistas = 0;
    await tester.pumpWidget(MaterialApp(
      home: Combate2D(deporte: Deporte.jiujitsu, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', saludo: false, alVer: (n) => vistas = n),
    ));
    for (int i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(vistas, 1, reason: 'la primera línea, nada más empezar');
    final Map<int, int> cuando = {};
    for (int ms = 500; ms < 60000 && vistas < lances.length; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      cuando.putIfAbsent(vistas, () => ms);
    }
    expect(vistas, lances.length);
    // La segunda sale al empezar lo suyo, antes de que acabe de verse.
    expect(cuando[2]!, lessThan(cuando[3]! - 500));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('lo que puntúa da tiempo a leerlo', (tester) async {
    final List<Lance> lances = [
      const Lance('Punto', TipoDeLance.marca, 1, 1, 5, ''),
      const Lance('La grada', TipoDeLance.ambiente, 0, 1, 6, ''),
      const Lance('Se buscan', TipoDeLance.tanteo, 1, 1, 9, ''),
    ];
    int vistas = 0;
    await tester.pumpWidget(MaterialApp(
      home: Combate2D(deporte: Deporte.jiujitsu, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', saludo: false, alVer: (n) => vistas = n),
    ));
    final Map<int, int> cuando = {};
    for (int ms = 0; ms < 60000 && vistas < lances.length; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      cuando.putIfAbsent(vistas, () => ms);
    }
    expect(vistas, lances.length);
    expect(cuando[2]! - cuando[1]!, greaterThanOrEqualTo(1500));
    await tester.pumpWidget(const SizedBox());
  });

  // Si lo siguiente es levantarse, no se hace mientras se lee que ha puntuado
  // en el suelo: la frase nueva llega a la vez que el movimiento.
  testWidgets('tras puntuar en el suelo no se levantan antes de tiempo', (tester) async {
    final List<Lance> lances = [
      const Lance('La espalda', TipoDeLance.marca, 1, 1, 5, '', suelo: 1),
      const Lance('De pie', TipoDeLance.reloj, 0, 1, 9, '', suelo: 0),
    ];
    int vistas = 0;
    await tester.pumpWidget(MaterialApp(
      home: Combate2D(deporte: Deporte.jiujitsu, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', saludo: false, alVer: (n) => vistas = n),
    ));
    final Map<int, int> cuando = {};
    for (int ms = 0; ms < 60000 && vistas < lances.length; ms += 100) {
      await tester.pump(const Duration(milliseconds: 100));
      cuando.putIfAbsent(vistas, () => ms);
    }
    expect(vistas, lances.length);
    // Se lee el punto y, después, empieza a levantarse y sale su frase: no
    // antes de lo que dura la lectura más media subida.
    expect(cuando[2]! - cuando[1]!, greaterThanOrEqualTo(1800 + Accion.levantarse.ms * Accion.levantarse.momento - 200));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('cada deporte se ve de principio a fin', (tester) async {
    final bool capturas = Platform.environment['CAPTURAS'] == '1';
    tester.view
      ..physicalSize = const Size(780, 520)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    if (capturas) {
      await tester.runAsync(() async {
        Directory('test/capturas_2d').createSync(recursive: true);
      });
    }

    for (final d in Deporte.values) {
      final List<String> t = _tecnicas(d);
      final List<Lance> lances = [
        const Lance('Saludo', TipoDeLance.ambiente, 0, 1, 0, ''),
        const Lance('Se buscan', TipoDeLance.tanteo, 0, 1, 5, ''),
        for (final (i, x) in t.indexed) Lance(x, TipoDeLance.marca, i.isEven ? 1 : -1, 1, 10 + i, '', tecnica: x),
        const Lance('Falta', TipoDeLance.falta, -1, 1, 60, ''),
        const Lance('Fin', TipoDeLance.final_, 1, 1, 90, ''),
      ];
      int vistas = 0;
      await tester.pumpWidget(MaterialApp(
        home: RepaintBoundary(
          key: _marco,
          child: Combate2D(key: ValueKey(d), deporte: d, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', alVer: (n) => vistas = n),
        ),
      ));
      for (int i = 0; i < 300 && vistas < lances.length; i++) {
        await tester.pump(const Duration(milliseconds: 250));
        expect(tester.takeException(), isNull, reason: '$d, $i');
        if (capturas && i % 4 == 2 && i < 42) {
          await tester.runAsync(() async {
            final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final ui.Image im = await ro.toImage(pixelRatio: 1);
            final data = await im.toByteData(format: ui.ImageByteFormat.png);
            File('test/capturas_2d/${d.name}_${(i ~/ 4).toString().padLeft(2, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
            im.dispose();
          });
        }
      }
      expect(vistas, lances.length, reason: '$d no llegó al final');
    }
  });

  // Un combate entero no se queda quieto entre frase y frase: se sigue peleando
  // el agarre, se prueba y se defiende.
  testWidgets('el combate lleno dura más y llega entero en todos los de tapiz', (tester) async {
    final List<Lance> lances = [
      const Lance('Saludo', TipoDeLance.ambiente, 0, 1, 0, ''),
      const Lance('Se buscan', TipoDeLance.tanteo, 1, 1, 40, ''),
      const Lance('Punto', TipoDeLance.marca, 1, 1, 80, ''),
    ];
    Future<int> dura(Deporte d, bool lleno) async {
      int vistas = 0;
      await tester.pumpWidget(MaterialApp(
        home: RepaintBoundary(
          key: _marco,
          child: Combate2D(key: ValueKey('$d $lleno'), deporte: d, lances: lances, yo: 'Juan Prueba', rival: 'Otro Rival', lleno: lleno, alVer: (n) => vistas = n),
        ),
      ));
      int ms = 0;
      while (vistas < lances.length && ms < 60000) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: '$d');
        ms += 100;
        if (lleno && d == Deporte.judo && Platform.environment['CAPTURAS'] == '1' && ms % 900 == 0) {
          await tester.runAsync(() async {
            final ro = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            final ui.Image im = await ro.toImage(pixelRatio: 1);
            final data = await im.toByteData(format: ui.ImageByteFormat.png);
            Directory('test/capturas_2d').createSync(recursive: true);
            File('test/capturas_2d/lleno_judo_${(ms ~/ 900).toString().padLeft(2, '0')}.png').writeAsBytesSync(data!.buffer.asUint8List());
            im.dispose();
          });
        }
      }
      expect(vistas, lances.length, reason: '$d');
      await tester.pumpWidget(const SizedBox());
      return ms;
    }

    for (final d in Deporte.values) {
      if (disciplina(d).formato != Formato.torneo) continue;
      expect(await dura(d, true), greaterThan(await dura(d, false) + 2500), reason: '$d');
    }
  });
}
