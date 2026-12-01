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
          TextField(
            key: key,
            controller: c,
            enabled: activo,
            maxLength: 30,
            style: AppTheme.body(size: 15, color: activo ? AppColors.text : AppColors.muted),
            decoration: const InputDecoration(counterText: '', filled: true, fillColor: AppColors.card),
          ),
        ]),
      );

  Widget _desplegable<T>(String etiqueta, T valor, Map<T, String> opciones, ValueChanged<T> alElegir) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx(etiqueta.toUpperCase(), style: AppTheme.label(size: 11)),
          const SizedBox(height: 4),
          DropdownButtonFormField<T>(
            initialValue: opciones.containsKey(valor) ? valor : null,
            isExpanded: true,
            dropdownColor: AppColors.card,
            decoration: const InputDecoration(filled: true, fillColor: AppColors.card),
            items: [
              for (final o in opciones.entries)
                DropdownMenuItem(value: o.key, child: Tx(o.value, style: AppTheme.body(size: 14, color: AppColors.text))),
            ],
            onChanged: (v) {
              if (v != null) setState(() => alElegir(v));
            },
          ),
        ]),
      );

  Widget _atributo(AtributoEditable a) {
    final int v = _valores[a]!;
    final int minimo = m.minimoDe(a), maximo = m.maximoDe(a);
    Widget boton(IconData i, int paso, bool activo, Key key) => IconButton(
          key: key,
          icon: Icon(i, color: activo ? AppTheme.skin.ink : AppColors.faint),
          onPressed: activo ? () => setState(() => _valores[a] = v + paso) : null,
        );
    return Row(children: [
      Expanded(child: Tx(nombreDelAtributo(a), style: AppTheme.body(size: 14, color: AppColors.text))),
      boton(Icons.remove, -1, v > minimo, Key('menos-${a.name}')),
      SizedBox(
        width: 44,
        child: Tx('$v', textAlign: TextAlign.center, style: AppTheme.stat(size: 20, color: statColor(v))),
      ),
      boton(Icons.add, 1, v < maximo, Key('mas-${a.name}')),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(backgroundColor: AppColors.bg, title: Tx('EDITOR', style: AppTheme.display(size: 20))),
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
              _desplegable<String>('Nacionalidad', _pais, {for (final n in kNacionalidades) n: n}, (v) => _pais = v),
            _desplegable<FightingStyle>('Estilo', _estilo, {for (final e in FightingStyle.values) e: e.displayName},
                (v) => _estilo = v),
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
