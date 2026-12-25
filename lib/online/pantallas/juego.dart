/// Las piezas del online con la misma hechura que las del juego: la barra de
/// arriba, la franja de tu peleador, los medidores, el historial, los datos de la pelea y la ficha.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/kit.dart';
import '../../widgets/mma_fighter_card.dart';
import '../../widgets/tx.dart';
import '../pelea_online.dart';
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
        EscudoDivision(estado.division, lado: 48),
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${estado.victorias}-${estado.derrotas}-${estado.empates}',
              style: AppTheme.stat(size: 18, color: AppColors.chalk),
            ),
            if (estado.ultimas.isNotEmpty) ...[
              const SizedBox(height: 5),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // La más reciente, a la derecha.
                  for (final u in estado.ultimas.reversed)
                    Container(
                      width: 15,
                      height: 15,
                      margin: const EdgeInsets.only(left: 3),
                      alignment: Alignment.center,
                      color: _colorDe(u.resultado),
                      // Un icono y no la letra: se entiende en los tres idiomas.
                      child: Icon(
                        u.resultado == 'V' ? Icons.check : (u.resultado == 'D' ? Icons.close : Icons.remove),
                        size: 11,
                        color: AppColors.bg,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ],
    ),
  );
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

Color _colorDe(String resultado) =>
    resultado == 'V' ? AppColors.success : (resultado == 'D' ? AppColors.danger : AppColors.silver);

/// Tus últimas peleas, de la más reciente a la más antigua.
class HistorialOnline extends StatelessWidget {
  const HistorialOnline({super.key, required this.peleas});

  final List<PeleaAnterior> peleas;

  @override
  Widget build(BuildContext context) => PanelCard(
    etiqueta: 'Últimas peleas',
    icono: Icons.history,
    children: [
      if (peleas.isEmpty) Tx('Todavía no has peleado.', style: AppTheme.body(size: 13, color: AppColors.muted)),
      for (final u in peleas)
        Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
          decoration: BoxDecoration(
            color: AppColors.cardHigh,
            border: Border(left: BorderSide(color: _colorDe(u.resultado), width: 3)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(u.contra, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15)),
              ),
              Tx(
                u.resultado == 'V' ? 'Ganó' : (u.resultado == 'D' ? 'Perdió' : 'Empate'),
                style: AppTheme.label(size: 11, color: _colorDe(u.resultado)),
              ),
              const SizedBox(width: 10),
              Text('${u.metodo} R${u.asalto}', style: AppTheme.label(size: 11)),
            ],
          ),
        ),
    ],
  );
}

/// Los dos nombres, cada uno con su color, y en medio lo que toque (el reloj).
class MarcadorOnline extends StatelessWidget {
  const MarcadorOnline({super.key, required this.yo, required this.rival, required this.enMedio});

  final String yo, rival;
  final Widget enMedio;

  Widget _lado(String nombre, Color color, {required bool derecha}) => Expanded(
    child: Column(
      crossAxisAlignment: derecha ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: derecha ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(nombre.toUpperCase(), maxLines: 1, style: AppTheme.display(size: 17)),
        ),
        const SizedBox(height: 4),
        Container(width: 44, height: 3, color: color),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => OctaCard(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Row(
      children: [
        _lado(yo, AppTheme.skin.ink, derecha: false),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: enMedio),
        _lado(rival, AppTheme.rival, derecha: true),
      ],
    ),
  );
}

/// Lo que ha pasado en la jaula (en un asalto, o en toda la pelea), tú contra él.
class DatosDePelea extends StatelessWidget {
  const DatosDePelea({
    super.key,
    required this.titulo,
    required this.fotogramas,
    required this.soyB,
    this.comoLlegan = false,
  });

  final String titulo;
  final List<Fotograma> fotogramas;
  final bool soyB;

  /// Además, cómo está cada uno al acabar.
  final bool comoLlegan;

  @override
  Widget build(BuildContext context) {
    final int yo = soyB ? 1 : 0, el = 1 - yo;
    int suma(List<int> Function(Fotograma) de, int lado) => fotogramas.fold(0, (s, f) => s + de(f)[lado]);
    Widget fila(String rotulo, List<int> Function(Fotograma) de) => DuelRow(rotulo, suma(de, yo), suma(de, el));
    final Fotograma ultimo = fotogramas.last;
    final Barras a = ultimo.despues[yo], b = ultimo.despues[el];
    Widget estado(String rotulo, double x, double y) => DuelRow(rotulo, x.round(), y.round(), maximo: 100);
    return PanelCard(
      etiqueta: titulo,
      icono: Icons.insights,
      children: [
        fila('GOLPES', (f) => f.golpes),
        fila('DERRIBOS', (f) => f.derribos),
        fila('SUMISIONES', (f) => f.sumisiones),
        fila('CAÍDAS', (f) => f.caidas),
        if (comoLlegan) ...[
          const SizedBox(height: 8),
          Center(
            child: Tx('CÓMO QUEDÁIS', style: AppTheme.label(size: 10, color: AppColors.muted)),
          ),
          const SizedBox(height: 2),
          estado('CABEZA', a.cabeza, b.cabeza),
          estado('CUERPO', a.cuerpo, b.cuerpo),
          estado('PIERNAS', a.piernas, b.piernas),
          estado('CARDIO', a.aire, b.aire),
        ],
      ],
    );
  }
}

/// Has cambiado de división: la insignia nueva, en grande.
class Ascenso extends StatelessWidget {
  const Ascenso({super.key, required this.antes, required this.ahora});

  final int antes, ahora;

  @override
  Widget build(BuildContext context) {
    final bool sube = ahora > antes;
    final Color color = kColorDeDivision[ahora - 1].$1;
    return PanelCard(
      etiqueta: sube ? 'Ascenso' : 'Descenso',
      icono: Icons.military_tech,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            EscudoDivision(antes, lado: 56, apagado: true),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Icon(sube ? Icons.keyboard_double_arrow_right : Icons.trending_down, color: color, size: 30),
            ),
            InsigniaQueEntra(ahora, lado: 132),
          ],
        ),
        const SizedBox(height: 8),
        Tx(
          kNombreDeDivision[ahora - 1].toUpperCase(),
          textAlign: TextAlign.center,
          style: AppTheme.display(size: 26, color: color),
        ),
      ],
    );
  }
}
