import 'package:flutter/material.dart';

import 'fighter.dart';
import 'fighter_database.dart';
import 'league.dart';
import 'name_overrides.dart';
import 'widgets/mma_fighter_card.dart';
import 'app_lang.dart';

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
  /// La base solo se genera una vez: son 2.401 peleadores.
  static List<Fighter>? _base;

  final _busquedaCtrl = TextEditingController();
  String _busqueda = '';
  int _pestana = 0; // 0 = promotoras, 1 = peleadores

  @override
  void initState() {
    super.initState();
    _base ??= generateDatabase();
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
        backgroundColor: MmaColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: MmaColors.borderDark),
        ),
        title: Text(
          original,
          style: const TextStyle(
              color: MmaColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w900),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: ctrl,
              autofocus: true,
              style: const TextStyle(color: MmaColors.textPrimary),
              decoration: InputDecoration(
                labelText: t('newName'),
                labelStyle: TextStyle(color: MmaColors.textMuted),
                enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: MmaColors.borderDark)),
                focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: MmaColors.electricYellow)),
              ),
              onSubmitted: (v) => Navigator.pop(ctx, v),
            ),
            const SizedBox(height: 10),
            Text(
              t('emptyToRestore'),
              style: TextStyle(color: MmaColors.textMuted, fontSize: 11),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('cancel2'),
                style: TextStyle(color: MmaColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: Text(t('save2'),
                style: TextStyle(color: MmaColors.electricYellow)),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (nuevo == null || !mounted) return;

    await NameOverrides.poner(original, nuevo);
    NameOverrides.aplicarALigas();
    // La base en memoria se regenera para que la lista muestre lo nuevo.
    _base = generateDatabase();
    NameOverrides.aplicarAPeleadores(_base!);
    if (mounted) setState(() {});
  }

  Future<void> _restaurarTodo() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MmaColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: MmaColors.borderDark),
        ),
        title: Text(t('restoreAllQ'),
            style: TextStyle(color: MmaColors.textPrimary, fontSize: 15)),
        content: Text(
          'Se borrarán los ${NameOverrides.cuantos} nombres que has cambiado. '
          'La partida no se toca.',
          style: const TextStyle(color: MmaColors.textSecondary, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('No',
                style: TextStyle(color: MmaColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('restore'),
                style: TextStyle(color: MmaColors.bloodRed)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await NameOverrides.borrarTodo();
    NameOverrides.aplicarALigas();
    _base = generateDatabase();
    if (mounted) setState(() {});
  }

  // ── Filas ───────────────────────────────────────────────────────────────

  Widget _fila({
    required String original,
    required String actual,
    required String detalle,
  }) {
    final cambiado = actual != original;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: cambiado
                ? MmaColors.electricYellow.withValues(alpha: 0.45)
                : MmaColors.borderDark),
      ),
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        title: Text(actual,
            style: TextStyle(
                color: cambiado
                    ? MmaColors.electricYellow
                    : MmaColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
        subtitle: Text(
          cambiado ? 'antes: $original  ·  $detalle' : detalle,
          style: const TextStyle(color: MmaColors.textMuted, fontSize: 11),
        ),
        trailing: Icon(cambiado ? Icons.edit : Icons.edit_outlined,
            size: 16,
            color: cambiado ? MmaColors.electricYellow : MmaColors.textMuted),
        onTap: () => _renombrar(original, actual),
      ),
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
        detalle: '${l.acronym}  ·  ${l.region}',
      ));
    }
    return out;
  }

  List<Widget> _peleadores() {
    final q = _busqueda.trim().toLowerCase();
    if (q.length < 2) return const [];
    final out = <Widget>[];
    for (final f in _base!) {
      if (!f.name.toLowerCase().contains(q)) continue;
      // El original es la clave del mapa; si ya está renombrado, hay que
      // buscarla al revés para no perderla.
      String original = f.name;
      for (final e in NameOverrides.todos.entries) {
        if (e.value == f.name) {
          original = e.key;
          break;
        }
      }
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
      backgroundColor: MmaColors.bgVoid,
      appBar: AppBar(
        backgroundColor: MmaColors.bgVoid,
        elevation: 0,
        iconTheme: const IconThemeData(color: MmaColors.bloodRed),
        title: Text(t('nameEditor'),
            style: TextStyle(
                color: MmaColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w900,
                letterSpacing: 2)),
        actions: [
          if (NameOverrides.hayAlguno)
            IconButton(
              tooltip: t('restoreAll'),
              onPressed: _restaurarTodo,
              icon: const Icon(Icons.restart_alt,
                  color: MmaColors.bloodRed, size: 20),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Column(children: [
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: MmaColors.bgCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: MmaColors.electricYellow.withValues(alpha: 0.3)),
              ),
              child: Text(
                '${t('editorNote')}${t('editorNoteTail')}',
                style: TextStyle(
                    color: MmaColors.textSecondary, fontSize: 11, height: 1.4),
              ),
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _tab('PROMOTORAS', 0)),
              const SizedBox(width: 8),
              Expanded(child: _tab('PELEADORES', 1)),
            ]),
            const SizedBox(height: 10),
            TextField(
              controller: _busquedaCtrl,
              style: const TextStyle(color: MmaColors.textPrimary, fontSize: 14),
              decoration: InputDecoration(
                isDense: true,
                hintText: _pestana == 0
                    ? 'Buscar promotora…'
                    : 'Buscar peleador (mínimo 2 letras)…',
                hintStyle:
                    const TextStyle(color: MmaColors.textMuted, fontSize: 13),
                prefixIcon:
                    const Icon(Icons.search, color: MmaColors.textMuted, size: 18),
                filled: true,
                fillColor: MmaColors.bgCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: MmaColors.borderDark),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: MmaColors.borderDark),
                ),
              ),
              onChanged: (v) => setState(() => _busqueda = v),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: filas.isEmpty
                  ? Center(
                      child: Text(
                        _pestana == 1 && _busqueda.trim().length < 2
                            ? 'Escribe al menos 2 letras para buscar\nentre los '
                                '${_base!.length} peleadores.'
                            : 'Sin resultados.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: MmaColors.textMuted, fontSize: 12, height: 1.5),
                      ),
                    )
                  : ListView(children: filas),
            ),
            if (NameOverrides.hayAlguno)
              Padding(
                padding: const EdgeInsets.only(bottom: 8, top: 4),
                child: Text('${NameOverrides.cuantos} nombres cambiados',
                    style: const TextStyle(
                        color: MmaColors.electricYellow, fontSize: 11)),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _tab(String label, int idx) {
    final sel = _pestana == idx;
    return GestureDetector(
      onTap: () => setState(() {
        _pestana = idx;
        _busqueda = '';
        _busquedaCtrl.clear();
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: sel
              ? MmaColors.bloodRed.withValues(alpha: 0.15)
              : MmaColors.bgCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: sel ? MmaColors.bloodRed : MmaColors.borderDark),
        ),
        child: Text(label,
            style: TextStyle(
                color: sel ? MmaColors.bloodRed : MmaColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2)),
      ),
    );
  }
}
