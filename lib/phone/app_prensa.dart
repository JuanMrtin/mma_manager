// La app Prensa, como una app de noticias deportivas: secciones arriba
// (Portada, Tu carrera, El mundo), la noticia grande con su foto, y la lista
// con foto pequeña. Las noticias las escribe prensa.dart.
import 'package:flutter/material.dart';

import '../fighter.dart' show apellidoDe;
import '../manager.dart';
import '../prensa.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../widgets/glow_bar.dart';
import '../widgets/prensa_ui.dart';
import '../widgets/anim.dart';
import '../widgets/tx.dart';
import 'estilo_apps.dart';
import 'reportaje_ui.dart';
import '../reportajes.dart';
import '../widgets/por_partes.dart';

const List<String> _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

enum _Seccion { portada, tuCarrera, mundo, aFondo }

class AppPrensa extends StatefulWidget {
  final Manager manager;
  final VoidCallback? alCambiar;
  const AppPrensa({super.key, required this.manager, this.alCambiar});

  @override
  State<AppPrensa> createState() => _AppPrensaState();
}

class _AppPrensaState extends State<AppPrensa> {
  _Seccion _seccion = _Seccion.portada;

  Manager get m => widget.manager;

  /// "Hoy", "Ayer", "Hace 4 días" o la fecha.
  String _cuando(Noticia n) {
    final int hoy = (m.year * 12 + m.month) * 30 + m.week * 2;
    final int suyo = (n.ano * 12 + n.mes) * 30 + n.dia;
    final int dias = hoy - suyo;
    if (dias <= 0) return traducir('Hoy');
    if (dias <= 2) return traducir('ayer');
    if (dias < 14) return traducir('Hace $dias días');
    return '${n.dia} ${_meses[(n.mes - 1).clamp(0, 11)]} ${n.ano}';
  }

  bool _esTuya(Noticia n) {
    final String yo = m.currentFighter.name;
    return n.tipo != 'breve' || n.titular.contains(yo) || n.titular.contains(apellidoDe(yo));
  }

  void _abrir(Noticia n, List<Noticia> lista) {
    sfx(Sfx.select);
    setState(() => n.leida = true);
    widget.alCambiar?.call();
    final List<Noticia> mas = [for (final x in lista) if (!identical(x, n) && x.tipo != 'breve') x];
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (ctx) => PaginaNoticia(
              n: n,
              mas: mas,
              abrir: (x) {
                Navigator.of(ctx).pop();
                _abrir(x, lista);
              },
            )));
  }

  void _leer(Reportaje r) {
    sfx(Sfx.select);
    setState(() => r.leido = true);
    widget.alCambiar?.call();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => PaginaReportaje(m, r)));
  }

  @override
  Widget build(BuildContext context) {
    final List<Noticia> todas = m.noticias;
    final List<Noticia> lista = switch (_seccion) {
      _Seccion.portada => todas,
      _Seccion.tuCarrera => [for (final n in todas) if (_esTuya(n)) n],
      _Seccion.mundo => [for (final n in todas) if (!_esTuya(n)) n],
      _Seccion.aFondo => const [],
    };
    // La grande: la más importante de las últimas, si no es una breve (con
    // muchas breves seguidas, la crónica de la última pelea sigue arriba).
    Noticia? portada;
    for (final n in lista.take(30)) {
      if (n.tipo == 'breve') continue;
      if (portada == null || n.importancia > portada.importancia) portada = n;
    }
    final int r = m.pressRating;
    final String lectura = r >= 90
        ? 'Élite: portada en todos los medios del deporte.'
        : r >= 70
            ? 'Estrella: los medios principales hablan de ti.'
            : r >= 50
                ? 'Notable: cobertura regular en prensa especializada.'
                : r >= 30
                    ? 'Emergente: apareces en la prensa local.'
                    : 'Desconocido: los medios no te han descubierto aún.';

    return ColoredBox(
      key: const Key('appPrensa'),
      color: NewsColors.fondo,
      child: Column(children: [
        // Las secciones, como las pestañas de una app de noticias.
        Container(
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: NewsColors.divisor))),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(children: [
              for (final (s, texto) in [
                (_Seccion.portada, 'Portada'),
                (_Seccion.tuCarrera, 'Tu carrera'),
                (_Seccion.mundo, 'El mundo'),
                (_Seccion.aFondo, 'A fondo'),
              ])
                MarcaAlApoyar(child: GestureDetector(
                  key: Key('seccionPrensa-${s.name}'),
                  onTap: () => setState(() => _seccion = s),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: _seccion == s ? NewsColors.directo : Colors.transparent, width: 3),
                      ),
                    ),
                    child: Tx(texto,
                        style: AppTheme.body(
                                size: 14,
                                color: _seccion == s ? NewsColors.texto : NewsColors.secundario,
                                weight: FontWeight.w800)
                            .copyWith(fontStyle: FontStyle.normal)),
                  ),
                )),
            ]),
          ),
        ),
        Expanded(
          child: ListaPorPartes(
            clave: const Key('listaPrensa'),
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
            children: [
              if (_seccion == _Seccion.portada)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(color: NewsColors.tarjeta, borderRadius: BorderRadius.circular(12)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      const Icon(Icons.campaign, size: 16, color: AppColors.gold),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Tx('Tu reputación en prensa',
                            style: AppTheme.body(size: 12.5, color: NewsColors.texto, weight: FontWeight.w700)),
                      ),
                      Text('$r/100', style: AppTheme.stat(size: 15, color: AppColors.gold)),
                    ]),
                    const SizedBox(height: 6),
                    GlowBar(value: r / 100, color: AppColors.gold, height: 5),
                    const SizedBox(height: 6),
                    Tx(lectura, style: AppTheme.body(size: 11.5, color: NewsColors.secundario)),
                  ]),
                ),
              if (_seccion == _Seccion.aFondo)
                ..._reportajes()
              else if (lista.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 40),
                  child: Column(children: [
                    const Icon(Icons.newspaper, size: 42, color: NewsColors.secundario),
                    const SizedBox(height: 10),
                    Tx('Sin noticias todavía', style: AppTheme.body(size: 15, color: NewsColors.texto, weight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Tx('Cuando pelees, firmes o pase algo en el mundo, saldrá aquí.',
                        textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: NewsColors.secundario)),
                  ]),
                )
              else ...[
                if (portada != null) PortadaNoticia(n: portada, cuando: _cuando(portada), onTap: () => _abrir(portada!, lista)),
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 2),
                  child: Row(children: [
                    Container(width: 4, height: 16, color: NewsColors.directo),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Tx('Lo último',
                          style: AppTheme.body(size: 16, color: NewsColors.texto, weight: FontWeight.w800)
                              .copyWith(fontStyle: FontStyle.normal)),
                    ),
                  ]),
                ),
                for (final n in lista)
                  if (!identical(n, portada))
                    FilaNoticia(
                      n: n,
                      nueva: n.tipo != 'breve' && !n.leida,
                      cuando: _cuando(n),
                      onTap: n.tipo == 'breve' ? null : () => _abrir(n, lista),
                    ),
              ],
            ],
          ),
        ),
      ]),
    );
  }

  /// Los reportajes, los que faltan por leer delante.
  List<Widget> _reportajes() {
    final l = m.reportajes;
    if (l.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Column(children: [
            const Icon(Icons.auto_stories, size: 42, color: NewsColors.secundario),
            const SizedBox(height: 10),
            Tx('Todavía no hay nada que contar a fondo', textAlign: TextAlign.center, style: AppTheme.body(size: 15, color: NewsColors.texto, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Tx(m.conReportajes ? 'Hacen falta un par de años para que algo merezca un reportaje.' : 'Los documentales están apagados en la configuración de realismo.',
                textAlign: TextAlign.center, style: AppTheme.body(size: 12.5, color: NewsColors.secundario)),
          ]),
        ),
      ];
    }
    return [for (final r in [...l.where((r) => !r.leido), ...l.where((r) => r.leido)]) FilaReportaje(m, r, key: Key('reportaje-${r.huella}'), onTap: () => _leer(r))];
  }
}
