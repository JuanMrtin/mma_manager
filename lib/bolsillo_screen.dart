// Tu bolsillo, en pantalla: cómo vives, lo que debes y en qué estás metido.
// Aquí solo se pinta: lo que ocurre está en lib/economia_de_la_partida.dart.
// (test/bolsillo_pantalla_test.dart)
//
// Con cifra, lo que tiene cifra: lo que entra, lo que sale y lo que debes. Cómo
// le va a un negocio o si alguien es de fiar se dice con palabras.
import 'package:flutter/material.dart';

import 'economia.dart';
import 'economia_de_la_partida.dart';
import 'manager.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'widgets/por_partes.dart';

enum PaginaDelBolsillo { vives, debes, aMedias, coche }

IconData _iconoDe(NegocioAMedias n) => switch (n) {
      NegocioAMedias.gimnasio => Icons.fitness_center,
      NegocioAMedias.promotora => Icons.stadium,
      NegocioAMedias.bar => Icons.local_cafe,
      NegocioAMedias.piso => Icons.apartment,
      NegocioAMedias.marca => Icons.sports_mma,
      NegocioAMedias.escuela => Icons.school,
    };

Color _colorDe(double salud) => salud >= 72
    ? AppColors.gold
    : salud >= 48
        ? AppColors.success
        : salud >= 30
            ? AppColors.warning
            : AppColors.danger;

class BolsilloScreen extends StatefulWidget {
  final Manager manager;
  final PaginaDelBolsillo pagina;
  final VoidCallback? alCambiar;

  /// Dentro de la app Dinero: sin marco ni cabecera propios.
  final bool incrustada;

  /// Qué pestañas enseña. Sin decirlo, las de siempre.
  final List<PaginaDelBolsillo>? paginas;

  /// El coche va en «Cómo vives», salvo que ya esté en «Comprar».
  final bool conCoche;

  const BolsilloScreen(
      {super.key,
      required this.manager,
      this.pagina = PaginaDelBolsillo.vives,
      this.alCambiar,
      this.incrustada = false,
      this.paginas,
      this.conCoche = true});

  @override
  State<BolsilloScreen> createState() => _BolsilloScreenState();
}

class _BolsilloScreenState extends State<BolsilloScreen> {
  late PaginaDelBolsillo _p =
      (widget.paginas?.contains(widget.pagina) ?? true) ? widget.pagina : widget.paginas!.first;

  Manager get m => widget.manager;
  Bolsillo get b => m.bolsillo;

  void _haz(String Function() que, IconData icono) {
    late String r;
    setState(() => r = que());
    widget.alCambiar?.call();
    avisar(context, r, app: 'Tu bolsillo', icono: icono, color: AppColors.gold);
  }

  Future<void> _seguro(String titulo, String texto, String si, String Function() que, IconData icono) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(titulo),
        content: Tx(texto),
        actions: [
          BotonesDeDialogo(
              claveSi: const Key('siDelBolsillo'), si: si, alSi: () => Navigator.of(ctx).pop(true), no: 'AHORA NO', alNo: () => Navigator.of(ctx).pop(false)),
        ],
      ),
    );
    if (ok == true && mounted) _haz(que, icono);
  }

  @override
  Widget build(BuildContext context) {
    Widget chip(PaginaDelBolsillo p, String texto) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChipCinta(texto, key: Key('bolsillo_${p.name}'), elegida: _p == p, onTap: () => setState(() => _p = p)),
        );
    final List<PaginaDelBolsillo> paginas = widget.paginas ??
        [PaginaDelBolsillo.vives, PaginaDelBolsillo.debes, if (m.conPatrimonio) PaginaDelBolsillo.aMedias];
    final Widget cuerpo = Column(children: [
          if (!widget.incrustada)
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 14),
            child: Row(children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: AppColors.text),
                tooltip: traducir('Volver'),
              ),
              const Expanded(
                child: CabeceraConFoto('Tu bolsillo', subtitulo: 'Lo que entra, lo que sale y lo que se queda', foto: Escena.firma, clave: 'bolsillo', baja: true),
              ),
            ]),
          ),
          if (paginas.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 8, 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(runSpacing: 6, children: [
                for (final p in paginas)
                  chip(p, switch (p) {
                    PaginaDelBolsillo.vives => 'Cómo vives',
                    PaginaDelBolsillo.debes => 'Lo que debes',
                    PaginaDelBolsillo.aMedias => 'A medias',
                    PaginaDelBolsillo.coche => 'Coche',
                  }),
              ]),
            ),
          ),
          Expanded(
            child: ListaPorPartes(
              clave: PageStorageKey(_p),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: switch (_p) {
                PaginaDelBolsillo.vives => _vives(),
                PaginaDelBolsillo.debes => _debes(),
                PaginaDelBolsillo.aMedias => _aMedias(),
                PaginaDelBolsillo.coche => [_elCoche()],
              },
            ),
          ),
        ]);
    if (widget.incrustada) return cuerpo;
    return Scaffold(backgroundColor: AppColors.bg, body: SafeArea(child: cuerpo));
  }

  Widget _nota(String s, {double arriba = 6, Color color = AppColors.muted}) => Padding(
        padding: EdgeInsets.only(top: arriba),
        child: Tx(s, style: AppTheme.body(size: 12.5, color: color, height: 1.35)),
      );

  Widget _cifra(int n, String que, Color c) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text(fmtDinero(n), style: AppTheme.stat(size: 23, color: c))),
          Tx(que, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ]),
      );

  // ── CÓMO VIVES ────────────────────────────────────────────────────────────

  List<Widget> _vives() {
    final int tren = m.trenDeHoy;
    final int? aguanta = m.mesesQueAguantas;
    final Map<Fuente, double> de = deQueVives(m.cuentasAnoPasado.isEmpty ? m.cuentasDelAno : m.cuentasAnoPasado);
    final bool pega = tren > kTrenQueNoSePega;
    return [
      PanelCard(key: const Key('cuantoAguantas'), etiqueta: 'Si mañana no pelearas', icono: Icons.hourglass_bottom, acento: AppColors.gold, children: [
        Tx(loQueAguantas(aguanta),
            style: AppTheme.display(size: 20, color: aguanta != null && aguanta < 4 ? AppColors.danger : AppColors.text)),
        const SizedBox(height: 12),
        Row(children: [
          _cifra(m.loQueEntraAlMes, 'Entra sin pelear', AppColors.success),
          const SizedBox(width: 10),
          _cifra(m.loQueSaleAlMes, 'Sale cada mes', AppColors.silver),
        ]),
      ]),
      PanelCard(key: const Key('tuTren'), etiqueta: 'Tu tren de vida', icono: Icons.restaurant, children: [
        Row(children: [
          Expanded(child: Tx(kTrenes[tren].nombre, style: AppTheme.display(size: 21))),
          Tx('${fmtDinero(kTrenes[tren].coste)}/mes', style: AppTheme.stat(size: 16, color: AppColors.silver)),
        ]),
        _nota(kTrenes[tren].texto),
        const SizedBox(height: 10),
        Row(children: [
          for (int i = 0; i < kTrenes.length; i++)
            Expanded(
              child: Container(
                height: 8,
                margin: EdgeInsets.only(right: i == kTrenes.length - 1 ? 0 : 3),
                color: i > tren
                    ? AppColors.cardHigh
                    : i > kTrenQueNoSePega
                        ? AppColors.warning
                        : AppTheme.skin.ink,
              ),
            ),
        ]),
        _nota(pega ? 'Aquí se sube solo. Se baja a mano.' : 'Sube y baja con lo que tienes.', arriba: 8),
        if (pega) ...[
          const SizedBox(height: 10),
          GhostButton(
            key: const Key('apretarse'),
            label: m.mesesParaRecortar > 0 ? 'YA HAS RECORTADO' : 'APRETARSE EL CINTURÓN',
            icon: Icons.south,
            height: 44,
            onPressed: m.mesesParaRecortar > 0
                ? null
                : () => _seguro('Bajar un escalón', 'De ${fmtDinero(kTrenes[tren].coste)} a ${fmtDinero(kTrenes[tren - 1].coste)} al mes.\nEn casa no va a sentar bien.',
                    'RECORTAR', m.apretarse, Icons.south),
          ),
        ],
        const SizedBox(height: 10),
        SelectorDeOpcion<int>(
          key: const Key('topeDelTren'),
          etiqueta: 'Hasta dónde dejas que suba',
          icono: Icons.vertical_align_top,
          valor: b.tope.clamp(tren, kTrenes.length - 1),
          opciones: [for (int i = tren; i < kTrenes.length; i++) i],
          titulo: (i) => i == kTrenes.length - 1 ? 'Hasta donde llegue' : kTrenes[i].nombre,
          detalle: (i) => kTrenes[i].texto,
          precio: (i) => fmtDinero(kTrenes[i].coste),
          alElegir: (i) => setState(() => m.dejarQueSuba(i)),
        ),
      ]),
      if (de.isNotEmpty)
        PanelCard(key: const Key('deQueVives'), etiqueta: 'De qué vives', icono: Icons.pie_chart, children: [
          for (final e in de.entries.toList()..sort((x, y) => y.value.compareTo(x.value)))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: MiniMeter(
                  label: e.key.nombre, valor: '${(e.value * 100).round()}%', fraccion: e.value, color: e.value > 0.8 ? AppColors.warning : AppTheme.skin.ink),
            ),
          if (de.values.any((v) => v > 0.8)) _nota('Todo cuelga de un sitio.', color: AppColors.warning),
        ]),
      if (m.conPatrimonio && widget.conCoche) _elCoche(),
      PanelCard(key: const Key('tusPapeles'), etiqueta: 'Quién lleva los papeles', icono: Icons.folder_open, children: [
        SelectorDeOpcion<LosPapeles>(
          etiqueta: 'Los papeles',
          icono: Icons.folder_open,
          valor: b.papeles,
          opciones: [for (final p in LosPapeles.values) if (p != LosPapeles.familiar || m.hayFamiliarParaLosPapeles) p],
          titulo: (p) => p.nombre,
          detalle: (p) => p.texto,
          precio: (p) => p.alMes == 0 ? 'Gratis' : '${fmtDinero(p.alMes)}/mes',
          alElegir: (p) => _haz(() => m.ponerPapeles(p), Icons.folder_open),
        ),
        _nota(m.quienLlevaTusPapeles == null ? b.papeles.texto : '${m.quienLlevaTusPapeles!.nombre}. ${m.loQueSeSabeDe(m.quienLlevaTusPapeles!)}', arriba: 8),
      ]),
    ];
  }

  Widget _elCoche() {
    final Vehiculo? v = b.coche;
    return PanelCard(key: const Key('tuCoche'), etiqueta: 'En qué te mueves', icono: Icons.directions_car, children: [
      if (v == null)
        Tx('En autobús, y andando', style: AppTheme.display(size: 19))
      else ...[
        Row(children: [
          Expanded(child: Tx(v.nombre, style: AppTheme.display(size: 19))),
          Tx('${fmtDinero(v.alMes)}/mes', style: AppTheme.stat(size: 14, color: AppColors.silver)),
        ]),
        _nota(v.texto),
        const SizedBox(height: 10),
        GhostButton(
          key: const Key('venderCoche'),
          label: 'VENDERLO POR ${fmtDinero(m.valorDelCoche)}',
          height: 42,
          onPressed: () => _seguro('Vender el coche', 'Te dan ${fmtDinero(m.valorDelCoche)}. Volver a comprarlo cuesta más.', 'VENDER', m.venderCoche, Icons.directions_car),
        ),
      ],
      const SizedBox(height: 6),
      for (final x in Vehiculo.values)
        if (x != v)
          FilaLinea(
            key: Key('coche_${x.name}'),
            titulo: x.nombre,
            detalle: x.texto,
            icono: x == Vehiculo.moto ? Icons.two_wheeler : x == Vehiculo.furgoneta ? Icons.airport_shuttle : Icons.directions_car,
            margin: const EdgeInsets.only(top: 6),
            trailing: Text(fmtDinero(x.precio), style: AppTheme.stat(size: 14, color: m.money >= x.precio ? AppColors.gold : AppColors.faint)),
            onTap: () => _comprar(x),
          ),
    ]);
  }

  Future<void> _comprar(Vehiculo x) async {
    final int cuesta = x.precio - m.valorDelCoche;
    final bool plazos = cuesta > 3000 && m.money >= cuesta * 0.2 && m.loQuePrestaElBanco.$1 >= cuesta * 0.8;
    final int? como = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(x.nombre),
        content: Tx([x.texto, '${fmtDinero(x.alMes)} al mes entre seguro, taller y gasolina.', if (b.coche != null) 'El tuyo entra a cuenta.'].join('\n')),
        actions: [
          Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            BotonesDeDialogo(
                claveSi: const Key('pagarCoche'),
                si: cuesta >= 0 ? 'PAGAR ${fmtDinero(cuesta)}' : 'CAMBIAR Y COBRAR ${fmtDinero(-cuesta)}',
                alSi: m.money >= cuesta ? () => Navigator.of(ctx).pop(1) : null),
            const SizedBox(height: 8),
            if (plazos) ...[
              GhostButton(
                  height: 46,
                  label: '${fmtDinero((cuesta * 0.2).round())} HOY Y ${fmtDinero(cuotaPara((cuesta * 0.8).round(), Acreedor.taller, plazoPara((cuesta * 0.8).round())))} AL MES',
                  onPressed: () => Navigator.of(ctx).pop(2)),
              const SizedBox(height: 8),
            ],
            GhostButton(label: 'AHORA NO', height: 46, onPressed: () => Navigator.of(ctx).pop()),
          ]),
        ],
      ),
    );
    if (como != null && mounted) _haz(() => m.comprarCoche(x, aPlazos: como == 2), Icons.directions_car);
  }

  // ── LO QUE DEBES ──────────────────────────────────────────────────────────

  List<Widget> _debes() {
    final (int presta, String dice) = m.loQuePrestaElBanco;
    return [
      if (b.deudas.isEmpty)
        const EmptyNote(icono: Icons.check, texto: 'No le debes nada a nadie.')
      else
        for (final d in b.deudas) _deuda(d),
      if (b.embargo)
        PanelCard(etiqueta: 'Embargo', icono: Icons.gavel, acento: AppColors.danger, children: [
          Tx('De cada bolsa, tres de cada diez van para ellos hasta que acabe.', style: AppTheme.body(size: 13, height: 1.35)),
        ]),
      if (b.aval > 0)
        PanelCard(etiqueta: 'Tu firma', icono: Icons.draw, acento: AppColors.warning, children: [
          Tx('Avalas ${fmtDinero(b.aval)}. Si no paga quien los pidió, los pagas tú.', style: AppTheme.body(size: 13, height: 1.35)),
        ]),
      PanelCard(key: const Key('pedirDinero'), etiqueta: 'Si te hace falta', icono: Icons.account_balance, children: [
        Tx(dice, style: AppTheme.body(size: 13, height: 1.35)),
        const SizedBox(height: 10),
        if (presta > 0) ...[
          for (final int n in {for (final p in const [0.25, 0.5, 1.0]) (presta * p / 1000).ceil() * 1000}.where((n) => n <= presta))
            FilaLinea(
              key: Key('prestamo_$n'),
              titulo: 'Pedir ${fmtDinero(n)}',
              detalle: '${fmtDinero(cuotaPara(n, Acreedor.banco, plazoPara(n)))} al mes, ${plazoPara(n)} meses',
              icono: Icons.request_quote,
              margin: const EdgeInsets.only(bottom: 6),
              onTap: () => _seguro('Pedir ${fmtDinero(n)}', 'Los devuelves en ${plazoPara(n)} meses, pelees o no pelees.', 'FIRMAR', () => m.pedirPrestado(n), Icons.request_quote),
            ),
        ],
        if (m.puedesPedirAdelanto)
          FilaLinea(
            key: const Key('pedirAdelanto'),
            titulo: 'Un adelanto de tu promotora',
            detalle: 'Sale de la próxima bolsa. Se acordarán de que lo pediste',
            icono: Icons.forward_to_inbox,
            margin: EdgeInsets.zero,
            onTap: () => _haz(m.pedirAdelanto, Icons.forward_to_inbox),
          ),
      ]),
    ];
  }

  Widget _deuda(Deuda d) {
    final bool deLaBolsa = d.con == Acreedor.promotora;
    return PanelCard(
      key: Key('deuda_${d.con.name}'),
      etiqueta: d.con.nombre,
      icono: Icons.receipt_long,
      acento: d.impagos > 0 ? AppColors.danger : AppColors.silver,
      children: [
        Row(children: [
          _cifra(d.queda, 'Queda', AppColors.text),
          const SizedBox(width: 10),
          if (deLaBolsa)
            Expanded(child: Tx('De la próxima bolsa', style: AppTheme.body(size: 12.5, color: AppColors.muted)))
          else
            _cifra(d.cuota, 'Cada mes', AppColors.silver),
        ]),
        if (d.impagos > 0)
          _nota(d.impagos == 1 ? 'Una cuota sin pagar.' : '${d.impagos} cuotas sin pagar. A la tercera, van a por lo tuyo.', arriba: 8, color: AppColors.danger),
        if (!deLaBolsa) ...[
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: GhostButton(
                key: Key('pagar_${d.con.name}'),
                label: 'PAGAR TODO',
                height: 42,
                color: m.money >= d.queda ? AppColors.gold : null,
                onPressed: m.money >= d.queda ? () => _haz(() => m.pagarDeuda(d), Icons.receipt_long) : null,
              ),
            ),
            if (!d.rebajada) ...[
              const SizedBox(width: 8),
              Expanded(
                child: GhostButton(
                  key: Key('renegociar_${d.con.name}'),
                  label: 'OTRA CUOTA',
                  height: 42,
                  onPressed: () => _seguro('Pedir otra cuota', 'Pagas menos cada mes y más al final. Solo se puede una vez.', 'PEDIRLO', () => m.renegociar(d), Icons.receipt_long),
                ),
              ),
            ],
          ]),
        ],
      ],
    );
  }

  // ── A MEDIAS ──────────────────────────────────────────────────────────────

  List<Widget> _aMedias() {
    final donde = m.dondePonerDinero;
    return [
      if (b.aMedias.isEmpty) const EmptyNote(icono: Icons.handshake, texto: 'No tienes nada a medias con nadie.'),
      for (final a in b.aMedias)
        PanelCard(etiqueta: a.que.titulo, icono: _iconoDe(a.que), acento: _colorDe(a.salud), children: [
          Row(children: [
            Expanded(child: Tx(m.nombreDeAMedias(a), maxLines: 2, style: AppTheme.display(size: 19))),
            const SizedBox(width: 8),
            TagChip(comoLeVa(a.salud), color: _colorDe(a.salud)),
          ]),
          _nota(a.porque.texto),
          const SizedBox(height: 12),
          Row(children: [
            _cifra(a.puesto, 'Pusiste', AppColors.silver),
            _cifra(a.cobrado, 'Te ha dado', a.cobrado >= 0 ? AppColors.success : AppColors.danger),
            _cifra(a.valor, 'Hoy vale', AppColors.text),
          ]),
          const SizedBox(height: 10),
          GhostButton(
            label: 'VENDER TU PARTE',
            height: 42,
            onPressed: () => _seguro('Vender tu parte', 'Hoy te dan ${fmtDinero(a.valor)}. Habías puesto ${fmtDinero(a.puesto)}.', 'VENDER', () => m.salirDe(a), Icons.handshake),
          ),
        ]),
      if (donde.isNotEmpty)
        PanelCard(key: const Key('dondePonerDinero'), etiqueta: 'Buscan socio', icono: Icons.handshake, children: [
          for (final (n, con, cuanto) in donde)
            FilaLinea(
              key: Key('entrar_${n.name}_$con'),
              titulo: n == NegocioAMedias.gimnasio || n == NegocioAMedias.promotora ? m.nombreDeAMedias(AMedias(n, con, 0, desde: 0)) : n.titulo,
              detalle: _loQueSeVe(n),
              icono: _iconoDe(n),
              margin: const EdgeInsets.only(bottom: 6),
              trailing: Text(fmtDinero(cuanto), style: AppTheme.stat(size: 14, color: m.money >= cuanto ? AppColors.gold : AppColors.faint)),
              onTap: m.money < cuanto
                  ? null
                  : () => _seguro(n.titulo, '${_loQueSeVe(n)}\nPones ${fmtDinero(cuanto)}. Si va mal, no vuelven.', 'ENTRAR', () => m.entrarEn(n, con, cuanto), _iconoDe(n)),
            ),
        ])
      else if (b.aMedias.length >= kCosasAMedias)
        _nota('Con tres cosas a medias ya no sabes en cuál estás.', arriba: 10),
    ];
  }

  String _loQueSeVe(NegocioAMedias n) => switch (n) {
        NegocioAMedias.gimnasio => 'Le irá como le vaya al gimnasio.',
        NegocioAMedias.promotora => 'Buscan dinero. Por algo será.',
        NegocioAMedias.bar => 'Depende de quién abra por la mañana.',
        NegocioAMedias.piso => 'Da poco, hasta que el inquilino falla.',
        NegocioAMedias.marca => 'Se vende mientras se hable de ti.',
        NegocioAMedias.escuela => 'Quieren verte por allí. Te pide una tarde al mes.',
      };
}
