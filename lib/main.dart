import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'fighter.dart';
import 'fight_engine.dart';
import 'manager.dart';
import 'home_screen.dart';
import 'fighter_database.dart';
import 'save_game.dart';
import 'shop.dart';
import 'widgets/mma_fighter_card.dart';
import 'retirement_screen.dart';
import 'name_overrides.dart';
import 'name_editor_screen.dart';
import 'app_lang.dart';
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

  static Future<void> initialize() async {
    await MobileAds.instance.initialize();
    _initialized = true;
    _loadRewardedAd();
    _loadInterstitialAd();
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

  static int coinsReward(int reputation) {
    if (reputation >= 80)  return 20000;
    if (reputation >= 50)  return 15000;
    if (reputation >= 25)  return 10000;
    return 5000;
  }

  static Future<void> showRewarded(
    BuildContext context, {
    required String title,
    required String description,
    required String rewardLabel,
    required VoidCallback onRewarded,
  }) async {
    if (_rewardedAd == null) {
      _loadRewardedAd();
      for (int i = 0; i < 6; i++) {
        await Future.delayed(const Duration(milliseconds: 500));
        if (_rewardedAd != null) break;
      }
    }

    if (_rewardedAd == null) {
      if (context.mounted) {
        final ok = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _AdPreviewDialog(
              title: title, description: description, rewardLabel: rewardLabel),
        );
        if (ok == true) onRewarded();
      }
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
        // Fallback: mostrar simulación si el anuncio real falla al mostrarse
        if (context.mounted) {
          showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (_) => _AdPreviewDialog(
                title: title, description: description, rewardLabel: rewardLabel),
          ).then((ok) { if (ok == true) onRewarded(); });
        }
      },
    );
    _rewardedAd!.show(onUserEarnedReward: (_, __) { rewarded = true; });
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

// ── Diálogo de preview de anuncio recompensado (simulación) ─────────────
class _AdPreviewDialog extends StatefulWidget {
  final String title, description, rewardLabel;
  const _AdPreviewDialog({required this.title, required this.description, required this.rewardLabel});
  @override
  State<_AdPreviewDialog> createState() => _AdPreviewDialogState();
}

class _AdPreviewDialogState extends State<_AdPreviewDialog> {
  bool _canClaim = false;
  int _seconds = 5; // Simula 5 segundos de video
  late final _timer = Stream.periodic(const Duration(seconds: 1), (i) => i + 1);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: MmaColors.bgVoid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: MmaColors.borderDark)),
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
                decoration: BoxDecoration(
                  color: MmaColors.bgSurface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: MmaColors.borderDark),
                ),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.play_circle_outline, color: MmaColors.bloodRed, size: 52),
                  const SizedBox(height: 8),
                  const Text('ANUNCIO', style: TextStyle(
                      color: MmaColors.textMuted, fontSize: 12,
                      fontWeight: FontWeight.w900, letterSpacing: 3)),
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
                decoration: BoxDecoration(
                  color: const Color(0xFFFFB300).withValues(alpha:0.10),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFB300).withValues(alpha:0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.monetization_on, color: Color(0xFFFFB300), size: 16),
                  const SizedBox(width: 6),
                  Text(widget.rewardLabel, style: const TextStyle(
                      color: Color(0xFFFFB300), fontWeight: FontWeight.w900, fontSize: 14)),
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: _canClaim
                            ? MmaColors.bloodRed
                            : MmaColors.borderDark)),
                  ),
                  onPressed: _canClaim ? () => Navigator.pop(context, true) : null,
                  child: Text(_canClaim ? 'RECLAMAR' : '$remaining s',
                      style: const TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                )),
              ]),
            ]);
          },
        ),
      ),
    );
  }
}

// ── Diálogo de intersticial simulado ─────────────────────────────────────
class _InterstitialDialog extends StatefulWidget {
  const _InterstitialDialog();
  @override
  State<_InterstitialDialog> createState() => _InterstitialDialogState();
}

class _InterstitialDialogState extends State<_InterstitialDialog> {
  bool _canClose = false;
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _canClose = true);
    });
  }
  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: MmaColors.bgVoid,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: MmaColors.borderDark)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('PUBLICIDAD', style: TextStyle(
                color: MmaColors.textMuted, fontSize: 10, letterSpacing: 2)),
            GestureDetector(
              onTap: _canClose ? () => Navigator.pop(context) : null,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: _canClose ? MmaColors.borderDark : MmaColors.bgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: _canClose
                      ? MmaColors.bloodRed : MmaColors.borderDark)),
                child: Icon(Icons.close, size: 16,
                    color: _canClose ? MmaColors.bloodRed : MmaColors.borderDark),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          Container(
            width: double.infinity, height: 200,
            decoration: BoxDecoration(
              color: MmaColors.bgSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: MmaColors.borderDark)),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.ads_click, color: MmaColors.bloodRed, size: 48),
              SizedBox(height: 12),
              Text(t('adSpace'), style: TextStyle(
                  color: MmaColors.borderDark, fontSize: 12,
                  fontWeight: FontWeight.w900, letterSpacing: 2)),
              SizedBox(height: 4),
              Text(t('yourAdHere'), style: TextStyle(
                  color: MmaColors.textMuted, fontSize: 11)),
            ]),
          ),
          const SizedBox(height: 8),
          if (_canClose)
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: MmaColors.bgSurface,
                    foregroundColor: MmaColors.bloodRed,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: MmaColors.bloodRed))),
                onPressed: () => Navigator.pop(context),
                child: Text(t('continueToGame'),
                    style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
              ),
            )
          else
            Text(t('wait3s'), style: TextStyle(
                color: MmaColors.textMuted, fontSize: 12)),
        ]),
      ),
    );
  }
}


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AdService.initialize(); // Inicializar AdMob (modo simulación hasta tener IDs reales)
  // Renombrados locales del jugador: se cargan antes de pintar nada para que
  // el menú y las ligas salgan ya con los nombres que él haya puesto.
  await cargarIdioma();
  await NameOverrides.cargar();
  NameOverrides.aplicarALigas();
  runApp(const MMAManagerApp());
}

class MMAManagerApp extends StatelessWidget {
  const MMAManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MMA Lux',
      debugShowCheckedModeBanner: false,
      theme: MmaTheme.darkTheme,
      home: const MainMenuScreen(),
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

class _MainMenuScreenState extends State<MainMenuScreen>
    with SingleTickerProviderStateMixin {
  bool _loading = true;
  bool _hasSave = false;
  SaveSummary? _summary;
  bool _loadingGame = false;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeIn);
    _checkSave();
  }

  Future<void> _checkSave() async {
    _hasSave = await SaveGame.exists();
    if (_hasSave) _summary = await SaveGame.getSummary();
    if (mounted) {
      setState(() => _loading = false);
      _animCtrl.forward();
    }
  }

  Future<void> _startNewGame() async {
    if (_hasSave) {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: MmaColors.bgVoid,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: MmaColors.bloodRed, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: MmaColors.bloodRed.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                  border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.4)),
                ),
                child: const Icon(Icons.warning_rounded, color: MmaColors.bloodRed, size: 32),
              ),
              const SizedBox(height: 18),
              Text(t('deleteGame'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: MmaColors.textPrimary,
                      fontWeight: FontWeight.w900, fontSize: 17, letterSpacing: 0.5)),
              const SizedBox(height: 10),
              const Text(
                'Comenzar una nueva partida borrará tu progreso anterior.\nEsta acción no se puede deshacer.',
                textAlign: TextAlign.center,
                style: TextStyle(color: MmaColors.textSecondary, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: MmaColors.textSecondary,
                    side: const BorderSide(color: MmaColors.borderDark),
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(t('cancel'), style: const TextStyle(fontWeight: FontWeight.bold)),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MmaColors.bloodRed.withValues(alpha: 0.15),
                    foregroundColor: MmaColors.bloodRed,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: MmaColors.bloodRed, width: 1.5)),
                    elevation: 0,
                    shadowColor: MmaColors.bloodRed,
                  ),
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(t('deleteConfirm'),
                      style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.5)),
                )),
              ]),
            ]),
          ),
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
        backgroundColor: MmaColors.bloodRed,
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

  @override
  void dispose() {
    _animCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const bgColor = MmaColors.bgVoid;

    return Scaffold(
      backgroundColor: bgColor,
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: MmaColors.bloodRed))
          : FadeTransition(
              opacity: _fadeAnim,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),
                      _buildLogo(MmaColors.bloodRed),
                      const Spacer(flex: 2),

                      // ── PARTIDA GUARDADA ──────────────────────────────
                      if (_hasSave && _summary != null) ...[
                        _buildSaveCard(_summary!, MmaColors.bloodRed),
                        const SizedBox(height: 14),
                        _buildMainButton(
                          label: _loadingGame ? 'CARGANDO...' : 'CONTINUAR PARTIDA',
                          icon: Icons.play_arrow_rounded,
                          color: MmaColors.bloodRed,
                          textColor: MmaColors.bgVoid,
                          onPressed: _loadingGame ? null : _loadGame,
                        ),
                        const SizedBox(height: 10),
                      ],

                      // ── NUEVA PARTIDA ──────────────────────────────────
                      _buildMainButton(
                        label: 'NUEVA PARTIDA',
                        icon: Icons.add_circle_outline,
                        color: _hasSave
                            ? MmaColors.bgCard
                            : MmaColors.bloodRed,
                        textColor: _hasSave ? MmaColors.textSecondary : MmaColors.bgVoid,
                        borderColor: _hasSave ? MmaColors.borderDark : null,
                        onPressed: _startNewGame,
                      ),

                      const Spacer(flex: 1),
                      // Footer
                      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(width: 20, height: 1, color: MmaColors.borderDark),
                        const SizedBox(width: 8),
                        const Text('MMA Manager  v1.0.0',
                            style: TextStyle(color: MmaColors.borderDark, fontSize: 11)),
                        const SizedBox(width: 8),
                        Container(width: 20, height: 1, color: MmaColors.borderDark),
                      ]),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildLogo(Color gold) {
    return Column(
      children: [
        Stack(alignment: Alignment.center, children: [
          Container(
            width: 140, height: 140,
            decoration: BoxDecoration(
              color: MmaColors.bgVoid,
              shape: BoxShape.circle,
              border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.15), width: 1),
              boxShadow: [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.08), blurRadius: 40, spreadRadius: 10)],
            ),
          ),
          Container(
            width: 110, height: 110,
            decoration: BoxDecoration(
              color: MmaColors.bgCard,
              shape: BoxShape.circle,
              border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.5), width: 2),
              boxShadow: [
                BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.25), blurRadius: 20, spreadRadius: 2),
                BoxShadow(color: MmaColors.bgVoid.withValues(alpha: 0.8), blurRadius: 10),
              ],
            ),
            child: const Icon(Icons.sports_mma, color: MmaColors.bloodRed, size: 52),
          ),
        ]),
        const SizedBox(height: 30),
        // El titulo a 28px con letterSpacing 6 mas las dos rayas de 40px se
        // salia por la derecha en el propio menu (visto en el emulador: 22px).
        // El subtitulo ya llevaba FittedBox; al titulo se le habia olvidado.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 40, height: 1.5, color: MmaColors.bloodRed.withValues(alpha: 0.6)),
            const SizedBox(width: 14),
            const Text('MMA MANAGER', style: TextStyle(
              color: MmaColors.textPrimary, fontSize: 28,
              fontWeight: FontWeight.w900, letterSpacing: 6,
              shadows: [Shadow(color: Color(0x33FF1E38), blurRadius: 12)],
            )),
            const SizedBox(width: 14),
            Container(width: 40, height: 1.5, color: MmaColors.bloodRed.withValues(alpha: 0.6)),
          ]),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(width: 6, height: 6, decoration: const BoxDecoration(color: MmaColors.bloodRed, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(t('careerMode'), style: TextStyle(
              color: MmaColors.textMuted, fontSize: 11,
              fontWeight: FontWeight.w700, letterSpacing: 7)),
            const SizedBox(width: 8),
            Container(width: 6, height: 6, decoration: const BoxDecoration(color: MmaColors.bloodRed, shape: BoxShape.circle)),
          ]),
        ),
      ],
    );
  }

  Widget _buildSaveCard(SaveSummary s, Color gold) {
    return Container(
      decoration: BoxDecoration(
        color: MmaColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.3), width: 1),
        boxShadow: [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.1), blurRadius: 18, spreadRadius: 1)],
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: const BoxDecoration(
            color: MmaColors.bgSurface,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(13), topRight: Radius.circular(13)),
          ),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: const Color(0xFFFFB300).withValues(alpha: 0.4)),
              ),
              child: const Icon(Icons.save_outlined, color: Color(0xFFFFB300), size: 14),
            ),
            const SizedBox(width: 10),
            Text(t('savedGame'), style: TextStyle(
              color: MmaColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 2)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 46, height: 46,
              decoration: BoxDecoration(
                color: MmaColors.bgSurface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: MmaColors.borderDark),
              ),
              child: const Icon(Icons.person, color: MmaColors.bloodRed, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // El apodo es opcional: sin este control la tarjeta de partida
              // guardada pinta un par de comillas vacías detrás del nombre.
              Text(s.nickname.trim().isEmpty
                      ? s.fighterName
                      : '${s.fighterName} "${s.nickname}"',
                style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.emoji_events, color: Color(0xFFFFB300), size: 12),
                const SizedBox(width: 4),
                Text(s.record, style: const TextStyle(color: Color(0xFFFFB300), fontSize: 12, fontWeight: FontWeight.w700)),
                const SizedBox(width: 10),
                const Icon(Icons.sports_mma, color: MmaColors.textMuted, size: 10),
                const SizedBox(width: 4),
                Expanded(child: Text(s.leagueName,
                  style: const TextStyle(color: MmaColors.textMuted, fontSize: 11),
                  overflow: TextOverflow.ellipsis)),
              ]),
              const SizedBox(height: 2),
              Text('${s.date}  ·  \$${s.money}',
                  style: const TextStyle(color: MmaColors.textMuted, fontSize: 10)),
            ])),
          ]),
        ),
      ]),
    );
  }

  Widget _buildMainButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color textColor,
    Color? borderColor,
    required VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: borderColor != null
                ? BorderSide(color: borderColor, width: 1.2)
                : BorderSide.none,
          ),
          elevation: onPressed == null ? 0 : 4,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.5,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE CREACIÓN DE PERSONAJE — Versión Mejorada
// ═══════════════════════════════════════════════════════════════════════════
class CharacterCreationScreen extends StatefulWidget {
  const CharacterCreationScreen({super.key});
  @override
  State<CharacterCreationScreen> createState() => _CharacterCreationScreenState();
}

class _CharacterCreationScreenState extends State<CharacterCreationScreen>
    with TickerProviderStateMixin {
  final _nameCtrl     = TextEditingController();
  final _nicknameCtrl = TextEditingController();
  String _weightClass  = weightClasses[3]; // Welterweight por defecto
  String _fightingStyle = 'balanced';      // balanced | striker | grappler | wrestler | bjj
  String _nationality  = 'España';
  int    _age          = 23;
  int    _statPoints   = 8;
  String _difficulty   = 'normal';         // facil | normal | dificil

  static const Map<String, int> _difficultyBonus = {
 'facil':   6,
 'normal':  3,
 'dificil': 0,
  };

  Map<String, int> _stats = {
 'striking': 60, 'grappling': 59, 'submissions': 54,
 'takedownDefense': 60, 'power': 58, 'cardio': 62,
 'chin': 62, 'discipline': 64, 'fightIq': 61,
  };

  late AnimationController _slideCtrl;
  int _page = 0; // 0=identidad, 1=estilo, 2=stats

  static const _bg   = MmaColors.bgVoid;
  static const _gold = Color(0xFFFFB300);

  // Bonus de stats por estilo elegido
  static const Map<String, Map<String,int>> _styleBonuses = {
 'balanced':  {'fightIq': 2},
 'striker':   {'striking': 6, 'power': 4, 'chin': 2},
 'grappler':  {'grappling': 6, 'submissions': 4, 'cardio': 2},
 'wrestler':  {'grappling': 4, 'takedownDefense': 6, 'power': 2},
 'bjj':       {'submissions': 7, 'grappling': 4, 'fightIq': 2},
  };
  static const Map<String, String> _styleNames = {
    'balanced': 'Peleador Completo',
    'striker':  'Striker / KO Artist',
    'grappler': 'Grappler / Cazador de Sub.',
    'wrestler': 'Wrestler / Control Total',
    'bjj':      'Especialista en BJJ',
  };
  static const Map<String, String> _styleDesc = {
 'balanced': 'Sin especialidad clara. Flexible y adaptable a cualquier rival.',
 'striker': '+8 Striking, +6 Poder, +3 Barbilla. Vas a por el KO.',
 'grappler': '+8 Grappling, +6 Sumisiones, +3 Cardio. La pelea al suelo.',
 'wrestler': '+6 Grappling, +8 Def.Derribo, +3 Poder. Control de la pelea.',
 'bjj': '+10 Sumisiones, +5 Grappling, +2 IQ. El arte suave mortal.',
  };

  static const List<String> _nationalities = [
 'España','Brasil','EE.UU.','Rusia','Japón','Corea del Sur',
 'Polonia','Reino Unido','Rep. Checa','Irlanda','México','Kazajistán',
 'Georgia','Francia','Australia','Canadá','Daguestán','Chechenya',
  ];

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 350));
  }
  @override
  void dispose() { _slideCtrl.dispose(); super.dispose(); }

  Map<String, int> _getFinalStats() {
    final styleBonus = _styleBonuses[_fightingStyle] ?? {};
    final diffBonus  = _difficultyBonus[_difficulty] ?? 0;
    return _stats.map((k, v) =>
        MapEntry(k, (v + (styleBonus[k] ?? 0) + diffBonus).clamp(40, 99)));
  }

  void _addPoint(String stat) {
    if (_statPoints <= 0) return;
    if (_stats[stat]! >= 80) return;
    setState(() { _stats[stat] = _stats[stat]! + 1; _statPoints--; });
  }
  void _removePoint(String stat) {
    if (_stats[stat]! <= 48) return;
    setState(() { _stats[stat] = _stats[stat]! - 1; _statPoints++; });
  }

  void _goNext() {
    if (_page == 1 && _nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(t('nameRequired')),
        backgroundColor: MmaColors.electricYellow));
      return;
    }
    if (_page < 3) setState(() => _page++);
  }
  void _goPrev() { if (_page > 0) setState(() => _page--); }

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
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: MmaColors.bgVoid,
                border: Border(bottom: BorderSide(color: MmaColors.borderDark)),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: MmaColors.textSecondary),
                    onPressed: _page == 0
                        ? () => Navigator.pushReplacement(context,
                            MaterialPageRoute(builder: (_) => const MainMenuScreen()))
                        : _goPrev,
                  ),
                  Expanded(
                    child: Text(t('createLegend'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900,
                            letterSpacing: 2.5, fontSize: 16)),
                  ),
                  // Page indicators
                  Row(children: List.generate(4, (i) {
                    final bool active = i == _page;
                    final bool done = i < _page;
                    return Row(mainAxisSize: MainAxisSize.min, children: [
                      if (i > 0) Container(width: 16, height: 1,
                          color: done ? MmaColors.bloodRed.withValues(alpha: 0.6) : MmaColors.borderDark),
                      Container(
                        width: 24, height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: active ? MmaColors.bloodRed : (done ? MmaColors.bloodRed.withValues(alpha: 0.2) : MmaColors.bgCard),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: active ? MmaColors.bloodRed : (done ? MmaColors.bloodRed.withValues(alpha: 0.4) : MmaColors.borderDark)),
                          boxShadow: active ? [BoxShadow(color: MmaColors.bloodRed.withValues(alpha: 0.4), blurRadius: 6)] : null,
                        ),
                        child: Text('${i + 1}', style: TextStyle(
                          color: active ? MmaColors.textPrimary : (done ? MmaColors.bloodRed : MmaColors.textMuted),
                          fontSize: 10, fontWeight: FontWeight.w900)),
                      ),
                    ]);
                  })),
                ],
              ),
            ),

            // ── Contenido ────────────────────────────────────────────────
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, anim) => SlideTransition(
                  position: Tween<Offset>(
                      begin: const Offset(0.12, 0), end: Offset.zero)
                      .animate(CurvedAnimation(parent: anim, curve: Curves.easeOut)),
                  child: FadeTransition(opacity: anim, child: child),
                ),
                child: _page == 0
                    ? _buildPageDificultad(key: const ValueKey(0))
                    : _page == 1
                        ? _buildPageIdentidad(key: const ValueKey(1))
                        : _page == 2
                            ? _buildPageEstilo(key: const ValueKey(2))
                            : _buildPageStats(key: const ValueKey(3)),
              ),
            ),

            // ── Botón avance ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              decoration: const BoxDecoration(
                color: MmaColors.bgVoid,
                border: Border(top: BorderSide(color: MmaColors.borderDark, width: 1)),
              ),
              child: MmaTactileButton(
                label: _page < 3 ? t('next') : t('startCareer'),
                icon: _page < 3 ? Icons.arrow_forward_ios : Icons.sports_mma,
                accentColor: MmaColors.bloodRed,
                onTap: _page < 3 ? _goNext : _startCareer,
                height: 56,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── PÁGINA 0: Dificultad ───────────────────────────────────────────────
  Widget _buildPageDificultad({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t('difficulty'),
              style: TextStyle(color: Color(0xFFFFB300), fontSize: 18,
                  fontWeight: FontWeight.w900, letterSpacing: 2)),
          const SizedBox(height: 6),
          Text(t('diffDesc'),
              style: TextStyle(color: MmaColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 24),
          ...[
            ('facil', ' FÁCIL',
 '+7 a todas las stats. Para disfrutar la historia sin frustraciones.',
             MmaColors.cyberCyan,
 'Stats base: ~67-76'),
            ('normal', '️  NORMAL',
 '+4 a todas las stats. La experiencia diseñada por defecto.',
             const Color(0xFFFFB300),
 'Stats base: ~64-73'),
            ('dificil', ' DIFÍCIL',
 'Sin bonus. Stats base estándar. Cada victoria costará más.',
             MmaColors.bloodRed,
 'Stats base: ~60-69'),
          ].map((entry) {
            final id = entry.$1;
            final label = entry.$2;
            final desc = entry.$3;
            final color = entry.$4;
            final range = entry.$5;
            final sel = _difficulty == id;
            return GestureDetector(
              onTap: () => setState(() => _difficulty = id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: sel ? color.withValues(alpha:0.12) : MmaColors.bgCard,
                  border: Border.all(color: sel ? color : MmaColors.borderDark,
                      width: sel ? 2 : 1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(children: [
                  Container(width: 4, height: 60,
                    decoration: BoxDecoration(color: sel ? color : MmaColors.borderDark, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 14),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: sel ? 0.15 : 0.06),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withValues(alpha: sel ? 0.5 : 0.2)),
                    ),
                    child: Icon(
                      id == 'facil' ? Icons.sentiment_satisfied_alt : (id == 'normal' ? Icons.sports_mma : Icons.whatshot),
                      color: sel ? color : color.withValues(alpha: 0.5), size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(label.trim(), style: TextStyle(
                      color: sel ? color : MmaColors.textPrimary,
                      fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text(desc, style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, height: 1.3)),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(range, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ])),
                  if (sel) Container(
                    width: 28, height: 28,
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: color.withValues(alpha: 0.5))),
                    child: Icon(Icons.check, color: color, size: 16)),
                ]),
              ),
            );
          }).toList(),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: MmaColors.bgVoid,
                border: Border.all(color: MmaColors.borderDark),
                borderRadius: BorderRadius.circular(8)),
            child: Row(children: [
              Icon(Icons.info_outline, color: MmaColors.textMuted, size: 16),
              SizedBox(width: 8),
              Expanded(child: Text(
 '${t('diffBonusAll')}${t('diffBonusTail')}',
                style: TextStyle(color: MmaColors.textMuted, fontSize: 11),
              )),
            ]),
          ),
        ],
      ),
    );
  }

  // ── PÁGINA 1: Identidad ─────────────────────────────────────────────────
  Widget _buildPageIdentidad({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha:0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _gold.withValues(alpha:0.4), width: 1.5),
            ),
            child: const Icon(Icons.person_add, color: _gold, size: 44),
          ),
        ),
        const SizedBox(height: 28),
        _label(t('name')),
        const SizedBox(height: 8),
        _textField(_nameCtrl, 'Ej: Carlos Ruiz'),
        const SizedBox(height: 18),
        _label(t('nickname')),
        const SizedBox(height: 8),
        _textField(_nicknameCtrl, 'Ej: El Destructor'),
        const SizedBox(height: 18),
        _label('EDAD DE DEBUT (18 - 30)'),
        const SizedBox(height: 8),
        Row(children: [
          _iconBtn(Icons.remove, () { if (_age > 18) setState(() => _age--); }),
          Expanded(child: Center(child: Text('$_age años',
              style: const TextStyle(color: MmaColors.textPrimary, fontWeight: FontWeight.w900, fontSize: 22)))),
          _iconBtn(Icons.add, () { if (_age < 30) setState(() => _age++); }),
        ]),
        const SizedBox(height: 18),
        _label(t('weightClass')),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: MmaColors.bgSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: MmaColors.borderDark),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _weightClass,
              dropdownColor: MmaColors.bgCard,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: MmaColors.bloodRed),
              style: const TextStyle(color: MmaColors.textPrimary, fontSize: 14),
              items: weightClasses.map((wc) =>
                  DropdownMenuItem(value: wc, child: Text(wc))).toList(),
              onChanged: (val) => setState(() => _weightClass = val!),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _label('NACIONALIDAD'),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: MmaColors.bgSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: MmaColors.borderDark),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _nationality,
              dropdownColor: MmaColors.bgCard,
              isExpanded: true,
              icon: const Icon(Icons.arrow_drop_down, color: MmaColors.bloodRed),
              style: const TextStyle(color: MmaColors.textPrimary, fontSize: 14),
              items: _nationalities.map((n) =>
                  DropdownMenuItem(value: n, child: Text(n))).toList(),
              onChanged: (val) => setState(() => _nationality = val!),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }

  // ── PÁGINA 2: Estilo de pelea ───────────────────────────────────────────
  Widget _buildPageEstilo({Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 8),
        Text(t('fightStyle'),
            textAlign: TextAlign.center,
            style: TextStyle(color: _gold, fontWeight: FontWeight.w900,
                fontSize: 18, letterSpacing: 1.5)),
        const SizedBox(height: 6),
        Text(t('styleDesc'),
            textAlign: TextAlign.center,
            style: TextStyle(color: MmaColors.textMuted, fontSize: 12)),
        const SizedBox(height: 24),
        ..._styleNames.entries.map((e) {
          final selected = _fightingStyle == e.key;
          return GestureDetector(
            onTap: () => setState(() => _fightingStyle = e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected ? MmaColors.bloodRed.withValues(alpha: 0.08) : MmaColors.bgCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: selected ? MmaColors.bloodRed : MmaColors.borderDark,
                  width: selected ? 1.5 : 1.0,
                ),
              ),
              child: Row(children: [
                Container(width: 4, height: 56,
                  decoration: BoxDecoration(
                    color: selected ? MmaColors.bloodRed : MmaColors.borderDark,
                    borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: MmaColors.bloodRed.withValues(alpha: selected ? 0.15 : 0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: MmaColors.bloodRed.withValues(alpha: selected ? 0.5 : 0.15)),
                  ),
                  child: Icon(
                    e.key == 'balanced' ? Icons.balance
                      : e.key == 'striker' ? Icons.bolt
                      : e.key == 'grappler' ? Icons.link
                      : e.key == 'wrestler' ? Icons.shield
                      : Icons.water_drop,
                    color: selected ? MmaColors.bloodRed : MmaColors.textMuted, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.value, style: TextStyle(
                    color: selected ? MmaColors.bloodRed : MmaColors.textPrimary,
                    fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5)),
                  const SizedBox(height: 4),
                  Text(_styleDesc[e.key]!, style: const TextStyle(
                    color: MmaColors.textSecondary, fontSize: 11, height: 1.3)),
                ])),
                if (selected)
                  Container(
                    width: 24, height: 24,
                    decoration: BoxDecoration(
                      color: MmaColors.bloodRed.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: MmaColors.bloodRed.withValues(alpha: 0.5))),
                    child: const Icon(Icons.check, color: MmaColors.bloodRed, size: 14)),
              ]),
            ),
          );
        }),
        const SizedBox(height: 24),
      ]),
    );
  }

  // ── PÁGINA 3: Distribución de stats ────────────────────────────────────
  Widget _buildPageStats({Key? key}) {
    final finalS = _getFinalStats();
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        // Puntos restantes
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.only(bottom: 20),
          decoration: BoxDecoration(
            color: _statPoints > 0 ? _gold.withValues(alpha:0.1) : MmaColors.bgCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _statPoints > 0 ? _gold.withValues(alpha:0.4) : MmaColors.cyberCyan.withValues(alpha:0.4),
            ),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(_statPoints > 0 ? Icons.add_circle : Icons.check_circle,
                color: _statPoints > 0 ? _gold : MmaColors.cyberCyan, size: 20),
            const SizedBox(width: 8),
            Text(
              _statPoints > 0
                  ? '$_statPoints puntos libres para distribuir'
                  : '¡Todos los puntos distribuidos!',
              style: TextStyle(
                color: _statPoints > 0 ? _gold : MmaColors.cyberCyan,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ]),
        ),
        // Stats
        ...{
 'striking': 'Striking', 'power': 'Poder KO',
 'grappling': 'Grappling', 'submissions': 'Sumisiones',
 'takedownDefense': 'Def. Derribo', 'cardio': 'Cardio',
 'chin': 'Barbilla', 'discipline': 'Disciplina', 'fightIq': 'Fight IQ',
        }.entries.map((e) {
          final base = _stats[e.key]!;
          final bonus = (_styleBonuses[_fightingStyle] ?? {})[e.key] ?? 0;
          final total = finalS[e.key]!;
          final color = total >= 80 ? MmaColors.cyberCyan
              : total >= 70 ? _gold
              : total >= 60 ? MmaColors.textSecondary
              : MmaColors.bloodRed;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: MmaColors.bgCard,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.25)),
              boxShadow: [BoxShadow(color: color.withValues(alpha: 0.06), blurRadius: 8)],
            ),
            child: Column(children: [
              // Header band
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: const BoxDecoration(
                  color: MmaColors.bgSurface,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9)),
                ),
                child: Row(children: [
                  Text(e.value.toUpperCase(), style: const TextStyle(
                    color: MmaColors.textSecondary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                  const Spacer(),
                  if (bonus > 0) Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('+$bonus estilo', style: const TextStyle(
                      color: Color(0xFFFFB300), fontSize: 9, fontWeight: FontWeight.w700))),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(children: [
                  GestureDetector(
                    onTap: () => _removePoint(e.key),
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: MmaColors.bgSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: MmaColors.borderDark)),
                      child: const Icon(Icons.remove, color: MmaColors.textSecondary, size: 16)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(children: [
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('$total', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 22,
                        shadows: [Shadow(color: color.withValues(alpha: 0.4), blurRadius: 8)])),
                    ]),
                    const SizedBox(height: 6),
                    Stack(children: [
                      Container(height: 8, decoration: BoxDecoration(
                        color: MmaColors.bgSurface, borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: MmaColors.borderDark))),
                      FractionallySizedBox(
                        widthFactor: total / 99.0,
                        child: Container(height: 8, decoration: BoxDecoration(
                          color: color, borderRadius: BorderRadius.circular(4),
                          boxShadow: [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 4)]))),
                    ]),
                  ])),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () => _addPoint(e.key),
                    child: Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: _statPoints > 0 && base < 85 ? MmaColors.bloodRed.withValues(alpha: 0.15) : MmaColors.bgSurface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: _statPoints > 0 && base < 85 ? MmaColors.bloodRed.withValues(alpha: 0.5) : MmaColors.borderDark)),
                      child: Icon(Icons.add, color: _statPoints > 0 && base < 85 ? MmaColors.bloodRed : MmaColors.textMuted, size: 16)),
                  ),
                ]),
              ),
            ]),
          );
        }),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: _gold.withValues(alpha:0.05),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: _gold.withValues(alpha:0.2)),
          ),
          child: Row(children: [
            const Icon(Icons.info_outline, color: _gold, size: 16),
            const SizedBox(width: 10),
            Expanded(child: Text(
 'Estilo elegido: ${_styleNames[_fightingStyle]}. '
 'Las stats máx. base son 85. El entrenamiento puede llevarlas más lejos.',
              style: const TextStyle(color: MmaColors.textSecondary, fontSize: 11, height: 1.4),
            )),
          ]),
        ),
        const SizedBox(height: 20),
      ]),
    );
  }

  Widget _label(String t) => Text(t,
      style: const TextStyle(color: MmaColors.textMuted, fontSize: 10,
          fontWeight: FontWeight.w900, letterSpacing: 1.8));

  Widget _textField(TextEditingController ctrl, String hint) => TextField(
    controller: ctrl,
    style: const TextStyle(color: MmaColors.textPrimary, fontSize: 15),
    decoration: InputDecoration(
      hintText: hint,
      // Uses InputDecorationTheme from MmaTheme automatically
    ),
  );

  Widget _iconBtn(IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 44, height: 44,
      decoration: BoxDecoration(
        color: MmaColors.bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: MmaColors.borderDark),
      ),
      child: Icon(icon, color: MmaColors.bloodRed),
    ),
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
  const FightScreen({
    super.key,
    required this.playerFighter,
    required this.opponentFighter,
    this.cornerman,
    this.referee,
  });
  @override
  State<FightScreen> createState() => _FightScreenState();
}

class _FightScreenState extends State<FightScreen>
    with TickerProviderStateMixin {
  late FightEngine engine;
  List<Map<String, dynamic>> playByPlay = [];
  Tactic playerTactic  = Tactic.balanced;
  Tactic opponentTactic = Tactic.balanced;
  bool _autoPlay = false;
  Timer? _autoTimer;
  int _autoSpeed = 600; // ms between auto-advances; long-press toggles 180ms fast mode
  int _lastKnownRound = 1; // Para detectar cambio de round

  // ── Animaciones ──────────────────────────────────────────────────────────
  late AnimationController _flashCtrl;   // Flash de pantalla (KO)
  late AnimationController _shakeCtrl;   // Temblor (knockdown)
  late AnimationController _pulseCtrl;   // Pulso latente en salud baja
  late Animation<double>   _shakeAnim;
  late Animation<double>   _flashAnim;
  late Animation<double>   _pulseAnim;

  // ── Overlays de eventos especiales ──────────────────────────────────────
  bool _knockdownPending = false;  // Knockdown → overlay dorado
  bool _finishPending    = false;  // KO/TKO/SUB → overlay "FINISH"
  bool _cutPending       = false;  // Corte/sangre → flash rojo breve
  bool _submissionPending = false; // Intento de sumisión → overlay morado
  bool _dangerPending    = false;  // Salud muy baja → flash de peligro
  String _finishLabel    = '';
  Color  _finishColor    = MmaColors.bloodRed;
  String _submissionLabel = '';    // Nombre del agarre de sumisión

  // ── Segundos del reloj (cosmético, no real) ──────────────────────────────
  // El engine avanza de minuto en minuto; nosotros mostramos segundos animados
  int _displaySeconds = 0;

  final _scrollCtrl = ScrollController();

  static const _bg   = MmaColors.bgVoid;
  static const _card = MmaColors.bgCard;
  static const _gold = Color(0xFFFFB300);
  static const _cyan = MmaColors.bloodRed;
  static const _red  = MmaColors.bloodRed;

  // ── Colores por tipo de evento ───────────────────────────────────────────
  Color _eventColor(String text) {
    final t = text.toUpperCase();
    if (t.contains('KO!') || t.contains('NOCAUT') || t.contains('DESTRUCCION') || t.contains('FULMINADO'))
      return _red;
    if (t.contains('TKO') || t.contains('MEDICO DETIENE') || t.contains('PARADA'))
      return const Color(0xFFFF8C00);
    if (t.contains('TAPEA') || t.contains('INCONSCIENTE') || t.contains('QUEDA SIN SENTIDO') || t.contains('SUMISION'))
      return const Color(0xFFBF5FFF);
    if (t.contains('REVERSION') || t.contains('MONTADA') || t.contains('FULL MOUNT'))
      return MmaColors.cyberCyan;
    if (t.contains('GOLPAZO') || t.contains('MANDA AL SUELO') || t.contains('CAE') || t.contains('KNOCKDOWN'))
      return _gold;
    if (t.contains('DOUBLE LEG') || t.contains('DERRIBO') || t.contains('AZOTA') || t.contains('SINGLE LEG'))
      return _cyan;
    if (t.contains('CONTRAGOLPE') || t.contains('ESQUIVA') || t.contains('COUNTER'))
      return MmaColors.cyberCyan;
    if (t.contains('CORTE') || t.contains('SANGRA') || t.contains('SANGRE'))
      return const Color(0xFFFF6B6B);
    if (t.contains('ESPALDA') || t.contains('GROUND') || t.contains('GUARDIA'))
      return MmaColors.cyberCyan;
    if (t.contains('NUEVO CAMPEON') || t.contains('TITULO'))
      return _gold;
    if (t.contains('ARBITRO') || t.contains('ÁRBITRO') || t.contains('REFERI'))
      return MmaColors.textSecondary;
    return MmaColors.textSecondary;
  }

  IconData _eventIcon(String text) {
    final t = text.toUpperCase();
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
    if (t.contains('ROUND') || t.contains('R1') || t.contains('R2') || t.contains('R3')) return Icons.timer;
    return Icons.mic;
  }

  @override
  void initState() {
    super.initState();

    // Animación flash pantalla
    _flashCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _flashAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _flashCtrl, curve: Curves.easeOut));

    // Temblor de pantalla
    _shakeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = Tween<double>(begin: 0, end: 12)
        .animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticOut));

    // Pulso salud baja
    _pulseCtrl = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 800), lowerBound: 0.85, upperBound: 1.0)
      ..repeat(reverse: true);
    _pulseAnim = _pulseCtrl;

    widget.playerFighter.resetFightStatus();
    widget.opponentFighter.resetFightStatus();
    engine = FightEngine();

    playByPlay.add({
      'text': '${widget.playerFighter.name.toUpperCase()}  vs  ${widget.opponentFighter.name.toUpperCase()}\n'
          'El árbitro da la señal. ¡COMIENZA EL COMBATE!',
      'color': _gold,
      'icon': Icons.notifications_active,
      'isHighlight': true,
      'isRound': false,
    });
    // Separador Round 1
    playByPlay.insert(0, {
      'text': 'ROUND 1',
      'isRound': true,
      'color': _gold,
      'icon': Icons.timer,
      'isHighlight': false,
    });
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _flashCtrl.dispose();
    _shakeCtrl.dispose();
    _pulseCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _nextMinute() {
    if (engine.isFinished) return;

    // Avanzar reloj visual
    setState(() => _displaySeconds = 0);

    // ── IA TÁCTICA DEL RIVAL ───────────────────────────────────────────
    // El rival adapta su táctica según el estado de la pelea, igual que
    // un peleador real haría en el corner entre rounds.
    final opp = widget.opponentFighter;
    final pl  = widget.playerFighter;
    {
      // Preferencia base según estilo del rival
      bool oppIsGrappler = opp.grappling > opp.striking + 10;
      bool oppIsStriker  = opp.striking > opp.grappling + 10;
      bool oppHasPower   = opp.power >= 80;

      // Estado de salud
      bool oppHurt  = opp.currentHeadHealth < 40;
      bool plHurt   = pl.currentHeadHealth < 40;
      bool oppTired = opp.currentStamina < 35;

      // Si el rival va perdiendo en los jueces y quedan 1-2 rounds, busca el finish
      final bool rivalNeedsFinish = (engine.totalScoreA > engine.totalScoreB)
          && engine.currentRound >= engine.maxRounds - 1
          && !oppTired;

      // Lógica de decisión
      if (rivalNeedsFinish) {
        // Rival losing on points in late rounds → must go for finish
        opponentTactic = oppIsGrappler ? Tactic.takedownHeavy : Tactic.seekKnockout;
      } else if (oppHurt && oppIsGrappler) {
        // Malherido y grappler → intenta derribo para sobrevivir
        opponentTactic = Tactic.takedownHeavy;
      } else if (oppHurt && !oppIsGrappler) {
        // Malherido y striker → mantiene distancia
        opponentTactic = Tactic.keepDistance;
      } else if (plHurt && oppHasPower) {
        // Rival dañado y el opp tiene poder → va a por el KO
        opponentTactic = Tactic.seekKnockout;
      } else if (plHurt && oppIsGrappler) {
        // Rival dañado y opp es grappler → busca terminar en suelo
        opponentTactic = Tactic.takedownHeavy;
      } else if (oppTired && oppIsStriker) {
        // Cansado → cuida el gasto, mantiene distancia
        opponentTactic = Tactic.keepDistance;
      } else if (oppIsGrappler && !oppTired) {
        // Grappler fresco → busca derribo
        opponentTactic = Tactic.takedownHeavy;
      } else if (oppIsStriker && oppHasPower && !oppTired) {
        // Striker con poder y fresco → busca KO
        opponentTactic = Tactic.seekKnockout;
      } else {
        // Default: balanced con algo de varianza
        final roll = engine.rng.nextInt(100);
        opponentTactic = roll < 50 ? Tactic.balanced
            : roll < 70 ? Tactic.keepDistance
            : roll < 85 ? Tactic.seekKnockout
            : Tactic.takedownHeavy;
      }
    }

    final result = engine.playNextMinute(
        widget.playerFighter,  playerTactic,
        widget.opponentFighter, opponentTactic,
        cornerA: widget.cornerman,
        referee: widget.referee);

    // Detectar evento especial
    final r = result.toUpperCase();
    final isKO     = r.contains('KO!') || r.contains('NOCAUT') || r.contains('FULMINADO');
    final isTKO    = r.contains('TKO!') || r.contains('MEDICO DETIENE') || r.contains('DESTRUCCION');
    final isSub    = r.contains('TAPEA') || r.contains('INCONSCIENTE') || r.contains('QUEDA SIN SENTIDO');
    final isFinish = isKO || isTKO || isSub;
    final isKnock  = r.contains('GOLPAZO') || r.contains('MANDA AL SUELO') || r.contains('CAE FULMINADO');
    final isCut    = !isFinish && (r.contains('CORTE') || r.contains('SANGRA') || r.contains('HERIDA') || r.contains('SANGRE'));
    final isSubAttempt = !isSub && !isFinish && (r.contains('LLAVE') || r.contains('TRIANGLE') || r.contains('REAR NAKED')
        || r.contains('ARMBAR') || r.contains('GUILLOTINE') || r.contains('ESTRANGULA') || r.contains('KIMURA')
        || r.contains('AMERICANA') || (r.contains('INTENTA') && r.contains('SUMISION')));
    final isDanger = !isFinish && !isKnock && (
        widget.playerFighter.currentHeadHealth < 20 || widget.opponentFighter.currentHeadHealth < 20);

    // Extraer nombre del agarre si hay intento
    String subName = 'SUMISIÓN';
    if (isSubAttempt) {
      if (r.contains('TRIANGLE')) subName = 'TRIANGLE CHOKE';
      else if (r.contains('REAR NAKED')) subName = 'REAR NAKED CHOKE';
      else if (r.contains('ARMBAR') || r.contains('LLAVE DE BRAZO')) subName = 'ARMBAR';
      else if (r.contains('GUILLOTINE')) subName = 'GUILLOTINE';
      else if (r.contains('KIMURA')) subName = 'KIMURA';
      else if (r.contains('AMERICANA')) subName = 'AMERICANA';
      else if (r.contains('ESTRANGULA')) subName = 'CHOKE';
      else subName = 'LLAVE';
    }

    // Detectar cambio de round
    final newRound = engine.currentRound;
    final roundChanged = newRound > _lastKnownRound && !engine.isFinished;

    setState(() {
      // Insertar separador de round si cambió
      if (roundChanged) {
        // Comentario del corner del rival al inicio del nuevo round
        final bool rivLosing = engine.totalScoreA > engine.totalScoreB;
        final bool rivWinning = engine.totalScoreB > engine.totalScoreA;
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
          'color': const Color(0xFF6A8AAA),
          'icon': Icons.record_voice_over,
          'isHighlight': false,
        });
        playByPlay.insert(0, {
          'text': '— ROUND ${newRound} —',
          'isRound': true,
          'color': _gold,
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
      _knockdownPending  = isKnock && !isFinish;
      _finishPending     = isFinish;
      _cutPending        = isCut && !isFinish && !isKnock;
      _submissionPending = isSubAttempt && !isFinish;
      _dangerPending     = isDanger && !isFinish && !isKnock;
      _submissionLabel   = subName;
      if (isKO)       { _finishLabel = 'K · O';    _finishColor = _red; }
      else if (isTKO) { _finishLabel = 'T · K · O'; _finishColor = const Color(0xFFFF8C00); }
      else if (isSub) { _finishLabel = 'SUMISIÓN';  _finishColor = const Color(0xFFBF5FFF); }
    });

    // Efectos visuales
    if (isFinish) {
      _flashCtrl.forward(from: 0).then((_) => _flashCtrl.reverse());
      _shakeCtrl.forward(from: 0);
    } else if (isKnock) {
      _shakeCtrl.forward(from: 0).then((_) => _shakeCtrl.reverse());
    } else if (isCut) {
      _flashCtrl.forward(from: 0).then((_) => _flashCtrl.reverse());
    } else if (isDanger) {
      _shakeCtrl.forward(from: 0).then((_) => _shakeCtrl.reverse());
    }
    // Auto-dismiss corte y peligro tras 1.5s (no requieren tap)
    if (isCut && !isFinish) {
      Future.delayed(const Duration(milliseconds: 1400), () {
        if (mounted) setState(() => _cutPending = false);
      });
    }
    if (isDanger && !isFinish && !isKnock) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _dangerPending = false);
      });
    }
    if (isSubAttempt && !isFinish) {
      Future.delayed(const Duration(milliseconds: 2000), () {
        if (mounted) setState(() => _submissionPending = false);
      });
    }

    // Auto-scroll al último evento
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut);
      }
    });
  }

  // ── Botón de táctica compacto ────────────────────────────────────────────
  Widget _tacticBtn(Tactic tactic, IconData icon, String label, Color color) {
    final bool sel = playerTactic == tactic;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => playerTactic = tactic),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: sel ? color.withValues(alpha: 0.18) : MmaColors.bgSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
                color: sel ? color.withValues(alpha: 0.7) : MmaColors.borderDark,
                width: sel ? 1.5 : 1.0),
          ),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: sel ? color : MmaColors.textMuted, size: 16),
            const SizedBox(height: 3),
            Text(label,
                style: TextStyle(
                    color: sel ? color : MmaColors.textMuted,
                    fontSize: 8, fontWeight: sel ? FontWeight.w900 : FontWeight.normal,
                    letterSpacing: 0.3)),
          ]),
        ),
      ),
    );
  }

  Widget _buildHealthBar(String label, double value, Color color, bool lowWarning) {
    return AnimatedBuilder(
      animation: _pulseAnim,
      builder: (_, _) {
        final pct = (value * 100).clamp(0, 100);
        final displayColor = lowWarning && value < 0.25
            ? Color.lerp(color, _red, 1 - _pulseAnim.value)!
            : color;
        return Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(label, style: TextStyle(
                color: MmaColors.textMuted,
                fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
            Text('${pct.toStringAsFixed(0)}%',
                style: TextStyle(color: displayColor, fontSize: 8, fontWeight: FontWeight.w900)),
          ]),
          const SizedBox(height: 2),
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 600),
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                color: displayColor,
                backgroundColor: MmaColors.borderDark,
                minHeight: 6,
              ),
            ),
          ),
        ]);
      },
    );
  }

  Widget _buildFighterPanel(Fighter f, bool isPlayer) {
    final headPct  = f.currentHeadHealth / 100;
    final bodyPct  = f.currentBodyHealth / 100;
    final legPct   = f.currentLegHealth  / 100;
    final stampPct = f.currentStamina    / 100;
    final isBleeding = isPlayer ? engine.isBleedingA : engine.isBleedingB;
    final borderCol  = isPlayer ? _cyan : _red;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: _card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderCol.withValues(alpha: 0.6), width: 1.5),
          boxShadow: [BoxShadow(color: borderCol.withValues(alpha: 0.08), blurRadius: 8)],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(
              f.name,
              style: TextStyle(
                  fontWeight: FontWeight.w900, fontSize: 12,
                  color: borderCol, letterSpacing: 0.3),
              overflow: TextOverflow.ellipsis,
            )),
            if (isBleeding)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                    color: _red.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _red.withValues(alpha: 0.5))),
                child: const Text('CORTE', style: TextStyle(color: _red, fontSize: 7, fontWeight: FontWeight.w900)),
              ),
          ]),
          if (f.nickname.trim().isNotEmpty)
            Text('"${f.nickname}"',
                style: TextStyle(color: MmaColors.textMuted,
                    fontStyle: FontStyle.italic, fontSize: 9)),
          const SizedBox(height: 7),
          _buildHealthBar('CABEZA',  headPct,  _red,  isPlayer),
          const SizedBox(height: 4),
          _buildHealthBar('CUERPO',  bodyPct,  const Color(0xFFFF8C00), isPlayer),
          const SizedBox(height: 4),
          _buildHealthBar('PIERNA',  legPct,   _gold, isPlayer),
          const SizedBox(height: 4),
          _buildHealthBar('CARDIO',  stampPct, _cyan, false),
        ]),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: _card,
        border: Border.symmetric(
          horizontal: BorderSide(color: MmaColors.borderDark),
        ),
      ),
      child: Row(
        children: [
          // Player stats (left)
          Expanded(child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              _statChip('${engine.strikesA}', Icons.sports_mma, _cyan),
              const SizedBox(width: 8),
              _statChip('${engine.sigStrikesA}', Icons.star, _cyan),
              const SizedBox(width: 8),
              _statChip('${engine.takedownsA}', Icons.airline_seat_flat, _cyan),
              const SizedBox(width: 8),
              _statChip('${engine.knockdownsA}', Icons.flash_on, _gold),
            ],
          )),
          // Center label
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: MmaColors.bgSurface,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: MmaColors.borderDark),
            ),
            child: const Text('STATS',
                style: TextStyle(color: MmaColors.textMuted, fontSize: 8,
                    fontWeight: FontWeight.w900, letterSpacing: 1)),
          ),
          // Opponent stats (right)
          Expanded(child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _statChip('${engine.knockdownsB}', Icons.flash_on, _gold),
              const SizedBox(width: 8),
              _statChip('${engine.takedownsB}', Icons.airline_seat_flat, _red),
              const SizedBox(width: 8),
              _statChip('${engine.sigStrikesB}', Icons.star, _red),
              const SizedBox(width: 8),
              _statChip('${engine.strikesB}', Icons.sports_mma, _red),
            ],
          )),
        ],
      ),
    );
  }

  Widget _statChip(String val, IconData icon, Color color) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 10, color: color.withValues(alpha: 0.8)),
        const SizedBox(width: 2),
        Text(val, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w900)),
      ]);

  @override
  Widget build(BuildContext context) {
    final player   = widget.playerFighter;
    final opponent = widget.opponentFighter;
    final state = engine.currentState;

    String stateLabel = '';
    Color  stateLabelColor = MmaColors.electricYellow;
    if (state == FightState.clinch)            { stateLabel = 'CLINCH'; stateLabelColor = MmaColors.electricYellow; }
    else if (state == FightState.groundGuard)  { stateLabel = 'SUELO — GUARDIA'; stateLabelColor = MmaColors.electricYellow; }
    else if (state == FightState.groundSideControl) { stateLabel = 'SUELO — CONTROL LATERAL'; stateLabelColor = const Color(0xFFFF8C00); }
    else if (state == FightState.groundMount)  { stateLabel = 'SUELO — MONTADA'; stateLabelColor = MmaColors.bloodRed; }
    else if (state == FightState.groundBack)   { stateLabel = 'SUELO — ESPALDA'; stateLabelColor = MmaColors.bloodRed; }

    return AnimatedBuilder(
      animation: _shakeAnim,
      builder: (_, child) => Transform.translate(
        offset: Offset(_shakeAnim.value * ((_shakeCtrl.value < 0.5) ? 1 : -1), 0),
        child: child,
      ),
      child: Scaffold(
        backgroundColor: _bg,
        body: Stack(
          children: [
            // ── Contenido principal ────────────────────────────────────
            SafeArea(
              child: Column(
                children: [
                  // ── Top bar: Round / Timer ─────────────────────────
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
                    decoration: BoxDecoration(
                      color: _card,
                      border: Border(
                          bottom: BorderSide(color: _cyan.withValues(alpha: 0.25), width: 1)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Volver
                        GestureDetector(
                          onTap: () => Navigator.pop(context, engine),
                          child: Icon(Icons.arrow_back_ios_new,
                              color: MmaColors.textMuted, size: 18),
                        ),
                        // Round + reloj
                        Column(children: [
                          Text(
                            engine.isFinished
                                ? 'COMBATE FINALIZADO'
                                : 'ROUND  ${engine.currentRound} / ${engine.maxRounds}',
                            style: TextStyle(
                                color: engine.isFinished
                                    ? MmaColors.cyberCyan
                                    : MmaColors.textSecondary,
                                fontWeight: FontWeight.w900,
                                fontSize: 11,
                                letterSpacing: 2.0),
                          ),
                          if (!engine.isFinished) ...[
                            const SizedBox(height: 1),
                            Text(
                              '${(engine.currentMinute - 1).toString().padLeft(1, '0')}:${_displaySeconds.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                  color: _gold,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 26,
                                  fontFamily: 'monospace'),
                            ),
                          ],
                        ]),
                        // Estado de la pelea
                        if (stateLabel.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                            decoration: BoxDecoration(
                                color: stateLabelColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: stateLabelColor.withValues(alpha: 0.5))),
                            child: Text(stateLabel,
                                style: TextStyle(color: stateLabelColor,
                                    fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                          )
                        else
                          const SizedBox(width: 70),
                      ],
                    ),
                  ),

                  // ── Fighters panels ────────────────────────────────
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
                    color: _bg,
                    child: Row(children: [
                      _buildFighterPanel(player, true),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('${engine.totalScoreA}',
                              style: const TextStyle(color: _cyan,
                                  fontSize: 15, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          // Momentum bar — fills cyan (top=A leads) or red (bottom=B leads)
                          SizedBox(
                            width: 14, height: 54,
                            child: Stack(children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: MmaColors.bgSurface,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(color: MmaColors.borderDark),
                                )),
                              if (engine.momentumA > 0)
                                Align(
                                  alignment: Alignment.topCenter,
                                  child: Container(
                                    height: (27 * engine.momentumA).clamp(3.0, 27.0),
                                    decoration: BoxDecoration(
                                      color: _cyan.withValues(alpha: 0.80),
                                      borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(3),
                                          topRight: Radius.circular(3)),
                                      boxShadow: [BoxShadow(
                                          color: _cyan.withValues(alpha: 0.55), blurRadius: 5)],
                                    ),
                                  ),
                                ),
                              if (engine.momentumA < 0)
                                Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    height: (27 * (-engine.momentumA)).clamp(3.0, 27.0),
                                    decoration: BoxDecoration(
                                      color: _red.withValues(alpha: 0.80),
                                      borderRadius: const BorderRadius.only(
                                          bottomLeft: Radius.circular(3),
                                          bottomRight: Radius.circular(3)),
                                      boxShadow: [BoxShadow(
                                          color: _red.withValues(alpha: 0.55), blurRadius: 5)],
                                    ),
                                  ),
                                ),
                              Center(child: Container(height: 1.5, color: MmaColors.borderDark)),
                            ]),
                          ),
                          const SizedBox(height: 4),
                          Text('${engine.totalScoreB}',
                              style: const TextStyle(color: _red,
                                  fontSize: 15, fontWeight: FontWeight.w900)),
                        ]),
                      ),
                      _buildFighterPanel(opponent, false),
                    ]),
                  ),

                  // ── Stats row ──────────────────────────────────────
                  _buildStatsRow(),

                  // ── Live scorecard (shows after each completed round) ──
                  if (engine.judgesScorecards.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: const BoxDecoration(
                        color: MmaColors.bgSurface,
                        border: Border(
                            bottom: BorderSide(color: MmaColors.borderDark, width: 0.5)),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(children: [
                          const Icon(Icons.gavel, size: 9, color: MmaColors.textMuted),
                          const SizedBox(width: 6),
                          ...engine.judgesScorecards.map((card) => Padding(
                            padding: const EdgeInsets.only(right: 14),
                            child: Text(card,
                                style: const TextStyle(
                                    color: MmaColors.textMuted,
                                    fontSize: 9,
                                    letterSpacing: 0.3)),
                          )),
                        ]),
                      ),
                    ),

                  // ── Play by Play ───────────────────────────────────
                  Expanded(
                    child: ListView.builder(
                      controller: _scrollCtrl,
                      reverse: false,
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      itemCount: playByPlay.length,
                      itemBuilder: (ctx, i) {
                        final item    = playByPlay[i];
                        final text    = item['text'] as String;
                        final color   = item['color'] as Color? ?? MmaColors.textSecondary;
                        final icon    = item['icon'] as IconData? ?? Icons.mic;
                        final isHigh  = item['isHighlight'] as bool? ?? false;
                        final isFirst = i == 0;
                        final isRound = item['isRound'] as bool? ?? false;

                        // Round separator
                        if (isRound) {
                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(children: [
                              Expanded(child: Divider(color: _gold.withValues(alpha: 0.3), thickness: 1)),
                              Container(
                                margin: const EdgeInsets.symmetric(horizontal: 10),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _gold.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: _gold.withValues(alpha: 0.4)),
                                ),
                                child: Text(text,
                                    style: const TextStyle(
                                        color: _gold, fontSize: 10,
                                        fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                              ),
                              Expanded(child: Divider(color: _gold.withValues(alpha: 0.3), thickness: 1)),
                            ]),
                          );
                        }

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: EdgeInsets.all(isHigh ? 12 : 9),
                          decoration: BoxDecoration(
                            color: isHigh
                                ? color.withValues(alpha: 0.10)
                                : isFirst
                                    ? _card
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(10),
                            border: isHigh
                                ? Border.all(color: color.withValues(alpha: 0.45), width: 1.5)
                                : isFirst
                                    ? Border.all(color: color.withValues(alpha: 0.25), width: 1)
                                    : null,
                          ),
                          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Container(
                              margin: const EdgeInsets.only(right: 9, top: 1),
                              padding: const EdgeInsets.all(5),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Icon(icon, size: isHigh ? 15 : 12, color: color),
                            ),
                            Expanded(
                              child: Text(
                                text,
                                style: TextStyle(
                                  fontSize: isFirst ? 14 : 12.5,
                                  color: isFirst
                                      ? color
                                      : color.withValues(alpha: isHigh ? 0.85 : 0.5),
                                  fontWeight: isHigh
                                      ? FontWeight.w900
                                      : isFirst
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ]),
                        );
                      },
                    ),
                  ),

                  // ── Control panel ──────────────────────────────────
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    decoration: BoxDecoration(
                      color: _card,
                      border: Border(top: BorderSide(
                          color: _cyan.withValues(alpha: 0.3), width: 1)),
                    ),
                    child: Column(children: [
                      if (!engine.isFinished) ...[
                        // ── SELECTOR DE TÁCTICA — 4 botones compactos ──
                        Row(children: [
                          Text(t('tactic'),
                              style: TextStyle(color: MmaColors.textMuted,
                                  fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(children: [
                              _tacticBtn(Tactic.balanced,      Icons.balance,        'BALANCE',   MmaColors.textSecondary),
                              const SizedBox(width: 5),
                              _tacticBtn(Tactic.seekKnockout,  Icons.local_fire_department, 'PRESIÓN', _red),
                              const SizedBox(width: 5),
                              _tacticBtn(Tactic.takedownHeavy, Icons.sports_kabaddi, 'DERRIBO',   _cyan),
                              const SizedBox(width: 5),
                              _tacticBtn(Tactic.keepDistance,  Icons.open_with,      'DISTANCIA', MmaColors.cyberCyan),
                            ]),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _autoPlay = !_autoPlay;
                                if (_autoPlay) {
                                  _autoTimer = Timer.periodic(
                                      Duration(milliseconds: _autoSpeed), (_) {
                                    if (!engine.isFinished && mounted) {
                                      _nextMinute();
                                    } else {
                                      _autoTimer?.cancel();
                                      if (mounted) setState(() => _autoPlay = false);
                                    }
                                  });
                                } else {
                                  _autoTimer?.cancel();
                                  _autoTimer = null;
                                }
                              });
                            },
                            onLongPress: () {
                              setState(() => _autoSpeed = _autoSpeed == 600 ? 180 : 600);
                              if (_autoPlay) {
                                _autoTimer?.cancel();
                                _autoTimer = Timer.periodic(
                                    Duration(milliseconds: _autoSpeed), (_) {
                                  if (!engine.isFinished && mounted) {
                                    _nextMinute();
                                  } else {
                                    _autoTimer?.cancel();
                                    if (mounted) setState(() => _autoPlay = false);
                                  }
                                });
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                              decoration: BoxDecoration(
                                color: _autoPlay ? _cyan.withValues(alpha: 0.15) : MmaColors.bgSurface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: _autoPlay ? _cyan.withValues(alpha: 0.6) : MmaColors.borderDark),
                              ),
                              child: Text(
                                _autoPlay ? (_autoSpeed == 180 ? 'AUTO ▶▶' : 'AUTO ▶') : 'AUTO',
                                style: TextStyle(
                                    color: _autoPlay ? _cyan : MmaColors.textMuted,
                                    fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 10),
                      ],
                      // Main button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: engine.isFinished
                                ? MmaColors.cyberCyan.withValues(alpha: 0.15)
                                : MmaColors.bloodRed,
                            foregroundColor: engine.isFinished
                                ? MmaColors.cyberCyan
                                : MmaColors.textPrimary,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: engine.isFinished
                                    ? const BorderSide(color: MmaColors.cyberCyan, width: 1.5)
                                    : BorderSide.none),
                            elevation: engine.isFinished ? 0 : 2,
                          ),
                          onPressed: engine.isFinished
                              ? () => Navigator.pop(context, engine)
                              : _nextMinute,
                          child: Text(
                            engine.isFinished
                                ? '  VER TARJETAS Y VOLVER'
                                : '▶  AVANZAR MINUTO',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2),
                          ),
                        ),
                      ),
                    ]),
                  ),
                ],
              ),
            ),

            // ── Flash KO overlay ──────────────────────────────────────
            if (_finishPending)
              AnimatedBuilder(
                animation: _flashAnim,
                builder: (_, _) => IgnorePointer(
                  child: Container(
                    color: _finishColor.withValues(alpha: _flashAnim.value * 0.45),
                  ),
                ),
              ),

            // ── FINISH banner ─────────────────────────────────────────
            if (_finishPending)
              Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (_, v, _) => Transform.scale(
                    scale: v,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 30),
                      padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 28),
                      decoration: BoxDecoration(
                        color: MmaColors.bgVoid.withValues(alpha: 0.97),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: _finishColor, width: 2.5),
                        boxShadow: [
                          BoxShadow(color: _finishColor.withValues(alpha: 0.6),
                              blurRadius: 50, spreadRadius: 5),
                          BoxShadow(color: MmaColors.bgVoid.withValues(alpha: 0.8),
                              blurRadius: 20),
                        ],
                      ),
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        // Method badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          decoration: BoxDecoration(
                            color: _finishColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: _finishColor.withValues(alpha: 0.5)),
                          ),
                          child: Text(_finishLabel,
                              style: TextStyle(
                                  color: _finishColor, fontSize: 11,
                                  fontWeight: FontWeight.w900, letterSpacing: 3)),
                        ),
                        const SizedBox(height: 16),
                        // Big winner name
                        Text(
                          engine.fightWinner != null
                              ? engine.fightWinner!.name.toUpperCase()
                              : 'EMPATE',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: MmaColors.textPrimary,
                              fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 1),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          engine.fightWinner != null ? 'GANA EL COMBATE' : 'COMBATE IGUALADO',
                          style: TextStyle(
                              color: MmaColors.textSecondary,
                              fontSize: 11, letterSpacing: 2),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                                backgroundColor: _finishColor.withValues(alpha: 0.2),
                                foregroundColor: _finishColor,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: BorderSide(color: _finishColor.withValues(alpha: 0.6))),
                                elevation: 0),
                            onPressed: () => setState(() => _finishPending = false),
                            child: Text(t('viewCards'),
                                style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ),
              ),

            // ── KNOCKDOWN overlay ─────────────────────────────────────
            if (_knockdownPending)
              GestureDetector(
                onTap: () => setState(() => _knockdownPending = false),
                child: Container(
                  color: _gold.withValues(alpha: 0.07),
                  alignment: Alignment.center,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 450),
                    curve: Curves.elasticOut,
                    builder: (_, v, _) => Transform.scale(
                      scale: v,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 24),
                        decoration: BoxDecoration(
                          color: MmaColors.bgVoid.withValues(alpha: 0.97),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _gold, width: 2.5),
                          boxShadow: [
                            BoxShadow(color: _gold.withValues(alpha: 0.55),
                                blurRadius: 40, spreadRadius: 6),
                            BoxShadow(color: MmaColors.bgVoid.withValues(alpha: 0.7),
                                blurRadius: 20),
                          ],
                        ),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.flash_on, color: _gold, size: 42),
                          const SizedBox(height: 10),
                          const Text('KNOCKDOWN',
                              style: TextStyle(color: _gold,
                                  fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 5)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                            decoration: BoxDecoration(
                              color: _gold.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _gold.withValues(alpha: 0.3)),
                            ),
                            child: Text(t('refCounts'),
                                style: TextStyle(
                                    color: _gold.withValues(alpha: 0.8),
                                    fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                          ),
                          const SizedBox(height: 14),
                          Text(t('tapContinue'),
                              style: TextStyle(
                                  color: MmaColors.textMuted, fontSize: 10)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),

            // ── SUBMISSION ATTEMPT overlay ────────────────────────────
            if (_submissionPending)
              IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOut,
                  builder: (_, v, _) => Opacity(
                    opacity: v,
                    child: Container(
                      color: Colors.transparent,
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.only(top: 80),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: MmaColors.bgCard.withValues(alpha: 0.96),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFBF5FFF).withValues(alpha: 0.8), width: 1.5),
                          boxShadow: [BoxShadow(color: const Color(0xFFBF5FFF).withValues(alpha: 0.4),
                              blurRadius: 28, spreadRadius: 2)],
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.back_hand, color: Color(0xFFBF5FFF), size: 20),
                          const SizedBox(width: 10),
                          Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                            Text(_submissionLabel,
                                style: const TextStyle(color: Color(0xFFBF5FFF),
                                    fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 2)),
                            Text(t('subAttempt'),
                                style: TextStyle(color: MmaColors.textSecondary,
                                    fontSize: 9, letterSpacing: 1)),
                          ]),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),

            // ── CORTE / SANGRE flash ──────────────────────────────────
            if (_cutPending)
              IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.5, end: 0.0),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeIn,
                  builder: (_, v, _) => Container(
                    color: MmaColors.bloodRed.withValues(alpha: v * 0.35),
                    alignment: Alignment.bottomCenter,
                    padding: const EdgeInsets.only(bottom: 120),
                    child: Opacity(
                      opacity: v * 2.0 > 1.0 ? 1.0 : v * 2.0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                        decoration: BoxDecoration(
                          color: MmaColors.bloodRedDark.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFF6B6B).withValues(alpha: 0.6)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.bloodtype, color: Color(0xFFFF6B6B), size: 14),
                          SizedBox(width: 8),
                          Text(t('openCut'), style: TextStyle(color: Color(0xFFFF6B6B),
                              fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 2)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),

            // ── DANGER — salud crítica flash ──────────────────────────
            if (_dangerPending)
              IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 0.0),
                  duration: const Duration(milliseconds: 1000),
                  curve: Curves.easeIn,
                  builder: (_, v, _) => Container(
                    color: _red.withValues(alpha: v * 0.25),
                    alignment: Alignment.topCenter,
                    padding: const EdgeInsets.only(top: 60),
                    child: Opacity(
                      opacity: (v * 2.5).clamp(0.0, 1.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A0005).withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: _red.withValues(alpha: 0.7)),
                          boxShadow: [BoxShadow(color: _red.withValues(alpha: 0.4), blurRadius: 16)],
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.warning_rounded, color: _red, size: 14),
                          const SizedBox(width: 6),
                          Text(t('inDanger'),
                              style: TextStyle(color: _red,
                                  fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 2.5)),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE AJUSTES (accesible desde el menú en HomeScreen)
// ═══════════════════════════════════════════════════════════════════════════
// ═══════════════════════════════════════════════════════════════════════════
// PANTALLA DE AJUSTES — Combat OS Design
// ═══════════════════════════════════════════════════════════════════════════
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const _bg     = MmaColors.bgVoid;
  static const _card   = MmaColors.bgCard;
  static const _border = MmaColors.borderDark;
  static const _cyan   = MmaColors.cyberCyan;
  static const _red    = MmaColors.bloodRed;
  static const _muted  = MmaColors.textMuted;

  bool _vibration  = true;
  bool _animations = true;
  bool _showTips   = true;
  bool _autoSave   = true;

  // Solo los idiomas con la prosa terminada. Ver kIdiomas en app_lang.dart.
  static const _langs = [
    {'code':'es','flag':'🇪🇸','name':'Español'},
    {'code':'en','flag':'🇬🇧','name':'English'},
    {'code':'pt','flag':'🇧🇷','name':'Português'},
  ];

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _section(String label, IconData icon) => Padding(
    padding: const EdgeInsets.fromLTRB(0, 24, 0, 10),
    child: Row(children: [
      Container(
        width: 3, height: 16,
        decoration: BoxDecoration(
          color: _cyan,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(width: 10),
      Icon(icon, color: _cyan, size: 14),
      const SizedBox(width: 7),
      Text(label, style: const TextStyle(
        color: MmaColors.textSecondary, fontSize: 10,
        fontWeight: FontWeight.w900, letterSpacing: 2.5)),
    ]),
  );

  Widget _toggle(String title, String desc, bool value, ValueChanged<bool> onChanged) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: value ? _cyan.withValues(alpha:0.35) : _border),
      ),
      child: Row(children: [
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(
              color: value ? MmaColors.textPrimary : MmaColors.textSecondary,
              fontSize: 14, fontWeight: FontWeight.w700)),
            if (desc.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(desc, style: const TextStyle(
                color: MmaColors.textMuted, fontSize: 11)),
            ],
          ],
        )),
        Switch(
          value: value, onChanged: onChanged,
          // Inherits colors from SwitchTheme in MmaTheme
        ),
      ]),
    );
  }

  Widget _tile(String title, IconData icon, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _border),
      ),
      child: Row(children: [
        Icon(icon, color: _cyan, size: 18),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: const TextStyle(
          color: MmaColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600))),
        Icon(Icons.chevron_right, color: MmaColors.borderDark, size: 20),
      ]),
    ),
  );

  void _showLegal(String titleKey, String bodyKey) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: MmaColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: MmaColors.borderDark),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t(titleKey), style: const TextStyle(
              color: MmaColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            const Divider(color: MmaColors.borderDark),
            const SizedBox(height: 10),
            SizedBox(
              height: 280,
              child: SingleChildScrollView(
                child: Text(t(bodyKey), style: const TextStyle(
                  color: MmaColors.textSecondary, fontSize: 13, height: 1.6)),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: MmaColors.bloodRed.withValues(alpha:0.12),
                  foregroundColor: MmaColors.bloodRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: MmaColors.bloodRed),
                  ),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('OK', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        // AppBar inherits from MmaTheme.appBarTheme
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: MmaColors.bloodRed, size: 18),
          onPressed: () => Navigator.pop(context, false),
        ),
        title: const Text('AJUSTES', style: TextStyle(
          color: MmaColors.textPrimary, fontWeight: FontWeight.w900,
          letterSpacing: 3.0, fontSize: 14)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: MmaColors.bloodRed),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── IDIOMA ──────────────────────────────────────────────────
            _section('IDIOMA', Icons.language),
            ..._langs.map((lang) {
              final sel = appLang == lang['code'];
              return GestureDetector(
                onTap: () async {
                  await setLang(lang['code']!);
                  if (context.mounted) Navigator.of(context).pop(true);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: sel ? _cyan.withValues(alpha:0.10) : _card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: sel ? _cyan : _border, width: sel ? 1.5 : 1),
                  ),
                  child: Row(children: [
                    Text(lang['flag']!, style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 12),
                    Text(lang['name']!, style: TextStyle(
                      color: sel ? _cyan : MmaColors.textSecondary,
                      fontSize: 14, fontWeight: FontWeight.w700)),
                    if (sel) ...[
                      const Spacer(),
                      Icon(Icons.check_circle, color: _cyan, size: 16),
                    ],
                  ]),
                ),
              );
            }),

            // ── GRÁFICOS Y SONIDO ────────────────────────────────────────
            _section('GRÁFICOS Y SONIDO', Icons.display_settings),
            _toggle('Vibración', 'Vibra al ganar peleas.', _vibration,
                (v) => setState(() => _vibration = v)),
            _toggle('Animaciones', 'Efectos en resultados.', _animations,
                (v) => setState(() => _animations = v)),

            // ── GAMEPLAY ─────────────────────────────────────────────────
            _section('GAMEPLAY', Icons.sports_mma),
            _toggle('Mostrar consejos', 'Tips al inicio de cada pelea.', _showTips,
                (v) => setState(() => _showTips = v)),
            _toggle('Guardado automático', 'Guarda tras cada acción importante.', _autoSave,
                (v) => setState(() => _autoSave = v)),

            // ── EDITOR DE NOMBRES ────────────────────────────────────────
            _section('EDITOR DE NOMBRES', Icons.drive_file_rename_outline),
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NameEditorScreen()));
                if (mounted) setState(() {});
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: _card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: NameOverrides.hayAlguno
                          ? MmaColors.electricYellow.withValues(alpha: 0.4)
                          : _border),
                ),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t('renameLeaguesFighters'),
                            style: TextStyle(
                                color: MmaColors.textPrimary,
                                fontSize: 14,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          NameOverrides.hayAlguno
                              ? '${NameOverrides.cuantos} nombres cambiados en este móvil'
                              : 'Pon los nombres que quieras. Solo en tu móvil.',
                          style: TextStyle(
                              color: NameOverrides.hayAlguno
                                  ? MmaColors.electricYellow
                                  : _muted,
                              fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _muted, size: 20),
                ]),
              ),
            ),

            // ── SOBRE EL JUEGO ───────────────────────────────────────────
            _section('SOBRE EL JUEGO', Icons.sports_kabaddi),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _border),
              ),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: _cyan.withValues(alpha:0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _cyan.withValues(alpha:0.2)),
                  ),
                  child: const Icon(Icons.sports_mma, color: MmaColors.bloodRed, size: 28),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('MMA MANAGER', style: TextStyle(
                    color: MmaColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w900,
                    letterSpacing: 1.5)),
                  const SizedBox(height: 3),
                  Text(t('version100'), style: TextStyle(
                    color: MmaColors.textMuted, fontSize: 12)),
                  const Text('Indie Dev', style: TextStyle(
                    color: MmaColors.textMuted, fontSize: 11)),
                ]),
              ]),
            ),

            // ── LEGAL ────────────────────────────────────────────────────
            _section('LEGAL', Icons.policy_outlined),
            _tile('Política de Privacidad', Icons.privacy_tip_outlined,
                () => _showLegal('privacyTitle', 'privacyBody')),
            _tile('Términos de Uso', Icons.gavel_outlined,
                () => _showLegal('terms', 'termsBody')),
            _tile('Licencias open source', Icons.code_outlined,
                () => showDialog(context: context, builder: (ctx) => AlertDialog(
                  backgroundColor: MmaColors.bgCard,
                  title: Text(t('openSourceLic'),
                      style: TextStyle(color: MmaColors.textPrimary)),
                  content: SingleChildScrollView(child: Text(
                    '${t('builtWithFlutter')}${t('flutterTail')}',
                    style: TextStyle(color: MmaColors.textSecondary),
                  )),
                  actions: [TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('OK', style: TextStyle(color: MmaColors.bloodRed)),
                  )],
                ))),

            // ── ZONA DE PELIGRO ──────────────────────────────────────────
            _section('ZONA DE PELIGRO', Icons.warning_amber_outlined),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _red.withValues(alpha:0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _red.withValues(alpha:0.25)),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.delete_forever_outlined, color: _red, size: 18),
                  const SizedBox(width: 8),
                  Text('Borrar partida', style: TextStyle(
                    color: _red, fontSize: 14, fontWeight: FontWeight.w800)),
                ]),
                const SizedBox(height: 6),
                const Text('Elimina todos los datos. Acción irreversible.',
                  style: TextStyle(color: MmaColors.textMuted, fontSize: 12)),
                const SizedBox(height: 12),
                SizedBox(width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.delete_forever_outlined, size: 16),
                    label: Text(t('deleteSave'),
                      style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, fontSize: 12)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _red.withValues(alpha:0.12),
                      foregroundColor: _red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: _red.withValues(alpha:0.5)),
                      ),
                    ),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (_) => AlertDialog(
                          backgroundColor: MmaColors.bgSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: BorderSide(color: _red.withValues(alpha:0.4)),
                          ),
                          title: Row(children: [
                            Icon(Icons.warning_amber_outlined, color: _red, size: 20),
                            const SizedBox(width: 8),
                            Text(t('deleteSaveQ'), style: TextStyle(
                              color: _red, fontSize: 16, fontWeight: FontWeight.w900)),
                          ]),
                          content: Text(t('deleteSaveWarn'),
                            style: TextStyle(color: MmaColors.textSecondary, height: 1.4)),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context, false),
                              child: Text(t('cancel2'), style: TextStyle(color: _muted)),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _red, foregroundColor: MmaColors.textPrimary),
                              onPressed: () => Navigator.pop(context, true),
                              child: const Text('BORRAR', style: TextStyle(fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ),
                      );
                      if (ok == true && context.mounted) {
                        await SaveGame.delete();
                        if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                      }
                    },
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 24),
            Center(child: Text('MMA Manager v1.0.0',
              style: const TextStyle(color: MmaColors.borderDark, fontSize: 11))),
          ],
        ),
      ),
    );
  }
}