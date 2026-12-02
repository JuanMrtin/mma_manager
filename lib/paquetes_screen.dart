import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'league.dart';
import 'name_overrides.dart';
import 'paquetes.dart';
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'traduccion/traducir.dart';

/// Paquetes de la comunidad: instalar (pegando el texto o desde un enlace),
/// activar, ordenar y quitar paquetes de nombres; y sacar los cambios propios
/// del editor como un paquete para compartirlos. Ver `paquetes.dart`.
class PaquetesScreen extends StatefulWidget {
  /// Vuelve a cargar la partida en marcha para que los nombres cambien ya. null
  /// desde el menú: no hay ninguna.
  final Future<void> Function()? alAplicar;

  /// Elegir un archivo: los tests ponen el suyo.
  final Future<List<int>?> Function()? elegirArchivo;

  const PaquetesScreen({super.key, this.alAplicar, this.elegirArchivo});

  @override
  State<PaquetesScreen> createState() => _PaquetesScreenState();
}

class _PaquetesScreenState extends State<PaquetesScreen> {
  final ServicioPaquetes _svc = ServicioPaquetes.instancia;
  String? _mensaje;
  bool _esError = false;
  bool _ocupado = false;

  /// Hay cambios de nombres que la partida en marcha aún no enseña.
  bool _porAplicar = false;
  final ScrollController _desliz = ScrollController();

  @override
  void initState() {
    super.initState();
    _svc.addListener(_alCambiar);
  }

  @override
  void dispose() {
    _svc.removeListener(_alCambiar);
    _desliz.dispose();
    super.dispose();
  }

  void _alCambiar() {
    if (mounted) setState(() {});
  }

  void _decir(String m, {bool error = false}) {
    if (error) {
      sfx(Sfx.error);
    } else {
      Haptics.confirma();
    }
    setState(() {
      _mensaje = m;
      _esError = error;
    });
    // El mensaje va arriba: que se vea.
    if (_desliz.hasClients) {
      _desliz.animateTo(0, duration: AppMotion.medium, curve: AppMotion.enter);
    }
  }

  /// Un archivo del móvil: lo cómodo, y lo único para uno grande (Android no
  /// deja pegar un texto así).
  Future<void> _elegirArchivo() async {
    try {
      List<int>? bytes;
      if (widget.elegirArchivo != null) {
        bytes = await widget.elegirArchivo!();
      } else {
        final XFile? f = await openFile(acceptedTypeGroups: const [
          XTypeGroup(
            label: 'JSON',
            extensions: ['json', 'txt'],
            mimeTypes: ['application/json', 'text/plain', 'application/octet-stream'],
            uniformTypeIdentifiers: ['public.json', 'public.text'],
          ),
        ]);
        if (f == null) return;
        if (!mounted) return;
        setState(() => _ocupado = true);
        bytes = await f.readAsBytes();
      }
      if (bytes == null || !mounted) return;
      setState(() => _ocupado = false);
      await _leer(ServicioPaquetes.textoDeArchivo(bytes));
    } catch (e) {
      if (!mounted) return;
      setState(() => _ocupado = false);
      _decir(e is String ? e : 'No se ha podido abrir el archivo.', error: true);
    }
  }

  // ── Añadir ──────────────────────────────────────────────────────────────

  Future<void> _pegar() async {
    // Si lo copiado ya es un paquete, directo a la vista previa.
    try {
      final d = await Clipboard.getData(Clipboard.kTextPlain);
      final String copiado = d?.text ?? '';
      if (copiado.contains(kFormatoPaquete) && _svc.leer(copiado).ok) {
        if (mounted) await _leer(copiado);
        return;
      }
    } catch (_) {
      // Sin permiso para mirar lo copiado: se pega a mano.
    }
    if (!mounted) return;
    final ctrl = TextEditingController();
    final texto = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const Key('dialogoPegar'),
        title: Tx('Pegar un paquete', style: AppTheme.display(size: 19)),
        content: SizedBox(
          width: 420,
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            TextField(
              key: const Key('campoPaquete'),
              controller: ctrl,
              maxLines: 8,
              minLines: 5,
              style: AppTheme.body(size: 12, color: AppColors.text),
              decoration: InputDecoration(hintText: traducir('Pega aquí el texto del paquete')),
            ),
            const SizedBox(height: 6),
            TextButton.icon(
              onPressed: () async {
                final d = await Clipboard.getData(Clipboard.kTextPlain);
                if (d?.text != null) ctrl.text = d!.text!;
              },
              icon: const Icon(Icons.content_paste, size: 16),
              label: const Tx('Pegar del portapapeles'),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Tx('Cancelar')),
          TextButton(
            key: const Key('leerPaquete'),
            onPressed: () => Navigator.pop(ctx, ctrl.text),
            child: const Tx('Leer paquete'),
          ),
        ],
      ),
    );
    if (texto != null && texto.trim().isNotEmpty) await _leer(texto);
  }

  Future<void> _desdeEnlace() async {
    final ctrl = TextEditingController();
    final enlace = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('Descargar un paquete', style: AppTheme.display(size: 19)),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            key: const Key('campoEnlace'),
            controller: ctrl,
            autofocus: true,
            keyboardType: TextInputType.url,
            style: AppTheme.body(size: 14, color: AppColors.text),
            decoration: InputDecoration(labelText: traducir('Enlace (https://…)')),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          const SizedBox(height: 10),
          Tx('El enlace tiene que llevar directamente al archivo del paquete.',
              style: AppTheme.body(size: 12, color: AppColors.muted)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Tx('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Tx('Descargar')),
        ],
      ),
    );
    if (enlace == null || enlace.trim().isEmpty || !mounted) return;
    setState(() => _ocupado = true);
    try {
      final texto = await ServicioPaquetes.descargar(enlace);
      if (!mounted) return;
      setState(() => _ocupado = false);
      await _leer(texto);
    } catch (e) {
      if (!mounted) return;
      setState(() => _ocupado = false);
      _decir(e is String ? e : 'No se ha podido descargar el paquete.', error: true);
    }
  }

  Future<void> _leer(String texto) async {
    // El aviso del intento anterior ya no vale.
    setState(() {
      _ocupado = true;
      _mensaje = null;
    });
    // Fusionar once mil nombres lleva un momento: que se vea el indicador.
    await Future<void>.delayed(const Duration(milliseconds: 16));
    final r = _svc.leer(texto);
    if (!mounted) return;
    if (!r.ok) {
      setState(() => _ocupado = false);
      _decir(r.errores.join(' '), error: true);
      return;
    }
    final vista = _svc.vistaPrevia(r.paquete!, avisos: r.avisos);
    setState(() => _ocupado = false);
    final instalar = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _VistaPrevia(vista: vista),
    );
    if (instalar == true) {
      setState(() => _ocupado = true);
      await _svc.instalar(r.paquete!);
      if (!mounted) return;
      setState(() {
        _ocupado = false;
        _porAplicar = true;
      });
      _decir('Paquete instalado: ${r.paquete!.nombre}.');
    }
  }

  /// Los cambios del editor, como un paquete para compartir.
  Future<void> _copiarMisCambios() async {
    final ligasPorNombre = {for (final l in availableLeagues) NameOverrides.originalDeLiga(l): l};
    final peleadores = <PaquetePeleador>[];
    final ligas = <PaqueteLiga>[];
    final base = BaseDeNombres.nombres;
    NameOverrides.todos.forEach((original, nuevo) {
      final l = ligasPorNombre[original];
      if (l != null) {
        ligas.add(PaqueteLiga(id: l.acronym, nombre: nuevo));
      } else if (base.contains(original)) {
        peleadores.add(PaquetePeleador(id: original, nombre: nuevo));
      }
    });
    final p = Paquete(
      id: 'mis-cambios',
      nombre: 'Mis cambios',
      descripcion: 'Nombres cambiados con el editor de BeStar MMA.',
      peleadores: peleadores,
      ligas: ligas,
    );
    await Clipboard.setData(ClipboardData(text: const JsonEncoder.withIndent(' ').convert(p.toJson())));
    _decir('Copiados ${peleadores.length + ligas.length} cambios como paquete. Pégalo donde quieras compartirlo.');
  }

  Future<void> _quitar(PaqueteInstalado p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('¿Quitar ${p.paquete.nombre}?', style: AppTheme.display(size: 19)),
        content: Tx('Los nombres vuelven a los del juego (o a los de otro paquete que tengas). Tu carrera no se toca.',
            style: AppTheme.body(size: 14, height: 1.45)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Tx('No')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Tx('Quitar', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _svc.quitar(p.paquete.id);
    _porAplicar = true;
    if (mounted) _decir('Paquete quitado: ${p.paquete.nombre}.');
  }

  // ── Piezas ──────────────────────────────────────────────────────────────

  Widget _tarjetaPaquete(PaqueteInstalado e, int i) {
    final p = e.paquete;
    final Color acento = e.activo ? AppColors.gold : AppColors.faint;
    return OctaCard(
      key: Key('paquete-${p.id}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 6, 10),
      border: acento.withValues(alpha: e.activo ? 0.5 : 0.35),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(p.nombre,
                  style: AppTheme.display(size: 17, color: e.activo ? AppColors.text : AppColors.muted)),
              const SizedBox(height: 2),
              Tx(
                [
                  'v${p.version}',
                  if (p.autor.isNotEmpty) p.autor,
                ].join('  ·  '),
                style: AppTheme.body(size: 11.5, color: AppColors.muted),
              ),
            ]),
          ),
          Switch(
            key: Key('activar-${p.id}'),
            value: e.activo,
            onChanged: (v) {
              Haptics.seleccion();
              _porAplicar = true;
              _svc.activar(p.id, v);
            },
          ),
        ]),
        if (p.descripcion.isNotEmpty) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Tx(p.descripcion, style: AppTheme.body(size: 12.5, height: 1.4)),
          ),
        ],
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: Wrap(spacing: 6, runSpacing: 4, children: [
              if (p.peleadores.isNotEmpty) TagChip(_cifra(p.peleadores.length, 'peleador', 'peleadores'), color: acento),
              if (p.ligas.isNotEmpty) TagChip(_cifra(p.ligas.length, 'promotora', 'promotoras'), color: acento),
            ]),
          ),
          if (_svc.paquetes.length > 1) ...[
            IconButton(
              tooltip: traducir('Subir (manda menos)'),
              visualDensity: VisualDensity.compact,
              onPressed: i == 0
                  ? null
                  : () {
                      _porAplicar = true;
                      _svc.mover(p.id, -1);
                    },
              icon: const Icon(Icons.arrow_upward, size: 18),
            ),
            IconButton(
              tooltip: traducir('Bajar (manda más)'),
              visualDensity: VisualDensity.compact,
              onPressed: i == _svc.paquetes.length - 1
                  ? null
                  : () {
                      _porAplicar = true;
                      _svc.mover(p.id, 1);
                    },
              icon: const Icon(Icons.arrow_downward, size: 18),
            ),
          ],
          IconButton(
            key: Key('quitar-${p.id}'),
            tooltip: traducir('Quitar'),
            visualDensity: VisualDensity.compact,
            onPressed: () => _quitar(e),
            icon: const Icon(Icons.delete_outline, size: 19, color: AppColors.danger),
          ),
        ]),
      ]),
    );
  }

  static String _cifra(int n, String uno, String varios) => '${_miles(n)} ${n == 1 ? uno : varios}';

  static String _miles(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  Widget _resumenAplicado() {
    final inf = _svc.informe;
    final activos = _svc.paquetes.where((p) => p.activo).length;
    if (activos == 0) return const SizedBox.shrink();
    final partes = [
      if (inf.peleadores > 0) _cifra(inf.peleadores, 'peleador', 'peleadores'),
      if (inf.apodos > 0) _cifra(inf.apodos, 'apodo', 'apodos'),
      if (inf.ligas > 0) _cifra(inf.ligas, 'promotora', 'promotoras'),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 6),
      child: Tx(
        partes.isEmpty
            ? 'Los paquetes activos no cambian nada de este juego.'
            : 'Ahora mismo cambian ${partes.join(', ')}.'
                '${inf.choques.isEmpty ? '' : ' ${_cifra(inf.choques.length, 'nombre no se usa porque', 'nombres no se usan porque')} ya lo lleva otro peleador.'}',
        style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.4),
      ),
    );
  }

  Widget _paso(int n, String titulo, String detalle) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const ShapeDecoration(
                color: Marca.tinta,
                shape: OctagonBorder(cut: 9, side: BorderSide(color: AppColors.gold, width: 1.5))),
            child: Tx('$n', style: AppTheme.stat(size: 15, color: AppColors.gold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx(titulo, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w700)),
              Tx(detalle, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            ]),
          ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final instalados = _svc.paquetes;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.silver, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Tx('PAQUETES DE LA COMUNIDAD', style: AppTheme.display(size: 20)),
      ),
      body: SafeArea(
        child: Stack(children: [
          ListView(
            controller: _desliz,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            children: [
              Tx(
                'Un paquete cambia los nombres de peleadores y promotoras, solo en tu móvil. Los hace la '
                'comunidad: el juego no trae ninguno. Lo que cambies tú con el editor manda sobre los paquetes.',
                style: AppTheme.body(size: 13, height: 1.45),
              ),
              const SizedBox(height: 14),
              if (instalados.isEmpty) ...[
                _paso(1, 'Consigue el archivo del paquete', 'Termina en .json. Guárdalo en tu móvil o copia su enlace.'),
                _paso(2, 'Ábrelo aquí', 'Elige el archivo, pega el enlace o pega su texto.'),
                _paso(3, 'Mira lo que cambia e instálalo', 'Se puede apagar o quitar cuando quieras. Tu carrera no se toca.'),
                const SizedBox(height: 6),
              ],
              CtaButton(
                key: const Key('botonElegirPaquete'),
                label: 'ELEGIR UN ARCHIVO',
                icon: Icons.folder_open,
                onPressed: _ocupado ? null : _elegirArchivo,
              ),
              const SizedBox(height: 8),
              GhostButton(
                label: 'DESCARGAR DE UN ENLACE',
                icon: Icons.link,
                onPressed: _ocupado ? null : _desdeEnlace,
              ),
              const SizedBox(height: 8),
              GhostButton(
                key: const Key('botonPegarPaquete'),
                label: 'PEGAR UN PAQUETE',
                icon: Icons.content_paste,
                onPressed: _ocupado ? null : _pegar,
              ),
              if (_porAplicar && widget.alAplicar != null) ...[
                const SizedBox(height: 12),
                OctaCard(
                  key: const Key('aplicarPaquetes'),
                  margin: EdgeInsets.zero,
                  border: AppColors.gold,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Tx('Tu partida todavía enseña los nombres de antes.',
                        style: AppTheme.body(size: 13, color: AppColors.text, weight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    CtaButton(
                      key: const Key('botonAplicarPaquetes'),
                      label: 'APLICAR A MI PARTIDA',
                      icon: Icons.refresh,
                      height: 48,
                      color: AppColors.gold,
                      onColor: Marca.tinta,
                      onPressed: _ocupado
                          ? null
                          : () async {
                              setState(() => _ocupado = true);
                              await widget.alAplicar!();
                            },
                    ),
                  ]),
                ),
              ],
              if (_mensaje != null) ...[
                const SizedBox(height: 12),
                Container(
                  key: const Key('mensajePaquetes'),
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: (_esError ? AppColors.danger : AppColors.success).withValues(alpha: 0.08),
                    border: Border(
                        left: BorderSide(color: _esError ? AppColors.danger : AppColors.success, width: 3)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(_esError ? Icons.error_outline : Icons.check_circle_outline,
                        size: 17, color: _esError ? AppColors.danger : AppColors.success),
                    const SizedBox(width: 8),
                    Expanded(child: Tx(_mensaje!, style: AppTheme.body(size: 12.5, height: 1.4))),
                  ]),
                ),
              ],
              const SizedBox(height: 16),
              AppTheme.sectionHeader(instalados.isEmpty ? 'Instalados' : 'Instalados (${instalados.length})'),
              if (instalados.isEmpty)
                const EmptyNote(
                  icono: Icons.inventory_2_outlined,
                  texto: 'No tienes ningún paquete todavía.',
                )
              else ...[
                _resumenAplicado(),
                for (int i = 0; i < instalados.length; i++) _tarjetaPaquete(instalados[i], i),
                if (instalados.length > 1)
                  Tx('Si dos paquetes cambian lo mismo, manda el de más abajo.',
                      style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ],
              const SizedBox(height: 14),
              Tx(
                'Las promotoras cambian en el acto. Los peleadores, al cargar la partida: si estás jugando, usa '
                '«Aplicar a mi partida».',
                style: AppTheme.body(size: 11.5, color: AppColors.muted, height: 1.4),
              ),
              if (NameOverrides.hayAlguno) ...[
                const SizedBox(height: 16),
                AppTheme.sectionHeader('Compartir'),
                GhostButton(
                  label: 'COPIAR MIS CAMBIOS COMO PAQUETE',
                  icon: Icons.ios_share,
                  onPressed: _ocupado ? null : _copiarMisCambios,
                ),
              ],
            ],
          ),
          if (_ocupado)
            Positioned.fill(
              child: ColoredBox(
                color: AppColors.bg.withValues(alpha: 0.6),
                child: const Center(child: CircularProgressIndicator(color: AppColors.gold)),
              ),
            ),
        ]),
      ),
    );
  }
}

class _VistaPrevia extends StatelessWidget {
  final VistaPreviaPaquete vista;
  const _VistaPrevia({required this.vista});

  @override
  Widget build(BuildContext context) {
    final p = vista.paquete;
    final inf = vista.informe;
    final cambia = [
      if (inf.peleadores > 0) _PaquetesScreenState._cifra(inf.peleadores, 'peleador', 'peleadores'),
      if (inf.apodos > 0) _PaquetesScreenState._cifra(inf.apodos, 'apodo', 'apodos'),
      if (inf.ligas > 0) _PaquetesScreenState._cifra(inf.ligas, 'promotora', 'promotoras'),
    ];
    final notas = <String>[
      if (inf.peleadoresDesconocidos > 0)
        '${_PaquetesScreenState._cifra(inf.peleadoresDesconocidos, 'peleador no está', 'peleadores no están')} en el juego y se ignora${inf.peleadoresDesconocidos == 1 ? '' : 'n'}.',
      if (inf.ligasDesconocidas > 0)
        '${_PaquetesScreenState._cifra(inf.ligasDesconocidas, 'promotora no está', 'promotoras no están')} en el juego.',
      ...inf.choques.take(3),
      if (inf.choques.length > 3) 'Y ${inf.choques.length - 3} nombres más que ya lleva otro peleador.',
      ...vista.avisos,
    ];
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(p.nombre, style: AppTheme.display(size: 22)),
            const SizedBox(height: 2),
            Tx(['v${p.version}', if (p.autor.isNotEmpty) p.autor].join('  ·  '),
                style: AppTheme.body(size: 12, color: AppColors.muted)),
            if (vista.sustituyeVersion != null) ...[
              const SizedBox(height: 8),
              TagChip('SUSTITUYE A LA v${vista.sustituyeVersion}', color: AppColors.warning),
            ],
            if (p.descripcion.isNotEmpty) ...[
              const SizedBox(height: 10),
              Tx(p.descripcion, style: AppTheme.body(size: 13, height: 1.45)),
            ],
            const SizedBox(height: 14),
            Tx(
              cambia.isEmpty ? 'Este paquete no cambia nada de este juego.' : 'Cambia ${cambia.join(', ')}.',
              style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600),
            ),
            for (final n in notas) ...[
              const SizedBox(height: 6),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.info_outline, size: 14, color: AppColors.warning),
                ),
                const SizedBox(width: 6),
                Expanded(child: Tx(n, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.4))),
              ]),
            ],
            const SizedBox(height: 18),
            CtaButton(
              key: const Key('instalarPaquete'),
              label: vista.sustituyeVersion == null ? 'INSTALAR' : 'ACTUALIZAR',
              icon: Icons.download_done,
              onPressed: cambia.isEmpty ? null : () => Navigator.pop(context, true),
            ),
            const SizedBox(height: 8),
            GhostButton(label: 'CANCELAR', onPressed: () => Navigator.pop(context, false)),
          ]),
        ),
      ),
    );
  }
}
