// Medida, no test: todo lo que el juego te dice viviendo de otro deporte, para
// leerlo de seguido. Juega solo y apunta sucesos, mensajes, buzón, prensa y
// momentos, cada frase una vez, con la palabra que no es de ese deporte.
// DEPORTE (varios con comas), ANOS, CARRERAS y DESDE=jaula (un profesional de la
// jaula que se cambia) por variables de entorno. SALIDA, el archivo.
// Se corre sola en CI (.github/workflows/lector.yml).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/voz_de_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../test/apoyo/vida_de_deporte.dart';

final RegExp kDeLaJaula = RegExp(r'\bUFA\b|\bAFL\b|IMAF|Ansgard|Contender|K\.O\.T\.S|\bMMA\b|jaula|octógono|artes marciales mixtas');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final e = Platform.environment;
  final int anos = int.parse(e['ANOS'] ?? '4'), carreras = int.parse(e['CARRERAS'] ?? '1');
  final List<String> solo = (e['DEPORTE'] ?? '').split(',').where((x) => x.isNotEmpty).toList();
  final bool conContrato = e['DESDE'] == 'contrato';
  final bool deLaJaula = e['DESDE'] == 'jaula' || conContrato;
  test('leer', () {
    final Map<String, (int, String)> frases = {};
    for (final d in Deporte.values) {
      if (solo.isNotEmpty && !solo.contains(d.name)) continue;
      for (int s = 0; s < carreras; s++) {
        sembrarAzar(700 + s + d.index);
        final m = vidaEn(d, edad: deLaJaula ? 27 : 19);
        if (deLaJaula) {
          m.pasarAVivirDe(null);
          m.isProfessional = true;
          m.currentFighter
            ..wins = 12
            ..losses = 2;
          m
            ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
            ..fightsLeftOnContract = 3
            ..contractSize = 4
            ..currentContractPurse = 20000;
          if (!conContrato) m.salirDeTuContrato('');
          m.pasarAVivirDe(d);
        }
        final String yo = m.currentFighter.name;
        final Set<int> vistos = {};
        void pon(String de, String t, {bool mio = true}) {
          if (t.trim().isEmpty || (!mio && !t.contains(yo) && !t.contains('Prueba'))) return;
          final String k = '$de|${t.replaceAll(RegExp(r'\d+([.,]\d+)*'), '#').replaceAll(yo, 'YO').replaceAll(RegExp(r'\p{Lu}\p{Ll}+( (de |del |la )?\p{Lu}[\p{L}.\-]+)+', unicode: true), 'X')}';
          final (int n, String x) = frases[k] ?? (0, '${ajenaA(d, t) == null ? '' : '¡${ajenaA(d, t)}! '}${kDeLaJaula.hasMatch(t) ? '¡JAULA! ' : ''}[${d.name}] $t');
          frases[k] = (n + 1, x);
        }

        void mira() {
          for (final x in m.socialNewsFeed) {
            if (vistos.add(x.hashCode)) pon('NOTICIA', x);
          }
          for (final x in m.tubo.videos) {
            if (vistos.add(identityHashCode(x))) pon('VIDEO', x.titulo, mio: false);
          }
          if (m.lastEventOutcome.isNotEmpty) {
            pon('RESULTADO', '${m.lastEventTitle} → ${m.lastEventOutcome}');
            m.lastEventOutcome = '';
          }
          if (m.pendingEvent case final ev?) {
            pon('SUCESO', '${ev.title} · ${ev.description} · [${ev.optionA}] [${ev.optionB}] [${ev.optionC ?? ''}]');
          }
          for (final x in m.mensajes) {
            if (!x.mio && vistos.add(identityHashCode(x))) pon('MENSAJE', '${x.de} (${x.chat}): ${x.partes.join(' ')} ${[for (final o in x.opciones) '<${o.texto}>'].join()}');
          }
          for (final x in m.buzon) {
            if (vistos.add(identityHashCode(x))) pon('BUZON', '${x.de}: ${x.texto}');
          }
          for (final x in m.noticias) {
            if (vistos.add(identityHashCode(x))) pon('PRENSA', '${x.antetitulo} · ${x.titular} · ${x.entradilla} · ${x.cuerpo} · ${x.cifras}', mio: false);
          }
          for (final x in m.hitos) {
            if (vistos.add(identityHashCode(x))) pon('HITO', '${x.titulo}: ${x.detalle}');
          }
          for (final x in m.recentMoments) {
            if (vistos.add(x.hashCode)) pon('MOMENTO', x);
          }
          for (final x in m.socialFeed) {
            if (vistos.add(identityHashCode(x))) pon('RED', '${x.author}: ${x.content}', mio: false);
          }
          for (final x in m.objetivos) {
            if (vistos.add(identityHashCode(x))) pon('OBJETIVO', x.tipo.name);
          }
          for (final x in m.unlockedAchievements) {
            if (vistos.add(x.hashCode)) pon('LOGRO', x);
          }
          if (m.currentLeagueOffer case final o?) pon('OFERTA', 'liga ${o.league.acronym}');
          if (m.currentOffer case final o?) pon('OFERTA', 'pelea ${o.opponent.leagueTag}');
          if (m.pendingSponsorOffer != null) pon('MARCA', '${m.pendingSponsorOffer!.sponsor.name}');
        }

        final j = JuegaSolo(m, s + 1);
        try {
          j.anos(anos, cadaPaso: mira);
        } catch (x) {
          pon('FALLO', '$x');
        }
      }
    }
    final l = [for (final f in frases.entries) '${f.key.split('|').first} x${f.value.$1} ${f.value.$2.replaceAll('\n', ' / ')}']..sort();
    File(e['SALIDA'] ?? 'build/lector.txt')
      ..createSync(recursive: true)
      ..writeAsStringSync(l.join('\n'));
    print('${l.length} frases; ajenas ${l.where((x) => x.contains('¡') && x.contains('! [')).length}');
  }, timeout: const Timeout(Duration(minutes: 8)));
}
