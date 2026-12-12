// Cada promotora tiene que tener peleadores de verdad en sus divisiones.
//
// BUG REAL: al renombrar los acrónimos de las ligas, un reemplazo tocó por
// error el CONTENIDO del mapa `tagAliases`, no solo sus claves. `DPT` (antes
// ABYSS) y `RFC` (antes SFC) se quedaron sin su etiqueta de base de datos, y
// esas dos ligas habrían salido con el roster vacío — emparejando contra
// peleadores genéricos sin que nadie lo notara.
//
// Este test recorre TODAS las ligas y TODAS las divisiones y exige que la
// promotora encuentre gente suya.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

void main() {
  test('ninguna promotora se queda sin peleadores', () {
    final base = generateDatabase();

    // Ligas que a propósito NO tienen roster propio: el torneo amateur usa
    // rivales procedurales, y la de entrada tira de peleadores flojos
    // generados al vuelo en los pesos que aún no tiene.
    const sinRosterPropio = {'IMAF', 'AFL'};

    final vacias = <String>[];
    for (final liga in availableLeagues) {
      if (sinRosterPropio.contains(liga.acronym)) continue;
      final suyos = base.where((f) => _perteneceA(f, liga)).length;
      if (suyos == 0) vacias.add('${liga.acronym} (${liga.name})');
    }

    expect(vacias, isEmpty,
        reason: 'estas promotoras no tienen ni un peleador en la base, así '
            'que emparejarían contra rivales genéricos: $vacias');
  });

  test('cada promotora cubre varias divisiones', () {
    final base = generateDatabase();
    const sinRosterPropio = {'IMAF', 'AFL'};
    // Entraron al peinar el ligero: el resto de sus pesos llega con cada repaso.
    const soloLigeros = {'SLV', 'JSK', 'BKC', 'FUR', 'HXM', 'FNT', 'LGA', 'GWR'};

    for (final liga in availableLeagues) {
      if (sinRosterPropio.contains(liga.acronym)) continue;
      if (soloLigeros.contains(liga.acronym)) continue;
      final divisiones = base
          .where((f) => _perteneceA(f, liga))
          .map((f) => f.weightClass)
          .toSet();
      expect(divisiones.length, greaterThanOrEqualTo(2),
          reason: '${liga.acronym} solo cubre ${divisiones.length} división: '
              'una promotora de una sola categoría deja al jugador sin rival '
              'en cuanto cambie de peso');
    }
  });
}

/// Réplica del mapa de alias del `Manager`: acrónimo visible → etiquetas
/// internas de la base. Si el mapa real se rompe, este test no lo ve; por eso
/// la lista se mantiene aquí a mano y a la vista.
bool _perteneceA(Fighter f, League liga) {
  const alias = <String, List<String>>{
    'ONI': ['VFC', 'ONE', 'FIRST'],
    'PFC': ['PFL', 'CFC'],
    'RIZ': ['RIZIN', 'RISING'],
    'OKT': ['OKT', 'HEX', 'OKTAGON'],
    'M2': ['M1', 'M2'],
    'AMK': ['AMC', 'AMK'],
    'ACL': ['ACA'],
    'KSV': ['KSW', 'KOC'],
    'CWL': ['CW'],
    'SHO': ['SHO'],
    'DPT': ['ABYSS', 'DEEP'],
    'RFC': ['SFC', 'ROAD'],
    'CBC': ['GC'],
    'AKL': ['AKO'],
    'WOW': ['WOW'],
    'DWC': ['DWCS'],
    'UFA': ['UFA'],
  };
  final tags = alias[liga.acronym] ?? [liga.acronym];
  return tags.contains(f.leagueTag);
}
