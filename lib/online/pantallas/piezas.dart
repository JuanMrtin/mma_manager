/// Las piezas propias del online: el escudo de cada división y las cifras.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../reglas_online.dart';
import 'comun.dart';
import 'insignias.dart';

export 'insignias.dart';

/// Una cifra grande con su rótulo, en su caja.
class Cifra extends StatelessWidget {
  const Cifra(this.valor, this.rotulo, {super.key, this.color = Colors.white, this.alPulsar});

  final String valor;
  final String rotulo;
  final Color color;
  final VoidCallback? alPulsar;

  @override
  Widget build(BuildContext context) => Expanded(
    child: GestureDetector(
      onTap: alPulsar,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        decoration: AppTheme.panel(),
        child: Column(
          children: [
            Text(valor, style: AppTheme.stat(size: 26, color: color)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Tx(rotulo, maxLines: 1, style: AppTheme.label(size: 10, color: AppColors.muted)),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Las tres cifras del récord.
class FilaRecord extends StatelessWidget {
  const FilaRecord({super.key, required this.victorias, required this.derrotas, required this.empates});

  final int victorias, derrotas, empates;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Cifra('$victorias', 'VICTORIAS', color: AppColors.success),
      const SizedBox(width: 8),
      Cifra('$derrotas', 'DERROTAS', color: AppColors.danger),
      const SizedBox(width: 8),
      Cifra('$empates', 'EMPATES', color: AppColors.silver),
    ],
  );
}

/// El camino hasta el combate de ascenso: la barra con sus cuartos y, al final,
/// el escudo que se gana.
class Camino extends StatelessWidget {
  const Camino({super.key, required this.division, required this.puntos, required this.marca});

  final int division, puntos, marca;

  @override
  Widget build(BuildContext context) {
    final int meta = kMetaDeDivision[division - 1];
    final Color color = kColorDeDivision[division - 1].$1;
    final double parte = (puntos / meta).clamp(0.0, 1.0);
    final int victorias = ((meta - puntos) / kPuntosPorGanar).ceil();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 44,
          child: LayoutBuilder(
            builder: (context, caja) {
              final double largo = caja.maxWidth - 50;
              return Stack(
                children: [
                  Positioned(
                    left: 0,
                    width: largo,
                    top: 14,
                    child: GlowBar(value: parte, color: color, height: 12),
                  ),
                  for (int i = 1; i < 4; i++)
                    Positioned(
                      left: largo * i / 4 - 6,
                      top: 14,
                      child: Transform.rotate(
                        angle: 0.785398,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: marca >= i ? color : AppColors.cardHigh,
                            border: Border.all(color: Marca.tinta, width: 2),
                          ),
                        ),
                      ),
                    ),
                  Positioned(right: 0, top: -4, child: EscudoDivision(division + 1, lado: 48, apagado: parte < 1)),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Tx('$puntos de $meta puntos para subir', style: AppTheme.body(size: 13, color: AppColors.silver)),
        if (puntos < meta)
          Tx(
            'Te faltan unas $victorias victorias para pelear por el ascenso.',
            style: AppTheme.body(size: 12, color: AppColors.muted),
          ),
        if (marca < kMarcas)
          Tx(
            'Siguiente mejora desbloqueada a los ${puntosDeLaMarca(division, marca + 1)} puntos.',
            style: AppTheme.body(size: 12, color: color),
          ),
      ],
    );
  }
}

/// Lo que da y lo que quita un estilo en el combate.
class AjustesDeEstilo extends StatelessWidget {
  const AjustesDeEstilo(this.estilo, {super.key});

  final EstiloOnline estilo;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (int i = 0; i < estilo.ajustes.length; i++)
        if (estilo.ajustes[i] != 0)
          TagChip(
            '${estilo.ajustes[i] > 0 ? '+' : ''}${estilo.ajustes[i]} ${traducir(kNombreDeAtributo[i])}',
            color: estilo.ajustes[i] > 0 ? AppColors.success : AppColors.danger,
          ),
    ],
  );
}

/// En el orden de los atributos.
const List<IconData> kIconoDeAtributo = [
  Icons.sports_mma,
  Icons.sports_kabaddi,
  Icons.link,
  Icons.shield,
  Icons.flash_on,
  Icons.favorite,
  Icons.face,
  Icons.psychology,
];

/// Las insignias que puede elegir un gimnasio.
const List<(IconData, Color)> _insigniasDeGimnasio = [
  (Icons.sports_mma, Color(0xFFD6452F)),
  (Icons.local_fire_department, Color(0xFFE5782B)),
  (Icons.flash_on, Color(0xFFC9962B)),
  (Icons.pets, Color(0xFF6E8B3D)),
  (Icons.shield, Color(0xFF2E8B72)),
  (Icons.anchor, Color(0xFF2F6FB0)),
  (Icons.whatshot, Color(0xFF9B3FB5)),
  (Icons.star, Color(0xFF3F51A8)),
  (Icons.terrain, Color(0xFF7A5C46)),
  (Icons.dangerous, Color(0xFF55585F)),
  (Icons.military_tech, Color(0xFFB0305C)),
  (Icons.sports_kabaddi, Color(0xFF1F8FA8)),
];
final int kInsigniasDeGimnasio = _insigniasDeGimnasio.length;

class EscudoGimnasio extends StatelessWidget {
  const EscudoGimnasio(this.insignia, {super.key, this.lado = 48, this.elegido = false});

  final int insignia;
  final double lado;
  final bool elegido;

  @override
  Widget build(BuildContext context) {
    final (IconData icono, Color color) = _insigniasDeGimnasio[insignia % _insigniasDeGimnasio.length];
    return Container(
      width: lado,
      height: lado,
      alignment: Alignment.center,
      decoration: ShapeDecoration(
        color: color,
        shape: OctagonBorder(
          cut: lado * 0.26,
          side: BorderSide(color: elegido ? Colors.white : Marca.tinta, width: elegido ? 3 : 2),
        ),
      ),
      child: Icon(icono, size: lado * 0.56, color: Colors.white),
    );
  }
}
