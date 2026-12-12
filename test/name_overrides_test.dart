// El editor de nombres es lo que permite publicar el juego con nombres
// propios y que cada jugador ponga los que quiera EN SU MÓVIL. Es el modelo
// de World of Mixed Martial Arts: el APK va limpio, los datos reales los pone
// quien juega.
//
// Lo crítico es que los renombrados vivan FUERA de la partida: tienen que
// sobrevivir a empezar una carrera nueva y a borrar el guardado.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/name_overrides.dart';
import 'package:mma_manager/save_game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await NameOverrides.borrarTodo();
  });

  test('sin renombrados, todo se queda como está', () async {
    await NameOverrides.cargar();
    expect(NameOverrides.hayAlguno, isFalse);
    expect(NameOverrides.de('Ultimate Fighting Association'),
        'Ultimate Fighting Association');
  });

  test('renombrar una promotora cambia su nombre visible', () async {
    final liga = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final original = NameOverrides.originalDeLiga(liga);

    await NameOverrides.poner(original, 'UFC');
    NameOverrides.aplicarALigas();

    expect(liga.name, 'UFC');

    // Y se puede deshacer.
    await NameOverrides.quitar(original);
    NameOverrides.aplicarALigas();
    expect(liga.name, original);
  });

  test('renombrar un peleador se aplica a la base', () async {
    final base = generateDatabase();
    // La clave del editor es el nombre del juego, no el que pone un paquete.
    final uno = base.first.nombreOriginal ?? base.first.name;

    await NameOverrides.poner(uno, 'Nombre Elegido');
    final base2 = generateDatabase();

    expect(base2.first.name, 'Nombre Elegido');
    expect(base2.where((f) => f.name == 'Nombre Elegido').length, 1,
        reason: 'solo debe renombrarse el peleador elegido');
  });

  test('un nombre vacío o igual al original borra la excepción', () async {
    await NameOverrides.poner('Rizen FF', 'RIZIN');
    expect(NameOverrides.cuantos, 1);

    await NameOverrides.poner('Rizen FF', '   ');
    expect(NameOverrides.cuantos, 0, reason: 'vacío = volver al original');

    await NameOverrides.poner('Rizen FF', 'Rizen FF');
    expect(NameOverrides.cuantos, 0, reason: 'igual al original = sin cambio');
  });

  test('los renombrados sobreviven a borrar la partida', () async {
    await NameOverrides.poner('Cage Warlords', 'Cage Warriors');

    // Se borra el guardado, como al empezar una carrera nueva.
    await SaveGame.delete();

    await NameOverrides.cargar();
    expect(NameOverrides.de('Cage Warlords'), 'Cage Warriors',
        reason: 'el editor vive fuera de la partida: si se borrase con ella, '
            'habría que reescribir 2.401 nombres en cada carrera nueva');
  });

  test('los renombrados se recargan tras reiniciar la app', () async {
    await NameOverrides.poner('Shoto Pro', 'Shooto');
    await NameOverrides.poner('DEPTH FC', 'DEEP');

    // Simula el arranque: se vacía la memoria y se vuelve a cargar del disco.
    await NameOverrides.cargar();

    expect(NameOverrides.cuantos, 2);
    expect(NameOverrides.de('Shoto Pro'), 'Shooto');
    expect(NameOverrides.de('DEPTH FC'), 'DEEP');
  });

  test('restaurar todo deja el juego como venía de fábrica', () async {
    final liga = availableLeagues.firstWhere((l) => l.acronym == 'KSV');
    final original = NameOverrides.originalDeLiga(liga);
    await NameOverrides.poner(original, 'KSW');
    NameOverrides.aplicarALigas();
    expect(liga.name, 'KSW');

    await NameOverrides.borrarTodo();
    NameOverrides.aplicarALigas();

    expect(liga.name, original);
    expect(NameOverrides.hayAlguno, isFalse);
  });

  test('aplicar dos veces no acumula ni rompe nada', () async {
    final liga = availableLeagues.firstWhere((l) => l.acronym == 'PFC');
    final original = NameOverrides.originalDeLiga(liga);
    await NameOverrides.poner(original, 'PFL');

    NameOverrides.aplicarALigas();
    NameOverrides.aplicarALigas();
    NameOverrides.aplicarALigas();

    expect(liga.name, 'PFL',
        reason: 'la clave del mapa es el nombre ORIGINAL; si se guardara el '
            'nombre ya renombrado, la segunda pasada perdería la referencia');

    await NameOverrides.borrarTodo();
    NameOverrides.aplicarALigas();
    expect(liga.name, original);
  });
}
