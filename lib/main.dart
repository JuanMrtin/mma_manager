import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'fighter.dart';
import 'fight_engine.dart';
import 'judges.dart';
import 'manager.dart';
import 'home_screen.dart';
import 'fighter_database.dart';
import 'save_game.dart';
import 'shop.dart';
import 'widgets/mma_fighter_card.dart';
import 'retirement_screen.dart';
import 'name_overrides.dart';
import 'name_editor_screen.dart';
import 'dart:ui' as ui;
import 'app_lang.dart';
import 'app_prefs.dart';
import 'crash_log.dart';
import 'theme/app_theme.dart';
import 'theme/promo_skin.dart';
import 'sfx_service.dart';
import 'widgets/anim.dart';
import 'widgets/glow_bar.dart';
import 'widgets/kit.dart';
import 'widgets/sfx_hooks.dart';
// ═══════════════════════════════════════════════════════════════════════════
// SISTEMA DE ANUNCIOS — AdMob placeholder
// INSTRUCCIONES PARA INTEGRAR TUS IDS REALES:
//   1. Añade google_mobile_ads: ^5.x.x en pubspec.yaml
//   2. Configura AndroidManifest.xml con tu ca-app-pub-XXXX~YYYY
//   3. Sustituye los IDs de prueba por tus IDs reales en AdIds
//   4. Descomenta las llamadas reales en AdService (marcadas con [REAL])
// ═══════════════════════════════════════════════════════════════════════════

// ── IDs de anuncio — CAMBIA ESTOS POR LOS TUYOS ─────────────────────────
class AdIds {
  // IDs de prueba de Google (funcionan sin cuenta AdMob)
  // [REAL] Sustituye por tus IDs de producción de AdMob
  static const String rewardedAndroid  = 'ca-app-pub-3940256099942544/5224354917'; // [REAL] tu-rewarded-android
  static const String rewardedIos      = 'ca-app-pub-3940256099942544/1712485313'; // [REAL] tu-rewarded-ios
  static const String interstitialAndroid = 'ca-app-pub-3940256099942544/1033173712'; // [REAL] tu-interstitial-android
  static const String interstitialIos  = 'ca-app-pub-3940256099942544/4411468910'; // [REAL] tu-interstitial-ios
  static const String appIdAndroid     = 'ca-app-pub-3940256099942544~3347511713'; // [REAL] tu-app-id-android en AndroidManifest
  static const String appIdIos         = 'ca-app-pub-3940256099942544~1458002511'; // [REAL] tu-app-id-ios en Info.plist
}

// ── Servicio de anuncios ──────────────────────────────────────────────────
class AdService {
  static bool _initialized = false;

  static RewardedAd? _rewardedAd;
  static bool _isRewardedLoading = false;
  static InterstitialAd? _interstitialAd;
  static bool _isInterstitialLoading = false;

  static bool get _soportado => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  static Future<void> initialize() async {
    if (!_soportado) return;
    await _pedirConsentimiento();
    try {
      await MobileAds.instance.initialize();
    } catch (_) {
      return;
    }
    _initialized = true;
    _loadRewardedAd();
    _loadInterstitialAd();
  }

  /// Consentimiento (RGPD/UMP): Google lo exige para servir anuncios en Europa.
  /// Nunca bloquea el arranque: con mala red, se sigue sin él.
  static Future<void> _pedirConsentimiento() async {
    try {
      final hecho = Completer<void>();
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          } catch (_) {}
          if (!hecho.isCompleted) hecho.complete();
        },
        (_) {
          if (!hecho.isCompleted) hecho.complete();
        },
      );
      await hecho.future.timeout(const Duration(seconds: 6), onTimeout: () {});
    } catch (_) {}
  }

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
      await ConsentForm.showPrivacyOptionsForm((_) {});
    } catch (_) {}
  }

  static bool get isInitialized => _initialized;

  static void _loadRewardedAd() {
    if (_isRewardedLoading || _rewardedAd != null) return;
    _isRewardedLoading = true;
    RewardedAd.load(
      adUnitId: Platform.isAndroid ? AdIds.rewardedAndroid : AdIds.rewardedIos,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;
        },
        onAdFailedToLoad: (_) {
          _isRewardedLoading = false;
        },
      ),
    );
  }

  static void _loadInterstitialAd() {
    if (_isInterstitialLoading || _interstitialAd != null) return;
    _isInterstitialLoading = true;
    InterstitialAd.load(
      adUnitId: Platform.isAndroid ? AdIds.interstitialAndroid : AdIds.interstitialIos,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
        },
        onAdFailedToLoad: (_) {
          _isInterstitialLoading = false;
        },
      ),
    );
  }

  /// Vídeo recompensado. Sin anuncio no hay recompensa, con dos excepciones:
  /// en depuración sale una simulación para poder probar el flujo, y si
  /// `imprescindible` es true se concede igual: la falta de un anuncio no puede
  /// dejar una partida bloqueada.
  static Future<void> showRewarded(
    BuildContext context, {
    required String title,
    required String description,
    required String rewardLabel,
    required VoidCallback onRewarded,
    bool imprescindible = false,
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Ahora mismo no hay anuncios disponibles. Prueba más tarde.'),
      ));
    }

    if (_rewardedAd == null) {
      _loadRewardedAd();
      for (int i = 0; i < 6; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_rewardedAd != null) break;
      }
    }

    if (_rewardedAd == null) {
      await sinAnuncio();
      return;
    }

    final completer = Completer<void>();
    bool rewarded = false;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewardedAd();
        if (rewarded) onRewarded();
        if (!completer.isCompleted) completer.complete();
      },
      onAdFailedToShowFullScreenContent: (ad, err) {
        ad.dispose();
        _rewardedAd = null;
        _loadRewardedAd();
        if (!completer.isCompleted) completer.complete();
        sinAnuncio();
      },
    );
    _rewardedAd!.show(onUserEarnedReward: (_, _) { rewarded = true; });
    await completer.future;
  }

  /// Momento del último intersticial mostrado.
  ///
  /// Con solo el dado del 30% y sin tiempo mínimo, dos anuncios podían caer
  /// casi seguidos: medido en emulador, salieron dos en menos de dos minutos
  /// desde crear la partida. Eso espanta al jugador antes de que haya visto
  /// el juego. Pase lo que pase, entre dos intersticiales tienen que pasar
  /// cinco minutos.
  static DateTime? _lastInterstitialAt;
  static const Duration _interstitialCooldown = Duration(minutes: 5);

  static Future<void> showInterstitialIfNeeded(BuildContext context) async {
    final ultimo = _lastInterstitialAt;
    if (ultimo != null &&
        DateTime.now().difference(ultimo) < _interstitialCooldown) {
      return;
    }
    if (Random().nextInt(100) >= 30) return;

    if (_interstitialAd == null) {
      _loadInterstitialAd();
      for (int i = 0; i < 6; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_interstitialAd != null) break;
      }
    }

    if (_interstitialAd == null) return;

    final completer = Completer<void>();
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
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
    _lastInterstitialAt = DateTime.now();
    _interstitialAd!.show();
    await completer.future;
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
                  const Text('ANUNCIO', style: TextStyle(fontFamily: 'Oswald', fontStyle: FontStyle.italic, 
                      color: MmaColors.textMuted, fontSize: 12,
                      fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                  const SizedBox(height: 4),
                  Text(_canClaim ? '¡Completado!' : 'Espera ${remaining}s...',
                      style: TextStyle(
                        color: _canClaim ? MmaColors.cyberCyan : MmaColors.textSecondary,
                        fontSize: 13)),
                ]),
              ),
              const SizedBox(height: 16),
              Text(widget.title, style: const TextStyle(
                  color: MmaColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text(widget.description, textAlign: TextAlign.center,
                  style: const TextStyle(color: MmaColors.textSecondary, fontSize: 12, height: 1.4)),
              const SizedBox(height: 16),
              // Reward badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: ShapeDecoration(color: AppColors.gold.withValues(alpha:0.10), shape: CorteBorder(cut: AppCut.chip, side: BorderSide(color: AppColors.gold.withValues(alpha:0.4)))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.monetization_on, color: AppColors.gold, size: 16),
                  const SizedBox(width: 6),
                  Text(widget.rewardLabel, style: const TextStyle(
                      color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 14)),
                ]),
              ),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('CERRAR', style: TextStyle(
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
                  child: Text(_canClaim ? 'RECLAMAR' : '$remaining s',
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
  // Renombrados locales del jugador: se cargan antes de pintar nada para que
  // el menú y las ligas salgan ya con los nombres que él haya puesto.
  await cargarIdioma();
  await NameOverrides.cargar();
  NameOverrides.aplicarALigas();
  runApp(const MMAManagerApp());
  // Después de arrancar: una red lenta no puede dejar la app en negro.
  unawaited(AdService.initialize());
}

class MMAManagerApp extends StatelessWidget {
  const MMAManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Se reconstruye al cambiar de promotora (repinta la app con sus colores)
    // y al cambiar el ajuste de animaciones.
    return AnimatedBuilder(
      animation: Listenable.merge([PromoSkin.notifier, AppPrefs.cambios]),
      builder: (context, _) => MaterialApp(
        title: 'MMA Manager',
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
              child: child!,
            ),
          );
        },
        home: const MainMenuScreen(),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA PRINCIPAL — Nueva Partida / Continuar
// ═══════════════════════════════════════════════════════════════════════════
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({super.key});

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
  }

  Future<void> _startNewGame() async {
    if (_hasSave) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(t('deleteGame').toUpperCase(), style: AppTheme.display(size: 22, color: AppColors.danger)),
          content: Text('Comenzar una nueva partida borrará tu progreso anterior. Esta acción no se puede deshacer.',
              style: AppTheme.body(size: 14, height: 1.45)),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel'))),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t('deleteConfirm'), style: const TextStyle(color: AppColors.danger)),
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
    setState(() => _loadingGame = false);

    if (manager == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(t('loadError')),
        backgroundColor: AppColors.danger,
      ));
      return;
    }

    // Una carrera retirada no puede volver al dashboard: no avanza y no hay
    // nada que hacer en ella. Se abre directamente el legado.
    if (manager.isRetired) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) =>
                RetirementScreen(resumen: manager.buildCareerSummary())),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => HomeScreen(manager: manager)),
    );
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
    final skin = AppTheme.skin;
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: _loading
          ? Center(child: CircularProgressIndicator(color: skin.primary))
          : Stack(fit: StackFit.expand, children: [
              const CustomPaint(painter: _JaulaPainter()),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 6, 24, 18),
                  child: EntranceFade(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Pressable(
                            onTap: _abrirAjustes,
                            child: const Padding(
                              padding: EdgeInsets.all(10),
                              child: Icon(Icons.settings, color: AppColors.muted, size: 22),
                            ),
                          ),
                        ),
                        const Spacer(flex: 2),
                        _marca(),
                        const Spacer(flex: 3),
                        if (_hasSave && _summary != null) ...[
                          _tarjetaPartida(_summary!),
                          const SizedBox(height: 10),
                          CtaButton(
                            label: _loadingGame ? 'Cargando' : 'Continuar partida',
                            icon: Icons.play_arrow,
                            onPressed: _loadingGame ? null : _loadGame,
                          ),
                          const SizedBox(height: 10),
                          FilaLinea(
                            titulo: 'Nueva partida',
                            detalle: 'Empieza otra carrera desde cero.',
                            icono: Icons.add,
                            margin: EdgeInsets.zero,
                            onTap: _startNewGame,
                          ),
                        ] else
                          CtaButton(label: 'Nueva partida', icon: Icons.play_arrow, onPressed: _startNewGame),
                      ],
                    ),
                  ),
                ),
              ),
            ]),
    );
  }

  Widget _marca() {
    final skin = AppTheme.skin;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('MMA', style: AppTheme.display(size: 118, spacing: 0).copyWith(height: 1.0)),
      Text('MANAGER', style: AppTheme.display(size: 56, spacing: 1, color: skin.ink).copyWith(height: 1.0)),
      const SizedBox(height: 16),
      Row(children: [
        SlashMark(color: skin.primary, width: 54, height: 8),
        const SizedBox(width: 3),
        SlashMark(color: skin.secondary.withValues(alpha: 0.85), width: 22, height: 8),
        const SizedBox(width: 14),
        Flexible(
          child: Text('DEL AMATEUR AL CINTURÓN',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.label(size: 13, color: AppColors.silver)),
        ),
      ]),
    ]);
  }

  Widget _tarjetaPartida(SaveSummary s) {
    return OctaCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        FighterMark(s.fighterName, color: AppTheme.skin.ink, size: 50),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(s.fighterName.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.display(size: 17)),
            const SizedBox(height: 2),
            Text('${s.record}, ${s.leagueName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.body(size: 12.5, color: AppColors.silver)),
            Text(s.date, style: AppTheme.body(size: 11.5, color: AppColors.muted)),
          ]),
        ),
        const SizedBox(width: 8),
        Text(fmtDinero(s.money), style: AppTheme.stat(size: 17, color: AppColors.gold)),
      ]),
    );
  }
}

/// La malla de la jaula, a media luz, con el octágono entrando por la derecha.
class _JaulaPainter extends CustomPainter {
  const _JaulaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double lado = size.height * 0.92;
    final Rect caja = Rect.fromCenter(
      center: Offset(size.width * 0.92, size.height * 0.38),
      width: lado,
      height: lado,
    );
    final Path octogono = OctagonBorder(cut: lado * 0.29).getOuterPath(caja);

    canvas.save();
    canvas.clipPath(octogono);
    final Paint malla = Paint()
      ..color = AppColors.chalk.withValues(alpha: 0.05)
      ..strokeWidth = 1;
    const double paso = 26;
    final double diagonal = size.height + size.width;
    for (double d = -diagonal; d < diagonal; d += paso) {
      canvas.drawLine(Offset(d, 0), Offset(d + size.height, size.height), malla);
      canvas.drawLine(Offset(d + size.height, 0), Offset(d, size.height), malla);
    }
    canvas.restore();

    canvas.drawPath(
      octogono,
      Paint()
        ..color = AppColors.chalk.withValues(alpha: 0.13)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _JaulaPainter oldDelegate) => false;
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
  final _nicknameCtrl = TextEditingController();
  String _weightClass  = weightClasses[3]; // Welterweight por defecto
  String _fightingStyle = 'balanced';      // balanced | striker | grappler | wrestler | bjj
  String _nationality  = 'España';
  int    _age          = 23;
  int    _statPoints   = 8;
  String _difficulty   = 'normal';         // facil | normal | dificil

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

  static const List<String> _nationalities = [
 'España','Brasil','EE.UU.','Rusia','Japón','Corea del Sur',
 'Polonia','Reino Unido','Rep. Checa','Irlanda','México','Kazajistán',
 'Georgia','Francia','Australia','Canadá','Daguestán','Chechenya',
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nicknameCtrl.dispose();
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
    return bonus.entries.map((e) => '+${e.value} ${_statNames[e.key]}').join(', ');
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

  void _goNext() {
    if (_page == 1 && _nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t('nameRequired'))));
      return;
    }
    if (_page < 3) setState(() => _page++);
  }
  void _goPrev() { if (_page > 0) setState(() => _page--); }

  void _volver() {
    if (_page > 0) {
      _goPrev();
    } else {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainMenuScreen()));
    }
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
      injuryProneness: 60, // lo sobrescribe rollCareerPotential()
      fightIq: s['fightIq']!,
      charisma: 60,
    );
    // Cada carrera reparte un talento y un techo distintos. El jugador no ve
    // el número: lo descubre entrenando y en el informe de ojeadores.
    fighter.rollCareerPotential();
    // Aplicar estilo de pelea al Fighter
    fighter.fightingStyle = const {
      'balanced': FightingStyle.allAround,
      'striker':  FightingStyle.striker,
      'grappler': FightingStyle.grappler,
      'wrestler': FightingStyle.wrestler,
      'bjj':      FightingStyle.bjj,
      'kickboxer': FightingStyle.kickboxer,
    }[_fightingStyle] ?? FightingStyle.allAround;

    final manager = Manager(name: 'Tú (Mánager)', currentFighter: fighter);
    // Aplicar multiplicador de dificultad al crecimiento de stats
    manager.difficultyGrowthMult = _difficulty == 'dificil' ? 0.60
        : (_difficulty == 'normal' ? 0.85 : 1.0);
    Navigator.pushReplacement(context,
        MaterialPageRoute(builder: (_) => HomeScreen(manager: manager, showInterstitialOnStart: true)));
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
        body: SafeArea(
          child: Column(children: [
            _cabecera(),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.of(context, AppMotion.medium),
                child: switch (_page) {
                  0 => _buildPageDificultad(key: const ValueKey(0)),
                  1 => _buildPageIdentidad(key: const ValueKey(1)),
                  2 => _buildPageEstilo(key: const ValueKey(2)),
                  _ => _buildPageStats(key: const ValueKey(3)),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 14),
              child: CtaButton(
                label: _page < 3 ? t('next') : t('startCareer'),
                icon: _page < 3 ? null : Icons.sports_mma,
                siguiente: _page < 3,
                onPressed: _page < 3 ? _goNext : _startCareer,
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _cabecera() {
    final skin = AppTheme.skin;
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 18, 6),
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
          child: Text(t('createLegend').toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.display(size: 19)),
        ),
        for (int i = 0; i < 4; i++)
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: SlashMark(
              color: i <= _page ? skin.primary : AppColors.borderStrong,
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
        Text(titulo.toUpperCase(), style: AppTheme.display(size: 26)),
        const SizedBox(height: 4),
        Text(detalle, style: AppTheme.body(size: 13.5, color: AppColors.silver)),
      ]),
    );
  }

  /// Una opción de la lista: dificultad o estilo.
  Widget _opcion({
    required IconData icono,
    required String titulo,
    required String detalle,
    String? nota,
    required bool elegida,
    required VoidCallback alElegir,
  }) {
    final skin = AppTheme.skin;
    final Color principal = elegida ? skin.onPrimary : AppColors.text;
    final Color secundario = elegida ? skin.onPrimary.withValues(alpha: 0.85) : AppColors.silver;
    return OctaCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      color: elegida ? skin.primary : null,
      border: elegida ? skin.primary : null,
      onTap: () {
        Haptics.seleccion();
        alElegir();
      },
      child: Row(children: [
        Icon(icono, color: elegida ? skin.onPrimary : AppColors.muted, size: 26),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo.toUpperCase(), style: AppTheme.display(size: 17, color: principal)),
            const SizedBox(height: 3),
            Text(detalle, style: AppTheme.body(size: 12.5, color: secundario)),
            if (nota != null && nota.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(nota, style: AppTheme.body(size: 12, color: elegida ? skin.onPrimary : skin.ink, weight: FontWeight.w500)),
            ],
          ]),
        ),
        const SizedBox(width: 8),
        if (elegida) Icon(Icons.check, color: skin.onPrimary, size: 20),
      ]),
    );
  }

  // ── PÁGINA 0: Dificultad ───────────────────────────────────────────────
  Widget _buildPageDificultad({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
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
      ],
    );
  }

  // ── PÁGINA 1: Identidad ─────────────────────────────────────────────────
  Widget _buildPageIdentidad({Key? key}) {
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      children: [
        _titular('Tu peleador', 'Así te anunciarán en los carteles.'),
        _label(t('name')),
        _campo(_nameCtrl, 'Ej: Carlos Ruiz'),
        const SizedBox(height: 16),
        _label(t('nickname')),
        _campo(_nicknameCtrl, 'Ej: El Destructor'),
        const SizedBox(height: 16),
        _label('Edad de debut'),
        Row(children: [
          _botonPaso(Icons.remove, _age > 18 ? () => setState(() => _age--) : null),
          Expanded(child: Center(child: Text('$_age años', style: AppTheme.stat(size: 24)))),
          _botonPaso(Icons.add, _age < 30 ? () => setState(() => _age++) : null),
        ]),
        const SizedBox(height: 16),
        _label(t('weightClass')),
        _desplegable(
          _weightClass,
          {for (final wc in weightClasses) wc: nombrePeso(wc)},
          (v) => setState(() => _weightClass = v),
        ),
        const SizedBox(height: 16),
        _label('Nacionalidad'),
        _desplegable(
          _nationality,
          {for (final n in _nationalities) n: n},
          (v) => setState(() => _nationality = v),
        ),
      ],
    );
  }

  // ── PÁGINA 2: Estilo de pelea ───────────────────────────────────────────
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

  // ── PÁGINA 3: Distribución de stats ────────────────────────────────────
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
        child: Text(nombre,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.body(size: 13, color: AppColors.silver)),
      ),
      Expanded(child: GlowBar(value: total / 100, color: tierColor(total), height: 6)),
      const SizedBox(width: 4),
      _botonPaso(Icons.remove, puedeRestar ? () => _removePoint(clave) : null, lado: 40),
      SizedBox(
        width: 30,
        child: Text('$total', textAlign: TextAlign.center, style: AppTheme.stat(size: 18, color: tierColor(total))),
      ),
      _botonPaso(Icons.add, puedeSumar ? () => _addPoint(clave) : null, lado: 40),
    ]);
  }

  Widget _label(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(texto.toUpperCase(), style: AppTheme.label(size: 10)),
      );

  Widget _campo(TextEditingController ctrl, String pista) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const ShapeDecoration(
        color: AppColors.surface,
        shape: CorteBorder(cut: AppCut.button, side: BorderSide(color: AppColors.border)),
      ),
      child: TextField(
        controller: ctrl,
        textCapitalization: TextCapitalization.words,
        style: AppTheme.body(size: 15, color: AppColors.text),
        decoration: InputDecoration(
          hintText: pista,
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _botonPaso(IconData icono, VoidCallback? alTocar, {double lado = 46}) {
    return Pressable(
      sonido: Sfx.tick,
      onTap: alTocar,
      child: SizedBox(
        width: lado,
        height: lado,
        child: Icon(icono, color: alTocar == null ? AppColors.faint : AppTheme.skin.ink, size: 20),
      ),
    );
  }

  Widget _desplegable(String valor, Map<String, String> opciones, ValueChanged<String> alCambiar) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: ShapeDecoration(
        color: AppColors.surface,
        shape: const CorteBorder(cut: AppCut.button, side: BorderSide(color: AppColors.border)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: valor,
          dropdownColor: AppColors.cardHigh,
          isExpanded: true,
          icon: const Icon(Icons.expand_more, color: AppColors.muted),
          style: AppTheme.body(size: 14.5, color: AppColors.text),
          items: [
            for (final o in opciones.entries) DropdownMenuItem(value: o.key, child: Text(o.value)),
          ],
          onChanged: (v) {
            if (v != null) alCambiar(v);
          },
        ),
      ),
    );
  }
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
  });
  @override
  State<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends State<FightScreen>
    with SingleTickerProviderStateMixin {
  late FightEngine engine;
  List<Map<String, dynamic>> playByPlay = [];
  Tactic playerTactic  = Tactic.balanced;
  Tactic opponentTactic = Tactic.balanced;
  int _lastKnownRound = 1;

  /// 0 apagado, 1 normal, 2 rápido: cada toque pasa al siguiente.
  int _autoModo = 0;
  Timer? _autoTimer;
  static const List<int> _autoMs = [0, 650, 220];

  /// El cartel previo: hasta que no suena la campana no ha empezado nada.
  bool _presentacion = true;

  /// Temblor de pantalla en los golpes grandes.
  late final AnimationController _temblor;

  /// Rótulo de retransmisión de lo que acaba de pasar. Se va solo y nunca
  /// bloquea un toque.
  _Rotulo? _rotulo;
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
    _temblor = AnimationController(vsync: this, duration: AppMotion.slow);

    widget.playerFighter.resetFightStatus();
    widget.opponentFighter.resetFightStatus();
    engine = FightEngine()..maxRounds = widget.asaltos;
    sfx(Sfx.crowd, volumen: 0.5);

    playByPlay.add({
      'text': '${widget.playerFighter.name.toUpperCase()}  vs  ${widget.opponentFighter.name.toUpperCase()}\n'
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
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _rotuloTimer?.cancel();
    _gradaTimer?.cancel();
    _temblor.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _temblar() {
    if (!MediaQuery.disableAnimationsOf(context)) _temblor.forward(from: 0);
  }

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
      if (!mounted) return;
      if (engine.isFinished) {
        _autoTimer?.cancel();
        setState(() => _autoModo = 0);
      } else {
        _nextMinute();
      }
    });
  }

  void _cambiarAuto() {
    setState(() => _autoModo = (_autoModo + 1) % _autoMs.length);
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
        title: Text('¿TIRAR LA TOALLA?', style: AppTheme.display(size: 22)),
        content: Text('Tu esquina para el combate. Cuenta como derrota por TKO en tu récord.',
            style: AppTheme.body(size: 14, height: 1.45)),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Seguir peleando')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Tirar la toalla', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (tirar != true || !mounted) return;
    engine.tirarToalla(widget.opponentFighter);
    Navigator.pop(context, engine);
  }

  void _nextMinute() {
    if (engine.isFinished) return;

    opponentTactic = engine.decidirTactica(
        widget.opponentFighter, widget.playerFighter, esLadoA: false);

    final int caidasAntes = engine.knockdownsA + engine.knockdownsB;
    final int cortesAntes = engine.cutsA.length + engine.cutsB.length;
    final int llavesAntes = engine.subAttemptsA + engine.subAttemptsB;
    final int limpiosAntes = engine.sigStrikesA + engine.sigStrikesB;
    final int faltasAntes = engine.faltas.length;
    final bool peligroAntes = _alguienEnPeligro;

    final result = engine.playNextMinute(
        widget.playerFighter,  playerTactic,
        widget.opponentFighter, opponentTactic,
        cornerA: widget.cornerman,
        referee: widget.referee);

    // Lo que ha pasado se mide con los contadores del motor y no leyendo la
    // narración, que cambia con el idioma.
    final bool isFinish = engine.isFinished;
    final bool isKnock = !isFinish && engine.knockdownsA + engine.knockdownsB > caidasAntes;
    final bool isSubAttempt = !isFinish && engine.subAttemptsA + engine.subAttemptsB > llavesAntes;
    final bool isCut = !isFinish && engine.cutsA.length + engine.cutsB.length > cortesAntes;
    final bool isDanger = !isFinish && !peligroAntes && _alguienEnPeligro;
    final bool hayGolpe = engine.sigStrikesA + engine.sigStrikesB > limpiosAntes;
    final Falta? falta = !isFinish && engine.faltas.length > faltasAntes ? engine.faltas.last : null;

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

    setState(() {
      // Insertar separador de round si cambió
      if (roundChanged) {
        // Comentario del corner del rival al inicio del nuevo round
        final bool rivLosing = engine.liveScoreA > engine.liveScoreB;
        final bool rivWinning = engine.liveScoreB > engine.liveScoreA;
        final List<String> cornerComments = rivLosing
            ? ['Rincón rival: "¡Necesitas un finish! ¡Ve a buscarla!"',
               'Rincón rival: "¡Las tarjetas no te favorecen, pon presión!"',
               'Rincón rival: "¡Derribo y termínala en el suelo, ahora!"']
            : rivWinning
                ? ['Rincón rival: "Buen trabajo, sigue controlando el ritmo."',
                   'Rincón rival: "Estás ganando los jueces, mantén la presión."',
                   'Rincón rival: "Un round más así y ganas por decisión."']
                : ['Rincón rival: "Pelea cerrada. Necesitas impresionar a los jueces."',
                   'Rincón rival: "Sigue buscando el finish, está igualado."',
                   'Rincón rival: "Dos rounds para el cinturón. Todo o nada."'];
        playByPlay.insert(0, {
          'text': cornerComments[engine.rng.nextInt(cornerComments.length)],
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
      }

      playByPlay.insert(0, {
        'text': result,
        'color': _eventColor(result),
        'icon': _eventIcon(result),
        'isHighlight': isFinish || isKnock,
        'isRound': false,
      });

      if (isFinish) {
        _prepararTelon();
      } else if (isKnock) {
        _ponerRotulo(Icons.flash_on, 'KNOCKDOWN', t('refCounts'), AppColors.gold);
      } else if (falta != null) {
        final bool punto = falta.castigo == CastigoFalta.punto;
        _ponerRotulo(Icons.gavel, punto ? 'PUNTO DEDUCIDO' : 'FALTA', falta.tipo.nombre, AppColors.warning);
      } else if (isSubAttempt) {
        _ponerRotulo(Icons.back_hand, subName, t('subAttempt'), AppColors.violet);
      } else if (isCut) {
        _ponerRotulo(Icons.bloodtype, t('openCut'), null, AppColors.danger);
      } else if (isDanger) {
        _ponerRotulo(Icons.warning_rounded, t('inDanger'), null, AppColors.danger);
      } else if (roundChanged) {
        _ponerRotulo(Icons.notifications_active, 'ASALTO $newRound', null, AppColors.gold);
      }
    });

    // Sonido y vibración: uno por suceso.
    if (isFinish) {
      widget.alTerminar?.call(engine);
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
    } else if (roundChanged) {
      sfx(Sfx.bell);
      Haptics.confirma();
    } else if (hayGolpe) {
      sfx(Sfx.punch, volumen: 0.6);
    }

    // Auto-scroll al último evento
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(0,
            duration: AppMotion.of(context, AppMotion.medium),
            curve: AppMotion.enter);
      }
    });
  }

  // ── Barra de vida: se vacía desde fuera hacia el centro, como en un juego
  // de lucha. Cada peleador tiene la suya pegada a la línea central.
  Widget _barra(double valor, Color color, {required double alto, required bool tuyo}) {
    return SizedBox(
      width: double.infinity,
      height: alto,
      child: ColoredBox(
        color: AppColors.bg,
        child: AnimatedFractionallySizedBox(
          duration: AppMotion.of(context, AppMotion.medium),
          curve: AppMotion.enter,
          alignment: tuyo ? Alignment.centerRight : Alignment.centerLeft,
          widthFactor: valor.clamp(0.0, 1.0),
          heightFactor: 1,
          child: ColoredBox(color: color),
        ),
      ),
    );
  }

  Widget _barraMenor(String etiqueta, double valor, Color color, bool tuyo) {
    final Widget texto = SizedBox(
      width: 50,
      child: Text(etiqueta,
          textAlign: tuyo ? TextAlign.left : TextAlign.right,
          maxLines: 1,
          style: AppTheme.label(size: 8)),
    );
    final Widget barra = Expanded(
      child: _barra(valor, valor < 0.25 ? AppColors.danger : color.withValues(alpha: 0.75), alto: 4, tuyo: tuyo),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(children: tuyo ? [texto, barra] : [barra, texto]),
    );
  }

  Widget _lado(Fighter f, bool tuyo) {
    final Color color = tuyo ? _tuColor : _rivalColor;
    final double cabeza = f.currentHeadHealth / 100;
    return Column(
      crossAxisAlignment: tuyo ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: [
        Text('CABEZA', style: AppTheme.label(size: 8)),
        const SizedBox(height: 3),
        _barra(cabeza, cabeza < 0.25 ? AppColors.danger : color, alto: 11, tuyo: tuyo),
        const SizedBox(height: 1),
        _barraMenor('CUERPO', f.currentBodyHealth / 100, color, tuyo),
        _barraMenor('PIERNAS', f.currentLegHealth / 100, color, tuyo),
        _barraMenor('CARDIO', f.currentStamina / 100, color, tuyo),
      ],
    );
  }

  /// Bloque de color con el nombre: el marcador de Draft to Glory.
  Widget _bloqueNombre(Fighter f, Color color, {required bool tuyo}) {
    final Color fondo = Color.alphaBlend(Colors.black.withValues(alpha: 0.30), color);
    final Color tinta = fondo.computeLuminance() > 0.45 ? AppColors.bg : Colors.white;
    final bool sangra = tuyo ? engine.isBleedingA : engine.isBleedingB;
    return Container(
      color: fondo,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: tuyo ? Alignment.centerLeft : Alignment.centerRight,
      child: Row(
        mainAxisAlignment: tuyo ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (sangra && !tuyo) ...[
            Icon(Icons.bloodtype, color: tinta, size: 14),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(f.name.trim().split(RegExp(r'\s+')).last,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: tuyo ? TextAlign.left : TextAlign.right,
                style: AppTheme.display(size: 19, color: tinta).copyWith(height: 1.05)),
          ),
          if (sangra && tuyo) ...[
            const SizedBox(width: 5),
            Icon(Icons.bloodtype, color: tinta, size: 14),
          ],
        ],
      ),
    );
  }

  /// Tanteo de los jueces sobre blanco y el reloj debajo, sobre negro.
  Widget _tanteo() {
    final bool acabada = engine.isFinished;
    return SizedBox(
      width: 100,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: Container(
            color: AppColors.chalk,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('${engine.liveScoreA} - ${engine.liveScoreB}',
                  style: AppTheme.display(size: 32, color: AppColors.bg)),
            ),
          ),
        ),
        Container(
          height: 26,
          color: AppColors.bg,
          alignment: Alignment.center,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: acabada ? AppColors.muted : AppColors.gold,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(acabada ? 'FINAL' : '${6 - engine.currentMinute}:00', style: AppTheme.stat(size: 16)),
          ]),
        ),
      ]),
    );
  }

  /// Quién lleva la iniciativa: la barra crece desde el centro hacia su lado.
  Widget _tiraMomento() {
    final double m = engine.momentumA.clamp(-1.0, 1.0);
    return Row(children: [
      Expanded(child: _barra(m > 0 ? m : 0, _tuColor, alto: 3, tuyo: true)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Text('INICIATIVA', style: AppTheme.label(size: 8)),
      ),
      Expanded(child: _barra(m < 0 ? -m : 0, _rivalColor, alto: 3, tuyo: false)),
    ]);
  }

  Widget _cifras() {
    Widget celda(String etiqueta, int a, int b) {
      return Expanded(
        child: Column(children: [
          Text(etiqueta, maxLines: 1, style: AppTheme.label(size: 8)),
          const SizedBox(height: 1),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text('$a', style: AppTheme.stat(size: 15, color: _tuColor)),
              Text(' - ', style: AppTheme.body(size: 11, color: AppColors.muted)),
              Text('$b', style: AppTheme.stat(size: 15, color: _rivalColor)),
            ]),
          ),
        ]),
      );
    }

    return Row(children: [
      celda('GOLPES', engine.strikesA, engine.strikesB),
      celda('LIMPIOS', engine.sigStrikesA, engine.sigStrikesB),
      celda('DERRIBOS', engine.takedownsA, engine.takedownsB),
      celda('CAÍDAS', engine.knockdownsA, engine.knockdownsB),
    ]);
  }

  Widget _franjaSuperior(String estado, Color estadoColor) {
    final bool acabada = engine.isFinished;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(4, 2, 14, 2),
      child: Row(children: [
        Pressable(
          onTap: _salir,
          child: const Padding(
            padding: EdgeInsets.all(10),
            child: Icon(Icons.close, color: AppColors.muted, size: 20),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 170),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(children: [
              Text(acabada ? 'COMBATE TERMINADO' : 'ASALTO ${engine.currentRound}',
                  style: AppTheme.display(size: 19)),
              if (!acabada) ...[
                const SizedBox(width: 5),
                Text('de ${engine.maxRounds}', style: AppTheme.body(size: 12.5, color: AppColors.muted)),
              ],
            ]),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: estado.isEmpty || acabada
                ? const SizedBox.shrink()
                : FittedBox(fit: BoxFit.scaleDown, child: TagChip(estado, color: estadoColor)),
          ),
        ),
      ]),
    );
  }

  Widget _marcador() {
    final double transcurrido =
        (((engine.currentRound - 1) * 5 + engine.currentMinute - 1) / (engine.maxRounds * 5)).clamp(0.0, 1.0);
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
            widthFactor: engine.isFinished ? 1 : transcurrido,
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
          const SizedBox(height: 8),
          _tiraMomento(),
          const SizedBox(height: 7),
          _cifras(),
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
        child: Text('R${r.numero} $lectura', style: AppTheme.body(size: 11, color: color)),
      );
    }

    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(children: [
          Text('TU ESQUINA', style: AppTheme.label(size: 9)),
          const SizedBox(width: 10),
          for (final ResumenAsalto r in engine.asaltos) asalto(r),
        ]),
      ),
    );
  }

  Widget _separadorAsalto(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(children: [
        const SlashMark(color: AppColors.gold),
        const SizedBox(width: 8),
        Text(texto, style: AppTheme.display(size: 13, color: AppColors.gold)),
        const SizedBox(width: 10),
        Expanded(child: Container(height: 1, color: AppColors.border)),
      ]),
    );
  }

  Widget _evento(String texto, Color color, IconData icono, {required bool destacado, required bool reciente}) {
    final Widget fila = Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(top: 2, right: 9),
        child: Icon(icono, size: destacado ? 17 : 14, color: color),
      ),
      Expanded(
        child: Text(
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

  Widget _narracion() {
    return ListView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      itemCount: playByPlay.length,
      itemBuilder: (_, i) {
        final item = playByPlay[i];
        final String texto = item['text'] as String;
        if (item['isRound'] as bool? ?? false) return _separadorAsalto(texto);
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

  Widget _botonTactica(Tactic tactica, IconData icono, String etiqueta) {
    final skin = AppTheme.skin;
    final bool sel = playerTactic == tactica;
    return Expanded(
      child: Pressable(
        sonido: Sfx.select,
        onTap: () {
          Haptics.seleccion();
          setState(() => playerTactic = tactica);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: ShapeDecoration(
            color: sel ? skin.primary : AppColors.card,
            shape: CorteBorder(
              cut: AppCut.small,
              side: sel ? BorderSide.none : const BorderSide(color: AppColors.border),
            ),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icono, color: sel ? skin.onPrimary : AppColors.muted, size: 17),
            const SizedBox(height: 3),
            Text(etiqueta,
                maxLines: 1,
                style: AppTheme.display(size: 10.5, color: sel ? skin.onPrimary : AppColors.muted)),
          ]),
        ),
      ),
    );
  }

  Widget _botonAuto() {
    final skin = AppTheme.skin;
    final bool activo = _autoModo > 0;
    final Color color = activo ? skin.onPrimary : AppColors.muted;
    return Pressable(
      sonido: Sfx.select,
      onTap: _cambiarAuto,
      child: Container(
        width: 60,
        height: 58,
        decoration: ShapeDecoration(
          color: activo ? skin.primary : AppColors.card,
          shape: CorteBorder(
            cut: AppCut.button,
            side: activo ? BorderSide.none : const BorderSide(color: AppColors.border),
          ),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(_autoModo == 2 ? Icons.fast_forward : Icons.play_arrow, color: color, size: 18),
          Text(activo ? 'AUTO x$_autoModo' : 'AUTO', style: AppTheme.display(size: 10, color: color)),
        ]),
      ),
    );
  }

  Widget _mandos() {
    final bool acabada = engine.isFinished;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (!acabada) ...[
          Row(children: [
            _botonTactica(Tactic.balanced, Icons.balance, 'EQUILIBRIO'),
            const SizedBox(width: 6),
            _botonTactica(Tactic.seekKnockout, Icons.local_fire_department, 'PRESIÓN'),
            const SizedBox(width: 6),
            _botonTactica(Tactic.takedownHeavy, Icons.sports_kabaddi, 'DERRIBO'),
            const SizedBox(width: 6),
            _botonTactica(Tactic.keepDistance, Icons.open_with, 'DISTANCIA'),
          ]),
          const SizedBox(height: 8),
        ],
        Row(children: [
          if (!acabada) ...[_botonAuto(), const SizedBox(width: 8)],
          Expanded(
            child: CtaButton(
              label: acabada ? 'Ver el resultado' : 'Siguiente minuto',
              icon: acabada ? null : Icons.skip_next,
              siguiente: acabada,
              sonido: Sfx.tick,
              onPressed: acabada ? () => Navigator.pop(context, engine) : _nextMinute,
            ),
          ),
        ]),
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
      child: ColoredBox(
        color: AppColors.bg,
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
                    child: Icon(Icons.arrow_back, color: AppColors.muted, size: 20),
                  ),
                ),
              ),
              const Spacer(),
              FightPoster(tu: tu, rival: rival, cabecera: widget.cartel, grande: 29),
              const SizedBox(height: 10),
              OctaCard(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
                margin: EdgeInsets.zero,
                child: TaleOfTheTape(
                    tu: tu, rival: rival, pesoTu: widget.pesos?.tu, pesoRival: widget.pesos?.rival),
              ),
              const SizedBox(height: 12),
              Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
                if (esquina != null) TagChip('Esquina: $esquina', icono: Icons.support_agent),
                if (arbitro != null) TagChip('Árbitro: $arbitro', icono: Icons.gavel),
              ]),
              const Spacer(flex: 2),
              CtaButton(
                label: 'Que suene la campana',
                icon: Icons.notifications_active,
                sonido: Sfx.bell,
                onPressed: () {
                  Haptics.confirma();
                  widget.alSonarCampana?.call();
                  setState(() => _presentacion = false);
                },
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _vistaRotulo(_Rotulo r) {
    return Positioned(
      left: 12,
      right: 12,
      bottom: 148,
      child: IgnorePointer(
        child: SafeArea(
          top: false,
          child: TweenAnimationBuilder<double>(
            key: ValueKey(r),
            tween: Tween(begin: 0, end: 1),
            duration: AppMotion.of(context, AppMotion.quick),
            curve: AppMotion.enter,
            builder: (_, v, hijo) => Opacity(
              opacity: v,
              child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: hijo),
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 9, 14, 9),
              decoration: ShapeDecoration(
                color: AppColors.cardHigh,
                shape: CorteBorder(cut: AppCut.button, side: BorderSide(color: r.color, width: 1.5)),
              ),
              child: Row(children: [
                Icon(r.icono, color: r.color, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(r.titulo, style: AppTheme.display(size: 20, color: r.color)),
                    if (r.detalle != null)
                      Text(r.detalle!, style: AppTheme.body(size: 12, color: AppColors.silver)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  /// El final: método enorme y ganador.
  Widget _vistaTelon() {
    final Fighter? ganador = engine.fightWinner;
    final bool tuya = engine.wonBy(widget.playerFighter);
    final String detalle = ganador == null
        ? 'Ningún peleador se lleva el combate'
        : (tuya ? 'Ganas el combate' : 'Gana el combate');
    return Positioned.fill(
      child: ColoredBox(
        color: AppColors.bg.withValues(alpha: 0.95),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: AppMotion.of(context, AppMotion.medium),
              curve: AppMotion.enter,
              builder: (_, v, hijo) => Opacity(
                opacity: v,
                child: Transform.scale(scale: 1.18 - 0.18 * v, child: hijo),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(_telonTexto,
                      textAlign: TextAlign.center,
                      style: AppTheme.display(size: _telonTexto.length <= 3 ? 112 : 46, color: _telonColor)),
                  const SizedBox(height: 10),
                  Text(ganador?.name.toUpperCase() ?? 'COMBATE IGUALADO',
                      textAlign: TextAlign.center,
                      style: AppTheme.display(size: 28)),
                  const SizedBox(height: 4),
                  Text(detalle,
                      textAlign: TextAlign.center,
                      style: AppTheme.body(size: 14, color: AppColors.silver)),
                  const SizedBox(height: 28),
                  CtaButton(label: 'Ver el resultado', siguiente: true, onPressed: () => Navigator.pop(context, engine)),
                  const SizedBox(height: 8),
                  GhostButton(label: 'Repasar la pelea', onPressed: () => setState(() => _telon = false)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String estado = '';
    Color estadoColor = AppColors.gold;
    switch (engine.currentState) {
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
        child: Scaffold(
          backgroundColor: AppColors.bg,
          body: Stack(children: [
            SafeArea(
              child: Column(children: [
                _franjaSuperior(estado, estadoColor),
                _marcador(),
                if (engine.asaltos.isNotEmpty) _tiraEsquina(),
                Expanded(child: _narracion()),
                _mandos(),
              ]),
            ),
            if (_rotulo != null) _vistaRotulo(_rotulo!),
            if (_telon) _vistaTelon(),
            if (_presentacion) _cartelPresentacion(),
          ]),
        ),
      ),
    );
  }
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

  const SettingsScreen({super.key, this.alCambiarIdioma});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Solo los idiomas con la prosa terminada. Ver kIdiomas en app_lang.dart.
  static const _idiomas = [('es', 'Español'), ('en', 'English'), ('pt', 'Português')];

  Widget _interruptor(String titulo, String detalle, bool valor, ValueChanged<bool> alCambiar) {
    return OctaCard(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(titulo, style: AppTheme.body(size: 14, color: AppColors.text, weight: FontWeight.w500)),
            Text(detalle, style: AppTheme.body(size: 12, color: AppColors.muted)),
          ]),
        ),
        Switch(value: valor, onChanged: alCambiar),
      ]),
    );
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
        title: Text(t(titleKey).toUpperCase(), style: AppTheme.display(size: 20)),
        content: Text(t(bodyKey), style: AppTheme.body(size: 13.5, height: 1.55)),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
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
        title: Text('REGISTRO DE ERRORES', style: AppTheme.display(size: 20)),
        content: entradas.isEmpty
            ? Text('No se ha registrado ningún error.', style: AppTheme.body(size: 13.5))
            : Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                for (final e in entradas.reversed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.time.toLocal().toString().substring(0, 16),
                          style: AppTheme.label(size: 10)),
                      const SizedBox(height: 2),
                      Text(e.message, style: AppTheme.body(size: 12.5, color: AppColors.text)),
                    ]),
                  ),
              ]),
        actions: [
          if (entradas.isNotEmpty)
            TextButton(
              onPressed: () async {
                await CrashLog.clear();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Vaciar'),
            ),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cerrar')),
        ],
      ),
    );
  }

  Future<void> _borrarPartida() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('deleteSaveQ').toUpperCase(), style: AppTheme.display(size: 22, color: AppColors.danger)),
        content: Text(t('deleteSaveWarn'), style: AppTheme.body(size: 14, height: 1.45)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(t('cancel2'))),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Borrar', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await SaveGame.delete();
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
        title: Text('AJUSTES', style: AppTheme.display(size: 20)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                  Text(codigo.toUpperCase(), style: AppTheme.display(size: 15, color: appLang == codigo ? tinta : AppColors.muted)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(nombre,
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
            _interruptor('Sonido', 'Golpes, campana y grada.', AppPrefs.sonido, (v) async {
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
            const SizedBox(height: 10),
            AppTheme.sectionHeader('Sobre el juego'),
            _fila('Política de privacidad', Icons.privacy_tip_outlined, () => _showLegal('privacyTitle', 'privacyBody')),
            _fila('Términos de uso', Icons.gavel_outlined, () => _showLegal('terms', 'termsBody')),
            _fila(
              'Licencias open source',
              Icons.code_outlined,
              () => showLicensePage(
                context: context,
                applicationName: 'MMA Manager',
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
                Text('Elimina todos los datos de tu carrera. No se puede deshacer.',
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
            Center(child: Text('MMA Manager 1.0.0', style: AppTheme.body(size: 11.5, color: AppColors.faint))),
          ],
        ),
      ),
    );
  }
}
