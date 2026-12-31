// Tus inversiones, en pantalla: lo que tienes, los negocios donde poner dinero y
// las promotoras. Se abre desde el móvil de peleador y desde el de los negocios,
// así que siguen contigo cuando dejas de pelear. Aquí solo se pinta: las reglas,
// en el Manager y en lib/participaciones.dart. (test/inversiones_pantalla_test.dart)
import 'package:flutter/material.dart';

import 'fighter.dart';
import 'league.dart';
import 'manager.dart';
import 'participaciones.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/por_partes.dart';
import 'widgets/tx.dart';

enum PaginaDeInversiones { tuyas, negocios, promotoras }

class InversionesScreen extends StatefulWidget {
  final Manager manager;
  final PaginaDeInversiones pagina;
  final VoidCallback? alCambiar;

  /// Dentro de la app Dinero: sin marco ni cabecera propios.
  final bool incrustada;

  /// Más pestañas detrás de las tres, con lo suyo (a medias, academia).
  final List<(String, String, Widget Function())> extras;

  /// Con qué pestaña de [extras] se abre.
  final String? extra;

  const InversionesScreen(
      {super.key,
      required this.manager,
      this.pagina = PaginaDeInversiones.tuyas,
      this.alCambiar,
      this.incrustada = false,
      this.extras = const [],
      this.extra});

  @override
  State<InversionesScreen> createState() => _InversionesScreenState();
}

class _InversionesScreenState extends State<InversionesScreen> {
  late PaginaDeInversiones _p = widget.pagina;
  late String? _extra = widget.extra;

  Manager get m => widget.manager;

  void _haz(String Function() que) {
    late String r;
    setState(() => r = que());
    widget.alCambiar?.call();
    avisar(context, r, app: 'Inversiones', icono: Icons.trending_up, color: AppColors.gold);
  }

  Future<void> _seguro(String titulo, String texto, String si, String Function() que) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(titulo),
        content: Tx(texto),
        actions: [
          BotonesDeDialogo(
              claveSi: const Key('siDeInversiones'),
              si: si,
              alSi: () => Navigator.of(ctx).pop(true),
              no: 'AHORA NO',
              alNo: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    );
    if (ok == true && mounted) _haz(que);
  }

  @override
  Widget build(BuildContext context) {
    final (String, String, Widget Function())? otra = widget.extras.where((e) => e.$1 == _extra).firstOrNull;
    Widget chip(PaginaDeInversiones p, String texto) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChipCinta(texto,
              key: Key('inversiones_${p.name}'),
              elegida: otra == null && _p == p,
              onTap: () => setState(() {
                    _p = p;
                    _extra = null;
                  })),
        );
    final Widget cuerpo = Column(children: [
          if (!widget.incrustada) Padding(
            padding: const EdgeInsets.only(left: 4, right: 14),
            child: Row(children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: AppColors.text),
                tooltip: traducir('Volver'),
              ),
              const Expanded(
                child: CabeceraConFoto('Inversiones',
                    subtitulo: 'Tu dinero trabajando', foto: Escena.firma, clave: 'inversiones', baja: true),
              ),
            ]),
          ),
          // Todas a la vista: ninguna queda escondida a un lado.
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(runSpacing: 6, children: [
                chip(PaginaDeInversiones.tuyas, 'Tuyas'),
                chip(PaginaDeInversiones.negocios, 'Negocios'),
                chip(PaginaDeInversiones.promotoras, 'Promotoras'),
                for (final (String id, String nombre, _) in widget.extras)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChipCinta(nombre, key: Key('inversiones_$id'), elegida: otra?.$1 == id, onTap: () => setState(() => _extra = id)),
                  ),
              ]),
            ),
          ),
          Expanded(
            child: otra != null
                ? otra.$3()
                : ListaPorPartes(
                    clave: PageStorageKey(_p),
                    padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
                    children: switch (_p) {
                      PaginaDeInversiones.tuyas => _tuyas(),
                      PaginaDeInversiones.negocios => _negocios(),
                      PaginaDeInversiones.promotoras => _promotoras(),
                    },
                  ),
          ),
        ]);
    if (widget.incrustada) return cuerpo;
    return Scaffold(backgroundColor: AppColors.bg, body: SafeArea(child: cuerpo));
  }

  Widget _nota(String s, {Color color = AppColors.muted}) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.sm),
        child: Tx(s, style: AppTheme.body(size: 12.5, color: color, height: 1.35)),
      );

  Widget _cifra(int n, String que) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(fmtDinero(n), style: AppTheme.stat(size: 23, color: AppColors.gold))),
          Tx(que, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ]),
      );

  Widget _titulo(String s) => Tx(s, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700));

  Widget _detalle(String s, {Color color = AppColors.muted}) =>
      Tx(s, style: AppTheme.body(size: 12, color: color, height: 1.3));

  // ── TUYAS ─────────────────────────────────────────────────────────────────

  List<Widget> _tuyas() {
    final int enNegocios = m.activeInvestments.where((i) => !i.hasLost).fold(0, (s, i) => s + i.amountInvested);
    final int enPromotoras = m.participaciones.fold(0, (s, p) => s + m.valorDeParticipacion(p));
    return [
      OctaCard(
        margin: const EdgeInsets.only(bottom: AppSpace.md),
        child: Row(children: [_cifra(enNegocios, 'En negocios'), _cifra(enPromotoras, 'En promotoras')]),
      ),
      if (m.activeInvestments.isEmpty && m.participaciones.isEmpty) _nota('Todavía no has invertido.'),
      for (final p in m.participaciones) _participacion(p),
      for (final inv in m.activeInvestments)
        OctaCard(
          margin: const EdgeInsets.only(bottom: AppSpace.sm),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _titulo(inv.name),
                _detalle(inv.hasLost ? 'Perdida' : '${inv.returnLabel}  ·  quedan ${inv.monthsLeft} meses',
                    color: inv.hasLost ? AppColors.danger : AppColors.gold),
              ]),
            ),
            const SizedBox(width: 8),
            TagChip(inv.riskLabel, color: AppColors.gold),
          ]),
        ),
    ];
  }

  Widget _participacion(Participacion p) {
    final League? l = availableLeagues.where((x) => x.acronym == p.liga).firstOrNull;
    final int puesto = m.puestoDePopularidad(p.liga);
    final int valor = m.valorDeParticipacion(p);
    final double renta = m.rentaDeParticipacion(p);
    final int ganados = p.puestoCompra - puesto;
    final int cambio = p.pagado == 0 ? 0 : ((valor - p.pagado) * 100 / p.pagado).round();
    final Color c = ganados > 0 ? AppColors.success : (ganados < 0 ? AppColors.danger : AppColors.gold);
    return OctaCard(
      key: Key('parte_${p.liga}'),
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _titulo(l?.name ?? p.liga),
        _detalle('Puesto $puesto en popularidad (entraste en el ${p.puestoCompra})', color: c),
        _detalle('Renta: ${renta.round()}% al año  ·  ${fmtDinero(dividendoDelMes(valor, renta))} al mes'),
        _detalle('Vale ${fmtDinero(valor)}  ·  cobrado ${fmtDinero(p.cobrado)}'),
        _detalle(cambio >= 0 ? 'Desde que entraste vale un $cambio% más' : 'Desde que entraste vale un ${-cambio}% menos',
            color: cambio > 0 ? AppColors.success : (cambio < 0 ? AppColors.danger : AppColors.muted)),
        const SizedBox(height: 8),
        GhostButton(
          key: Key('vender_${p.liga}'),
          label: 'Vender',
          height: 36,
          onPressed: () => _seguro(
              'Vender la participación',
              'Cobrarás ${fmtDinero((valor * (1 - kComisionDeVenta)).round())}: lo que vale hoy menos la comisión.',
              'VENDER',
              () => m.venderParticipacion(p.liga)),
        ),
      ]),
    );
  }

  // ── NEGOCIOS ──────────────────────────────────────────────────────────────

  List<Widget> _negocios() => [
        _nota('Pagan cada mes y devuelven lo puesto al terminar, salvo que se hundan. Hasta $kInversionesALaVez a la vez.'),
        if (!m.puedesInvertir) _nota('Las inversiones están apagadas en tu realismo: las tuyas siguen.', color: AppColors.warning),
        for (int i = 0; i < availableInvestments.length; i++) _negocio(i),
      ];

  Widget _negocio(int i) {
    final Map<String, dynamic> d = availableInvestments[i];
    final int coste = d['cost'] as int;
    final InvestmentRisk riesgo = d['risk'] as InvestmentRisk;
    final bool puede = m.puedesInvertir && m.money >= coste && m.activeInvestments.length < kInversionesALaVez;
    return OctaCard(
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: _titulo(d['name'] as String)),
          const SizedBox(width: 8),
          TagChip(Investment('', 0, 0, 0, riesgo).riskLabel, color: AppColors.gold),
        ]),
        _detalle(d['desc'] as String),
        _detalle('+${fmtDinero(d['monthlyReturn'] as int)}/mes  ·  ${d['months']} meses', color: AppColors.gold),
        const SizedBox(height: 8),
        GhostButton(
          key: Key('invertir_$i'),
          label: 'Invertir ${fmtDinero(coste)}',
          height: 36,
          color: puede ? AppColors.gold : null,
          onPressed: puede ? () => _haz(() => m.investMoney(i)) : null,
        ),
      ]),
    );
  }

  // ── PROMOTORAS ────────────────────────────────────────────────────────────

  List<Widget> _promotoras() {
    final List<League> ranking = m.rankingDePopularidad;
    return [
      _nota('La renta base es un 8% al año. Cada puesto de popularidad que gane desde que entras la sube un 2%, y '
          'cada puesto que pierda la baja otro 2%. Si cierra, se pierde casi todo.'),
      if (!m.puedesInvertir) _nota('Las inversiones están apagadas en tu realismo: las tuyas siguen.', color: AppColors.warning),
      for (int i = 0; i < ranking.length; i++) _promotora(ranking[i], i + 1),
    ];
  }

  Widget _promotora(League l, int puesto) {
    final int precio = precioDeParticipacion(m.popularidadDe(l));
    final bool tuya = m.participaciones.any((p) => p.liga == l.acronym);
    final bool puede = !tuya && m.puedesInvertir && m.money >= precio && m.participaciones.length < kParticipacionesALaVez;
    return OctaCard(
      margin: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Row(children: [
        SizedBox(width: 34, child: Text('$puesto', style: AppTheme.stat(size: 20, color: AppColors.silver))),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _titulo(l.name),
            _detalle(l.region),
          ]),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 104,
          child: GhostButton(
            key: Key('socio_${l.acronym}'),
            label: tuya ? 'Tuya' : fmtDinero(precio),
            height: 36,
            color: puede ? AppColors.gold : null,
            onPressed: puede
                ? () => _seguro(
                    'Comprar una participación',
                    'Pagas ${fmtDinero(precio)} y cobrarás cada mes según su puesto en popularidad.',
                    'COMPRAR',
                    () => m.comprarParticipacion(l.acronym))
                : null,
          ),
        ),
      ]),
    );
  }
}
