// Medida, no test: décadas de partida en cada modo, jugándola (se decide, se
// pelea con el motor, se montan veladas). Al acabar una vida se sigue con otra:
// el peleador se retira y abre un negocio. Dice cada diez años cómo está el
// mundo y si algo se ha quedado parado.
// Uso: PARTIDA=peleador SEMILLA=1 ANOS=40 flutter test tool/sim/decadas_test.dart
// (peleador, campeon, entrenador, promotor, agente). Los números, en DATABASE_AUDIT.md.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cinturones.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/gimnasios_de_la_partida.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

void _pelea(Manager m) {
  final sf = m.scheduledFight!;
  final yo = m.currentFighter, rival = sf.opponent;
  if (sf.boxeo || sf.kick || sf.nacional || sf.reality || sf.isKotsFight) {
    m.scheduledFight = null;
    return;
  }
  yo.resetFightStatus();
  rival.resetFightStatus();
  final motor = FightEngine()..maxRounds = m.asaltosDe(rival);
  while (!motor.isFinished) {
    motor.playNextMinute(yo, motor.decidirTactica(yo, rival, esLadoA: true), rival, motor.decidirTactica(rival, yo, esLadoA: false),
        cornerA: m.currentCorner, referee: m.assignedReferee);
  }
  m.resolveProfessionalFight(
      opponent: rival, playerWon: motor.wonBy(yo), isDraw: motor.isDraw, winMethod: motor.winMethod, round: motor.asaltoFinal,
      finalPurse: sf.basePurse, originalContractSize: m.contractSize, detalle: motor.resumenOficial, decisionPolemica: motor.decisionPolemica,
      bono: motor.bonoDeLaNoche(yo));
  m.scheduledFight = null;
}

void _negocios(Manager m) {
  final v = m.segundaVida;
  if (v?.agencia case final a? when a.activa) {
    for (final f in m.representables().take(3)) {
      m.representar(f);
    }
    for (final n in a.representados.keys.toList()) {
      m.buscarPelea(n);
    }
    for (final o in a.ofertas.toList()) {
      m.aceptarOferta(o);
    }
  }
  if (v?.promotora case final p? when p.activa && p.equipo == EquipoDePromotora.ninguno) {
    m
      ..contratarEquipo(EquipoDePromotora.values[1])
      ..dejarQueOrganiceElEquipo(true);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('décadas', () async {
    final String cual = Platform.environment['PARTIDA'] ?? 'peleador';
    final int semilla = int.parse(Platform.environment['SEMILLA'] ?? '1'), anos = int.parse(Platform.environment['ANOS'] ?? '40');
    final String perfil = Platform.environment['PERFIL'] ?? '';
    sembrarAzar(semilla);
    SharedPreferences.setMockInitialValues(
        (jsonDecode(utf8.decode(gzip.decode(File('test/partidas/v8/$cual.json.gz').readAsBytesSync()))) as Map).cast<String, Object>());
    final Manager m = (await SaveGame.load())!;
    if (perfil.isNotEmpty) {
      m.opciones.realismo.cambiarDePerfil(Perfil.values.byName(perfil), ano: m.year, mes: m.month);
    }
    final r = Random(semilla);
    final titulos = <String, int>{};
    final deAntes = {for (final f in m.mundo) f.id};
    final int empieza = m.year;
    int peleas = 0, sinPelear = 0, peorSinPelear = 0, parados = 0, minimo = m.money, cierres = 0;
    String vida = m.entrenando ? 'entrenador' : m.isRetired ? 'negocios' : 'peleador';
    final vidas = ['$vida ${m.year}'];

    void informe() {
      int divs = 0, con = 0;
      final sinDueno = <String>[];
      for (final e in clasificadosPorDivision(m.mundo).entries) {
        final liga = availableLeagues.firstWhere((x) => x.acronym == e.key.split('|').first);
        if (e.value.length < 6 || !Manager.ligaTieneTitulo(liga) || !m.ligaActiva(liga)) continue;
        divs++;
        e.value.any((f) => f.rank == 0) ? con++ : sinDueno.add(e.key);
      }
      String media(String acr) {
        final l = [for (final f in m.mundo) if (ligaDeEtiqueta(f.leagueTag) == acr && f.rank <= 15) nivelDe(f)];
        return l.isEmpty ? '-' : (l.reduce((a, b) => a + b) / l.length).toStringAsFixed(1);
      }

      // Las plazas que hay (de entrada y grandes) y cuánta gente las ocupa.
      final plazas = [0, 0], ocupadas = [0, 0];
      bool grande(String acr) => !esLigaDeEntrada(availableLeagues.firstWhere((l) => l.acronym == acr));
      m.objetivosActivos.forEach((k, v) => plazas[grande(k.split('|').first) ? 1 : 0] += v);
      for (final f in m.mundo) {
        final a = ligaDeEtiqueta(f.leagueTag);
        if (a != null) ocupadas[grande(a) ? 1 : 0]++;
      }
      final edades = m.mundo.map((f) => f.age).toList()..sort();
      final casas = m.gimnasiosDelMundo.casas.values;
      final nombres = <String>{};
      final repes = m.mundo.where((f) => !nombres.add(f.name)).length;
      int tronos = 0;
      for (final d in Deporte.values) {
        tronos += m.mundoDeDeportes.tronos.keys.where((k) => orgsDe(d).any((o) => k.startsWith(o.clave))).length;
      }
      print('año ${m.year - empieza} (${m.year}) $vida | gente ${m.mundo.length}, de los de antes ${m.mundo.where((f) => deAntes.contains(f.id)).length}, '
          'edad ${edades[edades.length ~/ 2]} (${edades.last}), repetidos $repes, de entrada ${ocupadas[0]}/${plazas[0]}, grandes ${ocupadas[1]}/${plazas[1]} | cinturones $con/$divs $sinDueno | '
          'nivel UFA ${media('UFA')} PFC ${media('PFC')} ONI ${media('ONI')} AFL ${media('AFL')} | '
          'ligas ${availableLeagues.where(m.ligaActiva).length}/${availableLeagues.length} | '
          'gimnasios ${casas.where((g) => g.abierto).length} abiertos, ${casas.where((g) => !g.abierto).length} cerrados | '
          'tronos de otros deportes $tronos | Eternos ${m.eternos.muros.keys.map((o) => m.eternos.deMuro(o).length).fold<int>(0, (a, b) => a + b)} | '
          'dinero ${m.money} | hechos ${m.archivo.hechos.length} | '
          'cambian de peso ${m.archivo.hechos.where((h) => h.datos['que'] == 'peso').length}, vuelven ${m.archivo.hechos.where((h) => h.datos['que'] == 'vuelve').length}, en reserva ${m.reserva.length}');
    }

    // Con CUENTAS=1, en qué se fue y de dónde vino el dinero cada diez años.
    var libro = <String, num>{for (final e in m.cuentasDeLaCarrera.entries) e.key: e.value};
    void cuentas() {
      final dif = {for (final e in m.cuentasDeLaCarrera.entries) if (e.value != (libro[e.key] ?? 0)) e.key: e.value - (libro[e.key] ?? 0)}.entries.toList()
        ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
      print('   cuentas: ${dif.take(14).map((e) => '${e.key} ${e.value ~/ 1000}K').join(', ')}');
      libro = {...m.cuentasDeLaCarrera};
    }

    informe();
    final int fin = m.year + anos;
    int ultimo = m.year;
    while (m.year < fin) {
      final (int, int, int) antes = (m.year, m.month, m.week);
      if (m.pendingEvent case final RandomEvent e) {
        titulos[e.title] = (titulos[e.title] ?? 0) + 1;
        m.decidir(e.orden[r.nextInt(e.orden.length)]);
        continue;
      }
      if (m.isRetired) {
        final bool abierto = (m.segundaVida?.promotora?.activa ?? false) || (m.segundaVida?.agencia?.activa ?? false) || m.segundaVida?.mesa != null;
        if (!abierto) {
          if (vida == 'negocios') cierres++;
          vida = 'negocios';
          m.money = max(m.money, 300000);
          switch (r.nextInt(3)) {
            case 0:
              m.empezarComoComentarista();
            case 1:
              m.empezarComoPromotor(pesos: [m.currentFighter.weightClass], plantillaInicial: 8);
            default:
              m.empezarComoManager(clientesIniciales: 3);
          }
          vidas.add('${m.segundaVida?.promotora?.activa ?? false ? 'promotor' : m.segundaVida?.agencia?.activa ?? false ? 'agente' : 'mesa'} ${m.year}');
        }
        _negocios(m);
        m.pasarElMes();
      } else {
        if (m.clausulaPendiente) m.aceptarClausulaDeCampeon();
        if (m.currentLeagueOffer != null) m.acceptLeagueOffer();
        if (m.currentOffer != null) m.acceptOffer();
        if (m.pendingSponsorOffer != null) m.acceptSponsorOffer();
        m
          ..pendingAgentOffer = null
          ..pendingAgentRenewalOffer = null;
        if (m.scheduledFight != null && m.weeksUntilFight() <= 0) {
          _pelea(m);
          peleas++;
          sinPelear = 0;
        } else {
          sinPelear++;
          peorSinPelear = max(peorSinPelear, sinPelear);
          // Con TRAZA=1, por qué no se pelea.
          if (Platform.environment['TRAZA'] != null && sinPelear > 60 && sinPelear % 20 == 0) {
            print('  ${m.year}/${m.month} sin pelear ${sinPelear * 2} días: liga ${m.currentLeague?.acronym} puesto ${m.currentFighter.rank} quedan ${m.fightsLeftOnContract} '
                'baja ${m.injuredWeeks} suspensión ${m.suspensionMedica} fuera ${m.consecuencias.fuera != null} enfriadas ${m.avancesSinOfertas} '
                'firmada ${m.scheduledFight?.opponent.name} en ${m.scheduledFight == null ? '-' : m.weeksUntilFight()} fatiga ${m.fatigue.round()} edad ${m.currentFighter.age} contrato ${m.currentLeagueOffer != null}');
          }
        }
        final claves = m.selectedTrainSkills.toList();
        if (m.fatigue > 55 || m.injuredWeeks > 0 || claves.isEmpty) {
          m.restFromHome();
        } else {
          m.trainFromHome(claves);
        }
      }
      if ((m.year, m.month, m.week) == antes) {
        parados++;
        if (parados > 60) {
          print('PARADO en ${m.year}/${m.month}/${m.week}: ${m.pendingEvent?.title} oferta ${m.currentOffer != null} contrato ${m.currentLeagueOffer != null}');
          break;
        }
        m.advanceWeek();
      } else {
        parados = 0;
      }
      minimo = min(minimo, m.money);
      if (m.money <= -5000) m.money = 20000;
      if (m.year != ultimo) {
        ultimo = m.year;
        if ((m.year - empieza) % int.parse(Platform.environment['CADA'] ?? '10') == 0) {
          informe();
          if (Platform.environment['CUENTAS'] != null) cuentas();
        }
      }
    }
    final masDeUna = titulos.entries.where((e) => e.value > 3).toList()..sort((a, b) => b.value - a.value);
    print('$cual $semilla: vidas $vidas | cierres $cierres | récord ${m.currentFighter.wins}-${m.currentFighter.losses} | peleas $peleas, lo más sin pelear ${peorSinPelear * 2} días | '
        'mínimo $minimo | decisiones ${titulos.values.fold<int>(0, (a, b) => a + b)} de ${titulos.length} clases; las que más: '
        '${masDeUna.take(10).map((e) => '${e.key} ${e.value}').join(', ')}');
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.mundo.length, m.mundo.length);
    expect(otra.archivo.hechos.length, m.archivo.hechos.length);
    // Con DEJAR=<archivo.json.gz>, la partida, para medir con ella (tool/sim/fluidez.dart).
    if (Platform.environment['DEJAR'] case final String donde) {
      final p = await SharedPreferences.getInstance();
      File(donde).writeAsBytesSync(gzip.encode(utf8.encode(jsonEncode({for (final k in p.getKeys()) k: p.get(k)}))));
    }
  }, timeout: const Timeout(Duration(minutes: 12)));
}
