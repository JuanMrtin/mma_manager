// Crear carrera eligiendo un peleador que ya existe. El jugador (noviembre de
// 2026): "que al crear una carrera puedas elegir crear un peleador o
// seleccionar uno ya existente; que se busque por nombre en un buscador. Aun
// así la gracia del juego es crear tú el tuyo, pero abrimos esa posibilidad".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/world_sim.dart';

Fighter _de(bool Function(Fighter) cual) => generateDatabase().firstWhere(cual);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('un campeón de la base sigue siendo campeón en su liga', () {
    final f = _de((f) => f.leagueTag == 'UFA' && f.rank == 0 && f.weightClass.startsWith('Lightweight'));
    final m = Manager(name: 'P', currentFighter: f)..empezarConPeleadorExistente();
    expect(m.isProfessional, isTrue);
    expect(m.currentLeague?.acronym, 'UFA');
    expect(m.currentLeagueOffer, isNull, reason: 'nada del Mundial Amateur');
    expect(m.fightsLeftOnContract, 3);
    expect(m.currentFighter.rank, 0);
    expect(m.leagueChampions['UFA_${f.weightClass}']?.fighterName, f.name);
    // Seguidores de campeón de la UFA, no los de un amateur.
    expect(m.currentFighter.socialMediaFollowers, greaterThan(500000));
  });

  test('uno sin ranking de una liga pequeña empieza allí, con pocos seguidores', () {
    final f = _de((f) => f.leagueTag == 'NZF' && f.rank == 99 && f.wins + f.losses > 3);
    final m = Manager(name: 'P', currentFighter: f)..empezarConPeleadorExistente();
    expect(m.currentLeague?.acronym, 'NZF');
    expect(m.currentFighter.rank, 99);
    expect(m.currentFighter.socialMediaFollowers, inInclusiveRange(1000, 20000));
  });

  // El jugador (diciembre de 2026): "cuando seleccionas un peleador que existe
  // y acabas el contrato que ya tenías, solo te llega el contrato de AFL y te
  // obliga". Ya es profesional: le llegan ofertas normales, que puede rechazar.
  for (final antes in [false, true]) {
    test('al acabar su contrato no le llega el primer contrato de la AFL${antes ? ' (partida de antes)' : ''}', () {
      final f = _de((f) => f.leagueTag == 'NZF' && f.rank >= 1 && f.rank <= 5 && f.wins + f.losses > 5);
      final m = Manager(name: 'P', currentFighter: f)
        ..initGlobalFighters(generateDatabase()..removeWhere((x) => x.name == f.name))
        ..empezarConPeleadorExistente();
      expect(m.firstLeagueOfferSent, isTrue);
      // Se acaba el contrato que traía.
      m
        ..currentLeague = null
        ..fightsLeftOnContract = 0
        ..currentLeagueOffer = null
        ..money = 50000;
      // Una partida guardada antes del arreglo no lo tenía apuntado.
      if (antes) m.firstLeagueOfferSent = false;
      bool oferta = false;
      for (int i = 0; i < 80 && !oferta; i++) {
        m.advanceWeek();
        m.pendingEvent = null;
        final o = m.currentLeagueOffer;
        if (o == null) continue;
        expect(o.isFirstPro, isFalse, reason: 'le llegó el primer contrato de ${o.league.acronym}');
        oferta = true;
      }
      expect(oferta, isTrue, reason: 'ninguna promotora le ha ofrecido nada');
    });
  }

  test('un amateur empieza como cualquier carrera nueva', () {
    final f = _de((f) => f.leagueTag == 'AFL' && f.wins + f.losses == 0);
    final m = Manager(name: 'P', currentFighter: f)..empezarConPeleadorExistente();
    expect(m.isProfessional, isFalse);
    expect(m.currentLeagueOffer?.league.acronym, 'IMAF');
  });

  testWidgets('se busca por nombre y se empieza con él; no queda repetido en el mundo', (t) async {
    await t.binding.setSurfaceSize(const Size(400, 900));
    final buscado = _de((f) => f.leagueTag == 'UFA' && f.rank >= 1 && f.rank <= 5 && f.weightClass.startsWith('Featherweight'));
    await t.pumpWidget(const MaterialApp(home: CharacterCreationScreen()));
    await t.pump();
    await t.tap(find.text('ELEGIR UNO QUE YA EXISTE'));
    await t.pump(const Duration(milliseconds: 500));
    await t.enterText(find.byKey(const Key('buscarPeleador')), buscado.name.split(' ').last);
    await t.pump();
    await t.tap(find.text(buscado.name).first);
    await t.pump();
    await t.tap(find.byKey(const Key('botonExistente')));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.text('EMPEZAR CON ${buscado.name.toUpperCase()}'), findsOneWidget);
    await t.tap(find.byKey(const Key('botonExistente')));
    for (int i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 200));
    }
    final home = t.widget<HomeScreen>(find.byType(HomeScreen));
    final m = home.manager;
    expect(m.currentFighter.name, buscado.name);
    expect(m.currentLeague?.acronym, 'UFA');
    expect(m.mundo.where((f) => f.name == buscado.name), isEmpty, reason: 'él es el jugador, no un rival');
    // Conserva su número: la noticia y el ranking dicen lo mismo.
    final ranking = m.getLeagueRanking(m.currentLeague!);
    expect(ranking.indexWhere((f) => identical(f, m.currentFighter)), buscado.rank,
        reason: 'el campeón va primero, así que el #${buscado.rank} está en esa posición');
    expect(m.currentFighter.rank, buscado.rank);
    expect(m.pressRating, greaterThan(60), reason: 'un top 5 de la UFA no es "emergente"');
    expect(ligaDeEtiqueta(buscado.leagueTag), 'UFA');
    // Los temporizadores de la pantalla de inicio (anuncio, avisos) se dejan correr.
    await t.pump(const Duration(seconds: 30));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 30));
  });
}
