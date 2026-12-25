/// De buscar rival al resultado. Cada dos segundos pregunta cómo va la pelea;
/// cuando hay un asalto calculado lo enseña, y entre asaltos deja elegir.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../esquina.dart';
import '../../fight_engine.dart';
import '../../theme/app_theme.dart';
import '../../theme/marca.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/anim.dart';
import '../../widgets/confetti_overlay.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../dibujo/escena.dart' show AsaltoEnJaula, pantalonElegido;
import '../guion_pelea.dart';
import '../pelea_online.dart';
import '../red.dart';
import '../relato.dart';
import 'comunidad.dart';
import 'comun.dart';
import 'juego.dart';
import 'piezas.dart';

class PeleaOnline extends StatefulWidget {
  const PeleaOnline({super.key, required this.servicio, required this.antes, this.pelea, this.repeticion});

  final ServicioOnline servicio;

  /// Cómo estabas antes de buscar, para decir lo que has ganado.
  final EstadoOnline antes;

  /// Una pelea ya creada (un reto o un ataque de guerra): no se busca.
  final String? pelea;

  /// Una pelea compartida, para verla entera. No se toca nada.
  final VistaPelea? repeticion;

  @override
  State<PeleaOnline> createState() => _PeleaOnlineState();
}

class _PeleaOnlineState extends State<PeleaOnline> {
  Timer? _pulso;
  String? _id;
  VistaPelea? _v;
  EstadoOnline? _despues;

  /// Asaltos ya enseñados.
  int _vistos = 0;
  bool _viendo = false;
  bool _preguntando = false;
  Object? _fallo;
  int _segundos = 0;

  Tactic _tactica = Tactic.balanced;
  ConsejoDeEsquina _consejo = ConsejoDeEsquina.ajuste;
  DateTime _plazo = DateTime.now();

  /// El asalto para el que ya se ha mandado la elección.
  int _enviado = 0;

  ResultadoOnline? _resultado;
  List<Suceso> _guion = const [];

  bool get _acabada => _v != null && _v!.resuelta && !_viendo && _vistos >= _v!.asaltosCalculados;
  bool get _esRepeticion => widget.repeticion != null;

  @override
  void initState() {
    super.initState();
    _id = widget.pelea;
    final VistaPelea? r = widget.repeticion;
    if (r != null) {
      _ponerColores(r);
      _v = r;
      final Map<String, dynamic> relato = r.relato!;
      _resultado = resultadoDeJson(relato['resultado'] as Map<String, dynamic>);
      _guion = [for (final s in relato['guion'] as List) Suceso.deLista(s as List)];
      _viendo = true;
      return;
    }
    _pulso = Timer.periodic(const Duration(seconds: 1), (_) => _latido());
  }

  /// El pantalón que ha elegido cada uno, para el dibujo de la jaula.
  void _ponerColores(VistaPelea v) {
    for (final Cartel c in [v.miCartel, v.cartelRival]) {
      if (c.calzon > 0 && c.calzon < kColoresDeCalzon.length) {
        pantalonElegido[c.nombre] = Color(kColoresDeCalzon[c.calzon]);
      } else {
        pantalonElegido.remove(c.nombre);
      }
    }
  }

  @override
  void dispose() {
    _pulso?.cancel();
    super.dispose();
  }

  void _latido() {
    _segundos++;
    final VistaPelea? v = _v;
    // Buscando, cada 3 s; ya mandada la elección, cada 2. Mientras piensas no
    // puede pasar nada que corra prisa: cada 10, y se ahorran llamadas.
    final bool pensando = v != null && !v.resuelta && !v.elegido && _enviado != v.asaltoActual;
    if (_segundos % (_id == null ? 3 : (pensando ? 10 : 2)) == 0) _preguntar();
    // Si se acaba el tiempo y no has confirmado, va lo que tengas marcado.
    if (v != null &&
        !v.resuelta &&
        !_viendo &&
        _enviado != v.asaltoActual &&
        _plazo.difference(DateTime.now()).inMilliseconds < 2500) {
      _enviar();
    }
    if (mounted && !_viendo) setState(() {});
  }

  Future<void> _preguntar() async {
    if (_preguntando || _viendo || _acabada) return;
    _preguntando = true;
    try {
      final String? id = _id ?? await widget.servicio.buscar();
      if (id != null && mounted) {
        _id = id;
        final VistaPelea v = await widget.servicio.ver(id);
        if (mounted) await _recibir(v);
      }
      _fallo = null;
    } catch (e) {
      _fallo = e;
    }
    _preguntando = false;
    if (mounted) setState(() {});
  }

  Future<void> _recibir(VistaPelea v) async {
    final bool primera = _v == null;
    if (primera) _ponerColores(v);
    _v = v;
    _plazo = DateTime.now().add(v.quedan);
    // Si vuelves a una pelea empezada, solo se repite el último asalto.
    if (primera && v.asaltosCalculados > 0) _vistos = v.asaltosCalculados - 1;
    final Map<String, dynamic>? relato = v.relato;
    if (relato != null && v.asaltosCalculados > _vistos) {
      _resultado = resultadoDeJson(relato['resultado'] as Map<String, dynamic>);
      _guion = [for (final s in relato['guion'] as List) Suceso.deLista(s as List)];
      _viendo = true;
    }
    if (v.resuelta && _despues == null) _despues = await widget.servicio.estado();
  }

  Future<void> _enviar() async {
    final VistaPelea? v = _v;
    if (v == null || _id == null) return;
    _enviado = v.asaltoActual;
    try {
      await widget.servicio.elegir(_id!, (tactica: _tactica, consejo: _consejo));
      _preguntar();
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
    if (mounted) setState(() {});
  }

  Future<void> _salir() async {
    final NavigatorState nav = Navigator.of(context);
    if (_id == null || _acabada || _esRepeticion) return nav.pop();
    final bool si = await preguntar(
      context,
      'Salir de la pelea',
      'La pelea sigue sin ti: la máquina decide por ti y el resultado cuenta.',
      si: 'Salir',
      no: 'Me quedo',
      peligro: true,
    );
    if (si && mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _id == null || _acabada || _esRepeticion,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _salir();
      },
      child: _viendo ? _jaula() : (_acabada ? _final() : (_v == null ? _buscando() : _rincon())),
    );
  }

  /// Las mismas que cuenta el servidor.
  static int _estrellas(VistaPelea v) => switch (v.miResultado) {
    'V' => v.metodo == 'DEC' ? 2 : 3,
    'E' => 1,
    _ => 0,
  };

  Future<void> _compartir() async {
    try {
      final String codigo = await widget.servicio.compartir(_id!);
      if (!mounted) return;
      await compartirTexto(context, '${traducir('Mira mi pelea en BeStar MMA con este código:')} $codigo');
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
  }

  Widget _jaula() {
    final VistaPelea v = _v!;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: AsaltoEnJaula(
          key: ValueKey(_vistos),
          resultado: _resultado!,
          guion: _guion,
          asalto: _vistos + 1,
          yo: v.yo,
          rival: v.rival,
          soyB: v.soyB,
          alAcabar: () {
            if (!mounted) return;
            setState(() {
              _vistos++;
              // En una repetición van todos los asaltos seguidos.
              _viendo = _esRepeticion && _vistos < v.asaltosCalculados;
            });
            if (!_esRepeticion) _preguntar();
          },
        ),
      ),
    );
  }

  Widget _buscando() {
    // Una pelea ya creada solo se está cargando.
    if (widget.pelea != null) {
      return MarcoOnline(
        titulo: 'Preparando la pelea',
        noche: true,
        hijos: [
          const SizedBox(height: 80),
          const Center(child: CircularProgressIndicator()),
          if (_fallo != null) Tx(textoDelError(_fallo!), textAlign: TextAlign.center, style: AppTheme.body(size: 14)),
        ],
      );
    }
    return MarcoOnline(
      titulo: widget.antes.peleaPorElAscenso ? 'Combate de ascenso' : 'Buscando rival',
      atras: false,
      noche: true,
      abajo: GhostButton(label: 'Cancelar', onPressed: () => Navigator.pop(context)),
      hijos: [
        const SizedBox(height: 24),
        Center(child: InsigniaQueEntra(widget.antes.division, lado: 150)),
        const SizedBox(height: 10),
        Tx(
          kNombreDeDivision[widget.antes.division - 1].toUpperCase(),
          textAlign: TextAlign.center,
          style: AppTheme.display(size: 24),
        ),
        const SizedBox(height: 28),
        _Reloj(texto: '$_segundos', parte: null, color: AppColors.gold),
        const SizedBox(height: 16),
        Tx(
          widget.servicio.practica
              ? 'Práctica: rival controlado por la máquina.'
              : 'Si en 30 segundos no hay nadie buscando, pelearás contra un peleador guardado.',
          textAlign: TextAlign.center,
          style: AppTheme.body(size: 14, color: AppColors.silver),
        ),
        if (_fallo != null) Tx(textoDelError(_fallo!), textAlign: TextAlign.center, style: AppTheme.body(size: 14)),
      ],
    );
  }

  static const Map<Tactic, IconData> _iconoDeTactica = {
    Tactic.balanced: Icons.balance,
    Tactic.seekKnockout: Icons.flash_on,
    Tactic.takedownHeavy: Icons.sports_kabaddi,
    Tactic.keepDistance: Icons.open_in_full,
  };

  static IconData _iconoDelConsejo(ConsejoDeEsquina c) =>
      const [Icons.air, Icons.local_fire_department, Icons.shield, Icons.tune][c.index % 4];

  /// Casillas grandes de dos en dos: se aciertan con el dedo con el reloj corriendo.
  Widget _casillas<T>(
    List<T> todas,
    T elegida,
    IconData Function(T) icono,
    String Function(T) nombre,
    ValueChanged<T>? alElegir,
  ) {
    Widget casilla(T v) {
      final bool si = v == elegida;
      final Color tinta = si ? Marca.tinta : AppColors.silver;
      return Expanded(
        child: Pressable(
          onTap: alElegir == null ? null : () => alElegir(v),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: ShapeDecoration(
              color: si ? AppColors.gold : AppColors.cardHigh,
              shape: const CorteBorder(cut: 9),
            ),
            child: Row(
              children: [
                Icon(icono(v), size: 20, color: tinta),
                const SizedBox(width: 6),
                Expanded(
                  child: Tx(nombre(v), maxLines: 2, style: AppTheme.display(size: 13, color: tinta)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < todas.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: Row(
              children: [
                casilla(todas[i]),
                const SizedBox(width: 8),
                if (i + 1 < todas.length) casilla(todas[i + 1]) else const Spacer(),
              ],
            ),
          ),
      ],
    );
  }

  Widget _rincon() {
    final VistaPelea v = _v!;
    final bool enviado = _enviado == v.asaltoActual || v.elegido;
    final int quedan = _plazo.difference(DateTime.now()).inSeconds.clamp(0, 99);
    return MarcoOnline(
      titulo: 'Asalto ${v.asaltoActual}',
      atras: false,
      abajo: CtaButton(
        key: const Key('listoParaElAsalto'),
        label: enviado ? 'Esperando al rival' : 'Listo',
        onPressed: enviado ? null : _enviar,
      ),
      hijos: [
        MarcadorOnline(
          yo: v.yo,
          rival: v.rival,
          enMedio: _Reloj(
            texto: '$quedan',
            parte: quedan / (v.asaltoActual == 1 ? 15 : 75),
            color: quedan <= 5 ? AppColors.danger : AppColors.gold,
            lado: 58,
          ),
        ),
        const SizedBox(height: 12),
        if (v.tipo != 'liga')
          Center(child: CintaMarca(v.tipo == 'guerra' ? 'GUERRA DE GIMNASIOS' : 'RETO ENTRE AMIGOS', size: 14)),
        if (v.revancha)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              children: [
                const CintaMarca('REVANCHA', size: 17, color: AppColors.danger),
                const SizedBox(height: 4),
                Tx(
                  'Este te ganó. Si hoy le ganas, $kPuntosDeRevancha puntos más.',
                  textAlign: TextAlign.center,
                  style: AppTheme.body(size: 13),
                ),
              ],
            ),
          ),
        // Antes del primer asalto, las presentaciones.
        if (v.asaltosCalculados == 0) ...[Presentacion.de(v.miCartel), Presentacion.de(v.cartelRival)],
        if (_resultado != null && v.asaltosCalculados > 0)
          DatosDePelea(
            titulo: 'El asalto anterior',
            fotogramas: [
              for (final f in _resultado!.fotogramas)
                if (f.asalto == v.asaltosCalculados) f,
            ],
            soyB: v.soyB,
            comoLlegan: true,
          ),
        PanelCard(
          etiqueta: 'Táctica',
          children: [
            _casillas<Tactic>(
              Tactic.values,
              _tactica,
              (t) => _iconoDeTactica[t]!,
              nombreDeTactica,
              enviado ? null : (t) => setState(() => _tactica = t),
            ),
          ],
        ),
        PanelCard(
          etiqueta: 'Tu esquina',
          children: [
            _casillas<ConsejoDeEsquina>(
              ConsejoDeEsquina.values,
              _consejo,
              _iconoDelConsejo,
              nombreDelConsejo,
              enviado ? null : (c) => setState(() => _consejo = c),
            ),
            const SizedBox(height: 8),
            Tx(descripcionDelConsejo(_consejo), style: AppTheme.body(size: 13, color: AppColors.muted)),
          ],
        ),
        PanelCard(
          etiqueta: 'Tu rival',
          children: [
            Tx(nombreDelEstilo(v.estiloRival), style: AppTheme.body(size: 15)),
            const SizedBox(height: 6),
            if (v.ultimasDelRival.isEmpty)
              Tx('Sin peleas que estudiar.', style: AppTheme.body(size: 13, color: AppColors.muted)),
            for (final u in v.ultimasDelRival)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        TagChip(
                          u.resultado == 'V' ? 'Ganó' : (u.resultado == 'D' ? 'Perdió' : 'Empate'),
                          color: u.resultado == 'V' ? AppColors.success : AppColors.silver,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(u.contra, style: AppTheme.body(size: 14))),
                        Text('${u.metodo} R${u.asalto}', style: AppTheme.label(size: 11)),
                      ],
                    ),
                    if (u.tacticas.isNotEmpty)
                      Row(
                        children: [
                          for (final t in u.tacticas)
                            Padding(
                              padding: const EdgeInsets.only(right: 8, top: 3),
                              child: Tx(
                                t == null ? '—' : nombreDeTactica(Tactic.values[kTacticas.indexOf(t)]),
                                style: AppTheme.body(size: 12, color: AppColors.muted),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _final() {
    final VistaPelea v = _v!;
    final String r = v.miResultado ?? 'E';
    final EstadoOnline a = widget.antes;
    final EstadoOnline? d = _despues;
    final Color color = r == 'V' ? AppColors.gold : (r == 'D' ? AppColors.danger : AppColors.silver);
    return ConfettiOverlay(
      trigger: r == 'V',
      child: MarcoOnline(
        titulo: _esRepeticion ? 'Repetición' : 'Resultado',
        atras: false,
        noche: true,
        piel: r == 'V' ? null : (r == 'D' ? Marca.sangre : AppColors.borderStrong),
        abajo: CtaButton(label: 'Continuar', onPressed: () => Navigator.pop(context)),
        hijos: [
          Center(
            child: TituloMarca(
              // Quien mira una pelea ajena no gana ni pierde.
              r == 'E' ? 'EMPATE' : (_esRepeticion ? 'GANA' : (r == 'V' ? 'VICTORIA' : 'DERROTA')),
              size: 54,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Center(child: CintaMarca('${v.metodo} · R${v.asalto}', size: 16, color: color)),
          const SizedBox(height: 18),
          // Arriba queda quien gana; en el empate, tú.
          Center(
            child: FighterMark(
              r == 'D' ? v.rival : v.yo,
              color: r == 'D' ? AppTheme.rival : AppTheme.skin.ink,
              size: 118,
            ),
          ),
          const SizedBox(height: 10),
          Center(child: Text(r == 'D' ? v.rival : v.yo, style: AppTheme.display(size: 24))),
          const SizedBox(height: 16),
          if (v.tipo == 'guerra' && !_esRepeticion) ...[
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < 3; i++)
                    Icon(
                      i < _estrellas(v) ? Icons.star : Icons.star_border,
                      size: 44,
                      color: i < _estrellas(v) ? AppColors.gold : AppColors.faint,
                    ),
                ],
              ),
            ),
            Tx('Estrellas para tu gimnasio', textAlign: TextAlign.center, style: AppTheme.body(size: 13)),
            const SizedBox(height: 12),
          ],
          if (v.tipo == 'reto' && !_esRepeticion)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Tx(
                'Reto entre amigos: no cambian tus puntos.',
                textAlign: TextAlign.center,
                style: AppTheme.body(size: 13, color: AppColors.silver),
              ),
            ),
          if (d != null && d.division != a.division) Ascenso(antes: a.division, ahora: d.division),
          if (_resultado != null && _resultado!.fotogramas.isNotEmpty)
            DatosDePelea(titulo: 'La pelea en datos', fotogramas: _resultado!.fotogramas, soyB: v.soyB),
          if (!_esRepeticion) ...[
            GhostButton(
              key: const Key('compartirPelea'),
              label: 'Compartir la pelea',
              icon: Icons.share,
              onPressed: _compartir,
            ),
            const SizedBox(height: 12),
          ],
          if (d != null && v.tipo != 'reto')
            PanelCard(
              etiqueta: 'Lo que te llevas',
              children: [
                Row(
                  children: [
                    const Icon(Icons.bolt, color: AppColors.gold),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Tx('+${d.monedas - a.monedas} puntos de entrenamiento', style: AppTheme.body(size: 16)),
                    ),
                  ],
                ),
                if (v.tipo == 'liga' && d.division == a.division && d.marca > a.marca) ...[
                  const SizedBox(height: 10),
                  const Center(child: CintaMarca('MEJORA DESBLOQUEADA', size: 14)),
                ],
                if (v.tipo == 'liga') const SizedBox(height: 12),
                if (v.tipo == 'liga')
                  Row(
                    children: [
                      EscudoDivision(d.division, lado: 52),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Tx(
                              d.division > a.division
                                  ? '¡Subes a ${traducir(kNombreDeDivision[d.division - 1])}!'
                                  : d.division < a.division
                                  ? 'Bajas a ${traducir(kNombreDeDivision[d.division - 1])}.'
                                  : a.peleaPorElAscenso && d.puntos < a.puntos
                                  ? 'No has subido: te quedas en ${d.puntos}.'
                                  : 'Puntos de división: de ${a.puntos} a ${d.puntos}',
                              style: d.division == a.division
                                  ? AppTheme.body(size: 14)
                                  : AppTheme.display(size: 19, color: color),
                            ),
                            const SizedBox(height: 6),
                            // La barra se llena o se vacía delante de ti.
                            TweenAnimationBuilder<double>(
                              tween: Tween(
                                begin: d.division == a.division && d.meta != null ? a.puntos / d.meta! : 0,
                                end: d.meta == null ? 1 : d.puntos / d.meta!,
                              ),
                              duration: AppMotion.of(context, AppMotion.lectura),
                              curve: AppMotion.enter,
                              builder: (context, p, _) =>
                                  GlowBar(value: p, color: kColorDeDivision[d.division - 1].$1, height: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// El reloj en su octógono. Sin [parte], solo cuenta.
class _Reloj extends StatelessWidget {
  const _Reloj({required this.texto, required this.parte, required this.color, this.lado = 96});

  final String texto;
  final double? parte;
  final Color color;
  final double lado;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: lado,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: parte?.clamp(0.0, 1.0),
            strokeWidth: 6,
            color: color,
            backgroundColor: AppColors.border,
          ),
          Center(
            child: Text(
              texto,
              style: AppTheme.stat(size: lado * 0.38, color: color),
            ),
          ),
        ],
      ),
    ),
  );
}
