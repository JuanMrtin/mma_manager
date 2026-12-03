// El cruce al kickboxing y al muay thai. Como el del boxeo (lib/boxeo.dart),
// pero más cerca de casa: a un striker de MMA le llama una promotora de
// kickboxing para una noche a tres asaltos de tres minutos, con patadas y
// rodillas, sin derribos ni suelo. Paga menos que el boxeo y llega antes: no
// hace falta ser una estrella de la UFA, basta con ser un pegador con nombre.
//
// Propuesta elegida por el jugador (diciembre de 2026): "cruce al kickboxing o
// al muay thai, como el del boxeo". La pelea usa la misma tubería que el
// boxeo: `ScheduledFight.boxeo` y `.kick`, y el motor con `FightEngine.kick`.
// Tiene su propio récord, que no cuenta en el de MMA.
import 'boxeo.dart';
import 'fighter.dart';

/// Kickboxers y thais del mundo del kickboxing. Inventados.
const List<Boxeador> kKickboxers = [
  Boxeador('Rico Verhagen', 'The Butcher', 88, 86, 82, 74, 9, 51),
  Boxeador('Saenchai Por Kiatphet', 'Iron Shin', 90, 78, 84, 128, 22, 37),
  Boxeador('Badr Hamadi', 'The Golden Boy', 86, 92, 76, 41, 6, 33),
  Boxeador('Superbon Kaewsamrit', 'Elbow Storm', 87, 80, 83, 95, 30, 28),
  Boxeador('Gökhan Saygin', 'Lion of Ankara', 82, 84, 80, 38, 8, 27),
  Boxeador('Joao Petrosian', 'Il Dottore', 91, 76, 87, 82, 3, 31),
];

/// Lo que vale de kickboxing un peleador de MMA: el golpeo cuenta casi entero
/// (las patadas también valen), la pegada y la cabeza ayudan; el cardio, para
/// tres asaltos, poco.
double nivelDeKickboxing(Fighter f) =>
    f.striking * 0.72 + f.power * 0.10 + f.fightIq * 0.10 + f.cardio * 0.04 + f.chin * 0.04 - 1;

/// La bolsa del kickboxing: entre 250.000 y dos millones, según el tirón.
int bolsaDeKickboxing(int seguidores) =>
    ((250000 + seguidores * 0.8).clamp(250000, 2000000) / 25000).round() * 25000;

/// Si a un peleador así le llama el kickboxing: un pegador del top 10 de una
/// liga con nombre, con algo de tirón.
bool leLlamanDelKickboxing({
  required int puesto,
  required int prestigio,
  required int seguidores,
  required int edad,
  required int striking,
  required int grappling,
}) =>
    prestigio >= 60 &&
    puesto >= 0 &&
    puesto <= 10 &&
    seguidores >= 50000 &&
    edad <= 36 &&
    striking >= 70 &&
    striking >= grappling + 5;
