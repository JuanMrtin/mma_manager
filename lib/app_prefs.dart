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

  /// Avisa a la raíz de la app para que aplique el cambio de animaciones.
  static final ValueNotifier<int> cambios = ValueNotifier(0);

  static bool sonido = true;
  static bool vibracion = true;
  static bool animaciones = true;

  static Future<void> cargar() async {
    try {
      final p = await SharedPreferences.getInstance();
      sonido = p.getBool(_kSonido) ?? true;
      vibracion = p.getBool(_kVibracion) ?? true;
      animaciones = p.getBool(_kAnimaciones) ?? true;
    } catch (_) {
      // Sin preferencias se juega con los valores por defecto.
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

  static Future<void> setAnimaciones(bool v) async {
    animaciones = v;
    cambios.value++;
    await _guardar(_kAnimaciones, v);
  }
}
