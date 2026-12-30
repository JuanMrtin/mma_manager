// ============================================================================
// MI PERFIL — la pantalla de tu cuenta en este móvil
//
// Tu nivel, tu título y tu marco; la racha de días; lo que suman todas tus
// carreras; los logros de cuenta, por grupos y con su progreso; los títulos y
// marcos que has ganado; tus ventajas de salida; y los amigos con los que te
// has comparado. Se abre desde el menú (`ChipDeMiPerfil`). La lógica, en
// lib/cuenta.dart; invitar y comparar, en lib/amigos_screen.dart.
// ============================================================================
import 'dart:math';

import 'package:flutter/material.dart';

import 'amigos_screen.dart';
import 'cuenta.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'widgets/anim.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/glow_bar.dart';
import 'widgets/kit.dart';
import 'widgets/por_partes.dart';
import 'widgets/tx.dart';

/// Abre Mi perfil.
Future<void> abrirMiPerfil(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MiPerfilScreen()));

// ── Los marcos ──────────────────────────────────────────────────────────

/// Los colores de cada marco: el metal del borde, de claro a oscuro. Los
/// metales que no tiene la paleta de la casa van aquí y solo aquí.
List<Color> coloresDelMarco(String id) => switch (id) {
      'bronce' => const [Color(0xFFF3C29A), Color(0xFFC8783F), Color(0xFF7A3E14)],
      'plata' => const [Color(0xFFFFFFFF), Color(0xFFC9CBD3), Color(0xFF7D808C)],
      'oro' => const [Marca.oroClaro, Marca.oro, Marca.oroHondo],
      'diamante' => const [Color(0xFFE9FCFF), Color(0xFF7FD8FF), Color(0xFFB59CFF)],
      'amistad' => const [Color(0xFFB8FFD9), AppColors.success, Color(0xFF14805A)],
      'fuego' => const [Marca.oro, Marca.brasa, Marca.fuego],
      'cinturon' => const [Marca.oroClaro, Marca.oro, Marca.sangre],
      'leyenda' => const [Marca.oroClaro, AppColors.violet, Color(0xFF4B2A8C)],
      'medianoche' => const [Color(0xFF9DB4FF), AppColors.cornerBlue, Color(0xFF1B2266)],
      _ => const [AppColors.silver, AppColors.borderStrong, AppColors.border],
    };

/// El color de acento de un marco (el del medio).
Color acentoDelMarco(String id) => coloresDelMarco(id)[1];

/// Tu emblema de perfil: el octógono con el metal de tu marco y tu nivel.
class AvatarDePerfil extends StatelessWidget {
  final int nivel;
  final String marco;
  final double lado;

  /// Sin conseguir: a un tercio, sobre la tarjeta. Mezclado en el color, no con
  /// un `Opacity`: sería una capa por cada uno en cada fotograma.
  final bool apagado;
  const AvatarDePerfil({super.key, required this.nivel, required this.marco, this.lado = 64, this.apagado = false});

  @override
  Widget build(BuildContext context) {
    Color ap(Color x) => apagado ? Color.alphaBlend(x.withValues(alpha: x.a * 0.35), AppColors.card) : x;
    final List<Color> c = [for (final x in coloresDelMarco(marco)) ap(x)];
    final Color tinta = ap(Marca.tinta);
    return Semantics(
      label: '${traducir('Nivel')} $nivel',
      child: Container(
        width: lado,
        height: lado,
        decoration: ShapeDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: c),
          shape: OctagonBorder(cut: lado * 0.29, side: BorderSide(color: tinta, width: max(2, lado / 26))),
        ),
        padding: EdgeInsets.all(lado * 0.1),
        child: Container(
          decoration: ShapeDecoration(
            color: tinta,
            shape: OctagonBorder(cut: lado * 0.23),
          ),
          alignment: Alignment.center,
          child: ExcludeSemantics(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Text('$nivel', style: AppTheme.stat(size: lado * 0.36, color: c.first)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La entrada de Mi perfil en el menú: tu emblema, tu nivel y un punto si hay
/// logros nuevos.
class ChipDeMiPerfil extends StatefulWidget {
  final VoidCallback? alVolver;
  const ChipDeMiPerfil({super.key, this.alVolver});

  @override
  State<ChipDeMiPerfil> createState() => _ChipDeMiPerfilState();
}

class _ChipDeMiPerfilState extends State<ChipDeMiPerfil> {
  @override
  void initState() {
    super.initState();
    Cuenta.cambios.addListener(_repintar);
    // Abrir el juego cuenta para la racha.
    Cuenta.marcarDia();
  }

  @override
  void dispose() {
    Cuenta.cambios.removeListener(_repintar);
    super.dispose();
  }

  void _repintar() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final EstadoDeCuenta? e = Cuenta.enMemoria;
    final int nivel = e?.nivel ?? 1;
    final bool nuevos = (e?.sinVer.isNotEmpty ?? false);
    return Semantics(
      button: true,
      label: traducir('Mi perfil'),
      child: Pressable(
        key: const Key('miPerfilDelMenu'),
        onTap: () async {
          await abrirMiPerfil(context);
          widget.alVolver?.call();
        },
        child: Container(
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          decoration: ShapeDecoration(
            color: Marca.tinta.withValues(alpha: 0.82),
            shape: CintaBorder(caida: 8, side: BorderSide(color: acentoDelMarco(e?.marcoPuesto.id ?? '').withValues(alpha: 0.7))),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Stack(clipBehavior: Clip.none, children: [
              AvatarDePerfil(nivel: nivel, marco: e?.marcoPuesto.id ?? 'tinta', lado: 36),
              if (nuevos)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    key: const Key('logrosNuevosDelMenu'),
                    width: 11,
                    height: 11,
                    decoration: ShapeDecoration(
                      color: Marca.fuego,
                      shape: OctagonBorder(cut: 3, side: const BorderSide(color: Marca.tinta, width: 1.5)),
                    ),
                  ),
                ),
            ]),
            const SizedBox(width: 8),
            Flexible(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx('Mi perfil'.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 14)),
              if (e != null && e.racha > 0)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.local_fire_department, size: 12, color: Marca.brasa),
                  const SizedBox(width: 2),
                  Tx(e.rachaDeHoy(Cuenta.hoy) == 1 ? '1 día' : '${e.rachaDeHoy(Cuenta.hoy)} días', style: AppTheme.label(size: 9.5, color: AppColors.silver)),
                ])
              else
                Tx('Nivel $nivel', maxLines: 1, style: AppTheme.label(size: 9.5, color: AppColors.silver)),
            ])),
          ]),
        ),
      ),
    );
  }
}

// ============================================================================
// LA PANTALLA
// ============================================================================

class MiPerfilScreen extends StatefulWidget {
  const MiPerfilScreen({super.key});

  @override
  State<MiPerfilScreen> createState() => _MiPerfilScreenState();
}

class _MiPerfilScreenState extends State<MiPerfilScreen> {
  EstadoDeCuenta? _e;

  /// Los logros nuevos de esta visita (se marcan vistos al abrir).
  Set<String> _nuevos = const {};

  @override
  void initState() {
    super.initState();
    Cuenta.cambios.addListener(_repintar);
    Cuenta.cargar().then((e) {
      if (!mounted) return;
      setState(() {
        _e = e;
        _nuevos = {...e.sinVer};
      });
      if (e.sinVer.isNotEmpty) Cuenta.marcarVistos();
    });
  }

  @override
  void dispose() {
    Cuenta.cambios.removeListener(_repintar);
    super.dispose();
  }

  void _repintar() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final EstadoDeCuenta? e = _e;
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBodyBehindAppBar: true,
      appBar: barraSobreCabecera(),
      body: e == null
          ? const SizedBox.shrink()
          : ListView(
              key: const Key('miPerfil'),
              padding: const EdgeInsets.only(bottom: 28),
              children: [
                _cabecera(e),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                  child: ColumnaPorPartes(alAbrir: 3, children: [
                    _botones(),
                    const SizedBox(height: 14),
                    _racha(e),
                    _estadisticas(e),
                    _ventajas(e),
                    _logros(e),
                    _distintivos(e),
                    _amigos(e),
                    _invitacion(e),
                  ]),
                ),
              ],
            ),
    );
  }

  // ── La cabecera ────────────────────────────────────────────────────────

  Widget _cabecera(EstadoDeCuenta e) {
    final String marco = e.marcoPuesto.id;
    final int nivel = e.nivel;
    final int xp = e.xp;
    final int desde = xpParaNivel(nivel), hasta = xpParaNivel(nivel + 1);
    final double p = nivel >= kNivelMaximo ? 1 : ((xp - desde) / max(1, hasta - desde)).clamp(0.0, 1.0);
    return FondoMarca(
      foco: const Alignment(0, 0.1),
      noche: true,
      piel: acentoDelMarco(marco),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + kToolbarHeight - 14, 16, 20),
        child: Column(children: [
          AvatarDePerfil(nivel: nivel, marco: marco, lado: 84),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: TituloMarca(e.nombreVisible.toUpperCase(), size: 32, maxLines: 1, literal: true),
              ),
            ),
            IconButton(
              key: const Key('cambiarAlias'),
              tooltip: traducir('Cambiar tu nombre'),
              onPressed: () => _cambiarAlias(e),
              icon: const Icon(Icons.edit, size: 18, color: AppColors.silver),
            ),
          ]),
          const SizedBox(height: 4),
          CintaMarca(e.tituloPuesto.nombre, size: 12, color: acentoDelMarco(marco)),
          const SizedBox(height: 14),
          Row(children: [
            Tx('Nivel $nivel', style: AppTheme.display(size: 15, color: AppColors.text)),
            const Spacer(),
            Tx(nivel >= kNivelMaximo ? 'Nivel máximo' : '$xp / $hasta XP',
                style: AppTheme.label(size: 10, color: AppColors.silver)),
          ]),
          const SizedBox(height: 6),
          GlowBar(value: p, color: acentoDelMarco(marco), height: 8),
          const SizedBox(height: 6),
          Tx('Tu cuenta en este móvil: suma todas tus carreras y se queda aunque borres una partida.',
              textAlign: TextAlign.center, style: AppTheme.body(size: 11.5, color: AppColors.silver)),
        ]),
      ),
    );
  }

  Future<void> _cambiarAlias(EstadoDeCuenta e) async {
    final ctrl = TextEditingController(text: e.alias);
    final String? nuevo = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('Tu nombre de mánager'.toUpperCase(), style: AppTheme.display(size: 20)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            key: const Key('campoAlias'),
            controller: ctrl,
            autofocus: true,
            maxLength: kLargoDelAlias,
            style: AppTheme.body(size: 15, color: AppColors.text),
            decoration: InputDecoration(hintText: traducir('Cómo te verán tus amigos')),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          Tx('Lo ven tus amigos al compararos. No pongas tu nombre completo ni nada personal.',
              style: AppTheme.body(size: 12, color: AppColors.muted)),
        ]),
        actions: [
          BotonesDeDialogo(
            no: 'Cancelar',
            alNo: () => Navigator.pop(ctx),
            si: 'Guardar',
            alSi: () => Navigator.pop(ctx, ctrl.text),
          ),
        ],
      ),
    );
    // Sin dispose: el diálogo aún pinta el campo mientras se cierra, y un
    // controlador sin oyentes se va solo.
    if (nuevo == null) return;
    await Cuenta.ponerAlias(nuevo);
    Haptics.confirma();
  }

  Widget _botones() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CtaButton(
          key: const Key('invitarAmigo'),
          label: 'Invitar a un amigo',
          icon: Icons.person_add,
          color: AppColors.oroLogo,
          onColor: Marca.tinta,
          onPressed: () => abrirInvitar(context),
        ),
        const SizedBox(height: 10),
        GhostButton(
          key: const Key('compararAmigo'),
          label: 'Comparar con un amigo',
          icon: Icons.compare_arrows,
          height: 46,
          onPressed: () => abrirComparar(context),
        ),
      ]);

  // ── La racha ───────────────────────────────────────────────────────────

  Widget _racha(EstadoDeCuenta e) {
    final int hoy = Cuenta.hoy;
    final int racha = e.rachaDeHoy(hoy);
    final int siguiente = [3, 7, 30, 100].firstWhere((m) => m > e.mejorRacha, orElse: () => 0);
    return PanelCard(
      etiqueta: 'Racha de días',
      icono: Icons.local_fire_department,
      acento: Marca.brasa,
      extra: '$racha',
      children: [
        Row(children: [
          _cifra('$racha', 'SEGUIDOS', color: racha > 0 ? Marca.brasa : null),
          _cifra('${e.mejorRacha}', 'TU MEJOR'),
          _cifra('${e.diasJugados}', 'DÍAS JUGADOS'),
        ]),
        const SizedBox(height: 10),
        Tx(
          siguiente == 0
              ? 'Cada día que abres el juego suma. Un día sin jugar se perdona una vez por semana.'
              : 'Cada día que abres el juego suma; a los $siguiente días seguidos hay premio. Un día sin jugar se perdona una vez por semana.',
          style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.35),
        ),
      ],
    );
  }

  Widget _cifra(String valor, String etiqueta, {Color? color}) => Expanded(
        child: Column(children: [
          Tx(valor, maxLines: 1, style: AppTheme.stat(size: 21, color: color)),
          const SizedBox(height: 2),
          Tx(etiqueta, textAlign: TextAlign.center, maxLines: 2, style: AppTheme.label(size: 8.5)),
        ]),
      );

  // ── Lo que suman tus carreras ──────────────────────────────────────────

  Widget _estadisticas(EstadoDeCuenta e) {
    final EstadisticasDeCuenta s = e.estadisticas;
    final FotoDeCarrera? mejor = s.mejor;
    return OctaCard(
      key: const Key('estadisticasDeCuenta'),
      cut: AppCut.hero,
      color: AppColors.gold.withValues(alpha: 0.07),
      border: AppColors.gold.withValues(alpha: 0.4),
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Tx('Todas tus carreras'.toUpperCase(), textAlign: TextAlign.center, style: AppTheme.display(size: 16)),
        const SizedBox(height: 12),
        Row(children: [
          _cifra('${s.carreras}', 'CARRERAS'),
          _cifra('${s.retiradas}', 'RETIRADAS'),
          _cifra('${s.anos}', 'AÑOS'),
          _cifra('${s.peleas}', 'PELEAS'),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _cifra('${s.victorias}', 'VICTORIAS', color: AppColors.success),
          _cifra('${s.kos}', 'KO/TKO'),
          _cifra('${s.subs}', 'SUMISIONES'),
          _cifra(s.peleas == 0 ? '—' : '${s.porcentaje}%', 'GANADAS'),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          _cifra('${s.cinturones}', 'CINTURONES', color: s.cinturones > 0 ? AppColors.gold : null),
          _cifra('${s.defensas}', 'DEFENSAS'),
          _cifra('${s.mejorRacha}', 'MEJOR RACHA'),
          _cifra(fmtDinero(s.dineroGanado), 'GANADO'),
        ]),
        if (s.carrerasEntrenador + s.promotoras + s.agencias > 0) ...[
          const SizedBox(height: 12),
          Row(children: [
            _cifra('${s.victoriasEntrenador}', 'VICTORIAS DE ENTRENADOR'),
            _cifra('${s.campeonesEntrenador}', 'PUPILOS CAMPEONES'),
            _cifra('${s.promotoras}', 'PROMOTORAS'),
            _cifra('${s.agencias}', 'AGENCIAS'),
          ]),
        ],
        const SizedBox(height: 12),
        const Divider(height: 1, color: AppColors.border),
        const SizedBox(height: 10),
        _linea(Icons.workspace_premium, 'Logros de carrera', '${s.logrosDeCarrera} (${s.logrosDistintos.length} distintos)'),
        _linea(Icons.emoji_events, 'Promotoras con tu cinturón', '${s.ligasConCinturon.length}'),
        _linea(Icons.verified, 'Carreras en la UFA', '${s.carrerasEnLaUfa}'),
        if (mejor != null)
          _linea(Icons.star, 'Tu mejor carrera', '${mejor.nombre}, ${mejor.record} (${mejor.legado})'),
        if (s.carreras == 0)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Tx('Aún no hay carreras. Empieza una y todo lo que hagas se irá sumando aquí.',
                textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.muted)),
          ),
      ]),
    );
  }

  Widget _linea(IconData icono, String que, String valor) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icono, size: 15, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: Tx(que, style: AppTheme.body(size: 12.5, color: AppColors.silver))),
          const SizedBox(width: 8),
          Flexible(
            child: Tx(valor,
                textAlign: TextAlign.right,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12.5, color: AppColors.text, weight: FontWeight.w700)),
          ),
        ]),
      );

  // ── Las ventajas de salida ─────────────────────────────────────────────

  Widget _ventajas(EstadoDeCuenta e) {
    final int n = e.ventajasDisponibles;
    return PanelCard(
      key: const Key('ventajasDeSalida'),
      etiqueta: 'Ventajas de salida',
      icono: Icons.rocket_launch,
      acento: AppColors.success,
      extra: '$n',
      children: [
        Tx(
          n == 0
              ? 'No tienes ninguna. Se ganan invitando a amigos, canjeando el código de uno, con algunos logros y al subir a los niveles 10, 25 y 50.'
              : 'Tienes $n. Al crear una carrera de peleador puedes usar una: empiezas con \$5.000 más y 1.000 seguidores más.',
          style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35),
        ),
        if (n > 0) ...[
          const SizedBox(height: 6),
          Tx('Se ganan invitando a amigos, canjeando el código de uno, con algunos logros y al subir a los niveles 10, 25 y 50.',
              style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.35)),
        ],
      ],
    );
  }

  // ── Los logros de cuenta ───────────────────────────────────────────────

  Widget _logros(EstadoDeCuenta e) {
    final EstadisticasDeCuenta s = e.estadisticas;
    final ContextoDeLogros c = ContextoDeLogros(s, e, e.nivel);
    final int hechos = e.logros.length, total = kLogrosDeCuenta.length;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.md),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _AnilloDeCuenta(hechos: hechos, total: total, nuevos: _nuevos.length),
        const SizedBox(height: 10),
        for (final (grupo, nombre) in kGruposDeLogros) _grupo(grupo, nombre, c, e),
      ]),
    );
  }

  Widget _grupo(String grupo, String nombre, ContextoDeLogros c, EstadoDeCuenta e) {
    final List<LogroDeCuenta> l = [for (final x in kLogrosDeCuenta) if (x.grupo == grupo) x];
    final int hechos = l.where((x) => e.logros.containsKey(x.id)).length;
    final bool hayNuevos = l.any((x) => _nuevos.contains(x.id));
    return SeccionPlegable(
      key: Key('grupo-$grupo'),
      id: 'cuenta-$grupo',
      titulo: nombre,
      icono: _iconoDelGrupo(grupo),
      resumen: '$hechos de ${l.length} conseguidos',
      cifra: '$hechos/${l.length}',
      aviso: hayNuevos,
      abiertaAlEmpezar: hayNuevos,
      children: [
        _Rejilla([
          for (final x in l)
            _InsigniaDeCuenta(
              logro: x,
              hecho: e.logros.containsKey(x.id),
              nuevo: _nuevos.contains(x.id),
              valor: x.valor(c),
            ),
        ]),
      ],
    );
  }

  static IconData _iconoDelGrupo(String g) => switch (g) {
        'carreras' => Icons.timeline,
        'jaula' => Icons.sports_mma,
        'cinturones' => Icons.emoji_events,
        'hazanas' => Icons.auto_awesome,
        'oficios' => Icons.work,
        'coleccion' => Icons.collections_bookmark,
        'constancia' => Icons.local_fire_department,
        _ => Icons.group,
      };

  // ── Títulos y marcos ───────────────────────────────────────────────────

  Widget _distintivos(EstadoDeCuenta e) {
    final Set<String> conseguidos = e.conseguidos;
    final int nivel = e.nivel;
    return PanelCard(
      key: const Key('titulosYMarcos'),
      etiqueta: 'Títulos y marcos',
      icono: Icons.badge,
      acento: AppColors.gold,
      extra: '${e.titulosGanados.length + e.marcosGanados.length}/${kTitulos.length + kMarcos.length}',
      children: [
        Tx('Elige qué título y qué marco luce tu perfil. Tus amigos los ven al compararos.',
            style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.35)),
        const SizedBox(height: 10),
        Tx('TÍTULO', style: AppTheme.label(size: 10)),
        const SizedBox(height: 6),
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final t in kTitulos)
            ChipCinta(
              t.nombre,
              key: Key('titulo-${t.id}'),
              elegida: e.tituloPuesto.id == t.id,
              icono: t.ganado(conseguidos, nivel) ? null : Icons.lock,
              onTap: t.ganado(conseguidos, nivel)
                  ? () => Cuenta.ponerTitulo(t.id)
                  : () => avisar(context, '${traducir(t.nombre)}: ${traducir(t.comoSeGana)}', icono: Icons.lock),
            ),
        ]),
        const SizedBox(height: 14),
        Tx('MARCO', style: AppTheme.label(size: 10)),
        const SizedBox(height: 6),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final m in kMarcos) _marco(m, e.marcoPuesto.id == m.id, m.ganado(conseguidos, nivel), nivel),
        ]),
      ],
    );
  }

  Widget _marco(Distintivo m, bool puesto, bool ganado, int nivel) {
    return Semantics(
      button: true,
      selected: puesto,
      label: traducir(m.nombre),
      child: Pressable(
        key: Key('marco-${m.id}'),
        onTap: ganado
            ? () => Cuenta.ponerMarco(m.id)
            : () => avisar(context, '${traducir(m.nombre)}: ${traducir(m.comoSeGana)}', icono: Icons.lock),
        child: SizedBox(
          width: 62,
          child: Column(children: [
            Stack(alignment: Alignment.center, children: [
              AvatarDePerfil(nivel: nivel, marco: m.id, lado: 48, apagado: !ganado),
              if (!ganado) const Icon(Icons.lock, size: 18, color: AppColors.silver),
              if (puesto)
                const Positioned(right: 0, bottom: 0, child: MarcaDeEleccion(activa: true, lado: 16)),
            ]),
            const SizedBox(height: 4),
            Tx(m.nombre,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTheme.label(size: 9, color: puesto ? AppColors.gold : AppColors.muted)),
          ]),
        ),
      ),
    );
  }

  // ── Amigos ─────────────────────────────────────────────────────────────

  Widget _amigos(EstadoDeCuenta e) {
    final List<AmigoGuardado> l = e.amigos.values.toList()..sort((a, b) => b.dia.compareTo(a.dia));
    return PanelCard(
      key: const Key('tusAmigos'),
      etiqueta: 'Tus amigos',
      icono: Icons.group,
      acento: AppColors.cornerBlue,
      extra: '${l.length}',
      children: [
        if (l.isEmpty)
          Tx('Aún no te has comparado con nadie. Escanea el QR de un amigo desde Comparar.',
              style: AppTheme.body(size: 12.5, color: AppColors.muted, height: 1.35))
        else ...[
          Tx('Invitados por ti: ${e.amigosInvitados}', style: AppTheme.body(size: 12, color: AppColors.silver)),
          const SizedBox(height: 8),
          for (final a in l.take(20)) _FilaDeAmigo(amigo: a, yo: e),
        ],
      ],
    );
  }

  // ── El código que canjeaste ────────────────────────────────────────────

  Widget _invitacion(EstadoDeCuenta e) {
    if (e.invitadoPor.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.md),
        child: Tx('Te invitó el código ${codigoFormateado(e.invitadoPor)}.',
            textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.muted)),
      );
    }
    return GhostButton(
      key: const Key('canjearDesdePerfil'),
      label: '¿Te invitó alguien? Canjea su código',
      icon: Icons.redeem,
      height: 44,
      onPressed: () => canjearCodigo(context),
    );
  }
}

/// Un amigo de la lista: su emblema, su nombre y su nivel. Al tocarlo, la
/// comparación con lo que tenía la última vez.
class _FilaDeAmigo extends StatelessWidget {
  final AmigoGuardado amigo;
  final EstadoDeCuenta yo;
  const _FilaDeAmigo({required this.amigo, required this.yo});

  @override
  Widget build(BuildContext context) {
    final PerfilPublico p = amigo.perfil;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        key: Key('amigo-${p.codigo}'),
        onTap: () => abrirComparacion(context, p, guardado: true),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: AppTheme.panel(color: AppColors.surface, border: acentoDelMarco(p.marco).withValues(alpha: 0.4)),
          child: Row(children: [
            AvatarDePerfil(nivel: p.nivel, marco: p.marco, lado: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                // El alias lo escribe el jugador: no se traduce.
                Text(p.nombreVisible, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.display(size: 14)),
                Tx(tituloDe(p.titulo).nombre, maxLines: 1, style: AppTheme.label(size: 9.5, color: AppColors.muted)),
              ]),
            ),
            if (amigo.loInvitaste) ...[
              const TagChip('Invitado', color: AppColors.success, icono: Icons.person_add),
              const SizedBox(width: 6),
            ],
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ]),
        ),
      ),
    );
  }
}

/// Dos columnas (Column de Rows: dentro de una lista).
class _Rejilla extends StatelessWidget {
  final List<Widget> hijos;
  const _Rejilla(this.hijos);

  @override
  Widget build(BuildContext context) => Column(children: [
        for (int i = 0; i < hijos.length; i += 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Expanded(child: hijos[i]),
                const SizedBox(width: 8),
                Expanded(child: i + 1 < hijos.length ? hijos[i + 1] : const SizedBox.shrink()),
              ]),
            ),
          ),
      ]);
}

/// El anillo de los logros de cuenta.
class _AnilloDeCuenta extends StatelessWidget {
  final int hechos, total, nuevos;
  const _AnilloDeCuenta({required this.hechos, required this.total, required this.nuevos});

  @override
  Widget build(BuildContext context) {
    final double p = total == 0 ? 0 : hechos / total;
    return Container(
      key: const Key('anilloDeCuenta'),
      padding: const EdgeInsets.all(14),
      decoration: AppTheme.panel(
        cut: AppCut.hero,
        border: AppColors.gold.withValues(alpha: 0.45),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Marca.sangre.withValues(alpha: 0.5), AppColors.surface],
        ),
      ),
      child: Row(children: [
        SizedBox(
          width: 78,
          height: 78,
          child: CustomPaint(
            painter: _Anillo(p),
            child: Center(child: Text('${(p * 100).round()}%', style: AppTheme.stat(size: 20, color: AppColors.gold))),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('Logros de tu cuenta'.toUpperCase(), style: AppTheme.display(size: 18)),
            const SizedBox(height: 4),
            Tx('$hechos de $total conseguidos', style: AppTheme.body(size: 13, color: AppColors.chalk)),
            if (nuevos > 0)
              Tx('$nuevos nuevos desde la última vez', style: AppTheme.body(size: 12, color: AppColors.gold)),
            Tx('Suman todas tus carreras. Los de cada carrera siguen en la app Logros del móvil de esa partida.',
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ]),
        ),
      ]),
    );
  }
}

class _Anillo extends CustomPainter {
  final double p;
  const _Anillo(this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final Rect r = Offset.zero & size;
    final Paint fondo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = Colors.white.withValues(alpha: 0.12);
    final Paint arco = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(colors: [Marca.oroHondo, Marca.oro, Marca.oroClaro, Marca.oroHondo]).createShader(r);
    canvas.drawArc(r.deflate(4), 0, 2 * pi, false, fondo);
    if (p > 0) canvas.drawArc(r.deflate(4), -pi / 2, 2 * pi * p, false, arco);
  }

  @override
  bool shouldRepaint(covariant _Anillo old) => old.p != p;
}

/// Una insignia de logro de cuenta: con su progreso mientras no está hecho.
class _InsigniaDeCuenta extends StatelessWidget {
  final LogroDeCuenta logro;
  final bool hecho, nuevo;
  final int valor;
  const _InsigniaDeCuenta({required this.logro, required this.hecho, required this.nuevo, required this.valor});

  @override
  Widget build(BuildContext context) {
    final Color c = hecho ? AppColors.gold : AppColors.faint;
    final double p = (valor / max(1, logro.meta)).clamp(0.0, 1.0);
    return Container(
      key: Key('logroDeCuenta-${logro.id}'),
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
      decoration: AppTheme.panel(
        color: hecho ? Color.alphaBlend(c.withValues(alpha: 0.10), AppColors.card) : AppColors.surface,
        border: nuevo ? Marca.brasa : (hecho ? c.withValues(alpha: 0.5) : AppColors.border),
        width: nuevo ? 1.6 : 1,
      ),
      child: Column(children: [
        Stack(clipBehavior: Clip.none, children: [
          Container(
            width: 46,
            height: 46,
            decoration: ShapeDecoration(
              gradient: hecho ? Marca.metal : null,
              color: hecho ? null : AppColors.bg,
              shape: OctagonBorder(
                  cut: 13, side: BorderSide(color: hecho ? Marca.tinta : AppColors.border, width: hecho ? 2 : 1)),
            ),
            child: Icon(hecho ? _icono(logro) : Icons.lock_outline, color: hecho ? Marca.tinta : AppColors.muted, size: 21),
          ),
          if (logro.ventaja)
            const Positioned(
              right: -8,
              top: -6,
              child: Icon(Icons.rocket_launch, size: 15, color: AppColors.success),
            ),
        ]),
        const SizedBox(height: 7),
        if (nuevo) ...[
          const TagChip('Nuevo', color: Marca.brasa, relleno: true),
          const SizedBox(height: 4),
        ],
        Tx(logro.nombre,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 12, color: hecho ? AppColors.text : AppColors.silver, weight: FontWeight.w800, height: 1.15)),
        const SizedBox(height: 3),
        Tx(logro.descripcion,
            maxLines: 3,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 10.5, color: AppColors.muted, height: 1.2)),
        if (!hecho && logro.meta > 1) ...[
          const SizedBox(height: 6),
          GlowBar(value: p, color: AppColors.gold, height: 4),
          const SizedBox(height: 3),
          Text('${_corto(min(valor, logro.meta))} / ${_corto(logro.meta)}',
              style: AppTheme.label(size: 9, color: AppColors.muted)),
        ],
      ]),
    );
  }

  /// 1.000.000 -> 1M; 25.000 -> 25K.
  static String _corto(int v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(v % 1000000 == 0 ? 0 : 1)}M';
    if (v >= 10000) return '${v ~/ 1000}K';
    return '$v';
  }

  static IconData _icono(LogroDeCuenta l) => switch (l.grupo) {
        'carreras' => Icons.timeline,
        'jaula' => l.id.startsWith('ko')
            ? Icons.flash_on
            : (l.id.startsWith('sub') ? Icons.all_inclusive : Icons.sports_mma),
        'cinturones' => Icons.emoji_events,
        'hazanas' => Icons.auto_awesome,
        'oficios' => Icons.work,
        'coleccion' => Icons.collections_bookmark,
        'constancia' => Icons.local_fire_department,
        _ => Icons.group,
      };
}
