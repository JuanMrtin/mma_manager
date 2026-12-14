// Sonido y vibración, traídos de Draft to Glory.
//
// Los efectos son WAV sintetizados (ver tool/sfx/build_sfx.py). Cada uno tiene
// su reproductor de baja latencia con el sonido ya cargado, así que dos
// seguidos (el golpe y la grada, por ejemplo) no se pisan.
//
// REGLAS:
//  · El sonido NUNCA puede tumbar nada: cualquier fallo se traga y el efecto
//    simplemente no suena.
//  · Bajo `flutter test` no se toca el canal de plataforma.
//  · El jugador puede apagarlo en Ajustes.
//  · La vibración pasa siempre por `Haptics`: un solo interruptor y un mapa de
//    intensidades, para que no vayan subiendo a golpe de llamadas sueltas.
import 'dart:async';
import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'app_prefs.dart';

enum Sfx {
  // Los de la interfaz (tocar, avanzar, confirmar, avisos) no suenan: el
  // jugador los quitó porque quedaban mal. Siguen aquí para no tocar cada
  // llamada; solo suenan los efectos de la pelea y el ambiente.
  tap('tap', 0.5, interfaz: true),
  select('select', 0.5, interfaz: true),
  confirm('confirm', 0.7, interfaz: true),
  success('success', 0.8, interfaz: true),
  error('error', 0.6, interfaz: true),
  notify('notify', 0.7, interfaz: true),
  whoosh('whoosh', 0.3, interfaz: true),
  coin('coin', 0.7, interfaz: true),
  levelUp('levelup', 0.8, interfaz: true),
  tick('tick', 0.4),
  bell('bell', 0.85),
  bellEnd('bell_end', 0.8),
  punch('punch', 0.75),
  impact('impact', 0.9),
  crowd('crowd', 0.75),
  boo('boo', 0.6);

  final String file;
  final double gain;

  /// Sonido de botones y pantallas: callado.
  final bool interfaz;
  const Sfx(this.file, this.gain, {this.interfaz = false});

  String get asset => 'audio/$file.wav';
}

/// Antirrebote: evita que una ráfaga de toques ametralle el mismo sonido.
bool sfxPermitido(
        {required DateTime? ultimo,
        required DateTime ahora,
        Duration hueco = const Duration(milliseconds: 70)}) =>
    ultimo == null || ahora.difference(ultimo) >= hueco;

class SfxService {
  SfxService._();
  static final SfxService instance = SfxService._();

  /// Un reproductor por efecto, con su sonido ya cargado: al tocar solo hay
  /// que darle a "suena". Antes era una piscina de cuatro que cargaba el
  /// fichero en cada toque (y la primera vez lo copiaba a disco): el "clic"
  /// llegaba tarde respecto al dedo.
  final Map<Sfx, AudioPlayer> _reproductores = {};
  final Map<Sfx, Future<void>> _listos = {};
  final Map<Sfx, DateTime> _ultimo = {};

  static final AudioContext _contexto =
      AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();

  static bool get _bajoTest => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Deja todos los efectos cargados. Se llama después del primer fotograma:
  /// no frena el arranque, y el primer toque ya suena en el acto.
  Future<void> precalentar() async {
    if (_bajoTest) return;
    for (final Sfx s in Sfx.values) {
      if (s.interfaz) continue;
      try {
        await _preparar(s);
      } catch (_) {
        // Ese efecto se volverá a intentar al sonar.
      }
    }
  }

  Future<void> _preparar(Sfx s) {
    final Future<void>? hecho = _listos[s];
    if (hecho != null) return hecho;
    final Future<void> f = () async {
      // Sin seguimiento de la posición: un efecto no lo necesita, y el de
      // audioplayers pide un fotograma en cada vsync mientras cree que suena.
      // Si el aviso de "terminado" no llegaba, la app se quedaba pintando sin
      // parar (unos 55 fotogramas por segundo con la pantalla quieta) desde
      // el primer "tic" o "whoosh": batería, calor y tirones en todo lo demás.
      final AudioPlayer p = _reproductores[s] ??= AudioPlayer()..positionUpdater = null;
      // Que un clic no pida el foco del audio: con él, cada toque pausaba la
      // música que el jugador tuviera puesta (y era una llamada más al sistema).
      await p.setAudioContext(_contexto);
      await p.setReleaseMode(ReleaseMode.stop);
      // Baja latencia (SoundPool en Android): el modo de los efectos cortos.
      await p.setPlayerMode(PlayerMode.lowLatency);
      await p.setSource(AssetSource(s.asset));
    }();
    _listos[s] = f;
    // Si falla, que el siguiente intento vuelva a cargarlo.
    f.catchError((Object _) => _listos.remove(s));
    return f;
  }

  void play(Sfx s, {double volumen = 1.0}) {
    if (s.interfaz || !AppPrefs.sonido || _bajoTest) return;
    final ahora = DateTime.now();
    if (!sfxPermitido(ultimo: _ultimo[s], ahora: ahora)) return;
    _ultimo[s] = ahora;
    unawaited(_seguro(s, volumen));
  }

  Future<void> _seguro(Sfx s, double volumen) async {
    try {
      await _preparar(s);
      final AudioPlayer p = _reproductores[s]!;
      await p.stop();
      await p.setVolume((s.gain * volumen).clamp(0.0, 1.0));
      await p.resume();
    } catch (e) {
      if (kDebugMode) debugPrint('SfxService: no suena ${s.file}: $e');
    }
  }
}

/// Atajo corto para el resto de la app.
void sfx(Sfx s, {double volumen = 1.0}) =>
    SfxService.instance.play(s, volumen: volumen);

/// Vibración. Se nombra el suceso, nunca la intensidad.
class Haptics {
  Haptics._();

  static void _lanza(Future<void> Function() f) {
    if (!AppPrefs.vibracion) return;
    unawaited(f().catchError((_) {}));
  }

  /// Cambiar de pestaña, marcar una opción.
  static void seleccion() => _lanza(HapticFeedback.selectionClick);

  /// Acción confirmada: entrenar, firmar.
  static void confirma() => _lanza(HapticFeedback.lightImpact);

  /// Una victoria o un logro.
  static void exito() => _lanza(HapticFeedback.mediumImpact);

  /// Reservado para lo que marca una carrera: un KO, un cinturón.
  static void hito() => _lanza(HapticFeedback.heavyImpact);
}
