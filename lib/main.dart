import 'dart:async';
import 'azar.dart';
import 'widgets/aviso_movil.dart';
import 'dart:io';
import 'dart:math';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'fighter.dart';
import 'fight_engine.dart';
import 'balance_de_ordenes.dart';
import 'plan_de_pelea.dart';
import 'reglas.dart';
import 'esquina.dart';
import 'vestuario.dart' show SalidaDelVestuario;
import 'lesion_pelea.dart' show nombreDeLaLesion;
import 'elegir_pupilo_screen.dart';
import 'entrenador.dart';
import 'guia_screen.dart';
import 'huevos.dart';
import 'judges.dart';
import 'manager.dart';
import 'disciplinas.dart' hide Accion;
import 'recintos.dart';
import 'familias.dart';
import 'deportes_screen.dart' show iconoDeDeporte;
import 'vivir_del_deporte.dart';
import 'home_screen.dart';
import 'fighter_database.dart';
import 'league.dart';
import 'world_sim.dart' show ligaDeEtiqueta;
import 'realismo.dart' show estaturaMediaDe, kRangoDeEstatura, kEstaturaExtrema;
import 'save_game.dart';
import 'shop.dart';
import 'widgets/mma_fighter_card.dart';
import 'retirement_screen.dart';
import 'salon_de_la_fama_screen.dart';
import 'despues_screen.dart';
import 'despues.dart';
import 'name_overrides.dart';
import 'paquetes.dart';
import 'opciones_partida.dart';
import 'realismo_config.dart';
import 'deportes_de_la_partida.dart';
import 'paquetes_screen.dart';
import 'name_editor_screen.dart';
import 'dart:ui' as ui;
import 'app_lang.dart';
import 'app_prefs.dart';
import 'cinematicas.dart';
import 'widgets/cinematica_ui.dart';
import 'crash_log.dart';
import 'theme/app_theme.dart';
import 'theme/marca.dart';
import 'theme/promo_skin.dart';
import 'sfx_service.dart';
import 'firma.dart' show ArmaDeFinal;
import 'momentos.dart';
import 'narrador_minuto.dart';
import 'widgets/anim.dart';
import 'widgets/glow_bar.dart';
import 'widgets/desplazar.dart';
import 'widgets/imagenes_apps.dart';
import 'widgets/kit.dart';
import 'widgets/retransmision.dart';
import 'aspecto.dart';
import 'imagen.dart';
import 'widgets/resumen_animado.dart';
import 'dibujo_2d/escena.dart'
    show Accion, Combate2D, CuentasDePelea, FinDeLaPelea2D, SaltaElTramo, Suceso, Suma, Tramo, guionDelMinuto, prepararEscenaDeTapiz, sinAireDe;
import 'widgets/sfx_hooks.dart';
import 'anuncios.dart';
import 'arranque.dart';
import 'compras.dart';
import 'config_anuncios.dart';
import 'consentimiento_redes.dart';
import 'cuenta.dart';
import 'mi_perfil_screen.dart';
import 'tienda_screen.dart';
import 'tutorial.dart';
import 'widgets/tutorial_ui.dart';
import 'widgets/tx.dart';
import 'traduccion/traducir.dart';
import 'realismo_screen.dart';
// ═══════════════════════════════════════════════════════════════════════════
// SISTEMA DE ANUNCIOS (AdMob)
//
// Dos bloques por sistema: uno recompensado y uno intersticial. Los ID están en
// lib/config_anuncios.dart. Además de AdMob compiten AppLovin, Unity Ads y Pangle
// (mediación): se configura en el panel de AdMob, no aquí.
// ═══════════════════════════════════════════════════════════════════════════

// ── Servicio de anuncios ──────────────────────────────────────────────────
class AdService {
  static bool _initialized = false;

  static RewardedAd? _rewardedAd;
  static bool _isRewardedLoading = false;
  static InterstitialAd? _interstitialAd;
  static bool _isInterstitialLoading = false;

  static bool get _soportado => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  /// Nunca bloquea el arranque. Sin consentimiento donde hace falta (RGPD) no
  /// se pide ni un anuncio: lo dice `canRequestAds`, no un reloj.
  static Future<void> initialize() async {
    // Con la compra "Sin anuncios VIP" no se prepara ninguno.
    if (!_soportado || Compras.vip) return;
    // UMP gestiona las opciones de privacidad de Google. En iOS, ATT pide
    // aparte permiso para usar el IDFA; los anuncios se cargan solo después de
    // que ambos flujos hayan terminado.
    await _pedirConsentimiento();
    await _pedirPermisoDeSeguimientoIos();
    await _arrancarSiSePuede();
  }

  /// ATT es independiente del consentimiento UMP. Si se rechaza, AdMob sigue
  /// funcionando sin IDFA; no se vuelve a mostrar porque iOS recuerda la
  /// decisión del usuario.
  static Future<void> _pedirPermisoDeSeguimientoIos() async {
    if (!Platform.isIOS) return;
    try {
      final estado = await AppTrackingTransparency.trackingAuthorizationStatus;
      if (estado == TrackingStatus.notDetermined) {
        // iOS ignora la petición si la app aún no está activa (recién
        // arrancada): el aviso no sale y Apple rechaza la revisión por no
        // encontrarlo. Se espera a que la app esté en primer plano.
        await _esperarAppActiva();
        final respuesta = await AppTrackingTransparency.requestTrackingAuthorization();
        _rastro('seguimiento iOS: $respuesta');
      }
    } catch (_) {
      // Si ATT no está disponible, los anuncios se piden sin IDFA.
    }
  }

  static Future<void> _esperarAppActiva() async {
    if (WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      final activa = Completer<void>();
      final oyente = AppLifecycleListener(onStateChange: (s) {
        if (s == AppLifecycleState.resumed && !activa.isCompleted) activa.complete();
      });
      await activa.future.timeout(const Duration(seconds: 30), onTimeout: () {});
      oyente.dispose();
    }
    // Un respiro para que el sistema deje de animar la apertura.
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }

  static Future<void> _arrancarSiSePuede() async {
    if (_initialized) return;
    try {
      if (!await ConsentInformation.instance.canRequestAds()) {
        _rastro('sin permiso para pedir: ${await ConsentInformation.instance.getConsentStatus()}');
        return;
      }
      // Las redes de la mediación arrancan con `initialize`: lo que ha contestado
      // el jugador, antes.
      await pasarConsentimientoALasRedes();
      if (_initialized) return;
      _initialized = true;
      await MobileAds.instance.initialize();
    } catch (_) {
      _initialized = false;
      return;
    }
    _loadRewardedAd();
    _loadInterstitialAd();
  }

  /// Consentimiento (RGPD/UMP): Google lo exige para servir anuncios en Europa.
  /// Acaba cuando el jugador responde, o si no se puede preguntar.
  static Future<void> _pedirConsentimiento() async {
    try {
      final hecho = Completer<void>();
      if (_probarUe.isNotEmpty) await ConsentInformation.instance.reset();
      ConsentInformation.instance.requestConsentInfoUpdate(
        _parametrosDeConsentimiento(),
        () async {
          _rastro('consentimiento: ${await ConsentInformation.instance.getConsentStatus()}, '
              'formulario: ${await ConsentInformation.instance.isConsentFormAvailable()}');
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((error) {
              _rastro('formulario cerrado: ${error?.errorCode} ${error?.message}');
              if (!hecho.isCompleted) hecho.complete();
            });
          } catch (_) {
            if (!hecho.isCompleted) hecho.complete();
          }
        },
        (error) {
          _rastro('consentimiento sin actualizar: ${error.errorCode} ${error.message}');
          if (!hecho.isCompleted) hecho.complete();
        },
      );
      await hecho.future;
    } catch (_) {}
  }

  /// Solo para probar desde fuera de Europa: con
  /// `--dart-define=ANUNCIOS_UE=<id cifrado del aparato>` (sale en el registro
  /// de UserMessagingPlatform) se pregunta como si se jugara en la UE.
  static const String _probarUe = String.fromEnvironment('ANUNCIOS_UE');

  static ConsentRequestParameters _parametrosDeConsentimiento() => _probarUe.isEmpty
      ? ConsentRequestParameters()
      : ConsentRequestParameters(
          consentDebugSettings: ConsentDebugSettings(
              debugGeography: DebugGeography.debugGeographyEea, testIdentifiers: [_probarUe]));

  /// Lo que pasa con los anuncios, en el registro (`flutter` en logcat).
  static void _rastro(String que) => debugPrint('[anuncios] $que');

  /// ¿Hay que ofrecer en Ajustes reabrir el formulario de consentimiento?
  static Future<bool> opcionesPrivacidadRequeridas() async {
    if (!_soportado) return false;
    try {
      final estado = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      return estado == PrivacyOptionsRequirementStatus.required;
    } catch (_) {
      return false;
    }
  }

  static Future<void> abrirOpcionesPrivacidad() async {
    try {
      await ConsentForm.showPrivacyOptionsForm((_) async {
        // Ya en marcha, si cambia de idea hay que volver a decírselo a las redes.
        if (_initialized) await pasarConsentimientoALasRedes();
        await _arrancarSiSePuede();
      });
    } catch (_) {}
  }

  /// Hay un recompensado listo: para ofrecerlo sin que nadie lo haya pedido. En
  /// depuración sale la simulación.
  static bool get hayRecompensado =>
      kDebugMode ||
      Compras.vip ||
      (_rewardedAd != null && !anuncioCaducado(_recompensadoDesde, DateTime.now()));

  /// Cambia cuando hay (o deja de haber) uno con recompensa: los botones se
  /// repintan.
  static final ValueNotifier<int> cambios = ValueNotifier<int>(0);

  /// Hay uno en pantalla, o a punto: un toque de más no abre otro.
  static bool _mostrando = false;

  static DateTime? _recompensadoDesde;
  static DateTime? _intersticialDesde;
  static int _fallosRecompensado = 0;
  static int _fallosIntersticial = 0;

  /// Los que llevan demasiado cargados ya no valen: se piden otros.
  static void _tirarCaducados() {
    final DateTime ahora = DateTime.now();
    if (_rewardedAd != null && anuncioCaducado(_recompensadoDesde, ahora)) {
      _rewardedAd!.dispose();
      _rewardedAd = null;
      cambios.value++;
      _loadRewardedAd();
    }
    if (_interstitialAd != null && anuncioCaducado(_intersticialDesde, ahora)) {
      _interstitialAd!.dispose();
      _interstitialAd = null;
      _loadInterstitialAd();
    }
  }

  /// La etiqueta de un botón con recompensa: sin anuncios, solo lo que da.
  static String etiqueta(String accion) => Compras.vip ? accion : 'Ver anuncio: $accion';

  static void _loadRewardedAd() {
    if (!_initialized || Compras.vip || _isRewardedLoading || _rewardedAd != null) return;
    _isRewardedLoading = true;
    RewardedAd.load(
      adUnitId: AdIds.recompensado,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _recompensadoDesde = DateTime.now();
          _fallosRecompensado = 0;
          _isRewardedLoading = false;
          cambios.value++;
          Timer(kVidaDeUnAnuncio, _tirarCaducados);
        },
        onAdFailedToLoad: (error) {
          _rastro('recompensado sin cargar: ${error.code} ${error.message}');
          _isRewardedLoading = false;
          Timer(esperaParaReintentar(++_fallosRecompensado), _loadRewardedAd);
        },
      ),
    );
  }

  static void _loadInterstitialAd() {
    if (!_initialized || Compras.vip || _isInterstitialLoading || _interstitialAd != null) return;
    _isInterstitialLoading = true;
    InterstitialAd.load(
      adUnitId: AdIds.intersticial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _intersticialDesde = DateTime.now();
          _fallosIntersticial = 0;
          _isInterstitialLoading = false;
          Timer(kVidaDeUnAnuncio, _tirarCaducados);
        },
        onAdFailedToLoad: (error) {
          _rastro('intersticial sin cargar: ${error.code} ${error.message}');
          _isInterstitialLoading = false;
          Timer(esperaParaReintentar(++_fallosIntersticial), _loadInterstitialAd);
        },
      ),
    );
  }

  /// Vídeo recompensado. Sin anuncio no hay recompensa, con dos excepciones:
  /// en depuración sale una simulación para poder probar el flujo, y si
  /// `imprescindible` es true se concede igual: la falta de un anuncio no puede
  /// dejar una partida bloqueada.
  ///
  /// `preguntar`: lo que se ha tocado no dice que haya un anuncio, así que antes
  /// se cuenta qué da y se elige. AdMob exige que el recompensado sea voluntario.
  static Future<void> showRewarded(
    BuildContext context, {
    required String title,
    required String description,
    required String rewardLabel,
    required VoidCallback onRewarded,
    bool imprescindible = false,
    bool preguntar = false,
  }) async {
    // Sin anuncios VIP: la recompensa, al momento.
    if (Compras.vip) {
      onRewarded();
      return;
    }
    if (_mostrando) return;
    _mostrando = true;
    try {
      await _recompensado(context,
          title: title,
          description: description,
          rewardLabel: rewardLabel,
          onRewarded: onRewarded,
          imprescindible: imprescindible,
          preguntar: preguntar);
    } finally {
      _mostrando = false;
    }
  }

  static Future<void> _recompensado(
    BuildContext context, {
    required String title,
    required String description,
    required String rewardLabel,
    required VoidCallback onRewarded,
    required bool imprescindible,
    required bool preguntar,
  }) async {
    Future<void> sinAnuncio() async {
      if (imprescindible) {
        onRewarded();
        return;
      }
      if (!context.mounted) return;
      if (kDebugMode) {
        final ok = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _AdPreviewDialog(
              title: title, description: description, rewardLabel: rewardLabel),
        );
        if (ok == true) onRewarded();
        return;
      }
      avisar(
          context,
          _initialized
              ? 'Ahora mismo no hay anuncios disponibles. Prueba más tarde.'
              : 'Los anuncios no están activados: falta tu respuesta sobre la privacidad. Vuelve a tocar para darla.');
    }

    // Si la privacidad se quedó sin contestar (se cerró el juego con el
    // formulario abierto), se vuelve a preguntar ahora, que lo ha pedido él.
    if (!_initialized) {
      await _pedirConsentimiento();
      await _arrancarSiSePuede();
    }
    _tirarCaducados();
    if (_rewardedAd == null && _initialized) {
      _loadRewardedAd();
      // Un vídeo tarda en llegar en un móvil de verdad: antes se esperaban tres
      // segundos y salía "no hay anuncios" con el vídeo a medio cargar.
      if (context.mounted && !await _esperarAlRecompensado(context)) {
        // Cancelado: lo imprescindible se da igual.
        if (imprescindible) onRewarded();
        return;
      }
    }

    if (_rewardedAd == null) {
      await sinAnuncio();
      return;
    }

    if (preguntar) {
      if (!context.mounted) return;
      final bool? verlo = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Tx(title.toUpperCase(), style: AppTheme.display(size: 20)),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(description, style: AppTheme.body(size: 13.5, height: 1.45)),
            const SizedBox(height: 16),
            CtaButton(
              label: 'Ver anuncio: $rewardLabel',
              icon: Icons.play_circle_outline,
              height: 46,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
            const SizedBox(height: 8),
            GhostButton(label: 'Ahora no', height: 42, onPressed: () => Navigator.of(ctx).pop(false)),
          ]),
        ),
      );
      if (verlo != true || _rewardedAd == null) return;
    }

    final completer = Completer<void>();
    bool rewarded = false;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) async {
        ad.dispose();
        _rewardedAd = null;
        _ultimoAnuncio = DateTime.now();
        cambios.value++;
        _loadRewardedAd();
        // A veces el "ganado" llega justo después de cerrarlo.
        if (!rewarded) await Future<void>.delayed(const Duration(milliseconds: 400));
        if (rewarded) onRewarded();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, err) async {
        ad.dispose();
        _rewardedAd = null;
        cambios.value++;
        _loadRewardedAd();
        await sinAnuncio();
        if (!completer.isCompleted) completer.complete();
      },
    );
    _rewardedAd!.show(onUserEarnedReward: (_, _) { rewarded = true; });
    await completer.future;
  }

  /// Hasta diez segundos con un aviso de que carga; se puede cancelar (false).
  static Future<bool> _esperarAlRecompensado(BuildContext context) async {
    bool cancelado = false;
    bool abierto = true;
    final NavigatorState nav = Navigator.of(context, rootNavigator: true);
    unawaited(showDialog<void>(
      context: context,
      barrierDismissible: false,
      useRootNavigator: true,
      builder: (ctx) => AlertDialog(
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 8),
          const SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3)),
          const SizedBox(height: 16),
          Tx('Cargando el anuncio...', style: AppTheme.body(size: 14)),
          const SizedBox(height: 16),
          GhostButton(
            label: 'Cancelar',
            height: 40,
            onPressed: () {
              cancelado = true;
              abierto = false;
              Navigator.of(ctx).pop();
            },
          ),
        ]),
      ),
    ).whenComplete(() => abierto = false));
    for (int i = 0; i < 40 && !cancelado && _rewardedAd == null; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      // Falló la carga: no tiene sentido seguir esperando.
      if (!_isRewardedLoading && _rewardedAd == null && i >= 4) break;
    }
    if (abierto) nav.pop();
    return !cancelado;
  }

  /// Momento del último anuncio, del tipo que sea: entre dos se descansa
  /// ([kDescansoEntreAnuncios]). Medido en emulador sin descanso, salieron dos
  /// en menos de dos minutos desde crear la partida.
  static DateTime? _ultimoAnuncio;

  /// Uno a pantalla completa, en una pausa natural. Si no hay ninguno listo no
  /// se espera: el juego no se para por un anuncio.
  static Future<void> showInterstitialIfNeeded(BuildContext context, {int probabilidad = kAnuncioTrasGanar}) async {
    // Un anuncio no corta el tutorial guiado, y con VIP no hay.
    if (Tutorial.instancia.activo || Compras.vip || _mostrando) return;
    if (!tocaIntersticial(
        ahora: DateTime.now(), ultimo: _ultimoAnuncio, tirada: nuevoAzar().nextInt(100), probabilidad: probabilidad)) {
      return;
    }
    _tirarCaducados();
    if (_interstitialAd == null) _loadInterstitialAd();
    if (_interstitialAd == null) return;

    final completer = Completer<void>();
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      // El descanso cuenta desde que se cierra; si no llega a salir, no cuenta.
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _ultimoAnuncio = DateTime.now();
        _loadInterstitialAd();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        _interstitialAd = null;
        _loadInterstitialAd();
        if (!completer.isCompleted) completer.complete();
      },
    );
    _mostrando = true;
    try {
      _interstitialAd!.show();
      await completer.future;
    } finally {
      _mostrando = false;
    }
  }
}

/// Un botón con recompensa que no se ha pedido: cuenta qué da antes de poner el
/// anuncio, y no sale si no hay ninguno listo.
class BotonDeAnuncio extends StatelessWidget {
  final String titulo;
  final String descripcion;
  final String premio;
  final VoidCallback alCobrar;

  /// Lo que se hace al tocarlo, antes del anuncio (parar el modo automático
  /// de la pelea, por ejemplo).
  final VoidCallback? antes;
  const BotonDeAnuncio(
      {super.key,
      required this.titulo,
      required this.descripcion,
      required this.premio,
      required this.alCobrar,
      this.antes});

  // También al empezar y acabar el tutorial: si no, uno construido con él
  // abierto se quedaba sin salir hasta que la página se rehacía.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
      listenable: Listenable.merge([AdService.cambios, Tutorial.instancia]), builder: (context, _) => _fila(context));

  Widget _fila(BuildContext context) {
    // El tutorial guiado va solo.
    if (!AdService.hayRecompensado || Tutorial.instancia.activo) return const SizedBox.shrink();
    return FilaLinea(
      titulo: titulo,
      detalle: AdService.etiqueta(premio),
      icono: Compras.vip ? Icons.card_giftcard : Icons.play_circle_outline,
      color: AppColors.gold,
      margin: const EdgeInsets.only(bottom: 10),
      onTap: () {
        antes?.call();
        AdService.showRewarded(
        context,
        preguntar: true,
        title: titulo,
        description: descripcion,
        rewardLabel: premio,
        onRewarded: alCobrar,
        );
      },
    );
  }
}

/// Un [BotonDeAnuncio] que se cobra una sola vez en esta pantalla: después
/// queda lo que ha dado (lo que devuelve [alCobrar]; si es null, nada).
class RecompensaUnaVez extends StatefulWidget {
  final String titulo;
  final String descripcion;
  final String premio;
  final String? Function() alCobrar;
  final VoidCallback? antes;
  const RecompensaUnaVez(
      {super.key,
      required this.titulo,
      required this.descripcion,
      required this.premio,
      required this.alCobrar,
      this.antes});

  @override
  State<RecompensaUnaVez> createState() => _RecompensaUnaVezState();
}

class _RecompensaUnaVezState extends State<RecompensaUnaVez> {
  bool _cobrada = false;
  String? _hecho;

  @override
  Widget build(BuildContext context) {
    if (_cobrada) {
      if (_hecho == null || _hecho!.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Tx(_hecho!,
            textAlign: TextAlign.center,
            style: AppTheme.body(size: 13, color: AppColors.success, weight: FontWeight.w700)),
      );
    }
    return BotonDeAnuncio(
      titulo: widget.titulo,
      descripcion: widget.descripcion,
      premio: widget.premio,
      antes: widget.antes,
      alCobrar: () {
        if (_cobrada || !mounted) return;
        final String? h = widget.alCobrar();
        setState(() {
          _cobrada = true;
          _hecho = h;
        });
      },
    );
  }
}

// ── Simulación del vídeo recompensado: solo en depuración ───────────────
class _AdPreviewDialog extends StatefulWidget {
  final String title, description, rewardLabel;
  const _AdPreviewDialog({required this.title, required this.description, required this.rewardLabel});
  @override
  State<_AdPreviewDialog> createState() => _AdPreviewDialogState();
}

class _AdPreviewDialogState extends State<_AdPreviewDialog> {
  bool _canClaim = false;
  final int _seconds = 5; // Simula 5 segundos de video
  late final _timer = Stream.periodic(const Duration(seconds: 1), (i) => i + 1);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: MmaColors.bgVoid,
      shape: CorteBorder(cut: AppCut.button, side: const BorderSide(color: MmaColors.borderDark)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: StreamBuilder<int>(
          stream: _canClaim ? null : _timer,
          builder: (ctx, snap) {
            if (!_canClaim && snap.hasData && snap.data! >= _seconds) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) setState(() => _canClaim = true);
              });
            }
            final remaining = _canClaim ? 0 : (_seconds - (snap.data ?? 0)).clamp(0, _seconds);
            return Column(mainAxisSize: MainAxisSize.min, children: [
              // Ad placeholder area
              Container(
                width: double.infinity, height: 160,
                decoration: ShapeDecoration(color: MmaColors.bgSurface, shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: MmaColors.borderDark))),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.play_circle_outline, color: MmaColors.bloodRed, size: 52),
                  const SizedBox(height: 8),
                  const Tx('ANUNCIO', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                      color: MmaColors.textMuted, fontSize: 12,
                      fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                  const SizedBox(height: 4),
                  Tx(_canClaim ? '¡Completado!' : 'Espera ${remaining}s...',
                      style: TextStyle(
                        color: _canClaim ? MmaColors.cyberCyan : MmaColors.textSecondary,
                        fontSize: 13)),
                ]),
              ),
              const SizedBox(height: 16),
              Tx(widget.title, style: const TextStyle(
                  color: MmaColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Tx(widget.description, textAlign: TextAlign.center,
                  style: const TextStyle(color: MmaColors.textSecondary, fontSize: 12, height: 1.4)),
              const SizedBox(height: 16),
              // Reward badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha:0.10), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha:0.4)))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.monetization_on, color: AppColors.gold, size: 16),
                  const SizedBox(width: 6),
                  Tx(widget.rewardLabel, style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 14)),
                ]),
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Tx('CERRAR', style: TextStyle(
                      color: MmaColors.textMuted, fontSize: 12, letterSpacing: 1)),
                )),
                Expanded(child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _canClaim
                        ? MmaColors.bloodRed.withValues(alpha:0.15)
                        : MmaColors.borderDark,
                    foregroundColor: _canClaim
                        ? MmaColors.bloodRed
                        : MmaColors.textMuted,
                    shape: CorteBorder(cut: AppCut.button, side: BorderSide(color: _canClaim
                            ? MmaColors.bloodRed
                            : MmaColors.borderDark)),
                  ),
                  onPressed: _canClaim ? () => Navigator.pop(context, true) : null,
                  child: Tx(_canClaim ? 'RECLAMAR' : '$remaining s',
                      style: const TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                )),
              ]),
            ]);
          },
        ),
      ),
    );
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Para medir la fluidez en un móvil de verdad: compilado con
  // --dart-define=MEDIR_FOTOGRAMAS=true, cada fotograma que no llega a tiempo
  // sale en el registro (adb logcat). En la versión normal ni se compila.
  if (const bool.fromEnvironment('MEDIR_FOTOGRAMAS')) {
    // Con la pantalla quieta no debe pintarse nada: si cada 2 s sale "ritmo",
    // algo se queda pidiendo fotogramas (animaciones > 0: un Ticker vivo o un
    // scheduleFrameCallback que se repite, como el que tenía el sonido).
    int fotos = 0;
    Timer.periodic(const Duration(seconds: 2), (_) {
      if (fotos > 0) {
        debugPrint('mma_RITMO fotogramas $fotos · animaciones ${SchedulerBinding.instance.transientCallbackCount}');
      }
      fotos = 0;
    });
    // Cada toque: lo que tarda el código del botón (lo que hace al soltar el
    // dedo) y lo que tarda en estar construido el fotograma que lo enseña.
    // Se envuelve el paquete de toques entero: el onTap corre dentro, sea
    // cual sea el reconocedor que lo dispare.
    final reloj = Stopwatch()..start();
    final ui.PointerDataPacketCallback? original = ui.PlatformDispatcher.instance.onPointerDataPacket;
    ui.PlatformDispatcher.instance.onPointerDataPacket = (ui.PointerDataPacket paquete) {
      if (!paquete.data.any((d) => d.change == ui.PointerChange.up)) {
        original?.call(paquete);
        return;
      }
      final t0 = reloj.elapsedMicroseconds;
      original?.call(paquete);
      final int codigo = reloj.elapsedMicroseconds - t0;
      SchedulerBinding.instance.addPostFrameCallback((_) {
        final hasta = reloj.elapsedMicroseconds - t0;
        debugPrint('mma_TOQUE código ${(codigo / 1000).toStringAsFixed(1)} ms · '
            'fotograma ${(hasta / 1000).toStringAsFixed(1)} ms');
      });
    };
    SchedulerBinding.instance.addTimingsCallback((List<ui.FrameTiming> ts) {
      fotos += ts.length;
      for (final t in ts) {
        if (t.totalSpan.inMicroseconds < 16700) continue;
        debugPrint('mma_FOTOGRAMA construir ${(t.buildDuration.inMicroseconds / 1000).toStringAsFixed(1)} ms · '
            'pintar ${(t.rasterDuration.inMicroseconds / 1000).toStringAsFixed(1)} ms · '
            'total ${(t.totalSpan.inMicroseconds / 1000).toStringAsFixed(1)} ms');
      }
    });
  }

  // Un fallo en el móvil de un jugador no debe desaparecer sin dejar rastro.
  FlutterError.onError = (FlutterErrorDetails d) {
    FlutterError.presentError(d);
    CrashLog.record(d.exception, d.stack, source: 'flutter');
  };
  ui.PlatformDispatcher.instance.onError = (Object e, StackTrace s) {
    CrashLog.record(e, s, source: 'platform');
    return true;
  };

  await AppPrefs.cargar();
  await Compras.instancia.cargar();
  await SaveGame.cargarRanura();
  // Renombrados locales del jugador: se cargan antes de pintar nada para que
  // el menú y las ligas salgan ya con los nombres que él haya puesto.
  await cargarIdioma();
  await NameOverrides.cargar();
  // Los paquetes de la comunidad que haya instalados (nombres reales u otros):
  // ponen su capa y renombran las promotoras.
  await ServicioPaquetes.instancia.cargar();
  NameOverrides.aplicarALigas();
  await precargarMarca();
  runApp(const MMAManagerApp());
  // Después de arrancar: una red lenta no puede dejar la app en negro.
  unawaited(AdService.initialize());
  unawaited(Compras.instancia.conectar());
  // Los efectos de sonido, cargados con la app ya en pantalla: el primer
  // toque suena en el acto, sin cargar el fichero en ese momento.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    Timer(const Duration(milliseconds: 600), () {
      unawaited(SfxService.instance.precalentar());
      unawaited(prepararTraduccion());
    });
  });
}

/// El nombre del juego, tal como se escribe en todas partes.
const String kNombreDelJuego = 'BeStar MMA';

class MMAManagerApp extends StatelessWidget {
  const MMAManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Se reconstruye al cambiar de promotora (repinta la app con sus colores),
    // al cambiar el ajuste de animaciones y al cambiar de idioma.
    return AnimatedBuilder(
      animation: Listenable.merge([PromoSkin.notifier, AppPrefs.cambios, cambiosDeIdioma]),
      builder: (context, _) => MaterialApp(
        title: kNombreDelJuego,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        navigatorObservers: [SfxNavigatorObserver()],
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          return MediaQuery(
            data: mq.copyWith(
                disableAnimations: mq.disableAnimations || !AppPrefs.animaciones),
            child: DefaultTextStyle.merge(
              style: const TextStyle(
                  fontFamily: 'Roboto', fontFamilyFallback: kEmojiIconFallback),
              // El tutorial guiado va aquí para quedar por encima de todas las
              // rutas, también de la jaula y del móvil.
              child: IdiomaScope(idioma: appLang, child: TutorialHost(child: child!)),
            ),
          );
        },
        home: const MainMenuScreen(arranque: true),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — Nueva Partida / Continuar
// ═══════════════════════════════════════════════════════════════════════════
/// La pantalla con la que se sigue una partida.
Widget pantallaDeLaPartida(Manager manager) {
  // La vida fuera de la jaula (la mesa, tu promotora, tu agencia), cuando ya
  // no peleas ni entrenas a nadie. Si vuelves a pelear con un negocio abierto,
  // se abre tu carrera y los negocios quedan en el selector de rol de arriba.
  if (manager.segundaVida != null && !manager.entrenando && manager.isRetired) return DespuesScreen(manager: manager);
  // Una carrera retirada no puede volver al dashboard: no avanza y no hay nada
  // que hacer en ella. Se abre directamente el legado, o a quién entrenar.
  if (manager.isRetired && manager.entrenador != null) return ElegirPupiloScreen(manager: manager);
  if (manager.isRetired) return RetirementScreen(resumen: manager.buildCareerSummary(), manager: manager);
  return HomeScreen(manager: manager);
}

class MainMenuScreen extends StatefulWidget {
  /// Al abrir la app: con la animación de arranque (lib/arranque.dart).
  final bool arranque;
  const MainMenuScreen({super.key, this.arranque = false});

  @override
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  bool _loading = true;
  bool _hasSave = false;
  SaveSummary? _summary;
  bool _loadingGame = false;

  @override
  void initState() {
    super.initState();
    // Fuera de una carrera no hay promotora: vuelven los colores de la casa.
    WidgetsBinding.instance.addPostFrameCallback((_) => PromoSkin.setLeague(null));
    _checkSave();
  }

  Future<void> _checkSave() async {
    _hasSave = await SaveGame.exists();
    _summary = _hasSave ? await SaveGame.getSummary() : null;
    if (mounted) setState(() => _loading = false);
    // "Continuar" sin espera: el mundo se va leyendo ya, en segundo plano.
    if (_hasSave) SaveGame.adelantarLaCarga();
  }

  Future<void> _startNewGame() async {
    if (_hasSave) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Tx(t('deleteGame').toUpperCase(), style: AppTheme.display(size: 22, color: AppColors.danger)),
          content: Tx('Comenzar una nueva partida borrará tu progreso anterior. Esta acción no se puede deshacer.',
              style: AppTheme.body(size: 14, height: 1.45)),
          actions: [
            BotonesDeDialogo(
              no: t('cancel'),
              alNo: () => Navigator.pop(ctx, false),
              si: t('deleteConfirm'),
              peligro: true,
              alSi: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      );
      if (confirm != true) return;
      await SaveGame.delete();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CharacterCreationScreen()),
    );
  }

  Future<void> _loadGame() async {
    setState(() => _loadingGame = true);
    final manager = await SaveGame.load();
    if (!mounted) return;
    if (manager == null) {
      setState(() => _loadingGame = false);
      avisar(context, t('loadError'));
      return;
    }
    // La gente de los otros deportes, si a la partida aún le falta, y lo que
    // haya que poner al día del mundo: aquí ya se está esperando; más adelante
    // sería un tirón. Entre una cosa y otra, la rueda sigue girando.
    if (manager.mundo.isNotEmpty) {
      if (manager.modoDeDeportes != Modo.apagado) manager.abrirLosDeportes();
      await Future<void>.delayed(const Duration(milliseconds: 1));
      if (manager.tieneMundo && (!manager.isRetired || manager.entrenando)) {
        ponerAlDiaElMundo(manager);
        manager.mundoRecienPuestoAlDia = true;
      }
      await Future<void>.delayed(const Duration(milliseconds: 1));
      if (!mounted) return;
    }
    setState(() => _loadingGame = false);

    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => pantallaDeLaPartida(manager)));
  }

  Future<void> _abrirAjustes() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SettingsScreen(alCambiarIdioma: () => setState(() {}))),
    );
    if (mounted) _checkSave();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: widget.arranque
          ? Arranque(listo: !_loading, destino: _sitioDelEmblema, builder: (_, t, acabado) => _menu(t, acabado))
          : _menu(kAlwaysCompleteAnimation, true),
    );
  }

  /// Dónde va el emblema: ahí acaba la animación de arranque.
  final GlobalKey _sitioDelEmblema = GlobalKey();

  Widget _menu(Animation<double> t, bool acabado) {
    final bool hay = _hasSave && _summary != null;
    return Stack(fit: StackFit.expand, children: [
        const FondoMarca(foco: Alignment(0, -0.42), noche: true),
        if (!_loading)
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        // Tu cuenta en este móvil (lib/mi_perfil_screen.dart).
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: ChipDeMiPerfil(alVolver: () {
                              if (mounted) _checkSave();
                            }),
                          ),
                        ),
                        // Todo explicado, sin tener que empezar (lib/guia_screen.dart).
                        IconButton(
                          key: const Key('guiaDelMenu'),
                          tooltip: traducir('La guía'),
                          onPressed: () => abrirLaGuia(context),
                          icon: const Icon(Icons.menu_book, color: Colors.white, size: 24),
                        ),
                        // Tus carreras terminadas (lib/salon_de_la_fama_screen.dart).
                        IconButton(
                          key: const Key('salonDelMenu'),
                          tooltip: traducir('Salón de la fama'),
                          onPressed: () => abrirSalonDeLaFama(context),
                          icon: const Icon(Icons.emoji_events, color: AppColors.gold, size: 26),
                        ),
                        IconButton(
                          key: const Key('ajustesDelMenu'),
                          tooltip: traducir('Ajustes'),
                          onPressed: _abrirAjustes,
                          icon: const Icon(Icons.settings, color: Colors.white, size: 24),
                        ),
                      ]),
                      // La marca se queda con todo el sitio que dejan los botones.
                      Expanded(child: _marca(t, acabado)),
                      const SizedBox(height: 14),
                      EntraEnArranque(
                        t: t,
                        de: 0.78,
                        a: 1,
                        sube: 340,
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          if (hay) ...[
                            _tarjetaPartida(_summary!),
                            const SizedBox(height: 10),
                          ],
                          CtaButton(
                            label: hay ? (_loadingGame ? 'Cargando' : 'Continuar partida') : 'Nueva partida',
                            icon: Icons.play_arrow,
                            color: AppColors.oroLogo,
                            onColor: Marca.tinta,
                            onPressed: hay ? (_loadingGame ? null : _loadGame) : _startNewGame,
                          ),
                          const SizedBox(height: 10),
                          Row(children: [
                            if (hay) ...[
                              Expanded(
                                child: GhostButton(
                                    key: const Key('nuevaPartida'),
                                    label: 'Nueva partida', icon: Icons.add, height: 46, onPressed: _startNewGame),
                              ),
                              const SizedBox(width: 10),
                            ],
                            if (Compras.instancia.tiene(Articulo.partidas)) ...[
                              Expanded(
                                child: GhostButton(
                                  key: const Key('misPartidas'),
                                  label: 'Mis partidas',
                                  icon: Icons.save,
                                  height: 46,
                                  onPressed: () async {
                                    await abrirPartidas(context);
                                    if (mounted) _checkSave();
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                            Expanded(
                              child: GhostButton(
                                key: const Key('tiendaDelMenu'),
                                label: 'Tienda',
                                icon: Icons.shopping_bag,
                                height: 46,
                                onPressed: () async {
                                  await abrirTienda(context);
                                  if (mounted) _checkSave();
                                },
                              ),
                            ),
                          ]),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ]);
  }

  /// El puño saliendo de la jaula, y la marca.
  Widget _marca(Animation<double> t, bool acabado) {
    return LayoutBuilder(builder: (context, caja) {
      final double lado = math.min(caja.maxWidth * 0.70, caja.maxHeight * 0.56);
      return Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: caja.maxWidth,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox.square(
                key: _sitioDelEmblema,
                dimension: lado,
                // Hasta que llega volando, su sitio está vacío.
                child: acabado ? Emblema(lado: lado) : null,
              ),
              const SizedBox(height: 6),
              // El nombre, con su logo: entra desde abajo cuando el puño ya está.
              EntraEnArranque(
                t: t,
                de: 0.62,
                a: 0.88,
                sube: 380,
                child: LogoDelNombre(ancho: math.min(caja.maxWidth - 20, lado * 1.45)),
              ),
            ]),
          ),
        ),
      );
    });
  }

  Widget _tarjetaPartida(SaveSummary s) {
    return OctaCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      color: Marca.tinta.withValues(alpha: 0.90),
      border: AppColors.gold.withValues(alpha: 0.45),
      child: Row(children: [
        FighterMark(s.fighterName, color: AppColors.gold, size: 56),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(s.fighterName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 17)),
            const SizedBox(height: 2),
            Tx('${s.record}, ${traducir(s.leagueName)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            Tx(s.date, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Tx(fmtDinero(s.money), style: AppTheme.stat(size: 17, color: AppColors.gold)),
      ]),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE CREACIÓN DE PERSONAJE
// ═══════════════════════════════════════════════════════════════════════════
class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});
  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen> {
  final _nameCtrl     = TextEditingController();
  final FocusNode _focoNombre = FocusNode();
  final _nicknameCtrl = TextEditingController();
  final _usuarioCtrl  = TextEditingController();
  String _weightClass  = weightClasses[3]; // Welterweight por defecto
  String _fightingStyle = 'balanced';      // balanced | striker | grappler | wrestler | bjj
  String _nationality  = 'España';

  /// El deporte en el que empiezas; null, la jaula.
  Deporte? _deporte;
  int    _age          = 23;
  /// Lo que mide, en centímetros sobre la media de su peso (ver realismo.dart).
  int    _difEstatura  = 0;
  AspectoElegido _aspecto = AspectoElegido.alAzar(DateTime.now().microsecondsSinceEpoch);
  int    _statPoints   = 8;
  String _difficulty   = 'normal';         // facil | normal | dificil

  /// Las opciones avanzadas de la partida (lib/opciones_partida.dart).
  final OpcionesDePartida _opciones = OpcionesDePartida(
      realismo: ConfiguracionDeRealismo(creada: DateTime.now().toIso8601String().substring(0, 10)));
  bool _verAvanzadas = false;

  /// Gastar una ventaja de salida de Mi perfil (lib/cuenta.dart), si hay.
  bool _usarVentaja = true;

  static const int _topePuntos = 80;
  static const int _sueloPuntos = 48;

  static const Map<String, int> _difficultyBonus = {
 'facil':   6,
 'normal':  3,
 'dificil': 0,
  };

  final Map<String, int> _stats = {
 'striking': 60, 'grappling': 59, 'submissions': 54,
 'takedownDefense': 60, 'power': 58, 'cardio': 62,
 'chin': 62, 'discipline': 64, 'fightIq': 61,
  };

  int _page = 0; // 0=dificultad, 1=identidad, 2=estilo, 3=stats

  // ── Crear o elegir uno que ya existe ──
  // El jugador (noviembre de 2026): "que al crear una carrera puedas elegir
  // crear un peleador o seleccionar uno ya existente, por si algún peleador
  // juega; que se busque por nombre. Aun así la gracia es crear el tuyo".
  /// Todavía en la primera pantalla: crear o elegir.
  bool _eligiendoModo = true;

  /// Empezar en otro deporte: 0 qué deporte, 1 qué modalidad (lib/familias.dart);
  /// null, ya elegido.
  int? _pasoDeporte;
  Familia? _familia;
  bool _cambiandoDeporte = false;

  /// Carrera con un peleador que ya existe.
  bool _existente = false;

  /// En la carrera con uno existente: 0 buscar, 1 dificultad.
  int _pasoExistente = 0;
  final _buscarCtrl = TextEditingController();
  List<Fighter>? _baseBuscable;
  Fighter? _elegido;

  // ── Carrera de entrenador libre (se desbloquea al hacerte entrenador) ──
  /// Carrera de entrenador desde cero.
  bool _entrenador = false;

  /// En la de entrenador: 0 quién eres, 1 tu pasado, 2 dificultad.
  int _pasoEntrenador = 0;
  int _edadEntrenador = 42;
  PasadoDeEntrenador _pasado = PasadoDeEntrenador.veterano;
  String _especialidad = 'golpeo';

  // ── Los modos de negocio: una promotora o una agencia desde cero ──
  /// 'promotor' o 'manager'; null si no.
  String? _negocio;

  /// En el de negocio: 0 quién eres, 1 dificultad, 2 con qué empiezas.
  int _pasoNegocio = 0;

  /// La promotora: sus categorías y cuántos ficha ya en cada una (0, desde cero).
  final Set<String> _pesosPromotora = {weightClasses[2], weightClasses[3], weightClasses[4]};
  int _plantillaInicial = 4;

  /// La agencia: con cuántos clientes empieza.
  int _clientesIniciales = 2;

  /// De dónde vienes: 'empresario', 'expeleador' o 'periodista'.
  String _origen = 'empresario';

  static const Map<String, String> _statNames = {
    'striking': 'Golpeo',
    'power': 'Poder de KO',
    'grappling': 'Lucha',
    'submissions': 'Sumisiones',
    'takedownDefense': 'Defensa derribo',
    'cardio': 'Cardio',
    'chin': 'Barbilla',
    'discipline': 'Disciplina',
    'fightIq': 'Fight IQ',
  };

  // Bonus de stats por estilo elegido
  static const Map<String, Map<String,int>> _styleBonuses = {
 'balanced':  {'fightIq': 2},
 'striker':   {'striking': 6, 'power': 4, 'chin': 2},
 'grappler':  {'grappling': 6, 'submissions': 4, 'cardio': 2},
 'wrestler':  {'grappling': 4, 'takedownDefense': 6, 'power': 2},
 'bjj':       {'submissions': 7, 'grappling': 4, 'fightIq': 2},
  };
  static const Map<String, String> _styleNames = {
    'balanced': 'Peleador completo',
    'striker':  'Striker',
    'grappler': 'Grappler',
    'wrestler': 'Wrestler',
    'bjj':      'Especialista en BJJ',
  };
  static const Map<String, String> _styleDesc = {
    'balanced': 'Sin especialidad clara. Te adaptas a cualquier rival.',
    'striker': 'Vas a por el KO de pie.',
    'grappler': 'Llevas la pelea al suelo y la terminas ahí.',
    'wrestler': 'Decides dónde se pelea y controlas al rival.',
    'bjj': 'Desde cualquier posición puedes terminar el combate.',
  };
  static const Map<String, IconData> _styleIcons = {
    'balanced': Icons.balance,
    'striker': Icons.bolt,
    'grappler': Icons.link,
    'wrestler': Icons.shield,
    'bjj': Icons.water_drop,
  };

  static const List<String> _nationalities = kNacionalidades;

  @override
  void initState() {
    super.initState();
    // La primera carrera, con consejos; se cambia en esta misma página.
    if (!AppPrefs.tutorialVisto) {
      _opciones.realismo
        ..ponerEntera(_conAyuda(), ano: 0, mes: 0)
        ..cambios.clear();
    }
    // Las ventajas de salida que haya en Mi perfil.
    Cuenta.cargar().then((_) {
      if (mounted) setState(() {});
    });
  }

  /// Una ventaja de salida, si se ha elegido y queda alguna: algo de dinero y
  /// de seguidores para empezar.
  void _aplicarVentaja(Manager m) {
    if (_usarVentaja) aplicarVentajaDeSalida(m);
  }

  /// Usar una ventaja de salida: solo si tienes alguna.
  Widget _ventajaDeSalida() {
    final int n = Cuenta.enMemoria?.ventajasDisponibles ?? 0;
    if (n == 0) return const SizedBox.shrink();
    return OctaCard(
      key: const Key('ventajaDeSalida'),
      color: AppColors.success.withValues(alpha: 0.08),
      border: AppColors.success.withValues(alpha: 0.5),
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        const Icon(Icons.rocket_launch, color: AppColors.success),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx('Usar una ventaja de salida', style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600)),
            Tx('Empiezas con \$5.000 más y 1.000 seguidores más. Te quedan $n.',
                style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Interruptor(key: const Key('usarVentaja'), value: _usarVentaja, onChanged: (v) => setState(() => _usarVentaja = v)),
      ]),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _focoNombre.dispose();
    _nicknameCtrl.dispose();
    _usuarioCtrl.dispose();
    _buscarCtrl.dispose();
    super.dispose();
  }

  Map<String, int> _getFinalStats() {
    final styleBonus = _styleBonuses[_fightingStyle] ?? {};
    final diffBonus  = _difficultyBonus[_difficulty] ?? 0;
    return _stats.map((k, v) =>
        MapEntry(k, (v + (styleBonus[k] ?? 0) + diffBonus).clamp(40, 99)));
  }

  /// El bonus de un estilo, escrito a partir de los números que se aplican.
  String _resumenEstilo(String estilo) {
    final bonus = _styleBonuses[estilo] ?? const <String, int>{};
    return bonus.entries.map((e) => '+${e.value} ${traducir(_statNames[e.key]!)}').join(', ');
  }

  void _addPoint(String stat) {
    if (_statPoints <= 0) return;
    if (_stats[stat]! >= _topePuntos) return;
    setState(() { _stats[stat] = _stats[stat]! + 1; _statPoints--; });
  }
  void _removePoint(String stat) {
    if (_stats[stat]! <= _sueloPuntos) return;
    setState(() { _stats[stat] = _stats[stat]! - 1; _statPoints++; });
  }

  /// Fuera de la jaula el estilo ya lo pone el deporte.
  static const int _paginaDeEstilo = 3;

  void _goNext() {
    if (_page == 1 && _nameCtrl.text.trim().isEmpty) {
      avisar(context, t('nameRequired'));
      _focoNombre.requestFocus();
      return;
    }
    if (_page < 4) setState(() => _page += _deporte != null && _page + 1 == _paginaDeEstilo ? 2 : 1);
  }
  /// Reparte los puntos que queden, uno a cada habilidad, por el orden de tu
  /// estilo.
  void _repartirSolo() {
    const suyas = {
      'striker': ['striking', 'power', 'chin', 'takedownDefense', 'cardio'],
      'kickboxer': ['striking', 'cardio', 'power', 'takedownDefense', 'chin'],
      'grappler': ['grappling', 'submissions', 'cardio', 'fightIq', 'chin'],
      'wrestler': ['grappling', 'takedownDefense', 'cardio', 'power', 'discipline'],
      'bjj': ['submissions', 'grappling', 'fightIq', 'cardio', 'chin'],
    };
    final orden = {...?suyas[_fightingStyle], ..._stats.keys};
    while (_statPoints > 0) {
      final libres = [for (final s in orden) if (_stats[s]! < _topePuntos) s];
      if (libres.isEmpty) break;
      for (final s in libres.take(_statPoints)) {
        _stats[s] = _stats[s]! + 1;
        _statPoints--;
      }
    }
  }

  /// Con el nombre basta: lo demás se queda como está y a jugar.
  void _empezarYa() {
    if (_nameCtrl.text.trim().isEmpty) {
      avisar(context, t('nameRequired'));
      _focoNombre.requestFocus();
      return;
    }
    _repartirSolo();
    _startCareer();
  }

  /// Cuánta ayuda quieres. La primera vez, con ayuda.
  static const _kConAyuda = 'Con ayuda';
  static ConfiguracionDeRealismo _conAyuda() => ConfiguracionDeRealismo(
        nombre: _kConAyuda,
        ajustes: {for (final e in kOpciones.entries) if (e.value.asistida) e.key: const Ajuste(gestion: Gestion.asistida)},
      );

  static final List<(String, String, ConfiguracionDeRealismo Function())> _ayudas = [
    (_kConAyuda, 'Tu gente te dice qué haría en cada decisión. Lo mejor para empezar.', _conAyuda),
    ('Equilibrada', 'Decides tú, sin consejos.', ConfiguracionDeRealismo.new),
    ('Rápida', 'Entrenar, pelear y subir. Tu equipo lleva lo demás.', () => ConfiguracionDeRealismo(origen: Perfil.rapida)),
  ];

  void _ponerRealismo(ConfiguracionDeRealismo c) => setState(() => _opciones.realismo
    ..ponerEntera(c, ano: 0, mes: 0)
    ..cambios.clear());

  void _goPrev() {
    if (_page > 0) setState(() => _page -= _deporte != null && _page - 1 == _paginaDeEstilo ? 2 : 1);
  }

  void _volver() {
    if (_eligiendoModo) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainMenuScreen()));
    } else if (_pasoDeporte != null) {
      setState(() {
        if (_pasoDeporte == 1) {
          _pasoDeporte = 0;
        } else {
          _pasoDeporte = null;
          if (!_cambiandoDeporte) _eligiendoModo = true;
        }
      });
    } else if (_negocio != null) {
      setState(() {
        if (_pasoNegocio > 0) {
          _pasoNegocio--;
        } else {
          _eligiendoModo = true;
          _negocio = null;
        }
      });
    } else if (_entrenador) {
      setState(() {
        if (_pasoEntrenador > 0) {
          _pasoEntrenador--;
        } else {
          _eligiendoModo = true;
          _entrenador = false;
        }
      });
    } else if (_existente) {
      setState(() {
        if (_pasoExistente > 0) {
          _pasoExistente--;
        } else {
          _eligiendoModo = true;
        }
      });
    } else if (_page > 0) {
      _goPrev();
    } else if (_deporte != null) {
      setState(() => _pasoDeporte = 0);
    } else {
      setState(() => _eligiendoModo = true);
    }
  }

  /// Toda la base con los nombres que se ven (los cambiados en el editor y
  /// los paquetes), para buscar. Se hace una vez, al entrar en el buscador.
  List<Fighter> _base() {
    // generateDatabase ya la da con los nombres que se ven.
    _baseBuscable ??= generateDatabase();
    return _baseBuscable!;
  }

  static String _plano(String s) {
    const de = 'áàäâãåéèëêíìïîóòöôõúùüûñçćčšžłøœß';
    const a = 'aaaaaaeeeeiiiiooooouuuuncccszloos';
    final b = StringBuffer();
    for (final c in s.toLowerCase().split('')) {
      final i = de.indexOf(c);
      b.write(i >= 0 ? a[i] : c);
    }
    return b.toString();
  }

  /// Los que casan con lo escrito: primero los que empiezan así, después los
  /// que tienen una palabra que empieza así, y después el resto.
  List<Fighter> _resultados() {
    final String q = _plano(_buscarCtrl.text.trim());
    if (q.length < 2) return const [];
    final List<(int, Fighter)> l = [];
    for (final f in _base()) {
      final String n = _plano(f.name);
      if (!n.contains(q)) continue;
      final int orden = n.startsWith(q) ? 0 : (n.split(' ').any((w) => w.startsWith(q)) ? 1 : 2);
      l.add((orden, f));
    }
    l.sort((a, b) {
      if (a.$1 != b.$1) return a.$1.compareTo(b.$1);
      return b.$2.mediaGeneral.compareTo(a.$2.mediaGeneral);
    });
    return [for (final e in l.take(40)) e.$2];
  }

  void _startCareerExistente() {
    final Fighter f = _elegido!;
    final manager = Manager(name: 'Tú (Mánager)', currentFighter: f);
    manager.difficultyGrowthMult = _difficulty == 'dificil' ? 0.60
        : (_difficulty == 'normal' ? 0.85 : 1.0);
    manager
      ..opciones = _opciones
      ..aplicarLigas();
    manager.empezarConPeleadorExistente();
    _aplicarVentaja(manager);
    manager
      ..carreraNueva = true
      ..primerosPasos = {};
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => HomeScreen(manager: manager)));
  }

  /// Empieza la carrera de entrenador libre: el mundo, tú y a elegir pupilo.
  void _startEntrenador() {
    final Manager m0 = Manager(
      name: 'Tú (Mánager)',
      currentFighter: Fighter(
        name: _nameCtrl.text.trim(), nickname: _nicknameCtrl.text.trim(), age: _edadEntrenador,
        weightClass: weightClasses[3], striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
        power: 60, cardio: 60, chin: 60, discipline: 75, injuryProneness: 60, fightIq: 60, charisma: 60,
      ),
    );
    final CarreraDeEntrenador e = entrenadorLibre(
      nombre: _nameCtrl.text.trim(),
      apodo: _nicknameCtrl.text.trim(),
      edad: _edadEntrenador,
      pasado: _pasado,
      especialidad: _especialidad,
      ano: m0.year,
    );
    // El que fuiste: no pelea, pero es quien da nombre a la partida.
    final Fighter yo = m0.currentFighter
      ..striking = e.golpeo
      ..grappling = e.lucha
      ..submissions = e.sumisiones
      ..cardio = e.cardio
      ..fightIq = e.vision
      ..charisma = e.carisma
      ..titleWins = e.titulosComoPeleador;
    final List<String> rec = e.recordComoPeleador.split('-');
    yo
      ..wins = int.tryParse(rec.first) ?? 0
      ..losses = int.tryParse(rec.length > 1 ? rec[1] : '0') ?? 0;
    m0.difficultyGrowthMult = _difficulty == 'dificil' ? 0.60 : (_difficulty == 'normal' ? 0.85 : 1.0);
    m0
      ..opciones = _opciones
      ..aplicarLigas();
    final List<Fighter> base = generateDatabase()..removeWhere((f) => f.name == yo.name);
    m0
      ..initGlobalFighters(base)
      ..rellenarPlantillas()
      ..ponerMundoAlDia()
      ..empezarComoEntrenadorLibre(e, pais: _nationality)
      ..primerosPasos = {}
      ..carreraNueva = true;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => ElegirPupiloScreen(manager: m0)));
  }

  void _startCareer() {
    final s = _getFinalStats();
    final fighter = Fighter(
      name: _nameCtrl.text.trim(),
      nickname: _nicknameCtrl.text.trim(),
      age: _age,
      weightClass: _weightClass,
      striking: s['striking']!,
      grappling: s['grappling']!,
      submissions: s['submissions']!,
      takedownDefense: s['takedownDefense']!,
      power: s['power']!,
      cardio: s['cardio']!,
      chin: s['chin']!,
      discipline: s['discipline']!,
      injuryProneness: kCuerpoDeSalida,
      fightIq: s['fightIq']!,
      charisma: 60,
    )..estaturaCm = estaturaMediaDe(_weightClass) + _difEstatura;
    fighter.aspecto = _aspecto;
    // Sin sorteo: el techo y el talento los dicen las primeras peleas y el
    // trabajo (lib/techo_vivo.dart).
    fighter.empezarCarrera();
    // Un amateur que empieza: la familia, el gimnasio y los amigos del barrio.
    fighter.socialMediaFollowers = 300 + nuevoAzar().nextInt(400);
    // Los apodos con premio (ver huevos.dart). Sin pistas en la creación.
    aplicarHuevosDeCreacion(fighter);
    // Aplicar estilo de pelea al Fighter
    fighter.fightingStyle = const {
      'balanced': FightingStyle.allAround,
      'striker':  FightingStyle.striker,
      'grappler': FightingStyle.grappler,
      'wrestler': FightingStyle.wrestler,
      'bjj':      FightingStyle.bjj,
      'kickboxer': FightingStyle.kickboxer,
    }[_fightingStyle] ?? FightingStyle.allAround;

    final manager = Manager(name: 'Tú (Mánager)', currentFighter: fighter)
      ..usuarioDeRedes = Manager.normalizarUsuario(_usuarioCtrl.text);
    // Desde dónde sale: lo que se mueva de aquí a saber tu techo, se respeta.
    manager.consecuencias.salida = kTechoDePartida;
    // Aplicar multiplicador de dificultad al crecimiento de stats
    manager.difficultyGrowthMult = _difficulty == 'dificil' ? 0.60
        : (_difficulty == 'normal' ? 0.85 : 1.0);
    manager
      ..opciones = _opciones
      ..aplicarLigas()
      ..paisDelJugador = _nationality
      ..deporteInicial = _deporte
      ..primerosPasos = {}
      ..carreraNueva = _deporte == null;
    _aplicarVentaja(manager);
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => HomeScreen(manager: manager)));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _volver();
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: FondoMarca(
          foco: const Alignment(0, -1.15),
          noche: true,
          child: SafeArea(
          child: Column(children: [
            _cabecera(),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.medium),
                child: _eligiendoModo
                    ? _buildPageModo(key: const ValueKey('modo'))
                    : _pasoDeporte != null
                    ? (_pasoDeporte == 0
                        ? _buildPageFamilias(key: const ValueKey('familias'))
                        : _buildPageModalidad(_familia!, key: const ValueKey('modalidad')))
                    : _negocio != null
                    ? switch (_pasoNegocio) {
                        0 => _buildNegocioIdentidad(key: const ValueKey('n0')),
                        1 => _buildNegocioDificultad(key: const ValueKey('n1')),
                        _ => _buildNegocioArranque(key: const ValueKey('n2')),
                      }
                    : _entrenador
                        ? switch (_pasoEntrenador) {
                            0 => _buildEntrenadorIdentidad(key: const ValueKey('e0')),
                            1 => _buildEntrenadorPasado(key: const ValueKey('e1')),
                            _ => _buildEntrenadorDificultad(key: const ValueKey('e2')),
                          }
                        : _existente
                        ? (_pasoExistente == 0
                            ? _buildPageBuscar(key: const ValueKey('buscar'))
                            : _buildPageDificultad(key: const ValueKey('dif-existente')))
                        : switch (_page) {
                            0 => _buildPageDificultad(key: const ValueKey(0)),
                            1 => _buildPageIdentidad(key: const ValueKey(1)),
                            2 => _buildPageAspecto(key: const ValueKey(2)),
                            3 => _buildPageEstilo(key: const ValueKey(3)),
                            _ => _buildPageStats(key: const ValueKey(4)),
                          },
              ),
            ),
            if (!_eligiendoModo && _pasoDeporte == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
                child: _negocio != null
                    ? CtaButton(
                        key: const Key('botonNegocio'),
                        label: _pasoNegocio < 2
                            ? t('next')
                            : (_negocio == 'promotor' ? 'Abrir la promotora' : 'Abrir la agencia'),
                        icon: _pasoNegocio < 2 ? null : (_negocio == 'promotor' ? Icons.stadium : Icons.handshake),
                        siguiente: _pasoNegocio < 2,
                        onPressed: _pasoNegocio == 2 && _negocio == 'promotor' && _pesosPromotora.isEmpty
                            ? null
                            : () {
                                if (_pasoNegocio == 0 && _nameCtrl.text.trim().isEmpty) {
                                  avisar(context, t('nameRequired'));
                                  _focoNombre.requestFocus();
                                  return;
                                }
                                if (_pasoNegocio < 2) {
                                  setState(() => _pasoNegocio++);
                                } else {
                                  _startNegocio();
                                }
                              },
                      )
                    : _entrenador
                    ? CtaButton(
                        key: const Key('botonEntrenador'),
                        label: _pasoEntrenador < 2 ? t('next') : 'Elegir pupilo',
                        icon: _pasoEntrenador < 2 ? null : Icons.sports,
                        siguiente: _pasoEntrenador < 2,
                        onPressed: () {
                          if (_pasoEntrenador == 0 && _nameCtrl.text.trim().isEmpty) {
                            avisar(context, t('nameRequired'));
                            _focoNombre.requestFocus();
                            return;
                          }
                          if (_pasoEntrenador < 2) {
                            setState(() => _pasoEntrenador++);
                          } else {
                            _startEntrenador();
                          }
                        },
                      )
                    : _existente
                    ? CtaButton(
                        key: const Key('botonExistente'),
                        label: _pasoExistente == 0
                            ? t('next')
                            : 'EMPEZAR CON ${(_elegido?.name ?? '').toUpperCase()}',
                        icon: _pasoExistente == 0 ? null : Icons.sports_mma,
                        siguiente: _pasoExistente == 0,
                        onPressed: _elegido == null
                            ? null
                            : (_pasoExistente == 0
                                ? () => setState(() => _pasoExistente = 1)
                                : _startCareerExistente),
                      )
                    : Row(children: [
                        if (_page > 0 && _page < 4) ...[
                          Expanded(flex: 4, child: GhostButton(key: const Key('empezarYa'), label: 'Empezar ya', height: 58, onPressed: _empezarYa)),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          flex: 5,
                          child: CtaButton(
                            label: _page < 4 ? t('next') : t('startCareer'),
                            icon: _page < 4 ? null : Icons.sports_mma,
                            siguiente: _page < 4,
                            onPressed: _page < 4 ? _goNext : _startCareer,
                          ),
                        ),
                      ]),
              ),
          ]),
        ),
        ),
      ),
    );
  }

  Widget _cabecera() {
    final skin = AppTheme.skin;
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 6, 18, 6),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: skin.primary.withValues(alpha: 0.55), width: 2))),
      child: Row(children: [
        Pressable(
          onTap: _volver,
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Icon(Icons.arrow_back, color: AppColors.muted, size: 22),
          ),
        ),
        const SizedBox(width: 2),
        Expanded(
          child: Tx(t('createLegend').toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.display(size: 19)),
        ),
        for (int i = 0; i < (_eligiendoModo || _pasoDeporte != null ? 0 : (_negocio != null ? 3 : (_entrenador ? 3 : (_existente ? 2 : 5)))); i++)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: SlashMark(
              color: i <= (_negocio != null ? _pasoNegocio : (_entrenador ? _pasoEntrenador : (_existente ? _pasoExistente : _page)))
                  ? skin.primary
                  : AppColors.borderStrong,
              width: 22,
              height: 5,
            ),
          ),
      ]),
    );
  }

  Widget _titular(String titulo, String detalle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TituloMarca(titulo.toUpperCase(), size: 27, align: TextAlign.left),
        const SizedBox(height: 4),
        Tx(detalle, style: AppTheme.body(size: 13.5, color: AppColors.silver)),
      ]),
    );
  }

  /// Una opción de la lista: dificultad o estilo.
  Widget _opcion({
    Key? key,
    required IconData icono,
    required String titulo,
    required String detalle,
    String? nota,
    required bool elegida,
    required VoidCallback alElegir,
    Escena? foto,
    int fotoClave = 0,
  }) {
    return TarjetaDeOpcion(
        key: key,
        icono: icono,
        titulo: titulo,
        detalle: detalle,
        nota: nota,
        elegida: elegida,
        alElegir: alElegir,
        foto: foto,
        fotoClave: fotoClave);
  }

  // ── PRIMERA PANTALLA: crear o elegir ──────────────────────────────────
  Widget _buildPageModo({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('¿Cómo empiezas?', 'Lo bonito es crear el tuyo y llevarlo de amateur a campeón. Pero puedes vivir la carrera de alguien que ya existe.'),
        _opcion(
          icono: Icons.person_add_alt_1,
          titulo: 'Crear mi peleador',
          foto: Escena.guardia,
          fotoClave: 3,
          detalle: 'Tu nombre, tu estilo y tus puntos. Empiezas de amateur, desde abajo.',
          nota: 'Recomendado',
          elegida: false,
          alElegir: () => setState(() {
            _eligiendoModo = false;
            _existente = false;
            _deporte = null;
            _age = _age.clamp(18, 30);
            _page = 0;
          }),
        ),
        _opcion(
          key: const Key('modoDeporte'),
          icono: Icons.sports_martial_arts,
          titulo: 'Empezar en otro deporte',
          foto: Escena.suelo,
          fotoClave: 2,
          detalle: 'Judo, boxeo, lucha, jiu-jitsu, muay thai… Eliges uno, vives de él y das el salto a la jaula cuando quieras.',
          elegida: false,
          alElegir: () => setState(() {
            _eligiendoModo = false;
            _existente = false;
            _pasoDeporte = 0;
            _cambiandoDeporte = false;
          }),
        ),
        _opcion(
          icono: Icons.manage_search,
          titulo: 'Elegir uno que ya existe',
          foto: Escena.careo,
          fotoClave: 1,
          detalle: 'Busca por nombre a cualquier peleador del juego y sigue su carrera donde está: su liga, su récord y su puesto.',
          elegida: false,
          alElegir: () => setState(() {
            _eligiendoModo = false;
            _existente = true;
            _pasoExistente = 0;
          }),
        ),
        _opcion(
          icono: Icons.sports,
          titulo: 'Carrera de entrenador',
          foto: Escena.entreno,
          fotoClave: 1,
          detalle: 'Empieza al otro lado: elige pupilo, llévale al cinturón y haz crecer tu escuela.',
          elegida: false,
          alElegir: () => setState(() {
            _eligiendoModo = false;
            _entrenador = true;
            _existente = false;
            _pasoEntrenador = 0;
          }),
        ),
        _opcion(
          key: const Key('modoPromotor'),
          icono: Icons.stadium,
          titulo: 'Llevar una promotora',
          foto: Escena.pabellon,
          fotoClave: 2,
          detalle: 'Monta tu liga desde un pabellón de barrio: ficha, haz carteles en distintas ciudades, '
              'consigue tele y patrocinadores, y crece hasta hacerle sombra a la UFA.',
          elegida: false,
          alElegir: () => setState(() {
            _eligiendoModo = false;
            _negocio = 'promotor';
            _pasoNegocio = 0;
          }),
        ),
        _opcion(
          key: const Key('modoManager'),
          icono: Icons.handshake,
          titulo: 'Ser mánager de peleadores',
          foto: Escena.firma,
          fotoClave: 0,
          detalle: 'Representa a peleadores: negocia sus bolsas, consígueles la pelea por el título y '
              'patrocinadores, y ojea promesas por el mundo.',
          elegida: false,
          alElegir: () => setState(() {
            _eligiendoModo = false;
            _negocio = 'manager';
            _pasoNegocio = 0;
          }),
        ),
      ],
    );
  }

  // ── OTRO DEPORTE: primero cuál, y dentro la modalidad (lib/familias.dart) ──
  void _elegirDeporte(Deporte d) => setState(() {
        _deporte = d;
        _age = _cambiandoDeporte ? _age.clamp(edadMinimaEn(d), _edadMaximaEn(d)) : edadMinimaEn(d);
        _pasoDeporte = null;
        if (!_cambiandoDeporte) _page = 0;
      });

  Widget _buildPageFamilias({Key? key}) => ListView(
        key: key,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        children: [
          _titular('¿Qué deporte?', 'Es de lo que vas a vivir. Más adelante puedes probar otros o pasarte a la jaula.'),
          for (final f in Familia.values)
            TarjetaDeOpcion(
              key: Key('familia_${f.name}'),
              icono: iconoDeDeporte(f.deportes.first),
              titulo: f.titulo,
              detalle: f.que,
              nota: f.deportes.length > 1 ? '${f.deportes.length} modalidades' : null,
              elegida: _deporte != null && familiaDe(_deporte!) == f,
              flecha: true,
              foto: Escena.golpe,
              fotoClave: f.deportes.first,
              alElegir: () => f.deportes.length == 1
                  ? _elegirDeporte(f.deportes.first)
                  : setState(() {
                      _familia = f;
                      _pasoDeporte = 1;
                    }),
            ),
        ],
      );

  Widget _buildPageModalidad(Familia f, {Key? key}) => ListView(
        key: key,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        children: [
          _titular(f.titulo, 'Elige por dónde empiezas. Se entrena en el mismo sitio: después podrás competir también en las demás.'),
          for (final (i, d) in f.deportes.indexed)
            TarjetaDeOpcion(
              key: Key('modalidad_${d.name}'),
              icono: iconoDeDeporte(d),
              titulo: modalidadDe(d).nombre,
              detalle: modalidadDe(d).que,
              nota: i == 0 ? 'La más conocida. Desde los ${edadMinimaEn(d)} años.' : 'Desde los ${edadMinimaEn(d)} años.',
              elegida: _deporte == d,
              foto: Escena.golpe,
              fotoClave: d,
              alElegir: () => _elegirDeporte(d),
            ),
        ],
      );

  // ── PROMOTORA O AGENCIA: quién eres ─────────────────────────────────────
  Widget _buildNegocioIdentidad({Key? key}) {
    final bool promotor = _negocio == 'promotor';
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular(promotor ? 'Tu promotora' : 'Tu agencia',
            promotor ? 'La promotora llevará tu apellido.' : 'Así te conocerán los peleadores y las promotoras.'),
        _label(t('name')),
        _campo(_nameCtrl, 'Ej: Javier Mendoza', foco: _focoNombre),
        const SizedBox(height: 16),
        _label('Edad'),
        _edad(_edadEntrenador, 25, 70, (v) => _edadEntrenador = v),
        const SizedBox(height: 16),
        _desplegable('Nacionalidad', Icons.flag, _nationality,
            {for (final n in _nationalities) n: n}, (v) => setState(() => _nationality = v)),
        const SizedBox(height: 16),
        _label('De dónde vienes'),
        for (final (String id, IconData icono, String titulo, String detalle) in const [
          ('empresario', Icons.business_center, 'Empresario', 'Más dinero para empezar, pero nadie te conoce en el mundillo.'),
          ('expeleador', Icons.sports_mma, 'Ex peleador', 'Tu nombre abre puertas; el dinero, justo.'),
          ('periodista', Icons.mic, 'Periodista deportivo', 'Conoces a todo el mundo y te conocen; el dinero, poco.'),
        ])
          _opcion(
            key: Key('origen-$id'),
            icono: icono,
            titulo: titulo,
            detalle: detalle,
            elegida: _origen == id,
            alElegir: () => setState(() => _origen = id),
          ),
      ],
    );
  }

  /// Dinero para empezar: según la dificultad y de dónde vienes.
  int get _dineroDeNegocio {
    final int base = _difficulty == 'dificil' ? 150000 : (_difficulty == 'normal' ? 250000 : 400000);
    final double f = _origen == 'empresario' ? 1.6 : (_origen == 'periodista' ? 0.8 : 1.0);
    return (base * f).round();
  }

  int get _famaDeNegocio => _origen == 'expeleador' ? 35 : (_origen == 'periodista' ? 28 : 10);

  Widget _buildNegocioDificultad({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular(t('difficulty'), 'Con cuánto dinero empiezas.'),
        for (final (String id, IconData icono, String titulo) in const [
          ('facil', Icons.sentiment_satisfied_alt, 'Fácil'),
          ('normal', Icons.sports_mma, 'Normal'),
          ('dificil', Icons.whatshot, 'Difícil'),
        ])
          _opcion(
            icono: icono,
            titulo: titulo,
            detalle: '${traducir('Empiezas con')} ${fmtDinero(((id == 'dificil' ? 150000 : (id == 'normal' ? 250000 : 400000)) * (_origen == 'empresario' ? 1.6 : (_origen == 'periodista' ? 0.8 : 1.0))).round())}.',
            elegida: _difficulty == id,
            alElegir: () => setState(() => _difficulty = id),
          ),
        _opcionesAvanzadas(),
      ],
    );
  }

  /// Con qué empiezas: la promotora, sus categorías y su plantilla; la
  /// agencia, sus primeros clientes. Aviso del jugador: "que sea más fácil
  /// tener una plantilla inicial de los pesos que quieras y ya vayas fichando".
  Widget _buildNegocioArranque({Key? key}) {
    if (_negocio != 'promotor') {
      return ListView(
        key: key,
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        children: [
          _titular('Tu cartera', 'Con quién abres la agencia. Luego ojeas y fichas a más.'),
          for (final (int n, IconData icono, String titulo, String detalle, String? nota) in const [
            (2, Icons.group, 'Con dos promesas',
                'Dos jóvenes con récord ganador, de pesos distintos, que se fían de ti sin cobrarte prima.', 'Recomendado'),
            (0, Icons.person_off_outlined, 'Desde cero', 'Sin clientes: los buscas tú en Fichajes.', null),
          ])
            _opcion(
              key: Key('clientes-$n'),
              icono: icono,
              titulo: titulo,
              detalle: detalle,
              nota: nota,
              elegida: _clientesIniciales == n,
              alElegir: () => setState(() => _clientesIniciales = n),
            ),
        ],
      );
    }
    final int pesos = _pesosPromotora.length;
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('Tus categorías',
            'En qué pesos montas peleas. Con pocos es más fácil llenar los carteles; puedes abrir más cuando crezcas.'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final w in weightClasses)
            ChipCinta(
              key: Key('pesoPromotora-$w'),
              nombrePeso(w),
              elegida: _pesosPromotora.contains(w),
              onTap: () => setState(() {
                if (!_pesosPromotora.remove(w)) _pesosPromotora.add(w);
              }),
            ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Tx(
            pesos == 0
                ? 'Elige al menos una categoría.'
                : (pesos == 1 ? '1 categoría.' : '$pesos categorías.'),
            style: AppTheme.body(size: 12, color: pesos == 0 ? AppColors.warning : AppColors.muted),
          ),
        ),
        const SizedBox(height: 18),
        _label('Tu primera plantilla'),
        for (final (int n, IconData icono, String titulo, String detalle, String? nota) in const [
          (4, Icons.groups, 'Cuatro por peso',
              'En cada categoría, un nombre conocido de tu zona y tres debutantes que cobran poco. Ya puedes montar dos peleas por peso.',
              'Recomendado'),
          (2, Icons.people_outline, 'Dos por peso', 'Lo justo para una pelea por categoría. Fichas el resto tú.', null),
          (0, Icons.person_off_outlined, 'Desde cero', 'Sin nadie: fichas tú a cada uno, peso a peso.', null),
        ])
          _opcion(
            key: Key('plantilla-$n'),
            icono: icono,
            titulo: titulo,
            detalle: detalle,
            nota: nota,
            elegida: _plantillaInicial == n,
            alElegir: () => setState(() => _plantillaInicial = n),
          ),
        Tx('Las bolsas se pagan solo cuando pelean: firmar no cuesta nada.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
      ],
    );
  }

  /// Empieza una partida de promotor o de mánager: tú, tu dinero y el mundo.
  void _startNegocio() {
    final Manager m0 = Manager(
      name: 'Tú',
      currentFighter: Fighter(
        name: _nameCtrl.text.trim(), nickname: '', age: _edadEntrenador,
        weightClass: weightClasses[3], striking: 50, grappling: 50, submissions: 50, takedownDefense: 50,
        power: 50, cardio: 50, chin: 50, discipline: 75, injuryProneness: 60, fightIq: 60, charisma: 65,
      ),
    );
    m0
      ..opciones = _opciones
      ..aplicarLigas();
    final List<Fighter> base = generateDatabase()..removeWhere((f) => f.name == m0.currentFighter.name);
    m0
      ..initGlobalFighters(base)
      ..rellenarPlantillas()
      ..ponerMundoAlDia()
      ..marcarNovedadesAlDia()
      ..isRetired = true
      ..money = _dineroDeNegocio
      ..paisDelJugador = _nationality
      ..segundaVida = SegundaVida(desde: m0.year, fama: _famaDeNegocio);
    if (_negocio == 'promotor') {
      m0.empezarComoPromotor(pesos: _pesosPromotora.toList(), plantillaInicial: _plantillaInicial);
    } else {
      m0.empezarComoManager(clientesIniciales: _clientesIniciales);
    }
    SaveGame.save(m0);
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => DespuesScreen(manager: m0)));
  }

  // ── CARRERA DE ENTRENADOR: quién eres ──────────────────────────────────
  Widget _buildEntrenadorIdentidad({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('Tu entrenador', 'Así te nombrará la prensa cuando tus pupilos ganen.'),
        _label(t('name')),
        _campo(_nameCtrl, 'Ej: Javier Mendoza', foco: _focoNombre),
        const SizedBox(height: 16),
        _label(t('nickname')),
        _campo(_nicknameCtrl, 'Ej: El Profesor'),
        const SizedBox(height: 16),
        _label('Edad'),
        _edad(_edadEntrenador, 30, 62, (v) => _edadEntrenador = v),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Tx('A los 72 se empieza a hablar de tu relevo; a los 76, cuelgas la pizarra.',
              style: AppTheme.body(size: 12, color: AppColors.muted)),
        ),
        const SizedBox(height: 16),
        _desplegable('Nacionalidad', Icons.flag, _nationality,
            {for (final n in _nationalities) n: n}, (v) => setState(() => _nationality = v)),
      ],
    );
  }

  // ── CARRERA DE ENTRENADOR: tu pasado y lo que enseñas ──────────────────
  Widget _buildEntrenadorPasado({Key? key}) {
    const Map<PasadoDeEntrenador, IconData> iconos = {
      PasadoDeEntrenador.campeon: Icons.emoji_events,
      PasadoDeEntrenador.veterano: Icons.military_tech,
      PasadoDeEntrenador.regional: Icons.location_city,
      PasadoDeEntrenador.estudioso: Icons.ondemand_video,
    };
    const Map<String, IconData> iconosEsp = {
      'golpeo': Icons.bolt,
      'lucha': Icons.sports_kabaddi,
      'sumisiones': Icons.link,
      'cardio': Icons.directions_run,
    };
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('Quién fuiste', 'Tu pasado decide lo que sabes y cuánto se fían de ti al principio.'),
        for (final p in PasadoDeEntrenador.values)
          _opcion(
            icono: iconos[p]!,
            titulo: nombreDelPasado(p),
            detalle: descripcionDelPasado(p),
            elegida: _pasado == p,
            alElegir: () => setState(() => _pasado = p),
          ),
        const SizedBox(height: 8),
        _titular('Qué enseñas mejor', 'Tus pupilos entrenan más deprisa lo que mejor sabes.'),
        for (final e in kEspecialidadesDeEntrenador.entries)
          _opcion(
            icono: iconosEsp[e.key]!,
            titulo: e.value,
            detalle: switch (e.key) {
              'golpeo' => 'Jab, cruzado, ganchos, patadas y movimiento.',
              'lucha' => 'Derribos, clinch y control en el suelo.',
              'sumisiones' => 'Estrangulaciones, llaves y defensa de sumisión.',
              _ => 'Cardio, fuerza y llegar entero a los últimos asaltos.',
            },
            elegida: _especialidad == e.key,
            alElegir: () => setState(() => _especialidad = e.key),
          ),
      ],
    );
  }

  // ── CARRERA DE ENTRENADOR: dificultad ──────────────────────────────────
  Widget _buildEntrenadorDificultad({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular(t('difficulty'), 'Cuánto aprovechan tus pupilos cada sesión de entrenamiento.'),
        _opcion(
          icono: Icons.sentiment_satisfied_alt,
          titulo: 'Fácil',
          detalle: 'Tus pupilos entrenan al 100 %.',
          elegida: _difficulty == 'facil',
          alElegir: () => setState(() => _difficulty = 'facil'),
        ),
        _opcion(
          icono: Icons.sports_mma,
          titulo: 'Normal',
          detalle: 'Tus pupilos entrenan al 85 %.',
          elegida: _difficulty == 'normal',
          alElegir: () => setState(() => _difficulty = 'normal'),
        ),
        _opcion(
          icono: Icons.whatshot,
          titulo: 'Difícil',
          detalle: 'Tus pupilos entrenan al 60 %.',
          elegida: _difficulty == 'dificil',
          alElegir: () => setState(() => _difficulty = 'dificil'),
        ),
        _opcionesAvanzadas(),
      ],
    );
  }

  // ── BUSCAR UN PELEADOR QUE YA EXISTE ───────────────────────────────────
  Widget _buildPageBuscar({Key? key}) {
    final resultados = _resultados();
    final skin = AppTheme.skin;
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('Elige tu peleador', 'Escribe al menos dos letras de su nombre o su apellido.'),
        TextField(
          key: const Key('buscarPeleador'),
          controller: _buscarCtrl,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: AppTheme.body(size: 15, color: AppColors.text),
          decoration: InputDecoration(
            hintText: traducir('Nombre del peleador'),
            prefixIcon: const Icon(Icons.search, color: AppColors.muted),
            suffixIcon: _buscarCtrl.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.muted),
                    tooltip: traducir('Borrar'),
                    onPressed: () => setState(() => _buscarCtrl.clear()),
                  ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_buscarCtrl.text.trim().length >= 2 && resultados.isEmpty)
          const EmptyNote(icono: Icons.person_search, texto: 'No hay nadie con ese nombre. Prueba con el apellido.'),
        for (final f in resultados)
          Builder(builder: (_) {
            final bool elegido = identical(f, _elegido);
            final String? acr = ligaDeEtiqueta(f.leagueTag);
            final League? liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
            final bool amateur = f.wins + f.losses + f.draws == 0;
            return OctaCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              color: elegido ? skin.primary : null,
              border: elegido ? skin.primary : null,
              onTap: () {
                Haptics.seleccion();
                setState(() => _elegido = f);
              },
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Tx(f.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 14.5, color: elegido ? skin.onPrimary : AppColors.text, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Tx(
                        '${nombrePeso(f.weightClass)}  ·  ${amateur ? 'Amateur' : (liga?.name ?? 'Sin liga')}'
                        '${amateur ? '' : '  ·  ${f.wins}-${f.losses}${f.draws > 0 ? '-${f.draws}' : ''}'}  ·  ${f.age} años',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.body(size: 11.5, color: elegido ? skin.onPrimary.withValues(alpha: 0.85) : AppColors.muted)),
                  ]),
                ),
                const SizedBox(width: 10),
                Column(children: [
                  Tx('${f.mediaGeneral}', style: AppTheme.stat(size: 22, color: elegido ? skin.onPrimary : AppColors.gold)),
                  Tx('MEDIA', style: AppTheme.label(size: 8.5, color: elegido ? skin.onPrimary : AppColors.muted)),
                ]),
              ]),
            );
          }),
        if (_elegido != null) ...[
          const SizedBox(height: 6),
          Tx(
              _elegido!.wins + _elegido!.losses + _elegido!.draws == 0
                  ? '${_elegido!.name} aún es amateur: empezarás como cualquier carrera nueva, en el Mundial Amateur.'
                  : 'Empiezas con su récord, su liga y su puesto, y un contrato de tres peleas.',
              style: AppTheme.body(size: 12.5, color: AppColors.silver)),
        ],
      ],
    );
  }

  // ── PÁGINA 0: Dificultad ───────────────────────────────────────────────
  Widget _buildPageDificultad({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('¿Cuánta ayuda quieres?', 'Cuánto decides tú y cuánto te cuentan. Se puede cambiar en Ajustes.'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (nombre, _, config) in _ayudas)
            ChipCinta(nombre, key: Key('ayuda_$nombre'), elegida: tituloDelRealismo(_opciones.realismo) == nombre, onTap: () => _ponerRealismo(config())),
        ]),
        for (final (nombre, detalle, _) in _ayudas)
          if (tituloDelRealismo(_opciones.realismo) == nombre)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Tx(detalle, style: AppTheme.body(size: 13.5, color: AppColors.text)),
            ),
        const SizedBox(height: 22),
        _titular(t('difficulty'), t('diffDesc')),
        _opcion(
          icono: Icons.sentiment_satisfied_alt,
          titulo: 'Fácil',
          detalle: '+6 a todas tus habilidades. Entrenas al 100 %.',
          elegida: _difficulty == 'facil',
          alElegir: () => setState(() => _difficulty = 'facil'),
        ),
        _opcion(
          icono: Icons.sports_mma,
          titulo: 'Normal',
          detalle: '+3 a todas tus habilidades. Entrenas al 85 %.',
          elegida: _difficulty == 'normal',
          alElegir: () => setState(() => _difficulty = 'normal'),
        ),
        _opcion(
          icono: Icons.whatshot,
          titulo: 'Difícil',
          detalle: 'Sin ventajas. Entrenas al 60 %.',
          elegida: _difficulty == 'dificil',
          alElegir: () => setState(() => _difficulty = 'dificil'),
        ),
        _ventajaDeSalida(),
        _opcionesAvanzadas(),
      ],
    );
  }

  /// Las opciones avanzadas: plegadas, para quien quiera afinar la partida.
  Widget _opcionesAvanzadas() {
    final o = _opciones;
    Widget interruptor(String titulo, String detalle, bool valor, ValueChanged<bool> alCambiar, Key key) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Tx(titulo, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600)),
                Tx(detalle, style: AppTheme.body(size: 12, color: AppColors.muted)),
              ]),
            ),
            Interruptor(key: key, value: valor, onChanged: (v) => setState(() => alCambiar(v))),
          ]),
        );
    Widget grados(String clave, String titulo, String detalle, Grado valor, ValueChanged<Grado> alCambiar) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Tx(titulo, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w600)),
            Tx(detalle, style: AppTheme.body(size: 12, color: AppColors.muted)),
            const SizedBox(height: 6),
            Row(children: [
              for (final g in Grado.values) ...[
                if (g != Grado.bajo) const SizedBox(width: 6),
                Expanded(
                  child: OctaCard(
                    key: Key('opcion-$clave-${g.name}'),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    color: valor == g ? AppTheme.skin.primary : null,
                    border: valor == g ? AppTheme.skin.primary : null,
                    onTap: () {
                      Haptics.seleccion();
                      setState(() => alCambiar(g));
                    },
                    child: Center(
                      child: Tx(nombreDelGrado(clave, g),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTheme.body(
                              size: 12.5,
                              color: valor == g ? AppTheme.skin.onPrimary : AppColors.silver,
                              weight: FontWeight.w600)),
                    ),
                  ),
                ),
              ],
            ]),
          ]),
        );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      FilaLinea(
        key: const Key('abrirRealismo'),
        titulo: 'Realismo',
        detalle: tituloDelRealismo(o.realismo),
        icono: Icons.theaters_outlined,
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => RealismoScreen(config: o.realismo))).then((_) {
          if (mounted) setState(() {});
        }),
      ),
      // Al abrirlas, a la vista.
      AlAparecer(cuando: _verAvanzadas, child: OctaCard(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Pressable(
            key: const Key('verAvanzadas'),
            onTap: () => setState(() => _verAvanzadas = !_verAvanzadas),
            child: Row(children: [
              const Icon(Icons.tune, color: AppColors.muted, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Tx('Opciones avanzadas',
                    style: AppTheme.body(size: 14.5, color: AppColors.text, weight: FontWeight.w700)),
              ),
              if (!o.porDefecto)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: TagChip('Personalizada', color: AppTheme.skin.ink),
                ),
              Icon(_verAvanzadas ? Icons.expand_less : Icons.expand_more, color: AppColors.muted),
            ]),
          ),
          if (_verAvanzadas) ...[
            const SizedBox(height: 12),
            interruptor('Mercado de promotoras vivo',
                'Las ligas quiebran, se fusionan, las compran fondos y se roban a los mejores.',
                o.mercadoVivo, (v) => o.mercadoVivo = v, const Key('opcionMercado')),
            interruptor('Escándalos', 'Polémicas fuera de la competición.', o.tentaciones,
                (v) => o.tentaciones = v, const Key('opcionTentaciones')),
            interruptor('Carrera larga', 'El cuerpo envejece tres años más tarde: más tiempo arriba.', o.carreraLarga,
                (v) => o.carreraLarga = v, const Key('opcionCarreraLarga')),
            grados('lesiones', 'Lesiones', 'Al entrenar y en la jaula.', o.lesiones, (g) => o.lesiones = g),
            grados('eventos', 'Eventos con decisión', 'Cuántas veces la vida te pide elegir.', o.eventos,
                (g) => o.eventos = g),
            grados('economia', 'Economía', 'Lo que pagan las bolsas de todas las ligas.', o.economia,
                (g) => o.economia = g),
          ],
        ]),
      )),
      ]),
    );
  }

  /// En la universidad se está cuatro años; en lo demás, se puede empezar tarde.
  static int _edadMaximaEn(Deporte d) => d == Deporte.universitaria ? 20 : 30;

  // ── PÁGINA 1: Identidad ─────────────────────────────────────────────────
  Widget _buildPageIdentidad({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('Tu peleador', 'Así te anunciarán en los carteles.'),
        _label(t('name')),
        _campo(_nameCtrl, 'Ej: Carlos Ruiz', foco: _focoNombre),
        const SizedBox(height: 16),
        _label(t('nickname')),
        _campo(_nicknameCtrl, 'Ej: El Destructor'),
        const SizedBox(height: 16),
        _label('Usuario en redes'),
        _campoDeUsuario(),
        const SizedBox(height: 16),
        if (_deporte case final d?) ...[
          FilaLinea(
            key: const Key('deporteDeSalida'),
            titulo: disciplina(d).nombre,
            detalle: 'Tu deporte. Toca para cambiarlo.',
            icono: iconoDeDeporte(d),
            onTap: () => setState(() {
              _pasoDeporte = 0;
              _cambiandoDeporte = true;
            }),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Tx(disciplina(d).reglas, style: AppTheme.body(size: 12.5, color: AppColors.silver)),
          ),
          const SizedBox(height: 16),
        ],
        _label('Edad de debut'),
        _edad(_age, _deporte == null ? 18 : edadMinimaEn(_deporte!), _deporte == null ? 30 : _edadMaximaEn(_deporte!), (v) => _age = v),
        const SizedBox(height: 16),
        _desplegable(t('weightClass'), Icons.monitor_weight, _weightClass,
            {for (final wc in weightClasses) wc: nombrePeso(wc)}, (v) => setState(() => _weightClass = v)),
        const SizedBox(height: 16),
        _label('Estatura'),
        _estatura(),
        const SizedBox(height: 10),
        _desplegable('Nacionalidad', Icons.flag, _nationality,
            {for (final n in _nationalities) n: n}, (v) => setState(() => _nationality = v)),
      ],
    );
  }

  // ── PÁGINA 2: Tu aspecto ────────────────────────────────────────────────
  // El jugador (diciembre de 2026): "que al crear el personaje deje
  // personalizar el tuyo, aunque sea mínimo, pelo, piel y poco más, pero que
  // quede bien, nada de cutre". Es el mismo luchador que sale en los vídeos de
  // la pelea.
  Widget _buildPageAspecto({Key? key}) {
    final skin = AppTheme.skin;
    final AspectoElegido a = _aspecto;
    void poner(AspectoElegido n) => setState(() => _aspecto = n);
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('Tu aspecto', 'Así se te verá en la jaula, en los vídeos de tus peleas.'),
        // El escenario: el foco desde arriba, la lona y tú en guardia.
        Container(
          key: const Key('vistaDelAspecto'),
          height: 250,
          decoration: ShapeDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(skin.primary.withValues(alpha: 0.16), const Color(0xFF15121A)),
                const Color(0xFF0E0C11),
              ],
            ),
            shape: CorteBorder(cut: AppCut.hero, side: BorderSide(color: AppColors.gold.withValues(alpha: 0.35))),
          ),
          child: Stack(children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -1.1),
                    radius: 1.05,
                    colors: [AppColors.gold.withValues(alpha: 0.20), Colors.transparent],
                  ),
                ),
              ),
            ),
            // La lona.
            Positioned(
              left: 30,
              right: 30,
              bottom: 12,
              height: 26,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 0.9,
                    colors: [Colors.white.withValues(alpha: 0.09), Colors.transparent],
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(0, 0.85),
              child: FiguraDeLuchador(aspecto: a, esquina: skin.primary, alto: 236),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: ChipCinta(
                'Al azar',
                key: const Key('aspectoAlAzar'),
                elegida: false,
                icono: Icons.shuffle,
                onTap: () => poner(AspectoElegido.alAzar(DateTime.now().microsecondsSinceEpoch)),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 18),
        _label('Piel'),
        _muestras(kColoresDePiel, a.piel, (i) => poner(_aspecto.con(piel: i)), 'piel'),
        const SizedBox(height: 16),
        _label('Color de pelo'),
        _muestras(kColoresDePelo, a.pelo, (i) => poner(_aspecto.con(pelo: i)), 'pelo', nombres: kNombresDePelo),
        const SizedBox(height: 16),
        _label('Peinado'),
        _chipsDeAspecto(kNombresDePeinado, a.peinado, (i) => poner(_aspecto.con(peinado: i))),
        const SizedBox(height: 16),
        _label('Barba'),
        _chipsDeAspecto(kNombresDeBarba, a.barba, (i) => poner(_aspecto.con(barba: i))),
        const SizedBox(height: 16),
        _label('Tatuajes'),
        _chipsDeAspecto(kNombresDeTatuajes, a.tatuajes, (i) => poner(_aspecto.con(tatuajes: i))),
      ],
    );
  }

  /// Una fila de muestras de color (piel o pelo), la elegida marcada en oro.
  Widget _muestras(List<Color> colores, int elegida, ValueChanged<int> alElegir, String clave,
      {List<String>? nombres}) {
    return Row(children: [
      for (int i = 0; i < colores.length; i++) ...[
        if (i > 0) const SizedBox(width: 6),
        Expanded(child: Semantics(
          button: true,
          selected: i == elegida,
          label: nombres == null ? null : traducir(nombres[i]),
          child: Pressable(
            key: Key('$clave-$i'),
            sonido: Sfx.select,
            onTap: () => alElegir(i),
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.quick),
              height: 40,
              decoration: ShapeDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(colores[i], Colors.white, 0.14)!, Color.lerp(colores[i], Colors.black, 0.22)!],
                ),
                shape: CintaBorder(
                  caida: 8,
                  side: BorderSide(
                      color: i == elegida ? AppColors.gold : AppColors.border, width: i == elegida ? 2.5 : 1),
                ),
              ),
              child: i == elegida
                  ? Icon(Icons.check, size: 18,
                      color: colores[i].computeLuminance() > 0.35 ? const Color(0xFF1A1414) : Colors.white)
                  : null,
            ),
          ),
        )),
      ],
    ]);
  }

  /// Elegir uno de pocos (peinado, barba, tatuajes) a la vista.
  Widget _chipsDeAspecto(List<String> nombres, int elegida, ValueChanged<int> alElegir) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (int i = 0; i < nombres.length; i++)
            ChipCinta(nombres[i], elegida: i == elegida, onTap: () => alElegir(i)),
        ],
      );

  // ── PÁGINA 3: Estilo de pelea ───────────────────────────────────────────
  Widget _buildPageEstilo({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular(t('fightStyle'), t('styleDesc')),
        for (final e in _styleNames.entries)
          _opcion(
            icono: _styleIcons[e.key]!,
            titulo: e.value,
            detalle: _styleDesc[e.key]!,
            nota: _resumenEstilo(e.key),
            elegida: _fightingStyle == e.key,
            alElegir: () => setState(() => _fightingStyle = e.key),
          ),
      ],
    );
  }

  // ── PÁGINA 4: Distribución de stats ────────────────────────────────────
  Widget _buildPageStats({Key? key}) {
    final finalS = _getFinalStats();
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular(
          'Reparte tus puntos',
          _statPoints > 0
              ? 'Te quedan $_statPoints. Cada habilidad admite hasta $_topePuntos sin contar ventajas.'
              : 'Ya has repartido todos.',
        ),
        if (_statPoints > 0) ...[
          GhostButton(key: const Key('repartirSolo'), label: 'Repartirlos por mí', onPressed: () => setState(_repartirSolo)),
          const SizedBox(height: 10),
        ],
        OctaCard(
          padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
          child: Column(children: [
            for (final e in _statNames.entries) _filaPunto(e.key, e.value, finalS[e.key]!),
          ]),
        ),
      ],
    );
  }

  Widget _filaPunto(String clave, String nombre, int total) {
    final bool puedeSumar = _statPoints > 0 && _stats[clave]! < _topePuntos;
    final bool puedeRestar = _stats[clave]! > _sueloPuntos;
    return Row(children: [
      SizedBox(
        width: 112,
        child: Tx(nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 13, color: AppColors.silver)),
      ),
      Expanded(child: GlowBar(value: total / 100, color: tierColor(total), height: 6)),
      const SizedBox(width: 4),
      _botonPaso(Icons.remove, puedeRestar ? () => _removePoint(clave) : null),
      SizedBox(
        width: 30,
        child: Tx('$total', textAlign: TextAlign.center, style: AppTheme.stat(size: 18, color: tierColor(total))),
      ),
      _botonPaso(Icons.add, puedeSumar ? () => _addPoint(clave) : null),
    ]);
  }

  Widget _label(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Tx(texto.toUpperCase(), style: AppTheme.label(size: 10)),
      );

  Widget _campo(TextEditingController ctrl, String pista, {FocusNode? foco}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const ShapeDecoration(
        color: AppColors.surface,
        shape: CorteBorder(cut: AppCut.button, side: BorderSide(color: AppColors.border)),
      ),
      child: TextField(
        controller: ctrl,
        focusNode: foco,
        textCapitalization: TextCapitalization.words,
        style: AppTheme.body(size: 15, color: AppColors.text),
        decoration: InputDecoration(
          hintText: traducir(pista),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  /// Tu @ en las redes: lo que escribas, o el que sale de tu nombre.
  Widget _campoDeUsuario() {
    return Container(
      key: const Key('usuarioDeRedes'),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const ShapeDecoration(
        color: AppColors.surface,
        shape: CorteBorder(cut: AppCut.button, side: BorderSide(color: AppColors.border)),
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        // La pista sigue al nombre: si no escribes nada, ese será tu @.
        valueListenable: _nameCtrl,
        builder: (_, nombre, _) {
          final String deTuNombre = Manager.normalizarUsuario(nombre.text);
          return TextField(
            controller: _usuarioCtrl,
            autocorrect: false,
            enableSuggestions: false,
            keyboardType: TextInputType.visiblePassword,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_.]')),
              LengthLimitingTextInputFormatter(20),
            ],
            style: AppTheme.body(size: 15, color: AppColors.text),
            decoration: InputDecoration(
              prefixText: '@',
              prefixStyle: AppTheme.body(size: 15, color: AppColors.muted),
              hintText: deTuNombre.isEmpty ? traducir('tu_usuario') : deTuNombre,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          );
        },
      ),
    );
  }

  Widget _botonPaso(IconData icono, VoidCallback? alTocar, {double lado = 34}) =>
      BotonDePaso(icono: icono, alPulsar: alTocar, ayuda: icono == Icons.add ? 'Más' : 'Menos', lado: lado);

  /// La edad, con el contador de la casa entre [min] y [max].
  Widget _edad(int edad, int min, int max, ValueChanged<int> poner) => Contador(
        ancho: true,
        valor: '$edad ${traducir('años')}',
        tamano: 24,
        alMenos: edad > min ? () => setState(() => poner(edad - 1)) : null,
        alMas: edad < max ? () => setState(() => poner(edad + 1)) : null,
      );

  /// Lo que mide: la media de su peso, arriba o abajo. Se ve lo normal de la
  /// categoría y lo que cambia con la báscula.
  Widget _estatura() {
    final int media = estaturaMediaDe(_weightClass);
    final int cm = media + _difEstatura;
    final int d = _difEstatura;
    final String efecto = d > kRangoDeEstatura
        ? 'Alto para tu peso: más alcance y más fuerza, pero llevas más músculo encima y te cuesta más dar el peso: '
            'cortes más duros y más riesgo de fallar la báscula. Como necesitas más semanas para bajar, las promotoras '
            'te ofrecen las peleas con más tiempo de campamento, así que peleas algo menos al año.'
        : d < -kRangoDeEstatura
            ? 'Bajo para tu peso: das el peso sin sufrir y con campamentos cortos, pero casi todos te sacarán alcance '
                'y te costará más llegar a ellos.'
            : 'Lo normal en tu peso: das el peso sin pelearte con la báscula.';
    final bool fuera = d.abs() > kRangoDeEstatura;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Contador(
        ancho: true,
        valor: '$cm cm',
        tamano: 24,
        claveMenos: const Key('estatura-menos'),
        claveMas: const Key('estatura-mas'),
        alMenos: d > -kEstaturaExtrema ? () => setState(() => _difEstatura--) : null,
        alMas: d < kEstaturaExtrema ? () => setState(() => _difEstatura++) : null,
      ),
      const SizedBox(height: 6),
      Tx('Lo normal en tu peso: de ${media - kRangoDeEstatura} a ${media + kRangoDeEstatura} cm.',
          style: AppTheme.body(size: 12.5, color: AppColors.muted)),
      const SizedBox(height: 2),
      Tx(efecto, style: AppTheme.body(size: 12.5, color: fuera ? AppColors.warning : AppColors.success)),
    ]);
  }

  /// Elegir de una lista (peso, nacionalidad): el selector de la casa, que abre
  /// la hoja con todas las opciones.
  Widget _desplegable(String etiqueta, IconData icono, String valor, Map<String, String> opciones,
          ValueChanged<String> alCambiar) =>
      SelectorDeOpcion<String>(
        key: Key('selector-$etiqueta'),
        etiqueta: etiqueta,
        icono: icono,
        valor: valor,
        opciones: opciones.keys.toList(),
        titulo: (k) => opciones[k] ?? k,
        alElegir: alCambiar,
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE PELEA — Versión Cinematográfica
// ═══════════════════════════════════════════════════════════════════════════
class FightScreen extends StatefulWidget {
  final Fighter playerFighter;
  final Fighter opponentFighter;
  /// La esquina que el jugador tiene contratada y el árbitro sorteado para
  /// esta pelea. Los dos existían en el manager y no llegaban al motor: el
  /// jugador podía pagar 12.000 por la mejor esquina del mundo y no cambiaba
  /// nada, y el estilo del árbitro —que decide si para pronto o deja seguir—
  /// no se aplicaba nunca.
  final Cornerman? cornerman;
  final Referee? referee;

  /// Cómo se anuncia la pelea en el cartel de presentación.
  final String cartel;

  /// Tres, o cinco en los títulos y los combates estelares.
  final int asaltos;

  /// Lo que pesa cada uno en la jaula, ya rehidratado, si hubo pesaje.
  final ({double tu, double rival})? pesos;

  /// Suena la campana: desde aquí la pelea ya no se puede repetir.
  final VoidCallback? alSonarCampana;

  /// La pelea ha terminado, aunque el jugador aún no haya salido del telón.
  final ValueChanged<FightEngine>? alTerminar;

  /// La ciudad, para la presentación. null en el K.O.T.S. y el amateur.
  final String? lugar;

  /// Quién tiene al público: 1, tú; -1, tu rival (lib/sede.dart).
  final int localia;

  /// El escenario, según quién organiza (lib/recintos.dart).
  final Recinto recinto;

  /// Forma que pierde cada uno por llegar sin campamento entero.
  final double castigoFormaA;
  final double castigoFormaB;

  /// Las reglas de la promotora (lib/reglas.dart).
  final ReglasDePromotora reglas;

  /// Lo que el pupilo hace caso a la esquina (lib/entrenador.dart): 1 si
  /// peleas tú; menos si entrenas a alguien y no se fía del todo.
  final double obediencia;

  /// El nombre del entrenador, para contarlo cuando no hace caso.
  final String? entrenador;

  /// El entrenador del rival (lib/entrenadores_rivales.dart), para su rincón.
  final String? entrenadorRival;

  const FightScreen({
    super.key,
    required this.playerFighter,
    required this.opponentFighter,
    this.cornerman,
    this.referee,
    this.cartel = 'Esta noche',
    this.asaltos = 3,
    this.pesos,
    this.alSonarCampana,
    this.alTerminar,
    this.lugar,
    this.recinto = Recinto.deSiempre,
    this.localia = 0,
    this.castigoFormaA = 0,
    this.castigoFormaB = 0,
    this.reglas = const ReglasDePromotora(),
    this.obediencia = 1.0,
    this.entrenador,
    this.entrenadorRival,
    this.nerviosA = 0,
    this.nerviosB = 0,
    this.factorLesiones = 1.0,
    this.intensidad = 0,
    this.boxeo = false,
    this.minutosPorAsalto,
    this.guantes,
    this.sinJueces = false,
    this.sinEmpate = false,
    this.kick = false,
    this.momentosEnVideo = false,
    this.deporte,
    this.vigilaA = 0,
    this.salida,
    this.plan,
    this.trabajoDelPlan = 0,
    this.porTitulo = false,
    this.conSalida = true,
    this.estilo,
    this.pais = 'España',
  });

  /// Si es por un cinturón, y si se ve la salida a la jaula al sonar la
  /// campana (en una noche de muchas peleas, no).
  final bool porTitulo;
  final bool conSalida;

  /// Tu salida, tu celebración y tu camiseta (lib/imagen.dart), y tu país.
  final TuEstilo? estilo;
  final String pais;

  /// Con lo que sales del vestuario (lib/vestuario.dart); null, se decide aquí.
  final SalidaDelVestuario? salida;

  /// El plan del campamento y con cuánto trabajo detrás llegas (0 a 1).
  final PlanDePelea? plan;
  final double trabajoDelPlan;

  /// Cuánto más te mira las faltas este árbitro (lib/arbitros.dart).
  final double vigilaA;

  /// Qué deporte se pelea esta noche, si no es MMA: de él salen las frases, las
  /// faltas y el ring de los vídeos.
  final Deporte? deporte;

  /// Los momentos grandes (una caída, una llave, un intercambio fuerte, el
  /// final) se ven primero en el resumen animado y después se cuentan. El
  /// jugador: "que en los momentos clave salte el vídeo, y mientras lo ves no
  /// sabes qué va a pasar; y luego el diálogo". En el juego va encendido; en los
  /// tests de la pantalla, apagado.
  final bool momentosEnVideo;

  /// Para todas las peleas a la vez: los tests que juegan una carrera entera lo
  /// apagan (test/flutter_test_config.dart), y el de los momentos lo enciende.
  static bool videosDeMomentos = true;

  /// «Avanzar» deja correr la pelea hasta el descanso. Los tests que la juegan
  /// minuto a minuto lo apagan (test/flutter_test_config.dart).
  static bool correSola = true;

  /// La velocidad elegida (x1 o x2): se queda para la siguiente pelea.
  static int velocidadElegida = 1;

  /// Las líneas de cada minuto salen una a una, como van pasando, y el minuto
  /// siguiente no empieza hasta que se ha contado entero (el jugador, diciembre
  /// de 2026: "evento a evento, y cuando salgan todos, el minuto 2"). Los tests
  /// que juegan peleas enteras lo apagan (test/flutter_test_config.dart).
  static bool sucesoASuceso = true;

  /// Una noche de boxeo: el mismo combate con reglas de boxeo (ver
  /// `FightEngine.boxeo`). Sin plan de derribo.
  final bool boxeo;

  /// Lo que dura un asalto y lo que protegen los guantes, si el deporte tiene
  /// los suyos (lib/disciplinas.dart).
  final int? minutosPorAsalto;
  final double? guantes;

  /// El lethwei de siempre: si nadie cae, empate.
  final bool sinJueces;

  /// Sin empates: si las tarjetas empatan, decide el desempate (La Casa de la UFA).
  final bool sinEmpate;

  /// Con [boxeo], una noche de kickboxing: con patadas (`FightEngine.kick`).
  final bool kick;

  /// Lo que se odian los dos (lib/nemesis.dart), de 0 a 1.
  final double intensidad;

  /// Opciones de la partida: lo que se multiplican las lesiones en la jaula.
  final double factorLesiones;

  /// Los nervios de la gran noche de cada uno (lib/escenario.dart).
  final double nerviosA;
  final double nerviosB;
  @override
  State<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends State<FightScreen>
    with TickerProviderStateMixin {
  /// La campana solo suena una vez, aunque se toque dos veces.
  bool _saliendoALaJaula = false;
  late FightEngine engine;

  /// El dado de si el pupilo hace caso: aparte del de la pelea.
  final Random _rngEsquina = nuevoAzar();

  /// Cuenta cada minuto en varias líneas (lib/narrador_minuto.dart). Con su
  /// propio azar: el motor no se entera.
  final NarradorDelMinuto _narrador = NarradorDelMinuto();

  /// Para la clave de cada bloque de la narración: un minuto nuevo se monta
  /// nuevo (y entra con su animación) aunque caiga en el mismo sitio.
  int _bloques = 0;
  List<Map<String, dynamic>> playByPlay = [];
  Tactic playerTactic  = Tactic.balanced;
  Tactic opponentTactic = Tactic.balanced;
  int _lastKnownRound = 1;

  /// Lo que llevabas al empezar el asalto y los minutos con cada orden, para
  /// contarte al acabar qué ha salido (lib/balance_de_ordenes.dart).
  CuentasDeLaOrden _alEmpezarElAsalto = const CuentasDeLaOrden();
  final Map<Tactic, int> _ordenesDelAsalto = {};

  /// El parte del último asalto, para el descanso: con la pelea en 2D no hay
  /// relato en el que leerlo.
  List<String> _parte = const [];

  /// El descanso entre asaltos: hay que decir algo en la esquina
  /// (lib/esquina.dart). Si no se elige, se hace lo que sugiere la esquina.
  bool _consejoPendiente = false;
  bool _decidiendoSuLesion = false;

  /// Lo que acaba de decir la esquina rival, para no repetirlo.
  String? _fraseRival;

  /// El cutman de élite (anuncio) ya pasó por tu taburete esta pelea.
  bool _cutmanUsado = false;

  bool get _cutmanDisponible =>
      !_cutmanUsado &&
      _consejoPendiente &&
      engine.asaltos.isNotEmpty &&
      !engine.isFinished &&
      engine.cutmanTieneTrabajo(widget.playerFighter);

  void _pararAuto() {
    if (_autoModo == 0) return;
    setState(() => _autoModo = 0);
    _programarAuto();
  }

  void _llamarAlCutman() {
    if (_cutmanUsado || engine.isFinished) return;
    final bool sangraba = engine.isBleedingA;
    engine.cutmanDeElite(widget.playerFighter);
    sfx(Sfx.success);
    Haptics.exito();
    setState(() {
      _cutmanUsado = true;
      playByPlay.insert(0, {
        'text': sangraba
            ? 'El cutman de élite cierra el corte en el taburete y te da aire: '
                '+${FightEngine.kAireDelCutman} aguante, +${FightEngine.kCuraDelCutman} salud de la cabeza.'
            : 'El cutman de élite te baja la hinchazón y te da aire: '
                '+${FightEngine.kAireDelCutman} aguante, +${FightEngine.kCuraDelCutman} salud de la cabeza.',
        'isRound': false,
        'color': AppColors.success,
        'icon': Icons.healing,
        'isHighlight': false,
      });
    });
  }

  /// Antes de la campana, el vestuario: la última charla vale para el primer
  /// asalto. La esquina rival también habla.
  void _alVestuario() {
    if (engine.isFinished || engine.currentRound != 1 || engine.asaltos.isNotEmpty) return;
    final ConsejoDeEsquina suyo = consejoRecomendado(
        asaltosAFavor: 0, aguante: widget.opponentFighter.currentStamina, quedan: engine.maxRounds);
    engine.aplicarConsejo(
        widget.opponentFighter, suyo, calidadDeEsquinaPorRango(widget.opponentFighter.rank), ladoA: false);
    _fraseRival = fraseDelConsejo(suyo, _rngEsquina, deporte: _deporte);
    _consejoPendiente = true;
  }

  /// Lo mismo, para lo que se dice; null si aún no ha habido asalto (o nadie
  /// puntúa: en lethwei no se va por delante).
  int? get _aFavor => engine.asaltos.isEmpty || engine.sinJueces ? null : _asaltosAFavor;

  /// Asaltos tuyos menos suyos, según lo que lee tu esquina.
  int get _asaltosAFavor {
    int s = 0;
    for (final ResumenAsalto r in engine.asaltos) {
      final double v = Juez.neutral.ventaja(r);
      if (v.abs() < 30) continue;
      s += v > 0 ? 1 : -1;
    }
    return s;
  }

  int get _asaltosQuedan => engine.maxRounds - engine.currentRound + 1;

  /// Lo que haría tu esquina.
  ConsejoDeEsquina get _consejoSugerido => consejoRecomendado(
      asaltosAFavor: _asaltosAFavor, aguante: widget.playerFighter.currentStamina, quedan: _asaltosQuedan);

  /// Lo que dices (o te dicen) en el taburete. Si entrenas a alguien, puede
  /// no hacerte caso.
  void _darConsejo(ConsejoDeEsquina c) {
    if (!_consejoPendiente || engine.isFinished) return;
    final double calidad =
        calidadDeEsquina(widget.cornerman?.healBonus ?? 0, widget.cornerman?.staminaBonus ?? 0);
    final bool haceCaso = widget.obediencia >= 1 || _rngEsquina.nextDouble() <= widget.obediencia;
    if (haceCaso) engine.aplicarConsejo(widget.playerFighter, c, calidad, ladoA: true);
    final String quien = widget.entrenador ?? 'Tu esquina';
    setState(() {
      _consejoPendiente = false;
      playByPlay.insert(0, {
        'text': '${traducir(quien)}: «${traducir(fraseDelConsejo(c, _rngEsquina, distintaDe: _fraseRival, deporte: _deporte, aFavor: _aFavor))}»'
            '${haceCaso ? '' : '\n${widget.playerFighter.name} asiente, pero no escucha.'}',
        'isRound': false,
        'color': haceCaso ? AppTheme.skin.ink : AppColors.warning,
        'icon': Icons.support_agent,
        'isHighlight': false,
      });
    });
  }

  /// El minuto que está saliendo línea a línea ([FightScreen.sucesoASuceso]):
  /// su bloque, cuántas líneas se ven ya, el reloj que saca la siguiente y lo
  /// que lo cuenta entero de golpe (tocar «Avanzar» mientras sale).
  int? _goteandoId;
  int _lineasVistas = 0;

  /// El marcador de antes del minuto que está saliendo (ver [_Marcador]).
  _Marcador? _marcadorAntes;

  /// La pelea entera en 2D (Ajustes), sin relato ni vídeos aparte: el tramo
  /// que se está dibujando y lo que lo cuenta al acabar de verse.
  late final bool _en2D = AppPrefs.peleaEn2D;
  final GlobalKey _dibujo2D = GlobalKey();
  Tramo _tramo = const Tramo(0, []);

  /// Lo que se ha visto conectar del minuto que se está dibujando: el marcador
  /// sube con cada golpe.
  final ValueNotifier<List<Suma>> _vivo = ValueNotifier(const [Suma(), Suma()]);

  /// Lo que se está viendo ahora mismo en el 2D, contado en corto, y cuándo
  /// (en el reloj del minuto) deja de mandar sobre los golpes sueltos.
  final ValueNotifier<String> _seVe = ValueNotifier('');
  int _rotuloHasta = 0;
  VoidCallback? _porContar2D;

  /// Lo que enseña el marcador ahora. Se toma una vez en cada `build`.
  /// También mientras se prepara y se ve el vídeo: si no, el marcador decía
  /// «COMBATE TERMINADO» antes de que se abriera.
  _Marcador _marcadorAhora() => (_goteandoId != null || _viendoMomento || _porContar2D != null) && _marcadorAntes != null
      ? _marcadorAntes!
      : _Marcador.de(engine, widget.playerFighter, widget.opponentFighter);
  late _Marcador _mk;
  Timer? _goteo;
  VoidCallback? _rematarGoteo;

  /// Lo que tarda en salir cada línea del minuto: en automático rápido, menos.
  Duration get _pasoDelGoteo => Duration(milliseconds: _velocidad == 2 ? 280 : 850);

  /// 0 parada, 1 corriendo, 2 corriendo al doble.
  int _autoModo = 0;
  int get _velocidad => FightScreen.velocidadElegida;
  Timer? _autoTimer;
  static const List<int> _autoMs = [0, 650, 220];

  /// El cartel previo: hasta que no suena la campana no ha empezado nada.
  bool _presentacion = true;

  /// Temblor de pantalla en los golpes grandes.
  late final AnimationController _temblor;
  // El fogonazo: la pantalla se tiñe un instante del color de lo que pasa
  // (la caída, el corte, la llave, el final).
  late final AnimationController _fogonazo;
  Color _colorFogonazo = AppColors.danger;

  /// Rótulo de retransmisión de lo que acaba de pasar. Se va solo y nunca
  /// bloquea un toque.
  _Rotulo? _rotulo;

  /// Con el vídeo de un momento abierto, el automático espera.
  bool _viendoMomento = false;

  /// Los vídeos de cada asalto que no son caída ni final: cuántos lleva este
  /// asalto, en qué minuto salió el último y de qué era (no se repite seguido).
  int _asaltoDeLosVideos = 0;
  int _videosDelAsalto = 0;
  int _minutosJugados = 0;
  int _minutoDelUltimoVideo = -99;
  TipoDeMomento? _tipoDelUltimoVideo;
  Timer? _rotuloTimer;
  Timer? _gradaTimer;

  /// El telón del final: método y ganador.
  bool _telon = false;
  String _telonTexto = '';
  Color _telonColor = AppColors.danger;

  final _scrollCtrl = ScrollController();

  Color get _rivalColor => AppTheme.rival;
  Color get _tuColor => AppTheme.skin.ink;

  bool get _alguienEnPeligro =>
      widget.playerFighter.currentHeadHealth < 20 || widget.opponentFighter.currentHeadHealth < 20;

  // ── Colores por tipo de evento ───────────────────────────────────────────
  Color _eventColor(String text) {
    final t = text.toUpperCase();
    if (t.contains('KO!') || t.contains('NOCAUT') || t.contains('DESTRUCCION') || t.contains('FULMINADO')) {
      return AppColors.danger;
    }
    if (t.contains('FALTA:') || t.contains('DESCALIFICACIÓN')) return AppColors.warning;
    if (t.contains('TKO') || t.contains('MEDICO DETIENE') || t.contains('PARADA')) {
      return AppColors.warning;
    }
    if (t.contains('TAPEA') || t.contains('INCONSCIENTE') || t.contains('QUEDA SIN SENTIDO') || t.contains('SUMISION')) {
      return AppColors.violet;
    }
    if (t.contains('GOLPAZO') || t.contains('MANDA AL SUELO') || t.contains('CAE') || t.contains('KNOCKDOWN')) {
      return AppColors.gold;
    }
    if (t.contains('CORTE') || t.contains('SANGRA') || t.contains('SANGRE')) {
      return AppColors.danger;
    }
    if (t.contains('NUEVO CAMPEON') || t.contains('TITULO')) {
      return AppColors.gold;
    }
    return AppColors.silver;
  }

  IconData _eventIcon(String text) {
    final t = text.toUpperCase();
    if (t.contains('FALTA:') || t.contains('DESCALIFICACIÓN')) return Icons.gavel;
    if (t.contains('KO!') || t.contains('NOCAUT') || t.contains('FULMINADO')) return Icons.flash_on;
    if (t.contains('TKO') || t.contains('DESTRUCCION')) return Icons.report;
    if (t.contains('TAPEA') || t.contains('SUMISION') || t.contains('INCONSCIENTE')) return Icons.back_hand;
    if (t.contains('DERRIBO') || t.contains('DOUBLE LEG') || t.contains('SINGLE LEG') || t.contains('AZOTA')) return Icons.airline_seat_flat;
    if (t.contains('GOLPAZO') || t.contains('MANDA AL SUELO') || t.contains('KNOCKDOWN')) return Icons.star;
    if (t.contains('CONTRAGOLPE') || t.contains('COUNTER')) return Icons.swap_horiz;
    if (t.contains('MONTADA') || t.contains('ESPALDA') || t.contains('MOUNT')) return Icons.sports_mma;
    if (t.contains('CORTE') || t.contains('SANGRA') || t.contains('MEDICO')) return Icons.bloodtype;
    if (t.contains('CLINCH') || t.contains('RODILLAZO') || t.contains('CODO')) return Icons.sports_kabaddi;
    if (t.contains('ARBITRO') || t.contains('ÁRBITRO') || t.contains('REFERI')) return Icons.gavel;
    return Icons.mic;
  }

  @override
  void initState() {
    super.initState();
    ResumenAnimado.lugar = _lugar = LugarDelVideo.de(_deporte);
    ResumenAnimado.conBotas = _deporte == Deporte.boxeo || _deporte == Deporte.boxeoAmateur;
    // No se quita al salir: los vídeos del resultado son de la misma noche.
    ResumenAnimado.recinto = widget.recinto;
    ResumenAnimado.celebracion = widget.estilo?.celebracion ?? Celebracion.brazos;
    ResumenAnimado.miPais = widget.pais;
    peleaEnLaCalle = widget.recinto.tipo == TipoDeArena.calle;
    _temblor = AnimationController(vsync: this, duration: AppMotion.slow);
    _fogonazo = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));

    widget.playerFighter.resetFightStatus();
    widget.opponentFighter.resetFightStatus();
    // Con un plan de suelo y sin decir nada, se sale a derribar. Los demás
    // planes van enteros en equilibrio: salir a la distancia o a la presión de
    // salida restaba (tool/sim/ordenes_sim_test.dart).
    if (widget.plan case final PlanDePelea p when !widget.boxeo && tacticaDelPlan(p) == Tactic.takedownHeavy) {
      playerTactic = Tactic.takedownHeavy;
    }
    engine = FightEngine()
      ..maxRounds = widget.asaltos
      ..localia = widget.localia
      ..castigoFormaA = widget.castigoFormaA
      ..castigoFormaB = widget.castigoFormaB
      ..reglas = widget.reglas
      ..nerviosA = widget.nerviosA
      ..nerviosB = widget.nerviosB
      ..factorLesiones = widget.factorLesiones
      ..intensidad = widget.intensidad
      ..vigilaA = widget.vigilaA
      ..ponerPlan(widget.plan, deA: true, trabajo: widget.trabajoDelPlan)
      ..deporte = _deporte
      ..boxeo = widget.boxeo
      ..kick = widget.kick
      ..minutosPropios = widget.minutosPorAsalto
      ..guantesPropios = widget.guantes
      ..sinJueces = widget.sinJueces
      ..sinEmpate = widget.sinEmpate
      ..ponerSenales(widget.playerFighter, widget.opponentFighter);
    sfx(Sfx.crowd, volumen: 0.5);

    final String? lugar = widget.lugar;
    final String grada = lugar == null
        ? ''
        : widget.localia > 0
            ? '\n$lugar entera corea tu nombre.'
            : widget.localia < 0
                ? '\nEn $lugar el público es de ${widget.opponentFighter.name}: te reciben con pitos.'
                : '\nNoche de pelea en $lugar.';
    playByPlay.add({
      'text': '${widget.playerFighter.name.toUpperCase()}  vs  ${widget.opponentFighter.name.toUpperCase()}$grada\n'
          'El árbitro da la señal. ¡COMIENZA EL COMBATE!',
      'color': AppColors.gold,
      'icon': Icons.notifications_active,
      'isHighlight': true,
      'isRound': false,
    });
    playByPlay.insert(0, {
      'text': 'ASALTO 1',
      'isRound': true,
      'color': AppColors.gold,
      'icon': Icons.timer,
      'isHighlight': false,
    });
    // Lo quieto del vídeo (pabellón, lona y reja) y las texturas, preparados
    // ya, con el cartel en pantalla: sin esto, el primer momento en vídeo de
    // la pelea abría con un tirón de un cuarto de segundo (medido en el
    // emulador, diciembre de 2026).
    // En 2D, lo mismo con su escenario: se deja hecho con el cartel delante,
    // para que la campana no abra con un tirón.
    if (_en2D) {
      _calor = Timer(const Duration(milliseconds: 500), () {
        if (mounted) prepararEscenaDeTapiz(_deporte, _escenaEn2D(context), widget.recinto);
      });
    }
    if (!_en2D && !AppPrefs.soloTexto && widget.momentosEnVideo && FightScreen.videosDeMomentos) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ResumenAnimado.prepararElFondo(MediaQuery.sizeOf(context));
        _precalentarVideos(1);
      });
      // Con el cartel ya quieto, se calienta el vídeo debajo de él.
      _calor = Timer(const Duration(milliseconds: 1100), _calentar);
    }
  }

  /// El vídeo y el rótulo, pintados un momento debajo del cartel de
  /// presentación, donde no se ven (`ResumenAnimado.paraCalentar`): lo que
  /// se prepara la primera vez que se pintan se hace aquí, con el cartel
  /// quieto, y no en mitad de la pelea. Medido en diciembre de 2026: al
  /// volver del primer vídeo, de 210 a 45-85 ms; el rótulo de después, igual.
  bool _calentando = false;
  Timer? _calor;

  Future<void> _calentar() async {
    if (!mounted || !_presentacion || _en2D) return;
    await ResumenAnimado.tenerListo(ResumenAnimado.momentosDeCalor,
        vivo: AppMotion.of(context, AppMotion.slow) != Duration.zero);
    if (!mounted || !_presentacion) return;
    setState(() => _calentando = true);
    _calor = Timer(const Duration(milliseconds: 900), () {
      if (mounted && _calentando) setState(() => _calentando = false);
    });
  }

  /// El asalto cuyos vídeos ya se están preparando.
  int _asaltoPrecalentado = 0;

  /// El movimiento de cada vídeo que puede salir en [asalto], calculado ya en
  /// otro hilo, uno detrás de otro: así el vídeo se abre al momento en vez de
  /// esperar a calcularlo. En la web, que no tiene otro hilo, a trozos entre
  /// fotograma y fotograma (`ResumenAnimado.prepararElMovimiento`).
  Future<void> _precalentarVideos(int asalto) async {
    if (_asaltoPrecalentado >= asalto || !mounted || _en2D) return;
    _asaltoPrecalentado = asalto;
    final bool vivo = AppMotion.of(context, AppMotion.slow) != Duration.zero;
    for (final TipoDeMomento tipo in _textoDelVideo.keys) {
      if (!mounted || engine.isFinished) return;
      if (widget.boxeo && tipo != TipoDeMomento.caida && tipo != TipoDeMomento.paliza &&
          tipo != TipoDeMomento.intercambio && !(widget.kick && tipo == TipoDeMomento.patadas)) {
        continue;
      }
      await ResumenAnimado.tenerListo([_video(asalto, tipo, 1)], vivo: vivo, soloPunos: _soloPunos);
    }
  }

  /// Lo que dice cada vídeo de la pelea en directo. El texto es parte de la
  /// clave del movimiento ya calculado: el que se precalienta y el que sale
  /// tienen que decir lo mismo.
  static const Map<TipoDeMomento, String> _textoDelVideo = {
    TipoDeMomento.caida: 'Caída',
    TipoDeMomento.sumision: 'Sumisión',
    TipoDeMomento.paliza: 'Intercambio',
    TipoDeMomento.reversion: 'Reversión',
    TipoDeMomento.intercambio: 'Intercambio',
    TipoDeMomento.clinch: 'Clinch',
    TipoDeMomento.patadas: 'Patadas',
    TipoDeMomento.sprawl: 'Derribo defendido',
    TipoDeMomento.derribos: 'Derribo',
  };

  /// Dónde se ven los vídeos de esta pelea: la jaula o su ring.
  LugarDelVideo _lugar = LugarDelVideo.jaula;

  static MomentoClave _video(int asalto, TipoDeMomento tipo, int tono) =>
      MomentoClave(asalto, _textoDelVideo[tipo]!, tono, tipo: tipo);

  @override
  void dispose() {
    if (ResumenAnimado.lugar == _lugar) {
      ResumenAnimado.lugar = LugarDelVideo.jaula;
      ResumenAnimado.conBotas = false;
    }
    peleaEnLaCalle = false;
    _autoTimer?.cancel();
    _rotuloTimer?.cancel();
    _gradaTimer?.cancel();
    _goteo?.cancel();
    _calor?.cancel();
    _vivo.dispose();
    _seVe.dispose();
    _temblor.dispose();
    _fogonazo.dispose();
    _scrollCtrl.dispose();
    // Las imágenes de los luchadores en 3D, fuera al acabar la pelea.
    Sprites3d.soltar();
    super.dispose();
  }

  /// Por dónde va la pelea, para el tutorial guiado (lib/tutorial.dart).
  void _informarAlTutorial() {
    if (!Tutorial.instancia.activo) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Tutorial.instancia.informar(
        _presentacion
            ? 'cartel'
            : engine.isFinished
                ? 'acabada'
                : _consejoPendiente
                    ? (engine.asaltos.isEmpty ? 'vestuario' : 'descanso')
                    : 'asalto',
        minuto: engine.currentMinute > 1 || engine.asaltos.isNotEmpty,
      );
    });
  }

  void _temblar() {
    if (!MediaQuery.disableAnimationsOf(context)) _temblor.forward(from: 0);
  }

  void _encender(Color color) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _colorFogonazo = color;
    _fogonazo.forward(from: 0);
  }

  Widget _vistaFogonazo() => FogonazoDeRetransmision(animacion: _fogonazo, color: () => _colorFogonazo);

  void _ponerRotulo(IconData icono, String titulo, String? detalle, Color color) {
    _rotuloTimer?.cancel();
    _rotulo = _Rotulo(icono, titulo, detalle, color);
    _rotuloTimer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) setState(() => _rotulo = null);
    });
  }

  void _prepararTelon() {
    final String m = engine.winMethod;
    _telon = true;
    _rotulo = null;
    if (m == 'SUB') {
      _telonTexto = 'SUMISIÓN';
      _telonColor = AppColors.violet;
    } else if (m == 'DEC' || m == 'DRAW') {
      // El veredicto no se sabe hasta que se leen las tarjetas.
      _telonTexto = 'A LAS TARJETAS';
      _telonColor = AppColors.gold;
    } else if (m == 'DQ') {
      _telonTexto = 'DESCALIFICADO';
      _telonColor = AppColors.warning;
    } else if (m == 'NC') {
      _telonTexto = 'SIN RESULTADO';
      _telonColor = AppColors.silver;
    } else if (m.contains('Cortes') || engine.detalleFinal == 'TKO') {
      _telonTexto = 'TKO';
      _telonColor = AppColors.warning;
    } else {
      _telonTexto = 'KO';
      _telonColor = AppColors.danger;
    }
  }

  void _programarAuto() {
    _autoTimer?.cancel();
    _autoTimer = null;
    if (_autoModo == 0 || engine.isFinished) return;
    _autoTimer = Timer.periodic(Duration(milliseconds: _autoMs[_autoModo]), (_) {
      // Mientras sale el minuto, el automático espera a que acabe.
      if (!mounted || _viendoMomento || _rematarGoteo != null || _porContar2D != null) return;
      // Se para al acabar y en cada descanso: ahí decides qué hacer.
      if (engine.isFinished || _consejoPendiente) {
        _autoTimer?.cancel();
        setState(() => _autoModo = 0);
      } else {
        _nextMinute();
      }
    });
  }

  /// El botón: la pelea corre hasta el descanso, o se para.
  void _avanzar() {
    if (!FightScreen.correSola) {
      _nextMinute();
      return;
    }
    if (_autoModo != 0) {
      _pararAuto();
      return;
    }
    setState(() => _autoModo = _velocidad);
    _programarAuto();
    // Sin esperar al primer tic: se ve salir nada más tocar.
    if (!_viendoMomento && _rematarGoteo == null && _porContar2D == null) _nextMinute();
  }

  void _cambiarVelocidad() {
    setState(() {
      FightScreen.velocidadElegida = _velocidad == 1 ? 2 : 1;
      if (_autoModo != 0) _autoModo = _velocidad;
    });
    _programarAuto();
  }

  void _salir() {
    if (_presentacion) {
      Navigator.pop(context);
    } else if (engine.isFinished) {
      Navigator.pop(context, engine);
    } else {
      _pedirToalla();
    }
  }

  /// Una pelea empezada solo se abandona tirando la toalla: cuenta como derrota.
  Future<void> _pedirToalla() async {
    setState(() => _autoModo = 0);
    _programarAuto();
    final bool? tirar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx('¿TIRAR LA TOALLA?', style: AppTheme.display(size: 22)),
        content: Tx('Tu esquina para el combate. Cuenta como derrota por TKO en tu récord.',
            style: AppTheme.body(size: 14, height: 1.45)),
        actions: [
          BotonesDeDialogo(
            no: 'Seguir peleando',
            alNo: () => Navigator.of(ctx).pop(false),
            claveNo: const Key('seguirPeleando'),
            si: 'Tirar la toalla',
            peligro: true,
            alSi: () => Navigator.of(ctx).pop(true),
            claveSi: const Key('tirarLaToalla'),
          ),
        ],
      ),
    );
    if (tirar != true || !mounted) return;
    engine.tirarToalla(widget.opponentFighter);
    Navigator.pop(context, engine);
  }

  /// El árbitro para a que miren un corte feo: el tuyo lo decides tú (qué le
  /// dices al médico); el suyo se resuelve solo y se cuenta.
  bool get _hayParonMedico =>
      widget.momentosEnVideo &&
      widget.entrenador == null &&
      !Tutorial.instancia.activo &&
      (engine.pideMedico() || engine.pideMedico(tuyo: false));

  Future<void> _paronMedico() async {
    if (_decidiendoSuLesion) return;
    _decidiendoSuLesion = true;
    _pararAuto();
    final bool tuyo = engine.pideMedico();
    bool insisto = true;
    if (tuyo) {
      final bool feo = engine.gravedadDelCorte() >= 92;
      insisto = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (ctx) => AlertDialog(
              title: Tx('El árbitro para el combate', style: AppTheme.display(size: 22)),
              content: Tx(
                  feo
                      ? 'El médico te mira el corte y tuerce el gesto: tiene muy mala pinta. ¿Qué le dices?'
                      : 'El médico te mira el corte: sangra, pero parece controlable. ¿Qué le dices?',
                  style: AppTheme.body(size: 14, height: 1.45)),
              actions: [
                BotonesDeDialogo(
                  no: 'Que lo mire bien',
                  alNo: () => Navigator.of(ctx).pop(false),
                  claveNo: const Key('medicoMiraBien'),
                  si: 'Veo perfectamente',
                  alSi: () => Navigator.of(ctx).pop(true),
                  claveSi: const Key('medicoVeoBien'),
                ),
              ],
            ),
          ) ??
          true;
    }
    _decidiendoSuLesion = false;
    if (!mounted || engine.isFinished) return;
    final bool parado =
        engine.miraElMedico(widget.playerFighter, widget.opponentFighter, tuyo: tuyo, insisto: insisto);
    final String suyo = widget.opponentFighter.name;
    final String texto = tuyo
        ? (parado
            ? 'El médico niega con la cabeza: el árbitro para el combate.'
            : insisto
                ? 'Le dices que ves bien y te deja seguir. El corte sigue abierto.'
                : 'El médico lo limpia a fondo y da el visto bueno: sigues, y has respirado un rato.')
        : (parado
            ? 'El médico mira el corte de $suyo y no le deja seguir. Se acabó: ganas.'
            : 'El árbitro para para que miren el corte de $suyo. Le dejan seguir.');
    setState(() {
      playByPlay.insert(0, {
        'text': texto,
        'isRound': false,
        'color': AppColors.danger,
        'icon': Icons.healing,
        'isHighlight': parado,
      });
      if (parado) {
        _consejoPendiente = false;
        _prepararTelon();
      }
    });
    _alPrincipioDeLaNarracion();
    if (!parado) return;
    widget.alTerminar?.call(engine);
    sfx(Sfx.bellEnd);
    Haptics.hito();
  }

  bool get _tocaDecidirSuLesion =>
      widget.momentosEnVideo &&
      widget.entrenador == null &&
      _consejoPendiente &&
      !Tutorial.instancia.activo &&
      engine.asaltos.isNotEmpty &&
      engine.lesionB != null &&
      engine.anteLaLesion == 0;

  Future<void> _decidirSuLesion() async {
    if (_decidiendoSuLesion) return;
    _decidiendoSuLesion = true;
    _pararAuto();
    final bool? avisar = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Tx('${widget.opponentFighter.name} está roto', style: AppTheme.display(size: 22)),
        content: Tx(
            'Le has visto el gesto: ${nombreDeLaLesion(engine.lesionB!.zona)}.\nLo esconde de su esquina.\n'
            'Solo lo has visto tú. El árbitro mira hacia otro lado.',
            style: AppTheme.body(size: 14, height: 1.45)),
        actions: [
          BotonesDeDialogo(
            no: 'Pedir que lo mire el médico',
            alNo: () => Navigator.of(ctx).pop(true),
            claveNo: const Key('pedirQueLoParen'),
            si: 'Ir a por la lesión',
            alSi: () => Navigator.of(ctx).pop(false),
            claveSi: const Key('irAPorLaLesion'),
          ),
        ],
      ),
    );
    _decidiendoSuLesion = false;
    if (!mounted || engine.isFinished) return;
    final String texto = avisar ?? false
        ? engine.pedirQueLoParen(widget.playerFighter, widget.opponentFighter)
        : engine.irAPorLaLesion();
    setState(() {
      playByPlay.insert(0, {
        'text': texto,
        'isRound': false,
        'color': AppColors.gold,
        'icon': Icons.healing,
        'isHighlight': engine.isFinished,
      });
      if (engine.isFinished) {
        _consejoPendiente = false;
        _prepararTelon();
      }
    });
    if (!engine.isFinished) return;
    widget.alTerminar?.call(engine);
    sfx(Sfx.bellEnd);
    Haptics.hito();
  }

  void _nextMinute() {
    // Con un minuto saliendo, el botón lo cuenta entero: no se salta al otro.
    if (_rematarGoteo case final VoidCallback rematar) {
      rematar();
      return;
    }
    // En 2D, el botón salta lo que queda de dibujar.
    if (_porContar2D != null) {
      (_dibujo2D.currentState as SaltaElTramo?)?.saltar();
      return;
    }
    // Con un vídeo en camino, este minuto aún no se ha contado.
    if (engine.isFinished || _viendoMomento) return;
    _marcadorAntes = _Marcador.de(engine, widget.playerFighter, widget.opponentFighter);
    // Un corte feo: el árbitro para antes de seguir.
    if (_hayParonMedico) {
      _paronMedico();
      return;
    }
    // Tu rival se ha roto algo: lo que haces con eso lo decides tú.
    if (_tocaDecidirSuLesion) {
      _decidirSuLesion();
      return;
    }
    // Si no se eligió nada en el descanso, se hace lo que dice la esquina.
    if (_consejoPendiente) _darConsejo(_consejoSugerido);

    opponentTactic = engine.decidirTactica(
        widget.opponentFighter, widget.playerFighter, esLadoA: false);

    // Entrenando a alguien: no siempre hace lo que le dices desde la esquina.
    Tactic tacticaDelMinuto = playerTactic;
    bool noHaceCaso = false;
    if (widget.obediencia < 1 && _rngEsquina.nextDouble() > widget.obediencia) {
      final Tactic suya = engine.decidirTactica(widget.playerFighter, widget.opponentFighter, esLadoA: true);
      if (suya != playerTactic) {
        tacticaDelMinuto = suya;
        noHaceCaso = true;
      }
    }

    final int caidasAntes = engine.knockdownsA + engine.knockdownsB;
    final int cortesAntes = engine.cutsA.length + engine.cutsB.length;
    final int llavesAntes = engine.subAttemptsA + engine.subAttemptsB;
    final int limpiosAntes = engine.sigStrikesA + engine.sigStrikesB;
    final int faltasAntes = engine.faltas.length;
    final bool peligroAntes = _alguienEnPeligro;
    final int caidasTuyasAntes = engine.knockdownsA;
    final int llavesTuyasAntes = engine.subAttemptsA;
    final int derribosAntes = engine.takedownsA + engine.takedownsB;
    final int derribosTuyosAntes = engine.takedownsA;
    final int limpiosTuyosAntes = engine.sigStrikesA;
    final int limpiosSuyosAntes = engine.sigStrikesB;
    final FotoDelMinuto foto = FotoDelMinuto.de(engine);
    final CuentasDePelea? cuentas = _en2D ? CuentasDePelea.de(engine) : null;

    final String result0 = engine.playNextMinute(
        widget.playerFighter,  tacticaDelMinuto,
        widget.opponentFighter, opponentTactic,
        cornerA: widget.cornerman,
        referee: widget.referee);
    _minutosJugados++;
    _ordenesDelAsalto[playerTactic] = (_ordenesDelAsalto[playerTactic] ?? 0) + 1;
    final String result = noHaceCaso
        ? '${widget.playerFighter.name} no hace caso a ${widget.entrenador ?? 'la esquina'} y pelea a su aire.\n$result0'
        : result0;

    // Lo que ha pasado se mide con los contadores del motor y no leyendo la
    // narración, que cambia con el idioma.
    final bool isFinish = engine.isFinished;
    final bool isKnock = !isFinish && engine.knockdownsA + engine.knockdownsB > caidasAntes;
    final bool isSubAttempt = !isFinish && engine.subAttemptsA + engine.subAttemptsB > llavesAntes;
    final bool isCut = !isFinish && engine.cutsA.length + engine.cutsB.length > cortesAntes;
    final bool isDanger = !isFinish && !peligroAntes && _alguienEnPeligro;
    final bool hayGolpe = engine.sigStrikesA + engine.sigStrikesB > limpiosAntes;
    final Falta? falta = !isFinish && engine.faltas.length > faltasAntes ? engine.faltas.last : null;
    final List<LineaDelMinuto> lineas = _narrador.narrar(
        antes: foto,
        e: engine,
        a: widget.playerFighter,
        b: widget.opponentFighter,
        textoDelMotor: result,
        boxeo: widget.boxeo && !widget.kick,
        kick: widget.kick,
        tacticaA: tacticaDelMinuto,
        tacticaB: opponentTactic);
    final _Minuto minuto = _Minuto(foto.asalto, foto.minuto, lineas);

    // Extraer nombre del agarre si hay intento
    final r = result.toUpperCase();
    String subName = 'SUMISIÓN';
    if (r.contains('TRIANGLE')) {
      subName = 'TRIANGLE CHOKE';
    } else if (r.contains('REAR NAKED')) {
      subName = 'REAR NAKED CHOKE';
    } else if (r.contains('ARMBAR')) {
      subName = 'ARMBAR';
    } else if (r.contains('GUILLOTINE')) {
      subName = 'GUILLOTINE';
    } else if (r.contains('KIMURA')) {
      subName = 'KIMURA';
    } else if (r.contains('AMERICANA')) {
      subName = 'AMERICANA';
    }

    // Detectar cambio de round
    final newRound = engine.currentRound;
    final roundChanged = newRound > _lastKnownRound && !engine.isFinished;

    if (cuentas != null) {
      if (isFinish) widget.alTerminar?.call(engine);
      _dibujarElMinuto(
          cuentas,
          faltasAntes,
          [tacticaDelMinuto, opponentTactic],
          () => _contarElMinuto(result, minuto,
              isFinish: isFinish,
              isKnock: isKnock,
              isSubAttempt: isSubAttempt,
              isCut: isCut,
              isDanger: isDanger,
              hayGolpe: hayGolpe,
              falta: falta,
              subName: subName,
              roundChanged: roundChanged,
              newRound: newRound));
      return;
    }

    // El momento que se ve antes de contarlo, si lo hay.
    final MomentoClave? video = AppPrefs.soloTexto || !widget.momentosEnVideo || !FightScreen.videosDeMomentos
        ? null
        : _momentoParaVideo(
            isFinish: isFinish,
            isKnock: isKnock,
            caidaTuya: engine.knockdownsA > caidasTuyasAntes,
            isSubAttempt: isSubAttempt,
            llaveTuya: engine.subAttemptsA > llavesTuyasAntes,
            isDerribo: !isFinish && engine.takedownsA + engine.takedownsB > derribosAntes,
            derriboTuyo: engine.takedownsA > derribosTuyosAntes,
            golpesTuyos: engine.sigStrikesA - limpiosTuyosAntes,
            golpesSuyos: engine.sigStrikesB - limpiosSuyosAntes,
            foto: foto,
          );
    if (isFinish) widget.alTerminar?.call(engine);
    // En 3D, lo del suelo que no acaba la pelea no se ve: se cuenta.
    if (video == null || !ResumenAnimado.seVe(video, arma: isFinish ? engine.armaDelFinal : null)) {
      _contarElMinuto(result, minuto, isFinish: isFinish, isKnock: isKnock, isSubAttempt: isSubAttempt, isCut: isCut,
          isDanger: isDanger, hayGolpe: hayGolpe, falta: falta, subName: subName, roundChanged: roundChanged,
          newRound: newRound);
      return;
    }
    _viendoMomento = true;
    // El movimiento del vídeo, calculado en otro hilo antes de abrirlo (no al
    // abrirlo, que daba un tirón). Si prepararlo falla, el vídeo se abre igual
    // y lo calcula al abrirse: con el automático esperando a [_viendoMomento],
    // un fallo aquí paraba la pelea entera (pasó en la web, diciembre de 2026).
    final ArmaDeFinal? arma = isFinish ? engine.armaDelFinal : null;
    Future<void> listo;
    try {
      listo = ResumenAnimado.tenerListo([video],
          arma: arma, vivo: AppMotion.of(context, AppMotion.slow) != Duration.zero, soloPunos: _soloPunos);
    } catch (_) {
      listo = Future<void>.value();
    }
    listo.catchError((Object _) {}).then((_) {
      if (!mounted) return;
      _abrirElVideo(video, arma, result, minuto,
          isFinish: isFinish,
          isKnock: isKnock,
          isSubAttempt: isSubAttempt,
          isCut: isCut,
          isDanger: isDanger,
          hayGolpe: hayGolpe,
          falta: falta,
          subName: subName,
          roundChanged: roundChanged,
          newRound: newRound);
    });
  }

  /// El minuto, primero se ve y al acabar se cuenta.
  void _dibujarElMinuto(CuentasDePelea antes, int faltasAntes, List<Tactic> planes, VoidCallback contar) {
    final Tramo tramo;
    try {
      tramo = guionDelMinuto(
        n: _tramo.n + 1,
        antes: antes,
        despues: CuentasDePelea.de(engine),
        deporte: _deporte,
        fin: engine.isFinished
            ? FinDeLaPelea2D.del(
                // El motor apunta un TKO por golpes como KO: se distingue por el detalle.
                engine.winMethod == 'KO' && engine.detalleFinal == 'TKO' ? 'TKO' : engine.winMethod,
                engine.fightWinner == null ? null : engine.wonBy(widget.playerFighter), engine.armaDelFinal,
                zona: engine.lesionDe(engine.fightWinner == widget.playerFighter ? widget.opponentFighter : widget.playerFighter)?.zona)
            : null,
        amonestado: engine.faltas.length > faltasAntes ? (engine.faltas.last.deA ? 0 : 1) : null,
        planes: planes,
        mandos: [
          engine.mandoDelPlan(widget.playerFighter, widget.opponentFighter, planes[0]),
          engine.mandoDelPlan(widget.opponentFighter, widget.playerFighter, planes[1]),
        ],
        semilla: Object.hash(_tramo.n, widget.opponentFighter.name),
      );
    } catch (e, s) {
      // Antes que dejar la pelea parada, se cuenta sin verse.
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s, library: 'mma_manager'));
      contar();
      return;
    }
    _vivo.value = const [Suma(), Suma()];
    _seVe.value = '';
    _rotuloHasta = 0;
    setState(() {
      _porContar2D = contar;
      _tramo = tramo;
    });
  }

  /// El rótulo de lo que se ve: un derribo o un pase aguanta un par de
  /// segundos; los golpes solo lo cambian cuando no hay nada más que contar.
  void _anunciar(Suceso s) {
    final String x = s.quien == 0 ? widget.playerFighter.name : widget.opponentFighter.name;
    final String y = s.quien == 0 ? widget.opponentFighter.name : widget.playerFighter.name;
    final String? gordo = switch (s.accion) {
      Accion.derribo || Accion.derriboParado => '$x entra al derribo.',
      Accion.caida => '¡$x tumba a $y!',
      Accion.intentoDeSumision => '$x busca la sumisión.',
      Accion.pase => '$x busca mejorar la posición.',
      Accion.raspado => '$x intenta darle la vuelta.',
      Accion.levantarse => 'Vuelven a estar de pie.',
      Accion.alSuelo => 'La pelea se va al suelo.',
      Accion.clinch => '$x se agarra en el clinch.',
      Accion.separacion => 'Se separan y vuelven a la distancia.',
      Accion.amonestacion => _porQueLoParan(s, x) ?? 'El árbitro interviene.',
      _ => null,
    };
    if (gordo != null) {
      _seVe.value = gordo;
      _rotuloHasta = s.ms + 2200;
      return;
    }
    if (s.ms < _rotuloHasta) return;
    final String? golpe = switch (s.accion) {
      Accion.jab || Accion.directo || Accion.gancho || Accion.uppercut => '$x suelta las manos.',
      Accion.patadaBaja || Accion.patadaCuerpo || Accion.patadaAlta => '$x lanza una patada.',
      Accion.rodilla => '$x mete la rodilla.',
      Accion.codo => '$x mete el codo.',
      Accion.golpeEnElSuelo => '$x pega en el suelo.',
      _ => null,
    };
    if (golpe != null) _seVe.value = golpe;
  }

  /// Si es la parada que acaba la pelea, se dice por qué: sin golpe final, la
  /// imagen sola no lo cuenta. [x] es quien no puede seguir.
  String? _porQueLoParan(Suceso s, String x) {
    if (!engine.isFinished || _tramo.sucesos.lastWhere((p) => p.accion == Accion.amonestacion, orElse: () => s) != s) {
      return null;
    }
    return switch (engine.winMethod) {
      'TKO (Lesión)' => '$x no puede seguir: el árbitro lo para.',
      'TKO (Cortes)' => '$x no puede seguir: el médico lo para por los cortes.',
      'TKO (Toalla)' => 'La esquina de $x tira la toalla.',
      _ => null,
    };
  }

  /// Cómo ha quedado el derribo, el pase o el raspado, cuando se ve.
  void _resolver(Suceso s) {
    final String x = s.quien == 0 ? widget.playerFighter.name : widget.opponentFighter.name;
    final String y = s.quien == 0 ? widget.opponentFighter.name : widget.playerFighter.name;
    final String? como = switch (s.accion) {
      Accion.derribo => '$x derriba a $y.',
      Accion.derriboParado => '$y defiende el derribo.',
      Accion.pase => '$x mejora su posición en el suelo.',
      Accion.raspado => '$x le da la vuelta y se pone encima.',
      _ => null,
    };
    if (como == null) return;
    _seVe.value = como;
    _rotuloHasta = s.ms + s.dura + 600;
  }

  void _tramoVisto(int n) {
    final VoidCallback? contar = _porContar2D;
    if (!mounted || n != _tramo.n || contar == null) return;
    _porContar2D = null;
    contar();
  }

  void _abrirElVideo(MomentoClave video, ArmaDeFinal? arma, String result, _Minuto minuto,
      {required bool isFinish,
      required bool isKnock,
      required bool isSubAttempt,
      required bool isCut,
      required bool isDanger,
      required bool hayGolpe,
      required Falta? falta,
      required String subName,
      required bool roundChanged,
      required int newRound}) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => ResumenAnimado(
            key: const Key('momentoEnVideo'),
            momentos: [video],
            yo: widget.playerFighter.name,
            rival: widget.opponentFighter.name,
            arma: arma,
            avance: _avanceDe(video.tipo, enElRing: widget.boxeo),
            soloPunos: _soloPunos,
            // En automático, la pelea no espera a que se cierre.
            cerrarSolo: _autoModo > 0,
          ),
        ))
        .whenComplete(() {
      _viendoMomento = false;
      if (!mounted) return;
      _contarElMinuto(result, minuto, isFinish: isFinish, isKnock: isKnock, isSubAttempt: isSubAttempt, isCut: isCut,
          isDanger: isDanger, hayGolpe: hayGolpe, falta: falta, subName: subName, roundChanged: roundChanged,
          newRound: newRound);
    });
  }

  /// Qué momento del minuto merece el vídeo: el final y las caídas siempre.
  /// Además, lo que pasa sin acabar la pelea: una llave, una paliza, una
  /// reversión en el suelo, un intercambio igualado, rodillazos en el clinch,
  /// una guerra de patadas, un derribo defendido o uno que entra (los cuatro
  /// nuevos, en diciembre de 2026: "muchas más opciones de vídeo"), hasta dos
  /// por asalto (uno en
  /// automático, que si no la pelea es más vídeo que combate), con dos
  /// minutos al menos entre un vídeo y otro y sin repetir el mismo seguido.
  /// El jugador: "que salgan más intercambios y momentos aunque no acaben la
  /// pelea" (diciembre de 2026). Medido con el motor, en una pelea de tres
  /// asaltos: antes (uno por asalto, sin derribos) 1,4-2 vídeos; ahora unos 3
  /// jugando a mano y 2,4-2,7 en automático. Una decisión no: se lee en las
  /// tarjetas.
  /// El de la noche; null, MMA.
  /// Solo se cuenta en los deportes con cuenta. En la MMA (y en la calle) el
  /// caído se levanta o se le echan encima.
  String _trasLaCaida() {
    final Deporte? d = _deporte;
    if (d != null && d != Deporte.callejera) return t('refCounts');
    if (engine.isFightOnGround && engine.currentState != FightState.standing) return t('caidoEncima');
    return t(engine.currentMinute == 1 ? 'caidoCampana' : 'caidoEnPie');
  }

  Deporte? get _deporte => widget.deporte ?? (widget.boxeo ? (widget.kick ? Deporte.kickboxing : Deporte.boxeo) : null);

  /// Boxeo (no kickboxing): en los vídeos, solo puños.
  bool get _soloPunos => widget.boxeo && !widget.kick;

  MomentoClave? _momentoParaVideo({
    required bool isFinish,
    required bool isKnock,
    required bool caidaTuya,
    required bool isSubAttempt,
    required bool llaveTuya,
    required bool isDerribo,
    required bool derriboTuyo,
    required int golpesTuyos,
    required int golpesSuyos,
    required FotoDelMinuto foto,
  }) {
    final int asalto = engine.currentRound;
    if (isFinish) {
      final String m = engine.winMethod;
      if (m == 'DEC' || m == 'DRAW' || m == 'NC' || m == 'DQ' || m.contains('Toalla')) return null;
      final bool tuyo = engine.wonBy(widget.playerFighter);
      final String como = m == 'SUB'
          ? 'Sumisión'
          : m.contains('Cortes')
              ? 'TKO por cortes'
              : (engine.detalleFinal == 'TKO' ? 'TKO' : 'KO');
      return MomentoClave(asalto, como, tuyo ? 1 : -1, tipo: tipoDelFinal(como));
    }
    if (isKnock) {
      return _apuntarVideo(_video(asalto, TipoDeMomento.caida, caidaTuya ? 1 : -1), cuenta: false);
    }
    if (_asaltoDeLosVideos != asalto) {
      _asaltoDeLosVideos = asalto;
      _videosDelAsalto = 0;
    }
    final int tope = _velocidad == 2 ? 1 : 2;
    if (_videosDelAsalto >= tope || _minutosJugados - _minutoDelUltimoVideo < 2) return null;
    final int dif = golpesTuyos - golpesSuyos;
    final bool mma = !widget.boxeo;
    final bool suelo0 = foto.estado != FightState.standing && foto.estado != FightState.clinch;
    final bool suelo1 = engine.currentState != FightState.standing && engine.currentState != FightState.clinch;
    // Se dan la vuelta en el suelo: arriba estaba uno y ahora el otro.
    final bool reversion = mma && suelo0 && suelo1 && foto.iniciativaA != engine.aHasInitiative;
    // En el clinch, uno conecta tres limpios o más que el otro.
    final bool clinch = mma &&
        (foto.estado == FightState.clinch || engine.currentState == FightState.clinch) &&
        dif.abs() >= 3;
    // Uno pega tres patadas bajas o más que el otro.
    final int piernasTuyas = engine.zonasA[2] - foto.zonasA[2], piernasSuyas = engine.zonasB[2] - foto.zonasB[2];
    final bool patadas = !(widget.boxeo && !widget.kick) && (piernasTuyas - piernasSuyas).abs() >= 3;
    // Uno entra a las piernas y no lo consigue.
    final int fallidosTuyos = (engine.derribosIntentadosA - foto.intentosA) - (engine.takedownsA - foto.derribosA);
    final int fallidosSuyos = (engine.derribosIntentadosB - foto.intentosB) - (engine.takedownsB - foto.derribosB);
    final bool sprawl = mma && !isDerribo && (fallidosTuyos > 0 || fallidosSuyos > 0);
    final List<MomentoClave> candidatos = [
      if (isSubAttempt && !widget.boxeo) _video(asalto, TipoDeMomento.sumision, llaveTuya ? 1 : -1),
      // Una paliza: uno conecta quince golpes limpios más que el otro en el
      // minuto (un 6-10% de los minutos, medido con el motor).
      if (dif.abs() >= 15) _video(asalto, TipoDeMomento.paliza, dif > 0 ? 1 : -1),
      // Y uno igualado: los dos conectan y ninguno se lo lleva (un 1-3%).
      if (reversion) _video(asalto, TipoDeMomento.reversion, engine.aHasInitiative ? 1 : -1),
      if (golpesTuyos >= 1 && golpesSuyos >= 1 && golpesTuyos + golpesSuyos >= 4 && dif.abs() <= 4)
        _video(asalto, TipoDeMomento.intercambio, 0),
      if (clinch) _video(asalto, TipoDeMomento.clinch, dif > 0 ? 1 : -1),
      if (patadas) _video(asalto, TipoDeMomento.patadas, piernasTuyas > piernasSuyas ? 1 : -1),
      // El que se defiende es el protagonista.
      if (sprawl) _video(asalto, TipoDeMomento.sprawl, fallidosSuyos > 0 ? 1 : -1),
      // Un derribo (un 15-24% de los minutos): el que más sale, y el último en
      // la cola para que no lo tape todo.
      if (isDerribo && !widget.boxeo) _video(asalto, TipoDeMomento.derribos, derriboTuyo ? 1 : -1),
    ];
    for (final MomentoClave m in candidatos) {
      if (m.tipo != _tipoDelUltimoVideo) return _apuntarVideo(m, cuenta: true);
    }
    return null;
  }

  /// Apunta el vídeo que va a salir: el minuto y el tipo, y si cuenta para el
  /// tope del asalto (una caída no).
  MomentoClave _apuntarVideo(MomentoClave m, {required bool cuenta}) {
    _minutoDelUltimoVideo = _minutosJugados;
    _tipoDelUltimoVideo = m.tipo;
    if (cuenta) _videosDelAsalto++;
    return m;
  }

  /// Lo que dice el vídeo mientras se ve: que algo gordo viene, no qué. Una
  /// caída y un KO empiezan igual, y una llave que se escapa y una que acaba,
  /// también.
  static String _avanceDe(TipoDeMomento tipo, {bool enElRing = false}) => switch (tipo) {
        TipoDeMomento.caida || TipoDeMomento.ko => '¡Se plantan en el centro y sueltan las manos!',
        TipoDeMomento.sumision || TipoDeMomento.sumisionFinal => '¡Van al suelo y alguien busca la llave!',
        TipoDeMomento.intercambio => '¡Se quedan en el centro y ninguno da un paso atrás!',
        TipoDeMomento.derribos || TipoDeMomento.sprawl => '¡Alguien cambia de nivel y va a por las piernas!',
        TipoDeMomento.clinch => '¡Se agarran contra la reja y saltan las rodillas!',
        TipoDeMomento.patadas => '¡Empiezan a castigarse las piernas!',
        TipoDeMomento.reversion => '¡En el suelo, alguien busca darle la vuelta!',
        _ => enElRing ? '¡Intercambio salvaje contra las cuerdas!' : '¡Intercambio salvaje contra la reja!',
      };

  /// Cuenta el minuto: la narración, el rótulo, el sonido. Con vídeo, al
  /// cerrarlo.
  void _contarElMinuto(
    String result,
    _Minuto minuto, {
    required bool isFinish,
    required bool isKnock,
    required bool isSubAttempt,
    required bool isCut,
    required bool isDanger,
    required bool hayGolpe,
    required Falta? falta,
    required String subName,
    required bool roundChanged,
    required int newRound,
  }) {
    final int id = ++_bloques;
    setState(() {
      // El minuto, con sus líneas (que van saliendo una a una).
      playByPlay.insert(0, {
        'text': result,
        'minuto': minuto,
        'id': id,
        'color': _eventColor(result),
        'icon': _eventIcon(result),
        'isHighlight': isFinish || isKnock,
        // El color de lo gordo del minuto, para su línea del motor.
        'fuerte': isFinish || isKnock
            ? (_eventColor(result) == AppColors.silver ? AppColors.gold : _eventColor(result))
            : isCut || isDanger
                ? AppColors.danger
                : isSubAttempt
                    ? AppColors.violet
                    : falta != null
                        ? AppColors.warning
                        : null,
        'isRound': false,
      });
    });
    _alPrincipioDeLaNarracion();

    final bool rotuloPropio = isFinish || isKnock || falta != null || isSubAttempt || isCut || isDanger;

    // Lo que pasó: el rótulo, el telón, el sonido. Sale con la línea del motor.
    void suceso() {
      setState(() {
        if (isFinish) {
          _prepararTelon();
          final bool aLosPuntos = engine.winMethod == 'DEC' || engine.winMethod == 'DRAW';
          if (!aLosPuntos) _encender(engine.winMethod == 'SUB' ? AppColors.violet : AppColors.danger);
        } else if (isKnock) {
          _ponerRotulo(Icons.flash_on, 'KNOCKDOWN', _trasLaCaida(), AppColors.gold);
          _encender(AppColors.gold);
        } else if (falta != null) {
          final bool punto = falta.castigo == CastigoFalta.punto;
          _ponerRotulo(Icons.gavel, punto ? 'PUNTO DEDUCIDO' : 'FALTA', falta.tipo.nombre, AppColors.warning);
          _encender(AppColors.warning);
        } else if (isSubAttempt) {
          _ponerRotulo(Icons.back_hand, subName, t('subAttempt'), AppColors.violet);
          _encender(AppColors.violet);
        } else if (isCut) {
          _ponerRotulo(Icons.bloodtype, t('openCut'), null, AppColors.danger);
          _encender(AppColors.danger);
        } else if (isDanger) {
          _ponerRotulo(Icons.warning_rounded, t('inDanger'), null, AppColors.danger);
          _encender(AppColors.danger);
        }
      });
      // Sonido y vibración: uno por suceso.
      if (isFinish) {
        final bool aLosPuntos = engine.winMethod == 'DEC' || engine.winMethod == 'DRAW';
        if (aLosPuntos) {
          sfx(Sfx.bellEnd);
          Haptics.confirma();
        } else {
          sfx(Sfx.impact);
          Haptics.hito();
          _temblar();
        }
        final Sfx? grada = engine.isDraw
            ? Sfx.boo
            : (engine.wonBy(widget.playerFighter) ? Sfx.crowd : null);
        if (grada != null) {
          _gradaTimer = Timer(const Duration(milliseconds: 700), () {
            if (mounted) sfx(grada);
          });
        }
      } else if (isKnock) {
        sfx(Sfx.impact);
        Haptics.exito();
        _temblar();
      } else if (hayGolpe && !roundChanged && !_en2D) {
        sfx(Sfx.punch, volumen: 0.6);
      }
    }

    // Con el minuto contado entero: si con él acaba el asalto, encima va el
    // descanso (la esquina rival y el asalto nuevo).
    void cierre() {
      if (!roundChanged) return;
      setState(() {
        // Qué ha salido de lo que pediste y del plan.
        final CuentasDeLaOrden ahora = CuentasDeLaOrden.de(engine);
        final List<String> parte = parteDeOrdenes(
            ordenes: _ordenesDelAsalto,
            plan: widget.plan,
            d: ahora.menos(_alEmpezarElAsalto),
            aireSuyo: widget.opponentFighter.currentStamina);
        _alEmpezarElAsalto = ahora;
        _ordenesDelAsalto.clear();
        _parte = parte;
        for (final String linea in parte.reversed) {
          playByPlay.insert(0, {
            'text': traducir(linea),
            'isRound': false,
            'color': AppColors.gold,
            'icon': Icons.flag_outlined,
            'isHighlight': false,
          });
        }
        // La esquina del rival también habla, y lo que dice cuenta: hace lo
        // que haría una esquina sensata, con la calidad que da su ranking.
        final ConsejoDeEsquina suyo = consejoRecomendado(
            asaltosAFavor: -_asaltosAFavor,
            aguante: widget.opponentFighter.currentStamina,
            quedan: _asaltosQuedan);
        engine.aplicarConsejo(
            widget.opponentFighter, suyo, calidadDeEsquinaPorRango(widget.opponentFighter.rank),
            ladoA: false);
        _consejoPendiente = true;
        _fraseRival = fraseDelConsejo(suyo, _rngEsquina, deporte: _deporte, aFavor: _aFavor == null ? null : -_aFavor!);
        playByPlay.insert(0, {
          'text': '${traducir(widget.entrenadorRival == null ? 'Rincón rival' : 'Rincón de ${widget.entrenadorRival}')}: "${traducir(_fraseRival!)}"',
          'isRound': false,
          'color': AppColors.muted,
          'icon': Icons.record_voice_over,
          'isHighlight': false,
        });
        playByPlay.insert(0, {
          'text': 'ASALTO $newRound',
          'isRound': true,
          'color': AppColors.gold,
          'icon': Icons.timer,
          'isHighlight': false,
        });
        _lastKnownRound = newRound;
        if (!AppPrefs.soloTexto && widget.momentosEnVideo && FightScreen.videosDeMomentos) _precalentarVideos(newRound);
        if (!rotuloPropio) _ponerRotulo(Icons.notifications_active, 'ASALTO $newRound', null, AppColors.gold);
      });
      if (!isFinish && !isKnock) {
        sfx(Sfx.bell);
        Haptics.confirma();
      }
      _alPrincipioDeLaNarracion();
    }

    final int n = minuto.lineas.length;
    if (_en2D || !FightScreen.sucesoASuceso || n <= 1) {
      _goteandoId = null;
      suceso();
      cierre();
      return;
    }

    // Línea a línea. El suceso, con la primera línea del motor (o al final).
    final int conElSuceso = minuto.lineas.indexWhere((l) => l.tipo == TipoDeLinea.motor);
    bool contado = false;
    void acabar() {
      _goteo?.cancel();
      _goteo = null;
      _rematarGoteo = null;
      if (!mounted) return;
      setState(() {
        _lineasVistas = n;
        _goteandoId = null;
      });
      if (!contado) {
        contado = true;
        suceso();
      }
      cierre();
    }

    void paso() {
      if (!mounted) return;
      setState(() => _lineasVistas = min(n, _lineasVistas + 1));
      if (!contado && conElSuceso >= 0 && _lineasVistas > conElSuceso) {
        contado = true;
        suceso();
        // Si con ella acaba la pelea, el telón: lo demás, ya.
        if (isFinish) return acabar();
      }
      if (_lineasVistas >= n) acabar();
    }

    _goteo?.cancel();
    _goteandoId = id;
    _lineasVistas = 0;
    _rematarGoteo = acabar;
    paso();
    _goteo = Timer.periodic(_pasoDelGoteo, (_) => paso());
  }

  /// Lleva la narración arriba, a lo último que ha pasado.
  void _alPrincipioDeLaNarracion() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(0,
            duration: AppMotion.of(context, AppMotion.medium),
            curve: AppMotion.enter);
      }
    });
  }

  Widget _barra(double valor, Color color, {required double alto, required bool tuyo}) =>
      BarraDeDuelo(valor, color, alto: alto, tuyo: tuyo);

  Widget _barraMenor(String etiqueta, double valor, Color color, bool tuyo) =>
      BarraMenorDeDuelo(etiqueta, valor, color, tuyo);

  Widget _lado(Fighter f, bool tuyo) {
    final Color color = tuyo ? _tuColor : _rivalColor;
    final List<double> salud = tuyo ? _mk.saludA : _mk.saludB;
    final double cabeza = salud[0] / 100;
    return Column(
      crossAxisAlignment: tuyo ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Tx('CABEZA', style: AppTheme.label(size: 8)),
        const SizedBox(height: 3),
        _barra(cabeza, cabeza < 0.25 ? AppColors.danger : color, alto: 11, tuyo: tuyo),
        const SizedBox(height: 1),
        _barraMenor('CUERPO', salud[1] / 100, color, tuyo),
        if (!widget.boxeo || widget.kick) _barraMenor('PIERNAS', salud[2] / 100, color, tuyo),
        _barraMenor('CARDIO', salud[3] / 100, color, tuyo),
      ],
    );
  }

  Widget _bloqueNombre(Fighter f, Color color, {required bool tuyo}) =>
      BloqueDeNombre(f.name, color, tuyo: tuyo, sangra: tuyo ? _mk.isBleedingA : _mk.isBleedingB);

  Widget _tanteo() => TanteoCentral(
        marcador: '${_mk.liveScoreA} - ${_mk.liveScoreB}',
        reloj: _mk.isFinished ? 'FINAL' : '${_mk.minutosPorAsalto + 1 - _mk.currentMinute}:00',
        acabada: _mk.isFinished,
      );

  /// Quién lleva la iniciativa: la barra crece desde el centro hacia su lado.
  Widget _tiraMomento() => TiraDeIniciativa(_mk.momentumA);

  Widget _cifras() {
    Widget celda(String etiqueta, int a, int b) {
      return Expanded(
        child: Column(children: [
          Tx(etiqueta, maxLines: 1, style: AppTheme.label(size: 8)),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Tx('$a', style: AppTheme.stat(size: 15, color: _tuColor)),
              Tx(' - ', style: AppTheme.body(size: 11, color: AppColors.muted)),
              Tx('$b', style: AppTheme.stat(size: 15, color: _rivalColor)),
            ]),
          ),
        ]),
      );
    }

    return ValueListenableBuilder<List<Suma>>(
      valueListenable: _vivo,
      builder: (context, vivo, _) {
        // Mientras se dibuja el minuto, lo de antes más lo que se ha visto.
        final List<Suma> v = _porContar2D != null ? vivo : const [Suma(), Suma()];
        return Row(children: [
          celda('GOLPES', _mk.strikesA + v[0].golpes, _mk.strikesB + v[1].golpes),
          celda('LIMPIOS', _mk.sigStrikesA + v[0].limpios, _mk.sigStrikesB + v[1].limpios),
          if (!widget.boxeo) celda('DERRIBOS', _mk.takedownsA + v[0].derribos, _mk.takedownsB + v[1].derribos),
          celda('CAÍDAS', _mk.knockdownsA + v[0].caidas, _mk.knockdownsB + v[1].caidas),
        ]);
      },
    );
  }

  Widget _franjaSuperior(String estado, Color estadoColor) => FranjaDeRetransmision(
        alCerrar: _salir,
        titulo: _mk.isFinished ? 'COMBATE TERMINADO' : 'ASALTO ${_mk.currentRound}',
        de: _mk.isFinished ? null : 'de ${_mk.maxRounds}',
        estado: _mk.isFinished ? '' : estado,
        estadoColor: estadoColor,
      );

  Widget _marcador() {
    final double transcurrido =
        (((_mk.currentRound - 1) * _mk.minutosPorAsalto + _mk.currentMinute - 1) /
                (_mk.maxRounds * _mk.minutosPorAsalto))
            .clamp(0.0, 1.0);
    return Column(children: [
      SizedBox(
        height: 72,
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: _bloqueNombre(widget.playerFighter, AppTheme.skin.primary, tuyo: true)),
          _tanteo(),
          Expanded(child: _bloqueNombre(widget.opponentFighter, _rivalColor, tuyo: false)),
        ]),
      ),
      SizedBox(
        width: double.infinity,
        height: 4,
        child: ColoredBox(
          color: AppColors.borderStrong,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: _mk.isFinished ? 1 : transcurrido,
            child: const ColoredBox(color: AppColors.gold),
          ),
        ),
      ),
      Container(
        color: AppColors.card,
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        child: Column(children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: _lado(widget.playerFighter, true)),
            const SizedBox(width: 16),
            Expanded(child: _lado(widget.opponentFighter, false)),
          ]),
          // En 2D, en los móviles bajos el sitio es para el dibujo.
          if (!_en2D || MediaQuery.sizeOf(context).height >= 780) ...[
            const SizedBox(height: 8),
            _tiraMomento(),
            const SizedBox(height: 7),
            _cifras(),
          ],
        ]),
      ),
    ]);
  }

  /// Las tarjetas están selladas hasta el final: lo que hay durante la pelea es
  /// lo que te dice tu esquina de cada asalto.
  Widget _tiraEsquina() {
    Widget asalto(ResumenAsalto r) {
      final double v = Juez.neutral.ventaja(r);
      final bool apretado = v.abs() < 30;
      final String lectura = apretado ? 'Apretado' : (v > 0 ? 'Tuyo' : 'Suyo');
      final Color color = apretado ? AppColors.muted : (v > 0 ? _tuColor : _rivalColor);
      return Padding(
        padding: const EdgeInsets.only(right: 14),
        child: Tx('R${r.numero} ${traducir(lectura)}', style: AppTheme.body(size: 11, color: color)),
      );
    }

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          Tx('TU ESQUINA', style: AppTheme.label(size: 9)),
          const SizedBox(width: 10),
          for (final ResumenAsalto r in engine.asaltos.take(_mk.asaltos)) asalto(r),
        ]),
      ),
    );
  }

  Widget _separadorAsalto(String texto) => SeparadorDeAsalto(texto);

  Widget _evento(String texto, Color color, IconData icono, {required bool destacado, required bool reciente}) {
    final Widget fila = Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 2, right: 9),
        child: Icon(icono, size: destacado ? 17 : 14, color: color),
      ),
      Expanded(
        child: Tx(
          texto,
          style: AppTheme.body(
            size: reciente ? 14 : 12.5,
            color: reciente || destacado ? AppColors.text : AppColors.muted,
            weight: destacado ? FontWeight.w700 : FontWeight.w400,
            height: 1.42,
          ),
        ),
      ),
    ]);
    if (!reciente && !destacado) {
      return Padding(padding: const EdgeInsets.fromLTRB(2, 4, 2, 6), child: fila);
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 7),
      padding: const EdgeInsets.all(10),
      decoration: ShapeDecoration(
        color: destacado ? color.withValues(alpha: 0.12) : AppColors.card,
        shape: CorteBorder(cut: AppCut.chip,
          side: BorderSide(color: destacado ? color.withValues(alpha: 0.5) : AppColors.border),
        ),
      ),
      child: fila,
    );
  }

  /// Un minuto: la cabecera y sus líneas, cada una con su segundo del asalto.
  /// El último, en tarjeta y entrando línea a línea; los anteriores, apagados.
  Widget _bloqueDelMinuto(_Minuto m,
      {required Color color, required bool destacado, required bool reciente, int? visibles, Color? fuerte}) {
    // En automático rápido no da tiempo a verlo entrar: se pinta ya.
    final bool vivo = reciente && _velocidad < 2 && AppMotion.of(context, AppMotion.quick) != Duration.zero;
    // Saliendo línea a línea, cada una entra sola (sin escalonar).
    final bool goteo = visibles != null;
    final int cuantas = min(m.lineas.length, visibles ?? m.lineas.length);
    final List<Widget> filas = [
      Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(children: [
          Tx('MINUTO ${m.numero}',
              style: AppTheme.display(size: reciente ? 12 : 10.5, color: reciente ? AppColors.gold : AppColors.muted)),
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: AppColors.border)),
        ]),
      ),
      // Lo más nuevo arriba (el jugador, diciembre de 2026): la última línea
      // que sale va debajo del minuto y empuja las de antes hacia abajo.
      for (int k = cuantas - 1; k >= 0; k--)
        vivo
            ? EntranceFade(
                key: ValueKey<int>(k),
                index: goteo ? 0 : cuantas - 1 - k,
                offsetY: 6,
                child: _lineaDelMinuto(m, m.lineas[k], reciente, fuerte: fuerte))
            : _lineaDelMinuto(m, m.lineas[k], reciente, fuerte: fuerte),
    ];
    final Widget columna = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: filas);
    if (!reciente && !destacado) {
      return Padding(padding: const EdgeInsets.fromLTRB(2, 6, 2, 8), child: columna);
    }
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: ShapeDecoration(
        color: destacado ? color.withValues(alpha: 0.10) : AppColors.card,
        shape: CorteBorder(
          cut: AppCut.chip,
          side: BorderSide(color: destacado ? color.withValues(alpha: 0.5) : AppColors.border),
        ),
      ),
      child: columna,
    );
  }

  Widget _lineaDelMinuto(_Minuto m, LineaDelMinuto l, bool reciente, {Color? fuerte}) {
    final bool motor = l.tipo == TipoDeLinea.motor;
    final Color color = motor
        ? _eventColor(l.texto)
        : l.lado > 0
            ? _tuColor
            : l.lado < 0
                ? _rivalColor
                : AppColors.muted;
    final IconData icono = switch (l.tipo) {
      TipoDeLinea.motor => _eventIcon(l.texto),
      TipoDeLinea.estudio => Icons.visibility_outlined,
      TipoDeLinea.golpe => Icons.sports_mma,
      TipoDeLinea.suelo => Icons.sports_kabaddi,
      TipoDeLinea.ambiente => Icons.campaign_outlined,
    };
    final int seg = (m.numero - 1) * 60 + l.segundo;
    final String reloj = '${seg ~/ 60}:${(seg % 60).toString().padLeft(2, '0')}';
    // Lo gordo (la caída, el golpazo, el corte y la sangre, la llave, la
    // falta, el final) sale en su tarjeta, teñida de su color y en negrita,
    // como antes de contar la pelea minuto a minuto. El jugador: "me gustaban
    // los efectos de golpe fuerte en otro color, ahí se veía cuando había
    // corte" (diciembre de 2026).
    final Color porTexto = motor || l.tipo == TipoDeLinea.golpe ? _eventColor(l.texto) : AppColors.silver;
    final Color tinte = porTexto != AppColors.silver ? porTexto : (motor ? fuerte : null) ?? AppColors.silver;
    if (tinte != AppColors.silver) {
      return Container(
        margin: const EdgeInsets.only(top: 2, bottom: 6),
        padding: const EdgeInsets.fromLTRB(8, 7, 10, 7),
        decoration: ShapeDecoration(
          color: tinte.withValues(alpha: reciente ? 0.16 : 0.08),
          shape: CorteBorder(
            cut: AppCut.chip,
            side: BorderSide(color: tinte.withValues(alpha: reciente ? 0.6 : 0.3), width: reciente ? 1.5 : 1),
          ),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(
            width: 30,
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Tx(reloj, style: AppTheme.stat(size: 10.5, color: tinte.withValues(alpha: 0.85))),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 1, right: 8),
            child: Icon(_eventIcon(l.texto) == Icons.mic ? Icons.flash_on : _eventIcon(l.texto),
                size: reciente ? 17 : 14, color: tinte),
          ),
          Expanded(
            child: Tx(
              l.texto,
              style: AppTheme.body(
                size: reciente ? 14 : 12.5,
                color: reciente ? AppColors.text : AppColors.silver,
                weight: FontWeight.w700,
                height: 1.38,
              ),
            ),
          ),
        ]),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 34,
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Tx(reloj, style: AppTheme.stat(size: 10.5, color: AppColors.muted)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 2, right: 7),
          child: Icon(icono, size: reciente ? 14 : 12, color: color),
        ),
        Expanded(
          child: Tx(
            l.texto,
            style: AppTheme.body(
              size: reciente ? 13.5 : 12.5,
              color: reciente ? (motor || l.tipo == TipoDeLinea.golpe ? AppColors.text : AppColors.silver) : AppColors.muted,
              weight: motor && reciente ? FontWeight.w600 : FontWeight.w400,
              height: 1.38,
            ),
          ),
        ),
      ]),
    );
  }

  Widget _narracion() {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      itemCount: playByPlay.length,
      itemBuilder: (_, i) {
        final item = playByPlay[i];
        final String texto = item['text'] as String;
        if (item['isRound'] as bool? ?? false) return _separadorAsalto(texto);
        final Object? minuto = item['minuto'];
        if (minuto is _Minuto) {
          return KeyedSubtree(
            key: ValueKey<int>(item['id'] as int),
            child: _bloqueDelMinuto(minuto,
                fuerte: item['fuerte'] as Color?,
                color: item['color'] as Color? ?? AppColors.silver,
                destacado: item['isHighlight'] as bool? ?? false,
                reciente: i == 0,
                visibles: item['id'] == _goteandoId ? _lineasVistas : null),
          );
        }
        return _evento(
          texto,
          item['color'] as Color? ?? AppColors.silver,
          item['icon'] as IconData? ?? Icons.mic,
          destacado: item['isHighlight'] as bool? ?? false,
          reciente: i == 0,
        );
      },
    );
  }

  /// La pelea en 2D y, debajo, lo último que se ha contado.
  /// Lo que medirá el dibujo en 2D, antes de que exista: la última vez que se
  /// pintó, o lo que deja la pantalla de la pelea.
  Size _escenaEn2D(BuildContext context) {
    final Size pantalla = MediaQuery.sizeOf(context);
    return Combate2D.tamanoDe(pantalla) ?? Size(pantalla.width, (pantalla.height - 420).clamp(120.0, 620.0));
  }

  Widget _vista2D() {
    String texto = '';
    Color color = AppColors.silver;
    for (final Map<String, dynamic> item in playByPlay) {
      if (item['isRound'] as bool? ?? false) continue;
      final Object? m = item['minuto'];
      if (m is _Minuto) {
        final LineaDelMinuto? l = m.lineas.where((l) => l.tipo == TipoDeLinea.motor).lastOrNull ?? m.lineas.lastOrNull;
        texto = l?.texto ?? item['text'] as String;
        color = item['fuerte'] as Color? ?? AppColors.silver;
      } else {
        texto = item['text'] as String;
      }
      break;
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Expanded(
        child: Stack(fit: StackFit.expand, children: [
          Combate2D(
            key: _dibujo2D,
            deporte: _deporte,
            tramo: _tramo,
            yo: widget.playerFighter.name,
            rival: widget.opponentFighter.name,
            velocidad: _velocidad == 2 ? 2.2 : 1,
            alVer: _tramoVisto,
            recinto: widget.recinto,
            alSumar: (l) => _vivo.value = l,
            alEmpezar: _anunciar,
            alResolver: _resolver,
            cansancio: [sinAireDe(_mk.saludA[3]), sinAireDe(_mk.saludB[3])],
            sangra: [_mk.isBleedingA, _mk.isBleedingB],
          ),
          if (_rotulo case final r?) _vistaRotulo(r, arriba: true),
          // En el descanso, encima del dibujo, que está quieto: qué ha salido de
          // lo que mandaste (y, antes de salir, con qué plan vas). Ahí no le
          // quita alto a nada en los móviles bajos.
          if (_consejoPendiente && !_mk.isFinished) _vistaParte(),
        ]),
      ),
      SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
          child: Center(
            // Mientras se dibuja, lo que se está viendo; al acabar, lo que se
            // cuenta del minuto.
            child: ValueListenableBuilder<String>(
              valueListenable: _seVe,
              builder: (_, ahora, _) {
                final bool enVivo = _porContar2D != null && ahora.isNotEmpty;
                return Tx(enVivo ? ahora : texto,
                    key: const Key('pieDel2D'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTheme.body(
                        size: 12.5,
                        color: enVivo ? AppColors.silver : color,
                        weight: enVivo || color == AppColors.silver ? FontWeight.w400 : FontWeight.w700,
                        height: 1.3));
              },
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _vistaParte() {
    final List<String> lineas =
        engine.asaltos.isEmpty ? [if (widget.plan != null) _lineaDelPlan(widget.plan!)] : _parte;
    if (lineas.isEmpty) return const SizedBox.shrink();
    return Positioned(
      left: 8,
      right: 8,
      bottom: 4,
      child: IgnorePointer(
        child: Container(
          key: const Key('parteDelAsalto'),
          color: AppColors.surface.withValues(alpha: 0.92),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.flag_outlined, size: 14, color: AppColors.gold),
            const SizedBox(width: 6),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                for (final String linea in lineas)
                  Tx(linea,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.body(size: 11.5, color: AppColors.gold, height: 1.25)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  /// Lo que de verdad hace cada táctica en el motor, en una línea.
  static String _queHace(Tactic t) => switch (t) {
        Tactic.seekKnockout => 'Pegas más fuerte, pero te cansas antes y te abres.',
        Tactic.takedownHeavy => 'Buscas llevarle al suelo. De pie te descubres un poco.',
        Tactic.keepDistance => 'Te cogen menos, pero pegas más flojo.',
        _ => 'Un poco de todo, sin arriesgar de más.',
      };

  Widget _botonTactica(Tactic tactica, IconData icono, String etiqueta) => BotonDeTactica(
        icono: icono,
        etiqueta: etiqueta,
        elegida: playerTactic == tactica,
        // Lo que te saldrá, con tus números contra los suyos.
        mando: tactica == Tactic.balanced
            ? null
            : engine.mandoDelPlan(widget.playerFighter, widget.opponentFighter, tactica),
        onTap: () => setState(() => playerTactic = tactica),
      );

  /// El minuto de descanso: qué se dice en la esquina.
  Widget _panelDescanso() {
    final ConsejoDeEsquina sugerido = _consejoSugerido;
    final bool entrenas = widget.entrenador != null;
    final bool vestuario = engine.asaltos.isEmpty;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Tx(
          vestuario
              ? (entrenas ? 'VESTUARIO · ¿QUÉ LE DICES ANTES DE SALIR?' : 'VESTUARIO · ¿CÓMO SALES?')
              : (entrenas ? 'DESCANSO · ¿QUÉ LE DICES?' : 'DESCANSO · ¿QUÉ HACES ESTE ASALTO?'),
          style: AppTheme.label(size: 9.5, color: AppColors.gold)),
      const SizedBox(height: 6),
      Row(children: [
        _botonConsejo(ConsejoDeEsquina.respira, Icons.air, sugerido),
        const SizedBox(width: 6),
        _botonConsejo(ConsejoDeEsquina.presion, Icons.local_fire_department, sugerido),
        const SizedBox(width: 6),
        _botonConsejo(ConsejoDeEsquina.cuidado, Icons.shield_outlined, sugerido),
        const SizedBox(width: 6),
        _botonConsejo(ConsejoDeEsquina.ajuste, Icons.psychology_outlined, sugerido),
        // En la misma fila: a 640 dp de alto, una fila más no cabe.
        if (_cutmanDisponible && AdService.hayRecompensado && !Tutorial.instancia.activo) ...[
          const SizedBox(width: 6),
          _botonCutman(),
        ],
      ]),
      const SizedBox(height: 5),
      Tx('Tu esquina sugiere ${nombreDelConsejo(sugerido).toLowerCase()}: ${descripcionDelConsejo(sugerido)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.body(size: 11, color: AppColors.muted)),
    ]);
  }

  String _lineaDelPlan(PlanDePelea p) => '${traducir('Plan del campamento')}: ${traducir(nombreDelPlan(p))}.';

  /// El cutman de élite, con anuncio: un botón estrecho al lado de los consejos.
  Widget _botonCutman() {
    return SizedBox(
      width: 58,
      child: Pressable(
        key: const Key('cutmanDeElite'),
        sonido: Sfx.select,
        onTap: () {
          _pararAuto();
          AdService.showRewarded(
            context,
            preguntar: true,
            title: 'Cutman de élite',
            description: 'El mejor cutman del circuito entra en tu esquina este descanso: cierra el corte, baja la '
                'hinchazón y te da aire. Una vez por pelea.',
            rewardLabel: 'Corte cerrado y más aire',
            onRewarded: () {
              if (mounted) _llamarAlCutman();
            },
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: ShapeDecoration(
            color: AppColors.gold.withValues(alpha: 0.12),
            shape: CorteBorder(cut: AppCut.small, side: const BorderSide(color: AppColors.gold)),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Compras.vip ? Icons.healing : Icons.play_circle_outline, color: AppColors.gold, size: 17),
            const SizedBox(height: 3),
            Tx('CUTMAN',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 10.5, color: AppColors.gold)),
          ]),
        ),
      ),
    );
  }

  Widget _botonConsejo(ConsejoDeEsquina c, IconData icono, ConsejoDeEsquina sugerido) =>
      BotonDeConsejo(c, icono: icono, sugerido: c == sugerido, onTap: () => _darConsejo(c));

  Widget _mandos() {
    // Saliendo el último minuto, aún no se sabe que se ha acabado.
    final bool acabada = _mk.isFinished;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (!acabada && _consejoPendiente) ...[
          TutorialAncla(AnclaTutorial.esquina, child: _panelDescanso()),
          const SizedBox(height: 8),
        ],
        if (!acabada) ...[
          TutorialAncla(
            AnclaTutorial.tacticas,
            child: Row(children: [
              _botonTactica(Tactic.balanced, Icons.balance, 'EQUILIBRIO'),
              const SizedBox(width: 6),
              _botonTactica(Tactic.seekKnockout, Icons.local_fire_department, 'PRESIÓN'),
              const SizedBox(width: 6),
              if (!widget.boxeo) ...[
                _botonTactica(Tactic.takedownHeavy, Icons.sports_kabaddi, 'DERRIBO'),
                const SizedBox(width: 6),
              ],
              _botonTactica(Tactic.keepDistance, Icons.open_with, 'DISTANCIA'),
            ]),
          ),
          // Qué hace la elegida. En el descanso manda lo de la esquina.
          if (!_consejoPendiente) ...[
            const SizedBox(height: 5),
            Tx(_queHace(playerTactic),
                key: const Key('queHaceLaTactica'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 11, color: AppColors.muted)),
          ],
          const SizedBox(height: 8),
        ],
        TutorialAncla(
          AnclaTutorial.mandos,
          child: Row(children: [
            Expanded(
              child: CtaButton(
                key: const Key('avanzar'),
                label: acabada ? 'Ver el resultado' : (_autoModo != 0 ? 'Pausa' : 'Avanzar'),
                icon: acabada ? null : (_autoModo != 0 ? Icons.pause : Icons.play_arrow),
                siguiente: acabada,
                sonido: Sfx.tick,
                onPressed: acabada ? () => Navigator.pop(context, engine) : _avanzar,
              ),
            ),
            if (!acabada) ...[const SizedBox(width: 8), BotonDeVelocidad(velocidad: _velocidad, onTap: _cambiarVelocidad)],
          ]),
        ),
      ]),
    );
  }

  /// El cartel antes de la campana: el momento en que se mira al rival.
  Widget _cartelPresentacion() {
    final Fighter tu = widget.playerFighter;
    final Fighter rival = widget.opponentFighter;
    final String? esquina = widget.cornerman?.name;
    final String? arbitro = widget.referee?.name;
    return Positioned.fill(
      child: FondoMarca(
        foco: const Alignment(0, -0.25),
        noche: true,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Pressable(
                  onTap: _salir,
                  child: const Padding(
                    padding: EdgeInsets.all(10),
                    child: Icon(Icons.arrow_back, color: Colors.white, size: 22),
                  ),
                ),
              ),
              const Spacer(),
              if (MediaQuery.sizeOf(context).height > 700) ...[
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: TituloMarca('CARA A CARA', size: 46, color: AppColors.gold, maxLines: 1),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              FightPoster(tu: tu, rival: rival, cabecera: widget.cartel, grande: 29),
              const SizedBox(height: 10),
              TutorialAncla(
                AnclaTutorial.comparativa,
                // Cristal sobre el pabellón, con el filo de oro de la marca.
                child: OctaCard(
                  padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                  margin: EdgeInsets.zero,
                  color: Colors.black.withValues(alpha: 0.55),
                  border: AppColors.gold.withValues(alpha: 0.45),
                  child: TaleOfTheTape(
                      tu: tu, rival: rival, pesoTu: widget.pesos?.tu, pesoRival: widget.pesos?.rival, dePie: widget.boxeo),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
                if (esquina != null) TagChip('Esquina: $esquina', icono: Icons.support_agent),
                if (arbitro != null) TagChip('Árbitro: $arbitro', icono: Icons.gavel),
              ]),
              const Spacer(flex: 2),
              TutorialAncla(
                AnclaTutorial.campana,
                child: CtaButton(
                  label: 'Que suene la campana',
                  icon: Icons.notifications_active,
                  sonido: Sfx.bell,
                  color: AppColors.oroLogo,
                  onColor: Marca.tinta,
                  onPressed: () async {
                    if (_saliendoALaJaula) return;
                    _saliendoALaJaula = true;
                    Haptics.confirma();
                    widget.alSonarCampana?.call();
                    _alVestuario();
                    if (widget.salida case final SalidaDelVestuario s) {
                      playerTactic = s.tactica;
                      _darConsejo(s.consejo);
                    }
                    if (widget.conSalida && hayCinematicas(context)) {
                      final Fighter yo = widget.playerFighter;
                      await verCine(
                          context,
                          Cine(
                            tipo: TipoDeCine.salida,
                            nombre: yo.name,
                            apodo: yo.nickname,
                            rival: widget.opponentFighter.name,
                            apodoRival: widget.opponentFighter.nickname,
                            recordRival: widget.deporte == null
                                ? '${widget.opponentFighter.wins}-${widget.opponentFighter.losses}-${widget.opponentFighter.draws}'
                                : '',
                            detalle: widget.cartel,
                            record: widget.deporte == null ? '${yo.wins}-${yo.losses}-${yo.draws}' : '',
                            deporte: _deporte,
                            porTitulo: widget.porTitulo,
                            bandera: (widget.estilo?.bandera ?? false) ? widget.pais : '',
                            capucha: widget.estilo?.capucha ?? false,
                            efecto: widget.estilo?.efecto ?? EfectoDeSalida.deSiempre,
                            camiseta: (widget.estilo?.enVenta ?? false) ? widget.estilo!.colorDeCamiseta : -1,
                            publico: publicoConTuCamiseta(yo.socialMediaFollowers),
                          ));
                      if (!mounted) return;
                    }
                    setState(() => _presentacion = false);
                  },
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _vistaRotulo(_Rotulo r, {bool arriba = false}) =>
      RotuloDeRetransmision(icono: r.icono, titulo: r.titulo, detalle: r.detalle, color: r.color, clave: r, arriba: arriba);

  /// El final: método enorme y ganador.
  Widget _vistaTelon() {
    final Fighter? ganador = engine.fightWinner;
    final bool tuya = engine.wonBy(widget.playerFighter);
    // A los puntos, quién gana no se dice hasta que se leen las tarjetas.
    final bool aLosPuntos = engine.winMethod == 'DEC' || engine.winMethod == 'DRAW';
    final String detalle = aLosPuntos
        ? 'Lo deciden los jueces'
        : ganador == null
            ? 'Ningún peleador se lleva el combate'
            : switch (engine.winMethod) {
                // Sin golpe final hay que decir por qué se ha parado.
                'TKO (Cortes)' => tuya ? 'Ganas tú: el médico lo para por los cortes' : 'El médico lo para por los cortes',
                'TKO (Lesión)' => tuya ? 'Ganas tú: parada por lesión' : 'Parada por lesión',
                'TKO (Toalla)' => tuya ? 'Ganas tú: tiran la toalla' : 'Se tira la toalla',
                _ => tuya ? 'Ganas el combate' : 'Gana el combate',
              };
    return TelonDeFinal(
      texto: _telonTexto,
      color: _telonColor,
      ganador: aLosPuntos ? null : (ganador?.name.toUpperCase() ?? 'COMBATE IGUALADO'),
      detalle: detalle,
      boton: TutorialAncla(
        AnclaTutorial.resultado,
        child: CtaButton(label: 'Ver el resultado', siguiente: true, onPressed: () => Navigator.pop(context, engine)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _mk = _marcadorAhora();
    _informarAlTutorial();
    String estado = '';
    Color estadoColor = AppColors.gold;
    switch (_mk.currentState) {
      case FightState.clinch:
        estado = 'CLINCH';
      case FightState.groundGuard:
        estado = 'GUARDIA';
      case FightState.groundSideControl:
        estado = 'CONTROL LATERAL';
        estadoColor = AppColors.warning;
      case FightState.groundMount:
        estado = 'MONTADA';
        estadoColor = AppColors.danger;
      case FightState.groundBack:
        estado = 'ESPALDA';
        estadoColor = AppColors.danger;
      default:
        break;
    }

    return PopScope(
      canPop: false,
      // Sin esto, el botón atrás de Android cerraba la pelea sin devolver el
      // motor: la derrota no contaba y el combate seguía programado.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _salir();
      },
      child: AnimatedBuilder(
        animation: _temblor,
        builder: (_, hijo) {
          final double v = _temblor.value;
          final double dx = v == 0 || v == 1 ? 0 : sin(v * pi * 6) * 7 * (1 - v);
          return Transform.translate(offset: Offset(dx, 0), child: hijo);
        },
        // En su capa: el temblor mueve la pantalla ya pintada, no la repinta
        // entera en cada fotograma.
        child: RepaintBoundary(
          child: Scaffold(
          backgroundColor: AppColors.bg,
          body: Stack(children: [
            // El calentamiento va al fondo de todo y tapado por el color de la
            // pantalla: el cartel de presentación deja ver lo de debajo, y en
            // la web se veía un instante a través de él.
            if (_calentando && _presentacion)
              Positioned.fill(
                child: ExcludeSemantics(
                  child: IgnorePointer(
                    child: Stack(children: [
                      const Positioned.fill(child: ResumenAnimado.paraCalentar()),
                      _vistaRotulo(_Rotulo(Icons.flash_on, 'KNOCKDOWN', t('refCounts'), AppColors.gold)),
                      const Positioned.fill(child: ColoredBox(color: AppColors.bg)),
                    ]),
                  ),
                ),
              ),
            SafeArea(
              // Cada bloque en su capa: una línea nueva del relato, el botón que
              // se pulsa o el rótulo no repintan el marcador, ni al revés.
              child: Column(children: [
                RepaintBoundary(
                  child: Column(children: [
                    _franjaSuperior(estado, estadoColor),
                    TutorialAncla(AnclaTutorial.marcador, child: _marcador()),
                    if (_mk.asaltos > 0) _tiraEsquina(),
                  ]),
                ),
                Expanded(child: TutorialAncla(AnclaTutorial.relato, child: RepaintBoundary(child: _en2D ? _vista2D() : _narracion()))),
                RepaintBoundary(child: _mandos()),
              ]),
            ),
            _vistaFogonazo(),
            if (_rotulo != null && !_en2D) _vistaRotulo(_rotulo!),
            if (_telon) _vistaTelon(),
            if (_presentacion) _cartelPresentacion(),
          ]),
          ),
        ),
      ),
    );
  }
}

/// Lo que enseña el marcador de la pelea. Mientras un minuto sale línea a
/// línea, se enseña el de antes de ese minuto: si no, las caídas, los golpes
/// y el final se sabrían antes de leerlos.
class _Marcador {
  final int strikesA, strikesB, sigStrikesA, sigStrikesB, takedownsA, takedownsB, knockdownsA, knockdownsB;
  final int liveScoreA, liveScoreB, currentRound, currentMinute, maxRounds, minutosPorAsalto;
  final double momentumA;
  final bool isFinished, isBleedingA, isBleedingB;
  final FightState currentState;

  /// Cuántos asaltos se han cerrado (la tira de tu esquina).
  final int asaltos;

  /// Cabeza, cuerpo, piernas y cardio de cada uno (0-100).
  final List<double> saludA, saludB;

  _Marcador.de(FightEngine e, Fighter a, Fighter b)
      : strikesA = e.strikesA,
        strikesB = e.strikesB,
        sigStrikesA = e.sigStrikesA,
        sigStrikesB = e.sigStrikesB,
        takedownsA = e.takedownsA,
        takedownsB = e.takedownsB,
        knockdownsA = e.knockdownsA,
        knockdownsB = e.knockdownsB,
        liveScoreA = e.liveScoreA,
        liveScoreB = e.liveScoreB,
        currentRound = e.currentRound,
        currentMinute = e.currentMinute,
        maxRounds = e.maxRounds,
        minutosPorAsalto = e.minutosPorAsalto,
        momentumA = e.momentumA,
        isFinished = e.isFinished,
        isBleedingA = e.isBleedingA,
        isBleedingB = e.isBleedingB,
        currentState = e.currentState,
        asaltos = e.asaltos.length,
        saludA = [a.currentHeadHealth, a.currentBodyHealth, a.currentLegHealth, a.currentStamina],
        saludB = [b.currentHeadHealth, b.currentBodyHealth, b.currentLegHealth, b.currentStamina];
}

/// Un minuto de la pelea en la narración: su asalto, su número y lo que pasó.
class _Minuto {
  final int asalto;
  final int numero;
  final List<LineaDelMinuto> lineas;

  const _Minuto(this.asalto, this.numero, this.lineas);
}

/// Lo que dice el rótulo de la retransmisión.
class _Rotulo {
  final IconData icono;
  final String titulo;
  final String? detalle;
  final Color color;

  const _Rotulo(this.icono, this.titulo, this.detalle, this.color);
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE AJUSTES (una app del móvil, y un engranaje en el menú)
// ═══════════════════════════════════════════════════════════════════════════
class SettingsScreen extends StatefulWidget {
  /// Avisa a quien la abrió: el idioma también hay que repintarlo detrás.
  final VoidCallback? alCambiarIdioma;

  /// Vuelve a lanzar el tutorial guiado. Solo dentro de una carrera.
  final VoidCallback? alRepetirTutorial;

  /// Guarda y vuelve al menú. Solo dentro de una partida.
  final Future<void> Function()? alSalirAlMenu;

  /// La partida abierta: su realismo se cambia desde aquí.
  final Manager? partida;

  const SettingsScreen({super.key, this.alCambiarIdioma, this.alRepetirTutorial, this.alSalirAlMenu, this.partida});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Guarda y vuelve a abrir la partida: los nombres de los paquetes se ponen al
  /// cargarla.
  Future<void> _recargarPartida() async {
    final nav = Navigator.of(context, rootNavigator: true);
    await widget.alSalirAlMenu!();
    final Manager? m = await SaveGame.load();
    if (m == null) return;
    await nav.pushAndRemoveUntil(MaterialPageRoute<void>(builder: (_) => pantallaDeLaPartida(m)), (_) => false);
  }

  // Solo los idiomas con la prosa terminada. Ver kIdiomas en app_lang.dart.
  static const _idiomas = [('es', 'Español'), ('en', 'English'), ('pt', 'Português')];

  Widget _interruptor(String titulo, String detalle, bool valor, ValueChanged<bool> alCambiar) {
    return OctaCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Tx(titulo, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w500)),
            Tx(detalle, style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
        Interruptor(value: valor, onChanged: alCambiar),
      ]),
    );
  }

  /// La pelea entera en 2D, el texto con los mejores momentos en vídeo, o
  /// solo el texto.
  Widget _comoVerLasPeleas() {
    final bool solo = !AppPrefs.peleaEn2D && AppPrefs.soloTexto;
    Future<void> elegir(bool en2d, [bool sinDibujos = false]) async {
      await AppPrefs.setSoloTexto(sinDibujos);
      await AppPrefs.setPeleaEn2D(en2d);
      if (mounted) setState(() {});
    }

    return OctaCard(
      key: const Key('comoVerLasPeleas'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx('Cómo ver las peleas', style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w500)),
        Tx(
            AppPrefs.peleaEn2D
                ? 'La pelea entera animada en 2D, de principio a fin.'
                : solo
                    ? 'La pelea contada en texto, sin dibujos ni vídeos.'
                    : 'La pelea contada en texto, con los mejores momentos en vídeo.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChipCinta('Todo en 2D', key: const Key('peleasEn2D'), icono: Icons.movie_outlined, elegida: AppPrefs.peleaEn2D, onTap: () => elegir(true)),
          ChipCinta('Texto y momentos', key: const Key('peleasEnTexto'), icono: Icons.ondemand_video, elegida: !AppPrefs.peleaEn2D && !solo, onTap: () => elegir(false)),
          ChipCinta('Solo texto', key: const Key('peleasSoloTexto'), icono: Icons.notes, elegida: solo, onTap: () => elegir(false, true)),
        ]),
      ]),
    );
  }

  /// Cómo se ven los momentos clave de la pelea: luchadores en 3D (lo de
  /// salida) o el dibujo de siempre.
  Widget _comoVerLosMomentos() {
    Future<void> elegir(bool en3d) async {
      if (AppPrefs.peleas3d == en3d) return;
      await AppPrefs.setPeleas3d(en3d);
      if (mounted) setState(() {});
    }

    return OctaCard(
      key: const Key('comoVerLosMomentos'),
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Tx('Momentos de la pelea', style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w500)),
        Tx(
            AppPrefs.peleas3d
                ? 'Luchadores realistas en 3D, con su jaula y su público.'
                : 'El dibujo de siempre: más ligero en móviles antiguos.',
            style: AppTheme.body(size: 12, color: AppColors.muted)),
        const SizedBox(height: 10),
        Row(children: [
          ChipCinta('3D', key: const Key('momentos3d'), icono: Icons.view_in_ar, elegida: AppPrefs.peleas3d, onTap: () => elegir(true)),
          const SizedBox(width: 8),
          ChipCinta('2D', key: const Key('momentos2d'), icono: Icons.brush_outlined, elegida: !AppPrefs.peleas3d, onTap: () => elegir(false)),
        ]),
      ]),
    );
  }

  String _detallePaquetes() {
    final activos = ServicioPaquetes.instancia.paquetes.where((p) => p.activo).toList();
    if (activos.isEmpty) return 'Nombres que comparte la comunidad.';
    if (activos.length == 1) return 'Activo: ${activos.first.paquete.nombre}';
    return '${activos.length} paquetes activos';
  }

  Widget _fila(String titulo, IconData icono, VoidCallback alTocar, {String? detalle, Color? colorDetalle}) {
    return FilaLinea(
      titulo: titulo,
      detalle: detalle,
      icono: icono,
      colorDetalle: colorDetalle,
      onTap: alTocar,
    );
  }

  void _showLegal(String titleKey, String bodyKey) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Tx(t(titleKey).toUpperCase(), style: AppTheme.display(size: 20)),
        content: Tx(t(bodyKey), style: AppTheme.body(size: 13.5, height: 1.55)),
        actions: [BotonesDeDialogo(si: 'OK', alSi: () => Navigator.pop(ctx))],
      ),
    );
  }

  /// Los últimos errores, para poder verlos en el móvil sin conectarlo a nada.
  Future<void> _verRegistro() async {
    final entradas = await CrashLog.readAll();
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        scrollable: true,
        title: Tx('REGISTRO DE ERRORES', style: AppTheme.display(size: 20)),
        content: entradas.isEmpty
            ? Tx('No se ha registrado ningún error.', style: AppTheme.body(size: 13.5))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                for (final e in entradas.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Tx(e.time.toLocal().toString().substring(0, 16),
                          style: AppTheme.label(size: 10)),
                      const SizedBox(height: 2),
                      Tx(e.message, style: AppTheme.body(size: 12.5, color: AppColors.text)),
                    ]),
                  ),
              ]),
        actions: [
          if (entradas.isNotEmpty)
            BotonesDeDialogo(
              no: 'Cerrar',
              alNo: () => Navigator.pop(ctx),
              si: 'Vaciar',
              peligro: true,
              alSi: () async {
                await CrashLog.clear();
                if (ctx.mounted) Navigator.pop(ctx);
              },
            )
          else
            BotonesDeDialogo(si: 'Cerrar', alSi: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  Future<void> _borrarPartida() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Tx(t('deleteSaveQ').toUpperCase(), style: AppTheme.display(size: 22, color: AppColors.danger)),
        content: Tx(t('deleteSaveWarn'), style: AppTheme.body(size: 14, height: 1.45)),
        actions: [
          BotonesDeDialogo(
            no: t('cancel2'),
            alNo: () => Navigator.pop(ctx, false),
            si: 'Borrar',
            peligro: true,
            alSi: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await SaveGame.delete();
    await AppPrefs.olvidarTutorial();
    if (!mounted) return;
    // Hay que tirar toda la pila: la primera ruta es la propia carrera, y
    // quedarse en ella hacía que el autoguardado la volviera a crear.
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainMenuScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color tinta = AppTheme.skin.ink;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.silver, size: 20),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: Tx('AJUSTES', style: AppTheme.display(size: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.partida case final Manager m) ...[
              AppTheme.sectionHeader('Tu partida'),
              FilaLinea(
                key: const Key('abrirRealismo'),
                titulo: 'Realismo',
                detalle: tituloDelRealismo(m.opciones.realismo),
                icono: Icons.tune,
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => RealismoScreen(config: m.opciones.realismo, hoy: (m.year, m.month))))
                    .then((_) {
                  if (mounted) setState(() {});
                }),
              ),
            ],
            AppTheme.sectionHeader('Idioma'),
            for (final (codigo, nombre) in _idiomas)
              OctaCard(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                color: appLang == codigo ? tinta.withValues(alpha: 0.1) : null,
                border: appLang == codigo ? tinta : null,
                onTap: () async {
                  await setLang(codigo);
                  widget.alCambiarIdioma?.call();
                  if (mounted) setState(() {});
                },
                child: Row(children: [
                  Tx(codigo.toUpperCase(), style: AppTheme.display(size: 15, color: appLang == codigo ? tinta : AppColors.muted)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Tx(nombre,
                        style: AppTheme.body(
                            size: 14,
                            color: appLang == codigo ? AppColors.text : AppColors.silver,
                            weight: FontWeight.w500)),
                  ),
                  if (appLang == codigo) Icon(Icons.check_circle, color: tinta, size: 18),
                ]),
              ),
            const SizedBox(height: 10),
            AppTheme.sectionHeader('Sonido y movimiento'),
            _interruptor('Sonido', 'Golpes, avisos y público.', AppPrefs.sonido, (v) async {
              await AppPrefs.setSonido(v);
              if (mounted) setState(() {});
            }),
            _interruptor('Vibración', 'Al confirmar, al ganar y en los grandes golpes.', AppPrefs.vibracion, (v) async {
              await AppPrefs.setVibracion(v);
              if (v) Haptics.confirma();
              if (mounted) setState(() {});
            }),
            _interruptor('Animaciones', 'Apagadas, todo aparece ya colocado.', AppPrefs.animaciones, (v) async {
              await AppPrefs.setAnimaciones(v);
              if (mounted) setState(() {});
            }),
            _interruptor('Cinemáticas', 'La salida, el cinturón y los momentos grandes, como una escena.',
                AppPrefs.cinematicas, (v) async {
              await AppPrefs.setCinematicas(v);
              if (mounted) setState(() {});
            }),
            _interruptor('Vestuario', 'La charla y el estudio del rival antes de salir a pelear.', AppPrefs.vestuario, (v) async {
              await AppPrefs.setVestuario(v);
              if (mounted) setState(() {});
            }),
            _comoVerLasPeleas(),
            if (AppPrefs.hay3d) _comoVerLosMomentos(),
            if (widget.alRepetirTutorial != null) ...[
              const SizedBox(height: 4),
              GhostButton(
                key: const Key('repetirTutorial'),
                label: 'Tutorial guiado',
                icon: Icons.school_outlined,
                onPressed: widget.alRepetirTutorial,
              ),
            ],
            if (widget.alSalirAlMenu != null) ...[
              const SizedBox(height: 8),
              GhostButton(
                key: const Key('salirAlMenu'),
                label: 'Guardar y salir al menú',
                icon: Icons.logout,
                onPressed: () async {
                  await widget.alSalirAlMenu!();
                  if (!context.mounted) return;
                  Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                      MaterialPageRoute<void>(builder: (_) => const MainMenuScreen()), (_) => false);
                },
              ),
            ],
            const SizedBox(height: 10),
            AppTheme.sectionHeader('Compras'),
            GhostButton(
              key: const Key('restaurarComprasAjustes'),
              label: 'Restaurar compras',
              icon: Icons.restore,
              onPressed: Compras.instancia.disponible
                  ? () async {
                      await Compras.instancia.restaurar();
                      if (!context.mounted) return;
                      avisar(context, Compras.instancia.aviso);
                    }
                  : null,
            ),
            const SizedBox(height: 10),
            AppTheme.sectionHeader('Editor de nombres'),
            _fila(
              t('renameLeaguesFighters'),
              Icons.drive_file_rename_outline,
              () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const NameEditorScreen()));
                if (mounted) setState(() {});
              },
              detalle: NameOverrides.hayAlguno
                  ? '${NameOverrides.cuantos} nombres cambiados en este móvil'
                  : 'Pon los nombres que quieras. Solo en tu móvil.',
              colorDetalle: NameOverrides.hayAlguno ? AppColors.gold : null,
            ),
            _fila(
              'Paquetes de la comunidad',
              Icons.inventory_2_outlined,
              () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PaquetesScreen(alAplicar: widget.alSalirAlMenu == null ? null : _recargarPartida)));
                if (mounted) setState(() {});
              },
              detalle: _detallePaquetes(),
              colorDetalle: ServicioPaquetes.instancia.paquetes.any((p) => p.activo) ? AppColors.gold : null,
            ),
            const SizedBox(height: 10),
            AppTheme.sectionHeader('Sobre el juego'),
            _fila('Política de privacidad', Icons.privacy_tip_outlined, () => _showLegal('privacyTitle', 'privacyBody')),
            _fila('Términos de uso', Icons.gavel_outlined, () => _showLegal('terms', 'termsBody')),
            _fila(
              'Licencias open source',
              Icons.code_outlined,
              () => showLicensePage(
                context: context,
                applicationName: kNombreDelJuego,
                useRootNavigator: true,
              ),
            ),
            _fila('Registro de errores', Icons.bug_report_outlined, _verRegistro),
            FutureBuilder<bool>(
              future: AdService.opcionesPrivacidadRequeridas(),
              builder: (_, snap) => snap.data == true
                  ? _fila('Opciones de privacidad de anuncios', Icons.tune, AdService.abrirOpcionesPrivacidad)
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 10),
            AppTheme.sectionHeader('Zona de peligro', color: AppColors.danger),
            OctaCard(
              margin: EdgeInsets.zero,
              color: AppColors.danger.withValues(alpha: 0.06),
              border: AppColors.danger.withValues(alpha: 0.35),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Tx('Elimina todos los datos de tu carrera. No se puede deshacer.',
                    style: AppTheme.body(size: 13)),
                const SizedBox(height: 12),
                GhostButton(
                  label: t('deleteSave'),
                  icon: Icons.delete_forever_outlined,
                  color: AppColors.danger,
                  onPressed: _borrarPartida,
                ),
              ]),
            ),
            const SizedBox(height: 22),
            const Center(child: LogoDelNombre(ancho: 150)),
            const SizedBox(height: 4),
            Center(child: Tx('1.0.0', style: AppTheme.body(size: 11.5, color: AppColors.faint))),
          ],
        ),
      ),
    );
  }
}

/// Los países que se pueden elegir.
const List<String> kNacionalidades = [
 'España','Brasil','EE.UU.','Rusia','Japón','Corea del Sur',
 'Polonia','Reino Unido','Rep. Checa','Irlanda','México','Kazajistán',
 'Georgia','Francia','Australia','Canadá','Daguestán','Chechenya',
  ];
