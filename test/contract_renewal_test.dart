// A quién corta la promotora, y por qué.
//
// Aviso del jugador: llegó a la UFA por la Contender Series con un récord de
// 14-1, ganó su debut, perdió la siguiente y no le renovaron. Medido, el
// problema era real: un 1-2 en el contrato de debut acababa en corte el 79%
// de las veces, y un 0-2 el 100%.
//
// La causa era que la decisión miraba SOLO el tramo que acababa de terminar.
// Un prospecto por el que la promotora acababa de apostar se jugaba el puesto
// exactamente igual que un veterano de 5-10. Y cortar a alguien en su primer
// contrato es admitir que te equivocaste al ficharlo, así que en la realidad
// se aguanta bastante más.
//
// Aparte había un trinquete escondido: la satisfacción de la promotora subía
// 15 por victoria y bajaba 20 por derrota, así que un peleador que ganara la
// mitad de sus peleas veía cómo la promotora se hartaba de él sin remedio.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

/// Los de tu peso, que son los que cuentan aquí: hacer el mundo entero para cada
/// una de las 500 carreras eran tres minutos.
final List<Fighter> _deTuPeso = generateDatabase().where((f) => f.weightClass == 'Lightweight (155 lbs)').toList();

Manager _conRecord(int w, int l, {int edad = 26}) {
  final f = Fighter(
    name: 'Yo', nickname: '', age: edad,
    weightClass: 'Lightweight (155 lbs)',
    striking: 78, grappling: 76, submissions: 74, takedownDefense: 76,
    power: 76, cardio: 78, chin: 77, discipline: 78,
    injuryProneness: 78, fightIq: 77, charisma: 72,
  )
    ..wins = w
    ..losses = l;
  return Manager(name: 'P', currentFighter: f)
    ..initGlobalFighters(_deTuPeso)
    ..isProfessional = true;
}

/// Firma un contrato de UFA del tamaño dado, pelea la secuencia y dice si al
/// terminar se ha quedado sin nada.
bool _leCortan(int tam, List<bool> resultados, Manager m) {
  final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
  m.currentLeagueOffer = LeagueOffer(ufa, tam, 25000);
  m.acceptLeagueOffer();

  for (int k = 0; k < tam; k++) {
    final gana = resultados[k];
    m.currentFighter.history.insert(
        0,
        FightRecord(
          opponentName: 'Rival $k', result: gana ? 'W' : 'L',
          method: 'DEC', round: 3, leagueName: ufa.name,
        ));
    gana ? m.currentFighter.wins++ : m.currentFighter.losses++;
    m.updatePromoterSatisfaction(gana, false);
    m.fightsLeftOnContract -= 1;
    if (m.fightsLeftOnContract == 0) m.evaluateContractRenewal(tam);
  }
  return m.currentLeagueOffer == null && m.currentLeague == null;
}

double _pctCorte(int tam, List<bool> res, int w, int l, {int edad = 26}) {
  const n = 500;
  int cortes = 0;
  for (int i = 0; i < n; i++) {
    if (_leCortan(tam, res, _conRecord(w, l, edad: edad))) cortes++;
  }
  return cortes * 100 / n;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('el corte mira la carrera, no solo el último contrato', () {
    test('un récord equilibrado nunca se corta', () {
      expect(_pctCorte(2, [true, false], 14, 1), 0.0,
          reason: 'un 1-1 en el contrato es renovación segura');
      expect(_pctCorte(2, [false, true], 14, 1), 0.0);
      expect(_pctCorte(4, [true, true, false, false], 14, 1), 0.0,
          reason: 'un 2-2 tampoco');
    });

    test('un prospecto sobrevive a un 1-2 casi siempre', () {
      // Antes: 79%. Un peleador que llega 14-1, gana su debut y pierde las
      // dos siguientes no puede irse a la calle cuatro de cada cinco veces.
      final pct = _pctCorte(3, [true, false, false], 14, 1);
      expect(pct, lessThan(40.0),
          reason: 'cortado el ${pct.toStringAsFixed(0)}% de las veces');
      expect(pct, greaterThan(5.0),
          reason: 'pero tampoco puede ser intocable: perder dos seguidas '
              'tiene que doler. Medido: ${pct.toStringAsFixed(0)}%');
    });

    test('el veterano mediocre lo tiene mucho peor que el prospecto', () {
      // Esto es lo que hace que el récord signifique algo: con el MISMO 1-2
      // en el contrato, lo que decide es quién eres.
      final prospecto = _pctCorte(3, [true, false, false], 14, 1, edad: 26);
      final veterano = _pctCorte(3, [true, false, false], 12, 14, edad: 35);
      expect(veterano, greaterThan(prospecto + 10),
          reason: 'prospecto ${prospecto.toStringAsFixed(0)}%, '
              'veterano ${veterano.toStringAsFixed(0)}%');
    });

    test('cero victorias sigue siendo casi siempre el final', () {
      // Se le deja una rendija a un prospecto —una última pelea— pero no
      // puede convertirse en la norma.
      final pct = _pctCorte(2, [false, false], 14, 1);
      expect(pct, greaterThan(60.0),
          reason: 'no ganar ninguna tiene que costar el puesto casi siempre. '
              'Medido: ${pct.toStringAsFixed(0)}%');
    });
  });

  test('la satisfacción de la promotora no es una cuenta atrás', () {
    // Con +15 por victoria y -20 por derrota, alternar victoria y derrota
    // llevaba la satisfacción a cero pasara lo que pasara.
    final m = _conRecord(10, 10);
    final inicio = m.promoterSatisfaction;
    for (int i = 0; i < 12; i++) {
      m.updatePromoterSatisfaction(i.isEven, false);
    }
    expect(m.promoterSatisfaction, greaterThan(inicio - 25),
        reason: 'ganando la mitad de las peleas, la promotora no puede acabar '
            'aborreciéndote sin remedio. Empezó en $inicio y acabó en '
            '${m.promoterSatisfaction}');
  });
}
