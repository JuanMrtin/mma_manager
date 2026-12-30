// Las fotos de las apps del móvil (Tubo, Prensa, Redes): escenas de pelea,
// caras de peleadores y retratos de quien no pelea. Generadas en local con
// Stable Diffusion XL (`tool/imagenes/ia.py`) y pasadas a assets/imagenes/
// en WebP por `tool/imagenes/elegir.py`. Todo inventado: nadie que exista,
// sin marcas ni texto.
//
// A cada nombre le toca siempre la misma imagen (`_hash`): el mismo peleador
// sale con la misma cara en un vídeo, en una noticia y en las redes. Las
// imágenes se decodifican al tamaño en que se enseñan (`cacheWidth`).
import 'package:flutter/material.dart';

import '../disciplinas.dart' show Deporte;
import 'imagenes_cuentas.dart';
import 'recortes_datos.dart';

const String _kCarpeta = 'assets/imagenes';

/// Lo que pasa en una foto de pelea.
enum Escena { guardia, celebra, careo, golpe, suelo, entreno, prensa, firma, pabellon, historia }

/// Cuántas fotos hay de [clase] (las que pasaron la revisión).
int cuantasDe(String clase) => kCuentasDeImagenes[clase] ?? 0;

/// Un número fijo para cada nombre (FNV-1a): el de `String.hashCode` puede
/// cambiar entre versiones de Dart.
int _hash(String s) {
  int h = 0x811c9dc5;
  for (final int c in s.codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h;
}

/// La foto de [escena] que le toca a [clave] (un nombre o una semilla). Si de
/// esa escena no hay ninguna, otra que se le parezca.
///
/// Si [clave] es un deporte (lib/disciplinas.dart), una foto de ese deporte y
/// no la escena: en judo no puede salir una jaula.
String rutaDeEscena(Escena escena, Object clave) {
  if (clave is Deporte) return rutaDeDeporte(clave);
  Escena e = escena;
  if (cuantasDe(e.name) == 0) {
    e = const [Escena.guardia, Escena.pabellon, Escena.celebra].firstWhere((x) => cuantasDe(x.name) > 0, orElse: () => e);
  }
  final int n = cuantasDe(e.name);
  final int h = clave is int ? clave.abs() : _hash('$clave');
  return '$_kCarpeta/escena_${e.name}_${n == 0 ? 0 : h % n}.webp';
}

/// A quién se parece cada uno, si de él no hubiera ninguna buena.
Deporte? _parecidoA(Deporte d) => switch (d) {
      Deporte.greco || Deporte.universitaria => Deporte.libre,
      Deporte.combatSambo => Deporte.sambo,
      Deporte.soloSumision || Deporte.combateDeSuelo => Deporte.sinGi,
      Deporte.boxeoAmateur => Deporte.boxeo,
      Deporte.fullContact => Deporte.kickboxing,
      Deporte.muayAmateur => Deporte.muayThai,
      Deporte.lethwei || Deporte.callejera => Deporte.sinGuantes,
      _ => null,
    };

/// La foto de un deporte. [cual] elige entre las suyas.
String rutaDeDeporte(Deporte d, [int cual = 0]) {
  final int n = cuantasDe('dep_${d.name}');
  if (n > 0) return '$_kCarpeta/dep_${d.name}_${cual.abs() % n}.webp';
  final Deporte? otro = _parecidoA(d);
  if (otro != null) return rutaDeDeporte(otro, cual);
  // Un pabellón, que vale para todos.
  return rutaDeEscena(Escena.pabellon, d.name);
}

/// Nombres de mujer que no acaban en a.
const Set<String> _kNombresDeMujerSinA = {'beatriz', 'carmen', 'raquel', 'isabel', 'pilar', 'ines', 'bea', 'mercedes', 'rocio',
  'amparo', 'remedios', 'asuncion', 'marisol', 'ivonne', 'keiko', 'meilin', 'anong', 'malee', 'harumi', 'siriporn', 'deborah',
  'maxine', 'harriet', 'colette', 'maureen', 'shirley', 'anke', 'heike', 'elke', 'ingrid', 'astrid', 'megan', 'kathleen', 'sinead', 'chloe', 'agnes', 'judith',
  'ruth', 'helen', 'karen', 'susan', 'denise', 'nicole', 'michelle', 'naomi', 'gwen', 'hiromi', //
};

/// Y de hombre que sí.
const Set<String> _kNombresDeHombreConA = {'tetsuya', 'kazuya', 'joshua', 'luca', 'borja'};

/// Si un nombre es de mujer, por el primero (en español y portugués casi
/// siempre acaban en a). Para elegir el retrato; si falla, sale otro retrato.
bool pareceDeMujer(String nombre) {
  final String primero =
      nombre.split(RegExp(r'[^\p{L}]', unicode: true)).firstWhere((w) => w.length > 1, orElse: () => '').toLowerCase();
  // Sin tildes: «Inés» es «ines».
  final String llano = primero.replaceAll('é', 'e').replaceAll('í', 'i').replaceAll('ó', 'o');
  if (primero.isEmpty) return false;
  return _kNombresDeMujerSinA.contains(llano) || (primero.endsWith('a') && primero.length > 2 && !_kNombresDeHombreConA.contains(llano));
}

/// El retrato de quien no pelea (periodistas, cuentas, quien comenta).
String rutaDeRetrato(String nombre) {
  final int h = _hash(nombre);
  final bool mujer = pareceDeMujer(nombre) && cuantasDe('persona_m') > 0;
  final int n = cuantasDe(mujer ? 'persona_m' : 'persona_h');
  return '$_kCarpeta/${mujer ? 'persona_m' : 'persona_h'}_${n == 0 ? 0 : h % n}.webp';
}

/// El peleador recortado (sin fondo) que le toca a [nombre] en las
/// miniaturas de Tubo: su número en `kRecortes`, o -1 si no hay ninguno.
int recorteDePeleador(String nombre) => kRecortes.isEmpty ? -1 : _hash(nombre) % kRecortes.length;

/// La cara de un peleador.
String rutaDeCaraDePeleador(String nombre) {
  final int n = cuantasDe('cara');
  if (n == 0) return rutaDeRetrato(nombre);
  return '$_kCarpeta/cara_${_hash(nombre) % n}.webp';
}

/// Una imagen de la carpeta, decodificada al ancho que ocupa.
Widget imagenDeApp(BuildContext context, String ruta,
    {double? ancho, double? alto, BoxFit fit = BoxFit.cover, Alignment alignment = Alignment.center, Color? color, BlendMode? modo, Widget? siFalta}) {
  final double dpr = MediaQuery.devicePixelRatioOf(context);
  final double? w = ancho;
  return Image.asset(
    ruta,
    width: ancho,
    height: alto,
    fit: fit,
    alignment: alignment,
    color: color,
    colorBlendMode: modo,
    cacheWidth: w == null || !w.isFinite ? null : (w * dpr).round().clamp(32, 1600),
    filterQuality: FilterQuality.medium,
    gaplessPlayback: true,
    errorBuilder: (_, _, _) => siFalta ?? const SizedBox.shrink(),
  );
}

/// Una foto de pelea que llena su caja. [color]: un velo suave del color de
/// quien la publica, que la hace suya sin tapar la foto. [espejo]: volteada,
/// para que la misma foto no se repita igual al lado.
class FotoDeEscena extends StatelessWidget {
  final Escena escena;
  final Object clave;
  final Color? color;
  final bool espejo;
  final Alignment alignment;
  const FotoDeEscena(this.escena, this.clave, {super.key, this.color, this.espejo = false, this.alignment = Alignment.center});

  @override
  Widget build(BuildContext context) {
    final Widget img = LayoutBuilder(
      builder: (context, caja) => imagenDeApp(context, rutaDeEscena(escena, clave),
          ancho: caja.maxWidth,
          alto: caja.maxHeight,
          alignment: alignment,
          siFalta: ColoredBox(color: Color.lerp(color ?? Colors.blueGrey, Colors.black, 0.6)!)),
    );
    return Stack(fit: StackFit.expand, children: [
      espejo ? Transform.flip(flipX: true, child: img) : img,
      if (color case final Color c)
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomLeft,
              end: Alignment.topRight,
              colors: [c.withValues(alpha: 0.42), c.withValues(alpha: 0.0)],
              stops: const [0, 0.7],
            ),
          ),
        ),
    ]);
  }
}

/// La cara de una persona en un círculo: un retrato (creadores, periodistas,
/// cuentas y quien comenta) o, con [peleador], la del peleador. [ruta] fija
/// el retrato (Kiko lleva el suyo).
class CaraDePersona extends StatelessWidget {
  final String nombre;
  final double tam;
  final Color color;
  final bool peleador;
  final String? ruta;
  const CaraDePersona(this.nombre, {super.key, this.tam = 36, required this.color, this.peleador = false, this.ruta});

  @override
  Widget build(BuildContext context) {
    final Widget siFalta = ColoredBox(
      color: color.withValues(alpha: 0.3),
      child: Center(
        child: Text(nombre.isEmpty ? '?' : nombre.replaceAll('@', '').characters.first.toUpperCase(),
            style: TextStyle(fontSize: tam * 0.42, fontWeight: FontWeight.w800, color: color)),
      ),
    );
    final String r = ruta ?? (peleador ? rutaDeCaraDePeleador(nombre) : rutaDeRetrato(nombre));
    return SizedBox(
      width: tam,
      height: tam,
      child: ClipOval(child: imagenDeApp(context, r, ancho: tam, alto: tam, siFalta: siFalta)),
    );
  }
}

/// La foto de perfil de quien comenta en Tubo. Como en una app de vídeos de
/// verdad, cada uno a su manera (el jugador, diciembre de 2026: "casi todos
/// tienen la misma foto"): la letra sobre un color, un retrato (volteado o
/// acercado), un trozo de una foto de pelea o un dibujo. Siempre la misma para
/// el mismo nombre.
class AvatarDeComentario extends StatelessWidget {
  final String nombre;
  final double tam;
  const AvatarDeComentario(this.nombre, {super.key, this.tam = 26});

  static const List<Color> _kColores = [
    Color(0xFFE53935), Color(0xFF8E24AA), Color(0xFF3949AB), Color(0xFF039BE5), Color(0xFF00897B),
    Color(0xFF7CB342), Color(0xFFF4511E), Color(0xFF6D4C41), Color(0xFF546E7A), Color(0xFFD81B60),
    Color(0xFF5E35B1), Color(0xFF00ACC1), Color(0xFFFFB300), Color(0xFF43A047),
  ];
  static const List<IconData> _kIconos = [
    Icons.sports_mma, Icons.pets, Icons.sports_soccer, Icons.music_note, Icons.local_fire_department,
    Icons.bolt, Icons.sports_kabaddi, Icons.star, Icons.directions_bike, Icons.landscape,
    Icons.headphones, Icons.sports_esports, Icons.fitness_center, Icons.nightlight_round,
  ];

  @override
  Widget build(BuildContext context) {
    final int h = _hash('comenta·$nombre');
    final Color color = _kColores[h % _kColores.length];
    final String letra = nombre.isEmpty ? '?' : nombre.replaceAll('@', '').characters.first.toUpperCase();
    final int tipo = (h >> 4) % 100;
    final Widget dentro;
    if (tipo < 30) {
      // La letra sobre un color: la de quien no ha puesto foto.
      dentro = ColoredBox(
        color: color,
        child: Center(
          child: Text(letra, style: TextStyle(fontSize: tam * 0.46, fontWeight: FontWeight.w600, color: Colors.white)),
        ),
      );
    } else if (tipo < 52) {
      // Un retrato, a veces volteado y más o menos cerca.
      final double zoom = 1.0 + ((h >> 8) % 4) * 0.18;
      final Widget foto = Transform.scale(
        scale: zoom,
        child: imagenDeApp(context, rutaDeRetrato(nombre), ancho: tam * zoom, alto: tam * zoom),
      );
      dentro = (h >> 12).isOdd ? Transform.flip(flipX: true, child: foto) : foto;
    } else if (tipo < 78) {
      // Un trozo de una foto de pelea, como quien se pone su momento favorito.
      final Escena e = Escena.values[(h >> 8) % Escena.values.length];
      final Alignment a = Alignment(((h >> 12) % 5 - 2) / 2, ((h >> 15) % 3 - 1) / 2);
      dentro = Transform.scale(
        scale: 1.6,
        alignment: a,
        child: imagenDeApp(context, rutaDeEscena(e, h), ancho: tam * 1.6, alto: tam * 1.6, alignment: a),
      );
    } else {
      // Un dibujo sobre un degradado.
      dentro = DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(color, Colors.white, 0.25)!, Color.lerp(color, Colors.black, 0.45)!],
          ),
        ),
        child: Icon(_kIconos[(h >> 9) % _kIconos.length], size: tam * 0.56, color: Colors.white),
      );
    }
    return SizedBox(width: tam, height: tam, child: ClipOval(child: dentro));
  }
}
