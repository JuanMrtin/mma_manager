// Revisor: tarjetas que se tocan o se pisan, pantalla a pantalla (solo en diag).
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/widgets/selector_de_rol.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/widgets/kit.dart';

import 'apoyo/inversiones.dart';

final Set<String> _vistas = {};

Future<void> _esperar(WidgetTester t, [int n = 8]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

bool _esTarjeta(Widget w) {
  final Decoration? d = w is DecoratedBox ? w.decoration : (w is Ink ? w.decoration : null);
  return d is ShapeDecoration && d.shape is CorteBorder;
}

String _nombre(Element e) {
  final List<String> textos = [];
  void baja(Element x) {
    if (textos.length >= 2) return;
    final w = x.widget;
    if (w is Text && w.data != null && w.data!.trim().isNotEmpty) textos.add(w.data!.trim());
    x.visitChildren(baja);
  }

  baja(e);
  return textos.join(' / ');
}

void _mira(WidgetTester t, String donde) {
  final List<(Rect, String)> l = [];
  for (final e in find.byWidgetPredicate(_esTarjeta).evaluate()) {
    final RenderObject? r = e.renderObject;
    if (r is! RenderBox || !r.attached || !r.hasSize) continue;
    Rect rect = r.localToGlobal(Offset.zero) & r.size;
    // Lo que queda fuera de su lista no se ve: se recorta a ella.
    RenderObject? padre = r.parent;
    while (padre != null) {
      if (padre is RenderAbstractViewport && padre is RenderBox) {
        final RenderBox v = padre as RenderBox;
        rect = rect.intersect(v.localToGlobal(Offset.zero) & v.size);
      }
      padre = padre.parent;
    }
    if (rect.width < 120 || rect.height < 30) continue;
    l.add((rect, _nombre(e)));
  }
  // Las de dentro de otra no cuentan: son partes de la misma tarjeta.
  bool dentro(Rect a, Rect b) =>
      a.left >= b.left - 1 && a.right <= b.right + 1 && a.top >= b.top - 1 && a.bottom <= b.bottom + 1;
  final fuera = [
    for (int i = 0; i < l.length; i++)
      if (![for (int j = 0; j < l.length; j++) if (j != i && dentro(l[i].$1, l[j].$1) && (l[i].$1 != l[j].$1 || j < i)) j].isNotEmpty)
        l[i],
  ];
  for (final a in fuera) {
    for (final b in fuera) {
      if (identical(a, b) || b.$1.top <= a.$1.top) continue;
      final double ancho = min(a.$1.right, b.$1.right) - max(a.$1.left, b.$1.left);
      final double hueco = b.$1.top - a.$1.bottom;
      if (ancho > 40 && hueco < 4) {
        final String aviso = 'PEGADAS [$donde] «${a.$2}» + «${b.$2}» hueco=${hueco.toStringAsFixed(1)}';
        if (_vistas.add('${a.$2}|${b.$2}|$donde')) debugPrint(aviso);
      }
    }
  }
}

/// Mira la pantalla y baja hasta el final, mirando en cada parada.
Future<void> _recorre(WidgetTester t, String donde) async {
  _mira(t, donde);
  for (int i = 0; i < 9; i++) {
    final lista = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).hitTestable();
    if (lista.evaluate().isEmpty) break;
    await t.drag(lista.last, const Offset(0, -330), warnIfMissed: false);
    await _esperar(t, 4);
    _mira(t, donde);
  }
}

Future<bool> _toca(WidgetTester t, Finder f) async {
  if (f.evaluate().isEmpty) return false;
  await t.tap(f.first, warnIfMissed: false);
  await _esperar(t);
  return true;
}

List<String> _chips(WidgetTester t) => [
      for (final w in t.widgetList<ChipCinta>(find.byType(ChipCinta)))
        if (w.key case ValueKey<String> k) k.value,
    ];

Manager _entrenador() {
  final m = carreraConDinero(dinero: 640000);
  m.currentFighter.age = 36;
  m.retire('Se retira', voluntaria: true);
  m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(1)).first);
  m.guiaEntrenadorVista = true;
  return m;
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
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await setLang('es');
    await AppPrefs.setTutorialVisto(true);
    Tutorial.instancia.saltar();
  });

  testWidgets('tarjetas pegadas: negocios', (t) async {
    t.view.physicalSize = const Size(360 * 3, 780 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    for (final Rol rol in [Rol.resumen, Rol.mesa, Rol.promotora, Rol.agencia]) {
      Future<void> abre() async {
        final m = carreraConDinero(dinero: 640000);
        m.retire('Se retira', voluntaria: true);
        m.empezarComoComentarista();
        m.empezarComoPromotor(plantillaInicial: 12);
        m.empezarComoManager(clientesIniciales: 2);
        await t.pumpWidget(MaterialApp(key: UniqueKey(), theme: AppTheme.theme, home: DespuesScreen(manager: m, rolInicial: rol)));
        await _esperar(t);
      }

      await abre();
      await _recorre(t, 'negocios · ${rol.name}');
      final List<String> paginas = [
        for (final w in t.allWidgets)
          if (w.key case ValueKey<String> k)
            if (k.value.startsWith('pagina-')) k.value,
      ];
      for (final String pagina in paginas) {
        await abre();
        if (!await _toca(t, find.byKey(Key(pagina)))) continue;
        await _recorre(t, 'negocios · ${rol.name} · $pagina');
        for (final String chip in _chips(t)) {
          await abre();
          await _toca(t, find.byKey(Key(pagina)));
          if (!await _toca(t, find.byKey(Key(chip)))) continue;
          await _recorre(t, 'negocios · ${rol.name} · $pagina · $chip');
        }
      }
    }
    debugPrint('FIN negocios: ${_vistas.length} avisos en total');
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 8));
  }, timeout: const Timeout(Duration(minutes: 8)));

  for (final (String caso, Manager Function() hacer) in [
    ('nueva', () => carreraConDinero(dinero: 640000)),
    ('veterano', _llena),
    ('con pelea', _conPelea),
    ('entrenador', _entrenador),
    ('boxeo', () => _llena()..empezarEn(Deporte.boxeo)),
    ('judo', () => carreraConDinero(dinero: 640000)..empezarEn(Deporte.judo)),
  ]) {
    testWidgets('tarjetas pegadas: $caso', (t) async {
      t.view.physicalSize = const Size(360 * 3, 780 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);

      Future<void> abre() async {
        await t.pumpWidget(MaterialApp(key: UniqueKey(), theme: AppTheme.theme, home: HomeScreen(manager: hacer())));
        await _esperar(t);
      }

      for (final String p in ['INICIO', 'PELEADOR', 'ESTABLO', 'GIMNASIO', 'RANKING']) {
        await abre();
        if (find.text(p).hitTestable().evaluate().isEmpty) continue;
        await t.tap(find.text(p).hitTestable().last, warnIfMissed: false);
        await _esperar(t);
        await _recorre(t, '$caso · $p');
      }

      for (final (String entrada, String cerrar, List<String> paginas) in [
        ('entradaDesarrollo', 'cerrarDesarrollo', ['desarrollo_atributos', 'desarrollo_cuerpo', 'desarrollo_evolucion', 'desarrollo_potencial']),
        ('entradaCarrera', 'cerrarCarrera', ['carrera_peleas', 'carrera_publico', 'carrera_historia']),
      ]) {
        for (final String pagina in paginas) {
          await abre();
          await _toca(t, find.text('PELEADOR'));
          final f = find.byKey(Key(entrada));
          if (f.evaluate().isEmpty) continue;
          await t.ensureVisible(f);
          await _esperar(t);
          await _toca(t, f);
          if (!await _toca(t, find.byKey(Key(pagina)))) continue;
          await _recorre(t, '$caso · $pagina');
        }
      }

      for (final String id in ['buscar', 'buzon', 'mensajes', 'prensa', 'redes', 'tubo', 'marcas', 'dinero', 'mi-vida', 'promotora',
        'esquina', 'clinica', 'agenda', 'logros', 'deportes', 'guia', 'video', 'tuGimnasio', 'despacho', 'contactos', 'laMesa', 'cuentas', 'equipo']) {
        Future<bool> app() async {
          await abre();
          await _toca(t, find.byKey(const Key('botonMovil')));
          final f = find.byKey(Key('app-$id'));
          for (int i = 0; i < 4 && f.hitTestable().evaluate().isEmpty; i++) {
            await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0), warnIfMissed: false);
            await _esperar(t, 4);
          }
          return _toca(t, f);
        }

        if (!await app()) continue;
        await _recorre(t, '$caso · app $id');
        final List<String> arriba = switch (id) {
          'dinero' => ['dinero_resumen', 'dinero_invertir', 'dinero_comprar', 'dinero_deudas'],
          'marcas' => ['marcas_patrocinios', 'marcas_imagen'],
          'logros' => ['trofeos_logros', 'trofeos_vitrina', 'trofeos_cartas', 'trofeos_archivo'],
          'esquina' => ['equipo_esquina', 'equipo_personal', 'equipo_agente'],
          _ => <String>[],
        };
        for (final String pagina in arriba) {
          if (!await app()) break;
          if (!await _toca(t, find.byKey(Key(pagina)))) continue;
          await _recorre(t, '$caso · $pagina');
          for (final String chip in _chips(t)) {
            if (!await app()) break;
            await _toca(t, find.byKey(Key(pagina)));
            if (!await _toca(t, find.byKey(Key(chip)))) continue;
            await _recorre(t, '$caso · $chip');
          }
        }
      }
      debugPrint('FIN $caso: ${_vistas.length} avisos en total');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 8));
    }, timeout: const Timeout(Duration(minutes: 8)));
  }
}
