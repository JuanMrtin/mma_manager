/// De buscar rival al resultado. Cada dos segundos pregunta cómo va la pelea;
/// cuando hay un asalto calculado lo enseña, y entre asaltos deja elegir.
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../esquina.dart';
import '../../fight_engine.dart';
import '../../theme/app_theme.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../dibujo/escena.dart' show AsaltoEnJaula;
import '../guion_pelea.dart';
import '../pelea_online.dart';
import '../red.dart';
import '../relato.dart';
import 'comun.dart';

class PeleaOnline extends StatefulWidget {
  const PeleaOnline({super.key, required this.servicio, required this.antes});

  final ServicioOnline servicio;

  /// Cómo estabas antes de buscar, para decir lo que has ganado.
  final EstadoOnline antes;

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

  @override
  void initState() {
    super.initState();
    _pulso = Timer.periodic(const Duration(seconds: 1), (_) => _latido());
  }

  @override
  void dispose() {
    _pulso?.cancel();
    super.dispose();
  }

  void _latido() {
    _segundos++;
    final VistaPelea? v = _v;
    // Cada 2 s basta; buscando, cada 3 como pide el servidor.
    if (_segundos % (_id == null ? 3 : 2) == 0) _preguntar();
    // Si se acaba el tiempo y no has confirmado, va lo que tengas marcado.
    if (v != null && !v.resuelta && !_viendo && _enviado != v.asaltoActual &&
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
    if (_id == null || _acabada) return nav.pop();
    final bool si = await preguntar(context, 'Salir de la pelea',
        'La pelea sigue sin ti: la máquina decide por ti y el resultado cuenta.',
        si: 'Salir', no: 'Me quedo', peligro: true);
    if (si && mounted) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _id == null || _acabada,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _salir();
      },
      child: _viendo ? _jaula() : (_acabada ? _final() : (_v == null ? _buscando() : _rincon())),
    );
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
              _viendo = false;
            });
            _preguntar();
          },
        ),
      ),
    );
  }

  Widget _buscando() {
    return MarcoOnline(
      titulo: 'Buscando rival',
      atras: false,
      abajo: GhostButton(label: 'Cancelar', onPressed: () => Navigator.pop(context)),
      hijos: [
        const SizedBox(height: 60),
        const Center(child: CircularProgressIndicator()),
        const SizedBox(height: 24),
        Center(child: Text('$_segundos s', style: AppTheme.stat(size: 30))),
        const SizedBox(height: 12),
        Tx(
          widget.servicio.practica
              ? 'Práctica: rival controlado por la máquina.'
              : 'Si en 30 segundos no hay nadie buscando, pelearás contra un peleador guardado.',
          textAlign: TextAlign.center,
          style: AppTheme.body(size: 14, color: AppColors.muted),
        ),
        if (_fallo != null) Tx(textoDelError(_fallo!), textAlign: TextAlign.center, style: AppTheme.body(size: 14)),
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
        Row(children: [
          Expanded(child: Text(v.yo, style: AppTheme.display(size: 18, color: AppColors.cornerRed))),
          Text('$quedan', style: AppTheme.stat(size: 34, color: quedan <= 5 ? AppColors.danger : AppColors.gold)),
          Expanded(
            child: Text(v.rival,
                textAlign: TextAlign.end, style: AppTheme.display(size: 18, color: AppColors.cornerBlue)),
          ),
        ]),
        const SizedBox(height: 12),
        PanelCard(etiqueta: 'Táctica', children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in Tactic.values)
              ChipCinta(nombreDeTactica(t),
                  elegida: t == _tactica, onTap: enviado ? null : () => setState(() => _tactica = t)),
          ]),
        ]),
        PanelCard(etiqueta: 'Tu esquina', children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in ConsejoDeEsquina.values)
              ChipCinta(nombreDelConsejo(c),
                  elegida: c == _consejo, onTap: enviado ? null : () => setState(() => _consejo = c)),
          ]),
          const SizedBox(height: 8),
          Tx(descripcionDelConsejo(_consejo), style: AppTheme.body(size: 13, color: AppColors.muted)),
        ]),
        PanelCard(etiqueta: 'Tu rival', children: [
          Tx(nombreDelEstilo(v.estiloRival), style: AppTheme.body(size: 15)),
          const SizedBox(height: 6),
          if (v.ultimasDelRival.isEmpty)
            Tx('Sin peleas que estudiar.', style: AppTheme.body(size: 13, color: AppColors.muted)),
          for (final u in v.ultimasDelRival)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  TagChip(u.resultado == 'V' ? 'Ganó' : (u.resultado == 'D' ? 'Perdió' : 'Empate'),
                      color: u.resultado == 'V' ? AppColors.success : AppColors.silver),
                  const SizedBox(width: 8),
                  Expanded(child: Text(u.contra, style: AppTheme.body(size: 14))),
                  Text('${u.metodo} R${u.asalto}', style: AppTheme.label(size: 11)),
                ]),
                if (u.tacticas.isNotEmpty)
                  Row(children: [
                    for (final t in u.tacticas)
                      Padding(
                        padding: const EdgeInsets.only(right: 8, top: 3),
                        child: Tx(t == null ? '—' : nombreDeTactica(Tactic.values[kTacticas.indexOf(t)]),
                            style: AppTheme.body(size: 12, color: AppColors.muted)),
                      ),
                  ]),
              ]),
            ),
        ]),
      ],
    );
  }

  Widget _final() {
    final VistaPelea v = _v!;
    final String r = v.miResultado ?? 'E';
    final EstadoOnline a = widget.antes;
    final EstadoOnline? d = _despues;
    return MarcoOnline(
      titulo: 'Resultado',
      atras: false,
      abajo: CtaButton(label: 'Continuar', onPressed: () => Navigator.pop(context)),
      hijos: [
        const SizedBox(height: 24),
        Center(
          child: Tx(
            r == 'V' ? 'VICTORIA' : (r == 'D' ? 'DERROTA' : 'EMPATE'),
            style: AppTheme.display(
                size: 44, color: r == 'V' ? AppColors.gold : (r == 'D' ? AppColors.danger : AppColors.silver)),
          ),
        ),
        Center(child: Text('${v.metodo} · R${v.asalto}', style: AppTheme.stat(size: 22))),
        const SizedBox(height: 24),
        if (d != null)
          PanelCard(etiqueta: 'Lo que te llevas', children: [
            Tx('+${d.monedas - a.monedas} puntos de entrenamiento', style: AppTheme.body(size: 16)),
            const SizedBox(height: 6),
            Tx(
              d.division > a.division
                  ? '¡Subes a ${kNombreDeDivision[d.division - 1]}!'
                  : d.division < a.division
                      ? 'Bajas a ${kNombreDeDivision[d.division - 1]}.'
                      : 'Puntos de división: de ${a.puntos} a ${d.puntos}',
              style: AppTheme.body(size: 16),
            ),
          ]),
      ],
    );
  }
}
