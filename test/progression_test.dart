// Regresión del balance de progresión de habilidades.
//
// Fija las reglas de diseño del sistema para que un retoque futuro no vuelva a
// romperlo. El fallo original: el sparring sumaba un fijo por calidad del
// compañero y topaba en 40%, dando ~3,6 puntos por sesión a CUALQUIER nivel de
// habilidad — a nivel 91 rendía 180 veces más que entrenar y la curva de
// dificultad no se aplicaba.
import 'package:flutter_test/flutter_test.dart';
import 'dart:math';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';

const int _samples = 3000;

Manager _mgr() {
  final f = Fighter(
    name: 'Probe', nickname: '', age: 24, weightClass: 'Peso Ligero',
    striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
    power: 60, cardio: 60, chin: 60, discipline: 60,
    injuryProneness: 60, fightIq: 60, charisma: 60,
  );
  // isProfessional: durante el torneo IMMAF no hay lesiones a propósito, así
  // que para medir el sistema de lesiones hace falta un peleador ya profesional.
  return Manager(name: 'Probe', currentFighter: f)..isProfessional = true;
}

Fighter _rival() => Fighter(
      name: 'Rival', nickname: '', age: 24, weightClass: 'Peso Ligero',
      striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
      power: 60, cardio: 60, chin: 60, discipline: 60,
      injuryProneness: 60, fightIq: 60, charisma: 60,
    );

/// Puntos de sub-habilidad ganados por sesión en [keys], partiendo de [level].
double _rate(Manager m, List<String> keys, int level, String Function() run) {
  int total = 0, valid = 0;
  for (int i = 0; i < _samples; i++) {
    m.currentFighter.initSubSkills();
    for (final k in m.currentFighter.subSkills.keys.toList()) {
      m.currentFighter.subSkills[k] = level;
    }
    m.fatigue = 0;
    m.injuredWeeks = 0;
    m.money = 99999999;
    m.scheduledFight = ScheduledFight(_rival(), 14, 12, 2030, 1000);
    final r = run();
    if (r.contains('LESI') || r.contains('ABORTADO')) continue;
    valid++;
    for (final k in keys) {
      total += (m.currentFighter.subSkills[k] ?? level) - level;
    }
  }
  return valid == 0 ? 0 : total / valid;
}

double _injuryRate(Manager m, {required double fatigue, int muestras = _samples}) {
  int hurt = 0;
  final staff = m.currentStaff;
  for (int i = 0; i < muestras; i++) {
    // Son años de sesiones: al fisio también le llegan ofertas, y se puede ir.
    m.currentStaff = staff;
    m.tecnicos
      ..oferta = null
      ..acabo = null;
    m.fatigue = fatigue;
    m.injuredWeeks = 0;
    m.scheduledFight = null;
    // Cada lesión puede dejar una crónica, y las crónicas ahora suben el
    // riesgo hasta un 90%. En 9.000 muestras las dos muestras acumulan tres
    // crónicas de gravedad aleatoria, y ese ruido —mucho mayor que los 2,7
    // puntos que aporta el fisio— hacía el test intermitente. Aquí se mide
    // el efecto del staff, así que el cuerpo tiene que partir igual siempre.
    m.currentFighter.chronicInjuries.clear();
    if (m.trainSubSkills([kJab, kCruzado]).contains('LESI')) hurt++;
  }
  return hurt * 100 / muestras;
}

void main() {
  final elite = availableSparringPartners.firstWhere((p) => p.cost == 25000);
  final legend = availableSparringPartners.firstWhere((p) => p.cost == 15000);

  group('progresión de habilidades', () {
    test('el sparring respeta la curva de dificultad', () {
      final m = _mgr();
      final bajo = _rate(m, elite.boostedSubSkills, 58,
          () => m.conductCampWeekSparring(elite));
      final alto = _rate(m, elite.boostedSubSkills, 91,
          () => m.conductCampWeekSparring(elite));
      // A nivel legendario debe rendir muchísimo menos que con un peleador
      // verde. Antes era una tasa plana: bajo == alto.
      expect(alto, lessThan(bajo / 5),
          reason: 'el sparring de élite no puede rendir igual a nivel 91 que a 58');
    });

    test('el sparring supera al camp pero sin dispararse', () {
      final m = _mgr();
      for (final lv in [65, 78]) {
        final camp = _rate(m, [kJab, kCruzado, kGancho], lv,
            () => m.conductCampWeekTrainingMulti([kJab, kCruzado, kGancho]));
        final spar = _rate(m, elite.boostedSubSkills, lv,
            () => m.conductCampWeekSparring(elite));
        expect(spar, greaterThan(camp),
            reason: 'a nivel $lv el sparring debe seguir siendo mejor que el camp');
        expect(spar, lessThan(camp * 5),
            reason: 'a nivel $lv el sparring no puede quintuplicar al camp');
      }
    });

    test('el compañero de \$25.000 rinde más que el de \$15.000', () {
      expect(elite.qualityLevel, greaterThan(legend.qualityLevel),
          reason: 'pagar más debe comprar mejor calidad, no la misma');
      final m = _mgr();
      final caro = _rate(m, elite.boostedSubSkills, 65,
          () => m.conductCampWeekSparring(elite));
      final barato = _rate(m, legend.boostedSubSkills, 65,
          () => m.conductCampWeekSparring(legend));
      expect(caro, greaterThan(barato));
    });

    test('el abanico del compañero no multiplica los puntos por sesión', () {
      // Un compañero cubre 6 habilidades pero solo 3 pueden mejorar por sesión:
      // su variedad da flexibilidad, no el doble de progreso.
      expect(elite.boostedSubSkills.length, greaterThan(3));
      final m = _mgr();
      final pts = _rate(m, elite.boostedSubSkills, 65,
          () => m.conductCampWeekSparring(elite));
      expect(pts, lessThanOrEqualTo(3.0),
          reason: 'como mucho 3 habilidades por sesión, y no todas aciertan');
    });
  });

  group('talento por carrera', () {
    test('el sorteo reparte perfiles variados, con los cracks escasos', () {
      final rng = Random(7); // semilla fija: test determinista
      final cuenta = <String, int>{};
      for (int i = 0; i < 3000; i++) {
        final f = _mgr().currentFighter..rollCareerPotential(rng);
        cuenta[f.talentGrade] = (cuenta[f.talentGrade] ?? 0) + 1;
      }
      expect(cuenta.length, greaterThanOrEqualTo(5),
          reason: 'deben salir perfiles muy distintos entre carreras');
      final generacional = (cuenta['GENERACIONAL'] ?? 0) / 3000;
      expect(generacional, greaterThan(0.01),
          reason: 'un prospecto generacional tiene que ser posible');
      expect(generacional, lessThan(0.14),
          reason: 'pero raro: si sale a menudo deja de significar nada');
      // El jugador: "que salir como gran prospecto sea un poco más probable,
      // pero difícil", y luego "que salga más, que la gente se pique".
      // Y "más generoso". Generacional y gran prospecto, en torno al 37%.
      final cracks = generacional + (cuenta['GRAN PROSPECTO'] ?? 0) / 3000;
      expect(cracks, inInclusiveRange(0.33, 0.41), reason: '$cuenta');
      // De prometedor para arriba, dos de cada tres; los malos siguen saliendo.
      final buenos = cracks + (cuenta['PROMETEDOR'] ?? 0) / 3000;
      expect(buenos, inInclusiveRange(0.60, 0.70), reason: '$cuenta');
      final malos = ((cuenta['LIMITADO'] ?? 0) + (cuenta['DE OFICIO'] ?? 0)) / 3000;
      expect(malos, inInclusiveRange(0.11, 0.19), reason: '$cuenta');
    });

    test('el talento cambia de verdad el ritmo de progreso', () {
      double avanceEn(int talent, int cap) {
        final m = _mgr();
        m.currentFighter
          ..talent = talent
          ..potentialCap = cap
          ..initSubSkills();
        for (final k in m.currentFighter.subSkills.keys.toList()) {
          m.currentFighter.subSkills[k] = 62;
        }
        int total = 0;
        for (int i = 0; i < 1200; i++) {
          m.fatigue = 0;
          m.injuredWeeks = 0;
          final antes = m.currentFighter.subSkills[kJab] ?? 62;
          m.trainSubSkills([kJab, kCruzado]);
          total += (m.currentFighter.subSkills[kJab] ?? antes) - antes;
          m.currentFighter.subSkills[kJab] = 62; // aislamos el nivel
        }
        return total / 1200;
      }

      final crack = avanceEn(93, 95);
      final oficio = avanceEn(21, 73);
      expect(crack, greaterThan(oficio * 1.5),
          reason: 'un generacional debe asimilar el trabajo mucho más rápido');
    });

    test('el techo natural frena de verdad al pasarlo', () {
      double avanceEn(int nivel, int cap) {
        final m = _mgr();
        m.currentFighter
          ..talent = 60
          ..potentialCap = cap
          ..initSubSkills();
        int total = 0;
        for (int i = 0; i < 2000; i++) {
          m.fatigue = 0;
          m.injuredWeeks = 0;
          // Se mide solo el freno: el techo vivo sube con un año de trabajo.
          m.currentFighter.potentialCap = cap;
          m.currentFighter.subSkills[kJab] = nivel;
          m.currentFighter.subSkills[kCruzado] = nivel;
          m.trainSubSkills([kJab, kCruzado]);
          total += (m.currentFighter.subSkills[kJab] ?? nivel) - nivel;
        }
        return total / 2000;
      }

      // Mismo nivel de habilidad, distinto techo personal
      final dentro = avanceEn(76, 84); // aún por debajo de su techo
      final pasado = avanceEn(76, 72); // ya lo ha superado
      expect(pasado, lessThan(dentro / 2),
          reason: 'pasado tu techo cada punto tiene que costar muchísimo más');
    });
  });

  group('ruptura de techo', () {
    Fighter rival(int stat) => Fighter(
          name: 'R', nickname: '', age: 26, weightClass: 'Peso Ligero',
          striking: stat, grappling: stat, submissions: stat,
          takedownDefense: stat, power: stat, cardio: stat, chin: stat,
          discipline: 60, injuryProneness: 65, fightIq: stat, charisma: 60,
        );

    /// Techo ganado tras [n] victorias con el método y edad dados.
    int subida(String metodo, int edad, {int ventajaRival = 8, int n = 400}) {
      final m = _mgr();
      final f = m.currentFighter
        ..age = edad
        ..potentialCap = 80
        ..wins = 20
        ..kos = 20; // ratio de finalización perfecto
      for (int i = 0; i < n; i++) {
        f.potentialCap = 80; // aislamos cada intento
        m.tryCareerBreakthrough(true, metodo, rival(f.striking + ventajaRival));
        if (f.potentialCap > 80) return 1;
      }
      return 0;
    }

    test('ganar por decisión nunca rompe el techo', () {
      expect(subida('DEC', 22), 0,
          reason: 'el techo solo se rompe finalizando, no ganando a los puntos');
    });

    test('pasados los 30 ya no se amplía el techo', () {
      expect(subida('KO', 33), 0,
          reason: 'a los 33 el margen de desarrollo ya no existe');
      expect(subida('KO', 22), 1,
          reason: 'a los 22 sí debe ser posible');
    });

    test('una carrera de fenómeno joven puede llegar a +90', () {
      int llegaron = 0;
      for (int c = 0; c < 200; c++) {
        final m = _mgr();
        final f = m.currentFighter..potentialCap = 80;
        for (int edad = 21; edad <= 29; edad++) {
          f.age = edad;
          for (int i = 0; i < 5; i++) {
            f.wins++;
            f.kos++; // finaliza siempre
            m.tryCareerBreakthrough(
                true, 'KO', rival(f.striking + 8));
          }
        }
        if (f.potentialCap >= 90) llegaron++;
        expect(f.potentialCap, lessThanOrEqualTo(Manager.kHardPotentialCap),
            reason: 'nadie puede pasar del tope duro del juego');
      }
      expect(llegaron / 200, greaterThan(0.4),
          reason: 'una carrera impecable siendo joven tiene que poder dar +90');
    });

    test('una carrera del montón NO llega a +90', () {
      int llegaron = 0;
      for (int c = 0; c < 200; c++) {
        final m = _mgr();
        final f = m.currentFighter..potentialCap = 80;
        for (int edad = 22; edad <= 30; edad++) {
          f.age = edad;
          for (int i = 0; i < 4; i++) {
            f.wins++;
            // 30% de finalizaciones, rivales de su nivel
            final finish = (c + i) % 10 < 3;
            if (finish) f.kos++;
            m.tryCareerBreakthrough(
                true, finish ? 'KO' : 'DEC', rival(f.striking));
          }
        }
        if (f.potentialCap >= 90) llegaron++;
      }
      // No se exige 0 clavado: el sistema tiene un componente de suerte a
      // propósito y una carrera del montón puede dar la campanada muy de
      // vez en cuando. Lo que no puede es ser lo normal.
      expect(llegaron / 200, lessThan(0.04),
          reason: 'si vas de decisión en decisión llegas a la élite con 80 '
              'de media, que es justo lo que debe doler');
    });
  });

  group('lesiones', () {
    test('existe riesgo real en fresco y la fatiga lo dispara', () {
      final m = _mgr();
      final fresco = _injuryRate(m, fatigue: 0);
      final cansado = _injuryRate(m, fatigue: 70);
      // Antes con el jugador en 60 el umbral daba lesión IMPOSIBLE en fresco
      expect(fresco, greaterThan(0.2), reason: 'entrenar nunca es gratis del todo');
      expect(fresco, lessThan(3.0), reason: 'pero en fresco no puede ser una ruleta');
      expect(cansado, greaterThan(fresco * 2),
          reason: 'entrenar reventado tiene que salir caro');
    });

    test('más resistencia = menos lesiones', () {
      // El campo injuryProneness se usa como RESISTENCIA en toda la base de
      // datos (valores 70-90). Antes la fórmula lo aplicaba al revés vía el
      // fisio, así que contratar staff médico te lesionaba más.
      // Se mide con fatiga alta: ahi la diferencia absoluta es mayor y el
      // test no depende del ruido del muestreo.
      final debil = _mgr()..currentFighter.injuryProneness = 45;
      final duro = _mgr()..currentFighter.injuryProneness = 95;
      final tDebil = _injuryRate(debil, fatigue: 70);
      final tDuro = _injuryRate(duro, fatigue: 70);
      expect(tDuro, lessThan(tDebil - 0.5),
          reason: 'aguantar mas tiene que traducirse en menos lesiones');
    });

    test('el fisioterapeuta reduce las lesiones, no las aumenta', () {
      // La diferencia es proporcional al riesgo, y el riesgo se rebajó a un
      // cuarto al arreglar el exceso de lesiones: medido a fatiga 85, 4,6%
      // sin staff frente a 3,4% con fisio.
      final sinStaff = _mgr()..currentStaff = availableStaff[0];
      final conFisio = _mgr()
        ..currentStaff = availableStaff.firstWhere((s) => s.injuryReduction > 0);
      // Muestra grande y fatiga alta: con 3.000 muestras el error de muestreo
      // se comia el margen y el test salia intermitente.
      final tSin = _injuryRate(sinStaff, fatigue: 85, muestras: 15000);
      final tCon = _injuryRate(conFisio, fatigue: 85, muestras: 15000);
      expect(tCon, lessThan(tSin),
          reason: 'el fisio tiene que reducir las lesiones');
    });
  });
}
