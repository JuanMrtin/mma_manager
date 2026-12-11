// La app Prensa del móvil, con el aspecto de una app de noticias deportivas:
// cada noticia con su foto (pintada: el pabellón con el color del medio y sus
// peleadores, de `tool/imagenes`), el logo del medio, el antetítulo en
// color, el titular en negrita, la firma con el tiempo de lectura, las
// declaraciones destacadas, las cifras y lo que dicen otros medios. Aviso
// del jugador: "que las apps se parezcan a las que imitan".
//
// Los datos vienen de prensa.dart; aquí solo se pintan.
import 'dart:math';

import 'package:flutter/material.dart';

import '../medios.dart';
import '../phone/estilo_apps.dart';
import '../prensa.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../videos.dart';
import 'anim.dart';
import 'canal_ui.dart';
import 'imagenes_apps.dart';
import 'tx.dart';

Color colorDeImportancia(int i) => switch (i) {
      5 => AppColors.gold,
      4 => AppColors.warning,
      3 => AppColors.cornerBlue,
      _ => AppColors.muted,
    };

TextStyle _titular(double size, {Color color = NewsColors.texto}) =>
    AppTheme.body(size: size, color: color, weight: FontWeight.w800, height: 1.18).copyWith(fontStyle: FontStyle.normal);

/// Minutos de lectura de una noticia (unas 200 palabras por minuto).
int minutosDeLectura(Noticia n) =>
    max(1, (('${n.entradilla} ${n.cuerpo}').split(RegExp(r'\s+')).length / 200).ceil());

/// Cómo es el logo de cada medio: su icono, o sus letras, y su forma.
typedef _Logo = ({IconData? icono, String letras, bool octogono, bool red});

const Map<String, _Logo> _kLogos = {
  'ultimahora': (icono: Icons.bolt, letras: '', octogono: false, red: false),
  'lajaula': (icono: null, letras: 'LJ', octogono: false, red: true),
  'octagono': (icono: null, letras: 'O', octogono: true, red: false),
  'cuerpo': (icono: null, letras: 'C·C', octogono: false, red: false),
  'golpebajo': (icono: null, letras: 'GB', octogono: false, red: false),
  'datos': (icono: Icons.leaderboard_rounded, letras: '', octogono: false, red: false),
  'cagereport': (icono: null, letras: 'CR', octogono: false, red: true),
  'arena': (icono: Icons.live_tv_rounded, letras: '', octogono: false, red: false),
  'local': (icono: Icons.location_on_rounded, letras: '', octogono: false, red: false),
};

/// El logo de un medio: su color en degradado con su icono o sus letras (la
/// revista Octágono, en un octógono; los de la jaula, con su red).
class LogoDeMedio extends StatelessWidget {
  final String medioId;
  final double tam;
  const LogoDeMedio(this.medioId, {super.key, this.tam = 18});

  @override
  Widget build(BuildContext context) {
    // Los medios son creadores reales: su foto (lib/creadores.dart).
    final Creador? creador = creadorDe(kAliasDeMedio[medioId] ?? medioId);
    if (creador != null) return FotoDeCreador(creador, tam: tam);
    final Medio m = medioDe(medioId);
    final Color c = NewsColors.deMedio(medioId);
    final _Logo logo = _kLogos[medioId] ??
        (icono: null, letras: m.nombre.split(' ').where((w) => w.length > 2).map((w) => w[0]).take(2).join(), octogono: false, red: false);
    // Sobre un color claro (el amarillo de la tele), la tinta va oscura.
    final Color tinta = c.computeLuminance() > 0.5 ? const Color(0xFF1A1206) : Colors.white;
    final Gradient degradado = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color.lerp(c, Colors.white, 0.12)!, Color.lerp(c, Colors.black, 0.35)!],
    );
    final IconData? icono = logo.icono;
    // El logo pintado (tool/imagenes); si falta, el de vector.
    return SizedBox(
      width: tam,
      height: tam,
      child: imagenDeApp(context, 'assets/imagenes/medio_$medioId.webp', ancho: tam, alto: tam, siFalta: DecoratedBox(
        decoration: logo.octogono
            ? ShapeDecoration(gradient: degradado, shape: OctagonBorder(cut: tam * 0.28))
            : BoxDecoration(gradient: degradado, borderRadius: BorderRadius.circular(tam * 0.22)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(tam * 0.22),
          child: Stack(alignment: Alignment.center, children: [
            if (logo.red) CustomPaint(size: Size.square(tam), painter: _Red(tinta.withValues(alpha: 0.16), paso: tam * 0.3)),
            if (icono != null)
              Icon(icono, size: tam * 0.62, color: tinta)
            else
              Text(logo.letras.toUpperCase(),
                  style: AppTheme.display(size: tam * (logo.letras.length > 2 ? 0.34 : 0.5), color: tinta, spacing: -0.3)
                      .copyWith(height: 1)),
          ]),
        ),
      )),
    );
  }
}

/// Quien firma una pieza: su cara ilustrada, o el logo del medio si firma la
/// redacción.
class FirmaDeNoticia extends StatelessWidget {
  final Noticia n;
  final double tam;
  const FirmaDeNoticia(this.n, {super.key, this.tam = 32});

  @override
  Widget build(BuildContext context) {
    final Creador? creador = creadorDeFirma(n.firma) ?? creadorDe(kAliasDeMedio[n.medio] ?? n.medio);
    if (creador != null) return FotoDeCreador(creador, tam: tam);
    if (n.firma.isEmpty || n.firma.startsWith('Redacción') || n.firma.startsWith('Equipo')) {
      return LogoDeMedio(n.medio, tam: tam);
    }
    return CaraDePersona(n.firma, tam: tam, color: NewsColors.deMedio(n.medio));
  }
}

/// Quien firma, como se enseña: las piezas guardadas de los medios de antes
/// (con firmas inventadas) salen con la firma del creador que ocupa su sitio.
String firmaDeLaNoticia(Noticia n) {
  if (n.firma.isEmpty || n.firma.startsWith('Redacción') || n.firma.startsWith('Equipo')) return n.firma;
  return (creadorDeFirma(n.firma) ?? creadorDe(kAliasDeMedio[n.medio] ?? n.medio))?.firma ?? n.firma;
}

/// El nombre del medio con su logo.
class EtiquetaMedio extends StatelessWidget {
  final String medioId;
  final double tam;
  const EtiquetaMedio(this.medioId, {super.key, this.tam = 16});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        LogoDeMedio(medioId, tam: tam),
        const SizedBox(width: 6),
        Flexible(
          child: Tx(medioDe(medioId).nombre,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: tam * 0.78, color: NewsColors.texto, weight: FontWeight.w700)
                  .copyWith(fontStyle: FontStyle.normal)),
        ),
      ]);
}

/// La "foto" de una noticia: la red de la jaula bajo el color del medio y
/// sus peleadores ilustrados (los mismos del resumen de la pelea): en la
/// crónica, el que gana con los brazos en alto y el otro tocado; en la
/// previa, cara a cara; en lo demás, el protagonista. Sin fotos reales.
class FotoDeNoticia extends StatelessWidget {
  final Noticia n;
  final double alto;
  final bool conIcono;
  const FotoDeNoticia(this.n, {super.key, this.alto = 180, this.conIcono = true});

  IconData get _icono => switch (n.tipo) {
        'cronica' => n.antetitulo.contains('CAMPE') || n.antetitulo.contains('TÍTULO') ? Icons.emoji_events : Icons.sports_mma,
        'previa' => Icons.event,
        'fichaje' => Icons.draw,
        'exclusiva' => Icons.mic,
        'columna' => Icons.edit_note,
        _ => Icons.bolt,
      };

  @override
  Widget build(BuildContext context) {
    final Color c = NewsColors.deMedio(n.medio);
    // Las noticias de antes no guardan de quién van: el peleador sale del titular.
    final String uno = n.quien.isNotEmpty ? n.quien.first : peleadorDeLaImagen('', n.numero);
    final String? otro = n.quien.length > 1 && (n.tipo == 'cronica' || n.tipo == 'previa') ? n.quien[1] : null;
    final bool empate = n.antetitulo == 'EMPATE';
    final bool gana = n.tipo == 'cronica' && !empate;
    return RepaintBoundary(
      child: SizedBox(
        height: alto,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(alto > 100 ? 12 : 8),
          child: Builder(builder: (context) {
            return Stack(fit: StackFit.expand, children: [
              if (n.medio == kIdMmarc)
                PortadaDeMmarc(alto: alto, peleador: alto > 100 ? uno : null)
              else ...[
                // En la crónica, el que gana con los brazos en alto; en la
                // previa, el cara a cara; en el fichaje, la firma.
                FotoDeEscena(
                    switch (n.tipo) {
                      'cronica' => gana ? Escena.celebra : Escena.golpe,
                      'previa' => Escena.careo,
                      'fichaje' => Escena.firma,
                      'exclusiva' => Escena.prensa,
                      _ => n.numero.isEven ? Escena.entreno : Escena.guardia,
                    },
                    otro == null ? '$uno·${n.tipo}' : '$uno·$otro',
                    color: c,
                    espejo: n.numero.isOdd),
                // El suelo, oscuro, para que el texto de encima se lea.
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withValues(alpha: 0.5)],
                      stops: const [0.6, 1],
                    ),
                  ),
                ),
              ],
              if (conIcono)
                Align(
                  alignment: const Alignment(-0.82, -0.7),
                  child: Container(
                    padding: EdgeInsets.all(alto * 0.035),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
                    child: Icon(_icono, color: Colors.white.withValues(alpha: 0.9), size: alto * 0.13),
                  ),
                ),
            ]);
          }),
        ),
      ),
    );
  }
}

/// La red de la jaula: rombos.
class _Red extends CustomPainter {
  final Color color;
  final double paso;
  const _Red(this.color, {this.paso = 14});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = -size.height; x < size.width; x += paso) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), p);
      canvas.drawLine(Offset(x + size.height, 0), Offset(x, size.height), p);
    }
  }

  @override
  bool shouldRepaint(covariant _Red old) => old.color != color || old.paso != paso;
}

/// El antetítulo en el color de la sección.
class _Antetitulo extends StatelessWidget {
  final Noticia n;
  final double tam;
  const _Antetitulo(this.n, {this.tam = 11});

  @override
  Widget build(BuildContext context) {
    if (n.antetitulo.isEmpty) return const SizedBox.shrink();
    final Color c = n.tipo == 'exclusiva' ? NewsColors.exclusiva : NewsColors.deMedio(n.medio);
    return Tx(n.antetitulo.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTheme.body(size: tam, color: c, weight: FontWeight.w800).copyWith(letterSpacing: 0.6, fontStyle: FontStyle.normal));
  }
}

/// La noticia principal, grande, arriba del todo.
class PortadaNoticia extends StatelessWidget {
  final Noticia n;
  final VoidCallback onTap;

  /// Cuándo, ya escrito ("Hoy", "3 abr 2026"); si no, la fecha.
  final String? cuando;
  const PortadaNoticia({super.key, required this.n, required this.onTap, this.cuando});

  @override
  Widget build(BuildContext context) => MarcaAlApoyar(forma: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), child: InkWell(
        key: const Key('portadaPrensa'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            FotoDeNoticia(n),
            const SizedBox(height: 10),
            _Antetitulo(n, tam: 11.5),
            const SizedBox(height: 4),
            Tx(n.titular, style: _titular(21)),
            if (n.entradilla.isNotEmpty) ...[
              const SizedBox(height: 6),
              Tx(n.entradilla,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 13, color: NewsColors.secundario, height: 1.4)),
            ],
            const SizedBox(height: 8),
            Row(children: [
              Flexible(child: EtiquetaMedio(n.medio)),
              Flexible(
                child: Text('  ·  ${cuando ?? n.fecha}',
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: NewsColors.secundario)),
              ),
            ]),
          ]),
        ),
      ));
}

/// Una noticia en la lista: el texto a la izquierda y su foto pequeña a la
/// derecha. Las breves, sin foto, se leen enteras en la lista.
class FilaNoticia extends StatelessWidget {
  final Noticia n;
  final bool nueva;
  final VoidCallback? onTap;
  final String? cuando;
  const FilaNoticia({super.key, required this.n, required this.nueva, this.onTap, this.cuando});

  @override
  Widget build(BuildContext context) {
    final bool breve = n.tipo == 'breve' || n.cuerpo.isEmpty && n.entradilla.isEmpty;
    return MarcaAlApoyar(child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: NewsColors.divisor))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (nueva)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 6),
                    decoration: const BoxDecoration(color: NewsColors.directo, shape: BoxShape.circle),
                  ),
                Flexible(child: _Antetitulo(n, tam: 10.5)),
              ]),
              const SizedBox(height: 3),
              Tx(n.titular,
                  maxLines: breve ? 4 : 3,
                  overflow: TextOverflow.ellipsis,
                  style: breve
                      ? AppTheme.body(size: 14, color: NewsColors.texto, weight: FontWeight.w600, height: 1.3)
                      : _titular(15)),
              if (breve && n.cuerpo.isNotEmpty) ...[
                const SizedBox(height: 4),
                Tx(n.cuerpo, style: AppTheme.body(size: 12.5, color: NewsColors.secundario, height: 1.35)),
              ],
              const SizedBox(height: 6),
              Row(children: [
                Flexible(child: EtiquetaMedio(n.medio, tam: 14)),
                Flexible(
                  child: Text('  ·  ${cuando ?? n.fecha}',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11, color: NewsColors.secundario)),
                ),
              ]),
            ]),
          ),
          if (!breve) ...[
            const SizedBox(width: 12),
            SizedBox(width: 84, child: FotoDeNoticia(n, alto: 84)),
          ],
        ]),
      ),
    ));
  }
}

/// La noticia entera: medio, firma, foto, texto con las declaraciones
/// destacadas, cifras, lo que dicen otros medios y más noticias.
class PaginaNoticia extends StatelessWidget {
  final Noticia n;

  /// Otras noticias para seguir leyendo, y cómo abrirlas.
  final List<Noticia> mas;
  final void Function(Noticia)? abrir;
  const PaginaNoticia({super.key, required this.n, this.mas = const [], this.abrir});

  @override
  Widget build(BuildContext context) {
    final Medio medio = medioDe(n.medio);
    final Color c = NewsColors.deMedio(n.medio);
    final List<String> parrafos = n.cuerpo.split('\n\n').where((p) => p.trim().isNotEmpty).toList();
    return Scaffold(
      backgroundColor: NewsColors.fondo,
      appBar: AppBar(
        backgroundColor: NewsColors.fondo,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Row(children: [
          LogoDeMedio(n.medio, tam: 26),
          const SizedBox(width: 8),
          Flexible(
            child: Tx(medio.nombre.toUpperCase(),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 17, color: c, spacing: 1)),
          ),
        ]),
      ),
      body: ListView(
        key: const Key('paginaNoticia'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          _Antetitulo(n, tam: 12),
          const SizedBox(height: 6),
          Tx(n.titular, style: _titular(24)),
          if (n.entradilla.isNotEmpty) ...[
            const SizedBox(height: 10),
            Tx(n.entradilla, style: AppTheme.body(size: 15, color: NewsColors.secundario, height: 1.45, weight: FontWeight.w500)),
          ],
          const SizedBox(height: 14),
          Row(children: [
            FirmaDeNoticia(n),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${traducir('Por')} ${firmaDeLaNoticia(n)}',
                    style: AppTheme.body(size: 13, color: NewsColors.texto, weight: FontWeight.w700)),
                Text('${n.fecha}  ·  ${minutosDeLectura(n)} ${traducir('min de lectura')}',
                    style: AppTheme.body(size: 11.5, color: NewsColors.secundario)),
              ]),
            ),
          ]),
          const SizedBox(height: 14),
          FotoDeNoticia(n, alto: 190),
          const SizedBox(height: 18),
          for (final (i, p) in parrafos.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _esCita(p)
                  ? Container(
                      padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                      decoration: BoxDecoration(border: Border(left: BorderSide(color: c, width: 3))),
                      child: Tx(p,
                          style: AppTheme.body(size: 16.5, color: NewsColors.texto, height: 1.45, weight: FontWeight.w600)
                              .copyWith(fontStyle: FontStyle.italic)),
                    )
                  : Tx(p,
                      style: AppTheme.body(
                          size: 15.5, color: NewsColors.texto, height: 1.6, weight: i == 0 ? FontWeight.w500 : FontWeight.w400)),
            ),
          if (n.cifras.isNotEmpty) ...[
            const SizedBox(height: 6),
            _Seccion('Cifras', c),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: NewsColors.tarjeta, borderRadius: BorderRadius.circular(12)),
              child: Wrap(spacing: 18, runSpacing: 12, children: [
                for (final s in n.cifras)
                  Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Tx(s[1], style: AppTheme.stat(size: 19, color: NewsColors.texto)),
                    Tx(s[0].toUpperCase(), style: AppTheme.label(size: 9, color: NewsColors.secundario)),
                  ]),
              ]),
            ),
          ],
          if (n.reacciones.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Seccion('Lo que dicen otros medios', c),
            for (final r in n.reacciones)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
                decoration: BoxDecoration(color: NewsColors.tarjeta, borderRadius: BorderRadius.circular(12)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Flexible(child: EtiquetaMedio(r.medio, tam: 18)),
                    const SizedBox(width: 6),
                    Icon(r.postura > 0 ? Icons.thumb_up : (r.postura < 0 ? Icons.thumb_down : Icons.bar_chart),
                        size: 14,
                        color: r.postura > 0 ? AppColors.success : (r.postura < 0 ? AppColors.danger : NewsColors.secundario)),
                  ]),
                  const SizedBox(height: 6),
                  Tx(r.linea, style: AppTheme.body(size: 13.5, color: NewsColors.texto, height: 1.4)),
                ]),
              ),
          ],
          if (mas.isNotEmpty) ...[
            const SizedBox(height: 20),
            _Seccion('Más noticias', c),
            for (final x in mas.take(4)) FilaNoticia(n: x, nueva: false, onTap: abrir == null ? null : () => abrir!(x)),
          ],
        ],
      ),
    );
  }

  static bool _esCita(String p) => p.startsWith('«') || p.startsWith('"');
}

class _Seccion extends StatelessWidget {
  final String texto;
  final Color color;
  const _Seccion(this.texto, this.color);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(children: [
          Container(width: 4, height: 16, color: color),
          const SizedBox(width: 8),
          Expanded(child: Tx(texto, style: _titular(16))),
        ]),
      );
}
