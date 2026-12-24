// La vida de pareja (lib/vida.dart) llega vivas de lo que vivas. El jugador
// (diciembre de 2026): «lo suyo es que casi todas las carreras tengas
// posibilidad de casarte e hijos».
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/separacion.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';

import 'apoyo/mundo.dart';
import 'apoyo/vida_de_deporte.dart';

Fighter _yo() => Fighter(
      name: 'Juan Prueba', nickname: '', age: 27, weightClass: kLigero, striking: 70, grappling: 70, submissions: 70, //
      takedownDefense: 70, power: 70, cardio: 70, chin: 70, discipline: 70, injuryProneness: 70, fightIq: 70, charisma: 70,
    );

Manager _promotor() {
  final m = Manager(name: 'P', currentFighter: _yo())
    ..initGlobalFighters(mundoDe())
    ..paisDelJugador = 'España'
    ..isRetired = true
    ..retirementReason = 'Promotor'
    ..money = 3000000;
  return m..empezarComoPromotor();
}

Manager _entrenador({int edad = 27}) {
  final m = Manager(name: 'P', currentFighter: _yo())..initGlobalFighters(mundoDe());
  return m
    ..money = 60000
    ..empezarComoEntrenadorLibre(
        entrenadorLibre(nombre: 'Javier Robles', edad: edad, pasado: PasadoDeEntrenador.veterano, especialidad: 'lucha', ano: m.year),
        pais: 'España');
}

/// Pasa los meses diciendo que sí a lo tuyo. (¿boda?, ¿hijos?)
(bool, bool) _vive(Manager m, int anos, void Function(Manager) mes) {
  bool boda = false, hijos = false;
  final int fin = m.year + anos;
  final String titular = m.currentFighter.name;
  while (m.year < fin) {
    mes(m);
    while (m.pendingEvent != null) {
      final int moral = m.currentFighter.morale;
      final bool deCasa = m.pendingEvent!.title == 'La boda';
      m.decidir(0);
      if (deCasa && m.isRetired) expect(m.currentFighter.morale, moral, reason: 'la moral es de quien pelea');
    }
    boda = boda || m.vida.estado == EstadoSentimental.casado;
    hijos = hijos || m.vida.hijos > 0;
    if (boda && hijos) break;
  }
  expect(titular, isNotEmpty);
  return (boda, hijos);
}

void main() {
  tearDown(() => sembrarAzar(null));

  for (final (String que, Manager Function() nueva, void Function(Manager) mes) in [
    ('promotor', _promotor, (Manager m) => m.pasarElMes()),
    ('entrenador', _entrenador, (Manager m) => m.pasarElMes()),
  ]) {
    test('de $que, casi siempre hay boda e hijos si quieres', () {
      int bodas = 0, padres = 0;
      for (int s = 1; s <= 8; s++) {
        sembrarAzar(s);
        final (b, h) = _vive(nueva(), 12, mes);
        if (b) bodas++;
        if (h) padres++;
      }
      expect(bodas, greaterThanOrEqualTo(7));
      expect(padres, greaterThanOrEqualTo(6));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  test('viviendo del judo o del boxeo, también', () {
    int bodas = 0;
    for (final (int s, Deporte d) in const [(1, Deporte.judo), (2, Deporte.boxeo), (3, Deporte.sinGi)]) {
      sembrarAzar(s);
      final m = vidaEn(d, edad: 21, base: 68);
      final j = JuegaSolo(m, s, alSuceso: (e) {
        m.decidir(0);
        return true;
      });
      for (int a = 0; a < 10 && m.vida.estado != EstadoSentimental.casado && m.vida.ex.isEmpty; a++) {
        j.anos(1);
      }
      if (m.vida.estado == EstadoSentimental.casado || m.vida.ex.isNotEmpty) bodas++;
    }
    expect(bodas, greaterThanOrEqualTo(2));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('el entrenador que empieza con hijos tiene con quién', () {
    sembrarAzar(4);
    final m = _entrenador(edad: 42);
    expect(m.vida.hijos, greaterThan(0));
    expect(m.vida.estado, EstadoSentimental.casado);
    expect(m.vida.pareja, isNotEmpty);
  });

  test('los hijos de antes no se van con tu segunda pareja', () {
    sembrarAzar(5);
    final m = _promotor();
    m.vida = Vida(estado: EstadoSentimental.pareja, pareja: 'Laura', hijos: 2, nacimientos: [m.year - 9, m.year - 1], hijosDeAntes: 1);
    m.asegurarLosTuyos();
    m.separarse();
    expect(m.hijosFueraDeCasa, [1]);
    expect(Vida.fromJson(m.vida.toJson()).hijosDeAntes, 1);
  });
}
