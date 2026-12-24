// La app Cartas: tu colección, el directo de David y las colecciones que
// completar. Las reglas, en lib/cartas.dart. La rejilla solo construye lo que
// se ve, y cada cara se dibuja una vez y se guarda (`CaraGuardada`).
import 'dart:math';

import 'package:flutter/material.dart';

import 'cartas.dart';
import 'cicatrices.dart';
import 'creadores.dart';
import 'fighter.dart';
import 'manager.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'widgets/anim.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/canal_ui.dart' show FotoDeCreador;
import 'widgets/kit.dart';
import 'widgets/por_partes.dart';
import 'widgets/resumen_animado.dart' show CaraGuardada;
import 'widgets/tx.dart';

/// Los colores de cada rareza: fondo, marco y tinta.
({Color a, Color b, Color marco}) coloresDeRareza(Rareza r) => switch (r) {
      Rareza.comun => (a: const Color(0xFF4A3B36), b: const Color(0xFF231A1C), marco: const Color(0xFF9C7F6B)),
      Rareza.plata => (a: const Color(0xFF76828F), b: const Color(0xFF2B313B), marco: const Color(0xFFD5DEE8)),
      Rareza.oro => (a: const Color(0xFFD9A32B), b: const Color(0xFF5A3208), marco: const Color(0xFFFFDE7A)),
      Rareza.historica => (a: const Color(0xFFE2412E), b: const Color(0xFF3A0716), marco: const Color(0xFFFFC84A)),
    };

class _Franjas extends CustomPainter {
  final Color a, b, luz;
  const _Franjas(this.a, this.b, this.luz);

  @override
  void paint(Canvas canvas, Size s) {
    final Rect r = Offset.zero & s;
    canvas.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [a, b]).createShader(r));
    // Las franjas, en un solo trazado.
    final Path p = Path();
    for (double x = -s.height * 0.4; x < s.width; x += s.width * 0.26) {
      p
        ..moveTo(x, s.height)
        ..lineTo(x + s.height * 0.5, 0)
        ..lineTo(x + s.height * 0.5 + s.width * 0.09, 0)
        ..lineTo(x + s.width * 0.09, s.height)
        ..close();
    }
    canvas
      ..clipRect(r)
      ..drawPath(p, Paint()..color = luz);
  }

  @override
  bool shouldRepaint(_Franjas o) => o.a != a || o.b != b || o.luz != luz;
}

/// Una carta, por delante. [ancho] manda; el alto sale de él.
class CartaWidget extends StatelessWidget {
  final Manager manager;
  final Carta carta;
  final double ancho;
  const CartaWidget({super.key, required this.manager, required this.carta, required this.ancho});

  static double altoDe(double ancho) => ancho * 1.42;

  @override
  Widget build(BuildContext context) {
    final c = coloresDeRareza(carta.rareza);
    final String nombre = manager.nombreEnLaCarta(carta);
    final Fighter? f = nombre == manager.currentFighter.name ? manager.currentFighter : manager.delMundo(nombre);
    final double k = ancho / 100;
    return SizedBox(
      width: ancho,
      height: altoDe(ancho),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: ShapeDecoration(shape: CorteBorder(cut: 9 * k, side: BorderSide(color: c.marco, width: 2.2 * k))),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: CorteBorder(cut: 9 * k)),
          child: CustomPaint(
            painter: _Franjas(c.a, c.b, c.marco.withValues(alpha: 0.16)),
            child: Stack(children: [
              Positioned(
                left: 0, right: 0, top: 10 * k, height: 96 * k,
                child: CaraGuardada(
                  nombre: nombre,
                  senales: f == null ? const Senales() : senalesDe(f),
                  esquina: c.marco,
                  lado: 96 * k,
                ),
              ),
              Positioned(
                left: 7 * k, top: 5 * k,
                child: Text('${carta.media}', style: AppTheme.display(size: 20 * k, color: Colors.white)),
              ),
              if (carta.veces > 1)
                Positioned(
                  right: 7 * k, top: 8 * k,
                  child: Text('x${carta.veces}', style: AppTheme.display(size: 12 * k, color: c.marco)),
                ),
              Positioned(
                left: 0, right: 0, bottom: 0, height: 44 * k,
                child: ColoredBox(
                  color: const Color(0xE6180D12),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 5 * k, vertical: 3 * k),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(nombre.split(' ').last.toUpperCase(), maxLines: 1, style: AppTheme.display(size: 14 * k, color: Colors.white)),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Tx(tituloDeCarta(carta.motivo), maxLines: 1, style: AppTheme.body(size: 9 * k, color: c.marco, weight: FontWeight.w700)),
                      ),
                      Text('${carta.record}  ·  ${carta.ano}', maxLines: 1, style: AppTheme.body(size: 7.5 * k, color: AppColors.silver)),
                    ]),
                  ),
                ),
              ),
              if (carta.nueva)
                Positioned(
                  left: 0, right: 0, bottom: 46 * k,
                  child: Center(
                    child: DecoratedBox(
                      decoration: const ShapeDecoration(color: AppColors.gold, shape: CintaBorder()),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 9 * k, vertical: 1.5 * k),
                        child: Tx('NUEVA', style: AppTheme.body(size: 8.5 * k, color: AppColors.bg, weight: FontWeight.w900)),
                      ),
                    ),
                  ),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// El dorso: por qué la tienes.
String dorsoDeCarta(Manager m, Carta c) => switch (c.motivo) {
      MotivoDeCarta.titulo => 'El cinturón de ${c.dato}.',
      MotivoDeCarta.defensa => 'El cinturón se quedó en casa contra ${c.dato}.',
      MotivoDeCarta.revancha => '${c.dato} había ganado la anterior. Esta no.',
      MotivoDeCarta.racha => '${c.dato} victorias seguidas.',
      MotivoDeCarta.ano => 'Así acabaste ${c.dato}.',
      MotivoDeCarta.deporte => 'Un título de ${c.dato}, lejos de la jaula.',
      MotivoDeCarta.rival => 'Le ganaste cuando era de los grandes.',
      MotivoDeCarta.serie => 'De la serie de ${c.dato} de A Sobre Limpio.',
      MotivoDeCarta.ultima => 'La noche que te despediste, contra ${c.dato}.',
      _ => 'Aquella noche contra ${c.dato}.',
    };

void verLaCarta(BuildContext context, Manager m, Carta c) {
  c.nueva = false;
  final double ancho = (MediaQuery.sizeOf(context).width * 0.62).clamp(180.0, 280.0);
  showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          CartaWidget(manager: m, carta: c, ancho: ancho),
          const SizedBox(height: 12),
          OctaCard(
            margin: EdgeInsets.zero,
            child: Column(children: [
              Tx(nombreDeRareza(c.rareza), style: AppTheme.display(size: 15, color: coloresDeRareza(c.rareza).marco)),
              const SizedBox(height: 4),
              Tx(dorsoDeCarta(m, c), textAlign: TextAlign.center, style: AppTheme.body(size: 14, height: 1.4)),
            ]),
          ),
          const SizedBox(height: 10),
          GhostButton(label: 'Cerrar', height: 42, onPressed: () => Navigator.of(ctx).pop()),
        ]),
      ),
    ),
  );
}

/// Las cartas que acabas de ganar, en el resultado de la pelea.
class CartasGanadas extends StatelessWidget {
  final Manager manager;
  final List<Carta> cartas;
  const CartasGanadas({super.key, required this.manager, required this.cartas});

  @override
  Widget build(BuildContext context) => PanelCard(
        key: const Key('cartasGanadas'),
        etiqueta: cartas.length == 1 ? 'CARTA NUEVA' : 'CARTAS NUEVAS',
        icono: Icons.style,
        acento: AppColors.gold,
        children: [
          CartasEnFila(manager: manager, cartas: cartas, ancho: 116),
        ],
      );
}

/// Unas cartas una al lado de otra: como mucho de [ancho], y más pequeñas si no
/// caben. Dentro del marco del móvil hay bastante menos sitio que en pantalla.
class CartasEnFila extends StatelessWidget {
  final Manager manager;
  final List<Carta> cartas;
  final double ancho;
  const CartasEnFila({super.key, required this.manager, required this.cartas, required this.ancho});

  static const double _hueco = 8;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, sitio) {
        final int n = max(1, cartas.length);
        final double cada = min(ancho, (sitio.maxWidth - _hueco * (n - 1)) / n);
        return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final (int i, Carta c) in cartas.indexed) ...[
            if (i > 0) const SizedBox(width: _hueco),
            EntranceFade(
              key: ObjectKey(c),
              child: Pressable(onTap: () => verLaCarta(context, manager, c), child: CartaWidget(manager: manager, carta: c, ancho: cada)),
            ),
          ],
        ]);
      });
}

enum _Pagina { coleccion, directo, completar }

enum _Filtro { todas, tuyas, rivales, series }

class CartasScreen extends StatefulWidget {
  final Manager manager;
  final VoidCallback alCambiar;
  const CartasScreen({super.key, required this.manager, required this.alCambiar});

  @override
  State<CartasScreen> createState() => _CartasScreenState();
}

class _CartasScreenState extends State<CartasScreen> {
  Manager get m => widget.manager;
  _Pagina _pagina = _Pagina.coleccion;
  _Filtro _filtro = _Filtro.todas;
  List<Carta> _abiertas = const [];

  void _haz(VoidCallback que) {
    setState(que);
    widget.alCambiar();
  }

  List<Carta> get _lista => switch (_filtro) {
        _Filtro.todas => m.cartas.todas,
        _Filtro.tuyas => [for (final c in m.cartas.todas) if (c.motivo != MotivoDeCarta.rival && c.motivo != MotivoDeCarta.serie) c],
        _Filtro.rivales => [for (final c in m.cartas.todas) if (c.motivo == MotivoDeCarta.rival) c],
        _Filtro.series => [for (final c in m.cartas.todas) if (c.motivo == MotivoDeCarta.serie) c],
      };

  Widget _coleccion() {
    final List<Carta> l = _lista;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: Row(children: [
          for (final (f, texto) in const [
            (_Filtro.todas, 'Todas'), (_Filtro.tuyas, 'Tuyas'), (_Filtro.rivales, 'Rivales'), (_Filtro.series, 'Series'),
          ])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: ChipCinta(texto, key: Key('cartas_${f.name}'), elegida: _filtro == f, onTap: () => setState(() => _filtro = f)),
              ),
            ),
        ]),
      ),
      Expanded(
        child: l.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Tx('Aún no hay ninguna. Se ganan peleando: el debut, el primer nocaut, los rivales grandes.',
                      textAlign: TextAlign.center, style: AppTheme.body(size: 14, color: AppColors.silver, height: 1.45)),
                ),
              )
            : LayoutBuilder(builder: (context, caja) {
                final int columnas = (caja.maxWidth / 130).floor().clamp(3, 7);
                final double ancho = (caja.maxWidth - 24 - (columnas - 1) * 10) / columnas;
                return GridView.builder(
                  key: PageStorageKey('cartas_${_filtro.name}'),
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columnas, mainAxisSpacing: 12, crossAxisSpacing: 10, mainAxisExtent: CartaWidget.altoDe(ancho)),
                  itemCount: l.length,
                  itemBuilder: (context, i) => Pressable(
                    onTap: () {
                      verLaCarta(context, m, l[i]);
                      _haz(() {});
                    },
                    child: CartaWidget(manager: m, carta: l[i], ancho: ancho),
                  ),
                );
              }),
      ),
    ]);
  }

  Widget _directo() {
    final Creador david = kCreadores.firstWhere((c) => c.id == 'asobrelimpio');
    return ListaPorPartes(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
      children: [
        PanelCard(
          etiqueta: 'EL DIRECTO DE ENTRE SEMANA',
          icono: Icons.live_tv,
          acento: AppColors.gold,
          children: [
            Row(children: [
              FotoDeCreador(david, tam: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Tx(
                    m.haySobre ? 'David tiene un sobre para ti. Tres cartas de la serie de ${m.year}.' : 'Este mes ya lo has abierto. El que viene, otro.',
                    style: AppTheme.body(size: 13.5, height: 1.4)),
              ),
            ]),
            if (_abiertas.isNotEmpty) ...[
              const SizedBox(height: 14),
              CartasEnFila(manager: m, cartas: _abiertas, ancho: 92),
            ],
            const SizedBox(height: 12),
            CtaButton(
              key: const Key('abrirSobre'),
              label: 'Abrir el sobre',
              icon: Icons.style,
              onPressed: !m.haySobre
                  ? null
                  : () {
                      _haz(() => _abiertas = m.abrirElSobre());
                      sfx(Sfx.success);
                      Haptics.exito();
                    },
            ),
            const SizedBox(height: 8),
            Tx('Es gratis. De cada cien cartas: ${kDeCadaCien[Rareza.comun]!.round()} comunes, ${kDeCadaCien[Rareza.plata]!.round()} de plata, '
                '${kDeCadaCien[Rareza.oro]!.round()} de oro y ${kDeCadaCien[Rareza.historica]!.round()} histórica.',
                style: AppTheme.body(size: 12, color: AppColors.muted, height: 1.35)),
          ],
        ),
        PanelCard(
          etiqueta: 'LA TIENDA DE DAVID',
          icono: Icons.storefront,
          children: [
            Tx('Compras la carta que ves. Cambian cada mes.', style: AppTheme.body(size: 13, color: AppColors.silver)),
            const SizedBox(height: 10),
            for (final (int cual, Carta c) in m.laTienda)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(children: [
                  CartaWidget(manager: m, carta: Carta(c.de, c.nombre, c.motivo, c.rareza, c.cuando, c.media, c.record, c.dato, nueva: false), ancho: 74),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text(m.nombreEnLaCarta(c), style: AppTheme.body(size: 14, weight: FontWeight.w700)),
                      Tx(nombreDeRareza(c.rareza), style: AppTheme.body(size: 12.5, color: coloresDeRareza(c.rareza).marco)),
                      if (m.tengoLaCarta(c)) Tx('Ya la tienes', style: AppTheme.body(size: 12, color: AppColors.muted)),
                      const SizedBox(height: 6),
                      GhostButton(
                        key: Key('comprarCarta_$cual'),
                        height: 38,
                        label: m.cartas.vendidas.contains(cual) ? 'Comprada' : 'Comprar por ${fmtDinero(m.precioDeCarta(c))}',
                        onPressed: m.cartas.vendidas.contains(cual)
                            ? null
                            : () {
                                String? dice;
                                _haz(() => dice = m.comprarCarta(cual));
                                if (dice != null) avisar(context, dice!, app: 'Cartas', icono: Icons.style, color: AppColors.gold);
                              },
                      ),
                    ]),
                  ),
                ]),
              ),
          ],
        ),
        for (final r in Rareza.values)
          if (m.repetidasDe(r) >= kRepetidasPorUna)
            if (m.laDelCambio(r) case final Carta da)
              PanelCard(
                etiqueta: 'CAMBIAR REPETIDAS',
                icono: Icons.swap_horiz,
                children: [
                  Row(children: [
                    CartaWidget(manager: m, carta: Carta(da.de, da.nombre, da.motivo, da.rareza, da.cuando, da.media, da.record, da.dato, nueva: false), ancho: 74),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Tx(nombreDeRareza(r), style: AppTheme.body(size: 12.5, color: coloresDeRareza(r).marco)),
                        Tx('Te sobran ${m.repetidasDe(r)}. Tres de ellas, por esta.',
                            style: AppTheme.body(size: 13.5, height: 1.35)),
                        const SizedBox(height: 8),
                        GhostButton(
                          key: Key('cambiar_${r.name}'),
                          label: 'Cambiar',
                          height: 38,
                          onPressed: () => _haz(() => _abiertas = [?m.cambiarRepetidas(r)]),
                        ),
                      ]),
                    ),
                  ]),
                ],
              ),
      ],
    );
  }

  Widget _completar() => ListaPorPartes(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
        children: [
          for (final e in m.colecciones)
            OctaCard(
              key: Key('coleccion_${e.cual.name}'),
              border: e.completa && !e.cobrada ? AppColors.gold : null,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Tx(e.nombre, style: AppTheme.display(size: 16))),
                  Text('${e.llevas}/${e.hacen}', style: AppTheme.stat(size: 15, color: e.completa ? AppColors.gold : AppColors.silver)),
                ]),
                const SizedBox(height: 4),
                Tx(e.que, style: AppTheme.body(size: 13, color: AppColors.silver, height: 1.35)),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: e.llevas / e.hacen, minHeight: 5, color: AppColors.gold, backgroundColor: AppColors.border),
                const SizedBox(height: 8),
                if (e.cobrada)
                  Tx('Completada', style: AppTheme.body(size: 12.5, color: AppColors.success))
                else if (e.completa)
                  CtaButton(
                    label: 'Recoger ${fmtDinero(e.dinero)}',
                    height: 42,
                    onPressed: () {
                      _haz(() => m.cobrarColeccion(e));
                      sfx(Sfx.coin);
                    },
                  )
                else
                  Tx('Premio: ${fmtDinero(e.dinero)} y ${e.seguidores} seguidores', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              ]),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
          child: Row(children: [
            for (final (p, texto, icono) in const [
              (_Pagina.coleccion, 'Mis cartas', Icons.style),
              (_Pagina.directo, 'Directo', Icons.live_tv),
              (_Pagina.completar, 'Completar', Icons.checklist),
            ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ChipCinta(texto, key: Key('paginaCartas_${p.name}'), icono: icono, elegida: _pagina == p, onTap: () => setState(() => _pagina = p)),
                ),
              ),
          ]),
        ),
        Expanded(
          child: switch (_pagina) {
            _Pagina.coleccion => _coleccion(),
            _Pagina.directo => _directo(),
            _Pagina.completar => _completar(),
          },
        ),
      ]);
}
