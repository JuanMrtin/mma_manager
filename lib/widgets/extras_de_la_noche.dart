// Lo que trae una pospelea además del resultado: la bolsa y el final viral con
// anuncio y la entrevista. Lo usan la jaula, el ring y el tapiz.
import 'package:flutter/material.dart';

import '../entrevista.dart';
import '../main.dart' show BotonDeAnuncio, RecompensaUnaVez;
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'anim.dart';
import 'kit.dart';
import 'tx.dart';
import '../traduccion/traducir.dart';

/// Lo que ya se ha cobrado o dicho en una pospelea. Vive fuera de las pestañas,
/// que al cambiar desmontan lo suyo.
class EstadoDeLaNoche {
  bool bonus = false;
  String? viral;
  OpcionEntrevista? dicha;
  String titular = '';
}

/// El final viral, una sola vez: [alCobrar] apunta los seguidores y dice cuántos.
class FinalViral extends StatelessWidget {
  final EstadoDeLaNoche estado;
  final String Function() alCobrar;
  const FinalViral({super.key, required this.estado, required this.alCobrar});

  @override
  Widget build(BuildContext context) {
    if (estado.viral case final String hecho) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Tx(hecho, textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.success, weight: FontWeight.w700)),
      );
    }
    return RecompensaUnaVez(
      titulo: 'Que se haga viral',
      descripcion: 'Tu equipo mueve el vídeo del final por todas las redes: otra vez los seguidores que te '
          'ha dado esta pelea. Solo tras ganar antes del límite.',
      premio: 'El doble de seguidores',
      alCobrar: () => estado.viral = alCobrar(),
    );
  }
}

/// La entrevista tras ganar: tres respuestas, se elige una y queda dicha.
class EntrevistaDeLaNoche extends StatefulWidget {
  final String? rival;
  final String Function(OpcionEntrevista) responder;
  final EstadoDeLaNoche estado;

  /// Dónde se habla: en la jaula, en el ring o a pie de tapiz.
  final String rotulo;

  const EntrevistaDeLaNoche(
      {super.key, required this.rival, required this.responder, required this.estado, this.rotulo = 'LA ENTREVISTA EN LA JAULA'});

  @override
  State<EntrevistaDeLaNoche> createState() => _EntrevistaDeLaNocheState();
}

class _EntrevistaDeLaNocheState extends State<EntrevistaDeLaNoche> {

  static const Map<OpcionEntrevista, IconData> _iconos = {
    OpcionEntrevista.agradecer: Icons.favorite_border,
    OpcionEntrevista.pedirRival: Icons.record_voice_over,
    OpcionEntrevista.provocar: Icons.campaign,
  };

  @override
  Widget build(BuildContext context) {
    final List<OpcionEntrevista> opciones = [
      OpcionEntrevista.agradecer,
      if (widget.rival != null) OpcionEntrevista.pedirRival,
      OpcionEntrevista.provocar,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: OctaCard(
        key: const Key('entrevistaJaula'),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        border: AppColors.gold.withValues(alpha: 0.5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(Icons.mic, size: 18, color: AppColors.gold),
            const SizedBox(width: 8),
            Expanded(child: Tx(widget.rotulo, style: AppTheme.label(size: 10, color: AppColors.gold))),
          ]),
          const SizedBox(height: 8),
          if (widget.estado.dicha == null)
            for (final o in opciones)
              Pressable(
                onTap: () {
                  sfx(Sfx.select);
                  Haptics.seleccion();
                  final String t = widget.responder(o);
                  setState(() {
                    widget.estado.dicha = o;
                    widget.estado.titular = t;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: ShapeDecoration(
                    color: AppColors.card,
                    shape: CorteBorder(cut: AppCut.small, side: const BorderSide(color: AppColors.border)),
                  ),
                  child: Row(children: [
                    Icon(_iconos[o], size: 20, color: AppColors.chalk),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Tx(nombreDeOpcion(o, rival: widget.rival).toUpperCase(),
                            style: AppTheme.display(size: 15)),
                        const SizedBox(height: 2),
                        Tx(detalleDeOpcion(o), style: AppTheme.body(size: 12, color: AppColors.muted)),
                      ]),
                    ),
                  ]),
                ),
              )
          else ...[
            Tx(nombreDeOpcion(widget.estado.dicha!, rival: widget.rival).toUpperCase(),
                style: AppTheme.display(size: 16, color: AppColors.gold)),
            const SizedBox(height: 4),
            Tx(widget.estado.titular, style: AppTheme.body(size: 13, color: AppColors.text, height: 1.4)),
          ],
        ]),
      ),
    );
  }
}

/// La bolsa con anuncio: un 25% más de lo cobrado si has ganado y un 20% si has
/// perdido, una vez por pelea.
class BonusDeLaNoche extends StatefulWidget {
  final int cantidad;
  final bool ganaste;
  final ValueChanged<int> alCobrar;
  final EstadoDeLaNoche estado;
  const BonusDeLaNoche({super.key, required this.cantidad, required this.ganaste, required this.alCobrar, required this.estado});

  @override
  State<BonusDeLaNoche> createState() => _BonusDeLaNocheState();
}

class _BonusDeLaNocheState extends State<BonusDeLaNoche> {
  @override
  Widget build(BuildContext context) {
    final String premio = '+${fmtDinero(widget.cantidad)}';
    final String titulo = widget.ganaste ? 'Bolsa +25%' : 'Bolsa +20%';
    if (widget.estado.bonus) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Tx('${traducir(titulo)}: $premio',
            textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: AppColors.success, weight: FontWeight.w700)),
      );
    }
    return BotonDeAnuncio(
      key: const Key('bonusDeLaNoche'),
      titulo: titulo,
      descripcion: widget.ganaste
          ? 'Un 25% más de lo que has cobrado en esta pelea.'
          : 'Un 20% más de lo que has cobrado en esta pelea, aunque hayas perdido.',
      premio: premio,
      alCobrar: () {
        if (widget.estado.bonus || !mounted) return;
        sfx(Sfx.coin);
        widget.alCobrar(widget.cantidad);
        setState(() => widget.estado.bonus = true);
      },
    );
  }
}
