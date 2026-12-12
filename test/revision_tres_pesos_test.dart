// Revisión del ligero, el pluma y el wélter (noviembre de 2026). El jugador:
// "repasa estos tres, que esté todo correcto y no falten, sobre todo,
// españoles". Lo medido, en DATABASE_AUDIT.md.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';

void main() {
  final base = generateDatabase();
  Fighter uno(String n) => base.firstWhere((f) => f.name == n);

  test('los españoles de Cage Warriors que tapaba un récord inventado ya están', () {
    // La base tenía con su nombre un 9-4 de KSW y un 9-3 de la PFL.
    expect(uno('Paddy Rutledge').leagueTag, 'CW');
    expect(uno('Paddy Rutledge').weightClass, 'Bantamweight (135 lbs)');
    expect(uno('Paddy Rutledge').wins, 4);
    expect(uno('Mattia Giordano').leagueTag, 'CW');
    expect(uno('Mattia Giordano').wins, 6);
  });

  test('los de las veladas recientes del circuito están', () {
    for (final n in ['Mohammad Hany Musleh', 'Simone Patrizi', 'Armands Gruznovs', 'Tommy Brunning']) {
      expect(uno(n).leagueTag, 'CW', reason: '$n peleó en el Spanish Showcase de Cage Warriors');
    }
    expect(uno('Cesar Arzamendia').leagueTag, 'WOW');
    expect(uno('Willmar Quirama').draws, 1, reason: 'empató en WOW 33');
    expect(uno('Abner Lloveras').weightClass, 'Lightweight (155 lbs)');
  });

  test('los retirados hace años no están', () {
    for (final n in ['Hayato Sakurai', 'Kazuo Misaki', 'Magomedrasul Khasbulaev', 'Chas Skelly', 'Shinya Murofushi']) {
      expect(base.where((f) => f.name == n), isEmpty, reason: n);
    }
  });
}
