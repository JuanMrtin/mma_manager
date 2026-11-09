// Cuando una pelea va a las tarjetas. Dos piezas:
//
//  - `LecturaDecision`: el momento en que se leen, una tarjeta tras otra y el
//    veredicto al final. Cualquier toque la lleva al final y con "reducir
//    movimiento" aparece ya entera.
//  - `TarjetaOficial`: la cartulina, con cada asalto de cada juez.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../fight_engine.dart';
import '../fighter.dart';
import '../judges.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import 'kit.dart';

String _corto(String nombre) => nombre.trim().split(RegExp(r'\s+')).last;
String _apellido(String nombre) => _corto(nombre).toUpperCase();

class LecturaDecision extends StatefulWidget {
  final FightEngine engine;
  final Fighter yo;
  final Fighter rival;
  final VoidCallback alTerminar;

  const LecturaDecision({
    super.key,
    required this.engine,
    required this.yo,
    required this.rival,
    required this.alTerminar,
  });

  @override
  State<LecturaDecision> createState() => _LecturaDecisionState();
}

class _LecturaDecisionState extends State<LecturaDecision> {
  /// Una tarjeta por paso y el veredicto después.
  static const int _fin = 4;

  int _paso = 0;
  bool _arrancada = false;
  Timer? _reloj;

  FightEngine get _e => widget.engine;
  bool get _leida => _paso >= _fin;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_arrancada) return;
    _arrancada = true;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _paso = _fin;
      _sonarVeredicto();
      return;
    }
    _reloj = Timer.periodic(AppMotion.lectura, (_) => _avanzar());
  }

  @override
  void dispose() {
    _reloj?.cancel();
    super.dispose();
  }

  void _avanzar() {
    if (!mounted || _leida) return;
    setState(() => _paso++);
    if (_leida) {
      _reloj?.cancel();
      _sonarVeredicto();
    } else {
      sfx(Sfx.tick);
    }
  }

  void _saltar() {
    if (_leida) {
      widget.alTerminar();
      return;
    }
    _reloj?.cancel();
    setState(() => _paso = _fin);
    _sonarVeredicto();
  }

  void _sonarVeredicto() {
    if (_e.wonBy(widget.yo)) {
      sfx(Sfx.success);
      Haptics.exito();
    } else {
      sfx(Sfx.bellEnd);
    }
  }

  @override
  Widget build(BuildContext context) {
    final int asaltos = _e.asaltos.length;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _saltar,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('A LAS TARJETAS', style: AppTheme.display(size: 40, color: AppColors.gold)),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.yo.name} contra ${widget.rival.name}, tras $asaltos asaltos. '
                    'Esto es lo que han visto los jueces.',
                    style: AppTheme.body(size: 13.5, color: AppColors.silver),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  for (int j = 0; j < _e.jueces.length; j++) _tarjeta(j),
                  const SizedBox(height: AppSpace.sm),
                  _aparece(_leida, _veredicto()),
                ]),
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            CtaButton(
              label: _leida ? 'Ver la tarjeta oficial' : 'Saltar',
              siguiente: true,
              onPressed: _saltar,
            ),
          ]),
        ),
      ),
    );
  }

  Widget _aparece(bool visible, Widget hijo) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: AppMotion.of(context, AppMotion.quick),
      child: hijo,
    );
  }

  Widget _tarjeta(int j) {
    final int a = _e.judgeScoresA[j];
    final int b = _e.judgeScoresB[j];
    final Color color = !_leida
        ? AppColors.chalk
        : (a > b ? AppTheme.skin.ink : (b > a ? AppTheme.rival : AppColors.silver));
    final String para = a > b
        ? _apellido(widget.yo.name)
        : (b > a ? _apellido(widget.rival.name) : 'EMPATE');

    return _aparece(
      _paso > j,
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_e.jueces[j].nombre.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.display(size: 17)),
              Text(_e.jueces[j].perfil,
                  maxLines: 2,
                  style: AppTheme.body(size: 12, color: AppColors.muted)),
            ]),
          ),
          const SizedBox(width: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 96),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              // Como lo lee el anunciador: la nota sin decir de quién es.
              Text('${max(a, b)}-${min(a, b)}', style: AppTheme.stat(size: 32, color: color)),
              Text(_leida ? para : ' ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.label(size: 9.5, color: color)),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _veredicto() {
    final bool empate = _e.isDraw;
    final Fighter? ganador = _e.fightWinner;
    final Color color = empate
        ? AppColors.silver
        : (_e.wonBy(widget.yo) ? AppTheme.skin.ink : AppTheme.rival);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(height: 1, color: AppColors.borderStrong),
      const SizedBox(height: AppSpace.md),
      Text(_e.detalleFinal.toUpperCase(), style: AppTheme.display(size: 24, color: AppColors.chalk)),
      const SizedBox(height: 2),
      Text(empate ? 'NADIE SE LLEVA LA PELEA' : (ganador?.name.toUpperCase() ?? ''),
          maxLines: 2,
          style: AppTheme.display(size: 38, color: color).copyWith(height: 1.05)),
    ]);
  }
}

/// La cartulina: una columna por juez con sus notas de cada asalto.
class TarjetaOficial extends StatelessWidget {
  final FightEngine engine;
  final Fighter yo;
  final Fighter rival;

  const TarjetaOficial({super.key, required this.engine, required this.yo, required this.rival});

  @override
  Widget build(BuildContext context) {
    final List<Falta> puntos =
        engine.faltas.where((f) => f.castigo == CastigoFalta.punto).toList();

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (engine.decisionPolemica) _polemica(),
      OctaCard(
        padding: EdgeInsets.zero,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _cabecera(),
          for (int r = 0; r < engine.roundScoresA.length; r++) _filaAsalto(r),
          _filaTotal(),
        ]),
      ),
      const SizedBox(height: 8),
      for (final Falta f in puntos)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            'Asalto ${f.asalto}: un punto menos para ${_corto(f.deA ? yo.name : rival.name)} '
            'por ${f.tipo.nombre}, en las tres tarjetas.',
            style: AppTheme.body(size: 12, color: AppColors.warning),
          ),
        ),
      for (final Juez j in engine.jueces)
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text('${j.apellido}: ${j.perfil.toLowerCase()}',
              style: AppTheme.body(size: 11.5, color: AppColors.muted)),
        ),
      const SizedBox(height: AppSpace.md),
      _prensa(),
    ]);
  }

  static const double _anchoAsalto = 34;

  Widget _columnasJueces(Widget Function(int j) celda) {
    return Row(children: [
      for (int j = 0; j < engine.jueces.length; j++)
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              border: j == 0 ? null : const Border(left: BorderSide(color: AppColors.border)),
            ),
            child: celda(j),
          ),
        ),
    ]);
  }

  Widget _cabecera() {
    return Container(
      color: AppColors.cardHigh,
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        const SizedBox(width: _anchoAsalto),
        Expanded(
          child: _columnasJueces(
            (j) => Column(children: [
              Text(engine.jueces[j].apellido.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.display(size: 12.5, spacing: 0.3)),
              const SizedBox(height: 2),
              Row(children: [
                Expanded(child: _esquina(_apellido(yo.name), AppTheme.skin.ink)),
                Expanded(child: _esquina(_apellido(rival.name), AppTheme.rival)),
              ]),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _esquina(String nombre, Color color) {
    return Text(nombre.substring(0, min(3, nombre.length)),
        textAlign: TextAlign.center,
        style: AppTheme.label(size: 8.5, color: color));
  }

  Widget _filaAsalto(int r) {
    final List<int> notasA = engine.roundScoresA[r];
    final List<int> notasB = engine.roundScoresB[r];
    return Container(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.border))),
      child: Row(children: [
        SizedBox(
          width: _anchoAsalto,
          child: Text('R${r + 1}',
              textAlign: TextAlign.center, style: AppTheme.label(size: 10)),
        ),
        Expanded(
          child: _columnasJueces(
            (j) => Row(children: [
              Expanded(child: _nota(notasA[j], notasB[j], AppTheme.skin.ink)),
              Expanded(child: _nota(notasB[j], notasA[j], AppTheme.rival)),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _nota(int propia, int ajena, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text('$propia',
          textAlign: TextAlign.center,
          style: AppTheme.stat(size: 16, color: propia > ajena ? color : AppColors.faint)),
    );
  }

  Widget _filaTotal() {
    return Container(
      color: AppColors.chalk,
      child: Row(children: [
        SizedBox(
          width: _anchoAsalto,
          child: Text('TOT',
              textAlign: TextAlign.center, style: AppTheme.label(size: 10, color: AppColors.bg)),
        ),
        Expanded(
          child: _columnasJueces((j) {
            final int a = engine.judgeScoresA[j];
            final int b = engine.judgeScoresB[j];
            return Row(children: [
              Expanded(child: _total(a, b)),
              Expanded(child: _total(b, a)),
            ]);
          }),
        ),
      ]),
    );
  }

  Widget _total(int propio, int ajeno) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Text('$propio',
          textAlign: TextAlign.center,
          style: AppTheme.stat(size: 18, color: propio >= ajeno ? AppColors.bg : AppColors.muted)),
    );
  }

  /// El voto de la prensa, medio a medio.
  Widget _prensa() {
    final int tuyos = engine.prensaA;
    final int suyos = engine.prensaB;
    final int tablas = engine.prensaTablas;
    final String lectura = tablas > max(tuyos, suyos)
        ? '$tablas de ${FightEngine.medios} medios lo ven empate'
        : (tuyos == suyos
            ? 'La prensa no se pone de acuerdo'
            : '${max(tuyos, suyos)} de ${FightEngine.medios} medios con '
                '${_corto(tuyos > suyos ? yo.name : rival.name)}');

    Widget marca(Color c) => Expanded(
          child: Container(
            height: 8,
            margin: const EdgeInsets.only(right: 3),
            color: c,
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('LA PRENSA', style: AppTheme.label(size: 10)),
      const SizedBox(height: 4),
      Text(lectura, style: AppTheme.body(size: 13.5, color: AppColors.chalk)),
      const SizedBox(height: 6),
      Row(children: [
        for (int i = 0; i < tuyos; i++) marca(AppTheme.skin.ink),
        for (int i = 0; i < tablas; i++) marca(AppColors.faint),
        for (int i = 0; i < suyos; i++) marca(AppTheme.rival),
      ]),
    ]);
  }

  Widget _polemica() {
    final bool robado = !engine.wonBy(yo);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: ShapeDecoration(
        color: AppColors.danger.withValues(alpha: 0.12),
        shape: CorteBorder(
            cut: AppCut.small, side: BorderSide(color: AppColors.danger.withValues(alpha: 0.6))),
      ),
      padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('DECISIÓN POLÉMICA', style: AppTheme.display(size: 15, color: AppColors.danger)),
        const SizedBox(height: 2),
        Text(
          robado
              ? 'Casi toda la prensa te daba ganador. Ya se habla de robo y de revancha.'
              : 'Casi toda la prensa veía ganar a ${_corto(rival.name)}. Prepárate para los abucheos.',
          style: AppTheme.body(size: 12.5, color: AppColors.silver),
        ),
      ]),
    );
  }
}
