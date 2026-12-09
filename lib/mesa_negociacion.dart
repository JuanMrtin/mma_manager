// La mesa de negociación, la pantalla. La lógica está en `negociacion.dart`;
// aquí solo se pinta y se llama a `Manager`.
//
// Traída de la mesa de Draft to Glory: cabecera tú contra la promotora con la
// ronda y los dos medidores (su humor y tu palanca), el pulso de la mesa
// arriba para saber ANTES de proponer cómo se lo van a tomar, los términos
// agrupados con cuánto te has movido de su oferta, el valor del contrato, el
// registro de rondas y el veredicto. Con los términos de un contrato de MMA.
//
// Devuelve al cerrarse `true` si se firma, `false` si no hay acuerdo y `null`
// si se sale sin decidir (la mesa queda como estaba, con su humor y rondas).
import 'package:flutter/material.dart';

import 'league.dart';
import 'main.dart' show BotonDeAnuncio;
import 'manager.dart';
import 'negociacion.dart';
import 'save_game.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/promo_skin.dart';
import 'widgets/desplazar.dart';
import 'widgets/glow_bar.dart';
import 'widgets/kit.dart';
import 'widgets/anim.dart';
import 'widgets/tx.dart';
import 'traduccion/traducir.dart';

class MesaNegociacionScreen extends StatefulWidget {
  final Manager manager;
  const MesaNegociacionScreen({super.key, required this.manager});

  @override
  State<MesaNegociacionScreen> createState() => _MesaNegociacionScreenState();
}

class _MesaNegociacionScreenState extends State<MesaNegociacionScreen> {
  late final LeagueOffer _oferta;
  late final Mesa _mesa;
  late final Palanca _palanca;
  late Contrato _pedido;
  bool _eligiendoAgente = false;
  bool _verDesglose = false;
  bool _verPalanca = false;

  Manager get m => widget.manager;
  League get _liga => _oferta.league;

  @override
  void initState() {
    super.initState();
    _oferta = m.currentLeagueOffer!;
    _mesa = m.mesaDe(_oferta);
    _palanca = m.palancaPara(_oferta);
    _pedido = _mesa.oferta.copia();
  }

  Future<void> _guardar() async {
    try {
      await SaveGame.save(m);
    } catch (_) {
      // Guardar es de cortesía aquí: la mesa sigue en memoria y se guarda
      // con la siguiente acción.
    }
  }

  final ScrollController _desliza = ScrollController();

  @override
  void dispose() {
    _desliza.dispose();
    super.dispose();
  }

  void _proponer() {
    final antes = _mesa.ronda;
    setState(() {
      m.proponerEnLaMesa(_pedido);
      _pedido = _mesa.oferta.copia();
    });
    // Lo que contestan sale arriba.
    alPrincipio(_desliza, context);
    if (_mesa.ronda == antes) return;
    if (_mesa.acuerdo) {
      sfx(Sfx.success);
      Haptics.exito();
    } else if (_mesa.seLevantan) {
      sfx(Sfx.error);
      Haptics.confirma();
    } else {
      Haptics.confirma();
    }
    _guardar();
  }

  void _otraRonda() {
    if (!mounted) return;
    setState(() {
      m.otraRondaEnLaMesa();
      _pedido = _mesa.oferta.copia();
    });
    sfx(Sfx.success);
    Haptics.exito();
    alPrincipio(_desliza, context);
    _guardar();
  }

  void _negociaElAgente(EstiloAgente estilo) {
    setState(() {
      m.negociaTuAgente(estilo);
      _pedido = _mesa.oferta.copia();
      _eligiendoAgente = false;
    });
    sfx(_mesa.acuerdo ? Sfx.success : Sfx.notify);
    alPrincipio(_desliza, context);
    _guardar();
  }

  void _cambia(void Function() f) {
    Haptics.seleccion();
    setState(f);
  }

  // ── Piezas ────────────────────────────────────────────────────────────────

  Color get _colorLiga => PromoSkin.of(_liga.acronym).ink;

  Widget _bloque({required Widget child, Color? barra, EdgeInsets padding = const EdgeInsets.all(14)}) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: AppTheme.panel(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (barra != null) Container(height: 3, color: barra),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }

  Widget _rotulo(String texto) => Padding(
        padding: const EdgeInsets.only(top: 16, bottom: 2),
        child: Row(children: [
          SlashMark(color: _colorLiga, width: 5, height: 9),
          const SizedBox(width: 7),
          Tx(texto.toUpperCase(), style: AppTheme.label(size: 10, color: AppColors.text)),
        ]),
      );

  Widget _raya() => Container(height: 1, color: AppColors.border.withValues(alpha: 0.6));

  Color get _colorHumor {
    final double t = (_mesa.humor / 100).clamp(0.0, 1.0);
    return t >= 0.5
        ? Color.lerp(AppColors.gold, AppColors.success, (t - 0.5) * 2)!
        : Color.lerp(AppColors.danger, AppColors.gold, t * 2)!;
  }

  Widget _cabecera() {
    // Sin flechas Unicode: las fuentes empaquetadas no traen el glifo y sale
    // una caja vacía (pasó en Draft to Glory). Va un icono.
    Widget medidor(String etiqueta, int valor, Color color, {IconData? icono}) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              Expanded(
                child: Tx(etiqueta, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 9)),
              ),
              if (icono != null) Icon(icono, size: 14, color: AppColors.muted),
              Tx('$valor', style: AppTheme.stat(size: 16, color: AppColors.text)),
            ]),
            const SizedBox(height: 5),
            GlowBar(value: valor / 100, color: color),
          ],
        );
    return _bloque(
      barra: _colorLiga,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx('LA PROMOTORA', style: AppTheme.label(size: 9)),
              Tx(_liga.name.toUpperCase(),
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15, color: _colorLiga)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Column(children: [
              Tx('${_mesa.ronda}/${_mesa.rondasMax}', style: AppTheme.stat(size: 26, color: AppColors.text)),
              Tx('RONDA', style: AppTheme.label(size: 8)),
            ]),
          ),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Tx('TÚ', style: AppTheme.label(size: 9)),
              Tx(m.currentFighter.name.toUpperCase(),
                  maxLines: 2, textAlign: TextAlign.right, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          for (int i = 0; i < _mesa.rondasMax; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: Container(height: 5, color: i < _mesa.ronda ? _colorLiga : AppColors.border)),
          ],
        ]),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: medidor('HUMOR DE LA PROMOTORA', _mesa.humor, _colorHumor)),
          const SizedBox(width: 16),
          Expanded(
            child: MarcaAlApoyar(child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _cambia(() => _verPalanca = !_verPalanca),
              child: medidor('TU PALANCA', _palanca.valor, AppColors.cornerBlue,
                  icono: _verPalanca ? Icons.expand_less : Icons.expand_more),
            )),
          ),
        ]),
        if (_verPalanca) ...[
          const SizedBox(height: 10),
          for (final (motivo, valor) in _palanca.motivos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(children: [
                Expanded(child: Tx(motivo, style: AppTheme.body(size: 12))),
                Tx(valor > 0 ? '+$valor' : '$valor',
                    style: AppTheme.stat(size: 13, color: valor >= 0 ? AppColors.success : AppColors.danger)),
              ]),
            ),
        ],
        if (!_mesa.puedenLevantarse) ...[
          const SizedBox(height: 10),
          Tx('Tu primer contrato: no se van a levantar, pero tampoco se moverán mucho.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ],
      ]),
    );
  }

  Widget _tarjetaPulso(Pulso p) {
    final Color color = switch (p.temperatura) {
      Temperatura.hecho => AppColors.success,
      Temperatura.bien => AppColors.cornerBlue,
      Temperatura.tenso => AppColors.gold,
      Temperatura.alFilo => AppColors.danger,
    };
    final IconData icono = switch (p.temperatura) {
      Temperatura.hecho => Icons.handshake,
      Temperatura.bien => Icons.trending_up,
      Temperatura.tenso => Icons.warning_amber_rounded,
      Temperatura.alFilo => Icons.dangerous_outlined,
    };
    final String siInsiste = switch (p.siInsiste) {
      'acuerdo' => 'Si mantienes esta petición: acuerdo en ${p.rondas} ronda${p.rondas == 1 ? '' : 's'}.',
      'levantan' => 'Si mantienes esta petición: se levantan en la ronda ${_mesa.ronda + p.rondas}.',
      _ => 'Si mantienes esta petición: se acaban las rondas y te dejan su última oferta.',
    };
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: AppTheme.panel(
        color: Color.alphaBlend(color.withValues(alpha: 0.10), AppColors.card),
        border: color.withValues(alpha: 0.55),
      ),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(width: 7, color: color),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(icono, size: 20, color: color),
                  const SizedBox(width: 8),
                  Expanded(child: Tx(p.titulo.toUpperCase(), style: AppTheme.display(size: 20, color: color))),
                  Tx('humor: ${p.humorTras}', style: AppTheme.label(size: 10, color: color)),
                ]),
                const SizedBox(height: 6),
                Tx(p.detalle, style: AppTheme.body(size: 12.5, color: AppColors.text)),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: Tx('PROBABILIDAD DE CERRAR', style: AppTheme.label(size: 8.5))),
                  Tx('${(p.probabilidad * 100).round()}%', style: AppTheme.stat(size: 16, color: color)),
                ]),
                const SizedBox(height: 4),
                GlowBar(value: p.probabilidad, color: color, height: 6),
                const SizedBox(height: 6),
                Tx(siInsiste, style: AppTheme.body(size: 11, color: AppColors.muted)),
                if (p.sobreElTecho) ...[
                  const SizedBox(height: 8),
                  Tx('Pides más por pelea de lo que esta promotora puede pagar. Ese techo no se mueve '
                      'por mucha palanca que tengas.',
                      style: AppTheme.body(size: 11.5, color: AppColors.gold)),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _desglose() {
    final partes = desgloseDelExceso(_mesa, _pedido);
    if (partes.isEmpty) return const SizedBox.shrink();
    final double total = partes.fold(0.0, (a, e) => a + e.$2);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: _bloque(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          MarcaAlApoyar(child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _cambia(() => _verDesglose = !_verDesglose),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                const Icon(Icons.bolt, size: 16, color: AppColors.danger),
                const SizedBox(width: 6),
                Expanded(child: Tx('¿QUÉ TENSA LA MESA?', style: AppTheme.label(size: 10, color: AppColors.text))),
                Icon(_verDesglose ? Icons.expand_less : Icons.expand_more, size: 18, color: AppColors.muted),
              ]),
            ),
          )),
          if (_verDesglose)
            for (final (nombre, peso) in partes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  SizedBox(width: 150, child: Tx(nombre, style: AppTheme.body(size: 11.5))),
                  Expanded(child: GlowBar(value: total <= 0 ? 0 : peso / total, color: AppColors.danger, height: 6)),
                ]),
              ),
        ]),
      ),
    );
  }

  /// Cuánto te has movido de su oferta: verde si te favorece, oro si cedes.
  Widget _delta(num suya, num tuya, {bool masEsMejor = true, String unidad = ''}) {
    if (suya == tuya) return Tx('= SU OFERTA', style: AppTheme.label(size: 8));
    final bool sube = tuya > suya;
    final Color c = (masEsMejor == sube) ? AppColors.success : AppColors.gold;
    final String txt = unidad.isNotEmpty || suya == 0
        ? '${sube ? '+' : '-'}${(tuya - suya).abs().round()}$unidad'
        : '${sube ? '+' : '-'}${((tuya - suya).abs() / suya * 100).round()}%';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      color: c.withValues(alpha: 0.16),
      child: Tx(txt, style: AppTheme.label(size: 9, color: c)),
    );
  }

  Widget _paso(IconData icono, Color color, VoidCallback? onTap) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Material(
        color: AppColors.surface,
        shape: CorteBorder(cut: AppCut.small, side: BorderSide(color: color.withValues(alpha: 0.5))),
        clipBehavior: Clip.antiAlias,
        child: MarcaAlApoyar(forma: const CorteBorder(cut: AppCut.small), activo: onTap != null, child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          highlightColor: AppColors.cardHigh,
          child: Icon(icono, size: 18, color: onTap == null ? AppColors.faint : color),
        )),
      ),
    );
  }

  /// Un término: lo que dice, lo que ofrece la promotora y tu petición entre
  /// los dos botones.
  Widget _fila(
    String etiqueta,
    String suya,
    String tuya,
    VoidCallback? menos,
    VoidCallback? mas, {
    Widget? delta,
    String? nota,
    Color? colorNota,
    bool grande = false,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: grande ? 10 : 8),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(etiqueta, style: AppTheme.body(size: grande ? 13 : 12, color: AppColors.text, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Tx('Promotora: $suya', style: AppTheme.body(size: 11, color: AppColors.muted)),
            if (nota != null) ...[
              const SizedBox(height: 2),
              Tx(nota, style: AppTheme.body(size: 10.5, color: colorNota ?? AppColors.silver)),
            ],
          ]),
        ),
        const SizedBox(width: 6),
        _paso(Icons.remove, AppColors.danger, menos),
        SizedBox(
          width: grande ? 96 : 78,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Tx(tuya, textAlign: TextAlign.center, style: AppTheme.stat(size: grande ? 22 : 16, color: AppColors.text)),
            ),
            if (delta != null) ...[const SizedBox(height: 3), delta],
          ]),
        ),
        _paso(Icons.add, AppColors.success, mas),
      ]),
    );
  }

  int _pasoDinero(int v, {int minimo = 50}) => redondearDinero(v * 0.05).clamp(minimo, 1 << 30).toInt();

  static const _nombresMarcas = ['Solo las suyas', 'Con límites', 'Libres'];
  static const _cortosMarcas = ['SUYAS', 'LÍMITES', 'LIBRES'];

  Widget _terminos() {
    final o = _mesa.oferta;
    final p = _pedido;
    final bool enCasa = _liga.region == 'España' || _liga.region == 'Latam/EE.UU.';
    final int entradas = m.entradasQueVendes;
    return _bloque(
      barra: _colorLiga,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTheme.sectionHeader('La mesa'),
        if (m.currentAgent.feePercentage > 0)
          Tx('${m.currentAgent.name} se queda el ${m.currentAgent.feePercentage}% de la bolsa y de la prima.',
              style: AppTheme.body(size: 11, color: AppColors.muted)),
        _rotulo('Dinero'),
        _fila(
          'Bolsa por pelear',
          fmtDinero(o.bolsa),
          fmtDinero(p.bolsa),
          p.bolsa <= 50 ? null : () => _cambia(() => p.bolsa = (p.bolsa - _pasoDinero(p.bolsa)).clamp(50, 1 << 30)),
          () => _cambia(() => p.bolsa += _pasoDinero(p.bolsa)),
          delta: _delta(o.bolsa, p.bolsa),
          nota: 'La cobras ganes o pierdas.',
          grande: true,
        ),
        _raya(),
        _fila(
          'Bonus por ganar',
          fmtDinero(o.bonus),
          fmtDinero(p.bonus),
          p.bonus <= 0 ? null : () => _cambia(() => p.bonus = (p.bonus - _pasoDinero(p.bonus)).clamp(0, 1 << 30)),
          () => _cambia(() => p.bonus += _pasoDinero(p.bonus)),
          delta: _delta(o.bonus, p.bonus),
          nota: 'Solo si ganas. A ellos les cuesta la mitad que la bolsa: no siempre ganas.',
        ),
        if (_mesa.puedenLevantarse) ...[
          _raya(),
          _fila(
            'Prima de firma',
            fmtDinero(o.prima),
            fmtDinero(p.prima),
            p.prima <= 0 ? null : () => _cambia(() => p.prima = (p.prima - _pasoDinero(o.total, minimo: 100)).clamp(0, 1 << 30)),
            () => _cambia(() => p.prima += _pasoDinero(o.total, minimo: 100)),
            delta: _delta(o.prima, p.prima),
            nota: 'Un pago al firmar. Se la dan a quien tiene a otras promotoras detrás.',
          ),
        ],
        _raya(),
        _fila(
          'Subida por victoria',
          '+${o.escalada}%',
          '+${p.escalada}%',
          p.escalada <= 0 ? null : () => _cambia(() => p.escalada--),
          p.escalada >= 25 ? null : () => _cambia(() => p.escalada++),
          delta: _delta(o.escalada, p.escalada, unidad: ' pts'),
          nota: 'Bolsa y bonus suben tras cada victoria del contrato.',
        ),
        _rotulo('Peleas'),
        _fila(
          'Peleas del contrato',
          '${o.peleas}',
          '${p.peleas}',
          p.peleas <= 1 ? null : () => _cambia(() => p.peleas--),
          p.peleas >= 8 ? null : () => _cambia(() => p.peleas++),
          delta: o.peleas == p.peleas
              ? null
              : Tx(p.peleas < o.peleas ? 'ANTES LIBRE' : 'MÁS SEGURO', style: AppTheme.label(size: 8, color: AppColors.cornerBlue)),
          nota: 'Menos peleas: llegas antes a ser libre. Más: más seguridad, y ellos te atan.',
        ),
        if (o.taquilla >= 0 || o.ppv >= 0 || o.patrocinio < 0) _rotulo('Ingresos aparte'),
        if (o.taquilla >= 0)
          _fila(
            'Parte de la taquilla',
            '${o.taquilla}%',
            '${p.taquilla}%',
            p.taquilla <= 0 ? null : () => _cambia(() => p.taquilla--),
            p.taquilla >= 20 ? null : () => _cambia(() => p.taquilla++),
            delta: _delta(o.taquilla, p.taquilla, unidad: ' pts'),
            nota: 'De las entradas que vendes tú: unas $entradas a ${fmtDinero(Manager.precioDeEntrada(_liga))}.',
          ),
        if (o.ppv >= 0) ...[
          if (o.taquilla >= 0) _raya(),
          _fila(
            'Puntos de PPV',
            '${o.ppv}',
            '${p.ppv}',
            p.ppv <= 0 ? null : () => _cambia(() => p.ppv--),
            p.ppv >= 3 ? null : () => _cambia(() => p.ppv++),
            delta: _delta(o.ppv, p.ppv, unidad: ''),
            nota: 'Solo se cobra PPV si encabezas: campeón o pelea por el título.',
          ),
        ],
        if (o.patrocinio < 0)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Tx(
                'Marca oficial: en la jaula solo va la suya, y paga '
                '${fmtDinero(pagoMarcaOficial(m.peleasEnLaUfa + 1, campeon: m.currentFighter.rank == 0))} por pelea '
                'según las que llevas en la UFA (42.000 al campeón). No se negocia.',
                style: AppTheme.body(size: 11.5, color: AppColors.silver)),
          ),
        _rotulo('Cláusulas'),
        if (o.campeon >= 0) ...[
          _fila(
            'Cláusula de campeón',
            o.campeon == 1 ? 'Con ella' : 'Sin ella',
            p.campeon == 1 ? 'CON' : 'SIN',
            p.campeon == 0 ? null : () => _cambia(() => p.campeon = 0),
            p.campeon == 1 ? null : () => _cambia(() => p.campeon = 1),
            nota: 'Si acabas el contrato con el cinturón, se alarga una pelea más. Quitarla solo se lo dan a una estrella.',
          ),
          _raya(),
        ],
        _fila(
          'Negociación exclusiva',
          '${o.exclusividad} días',
          '${p.exclusividad} d',
          p.exclusividad <= 0 ? null : () => _cambia(() => p.exclusividad = (p.exclusividad - 15).clamp(0, 120)),
          p.exclusividad >= 120 ? null : () => _cambia(() => p.exclusividad += 15),
          delta: _delta(o.exclusividad, p.exclusividad, masEsMejor: false, unidad: ' d'),
          nota: 'Al acabar, días en los que solo puedes hablar con ellos.',
        ),
        _rotulo('Lo que paga la promotora'),
        _fila(
          'Viaje de tu esquina',
          o.esquina == 0 ? 'Nadie' : '${o.esquina} de 2',
          '${p.esquina}',
          p.esquina <= 0 ? null : () => _cambia(() => p.esquina--),
          p.esquina >= 3 ? null : () => _cambia(() => p.esquina++),
          delta: _delta(o.esquina, p.esquina, unidad: ''),
          nota: enCasa
              ? 'Vuelo y hotel cuando peleas fuera. Esta liga pelea casi siempre en casa.'
              : 'Vuelo y hotel de los dos de tu esquina cuando peleas fuera: ${fmtDinero(Manager.costeDeViaje(_liga))} cada uno si no.',
        ),
        _raya(),
        _fila(
          'Pruebas médicas',
          o.pruebas ? 'Las pagan' : 'Las pagas tú',
          p.pruebas ? 'ELLOS' : 'TÚ',
          !p.pruebas ? null : () => _cambia(() => p.pruebas = false),
          p.pruebas ? null : () => _cambia(() => p.pruebas = true),
          nota: 'Analíticas, electro, ojos y resonancia: ${fmtDinero(Manager.costePruebasMedicas(_liga))} por pelea.',
        ),
        _raya(),
        _fila(
          'Seguro de lesiones',
          o.seguro ? 'Con seguro' : 'Sin seguro',
          p.seguro ? 'SÍ' : 'NO',
          !p.seguro ? null : () => _cambia(() => p.seguro = false),
          p.seguro ? null : () => _cambia(() => p.seguro = true),
          nota: 'El fisio y el médico de lo que te haces entrenando: sin seguro, unos '
              '${fmtDinero(m.costeDiaDeLesion)} por día de baja.',
        ),
        if (o.patrocinio >= 0) ...[
          _raya(),
          _fila(
            'Tus marcas en la jaula',
            _nombresMarcas[o.patrocinio.clamp(0, 2)],
            _cortosMarcas[p.patrocinio.clamp(0, 2)],
            p.patrocinio <= 0 ? null : () => _cambia(() => p.patrocinio--),
            p.patrocinio >= 2 ? null : () => _cambia(() => p.patrocinio++),
            nota: 'Si no pueden salir en la jaula, tus patrocinios pagan menos (un 80% con solo las suyas).',
          ),
        ],
      ]),
    );
  }

  Widget _dato(String etiqueta, String valor, {Color? color}) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Tx(etiqueta, style: AppTheme.label(size: 8.5)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Tx(valor, style: AppTheme.stat(size: 16, color: color ?? AppColors.text)),
          ),
        ],
      );

  int _valor(Contrato c) => c.valorEstimado(
        pGanar: 0.5,
        extraPorPelea: m.extraPorPelea(c, _liga),
        gastosPorPelea: m.gastosPorPelea(c, _liga),
      );

  Widget _resumen() {
    final int tuya = _valor(_pedido);
    final int suya = _valor(_mesa.oferta);
    return _bloque(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTheme.sectionHeader('Valor del contrato'),
        Row(children: [
          Expanded(child: _dato('TU PETICIÓN', fmtDinero(tuya))),
          Expanded(child: _dato('SU OFERTA', fmtDinero(suya))),
          _delta(suya, tuya),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: _dato('SI GANAS', '${fmtDinero(_pedido.total)}/pelea', color: AppColors.gold)),
          Expanded(child: _dato('SI PIERDES', '${fmtDinero(_pedido.bolsa)}/pelea')),
        ]),
        const SizedBox(height: 8),
        Tx('Ganando una de cada dos, con la taquilla, la marca y los gastos que pagas tú. Sin la comisión del agente.',
            style: AppTheme.body(size: 10.5, color: AppColors.muted)),
      ]),
    );
  }

  Widget _registro() {
    return _bloque(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppTheme.sectionHeader('Registro de rondas'),
        for (int i = 0; i < _mesa.registro.length; i++)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(children: [
                Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: SlashMark(color: _colorLiga, width: 6, height: 9),
                ),
                if (i < _mesa.registro.length - 1) Expanded(child: Container(width: 1.5, color: AppColors.border)),
              ]),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: i < _mesa.registro.length - 1 ? 12 : 0),
                  child: Tx(_mesa.registro[i], style: AppTheme.body(size: 12)),
                ),
              ),
            ]),
          ),
      ]),
    );
  }

  Widget _celda(String etiqueta, String valor, {Color? color}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: AppTheme.panel(color: AppColors.surface, cut: AppCut.small),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Tx(etiqueta, style: AppTheme.label(size: 8.5)),
          const SizedBox(height: 3),
          Tx(valor, style: AppTheme.stat(size: 15, color: color ?? AppColors.text)),
        ]),
      );

  Widget _resultado() {
    final Color color = _mesa.acuerdo ? AppColors.success : (_mesa.ultimaOferta ? AppColors.gold : AppColors.danger);
    final String titulo = _mesa.acuerdo ? 'Acuerdo' : (_mesa.ultimaOferta ? 'Última oferta' : 'Sin acuerdo');
    final o = _mesa.oferta;
    return _bloque(
      barra: color,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(_mesa.acuerdo ? Icons.handshake : (_mesa.ultimaOferta ? Icons.gavel : Icons.meeting_room), size: 24, color: color),
          const SizedBox(width: 10),
          Flexible(child: Tx(titulo.toUpperCase(), style: AppTheme.display(size: 24, color: color))),
        ]),
        if (!_mesa.seLevantan) ...[
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _celda('PELEAS', '${o.peleas}'),
            _celda('BOLSA', fmtDinero(o.bolsa)),
            _celda('BONUS', fmtDinero(o.bonus), color: AppColors.gold),
            if (o.prima > 0) _celda('PRIMA', fmtDinero(o.prima)),
            if (o.escalada > 0) _celda('SUBIDA', '+${o.escalada}%'),
            if (o.taquilla > 0) _celda('TAQUILLA', '${o.taquilla}%'),
            if (o.ppv > 0) _celda('PPV', '${o.ppv} pts'),
            if (o.campeon == 1) _celda('CL. CAMPEÓN', 'SÍ'),
            if (o.exclusividad > 0) _celda('EXCLUSIVA', '${o.exclusividad} d'),
            if (o.esquina > 0) _celda('ESQUINA', '${o.esquina} pagados'),
            if (o.pruebas) _celda('PRUEBAS', 'ELLOS'),
            if (o.seguro) _celda('SEGURO', 'SÍ'),
          ]),
        ],
        const SizedBox(height: 16),
        if (m.puedesOtraRondaEnLaMesa) ...[
          BotonDeAnuncio(
            key: const Key('otraRonda'),
            titulo: 'Una ronda más',
            descripcion: _mesa.seLevantan
                ? 'Tu agente les convence para volver a sentarse: una ronda más, con poca paciencia. Una vez por contrato.'
                : 'Tu agente consigue un último café con la promotora: la mesa se reabre una ronda. Una vez por contrato.',
            premio: '+1 ronda',
            alCobrar: _otraRonda,
          ),
          const SizedBox(height: 4),
        ],
        if (_mesa.seLevantan) ...[
          Tx('La oferta se retira. Esta promotora no volverá a llamar en una buena temporada.',
              style: AppTheme.body(size: 12, color: AppColors.muted)),
          const SizedBox(height: 12),
          CtaButton(label: 'Volver', height: 48, onPressed: () => Navigator.of(context).pop(false)),
        ] else ...[
          if (_mesa.ultimaOferta)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Tx(
                  _mesa.puedenLevantarse
                      ? 'Se acabaron las rondas, pero la oferta sigue en pie: la firmas tal cual o lo dejas.'
                      : 'Se acabaron las rondas: es tu primer contrato y esta es su oferta.',
                  style: AppTheme.body(size: 12, color: AppColors.muted)),
            ),
          CtaButton(label: 'Firmar', height: 50, color: color, onColor: AppColors.bg, onPressed: () => Navigator.of(context).pop(true)),
          if (_mesa.puedenLevantarse) ...[
            const SizedBox(height: 8),
            GhostButton(label: 'Dejarlo, no firmo', onPressed: () => Navigator.of(context).pop(false)),
          ],
        ],
      ]),
    );
  }

  Widget _agente() {
    final String nombre = m.currentAgent.name;
    Widget estilo(IconData icono, String titulo, String texto, EstiloAgente e) => FilaLinea(
          titulo: titulo,
          detalle: texto,
          icono: icono,
          onTap: () => _negociaElAgente(e),
        );
    return _bloque(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppTheme.sectionHeader('¿Qué le pides a $nombre?'),
        const SizedBox(height: 4),
        estilo(Icons.payments, 'Dinero', 'Bolsa, bonus y prima al máximo que crea que dan.', EstiloAgente.dinero),
        estilo(Icons.shield_outlined, 'Seguridad', 'Más peleas, más parte fija y que paguen los gastos.', EstiloAgente.seguridad),
        estilo(Icons.lock_open, 'Libertad', 'Menos peleas y sin ataduras al acabar.', EstiloAgente.libertad),
        estilo(Icons.local_fire_department, 'Al límite', 'Aprieta en todo: más riesgo de que se levanten.', EstiloAgente.alLimite),
        const SizedBox(height: 4),
        Tx(
            m.currentAgent.tier == 'elite' || m.currentAgent.tier == 'internacional'
                ? 'Un agente de este nivel sabe hasta dónde llega la promotora y no rompe la mesa.'
                : 'Un agente de su nivel afina menos: puede pedir de más y tensar la mesa.',
            style: AppTheme.body(size: 11, color: AppColors.muted)),
        const SizedBox(height: 8),
        GhostButton(label: 'Negocio yo', height: 42, onPressed: () => _cambia(() => _eligiendoAgente = false)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool abierta = !_mesa.cerrada;
    final bool hayAgente = m.currentAgent.tier != 'libre';
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(child: PistaDeMas(child: ListView(
          controller: _desliza,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(children: [
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.arrow_back, color: AppColors.text),
                tooltip: traducir('Volver sin decidir'),
              ),
              const SizedBox(width: 4),
              Expanded(child: AppTheme.screenHeader('Mesa de negociación', subtitle: _liga.name)),
            ]),
            _cabecera(),
            if (abierta) ...[
              const SizedBox(height: 12),
              _tarjetaPulso(pulsoDe(_mesa, _pedido)),
              _desglose(),
            ],
            if (_mesa.registro.isNotEmpty) ...[
              const SizedBox(height: 12),
              _registro(),
            ],
            const SizedBox(height: 12),
            if (!abierta)
              _resultado()
            else if (_eligiendoAgente)
              _agente()
            else ...[
              _terminos(),
              const SizedBox(height: 10),
              _resumen(),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: GhostButton(
                    label: 'Pedir el máximo',
                    height: 42,
                    onPressed: () => _cambia(() => _pedido = maximoRazonable(_mesa)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: GhostButton(
                    label: 'Igualar su oferta',
                    height: 42,
                    onPressed: () => _cambia(() => _pedido = _mesa.oferta.copia()),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              GhostButton(
                label: 'Firmar su oferta tal cual',
                height: 44,
                onPressed: () => Navigator.of(context).pop(true),
              ),
              if (hayAgente) ...[
                const SizedBox(height: 8),
                GhostButton(
                  label: 'Que negocie mi agente',
                  icon: Icons.support_agent,
                  height: 44,
                  onPressed: () => _cambia(() => _eligiendoAgente = true),
                ),
              ],
              if (_mesa.puedenLevantarse) ...[
                const SizedBox(height: 8),
                GhostButton(
                  label: 'Levantarme de la mesa',
                  icon: Icons.meeting_room,
                  height: 44,
                  color: AppColors.danger,
                  onPressed: () => Navigator.of(context).pop(false),
                ),
              ],
            ],
          ],
        ))),
          if (abierta && !_eligiendoAgente) _barraDeProponer(pulsoDe(_mesa, _pedido)),
        ]),
      ),
    );
  }

  /// Lo que pides ahora mismo, de un vistazo, y proponerlo.
  Widget _barraDeProponer(Pulso p) {
    final Color color = switch (p.temperatura) {
      Temperatura.hecho => AppColors.success,
      Temperatura.bien => AppColors.cornerBlue,
      Temperatura.tenso => AppColors.gold,
      Temperatura.alFilo => AppColors.danger,
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 9, 16, 10),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(Icons.handshake, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(child: GlowBar(value: p.probabilidad, color: color, height: 7)),
          const SizedBox(width: 10),
          Tx('${(p.probabilidad * 100).round()}%', style: AppTheme.stat(size: 16, color: color)),
        ]),
        const SizedBox(height: 8),
        CtaButton(label: 'Proponer', icon: Icons.send, height: 52, onPressed: _proponer),
      ]),
    );
  }
}
