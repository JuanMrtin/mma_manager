// Lo que te han dado, en pantalla: cómo te conocen, los honores de tu país con lo
// que miran, los premios y los salones, los libros de cada deporte y la selección.
// Lo que se enseña sale de lib/honores.dart y lib/seleccion.dart.
// (test/universo_pantalla_test.dart)
import 'package:flutter/material.dart';

import '../deportes_de_la_partida.dart';
import '../deportes_screen.dart' show iconoDeDeporte;
import '../disciplinas.dart';
import '../fighter.dart' show cifraCorta;
import '../honores.dart';
import '../manager.dart';
import '../memoria.dart';
import '../seleccion.dart';
import '../theme/app_theme.dart';
import '../universo.dart';
import 'glow_bar.dart';
import 'imagenes_apps.dart';
import 'kit.dart';
import 'tx.dart';

IconData iconoDeHonor(TipoDeHonor t) => switch (t) {
      TipoDeHonor.deporte => Icons.emoji_events,
      TipoDeHonor.prensa => Icons.newspaper,
      TipoDeHonor.pais => Icons.military_tech,
      TipoDeHonor.publico => Icons.favorite,
      TipoDeHonor.salon => Icons.account_balance,
      TipoDeHonor.homenaje => Icons.location_city,
    };

Widget _nota(String s, {double arriba = 6, Color color = AppColors.silver}) =>
    Padding(padding: EdgeInsets.only(top: arriba), child: Tx(s, style: AppTheme.body(size: 13, color: color, height: 1.35)));

/// La página de los honores, dentro de la vitrina.
List<Widget> paginaDeHonores(Manager m) {
  final pilares = m.tusPilares;
  final dados = [for (final h in m.honores.reversed) if (!h.finalista) h], casi = [for (final h in m.honores.reversed) if (h.finalista) h];
  final Escalon? sig = m.siguienteEscalon;
  final mandado = m.dondeHasMandado;
  final deportes = [
    ...mandado,
    for (final f in m.deportesTocados) if (f.total > 0 && !mandado.contains(f.deporte)) f.deporte,
  ];
  return [
    if (!m.entrenando) PanelCard(
      key: const Key('comoTeConocen'),
      etiqueta: 'Cómo te conocen',
      icono: Icons.public,
      foto: Escena.celebra,
      fotoClave: 'honores${m.tuId}',
      children: [
        Tx(m.comoTeConocen, style: AppTheme.display(size: 22, color: AppColors.gold)),
        _nota('Ganar y que te conozcan no es lo mismo. Te siguen ${cifraCorta(m.currentFighter.socialMediaFollowers)} personas.', arriba: 2),
      ],
    ),
    PanelCard(
      key: const Key('loQueMiraTuPais'),
      etiqueta: 'Lo que mira tu país',
      icono: Icons.military_tech,
      extra: m.tuEscalon == null ? null : '${m.tuEscalon!.index + 1}/${Escalon.values.length}',
      children: [
        for (final p in Pilar.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(p.titulo, style: AppTheme.body(size: 13, weight: FontWeight.w600)),
              const SizedBox(height: 3),
              GlowBar(value: (pilares[p] ?? 0) / 100, color: (pilares[p] ?? 0) >= 60 ? AppColors.gold : AppTheme.skin.ink, height: 6),
            ]),
          ),
        if (sig == null)
          _nota('No hay nada más alto que darte.', color: AppColors.gold)
        else ...[
          _nota('Lo siguiente: ${m.tituloDelEscalon(sig)}.', color: AppColors.text),
          _nota('Se decide en diciembre, y no lo da un título. ${m.anosCompitiendo < sig.anos ? 'Piden al menos ${sig.anos} años compitiendo.' : m.loQueFalta.isEmpty ? 'Hoy no hay nada flojo.' : 'Lo más flojo hoy: ${m.loQueFalta.first.titulo.toLowerCase()}. ${m.loQueFalta.first.texto}'}', arriba: 2),
        ],
      ],
    ),
    PanelCard(
      key: const Key('losHonores'),
      etiqueta: 'Reconocimientos',
      icono: Icons.workspace_premium,
      acento: dados.isEmpty ? null : AppColors.gold,
      extra: dados.isEmpty ? null : '${dados.length}',
      children: [
        if (dados.isEmpty) const EmptyNote(icono: Icons.workspace_premium, texto: 'Todavía nadie te ha dado nada que no fuera un cinturón.'),
        for (final h in dados) _Honor(h),
      ],
    ),
    if (casi.isNotEmpty)
      SeccionPlegable(
        key: const Key('casiHonores'),
        id: 'casiHonores',
        titulo: 'Los que se llevaron otros',
        icono: Icons.event_seat,
        resumen: '${casi.length}',
        children: [for (final h in casi) _Honor(h)],
      ),
    for (final d in deportes.take(4))
      if (m.librosDe(d) case final l when l.isNotEmpty)
        PanelCard(
          key: Key('libros_${d.name}'),
          etiqueta: 'Los récords: ${disciplina(d).nombre}',
          icono: iconoDeDeporte(d),
          acento: l.any((x) => x.tuyo) ? AppColors.gold : null,
          children: [
            for (final x in l)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 44, child: Tx(x.cifra, style: AppTheme.display(size: 20, color: x.tuyo ? AppColors.gold : AppColors.text))),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(x.quien, style: AppTheme.body(size: 14, weight: FontWeight.w600, color: x.tuyo ? AppColors.gold : AppColors.text)),
                      Tx(x.que, style: AppTheme.body(size: 12, color: AppColors.muted)),
                    ]),
                  ),
                ]),
              ),
          ],
        ),
  ];
}

class _Honor extends StatelessWidget {
  final Honor h;
  const _Honor(this.h);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(iconoDeHonor(h.tipo), size: 22, color: h.finalista || h.rechazado ? AppColors.muted : AppColors.gold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(h.titulo, style: AppTheme.body(size: 14, weight: FontWeight.w600)),
              Tx(h.rechazado ? 'Dijiste que no.' : '${h.motivo}.', style: AppTheme.body(size: 12.5, color: h.rechazado ? AppColors.warning : AppColors.silver)),
            ]),
          ),
          const SizedBox(width: 8),
          Tx('${h.cuando ~/ 12}', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
        ]),
      );
}

/// Tu selección: en qué puesto vas en tu país y qué falta para Los Juegos.
class PanelDeLaSeleccion extends StatelessWidget {
  final Manager m;
  final Deporte d;
  const PanelDeLaSeleccion({super.key, required this.m, required this.d});

  @override
  Widget build(BuildContext context) {
    final l = m.compatriotas(d);
    final int p = m.puestoEnTuPais(d);
    final int ano = proximosJuegos(m.year, m.month);
    final ViaDePlaza? plaza = m.plazaPara(d);
    final x = disciplina(d);
    final med = m.medallasConTuPais;
    return PanelCard(
      key: const Key('seleccion'),
      etiqueta: 'Tu selección',
      icono: Icons.flag,
      extra: m.paisDelJugador,
      acento: plaza != null ? AppColors.gold : null,
      children: [
        Tx(p == 1 ? 'Hoy vas el primero de tu peso' : p == 2 ? 'Hoy vas el segundo de tu peso' : 'Hoy hay ${p - 1} por delante en tu peso', style: AppTheme.display(size: 17)),
        _nota('A un continental o a un mundial van dos por país. A Los Juegos, uno.', arriba: 2),
        for (final (i, a) in l.take(3).indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 8 : 4),
            child: Row(children: [
              Expanded(child: Tx(a.nombre, style: AppTheme.body(size: 13))),
              Tx('${a.record}  ·  ${a.edad(m.year)} años', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            ]),
          ),
        if (l.isEmpty) _nota('No hay nadie más de tu país en tu categoría.'),
        if (med.any((n) => n > 0)) _nota('Medallas con tu país: ${med[0]} de oro, ${med[1]} de plata y ${med[2]} de bronce.', color: AppColors.gold),
        if (x.olimpico) ...[
          const Divider(height: 20, color: AppColors.border),
          Tx('Los Juegos de $ano', style: AppTheme.display(size: 16, color: plaza != null ? AppColors.gold : AppColors.text)),
          if (plaza != null)
            _nota('Tienes la plaza. ${plaza.texto}.', arriba: 2, color: AppColors.gold)
          else ...[
            _nota('Con una de estas cosas basta. Que te conozca mucha gente no cuenta.', arriba: 2),
            for (final r in m.caminoALosJuegos(d))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(r.tienes ? Icons.check_box : Icons.check_box_outline_blank, size: 17, color: r.tienes ? AppColors.success : AppColors.muted),
                  const SizedBox(width: 7),
                  Expanded(child: Tx(r.que, style: AppTheme.body(size: 13, color: r.tienes ? AppColors.text : AppColors.silver))),
                ]),
              ),
          ],
        ],
      ],
    );
  }
}
