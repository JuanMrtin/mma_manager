// La noche del evento de tu promotora, pelea a pelea. Aviso del jugador: "una
// pantalla de simulación de tus eventos más elaborada, que se vea bien el
// evento; si pelean los tuyos, puedes ir a la esquina o mandar a tu
// ayudante".
//
// Arriba, el evento (nombre, ciudad, recinto y el público que entró); en
// medio, el cartel de la primera a la estelar, cada pelea con su resultado
// según se va peleando; abajo, lo que toca ahora: que empiece la pelea, ir a
// la esquina de uno de los tuyos (se juega en la pantalla de combate) o
// mandar a tu ayudante, o simular el resto. Al final, las cuentas.
// También enseña la última noche ya cerrada (`ultimaNoche`).
import 'dart:async';

import 'package:flutter/material.dart';

import 'despues.dart' show CuentasDelEvento;
import 'recintos.dart';
import 'fight_engine.dart';
import 'fighter.dart';
import 'main.dart' show FightScreen;
import 'manager.dart';
import 'noche.dart';
import 'promotora_pro.dart' show kTiposDeRecinto;
import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'widgets/desplazar.dart';
import 'widgets/glow_bar.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

const List<String> _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

String _metodo(String m) => switch (m) {
      'KO' => 'KO/TKO',
      'SUB' => 'Sumisión',
      _ => 'Decisión',
    };

class NocheScreen extends StatefulWidget {
  final Manager manager;

  /// Solo para ver la última noche ya cerrada.
  final bool soloVer;
  const NocheScreen({super.key, required this.manager, this.soloVer = false});

  @override
  State<NocheScreen> createState() => _NocheScreenState();
}

class _NocheScreenState extends State<NocheScreen> {
  Manager get m => widget.manager;

  /// La pelea que se está "peleando" (unos segundos de suspense).
  int? _enJuego;
  Timer? _timer;
  final ScrollController _desliza = ScrollController();

  /// Las cuentas, al cerrar.
  CuentasDelEvento? _cuentas;

  @override
  void initState() {
    super.initState();
    if (!widget.soloVer) m.prepararLaNoche();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _desliza.dispose();
    super.dispose();
  }

  Future<void> _guardar() => SaveGame.save(m);

  /// Que empiece la pelea [i]: un momento de suspense y el resultado.
  void _pelear(int i) {
    if (_enJuego != null) return;
    sfx(Sfx.select);
    final Duration d = AppMotion.of(context, const Duration(milliseconds: 1400));
    setState(() => _enJuego = i);
    _timer = Timer(d, () {
      if (!mounted) return;
      m.resolverPeleaDeLaNoche(i);
      sfx(Sfx.success);
      Haptics.confirma();
      setState(() => _enJuego = null);
      _guardar();
    });
  }

  /// Vas a la esquina de uno de los tuyos: se pelea en la pantalla de combate.
  Future<void> _irALaEsquina(int i, PeleaDeLaNoche x) async {
    final String suyoNombre = m.esCompanero(x.a) ? x.a : x.b;
    final Fighter? suyo = m.delMundo(suyoNombre);
    final Fighter? rival = m.delMundo(suyoNombre == x.a ? x.b : x.a);
    if (suyo == null || rival == null) {
      _pelear(i);
      return;
    }
    final NocheEnCurso n = m.nocheEnCurso!;
    final Object? fin = await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FightScreen(
        conSalida: false,
        playerFighter: suyo,
        momentosEnVideo: true,
        opponentFighter: rival,
        cornerman: m.esquinaDeLaPelea,
        recinto: switch (m.segundaVida?.promotora) {
          final p? => Recinto.de(p.siglas, p.prestigio, p.siglas),
          null => Recinto.deSiempre,
        },
        cartel: '${n.evento.nombre}  ·  ${x.titulo ? traducir('Por el título') : '${traducir('Esquina de')} ${suyo.name}'}',
        asaltos: x.titulo ? 5 : 3,
        obediencia: m.obedienciaDelPupilo,
        entrenador: m.entrenador?.nombre,
        entrenadorRival: m.entrenadorDelRival(rival).nombre,
        factorLesiones: m.opciones.factorLesiones,
      ),
    ));
    if (!mounted) return;
    if (fin is FightEngine && fin.isFinished) {
      // La pelea jugada: el motor la vio con los tuyos en la esquina roja.
      if (suyoNombre == x.a) {
        m.resolverPeleaDeLaNoche(i, jugada: fin);
      } else {
        m.resolverPeleaDeLaNoche(i);
      }
    } else {
      m.resolverPeleaDeLaNoche(i);
    }
    setState(() {});
    await _guardar();
  }

  void _simularElResto() {
    final NocheEnCurso? n = m.nocheEnCurso;
    if (n == null) return;
    for (int? i = n.siguiente; i != null; i = n.siguiente) {
      m.resolverPeleaDeLaNoche(i);
    }
    setState(() {});
    alFinal(_desliza, context);
    _guardar();
  }

  Future<void> _cerrar() async {
    final CuentasDelEvento? c = m.terminarLaNoche();
    sfx((c?.resultado ?? 0) >= 0 ? Sfx.success : Sfx.tap);
    setState(() => _cuentas = c);
    alFinal(_desliza, context);
    await _guardar();
  }

  @override
  Widget build(BuildContext context) {
    final NocheEnCurso? n = m.nocheEnCurso;
    final NocheDelEvento? cerrada = m.ultimaNoche;
    final bool viendo = widget.soloVer || n == null;
    if (viendo && cerrada == null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(),
        body: Center(child: Tx('No hay ninguna noche que ver.', style: AppTheme.body(size: 13, color: AppColors.muted))),
      );
    }
    final String nombre = viendo ? cerrada!.nombre : n.evento.nombre;
    final String ciudad = viendo ? cerrada!.ciudad : n.evento.ciudad;
    final String recinto = viendo
        ? cerrada!.recinto
        : kTiposDeRecinto[n.evento.recinto.clamp(0, kTiposDeRecinto.length - 1)].nombre;
    final int publico = viendo ? cerrada!.publico : n.publico;
    final int aforo = viendo ? cerrada!.aforo : n.aforo;
    final List<PeleaDeLaNoche> peleas = viendo ? cerrada!.peleas : n.peleas;
    final int? siguiente = viendo ? null : n.siguiente;
    final String fecha = viendo
        ? '${cerrada!.dia} ${traducir(_meses[(cerrada.mes - 1).clamp(0, 11)])} ${cerrada.ano}'
        : '${n.evento.dia} ${traducir(_meses[(n.evento.mes - 1).clamp(0, 11)])} ${n.evento.ano}';
    final Color piel = AppTheme.skin.ink;

    return Scaffold(
      key: const Key('nocheDelEvento'),
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: CustomScrollView(controller: _desliza, slivers: [
              // ── EL EVENTO ──
              SliverToBoxAdapter(
                // El pabellón en penumbra, con el color de tu promotora.
                child: FondoMarca(
                  foco: const Alignment(0.4, -0.6),
                  noche: true,
                  piel: AppTheme.skin.primary,
                  child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      IconButton(
                        key: const Key('salirDeLaNoche'),
                        icon: const Icon(Icons.arrow_back, color: AppColors.text),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const Spacer(),
                      if (!viendo && siguiente != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: const ShapeDecoration(color: AppColors.danger, shape: CintaBorder(caida: 5)),
                          child: Tx('EN DIRECTO', style: AppTheme.label(size: 10, color: Colors.white)),
                        ),
                    ]),
                    Tx(nombre.toUpperCase(), style: AppTheme.display(size: 34)),
                    Text('${traducir(recinto)} · ${traducir(ciudad)} · $fecha', style: AppTheme.body(size: 13, color: AppColors.silver)),
                    const SizedBox(height: 14),
                    Row(children: [
                      Icon(Icons.groups, size: 18, color: piel),
                      const SizedBox(width: 6),
                      Text('${cifraCorta(publico)} / ${cifraCorta(aforo)}',
                          style: AppTheme.stat(size: 18, color: AppColors.text)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Tx(publico >= aforo ? 'Lleno hasta la bandera' : 'espectadores',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12, color: AppColors.muted)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    GlowBar(value: aforo == 0 ? 0 : publico / aforo, color: piel, height: 6),
                  ]),
                  ),
                ),
              ),
              // ── EL CARTEL: de la primera a la estelar ──
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                sliver: SliverList.list(children: [
                  for (int i = peleas.length - 1; i >= 0; i--)
                    AlAparecer(
                      cuando: siguiente == i,
                      child: _Tarjeta(
                        key: Key('peleaDeLaNoche-$i'),
                        x: peleas[i],
                        estelar: i == 0,
                        enJuego: _enJuego == i,
                        siguiente: siguiente == i,
                      ),
                    ),
                  if (viendo || (n.terminada)) ...[
                    const SizedBox(height: 6),
                    if (_cuentas != null || viendo) _Cuentas(cuentas: _cuentas ?? cerrada!.cuentas, noche: viendo ? cerrada : m.ultimaNoche),
                  ],
                ]),
              ),
            ]),
          ),
          if (!viendo) _abajo(n, siguiente),
          if (!widget.soloVer && n == null && _cuentas != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: CtaButton(key: const Key('cerrarLaNoche'), label: 'Volver', onPressed: () => Navigator.of(context).maybePop()),
            ),
        ]),
      ),
    );
  }

  /// Lo que toca ahora.
  Widget _abajo(NocheEnCurso n, int? i) {
    if (i == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: CtaButton(key: const Key('verLasCuentas'), label: 'Ver las cuentas de la noche', icon: Icons.receipt_long, onPressed: _cerrar),
      );
    }
    final PeleaDeLaNoche x = n.peleas[i];
    final bool tuya = x.esquina && m.entrenador != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.border))),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${traducir(i == 0 ? 'La estelar' : 'Ahora')}: ${x.a} vs ${x.b}',
            maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (tuya)
          Row(children: [
            Expanded(
              child: CtaButton(
                key: const Key('irALaEsquinaDeLaNoche'),
                label: 'Ir a su esquina',
                height: 42,
                onPressed: _enJuego == null ? () => _irALaEsquina(i, x) : null,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GhostButton(
                key: const Key('ayudanteDeLaNoche'),
                label: 'Que vaya tu ayudante',
                height: 42,
                onPressed: _enJuego == null ? () => _pelear(i) : null,
              ),
            ),
          ])
        else
          CtaButton(
            key: const Key('queEmpiece'),
            label: i == 0 ? 'Que empiece la estelar' : 'Que empiece la pelea',
            icon: Icons.sports_mma,
            height: 44,
            onPressed: _enJuego == null ? () => _pelear(i) : null,
          ),
        const SizedBox(height: 6),
        GhostButton(
          key: const Key('simularElResto'),
          label: 'Simular el resto de la noche',
          height: 36,
          onPressed: _enJuego == null ? _simularElResto : null,
        ),
      ]),
    );
  }
}

/// Una pelea del cartel: antes, en juego y con su resultado.
class _Tarjeta extends StatelessWidget {
  final PeleaDeLaNoche x;
  final bool estelar, enJuego, siguiente;
  const _Tarjeta({super.key, required this.x, required this.estelar, required this.enJuego, required this.siguiente});

  @override
  Widget build(BuildContext context) {
    final Color acento = x.titulo ? AppColors.gold : (estelar ? AppTheme.skin.ink : AppColors.border);
    Widget lado(String nombre, String record, bool izquierda) {
      final bool gana = x.ganador == nombre;
      final bool pierde = x.ganador != null && !gana;
      return Expanded(
        child: Column(crossAxisAlignment: izquierda ? CrossAxisAlignment.start : CrossAxisAlignment.end, children: [
          Text(nombre,
              maxLines: 2,
              textAlign: izquierda ? TextAlign.left : TextAlign.right,
              style: AppTheme.body(
                size: 14,
                color: pierde ? AppColors.muted : AppColors.text,
                weight: gana ? FontWeight.w900 : FontWeight.w600,
              ).copyWith(decoration: x.cancelada ? TextDecoration.lineThrough : null)),
          Text(record, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          if (gana)
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(x.titulo ? Icons.emoji_events : Icons.check_circle, size: 14, color: x.titulo ? AppColors.gold : AppColors.success),
                const SizedBox(width: 4),
                Tx('GANA', style: AppTheme.label(size: 10, color: x.titulo ? AppColors.gold : AppColors.success)),
              ]),
            ),
        ]),
      );
    }

    return AnimatedContainer(
      duration: AppMotion.of(context, AppMotion.quick),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: AppTheme.panel(
        color: siguiente || enJuego ? AppTheme.skin.ink.withValues(alpha: 0.08) : AppColors.card,
        border: siguiente || enJuego ? AppTheme.skin.ink.withValues(alpha: 0.6) : acento.withValues(alpha: 0.5),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (estelar) TagChip('Estelar', color: AppTheme.skin.ink),
          if (x.titulo) ...[
            if (estelar) const SizedBox(width: 6),
            const TagChip('Por el título', color: AppColors.gold),
          ],
          if (x.esquina) ...[
            const SizedBox(width: 6),
            const TagChip('Tu esquina', color: AppColors.cornerBlue),
          ],
        ]),
        if (estelar || x.titulo || x.esquina) const SizedBox(height: 6),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          lado(x.a, x.recordA, true),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text('VS', style: AppTheme.display(size: 16, color: AppColors.muted)),
          ),
          lado(x.b, x.recordB, false),
        ]),
        if (enJuego) ...[
          const SizedBox(height: 8),
          Row(children: [
            const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Tx('Se está peleando…', style: AppTheme.body(size: 12, color: AppColors.silver)),
          ]),
        ],
        if (x.ganador != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(6)),
            child: Text(
                x.metodo == 'DEC'
                    ? '${traducir(_metodo(x.metodo))} · ${x.asalto} ${traducir('asaltos')}'
                    : '${traducir(_metodo(x.metodo))} · ${traducir('asalto')} ${x.asalto}',
                textAlign: TextAlign.center,
                style: AppTheme.stat(size: 14, color: AppColors.text)),
          ),
          if (x.momento != null && x.momento!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Tx(x.momento!.trim(), maxLines: 3, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.silver)),
          ],
        ],
        for (final t in [if (x.aviso.isNotEmpty) x.aviso, ...x.notas])
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Tx(t, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ),
      ]),
    );
  }
}

/// Las cuentas de la noche y lo que deja.
class _Cuentas extends StatelessWidget {
  final CuentasDelEvento cuentas;
  final NocheDelEvento? noche;
  const _Cuentas({required this.cuentas, required this.noche});

  @override
  Widget build(BuildContext context) {
    final CuentasDelEvento c = cuentas;
    Widget fila(String k, int v, {bool gasto = false}) => v == 0
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(children: [
              Expanded(child: Tx(k, style: AppTheme.body(size: 12.5, color: AppColors.silver))),
              Text('${gasto ? '-' : '+'}${fmtDinero(v)}',
                  style: AppTheme.body(size: 12.5, color: gasto ? AppColors.danger : AppColors.success, weight: FontWeight.w700)),
            ]),
          );
    final NocheDelEvento? n = noche;
    return PanelCard(
      key: const Key('cuentasDeLaNoche'),
      etiqueta: 'Las cuentas',
      icono: Icons.receipt_long,
      acento: c.resultado >= 0 ? AppColors.success : AppColors.danger,
      children: [
        Row(children: [
          Expanded(child: Tx(c.resultado >= 0 ? 'Beneficio' : 'Pérdidas', style: AppTheme.display(size: 18))),
          Text('${c.resultado >= 0 ? '+' : ''}${fmtDinero(c.resultado)}',
              style: AppTheme.stat(size: 24, color: c.resultado >= 0 ? AppColors.success : AppColors.danger)),
        ]),
        if (n != null) ...[
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
              child: _Dato('${n.prestigioDespues >= n.prestigioAntes ? '+' : ''}${n.prestigioDespues - n.prestigioAntes}', 'prestigio',
                  n.prestigioDespues >= n.prestigioAntes ? AppColors.success : AppColors.danger),
            ),
            Expanded(child: _Dato('+${cifraCorta(n.fansNuevos)}', 'aficionados', AppColors.cornerBlue)),
            Expanded(child: _Dato(cifraCorta(c.publico), 'espectadores', AppColors.text)),
          ]),
        ],
        const Divider(height: 18),
        fila('Entradas', c.entradas),
        fila('Tele', c.tv),
        fila('PPV', c.ppv),
        fila('Patrocinio', c.patrocinio),
        fila('Bar y merchandising', c.bar),
        fila('Canon de la sede', c.canon),
        fila('Bolsas', c.bolsas, gasto: true),
        fila('Bonos', c.bonos, gasto: true),
        fila('Recinto', c.recinto, gasto: true),
        fila('Producción', c.produccion, gasto: true),
        fila('Promoción', c.promocion, gasto: true),
        fila('Seguro médico', c.seguro, gasto: true),
        fila('Comisión atlética', c.comision, gasto: true),
        fila('Viajes', c.viajes, gasto: true),
        fila('Licencias', c.licencia, gasto: true),
        for (final a in c.avisos.where((t) => t.isNotEmpty).take(6))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Tx(a, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  final String valor, texto;
  final Color color;
  const _Dato(this.valor, this.texto, this.color);

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(valor, style: AppTheme.stat(size: 18, color: color)),
        Tx(texto, style: AppTheme.body(size: 10.5, color: AppColors.muted)),
      ]);
}
