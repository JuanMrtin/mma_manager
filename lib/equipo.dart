// El equipo: los peleadores del mundo que entrenan en tu gimnasio.
//
// En MMA nadie entrena solo. Un gimnasio es su gente: con quién haces
// sparring, a quién ves ganar un cinturón y con quién no quieres pelear nunca.
//
//  · Sparring. Tus compañeros son sparrings gratis, del nivel de su carrera:
//    en un gimnasio de élite hay gente muy buena; en el del barrio, no.
//  · Sus peleas. Lo que hacen en el mundo te llega, y un cinturón en el
//    gimnasio se celebra.
//  · El matchmaking. Si la promotora te ofrece a un compañero, rechazarlo no
//    se castiga: lo entiende todo el mundo. Aceptarlo rompe el equipo.
//
// Aquí solo están las reglas para formar el equipo y convertir a un compañero
// en sparring (test/equipo_test.dart). El `Manager` guarda los nombres.
import 'dart:math';

import 'fighter.dart';
import 'gym.dart';

/// Regiones de liga que nutren a un gimnasio de cada región.
const Map<String, Set<String>> kCanteraDe = {
  'España': {'España'},
  'Asia': {'Japón', 'China', 'Corea del Sur', 'Singapur/Asia', 'Asia Central'},
  'Latam': {'Brasil', 'Latam/EE.UU.'},
  'EE.UU.': {'EE.UU.'},
  'Canadá': {'EE.UU.'},
  'Montañas': {'Asia Central', 'Rusia'},
};

/// Cuántos compañeros tiene un gimnasio de [tier].
int tamanoDelEquipo(GymTier tier) => switch (tier) {
      GymTier.basico => 3,
      GymTier.medio => 4,
      GymTier.elite => 5,
      GymTier.legendary => 5,
    };

/// El nivel de los que entrenan en un gimnasio de [tier]: (mínimo, máximo).
(double, double) nivelDelEquipo(GymTier tier) => switch (tier) {
      GymTier.basico => (45, 64),
      GymTier.medio => (55, 72),
      GymTier.elite => (64, 82),
      GymTier.legendary => (70, 99),
    };

/// El techo de sparring que da un gimnasio: en el del barrio no hay nadie de
/// nivel mundial, aunque sea gratis.
int techoDeSparring(GymTier tier) => switch (tier) {
      GymTier.basico => 2,
      GymTier.medio => 3,
      GymTier.elite => 4,
      GymTier.legendary => 5,
    };

/// El nivel de tu propio gimnasio, en el idioma de los de fuera.
GymTier tierDeTuGimnasio(int nivel) => nivel >= 5
    ? GymTier.legendary
    : (nivel >= 4 ? GymTier.elite : (nivel >= 2 ? GymTier.medio : GymTier.basico));

/// Elige [n] compañeros entre [candidatos], siempre los mismos para el mismo
/// gimnasio ([semilla] sale de su nombre). Prefiere a los de tu peso y los de
/// al lado: son con los que de verdad se hace sparring.
List<Fighter> elegirCompaneros(List<Fighter> candidatos, int n, int semilla, Set<String> pesosCercanos) {
  final rng = Random(semilla);
  final List<Fighter> cerca = [for (final f in candidatos) if (pesosCercanos.contains(f.weightClass)) f]..shuffle(rng);
  final List<Fighter> resto = [for (final f in candidatos) if (!pesosCercanos.contains(f.weightClass)) f]..shuffle(rng);
  return [...cerca, ...resto].take(n).toList();
}

/// Un número estable a partir de un nombre, para que el mismo gimnasio tenga
/// siempre la misma gente.
int semillaDe(String texto) => texto.codeUnits.fold(17, (a, c) => (a * 31 + c) & 0x7fffffff);

/// Un compañero como sparring: gratis, de su nivel (sin pasar del techo del
/// gimnasio) y fuerte en lo suyo.
SparringPartner sparringDe(Fighter f, double nivel, int techo, String liga) {
  final int calidad = (nivel < 55 ? 1 : nivel < 63 ? 2 : nivel < 70 ? 3 : nivel < 78 ? 4 : 5).clamp(1, techo);
  final int golpeo = f.striking + f.power;
  final int suelo = f.grappling + f.takedownDefense;
  final int sumision = f.submissions * 2;
  final (String especialidad, List<String> habilidades) = golpeo >= suelo + 10 && golpeo >= sumision + 10
      ? ('Striking', [kJab, kCruzado, kGancho, kPatadas, kMovimiento])
      : (suelo >= sumision
          ? ('Lucha', [kDerribo, kClinch, kControlSuelo, kSprawl])
          : ('Sumisiones', [kEstrang, kLlaves, kGuardWork, kDefSub]));
  return SparringPartner(
    name: f.name,
    specialty: especialidad,
    description: 'Tu compañero de equipo. ${f.wins}-${f.losses}-${f.draws}'
        '${liga.isEmpty ? '' : ' en $liga'}${f.rank == 0 ? ', campeón' : (f.rank >= 1 && f.rank <= 15 ? ', #${f.rank}' : '')}.',
    cost: 0,
    qualityLevel: calidad,
    boostedSubSkills: habilidades,
  );
}
