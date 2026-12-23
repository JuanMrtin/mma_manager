// Cuánta vida quieres en tu partida: un perfil y, si quieres, sistema a
// sistema. Se elige al crear la partida y se cambia cuando se quiera desde
// Ajustes; nada de lo que ya ha pasado se borra, y nada de aquí te hace más
// fuerte. Lo que arrastra un cambio se dice antes de hacerlo.
// (test/realismo_pantalla_test.dart).
import 'package:flutter/material.dart';

import 'realismo_config.dart';
import 'realismo_guardado.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'traduccion/traducir.dart';
import 'widgets/anim.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';

const Map<Apartado, IconData> kIconoDelApartado = {
  Apartado.vida: Icons.home_outlined,
  Apartado.relaciones: Icons.people_outline,
  Apartado.carrera: Icons.sports_mma,
  Apartado.mundo: Icons.public,
  Apartado.economia: Icons.savings_outlined,
  Apartado.medios: Icons.campaign_outlined,
  Apartado.historia: Icons.auto_stories_outlined,
};

const Map<Perfil, IconData> _iconoDelPerfil = {
  Perfil.rapida: Icons.bolt,
  Perfil.equilibrada: Icons.balance,
  Perfil.avanzada: Icons.psychology_alt_outlined,
  Perfil.hiperrealista: Icons.theaters_outlined,
};

/// Cómo se llama lo que tienes puesto.
String tituloDelRealismo(ConfiguracionDeRealismo c) => c.nombre.isNotEmpty ? c.nombre : nombreDelPerfil(c.perfil);

class RealismoScreen extends StatefulWidget {
  final ConfiguracionDeRealismo config;

  /// El año y el mes, con la partida en marcha: los cambios quedan apuntados y
  /// se confirman. Null al crearla.
  final (int, int)? hoy;
  const RealismoScreen({super.key, required this.config, this.hoy});

  @override
  State<RealismoScreen> createState() => _RealismoScreenState();
}

class _RealismoScreenState extends State<RealismoScreen> {
  List<ConfiguracionDeRealismo> _mias = const [];
  ConfiguracionDeRealismo get c => widget.config;
  bool get _enMarcha => widget.hoy != null;

  @override
  void initState() {
    super.initState();
    RealismoGuardado.leer().then((l) {
      if (mounted) setState(() => _mias = l);
    });
  }

  Future<bool> _pregunta(String titulo, List<String> lineas, String si) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Tx(titulo.toUpperCase(), style: AppTheme.display(size: 20)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final l in lineas)
              Padding(padding: const EdgeInsets.only(bottom: 6), child: Tx(l, style: AppTheme.body(size: 13.5, height: 1.4))),
          ]),
          actions: [
            BotonesDeDialogo(no: 'Dejarlo como está', alNo: () => Navigator.pop(ctx, false), si: si, alSi: () => Navigator.pop(ctx, true)),
          ],
        ),
      ) ??
      false;

  /// Coge un perfil o una configuración entera.
  Future<void> _coger(ConfiguracionDeRealismo otra) async {
    final List<Sistema> cambian = c.diferencias(otra);
    if (cambian.isEmpty && c.frecuencia == otra.frecuencia) {
      setState(() => c
        ..origen = otra.origen
        ..nombre = otra.nombre);
      return;
    }
    if (_enMarcha) {
      final bool vale = await _pregunta('Pasar a ${tituloDelRealismo(otra)}', [
        for (final e in c.loQueCambia(otra).entries) '${traducir(e.key)}: ${[for (final s in e.value) traducir(kOpciones[s]!.nombre)].join(', ')}.',
        'Lo que ya ha pasado se queda como está. Lo que apagues se para y, si lo vuelves a encender, sigue desde ahí.',
      ], 'Cambiarlo');
      if (!vale || !mounted) return;
    }
    setState(() => c.ponerEntera(otra, ano: widget.hoy?.$1 ?? 0, mes: widget.hoy?.$2 ?? 0));
    if (!_enMarcha) c.cambios.clear();
  }

  Future<void> _cambiar(Sistema s, Ajuste nuevo) async {
    final Map<Sistema, Ajuste> arrastra = c.loQueArrastra(s, nuevo);
    final List<String> lineas = [
      for (final e in arrastra.entries)
        if (kOpciones[e.key] case final OpcionDeRealismo o)
          !e.value.activo
              ? '«${traducir(o.nombre)}» también se apaga: sin esto no se sostiene.'
              : !c.activo(e.key)
                  ? '«${traducir(o.nombre)}» se enciende: hace falta para esto.'
                  : '«${traducir(o.nombre)}» pasa a su versión sencilla.',
    ];
    if (lineas.isNotEmpty) {
      if (!await _pregunta('Eso arrastra más cosas', lineas, 'Hacerlo') || !mounted) return;
    }
    setState(() {
      c
        ..cambiar(s, nuevo, ano: widget.hoy?.$1 ?? 0, mes: widget.hoy?.$2 ?? 0)
        ..nombre = '';
      if (!_enMarcha) c.cambios.clear();
    });
  }

  Future<void> _guardar() async {
    final TextEditingController t = TextEditingController(text: c.nombre);
    final String? n = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('GUARDAR ESTA CONFIGURACIÓN', style: AppTheme.display(size: 20)),
        content: TextField(
          key: const Key('nombreDelRealismo'),
          controller: t,
          maxLength: 28,
          autofocus: true,
          style: AppTheme.body(size: 15),
          decoration: InputDecoration(hintText: traducir('Ponle un nombre')),
        ),
        actions: [
          BotonesDeDialogo(no: 'Cancelar', alNo: () => Navigator.pop(ctx), si: 'Guardar', alSi: () => Navigator.pop(ctx, t.text)),
        ],
      ),
    );
    if (n == null || n.trim().isEmpty) return;
    final l = await RealismoGuardado.guardar(c, n);
    if (!mounted) return;
    sfx(Sfx.success);
    setState(() {
      _mias = l;
      c.nombre = n.trim();
    });
  }

  // ── Piezas ────────────────────────────────────────────────────────────────

  Widget _chips(List<(String, bool, VoidCallback, String)> l) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Wrap(spacing: 6, runSpacing: 6, children: [
          for (final (texto, puesta, alTocar, clave) in l)
            ChipCinta(texto, key: Key(clave), elegida: puesta, onTap: puesta ? () {} : alTocar),
        ]),
      );

  Widget _sistema(Sistema s, OpcionDeRealismo o) {
    final Ajuste a = c.ajuste(s);
    final bool activo = a.activo || o.apagado == null;
    final Modo modo = !activo ? Modo.apagado : c.modoDe(s);
    final bool solo = activo && a.gestion == Gestion.automatica && o.solo != null;
    final bool sencillo = activo && a.profundidad == Profundidad.simple && o.simple != null;
    final String como = !activo ? o.apagado! : solo ? o.solo! : sencillo ? o.simple! : o.que;
    return Padding(
      key: Key('realismo_${s.name}'),
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(
            child: Tx(o.nombre,
                style: AppTheme.body(size: 14.5, color: modo == Modo.apagado ? AppColors.muted : AppColors.text, weight: FontWeight.w700)),
          ),
          if (o.apagado != null)
            Interruptor(
              key: Key('realismo_${s.name}_activo'),
              value: a.activo,
              onChanged: (v) => _cambiar(s, a.copia(activo: v)),
            ),
        ]),
        const SizedBox(height: 2),
        Tx(como, style: AppTheme.body(size: 12.5, color: activo ? AppColors.silver : AppColors.muted, height: 1.4)),
        if (activo && o.simple != null)
          _chips([
            ('A fondo', !sencillo, () => _cambiar(s, a.copia(profundidad: Profundidad.completa)), 'realismo_${s.name}_completa'),
            ('Sencillo', sencillo, () => _cambiar(s, a.copia(profundidad: Profundidad.simple)), 'realismo_${s.name}_simple'),
          ]),
        if (activo && (o.solo != null || o.asistida))
          _chips([
            ('Lo llevo yo', !solo && !(o.asistida && a.gestion == Gestion.asistida), () => _cambiar(s, a.copia(gestion: Gestion.manual)),
                'realismo_${s.name}_manual'),
            if (o.asistida)
              ('Que me aconsejen', a.gestion == Gestion.asistida, () => _cambiar(s, a.copia(gestion: Gestion.asistida)), 'realismo_${s.name}_asistida'),
            if (o.solo != null)
              ('Que lo lleven', solo, () => _cambiar(s, a.copia(gestion: Gestion.automatica)), 'realismo_${s.name}_automatica'),
          ]),
        if (activo && o.cuenta) ...[
          const SizedBox(height: 8),
          Tx('Qué te cuentan', style: AppTheme.label(size: 10)),
          _chips([
            for (final v in Avisos.values)
              if (v != Avisos.todo || o.todo)
                (nombreDeLosAvisos(v), a.avisos == v || (v == Avisos.normal && a.avisos == Avisos.todo && !o.todo),
                    () => _cambiar(s, a.copia(avisos: v)), 'realismo_${s.name}_${v.name}'),
          ]),
        ],
      ]),
    );
  }

  String _comoVa(List<Sistema> l) {
    final int apagados = l.where((s) => kOpciones[s]!.apagado != null && !c.activo(s)).length;
    final int solos = l.where((s) => c.modoDe(s) == Modo.automatico && kOpciones[s]!.solo != null).length;
    final int sencillos = l.where((s) => c.modoDe(s) == Modo.simplificado && kOpciones[s]!.simple != null).length;
    final partes = [
      if (apagados > 0) apagados == 1 ? '1 apagado' : '$apagados apagados',
      if (sencillos > 0) sencillos == 1 ? '1 sencillo' : '$sencillos sencillos',
      if (solos > 0) solos == 1 ? '1 va solo' : '$solos van solos',
    ];
    return partes.isEmpty ? 'Todo a fondo' : partes.map(traducir).join(' · ');
  }

  Widget _apartado(Apartado p) {
    final l = [for (final e in kOpciones.entries) if (e.value.apartado == p) e.key];
    return SeccionPlegable(
      key: Key('apartado_${p.name}'),
      id: 'realismo_${p.name}',
      titulo: p.nombre,
      icono: kIconoDelApartado[p]!,
      resumen: _comoVa(l),
      cifra: '${l.where((s) => c.activo(s) || kOpciones[s]!.apagado == null).length}/${l.length}',
      children: [for (final s in l) _sistema(s, kOpciones[s]!)],
    );
  }

  Widget _guardada(ConfiguracionDeRealismo x, {bool mia = true}) => OctaCard(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        onTap: () => _coger(x),
        child: Row(children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: mia
                  ? Text(x.nombre, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600))
                  : Tx(x.nombre, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600)),
            ),
          ),
          if (c.nombre == x.nombre) TagChip('Puesta', color: AppTheme.skin.ink),
          if (mia)
            IconButton(
              tooltip: traducir('Borrar'),
              icon: const Icon(Icons.delete_outline, color: AppColors.muted, size: 20),
              onPressed: () async {
                final l = await RealismoGuardado.borrar(x.nombre);
                if (mounted) setState(() => _mias = l);
              },
            )
          else
            const SizedBox(width: 8),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final Perfil perfil = c.perfil;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(
          key: const Key('volverDelRealismo'),
          tooltip: traducir('Volver'),
          icon: const Icon(Icons.arrow_back, color: AppColors.silver, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Tx('REALISMO', style: AppTheme.display(size: 20)),
        actions: [
          IconButton(
            key: const Key('guardarRealismo'),
            tooltip: traducir('Guardar esta configuración'),
            icon: const Icon(Icons.bookmark_add_outlined, color: AppColors.gold),
            onPressed: _guardar,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 28),
        children: [
          Tx('Elige cuánta vida quieres alrededor de las peleas. Se puede cambiar cuando quieras.',
              style: AppTheme.body(size: 13.5, color: AppColors.silver, height: 1.4)),
          const SizedBox(height: 12),
          for (final p in _iconoDelPerfil.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TarjetaDeOpcion(
                key: Key('perfil_${p.key.name}'),
                icono: p.value,
                titulo: nombreDelPerfil(p.key),
                detalle: queEsElPerfil(p.key),
                elegida: perfil == p.key && c.nombre.isEmpty,
                destacada: p.key == Perfil.equilibrada,
                alElegir: () => _coger(ConfiguracionDeRealismo(origen: p.key)),
              ),
            ),
          if (perfil == Perfil.personalizada || c.nombre.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PanelCard(etiqueta: 'La tuya', icono: Icons.tune, children: [
                Tx(tituloDelRealismo(c), style: AppTheme.display(size: 18)),
                Tx('Partiste de ${nombreDelPerfil(c.origen)}.', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              ]),
            ),
          AppTheme.sectionHeader('Cuántas cosas pasan'),
          Tx('Cada cuánto te piden elegir algo. No cambia lo que ganas ni lo que pierdes.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted)),
          _chips([
            for (final f in Frecuencia.values)
              (nombreDeLaFrecuencia(f), c.frecuencia == f, () => setState(() => c.frecuencia = f), 'frecuencia_${f.name}'),
          ]),
          const SizedBox(height: 14),
          AppTheme.sectionHeader('Pieza a pieza'),
          for (final p in Apartado.values) _apartado(p),
          const SizedBox(height: 6),
          PanelCard(etiqueta: 'Esto está siempre', icono: Icons.lock_outline, children: [
            for (final s in kSiempre)
              Padding(padding: const EdgeInsets.only(bottom: 5), child: Tx(s, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.4))),
          ]),
          AppTheme.sectionHeader('Hechas para empezar'),
          for (final x in kEjemplosDeRealismo) _guardada(x, mia: false),
          if (_mias.isNotEmpty) AppTheme.sectionHeader('Las que has guardado'),
          for (final x in _mias) EntranceFade(child: _guardada(x)),
          if (_enMarcha && c.cambios.isNotEmpty) ...[
            AppTheme.sectionHeader('Lo que has ido cambiando'),
            for (final x in c.cambios.reversed.take(8))
              if (kOpciones[x.sistema] case final OpcionDeRealismo o)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Tx('${x.mes}/${x.ano}  ·  ${traducir(o.nombre)}: ${traducir(_enPalabras(o, x.despues))}',
                      style: AppTheme.body(size: 12.5, color: AppColors.muted)),
                ),
          ],
        ],
      ),
    );
  }

  static String _enPalabras(OpcionDeRealismo o, Ajuste a) => !a.activo && o.apagado != null
      ? 'apagado'
      : a.gestion == Gestion.automatica && o.solo != null
          ? 'va solo'
          : a.profundidad == Profundidad.simple && o.simple != null
              ? 'sencillo'
              : 'a fondo';
}
