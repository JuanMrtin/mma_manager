// Octava tanda, la inmersión: los mensajes del móvil (lib/mensajes.dart), tu
// historia (lib/hitos.dart) y la cartelera (lib/cartelera.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/cartelera.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mensajes.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    );

Manager _pro({String liga = 'AFL'}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == liga)
    ..fightsLeftOnContract = 5
    ..money = 50000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  return m;
}

/// Una pelea terminada, como la cierra la pantalla.
void _pelea(Manager m, String rival, {required bool gana, String metodo = 'KO/TKO', bool titulo = false}) {
  m.resolveProfessionalFight(
      opponent: _f(rival, nivel: 60)..rank = 99,
      playerWon: gana,
      isDraw: false,
      winMethod: metodo,
      round: 1,
      finalPurse: 1000,
      originalContractSize: 5,
      saludCabeza: 95);
  m.calificarPelea(
      resultado: gana ? 'W' : 'L', metodo: metodo, asalto: 1, maxAsaltos: 3, rival: rival, tituloGanado: titulo);
}

void main() {
  test('los textos de los mensajes, para cada caso', () {
    final r = Random(1);
    expect(mensajeDeMama(r, gano: true, ko: false, titulo: true), isNotEmpty);
    expect(mensajeDeMama(r, gano: false, ko: true, titulo: false), isNotEmpty);
    expect(mensajeDelEntrenador(r, nota: 9, gano: true), isNotEmpty);
    expect(mensajeDelRival(r, ganoEl: true, eraRival: true), isNotEmpty);
    expect(mensajeDelAgente(r, rival: 'X', liga: 'AFL'), contains('X'));
    expect(mensajeDelPupilo(r, gano: true, nota: 8.5), isNotEmpty);
    expect(mensajeDeCumpleanos(r, 30), contains('30'));
    final x = Mensaje(de: kMama, texto: 'Hola', ano: 2026, mes: 3, dia: 4);
    expect(Mensaje.fromJson(x.toJson())!.texto, 'Hola');
  });

  test('tras una pelea te escriben y se apunta tu historia', () {
    final m = _pro();
    _pelea(m, 'Primer Rival', gana: true);
    final de = m.mensajes.map((x) => x.de).toSet();
    expect(de, containsAll([kMama, kTuEntrenador, 'Primer Rival']));
    expect(m.mensajesSinLeer, greaterThanOrEqualTo(3));
    m.leerConversacion(kMama);
    expect(m.mensajes.where((x) => x.de == kMama).every((x) => x.leido), isTrue);
    final titulos = m.hitos.map((h) => h.titulo).toList();
    expect(titulos, contains('Debut profesional'));
    expect(titulos, contains('Primera victoria como profesional'));
    expect(titulos, contains('Primera pelea terminada antes del límite'));
    _pelea(m, 'Segundo Rival', gana: true);
    expect(m.hitos.where((h) => h.titulo == 'Debut profesional'), hasLength(1), reason: 'el debut es uno');
    _pelea(m, 'Tercer Rival', gana: true, titulo: true);
    expect(m.hitos.last.tipo, TipoHito.titulo);
  });

  test('las ofertas llegan por el agente o la promotora, y el rival escribe al firmar', () {
    final m = _pro();
    for (int i = 0; i < 400 && m.currentOffer == null; i++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(m.currentOffer, isNotNull);
    expect(m.mensajes.first.texto, contains(m.currentOffer!.opponent.name));
    final String rival = m.currentOffer!.opponent.name;
    m.acceptOffer();
    expect(m.mensajes.first.de, rival);
  });

  test('entrenando, quien te escribe es tu pupilo; y la historia sigue', () {
    final m = _pro();
    m.retire('Se retira', voluntaria: true);
    expect(m.hitos.last.tipo, TipoHito.retirada);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(2)).first);
    expect(m.hitos.map((h) => h.tipo), containsAll([TipoHito.entrenador, TipoHito.pupilo]));
    m
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
    // Sin establo: sus peleadores también escriben (fechas, lesiones), y aquí se
    // mira lo que escribe el pupilo.
    m.companeros.clear();
    m.mensajes.clear();
    _pelea(m, 'Rival del Pupilo', gana: true);
    // Escribe el pupilo (y, alguna semana, el establo); tu madre o tu
    // entrenador, no: entrenando, el entrenador eres tú.
    final Set<String> chats = m.mensajes.map((x) => x.chat).toSet();
    expect(chats, contains(m.currentFighter.name));
    expect(chats.intersection({kMama, kTuEntrenador}), isEmpty);
  });

  test('la cartelera: el estelar arriba, los preliminares abajo, y la noche con número', () {
    expect(posicionEnCartel(cincoAsaltos: true, rango: 7, tiron: 10), PosicionEnCartel.estelar);
    expect(posicionEnCartel(cincoAsaltos: false, rango: 8, tiron: 10), PosicionEnCartel.coestelar);
    expect(posicionEnCartel(cincoAsaltos: false, rango: 99, tiron: 70), PosicionEnCartel.coestelar);
    expect(posicionEnCartel(cincoAsaltos: false, rango: 14, tiron: 10), PosicionEnCartel.principal);
    expect(posicionEnCartel(cincoAsaltos: false, rango: 99, tiron: 10), PosicionEnCartel.preliminares);
    expect(tironPorPosicion(PosicionEnCartel.estelar), greaterThan(tironPorPosicion(PosicionEnCartel.preliminares)));
    final int ahora = numeroDeEvento(prestigio: 99, ano: 2026, mes: 3, semana: 4);
    expect(numeroDeEvento(prestigio: 99, ano: 2027, mes: 3, semana: 4), greaterThan(ahora));
    expect(numeroDeEvento(prestigio: 99, ano: 2026, mes: 3, semana: 4), ahora, reason: 'la misma fecha, la misma noche');
    final m = _pro(liga: 'UFA');
    expect(m.eventoDeLaPelea, startsWith('UFA '));
  });

  test('en una noche numerada de la UFA, sin ranking no se es coestelar', () {
    // Aviso del jugador: "soy coestelar de una UFC numerada siendo unranked,
    // eso es imposible, aunque sea buenísimo y 23-0".
    PosicionEnCartel numerada(int rango, int tiron) =>
        posicionEnCartel(cincoAsaltos: false, rango: rango, tiron: tiron, numeradaDeLasGrandes: true);
    expect(numerada(99, 90), PosicionEnCartel.principal);
    expect(numerada(99, 40), PosicionEnCartel.preliminares);
    expect(numerada(13, 50), PosicionEnCartel.principal);
    expect(numerada(13, 90), PosicionEnCartel.coestelar);
    expect(numerada(8, 0), PosicionEnCartel.coestelar);
    // En una Fight Night, un desconocido con mucho tirón sí puede.
    expect(posicionEnCartel(cincoAsaltos: false, rango: 99, tiron: 70), PosicionEnCartel.coestelar);

    // Una de cada tres noches lleva número; el resto, Fight Night.
    int numeradas = 0;
    for (int mes = 1; mes <= 12; mes++) {
      for (int semana = 1; semana <= 15; semana++) {
        if (esNocheNumerada(prestigio: 100, ano: 2027, mes: mes, semana: semana)) numeradas++;
      }
    }
    expect(numeradas, inInclusiveRange(50, 70));
    expect(esNocheNumerada(prestigio: 62, ano: 2027, mes: 3, semana: 4), isTrue, reason: 'las demás, todas con número');
    expect(numeroDeEvento(prestigio: 100, ano: 2028, mes: 1, semana: 1) -
        numeroDeEvento(prestigio: 100, ano: 2027, mes: 1, semana: 1), 13, reason: 'unas trece al año');

    final m = _pro(liga: 'UFA');
    m.currentFighter.rank = 99;
    // Sin pelea firmada, la noche de hoy.
    expect(m.eventoDeLaPelea,
        esNocheNumerada(prestigio: 100, ano: m.year, mes: m.month, semana: m.week) || m.scheduledFight != null
            ? startsWith('UFA ')
            : 'UFA Fight Night');
    expect(m.eventoEn(2027, 1, 1), anyOf('UFA Fight Night', matches(RegExp(r'^UFA \d+$'))));
  });

  test('en el estelar el tirón se mueve más que en los preliminares', () {
    int subida(PosicionEnCartel p) {
      final m = _pro();
      m.tiron = 40;
      m.calificarPelea(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: 'X', posicion: p);
      return m.tiron - 40;
    }

    expect(subida(PosicionEnCartel.estelar), greaterThan(subida(PosicionEnCartel.preliminares)));
  });

  test('mensajes e historia se guardan', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _pro();
    _pelea(m, 'Rival Guardado', gana: true);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.mensajes.length, m.mensajes.length);
    expect(c.mensajes.first.texto, m.mensajes.first.texto);
    expect(c.hitos.map((h) => h.titulo), m.hitos.map((h) => h.titulo));
  });
}
