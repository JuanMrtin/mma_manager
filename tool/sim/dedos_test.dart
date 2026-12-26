// Medida, no test: un jugador que toca todo lo que se puede tocar en las
// pantallas de verdad, desde carreras ya avanzadas. Apunta lo que revienta, lo
// que se sale de la pantalla y lo que pone una cosa de otro deporte.
// COMIENZO, SEMILLA, CUANTAS, TOQUES, MINUTOS y SALIDA por variables de entorno.
// ignore_for_file: avoid_print
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/voz_de_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'vidas_test.dart' show Vida, crear, kRaro, kJaula, clave;

final Map<String, (int, String)> hallazgos = {};

void main() {
  final e = Platform.environment;
  final List<String> comienzos = (e['COMIENZO'] ?? 'mma').split(',');
  final int semilla = int.parse(e['SEMILLA'] ?? '1'), cuantas = int.parse(e['CUANTAS'] ?? '1');
  final int toques = int.parse(e['TOQUES'] ?? '500'), minutos = int.parse(e['MINUTOS'] ?? '20');
  final File salida = File(e['SALIDA'] ?? 'build/dedos.txt');
  final List<String> resumen = [];
  final reloj = Stopwatch()..start();

  void volcar() {
    final l = hallazgos.entries.toList()..sort((a, b) => b.value.$1.compareTo(a.value.$1));
    salida
      ..createSync(recursive: true)
      ..writeAsStringSync('${resumen.join('\n')}\n\n${[for (final x in l) '!! x${x.value.$1} ${x.key}\n     ${x.value.$2}'].join('\n')}\n');
  }

  void apunta(String k, String ej) {
    hallazgos[k] = ((hallazgos[k]?.$1 ?? 0) + 1, hallazgos[k]?.$2 ?? ej);
  }

  // Con las letras de prueba, anchísimas, casi todo «desborda».
  setUpAll(() async {
    for (final (familia, archivos) in const [
      ('Oswald', ['Oswald-Regular', 'Oswald-Medium', 'Oswald-SemiBold', 'Oswald-Bold']),
      ('Roboto', ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold', 'Roboto-Black']),
      ('GameIcons', ['GameIcons']),
    ]) {
      final loader = FontLoader(familia);
      for (final a in archivos) {
        final String ext = familia == 'GameIcons' ? 'otf' : 'ttf';
        loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$a.$ext').readAsBytesSync())));
      }
      await loader.load();
    }
  });

  for (int s = semilla; s < semilla + cuantas; s++) {
    for (final c in comienzos) {
      testWidgets('dedos $c $s', (t) async {
        if (reloj.elapsed.inMinutes >= minutos) return;
        final r = Random(s * 31 + c.hashCode % 991);
        sembrarAzar(s * 101 + c.hashCode % 977);
        SharedPreferences.setMockInitialValues({});
        AppPrefs.tutorialVisto = true;
        t.view
          ..physicalSize = Size(r.nextBool() ? 360 : 411, r.nextBool() ? 740 : 880)
          ..devicePixelRatio = 1;
        addTearDown(t.view.reset);

        final List<String> camino = [];
        final List<String> nuevos = [];
        String donde() => camino.length <= 8 ? camino.join(' > ') : camino.sublist(camino.length - 8).join(' > ');

        late Vida v;
        await t.runAsync(() async {
          v = Vida(crear(c, s), c, s);
          await v.jugar(r.nextInt(6));
        });

        final original = FlutterError.onError;
        FlutterError.onError = (d) {
          final String x = d.exceptionAsString();
          if (x.contains('MissingPluginException')) return;
          final String pila = '${d.stack}'.split('\n').where((l) => l.contains('package:mma_manager')).take(5).join('\n');
          final String widget = d.informationCollector?.call().map((n) => n.toString()).join(' ') ?? '';
          final m = RegExp(r'mma_manager[^\s:]*\.dart:\d+').firstMatch('$pila $widget ${d.context}');
          final String clase = 'ERROR ${x.split('\n').first.replaceAll(RegExp(r'\d+(\.\d+)?'), '#')} @${m?[0] ?? ''}';
          if (!hallazgos.containsKey(clase)) nuevos.add(clase);
          apunta(clase,
              '[$c $s] $x\n$pila\n${widget.length > 3000 ? widget.substring(0, 3000) : widget}\n     camino: ${donde()}');
        };

        Future<void> espera([int n = 6, int ms = 120]) async {
          for (int i = 0; i < n; i++) {
            await t.pump(Duration(milliseconds: ms));
          }
        }

        String texto(Element el) {
          final b = StringBuffer();
          void baja(Element x) {
            if (b.length > 40) return;
            final w = x.widget;
            if (w is RichText && w.text.style?.fontFamily != 'MaterialIcons') b.write('${w.text.toPlainText()} ');
            x.visitChildren(baja);
          }

          baja(el);
          final s = b.toString().trim().replaceAll('\n', ' ');
          return s.length > 40 ? s.substring(0, 40) : s;
        }

        void leer() {
          final m = v.m;
          if (nuevos.isNotEmpty) {
            final String pantalla = [
              for (final w in t.widgetList<RichText>(find.byType(RichText)))
                if (w.text.style?.fontFamily != 'MaterialIcons') w.text.toPlainText().replaceAll('\n', ' ')
            ].join(' | ');
            for (final k in nuevos) {
              final (int n, String ej) = hallazgos[k]!;
              hallazgos[k] = (n, '$ej\n     en pantalla: ${pantalla.length > 700 ? pantalla.substring(pantalla.length - 700) : pantalla}');
            }
            nuevos.clear();
          }
          final d = m.deportePrincipal;
          final String yo = m.currentFighter.name;
          for (final w in t.widgetList<RichText>(find.byType(RichText))) {
            if (w.text.style?.fontFamily == 'MaterialIcons') continue;
            final String s = w.text.toPlainText().replaceAll('\n', ' / ').trim();
            if (s.length < 2) continue;
            final x = kRaro.firstMatch(s);
            if (x != null) {
              final k = clave(s, yo);
              apunta('raro en pantalla: «${x[0]}» ${k.substring(0, min(90, k.length))}', '[$c $s] $s\n     camino: ${donde()}');
            }
            if (d != null && !m.entrenando && !m.isRetired) {
              String limpio = s;
              for (final a in kSubSkillNames.values) {
                limpio = limpio.replaceAll(a, '');
              }
              final a = ajenaA(d, limpio);
              final j = kJaula.firstMatch(s);
              if (a != null || j != null) {
                final k = clave(s, yo);
                apunta('en pantalla viviendo de ${d.name}: «${a ?? j![0]}» ${k.substring(0, min(80, k.length))}', '[$c $s] $s\n     camino: ${donde()}');
              }
            }
          }
        }

        Widget casa() {
          final m = v.m;
          final bool negocio = m.isRetired && !m.entrenando && (m.segundaVida?.agencia?.activa == true || m.segundaVida?.promotora?.activa == true || m.segundaVida?.mesa?.activa == true);
          return MaterialApp(
              key: UniqueKey(),
              theme: AppTheme.theme,
              home: negocio ? DespuesScreen(manager: m) : HomeScreen(manager: m));
        }

        try {
          int hechos = 0, vueltas = 0;
          while (hechos < toques && reloj.elapsed.inMinutes < minutos) {
            // Cada tanto se juega un trecho sin pantalla y se vuelve a abrir.
            if (vueltas > 0) {
              await t.pumpWidget(const SizedBox());
              await espera(3, 1000);
              await t.runAsync(() async {
                final int n = 10 + r.nextInt(70);
                for (int i = 0; i < n; i++) {
                  await v.paso();
                  v.revisar();
                }
              });
              camino.add('(avanza)');
            }
            vueltas++;
            final m = v.m;
            // Con una pelea para hoy, a veces se cierra la app a mitad: la
            // resuelve el mismo código que cierra cualquier pelea.
            if (!m.isRetired && m.scheduledFight != null && m.weeksUntilFight() <= 0 && r.nextInt(3) > 0) {
              await SaveGame.save(m);
              await SaveGame.marcarPelea(true);
              camino.add('(pelea interrumpida)');
            }
            await t.pumpWidget(casa());
            await espera(12);
            leer();
            int quieto = 0;
            for (int i = 0; i < 90 && hechos < toques; i++) {
              final tocables = find.byWidgetPredicate((w) => w is GestureDetector && w.onTap != null).hitTestable();
              final int n = tocables.evaluate().length;
              final int que = r.nextInt(100);
              if (n == 0 || que < 6) {
                final nav = find.byType(Navigator);
                if (nav.evaluate().isNotEmpty) {
                  final st = t.state<NavigatorState>(nav.first);
                  if (st.canPop()) {
                    st.pop();
                    camino.add('atrás');
                  } else {
                    quieto++;
                  }
                }
                if (quieto > 8) break;
              } else if (que < 22) {
                final sc = find.byType(Scrollable).hitTestable();
                if (sc.evaluate().isNotEmpty) {
                  final int k = r.nextInt(sc.evaluate().length);
                  await t.drag(sc.at(k), Offset(r.nextInt(5) == 0 ? -300 : 0, r.nextBool() ? -500 : 380), warnIfMissed: false);
                  camino.add('arrastra');
                }
              } else {
                final int k = r.nextInt(n);
                final String rotulo = texto(tocables.evaluate().elementAt(k));
                // Lo que borra la partida o sale a la calle no se toca.
                if (!RegExp(r'BORRAR|Borrar|BORRA|SALIR AL MENÚ|Salir al menú|MENÚ PRINCIPAL|Compartir|COMPARTIR|Política|Privacidad').hasMatch(rotulo)) {
                  camino.add(rotulo.isEmpty ? '·' : '«$rotulo»');
                  await t.tap(tocables.at(k), warnIfMissed: false);
                  hechos++;
                }
              }
              await espera();
              leer();
            }
          }
          resumen.add('== $c $s: $hechos toques, ${v.m.year}, vive de ${v.m.deportePrincipal?.name ?? 'jaula'}');
        } catch (x, st) {
          apunta('ROTO ${'$x'.split('\n').first}', '[$c $s] $x\n${'$st'.split('\n').where((l) => l.contains('mma_manager')).take(8).join('\n')}\n     camino: ${donde()}');
        } finally {
          await t.pumpWidget(const SizedBox());
          await espera(5, 2000);
          FlutterError.onError = original;
          volcar();
        }
        t.takeException();
      }, timeout: const Timeout(Duration(minutes: 12)));
    }
  }
}
