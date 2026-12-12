// El editor de tu peleador (compra "Editor de tu peleador"): nombre, apodo,
// país, estilo y atributos, hasta su techo. Lo que cambia lo aplica
// `Manager.editarPeleador`.
import 'package:flutter/material.dart';

import 'fighter.dart';
import 'main.dart' show kNacionalidades;
import 'manager.dart';
import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'widgets/glow_bar.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

class EditorPeleadorScreen extends StatefulWidget {
  final Manager manager;
  const EditorPeleadorScreen({super.key, required this.manager});

  @override
  State<EditorPeleadorScreen> createState() => _EditorPeleadorScreenState();
}

class _EditorPeleadorScreenState extends State<EditorPeleadorScreen> {
  Manager get m => widget.manager;
  Fighter get f => m.currentFighter;

  late final TextEditingController _nombre = TextEditingController(text: f.name);
  late final TextEditingController _apodo = TextEditingController(text: f.nickname);
  late String _pais = m.paisDelJugador;
  late FightingStyle _estilo = f.fightingStyle;
  late final Map<AtributoEditable, int> _valores = {for (final a in AtributoEditable.values) a: m.valorDe(a)};
  String _error = '';

  @override
  void dispose() {
    _nombre.dispose();
    _apodo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final String? error = m.editarPeleador(
      nombre: _nombre.text,
      apodo: _apodo.text,
      pais: _pais,
      estilo: _estilo,
      valores: _valores,
    );
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    sfx(Sfx.success);
    await SaveGame.save(m);
    if (mounted) Navigator.of(context).pop();
  }

  Widget _campo(String etiqueta, TextEditingController c, {bool activo = true, Key? key}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx(etiqueta.toUpperCase(), style: AppTheme.label(size: 11)),
          const SizedBox(height: 4),
          // El campo de la casa, el mismo que al crear la carrera.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: ShapeDecoration(
              color: activo ? AppColors.surface : AppColors.bg,
              shape: const CorteBorder(cut: AppCut.button, side: BorderSide(color: AppColors.border)),
            ),
            child: TextField(
              key: key,
              controller: c,
              enabled: activo,
              maxLength: 30,
              textCapitalization: TextCapitalization.words,
              style: AppTheme.body(size: 15, color: activo ? AppColors.text : AppColors.muted),
              decoration: const InputDecoration(
                counterText: '',
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
        ]),
      );

  /// Elegir de una lista: el selector de la casa, que abre la hoja de opciones.
  Widget _desplegable<T>(String etiqueta, IconData icono, T valor, Map<T, String> opciones, ValueChanged<T> alElegir) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: SelectorDeOpcion<T>(
          key: Key('selector-$etiqueta'),
          etiqueta: etiqueta,
          icono: icono,
          valor: valor,
          opciones: opciones.keys.toList(),
          titulo: (o) => opciones[o] ?? '$o',
          alElegir: (v) => setState(() => alElegir(v)),
        ),
      );

  Widget _atributo(AtributoEditable a) {
    final int v = _valores[a]!;
    final int minimo = m.minimoDe(a), maximo = m.maximoDe(a);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(nombreDelAtributo(a), style: AppTheme.body(size: 13.5, color: AppColors.text, weight: FontWeight.w700)),
            const SizedBox(height: 5),
            // Hasta dónde llega: la marca es su techo.
            GlowBar(value: v / 100, color: statColor(v), height: 5, mark: maximo < 100 ? maximo / 100 : null),
          ]),
        ),
        const SizedBox(width: 6),
        Contador(
          valor: '$v',
          tamano: 20,
          color: statColor(v),
          claveMenos: Key('menos-${a.name}'),
          claveMas: Key('mas-${a.name}'),
          alMenos: v > minimo ? () => setState(() => _valores[a] = v - 1) : null,
          alMas: v < maximo ? () => setState(() => _valores[a] = v + 1) : null,
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(backgroundColor: AppColors.bg, title: Tx('TU PELEADOR', style: AppTheme.display(size: 20))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
          children: [
            _campo('Nombre', _nombre, activo: m.puedeCambiarDeNombre, key: const Key('editorNombre')),
            if (!m.puedeCambiarDeNombre)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Tx('Entrenando, el nombre de tu pupilo no se cambia: lo conoce todo el mundo.',
                    style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ),
            _campo('Apodo', _apodo),
            if (!m.entrenando)
              _desplegable<String>(
                  'Nacionalidad', Icons.flag, _pais, {for (final n in kNacionalidades) n: n}, (v) => _pais = v),
            _desplegable<FightingStyle>('Estilo', Icons.sports_mma, _estilo,
                {for (final e in FightingStyle.values) e: e.displayName}, (v) => _estilo = v),
            AppTheme.sectionHeader('Atributos'),
            OctaCard(
              padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
              child: Column(children: [for (final a in AtributoEditable.values) _atributo(a)]),
            ),
            Tx('Cada uno llega hasta su techo.', style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            if (_error.isNotEmpty) ...[
              const SizedBox(height: 10),
              Tx(_error, style: AppTheme.body(size: 13, color: AppColors.danger)),
            ],
            const SizedBox(height: 14),
            CtaButton(key: const Key('guardarEditor'), label: 'Guardar cambios', icon: Icons.check, onPressed: _guardar),
          ],
        ),
      ),
    );
  }
}
