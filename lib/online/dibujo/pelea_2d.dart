// La pelea en la jaula, asalto a asalto: el dibujo, el reloj y las barras.
part of 'escena.dart';

/// Los nombres y colores con los que se ve cada uno. El tuyo, a la izquierda.
class AsaltoEnJaula extends StatefulWidget {
  const AsaltoEnJaula({
    super.key,
    required this.resultado,
    required this.guion,
    required this.asalto,
    required this.yo,
    required this.rival,
    required this.soyB,
    required this.alAcabar,
    this.velocidad = 1,
  });

  /// Lo peleado hasta este asalto y su guion entero.
  final ResultadoOnline resultado;
  final List<Suceso> guion;
  final int asalto;
  final String yo, rival;

  /// Si en la pelea eres el lado B: se refleja para verte a la izquierda.
  final bool soyB;
  final VoidCallback alAcabar;

  /// Para pruebas: más deprisa que en el juego.
  final double velocidad;

  @override
  State<AsaltoEnJaula> createState() => _AsaltoEnJaulaState();
}

class _AsaltoEnJaulaState extends State<AsaltoEnJaula> with SingleTickerProviderStateMixin {
  /// A 30 por segundo, como el resumen de la carrera en un móvil normal: cada
  /// fotograma dibuja a los luchadores enteros y a 60 iba a tirones.
  static const int _msPorFotograma = 32;

  late final Ticker _reloj = createTicker(_tic);
  final ValueNotifier<int> _ms = ValueNotifier(0);
  _Coreografia? _coreo;
  _Movimiento? _mov;
  _Aspecto? _a, _b;
  double _tAntes = 0;
  bool _acabado = false;

  /// El reloj de la jaula se para cuando se acaba la pelea.
  int get _msDeParar => _delAsalto
      .firstWhere((s) => s.accion == Accion.finDeLaPelea,
          orElse: () => const Suceso(0, kMsPorAsalto, 0, Accion.finDeLaPelea))
      .ms;

  List<Suceso> get _delAsalto => [for (final s in widget.guion) if (s.asalto == widget.asalto) s];

  /// Lo que ve cada lado, ya reflejado si eres B.
  List<Suceso> get _vistos => !widget.soyB
      ? _delAsalto
      : [
          for (final s in _delAsalto)
            Suceso(s.asalto, s.ms, 1 - s.quien, s.accion, zona: s.zona, acierta: s.acierta, posicion: s.posicion),
        ];

  @override
  void initState() {
    super.initState();
    _preparar();
  }

  @override
  void didUpdateWidget(AsaltoEnJaula antes) {
    super.didUpdateWidget(antes);
    if (antes.asalto != widget.asalto) _preparar();
  }

  Future<void> _preparar() async {
    _reloj.stop();
    final int asalto = widget.asalto;
    setState(() {
      _mov = null;
      _acabado = false;
      _tAntes = 0;
      _ms.value = 0;
    });
    final _Coreografia c = _coreografiaDe(_vistos, widget.resultado);
    await _Texturas.cargar();
    // En otro hilo: un asalto entero son miles de posturas.
    final _Movimiento m = await compute(_calcularMovimiento, c.guion);
    if (!mounted || asalto != widget.asalto) return;
    _a = _Aspecto.elegido(aspectoDe(widget.yo), AppTheme.skin.ink, null, pantalonElegido[widget.yo]);
    _b = _Aspecto.elegido(aspectoDe(widget.rival), AppTheme.rival, null, pantalonElegido[widget.rival]);
    setState(() {
      _coreo = c;
      _mov = m;
    });
    sfx(Sfx.bell);
    _reloj.start();
  }

  void _tic(Duration pasado) {
    final _Coreografia c = _coreo!;
    final int ms = min(c.guion.ms, (pasado.inMicroseconds * widget.velocidad / 1000).round());
    if (ms - _ms.value < _msPorFotograma && ms < c.guion.ms) return;
    _ms.value = ms;
    _sonar(c.guion, ms / c.guion.ms);
    if (ms >= c.guion.ms && !_acabado) {
      _acabado = true;
      _reloj.stop();
      widget.alAcabar();
    }
  }

  void _sonar(_Guion g, double real) {
    final double t = g.tDe(real);
    for (final s in g.sonidos) {
      if (_tAntes < s.t && t >= s.t) {
        sfx(s.sfx);
        if (s.vibra) Haptics.hito();
      }
    }
    for (final golpe in g.golpes) {
      if (_tAntes < golpe.t && t >= golpe.t) {
        sfx(golpe.fuerza >= 0.8 ? Sfx.impact : Sfx.punch);
        if (golpe.fuerza >= 0.8) Haptics.confirma();
      }
    }
    _tAntes = t;
  }

  @override
  void dispose() {
    _reloj.dispose();
    _ms.dispose();
    _Escena._soltarCabezas();
    super.dispose();
  }

  /// Cuándo se ve de verdad un momento del guion: los golpes fuertes van a
  /// cámara lenta y corren el resto. Lo usan las pruebas para retratarlo.
  int msDeVerdad(int delGuion) {
    final _Guion g = _coreo!.guion;
    return (g.realDe(delGuion / g.ms) * g.ms).round();
  }

  _Fotograma _fotograma(double real) {
    final _Guion g = _coreo!.guion;
    final _Movimiento mov = _mov!;
    final double t = g.tDe(real);
    final double seg = real * g.ms / 1000;

    (_Huesos, _Huesos) crudo(double tt) {
      final (_Postura a, _Postura r, _) = mov.en(tt.clamp(0.0, 1.0));
      return (_Huesos.de(a), _Huesos.de(r));
    }

    (_Huesos, _Huesos) pareja(double tt) {
      final (_Huesos a, _Huesos r) = crudo(tt);
      return g.tocar(tt.clamp(0.0, 1.0), a, r, crudo);
    }

    final (_, _, _Postura? arbitro) = mov.en(t);
    final (_Huesos a, _Huesos b) = pareja(t);

    final double apuro = g.apuroEn(t);
    Offset? dondeAprieta;
    double dueleA = 0, dueleB = 0;
    for (final x in _coreo!.apretones) {
      if (t < x.desde || t > x.hasta || apuro <= 0) continue;
      final _Huesos recibe = x.quien == 0 ? b : a;
      dondeAprieta = switch (x.junta) {
        _Junta.cuello => Offset.lerp(recibe.cuello, recibe.cabeza, 0.3)!,
        _Junta.codo => recibe.codoD,
        _Junta.hombro => recibe.hombro,
      };
      if (x.quien == 0) {
        dueleB = apuro;
      } else {
        dueleA = apuro;
      }
    }

    // Los golpes recientes: destello, sudor, temblor y lo que duele.
    final List<_Efecto> efectos = [];
    final List<(List<Offset>, double)> arcos = [];
    double temblor = 0, fogonazo = 0;
    for (int i = 0; i < g.golpes.length; i++) {
      final _Golpe golpe = g.golpes[i];
      final double edad = (t - golpe.t) * g.ms / 1000;
      if (edad < 0 || edad > 0.6) continue;
      final _Huesos quien = golpe.delActor ? pareja(golpe.t).$1 : pareja(golpe.t).$2;
      final Offset p = golpe.suelo ? Offset(quien.cadera.dx, 0) : quien.parte(golpe.parte);
      efectos.add(_Efecto(p, edad / 0.6, golpe.fuerza, golpe.suelo, i * 31, golpe.delActor ? 1 : -1));
      if (!golpe.suelo && edad < 0.45) {
        final double duele = golpe.fuerza * (1 - edad / 0.45) * 1.6;
        if (golpe.delActor) {
          dueleB = max(dueleB, duele);
        } else {
          dueleA = max(dueleA, duele);
        }
      }
      if (edad < 0.35) temblor += golpe.fuerza * golpe.fuerza * 6 * (1 - edad / 0.35);
      if (golpe.fuerza >= 1 && !golpe.suelo && edad < 0.12) fogonazo = max(fogonazo, 0.32 * (1 - edad / 0.12));
    }
    final (double zoom, Offset foco) = g.camara(t);
    final _Clave k = g.cercanaEn(t);
    return _Fotograma(
      seg: seg,
      lento: 0,
      cortinilla: seg > 0.5 ? -1 : seg / 0.5,
      dueleActor: dueleA,
      dueleReceptor: dueleB,
      zoom: zoom,
      foco: foco,
      temblor: Offset(sin(seg * 93) * temblor, cos(seg * 71) * temblor * 0.7),
      actor: a,
      receptor: b,
      arbitro: arbitro == null ? null : _Huesos.de(arbitro),
      capas: g.capasEn(t),
      atrasDelante: g.atrasDelante(t),
      // La mano que va por detrás del rival no se vuelve a pintar encima.
      guantesEncima: [
        for (final (bool delActor, _Parte mano) in g.guantesEncima(t))
          if (mano != _Parte.manoT || !(delActor ? k.detrasA : k.detrasB)) (delActor, mano),
      ],
      soloHombro: false,
      detrasA: k.detrasA,
      detrasB: k.detrasB,
      abrazo: k.abrazo,
      rodea: k.rodea,
      arcos: arcos,
      apuro: apuro,
      dondeAprieta: dondeAprieta,
      aspectoActor: _a!,
      aspectoReceptor: _b!,
      efectos: efectos,
      fogonazo: fogonazo,
      rayos: 0,
      segRotulo: 0,
      confeti: -1,
      colorConfeti: AppTheme.skin.ink,
      bullicio: (temblor / 6).clamp(0.0, 1.0),
    );
  }

  Barras _barrasDe(int ms, int ladoVisto) => barrasEn(
      widget.resultado, widget.guion, widget.asalto, min(ms, kMsPorAsalto), widget.soyB ? 1 - ladoVisto : ladoVisto);

  @override
  Widget build(BuildContext context) {
    final bool listo = _mov != null;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.sm, AppSpace.sm, AppSpace.sm),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(bottom: BorderSide(color: Marca.oro, width: 2)),
        ),
        child: ValueListenableBuilder<int>(
          valueListenable: _ms,
          builder: (context, ms, _) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _Marcador(widget.yo, AppTheme.skin.ink, _barrasDe(ms, 0), derecha: false)),
            Container(
              width: 74,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 4),
              decoration: const ShapeDecoration(color: Marca.tinta, shape: CorteBorder(cut: 9)),
              child: Column(children: [
                Text(relojDeCombate(min(ms, _msDeParar)), style: AppTheme.display(size: 24, color: Marca.oro)),
                Tx('ASALTO ${widget.asalto}', style: AppTheme.label(size: 10, color: AppColors.muted)),
              ]),
            ),
            Expanded(child: _Marcador(widget.rival, AppTheme.rival, _barrasDe(ms, 1), derecha: true)),
          ]),
        ),
      ),
      Expanded(
        child: !listo
            ? const Center(child: CircularProgressIndicator())
            : ClipRect(
                child: RepaintBoundary(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _ms,
                    builder: (context, ms, _) =>
                        CustomPaint(size: Size.infinite, painter: _Escena(_fotograma(ms / _coreo!.guion.ms))),
                  ),
                ),
              ),
      ),
    ]);
  }
}

/// El nombre y las barras de una esquina: cabeza, cuerpo, piernas y aire.
class _Marcador extends StatelessWidget {
  const _Marcador(this.nombre, this.color, this.barras, {required this.derecha});

  final String nombre;
  final Color color;
  final Barras barras;
  final bool derecha;

  Widget _barra(String rotulo, double v, Color c) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Row(textDirection: derecha ? TextDirection.rtl : TextDirection.ltr, children: [
          SizedBox(
            width: 46,
            child: Tx(rotulo,
                maxLines: 1,
                textAlign: derecha ? TextAlign.right : TextAlign.left,
                style: AppTheme.label(size: 8, color: AppColors.muted)),
          ),
          Expanded(
            child: Container(
              height: 6,
              color: AppColors.border,
              alignment: derecha ? Alignment.centerRight : Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: (v / 100).clamp(0.0, 1.0),
                child: ColoredBox(color: c, child: const SizedBox.expand()),
              ),
            ),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: derecha ? CrossAxisAlignment.end : CrossAxisAlignment.start, children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          border: derecha
              ? Border(right: BorderSide(color: color, width: 4))
              : Border(left: BorderSide(color: color, width: 4)),
        ),
        child: Text(nombre.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: derecha ? TextAlign.right : TextAlign.left,
            style: AppTheme.display(size: 15, color: Colors.white)),
      ),
      _barra('CABEZA', barras.cabeza, color),
      _barra('CUERPO', barras.cuerpo, color),
      _barra('PIERNAS', barras.piernas, color),
      _barra('AIRE', barras.aire, AppColors.chalk),
    ]);
  }
}
