/// Lo que se hace con otros fuera de la liga: las misiones de la semana, retar a
/// un amigo, ver peleas compartidas, el salón de campeones y tu estilo propio.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../theme/app_theme.dart';
import '../../traduccion/traducir.dart';
import '../../widgets/glow_bar.dart';
import '../../widgets/kit.dart';
import '../../widgets/tx.dart';
import '../red.dart';
import 'comun.dart';
import 'juego.dart';
import 'pelea.dart';
import 'piezas.dart';

/// Comparte [texto]; si el móvil no puede, lo deja copiado.
Future<void> compartirTexto(BuildContext context, String texto) async {
  final ScaffoldMessengerState avisos = ScaffoldMessenger.of(context);
  try {
    await SharePlus.instance.share(ShareParams(text: texto));
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: texto));
    avisos.showSnackBar(SnackBar(content: Tx('Copiado: pégalo donde quieras.', style: AppTheme.body(size: 14))));
  }
}

// ── Misiones ──────────────────────────────────────────────────────────

class MisionesPanel extends StatelessWidget {
  const MisionesPanel({super.key, required this.misiones, required this.alCobrar});

  final List<Mision> misiones;
  final ValueChanged<Mision> alCobrar;

  @override
  Widget build(BuildContext context) => PanelCard(
    etiqueta: 'Misiones de la semana',
    icono: Icons.flag,
    children: [
      for (final Mision m in misiones)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Tx(m.texto, style: AppTheme.body(size: 13.5, color: m.cobrada ? AppColors.muted : AppColors.text)),
                    const SizedBox(height: 5),
                    GlowBar(
                      value: m.hecho / m.meta,
                      color: m.hecho >= m.meta ? AppColors.success : AppTheme.skin.ink,
                      height: 7,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 86,
                child: m.cobrada
                    ? const Icon(Icons.check_circle, color: AppColors.success, size: 24)
                    : m.lista
                    ? GhostButton(
                        key: Key('cobrar_${m.n}'),
                        label: '+${m.premio}',
                        icon: Icons.bolt,
                        color: AppColors.gold,
                        height: 38,
                        onPressed: () => alCobrar(m),
                      )
                    : Column(
                        children: [
                          Text('${m.hecho}/${m.meta}', style: AppTheme.stat(size: 16)),
                          Text('+${m.premio}', style: AppTheme.label(size: 11, color: AppColors.gold)),
                        ],
                      ),
              ),
            ],
          ),
        ),
    ],
  );
}

// ── Retar a un amigo y ver peleas ─────────────────────────────────────

class RetoOnline extends StatefulWidget {
  const RetoOnline({super.key, required this.servicio, required this.estado});

  final ServicioOnline servicio;
  final EstadoOnline estado;

  @override
  State<RetoOnline> createState() => _RetoOnlineState();
}

class _RetoOnlineState extends State<RetoOnline> {
  final TextEditingController _codigo = TextEditingController(), _repeticion = TextEditingController();
  String? _mio;
  Timer? _espera;
  bool _ocupado = false;

  @override
  void initState() {
    super.initState();
    widget.servicio.miCodigo().then(
      (c) {
        if (mounted) setState(() => _mio = c);
      },
      onError: (Object e) {
        if (mounted) avisarError(context, e);
      },
    );
    _esperar();
  }

  /// Mientras esta pantalla está abierta, un amigo puede entrar en vivo.
  void _esperar() {
    _espera?.cancel();
    _espera = Timer.periodic(const Duration(seconds: 4), (_) async {
      if (_ocupado || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
      try {
        final String? id = await widget.servicio.esperarReto();
        if (id != null && mounted && !_ocupado) await _pelear(id);
      } catch (_) {
        // Se vuelve a preguntar solo.
      }
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    _codigo.dispose();
    _repeticion.dispose();
    super.dispose();
  }

  Future<void> _pelear(String id) async {
    _ocupado = true;
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PeleaOnline(servicio: widget.servicio, antes: widget.estado, pelea: id),
      ),
    );
    _ocupado = false;
  }

  Future<void> _retar() async {
    if (_ocupado) return;
    FocusScope.of(context).unfocus();
    try {
      final String id = await widget.servicio.retar(_codigo.text);
      if (mounted) await _pelear(id);
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
  }

  Future<void> _ver() async {
    FocusScope.of(context).unfocus();
    try {
      final VistaPelea v = await widget.servicio.repeticion(_repeticion.text);
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => PeleaOnline(servicio: widget.servicio, antes: widget.estado, repeticion: v),
        ),
      );
    } catch (e) {
      if (mounted) avisarError(context, e);
    }
  }

  Widget _campo(TextEditingController c, String pista, IconData icono, Key key) => TextField(
    key: key,
    controller: c,
    maxLength: 6,
    textCapitalization: TextCapitalization.characters,
    onChanged: (_) => setState(() {}),
    style: AppTheme.stat(size: 22),
    decoration: InputDecoration(hintText: traducir(pista), prefixIcon: Icon(icono), counterText: ''),
  );

  @override
  Widget build(BuildContext context) => MarcoOnline(
    titulo: 'Con amigos',
    hijos: [
      PanelCard(
        etiqueta: 'Tu código',
        icono: Icons.qr_code,
        children: [
          Text(
            _mio ?? '······',
            key: const Key('miCodigo'),
            textAlign: TextAlign.center,
            style: AppTheme.stat(size: 44, color: AppColors.gold),
          ),
          Tx(
            'Pásaselo a un amigo. Si tienes esta pantalla abierta, peleáis en directo; si no, pelea contra tu peleador guardado.',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 13, color: AppColors.muted),
          ),
          const SizedBox(height: 10),
          GhostButton(
            label: 'Compartir mi código',
            icon: Icons.share,
            onPressed: _mio == null
                ? null
                : () => compartirTexto(context, '${traducir('Rétame en BeStar MMA con este código:')} $_mio'),
          ),
        ],
      ),
      PanelCard(
        etiqueta: 'Retar a un amigo',
        icono: Icons.sports_mma,
        children: [
          _campo(_codigo, 'Código de tu amigo', Icons.person_search, const Key('codigoAmigo')),
          const SizedBox(height: 8),
          CtaButton(
            key: const Key('retar'),
            label: 'Retar',
            height: 50,
            onPressed: _codigo.text.trim().length == 6 ? _retar : null,
          ),
          const SizedBox(height: 6),
          Tx(
            'No da puntos ni quita: es por orgullo.',
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 12, color: AppColors.muted),
          ),
        ],
      ),
      PanelCard(
        etiqueta: 'Ver una pelea',
        icono: Icons.play_circle_outline,
        children: [
          _campo(_repeticion, 'Código de la pelea', Icons.movie_outlined, const Key('codigoPelea')),
          const SizedBox(height: 8),
          GhostButton(label: 'Ver la pelea', onPressed: _repeticion.text.trim().length == 6 ? _ver : null),
        ],
      ),
    ],
  );
}

// ── Salón de campeones ────────────────────────────────────────────────

class SalonOnline extends StatefulWidget {
  const SalonOnline({super.key, required this.servicio});

  final ServicioOnline servicio;

  @override
  State<SalonOnline> createState() => _SalonOnlineState();
}

class _SalonOnlineState extends State<SalonOnline> {
  late final Future<List<TemporadaDelSalon>> _temporadas = widget.servicio.salon();

  static const List<Color> _metales = [Color(0xFFE9B949), Color(0xFFC9CED6), Color(0xFFCD7F4A)];

  @override
  Widget build(BuildContext context) => FutureBuilder<List<TemporadaDelSalon>>(
    future: _temporadas,
    builder: (context, s) => MarcoOnline(
      titulo: 'Salón de campeones',
      noche: true,
      hijos: [
        if (s.hasError) Tx(textoDelError(s.error!), style: AppTheme.body(size: 14)),
        if (s.connectionState != ConnectionState.done) const Center(child: CircularProgressIndicator()),
        if (s.data != null && s.data!.isEmpty)
          Column(
            children: [
              const SizedBox(height: 40),
              const Icon(Icons.emoji_events_outlined, size: 90, color: AppColors.gold),
              const SizedBox(height: 14),
              Tx('Todavía no hay campeones', textAlign: TextAlign.center, style: AppTheme.display(size: 22)),
              const SizedBox(height: 6),
              Tx(
                'Al acabar cada temporada, los diez mejores quedan aquí para siempre.',
                textAlign: TextAlign.center,
                style: AppTheme.body(size: 14, color: AppColors.silver),
              ),
            ],
          ),
        for (final TemporadaDelSalon t in s.data ?? const <TemporadaDelSalon>[])
          PanelCard(
            etiqueta: 'Temporada ${t.temporada}',
            icono: Icons.emoji_events,
            children: [
              for (final f in t.filas)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 34,
                        child: f.puesto <= 3
                            ? Icon(Icons.workspace_premium, color: _metales[f.puesto - 1], size: 26)
                            : Text('${f.puesto}', style: AppTheme.stat(size: 17, color: AppColors.silver)),
                      ),
                      Expanded(
                        // Nombre y apodo los escribe cada jugador.
                        child: Text(
                          f.apodo.isEmpty ? f.nombre : '${f.nombre} «${f.apodo}»',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.display(size: f.puesto <= 3 ? 17 : 14),
                        ),
                      ),
                      EscudoDivision(f.division, lado: 30),
                    ],
                  ),
                ),
              if (t.gimnasios.isNotEmpty) ...[
                const Divider(height: 20),
                Tx('GIMNASIOS', style: AppTheme.label(size: 11, color: AppColors.gold)),
                for (final g in t.gimnasios)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Row(
                      children: [
                        EscudoGimnasio(g.insignia, lado: 30),
                        const SizedBox(width: 10),
                        Expanded(child: Text(g.nombre, style: AppTheme.body(size: 14))),
                        const Icon(Icons.emoji_events, size: 16, color: AppColors.gold),
                        const SizedBox(width: 3),
                        Text('${g.trofeos}', style: AppTheme.stat(size: 16)),
                      ],
                    ),
                  ),
              ],
            ],
          ),
      ],
    ),
  );
}

// ── Personalizar ──────────────────────────────────────────────────────

/// El marco con el que sales a pelear: color y icono de cada entrada.
const List<(Color, IconData)> _entradas = [
  (AppColors.silver, Icons.sports_mma),
  (Color(0xFFE5642B), Icons.local_fire_department),
  (Color(0xFFE9B949), Icons.workspace_premium),
  (Color(0xFF8A5CE0), Icons.nightlight_round),
];

/// Tu presentación: nombre, apodo y título, con el marco de tu entrada.
class Presentacion extends StatelessWidget {
  const Presentacion({
    super.key,
    required this.nombre,
    required this.apodo,
    required this.titulo,
    required this.entrada,
    this.calzon = 0,
  });

  Presentacion.de(Cartel c, {super.key})
    : nombre = c.nombre,
      apodo = c.apodo,
      titulo = c.titulo,
      entrada = c.entrada,
      calzon = c.calzon;

  final String nombre, apodo, titulo;
  final int entrada, calzon;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icono) = _entradas[entrada.clamp(0, _entradas.length - 1)];
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withValues(alpha: 0.28), AppColors.card]),
        border: Border.all(color: color, width: entrada == 0 ? 1 : 2),
      ),
      child: Row(
        children: [
          Icon(icono, color: color, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (apodo.isNotEmpty) Text('«${apodo.toUpperCase()}»', style: AppTheme.label(size: 12, color: color)),
                Text(
                  nombre.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.display(size: 22),
                ),
                Tx(
                  (kTitulos[titulo] ?? kTitulos['novato']!).$1,
                  style: AppTheme.body(size: 12, color: AppColors.silver),
                ),
              ],
            ),
          ),
          if (calzon > 0 && calzon < kColoresDeCalzon.length)
            Container(width: 18, height: 30, color: Color(kColoresDeCalzon[calzon])),
        ],
      ),
    );
  }
}

class PersonalizarOnline extends StatefulWidget {
  const PersonalizarOnline({super.key, required this.servicio, required this.estado});

  final ServicioOnline servicio;
  final EstadoOnline estado;

  @override
  State<PersonalizarOnline> createState() => _PersonalizarOnlineState();
}

class _PersonalizarOnlineState extends State<PersonalizarOnline> {
  late final TextEditingController _apodo = TextEditingController(text: widget.estado.apodo);
  late String _titulo = widget.estado.titulo;
  late int _calzon = widget.estado.calzon, _entrada = widget.estado.entrada;
  bool _ocupado = false;

  @override
  void dispose() {
    _apodo.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    setState(() => _ocupado = true);
    try {
      await widget.servicio.personalizar(_apodo.text.trim(), _titulo, _calzon, _entrada);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        avisarError(context, e);
        setState(() => _ocupado = false);
      }
    }
  }

  Widget _color(int i) {
    final bool abierto = widget.estado.division >= kDivisionDelCalzon[i];
    return Semantics(
      button: true,
      selected: i == _calzon,
      label: traducir(abierto ? 'Color del pantalón' : 'Color bloqueado'),
      child: GestureDetector(
        key: Key('calzon_$i'),
        onTap: abierto ? () => setState(() => _calzon = i) : null,
        child: Container(
          width: 64,
          height: 52,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: i == 0 ? AppTheme.skin.primary : Color(kColoresDeCalzon[i]),
            border: Border.all(color: i == _calzon ? Colors.white : AppColors.border, width: i == _calzon ? 3 : 1),
          ),
          child: abierto
              ? (i == _calzon ? const Icon(Icons.check, color: Colors.white) : null)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock, size: 16, color: Colors.white),
                    EscudoDivision(kDivisionDelCalzon[i], lado: 22),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final EstadoOnline e = widget.estado;
    return MarcoOnline(
      titulo: 'Tu estilo',
      abajo: CtaButton(key: const Key('guardarEstilo'), label: 'Guardar', onPressed: _ocupado ? null : _guardar),
      hijos: [
        Presentacion(nombre: e.nombre, apodo: _apodo.text.trim(), titulo: _titulo, entrada: _entrada, calzon: _calzon),
        const SizedBox(height: 8),
        TextField(
          controller: _apodo,
          maxLength: 16,
          onChanged: (_) => setState(() {}),
          style: AppTheme.body(size: 16),
          decoration: InputDecoration(hintText: traducir('Tu apodo'), prefixIcon: const Icon(Icons.campaign_outlined)),
        ),
        PanelCard(
          etiqueta: 'Color del pantalón',
          children: [
            Wrap(spacing: 8, runSpacing: 8, children: [for (int i = 0; i < kColoresDeCalzon.length; i++) _color(i)]),
            const SizedBox(height: 8),
            Tx('Los colores se abren al subir de división.', style: AppTheme.body(size: 12, color: AppColors.muted)),
          ],
        ),
        PanelCard(
          etiqueta: 'Entrada',
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (int i = 0; i < kEntradas.length; i++)
                  ChipCinta(
                    kEntradas[i],
                    icono: _entradas[i].$2,
                    elegida: i == _entrada,
                    onTap: () => setState(() => _entrada = i),
                  ),
              ],
            ),
          ],
        ),
        PanelCard(
          etiqueta: 'Título',
          children: [
            for (final MapEntry<String, (String, String)> t in kTitulos.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    ChipCinta(
                      t.value.$1,
                      elegida: t.key == _titulo,
                      onTap: e.titulos.contains(t.key) ? () => setState(() => _titulo = t.key) : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Tx(t.value.$2, style: AppTheme.body(size: 12, color: AppColors.muted)),
                    ),
                    Icon(
                      e.titulos.contains(t.key) ? Icons.check_circle : Icons.lock,
                      size: 16,
                      color: e.titulos.contains(t.key) ? AppColors.success : AppColors.faint,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
