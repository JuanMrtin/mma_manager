// La imagen del peleador: lo que hace fuera del gimnasio para hacerse un
// nombre. Aviso del jugador: "añadamos más características y mecánicas, cinco
// nuevas para cada modo". Para el peleador: su canción de entrada, los
// encuentros con aficionados, las apariciones pagadas, desconectar de las redes
// en el campamento.
//
// Sin interfaz (test/cinco_por_oficio_test.dart). En el móvil, la app Imagen.

import 'aspecto.dart';

/// La canción con la que sale a la jaula.
enum CancionDeEntrada { epica, rap, flamenco, rock, silencio }

String nombreDeLaCancion(CancionDeEntrada c) => switch (c) {
      CancionDeEntrada.epica => 'Épica',
      CancionDeEntrada.rap => 'Rap',
      CancionDeEntrada.flamenco => 'Flamenco',
      CancionDeEntrada.rock => 'Rock',
      CancionDeEntrada.silencio => 'Sin música',
    };

String descripcionDeLaCancion(CancionDeEntrada c) => switch (c) {
      CancionDeEntrada.epica => 'Banda sonora de película: el público se viene arriba.',
      CancionDeEntrada.rap => 'Con carisma, conecta con la gente joven.',
      CancionDeEntrada.flamenco => 'En casa (España), el pabellón se cae.',
      CancionDeEntrada.rock => 'Clásica: suma algo, siempre.',
      CancionDeEntrada.silencio => 'Sale concentrado, sin teatro: menos nervios, menos tirón.',
    };

/// Lo que suma la canción al tirón tras cada pelea.
int tironPorCancion(CancionDeEntrada c, {required int carisma, required bool enCasa}) => switch (c) {
      CancionDeEntrada.epica => 2,
      CancionDeEntrada.rap => carisma >= 70 ? 3 : 1,
      CancionDeEntrada.flamenco => enCasa ? 3 : 1,
      CancionDeEntrada.rock => 1,
      CancionDeEntrada.silencio => 0,
    };

/// Lo que quita la canción a los nervios de la gran noche.
double nerviosPorCancion(CancionDeEntrada c) => c == CancionDeEntrada.silencio ? 0.85 : 1.0;

/// Lo que quita a los nervios desconectar de las redes en el campamento.
const double kNerviosDesconectado = 0.8;

/// Seguidores que trae un encuentro con aficionados.
int seguidoresDelEncuentro(int seguidores) => 1500 + (seguidores * 0.02).round();

/// Lo que se cobra por una aparición pagada (una firma, un evento de marca).
int pagoPorAparicion({required int seguidores, required int tiron}) =>
    ((500 + seguidores / 200) * (0.5 + tiron / 100)).round().clamp(500, 25000);

/// Avances antes de la pelea en los que el campamento es sagrado: ni
/// apariciones ni encuentros.
const int kAvancesSagrados = 7;

// ── Cambiar de imagen entre peleas ─────────────────────────────────────────

/// Zonas tatuadas de cada opción de [kNombresDeTatuajes].
const List<Set<int>> _zonasTatuadas = [{}, {0}, {1}, {0, 1}, {2}];

/// Cuántas zonas nuevas y cuántas borradas al pasar de un tatuaje a otro.
(int, int) tatuajesQueCambian(int antes, int despues) {
  final Set<int> a = _zonasTatuadas[antes], d = _zonasTatuadas[despues];
  return (d.difference(a).length, a.difference(d).length);
}

/// Lo que cuesta pasar de [antes] a [despues]: el peluquero, el tinte, la
/// barba, el tatuador y, para borrar, el láser.
int costeDeCambiarDeImagen(AspectoElegido antes, AspectoElegido despues) {
  int c = 0;
  if (antes.peinado != despues.peinado) c += 40;
  if (antes.pelo != despues.pelo) c += despues.pelo == kColoresDePelo.length - 1 ? 150 : 60;
  if (antes.barba != despues.barba) c += 25;
  final (int nuevas, int borradas) = tatuajesQueCambian(antes.tatuajes, despues.tatuajes);
  return c + nuevas * 900 + borradas * 700;
}
