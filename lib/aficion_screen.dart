// La afición, en pantalla: la tuya (quién te sigue, qué mira y qué piensa hoy),
// las peñas del mundo y lo que se dice por ahí. Aquí solo se pinta: lo que
// ocurre está en lib/aficion_de_la_partida.dart. (test/aficion_pantalla_test.dart)
//
// La fidelidad y la opinión se dicen con palabras. Lo único con cifra es lo que
// se puede contar: cuántos te siguen y cuántos van.
import 'package:flutter/material.dart';

import 'aficion.dart';
import 'aficion_de_la_partida.dart';
import 'archivo.dart';
import 'fighter.dart';
import 'manager.dart';
import 'realismo_config.dart';
import 'theme/app_theme.dart';
import 'theme/promo_skin.dart';
import 'traduccion/traducir.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'widgets/por_partes.dart';

enum PaginaDeAficion { tuya, penas, rumores }

Color colorDeLoQuePiensan(double v) => v >= 76
    ? AppColors.gold
    : v >= 60
        ? AppColors.success
        : v >= 42
            ? AppColors.silver
            : v >= 26
                ? AppColors.warning
                : AppColors.danger;

IconData iconoDelPublico(Publico p) => switch (p) {
      Publico.deportivo => Icons.sports_mma,
      Publico.espectaculo => Icons.local_fire_department,
      Publico.fiel => Icons.favorite,
      Publico.moda => Icons.emoji_events,
      Publico.tierra => Icons.home,
      Publico.gimnasio => Icons.fitness_center,
      Publico.historico => Icons.confirmation_number,
      Publico.polemico => Icons.mic,
      Publico.analitico => Icons.query_stats,
      Publico.casual => Icons.smartphone,
    };

/// Cómo está la grada en la pelea firmada, para la prepelea. Null si no hay nada
/// que contar.
String? lasDosGradas(Manager m, Fighter rival) {
  if (m.modoDeAficion == Modo.apagado) return null;
  final int picados = m.picadosCon(rival);
  final Pena? mia = m.penaDe(m.currentFighter), suya = m.penaDe(rival);
  if (picados >= 60) return 'Van a separar las gradas con vallas.';
  if (picados >= 35) return 'Las dos gradas llevan semanas picándose.';
  if (mia != null && suya != null && (mia.con[suya.id] ?? 0) <= -20) return 'Los suyos y los tuyos van a entrar juntos.';
  if (m.llenasTuLaGrada(rival)) return 'Los tuyos han comprado media grada.';
  if (suya != null && (mia == null || suya.gente > mia.gente * 4)) return 'Los suyos son muchos más. Se les va a oír.';
  if (mia != null) return 'Los tuyos van. Dicen dónde sentarse.';
  return null;
}

class AficionScreen extends StatefulWidget {
  final Manager manager;
  final PaginaDeAficion pagina;
  const AficionScreen({super.key, required this.manager, this.pagina = PaginaDeAficion.tuya});

  @override
  State<AficionScreen> createState() => _AficionScreenState();
}

class _AficionScreenState extends State<AficionScreen> {
  late PaginaDeAficion _p = widget.pagina;
  bool _todos = false;
  TipoDePena? _tipo;

  Manager get m => widget.manager;

  @override
  Widget build(BuildContext context) {
    final bool conPenas = m.opciones.realismo.activo(Sistema.comunidades), conRumores = m.opciones.realismo.activo(Sistema.rumores);
    m.laAficion;
    Widget chip(PaginaDeAficion p, String texto) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: ChipCinta(texto, key: Key('aficion_${p.name}'), elegida: _p == p, onTap: () => setState(() => _p = p)),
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
                child: CabeceraConFoto('La afición', subtitulo: 'Quién va, y quién se queda', foto: Escena.pabellon, clave: 'aficion', baja: true),
              ),
            ]),
          ),
          SizedBox(
            height: 50,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(14, 8, 8, 6), children: [
              chip(PaginaDeAficion.tuya, m.entrenando ? 'La suya' : 'La tuya'),
              if (conPenas) chip(PaginaDeAficion.penas, 'Las peñas'),
              if (conRumores) chip(PaginaDeAficion.rumores, 'Se dice'),
            ]),
          ),
          Expanded(
            child: ListaPorPartes(
              clave: PageStorageKey(_p),
              padding: const EdgeInsets.fromLTRB(14, 6, 14, 24),
              children: switch (_p) {
                PaginaDeAficion.tuya => _laTuya(),
                PaginaDeAficion.penas => _lasPenas(),
                PaginaDeAficion.rumores => _seDice(),
              },
            ),
          ),
        ]),
      ),
    );
  }

  // ── LA TUYA ───────────────────────────────────────────────────────────────

  List<Widget> _laTuya() {
    final TuAficion t = m.tuAficion;
    final Fighter f = m.currentFighter;
    final Pena? p = m.penaDe(f);
    final quienes = m.quienesTeSiguen.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final List<Hecho> cuentan = [for (final id in t.cuentan) ?m.archivo.hecho(id)];
    final con = p?.con.entries.where((e) => e.value.abs() >= 12 && m.aficion.penas.containsKey(e.key)).toList() ?? [];
    con.sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    return [
      PanelCard(
        key: const Key('tuPena'),
        etiqueta: p == null ? 'Los que van contigo' : 'Tu peña',
        icono: Icons.flag,
        acento: AppTheme.skin.ink,
        children: [
          if (p != null) ...[
            Tx(m.nombreDeLaPena(p).toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 21)),
            const SizedBox(height: 3),
            Tx('Desde ${p.desde ~/ 12}. ${kCostumbres[p.costumbre]}', style: AppTheme.body(size: 12.5, color: AppColors.muted, height: 1.35)),
            const SizedBox(height: 12),
          ],
          Row(children: [
            Expanded(child: _cifra(cifraCorta(f.socialMediaFollowers), 'Te siguen')),
            const SizedBox(width: 10),
            Expanded(child: _cifra(cifraCorta(m.tusFieles), 'Irían a verte', color: AppTheme.skin.ink)),
          ]),
          const SizedBox(height: 12),
          MiniMeter(
              label: 'Fidelidad', valor: '', fraccion: t.fidelidad / 100, color: t.fidelidad >= 48 ? AppColors.success : AppColors.warning),
          const SizedBox(height: 6),
          Tx(nombreDeLaFidelidad(t.fidelidad), style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
          if (p == null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Tx('Todavía no se han juntado. Se conocen de vista.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
            ),
        ],
      ),
      PanelCard(key: const Key('quienTeSigue'), etiqueta: 'Quién hay ahí', icono: Icons.groups, children: [
        for (final e in quienes.take(_todos ? 10 : 5)) _publico(e.key, e.value, t.de(e.key)),
        const SizedBox(height: 6),
        GhostButton(
            key: const Key('verTodaLaGrada'), label: _todos ? 'VER MENOS' : 'VER A TODOS', height: 40, onPressed: () => setState(() => _todos = !_todos)),
      ]),
      if (cuentan.isNotEmpty)
        PanelCard(etiqueta: 'Lo que cuentan de ti', icono: Icons.history_edu, children: [for (final h in cuentan) _hecho(h)]),
      if (con.isNotEmpty)
        PanelCard(etiqueta: 'Con otras gradas', icono: Icons.compare_arrows, children: [
          for (final e in con.take(5)) _entre(m.aficion.penas[e.key]!, e.value),
        ]),
    ];
  }

  Widget _cifra(String n, String que, {Color? color}) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(n, style: AppTheme.stat(size: 26, color: color ?? AppColors.text)),
        Tx(que, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
      ]);

  Widget _publico(Publico p, double parte, double piensan) {
    final Color c = colorDeLoQuePiensan(piensan);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Icon(iconoDelPublico(p), size: 20, color: c),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(nombreDelPublico(p), style: AppTheme.body(size: 13.5, weight: FontWeight.w700)),
            Tx(queMira(p), style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.3)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${(parte * 100).round()}%', style: AppTheme.stat(size: 15, color: AppColors.silver)),
          Tx(loQuePiensan(piensan), style: AppTheme.body(size: 11, color: c, weight: FontWeight.w600)),
        ]),
      ]),
    );
  }

  Widget _hecho(Hecho h) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 44, child: Text('${h.ano}', style: AppTheme.stat(size: 13, color: AppColors.muted))),
          Expanded(child: Tx(m.loQueSeCuenta(h), style: AppTheme.body(size: 12.5, height: 1.3))),
        ]),
      );

  Widget _entre(Pena o, int v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Expanded(child: Tx(m.nombreDeLaPena(o), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 13, weight: FontWeight.w600))),
          const SizedBox(width: 8),
          Tx(entreEllas(v), style: AppTheme.body(size: 11.5, color: v >= kCalorDePenas ? AppColors.danger : v < 0 ? AppColors.success : AppColors.silver)),
        ]),
      );

  // ── LAS PEÑAS ─────────────────────────────────────────────────────────────

  List<Widget> _lasPenas() {
    final List<Pena> l = [for (final p in m.aficion.penas.values) if (_tipo == null || p.tipo == _tipo) p]
      ..sort((a, b) => b.gente.compareTo(a.gente));
    final movidas = [
      for (final x in m.aficion.movidas)
        if (m.contarMovida(x) case final String t when t.isNotEmpty) (x.mes, t),
    ];
    return [
      if (movidas.isNotEmpty)
        PanelCard(etiqueta: 'Lo último', icono: Icons.campaign, children: [
          for (final (int mes, String t) in movidas.take(4))
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 44, child: Text('${mes ~/ 12}', style: AppTheme.stat(size: 13, color: AppColors.muted))),
                Expanded(child: Tx(t, style: AppTheme.body(size: 12.5, height: 1.3))),
              ]),
            ),
        ]),
      SizedBox(
        height: 46,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final (TipoDePena? t, String n) in const [
            (null, 'Todas'), (TipoDePena.persona, 'De peleadores'), (TipoDePena.pais, 'De países'), //
            (TipoDePena.promotora, 'De promotoras'), (TipoDePena.gimnasio, 'De gimnasios'), (TipoDePena.peso, 'De un peso'),
          ])
            Padding(
              padding: const EdgeInsets.only(right: 6, bottom: 6),
              child: ChipCinta(n, key: Key('penas_${t?.name ?? ''}'), elegida: _tipo == t, onTap: () => setState(() => _tipo = t)),
            ),
        ]),
      ),
      const SizedBox(height: 4),
      if (l.isEmpty) const EmptyNote(icono: Icons.flag_outlined, texto: 'Ninguna, de momento.'),
      for (final p in l) _pena(p),
    ];
  }

  Color _colorDe(Pena p) => switch (p.tipo) {
        TipoDePena.promotora => PromoSkin.of(p.clave).ink,
        TipoDePena.pais => AppColors.success,
        TipoDePena.gimnasio => AppColors.warning,
        TipoDePena.peso => AppColors.silver,
        TipoDePena.persona => p.recuerdo ? AppColors.gold : AppColors.cornerBlue,
      };

  Widget _pena(Pena p) {
    final bool tuya = m.penaDe(m.currentFighter)?.id == p.id;
    return OctaCard(
      key: Key('pena_${p.id}'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 13, 10),
      border: tuya ? AppTheme.skin.primary : null,
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => FichaDePena(manager: m, pena: p))),
      child: Row(children: [
        Icon(p.recuerdo ? Icons.auto_awesome : Icons.flag, size: 20, color: _colorDe(p)),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(m.nombreDeLaPena(p), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 14, weight: FontWeight.w700)),
            Tx(p.recuerdo ? 'Siguen quedando' : cuantoAguantan(p.fiel), style: AppTheme.body(size: 11.5, color: p.recuerdo ? AppColors.gold : AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Text(cifraCorta(p.gente.round()), style: AppTheme.stat(size: 16)),
      ]),
    );
  }

  // ── SE DICE ───────────────────────────────────────────────────────────────

  List<Widget> _seDice() {
    final List<Rumor> l = m.aficion.rumores;
    final conFama = [for (final e in m.aficion.aciertos.entries) if (e.value.$1 + e.value.$2 > 0) e]..sort((a, b) => a.key.compareTo(b.key));
    return [
      Tx('Nadie firma nada de esto. Unas cosas serán verdad.', style: AppTheme.body(size: 13, color: AppColors.silver).copyWith(fontStyle: FontStyle.italic)),
      const SizedBox(height: 12),
      if (l.isEmpty) const EmptyNote(icono: Icons.hearing_disabled, texto: 'Esta semana nadie dice nada.'),
      for (final x in l)
        OctaCard(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
          border: x.tuyo ? AppTheme.skin.primary : null,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('«${traducir(m.textoDelRumor(x))}»', style: AppTheme.body(size: 13.5, weight: FontWeight.w600, height: 1.3)),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(child: Tx('${traducir(kFuentes[x.fuente].$1)}, ${x.mes ~/ 12}', style: AppTheme.body(size: 11.5, color: AppColors.muted))),
              Tx(
                switch (x.estado) { EstadoDelRumor.enElAire => 'En el aire', EstadoDelRumor.eraVerdad => 'Era verdad', EstadoDelRumor.eraMentira => 'Era mentira' },
                style: AppTheme.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: switch (x.estado) {
                      EstadoDelRumor.enElAire => AppColors.silver,
                      EstadoDelRumor.eraVerdad => AppColors.success,
                      EstadoDelRumor.eraMentira => AppColors.danger,
                    }),
              ),
            ]),
          ]),
        ),
      if (conFama.isNotEmpty)
        PanelCard(key: const Key('famaDeLasFuentes'), etiqueta: 'Lo que han acertado', icono: Icons.fact_check, children: [
          for (final e in conFama)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(children: [
                Expanded(child: Tx(kFuentes[e.key].$1, style: AppTheme.body(size: 12.5))),
                const SizedBox(width: 8),
                Tx('${e.value.$1} de ${e.value.$1 + e.value.$2}', style: AppTheme.stat(size: 14, color: AppColors.silver)),
              ]),
            ),
        ]),
    ];
  }
}

/// Una peña, entera.
class FichaDePena extends StatelessWidget {
  final Manager manager;
  final Pena pena;
  const FichaDePena({super.key, required this.manager, required this.pena});

  @override
  Widget build(BuildContext context) {
    final Manager m = manager;
    final Pena p = pena;
    final List<Hecho> cuentan = [for (final id in p.cuentan) ?m.archivo.hecho(id)];
    final con = p.con.entries.where((e) => e.value.abs() >= 12 && m.aficion.penas.containsKey(e.key)).toList()
      ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
    Widget dato(String que, String valor) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 92, child: Tx(que, style: AppTheme.body(size: 12.5, color: AppColors.muted))),
            Expanded(child: Tx(valor, style: AppTheme.body(size: 13, weight: FontWeight.w600))),
          ]),
        );
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 24), children: [
          Row(children: [
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back, color: AppColors.text),
              tooltip: traducir('Volver'),
            ),
            Expanded(
              child: Tx(m.nombreDeLaPena(p).toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 22)),
            ),
          ]),
          const SizedBox(height: 6),
          Tx(kCostumbres[p.costumbre], style: AppTheme.body(size: 14, color: AppColors.silver, height: 1.4).copyWith(fontStyle: FontStyle.italic)),
          const SizedBox(height: 14),
          PanelCard(etiqueta: 'Quiénes son', icono: Icons.groups, children: [
            dato('Van', cifraCorta(p.gente.round())),
            dato('Desde', '${p.desde ~/ 12}'),
            dato('Son', nombreDelPublico(p.alma)),
            dato('Miran', queMira(p.alma)),
            dato('Aguantan', cuantoAguantan(p.fiel)),
            dato('Edad', p.viejos >= 60 ? 'Casi todos peinan canas' : p.viejos >= 28 ? 'Padres con sus hijos' : 'Casi todos son críos'),
            if (p.recuerdo) dato('Hoy', 'Ya no hay a quién ver, y siguen quedando'),
            if (p.deAntes) dato('Hoy', 'Se quedaron con cómo era antes'),
          ]),
          if (cuentan.isNotEmpty)
            PanelCard(etiqueta: 'Lo que cuentan', icono: Icons.history_edu, children: [
              for (final h in cuentan)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(width: 44, child: Text('${h.ano}', style: AppTheme.stat(size: 13, color: AppColors.muted))),
                    Expanded(child: Tx(m.loQueSeCuenta(h), style: AppTheme.body(size: 12.5, height: 1.3))),
                  ]),
                ),
            ]),
          if (con.isNotEmpty)
            PanelCard(etiqueta: 'Con otras gradas', icono: Icons.compare_arrows, children: [
              for (final e in con.take(6))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(m.nombreDeLaPena(m.aficion.penas[e.key]!), style: AppTheme.body(size: 13, weight: FontWeight.w600)),
                    Tx(entreEllas(e.value),
                        style: AppTheme.body(size: 11.5, color: e.value >= kCalorDePenas ? AppColors.danger : e.value < 0 ? AppColors.success : AppColors.silver)),
                  ]),
                ),
            ]),
        ]),
      ),
    );
  }
}
