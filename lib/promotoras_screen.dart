// Las promotoras del mundo, en pantalla: la lista y la ficha de cada una, con
// quién manda, a qué juega, cómo le va, con quién se lleva bien y mal, sus
// campeones de siempre, lo que le ha pasado y lo tuyo con ella. Aquí solo se
// pinta: lo que ocurre está en lib/promotoras_de_la_partida.dart.
//
// Su caja no se enseña en cifras: desde fuera se sabe si va bien o mal, y por qué.
import 'package:flutter/material.dart';

import 'archivo.dart';
import 'casa_screen.dart' show filaDeTuCasa;
import 'casas.dart';
import 'deportes_de_la_partida.dart';
import 'deportes_screen.dart';
import 'disciplinas.dart';
import 'fighter.dart';
import 'league.dart';
import 'manager.dart';
import 'promotoras_de_la_partida.dart';
import 'promotoras_del_mundo.dart';
import 'realismo_config.dart';
import 'theme/app_theme.dart';
import 'theme/promo_skin.dart';
import 'traduccion/traducir.dart';
import 'tu_casa.dart';
import 'tu_gente.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'widgets/por_partes.dart';

Color colorDeLaSalud(SaludDeLiga s) => switch (s) {
      SaludDeLiga.sobrada => AppColors.gold,
      SaludDeLiga.bien => AppColors.success,
      SaludDeLiga.justa => AppColors.silver,
      SaludDeLiga.enApuros => AppColors.warning,
      SaludDeLiga.enLasUltimas => AppColors.danger,
    };

/// La fila que lleva aquí desde el móvil, el ranking o tus negocios.
Widget filaDeLasPromotoras(BuildContext context, Manager m, {League? una, VoidCallback? alVolver}) =>
    m.modoDePromotoras == Modo.apagado || m.mundo.isEmpty
        ? const SizedBox.shrink()
        : FilaLinea(
            key: Key(una == null ? 'verPromotoras' : 'verTuPromotora'),
            titulo: una == null ? 'Las promotoras del mundo' : 'Por dentro',
            detalle: una == null ? 'Quién manda, cómo le va a cada una y por qué' : 'Quién manda, cómo le va y lo que recuerda de ti',
            icono: una == null ? Icons.public : Icons.domain,
            margin: const EdgeInsets.only(bottom: 10),
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => una == null ? PromotorasScreen(manager: m) : FichaDePromotora(manager: m, liga: una)));
              alVolver?.call();
            },
          );

/// Las siglas, con los colores de cada una.
class SiglasDePromotora extends StatelessWidget {
  final League liga;
  final bool cerrada;
  final double ancho;
  const SiglasDePromotora(this.liga, {super.key, this.cerrada = false, this.ancho = 56});

  @override
  Widget build(BuildContext context) {
    final PromoSkin s = PromoSkin.of(liga.acronym);
    return Container(
      width: ancho,
      height: ancho * 0.6,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: ShapeDecoration(color: cerrada ? AppColors.cardHigh : s.primary, shape: const CintaBorder()),
      child: FittedBox(
        child: Text(liga.siglas, style: AppTheme.display(size: ancho * 0.3, color: cerrada ? AppColors.muted : s.onPrimary)),
      ),
    );
  }
}

class PromotorasScreen extends StatefulWidget {
  final Manager manager;
  const PromotorasScreen({super.key, required this.manager});

  @override
  State<PromotorasScreen> createState() => _PromotorasScreenState();
}

class _PromotorasScreenState extends State<PromotorasScreen> {
  String _zona = '';

  @override
  Widget build(BuildContext context) {
    final m = widget.manager;
    final List<League> todas = m.todasLasPromotoras;
    final List<League> l = [
      for (final x in todas)
        if (_zona == 'cerradas'
            ? !m.ligaActiva(x)
            : _zona == 'tuyas'
                ? m.promotoras.contigo.containsKey(x.acronym)
                : m.ligaActiva(x) && (_zona.isEmpty || zonaDeLaLiga(x.region) == _zona))
          x,
    ];
    Widget chip(String clave, String texto) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChipCinta(texto, key: Key('zona_$clave'), elegida: _zona == clave, onTap: () => setState(() => _zona = clave)),
        );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, right: 14),
            child: Row(children: [
              IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, color: AppColors.text),
                tooltip: traducir('Volver'),
              ),
              const Expanded(
                child: CabeceraConFoto('Promotoras',
                    subtitulo: 'Quién manda y cómo le va', foto: Escena.pabellon, clave: 'promotoras', baja: true),
              ),
            ]),
          ),
          SizedBox(
            height: 50,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 8, 8, 6), children: [
              chip('', 'Todas'),
              if (m.promotoras.contigo.isNotEmpty) chip('tuyas', 'Donde peleaste'),
              for (final z in kMinimoPorZona.keys) chip(z, z),
              if (todas.any((x) => !m.ligaActiva(x))) chip('cerradas', 'Cerradas'),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              key: Key('lista_$_zona'),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              itemCount: l.length,
              itemBuilder: (_, i) => _fila(m, l[i]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _fila(Manager m, League l) {
    final PromotoraViva? p = m.promotoraDe(l);
    if (p == null) return const SizedBox.shrink();
    final bool abierta = m.ligaActiva(l), tuya = m.currentLeague?.acronym == l.acronym;
    final SaludDeLiga s = saludDe(p);
    return OctaCard(
      key: Key('promo_${l.acronym}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(11, 11, 13, 11),
      border: tuya ? AppTheme.skin.primary : null,
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FichaDePromotora(manager: m, liga: l)));
        if (mounted) setState(() {});
      },
      child: Row(children: [
        SiglasDePromotora(l, cerrada: !abierta),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(l.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 14, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Tx(tuya ? '${traducir('Peleas aquí')}  ·  ${traducir(nombreDeLaEstrategia(p.estrategia))}' : '${traducir(l.region)}  ·  ${traducir(nombreDeLaEstrategia(p.estrategia))}',
                maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: tuya ? AppTheme.skin.ink : AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${l.prestige}', style: AppTheme.stat(size: 17, color: abierta ? AppColors.text : AppColors.muted)),
          Tx(abierta ? nombreDeLaSalud(s) : 'Cerrada',
              style: AppTheme.body(size: 11, color: abierta ? colorDeLaSalud(s) : AppColors.muted, weight: FontWeight.w600)),
        ]),
      ]),
    );
  }
}

/// Una promotora, entera.
class FichaDePromotora extends StatefulWidget {
  final Manager manager;
  final League liga;
  const FichaDePromotora({super.key, required this.manager, required this.liga});

  @override
  State<FichaDePromotora> createState() => _FichaDePromotoraState();
}

class _FichaDePromotoraState extends State<FichaDePromotora> {
  bool _toda = false;
  Manager get m => widget.manager;
  League get l => widget.liga;

  @override
  Widget build(BuildContext context) {
    final PromotoraViva p = m.promotoraDe(l)!;
    final bool abierta = m.ligaActiva(l);
    final SaludDeLiga s = saludDe(p);
    final List<(Hecho, String)> historia = m.historiaDeLaPromotora(l);
    final epocas = m.epocasDe(l).where((e) => e.defensas > 0).take(6).toList();
    final List<Fighter> campeones = abierta ? m.campeonesDe(l) : const [];
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
          _cabecera(p, abierta),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: ColumnaPorPartes(alAbrir: 5, children: [
              Wrap(spacing: 6, runSpacing: 6, children: [
                TagChip(abierta ? nombreDeLaSalud(s) : 'Cerrada', color: abierta ? colorDeLaSalud(s) : AppColors.muted),
                TagChip(nombreDeLaEstrategia(p.estrategia)),
                if (m.currentLeague?.acronym == l.acronym) TagChip('Peleas aquí', color: AppTheme.skin.ink),
              ]),
              const SizedBox(height: 10),
              Tx(queBusca(p.estrategia),
                  style: AppTheme.body(size: 13.5, color: AppColors.silver, height: 1.4).copyWith(fontStyle: FontStyle.italic)),
              const SizedBox(height: 14),
              if (m.promotoras.contigo[l.acronym] case final LoVuestroCon c) _contigo(c),
              if (abierta && m.laCasa?.liga == l.acronym) filaDeTuCasa(context, m, alVolver: () => setState(() {})),
              if (abierta) _comoLeVa(p, s),
              if (abierta && m.modoDeDeportes != Modo.apagado) ?_disciplinas(),
              PanelCard(etiqueta: 'Quién manda', icono: Icons.badge_outlined, children: [
                _persona(p.nombreDelDueno, nombreDelDuenoDeLiga(p.dueno)),
                const SizedBox(height: 10),
                _persona(p.director, 'Hace los combates desde ${p.directorDesde ~/ 12}'),
              ]),
              if (p.aliadas.isNotEmpty || p.roces.values.any((v) => v >= 20)) _conOtras(p),
              if (campeones.isNotEmpty) _campeones(campeones),
              if (epocas.isNotEmpty)
                PanelCard(key: const Key('epocas'), etiqueta: 'Los que marcaron época', icono: Icons.auto_awesome, acento: AppColors.gold, children: [
                  for (final e in epocas)
                    _linea(e.nombre, '${e.defensas} ${traducir(e.defensas == 1 ? 'defensa' : 'defensas')}',
                        '${traducir(nombrePeso(e.peso))}, ${e.desde == e.hasta ? '${e.desde}' : '${e.desde}-${e.hasta == 0 ? '' : e.hasta}'}'),
                ]),
              if (historia.isNotEmpty) _historia(historia),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _cabecera(PromotoraViva p, bool abierta) {
    final PromoSkin s = PromoSkin.of(l.acronym);
    return SizedBox(
      height: 168,
      child: Stack(fit: StackFit.expand, children: [
        FotoDeEscena(Escena.pabellon, l.acronym.hashCode, color: abierta ? null : Colors.grey, alignment: const Alignment(0, -0.2)),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                const Color(0x66000000),
                (abierta ? s.primary : Colors.black).withValues(alpha: 0.18),
                const Color(0xE6000000),
                AppColors.bg,
              ],
              stops: const [0, 0.35, 0.86, 1],
            ),
          ),
        ),
        Positioned(
          left: 4,
          top: 4,
          child: IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            icon: const Icon(Icons.arrow_back, color: AppColors.text),
            tooltip: traducir('Volver'),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 8,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(l.name.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
                Tx(l.region, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
              ]),
            ),
            const SizedBox(width: 10),
            SiglasDePromotora(l, cerrada: !abierta, ancho: 72),
          ]),
        ),
      ]),
    );
  }

  /// Lo demás que organiza, con quién manda en cada cosa.
  Widget? _disciplinas() {
    final CasaDeDeportes? c = casaDeLaLiga(l.acronym);
    if (c == null) return null;
    return PanelCard(key: const Key('susDisciplinas'), etiqueta: 'También organiza', icono: Icons.account_tree, children: [
      for (final o in [for (final x in c.orgs) ?orgDeDeporte(x)])
        FilaLinea(
          key: Key('ver_${o.clave}'),
          titulo: o.nombre,
          detalle: disciplina(o.deporte).nombre,
          icono: iconoDeDeporte(o.deporte),
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DeportesScreen(manager: m, pagina: PaginaDeDeportes.mandan, deporte: o.deporte))),
        ),
    ]);
  }

  Widget _comoLeVa(PromotoraViva p, SaludDeLiga s) {
    final double t = tironDeLaCasa(p, l.prestige);
    return PanelCard(key: const Key('comoLeVa'), etiqueta: 'Cómo le va', icono: Icons.insights, children: [
      MiniMeter(label: 'Prestigio', valor: '${l.prestige}', fraccion: l.prestige / 100, color: AppColors.gold),
      const SizedBox(height: 9),
      MiniMeter(
          label: 'Público', valor: comoLlena(t), fraccion: ((t - 0.6) / 0.8).clamp(0.05, 1), color: t >= 1.04 ? AppColors.success : t < 0.9 ? AppColors.danger : AppColors.silver),
      const SizedBox(height: 10),
      _dato('Televisión', p.tele > 0 ? 'Hasta ${p.teleHasta ~/ 12}' : 'Sin nadie que la ponga', color: p.tele > 0 ? null : AppColors.danger),
      _dato('Bolsas', p.dueno == DuenoDeLiga.fondo ? 'El doble de lo normal' : p.gasto > 104 ? 'Paga bien' : p.gasto < 96 ? 'Está recortando' : 'Lo de siempre'),
      if (p.expansion > 0) _dato('Fuera', 'Abriéndose sitio en ${p.donde}'),
      if (s.index >= SaludDeLiga.justa.index)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Tx('Lo que se dice: ${porQueVaAsi(motivoDe(p, l.prestige, m.mesDeHoy))}.',
              style: AppTheme.body(size: 12.5, color: colorDeLaSalud(s), height: 1.35)),
        ),
    ]);
  }

  Widget _contigo(LoVuestroCon c) {
    final paso = m.tuPasoPor(l);
    final bool aqui = m.currentLeague?.acronym == l.acronym;
    final (String, int)? palabra = m.promotoras.palabra;
    return PanelCard(
      key: const Key('loVuestro'),
      etiqueta: 'Tú y ella',
      icono: Icons.handshake_outlined,
      acento: AppTheme.skin.ink,
      children: [
        if (paso.g + paso.p + paso.e > 0) _dato('Tu paso', '${paso.g}-${paso.p}${paso.e > 0 ? '-${paso.e}' : ''}'),
        if (paso.titulos > 0) _dato('Por el título', '${paso.titulos} ${traducir(paso.titulos == 1 ? 'victoria' : 'victorias')}'),
        if (!aqui && c.salida != Salida.ninguna) _dato('El final', comoAcabasteis(c.salida)),
        for (final x in m.promotoras.pendientes.where((x) => x.org == l.acronym))
          _dato(x.parte ? 'Tu parte' : 'Te debe', '${fmtDinero(x.cuanto)}, en ${x.mes ~/ 12}', color: AppColors.gold),
        if (palabra?.$1 == l.acronym) _dato('Tu palabra', 'Te esperan cuando acabes contrato', color: AppColors.gold),
        const SizedBox(height: 4),
        Tx(aqui ? comoTeVen(c.saldo) : comoTeRecibirian(c.saldo),
            style: AppTheme.body(size: 13, color: c.saldo >= 15 ? AppColors.success : c.saldo <= -15 ? AppColors.danger : AppColors.silver)),
      ],
    );
  }

  Widget _conOtras(PromotoraViva p) {
    final roces = p.roces.entries.where((e) => e.value >= 20).toList()..sort((a, b) => b.value.compareTo(a.value));
    String nombre(String acr) => availableLeagues.where((x) => x.acronym == acr).firstOrNull?.name ?? '';
    return PanelCard(etiqueta: 'Con las demás', icono: Icons.compare_arrows, children: [
      for (final a in p.aliadas) _linea(nombre(a), 'Aliadas', 'Sus campeones pueden cruzarse', color: AppColors.success),
      for (final e in roces.take(4))
        _linea(nombre(e.key), e.value >= 60 ? 'Guerra abierta' : 'Se la tienen jurada', 'Se quitan a la gente', color: AppColors.danger),
    ]);
  }

  Widget _campeones(List<Fighter> c) => PanelCard(etiqueta: 'Sus campeones', icono: Icons.emoji_events, acento: AppColors.gold, children: [
        for (final f in c) _linea(f.name, '${f.wins}-${f.losses}${f.draws > 0 ? '-${f.draws}' : ''}', nombrePeso(f.weightClass)),
      ]);

  Widget _historia(List<(Hecho, String)> h) {
    final int ver = _toda ? 60 : 10;
    return PanelCard(key: const Key('historiaDeLaPromotora'), etiqueta: 'Lo que ha pasado', icono: Icons.history, children: [
      for (final (Hecho x, String t) in h.take(ver))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 44, child: Text('${x.ano}', style: AppTheme.stat(size: 13, color: AppColors.muted))),
            Expanded(child: Tx(t, style: AppTheme.body(size: 12.5, height: 1.3))),
          ]),
        ),
      if (h.length > 10) ...[
        const SizedBox(height: 6),
        GhostButton(label: _toda ? 'VER MENOS' : 'VER TODO', height: 40, onPressed: () => setState(() => _toda = !_toda)),
      ],
    ]);
  }

  Widget _persona(String nombre, String que) => Row(children: [
        CaraDePersona(nombre, tam: 44, color: PromoSkin.of(l.acronym).ink),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(nombre, style: AppTheme.body(size: 14, weight: FontWeight.w700)),
            const SizedBox(height: 2),
            Tx(que, style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
      ]);

  Widget _linea(String arriba, String valor, String abajo, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(arriba, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, weight: FontWeight.w600)),
              Tx(abajo, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
            ]),
          ),
          const SizedBox(width: 8),
          Tx(valor, style: AppTheme.body(size: 12, color: color ?? AppColors.silver, weight: FontWeight.w600)),
        ]),
      );

  Widget _dato(String que, String valor, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 96, child: Tx(que, style: AppTheme.body(size: 12.5, color: AppColors.muted))),
          Expanded(child: Tx(valor, style: AppTheme.body(size: 13, color: color ?? AppColors.text, weight: FontWeight.w600))),
        ]),
      );
}
