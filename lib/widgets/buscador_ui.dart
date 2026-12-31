/// «¿Dónde está?»: se escribe lo que se busca y se va. El índice lo monta quien
/// sabe adónde lleva cada cosa (home/app_buscar.dart); aquí solo se busca.
library;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import 'kit.dart';
import 'tx.dart';

/// Una cosa del juego: cómo se llama, dónde está, con qué otras palabras se
/// busca y cómo se llega.
typedef Hallazgo = ({String titulo, String donde, String claves, IconData icono, String id, VoidCallback abrir});

/// En minúsculas y sin acentos, para que «mansion» encuentre «Mansión».
String sinAcentos(String s) {
  // En códigos, para que no parezca un texto sin traducir.
  const String de = '\u00e1\u00e0\u00e2\u00e3\u00e4\u00e9\u00e8\u00ea\u00eb\u00ed\u00ec\u00ee\u00ef\u00f3\u00f2\u00f4\u00f5\u00f6\u00fa\u00f9\u00fb\u00fc\u00f1\u00e7';
  const String a = 'aaaaaeeeeiiiiooooouuuunc';
  final StringBuffer r = StringBuffer();
  for (final int c in s.toLowerCase().runes) {
    final String x = String.fromCharCode(c);
    final int i = de.indexOf(x);
    r.write(i < 0 ? x : a[i]);
  }
  return r.toString();
}

class Buscador extends StatefulWidget {
  final List<Hallazgo> todo;
  const Buscador({super.key, required this.todo});

  @override
  State<Buscador> createState() => _BuscadorState();
}

class _BuscadorState extends State<Buscador> {
  String _busca = '';

  /// Lo que casa con todas las palabras escritas, en su idioma.
  List<Hallazgo> get _salen {
    final List<String> palabras = sinAcentos(_busca).split(' ').where((p) => p.isNotEmpty).toList();
    if (palabras.isEmpty) return widget.todo;
    bool casa(Hallazgo h) {
      final String texto = sinAcentos('${traducir(h.titulo)} ${traducir(h.donde)} ${traducir(h.claves)}');
      return palabras.every(texto.contains);
    }

    return widget.todo.where(casa).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<Hallazgo> salen = _salen;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: TextField(
          key: const Key('campoDeBuscar'),
          onChanged: (v) => setState(() => _busca = v.trim()),
          textInputAction: TextInputAction.search,
          style: AppTheme.body(size: 14, color: AppColors.text),
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search, color: AppColors.muted, size: 20),
            hintText: traducir('¿Qué buscas? Casa, deudas, dieta…'),
          ),
        ),
      ),
      Expanded(
        child: salen.isEmpty
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: Tx('Nada con ese nombre. Prueba con otra palabra.', textAlign: TextAlign.center),
              )
            : ListView.builder(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                itemCount: salen.length,
                itemBuilder: (context, i) {
                  final Hallazgo h = salen[i];
                  return FilaLinea(
                    key: Key('ir_${h.id}'),
                    titulo: h.titulo,
                    detalle: h.donde,
                    icono: h.icono,
                    margin: const EdgeInsets.only(bottom: 7),
                    onTap: () {
                      FocusManager.instance.primaryFocus?.unfocus();
                      h.abrir();
                    },
                  );
                },
              ),
      ),
    ]);
  }
}
