// Configuración común de todos los tests.
//
// La base se publica con los nombres retocados y los reales van aparte, en el
// paquete de la comunidad (paquetes/nombres_reales.json). Los tests se
// escribieron con los nombres reales ("el campeón del ligero es Ilia
// Topuria"), así que corren con ese paquete puesto, como lo tendría un
// jugador que lo ha instalado. Solo los peleadores: las promotoras siguen con
// los nombres del juego, que es con los que se escribieron los tests.
//
// Lo que se publica sin paquete se prueba aparte, en
// test/nombres_y_paquetes_test.dart, quitando la capa.
import 'dart:async';
import 'dart:io';

import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/main.dart' show FightScreen;
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/paquetes.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  ponerPaqueteDeNombresReales();
  // Los vídeos de los momentos de la pelea tapan el botón del minuto: los
  // tests que juegan una pelea desde el gimnasio no los ven. El suyo los
  // enciende (test/momentos_en_video_test.dart).
  FightScreen.videosDeMomentos = false;
  // Y las líneas de cada minuto salen todas a la vez: el suyo, en
  // test/fight_screen_test.dart, las ve salir una a una.
  FightScreen.sucesoASuceso = false;
  // «Avanzar» juega un solo minuto: así cada prueba sabe cuál va. La pelea
  // que corre sola se prueba en test/mandos_de_pelea_test.dart.
  FightScreen.correSola = false;
  // El vestuario va delante de cada pelea: el suyo lo enciende
  // (test/vestuario_test.dart).
  AppPrefs.vestuario = false;
  // Las escenas de los momentos grandes taparían el juego: la suya, en
  // test/cinematicas_test.dart.
  AppPrefs.cinematicasDeSalida = false;
  AppPrefs.cinematicas = false;
  // Las pruebas juegan las peleas por texto, que no esperan a ningún dibujo:
  // la pelea entera en 2D, que es la de salida, va en test/pelea_en_2d_test.dart.
  AppPrefs.enteraDeSalida = false;
  AppPrefs.peleaEn2D = false;
  await testMain();
}

/// Pone en la capa de nombres los peleadores del paquete de los nombres
/// reales. La usan también los tests que la quitan, para dejarla como estaba.
void ponerPaqueteDeNombresReales() {
  final f = File('paquetes/nombres_reales.json');
  if (!f.existsSync()) return;
  final r = Paquete.leer(f.readAsStringSync());
  if (!r.ok) throw StateError('El paquete de los nombres reales no se lee: ${r.errores}');
  final (capa, _) = fusionarPaquetes([r.paquete!]);
  NameOverrides.ponerCapa(CapaDeNombres(peleadores: capa.peleadores, apodos: capa.apodos));
}
