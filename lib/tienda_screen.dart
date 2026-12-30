// La tienda: lo que se puede comprar con dinero de verdad, lo que ya tienes y
// usarlo en esta partida. Sin premios al azar. Las compras, en lib/compras.dart.
import 'dart:async';

import 'widgets/aviso_movil.dart';
import 'package:flutter/material.dart';

import 'fighter.dart';
import 'compras.dart';
import 'editor_peleador_screen.dart';
import 'home_screen.dart';
import 'manager.dart';
import 'partidas_screen.dart';
import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'widgets/desplazar.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

IconData iconoDelArticulo(Articulo a) => switch (a) {
      Articulo.vip => Icons.workspace_premium,
      Articulo.partidas => Icons.save,
      Articulo.editor => Icons.edit,
      Articulo.rejuvenecer => Icons.restore,
      Articulo.segunda || Articulo.segunda3 => Icons.replay,
      Articulo.puesta => Icons.healing,
      Articulo.bolsa => Icons.payments,
      Articulo.packLeyenda => Icons.emoji_events,
      Articulo.packCombate => Icons.sports_mma,
    };

class TiendaScreen extends StatefulWidget {
  /// La partida en marcha. null desde el menú: se compra, pero no se usa.
  final Manager? manager;

  /// Algo de la partida ha cambiado.
  final VoidCallback? alUsar;

  /// Va dentro del móvil (una app más) y no en su propia pantalla.
  final bool enElMovil;

  const TiendaScreen({super.key, this.manager, this.alUsar, this.enElMovil = false});

  @override
  State<TiendaScreen> createState() => _TiendaScreenState();
}

class _TiendaScreenState extends State<TiendaScreen> {
  Manager? get m => widget.manager;
  bool _haySegunda = false;

  @override
  void initState() {
    super.initState();
    Compras.instancia.aviso = '';
    Compras.instancia.addListener(_repinta);
    Compras.instancia.refrescar();
    _mirarSegunda();
  }

  Future<void> _mirarSegunda() async {
    if (m == null) return;
    final bool hay = await SaveGame.haySegundaOportunidad();
    if (mounted) setState(() => _haySegunda = hay);
  }

  final ScrollController _desliza = ScrollController();
  String _ultimoAviso = Compras.instancia.aviso;

  void _repinta() {
    if (!mounted) return;
    setState(() {});
    // Lo que has recibido sale arriba.
    final String aviso = Compras.instancia.aviso;
    if (aviso.isNotEmpty && aviso != _ultimoAviso) alPrincipio(_desliza, context);
    _ultimoAviso = aviso;
  }

  @override
  void dispose() {
    Compras.instancia.removeListener(_repinta);
    _desliza.dispose();
    super.dispose();
  }

  /// Por qué no se puede usar ahora, o null si se puede.
  String? _porQueNo(Articulo a) {
    final Manager? p = m;
    if (p == null) return 'Se usa dentro de una partida.';
    return switch (a) {
      Articulo.rejuvenecer => p.porQueNoRejuvenecer,
      Articulo.puesta => p.porQueNoPuestaAPunto,
      Articulo.bolsa => null,
      Articulo.segunda || Articulo.segunda3 =>
        _haySegunda && SaveGame.aTiempoDeRepetir(p)
            ? null
            : 'Solo en las tres semanas tras perder una pelea. Una vez por pelea.',
      _ => null,
    };
  }

  Future<bool> _seguro(String titulo, String texto, String si) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Tx(titulo.toUpperCase(), style: AppTheme.display(size: 20)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(texto, style: AppTheme.body(size: 13.5, height: 1.45)),
            const SizedBox(height: 16),
            CtaButton(
                key: const Key('usarCompra'), label: si, height: 46, onPressed: () => Navigator.of(ctx).pop(true)),
            const SizedBox(height: 8),
            GhostButton(label: 'Ahora no', height: 42, onPressed: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
      ) ==
      true;

  bool _usando = false;

  /// Un toque de más no gasta otra.
  Future<void> _usar(Articulo a) async {
    if (_usando) return;
    _usando = true;
    try {
      await _usarUna(a);
    } finally {
      _usando = false;
    }
  }

  Future<void> _usarUna(Articulo a) async {
    final Manager? p = m;
    if (p == null || _porQueNo(a) != null || Compras.instancia.cuantos(a) <= 0) return;
    switch (a) {
      case Articulo.rejuvenecer:
        bool aTi = false;
        if (p.entrenando) {
          final bool? tu = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Tx('¿A QUIÉN?', style: AppTheme.display(size: 20)),
              content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                CtaButton(label: 'A tu pupilo', height: 46, onPressed: p.puedeRejuvenecer() ? () => Navigator.of(ctx).pop(false) : null),
                const SizedBox(height: 8),
                CtaButton(
                    label: 'A ti',
                    height: 46,
                    onPressed: p.puedeRejuvenecer(alEntrenador: true) ? () => Navigator.of(ctx).pop(true) : null),
              ]),
            ),
          );
          if (tu == null || !mounted) return;
          aTi = tu;
        }
        if (!await _seguro(
            'Rejuvenecer',
            aTi
                ? 'Vuelves a los $kEdadDelEntrenadorJoven años. Tu nivel, tus métodos y tu legado se quedan como están.'
                : '${p.currentFighter.name} ${traducir('vuelve a los 18 años. Se queda con sus habilidades, su récord y sus cinturones, y pierde el daño acumulado y las lesiones crónicas.')}',
            'Rejuvenecer')) {
          return;
        }
        await _hecho(a, p.rejuvenecer(alEntrenador: aTi));
      case Articulo.puesta:
        if (!await _seguro('Puesta a punto', 'Fatiga, lesión y suspensión médica, a cero.', 'Usar')) return;
        await _hecho(a, p.puestaAPunto());
      case Articulo.bolsa:
        final int cobras = p.bolsaDelCampeon;
        if (!await _seguro('Bolsa del campeón', 'Cobras \$${cifraCorta(cobras)}.', 'Usar')) return;
        await _hecho(a, p.cobrarBolsaDelCampeon());
      case Articulo.segunda || Articulo.segunda3:
        await usarSegundaOportunidad(context);
      default:
        break;
    }
  }

  /// Primero se guarda la partida y luego se gasta: si la app se cierra en medio,
  /// no se pierde lo comprado.
  Future<void> _hecho(Articulo a, String aviso) async {
    sfx(Sfx.success);
    Haptics.exito();
    await SaveGame.save(m!);
    await Compras.instancia.gastar(a);
    Compras.instancia.aviso = aviso;
    widget.alUsar?.call();
    if (!mounted) return;
    setState(() {});
    alPrincipio(_desliza, context);
  }

  /// La foto de cada compra: lo que se parece a lo que da.
  static (Escena, Object) _fotoDe(Articulo a) => switch (a) {
        Articulo.vip => (Escena.pabellon, 2),
        Articulo.partidas => (Escena.historia, 0),
        Articulo.editor => (Escena.guardia, 3),
        Articulo.rejuvenecer => (Escena.entreno, 1),
        Articulo.segunda => (Escena.careo, 1),
        Articulo.segunda3 => (Escena.careo, 2),
        Articulo.puesta => (Escena.entreno, 0),
        Articulo.bolsa => (Escena.firma, 2),
        Articulo.packLeyenda => (Escena.celebra, 2),
        Articulo.packCombate => (Escena.golpe, 2),
      };

  Widget _fila(Articulo a) {
    final Compras c = Compras.instancia;
    final bool tienes = a.permanente && c.tiene(a);
    final int n = a.permanente || a == Articulo.segunda3 || a.esPack ? 0 : c.cuantos(a);
    final int ahorro = tienes ? 0 : c.ahorroDe(a);
    final String? precio = c.precioDe(a);
    // También antes de comprar: que nadie pague por algo que hoy no puede usar.
    final String? no = a.permanente || a.esPack ? null : _porQueNo(a);
    final Color color = a.permanente || a.esPack ? AppColors.gold : AppTheme.skin.ink;
    return OctaCard(
      key: Key('articulo-${a.id}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      // Cada compra con su foto; los packs, además, en oro.
      color: a.esPack ? Color.alphaBlend(AppColors.gold.withValues(alpha: 0.08), AppColors.card) : null,
      foto: _fotoDe(a).$1,
      fotoClave: _fotoDe(a).$2,
      fotoAncho: 0.45,
      border: a.esPack
          ? AppColors.gold.withValues(alpha: 0.9)
          : (a.permanente ? AppColors.gold.withValues(alpha: 0.45) : null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(iconoDelArticulo(a), color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(nombreDelArticulo(a).toUpperCase(), style: AppTheme.display(size: 16)),
              const SizedBox(height: 2),
              Tx(descripcionDelArticulo(a), style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
            ]),
          ),
          if (tienes) const Icon(Icons.check_circle, color: AppColors.success, size: 20),
          if (n > 0) TagChip('x$n', color: AppColors.success),
          if (ahorro > 0) TagChip('-$ahorro%', color: AppColors.success),
        ]),
        if (a.esPack) ...[
          const SizedBox(height: 8),
          for (final e in a.contenido.entries)
            Padding(
              padding: const EdgeInsets.only(left: 32, bottom: 4),
              child: Row(children: [
                Icon(iconoDelArticulo(e.key), size: 15, color: e.key.permanente ? AppColors.gold : AppColors.silver),
                const SizedBox(width: 8),
                Expanded(
                    child: Tx(nombreDelArticulo(e.key), style: AppTheme.body(size: 12.5, color: AppColors.text))),
                if (e.key.permanente && c.tiene(e.key) && !tienes)
                  Tx('Ya lo tienes', style: AppTheme.body(size: 11, color: AppColors.muted))
                else if (!e.key.permanente)
                  Tx('x${e.value}', style: AppTheme.stat(size: 14, color: AppColors.text)),
              ]),
            ),
        ],
        const SizedBox(height: 10),
        if (tienes && a == Articulo.partidas)
          GhostButton(
            label: 'Mis partidas',
            height: 40,
            onPressed: m == null
                ? () => abrirPartidas(context)
                : () => avisar(context, 'Cambia de partida desde el menú principal.'),
          )
        else if (tienes && a == Articulo.editor)
          GhostButton(
            key: const Key('abrirEditor'),
            label: 'Abrir el editor',
            height: 40,
            onPressed: m == null || m!.isRetired && !m!.entrenando
                ? null
                : () async {
                    await Navigator.of(context, rootNavigator: true)
                        .push(MaterialPageRoute<void>(builder: (_) => EditorPeleadorScreen(manager: m!)));
                    widget.alUsar?.call();
                  },
          )
        else if (n > 0) ...[
          CtaButton(key: Key('usar-${a.id}'), label: 'Usar', height: 42, onPressed: no == null ? () => _usar(a) : null),
          if (no != null) ...[
            const SizedBox(height: 6),
            Tx(no, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ],
        ] else if (!tienes)
          CtaButton(
            key: Key('comprar-${a.id}'),
            label: c.comprando == a ? 'Un momento' : (precio ?? 'No disponible'),
            icon: precio == null ? null : Icons.shopping_bag,
            height: 42,
            color: a.permanente || a.esPack ? AppColors.oroLogo : null,
            onColor: a.permanente || a.esPack ? AppColors.bg : null,
            onPressed: precio == null || c.comprando != null ? null : () => c.comprar(a),
          ),
        if (n == 0 && no != null) ...[
          const SizedBox(height: 6),
          Tx(no, key: Key('ahoraNo-${a.id}'), style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
        if (n > 0 && precio != null) ...[
          const SizedBox(height: 6),
          GhostButton(
              label: '${traducir('Comprar otro')}: $precio', height: 38, onPressed: c.comprando != null ? null : () => c.comprar(a)),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Compras c = Compras.instancia;
    // Lo comprado y sin usar, arriba del todo.
    final List<Articulo> guardado = [
      for (final a in const [Articulo.segunda, Articulo.puesta, Articulo.bolsa, Articulo.rejuvenecer])
        if (c.cuantos(a) > 0) a,
    ];
    final Widget lista = ListView(
      key: const Key('listaTienda'),
      controller: _desliza,
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
      children: [
        const _CabeceraDeTienda(),
        if (c.aviso.isNotEmpty)
          OctaCard(
            border: AppColors.success.withValues(alpha: 0.5),
            child: Tx(c.aviso, style: AppTheme.body(size: 13, color: AppColors.text)),
          ),
        if (!c.disponible)
          OctaCard(
            child: Tx('La tienda no está disponible ahora. Lo que ya tienes se puede usar igual.',
                style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          ),
        if (guardado.isNotEmpty) ...[
          AppTheme.sectionHeader('Lo tuyo, para usar'),
          for (final a in guardado) _fila(a),
        ],
        AppTheme.sectionHeader('Packs'),
        for (final a in const [Articulo.packLeyenda, Articulo.packCombate]) _fila(a),
        AppTheme.sectionHeader('Para siempre'),
        for (final a in const [Articulo.vip, Articulo.partidas, Articulo.editor]) _fila(a),
        AppTheme.sectionHeader('Para esta partida'),
        for (final a in const [Articulo.segunda, Articulo.segunda3, Articulo.puesta, Articulo.bolsa, Articulo.rejuvenecer])
          if (!guardado.contains(a)) _fila(a),
        const SizedBox(height: 4),
        Tx('El juego se acaba entero sin comprar nada. Lo de usar se queda guardado en este móvil hasta que lo uses.',
            style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.4)),
        const SizedBox(height: 10),
        GhostButton(
          key: const Key('restaurarCompras'),
          label: 'Restaurar compras',
          icon: Icons.restore,
          height: 42,
          onPressed: c.disponible ? c.restaurar : null,
        ),
      ],
    );
    if (widget.enElMovil) return lista;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Tx('TIENDA', style: AppTheme.display(size: 20)),
      ),
      body: SafeArea(child: lista),
    );
  }
}

/// Vuelve a la noche de la última derrota, y entonces gasta una.
Future<void> usarSegundaOportunidad(BuildContext context) async {
  final nav = Navigator.of(context, rootNavigator: true);
  final bool? si = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      scrollable: true,
      title: Tx('SEGUNDA OPORTUNIDAD', style: AppTheme.display(size: 20)),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx('Vuelves a la noche de tu última derrota, con el pesaje hecho. Lo que ha pasado desde entonces se pierde, y '
            'esa pelea ya no se podrá repetir otra vez.',
            style: AppTheme.body(size: 13.5, height: 1.45)),
        const SizedBox(height: 16),
        CtaButton(
            key: const Key('usarSegunda'),
            label: 'Volver a pelear',
            height: 46,
            onPressed: () => Navigator.of(ctx).pop(true)),
        const SizedBox(height: 8),
        GhostButton(label: 'Ahora no', height: 42, onPressed: () => Navigator.of(ctx).pop(false)),
      ]),
    ),
  );
  if (si != true || Compras.instancia.cuantos(Articulo.segunda) <= 0) return;
  if (!context.mounted) return;
  // Leer aquella noche entera tarda un momento: que se vea que está en ello.
  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5)),
          const SizedBox(width: 16),
          Flexible(child: Tx('Volviendo a esa noche…', style: AppTheme.body(size: 14))),
        ]),
      ),
    ),
  ));
  final Manager? m = await SaveGame.usarSegundaOportunidad();
  if (m == null) {
    nav.pop();
    if (context.mounted) avisar(context, 'No se ha podido recuperar esa noche. No se ha gastado nada.');
    return;
  }
  await Compras.instancia.gastar(Articulo.segunda);
  await nav.pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => HomeScreen(manager: m)), (_) => false);
}

/// La tienda desde el menú principal.
Future<void> abrirTienda(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TiendaScreen()));

/// Las partidas desde el menú principal.
Future<void> abrirPartidas(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PartidasScreen()));

/// El puño y el nombre, sobre el fuego.
class _CabeceraDeTienda extends StatelessWidget {
  const _CabeceraDeTienda();

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: ClipPath(
          clipper: const ShapeBorderClipper(shape: CorteBorder(cut: 18)),
          child: SizedBox(
            height: 112,
            child: FondoMarca(
              foco: const Alignment(-0.62, 0),
              noche: true,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Row(children: [
                  const Emblema(lado: 88),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: TituloMarca('TIENDA', size: 38, color: AppColors.gold, maxLines: 1),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Tx('Precios claros y nada al azar.',
                            maxLines: 2,
                            style: AppTheme.body(size: 12.5, color: Colors.white, weight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ),
      );
}
