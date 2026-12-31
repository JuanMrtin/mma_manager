// Tu canal de Tubo: subir, cobrar y guardar.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mi_canal.dart';
import 'package:mma_manager/phone/mi_canal_ui.dart';
import 'package:mma_manager/theme/app_theme.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('se abre, se suben cuatro al mes, repetir se ve menos y se cobra', () async {
    final Manager m = carreraConDinero(dinero: 100000);
    expect(m.porQueNoSubir(TipoDeVideoTuyo.preguntas), isNotNull);
    m.currentFighter.socialMediaFollowers = 200000;
    m.crearMiCanal();
    expect(m.miCanal!.suscriptores, 4000);
    final int primera = m.visitasQueHara(TipoDeVideoTuyo.preguntas);
    expect(m.subirVideo(TipoDeVideoTuyo.preguntas), isNotEmpty);
    expect(m.visitasQueHara(TipoDeVideoTuyo.preguntas), lessThan(primera));
    for (int i = 0; i < 3; i++) {
      expect(m.subirVideo(TipoDeVideoTuyo.preguntas), isNotEmpty);
    }
    expect(m.videosQuedanEsteMes, 0);
    expect(m.subirVideo(TipoDeVideoTuyo.preguntas), isEmpty);
    final int dinero = m.money;
    // Pasa un mes entero.
    if (m.month >= 12) {
      m.month = 1;
      m.year++;
    } else {
      m.month++;
    }
    m.mesDeMiCanal();
    expect(m.money, greaterThan(dinero));
    expect(m.miCanal!.suscriptores, greaterThan(4000));
    expect(m.videosQuedanEsteMes, kVideosAlMes);
    final MiCanal c = MiCanal.fromJson(m.miCanal!.toJson())!;
    expect(c.videos.length, 4);
    expect(c.ganado, m.miCanal!.ganado);
  });

  testWidgets('la página: crear, subir y ver comentarios, a 360', (t) async {
    await t.runAsync(fuentesDeVerdad);
    final Manager m = carreraConDinero(dinero: 100000);
    m.currentFighter.socialMediaFollowers = 80000;
    t.view.physicalSize = const Size(720, 1500);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, builder: enmarcada, home: PaginaMiCanal(manager: m)));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byKey(const Key('crearCanal')));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byKey(const Key('subir_entreno')));
    await t.pump(const Duration(seconds: 1));
    expect(m.miCanal!.videos, hasLength(1));
    await t.scrollUntilVisible(find.byKey(const Key('video_tuyo_1')), 200, scrollable: find.byType(Scrollable).first);
    await t.tap(find.byKey(const Key('video_tuyo_1')));
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
    await foto(t, 'canal', 'mi_canal');
  });
}
