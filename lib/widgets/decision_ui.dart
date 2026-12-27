// La tarjeta de una decisión: la foto de lo que pasa con el título encima, lo
// que te cuentan y las opciones. La usan el Inicio y la hoja de Mi vida.
// (test/botones_de_decision_test.dart)
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'imagenes_apps.dart';
import 'kit.dart';
import 'tx.dart';

/// La escena que toca según de qué va la decisión; la misma siempre para el
/// mismo título.
Escena escenaDeDecision(String titulo) {
  final String t = titulo.toUpperCase();
  for (final (String palabras, Escena escena) in _kDeQueVa) {
    if (palabras.split('|').any(t.contains)) return escena;
  }
  const List<Escena> resto = [Escena.guardia, Escena.pabellon, Escena.historia, Escena.entreno];
  return resto[t.codeUnits.fold<int>(0, (a, c) => a + c) % resto.length];
}

/// Palabras del título y la escena que les va; manda la primera que encaje.
const List<(String, Escena)> _kDeQueVa = [
  ('ROBO|TARJETAS|GOLPE|PELEA|REVANCHA|LESI', Escena.golpe),
  ('CINTUR|CAMPE|TÍTULO|PREMIO', Escena.celebra),
  ('ENTREN|CAMPAMENTO|GIMNASIO|EQUIPO|SPARRING|CHICOS', Escena.entreno),
  ('PRENSA|ENTREVISTA|REDES|RUEDA|TELE', Escena.prensa),
  ('CONTRATO|FIRMA|OFERTA|MARCA|DINERO|FONDOS|PRÉSTAMO|DEUDA|NEGOCIO', Escena.firma),
  ('RIVAL|CARA A CARA|PROVOCA', Escena.careo),
  ('RETIR|GUANTES|CASA|FAMILIA|HIJ|PADRE|MADRE', Escena.historia),
];

class TarjetaDeDecision extends StatelessWidget {
  final String etiqueta, titulo, texto;
  final IconData icono;
  final Color acento;
  final Widget? consejo;

  /// Los botones, ya hechos.
  final List<Widget> opciones;

  /// Con una sola respuesta no se pregunta nada.
  final bool pregunta;
  final EdgeInsetsGeometry margin;

  const TarjetaDeDecision({
    super.key,
    required this.etiqueta,
    required this.icono,
    required this.titulo,
    required this.texto,
    required this.opciones,
    this.acento = AppColors.gold,
    this.consejo,
    this.pregunta = true,
    this.margin = const EdgeInsets.only(bottom: AppSpace.md),
  });

  @override
  Widget build(BuildContext context) {
    final OutlinedBorder forma = CorteBorder(cut: AppCut.card, side: BorderSide(color: acento.withValues(alpha: 0.75), width: 1.5));
    return Padding(
      padding: margin,
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: forma),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: ShapeDecoration(shape: forma),
          child: ColoredBox(
            color: AppColors.card,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _cabecera(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Tx(texto, style: AppTheme.body(size: 15.5, color: AppColors.text, height: 1.5)),
                  if (consejo case final Widget c) ...[const SizedBox(height: 10), c],
                  const SizedBox(height: 16),
                  if (pregunta) ...[_queHaces(), const SizedBox(height: 12)],
                  ...opciones,
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  /// La foto, la etiqueta arriba y el título abajo, sobre un velo que funde la
  /// foto con la tarjeta.
  Widget _cabecera() => Stack(children: [
        Positioned.fill(child: FotoDeEscena(escenaDeDecision(titulo), titulo, alignment: const Alignment(0, -0.4))),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66000000), Color(0x99000000), AppColors.card],
                stops: [0, 0.55, 1],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(
              alignment: Alignment.centerLeft,
              child: DecoratedBox(
                decoration: ShapeDecoration(color: acento, shape: const CintaBorder(caida: 6)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icono, size: 15, color: AppColors.bg),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Tx(etiqueta.toUpperCase(),
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 13.5, color: AppColors.bg, spacing: 0.8)),
                    ),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 44),
            Tx(titulo,
                style: AppTheme.display(size: 24).copyWith(
                    height: 1.12, shadows: const [Shadow(color: Color(0xF2000000), offset: Offset(1.5, 2))])),
          ]),
        ),
      ]);

  Widget _queHaces() {
    Widget raya() => Expanded(child: SizedBox(height: 1.5, child: ColoredBox(color: acento.withValues(alpha: 0.4))));
    return Row(children: [
      raya(),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Tx('¿QUÉ HACES?', style: AppTheme.display(size: 14, color: acento, spacing: 1.2)),
      ),
      raya(),
    ]);
  }
}
