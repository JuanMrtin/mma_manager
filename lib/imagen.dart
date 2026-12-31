// La imagen del peleador: lo que hace fuera del gimnasio para hacerse un
// nombre. Aviso del jugador: "añadamos más características y mecánicas, cinco
// nuevas para cada modo". Para el peleador: su canción de entrada, los
// encuentros con aficionados, las apariciones pagadas, desconectar de las redes
// en el campamento.
//
// Sin interfaz (test/cinco_por_oficio_test.dart). En el móvil, la app Imagen.

import 'dart:math';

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

// ── Tu estilo: la salida, la celebración y tu camiseta ─────────────────────

/// Cómo celebras al ganar. Se ve al final del vídeo de tus victorias en la
/// jaula o el ring.
enum Celebracion { brazos, rodillas, baile, senalar, reverencia, musculo, bandera }

String nombreDeLaCelebracion(Celebracion c) => switch (c) {
      Celebracion.brazos => 'Brazos en alto',
      Celebracion.rodillas => 'De rodillas',
      Celebracion.baile => 'Bailecito',
      Celebracion.senalar => 'Señalar a los tuyos',
      Celebracion.reverencia => 'Reverencia',
      Celebracion.musculo => 'Sacar bíceps',
      Celebracion.bandera => 'Con tu bandera',
    };

/// Lo que se hace con las luces al salir.
enum EfectoDeSalida { deSiempre, niebla, laser, fuego }

String nombreDelEfecto(EfectoDeSalida e) => switch (e) {
      EfectoDeSalida.deSiempre => 'De siempre',
      EfectoDeSalida.niebla => 'Niebla',
      EfectoDeSalida.laser => 'Láser',
      EfectoDeSalida.fuego => 'Llamaradas',
    };

/// Los dibujos de tu camiseta.
const List<String> kMotivosDeCamiseta = ['Tu nombre', 'Un puño', 'Un rayo', 'Un octógono', 'Una estrella'];

/// Lo que cuesta poner a la venta un diseño nuevo.
const int kCosteDeSacarCamiseta = 1500;

/// Lo que dejan al mes las camisetas: sale de cuánta gente te sigue y del tirón.
int ventasDeCamisetas({required int seguidores, required int tiron}) =>
    (min(seguidores * 0.004, 12000.0) * (0.5 + tiron / 100)).round();

/// Qué parte del público lleva la tuya: de casi nadie a media grada.
double publicoConTuCamiseta(int seguidores) => seguidores < 5000 ? 0.0 : min(0.45, 0.04 + 0.09 * (log(seguidores / 5000) / ln10));

/// Lo que has elegido para que se te vea. No da ni quita nada en la pelea.
class TuEstilo {
  Celebracion celebracion;
  bool bandera, capucha;
  EfectoDeSalida efecto;

  /// El diseño de tu camiseta (índices de [kColoresDeRopa] y
  /// [kMotivosDeCamiseta]) y si está a la venta.
  int colorDeCamiseta, motivo;
  bool enVenta;

  TuEstilo({
    this.celebracion = Celebracion.brazos,
    this.bandera = false,
    this.capucha = false,
    this.efecto = EfectoDeSalida.deSiempre,
    this.colorDeCamiseta = 0,
    this.motivo = 0,
    this.enVenta = false,
  });

  Map<String, Object> toJson() => {
        'c': celebracion.name,
        'b': bandera,
        'h': capucha,
        'e': efecto.name,
        'cc': colorDeCamiseta,
        'm': motivo,
        'v': enVenta,
      };

  static TuEstilo fromJson(Object? j) {
    if (j is! Map) return TuEstilo();
    int i(String k, int n) => ((j[k] as num?)?.toInt() ?? 0).clamp(0, n - 1);
    return TuEstilo(
      celebracion: Celebracion.values.where((x) => x.name == j['c']).firstOrNull ?? Celebracion.brazos,
      bandera: j['b'] == true,
      capucha: j['h'] == true,
      efecto: EfectoDeSalida.values.where((x) => x.name == j['e']).firstOrNull ?? EfectoDeSalida.deSiempre,
      colorDeCamiseta: i('cc', kColoresDeRopa.length),
      motivo: i('m', kMotivosDeCamiseta.length),
      enVenta: j['v'] == true,
    );
  }
}
