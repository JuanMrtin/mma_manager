// Fotos de lo reorganizado (solo en la rama diag).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';

import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/widgets/selector_de_rol.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

Future<void> _esperar(WidgetTester t, [int n = 12]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

Manager _llena() {
  final m = carreraConDinero(dinero: 640000);
  m.currentFighter
    ..wins = 14
    ..losses = 3
    ..kos = 9
    ..golpeDeFirma = 'gancho';
  for (int i = 0; i < 4; i++) {
    m.currentFighter.history.add(FightRecord(opponentName: 'Rival $i', result: i.isEven ? 'W' : 'L', method: 'DEC', round: 3, leagueName: 'UFA', ano: m.year, mes: 1)..nota = 8.4);
  }
  m.hitos.add(const Hito(ano: 2025, mes: 5, tipo: TipoHito.otro, titulo: 'Tu primera victoria', detalle: 'Por KO.'));
  m.calentar('Otro Rival', 85);
  m.tiron = 70;
  return m;
}

Manager _conPelea() {
  final m = _llena();
  final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
  m.currentLeague = l;
  m.fightsLeftOnContract = 3;
  m.scheduledFight = ScheduledFight(
      m.mundo.firstWhere((f) => f.leagueTag == 'UFA' && f.weightClass == m.currentFighter.weightClass && f.rank > 3),
      m.week, m.month + 1, m.year, 90000);
  return m;
}

void main() {
  setUpAll(fuentesDeVerdad);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.setTutorialVisto(true);
    Tutorial.instancia.saltar();
  });

  void pantalla(WidgetTester t) {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
  }

  for (final (String caso, Manager Function() hacer) in [('pelea', _conPelea), ('boxeo', () => _llena()..empezarEn(Deporte.boxeo))]) {
    testWidgets('mas $caso', (t) async {
      pantalla(t);
      Future<void> abre() async {
        await t.pumpWidget(MaterialApp(key: UniqueKey(), theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: enmarcada, home: HomeScreen(manager: hacer())));
        await _esperar(t);
      }

      for (final p in ['INICIO', 'GIMNASIO', 'RANKING', 'PELEADOR']) {
        await abre();
        if (find.text(p).evaluate().isEmpty) continue;
        await t.tap(find.text(p).last, warnIfMissed: false);
        await _esperar(t);
        await foto(t, 'organizar', '${caso}_tab_$p');
      }
      for (final id in ['prensa', 'redes', 'tubo', 'mi-vida', 'agenda', 'clinica', 'deportes', 'guia', 'promotora', 'video', 'dinero']) {
        await abre();
        await t.tap(find.byKey(const Key('botonMovil')), warnIfMissed: false);
        await _esperar(t);
        final f = find.byKey(Key('app-$id'));
        for (int i = 0; i < 4 && f.hitTestable().evaluate().isEmpty; i++) {
          await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0), warnIfMissed: false);
          await _esperar(t, 4);
        }
        if (f.evaluate().isEmpty) continue;
        await t.tap(f, warnIfMissed: false);
        await _esperar(t);
        await foto(t, 'organizar', '${caso}_app_$id');
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    }, timeout: const Timeout(Duration(minutes: 8)));
  }

  testWidgets('mas negocios', (t) async {
    pantalla(t);
    for (final Rol rol in [Rol.resumen, Rol.mesa, Rol.promotora, Rol.agencia]) {
      final m = carreraConDinero(dinero: 640000);
      m.retire('Se retira', voluntaria: true);
      m.empezarComoComentarista();
      m.empezarComoPromotor(plantillaInicial: 12);
      m.empezarComoManager(clientesIniciales: 2);
      await t.pumpWidget(MaterialApp(key: UniqueKey(), theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: enmarcada, home: DespuesScreen(manager: m, rolInicial: rol)));
      await _esperar(t);
      await foto(t, 'organizar', 'neg_${rol.name}');
      final paginas = [for (final w in t.allWidgets) if (w.key case ValueKey<String> k) if (k.value.startsWith('pagina-')) k.value];
      for (final p in paginas.skip(1)) {
        final f = find.byKey(Key(p));
        if (f.evaluate().isEmpty) continue;
        await t.tap(f.first, warnIfMissed: false);
        await _esperar(t);
        await foto(t, 'organizar', 'neg_${rol.name}_$p');
      }
    }
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }, timeout: const Timeout(Duration(minutes: 8)));
}
