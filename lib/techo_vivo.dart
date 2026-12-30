// Tu techo no está escrito ni se sortea: sale de tus primeras peleas, de lo que
// entrenas y de cómo te cuidas (`cuentasDelTecho`), y después se mueve con las
// grandes noches y con cada año de trabajo. Sin interfaz
// (test/techo_vivo_test.dart).
import 'dart:math';

import 'carrera_deportes.dart' show Salio;
import 'consecuencias.dart';
import 'fighter.dart';
import 'huevos.dart';
import 'manager.dart';
import 'tu_gente.dart';

/// Peleas (de cualquier deporte, amateur incluido) y sesiones que hacen falta
/// para saber hasta dónde puedes llegar.
const int kPeleasParaElTecho = 8, kSesionesParaElTecho = 80;

/// De dónde parte la cuenta del techo, y entre qué y qué sale.
const int kTechoBase = 73, kTechoMinimo = 70, kTechoMaximo = 96;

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

  /// Lo que está contando para tu techo, cada cosa con sus puntos. Nada de
  /// azar: con lo mismo sale lo mismo.
  List<(String, int)> get cuentasDelTecho {
    final f = currentFighter;
    final c = consecuencias;

    // Cómo te ha ido: ganar o perder antes del límite pesa más.
    double nota = 0;
    int n = 0, cinturones = 0;
    void cuenta(bool? gano, bool antes) {
      n++;
      if (gano == null) return;
      nota += (gano ? 1 : -1) * (antes ? 1.5 : 1.0);
    }

    for (final r in [...amateurHistory, ...f.history]) {
      if (r.result == 'NC') continue;
      final bool antes = isKoMethod(r.method) || r.method.toUpperCase().contains('SUB');
      cuenta(r.result == 'W' ? true : (r.result == 'L' ? false : null), antes);
      if (r.porTitulo && r.result == 'W') cinturones++;
    }
    for (final d in (losDeportes.fichas[idDe(f)] ?? const {}).values) {
      for (final x in d.combates) {
        if (x.salio != Salio.nulo) cuenta(x.salio == Salio.gana ? true : (x.salio == Salio.pierde ? false : null), false);
      }
    }
    // Quien llega con récord pero sin sus peleas apuntadas, por el récord.
    if (n == 0 && f.wins + f.losses > 0) {
      nota = 1.2 * (f.wins - f.losses);
      n = f.wins + f.losses + f.draws;
    }

    // Lo que te queda por crecer depende de cuándo llegas.
    final int edad = f.age <= 21 ? 4 : f.age <= 23 ? 3 : f.age <= 25 ? 2 : f.age <= 27 ? 0 : f.age <= 30 ? -2 : -4;

    // Cuánto entrenas entre pelea y pelea.
    final double porPelea = trainingSessions / max(1, peleasParaTuTecho);
    final int trabajo = porPelea >= 35 ? 2 : porPelea >= 22 ? 1 : porPelea < 8 ? -3 : porPelea < 14 ? -1 : 0;

    final int disciplina = f.discipline >= 90 ? 3 : f.discipline >= 80 ? 2 : f.discipline >= 70 ? 1 : f.discipline < 50 ? -3 : f.discipline < 60 ? -1 : 0;

    final int sala = playerGym != null ? 3 : (currentGym?.qualityMultiplier ?? 1);
    final int gimnasio = sala >= 3 ? 2 : sala == 2 ? 1 : -1;

    // Ganar el torneo amateur sin perder, y los cinturones que caigan.
    final torneo = amateurHistory.take(3).toList();
    final bool campeonAmateur = torneo.length == 3 && torneo.every((r) => r.result == 'W');

    // Un juego sin agujeros llega más lejos que una sola arma.
    final l = [f.striking, f.grappling, f.submissions, f.takedownDefense];
    final int hueco = l.reduce(max) - l.reduce(min);
    final int completo = hueco <= 8 ? 2 : hueco <= 14 ? 1 : hueco >= 25 ? -1 : 0;

    final int reventado = c.castigo + c.alLimite;
    final int cuerpo = -(reventado >= 20 ? 3 : reventado >= 8 ? 1 : 0) - min(3, f.chronicInjuries.length);

    final int nivel = f.mediaGeneral >= 78 ? 2 : f.mediaGeneral >= 72 ? 1 : f.mediaGeneral < 60 ? -2 : f.mediaGeneral < 66 ? -1 : 0;

    return [
      ('Tus primeras peleas', n == 0 ? 0 : (nota / n * 5).round().clamp(-8, 8)),
      ('Torneos y cinturones', min(2, (campeonAmateur ? 1 : 0) + cinturones)),
      ('La edad a la que llegas', edad),
      ('Lo que entrenas', trabajo),
      ('Tu disciplina', disciplina),
      ('Tu gimnasio', gimnasio),
      ('Un juego completo', completo),
      ('Cómo te cuidas', cuerpo),
      ('Tu nivel ahora', nivel),
    ];
  }

  /// El techo que sale hoy de esas cuentas.
  int get techoPorMeritos => (kTechoBase + cuentasDelTecho.fold<int>(0, (a, x) => a + x.$2)).clamp(kTechoMinimo, kTechoMaximo);

  /// Con qué techo empezó la carrera. En las partidas de antes, que lo tenían
  /// sorteado, lo que han movido tus decisiones es lo único que se respeta.
  int get _salidaDelTecho =>
      consecuencias.salida ?? currentFighter.potentialCap - consecuencias.techo.fold<int>(0, (a, t) => a + t.cuanto);

  /// El techo que quedaría si se supiera hoy: el de tus méritos más lo que
  /// hayan movido las noches y las decisiones por el camino.
  int get _techoDeHoy {
    final f = currentFighter;
    final int suelo = min(97, max(55, f.mediaGeneral + 2));
    return (techoPorMeritos + f.potentialCap - _salidaDelTecho).clamp(suelo, 97);
  }

  /// Antes de saberlo, entre qué y qué apunta (null: ni eso).
  (int, int)? get techoEnRango {
    if (techoConocido || trainingSessions < 20) return null;
    final double p = (min(1.0, peleasParaTuTecho / kPeleasParaElTecho) + min(1.0, trainingSessions / kSesionesParaElTecho)) / 2;
    final int margen = (6 * (1 - p)).round() + 2;
    final int centro = _techoDeHoy;
    return ((centro - margen).clamp(50, 99), (centro + margen).clamp(50, 99));
  }

  /// Al juntar peleas y trabajo, el techo se calcula, y con él tu talento y el
  /// cuerpo que te has hecho. Desde entonces se conoce.
  void formarElTecho() {
    final c = consecuencias;
    if (!peleasTu || c.formacion != null) return;
    if (peleasParaTuTecho < kPeleasParaElTecho || trainingSessions < kSesionesParaElTecho) return;
    final f = currentFighter;
    final int meritos = techoPorMeritos;
    final int salida = _salidaDelTecho;
    final int nuevo = _techoDeHoy;
    c
      ..formacion = nuevo - salida
      ..salida = salida;
    f.potentialCap = nuevo;
    final int talento = (kTalentoDeSalida + (meritos - kTechoDePartida) * 2).clamp(25, 95);
    f.talent = apodoEspecial(f.nickname) == Apodo.theGreat ? max(f.talent, talento) : talento;
    // El cuerpo: quien no se revienta aguanta más años.
    final int reventado = c.castigo + c.alLimite;
    final int cuidado = reventado == 0 && f.chronicInjuries.isEmpty ? 10 : (reventado >= 20 ? -12 : 0);
    f.injuryProneness = (f.injuryProneness + cuidado).clamp(45, 85);
    alBuzon(
        'Tu cuerpo técnico',
        nuevo >= 87
            ? 'Ya sabemos hasta dónde puedes llegar, y es muy arriba. Te lo has ganado con tus primeras peleas y con el trabajo.'
            : (nuevo < 81
                ? 'Ya sabemos hasta dónde puedes llegar. Con lo hecho hasta ahora se queda corto: toca trabajar el doble.'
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
      ..castigo += c.alLimite
      ..alLimite = 0;
  }
}
