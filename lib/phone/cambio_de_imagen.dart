// Cambiar de imagen entre peleas: peinado, color, barba y tatuajes, con lo que
// cuesta a la vista. Las reglas y lo que se comenta, en `Manager`
// (cambiarDeImagen).
import 'package:flutter/material.dart';

import '../aspecto.dart';
import '../imagen.dart';
import '../manager.dart';
import '../theme/app_theme.dart';
import '../widgets/aviso_movil.dart';
import '../widgets/kit.dart';
import '../widgets/resumen_animado.dart' show FiguraDeLuchador;
import '../widgets/tx.dart';

class CambioDeImagenScreen extends StatefulWidget {
  const CambioDeImagenScreen({super.key, required this.manager, this.alCambiar});
  final Manager manager;
  final VoidCallback? alCambiar;

  @override
  State<CambioDeImagenScreen> createState() => _CambioDeImagenScreenState();
}

class _CambioDeImagenScreenState extends State<CambioDeImagenScreen> {
  Manager get m => widget.manager;
  late AspectoElegido _nuevo = m.tuAspecto;

  void _pon(AspectoElegido a) => setState(() => _nuevo = a);

  void _hacer() {
    final String dicho = m.cambiarDeImagen(_nuevo);
    widget.alCambiar?.call();
    avisar(context, dicho);
    Navigator.of(context).pop();
  }

  Widget _titulo(String t) => Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 8),
        child: AppTheme.sectionHeader(t),
      );

  Widget _opciones(List<String> nombres, int elegida, void Function(int) alElegir, String clave) => Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (int i = 0; i < nombres.length; i++)
            ChipCinta(nombres[i], key: Key('$clave-$i'), elegida: i == elegida, onTap: () => alElegir(i)),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final AspectoElegido antes = m.tuAspecto;
    final int coste = costeDeCambiarDeImagen(antes, _nuevo);
    final String? no = coste == 0 ? null : m.porQueNoCambias(_nuevo);
    return Scaffold(
      appBar: AppBar(title: const Tx('Cambiar de imagen')),
      body: Column(children: [
        Expanded(
          // Todo se monta a la vez: son cuatro filas y la figura.
          child: SingleChildScrollView(
            key: const Key('cambioDeImagen'),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                height: 230,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: FiguraDeLuchador(aspecto: _nuevo, esquina: AppTheme.skin.primary, alto: 220),
                ),
              ),
              _titulo('Peinado'),
              _opciones(kNombresDePeinado, _nuevo.peinado, (i) => _pon(_nuevo.con(peinado: i)), 'peinado'),
              _titulo('Color de pelo'),
              _opciones(kNombresDePelo, _nuevo.pelo, (i) => _pon(_nuevo.con(pelo: i)), 'pelo'),
              _titulo('Barba'),
              _opciones(kNombresDeBarba, _nuevo.barba, (i) => _pon(_nuevo.con(barba: i)), 'barba'),
              _titulo('Tatuajes'),
              _opciones(kNombresDeTatuajes, _nuevo.tatuajes, (i) => _pon(_nuevo.con(tatuajes: i)), 'tatuaje'),
              const SizedBox(height: 8),
              Tx('Un tatuaje nuevo necesita unas semanas sin golpes. Borrarlo se hace con láser.',
                  style: AppTheme.body(size: 12, color: AppColors.muted)),
            ]),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (no != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Tx(no, key: const Key('noCambias'), textAlign: TextAlign.center,
                      style: AppTheme.body(size: 12.5, color: AppColors.danger)),
                ),
              CtaButton(
                key: const Key('hacerCambio'),
                label: coste == 0 ? 'Sin cambios' : 'Hacer el cambio · ${fmtDinero(coste)}',
                onPressed: coste == 0 || no != null ? null : _hacer,
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
