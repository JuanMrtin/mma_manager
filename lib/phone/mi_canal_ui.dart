// Tu canal dentro de Tubo (lib/mi_canal.dart).
import 'package:flutter/material.dart';

import '../manager.dart';
import '../mi_canal.dart';
import '../sfx_service.dart';
import '../theme/app_theme.dart';
import '../videos.dart' show cifraDeVideo, haceCuanto;
import '../widgets/kit.dart' show fmtDinero;
import '../widgets/tx.dart';
import 'estilo_apps.dart';

class PaginaMiCanal extends StatefulWidget {
  final Manager manager;
  final VoidCallback? alCambiar;
  const PaginaMiCanal({super.key, required this.manager, this.alCambiar});

  @override
  State<PaginaMiCanal> createState() => _PaginaMiCanalState();
}

class _PaginaMiCanalState extends State<PaginaMiCanal> {
  String _aviso = '';
  int? _abierto;

  Manager get m => widget.manager;

  TextStyle _estilo(double size, {Color color = VideoColors.texto, FontWeight weight = FontWeight.w400}) =>
      AppTheme.body(size: size, color: color, weight: weight, height: 1.3);

  void _cambia(VoidCallback f) {
    setState(f);
    widget.alCambiar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final MiCanal? c = m.miCanal;
    final int hoy = m.diaAbsoluto;
    return Scaffold(
      backgroundColor: VideoColors.fondo,
      appBar: AppBar(
        backgroundColor: VideoColors.fondo,
        foregroundColor: VideoColors.texto,
        title: Tx('Tu canal', style: _estilo(17, weight: FontWeight.w700)),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(14, 8, 14, 24 + MediaQuery.paddingOf(context).bottom),
        children: c == null
            ? [
                Tx('Abre tu canal: sube vídeos de tu día a día, gana suscriptores y algo de dinero.', style: _estilo(14)),
                const SizedBox(height: 14),
                _boton('Crear mi canal', Icons.add_circle_outline, () {
                  _cambia(() => m.crearMiCanal());
                  sfx(Sfx.success);
                }, const Key('crearCanal')),
              ]
            : [
                Text(m.currentFighter.name, style: _estilo(20, weight: FontWeight.w800)),
                const SizedBox(height: 4),
                Tx('${cifraDeVideo(c.suscriptores)} suscriptores', style: _estilo(13, color: VideoColors.secundario)),
                Tx('Ganado con el canal: ${fmtDinero(c.ganado)}', style: _estilo(13, color: VideoColors.secundario)),
                const SizedBox(height: 16),
                Tx('Subir un vídeo · te quedan ${m.videosQuedanEsteMes} este mes', style: _estilo(14, weight: FontWeight.w700)),
                const SizedBox(height: 8),
                for (final t in TipoDeVideoTuyo.values) ...[
                  _boton(
                    kNombreDelVideoTuyo[t]!,
                    _iconoDe(t),
                    m.porQueNoSubir(t) != null
                        ? null
                        : () => _cambia(() {
                              _aviso = m.subirVideo(t);
                              sfx(Sfx.success);
                            }),
                    Key('subir_${t.name}'),
                    nota: m.porQueNoSubir(t),
                  ),
                  const SizedBox(height: 8),
                ],
                if (_aviso.isNotEmpty) Tx(_aviso, style: _estilo(13, color: VideoColors.enlace)),
                const SizedBox(height: 12),
                for (final v in c.videos) _fila(v, hoy),
              ],
      ),
    );
  }

  IconData _iconoDe(TipoDeVideoTuyo t) => switch (t) {
        TipoDeVideoTuyo.entreno => Icons.fitness_center,
        TipoDeVideoTuyo.campamento => Icons.event_note,
        TipoDeVideoTuyo.reaccion => Icons.play_circle_outline,
        TipoDeVideoTuyo.preguntas => Icons.question_answer_outlined,
      };

  Widget _boton(String texto, IconData icono, VoidCallback? alTocar, Key key, {String? nota}) => Opacity(
        opacity: alTocar == null ? 0.5 : 1,
        child: GestureDetector(
          key: key,
          behavior: HitTestBehavior.opaque,
          onTap: alTocar,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            color: VideoColors.chip,
            child: Row(children: [
              Icon(icono, size: 20, color: VideoColors.texto),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Tx(texto, style: _estilo(14, weight: FontWeight.w600)),
                  if (nota != null) Tx(nota, style: _estilo(11.5, color: VideoColors.secundario)),
                ]),
              ),
            ]),
          ),
        ),
      );

  Widget _fila(VideoTuyo v, int hoy) {
    final bool abierto = _abierto == v.numero;
    return GestureDetector(
      key: Key('video_tuyo_${v.numero}'),
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _abierto = abierto ? null : v.numero),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 96,
              height: 56,
              alignment: Alignment.center,
              color: VideoColors.superficie,
              child: Icon(_iconoDe(v.tipo), color: VideoColors.marca, size: 26),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(v.titulo, style: _estilo(14, weight: FontWeight.w600)),
                Tx('${cifraDeVideo(v.visitasA(hoy))} visitas · ${haceCuanto(hoy - v.dia)}',
                    style: _estilo(12, color: VideoColors.secundario)),
              ]),
            ),
          ]),
          if (abierto)
            for (final co in v.comentarios)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.account_circle, size: 18, color: VideoColors.secundario),
                  const SizedBox(width: 6),
                  Expanded(child: Tx(co, style: _estilo(12.5))),
                ]),
              ),
        ]),
      ),
    );
  }
}
