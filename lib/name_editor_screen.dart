import 'package:flutter/material.dart';

import 'fighter.dart';
import 'fighter_database.dart';
import 'league.dart';
import 'name_overrides.dart';
import 'app_lang.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'widgets/anim.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'traduccion/traducir.dart';

/// Editor de nombres, al estilo de los editores de World of Mixed Martial Arts.
///
/// El juego se publica con los nombres de la base. Aquí cada jugador puede
/// poner los que quiera **en su propio móvil**: se guardan aparte de la
/// partida y no viajan con el APK.
class NameEditorScreen extends StatefulWidget {
  const NameEditorScreen({super.key});

  @override
  State<NameEditorScreen> createState() => _NameEditorScreenState();
}

class _NameEditorScreenState extends State<NameEditorScreen> {
  /// La base solo se genera una vez (son once mil peleadores), y otra vez si
  /// los nombres han cambiado desde fuera (un paquete de la comunidad).
  static List<Fighter>? _base;
  static int _revisionBase = -1;

  final _busquedaCtrl = TextEditingController();
  String _busqueda = '';
  int _pestana = 0; // 0 = promotoras, 1 = peleadores

  @override
  void initState() {
    super.initState();
    if (_base == null || _revisionBase != NameOverrides.revision) {
      _base = generateDatabase();
      _revisionBase = NameOverrides.revision;
    }
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  // ── Diálogo de renombrado ───────────────────────────────────────────────

  Future<void> _renombrar(String original, String actual) async {
    final ctrl = TextEditingController(text: actual);
    final nuevo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(original, style: AppTheme.display(size: 19)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              style: AppTheme.body(size: 15, color: AppColors.text),
              decoration: InputDecoration(labelText: t('newName')),
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
            const SizedBox(height: 10),
            Tx(t('emptyToRestore'), style: AppTheme.body(size: 12, color: AppColors.muted)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Tx(t('cancel2')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Tx(t('save2')),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (nuevo == null || !mounted) return;

    // Dos peleadores con el mismo nombre son uno para el juego, que los
    // distingue por nombre: el historial y el cinturón se mezclarían. Con los
    // nombres reales en la base es fácil dar con uno que ya existe.
    final String limpio = nuevo.trim();
    final bool esPeleador = _base!.any((f) => (f.nombreOriginal ?? f.name) == original);
    final bool repetido = esPeleador &&
        limpio != original &&
        _base!.any((f) => f.name == limpio && (f.nombreOriginal ?? f.name) != original);
    if (repetido) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Tx('Ya hay un peleador que se llama $limpio. Elige otro nombre.'),
      ));
      return;
    }

    await NameOverrides.poner(original, nuevo);
    NameOverrides.aplicarALigas();
    // La base en memoria se regenera para que la lista muestre lo nuevo.
    _base = generateDatabase();
    _revisionBase = NameOverrides.revision;
    if (mounted) setState(() {});
  }

  Future<void> _restaurarTodo() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(t('restoreAllQ'), style: AppTheme.display(size: 19)),
        content: Tx(
          'Se borrarán los ${NameOverrides.cuantos} nombres que has cambiado. '
          'La partida no se toca.',
          style: AppTheme.body(size: 14, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Tx('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Tx(t('restore'), style: const TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await NameOverrides.borrarTodo();
    NameOverrides.aplicarALigas();
    _base = generateDatabase();
    _revisionBase = NameOverrides.revision;
    if (mounted) setState(() {});
  }

  // ── Filas ───────────────────────────────────────────────────────────────

  Widget _fila({
    required String original,
    required String actual,
    required String detalle,
  }) {
    final cambiado = actual != original;
    return OctaCard(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
      border: cambiado ? AppColors.gold.withValues(alpha: 0.45) : null,
      onTap: () => _renombrar(original, actual),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(actual,
                style: AppTheme.body(
                    size: 14,
                    color: cambiado ? AppColors.gold : AppColors.text,
                    weight: FontWeight.w500)),
            Tx(cambiado ? 'Antes: $original, $detalle' : detalle,
                style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Icon(cambiado ? Icons.edit : Icons.edit_outlined,
            size: 16, color: cambiado ? AppColors.gold : AppColors.muted),
      ]),
    );
  }

  List<Widget> _promotoras() {
    final q = _busqueda.toLowerCase();
    final out = <Widget>[];
    for (final l in availableLeagues) {
      final original = NameOverrides.originalDeLiga(l);
      if (q.isNotEmpty &&
          !l.name.toLowerCase().contains(q) &&
          !original.toLowerCase().contains(q)) {
        continue;
      }
      out.add(_fila(
        original: original,
        actual: l.name,
        detalle: '${l.siglas}  ·  ${l.region}',
      ));
    }
    return out;
  }

  List<Widget> _peleadores() {
    final q = _busqueda.trim().toLowerCase();
    if (q.length < 2) return const [];
    final out = <Widget>[];
    for (final f in _base!) {
      // El original es la clave del mapa: el nombre del juego, que se guarda
      // aparte cuando el editor o un paquete se lo cambian.
      final String original = f.nombreOriginal ?? f.name;
      if (!f.name.toLowerCase().contains(q) && !original.toLowerCase().contains(q)) continue;
      out.add(_fila(
        original: original,
        actual: f.name,
        detalle: '${f.weightClass.split(' ').first}  ·  ${f.recordString}',
      ));
      if (out.length >= 60) break; // no pintar miles de filas de golpe
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final filas = _pestana == 0 ? _promotoras() : _peleadores();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.silver, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Tx(t('nameEditor').toUpperCase(), style: AppTheme.display(size: 20)),
        actions: [
          if (NameOverrides.hayAlguno)
            IconButton(
              tooltip: t('restoreAll'),
              onPressed: _restaurarTodo,
              icon: const Icon(Icons.restart_alt, color: AppColors.danger, size: 20),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const SizedBox(height: 10),
            Tx('${t('editorNote')}${t('editorNoteTail')}',
                style: AppTheme.body(size: 12.5, height: 1.4)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _tab('Promotoras', 0)),
              const SizedBox(width: 8),
              Expanded(child: _tab('Peleadores', 1)),
            ]),
            const SizedBox(height: 10),
            TextField(
              controller: _busquedaCtrl,
              style: AppTheme.body(size: 14, color: AppColors.text),
              decoration: InputDecoration(
                isDense: true,
                hintText: traducir(_pestana == 0
                    ? 'Buscar promotora'
                    : 'Buscar peleador (mínimo 2 letras)'),
                prefixIcon: const Icon(Icons.search, color: AppColors.muted, size: 18),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filas.isEmpty
                  ? Center(
                      child: Tx(
                        _pestana == 1 && _busqueda.trim().length < 2
                            ? 'Escribe al menos 2 letras para buscar\nentre los '
                                '${_base!.length} peleadores.'
                            : 'Sin resultados.',
                        textAlign: TextAlign.center,
                        style: AppTheme.body(size: 13, color: AppColors.muted, height: 1.5),
                      ),
                    )
                  : ListView(children: filas),
            ),
            if (NameOverrides.hayAlguno)
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Tx('${NameOverrides.cuantos} nombres cambiados',
                    textAlign: TextAlign.center,
                    style: AppTheme.body(size: 11.5, color: AppColors.gold)),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _tab(String label, int idx) {
    final bool sel = _pestana == idx;
    final Color tinta = AppTheme.skin.ink;
    return Pressable(
      sonido: Sfx.select,
      onTap: () => setState(() {
        _pestana = idx;
        _busqueda = '';
        _busquedaCtrl.clear();
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          color: sel ? tinta.withValues(alpha: 0.12) : AppColors.card,
          shape: CorteBorder(cut: AppCut.chip,
            side: BorderSide(color: sel ? tinta : AppColors.border),
          ),
        ),
        child: Tx(label.toUpperCase(),
            style: AppTheme.display(size: 13, color: sel ? AppColors.text : AppColors.muted)),
      ),
    );
  }
}
