// Tu hijo se hace peleador y puedes ser su entrenador. El jugador (diciembre
// de 2026): "lo que sí puede pasar es que tu hijo se haga peleador y seas su
// entrenador".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/vida.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f() => Fighter(
      name: 'Javier Robles', nickname: '', age: 44, weightClass: 'Lightweight (155 lbs)',
      striking: 85, grappling: 85, submissions: 80, takedownDefense: 85,
      power: 82, cardio: 80, chin: 75, discipline: 80,
      injuryProneness: 75, fightIq: 85, charisma: 70,
    );

Manager _retirado() => Manager(name: 'P', currentFighter: _f())
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..isRetired = true
  ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('tu hijo debuta con 0-0 en una liga pequeña, con tu apellido y techo de familia', () {
    final m = _retirado();
    final Fighter h = m.tuHijoSeHacePeleador(rng: Random(3))!;
    expect(h.name, endsWith('Robles'));
    expect(h.age, 18);
    expect(h.wins + h.losses, 0);
    expect(h.creado, isTrue);
    expect(h.potentialCap, greaterThanOrEqualTo(78));
    final l = availableLeagues.firstWhere((l) => l.acronym == ligaDeEtiqueta(h.leagueTag));
    expect(l.prestige, lessThan(kPrestigioLigaDeEntrada), reason: 'empieza abajo');
    expect(m.mundo.contains(h), isTrue);
    expect(m.hijoPorEntrenar, h.name);
    expect(m.hijosPeleadores, [h.name]);
  });

  test('ser su entrenador: pasa a ser tu pupilo', () {
    final m = _retirado();
    final Fighter h = m.tuHijoSeHacePeleador(rng: Random(4))!;
    m.entrenarATuHijo();
    expect(m.entrenando, isTrue);
    expect(m.currentFighter.name, h.name);
    expect(m.entrenador!.nombre, 'Javier Robles');
    expect(m.hijoPorEntrenar, isNull);
  });

  test('si ya entrenas, entra en tu establo aunque esté lleno', () {
    final m = _retirado();
    final Fighter pupilo = m.mundo.firstWhere((f) => f.age < 28 && f.wins > 2);
    m.empezarComoEntrenador(pupilo);
    final Fighter h = m.tuHijoSeHacePeleador(rng: Random(5))!;
    expect(m.companeros, contains(h.name));
    expect(m.hijoPorEntrenar, isNull);
  });

  test('al cumplir 18, cuatro de cada diez quieren pelear; cada hijo se mira una vez', () {
    int pelean = 0;
    for (int i = 0; i < 200; i++) {
      final m = _retirado();
      m.vida
        ..hijos = 1
        ..nacimientos = [m.year - 18];
      m.tuHijoSiCumple18(rng: Random(i));
      expect(m.vida.hijosMayores, 1);
      m.tuHijoSiCumple18(rng: Random(i + 1000));
      expect(m.hijosPeleadores.length, lessThanOrEqualTo(1), reason: 'una vez');
      if (m.hijosPeleadores.isNotEmpty) pelean++;
    }
    expect(pelean, inInclusiveRange(55, 105), reason: '$pelean de 200');
    expect(techoDelHijo(90, Random(1)), greaterThan(techoDelHijo(60, Random(1))));
  });

  test('se guarda', () async {
    final m = _retirado();
    m.vida
      ..hijos = 2
      ..nacimientos = [2010, 2014];
    final Fighter h = m.tuHijoSeHacePeleador(rng: Random(6))!;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.vida.nacimientos, [2010, 2014]);
    expect(c.hijosPeleadores, [h.name]);
    expect(c.hijoPorEntrenar, h.name);
    expect(c.delMundo(h.name)?.creado, isTrue);
  });

  // Dentro del modo entrenador (el jugador: "que sea dentro de modo
  // entrenador"): el entrenador que empieza de cero también tiene un hijo
  // que crece, y cuando cumple los 18 y quiere pelear, entra en tu establo.
  Manager libre({int edad = 42}) {
    final m = Manager(name: 'P', currentFighter: _f());
    final e = entrenadorLibre(
        nombre: 'Javier Robles', edad: edad, pasado: PasadoDeEntrenador.veterano, especialidad: 'lucha', ano: m.year);
    m
      ..initGlobalFighters(generateDatabase())
      ..rellenarPlantillas()
      ..ponerMundoAlDia()
      ..empezarComoEntrenadorLibre(e, pais: 'España');
    return m;
  }

  test('el entrenador de cero tiene un hijo que aún no ha cumplido los 18', () {
    for (int i = 0; i < 5; i++) {
      final m = libre();
      expect(m.vida.hijos, greaterThanOrEqualTo(1));
      expect(m.vida.nacimientos.length, m.vida.hijos);
      expect(m.edadDelHijoQueCrece, inInclusiveRange(2, 16));
    }
    expect(libre(edad: 26).vida.hijos, 0, reason: 'con 26 años, todavía no');
  });

  test('entrenando: al cumplir 18 y querer pelear, tu hijo entra en tu establo con tu apellido', () {
    final m = libre();
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(2)).first);
    expect(m.entrenando, isTrue);
    m.vida.nacimientos[0] = m.year - 18;
    // Hasta que uno quiera: cuatro de cada diez.
    for (int i = 0; m.hijosPeleadores.isEmpty && i < 40; i++) {
      m.vida.hijosMayores = 0;
      m.tuHijoSiCumple18(rng: Random(i));
    }
    final String hijo = m.hijosPeleadores.single;
    expect(hijo, endsWith('Robles'));
    expect(m.companeros, contains(hijo));
    expect(m.esTuHijo(hijo), isTrue);
    expect(m.hijoPorEntrenar, isNull);
  });

  test('sin pupilo todavía: tu hijo es el primero entre los que quieren que les entrenes', () {
    final m = libre();
    final Fighter h = m.tuHijoSeHacePeleador(rng: Random(7))!;
    expect(m.candidatosAPupiloAhora(rng: Random(1)).first.name, h.name);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(1)).first);
    expect(m.currentFighter.name, h.name);
    expect(m.tusHijosLibres, isEmpty);
  });
}
