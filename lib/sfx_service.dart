// Sonido y vibración, traídos de Draft to Glory.
//
// Los efectos son WAV sintetizados (ver tool/sfx/build_sfx.py) y se reproducen
// desde una pequeña piscina de reproductores, para que dos seguidos (el golpe y
// la grada, por ejemplo) no se pisen.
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
  tap('tap', 0.5),
  select('select', 0.5),
  confirm('confirm', 0.7),
  success('success', 0.8),
  error('error', 0.6),
  notify('notify', 0.7),
  whoosh('whoosh', 0.3),
  coin('coin', 0.7),
  levelUp('levelup', 0.8),
  tick('tick', 0.4),
  bell('bell', 0.85),
  bellEnd('bell_end', 0.8),
  punch('punch', 0.75),
  impact('impact', 0.9),
  crowd('crowd', 0.75),
  boo('boo', 0.6);

  final String file;
  final double gain;
  const Sfx(this.file, this.gain);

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

  static const _tamanoPiscina = 4;

  final List<AudioPlayer> _piscina = [];
  int _siguiente = 0;
  final Map<Sfx, DateTime> _ultimo = {};

  static bool get _bajoTest => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  AudioPlayer _reproductor() {
    if (_piscina.length < _tamanoPiscina) {
      final p = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
      _piscina.add(p);
      return p;
    }
    final p = _piscina[_siguiente];
    _siguiente = (_siguiente + 1) % _tamanoPiscina;
    return p;
  }

  void play(Sfx s, {double volumen = 1.0}) {
    if (!AppPrefs.sonido || _bajoTest) return;
    final ahora = DateTime.now();
    if (!sfxPermitido(ultimo: _ultimo[s], ahora: ahora)) return;
    _ultimo[s] = ahora;
    unawaited(_seguro(s, volumen));
  }

  Future<void> _seguro(Sfx s, double volumen) async {
    try {
      final p = _reproductor();
      await p.stop();
      await p.setVolume((s.gain * volumen).clamp(0.0, 1.0));
      await p.play(AssetSource(s.asset));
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
