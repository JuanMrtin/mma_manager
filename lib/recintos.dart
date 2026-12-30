/// Dónde se celebra cada pelea: un escenario según la promotora, como en la
/// vida real. La UFA llena un gran pabellón con pantallas; la PFC, jaula de
/// diez lados y neones; las medianas, el de siempre; las pequeñas, un
/// polideportivo con poca gente; y el K.O.T.S., la calle.
///
/// Lo pintan el 2D y los vídeos (escena.dart y resumen_animado.dart), una vez
/// por tamaño de pantalla: nada de esto se repinta en cada fotograma.
library;

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'disciplinas.dart' show NivelDeOrg, OrgDeporte;
import 'league.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';

enum TipoDeArena { calle, pabellon, arena, decagono, estelar }

/// El escenario de una pelea: de qué tipo es y las siglas que van pintadas.
@immutable
class Recinto {
  const Recinto(this.tipo, [this.siglas = '']);

  final TipoDeArena tipo;

  /// Las de la promotora; sin ellas, la marca del juego.
  final String siglas;

  /// El de siempre.
  static const Recinto deSiempre = Recinto(TipoDeArena.arena);

  /// El K.O.T.S.
  static const Recinto calle = Recinto(TipoDeArena.calle, 'KOTS');

  /// El de una promotora; sin ninguna (amateur), el polideportivo.
  static Recinto deLiga(League? liga) {
    if (liga == null) return const Recinto(TipoDeArena.pabellon);
    return de(liga.acronym, liga.prestige, liga.siglas);
  }

  static Recinto de(String clave, int prestigio, String siglas) => Recinto(
        switch (clave) {
          'UFA' || 'DWC' => TipoDeArena.estelar,
          'PFC' => TipoDeArena.decagono,
          _ => prestigio >= 40 ? TipoDeArena.arena : TipoDeArena.pabellon,
        },
        siglas,
      );

  /// El de una organización de otro deporte: las de casa, en un
  /// polideportivo; las internacionales, en un pabellón grande.
  static Recinto deOrg(OrgDeporte? org) {
    if (org == null) return deSiempre;
    final bool modesta = org.nivel.index <= NivelDeOrg.nacional.index;
    return Recinto(modesta ? TipoDeArena.pabellon : TipoDeArena.arena, org.nombre.toUpperCase());
  }

  /// Si el fondo lleva las gradas llenas del gran pabellón.
  bool get conGradas => tipo == TipoDeArena.arena || tipo == TipoDeArena.decagono || tipo == TipoDeArena.estelar;

  @override
  bool operator ==(Object other) => other is Recinto && other.tipo == tipo && other.siglas == siglas;

  @override
  int get hashCode => Object.hash(tipo, siglas);
}

/// Cómo pinta el emblema de la jaula quien la usa.
typedef PintaEmblema = void Function(Canvas canvas, Offset centro, double radio);

// ═══════════════════════════════════════════════════════════════════════════
// El fondo (en puntos de pantalla)
// ═══════════════════════════════════════════════════════════════════════════

void _texto(Canvas canvas, String texto, Offset centro, double ancho, Color color, {double espaciado = 2}) {
  if (texto.isEmpty) return;
  final TextPainter p = TextPainter(
    text: TextSpan(text: texto, style: AppTheme.display(size: 40, color: color, spacing: espaciado)),
    textDirection: TextDirection.ltr,
  )..layout();
  final double k = min(ancho / p.width, ancho * 0.45 / p.height);
  canvas
    ..save()
    ..translate(centro.dx, centro.dy)
    ..scale(k);
  p.paint(canvas, Offset(-p.width / 2, -p.height / 2));
  canvas.restore();
}

Paint _vertical(List<Color> colores, double arriba, double abajo, [List<double>? paradas]) => Paint()
  ..shader = ui.Gradient.linear(Offset(0, arriba), Offset(0, abajo), colores,
      paradas ?? [for (int i = 0; i < colores.length; i++) i / (colores.length - 1)]);

void _halo(Canvas canvas, Offset c, double r, Color color) => canvas.drawCircle(
    c, r, Paint()..shader = ui.Gradient.radial(c, r, [color, color.withValues(alpha: 0)]));

/// Una persona de pie o sentada, vista de lejos: tronco, cabeza y, si va
/// encapuchada, la capucha.
void _persona(Canvas c, Offset cabeza, double r, Color ropa, Color piel, {bool capucha = false, bool movil = false}) {
  final Paint p = Paint()..color = ropa;
  c.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(center: cabeza + Offset(0, r * 2.4), width: r * 3.0, height: r * 3.0), Radius.circular(r * 1.1)),
      p);
  if (capucha) c.drawCircle(cabeza + Offset(0, -r * 0.1), r * 1.28, p);
  c.drawCircle(cabeza + Offset(0, capucha ? r * 0.15 : 0), capucha ? r * 0.82 : r, Paint()..color = piel);
  if (movil) {
    final Offset m = cabeza + Offset(r * 1.5, -r * 0.2);
    c.drawLine(cabeza + Offset(r * 1.0, r * 2.0), m + Offset(0, r * 0.5), Paint()
      ..color = ropa
      ..strokeWidth = r * 0.6
      ..strokeCap = StrokeCap.round);
    c.drawRect(Rect.fromCenter(center: m, width: r * 0.8, height: r * 1.3), Paint()..color = const Color(0xFFCFE0FF));
  }
}

const List<Color> _ropas = [
  Color(0xFF23252B), Color(0xFF3A2226), Color(0xFF1E2A3C), Color(0xFF3B3A34),
  Color(0xFF52555C), Color(0xFF5A1F26), Color(0xFF26362B),
];
const List<Color> _carnes = [Color(0xFFC99476), Color(0xFFA8704F), Color(0xFF7A4B33), Color(0xFFD9AA8C)];

/// El polideportivo municipal: pared con ventanas altas, una canasta, gradas
/// de cemento con cuatro gatos, la pancarta, dos focos de pie y el parqué.
void pintarPolideportivo(Canvas canvas, Size s, double suelo, double margen, Recinto r) {
  final double w = s.width, h = s.height;
  final Rect todo = (Offset.zero & s).inflate(margen);
  final double zocalo = h * 0.56;
  // La pared y el techo.
  canvas.drawRect(todo, _vertical(const [Color(0xFF26272B), Color(0xFF5B564C), Color(0xFF494339)], -margen, zocalo));
  // Las vigas del techo.
  final Paint viga = Paint()
    ..color = const Color(0xFF191A1D)
    ..strokeWidth = 3;
  canvas.drawLine(Offset(-margen, h * 0.035), Offset(w + margen, h * 0.035), viga);
  for (double x = -margen; x < w + margen; x += w * 0.2) {
    canvas.drawLine(Offset(x, -margen), Offset(x + w * 0.1, h * 0.035), viga..strokeWidth = 1.6);
    canvas.drawLine(Offset(x + w * 0.1, h * 0.035), Offset(x + w * 0.2, -margen), viga);
  }
  // Las ventanas, ya de noche.
  for (final double k in const [0.02, 0.18, 0.84]) {
    final double x = w * k;
    final Rect v = Rect.fromLTWH(x, h * 0.07, w * 0.13, h * 0.085);
    canvas.drawRect(v, _vertical(const [Color(0xFF101828), Color(0xFF22324C)], v.top, v.bottom));
    final Paint marco = Paint()
      ..color = const Color(0xFF6E685C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(v, marco);
    canvas.drawLine(Offset(v.center.dx, v.top), Offset(v.center.dx, v.bottom), marco);
  }
  // La canasta, plegada contra la pared.
  final Offset tablero = Offset(w * 0.13, h * 0.24);
  canvas.drawRect(Rect.fromCenter(center: tablero, width: w * 0.13, height: h * 0.09),
      Paint()..color = const Color(0xFFD7D9DC).withValues(alpha: 0.85));
  canvas.drawRect(
      Rect.fromCenter(center: tablero + Offset(0, h * 0.012), width: w * 0.05, height: h * 0.038),
      Paint()
        ..color = const Color(0xFFB4402C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
  canvas.drawArc(Rect.fromCenter(center: tablero + Offset(0, h * 0.05), width: w * 0.07, height: h * 0.018), 0, pi,
      false, Paint()
        ..color = const Color(0xFFE0682E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4);
  // La pancarta de la velada.
  // Alta, por encima del larguero de la jaula y de las cuerdas del ring.
  final Rect pancarta = Rect.fromCenter(center: Offset(w * 0.58, h * 0.088), width: w * 0.46, height: h * 0.075);
  canvas.drawRect(pancarta, Paint()..color = const Color(0xFFDDD9CF));
  canvas.drawRect(Rect.fromLTWH(pancarta.left, pancarta.bottom - h * 0.014, pancarta.width, h * 0.014),
      Paint()..color = const Color(0xFFB2242F));
  _texto(canvas, r.siglas.isEmpty ? 'BESTAR' : r.siglas, pancarta.center - Offset(0, h * 0.006),
      pancarta.width * 0.6, const Color(0xFF1B1B20));
  for (final double x in [pancarta.left + 4, pancarta.right - 4]) {
    canvas.drawLine(Offset(x, pancarta.top), Offset(x, h * 0.035), Paint()
      ..color = const Color(0xFF1A1A1A)
      ..strokeWidth = 1);
  }
  // Las gradas: escalones de cemento con la gente sentada a huecos.
  final Random rnd = Random(31);
  for (int fila = 0; fila < 4; fila++) {
    final double y = h * (0.33 + fila * 0.058);
    canvas.drawRect(Rect.fromLTRB(-margen, y, w + margen, y + h * 0.058),
        _vertical(const [Color(0xFF7A746A), Color(0xFF35322D)], y, y + h * 0.058, const [0, 0.35]));
    final double radio = h * 0.011 + fila * 0.5;
    for (double x = -margen + rnd.nextDouble() * 20; x < w + margen; x += radio * 3.6) {
      final int ropa = rnd.nextInt(_ropas.length), piel = rnd.nextInt(_carnes.length);
      if (rnd.nextDouble() > 0.42) continue;
      _persona(canvas, Offset(x, y - radio * 2.3 + rnd.nextDouble() * 2), radio, _ropas[ropa], _carnes[piel],
          movil: rnd.nextDouble() < 0.07);
    }
  }
  // El parqué, con las líneas de la pista.
  canvas.drawRect(Rect.fromLTRB(-margen, zocalo, w + margen, h + margen),
      _vertical(const [Color(0xFF6E4C2C), Color(0xFFA1764A), Color(0xFF52361E)], zocalo, h + margen, const [0, 0.35, 1]));
  final Paint junta = Paint()
    ..color = Colors.black.withValues(alpha: 0.22)
    ..strokeWidth = 1;
  for (double x = -margen; x < w + margen; x += w * 0.055) {
    canvas.drawLine(Offset(x, zocalo), Offset(w / 2 + (x - w / 2) * 1.8, h + margen), junta);
  }
  canvas.drawLine(Offset(-margen, zocalo + h * 0.025), Offset(w + margen, zocalo + h * 0.025), Paint()
    ..color = Colors.white.withValues(alpha: 0.35)
    ..strokeWidth = 2);
  canvas.drawLine(Offset(-margen, zocalo), Offset(w + margen, zocalo), Paint()
    ..color = const Color(0xFF1C1A17)
    ..strokeWidth = 3);
  // Las lámparas del techo y dos focos de alquiler.
  for (final double x in [w * 0.22, w * 0.5, w * 0.78]) {
    final Offset l = Offset(x, h * 0.05);
    _halo(canvas, l, w * 0.16, const Color(0xFFFFF4D6).withValues(alpha: 0.2));
    canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: l, width: w * 0.055, height: h * 0.012), const Radius.circular(2)),
        Paint()..color = const Color(0xFFFFF8E2));
  }
  for (final double x in [w * 0.035, w * 0.965]) {
    canvas.drawLine(Offset(x, zocalo + h * 0.03), Offset(x, h * 0.18), Paint()
      ..color = const Color(0xFF111114)
      ..strokeWidth = 3);
    _halo(canvas, Offset(x, h * 0.18), 30, const Color(0xFFFFF1C8).withValues(alpha: 0.55));
    canvas.drawRect(Rect.fromCenter(center: Offset(x, h * 0.18), width: 16, height: 11), Paint()..color = const Color(0xFFFFF6DA));
  }
}

/// La calle: de noche, un muro de ladrillo con pintadas, una persiana, la
/// farola y el cemento. La gente y las vallas van con [pintarCorro].
void pintarCalleDeFondo(Canvas canvas, Size s, double suelo, double margen, Recinto r) {
  final double w = s.width, h = s.height;
  final Rect todo = (Offset.zero & s).inflate(margen);
  final double pie = h * 0.56;
  // El cielo y los bloques de detrás.
  final double muro = h * 0.08;
  canvas.drawRect(todo, _vertical(const [Color(0xFF05070F), Color(0xFF121A2E), Color(0xFF1F2438)], -margen, muro));
  final Random rnd = Random(17);
  for (double x = -margen; x < w + margen;) {
    final double ancho = w * (0.14 + rnd.nextDouble() * 0.1), alto = h * (0.03 + rnd.nextDouble() * 0.07);
    final double techo = muro - alto;
    canvas.drawRect(Rect.fromLTWH(x, techo, ancho - 3, alto), Paint()..color = const Color(0xFF0B0D16));
    for (double vx = x + 6; vx < x + ancho - 10; vx += 11) {
      for (double vy = techo + 5; vy < muro - 6; vy += 11) {
        if (rnd.nextDouble() < 0.14) {
          canvas.drawRect(Rect.fromLTWH(vx, vy, 4, 5), Paint()..color = const Color(0xFFE0B45C).withValues(alpha: 0.75));
        }
      }
    }
    x += ancho;
  }
  // El muro de ladrillo.
  canvas.drawRect(Rect.fromLTRB(-margen, muro, w + margen, pie), Paint()..color = const Color(0xFF241712));
  final double alto = h * 0.022, ancho = w * 0.07;
  int fila = 0;
  for (double y = muro + 2; y < pie; y += alto, fila++) {
    for (double x = -margen - (fila.isOdd ? ancho / 2 : 0); x < w + margen; x += ancho) {
      final double v = rnd.nextDouble();
      canvas.drawRect(Rect.fromLTWH(x + 1, y + 1, ancho - 2, alto - 2),
          Paint()..color = Color.lerp(const Color(0xFF4A2418), const Color(0xFF7A3B26), v)!);
    }
  }
  canvas.drawRect(Rect.fromLTRB(-margen, muro - h * 0.012, w + margen, muro + h * 0.006),
      Paint()..color = const Color(0xFF3A3A40));
  // La persiana de un garaje.
  final Rect persiana = Rect.fromLTRB(w * 0.66, h * 0.29, w * 0.93, pie);
  canvas.drawRect(persiana, Paint()..color = const Color(0xFF565B63));
  for (double y = persiana.top; y < persiana.bottom; y += h * 0.016) {
    canvas.drawLine(Offset(persiana.left, y), Offset(persiana.right, y), Paint()
      ..color = const Color(0xFF2C2F35)
      ..strokeWidth = 1.6);
  }
  // Las pintadas: manchas de espray y las siglas a lo grande.
  void espray(Offset c, double rx, Color color) {
    final Path p = Path()..moveTo(c.dx - rx, c.dy);
    for (int i = 1; i <= 9; i++) {
      final double a = pi + i * 2 * pi / 9, k = 0.7 + rnd.nextDouble() * 0.55;
      p.lineTo(c.dx + cos(a) * rx * k, c.dy + sin(a) * rx * 0.45 * k);
    }
    canvas.drawPath(p..close(), Paint()..color = color.withValues(alpha: 0.7));
  }

  espray(Offset(w * 0.2, h * 0.14), w * 0.13, const Color(0xFF1FA7A0));
  espray(Offset(w * 0.3, h * 0.17), w * 0.09, const Color(0xFFC2367E));
  espray(Offset(w * 0.8, h * 0.19), w * 0.09, const Color(0xFFD9A21B));
  canvas.save();
  canvas.translate(w * 0.25, h * 0.145);
  canvas.rotate(-0.08);
  _texto(canvas, r.siglas, const Offset(2, 2), w * 0.24, const Color(0xFF0A0A0C), espaciado: 1);
  _texto(canvas, r.siglas, Offset.zero, w * 0.24, const Color(0xFFF2F2F2), espaciado: 1);
  canvas.restore();
  // El cemento.
  canvas.drawRect(Rect.fromLTRB(-margen, pie, w + margen, h + margen),
      _vertical(const [Color(0xFF34343A), Color(0xFF55545A), Color(0xFF1E1E22)], pie, h + margen, const [0, 0.3, 1]));
  for (int i = 0; i < 260; i++) {
    final Offset p = Offset(-margen + rnd.nextDouble() * (w + 2 * margen), pie + rnd.nextDouble() * (h - pie + margen));
    canvas.drawCircle(p, 0.5 + rnd.nextDouble() * 1.3, Paint()..color = Colors.black.withValues(alpha: 0.25));
  }
  canvas.drawLine(Offset(-margen, pie), Offset(w + margen, pie), Paint()
    ..color = const Color(0xFF0C0C0E)
    ..strokeWidth = 4);
  // La farola, que es la única luz.
  final double fx = w * 0.53, fy = h * 0.07;
  final Path haz = Path()
    ..moveTo(fx - 7, fy)
    ..lineTo(fx + 7, fy)
    ..lineTo(w * 0.86, suelo)
    ..lineTo(w * 0.14, suelo)
    ..close();
  canvas.drawPath(haz, _vertical([const Color(0xFFFFC56B).withValues(alpha: 0.2), const Color(0xFFFFC56B).withValues(alpha: 0.03)], fy, suelo));
  canvas.drawLine(Offset(w * 0.6, pie), Offset(w * 0.6, fy - 4), Paint()
    ..color = const Color(0xFF15161A)
    ..strokeWidth = 4);
  canvas.drawLine(Offset(w * 0.6, fy - 4), Offset(fx, fy - 4), Paint()
    ..color = const Color(0xFF15161A)
    ..strokeWidth = 3);
  _halo(canvas, Offset(fx, fy), 44, const Color(0xFFFFCB78).withValues(alpha: 0.7));
  canvas.drawOval(Rect.fromCenter(center: Offset(fx, fy), width: 18, height: 8), Paint()..color = const Color(0xFFFFF0C8));
}

/// Lo que la UFA y la PFC ponen por encima del pabellón de siempre.
void pintarGala(Canvas canvas, Size s, double suelo, double margen, Recinto r) {
  final double w = s.width, h = s.height;
  final Rect todo = (Offset.zero & s).inflate(margen);
  if (r.tipo == TipoDeArena.decagono) {
    // Todo el pabellón, en azul y violeta.
    canvas.drawRect(todo, Paint()
      ..blendMode = BlendMode.color
      ..color = const Color(0xFF2743B8).withValues(alpha: 0.75));
    for (final double x in [w * 0.04, w * 0.13, w * 0.87, w * 0.96]) {
      final Color color = x < w / 2 ? const Color(0xFF3FE0FF) : const Color(0xFFB65CFF);
      _halo(canvas, Offset(x, h * 0.3), w * 0.09, color.withValues(alpha: 0.3));
      canvas.drawLine(Offset(x, h * 0.13), Offset(x, h * 0.48), Paint()
        ..color = color
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round);
    }
  }
  if (r.tipo != TipoDeArena.estelar) return;
  // Las pantallas gigantes a los lados y el marcador colgado del techo.
  void pantalla(Rect p, String texto) {
    canvas.drawRect(p.inflate(3), Paint()..color = const Color(0xFF050507));
    canvas.drawRect(p, _vertical(const [Color(0xFF3A0A10), Color(0xFFA5101F), Color(0xFF24060A)], p.top, p.bottom));
    _texto(canvas, texto, p.center, p.width * 0.8, Colors.white);
    for (double y = p.top + 2; y < p.bottom; y += 3) {
      canvas.drawLine(Offset(p.left, y), Offset(p.right, y), Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..strokeWidth = 1);
    }
  }

  final String siglas = r.siglas.isEmpty ? 'BESTAR' : r.siglas;
  for (final double x in [w * 0.12, w * 0.88]) {
    _halo(canvas, Offset(x, h * 0.215), w * 0.2, const Color(0xFFFF4050).withValues(alpha: 0.18));
    pantalla(Rect.fromCenter(center: Offset(x, h * 0.215), width: w * 0.2, height: h * 0.11), siglas);
  }
  final Rect marcador = Rect.fromCenter(center: Offset(w / 2, h * 0.115), width: w * 0.3, height: h * 0.085);
  for (final double x in [marcador.left + 8, marcador.right - 8]) {
    canvas.drawLine(Offset(x, -margen), Offset(x, marcador.top), Paint()
      ..color = const Color(0xFF35353B)
      ..strokeWidth = 1.5);
  }
  _halo(canvas, marcador.center, w * 0.26, Colors.white.withValues(alpha: 0.1));
  pantalla(marcador, siglas);
}

// ═══════════════════════════════════════════════════════════════════════════
// La jaula (en alturas de luchador: de pie mide 1, el suelo es y = 0)
// ═══════════════════════════════════════════════════════════════════════════

class _Estilo {
  const _Estilo({
    this.lados = 8,
    required this.lona,
    required this.logo,
    required this.canto,
    required this.tira,
    required this.almohada,
    required this.borde,
    required this.larguero,
    required this.banda,
    this.luz = Marca.oroClaro,
    this.emblemas = false,
  });

  final int lados;
  final List<Color> lona, almohada, canto;
  final Color logo, tira, borde, larguero, banda, luz;
  final bool emblemas;
}

_Estilo _estiloDe(TipoDeArena t) => switch (t) {
      TipoDeArena.estelar => const _Estilo(
          lona: [Color(0xFF8E8A92), Color(0xFF716D75), Color(0xFF47444B)],
          logo: Color(0xFF17161B),
          canto: [Color(0xFF15151A), Color(0xFF050507)],
          tira: Color(0xFFFF2C3F),
          almohada: [Color(0xFF1C1C22), Color(0xFF07070A)],
          borde: Colors.white,
          larguero: Color(0xFF15151A),
          banda: Color(0xFFD6202F),
          luz: Colors.white,
        ),
      TipoDeArena.decagono => const _Estilo(
          lados: 10,
          lona: [Color(0xFF2A3054), Color(0xFF181C36), Color(0xFF0A0C1A)],
          logo: Color(0xFF52E5FF),
          canto: [Color(0xFF12163A), Color(0xFF05060F)],
          tira: Color(0xFF3FE0FF),
          almohada: [Color(0xFF161B4A), Color(0xFF080A1C)],
          borde: Color(0xFFB65CFF),
          larguero: Color(0xFF2636A0),
          banda: Color(0xFF3FE0FF),
          luz: Color(0xFF9FD8FF),
        ),
      TipoDeArena.pabellon => const _Estilo(
          lona: [Color(0xFF8A8C90), Color(0xFF6C6E73), Color(0xFF494B50)],
          logo: Color(0xFF15161A),
          canto: [Color(0xFF26262B), Color(0xFF121214)],
          tira: Color(0x00000000),
          almohada: [Color(0xFF23427C), Color(0xFF122450)],
          borde: Color(0xFFC9CCD2),
          larguero: Color(0xFF2A4E92),
          banda: Color(0xFFC9CCD2),
          luz: Colors.white,
        ),
      _ => const _Estilo(
          lona: [Color(0xFF4A3E42), Color(0xFF2B2126), Color(0xFF140C10)],
          logo: Marca.oro,
          canto: [Color(0xFF1A1014), Color(0xFF070305)],
          tira: Marca.fuego,
          almohada: [Color(0xFF241419), Color(0xFF0B0507)],
          borde: Marca.oro,
          larguero: AppColors.cageRed,
          banda: Marca.oro,
          emblemas: true,
        ),
    };

/// Un óvalo de luz con el borde difuminado.
void _ovalo(Canvas c, Rect r, Color color) {
  c.save();
  c.translate(r.center.dx, r.center.dy);
  c.scale(1, r.height / r.width);
  final double radio = r.width / 2;
  c.drawCircle(
      Offset.zero,
      radio,
      Paint()
        ..shader = ui.Gradient.radial(
            Offset.zero, radio, [color, color.withValues(alpha: color.a * 0.5), color.withValues(alpha: 0)], const [0, 0.6, 1]));
  c.restore();
}

final List<Offset> _alambres = [
  for (double x = -3.2; x < 3.2; x += 0.07) ...[
    Offset(x, -1.6), Offset(x + 1.8, 0.4),
    Offset(x, -1.6), Offset(x - 1.8, 0.4),
  ],
];
final List<Offset> _alambresSombra = [for (final p in _alambres) p + const Offset(0.004, 0.006)];

/// La lona y la reja de una velada de MMA. En la calle no hay ni una ni otra:
/// [pintarCorro].
void pintarJaula(Canvas canvas, Recinto r,
    {required double radio, required double aplaste, required double alto, required PintaEmblema emblema}) {
  if (r.tipo == TipoDeArena.calle) {
    pintarCorro(canvas, radio: radio, aplaste: aplaste);
    return;
  }
  final _Estilo e = _estiloDe(r.tipo);
  final int n = e.lados;
  Offset vertice(int i) {
    final double a = (180 / n + 360 / n * i) * pi / 180;
    return Offset(cos(a) * radio, sin(a) * radio * aplaste);
  }

  final List<Offset> v = [for (int i = 0; i < n; i++) vertice(i)];
  // Los de delante y, de la esquina de delante a la izquierda, los de detrás.
  final List<Offset> delante = v.sublist(0, n ~/ 2);
  final List<Offset> abajo = [for (int i = n ~/ 2 - 1; i <= n; i++) v[i % n]];

  // El canto de la plataforma.
  canvas.drawPath(
    Path()..addPolygon([...delante, for (final p in delante.reversed) p + const Offset(0, 0.1)], true),
    _vertical(e.canto, 0.1, 0.46),
  );
  final Path lona = Path()..addPolygon(v, true);
  canvas.drawPath(
    lona,
    Paint()
      // En la de siempre, un foco en el centro; en las demás, la lona entera.
      ..shader = r.tipo == TipoDeArena.arena
          ? ui.Gradient.radial(Offset.zero, radio * aplaste, e.lona, const [0, 0.55, 1])
          : ui.Gradient.radial(Offset.zero, radio, e.lona, const [0, 0.55, 1], TileMode.clamp,
              (Matrix4.identity()..scaleByDouble(1.0, aplaste, 1.0, 1.0)).storage),
  );
  _ovalo(canvas, const Rect.fromLTRB(-1.3, -0.32, 1.3, 0.32), e.luz.withValues(alpha: 0.13));
  // Lo pintado en la lona, tumbado en el suelo.
  Path poligono(Offset c, double rr) => Path()
    ..addPolygon([
      for (int i = 0; i < n; i++)
        c + Offset(cos((180 / n + 360 / n * i) * pi / 180), sin((180 / n + 360 / n * i) * pi / 180)) * rr
    ], true);
  canvas.save();
  canvas.scale(1, aplaste);
  canvas.drawPath(poligono(Offset.zero, 0.5), Paint()..color = Marca.tinta.withValues(alpha: 0.2));
  for (final (double rr, double alfa, double grueso) in const [(0.5, 0.45, 0.035), (0.44, 0.2, 0.015), (1.42, 0.16, 0.02)]) {
    canvas.drawPath(
      poligono(Offset.zero, rr),
      Paint()
        ..color = e.logo.withValues(alpha: alfa)
        ..style = PaintingStyle.stroke
        ..strokeWidth = grueso,
    );
  }
  for (final double x in const [-1.1, 1.1]) {
    canvas.drawPath(poligono(Offset(x, 0.12), 0.2), Paint()
      ..color = e.logo.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.025);
  }
  final TextPainter letrero = TextPainter(
    text: TextSpan(
        text: r.siglas.isEmpty ? 'BESTAR' : r.siglas,
        style: AppTheme.display(size: 40, color: e.logo.withValues(alpha: 0.5), spacing: 4)),
    textDirection: TextDirection.ltr,
  )..layout();
  canvas.scale(min(0.6 / letrero.width, 0.26 / letrero.height));
  letrero.paint(canvas, Offset(-letrero.width / 2, -letrero.height / 2));
  canvas.restore();
  // La línea de dentro y el borde de delante, con su tira de luz.
  canvas.drawPath(
    Path()..addPolygon([for (final p in v) p * 0.93], true),
    Paint()
      ..color = e.logo.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.01,
  );
  canvas.drawPoints(ui.PointMode.polygon, delante, Paint()
    ..color = AppColors.borderStrong
    ..strokeWidth = 0.035
    ..strokeCap = StrokeCap.round);
  if (e.tira.a > 0) {
    final List<Offset> tira = [for (final p in delante) p + const Offset(0, 0.05)];
    if (r.tipo != TipoDeArena.arena) {
      // El suelo de leds que rodea la jaula.
      canvas.drawPoints(ui.PointMode.polygon, tira, Paint()
        ..color = e.tira.withValues(alpha: 0.3)
        ..strokeWidth = 0.09
        ..strokeCap = StrokeCap.round);
    }
    canvas.drawPoints(ui.PointMode.polygon, tira, Paint()
      ..color = e.tira.withValues(alpha: 0.85)
      ..strokeWidth = r.tipo == TipoDeArena.arena ? 0.012 : 0.03
      ..strokeCap = StrokeCap.round);
  }

  // ── La reja ──
  final List<Offset> arriba = [for (final p in abajo) p - Offset(0, alto)];
  final Path panel = Path()..addPolygon([...abajo, ...arriba.reversed], true);
  canvas.drawPath(panel, Paint()..color = Colors.black.withValues(alpha: 0.26));
  canvas.save();
  canvas.clipPath(panel);
  // La malla: el alambre en sombra y, encima, el brillo de los focos.
  canvas.drawPoints(ui.PointMode.lines, _alambresSombra, Paint()
    ..color = Colors.black.withValues(alpha: 0.35)
    ..strokeWidth = 0.009);
  canvas.drawPoints(
      ui.PointMode.lines,
      _alambres,
      Paint()
        ..shader = ui.Gradient.linear(Offset(-radio, 0), Offset(radio, 0), [
          AppColors.silver.withValues(alpha: 0.04),
          AppColors.silver.withValues(alpha: 0.19),
          AppColors.silver.withValues(alpha: 0.04),
        ], const [0, 0.5, 1])
        ..strokeWidth = 0.005);
  canvas.restore();
  // Las almohadillas de abajo.
  final List<Offset> tope = [for (final p in abajo) p - const Offset(0, 0.13)];
  canvas.drawPath(Path()..addPolygon([...abajo, ...tope.reversed], true), _vertical(e.almohada, -0.9, 0.2));
  canvas.drawPoints(ui.PointMode.polygon, tope, Paint()
    ..color = e.borde.withValues(alpha: 0.55)
    ..strokeWidth = 0.008);
  if (e.emblemas) {
    for (int i = 0; i < abajo.length - 1; i++) {
      emblema(canvas, (tope[i] + abajo[i + 1] + tope[i + 1] + abajo[i]) / 4, 0.05);
    }
  }
  // Los postes, acolchados, con su banda.
  for (int i = 0; i < abajo.length; i++) {
    final Offset b = abajo[i], t = arriba[i];
    canvas.drawLine(b, t, Paint()
      ..color = Marca.tinta
      ..strokeWidth = 0.072
      ..strokeCap = StrokeCap.round);
    canvas.drawLine(b, t, Paint()
      ..shader = ui.Gradient.linear(b - const Offset(0.03, 0), b + const Offset(0.03, 0),
          [Color.lerp(e.almohada.first, Colors.white, 0.1)!, e.almohada.first, e.almohada.last], const [0, 0.45, 1])
      ..strokeWidth = 0.056);
    canvas.drawLine(t + const Offset(0, 0.09), t + const Offset(0, 0.15), Paint()
      ..color = e.banda.withValues(alpha: 0.85)
      ..strokeWidth = 0.056);
  }
  // El larguero de arriba, con la luz encima.
  Paint linea(Color color, double grueso) => Paint()
    ..color = color
    ..strokeWidth = grueso
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas.drawPoints(ui.PointMode.polygon, arriba, linea(Marca.tinta, 0.078));
  canvas.drawPoints(ui.PointMode.polygon, arriba, linea(e.larguero.withValues(alpha: 0.92), 0.058));
  canvas.drawPoints(ui.PointMode.polygon, [for (final p in arriba) p - const Offset(0, 0.014)],
      linea(e.borde.withValues(alpha: 0.3), 0.012));
}

/// Uno del corro, de cuerpo entero, con el borde de la farola en la cabeza.
void _mironDeLaCalle(Canvas c, Offset pies, double talla, double r, Color ropa, Color piel,
    {required bool capucha, required bool movil}) {
  final Offset cabeza = pies - Offset(0, talla);
  final Paint pantalon = Paint()
    ..color = Color.lerp(ropa, Colors.black, 0.45)!
    ..strokeWidth = r * 1.15
    ..strokeCap = StrokeCap.round;
  for (final double lado in const [-1.0, 1.0]) {
    c.drawLine(pies + Offset(lado * r * 1.05, 0), pies + Offset(lado * r * 0.6, -talla * 0.46), pantalon);
  }
  final RRect tronco = RRect.fromRectAndRadius(
      Rect.fromLTRB(cabeza.dx - r * 1.75, cabeza.dy + r * 1.05, cabeza.dx + r * 1.75, pies.dy - talla * 0.4),
      Radius.circular(r * 1.2));
  final Paint borde = Paint()
    ..color = const Color(0xFFFFC56B).withValues(alpha: 0.3)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.008;
  c.drawRRect(tronco, Paint()..color = ropa);
  c.drawRRect(tronco, borde);
  if (capucha) c.drawCircle(cabeza + Offset(0, -r * 0.08), r * 1.3, Paint()..color = ropa);
  c.drawCircle(cabeza + Offset(0, capucha ? r * 0.2 : 0), capucha ? r * 0.8 : r, Paint()..color = piel);
  c.drawArc(Rect.fromCircle(center: cabeza, radius: capucha ? r * 1.28 : r), pi * 1.1, pi * 0.8, false, borde);
  if (movil) {
    final Offset m = cabeza + Offset(r * 1.9, -r * 0.3);
    c.drawLine(cabeza + Offset(r * 1.4, r * 2.4), m + Offset(0, r * 0.6), Paint()
      ..color = ropa
      ..strokeWidth = r * 0.65
      ..strokeCap = StrokeCap.round);
    c.drawRect(Rect.fromCenter(center: m, width: r * 0.85, height: r * 1.4), Paint()..color = const Color(0xFFCFE0FF));
  }
}

/// La pelea de la calle: sin jaula. Unas vallas naranjas y la gente haciendo
/// corro detrás, con la capucha puesta y el móvil en alto.
void pintarCorro(Canvas canvas, {required double radio, required double aplaste}) {
  final double fondo = -radio * aplaste - 0.03;
  // La luz de la farola en el suelo y lo que hay pintado a tiza.
  _ovalo(canvas, const Rect.fromLTRB(-1.5, -0.4, 1.5, 0.45), const Color(0xFFFFC56B).withValues(alpha: 0.16));
  canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: radio * 1.55, height: radio * 1.55 * aplaste),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.012);
  final Random rnd = Random(41);
  for (int i = 0; i < 7; i++) {
    final Offset p = Offset((rnd.nextDouble() - 0.5) * 2.4, (rnd.nextDouble() - 0.5) * 0.5);
    _ovalo(canvas, Rect.fromCenter(center: p, width: 0.1 + rnd.nextDouble() * 0.2, height: 0.04),
        Colors.black.withValues(alpha: 0.4));
  }
  // La gente, de pie detrás de las vallas: dos filas, con huecos para que se
  // vea el muro.
  for (final (double talla, double r, double paso, double sombra) in const [
    (0.8, 0.048, 0.27, 0.3),
    (0.7, 0.056, 0.33, 0.1),
  ]) {
    for (double x = -1.66 + rnd.nextDouble() * 0.2; x < 1.68; x += paso * (0.75 + rnd.nextDouble() * 0.55)) {
      final int ropa = rnd.nextInt(_ropas.length), piel = rnd.nextInt(_carnes.length);
      _mironDeLaCalle(canvas, Offset(x, fondo), talla * (0.9 + rnd.nextDouble() * 0.18), r,
          Color.lerp(_ropas[ropa], Colors.black, sombra)!, Color.lerp(_carnes[piel], Colors.black, sombra)!,
          capucha: rnd.nextDouble() < 0.55, movil: rnd.nextDouble() < 0.22);
    }
  }
  // Las vallas: al fondo y, a los lados, viniendo hacia delante.
  void valla(Offset a, Offset b, double alto) {
    final Paint tubo = Paint()
      ..color = const Color(0xFFE5701F)
      ..strokeWidth = 0.028
      ..strokeCap = StrokeCap.round;
    final Paint barrote = Paint()
      ..color = const Color(0xFFB9561A)
      ..strokeWidth = 0.014;
    final Offset arriba = Offset(0, -alto);
    final int barrotes = ((b - a).distance / 0.07).round();
    for (int i = 1; i < barrotes; i++) {
      final Offset p = Offset.lerp(a, b, i / barrotes)!;
      canvas.drawLine(p - const Offset(0, 0.07), p + arriba, barrote);
    }
    canvas.drawLine(a + arriba, b + arriba, tubo);
    canvas.drawLine(a - const Offset(0, 0.07), b - const Offset(0, 0.07), tubo);
    canvas.drawLine(a, a + arriba, tubo);
    canvas.drawLine(b, b + arriba, tubo);
  }

  for (double x = -1.32; x < 1.3; x += 0.66) {
    valla(Offset(x + 0.012, fondo), Offset(x + 0.648, fondo), 0.4);
  }
  for (final double lado in const [-1.0, 1.0]) {
    valla(Offset(lado * 1.34, fondo), Offset(lado * 1.62, 0.12), 0.42);
  }
}
