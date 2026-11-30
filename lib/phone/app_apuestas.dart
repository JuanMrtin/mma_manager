// La app de apuestas, con el aspecto de una casa de apuestas de verdad: la
// barra verde con la marca y tu saldo, las promotoras arriba, los eventos por
// fecha con las cuotas en botones, todos los mercados de cada pelea, el
// boleto (simple o combinada) y "Mis apuestas". La casa (OctoBet) es
// inventada. La lógica está en lib/apuestas.dart y en `Manager`.
import 'package:flutter/material.dart';

import '../apuestas.dart';
import '../cuotas.dart';
import '../league.dart';
import '../manager.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../traduccion/traducir.dart';
import '../widgets/kit.dart' show fmtDinero, nombrePeso;
import '../widgets/tx.dart';
import 'estilo_apps.dart';

const List<String> _meses = ['ene', 'feb', 'mar', 'abr', 'may', 'jun', 'jul', 'ago', 'sep', 'oct', 'nov', 'dic'];

TextStyle _t(double size, {Color color = BetColors.texto, FontWeight weight = FontWeight.w400}) =>
    AppTheme.body(size: size, color: color, weight: weight).copyWith(fontStyle: FontStyle.normal);

String _siglas(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull?.siglas ?? acr;

String _apellido(String n) => n.split(' ').length > 1 ? n.split(' ').sublist(1).join(' ') : n;

class AppApuestas extends StatefulWidget {
  final Manager manager;
  final VoidCallback? alCambiar;
  const AppApuestas({super.key, required this.manager, this.alCambiar});

  @override
  State<AppApuestas> createState() => _AppApuestasState();
}

class _AppApuestasState extends State<AppApuestas> {
  /// El boleto que se está montando.
  final ValueNotifier<List<Seleccion>> _boleto = ValueNotifier([]);
  int _pestana = 0;
  String? _liga;

  Manager get m => widget.manager;

  @override
  void initState() {
    super.initState();
    m.prepararCarteleraDeApuestas();
  }

  @override
  void dispose() {
    _boleto.dispose();
    super.dispose();
  }

  void _alternar(Seleccion s) {
    final List<Seleccion> l = [..._boleto.value];
    final int i = l.indexWhere((x) => x.pelea == s.pelea && x.mercado == s.mercado && x.opcion == s.opcion);
    if (i >= 0) {
      l.removeAt(i);
    } else {
      // Otra opción de la misma pelea sustituye a la que había.
      l.removeWhere((x) => x.pelea == s.pelea);
      l.add(s);
    }
    Haptics.seleccion();
    _boleto.value = l;
  }

  void _abrirBoleto() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: BetColors.fondo,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(14))),
      builder: (_) => _HojaDelBoleto(
        manager: m,
        boleto: _boleto,
        alApostar: () {
          widget.alCambiar?.call();
          setState(() => _pestana = 1);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int abiertas = m.apuestasAbiertas.length;
    return ColoredBox(
      key: const Key('appApuestas'),
      color: BetColors.fondo,
      child: Column(children: [
        // La barra de la casa: marca, saldo y las dos secciones.
        Container(
          color: BetColors.barra,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
          child: Column(children: [
            Row(children: [
              Expanded(
                child: Text(kCasaDeApuestas,
                    maxLines: 1,
                    overflow: TextOverflow.fade,
                    softWrap: false,
                    style: _t(22, color: BetColors.amarillo, weight: FontWeight.w900).copyWith(
                        fontStyle: FontStyle.italic, letterSpacing: -0.5)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: BetColors.barraOscura, borderRadius: BorderRadius.circular(4)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.account_balance_wallet, size: 14, color: BetColors.amarillo),
                  const SizedBox(width: 6),
                  Text(fmtDinero(m.money), key: const Key('saldoApuestas'), style: _t(13, weight: FontWeight.w700)),
                ]),
              ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              for (final (i, texto) in [(0, 'Deportes'), (1, 'Mis apuestas')])
                Expanded(
                  child: GestureDetector(
                    key: Key('pestanaApuestas-$i'),
                    onTap: () => setState(() => _pestana = i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        border: Border(
                            bottom: BorderSide(color: _pestana == i ? BetColors.amarillo : Colors.transparent, width: 3)),
                      ),
                      alignment: Alignment.center,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Flexible(
                          child: Tx(texto,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: _t(13.5,
                                  color: _pestana == i ? BetColors.texto : BetColors.texto.withValues(alpha: 0.7),
                                  weight: FontWeight.w700)),
                        ),
                        if (i == 1 && abiertas > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: BetColors.amarillo, borderRadius: BorderRadius.circular(8)),
                            child: Text('$abiertas', style: _t(11, color: Colors.black, weight: FontWeight.w800)),
                          ),
                        ],
                      ]),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
        Expanded(child: _pestana == 0 ? _deportes() : _MisApuestas(manager: m)),
        // El boleto, abajo, en cuanto hay algo.
        ValueListenableBuilder<List<Seleccion>>(
          valueListenable: _boleto,
          builder: (_, l, _) {
            if (l.isEmpty || _pestana != 0) return const SizedBox.shrink();
            double c = 1;
            for (final s in l) {
              c *= s.cuota;
            }
            return SafeArea(
              top: false,
              child: GestureDetector(
                key: const Key('abrirBoleto'),
                onTap: _abrirBoleto,
                child: Container(
                  color: BetColors.barra,
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  child: Row(children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(color: BetColors.amarillo, shape: BoxShape.circle),
                      child: Text('${l.length}', style: _t(13, color: Colors.black, weight: FontWeight.w900)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Tx(l.length == 1 ? 'Boleto · Simple' : 'Boleto · Combinada',
                          style: _t(14, weight: FontWeight.w700)),
                    ),
                    Text(textoCuota(c), style: _t(16, color: BetColors.amarillo, weight: FontWeight.w900)),
                    const Icon(Icons.keyboard_arrow_up, color: BetColors.texto),
                  ]),
                ),
              ),
            );
          },
        ),
      ]),
    );
  }

  Widget _deportes() {
    final List<EventoDeApuestas> eventos = [
      for (final e in m.carteleraDeApuestas)
        if (!e.cerrado && (_liga == null || e.liga == _liga)) e,
    ]..sort((a, b) => a.propia == b.propia ? a.momento.compareTo(b.momento) : (a.propia ? -1 : 1));
    final List<String> ligas = [for (final l in m.ligasDeApuestas) l.acronym];
    return ListView(
      key: const Key('listaApuestas'),
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        // Las promotoras, como las ligas de una casa.
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            children: [
              for (final l in [null, ...ligas])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    key: Key('ligaApuestas-${l ?? '*'}'),
                    onTap: () => setState(() => _liga = l),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _liga == l ? BetColors.amarillo : BetColors.tarjeta,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: l == null
                          ? Tx('Todas', style: _t(12.5, color: _liga == null ? Colors.black : BetColors.texto, weight: FontWeight.w700))
                          : Text(_siglas(l),
                              style: _t(12.5, color: _liga == l ? Colors.black : BetColors.texto, weight: FontWeight.w700)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(10, 2, 10, 8),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: BoxDecoration(color: BetColors.tarjeta, borderRadius: BorderRadius.circular(4)),
          child: Row(children: [
            const Icon(Icons.sports_mma, size: 18, color: BetColors.amarillo),
            const SizedBox(width: 8),
            Expanded(child: Tx('MMA · Próximos eventos', style: _t(14, weight: FontWeight.w800))),
          ]),
        ),
        if (eventos.isEmpty)
          Padding(
            padding: const EdgeInsets.all(30),
            child: Tx('No hay eventos abiertos ahora mismo. Vuelve en unos días.',
                textAlign: TextAlign.center, style: _t(13, color: BetColors.secundario)),
          ),
        for (final e in eventos) _evento(e),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: BetColors.secundario)),
              child: Text('18+', style: _t(10, color: BetColors.secundario, weight: FontWeight.w800)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Tx('Juega con responsabilidad. Apostar en tu propia pelea está prohibido por el reglamento.',
                  style: _t(11, color: BetColors.secundario)),
            ),
          ]),
        ),
      ],
    );
  }

  Widget _evento(EventoDeApuestas e) {
    return Container(
      key: Key('evento-${e.id}'),
      margin: const EdgeInsets.fromLTRB(10, 0, 10, 10),
      decoration: BoxDecoration(
        color: BetColors.tarjeta,
        borderRadius: BorderRadius.circular(4),
        border: e.propia ? Border.all(color: BetColors.amarillo, width: 1.5) : null,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BetColors.divisor))),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(e.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(13.5, weight: FontWeight.w800)),
                Text('${e.dia} ${_meses[(e.mes - 1).clamp(0, 11)]} · ${_siglas(e.liga)}',
                    style: _t(11.5, color: BetColors.secundario)),
              ]),
            ),
            if (e.propia)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(color: BetColors.amarillo, borderRadius: BorderRadius.circular(3)),
                child: Tx('TU PELEA', style: _t(10, color: Colors.black, weight: FontWeight.w900)),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Row(children: [
            const Spacer(),
            SizedBox(width: 64, child: Center(child: Text('1', style: _t(11, color: BetColors.secundario)))),
            const SizedBox(width: 6),
            SizedBox(width: 64, child: Center(child: Text('2', style: _t(11, color: BetColors.secundario)))),
          ]),
        ),
        for (final p in e.peleas) _filaDePelea(e, p),
      ]),
    );
  }

  Widget _filaDePelea(EventoDeApuestas e, PeleaDeApuestas p) {
    return InkWell(
      key: Key('pelea-${p.id}'),
      onTap: () {
        sfx(Sfx.select);
        Navigator.of(context)
            .push(MaterialPageRoute<void>(
                builder: (_) => _PaginaDePelea(evento: e, pelea: p, boleto: _boleto, alternar: _alternar, abrirBoleto: _abrirBoleto)))
            .then((_) {
          if (mounted) setState(() {});
        });
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 8),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (p.titulo)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(children: [
                    const Icon(Icons.emoji_events, size: 12, color: BetColors.amarillo),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Tx('Por el título',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(10.5, color: BetColors.amarillo, weight: FontWeight.w700)),
                    ),
                  ]),
                ),
              for (final n in [p.a, p.b])
                Text(n, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(13.5, weight: FontWeight.w600)),
              const SizedBox(height: 2),
              Row(children: [
                Flexible(
                  child: Tx(nombrePeso(p.peso), maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(11, color: BetColors.secundario)),
                ),
                Text('  +${p.cuotas.length - 2}', maxLines: 1, style: _t(11, color: BetColors.ganada, weight: FontWeight.w700)),
              ]),
            ]),
          ),
          for (final (i, o) in ['A', 'B'].indexed) ...[
            if (i == 1) const SizedBox(width: 6),
            ValueListenableBuilder<List<Seleccion>>(
              valueListenable: _boleto,
              builder: (_, l, _) => _BotonDeCuota(
                key: Key('cuota-${p.id}-$o'),
                cuota: p.cuota(Mercado.ganador, o),
                elegida: l.any((s) => s.pelea == p.id && s.mercado == Mercado.ganador && s.opcion == o),
                ancho: 64,
                onTap: () => _alternar(_seleccion(e, p, Mercado.ganador, o)),
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

Seleccion _seleccion(EventoDeApuestas e, PeleaDeApuestas p, Mercado m, String o) => Seleccion(
      evento: e.id,
      pelea: p.id,
      mercado: m,
      opcion: o,
      cuota: p.cuota(m, o),
      texto: p.textoDe(m, o),
      partido: '${_apellido(p.a)} vs ${_apellido(p.b)}',
    );

/// Un botón de cuota: gris, verde si está en el boleto.
class _BotonDeCuota extends StatelessWidget {
  final double cuota;
  final bool elegida;
  final double ancho;
  final String? etiqueta;
  final VoidCallback onTap;
  const _BotonDeCuota({super.key, required this.cuota, required this.elegida, required this.onTap, this.ancho = 64, this.etiqueta});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.press),
          width: ancho,
          padding: EdgeInsets.symmetric(vertical: etiqueta == null ? 11 : 7, horizontal: 4),
          decoration: BoxDecoration(
            color: elegida ? BetColors.cuotaElegida : BetColors.cuota,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (etiqueta != null)
              Tx(etiqueta!,
                  maxLines: 2,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: _t(10.5, color: elegida ? BetColors.texto : BetColors.secundario)),
            Text(textoCuota(cuota),
                style: _t(14, color: elegida ? BetColors.texto : BetColors.amarillo, weight: FontWeight.w800)),
          ]),
        ),
      );
}

/// Todos los mercados de una pelea.
class _PaginaDePelea extends StatelessWidget {
  final EventoDeApuestas evento;
  final PeleaDeApuestas pelea;
  final ValueNotifier<List<Seleccion>> boleto;
  final void Function(Seleccion) alternar;
  final VoidCallback abrirBoleto;
  const _PaginaDePelea(
      {required this.evento, required this.pelea, required this.boleto, required this.alternar, required this.abrirBoleto});

  String _etiqueta(Mercado m, String o) {
    final PeleaDeApuestas p = pelea;
    return switch (m) {
      Mercado.ganador => _apellido(o == 'A' ? p.a : p.b),
      Mercado.metodo => switch (o.split('-')[1]) { 'KO' => 'KO/TKO', 'SUB' => 'Sumisión', _ => 'Decisión' },
      Mercado.jueces => o == 'si' ? 'Sí' : 'No',
      Mercado.asalto => o == 'DEC' ? 'Decisión' : traducir('Asalto ${o.substring(1)}'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final PeleaDeApuestas p = pelea;
    return Scaffold(
      key: const Key('paginaDePelea'),
      backgroundColor: BetColors.fondo,
      appBar: AppBar(
        backgroundColor: BetColors.barra,
        foregroundColor: BetColors.texto,
        titleSpacing: 0,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${_apellido(p.a)} vs ${_apellido(p.b)}',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(16, weight: FontWeight.w800)),
          Tx(evento.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: _t(11.5, color: BetColors.texto.withValues(alpha: 0.8))),
        ]),
      ),
      body: ValueListenableBuilder<List<Seleccion>>(
        valueListenable: boleto,
        builder: (context, l, _) {
          bool elegida(Mercado m, String o) => l.any((s) => s.pelea == p.id && s.mercado == m && s.opcion == o);
          Widget mercado(Mercado m, List<List<String>> filas, {String? nota}) => Container(
                margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                decoration: BoxDecoration(color: BetColors.tarjeta, borderRadius: BorderRadius.circular(4)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: BetColors.divisor))),
                    child: Tx(nombreDelMercado(m), style: _t(13.5, weight: FontWeight.w800)),
                  ),
                  if (nota != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                      child: Tx(nota, style: _t(11.5, color: BetColors.secundario)),
                    ),
                  for (final fila in filas)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 0),
                      child: Row(children: [
                        for (final (i, o) in fila.indexed) ...[
                          if (i > 0) const SizedBox(width: 6),
                          Expanded(
                            child: _BotonDeCuota(
                              key: Key('mercado-${m.name}-$o'),
                              cuota: p.cuota(m, o),
                              etiqueta: _etiqueta(m, o),
                              elegida: elegida(m, o),
                              ancho: double.infinity,
                              onTap: () => alternar(_seleccion(evento, p, m, o)),
                            ),
                          ),
                        ],
                      ]),
                    ),
                  const SizedBox(height: 10),
                ]),
              );
          final List<String> asaltos = p.opcionesDe(Mercado.asalto);
          return ListView(
            key: const Key('mercadosDePelea'),
            padding: const EdgeInsets.only(bottom: 30),
            children: [
              if (evento.propia)
                Container(
                  margin: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                      color: BetColors.perdida.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: BetColors.perdida.withValues(alpha: 0.5))),
                  child: Row(children: [
                    const Icon(Icons.gavel, size: 18, color: BetColors.perdida),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Tx(
                          'Es tu pelea. La unidad de integridad vigila las apuestas de los peleadores y de sus equipos: '
                          'apostar en tu contra y perder puede acabar en una investigación.',
                          style: _t(12, weight: FontWeight.w500)),
                    ),
                  ]),
                ),
              mercado(Mercado.ganador, [
                ['A', 'B']
              ]),
              mercado(Mercado.metodo, [
                ['A-KO', 'A-SUB', 'A-DEC'],
                ['B-KO', 'B-SUB', 'B-DEC'],
              ], nota: '${_apellido(p.a)} / ${_apellido(p.b)}'),
              mercado(Mercado.jueces, [
                ['si', 'no']
              ]),
              mercado(Mercado.asalto, [
                for (int i = 0; i < asaltos.length; i += 3) asaltos.sublist(i, (i + 3).clamp(0, asaltos.length)),
              ]),
              if (l.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 16, 10, 0),
                  child: GestureDetector(
                    key: const Key('verBoleto'),
                    onTap: abrirBoleto,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(color: BetColors.amarillo, borderRadius: BorderRadius.circular(4)),
                      alignment: Alignment.center,
                      child: Text('${traducir('Ver boleto')} (${l.length})', style: _t(14, color: Colors.black, weight: FontWeight.w900)),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// El boleto: las selecciones, el importe y apostar.
class _HojaDelBoleto extends StatefulWidget {
  final Manager manager;
  final ValueNotifier<List<Seleccion>> boleto;
  final VoidCallback alApostar;
  const _HojaDelBoleto({required this.manager, required this.boleto, required this.alApostar});

  @override
  State<_HojaDelBoleto> createState() => _HojaDelBoletoState();
}

class _HojaDelBoletoState extends State<_HojaDelBoleto> {
  int _importe = 0;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final Manager m = widget.manager;
    final List<Seleccion> l = widget.boleto.value;
    double c = 1;
    for (final s in l) {
      c *= s.cuota;
    }
    final int cobro = (_importe * c).round().clamp(0, kPagoMaximo);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 12, 14, 14 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(key: const Key('hojaBoleto'), mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(
              child: Tx(l.length == 1 ? 'Simple' : 'Combinada (${l.length})', style: _t(16, weight: FontWeight.w900)),
            ),
            Text(textoCuota(c), style: _t(17, color: BetColors.amarillo, weight: FontWeight.w900)),
          ]),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.32),
            child: ListView(shrinkWrap: true, children: [
              for (final s in l)
                Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                  decoration: BoxDecoration(color: BetColors.tarjeta, borderRadius: BorderRadius.circular(4)),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Tx(s.texto, style: _t(13.5, weight: FontWeight.w700)),
                        Tx(nombreDelMercado(s.mercado), style: _t(11, color: BetColors.secundario)),
                        Text(s.partido, style: _t(11, color: BetColors.secundario)),
                      ]),
                    ),
                    Text(textoCuota(s.cuota), style: _t(14, color: BetColors.amarillo, weight: FontWeight.w800)),
                    IconButton(
                      tooltip: traducir('Quitar'),
                      icon: const Icon(Icons.close, size: 18, color: BetColors.secundario),
                      onPressed: () {
                        widget.boleto.value = [for (final x in l) if (!identical(x, s)) x];
                        if (widget.boleto.value.isEmpty) {
                          Navigator.of(context).pop();
                        } else {
                          setState(() {});
                        }
                      },
                    ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(child: Tx('Importe', style: _t(13, color: BetColors.secundario))),
            Text(fmtDinero(_importe), key: const Key('importeBoleto'), style: _t(18, weight: FontWeight.w900)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            for (final (i, x) in [10, 50, 100, 500, 1000].indexed) ...[
              if (i > 0) const SizedBox(width: 5),
              Expanded(
                child: GestureDetector(
                  key: Key('suma-$x'),
                  onTap: () => setState(() {
                    _importe = (_importe + x).clamp(0, kApuestaMaxima);
                    _error = null;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(color: BetColors.cuota, borderRadius: BorderRadius.circular(3)),
                    alignment: Alignment.center,
                    child: Text('+$x', maxLines: 1, style: _t(12.5, weight: FontWeight.w700)),
                  ),
                ),
              ),
            ],
          ]),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _importe = 0),
              child: Tx('Borrar importe', style: _t(12, color: BetColors.secundario)),
            ),
          ),
          Row(children: [
            Expanded(child: Tx('Ganancias posibles', style: _t(13, color: BetColors.secundario))),
            Text(fmtDinero(cobro), style: _t(16, color: BetColors.ganada, weight: FontWeight.w900)),
          ]),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Tx(_error!, style: _t(12.5, color: BetColors.perdida, weight: FontWeight.w600)),
          ],
          const SizedBox(height: 10),
          GestureDetector(
            key: const Key('confirmarApuesta'),
            onTap: () {
              final String? e = m.apostar(l, _importe);
              if (e != null) {
                setState(() => _error = e);
                return;
              }
              Haptics.confirma();
              sfx(Sfx.select);
              widget.boleto.value = [];
              Navigator.of(context).pop();
              widget.alApostar();
              ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Tx('Apuesta realizada.')));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: BoxDecoration(color: BetColors.amarillo, borderRadius: BorderRadius.circular(4)),
              alignment: Alignment.center,
              child: Text('${traducir('Apostar')} ${fmtDinero(_importe)}', style: _t(15, color: Colors.black, weight: FontWeight.w900)),
            ),
          ),
          const SizedBox(height: 6),
          Tx('Máximo \$$kApuestaMaxima por boleto; pago máximo \$$kPagoMaximo.',
              textAlign: TextAlign.center, style: _t(10.5, color: BetColors.secundario)),
        ]),
      ),
    );
  }
}

/// Tus boletos: los abiertos y los que ya se liquidaron.
class _MisApuestas extends StatefulWidget {
  final Manager manager;
  const _MisApuestas({required this.manager});
  @override
  State<_MisApuestas> createState() => _MisApuestasState();
}

class _MisApuestasState extends State<_MisApuestas> {
  bool _abiertas = true;

  @override
  Widget build(BuildContext context) {
    final Manager m = widget.manager;
    final List<Apuesta> l = [
      for (final a in m.apuestas)
        if ((a.estado == EstadoDeApuesta.abierta) == _abiertas) a,
    ];
    final int balance = m.totalCobrado - m.totalApostado + m.apuestasAbiertas.fold(0, (s, a) => s + a.importe);
    return ListView(
      key: const Key('misApuestas'),
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 24),
      children: [
        Wrap(runSpacing: 6, children: [
          for (final (v, texto) in [(true, 'Abiertas'), (false, 'Liquidadas')])
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                key: Key('misApuestas-$v'),
                onTap: () => setState(() => _abiertas = v),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: _abiertas == v ? BetColors.amarillo : BetColors.tarjeta,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Tx(texto, style: _t(12.5, color: _abiertas == v ? Colors.black : BetColors.texto, weight: FontWeight.w700)),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
          decoration: BoxDecoration(color: BetColors.tarjeta, borderRadius: BorderRadius.circular(4)),
          child: Row(children: [
            Expanded(child: Tx('Balance en la casa', style: _t(12.5, color: BetColors.secundario))),
            Text('${balance >= 0 ? '+' : ''}${fmtDinero(balance)}',
                style: _t(15, color: balance >= 0 ? BetColors.ganada : BetColors.perdida, weight: FontWeight.w900)),
          ]),
        ),
        const SizedBox(height: 8),
        if (l.isEmpty)
          Padding(
            padding: const EdgeInsets.all(30),
            child: Tx(_abiertas ? 'No tienes apuestas abiertas.' : 'Aún no se ha liquidado ninguna apuesta.',
                textAlign: TextAlign.center, style: _t(13, color: BetColors.secundario)),
          ),
        for (final a in l) _boleto(a),
      ],
    );
  }

  Widget _boleto(Apuesta a) {
    final (String estado, Color color) = switch (a.estado) {
      EstadoDeApuesta.abierta => ('Abierta', BetColors.amarillo),
      EstadoDeApuesta.ganada => ('Ganada', BetColors.ganada),
      EstadoDeApuesta.perdida => ('Perdida', BetColors.perdida),
      EstadoDeApuesta.nula => ('Nula', BetColors.secundario),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: BetColors.tarjeta,
        borderRadius: BorderRadius.circular(4),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Tx(a.combinada ? 'Combinada (${a.selecciones.length})' : 'Simple', style: _t(13.5, weight: FontWeight.w800)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(3)),
            child: Tx(estado, style: _t(11, color: color, weight: FontWeight.w800)),
          ),
        ]),
        const SizedBox(height: 6),
        for (final (i, s) in a.selecciones.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.only(top: 2, right: 6),
                child: Icon(
                  a.anuladas.contains(i)
                      ? Icons.remove_circle_outline
                      : a.estado == EstadoDeApuesta.abierta
                          ? Icons.schedule
                          : (_acerto(s) ? Icons.check_circle : Icons.cancel),
                  size: 15,
                  color: a.anuladas.contains(i)
                      ? BetColors.secundario
                      : a.estado == EstadoDeApuesta.abierta
                          ? BetColors.secundario
                          : (_acerto(s) ? BetColors.ganada : BetColors.perdida),
                ),
              ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(s.texto, style: _t(13, weight: FontWeight.w600)),
                  Text('${traducir(nombreDelMercado(s.mercado))} · ${s.partido}', style: _t(11, color: BetColors.secundario)),
                ]),
              ),
              Text(textoCuota(s.cuota), style: _t(13, color: BetColors.amarillo, weight: FontWeight.w700)),
            ]),
          ),
        const Divider(color: BetColors.divisor, height: 14),
        Row(children: [
          Expanded(child: Text('${traducir('Importe')}: ${fmtDinero(a.importe)}', style: _t(12, color: BetColors.secundario))),
          Flexible(
            child: Text(
                a.estado == EstadoDeApuesta.abierta
                    ? '${traducir('A cobrar')}: ${fmtDinero(a.posibleCobro)}'
                    : '${traducir('Cobrado')}: ${fmtDinero(a.cobrado)}',
                textAlign: TextAlign.right,
                style: _t(12.5, color: a.estado == EstadoDeApuesta.perdida ? BetColors.secundario : BetColors.ganada, weight: FontWeight.w800)),
          ),
        ]),
      ]),
    );
  }

  bool _acerto(Seleccion s) => widget.manager.peleaDeApuestas(s.evento, s.pelea)?.acierta(s.mercado, s.opcion) ?? false;
}
