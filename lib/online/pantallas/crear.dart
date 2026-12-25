/// El peleador nuevo, solo para el online: nombre, estilo y 480 puntos.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/anim.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../aspecto_online.dart';
import '../red.dart';
import '../reglas_online.dart';
import 'comun.dart';
import 'piezas.dart';

class CrearOnline extends StatefulWidget {
  const CrearOnline({super.key, required this.servicio, required this.alCrear});

  final ServicioOnline servicio;
  final VoidCallback alCrear;

  @override
  State<CrearOnline> createState() => _CrearOnlineState();
}

class _CrearOnlineState extends State<CrearOnline> {
  final TextEditingController _nombre = TextEditingController();
  EstiloOnline _estilo = EstiloOnline.completo;
  final List<int> _base = List.filled(kAtributosOnline.length, kPuntosDeSalida ~/ 8);
  bool _ocupado = false;
  int _retrato = 0;

  int get _libres => kPuntosDeSalida - _base.fold(0, (s, v) => s + v);

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    setState(() => _ocupado = true);
    try {
      await widget.servicio.crear(_nombre.text, _estilo, _base, retrato: _retrato);
      if (mounted) widget.alCrear();
    } catch (e) {
      if (mounted) {
        avisarError(context, e);
        setState(() => _ocupado = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool listo = _libres == 0 && _nombre.text.trim().length >= 3 && !_ocupado;
    return MarcoOnline(
      titulo: 'Tu peleador online',
      abajo: CtaButton(label: 'Crear peleador', onPressed: listo ? _crear : null),
      hijos: [
        CartelPeleador(
          retrato: _retrato,
          nombre: _nombre.text.trim().isEmpty ? traducir('Tu peleador') : _nombre.text.trim(),
          estilo: _estilo,
          media: mediaDe(_base),
          alto: 300,
        ),
        const SizedBox(height: 10),
        // Los siete, de un vistazo: se toca la cara.
        LayoutBuilder(
          builder: (context, caja) {
            final double lado = (caja.maxWidth - 6 * (kRetratos - 1)) / kRetratos;
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (int i = 0; i < kRetratos; i++)
                  Pressable(
                    key: Key('retrato_$i'),
                    onTap: () => setState(() => _retrato = i),
                    child: Container(
                      foregroundDecoration: BoxDecoration(
                        border: Border.all(
                          color: i == _retrato ? AppColors.gold : AppColors.border,
                          width: i == _retrato ? 3 : 1,
                        ),
                      ),
                      color: AppColors.cardHigh,
                      child: CaraOnline(i, lado: lado),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _nombre,
          maxLength: 20,
          onChanged: (_) => setState(() {}),
          style: AppTheme.body(size: 16),
          decoration: InputDecoration(
            hintText: traducir('Nombre de tu peleador'),
            prefixIcon: const Icon(Icons.badge_outlined),
          ),
        ),
        PanelCard(
          etiqueta: 'Estilo',
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in EstiloOnline.values)
                  ChipCinta(nombreDelEstilo(e), elegida: e == _estilo, onTap: () => setState(() => _estilo = e)),
              ],
            ),
            const SizedBox(height: 10),
            AjustesDeEstilo(_estilo),
          ],
        ),
        PanelCard(
          etiqueta: 'Atributos',
          trailing: Tx('Quedan $_libres', style: AppTheme.label(size: 12)),
          children: [
            for (int i = 0; i < _base.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Tx(kNombreDeAtributo[i], style: AppTheme.body(size: 14)),
                          const SizedBox(height: 5),
                          GlowBar(value: _base[i] / kTopeDeAtributo, color: AppTheme.skin.ink, height: 7),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Contador(
                      valor: '${_base[i]}',
                      alMenos: _base[i] > kMinimoDeSalida ? () => setState(() => _base[i]--) : null,
                      alMas: _base[i] < kMaximoDeSalida && _libres > 0 ? () => setState(() => _base[i]++) : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
