/// Buscar a cualquiera por su nombre o su apodo. Lo usa el Ranking y el
/// comparador; quién sale y qué pasa al elegirle lo pone quien lo abre
/// (home/buscar_peleador.dart).
library;

import 'package:flutter/material.dart';

import '../fighter.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import 'buscador_ui.dart' show sinAcentos;
import 'kit.dart';
import 'tx.dart';

/// Cuántos se enseñan como mucho: con más, mejor escribir otra palabra.
const int kTopeDeBusqueda = 60;

class BuscarPeleador extends StatefulWidget {
  const BuscarPeleador({super.key, required this.todos, required this.sugeridos, required this.detalle, required this.alElegir});

  final List<Fighter> todos;

  /// Lo que se ve antes de escribir nada: tus rivales.
  final List<Fighter> sugeridos;

  /// La línea de debajo de cada nombre.
  final String Function(Fighter) detalle;

  final void Function(BuildContext, Fighter) alElegir;

  @override
  State<BuscarPeleador> createState() => _BuscarPeleadorState();
}

class _BuscarPeleadorState extends State<BuscarPeleador> {
  String _busca = '';
  List<Fighter> _salen = const [];

  /// Los nombres sin acentos, hechos una vez: son miles y se escribe letra a
  /// letra.
  late final List<String> _nombres = [for (final f in widget.todos) sinAcentos('${f.name} ${f.nickname}')];

  void _filtrar(String v) {
    final List<String> palabras = sinAcentos(v).split(' ').where((p) => p.isNotEmpty).toList();
    final List<Fighter> primero = [], despues = [];
    if (palabras.isNotEmpty) {
      for (int i = 0; i < widget.todos.length; i++) {
        final String n = _nombres[i];
        if (!palabras.every(n.contains)) continue;
        // Los que empiezan por lo escrito, delante.
        (n.startsWith(palabras.first) ? primero : despues).add(widget.todos[i]);
      }
    }
    int mejor(Fighter a, Fighter b) => b.wins.compareTo(a.wins);
    primero.sort(mejor);
    despues.sort(mejor);
    setState(() {
      _busca = v.trim();
      _salen = [...primero, ...despues];
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool vacio = _busca.isEmpty;
    final List<Fighter> lista = vacio ? widget.sugeridos : _salen.take(kTopeDeBusqueda).toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: TextField(
          key: const Key('campoDePeleador'),
          onChanged: _filtrar,
          textInputAction: TextInputAction.search,
          style: AppTheme.body(size: 14, color: AppColors.text),
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search, color: AppColors.muted, size: 20),
            hintText: traducir('Nombre o apodo'),
          ),
        ),
      ),
      Expanded(
        child: !vacio && lista.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: Tx('Nadie con ese nombre.', textAlign: TextAlign.center),
              )
            : ListView.builder(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                itemCount: lista.length + 1,
                itemBuilder: (ctx, i) {
                  if (i == 0) {
                    if (vacio) {
                      return lista.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.all(8),
                              child: Tx('Escribe un nombre.', textAlign: TextAlign.center),
                            )
                          : AppTheme.sectionHeader('Tus rivales');
                    }
                    return _salen.length > kTopeDeBusqueda
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: AppSpace.sm),
                            child: Tx('Salen ${_salen.length}: escribe algo más para afinar.',
                                style: AppTheme.body(size: 12, color: AppColors.muted)),
                          )
                        : const SizedBox.shrink();
                  }
                  final Fighter f = lista[i - 1];
                  return FilaLinea(
                    key: ValueKey('peleador-${f.name}'),
                    titulo: f.name,
                    detalle: widget.detalle(f),
                    icono: Icons.person,
                    margin: const EdgeInsets.only(bottom: AppSpace.xs),
                    onTap: () => widget.alElegir(ctx, f),
                  );
                },
              ),
      ),
    ]);
  }
}
