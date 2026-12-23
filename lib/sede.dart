// Dónde se pelea. Cada pelea profesional tiene ciudad: la UFA va por todo el
// mundo, una liga japonesa pelea en Japón. Eso decide tres cosas reales:
//
//  · El público. En casa te empujan; en casa del rival, te pitan, y los
//    jueces, en los asaltos igualados, se dejan llevar algo por la grada.
//  · El viaje. Con cinco horas o más de diferencia hay jet lag, y a más de
//    1.500 metros de altitud falta el aire. Llegar diez días antes lo arregla
//    (casi entero en la altitud), pero cuesta dinero y los últimos días se
//    entrena fuera de tu gimnasio.
//  · La taquilla: en casa vendes más entradas.
//
// Aquí solo hay datos y reglas, sin interfaz (test/sede_test.dart).
import 'dart:math';

class Sede {
  final String ciudad;
  final String pais;

  /// Diferencia con la hora universal, en horas.
  final int huso;

  /// Metros sobre el nivel del mar.
  final int altitud;

  const Sede(this.ciudad, this.pais, this.huso, [this.altitud = 0]);

  String get nombre => ciudad == pais ? ciudad : '$ciudad, $pais';

  Map<String, dynamic> toJson() => {'ciudad': ciudad, 'pais': pais, 'huso': huso, 'altitud': altitud};

  static Sede? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final String? ciudad = raw['ciudad'] as String?;
    if (ciudad == null) return null;
    return Sede(ciudad, raw['pais'] as String? ?? ciudad, (raw['huso'] as num?)?.toInt() ?? 0,
        (raw['altitud'] as num?)?.toInt() ?? 0);
  }
}

/// Altitud a partir de la cual se nota la falta de aire.
const int kAltitudQueSeNota = 1500;

/// Horas de diferencia a partir de las cuales hay jet lag.
const int kHorasDeJetLag = 5;

const Map<String, List<Sede>> _porRegion = {
  'España': [
    Sede('Madrid', 'España', 1), Sede('Barcelona', 'España', 1), Sede('Valencia', 'España', 1),
    Sede('Sevilla', 'España', 1), Sede('Bilbao', 'España', 1), Sede('Málaga', 'España', 1),
  ],
  'África': [
    Sede('Lagos', 'Nigeria', 1), Sede('Johannesburgo', 'Sudáfrica', 2, 1750), Sede('Dakar', 'Senegal', 0),
    Sede('Nairobi', 'Kenia', 3, 1795),
  ],
  'Latam/EE.UU.': [
    Sede('Ciudad de México', 'México', -6, 2240), Sede('Bogotá', 'Colombia', -5, 2640),
    Sede('Buenos Aires', 'Argentina', -3), Sede('Lima', 'Perú', -5), Sede('Miami', 'EE.UU.', -5),
    Sede('Los Ángeles', 'EE.UU.', -8),
  ],
  'Asia Central': [
    Sede('Almaty', 'Kazajistán', 5), Sede('Astaná', 'Kazajistán', 5), Sede('Biskek', 'Kirguistán', 6),
    Sede('Taskent', 'Uzbekistán', 5), Sede('Ulán Bator', 'Mongolia', 8, 1350),
  ],
  'Brasil': [
    Sede('Río de Janeiro', 'Brasil', -3), Sede('São Paulo', 'Brasil', -3), Sede('Belo Horizonte', 'Brasil', -3),
    Sede('Fortaleza', 'Brasil', -3),
  ],
  'China': [Sede('Shanghái', 'China', 8), Sede('Pekín', 'China', 8), Sede('Shenzhen', 'China', 8)],
  'Japón': [Sede('Tokio', 'Japón', 9), Sede('Saitama', 'Japón', 9), Sede('Osaka', 'Japón', 9), Sede('Nagoya', 'Japón', 9)],
  'Corea del Sur': [Sede('Seúl', 'Corea del Sur', 9), Sede('Busan', 'Corea del Sur', 9)],
  'Rusia': [
    Sede('Moscú', 'Rusia', 3), Sede('San Petersburgo', 'Rusia', 3), Sede('Kazán', 'Rusia', 3),
    Sede('Ekaterimburgo', 'Rusia', 5), Sede('Grozni', 'Rusia', 3),
  ],
  'EE.UU.': [
    Sede('Las Vegas', 'EE.UU.', -8), Sede('Nueva York', 'EE.UU.', -5), Sede('Houston', 'EE.UU.', -6),
    Sede('Chicago', 'EE.UU.', -6), Sede('Denver', 'EE.UU.', -7, 1609), Sede('Atlanta', 'EE.UU.', -5),
    Sede('Phoenix', 'EE.UU.', -7),
  ],
  'Francia': [Sede('París', 'Francia', 1), Sede('Marsella', 'Francia', 1), Sede('Lyon', 'Francia', 1)],
  'Balcanes': [Sede('Belgrado', 'Serbia', 1), Sede('Zagreb', 'Croacia', 1), Sede('Sarajevo', 'Bosnia', 1)],
  'Golfo Pérsico': [Sede('Abu Dabi', 'Emiratos', 4), Sede('Dubái', 'Emiratos', 4), Sede('Riad', 'Arabia Saudí', 3)],
  'Rep. Checa/Eslovaquia': [Sede('Praga', 'Chequia', 1), Sede('Ostrava', 'Chequia', 1), Sede('Bratislava', 'Eslovaquia', 1)],
  'Polonia': [Sede('Varsovia', 'Polonia', 1), Sede('Gdansk', 'Polonia', 1), Sede('Cracovia', 'Polonia', 1)],
  'Reino Unido': [Sede('Londres', 'Reino Unido', 0), Sede('Mánchester', 'Reino Unido', 0), Sede('Glasgow', 'Reino Unido', 0)],
  'Singapur/Asia': [
    Sede('Singapur', 'Singapur', 8), Sede('Manila', 'Filipinas', 8), Sede('Bangkok', 'Tailandia', 7),
    Sede('Yakarta', 'Indonesia', 7),
  ],
};

/// La gira de las grandes: Estados Unidos sobre todo, y las ciudades a las que
/// va el circuito de verdad. Madrid sale de vez en cuando.
const List<Sede> _gira = [
  Sede('Las Vegas', 'EE.UU.', -8), Sede('Las Vegas', 'EE.UU.', -8), Sede('Las Vegas', 'EE.UU.', -8),
  Sede('Nueva York', 'EE.UU.', -5), Sede('Houston', 'EE.UU.', -6), Sede('Denver', 'EE.UU.', -7, 1609),
  Sede('Abu Dabi', 'Emiratos', 4), Sede('Londres', 'Reino Unido', 0), Sede('París', 'Francia', 1),
  Sede('Ciudad de México', 'México', -6, 2240), Sede('Río de Janeiro', 'Brasil', -3), Sede('Sídney', 'Australia', 10),
  Sede('Toronto', 'Canadá', -5), Sede('Singapur', 'Singapur', 8), Sede('Riad', 'Arabia Saudí', 3),
  Sede('Madrid', 'España', 1),
];

/// El país de cada región, para un peleador que viene de una liga de allí.
const Map<String, String> kPaisDeRegion = {
  'España': 'España', 'África': 'Nigeria', 'Latam/EE.UU.': 'México', 'Asia Central': 'Kazajistán',
  'Brasil': 'Brasil', 'China': 'China', 'Japón': 'Japón', 'Corea del Sur': 'Corea del Sur', 'Rusia': 'Rusia',
  'EE.UU.': 'EE.UU.', 'Francia': 'Francia', 'Balcanes': 'Serbia', 'Golfo Pérsico': 'Emiratos',
  'Rep. Checa/Eslovaquia': 'Chequia', 'Polonia': 'Polonia', 'Reino Unido': 'Reino Unido', 'Singapur/Asia': 'Singapur',
};

/// Todas las ciudades donde se pelea.
Iterable<Sede> get sedesDelMundo => [..._porRegion.values, _gira].expand((l) => l);

/// La hora de cada país, para saber el jet lag desde casa.
int husoDe(String pais) {
  for (final lista in [..._porRegion.values, _gira]) {
    for (final s in lista) {
      if (s.pais == pais) return s.huso;
    }
  }
  return 1;
}

/// Si la liga pelea por todo el mundo y no en su región.
bool ligaDeGira(String acronimo) => acronimo == 'UFA' || acronimo == 'PFC';

/// La ciudad de una pelea de la liga [acronimo], que es de [region].
Sede sedePara(String acronimo, String region, Random rng) {
  if (acronimo == 'DWC') return const Sede('Las Vegas', 'EE.UU.', -8);
  if (acronimo == 'IMAF') {
    const mundial = [Sede('Belgrado', 'Serbia', 1), Sede('Abu Dabi', 'Emiratos', 4), Sede('Kuala Lumpur', 'Malasia', 8)];
    return mundial[rng.nextInt(mundial.length)];
  }
  final List<Sede> lista = ligaDeGira(acronimo) ? _gira : (_porRegion[region] ?? _gira);
  return lista[rng.nextInt(lista.length)];
}

/// Horas de diferencia entre la sede y casa.
int horasDeDiferencia(Sede s, String paisCasa) {
  final int d = (s.huso - husoDe(paisCasa)).abs();
  return min(d, 24 - d);
}

/// Lo que cuesta el viaje para [s] desde [paisCasa]: jet lag y altitud.
class EfectoDelViaje {
  final int cardio;
  final int striking;
  final bool jetLag;
  final bool altitud;
  const EfectoDelViaje({this.cardio = 0, this.striking = 0, this.jetLag = false, this.altitud = false});

  bool get nada => cardio == 0 && striking == 0;
}

/// Si la pelea en [s] pide pensar el viaje.
bool viajeQueSeNota(Sede s, String paisCasa) =>
    horasDeDiferencia(s, paisCasa) >= kHorasDeJetLag || s.altitud >= kAltitudQueSeNota;

/// El efecto del viaje en la pelea, según se llegue con tiempo o justo.
EfectoDelViaje efectoDelViaje(Sede s, String paisCasa, {required bool llegadaPronto}) {
  final bool jet = horasDeDiferencia(s, paisCasa) >= kHorasDeJetLag;
  final bool alto = s.altitud >= kAltitudQueSeNota;
  int cardio = 0, striking = 0;
  if (jet && !llegadaPronto) {
    cardio += horasDeDiferencia(s, paisCasa) >= 8 ? 6 : 4;
    striking += 2;
  }
  if (alto) cardio += llegadaPronto ? 3 : 8;
  return EfectoDelViaje(cardio: cardio, striking: striking, jetLag: jet, altitud: alto);
}

/// Lo que cuesta llegar diez días antes: hotel, comida y el equipo contigo.
int costeLlegarPronto(int prestigio) => prestigio < 25 ? 500 : (prestigio < 48 ? 900 : (prestigio < 80 ? 1800 : 3500));

/// Quién tiene al público: 1, tú; -1, tu rival; 0, nadie.
/// [rivalDeLaLiga]: el rival pelea en la liga de esa región, así que en su
/// país es el de casa.
int localiaDe(Sede s, String paisJugador, {required bool rivalDeLaCasa}) {
  if (s.pais == paisJugador) return 1;
  return rivalDeLaCasa ? -1 : 0;
}
