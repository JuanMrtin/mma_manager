// Los retos de la semana (lib/retos.dart): tres cada lunes, de lo que haces,
// y se cobran una vez. Propuesta elegida por el jugador en diciembre de 2026.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/retos.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f() => Fighter(
      name: 'Yo', nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _m() => Manager(name: 'P', currentFighter: _f())
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('la semana empieza el lunes', () {
    expect(semanaDe(DateTime(2026, 12, 7)), semanaDe(DateTime(2026, 12, 13)), reason: 'de lunes a domingo');
    expect(semanaDe(DateTime(2026, 12, 14)), semanaDe(DateTime(2026, 12, 7)) + 1);
  });

  test('tres retos por semana, los mismos toda la semana, otros la siguiente', () {
    final m = _m();
    final l = m.retosDeEstaSemana(hoy: DateTime(2026, 12, 7));
    expect(l.length, 3);
    expect(l.map((r) => r.clave).toSet().length, 3);
    expect(identical(m.retosDeEstaSemana(hoy: DateTime(2026, 12, 10)), l), isTrue);
    expect(identical(m.retosDeEstaSemana(hoy: DateTime(2026, 12, 14)), l), isFalse);
  });

  test('se cumple con lo que haces y se cobra una sola vez', () {
    final m = _m();
    final l = m.retosDeEstaSemana(hoy: DateTime(2026, 12, 7));
    final int i = l.indexWhere((r) => r.clave == 'victorias' || r.clave == 'finales' || r.clave == 'seguidores');
    final Reto r = l[i];
    expect(m.cobrarReto(i), isEmpty, reason: 'aún no está cumplido');
    // Se cumple: una victoria por KO y muchos seguidores.
    m.currentFighter
      ..wins += 1
      ..kos += 1
      ..socialMediaFollowers += 1000000;
    expect(m.progresoDeReto(r), r.objetivo);
    final int antes = m.money;
    expect(m.cobrarReto(i), isNotEmpty);
    expect(m.money, antes + r.premio);
    expect(m.cobrarReto(i), isEmpty, reason: 'una vez');
  });

  test('los ingresos cuentan lo que entra, no el premio de los retos', () {
    final m = _m();
    m.apuntar('Bolsas', 5000);
    m.apuntar('Retos', 9000);
    m.apuntar('Gastos', -3000);
    expect(m.marcas['ingresos'], 5000);
  });

  test('se guardan los retos de la semana y los contadores', () async {
    final m = _m();
    m.retosDeEstaSemana(hoy: DateTime(2026, 12, 7));
    m.apuntar('Bolsas', 4000);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.retos?.semana, m.retos!.semana);
    expect(c.retos!.retos.map((r) => r.clave), m.retos!.retos.map((r) => r.clave));
    expect(c.marcas['ingresos'], 4000);
  });
}
