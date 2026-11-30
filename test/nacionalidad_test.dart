// Nacionalidad (lib/nacionalidad.dart): estable, creíble y con efecto.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/nacionalidad.dart';
import 'package:mma_manager/sede.dart';

void main() {
  test('una liga regional es de su país, salvo que el nombre diga otra cosa', () {
    expect(paisInferido('Kenta Sato', region: 'Japón', deGira: false), 'Japón');
    expect(paisInferido('Zzyx Qwerty', region: 'Japón', deGira: false), 'Japón');
    final String culturaJp = culturaDelNombre('Pablo Ruiz') ?? '';
    expect(culturaJp, 'es');
    expect(paisInferido('Pablo Ruiz', region: 'Japón', deGira: false), isNot('Japón'),
        reason: 'un hispano en una liga japonesa no es japonés');
  });

  test('es estable: el mismo nombre, el mismo país', () {
    for (final n in ['Zzyx Qwerty', 'Pablo Ruiz', 'Daniel Smith']) {
      expect(paisInferido(n, region: 'EE.UU.', deGira: true), paisInferido(n, region: 'EE.UU.', deGira: true));
    }
  });

  test('todo el mundo tiene país, y en la UFA hay de muchos sitios', () {
    final m = Manager(
        name: 'P',
        currentFighter: Fighter(
          name: 'Yo', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
          striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70,
          chin: 70, discipline: 70, injuryProneness: 70, fightIq: 70, charisma: 60,
        ))
      ..initGlobalFighters(generateDatabase());
    final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final paises = {for (final f in m.getLeagueRanking(ufa)) m.paisDe(f)};
    expect(paises.length, greaterThan(4));
    expect(m.paisDe(m.currentFighter), 'España');
    expect(codigoDePais('España'), 'ESP');
    // El público: en el país del rival, es suyo.
    final rival = m.getLeagueRanking(ufa).first;
    final String suyo = m.paisDe(rival);
    m.currentLeague = ufa;
    m.isProfessional = true;
    m.scheduledFight = ScheduledFight(rival, m.week + 5, m.month, m.year, 1000, sede: Sede('X', suyo, 0));
    expect(m.localiaDeLaPelea, suyo == 'España' ? 0 : -1);
  });
}
