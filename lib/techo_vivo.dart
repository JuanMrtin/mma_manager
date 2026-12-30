// Tu techo no está escrito: tarda en verse (hacen falta peleas y trabajo) y se
// mueve con cómo te estrenas, con las grandes noches y con cómo entrenas cada
// año. Sin interfaz (test/techo_vivo_test.dart).
import 'dart:math';

import 'carrera_deportes.dart' show Salio;
import 'consecuencias.dart';
import 'fighter.dart';
import 'manager.dart';
import 'tu_gente.dart';

/// Peleas (de cualquier deporte, amateur incluido) y sesiones que hacen falta
/// para saber hasta dónde puedes llegar.
const int kPeleasParaElTecho = 8, kSesionesParaElTecho = 80;

/// Lo que más puede mover el techo cómo te estrenas.
const int kTopeDeLaFormacion = 4;

extension TechoVivo on Manager {
  int get peleasParaTuTecho {
    final f = currentFighter;
    int deOtros = 0;
    for (final d in (losDeportes.fichas[idDe(f)] ?? const {}).values) {
      deOtros += d.combates.length;
    }
    final int deLaJaula = max(f.history.length, f.wins + f.losses + f.draws);
    return amateurHistory.length + deLaJaula + deOtros;
  }

  bool get techoConocido => consecuencias.formacion != null;

  /// Antes de saberlo, entre qué y qué se cree que está (null: ni eso).
  (int, int)? get techoEnRango {
    if (techoConocido || trainingSessions < 20) return null;
    final double p = (min(1.0, peleasParaTuTecho / kPeleasParaElTecho) + min(1.0, trainingSessions / kSesionesParaElTecho)) / 2;
    final int margen = (8 * (1 - p)).round() + 2;
    // El de verdad no está siempre en medio: cada uno, con su desvío.
    final int desvio = (idDe(currentFighter) * 7 + 3) % (margen + 1) - margen ~/ 2;
    final int centro = currentFighter.potentialCap + desvio;
    return ((centro - margen).clamp(50, 99), (centro + margen).clamp(50, 99));
  }

  /// Al juntar peleas y trabajo, el techo se forma: cómo te ha ido lo sube o lo
  /// baja, y desde entonces se conoce.
  void formarElTecho() {
    final c = consecuencias;
    if (!peleasTu || c.formacion != null) return;
    if (peleasParaTuTecho < kPeleasParaElTecho || trainingSessions < kSesionesParaElTecho) return;
    final f = currentFighter;
    double nota = 0;
    int n = 0;
    void cuenta(bool? gano, bool antes) {
      n++;
      if (gano == null) return;
      nota += (gano ? 1 : -1) * (antes ? 1.5 : 1.0);
    }

    for (final r in [...amateurHistory, ...f.history]) {
      if (r.result == 'NC') continue;
      final bool antes = isKoMethod(r.method) || r.method.toUpperCase().contains('SUB');
      cuenta(r.result == 'W' ? true : (r.result == 'L' ? false : null), antes);
    }
    for (final d in (losDeportes.fichas[idDe(f)] ?? const {}).values) {
      for (final x in d.combates) {
        if (x.salio != Salio.nulo) cuenta(x.salio == Salio.gana ? true : (x.salio == Salio.pierde ? false : null), false);
      }
    }
    final int delta = ((n == 0 ? 0 : (nota / n * 3).round()) + (f.discipline >= 75 ? 1 : (f.discipline < 45 ? -1 : 0)) - (c.alLimite >= 20 ? 1 : 0))
        .clamp(-kTopeDeLaFormacion, kTopeDeLaFormacion);
    final int nuevo = (f.potentialCap + delta).clamp(min(f.potentialCap, max(55, f.mediaGeneral)), max(f.potentialCap, 97));
    c.formacion = nuevo - f.potentialCap;
    f.potentialCap = nuevo;
    alBuzon(
        'Tu cuerpo técnico',
        c.formacion! > 0
            ? 'Ya sabemos hasta dónde puedes llegar, y es más de lo que parecía al principio. Tus primeras peleas lo han dicho.'
            : (c.formacion! < 0
                ? 'Ya sabemos hasta dónde puedes llegar. Tus primeras peleas han sido duras y se nota: toca trabajar el doble.'
                : 'Ya sabemos hasta dónde puedes llegar. Está en tu ficha, en el centro de desarrollo.'),
        importante: true);
  }

  /// Una noche grande sube el techo; una muy mala lo baja.
  void granNoche({required bool gano, required bool titulo, required int rivalMedia, required int tuMedia, required String metodo, required int asalto, required bool tresSeguidas}) {
    if (!peleasTu) return;
    final f = currentFighter;
    final bool joven = f.age <= 34;
    int n = 0;
    String porque = '';
    if (gano && titulo && joven) {
      (n, porque) = (1, 'La noche del cinturón te enseñó que puedes con más');
    } else if (gano && rivalMedia >= tuMedia + 4 && joven) {
      (n, porque) = (1, 'Ganaste a alguien que era mejor que tú');
    } else if (!gano && isKoMethod(metodo) && asalto == 1 && f.age >= 30) {
      (n, porque) = (-1, 'Un nocaut así deja algo dentro');
    } else if (!gano && tresSeguidas) {
      (n, porque) = (-1, 'Tres derrotas seguidas pesan');
    }
    if (n != 0 && moverTecho(n, porque).isNotEmpty) consecuencias.ultimaGranNoche = currentAbsWeek;
  }

  /// Una actuación de las que se recuerdan también te hace crecer.
  void actuacionDeEpoca(double nota) {
    if (!peleasTu || nota < 9.5 || currentFighter.age > 34 || consecuencias.ultimaGranNoche == currentAbsWeek) return;
    if (moverTecho(1, 'Una actuación de época').isNotEmpty) consecuencias.ultimaGranNoche = currentAbsWeek;
  }

  /// Cada mes: si ya toca, el techo se forma; y cada año, cómo has trabajado.
  void mesDelTecho() {
    formarElTecho();
    final c = consecuencias;
    if (c.repaso == 0) {
      c
        ..repaso = mesDeHoy
        ..sesionesEnElRepaso = trainingSessions;
      return;
    }
    if (mesDeHoy - c.repaso < 12) return;
    final int hechas = trainingSessions - c.sesionesEnElRepaso;
    final int edad = currentFighter.age;
    if (c.alLimite >= 25) {
      moverTecho(-1, 'Un año entrenando reventado pasa factura');
    } else if (hechas >= 70 && edad <= 30) {
      moverTecho(1, 'Un año entero de trabajo serio');
    } else if (hechas <= 20 && edad <= 34) {
      moverTecho(-1, 'Un año casi sin pisar el gimnasio');
    }
    c
      ..repaso = mesDeHoy
      ..sesionesEnElRepaso = trainingSessions
      ..alLimite = 0;
  }
}
