/// El peleador nuevo, solo para el online: nombre, estilo y 480 puntos.
library;

import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/imagenes_apps.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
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

  int get _libres => kPuntosDeSalida - _base.fold(0, (s, v) => s + v);

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _crear() async {
    setState(() => _ocupado = true);
    try {
      await widget.servicio.crear(_nombre.text, _estilo, _base);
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
        Escenario(foto: Escena.guardia, clave: 'online', alto: 168, hijos: [
          if (_nombre.text.trim().length >= 3)
            Positioned(right: 8, bottom: 0, child: Figura(_nombre.text.trim(), color: AppTheme.skin.ink, alto: 156)),
          const Positioned(
            left: 14,
            bottom: 14,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              TituloMarca('ONLINE', size: 38, color: Marca.oro),
              SizedBox(height: 6),
              CintaMarca('Temporadas y divisiones', size: 12),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: _nombre,
          maxLength: 20,
          onChanged: (_) => setState(() {}),
          style: AppTheme.body(size: 16),
          decoration: InputDecoration(
              hintText: traducir('Nombre de tu peleador'), prefixIcon: const Icon(Icons.badge_outlined)),
        ),
        PanelCard(etiqueta: 'Estilo', children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in EstiloOnline.values)
              ChipCinta(nombreDelEstilo(e), elegida: e == _estilo, onTap: () => setState(() => _estilo = e)),
          ]),
          const SizedBox(height: 10),
          AjustesDeEstilo(_estilo),
        ]),
        PanelCard(etiqueta: 'Atributos', trailing: Tx('Quedan $_libres', style: AppTheme.label(size: 12)), children: [
          for (int i = 0; i < _base.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(kNombreDeAtributo[i], style: AppTheme.body(size: 14)),
                    const SizedBox(height: 5),
                    GlowBar(value: _base[i] / kTopeDeAtributo, color: AppTheme.skin.ink, height: 7),
                  ]),
                ),
                const SizedBox(width: 10),
                Contador(
                  valor: '${_base[i]}',
                  alMenos: _base[i] > kMinimoDeSalida ? () => setState(() => _base[i]--) : null,
                  alMas: _base[i] < kMaximoDeSalida && _libres > 0 ? () => setState(() => _base[i]++) : null,
                ),
              ]),
            ),
        ]),
      ],
    );
  }
}
