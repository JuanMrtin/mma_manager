// Los mejores momentos de los deportes de tapiz: la jugada a pantalla completa,
// más despacio, y la frase solo cuando ya se ha visto.
import 'package:flutter/material.dart';

import '../dibujo_2d/escena.dart' show Combate2D, SaltaElTramo;
import '../disciplinas.dart';
import '../recintos.dart';
import '../sfx_service.dart';
import '../tatami.dart';
import '../theme/app_theme.dart';
import '../theme/marca.dart';
import 'kit.dart';
import 'tx.dart';

/// Lo que merece verse de un tramo: el final y, si no, la primera técnica que
/// puntúa en un asalto del que aún no se ha visto ninguna.
Lance? momentoDe(Iterable<Lance> nuevos, Set<int> asaltosVistos) {
  Lance? marca;
  for (final l in nuevos) {
    if (l.tecnica.isEmpty) continue;
    if (l.tipo == TipoDeLance.final_) return l;
    if (l.tipo == TipoDeLance.marca && !asaltosVistos.contains(l.periodo)) marca ??= l;
  }
  return marca;
}

/// Los momentos de un combate entero, para volver a verlos en la pospelea.
List<Lance> momentosDe(CombateDeTapiz c) {
  final List<Lance> l = [];
  final Set<int> vistos = {};
  for (final x in c.relato) {
    final Lance? m = momentoDe([x], vistos);
    if (m != null) {
      l.add(m);
      vistos.add(m.periodo);
    }
  }
  return l;
}

/// [escena] es el tamaño del dibujo del combate: el vídeo lo repite, ampliado,
/// para no volver a hacer el pabellón y el tapiz dos veces por momento.
Future<void> verElMomento(BuildContext context,
        {required Deporte deporte,
        required Lance lance,
        required String yo,
        required String rival,
        required Size escena,
        Recinto recinto = Recinto.deSiempre}) =>
    Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => MomentoDeTapiz(deporte: deporte, lance: lance, yo: yo, rival: rival, escena: escena, recinto: recinto),
    ));

class MomentoDeTapiz extends StatefulWidget {
  final Deporte deporte;
  final Lance lance;
  final String yo, rival;
  final Size escena;

  final Recinto recinto;

  const MomentoDeTapiz(
      {super.key,
      required this.deporte,
      required this.lance,
      required this.yo,
      required this.rival,
      required this.escena,
      this.recinto = Recinto.deSiempre});

  @override
  State<MomentoDeTapiz> createState() => _MomentoDeTapizState();
}

class _MomentoDeTapizState extends State<MomentoDeTapiz> {
  final GlobalKey _dibujo = GlobalKey();
  bool _visto = false;

  void _boton() {
    if (_visto) {
      Navigator.of(context).pop();
      return;
    }
    (_dibujo.currentState as SaltaElTramo?)?.saltar();
  }

  @override
  Widget build(BuildContext context) {
    final Lance l = widget.lance;
    final Color color = l.lado < 0 ? AppTheme.rival : AppTheme.skin.ink;
    final bool fin = l.tipo == TipoDeLance.final_;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: TituloMarca(fin ? 'EL FINAL' : 'EL MOMENTO', size: 34, color: AppColors.gold, maxLines: 1),
            ),
          ),
          Center(child: CintaMarca((l.lado < 0 ? widget.rival : widget.yo).toUpperCase(), size: 14, color: color)),
          const SizedBox(height: 10),
          Expanded(
            child: LayoutBuilder(
              builder: (context, caja) {
                // Se acercan los luchadores; lo que sobra por los lados se corta.
                final Size s = widget.escena;
                final double k = (caja.maxHeight / s.height).clamp(0.5, 1.4);
                return Center(
                  child: ClipRect(
                    child: SizedBox(
                      width: caja.maxWidth,
                      height: s.height * k,
                      child: OverflowBox(
                        minWidth: s.width,
                        maxWidth: s.width,
                        minHeight: s.height,
                        maxHeight: s.height,
                        child: Transform.scale(
                          scale: k,
                          child: Combate2D(
                            key: _dibujo,
                            deporte: widget.deporte,
                            lances: [l],
                            yo: widget.yo,
                            rival: widget.rival,
                            velocidad: 0.65,
                            saludo: false,
                            recinto: widget.recinto,
                            alVer: (n) {
                              if (!mounted || _visto) return;
                              Haptics.hito();
                              setState(() => _visto = true);
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 96,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: _visto
                    ? SingleChildScrollView(child: Tx(l.texto, textAlign: TextAlign.center, style: AppTheme.body(size: 14, height: 1.4)))
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: CtaButton(key: const Key('cerrarElMomento'), label: _visto ? 'Continuar' : 'Saltar', siguiente: true, onPressed: _boton),
          ),
        ]),
      ),
    );
  }
}
