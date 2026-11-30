// Aviso del jugador: "si subo porque soy bueno en mi peso, un buen rank, o
// campeón con defensas, que me emparejen en la otra división con buenos; si
// defiendo varias veces y subo, que sea con el campeón para doble campeón;
// que pueda estar numerado en más de un ranking". Y: "si bajo, que cueste más
// dar el peso; no es tan fácil como bajar cuando quieras; por edad a veces no
// se puede".
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

const _fw = 'Featherweight (145 lbs)';
const _lw = 'Lightweight (155 lbs)';

Manager _en(String peso, {int rank = 99, int edad = 28}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: edad, weightClass: peso,
    striking: 85, grappling: 85, submissions: 84, takedownDefense: 85, power: 85, cardio: 85, chin: 85,
    discipline: 80, injuryProneness: 85, fightIq: 85, charisma: 70,
  )
    ..wins = 20
    ..losses = 2;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 5;
  m.getLeagueRanking(m.currentLeague!);
  yo.rank = rank;
  return m;
}

/// El jugador, campeón de la UFA en [peso] con [defensas] defensas.
Manager _campeon(String peso, int defensas) {
  final m = _en(peso);
  final ufa = m.currentLeague!;
  for (final f in m.mundo.where((f) => f.weightClass == peso && f.leagueTag == 'UFA' && f.rank == 0)) {
    f.rank = 1;
  }
  m.currentFighter.rank = 0;
  m.leagueChampions['UFA_$peso'] = LeagueChampion('UFA', peso, 'Yo', monthWon: 1, yearWon: 2025)
    ..defenses = defensas;
  m.getLeagueRanking(ufa);
  return m;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('el campeón con defensas que sube va a por el campeón de arriba y conserva su cinturón', () {
    final m = _campeon(_fw, 2);
    m.cambiarDeCategoria(1);
    expect(m.currentFighter.weightClass, _lw);
    expect(m.currentFighter.rank, 1);
    expect(m.rangosEnOtrosPesos[_fw], 0, reason: 'sigue siendo el campeón del pluma');
    expect(m.leagueChampions['UFA_$_fw']?.fighterName, 'Yo');
    expect(m.otrosRankings(), ['Campeón del peso pluma']);
    expect(m.vaPorElDobleCinturon, isTrue);
    // La primera oferta es el campeón del ligero.
    for (int g = 0; g < 400 && m.currentOffer == null; g++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    // El campeón de cuando llega la oferta: mientras se espera, los NPC
    // pelean por el título y a veces cambia (Topuria y Gaethje).
    final campeonArriba = m.mundo.firstWhere((f) => f.weightClass == _lw && f.leagueTag == 'UFA' && f.rank == 0).name;
    expect(m.currentOffer?.opponent.name, campeonArriba);
    expect(m.esPeleaPorTitulo(m.currentOffer!.opponent), isTrue);
  });

  test('sin defensas, el campeón que sube deja el cinturón y entra en el #3', () {
    final m = _campeon(_fw, 0);
    m.cambiarDeCategoria(1);
    expect(m.currentFighter.rank, 3);
    expect(m.rangosEnOtrosPesos, isEmpty);
    expect(m.leagueChampions['UFA_$_fw']?.fighterName, isNot('Yo'));
  });

  test('un top 5 entra en el #8 contra gente con ranking, y conserva su puesto de antes', () {
    final m = _en(_fw, rank: 4);
    m.cambiarDeCategoria(1);
    expect(m.currentFighter.rank, 8);
    expect(m.rangosEnOtrosPesos[_fw], 4);
    for (int g = 0; g < 400 && m.currentOffer == null; g++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    final rival = m.currentOffer!.opponent;
    expect(rival.rank, inInclusiveRange(1, 15), reason: 'un rival con ranking, no un desconocido');
  });

  test('no se cambia de categoría más de una vez al año, salvo para volver a donde tienes puesto', () {
    final m = _en(_fw, rank: 4);
    m.cambiarDeCategoria(1);
    final String otra = m.cambiarDeCategoria(1);
    expect(m.currentFighter.weightClass, _lw);
    expect(otra, contains('menos de un año'));
    // Volver al pluma, donde conserva el #4, sí.
    m.cambiarDeCategoria(-1);
    expect(m.currentFighter.weightClass, _fw);
    expect(m.currentFighter.rank, 4);
  });

  test('a los 35 no se baja con un corte duro', () {
    final m = _en(_lw, edad: 36);
    // Un ligero de 79 kg: al pluma (65,8) es un corte duro. Con el peso al azar,
    // a veces salía uno ligero, el corte era normal y sí podía bajar.
    m.currentFighter.currentWeightKg = 79;
    final String r = m.cambiarDeCategoria(-1);
    expect(m.currentFighter.weightClass, _lw);
    expect(r, contains('36 años'));
  });

  test('los primeros cortes tras bajar cuestan más, y la deshidratación resta potencia', () {
    final m = _en(_lw, edad: 32);
    // Disciplina neutra: con 80, un corte corto (el peso de partida es al
    // azar) llega al 100% ya en el primero, y el tope se come la diferencia.
    m.currentFighter.discipline = 60;
    m.cambiarDeCategoria(-1);
    final rival = m.mundo.firstWhere((f) => f.weightClass == _fw && f.leagueTag == 'UFA');
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 5000);
    final primero = m.planDeCorte(0);
    m.pesajesTrasBajar = 2;
    final hecho = m.planDeCorte(0);
    expect(primero.prob, lessThan(hecho.prob), reason: '${primero.prob} frente a ${hecho.prob}');
    expect(hecho.prob - primero.prob, greaterThanOrEqualTo(10));
    if (primero.pct > 8) expect(primero.potencia, greaterThan(0));
  });

  test('el cinturón que no se defiende en un año queda vacante', () {
    final m = _campeon(_fw, 3);
    m.cambiarDeCategoria(1);
    m.caducaRangoEnOtroPeso[_fw] = m.year * 12 + m.month;
    for (int g = 0; g < 20; g++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    expect(m.rangosEnOtrosPesos.containsKey(_fw), isFalse);
    expect(m.leagueChampions['UFA_$_fw']?.fighterName, isNot('Yo'));
  });

  test('el puesto en otra categoría sobrevive a guardar y cargar', () async {
    final m = _campeon(_fw, 2);
    m.cambiarDeCategoria(1);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.rangosEnOtrosPesos[_fw], 0);
    expect(c.vaPorElDobleCinturon, isTrue);
    expect(c.ultimoCambioDeCategoria, m.ultimoCambioDeCategoria);
  });
}
