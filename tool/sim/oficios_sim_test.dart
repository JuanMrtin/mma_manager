// Diez años de cada oficio después de pelear: cuántas decisiones salen, cuáles
// y cómo acaba el negocio. SEMILLAS=1,2,3 flutter test tool/sim/oficios_sim_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/oficios.dart';
import 'package:mma_manager/oficios_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final semillas = [for (final s in (Platform.environment['SEMILLAS'] ?? '1,2,3').split(',')) int.parse(s)];
  for (final c in const [Camino.mesa, Camino.promotora, Camino.agencia]) {
    test('diez años: ${c.name}', () async {
      for (final s in semillas) {
        sembrarAzar(s);
        final bytes = File('test/partidas/v8/retirado.json.gz').readAsBytesSync();
        SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
        final m = (await SaveGame.load())!
          ..segundaVida = null
          ..pendingEvent = null
          ..money = 300000;
        switch (c) {
          case Camino.mesa:
            m.empezarComoComentarista();
          case Camino.promotora:
            m.empezarComoPromotor(pesos: [m.currentFighter.weightClass], plantillaInicial: 8);
          case Camino.agencia:
            m.empezarComoManager(clientesIniciales: 3);
          case Camino.entrenador:
            break;
        }
        final List<String> salen = [];
        int activos = 0, otras = 0;
        for (int i = 0; i < 120; i++) {
          final int u = m.oficios.ultima;
          if (c == Camino.mesa && !m.estasEn(c)) m.buscarOtraCadena();
          if (m.estasEn(c)) activos++;
          // Se juega: narrar, llevar a la gente, montar veladas.
          switch (c) {
            case Camino.mesa:
              final p = m.segundaVida!.mesa!.proxima ?? m.proximaPeleaComentada();
              if (p != null) m.narrarPelea(ganaA: p.pA >= 0.5, metodo: MetodoPronosticado.decision, teMojas: false);
            case Camino.agencia:
              for (final f in m.representables().take(3)) {
                m.representar(f);
              }
              for (final n in m.segundaVida!.agencia!.representados.keys.toList()) {
                m.buscarPelea(n);
              }
              for (final o in m.segundaVida!.agencia!.ofertas.toList()) {
                m.aceptarOferta(o);
              }
            case Camino.promotora:
              if (m.estasEn(c) && m.segundaVida!.promotora!.equipo == EquipoDePromotora.ninguno) {
                m
                  ..contratarEquipo(EquipoDePromotora.values[1])
                  ..dejarQueOrganiceElEquipo(true);
              }
            case Camino.entrenador:
              break;
          }
          m.pasarElMes(rng: Random(s * 1000 + i));
          if (m.pendingEvent == null) continue;
          m.oficios.ultima != u ? salen.add('$i ${m.pendingEvent!.title}') : otras++;
          m.decidir(i % 2);
          m.pendingEvent = null;
        }
        // ignore: avoid_print
        print('${c.name} $s: aptitud ${m.aptitudPara(c)} · $activos meses · ${m.escalonEn(c).$1} · dinero ${m.money} · otras $otras · ${salen.length} $salen');
      }
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}
