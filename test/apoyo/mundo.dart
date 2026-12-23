// El mundo recortado a los pesos que mira una prueba. Mover los ocho pesos cada
// mes es casi todo lo que tarda una prueba larga, y lo que pasa en uno no
// depende de los otros siete. Las que miran el mundo entero (carrera_completa,
// economia, world_sim, cinturones...) siguen usando generateDatabase.
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';

const String kLigero = 'Lightweight (155 lbs)';

List<Fighter> mundoDe([Set<String> pesos = const {kLigero}]) =>
    generateDatabase().where((f) => pesos.contains(f.weightClass)).toList();
