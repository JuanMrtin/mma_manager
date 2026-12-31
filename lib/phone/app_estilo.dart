/// Marcas · Estilo: cómo se te ve. El aspecto, el pantalón, cómo sales, cómo
/// celebras y la camiseta que vendes. Todo lo que se elige aquí se ve luego en
/// la salida, en los vídeos de la pelea y en la grada.
library;

import 'package:flutter/material.dart';

import '../aspecto.dart';
import '../imagen.dart';
import '../manager.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../widgets/aviso_movil.dart';
import '../widgets/banderas.dart';
import '../widgets/kit.dart';
import '../widgets/por_partes.dart';
import '../widgets/resumen_animado.dart';
import '../widgets/tx.dart';
import 'cambio_de_imagen.dart';

class AppEstilo extends StatefulWidget {
  final Manager manager;

  /// Se llama tras cada cambio (guardar, repintar lo de fuera).
  final VoidCallback? alCambiar;

  const AppEstilo({super.key, required this.manager, this.alCambiar});

  @override
  State<AppEstilo> createState() => _AppEstiloState();
}

class _AppEstiloState extends State<AppEstilo> {
  Manager get m => widget.manager;

  void _hecho([String texto = '']) {
    setState(() {});
    widget.alCambiar?.call();
    if (texto.isNotEmpty) avisar(context, texto);
  }

  @override
  Widget build(BuildContext context) {
    final TuEstilo e = m.estilo;
    final Color esquina = AppTheme.skin.primary;
    return ListaPorPartes(
      clave: const Key('appEstilo'),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 30),
      children: [
        _aspecto(),
        _pantalon(esquina),
        _salida(e),
        _celebracion(e),
        _camiseta(e, esquina),
      ],
    );
  }

  Widget _aspecto() => PanelCard(
        etiqueta: 'Tu aspecto',
        icono: Icons.content_cut,
        children: [
          Row(children: [
            Expanded(
              child: Tx('Peinado, barba y tatuajes. Así se te ve al competir. En las redes se nota.',
                  style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 104,
              child: GhostButton(
                key: const Key('cambiarImagen'),
                label: 'Cambiar',
                height: 40,
                color: AppColors.gold,
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute<void>(
                      builder: (_) => CambioDeImagenScreen(manager: m, alCambiar: widget.alCambiar)));
                  if (mounted) setState(() {});
                },
              ),
            ),
          ]),
        ],
      );

  Widget _titulillo(String texto) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 6),
        child: Tx(texto, style: AppTheme.label(size: 11, color: AppColors.muted)),
      );

  /// Una tira de colores para elegir. El 0 es «el de la esquina».
  Widget _colores(String clave, int elegido, ValueChanged<int> al, {bool conAutomatico = true}) {
    return Wrap(spacing: 6, runSpacing: 6, children: [
      for (int i = conAutomatico ? 0 : 1; i <= kColoresDeRopa.length; i++)
        Semantics(
          button: true,
          selected: elegido == i,
          label: traducir(i == 0 ? 'El de la esquina' : kNombresDeColores[i - 1]),
          child: GestureDetector(
            key: Key('$clave-$i'),
            onTap: () {
              sfx(Sfx.select);
              al(i);
            },
            child: Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: i == 0 ? AppColors.card : kColoresDeRopa[i - 1],
                shape: CorteBorder(
                    cut: 7,
                    side: BorderSide(color: elegido == i ? AppColors.gold : AppColors.border, width: elegido == i ? 2.5 : 1)),
              ),
              child: elegido == i
                  ? Icon(Icons.check, size: 16, color: i == 2 || i == 6 ? AppColors.bg : AppColors.text)
                  : (i == 0 ? const Icon(Icons.autorenew, size: 16, color: AppColors.silver) : null),
            ),
          ),
        ),
    ]);
  }

  Widget _figura(Color esquina, {double alto = 190}) => Center(
        child: FiguraDeLuchador(key: ValueKey(m.tuAspecto.toJson().toString()), aspecto: m.tuAspecto, esquina: esquina, alto: alto),
      );

  Widget _pantalon(Color esquina) {
    final AspectoElegido a = m.tuAspecto;
    return PanelCard(
      etiqueta: 'Tu pantalón',
      icono: Icons.palette,
      children: [
        _figura(esquina),
        _titulillo('Color'),
        _colores('pantalon', a.pantalon, (i) {
          m.ponerPantalon(color: i);
          _hecho();
        }),
        _titulillo('Segundo color'),
        _colores('franja', a.franja, (i) {
          m.ponerPantalon(franja: i);
          _hecho();
        }),
        _titulillo('Corte'),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (int i = 0; i < kCortesDePantalon.length; i++)
            ChipCinta(kCortesDePantalon[i], key: Key('corte-$i'), elegida: a.corte == i, onTap: () {
              m.ponerPantalon(corte: i);
              _hecho();
            }),
        ]),
      ],
    );
  }

  Widget _interruptor(String titulo, String detalle, bool valor, Key clave, ValueChanged<bool> al) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo, style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700, height: 1.25)),
              const SizedBox(height: 2),
              Tx(detalle, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
            ]),
          ),
          const SizedBox(width: 10),
          Interruptor(key: clave, value: valor, onChanged: al),
        ]),
      );

  Widget _salida(TuEstilo e) {
    final bool hayBandera = kPaisesConBandera.contains(m.paisDelJugador);
    return PanelCard(
      etiqueta: 'Tu salida a la jaula',
      icono: Icons.music_note,
      children: [
        _titulillo('Canción'),
        for (final c in CancionDeEntrada.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: FilaLinea(
              key: Key('cancion-${c.name}'),
              titulo: m.cancionDeEntrada == c ? '${nombreDeLaCancion(c)} · ${traducir('ahora')}' : nombreDeLaCancion(c),
              detalle: descripcionDeLaCancion(c),
              icono: m.cancionDeEntrada == c ? Icons.check_circle : Icons.music_note,
              color: m.cancionDeEntrada == c ? AppColors.success : null,
              margin: EdgeInsets.zero,
              onTap: () {
                m.ponerCancion(c);
                _hecho();
              },
            ),
          ),
        const SizedBox(height: 4),
        if (hayBandera)
          _interruptor('Salir con tu bandera', 'La llevas a la espalda hasta la jaula.', e.bandera, const Key('salidaBandera'),
              (x) {
            e.bandera = x;
            _hecho();
          }),
        _interruptor('Salir con capucha', 'Te la quitas al llegar.', e.capucha, const Key('salidaCapucha'), (x) {
          e.capucha = x;
          _hecho();
        }),
        _titulillo('Luces'),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final EfectoDeSalida f in EfectoDeSalida.values)
            ChipCinta(nombreDelEfecto(f), key: Key('efecto-${f.name}'), elegida: e.efecto == f, onTap: () {
              e.efecto = f;
              _hecho();
            }),
        ]),
      ],
    );
  }

  Widget _celebracion(TuEstilo e) => PanelCard(
        etiqueta: 'Cómo celebras',
        icono: Icons.emoji_events,
        children: [
          Tx('Lo haces al acabar el combate cuando ganas, y se ve en el vídeo.',
              style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final Celebracion c in Celebracion.values)
              ChipCinta(nombreDeLaCelebracion(c), key: Key('celebracion-${c.name}'), elegida: e.celebracion == c, onTap: () {
                e.celebracion = c;
                _hecho();
              }),
          ]),
        ],
      );

  Widget _camiseta(TuEstilo e, Color esquina) {
    final int seguidores = m.currentFighter.socialMediaFollowers;
    final double parte = publicoConTuCamiseta(seguidores);
    return PanelCard(
      etiqueta: 'Tu camiseta',
      icono: Icons.checkroom,
      extra: e.enVenta ? '${fmtDinero(m.ventasDeLaCamiseta)} ${traducir('al mes')}' : null,
      children: [
        Center(
          child: CamisetaTuya(
              color: kColoresDeRopa[e.colorDeCamiseta.clamp(0, kColoresDeRopa.length - 1)],
              motivo: e.motivo,
              nombre: m.currentFighter.name),
        ),
        _titulillo('Color'),
        _colores('camiseta', e.colorDeCamiseta + 1, (i) {
          e.colorDeCamiseta = i - 1;
          _hecho();
        }, conAutomatico: false),
        _titulillo('Dibujo'),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (int i = 0; i < kMotivosDeCamiseta.length; i++)
            ChipCinta(kMotivosDeCamiseta[i], key: Key('motivo-$i'), elegida: e.motivo == i, onTap: () {
              e.motivo = i;
              _hecho();
            }),
        ]),
        const SizedBox(height: 6),
        _interruptor(
            'Venderla',
            e.enVenta
                ? (parte > 0 ? 'Se ve gente con ella en tus noches.' : 'Aún no se ve en la grada: te siguen pocos.')
                : '${traducir('Ponerla a la venta')}: ${fmtDinero(kCosteDeSacarCamiseta)}.',
            e.enVenta,
            const Key('venderCamiseta'),
            (x) => _hecho(m.venderCamisetas(x))),
      ],
    );
  }
}

/// La camiseta dibujada, con su motivo y, si toca, tu apellido.
class CamisetaTuya extends StatelessWidget {
  final Color color;
  final int motivo;
  final String nombre;
  final double lado;
  const CamisetaTuya({super.key, required this.color, required this.motivo, required this.nombre, this.lado = 150});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(size: Size(lado, lado * 0.95), painter: _PintorDeCamiseta(color, motivo, nombre)),
      );
}

class _PintorDeCamiseta extends CustomPainter {
  final Color color;
  final int motivo;
  final String nombre;
  _PintorDeCamiseta(this.color, this.motivo, this.nombre);

  @override
  void paint(Canvas canvas, Size s) {
    final double w = s.width, h = s.height;
    final Path tela = Path()
      ..moveTo(w * 0.33, h * 0.06)
      ..quadraticBezierTo(w * 0.5, h * 0.19, w * 0.67, h * 0.06)
      ..lineTo(w * 0.98, h * 0.23)
      ..lineTo(w * 0.86, h * 0.43)
      ..lineTo(w * 0.76, h * 0.38)
      ..lineTo(w * 0.76, h * 0.96)
      ..lineTo(w * 0.24, h * 0.96)
      ..lineTo(w * 0.24, h * 0.38)
      ..lineTo(w * 0.14, h * 0.43)
      ..lineTo(w * 0.02, h * 0.23)
      ..close();
    canvas.drawPath(tela, Paint()..color = color);
    canvas.drawPath(
        tela,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = AppColors.border);
    // Sobre tela clara se dibuja en oscuro; sobre oscura, en claro.
    final Color tinta = color.computeLuminance() > 0.4 ? const Color(0xFF17110F) : const Color(0xFFF4F2EC);
    final Offset c = Offset(w * 0.5, h * 0.55);
    final double r = w * 0.13;
    final Paint p = Paint()..color = tinta;
    switch (motivo) {
      case 1: // un puño
        canvas.drawRRect(
            RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: r * 1.7, height: r * 1.25), Radius.circular(r * 0.3)), p);
        for (int i = 0; i < 4; i++) {
          canvas.drawCircle(c + Offset(-r * 0.62 + i * r * 0.42, -r * 0.68), r * 0.23, p);
        }
        canvas.drawRect(Rect.fromCenter(center: c + Offset(0, r * 0.95), width: r * 1.1, height: r * 0.5), p);
      case 2: // un rayo
        canvas.drawPath(
            Path()
              ..moveTo(c.dx + r * 0.3, c.dy - r * 1.2)
              ..lineTo(c.dx - r * 0.65, c.dy + r * 0.15)
              ..lineTo(c.dx - r * 0.05, c.dy + r * 0.15)
              ..lineTo(c.dx - r * 0.3, c.dy + r * 1.2)
              ..lineTo(c.dx + r * 0.65, c.dy - r * 0.15)
              ..lineTo(c.dx + r * 0.05, c.dy - r * 0.15)
              ..close(),
            p);
      case 3: // un octógono
        final Path o = Path();
        for (int i = 0; i < 8; i++) {
          final double a = (i + 0.5) * 0.7853981633974483;
          final Offset q = c + Offset.fromDirection(a, r * 1.05);
          i == 0 ? o.moveTo(q.dx, q.dy) : o.lineTo(q.dx, q.dy);
        }
        canvas.drawPath(
            o..close(),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = r * 0.22
              ..color = tinta);
      case 4: // una estrella
        final Path o = Path();
        for (int i = 0; i < 10; i++) {
          final double a = -1.5707963267948966 + i * 0.6283185307179586;
          final Offset q = c + Offset.fromDirection(a, i.isEven ? r * 1.15 : r * 0.48);
          i == 0 ? o.moveTo(q.dx, q.dy) : o.lineTo(q.dx, q.dy);
        }
        canvas.drawPath(o..close(), p);
    }
    // El apellido: debajo del dibujo, o en grande si el dibujo es el nombre.
    final String apellido = nombre.trim().split(' ').last.toUpperCase();
    final TextPainter t = TextPainter(
        text: TextSpan(
            text: apellido,
            style: AppTheme.display(size: motivo == 0 ? w * 0.13 : w * 0.085, color: tinta, spacing: 1)),
        textDirection: TextDirection.ltr,
        maxLines: 1)
      ..layout();
    final double encaja = (w * 0.46 / t.width).clamp(0.0, 1.0);
    canvas.save();
    canvas.translate(w * 0.5, motivo == 0 ? h * 0.52 : h * 0.79);
    canvas.scale(encaja);
    t.paint(canvas, Offset(-t.width / 2, -t.height / 2));
    canvas.restore();
    t.dispose();
  }

  @override
  bool shouldRepaint(_PintorDeCamiseta o) => o.color != color || o.motivo != motivo || o.nombre != nombre;
}
