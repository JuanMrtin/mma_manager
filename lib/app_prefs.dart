// Preferencias del jugador que se aplican en toda la app.
//
// Ajustes tenía cuatro interruptores (Vibración, Animaciones, Mostrar consejos y
// Guardado automático) que solo cambiaban un booleano de la propia pantalla: no
// los leía nadie y se perdían al salir. Ahora los que siguen en Ajustes hacen de
// verdad lo que dicen y se guardan. Los otros dos se han quitado: no había
// consejos que mostrar, y apagar el guardado solo servía para perder partidas.
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs._();

  static const _kSonido = 'mma_pref_sonido';
  static const _kVibracion = 'mma_pref_vibracion';
  static const _kAnimaciones = 'mma_pref_animaciones';
  static const _kCinematicas = 'mma_pref_cinematicas';
  static const _kVestuario = 'mma_pref_vestuario';
  static const _kPeleas3d = 'mma_pref_peleas_3d';
  static const _kPelea2d = 'mma_pref_pelea_2d';
  static const _kSoloTexto = 'mma_pref_solo_texto';
  static const _kModoEntrenador = 'mma_modo_entrenador';
  static const _kTutorial = 'mma_tutorial_visto';
  static const _kPase = 'mma_tutorial_pase_';
  static const _kTutorialPorPartes = 'mma_tutorial_por_partes';

  /// Avisa a la raíz de la app para que aplique el cambio de animaciones.
  static final ValueNotifier<int> cambios = ValueNotifier(0);

  static bool sonido = true;
  static bool vibracion = true;
  static bool animaciones = true;

  /// Las escenas de los momentos grandes (widgets/cinematica_ui.dart).
  static bool cinematicas = true;

  /// Cómo vienen de serie. Las pruebas las apagan: taparían el juego.
  static bool cinematicasDeSalida = true;

  /// Pasar por el vestuario antes de cada pelea (lib/vestuario.dart).
  static bool vestuario = true;

  /// Cómo se ven las peleas: de salida, la pelea entera en 2D (lib/dibujo_2d);
  /// con `false`, el texto y los mejores momentos en vídeo, y con [soloTexto]
  /// además sin vídeos ni dibujos.
  static bool peleaEn2D = true;
  static bool soloTexto = false;

  /// Lo que vale mientras no se elija. Los tests lo apagan
  /// (test/flutter_test_config.dart).
  static bool enteraDeSalida = true;

  /// Los momentos en 3D están aparcados hasta una actualización futura (petición
  /// del dueño, 23-12-2026): el juego sale solo con el dibujo, sin la opción de
  /// Ajustes y sin sus 70 MB de imágenes. Para volver a probarlos: descomentar
  /// `assets/sprites3d/` en pubspec.yaml y compilar con
  /// `--dart-define=PELEAS_3D=true`.
  static const bool hay3d = bool.fromEnvironment('PELEAS_3D');

  /// Con [hay3d], los momentos de la pelea con los luchadores renderizados en
  /// 3D (lib/widgets/resumen_3d.dart); si no, el dibujo de siempre.
  static bool peleas3d = true;

  /// El modo entrenador como carrera libre: se desbloquea la primera vez que
  /// alguien se hace entrenador al acabar su carrera. Vale para todas las
  /// partidas, no solo para la que lo desbloqueó.
  static bool modoEntrenador = false;

  /// El tutorial guiado (lib/tutorial.dart) sale solo una vez, no una por
  /// carrera; y cada cosa que explica en vivo, la primera vez que aparece.
  static bool tutorialVisto = false;
  static final Set<String> _pasesVistos = {};

  static const List<String> _pasesDelDeAntes = [
    'tuFicha', 'tuFicha.establo', 'gimnasio', 'ranking', 'movil', 'ofertaPelea', 'sinContrato', 'suspendido', 'negociar',
  ];

  static bool paseVisto(String pase) => _pasesVistos.contains(pase);

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      sonido = p.getBool(_kSonido) ?? true;
      vibracion = p.getBool(_kVibracion) ?? true;
      animaciones = p.getBool(_kAnimaciones) ?? true;
      cinematicas = p.getBool(_kCinematicas) ?? cinematicasDeSalida;
      vestuario = p.getBool(_kVestuario) ?? true;
      peleaEn2D = p.getBool(_kPelea2d) ?? enteraDeSalida;
      soloTexto = p.getBool(_kSoloTexto) ?? false;
      peleas3d = p.getBool(_kPeleas3d) ?? true;
      modoEntrenador = p.getBool(_kModoEntrenador) ?? false;
      tutorialVisto = p.getBool(_kTutorial) ?? false;
      _pasesVistos
        ..clear()
        ..addAll([
          for (final k in p.getKeys())
            if (k.startsWith(_kPase) && p.getBool(k) == true) k.substring(_kPase.length),
        ]);
      // Quien vio el tutorial de antes, que iba todo seguido, ya conoce las
      // pestañas, el móvil y lo de siempre: no se le vuelve a explicar.
      if (tutorialVisto && !(p.getBool(_kTutorialPorPartes) ?? false)) {
        for (final pase in _pasesDelDeAntes) {
          await setPaseVisto(pase, true);
        }
        await p.setBool(_kTutorialPorPartes, true);
      }
    } catch (_) {
      // Sin preferencias se juega con los valores por defecto; y si no se puede
      // saber si el tutorial ya se vio, mejor no molestar con él.
      tutorialVisto = true;
    }
  }

  static Future<void> _guardar(String clave, bool valor) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setBool(clave, valor);
    } catch (_) {
      // Vale para esta sesión aunque no se haya podido guardar.
    }
  }

  static Future<void> setSonido(bool v) async {
    sonido = v;
    await _guardar(_kSonido, v);
  }

  static Future<void> setVibracion(bool v) async {
    vibracion = v;
    await _guardar(_kVibracion, v);
  }

  /// Desbloquea el modo entrenador. Devuelve true si se acaba de desbloquear
  /// (la primera vez), para enseñar el logro una sola vez.
  static Future<bool> desbloquearModoEntrenador() async {
    if (modoEntrenador) return false;
    modoEntrenador = true;
    await _guardar(_kModoEntrenador, true);
    return true;
  }

  static Future<void> setTutorialVisto(bool v) async {
    tutorialVisto = v;
    await _guardar(_kTutorial, v);
    await _guardar(_kTutorialPorPartes, true);
  }

  static Future<void> setPaseVisto(String pase, bool v) async {
    v ? _pasesVistos.add(pase) : _pasesVistos.remove(pase);
    await _guardar('$_kPase$pase', v);
  }

  /// Borrar la partida es empezar de cero: el tutorial vuelve a ofrecerse.
  static Future<void> olvidarTutorial() async {
    await setTutorialVisto(false);
    for (final pase in _pasesVistos.toList()) {
      await setPaseVisto(pase, false);
    }
  }

  static Future<void> setVestuario(bool v) async {
    vestuario = v;
    await _guardar(_kVestuario, v);
  }

  static Future<void> setPeleaEn2D(bool v) async {
    peleaEn2D = v;
    await _guardar(_kPelea2d, v);
  }

  static Future<void> setSoloTexto(bool v) async {
    soloTexto = v;
    await _guardar(_kSoloTexto, v);
  }

  static Future<void> setPeleas3d(bool v) async {
    peleas3d = v;
    await _guardar(_kPeleas3d, v);
  }

  static Future<void> setCinematicas(bool v) async {
    cinematicas = v;
    await _guardar(_kCinematicas, v);
  }

  static Future<void> setAnimaciones(bool v) async {
    animaciones = v;
    cambios.value++;
    await _guardar(_kAnimaciones, v);
  }
}
