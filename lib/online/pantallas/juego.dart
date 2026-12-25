/// Las piezas del online con la misma hechura que las del juego: la barra de
/// arriba, la franja de tu peleador, los medidores, el cartel y la ficha.
library;

import 'dart:ui' show PointMode;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/kit.dart';
import '../../widgets/mma_fighter_card.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import 'comun.dart';
import 'piezas.dart';

/// Como la barra del juego: rótulo, fecha (aquí, la temporada) y lo que tienes.
class BarraOnline extends StatelessWidget {
  const BarraOnline({super.key, required this.estado, required this.practica});

  final EstadoOnline estado;
  final bool practica;

  @override
  Widget build(BuildContext context) {
    final int dias = estado.acabaEn.inDays;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.skin.primary.withValues(alpha: 0.55), width: 2)),
      ),
      child: Row(
        children: [
          RotuloInclinado(
            child: Tx(
              practica ? 'PRÁCTICA' : 'ONLINE',
              style: AppTheme.display(size: 14, color: AppTheme.skin.onPrimary, spacing: 0.8),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Tx(
              dias >= 1 ? 'Quedan $dias días' : 'Último día',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.body(size: 12.5, color: AppColors.silver, weight: FontWeight.w500),
            ),
          ),
          const Icon(Icons.bolt, size: 19, color: AppColors.gold),
          Text('${estado.monedas}', style: AppTheme.stat(size: 20, color: AppColors.gold)),
        ],
      ),
    );
  }
}

/// La franja de tu peleador, como la del Inicio del juego.
class TiraOnline extends StatelessWidget {
  const TiraOnline({super.key, required this.estado});

  final EstadoOnline estado;

  @override
  Widget build(BuildContext context) => OctaCard(
    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
    child: Row(
      children: [
        EscudoDivision(estado.division, lado: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                estado.nombre.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 20),
              ),
              const SizedBox(height: 2),
              Tx(
                '${traducir(nombreDelEstilo(estado.estilo))}  ·  ${traducir(kNombreDeDivision[estado.division - 1])}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11.5, color: AppColors.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '${estado.victorias}-${estado.derrotas}-${estado.empates}',
          style: AppTheme.stat(size: 18, color: AppColors.chalk),
        ),
      ],
    ),
  );
}

/// Los dos medidores de siempre: aquí, la división y la siguiente mejora.
class MedidoresOnline extends StatelessWidget {
  const MedidoresOnline({super.key, required this.estado});

  final EstadoOnline estado;

  @override
  Widget build(BuildContext context) {
    final int? meta = estado.meta;
    return OctaCard(
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
      child: Row(
        children: [
          Expanded(
            child: MiniMeter(
              label: 'División',
              valor: meta == null ? '${estado.puntos}' : '${estado.puntos}/$meta',
              fraccion: meta == null ? 1 : (estado.puntos / meta).clamp(0.0, 1.0),
              color: kColorDeDivision[estado.division - 1].$1,
              icono: Icons.military_tech,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: MiniMeter(
              label: 'Mejora',
              valor: '${estado.monedas}/${estado.coste}',
              fraccion: (estado.monedas / estado.coste).clamp(0.0, 1.0),
              color: AppColors.gold,
              icono: Icons.bolt,
            ),
          ),
        ],
      ),
    );
  }
}

/// La ficha del peleador: emblema, nombre en dos alturas, etiquetas y radar.
class FichaTarjeta extends StatelessWidget {
  const FichaTarjeta({super.key, required this.estado});

  final EstadoOnline estado;

  @override
  Widget build(BuildContext context) {
    final skin = AppTheme.skin;
    final List<String> partes = estado.nombre.trim().split(RegExp(r'\s+'));
    final String nombre = partes.length > 1 ? partes.sublist(0, partes.length - 1).join(' ') : '';
    final List<int> a = estado.atributos;
    final int media = (a.fold(0, (s, v) => s + v) / a.length).round();
    return OctaCard(
      cut: AppCut.hero,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              FighterMark(estado.nombre, color: skin.ink, size: 72),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // El nombre lo escribe el jugador: no se traduce.
                    if (nombre.isNotEmpty)
                      Text(
                        nombre.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.display(size: 14, color: AppColors.silver, weight: FontWeight.w500),
                      ),
                    Text(
                      partes.last.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.display(size: 28),
                    ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$media', style: AppTheme.stat(size: 32, color: AppColors.gold)),
                  Tx('MEDIA', style: AppTheme.label(size: 9.5)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              TagChip(kNombreDeDivision[estado.division - 1], color: skin.ink),
              TagChip(nombreDelEstilo(estado.estilo)),
            ],
          ),
          const SizedBox(height: 6),
          MmaRadarChartWidget(
            accentColor: skin.ink,
            stats: {
              'Golpeo': a[0].toDouble(),
              'Lucha': a[1].toDouble(),
              'Sumisión': a[2].toDouble(),
              'Defensa': a[3].toDouble(),
              'Potencia': a[4].toDouble(),
              'Cardio': a[5].toDouble(),
              'Barbilla': a[6].toDouble(),
              'IQ': a[7].toDouble(),
            },
          ),
        ],
      ),
    );
  }
}

/// La cabecera de una zona, como la del campamento: línea pequeña, título y raya.
class CabeceraDeZona extends StatelessWidget {
  const CabeceraDeZona({super.key, required this.linea, required this.titulo, this.cifra});

  final String linea, titulo;
  final String? cifra;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Tx(linea, style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              Tx(titulo.toUpperCase(), style: AppTheme.display(size: 26)),
              const SizedBox(height: 4),
              Container(width: 44, height: 3, color: AppTheme.skin.ink),
            ],
          ),
        ),
        if (cifra != null) ...[
          const Icon(Icons.bolt, size: 30, color: AppColors.gold),
          Text(cifra!, style: AppTheme.stat(size: 34, color: AppColors.gold)),
        ],
      ],
    ),
  );
}

// ── El cartel: el del juego (widgets/kit.dart), con un dato libre bajo cada
// nombre, porque del rival online no se sabe el récord. ──

const double _caida = 26;

/// Tú contra él, rojo contra azul. Sin [rival], todavía no se sabe quién es.
class CartelOnline extends StatelessWidget {
  const CartelOnline({
    super.key,
    required this.yo,
    required this.datoYo,
    required this.rival,
    required this.datoRival,
    required this.cabecera,
    this.pie,
  });

  final String yo, datoYo, datoRival, cabecera;
  final String? rival, pie;

  static Color _fondo(Color c) => Color.alphaBlend(Colors.black.withValues(alpha: 0.30), c);

  @override
  Widget build(BuildContext context) {
    final Color izquierda = _fondo(Marca.sangre);
    final Color derecha = _fondo(AppTheme.rival);
    return Container(
      foregroundDecoration: ShapeDecoration(
        shape: CorteBorder(
          cut: AppCut.hero,
          side: BorderSide(color: AppColors.gold.withValues(alpha: 0.85), width: 1.5),
        ),
      ),
      child: ClipPath(
        clipper: const ShapeBorderClipper(shape: CorteBorder(cut: AppCut.hero)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(14, 7, 12, 7),
              decoration: BoxDecoration(
                color: Marca.tinta,
                border: Border(bottom: BorderSide(color: AppColors.gold.withValues(alpha: 0.7), width: 1.2)),
              ),
              child: Tx(
                traducir(cabecera).toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.label(size: 10, color: AppColors.gold),
              ),
            ),
            CustomPaint(
              painter: _Fondo(izquierda, derecha),
              child: Stack(
                children: [
                  const Positioned.fill(child: CustomPaint(painter: _Raya())),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                    child: Row(
                      children: [
                        Expanded(child: _Esquina(yo, datoYo, derecha: false)),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: _Vs()),
                        Expanded(child: _Esquina(rival, datoRival, derecha: true)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (pie != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: Marca.tinta,
                  border: Border(top: BorderSide(color: AppColors.gold.withValues(alpha: 0.5))),
                ),
                child: Tx(
                  pie!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTheme.body(size: 12, color: Colors.white, weight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Esquina extends StatelessWidget {
  const _Esquina(this.quien, this.dato, {required this.derecha});

  final String? quien;
  final String dato;
  final bool derecha;

  @override
  Widget build(BuildContext context) {
    final List<String> p = (quien ?? '').trim().split(RegExp(r'\s+'));
    final String apellido = quien == null ? '?' : (p.length > 1 ? p.sublist(1).join(' ') : p.first);
    final String nombre = quien != null && p.length > 1 ? p.first : '';
    final Alignment lado = derecha ? Alignment.centerRight : Alignment.centerLeft;
    return Column(
      crossAxisAlignment: derecha ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (quien == null)
          Tx(
            'RIVAL',
            style: AppTheme.display(size: 12, color: Colors.white70, weight: FontWeight.w500),
          ),
        if (nombre.isNotEmpty)
          Text(
            nombre.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.display(size: 12, color: Colors.white70, weight: FontWeight.w500),
          ),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: lado,
          child: Text(
            apellido.toUpperCase(),
            maxLines: 1,
            softWrap: false,
            style: AppTheme.display(size: 23, spacing: 0.3).copyWith(height: 1.05),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
          decoration: ShapeDecoration(color: Marca.tinta.withValues(alpha: 0.62), shape: const CintaBorder(caida: 6)),
          child: Tx(dato, maxLines: 1, style: AppTheme.stat(size: 13, color: Colors.white)),
        ),
      ],
    );
  }
}

class _Vs extends StatelessWidget {
  const _Vs();

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: const ShapeDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF3A1D1F), Marca.tinta],
      ),
      shape: OctagonBorder(cut: 13, side: BorderSide(color: AppColors.gold, width: 2)),
    ),
    child: Tx('VS', style: AppTheme.display(size: 17, spacing: 0.5, color: AppColors.gold)),
  );
}

class _Fondo extends CustomPainter {
  const _Fondo(this.izquierda, this.derecha);

  final Color izquierda, derecha;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width, h = size.height, medio = w / 2;
    final Rect todo = Offset.zero & size;
    canvas.clipRect(todo);
    Paint lado(Color c) => Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(c, Colors.white, 0.10)!, Color.lerp(c, Colors.black, 0.45)!],
      ).createShader(todo);
    canvas.drawPath(
      Path()
        ..lineTo(medio + _caida, 0)
        ..lineTo(medio - _caida, h)
        ..lineTo(0, h)
        ..close(),
      lado(izquierda),
    );
    canvas.drawPath(
      Path()
        ..moveTo(medio + _caida, 0)
        ..lineTo(w, 0)
        ..lineTo(w, h)
        ..lineTo(medio - _caida, h)
        ..close(),
      lado(derecha),
    );
    canvas.drawPoints(
      PointMode.lines,
      [
        for (double x = -_caida * 2; x < w + _caida * 2; x += 9) ...[Offset(x + _caida, 0), Offset(x - _caida, h)],
      ],
      Paint()
        ..color = Colors.white.withValues(alpha: 0.045)
        ..strokeWidth = 1.2,
    );
    Marca.rayos(canvas, Offset(medio, h * 0.5), w, Colors.white.withValues(alpha: 0.06), cuantos: 20);
  }

  @override
  bool shouldRepaint(_Fondo old) => old.izquierda != izquierda || old.derecha != derecha;
}

class _Raya extends CustomPainter {
  const _Raya();

  @override
  void paint(Canvas canvas, Size size) {
    final double h = size.height, medio = size.width / 2;
    final Offset arriba = Offset(medio + _caida, 0), abajo = Offset(medio - _caida, h);
    canvas.drawLine(
      arriba,
      abajo,
      Paint()
        ..color = Marca.tinta
        ..strokeWidth = 9,
    );
    canvas.drawLine(
      arriba,
      abajo,
      Paint()
        ..shader = Marca.metal.createShader(Rect.fromLTWH(medio - _caida, 0, _caida * 2, h))
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(_Raya old) => false;
}
