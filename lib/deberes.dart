// Los deberes tras la pelea: lo que la esquina vio que falló, convertido en
// trabajo para el gimnasio. Salen de cómo acabó y de las estadísticas
// oficiales (lib/estadisticas.dart): si te derribaron, defensa del derribo; si
// te alcanzaron demasiado, movimiento; si te cazaron en el suelo, defensa de
// sumisión...
//
// Mientras duran, entrenar esas habilidades rinde más; y hechas las sesiones
// que tocan, se nota en la cabeza. Una victoria limpia y antes del límite no
// deja deberes.
//
// Sin interfaz (test/deberes_test.dart).
import 'estadisticas.dart';
import 'fighter.dart';

/// Sesiones que hay que dedicarles para darlos por hechos.
const int kSesionesDeDeberes = 4;

/// Avances que duran antes de olvidarse.
const int kAvancesDeDeberes = 12;

/// Lo que rinde de más entrenar lo que toca.
const double kMejoraConDeberes = 1.35;

class Deberes {
  /// Qué hay que trabajar, en palabras.
  final String foco;

  /// Por qué: lo que se vio en la pelea.
  final String motivo;

  /// Las sub-habilidades que cuentan.
  final List<String> claves;

  /// Avances que quedan.
  int quedan;

  /// Sesiones hechas.
  int sesiones;

  Deberes({required this.foco, required this.motivo, required this.claves, this.quedan = kAvancesDeDeberes, this.sesiones = 0});

  bool get hechos => sesiones >= kSesionesDeDeberes;
  bool cuenta(String clave) => claves.contains(clave);

  Map<String, dynamic> toJson() => {'foco': foco, 'motivo': motivo, 'claves': claves, 'quedan': quedan, 'sesiones': sesiones};

  static Deberes? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final List<String> claves = [for (final c in (raw['claves'] as List? ?? const [])) '$c'];
    if (claves.isEmpty) return null;
    return Deberes(
      foco: raw['foco'] as String? ?? '',
      motivo: raw['motivo'] as String? ?? '',
      claves: claves,
      quedan: (raw['quedan'] as num?)?.toInt() ?? kAvancesDeDeberes,
      sesiones: (raw['sesiones'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Los deberes que deja una pelea, o null si no hay nada que corregir.
/// [resultado]: 'W', 'L', 'D' o 'NC'. [stats], las oficiales, si las hay.
Deberes? deberesTrasLaPelea({required String resultado, required String metodo, EstadisticasPelea? stats}) {
  if (resultado == 'NC') return null;
  final String mt = metodo.toUpperCase();
  final bool perdio = resultado == 'L';
  final bool gano = resultado == 'W';
  final bool final_ = isKoMethod(metodo) || mt.contains('SUB');

  if (perdio && mt.contains('SUB')) {
    return Deberes(
        foco: 'defensa de sumisión', motivo: 'Te cazaron en el suelo.', claves: [kDefSub, kGuardWork]);
  }
  if (perdio && isKoMethod(metodo)) {
    return Deberes(
        foco: 'defensa de pie', motivo: 'Te alcanzaron demasiado.', claves: [kMovimiento, kDefClinch]);
  }
  final s = stats;
  if (s != null) {
    if (s.derribosRival >= 2 && s.derribosRival > s.derribos) {
      return Deberes(
          foco: 'defensa del derribo',
          motivo: 'Te derribaron ${s.derribosRival} veces.',
          claves: [kSprawl, kDefClinch]);
    }
    if (s.controlSegRival >= s.controlSeg + 120) {
      return Deberes(
          foco: 'juego desde abajo',
          motivo: 'Pasaste demasiado tiempo controlado.',
          claves: [kGuardWork, kControlSuelo]);
    }
    if (s.golpesRival >= 20 && s.golpesRival > s.golpes * 1.3) {
      return Deberes(
          foco: 'defensa de pie',
          motivo: 'Te conectaron ${s.golpesRival} golpes significativos contra ${s.golpes}.',
          claves: [kMovimiento, kJab]);
    }
    final int? precision = porcentaje(s.golpes, s.golpesLanzados);
    if (precision != null && s.golpesLanzados >= 30 && precision < 38) {
      return Deberes(
          foco: 'precisión', motivo: 'Solo conectaste el $precision% de tus golpes.', claves: [kJab, kCruzado]);
    }
    final int? entradas = porcentaje(s.derribos, s.derribosIntentados);
    if (entradas != null && s.derribosIntentados >= 3 && entradas < 30) {
      return Deberes(
          foco: 'entradas de derribo',
          motivo: 'Solo culminaste ${s.derribos} de ${s.derribosIntentados} derribos.',
          claves: [kDerribo, kClinch]);
    }
  }
  if (gano && final_) return null;
  if (gano) {
    return Deberes(
        foco: 'cerrar peleas', motivo: 'Ganaste, pero a los puntos: toca aprender a rematar.', claves: [kGancho, kEstrang]);
  }
  return Deberes(foco: 'precisión', motivo: 'Una pelea sin dominar ninguna faceta.', claves: [kJab, kDerribo]);
}
