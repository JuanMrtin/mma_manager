// Lo que queda de tus peleas para mirarlo: un cartel por cada una, las
// ciudades donde has peleado y dónde pegas y te pegan. Sale del historial tal
// como está; no se guarda nada aparte.
//
// Sin UI: lo pinta widgets/recuerdos_ui.dart.
import 'fighter.dart';

/// Latitud y longitud de cada ciudad en la que se puede pelear.
const Map<String, (double, double)> kCoordenadas = {
  'Abu Dabi': (24.5, 54.4), 'Almaty': (43.2, 76.9), 'Astaná': (51.2, 71.4), 'Atlanta': (33.7, -84.4),
  'Bakú': (40.4, 49.9), 'Bangkok': (13.8, 100.5), 'Barcelona': (41.4, 2.2), 'Belgrado': (44.8, 20.5),
  'Belo Horizonte': (-19.9, -43.9), 'Berlín': (52.5, 13.4), 'Bilbao': (43.3, -2.9), 'Biskek': (42.9, 74.6),
  'Bogotá': (4.7, -74.1), 'Bratislava': (48.1, 17.1), 'Brisbane': (-27.5, 153.0), 'Budapest': (47.5, 19.0),
  'Buenos Aires': (-34.6, -58.4), 'Busan': (35.2, 129.1), 'Casablanca': (33.6, -7.6), 'Chicago': (41.9, -87.6),
  'Ciudad de México': (19.4, -99.1), 'Ciudad de Panamá': (9.0, -79.5), 'Cracovia': (50.1, 19.9), 'Dakar': (14.7, -17.4),
  'Denver': (39.7, -105.0), 'Dubái': (25.2, 55.3), 'Ekaterimburgo': (56.8, 60.6), 'El Cairo': (30.0, 31.2),
  'Estambul': (41.0, 29.0), 'Fortaleza': (-3.7, -38.5), 'Foz do Iguaçu': (-25.5, -54.6), 'Gdansk': (54.4, 18.6),
  'Glasgow': (55.9, -4.3), 'Grozni': (43.3, 45.7), 'Guiyang': (26.6, 106.7), 'Haikou': (20.0, 110.3),
  'Hangzhou': (30.3, 120.2), 'Houston': (29.8, -95.4), 'Johannesburgo': (-26.2, 28.0), 'Kazán': (55.8, 49.1),
  'Kuala Lumpur': (3.1, 101.7), 'Lagos': (6.5, 3.4), 'Las Vegas': (36.2, -115.1), 'Lima': (-12.0, -77.0),
  'Linz': (48.3, 14.3), 'Lisboa': (38.7, -9.1), 'Londres': (51.5, -0.1), 'Los Ángeles': (34.1, -118.2),
  'Luanda': (-8.8, 13.2), 'Lyon': (45.8, 4.8), 'Macao': (22.2, 113.5), 'Madrid': (40.4, -3.7),
  'Manama': (26.2, 50.6), 'Manila': (14.6, 121.0), 'Marsella': (43.3, 5.4), 'Miami': (25.8, -80.2),
  'Monterrey': (25.7, -100.3), 'Moscú': (55.8, 37.6), 'Málaga': (36.7, -4.4), 'Mánchester': (53.5, -2.2),
  'Múnich': (48.1, 11.6), 'Nagoya': (35.2, 136.9), 'Nairobi': (-1.3, 36.8), 'Nueva Delhi': (28.6, 77.2),
  'Nueva York': (40.7, -74.0), 'Osaka': (34.7, 135.5), 'Ostrava': (49.8, 18.3), 'París': (48.9, 2.4),
  'Pekín': (39.9, 116.4), 'Phoenix': (33.4, -112.1), 'Praga': (50.1, 14.4), 'Rabat': (34.0, -6.8),
  'Riad': (24.7, 46.7), 'Roma': (41.9, 12.5), 'Río de Janeiro': (-22.9, -43.2), 'Saitama': (35.9, 139.6),
  'San Petersburgo': (59.9, 30.3), 'Santiago': (-33.4, -70.7), 'Santo Domingo': (18.5, -69.9), 'Sarajevo': (43.9, 18.4),
  'Sevilla': (37.4, -6.0), 'Seúl': (37.6, 127.0), 'Shanghái': (31.2, 121.5), 'Shenzhen': (22.5, 114.1),
  'Singapur': (1.35, 103.8), 'Sofía': (42.7, 23.3), 'São Paulo': (-23.6, -46.6), 'Sídney': (-33.9, 151.2),
  'Taskent': (41.3, 69.3), 'Tirana': (41.3, 19.8), 'Tokio': (35.7, 139.7), 'Toronto': (43.7, -79.4),
  'Túnez': (36.8, 10.2), 'Ulán Bator': (47.9, 106.9), 'Valencia': (39.5, -0.4), 'Varsovia': (52.2, 21.0),
  'Yakarta': (-6.2, 106.8), 'Zagreb': (45.8, 16.0), 'Ámsterdam': (52.4, 4.9),
};

/// Una ciudad en la que has peleado, con lo que te fue en ella.
class CiudadPeleada {
  CiudadPeleada(this.ciudad, this.donde);
  final String ciudad;

  /// "Ciudad, País", como se guardó.
  final String donde;
  int ganadas = 0, perdidas = 0, otras = 0;
  int get total => ganadas + perdidas + otras;
}

/// Las ciudades del historial, de la que más veces a la que menos.
List<CiudadPeleada> ciudadesPeleadas(List<FightRecord> historia) {
  final Map<String, CiudadPeleada> por = {};
  for (final r in historia) {
    if (r.lugar.isEmpty) continue;
    final String ciudad = r.lugar.split(',').first.trim();
    final c = por.putIfAbsent(ciudad, () => CiudadPeleada(ciudad, r.lugar));
    switch (r.result) {
      case 'W':
        c.ganadas++;
      case 'L':
        c.perdidas++;
      default:
        c.otras++;
    }
  }
  return por.values.toList()..sort((a, b) => b.total.compareTo(a.total));
}

/// Los golpes limpios de toda la carrera por zona (cabeza, cuerpo, piernas):
/// los que diste, los que recibiste y en cuántas peleas se contaron.
({List<int> dados, List<int> recibidos, int peleas}) golpesPorZona(List<FightRecord> historia) {
  final List<int> dados = [0, 0, 0], recibidos = [0, 0, 0];
  int peleas = 0;
  for (final r in historia) {
    final st = r.stats;
    if (st == null || (st.zonas.isEmpty && st.zonasRival.isEmpty)) continue;
    peleas++;
    for (int i = 0; i < 3; i++) {
      if (i < st.zonas.length) dados[i] += st.zonas[i];
      if (i < st.zonasRival.length) recibidos[i] += st.zonasRival[i];
    }
  }
  return (dados: dados, recibidos: recibidos, peleas: peleas);
}
