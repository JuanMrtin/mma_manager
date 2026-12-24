// El pesaje oficial: eliges cómo dar el peso viendo en la báscula a dónde te
// lleva cada método, subes y la báscula decide. La mecánica entera está en
// Manager (`planDeCorte`, `attemptWeightCut` y lo que quede por decidir); aquí
// solo se enseña.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'main.dart' show BotonDeAnuncio;
import 'manager.dart';
import 'peso.dart';
import 'reglas.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'tutorial.dart';
import 'widgets/anim.dart';
import 'widgets/kit.dart';
import 'widgets/tutorial_ui.dart';
import 'widgets/tx.dart';
import 'vivir_del_deporte.dart';

class PesajeScreen extends StatefulWidget {
  final Manager manager;

  /// Hace algo en el juego (pesarse, volver a la sauna, decidir) repintando lo
  /// de debajo, y devuelve lo que ha pasado.
  final String Function(String Function() accion) hacer;

  /// Ya pesado: se abre en el resultado, sin repetir la báscula.
  final bool soloResultado;

  const PesajeScreen({super.key, required this.manager, required this.hacer, this.soloResultado = false});

  @override
  State<PesajeScreen> createState() => _PesajeScreenState();
}

enum _Fase { elegir, pesando, resultado }

class _PesajeScreenState extends State<PesajeScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _bascula =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late _Fase _fase = widget.soloResultado ? _Fase.resultado : _Fase.elegir;
  late int _metodo = _metodos.first;
  String _texto = '';

  // Lo que hace falta para pintar, aunque el pesaje acabe sin pelea.
  late final double _antes = widget.soloResultado ? (m.pesaje?.antes ?? m.pesoNatural) : m.pesoNatural;
  late final PlanDePesaje _plan0 = m.planDeCorte(0);
  late final String _rival = m.scheduledFight?.opponent.name ?? 'Tu rival';
  double? _marca;
  bool _dentro = false;
  int _ultimoTic = -1;

  Manager get m => widget.manager;

  double get _tope => _plan0.limite + _plan0.tolerancia;

  bool get _enElPeso => _antes <= _tope;

  /// Con el pesaje por hidratación, pasado el margen no hay agua que sacar.
  bool get _sinCorte => m.pesajePorHidratacion && _antes > _tope + kMargenDeHidratacion;

  List<int> get _metodos => _enElPeso ? const [0] : (_sinCorte ? const [2] : const [0, 1, 2]);

  @override
  void initState() {
    super.initState();
    // Antes de pesarse: luego ya no son los mismos.
    _antes;
    _plan0;
    _rival;
    if (widget.soloResultado) {
      _texto = m.pesaje?.texto ?? '';
      _marca = m.pesaje?.bascula;
      _dentro = m.pesaje?.diste ?? false;
    }
    _bascula
      ..addListener(_tic)
      ..addStatusListener((s) {
        if (s == AnimationStatus.completed) _revelar();
      });
  }

  @override
  void dispose() {
    _bascula.dispose();
    super.dispose();
  }

  void _tic() {
    // Un golpecito cada poco mientras la báscula se decide.
    final int n = (_bascula.value * 14).floor();
    if (n == _ultimoTic || _bascula.value > 0.9) return;
    _ultimoTic = n;
    sfx(Sfx.tick);
    Haptics.seleccion();
  }

  void _subir(String Function() accion) {
    final String texto = widget.hacer(accion);
    final Pesaje? p = m.pesaje;
    _texto = texto;
    _marca = p?.bascula ?? m.ultimaBascula;
    _dentro = p?.diste ?? (_marca != null && _marca! <= _tope);
    if (_marca == null || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _revelar();
      return;
    }
    setState(() => _fase = _Fase.pesando);
    _ultimoTic = -1;
    _bascula.forward(from: 0);
  }

  /// Aceptar la multa o decidir sobre el rival: no hay que volver a la báscula.
  void _decidir(String Function() accion) {
    final String texto = widget.hacer(accion);
    setState(() => _texto = texto);
  }

  void _revelar() {
    if (!mounted) return;
    setState(() => _fase = _Fase.resultado);
    sfx(Sfx.impact);
    sfx(_dentro ? Sfx.crowd : Sfx.boo);
    _dentro ? Haptics.exito() : Haptics.hito();
  }

  void _saltar() {
    if (_fase == _Fase.pesando) _bascula.value = 1;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _fase != _Fase.pesando,
      onPopInvokedWithResult: (hecho, _) {
        if (!hecho) _saltar();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: FondoMarca(
          noche: true,
          piel: AppTheme.skin.primary,
          foco: const Alignment(0, -0.45),
          child: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _fase == _Fase.pesando ? _saltar : null,
              child: LayoutBuilder(
                builder: (context, caja) => Column(children: [
                  _cabecera(),
                  Expanded(child: _escena()),
                  if (_fase != _Fase.pesando)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: caja.maxHeight * 0.6),
                      child: _fase == _Fase.elegir ? _panelDeElegir() : _panelDelResultado(),
                    ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _cabecera() => SizedBox(
        height: 48,
        child: Row(children: [
          if (_fase == _Fase.elegir)
            IconButton(
              tooltip: traducir('Volver'),
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.silver, size: 20),
            )
          else
            const SizedBox(width: 48),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Tx('PESAJE OFICIAL', maxLines: 1, style: AppTheme.display(size: 22, spacing: 0.8)),
            ),
          ),
          const SizedBox(width: 48),
        ]),
      );

  // ── La báscula ───────────────────────────────────────────────────────────

  Widget _escena() {
    final PlanDePesaje plan = _fase == _Fase.elegir ? m.planDeCorte(_metodo) : _plan0;
    final double limite = _plan0.limite;
    final String pie = '${traducir('LÍMITE')} ${_numero(limite)}';
    return LayoutBuilder(builder: (context, caja) {
      const double altoRegla = 58;
      final double lado =
          math.min(math.min(caja.maxWidth * 0.70, 380), math.max(130, caja.maxHeight - altoRegla - 24));
      final Widget disco = switch (_fase) {
        _Fase.elegir => _Disco(lado: lado, etiqueta: 'PESAS HOY', numero: _antes, color: AppColors.text, pie: pie),
        _Fase.pesando => AnimatedBuilder(
            animation: _bascula,
            builder: (_, _) => _Disco(
                lado: lado, etiqueta: 'EN LA BÁSCULA', numero: _lectura(_bascula.value), color: AppColors.gold, pie: pie),
          ),
        _Fase.resultado => _Disco(
            lado: lado,
            etiqueta: 'EN LA BÁSCULA',
            numero: _marca,
            color: _marca != null && _dentro ? AppColors.success : AppColors.danger,
            pie: pie,
            sellado: true),
      };
      final bool bien = _fase == _Fase.resultado ? _dentro : (_enElPeso || _metodo != 2);
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 2, 18, 6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              width: double.infinity,
              height: lado + 6,
              child: Stack(alignment: Alignment.center, clipBehavior: Clip.none, children: [
                disco,
                if (_fase == _Fase.resultado)
                  Positioned(
                    bottom: 2,
                    child: Transform.rotate(
                      angle: -0.07,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: caja.maxWidth - 40),
                        child: CintaMarca(
                          key: const Key('selloDelPesaje'),
                          _sello,
                          size: lado < 190 ? 18 : 24,
                          color: _dentro ? AppColors.success : AppColors.danger,
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: altoRegla,
              width: double.infinity,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: _fase == _Fase.elegir ? plan.bascula : (_marca ?? _antes)),
                duration: AppMotion.of(context, AppMotion.slow),
                curve: AppMotion.enter,
                builder: (_, v, _) => AnimatedBuilder(
                  animation: _bascula,
                  builder: (_, _) => CustomPaint(
                    painter: _Regla(
                      limite: limite,
                      tope: _tope,
                      antes: _antes,
                      marca: _fase == _Fase.pesando ? _lectura(_bascula.value) : v,
                      color: _fase == _Fase.pesando ? AppColors.gold : (bien ? AppColors.success : AppColors.danger),
                      escala: MediaQuery.textScalerOf(context),
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
      );
    });
  }

  String get _sello {
    if (_marca == null) return 'AL HOSPITAL';
    return _dentro ? 'DAS EL PESO' : 'FUERA DEL PESO';
  }

  static String _numero(double v) => v.toStringAsFixed(1).replaceAll('.', ',');

  /// Lo que marca la báscula en cada momento: se pasa, se queda corta y se
  /// asienta.
  double _lectura(double t) {
    final double fin = _marca ?? _antes;
    if (t >= 1) return fin;
    if (t < 0.34) return fin * 0.82 + (fin * 0.18 + 0.9) * Curves.easeOut.transform(t / 0.34);
    final double q = (t - 0.34) / 0.66;
    return fin + 0.9 * (1 - q) * (1 - q) * math.cos(q * math.pi * 7);
  }

  // ── Elegir ───────────────────────────────────────────────────────────────

  Widget _panelDeElegir() {
    final PlanDePesaje plan = m.planDeCorte(_metodo);
    return TutorialAncla(
      AnclaTutorial.metodoDePeso,
      child: _Panel(
        fijo: _metodos.length < 2
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    for (final int i in _metodos) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: _Metodo(
                          key: Key('metodo-$i'),
                          icono: const [Icons.water_drop, Icons.hot_tub, Icons.money_off][i],
                          nombre: const ['Carga de agua', 'Sauna y baños', 'No cortar'][i],
                          prob: i == 2 ? null : m.planDeCorte(i).prob,
                          color: const [AppColors.cornerBlue, AppColors.warning, AppColors.danger][i],
                          elegido: _metodo == i,
                          onTap: () {
                            Haptics.seleccion();
                            setState(() => _metodo = i);
                          },
                        ),
                      ),
                    ],
                  ]),
                ),
              ),
        pie: CtaButton(
          key: const Key('subirALaBascula'),
          label: 'Subir a la báscula',
          icon: Icons.monitor_weight,
          sonido: Sfx.whoosh,
          height: 54,
          onPressed: () => _subir(() => m.attemptWeightCut(_metodo)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx(_situacion(), style: AppTheme.body(size: 12.5, height: 1.4)),
          if (!_enElPeso) ...[
            const SizedBox(height: 8),
            Tx(_comoEs(), style: AppTheme.body(size: 13, color: AppColors.text, height: 1.4)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, runSpacing: 6, children: _costes(plan)),
          ],
          const SizedBox(height: 12),
          _EnLaJaula(tu: plan.jaula, el: plan.rivalJaula, rival: _rival, tam: plan.tam),
        ]),
      ),
    );
  }

  /// El límite y el agua que te toca sacar.
  String _situacion() {
    final PlanDePesaje p = _plan0;
    final bool pactado = (m.scheduledFight?.kilosPactados ?? 0) > 0;
    final String categoria = nombrePeso(m.pesoDeLaPelea).toLowerCase();
    return [
      pactado
          ? 'La pelea es a peso pactado: ${kg(p.limite)}, con medio kilo de margen.'
          : (p.titulo
              ? 'El límite de $categoria es ${kg(p.limite)}, sin margen: es por el título.'
              : 'El límite de $categoria es ${kg(p.limite)}, con medio kilo de margen.'),
      if (_enElPeso)
        'Ya estás en el peso.'
      else if (!_sinCorte) ...[
        'Te toca sacar ${kg(p.aSacar)} de agua estos días, un ${pct1(p.pct)}.',
        switch (p.grado) {
          Corte.ninguno || Corte.normal => 'Lo normal en el MMA.',
          Corte.duro => 'Duro: lo notarás en la pelea y puedes quedarte corto.',
          Corte.peligroso => 'Peligroso: hay quien acaba en el hospital.',
          Corte.imposible => 'Casi imposible: lo más probable es fallar o acabar en el hospital.',
        },
      ],
    ].join('\n');
  }

  String _comoEs() {
    if (_sinCorte) return 'Aquí se pesa por hidratación: no se puede sacar agua y te pesas como estás.';
    return const [
      'Una semana bebiendo mucho y quitando la sal; el último día, casi nada.',
      'A lo bruto, sudando el último día: sacas más, pero te rehidratas peor.',
      'Te pesas como estás: no das el peso y tu rival puede negarse a pelear.',
    ][_metodo];
  }

  /// Lo que cuesta el método, con las cifras de este pesaje.
  List<Widget> _costes(PlanDePesaje p) {
    if (_metodo == 2) {
      return [
        TagChip('${kg(_antes - p.limite)} por encima', color: AppColors.danger, icono: Icons.monitor_weight),
        const TagChip('Multa del 30% de tu bolsa', color: AppColors.danger, icono: Icons.money_off),
        if (p.titulo)
          TagChip(m.currentFighter.rank == 0 ? 'Pierdes el cinturón' : 'No puedes ganar el cinturón',
              color: AppColors.danger, icono: Icons.emoji_events),
      ];
    }
    return [
      if (p.cardio + p.barbilla + p.potencia == 0)
        const TagChip('Llegas entero', color: AppColors.success, icono: Icons.favorite),
      if (p.cardio > 0) _baja('Cardio', p.cardio),
      if (p.barbilla > 0) _baja('Barbilla', p.barbilla),
      if (p.potencia > 0) _baja('Potencia', p.potencia),
      if (p.hospital > 0)
        TagChip('${traducir('Riesgo de hospital')} ${p.hospital}%', color: AppColors.danger, icono: Icons.local_hospital),
    ];
  }

  static Widget _baja(String que, int cuanto) => TagChip('${traducir(que)} −$cuanto', color: AppColors.warning);

  // ── El resultado ─────────────────────────────────────────────────────────

  Widget _panelDelResultado() {
    final Pesaje? p = m.pesaje;
    final DecisionDePeso pendiente = p?.pendiente ?? DecisionDePeso.ninguna;
    return _Panel(
      key: const Key('resultadoDelPesaje'),
      pie: switch (pendiente) {
        DecisionDePeso.reintentar => _dosBotones(
            GhostButton(
                label: m.isProfessional || m.viveDeOtroDeporte ? 'Aceptar la multa' : 'Quedarme fuera',
                height: 54,
                onPressed: () => _decidir(m.aceptarMulta)),
            CtaButton(
                label: 'Volver a la sauna',
                icon: Icons.hot_tub,
                height: 54,
                sonido: Sfx.whoosh,
                onPressed: () => _subir(m.reintentarPeso)),
          ),
        DecisionDePeso.rivalFuera => _dosBotones(
            GhostButton(label: 'No pelear', height: 54, onPressed: () => _decidir(() => m.decidirRivalFuera(false))),
            CtaButton(label: 'Pelear igualmente', height: 54, onPressed: () => _decidir(() => m.decidirRivalFuera(true))),
          ),
        _ => CtaButton(
            key: const Key('pesajeEntendido'),
            label: 'Entendido',
            height: 54,
            onPressed: () => Navigator.of(context).pop(),
          ),
      },
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (p != null && p.diste) ...[
          _filaDelRival(p),
          const SizedBox(height: 10),
        ],
        _lineas(_texto),
        if (m.puedesRehidratarte) ...[
          const SizedBox(height: 12),
          BotonDeAnuncio(
            key: const Key('rehidratacion'),
            titulo: 'Rehidratación con tu nutricionista',
            descripcion: 'Sueros, sales y comida medida hasta la pelea: recuperas la mitad de lo que el corte te '
                'quita esta noche. Una vez por pesaje.',
            premio: 'La mitad de vuelta',
            alCobrar: () {
              final String t = widget.hacer(m.rehidratarte);
              if (!mounted || t.isEmpty) return;
              sfx(Sfx.success);
              setState(() => _texto = '$_texto\n$t');
            },
          ),
        ],
        if (p != null && m.scheduledFight != null) ...[
          const SizedBox(height: 12),
          _EnLaJaula(
              tu: p.jaula,
              el: p.rivalJaula,
              rival: _rival,
              tam: efectoDeTamano(p.jaula - p.rivalJaula, m.pesoDeLaPelea)),
        ],
      ]),
    );
  }

  /// Lo que ha pasado en la báscula: la primera frase, el titular; cada una
  /// de las demás, en su línea con su marca, en vez de un bloque de texto.
  Widget _lineas(String texto) {
    final List<String> lineas = texto.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lineas.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Tx(lineas.first, style: AppTheme.body(size: 14.5, color: AppColors.text, weight: FontWeight.w700, height: 1.35)),
      for (final String l in lineas.skip(1))
        Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Container(
                width: 7,
                height: 7,
                decoration: ShapeDecoration(
                  color: AppColors.gold.withValues(alpha: 0.75),
                  shape: const OctagonBorder(cut: 2),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Tx(l, style: AppTheme.body(size: 13, color: AppColors.silver, height: 1.4))),
          ]),
        ),
    ]);
  }

  Widget _dosBotones(Widget a, Widget b) =>
      Row(children: [Expanded(child: a), const SizedBox(width: 8), Expanded(child: b)]);

  Widget _filaDelRival(Pesaje p) {
    final bool bien = p.rivalSobra <= 0;
    final Color c = bien ? AppColors.success : AppColors.danger;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: ShapeDecoration(
        color: AppColors.cardHigh,
        shape: CintaBorder(caida: 9, side: BorderSide(color: AppTheme.rival.withValues(alpha: 0.6))),
      ),
      child: Row(children: [
        Expanded(
            child: Tx(_rival, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 15))),
        const SizedBox(width: 8),
        Icon(bien ? Icons.check_circle : Icons.cancel, color: c, size: 17),
        const SizedBox(width: 5),
        Tx(bien ? 'También da el peso' : '${kg(p.rivalSobra)} por encima',
            style: AppTheme.body(size: 13, color: c, weight: FontWeight.w700)),
      ]),
    );
  }
}

/// El panel de abajo: lo fijo, lo que se desliza y el botón, siempre a la vista.
class _Panel extends StatelessWidget {
  final Widget? fijo;
  final Widget child;
  final Widget pie;
  const _Panel({super.key, this.fijo, required this.child, required this.pie});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppTheme.skin.ink, width: 2)),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ?fijo,
              Flexible(child: SingleChildScrollView(child: child)),
              const SizedBox(height: 12),
              pie,
            ]),
          ),
        ),
      );
}

/// Un método: icono, nombre y cuántas veces sale bien.
class _Metodo extends StatelessWidget {
  final IconData icono;
  final String nombre;
  final int? prob;
  final Color color;
  final bool elegido;
  final VoidCallback onTap;

  const _Metodo({
    super.key,
    required this.icono,
    required this.nombre,
    required this.prob,
    required this.color,
    required this.elegido,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: elegido,
        child: Pressable(
          onTap: onTap,
          child: AnimatedContainer(
            duration: AppMotion.of(context, AppMotion.quick),
            padding: const EdgeInsets.fromLTRB(8, 9, 8, 8),
            decoration: ShapeDecoration(
              color: elegido ? Color.alphaBlend(color.withValues(alpha: 0.24), AppColors.card) : AppColors.card,
              shape: CorteBorder(
                cut: AppCut.small,
                side: BorderSide(color: elegido ? color : AppColors.border, width: elegido ? 2 : 1),
              ),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icono, size: 18, color: color),
                const SizedBox(width: 5),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: prob == null
                        ? Tx('Fallas', style: AppTheme.display(size: 17, color: AppColors.danger))
                        : Tx('$prob%', style: AppTheme.stat(size: 19)),
                  ),
                ),
              ]),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Tx(nombre.toUpperCase(),
                    maxLines: 1,
                    style: AppTheme.display(size: 12.5, color: elegido ? AppColors.text : AppColors.silver)),
              ),
            ]),
          ),
        ),
      );
}

/// Lo que pesaréis los dos en la jaula, ya rehidratados.
class _EnLaJaula extends StatelessWidget {
  final double tu, el;
  final String rival;
  final EfectoDeTamano tam;
  const _EnLaJaula({required this.tu, required this.el, required this.rival, required this.tam});

  @override
  Widget build(BuildContext context) {
    final double base = math.min(tu, el) - 8, techo = math.max(tu, el);
    final double dif = tu - el;
    Widget fila(String nombre, double v, Color c) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(children: [
            SizedBox(
              width: 92,
              child: Tx(nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.body(size: 12.5, color: AppColors.silver, weight: FontWeight.w600)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: ((v - base) / (techo - base)).clamp(0.05, 1.0)),
                duration: AppMotion.of(context, AppMotion.medium),
                curve: AppMotion.enter,
                builder: (_, f, _) => SizedBox(height: 12, child: CustomPaint(painter: _Barra(f, c))),
              ),
            ),
            const SizedBox(width: 10),
            Tx(kg(v), style: AppTheme.stat(size: 14)),
          ]),
        );
    String n(int v) => v > 0 ? '+$v' : '−${-v}';
    final efectos = <Widget>[
      for (final (String que, int v) in [
        ('Potencia', tam.potencia),
        ('Barbilla', tam.barbilla),
        ('Cardio', tam.cardio),
      ])
        if (v != 0) TagChip('${traducir(que)} ${n(v)}', color: v > 0 ? AppColors.success : AppColors.warning),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Tx('Esa noche, ya rehidratados', style: AppTheme.body(size: 12, color: AppColors.muted))),
        Tx('${dif >= 0 ? '+' : '−'}${kg(dif.abs())}',
            style: AppTheme.stat(
                size: 13,
                color: dif.abs() < 0.3 ? AppColors.silver : (dif > 0 ? AppColors.success : AppColors.warning))),
      ]),
      fila('Tú', tu, AppTheme.skin.ink),
      fila(rival, el, AppTheme.rival),
      if (efectos.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(spacing: 6, runSpacing: 6, children: efectos),
      ],
    ]);
  }
}

class _Barra extends CustomPainter {
  final double f;
  final Color color;
  const _Barra(this.f, this.color);

  @override
  void paint(Canvas canvas, Size s) {
    Path cinta(double w) => const CintaBorder(caida: 6).getOuterPath(Rect.fromLTWH(0, 0, w, s.height));
    canvas.drawPath(cinta(s.width), Paint()..color = AppColors.card);
    canvas.drawPath(
      cinta(s.width * f),
      Paint()
        ..shader = LinearGradient(colors: [Color.alphaBlend(Colors.black.withValues(alpha: 0.35), color), color])
            .createShader(Offset.zero & s),
    );
  }

  @override
  bool shouldRepaint(covariant _Barra o) => o.f != f || o.color != color;
}

/// La plataforma: la jaula de oro vista desde arriba, con el número dentro.
class _Disco extends StatelessWidget {
  final double lado;
  final String etiqueta;
  final double? numero;
  final Color color;
  final String pie;
  final bool sellado;
  const _Disco({
    required this.lado,
    required this.etiqueta,
    required this.numero,
    required this.color,
    required this.pie,
    this.sellado = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: lado,
        child: Stack(alignment: Alignment.center, children: [
          const Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _Plataforma()))),
          Positioned(
            // Con el sello puesto, un poco más arriba.
            top: lado * (sellado ? 0.13 : 0.20),
            width: lado * 0.66,
            height: lado * 0.60,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Tx(etiqueta, style: AppTheme.display(size: 14, color: AppColors.silver, spacing: 0.8)),
                if (numero == null)
                  Icon(Icons.local_hospital, size: 64, color: color)
                else
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Tx(_PesajeScreenState._numero(numero!),
                          key: const Key('numeroDeLaBascula'), style: AppTheme.stat(size: 60, color: color)),
                      const SizedBox(width: 5),
                      Tx('kg', style: AppTheme.display(size: 20, color: AppColors.silver)),
                    ],
                  ),
                const SizedBox(height: 5),
                Tx(pie, style: AppTheme.display(size: 14, color: AppColors.gold, spacing: 0.5)),
              ]),
            ),
          ),
        ]),
      );
}

class _Plataforma extends CustomPainter {
  const _Plataforma();

  @override
  void paint(Canvas canvas, Size s) {
    final Offset c = s.center(Offset.zero);
    final double r = s.shortestSide / 2;
    final Rect caja = Rect.fromCircle(center: c, radius: r);
    canvas.drawPath(Marca.octogono(c.translate(0, r * 0.045), r * 0.98), Paint()..color = const Color(0x66000000));
    canvas.drawPath(Marca.octogono(c, r * 0.98), Paint()..color = Marca.tinta);
    canvas.drawPath(Marca.octogono(c, r * 0.94), Paint()..shader = Marca.metal.createShader(caja));
    canvas.drawPath(Marca.octogono(c, r * 0.87), Paint()..color = Marca.tinta);
    // El cristal de la báscula: grafito, con la luz del foco que cae arriba.
    canvas.drawPath(
      Marca.octogono(c, r * 0.83),
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0, -0.35),
          radius: 0.95,
          colors: [Color(0xFF34343A), Color(0xFF151517), Color(0xFF0B0B0C)],
          stops: [0, 0.6, 1],
        ).createShader(caja),
    );
    canvas.save();
    canvas.clipPath(Marca.octogono(c, r * 0.83));
    canvas.drawRect(
      caja,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0, -1),
          radius: 0.9,
          colors: [Marca.oro.withValues(alpha: 0.18), Marca.oro.withValues(alpha: 0)],
        ).createShader(caja),
    );
    canvas.restore();
    // Un filo de oro por dentro del marco.
    canvas.drawPath(
      Marca.octogono(c, r * 0.83),
      Paint()
        ..color = Marca.oro.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Los postes de la jaula, hacia el centro.
    final Paint raya = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final double q in const [0.7, 0.56, 0.42]) {
      canvas.drawPath(Marca.octogono(c, r * q), raya);
    }
  }

  @override
  bool shouldRepaint(covariant _Plataforma o) => false;
}

/// La regla de la báscula: el límite en oro, lo que pesas hoy y a dónde vas.
class _Regla extends CustomPainter {
  final double limite, tope, antes, marca;
  final Color color;
  final TextScaler escala;
  const _Regla({
    required this.limite,
    required this.tope,
    required this.antes,
    required this.marca,
    required this.color,
    required this.escala,
  });

  @override
  void paint(Canvas canvas, Size s) {
    final double lo = math.min(limite, antes) - 1.2, hi = math.max(antes, tope) + 1.2;
    double x(double v) => ((v - lo) / (hi - lo)).clamp(0.0, 1.0) * s.width;
    const double y = 20, alto = 12;
    final Rect barra = Rect.fromLTWH(0, y, s.width, alto);
    canvas.save();
    canvas.clipPath(const CintaBorder(caida: 6).getOuterPath(barra));
    canvas.drawRect(barra, Paint()..color = const Color(0xFF6B1B22));
    canvas.drawRect(Rect.fromLTRB(0, y, x(tope), y + alto), Paint()..color = const Color(0xFF1C7C4A));
    canvas.restore();
    // Las rayas, cada medio kilo (o más, si el tramo es largo).
    final double paso = hi - lo > 14 ? 2 : (hi - lo > 8 ? 1 : 0.5);
    final Paint raya = Paint()
      ..color = AppColors.silver.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (double v = (lo / paso).ceil() * paso; v <= hi; v += paso) {
      canvas.drawLine(Offset(x(v), y + alto), Offset(x(v), y + alto + 5), raya);
    }
    // El límite y lo que pesas hoy.
    canvas.drawRect(Rect.fromLTWH(x(limite) - 1.5, y - 4, 3, alto + 10), Paint()..color = AppColors.gold);
    _texto(canvas, s, limite, AppColors.gold, x(limite), y + alto + 7);
    canvas.drawRect(Rect.fromLTWH(x(antes) - 1, y - 2, 2, alto + 4), Paint()..color = AppColors.silver);
    if ((antes - limite).abs() / (hi - lo) * s.width > 52 * escala.scale(1)) {
      _texto(canvas, s, antes, AppColors.silver, x(antes), y + alto + 7);
    }
    // Dónde marca.
    final double cx = x(marca);
    canvas.drawPath(_aguja(cx, 11, y - 18, y + 3), Paint()..color = Marca.tinta);
    canvas.drawPath(_aguja(cx, 8, y - 16, y - 1), Paint()..color = color);
  }

  static Path _aguja(double cx, double medio, double arriba, double abajo) => Path()
    ..moveTo(cx - medio, arriba)
    ..lineTo(cx + medio, arriba)
    ..lineTo(cx, abajo)
    ..close();

  void _texto(Canvas canvas, Size s, double v, Color c, double cx, double top) {
    final p = TextPainter(
      text: TextSpan(text: kg(v), style: AppTheme.stat(size: 11.5, color: c)),
      textDirection: TextDirection.ltr,
      textScaler: escala,
      maxLines: 1,
    )..layout();
    p.paint(canvas, Offset((cx - p.width / 2).clamp(0, math.max(0, s.width - p.width)), top));
    p.dispose();
  }

  @override
  bool shouldRepaint(covariant _Regla o) =>
      o.marca != marca || o.color != color || o.limite != limite || o.antes != antes || o.escala != escala;
}
