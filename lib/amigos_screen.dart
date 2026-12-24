// ============================================================================
// AMIGOS — invitar con enlace y QR, canjear un código y comparar perfiles
//
// Sin servidor: tu QR lleva la ficha del juego en Google Play con tu perfil
// dentro (`qrDelPerfil`). Quien no tiene el juego llega a la ficha; quien lo
// tiene lo escanea desde Comparar y ve los dos perfiles lado a lado. Un amigo
// cuenta como invitado cuando, después de canjear tu código, os comparáis: su
// perfil dice qué código canjeó. La lógica, en lib/cuenta.dart.
// ============================================================================
import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import 'compras.dart';
import 'crash_log.dart';
import 'cuenta.dart';
import 'mi_perfil_screen.dart' show AvatarDePerfil, acentoDelMarco, coloresDelMarco;
import 'sfx_service.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'traduccion/traducir.dart';
import 'widgets/aviso_movil.dart';
import 'widgets/kit.dart';
import 'widgets/tx.dart';
import 'widgets/por_partes.dart';

Future<void> abrirInvitar(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InvitarScreen()));

Future<void> abrirComparar(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CompararScreen()));

/// La comparación con [amigo]. [guardado]: viene de tu lista de amigos y no
/// se vuelve a anotar.
Future<void> abrirComparacion(BuildContext context, PerfilPublico amigo, {bool guardado = false}) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ComparacionScreen(amigo: amigo, guardado: guardado)));

/// El escáner solo está en los móviles (y en el Mac): en Windows se pega el
/// código.
bool get hayEscaner =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

/// La hoja de compartir del sistema. Si no se puede (un escritorio sin
/// ella), el texto va al portapapeles.
Future<void> _compartir(BuildContext context, String texto, {required String asunto}) async {
  // En un iPad la hoja sale de un punto de la pantalla: sin él, no se abre.
  final RenderObject? caja = context.findRenderObject();
  final Rect? origen = caja is RenderBox && caja.hasSize && !caja.size.isEmpty
      ? Rect.fromCenter(center: caja.localToGlobal(caja.size.center(Offset.zero)), width: 1, height: 1)
      : null;
  try {
    await SharePlus.instance.share(ShareParams(text: texto, subject: asunto, sharePositionOrigin: origen));
  } catch (e, st) {
    CrashLog.record(e, st, source: 'compartir');
    await Clipboard.setData(ClipboardData(text: texto));
    if (context.mounted) avisar(context, traducir('Copiado: pégalo donde quieras.'), icono: Icons.content_copy);
  }
}

/// Lo que se dice al compartir la invitación.
String textoDeInvitacion(String codigo) => traducir(enIos
    ? '¡Juega a BeStar MMA conmigo! Canjea mi código ${codigoFormateado(codigo)} en Mi perfil y empezarás con ventaja.'
    : '¡Juega a BeStar MMA conmigo! Canjea mi código ${codigoFormateado(codigo)} en Mi perfil y empezarás con ventaja: ${enlaceDeInvitacion(codigo)}');

/// Lo que se dice al compartir el perfil.
String textoDelPerfil(PerfilPublico p) => traducir(
    'Mi perfil de BeStar MMA. Para compararte conmigo, pega este código en Mi perfil, Comparar: ${codificarPerfil(p)}');

/// Canjear el código de un amigo: el diálogo y su resultado.
Future<void> canjearCodigo(BuildContext context, {String inicial = ''}) async {
  final ctrl = TextEditingController(text: inicial);
  final String? texto = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Tx('Canjear un código'.toUpperCase(), style: AppTheme.display(size: 20)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Tx('El código de invitación de un amigo, o su enlace. Solo se puede canjear uno.',
              style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
          const SizedBox(height: 8),
          TextField(
            key: const Key('campoCodigo'),
            controller: ctrl,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            style: AppTheme.body(size: 16, color: AppColors.text, weight: FontWeight.w700),
            decoration: InputDecoration(hintText: traducir('ABC-DEFG')),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
          const SizedBox(height: 8),
          GhostButton(
            label: 'Pegar',
            icon: Icons.content_paste,
            height: 38,
            onPressed: () async {
              final d = await Clipboard.getData(Clipboard.kTextPlain);
              if (d?.text != null) ctrl.text = d!.text!;
            },
          ),
        ]),
      ),
      actions: [
        BotonesDeDialogo(
          no: 'Cancelar',
          alNo: () => Navigator.pop(ctx),
          si: 'Canjear',
          claveSi: const Key('canjearCodigo'),
          alSi: () => Navigator.pop(ctx, ctrl.text),
        ),
      ],
    ),
  );
  // Sin dispose: el diálogo aún pinta el campo mientras se cierra, y un
  // controlador sin oyentes se va solo.
  if (texto == null || !context.mounted) return;
  final ResultadoDelCanje r = await Cuenta.canjear(texto);
  if (!context.mounted) return;
  if (r == ResultadoDelCanje.hecho) {
    Haptics.exito();
    sfx(Sfx.success);
  }
  avisar(
    context,
    switch (r) {
      ResultadoDelCanje.hecho =>
        traducir('¡Código canjeado! Tienes una ventaja de salida, el título Recomendado y el marco Amistad.'),
      ResultadoDelCanje.yaCanjeaste => traducir('Ya canjeaste un código: solo se puede una vez.'),
      ResultadoDelCanje.esElTuyo => traducir('Ese es tu propio código.'),
      ResultadoDelCanje.noValido => traducir('Ese código no vale. Revisa que esté bien copiado.'),
      ResultadoDelCanje.loInvitasteTu => traducir('Ese amigo canjeó tu código: no podéis canjearos el uno al otro.'),
    },
    icono: r == ResultadoDelCanje.hecho ? Icons.redeem : Icons.info_outline,
    color: r == ResultadoDelCanje.hecho ? AppColors.success : null,
  );
}

/// La cabecera de las pantallas de amigos.
class _Cabecera extends StatelessWidget {
  final String titulo, cinta;
  final IconData icono;
  final Color color;
  const _Cabecera({required this.titulo, required this.cinta, required this.icono, this.color = AppColors.gold});

  @override
  Widget build(BuildContext context) => FondoMarca(
        foco: const Alignment(0, 0.3),
        noche: true,
        piel: color,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + kToolbarHeight - 14, 16, 18),
          child: Column(children: [
            Icon(icono, color: color, size: 32),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: TituloMarca(titulo.toUpperCase(), size: 34, color: color, maxLines: 1),
              ),
            ),
            const SizedBox(height: 8),
            CintaMarca(cinta, size: 11.5, color: color),
          ]),
        ),
      );
}

/// Tu QR: blanco y negro para que cualquier cámara lo lea, dentro de tu marco.
class TarjetaDelQr extends StatelessWidget {
  final PerfilPublico perfil;
  final double lado;
  const TarjetaDelQr({super.key, required this.perfil, this.lado = 220});

  @override
  Widget build(BuildContext context) {
    final List<Color> c = coloresDelMarco(perfil.marco);
    return Center(
      child: Container(
        key: const Key('tuQr'),
        padding: const EdgeInsets.all(6),
        decoration: ShapeDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: c),
          shape: CorteBorder(cut: AppCut.hero, side: const BorderSide(color: Marca.tinta, width: 2)),
        ),
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(10),
          child: Semantics(
            label: traducir('Tu código QR'),
            child: QrImageView(
              data: qrDelPerfil(perfil),
              size: lado,
              padding: EdgeInsets.zero,
              backgroundColor: Colors.white,
              errorCorrectionLevel: QrErrorCorrectLevel.M,
              eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: Marca.tinta),
              dataModuleStyle: const QrDataModuleStyle(dataModuleShape: QrDataModuleShape.square, color: Marca.tinta),
            ),
          ),
        ),
      ),
    );
  }
}

/// Las pantallas de amigos cargan la cuenta y se repintan con ella.
mixin _ConLaCuenta<T extends StatefulWidget> on State<T> {
  EstadoDeCuenta? cuenta;

  @override
  void initState() {
    super.initState();
    Cuenta.cambios.addListener(_repintar);
    Cuenta.cargar().then((e) {
      if (mounted) setState(() => cuenta = e);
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
}

// ============================================================================
// INVITAR
// ============================================================================

class InvitarScreen extends StatefulWidget {
  const InvitarScreen({super.key});

  @override
  State<InvitarScreen> createState() => _InvitarScreenState();
}

class _InvitarScreenState extends State<InvitarScreen> with _ConLaCuenta {
  @override
  Widget build(BuildContext context) {
    final EstadoDeCuenta? e = cuenta;
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBodyBehindAppBar: true,
      appBar: barraSobreCabecera(),
      body: e == null
          ? const SizedBox.shrink()
          : ListView(key: const Key('invitar'), padding: const EdgeInsets.only(bottom: 28), children: [
              const _Cabecera(titulo: 'Invita a tus amigos', cinta: 'Y empezáis los dos con ventaja', icono: Icons.person_add),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: ColumnaPorPartes(alAbrir: 2, children: [
                  _codigo(e),
                  const SizedBox(height: 12),
                  CtaButton(
                    key: const Key('compartirInvitacion'),
                    label: 'Compartir invitación',
                    icon: Icons.share,
                    color: AppColors.oroLogo,
                    onColor: Marca.tinta,
                    onPressed: () => _compartir(context, textoDeInvitacion(e.codigo), asunto: 'BeStar MMA'),
                  ),
                  const SizedBox(height: 16),
                  TarjetaDelQr(perfil: e.perfilPublico(Cuenta.hoy)),
                  const SizedBox(height: 8),
                  Tx(enIos
                      ? 'Que tu amigo lo escanee desde Mi perfil, Comparar.'
                      : 'Si tu amigo no tiene el juego, este QR le lleva a Google Play. Si ya lo tiene, que lo escanee desde Mi perfil, Comparar.',
                      textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.35)),
                  const SizedBox(height: 16),
                  _recompensas(e),
                  _comoCuenta(),
                  if (e.invitadoPor.isEmpty)
                    GhostButton(
                      key: const Key('canjearDesdeInvitar'),
                      label: 'Canjear el código de un amigo',
                      icon: Icons.redeem,
                      height: 46,
                      onPressed: () => canjearCodigo(context),
                    ),
                ]),
              ),
            ]),
    );
  }

  Widget _codigo(EstadoDeCuenta e) => OctaCard(
        margin: EdgeInsets.zero,
        cut: AppCut.hero,
        color: AppColors.gold.withValues(alpha: 0.08),
        border: AppColors.gold.withValues(alpha: 0.5),
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Tx('TU CÓDIGO DE INVITACIÓN', style: AppTheme.label(size: 10)),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(codigoFormateado(e.codigo),
                    key: const Key('codigoDeInvitacion'),
                    style: AppTheme.stat(size: 34, color: AppColors.gold, spacing: 3)),
              ),
            ]),
          ),
          IconButton(
            key: const Key('copiarCodigo'),
            tooltip: traducir('Copiar código'),
            icon: const Icon(Icons.content_copy, color: AppColors.silver),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: codigoFormateado(e.codigo)));
              Haptics.confirma();
              if (mounted) avisar(context, traducir('Código copiado.'), icono: Icons.content_copy);
            },
          ),
        ]),
      );

  Widget _recompensas(EstadoDeCuenta e) => PanelCard(
        etiqueta: 'Lo que ganáis',
        icono: Icons.card_giftcard,
        acento: AppColors.success,
        extra: '${e.amigosInvitados}',
        children: [
          _punto(Icons.redeem, 'Tu amigo, al canjear tu código: una ventaja de salida, el título Recomendado y el marco Amistad.'),
          _punto(Icons.person_add,
              'Tú, por cada amigo que lo canjee (hasta diez): tres segundas oportunidades y una ventaja de salida. Con el primero, el marco Amistad; con tres, el título Embajador; con diez, Capitán del vestuario.'),
          _punto(Icons.rocket_launch, 'Una ventaja de salida: al crear una carrera de peleador, 5.000 más y 1.000 seguidores más.'),
          const SizedBox(height: 4),
          Tx('Amigos invitados: ${e.amigosInvitados}', style: AppTheme.body(size: 12, color: AppColors.chalk, weight: FontWeight.w700)),
        ],
      );

  Widget _comoCuenta() => PanelCard(
        etiqueta: 'Cómo cuenta un amigo',
        icono: Icons.help_outline,
        acento: AppColors.cornerBlue,
        children: [
          Tx('El juego no usa servidores ni pide tus contactos. Cuando tu amigo haya canjeado tu código, comparaos: escanea su QR desde Comparar y su perfil dirá que vino de tu parte.',
              style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.4)),
        ],
      );

  Widget _punto(IconData icono, String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icono, size: 16, color: AppColors.success),
          const SizedBox(width: 8),
          Expanded(child: Tx(texto, style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35))),
        ]),
      );
}

// ============================================================================
// COMPARAR
// ============================================================================

class CompararScreen extends StatefulWidget {
  const CompararScreen({super.key});

  @override
  State<CompararScreen> createState() => _CompararScreenState();
}

class _CompararScreenState extends State<CompararScreen> with _ConLaCuenta {
  Future<void> _escanear() async {
    final String? leido =
        await Navigator.of(context).push<String>(MaterialPageRoute(builder: (_) => const EscanerScreen()));
    if (leido == null || !mounted) return;
    _abrir(leido);
  }

  Future<void> _pegar() async {
    final ctrl = TextEditingController();
    final String? texto = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('Pegar su código'.toUpperCase(), style: AppTheme.display(size: 20)),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx('El texto que te mandó tu amigo con Compartir mi perfil.',
                style: AppTheme.body(size: 12.5, color: AppColors.silver, height: 1.35)),
            const SizedBox(height: 8),
            TextField(
              key: const Key('campoPerfil'),
              controller: ctrl,
              maxLines: 4,
              minLines: 2,
              style: AppTheme.body(size: 12, color: AppColors.text),
              decoration: InputDecoration(hintText: traducir('Pega aquí su código')),
            ),
            const SizedBox(height: 8),
            GhostButton(
              label: 'Pegar',
              icon: Icons.content_paste,
              height: 38,
              onPressed: () async {
                final d = await Clipboard.getData(Clipboard.kTextPlain);
                if (d?.text != null) ctrl.text = d!.text!;
              },
            ),
          ]),
        ),
        actions: [
          BotonesDeDialogo(
            no: 'Cancelar',
            alNo: () => Navigator.pop(ctx),
            si: 'Comparar',
            claveSi: const Key('compararPegado'),
            alSi: () => Navigator.pop(ctx, ctrl.text),
          ),
        ],
      ),
    );
    // Sin dispose: el diálogo aún pinta el campo mientras se cierra, y un
    // controlador sin oyentes se va solo.
    if (texto == null || !mounted) return;
    _abrir(texto);
  }

  void _abrir(String texto) {
    final PerfilPublico? p = leerPerfil(texto);
    if (p == null) {
      avisar(context, traducir('Eso no es un perfil de BeStar MMA, o está mal copiado.'), icono: Icons.error_outline);
      return;
    }
    if (p.codigo == cuenta?.codigo) {
      avisar(context, traducir('Ese es tu propio perfil.'), icono: Icons.info_outline);
      return;
    }
    abrirComparacion(context, p);
  }

  @override
  Widget build(BuildContext context) {
    final EstadoDeCuenta? e = cuenta;
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBodyBehindAppBar: true,
      appBar: barraSobreCabecera(),
      body: e == null
          ? const SizedBox.shrink()
          : ListView(key: const Key('comparar'), padding: const EdgeInsets.only(bottom: 28), children: [
              const _Cabecera(
                  titulo: 'Comparar perfiles',
                  cinta: 'Tú contra tus amigos',
                  icono: Icons.compare_arrows,
                  color: AppColors.cornerBlue),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (hayEscaner) ...[
                    CtaButton(
                      key: const Key('escanearQr'),
                      label: 'Escanear el QR de un amigo',
                      icon: Icons.qr_code_scanner,
                      color: AppColors.oroLogo,
                      onColor: Marca.tinta,
                      onPressed: _escanear,
                    ),
                    const SizedBox(height: 10),
                  ],
                  Row(children: [
                    Expanded(
                      child: GhostButton(
                        key: const Key('pegarPerfil'),
                        label: 'Pegar su código',
                        icon: Icons.content_paste,
                        height: 46,
                        onPressed: _pegar,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GhostButton(
                        key: const Key('compartirPerfil'),
                        label: 'Compartir el mío',
                        icon: Icons.share,
                        height: 46,
                        onPressed: () =>
                            _compartir(context, textoDelPerfil(e.perfilPublico(Cuenta.hoy)), asunto: 'BeStar MMA'),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 18),
                  Tx('TU QR', textAlign: TextAlign.center, style: AppTheme.label(size: 11)),
                  const SizedBox(height: 8),
                  TarjetaDelQr(perfil: e.perfilPublico(Cuenta.hoy)),
                  const SizedBox(height: 8),
                  Tx('Que tu amigo lo escanee desde su Mi perfil, Comparar. Solo lleva tu nombre de mánager, tu nivel y lo que suman tus carreras: nada personal.',
                      textAlign: TextAlign.center, style: AppTheme.body(size: 12, color: AppColors.silver, height: 1.35)),
                ]),
              ),
            ]),
    );
  }
}

// ============================================================================
// EL ESCÁNER
// ============================================================================

/// La cámara, solo para leer el QR de un amigo. Devuelve lo leído.
class EscanerScreen extends StatefulWidget {
  const EscanerScreen({super.key});

  @override
  State<EscanerScreen> createState() => _EscanerScreenState();
}

class _EscanerScreenState extends State<EscanerScreen> {
  final MobileScannerController _ctrl = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  bool _hecho = false;
  bool _avisado = false;

  @override
  void dispose() {
    unawaited(_ctrl.dispose());
    super.dispose();
  }

  void _detectado(BarcodeCapture c) {
    if (_hecho) return;
    for (final b in c.barcodes) {
      final String? raw = b.rawValue;
      if (raw == null) continue;
      if (leerPerfil(raw) != null) {
        _hecho = true;
        Haptics.exito();
        Navigator.of(context).pop(raw);
        return;
      }
    }
    if (!_avisado) {
      _avisado = true;
      avisar(context, traducir('Ese QR no es un perfil de BeStar MMA.'), icono: Icons.qr_code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Marca.tinta,
        title: Tx('Escanea su QR'.toUpperCase(), style: AppTheme.display(size: 18)),
      ),
      body: Stack(fit: StackFit.expand, children: [
        MobileScanner(
          controller: _ctrl,
          onDetect: _detectado,
          errorBuilder: (context, error) => _error(error),
        ),
        // El marco donde va el QR.
        IgnorePointer(
          child: Center(
            child: LayoutBuilder(builder: (context, caja) {
              final double lado = min(caja.maxWidth, caja.maxHeight) * 0.66;
              return Container(
                width: lado,
                height: lado,
                decoration: ShapeDecoration(
                  shape: CorteBorder(cut: AppCut.hero, side: const BorderSide(color: AppColors.gold, width: 3)),
                ),
              );
            }),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 24,
          child: Tx('Apunta al QR de Mi perfil de tu amigo. La cámara solo lee el código: no se guarda ninguna imagen.',
              textAlign: TextAlign.center, style: AppTheme.body(size: 13, color: Colors.white, height: 1.35)),
        ),
      ]),
    );
  }

  Widget _error(MobileScannerException error) {
    final bool permiso = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return ColoredBox(
      color: AppColors.bg,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.no_photography, color: AppColors.muted, size: 40),
            const SizedBox(height: 12),
            Tx(
              permiso
                  ? 'Sin permiso para usar la cámara. Puedes darlo en los ajustes del móvil, o pegar el código de tu amigo.'
                  : 'No se puede abrir la cámara. Pega el código de tu amigo.',
              textAlign: TextAlign.center,
              style: AppTheme.body(size: 13.5, color: AppColors.silver, height: 1.4),
            ),
            const SizedBox(height: 16),
            GhostButton(label: 'Volver', icon: Icons.arrow_back, height: 44, onPressed: () => Navigator.of(context).pop()),
          ]),
        ),
      ),
    );
  }
}

// ============================================================================
// LA COMPARACIÓN
// ============================================================================

class ComparacionScreen extends StatefulWidget {
  final PerfilPublico amigo;
  final bool guardado;
  const ComparacionScreen({super.key, required this.amigo, this.guardado = false});

  @override
  State<ComparacionScreen> createState() => _ComparacionScreenState();
}

class _ComparacionScreenState extends State<ComparacionScreen> with _ConLaCuenta {
  bool _invitadoNuevo = false;

  @override
  void initState() {
    super.initState();
    if (!widget.guardado) _anotar();
  }

  Future<void> _anotar() async {
    final EstadoDeCuenta e = await Cuenta.cargar();
    final bool antes = e.amigos[widget.amigo.codigo]?.loInvitaste ?? false;
    await Cuenta.anotarAmigo(widget.amigo);
    // Los mismos amigos que dan ventaja de salida, hasta diez.
    final bool regalo = e.ventajasConcedidas.contains('amigo:${widget.amigo.codigo}') &&
        await Compras.instancia.regalarPorAmigo(widget.amigo.codigo);
    if (!mounted) return;
    if (regalo) avisar(context, traducir('Un amigo más: tienes tres segundas oportunidades.'), icono: Icons.redeem);
    final bool ahora = e.amigos[widget.amigo.codigo]?.loInvitaste ?? false;
    setState(() => _invitadoNuevo = ahora && !antes);
    if (_invitadoNuevo) {
      Haptics.exito();
      sfx(Sfx.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final EstadoDeCuenta? e = cuenta;
    final PerfilPublico a = widget.amigo;
    if (e == null) return const Scaffold(backgroundColor: AppColors.bg);
    final PerfilPublico yo = e.perfilPublico(Cuenta.hoy);
    final List<(String, int, int, String Function(int))> filas = [
      ('Nivel', yo.nivel, a.nivel, _n),
      ('Carreras', yo.cifra(CifraDePerfil.carreras), a.cifra(CifraDePerfil.carreras), _n),
      ('Peleas', yo.cifra(CifraDePerfil.peleas), a.cifra(CifraDePerfil.peleas), _n),
      ('Victorias', yo.cifra(CifraDePerfil.victorias), a.cifra(CifraDePerfil.victorias), _n),
      ('% de victorias', _pct(yo), _pct(a), (v) => '$v%'),
      ('KO/TKO', yo.cifra(CifraDePerfil.kos), a.cifra(CifraDePerfil.kos), _n),
      ('Sumisiones', yo.cifra(CifraDePerfil.subs), a.cifra(CifraDePerfil.subs), _n),
      ('Cinturones', yo.cifra(CifraDePerfil.cinturones), a.cifra(CifraDePerfil.cinturones), _n),
      ('Defensas', yo.cifra(CifraDePerfil.defensas), a.cifra(CifraDePerfil.defensas), _n),
      ('Mejor legado', yo.cifra(CifraDePerfil.mejorLegado), a.cifra(CifraDePerfil.mejorLegado), _n),
      ('Mejor racha', yo.cifra(CifraDePerfil.mejorRacha), a.cifra(CifraDePerfil.mejorRacha), _n),
      ('Años de carrera', yo.cifra(CifraDePerfil.anos), a.cifra(CifraDePerfil.anos), _n),
      ('Dinero ganado', yo.cifra(CifraDePerfil.dineroEnMiles), a.cifra(CifraDePerfil.dineroEnMiles), (v) => fmtDinero(v * 1000)),
      ('Logros de cuenta', yo.cifra(CifraDePerfil.logrosDeCuenta), a.cifra(CifraDePerfil.logrosDeCuenta), _n),
      ('Racha de días', yo.cifra(CifraDePerfil.rachaDeDias), a.cifra(CifraDePerfil.rachaDeDias), _n),
      ('Amigos invitados', yo.cifra(CifraDePerfil.amigosInvitados), a.cifra(CifraDePerfil.amigosInvitados), _n),
    ];
    final int gano = filas.where((f) => f.$2 > f.$3).length;
    final int pierdo = filas.where((f) => f.$2 < f.$3).length;
    final bool loInvite = e.amigos[a.codigo]?.loInvitaste ?? false;
    final bool puedoCanjear = e.invitadoPor.isEmpty && !loInvite && a.codigo != e.codigo;
    return Scaffold(
      backgroundColor: AppColors.bg,
      extendBodyBehindAppBar: true,
      appBar: barraSobreCabecera(),
      body: ListView(key: const Key('comparacion'), padding: const EdgeInsets.only(bottom: 28), children: [
        FondoMarca(
          foco: const Alignment(0, 0.2),
          noche: true,
          piel: acentoDelMarco(a.marco),
          child: Padding(
            padding: EdgeInsets.fromLTRB(12, MediaQuery.paddingOf(context).top + kToolbarHeight - 14, 12, 18),
            child: Column(children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: _lado(yo, traducir('Tú'))),
                Padding(
                  padding: const EdgeInsets.only(top: 26),
                  child: TituloMarca('VS', size: 28, color: AppColors.gold),
                ),
                Expanded(child: _lado(a, a.nombreVisible)),
              ]),
              const SizedBox(height: 12),
              CintaMarca(
                gano == pierdo
                    ? 'Empatados: $gano a $pierdo'
                    : (gano > pierdo ? 'Vas por delante: $gano a $pierdo' : 'Vas por detrás: $gano a $pierdo'),
                size: 12,
                color: gano >= pierdo ? AppColors.success : AppColors.cornerRed,
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_invitadoNuevo || loInvite)
              OctaCard(
                key: const Key('amigoInvitado'),
                color: AppColors.success.withValues(alpha: 0.10),
                border: AppColors.success.withValues(alpha: 0.6),
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  const Icon(Icons.person_add, color: AppColors.success),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Tx(
                      _invitadoNuevo
                          ? '¡Canjeó tu código! Cuenta como amigo invitado y te llevas una ventaja de salida.'
                          : 'Canjeó tu código: es un amigo invitado por ti.',
                      style: AppTheme.body(size: 12.5, color: AppColors.chalk, height: 1.35),
                    ),
                  ),
                ]),
              ),
            OctaCard(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
              child: Column(children: [
                Row(children: [
                  Expanded(child: Tx('TÚ', style: AppTheme.label(size: 10, color: AppTheme.skin.ink))),
                  Expanded(
                    child: Text(a.nombreVisible.toUpperCase(),
                        textAlign: TextAlign.right,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.label(size: 10, color: AppTheme.rival)),
                  ),
                ]),
                const SizedBox(height: 6),
                for (final f in filas) _FilaComparada(f.$1, f.$2, f.$3, f.$4),
              ]),
            ),
            _mejores(yo, a),
            if (puedoCanjear)
              GhostButton(
                key: const Key('canjearSuCodigo'),
                label: '¿Te invitó? Canjea su código',
                icon: Icons.redeem,
                height: 44,
                onPressed: () => canjearCodigo(context, inicial: codigoFormateado(a.codigo)),
              ),
            if (widget.guardado && a.dia > 0)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Tx('Su perfil, tal como estaba la última vez que os comparasteis. Escanea su QR otra vez para ponerlo al día.',
                    textAlign: TextAlign.center, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
              ),
          ]),
        ),
      ]),
    );
  }

  static String _n(int v) => '$v';

  static int _pct(PerfilPublico p) {
    final int pe = p.cifra(CifraDePerfil.peleas);
    return pe == 0 ? 0 : (p.cifra(CifraDePerfil.victorias) * 100 / pe).round();
  }

  Widget _lado(PerfilPublico p, String nombre) => Column(children: [
        AvatarDePerfil(nivel: p.nivel, marco: p.marco, lado: 64),
        const SizedBox(height: 6),
        // Ya traducido ('Tú') o el alias del amigo, que no se traduce.
        Text(nombre, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: AppTheme.display(size: 15)),
        Tx(tituloDe(p.titulo).nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTheme.label(size: 9.5, color: acentoDelMarco(p.marco))),
      ]);

  Widget _mejores(PerfilPublico yo, PerfilPublico a) {
    if (yo.mejorNombre.isEmpty && a.mejorNombre.isEmpty) return const SizedBox.shrink();
    // [quien]: ya traducido ('TÚ') o el alias, que no se traduce.
    Widget linea(String quien, PerfilPublico p) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            SizedBox(width: 70, child: Text(quien, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.label(size: 10))),
            Expanded(
              child: Tx(p.mejorNombre.isEmpty ? '—' : '${p.mejorNombre}, ${p.mejorRecord}',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: AppTheme.body(size: 12.5, color: AppColors.text)),
            ),
          ]),
        );
    return PanelCard(
      etiqueta: 'Su mejor carrera',
      icono: Icons.star,
      acento: AppColors.gold,
      children: [linea(traducir('TÚ'), yo), linea(a.nombreVisible.toUpperCase(), a)],
    );
  }
}

/// Una fila de la comparación: tu cifra con su barra a la izquierda, la suya
/// a la derecha; la de quien gana, encendida.
class _FilaComparada extends StatelessWidget {
  final String etiqueta;
  final int a, b;
  final String Function(int) texto;
  const _FilaComparada(this.etiqueta, this.a, this.b, this.texto);

  @override
  Widget build(BuildContext context) {
    final bool ganaA = a > b, ganaB = b > a;
    final int tope = max(a, b);
    double parte(int v) => v <= 0 || tope <= 0 ? 0.0 : (v / tope).clamp(0.04, 1.0);
    Widget barra(double p, Color color, bool gana, Alignment hacia) => Container(
          height: 5,
          color: Colors.white.withValues(alpha: 0.06),
          alignment: hacia,
          child: FractionallySizedBox(
            widthFactor: p,
            heightFactor: 1,
            child: ColoredBox(color: color.withValues(alpha: gana ? 1 : (a == b ? 0.7 : 0.38))),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text(texto(a),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.stat(size: 15, color: ganaA ? AppColors.text : AppColors.muted)),
          ),
          Tx(etiqueta, textAlign: TextAlign.center, style: AppTheme.label(size: 9.5)),
          Expanded(
            child: Text(texto(b),
                textAlign: TextAlign.right,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.stat(size: 15, color: ganaB ? AppColors.text : AppColors.muted)),
          ),
        ]),
        const SizedBox(height: 3),
        Row(children: [
          Expanded(child: barra(parte(a), AppTheme.skin.ink, ganaA, Alignment.centerRight)),
          const SizedBox(width: 6),
          Expanded(child: barra(parte(b), AppTheme.rival, ganaB, Alignment.centerLeft)),
        ]),
      ]),
    );
  }
}
