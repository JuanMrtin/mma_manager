// La tarjeta para compartir: tu peleador con los brazos en alto, lo que ha
// ganado y el nombre del juego. Se ve en un diálogo y sale como imagen por la
// hoja de compartir del móvil.
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';

import '../crash_log.dart';
import '../sfx_service.dart';
import '../tarjeta_de_peleador.dart';
import 'en_casa_ui.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import '../traduccion/traducir.dart';
import '../vitrina.dart' show Ambito, TipoDePieza;
import 'aviso_movil.dart';
import 'cinturon_ui.dart' show dibujarPiezaDeCine;
import 'figura_de_cine.dart';
import 'kit.dart';
import 'resumen_animado.dart';
import 'tx.dart';

const double _ancho = 300, _alto = 430;

/// Por dónde sale la imagen. Las pruebas ponen la suya para mirarla.
Future<void> Function(Uint8List png, Rect? origen) enviarTarjeta = _porLaHoja;

Future<void> _porLaHoja(Uint8List png, Rect? origen) async {
  await SharePlus.instance.share(ShareParams(
    files: [XFile.fromData(png, mimeType: 'image/png')],
    fileNameOverrides: const ['bestar_mma.png'],
    sharePositionOrigin: origen,
  ));
}

Future<void> abrirTarjetaDePeleador(BuildContext context, DatosDeTarjeta datos) =>
    showDialog<void>(context: context, builder: (_) => _DialogoDeTarjeta(datos));

class _DialogoDeTarjeta extends StatefulWidget {
  const _DialogoDeTarjeta(this.datos);
  final DatosDeTarjeta datos;

  @override
  State<_DialogoDeTarjeta> createState() => _DialogoDeTarjetaState();
}

class _DialogoDeTarjetaState extends State<_DialogoDeTarjeta> {
  final GlobalKey _foto = GlobalKey();
  bool _enviando = false;

  Future<void> _compartir() async {
    if (_enviando) return;
    final RenderObject? o = _foto.currentContext?.findRenderObject();
    if (o is! RenderRepaintBoundary || !o.hasSize) return;
    // En un iPad la hoja sale de un punto de la pantalla: sin él, no se abre.
    final Rect origen = Rect.fromCenter(center: o.localToGlobal(o.size.center(Offset.zero)), width: 1, height: 1);
    setState(() => _enviando = true);
    Haptics.confirma();
    try {
      // 1080 puntos de ancho: lo que piden las redes.
      final ui.Image imagen = await o.toImage(pixelRatio: 1080 / o.size.width);
      final ByteData? png = await imagen.toByteData(format: ui.ImageByteFormat.png);
      imagen.dispose();
      if (png != null) await enviarTarjeta(png.buffer.asUint8List(), origen);
    } catch (e, st) {
      CrashLog.record(e, st, source: 'tarjeta');
      if (mounted) avisar(context, traducir('No se ha podido compartir.'), icono: Icons.error_outline);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Flexible(
            child: FittedBox(
              child: SizedBox(
                width: _ancho,
                height: _alto,
                child: RepaintBoundary(key: _foto, child: TarjetaDePeleador(widget.datos)),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          BotonesDeDialogo(
            claveSi: const Key('enviarTarjeta'),
            si: 'Compartir',
            alSi: _enviando ? null : _compartir,
            claveNo: const Key('cerrarTarjeta'),
            no: 'Cerrar',
            alNo: () => Navigator.of(context).pop(),
          ),
        ]),
      );
}

/// La tarjeta, a 300 x 430 puntos.
class TarjetaDePeleador extends StatefulWidget {
  const TarjetaDePeleador(this.datos, {super.key});
  final DatosDeTarjeta datos;

  @override
  State<TarjetaDePeleador> createState() => _TarjetaDePeleadorState();
}

class _TarjetaDePeleadorState extends State<TarjetaDePeleador> {
  LuchadorDeCine? _figura;
  ui.Image? _cinto;

  @override
  void initState() {
    super.initState();
    _dibuja();
  }

  Future<void> _dibuja() async {
    final DatosDeTarjeta d = widget.datos;
    await cargarTexturasDeEscena(vestidos: d.deporte != null);
    if (!mounted) return;
    setState(() {
      _figura = luchadorDeEscena(d.nombre, AppTheme.skin.primary, PoseDeCine.victoria,
          alto: 720, aspecto: d.aspecto, deporte: d.deporte);
      if (d.campeon) {
        _cinto = dibujarPiezaDeCine(
          tipo: TipoDePieza.cinturon,
          ambito: d.interino ? Ambito.interino : Ambito.mundial,
          ancho: 560,
          org: d.org,
          siglas: d.siglas,
          peso: d.peso,
        );
      }
    });
  }

  @override
  void dispose() {
    _figura?.dispose();
    _cinto?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final DatosDeTarjeta d = widget.datos;
    return Semantics(
      label: '${d.nombre}. ${d.record}',
      // La tarjeta es un dibujo: sus letras no crecen con el móvil.
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
        child: ExcludeSemantics(
          child: ClipRect(
            child: CustomPaint(
              painter: _Fondo(d.campeon, AppTheme.skin.primary, _figura, _cinto),
              child: Stack(children: [
                const Positioned(left: 10, top: 10, child: LogoDelNombre(ancho: 118)),
                Positioned(
                  right: 14,
                  top: 16,
                  child: Text('${d.ano}', style: AppTheme.label(size: 11, color: Colors.white)),
                ),
                if (d.estado.isNotEmpty)
                  Positioned(
                    right: 12,
                    top: 36,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 150),
                      child: Tx(d.estado,
                          textAlign: TextAlign.end, maxLines: 2, style: AppTheme.label(size: 11, color: Marca.oro)),
                    ),
                  ),
                if (d.perro != null)
                  Positioned(left: 10, top: 40, child: DibujoDePerro(color: d.perro!.color, tam: 46)),
                Positioned(left: 14, right: 14, bottom: 14, child: _pie(d)),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _pie(DatosDeTarjeta d) => Column(mainAxisSize: MainAxisSize.min, children: [
        TituloMarca(d.nombre, size: 28, literal: true, maxLines: 1),
        if (d.apodo.isNotEmpty)
          Text('«${d.apodo}»',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12, color: Marca.oroClaro)),
        const SizedBox(height: 2),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(child: Tx(d.categoria, maxLines: 1, style: AppTheme.label(size: 11, color: Colors.white))),
          if (d.donde.isNotEmpty)
            Flexible(
              child: Text('  ·  ${d.donde}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 11, color: Colors.white)),
            ),
        ]),
        Text(d.record, style: AppTheme.stat(size: 40, color: Marca.oro)),
        Row(children: [
          for (final c in d.cifras)
            Expanded(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(c.valor, maxLines: 1, style: AppTheme.stat(size: 20, color: Colors.white)),
                Tx(c.rotulo, maxLines: 1, style: AppTheme.label(size: 10, color: Colors.white70)),
              ]),
            ),
        ]),
      ]);
}

class _Fondo extends CustomPainter {
  const _Fondo(this.campeon, this.color, this.figura, this.cinto);
  final bool campeon;
  final Color color;
  final LuchadorDeCine? figura;
  final ui.Image? cinto;

  @override
  void paint(Canvas canvas, Size s) {
    final Rect todo = Offset.zero & s;
    final Color fondo = campeon ? const Color(0xFF9E1B24) : Color.lerp(color, Marca.tinta, 0.45)!;
    canvas.drawRect(
        todo,
        Paint()
          ..shader = ui.Gradient.radial(Offset(s.width / 2, s.height * 0.34), s.height * 0.62, [fondo, Marca.tinta]));
    // Rayos desde detrás de la cabeza.
    final Paint rayo = Paint()..color = const Color(0x14FFFFFF);
    final Offset c = Offset(s.width / 2, s.height * 0.32);
    for (int i = 0; i < 14; i++) {
      final double a = i * 2 * pi / 14;
      canvas.drawPath(
          Path()
            ..moveTo(c.dx, c.dy)
            ..lineTo(c.dx + cos(a - 0.08) * 460, c.dy + sin(a - 0.08) * 460)
            ..lineTo(c.dx + cos(a + 0.08) * 460, c.dy + sin(a + 0.08) * 460)
            ..close(),
          rayo);
    }
    final LuchadorDeCine? f = figura;
    if (f != null) {
      final double alto = s.height * 0.56;
      final double k = alto / f.u;
      final Offset pies = Offset(s.width * 0.5, s.height * 0.76);
      Offset en(Offset o) => pies + (o - f.pies) * k;
      final Offset esquina = en(Offset.zero);
      canvas.drawImageRect(
          f.imagen,
          Rect.fromLTWH(0, 0, f.imagen.width.toDouble(), f.imagen.height.toDouble()),
          Rect.fromLTWH(esquina.dx, esquina.dy, f.imagen.width * k, f.imagen.height * k),
          Paint()..filterQuality = FilterQuality.medium);
      final ui.Image? b = cinto;
      if (b != null) {
        final double an = alto * 0.62;
        final Offset centro = en(Offset.lerp(f.manoD, f.manoT, 0.5)!);
        canvas.drawImageRect(b, Rect.fromLTWH(0, 0, b.width.toDouble(), b.height.toDouble()),
            Rect.fromCenter(center: centro, width: an, height: an * b.height / b.width), Paint()..filterQuality = FilterQuality.medium);
      }
    }
    // Para que se lea lo de abajo.
    final Rect abajo = Rect.fromLTWH(0, s.height * 0.55, s.width, s.height * 0.45);
    canvas.drawRect(
        abajo,
        Paint()
          ..shader = ui.Gradient.linear(
              abajo.topCenter, abajo.bottomCenter, [const Color(0x00111113), const Color(0xF5111113)], const [0, 0.4]));
    canvas.drawRect(
        todo.deflate(3),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = Marca.oro);
  }

  @override
  bool shouldRepaint(_Fondo o) => o.figura != figura || o.cinto != cinto || o.campeon != campeon || o.color != color;
}
