// Cómo se llega a la UFA, y cómo se vuelve.
//
// Dos avisos del jugador: nunca llega una oferta directa de la UFA —había que
// entrar sí o sí por la Contender Series— y si te cortaban, no te volvían a
// llamar jamás por bien que lo hicieras después.
//
// Los dos salían del mismo sitio: el sistema de niveles de liga.
//
//  1. `_currentTier` se calculaba desde el contrato EN VIGOR. Siendo agente
//     libre valía 0, la UFA es nivel 5 y el salto máximo entre ligas era de 4.
//     Resultado: un agente libre no podía recibir una oferta de la UFA nunca,
//     ni de debut ni de vuelta. Ahora el nivel sale del historial: haber
//     peleado en un sitio no se olvida.
//  2. La regla "con 9+ victorias netas ya no te interesan ligas de tu mismo
//     nivel, sube" no contemplaba estar ya en lo más alto, donde no hay nada
//     por encima. Excluía la UFA de forma permanente a cualquiera al que le
//     fuera bien.
//  3. Todas las vías alternativas de reputación topaban en prestigio 95 y la
//     UFA tiene 100, así que la única puerta era reputación 120.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Fighter _peleador({required int w, required int l, int stat = 82}) => Fighter(
      name: 'Yo', nickname: '', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: stat, grappling: stat - 2, submissions: stat - 4,
      takedownDefense: stat - 2, power: stat, cardio: stat,
      chin: stat, discipline: 78, injuryProneness: 78,
      fightIq: stat, charisma: 72,
    )
      ..wins = w
      ..losses = l
      ..winStreak = 6;

Manager _libre(Fighter f, {List<String> historial = const []}) {
  final m = Manager(name: 'P', currentFighter: f)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true;
  m.firstLeagueOfferSent = true;
  m.currentLeague = null;
  m.currentLeagueOffer = null;
  for (final liga in historial) {
    f.history.insert(
        0,
        FightRecord(
          opponentName: 'X', result: 'W', method: 'DEC', round: 3,
          leagueName: liga,
        ));
  }
  return m;
}

/// ¿Cuántas de `n` carreras reciben una oferta de la liga pedida?
int _vecesQueLlama(String acronimo, Manager Function() crear,
    {int n = 20, int semanas = 120}) {
  int veces = 0;
  for (int i = 0; i < n; i++) {
    final m = crear();
    for (int s = 0; s < semanas; s++) {
      m.advanceWeek();
      final o = m.currentLeagueOffer;
      if (o != null) {
        if (o.league.acronym == acronimo) {
          veces++;
          break;
        }
        m.currentLeagueOffer = null; // se rechaza y se sigue mirando
      }
      if (m.isRetired) break;
    }
  }
  return veces;
}

String get _ufa =>
    availableLeagues.firstWhere((l) => l.acronym == 'UFA').name;
String get _pfc =>
    availableLeagues.firstWhere((l) => l.acronym == 'PFC').name;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la Contender Series no es la única puerta a la UFA', () {
    // Un invicto del circuito con stats de élite tiene que poder recibir la
    // llamada directa. Pasa en el deporte real con los regionales que arrasan.
    final veces = _vecesQueLlama('UFA',
        () => _libre(_peleador(w: 16, l: 1, stat: 84)));
    expect(veces, greaterThan(10),
        reason: 'un 16-1 con 84 de media tiene que interesarle a la UFA sin '
            'pasar por la Contender Series. Recibió oferta en $veces de 20');
  });

  test('te vuelven a llamar si te reconstruyes', () {
    // Estuvo en la UFA, le cortaron, y ha vuelto a ganar fuera.
    final veces = _vecesQueLlama(
        'UFA',
        () => _libre(_peleador(w: 18, l: 4, stat: 84),
            historial: [_ufa, _ufa, _ufa]));
    expect(veces, greaterThan(10),
        reason: 'que te corten no puede ser una condena de por vida. '
            'Le llamaron en $veces de 20');
  });

  test('pero no llaman a cualquiera', () {
    // El control: si esto también recibiera ofertas, es que se ha abierto
    // demasiado la mano y la UFA dejaría de significar nada.
    final mediocre = _vecesQueLlama(
        'UFA',
        () => _libre(_peleador(w: 10, l: 8, stat: 68),
            historial: [_pfc]));
    expect(mediocre, lessThan(4),
        reason: 'un 10-8 con 68 de media no puede recibir ofertas de la UFA. '
            'Las recibió en $mediocre de 20');
  });

  test('haber peleado arriba no se olvida al quedarte sin contrato', () {
    // Comprobación directa del fallo de origen: el mismo peleador, con y sin
    // historial en una liga grande, siendo agente libre en los dos casos.
    final conPasado = _vecesQueLlama(
        'UFA',
        () => _libre(_peleador(w: 13, l: 3, stat: 81),
            historial: [_pfc, _pfc, _pfc]));
    expect(conPasado, greaterThan(8),
        reason: 'con tres peleas en una liga de primer nivel detrás, estar sin '
            'contrato no puede cerrarte la puerta de arriba. '
            'Recibió oferta en $conPasado de 20');
  });
}
