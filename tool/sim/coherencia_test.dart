// Medida, no test: carreras jugadas solas que cambian mucho de promotora, y en
// cada avance se mira que nada de lo que ofrece o cuenta el juego se contradiga
// con lo que ya ha pasado. Imprime cada incoherencia una vez, con su ejemplo.
// Uso: PARTIDA=campeon SEMILLA=1 ANOS=20 flutter test tool/sim/coherencia_test.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cartas.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/vestuario.dart';
import 'package:mma_manager/cuerpo_de_la_partida.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/fuera_de_casa.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('coherencia', () async {
    final String cual = Platform.environment['PARTIDA'] ?? 'peleador';
    final int semilla = int.parse(Platform.environment['SEMILLA'] ?? '1'), anos = int.parse(Platform.environment['ANOS'] ?? '15');
    final casos = <String, (int, String)>{};
    for (int s = semilla; s < semilla + int.parse(Platform.environment['CUANTAS'] ?? '1'); s++) {
      await _carrera(cual, s, anos, casos);
    }
    for (final e in casos.entries) {
      print('!! ${e.key} (${e.value.$1})\n     ${e.value.$2}');
    }
  }, timeout: const Timeout(Duration(minutes: 9)));
}

Future<void> _carrera(String cual, int semilla, int anos, Map<String, (int, String)> casos) async {
    sembrarAzar(semilla);
    SharedPreferences.setMockInitialValues(
        (jsonDecode(utf8.decode(gzip.decode(File('test/partidas/v8/$cual.json.gz').readAsBytesSync()))) as Map).cast<String, Object>());
    final Manager m = (await SaveGame.load())!;
    final r = Random(semilla);
    void mal(String que, Object ej) {
      final (int n, String e) = casos[que] ?? (0, '${m.year}/${m.month}: $ej');
      casos[que] = (n + 1, e);
    }

    // Las palabras repetidas, enteras: «Vivirás así» no es «a a».
    final raro = RegExp(r"(?<![\wáéíóúñÁÉÍÓÚÑ])(de de|el el|la la|en en|que que|del el|con con|un un|por por)(?![\wáéíóúñ])|\bnull\b|#99|#0\b|\b1 (años|peleas|victorias|derrotas|meses|semanas|puestos)\b|\bNaN\b|Infinity|\{[a-z0-9]+\}|\$\s|--|-\d+ (años|peleas)");
    void texto(String donde, String t) {
      final x = raro.firstMatch(t);
      if (x != null) mal('texto en $donde: «${x[0]}»', t.replaceAll('\n', ' / '));
    }

    final vistas = <String>{};
    void leer() {
      for (final s in m.socialNewsFeed.take(12)) {
        if (vistas.add('$s')) texto('noticia', '$s');
      }
      for (final s in m.avisosDeTemporada) {
        if (vistas.add(s)) texto('aviso', s);
      }
      for (final s in m.buzon.take(8)) {
        if (vistas.add(s.texto)) texto('buzón', s.texto);
      }
      for (final n in m.noticias.take(5)) {
        if (vistas.add('${n.titular}${n.cuerpo}')) texto('prensa', '${n.titular} ${n.cuerpo}');
      }
      if (m.segundaVida case final v?) {
        for (final s in v.diario.take(15)) {
          if (vistas.add('$s')) texto('negocio', '$s');
        }
      }
    }

    // Con un negocio y sin pelear ya: solo lo que se lee.
    if (m.isRetired) {
      final int hasta = m.year + anos;
      while (m.year < hasta) {
        if (m.pendingEvent case final RandomEvent e) {
          texto('suceso', '${e.title}. ${e.description}');
          texto('respuesta', '${m.decidir(e.orden[r.nextInt(e.orden.length)])}');
          continue;
        }
        if (m.segundaVida?.agencia case final a? when a.activa) {
          for (final f in m.representables().take(2)) {
            m.representar(f);
          }
          for (final n in a.representados.keys.toList()) {
            m.buscarPelea(n);
          }
          for (final o in a.ofertas.toList()) {
            m.aceptarOferta(o);
          }
        }
        if (m.segundaVida?.promotora case final p? when p.activa && p.equipo == EquipoDePromotora.ninguno) {
          m
            ..contratarEquipo(EquipoDePromotora.values[1])
            ..dejarQueOrganiceElEquipo(true);
        }
        m.money = max(m.money, 200000);
        m.pasarElMes();
        leer();
      }
      print('== $cual $semilla: ${m.year}');
      return;
    }
    final idas = <String>[], niveles = <String, int>{};
    int fallados = 0, escenas = 0;
    final int fin = m.year + anos;
    String liga = m.currentLeague?.acronym ?? '';
    int peorSin = 0, sin = 0;
    while (m.year < fin && !m.isRetired) {
      final f = m.currentFighter;
      if (m.pendingEvent case final RandomEvent e) {
        texto('suceso', '${e.title}. ${e.description}');
        for (final o in [e.optionA, e.optionB]) {
          texto('opción', o);
        }
        final res = m.decidir(e.orden[r.nextInt(e.orden.length)]);
        texto('respuesta', '$res');
        continue;
      }
      if (m.clausulaPendiente) r.nextBool() ? m.aceptarClausulaDeCampeon() : m.dejarElCinturonEIrte();
      if (m.currentLeagueOffer case final LeagueOffer o) {
        for (final x in [o, ...o.otras]) {
          final a = x.league.acronym;
          if (a == 'DWC' && m.estuvisteEnLaUfa) mal('la Contender llama a un ex-UFA', f.recordString);
          if (a == 'DWC' && f.titleWins > 0) mal('la Contender llama a un campeón', '${f.recordString} cinturones ${f.titleWins}');
          if (a == 'IMAF' && m.isProfessional) mal('el amateur llama a un profesional', '');
          if (!m.ligaActiva(x.league)) mal('oferta de una promotora cerrada', a);
          if (x.fights <= 0) mal('oferta de cero peleas', a);
          if (x.purse < x.league.basePurse * 0.5 && a != 'DWC') mal('bolsa ridícula', '$a ${x.purse} de ${x.league.basePurse}');
          if (x.league.prestige < 20 && f.titleWins > 0 && m.estuvisteEnLaUfa) mal('una de entrada llama a un campeón que viene de la UFA', '$a ${f.recordString}');
        }
        if (m.isProfessional && r.nextInt(100) < 35) {
          m.declineLeagueOffer();
        } else {
          final antes = m.comoTeFuisteDe(o.league), nueva = !o.isRenewal && m.currentLeague?.acronym != o.league.acronym;
          m.acceptLeagueOffer();
          if (nueva && m.isProfessional) {
            idas.add('${o.league.acronym}${antes == null ? '' : '(se fue #${antes.puesto})'}->#${f.rank}');
            if (antes != null && antes.puesto == 0 && f.rank > 13) mal('un campeón vuelve sin ranking', '${o.league.acronym} ${f.rank}');
          }
        }
      }
      if (m.currentOffer case final FightOffer o) {
        final x = o.opponent, l = m.currentLeague;
        if (x.name == f.name) mal('contra ti mismo', '');
        if (l != null && m.isProfessional && !o.superpelea && !o.granPrix) {
          final suya = ligaDeEtiqueta(x.leagueTag);
          if (o.peso == null && x.weightClass != f.weightClass) mal('rival de otro peso', '${x.name} ${x.weightClass}');
          if (suya != null && suya != l.acronym && l.acronym != 'DWC') mal('rival de otra promotora', '${x.name} es de $suya y es en ${l.acronym}');
          String pelea() =>
              '#${f.rank} contra ${x.name} #${x.rank} ${x.recordString} en ${l.acronym} · ${o.etiqueta} · poco aviso ${o.pocoAviso} · revancha ${m.revanchaPorElTitulo} · '
              'veces ${[for (final h in f.history) if (h.opponentName == x.name) '${h.result} ${h.leagueName}']} · ${m.socialNewsFeed.take(4).join(' | ')}';
          if (x.rank == 0 && f.rank > 3 && !o.sinCinturon) mal('por el cinturón sin estar arriba', pelea());
          if (f.rank == 0 && x.rank > 15 && !o.sinCinturon && Manager.ligaTieneTitulo(l)) mal('el campeón defiende contra uno sin ranking', pelea());
          if (f.rank >= 1 && f.rank <= 10 && x.rank > 15 && o.peso == null &&
              !m.socialNewsFeed.take(6).any((n) => n.contains('la pelea que teníais hablada'))) mal('un top 10 contra uno sin ranking', '#${f.rank} contra ${x.name} ${x.recordString} en ${l.acronym}; rivales ${m.rivals}; la última ${f.history.first.result} contra ${f.history.first.opponentName}; noticias ${m.socialNewsFeed.take(4)}');
          if (m.delMundo(x.name) == null) mal('rival que no está en el mundo', '${x.name} en ${l.acronym}');
          if (f.history.isNotEmpty && f.history.first.opponentName == x.name && x.rank != 0 && f.rank != 0 &&
              !m.socialNewsFeed.take(6).any((n) => n.contains('la pelea que teníais hablada'))) mal('el mismo dos veces seguidas', pelea());
        }
        m.acceptOffer();
      }
      if (m.scheduledFight case final sf? when !sf.boxeo && !sf.kick && m.currentLeagueOffer != null && !m.currentLeagueOffer!.anticipada && m.isProfessional) {
        mal('contrato nuevo con una pelea firmada', '${m.currentLeagueOffer!.league.acronym} y pelea con ${sf.opponent.name}');
      }
      if (m.pendingSponsorOffer != null) m.acceptSponsorOffer();
      m
        ..pendingAgentOffer = null
        ..pendingAgentRenewalOffer = null;
      final l = m.currentLeague;
      if (l != null && m.isProfessional && Manager.ligaTieneTitulo(l)) {
        final c = m.getChampion(l.acronym, f.weightClass);
        if (f.rank == 0 && c?.fighterName != f.name) mal('campeón sin cinturón apuntado', '${l.acronym} ${c?.fighterName}');
        if (f.rank != 0 && c?.fighterName == f.name) mal('cinturón apuntado sin ser campeón', '${l.acronym} #${f.rank}');
        final mismos = m.getLeagueRanking(l).where((x) => x.rank == f.rank && x.name != f.name).length;
        if (f.rank <= 15 && mismos > 0) mal('dos en tu mismo puesto', '#${f.rank} ${l.acronym}');
      }
      for (final c in m.leagueChampions.entries) {
        if (l != null && c.value.fighterName == f.name && l.acronym != c.value.leagueAcronym) mal('cinturón de una promotora que dejaste', '${c.key}, estás en ${l.acronym}');
      }
      leer();
      if (m.scheduledFight != null && m.weeksUntilFight() <= 0) {
        final sf = m.scheduledFight!;
        sin = 0;
        if (sf.boxeo || sf.kick || sf.nacional || sf.reality || sf.isKotsFight) {
          m.scheduledFight = null;
        } else {
          final rival = sf.opponent;
          f.resetFightStatus();
          rival.resetFightStatus();
          // El vestuario, el árbitro y las cartas (lib/vestuario.dart, arbitros, cartas).
          m.entrarEnElVestuario();
          final estudio = m.estudioDelRival();
          niveles.update(estudio.nivel.name, (n) => n + 1, ifAbsent: () => 1);
          if (!estudio.acierta) fallados++;
          texto('vestuario', '${m.charlaDelVestuario.$2} ${m.loQueSeOye} ${[for (final d in estudio.notas) d.texto]}');
          if (m.escenaDelVestuario case final EscenaDeVestuario x?) {
            escenas++;
            texto('vestuario', '${x.titulo}. ${x.texto}');
            texto('vestuario', m.hacerEnElVestuario(r.nextInt(x.opciones.length)));
          }
          final salida = r.nextBool() ? estudio.sugiere : (tactica: Tactic.balanced, consejo: ConsejoDeEsquina.ajuste);
          m.salirDelVestuario(estudio, salida);
          final int rangoRival = rival.rank;
          final bool titulo = m.esPeleaPorTitulo(rival), eraCampeon = f.rank == 0;
          final motor = FightEngine()..maxRounds = m.asaltosDe(rival);
          while (!motor.isFinished) {
            motor.playNextMinute(f, motor.decidirTactica(f, rival, esLadoA: true), rival, motor.decidirTactica(rival, f, esLadoA: false),
                cornerA: m.currentCorner, referee: m.assignedReferee);
          }
          for (final t in m.dejarCicatrices(motor, f, rival)) {
            texto('marca', t);
          }
          m.resolveProfessionalFight(
              opponent: rival, playerWon: motor.wonBy(f), isDraw: motor.isDraw, winMethod: motor.winMethod, round: motor.asaltoFinal,
              finalPurse: sf.basePurse, originalContractSize: m.contractSize, detalle: motor.resumenOficial,
              decisionPolemica: motor.decisionPolemica, bono: motor.bonoDeLaNoche(f));
          if (m.currentLeague != null && !m.isRetired) {
            m.cartasDeLaPelea(motor, rival,
                gano: motor.wonBy(f) && !motor.isDraw, rangoRival: rangoRival, titulo: titulo,
                ganoElCinturon: titulo && !eraCampeon && f.rank == 0, defendio: titulo && eraCampeon && f.rank == 0);
          }
          m.scheduledFight = null;
        }
      } else {
        sin++;
        peorSin = max(peorSin, sin);
        if (sin % 100 == 60) {
          print('ESPERA $sin ${m.year}/${m.month} vive ${m.deportePrincipal} liga ${m.currentLeague?.acronym} prof ${m.isProfessional} oferta ${m.currentOffer != null} contrato ${m.currentLeagueOffer != null} lesion ${m.injuredWeeks} firmada ${m.scheduledFight?.opponent.name} #${f.rank} pausa ${m.universo.pausa != null} fuera ${m.estasFuera} | ${m.socialNewsFeed.take(3).join(' | ')}');
        }
      }
      if (m.isRetired) break;
      if (m.haySobre) m.abrirElSobre();
      final claves = m.selectedTrainSkills.toList();
      m.money = max(m.money, 20000);
      m.fatigue > 55 || m.injuredWeeks > 0 || claves.isEmpty ? m.restFromHome() : m.trainFromHome(claves);
      if ((m.currentLeague?.acronym ?? '') != liga) liga = m.currentLeague?.acronym ?? '';
    }
    print('== $cual $semilla: ${m.year}, ${m.currentFighter.age} años, ${m.currentFighter.recordString}, cinturones ${m.currentFighter.titleWins}, peor espera ${peorSin * 2} días');
    print('   $idas');
    final Map<String, int> cartas = {};
    for (final c in m.cartas.todas) {
      cartas.update(c.motivo.name, (n) => n + 1, ifAbsent: () => 1);
    }
    print('   cartas ${m.cartas.todas.length} $cartas; colecciones ${[for (final e in m.colecciones) '${e.cual.name} ${e.llevas}/${e.hacen}']}');
    print('   vestuario $niveles, consejos equivocados $fallados, escenas $escenas; marcas ${m.currentFighter.cicatrices?.length ?? 0}');
}
