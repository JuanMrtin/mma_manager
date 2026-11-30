// El golpe de firma: con qué se acaban las peleas de cada uno.
//
// Los grandes finalizadores tienen un arma que todo el mundo conoce: la
// guillotina de uno, la derecha de otro, la patada a la cabeza del de más
// allá. Aquí el motor apunta con qué arma acaba cada pelea (lib/fight_engine.dart,
// `armaDelFinal`) y, cuando alguien acaba tres con la misma, la prensa le pone
// nombre y esa arma pasa a ser la suya: sale más a menudo, rinde un poco más
// y el rival la tiene en el informe.
//
// Los peleadores del mundo no guardan sus finales arma a arma: la suya se
// deduce de su récord (muchos KO o muchas sumisiones) y es siempre la misma
// para el mismo peleador. El jugador y su pupilo sí las guardan, y la firma
// se la ganan peleando.
import 'fighter.dart';

enum ArmaDeFinal {
  cruzado,
  gancho,
  uppercut,
  patadaAlta,
  rodilla,
  codo,
  higado,
  patadaBaja,
  gnp,
  mataleon,
  triangulo,
  armbar,
  guillotina,
  kimura,
}

extension ArmaDeFinalTexto on ArmaDeFinal {
  /// Cómo se llama, para la ficha: "Guillotina".
  String get nombre => switch (this) {
        ArmaDeFinal.cruzado => 'Cruzado de derecha',
        ArmaDeFinal.gancho => 'Gancho de izquierda',
        ArmaDeFinal.uppercut => 'Uppercut',
        ArmaDeFinal.patadaAlta => 'Patada a la cabeza',
        ArmaDeFinal.rodilla => 'Rodillazo',
        ArmaDeFinal.codo => 'Codo',
        ArmaDeFinal.higado => 'Golpe al hígado',
        ArmaDeFinal.patadaBaja => 'Patada baja',
        ArmaDeFinal.gnp => 'Ground and pound',
        ArmaDeFinal.mataleon => 'Mataleón',
        ArmaDeFinal.triangulo => 'Triángulo de brazo',
        ArmaDeFinal.armbar => 'Llave de brazo',
        ArmaDeFinal.guillotina => 'Guillotina',
        ArmaDeFinal.kimura => 'Kimura',
      };

  /// Con su artículo, para meterla en una frase: "la guillotina".
  String get conArticulo => switch (this) {
        ArmaDeFinal.cruzado => 'el cruzado de derecha',
        ArmaDeFinal.gancho => 'el gancho de izquierda',
        ArmaDeFinal.uppercut => 'el uppercut',
        ArmaDeFinal.patadaAlta => 'la patada a la cabeza',
        ArmaDeFinal.rodilla => 'el rodillazo',
        ArmaDeFinal.codo => 'el codo',
        ArmaDeFinal.higado => 'el golpe al hígado',
        ArmaDeFinal.patadaBaja => 'la patada baja',
        ArmaDeFinal.gnp => 'el ground and pound',
        ArmaDeFinal.mataleon => 'el mataleón',
        ArmaDeFinal.triangulo => 'el triángulo de brazo',
        ArmaDeFinal.armbar => 'la llave de brazo',
        ArmaDeFinal.guillotina => 'la guillotina',
        ArmaDeFinal.kimura => 'la kimura',
      };

  bool get esSumision => index >= ArmaDeFinal.mataleon.index;

  /// De pie, a la cabeza: las que deciden un KO limpio.
  bool get esDePie => index <= ArmaDeFinal.codo.index;
}

ArmaDeFinal? armaPorNombre(String? n) {
  if (n == null) return null;
  for (final a in ArmaDeFinal.values) {
    if (a.name == n) return a;
  }
  return null;
}

/// Finales con la misma arma que hacen falta para que la prensa le ponga
/// nombre.
const int finalesParaFirma = 3;

/// El arma de una frase de KO, leída de su versión en español. Las frases de
/// la narración van en paralelo en los tres idiomas, así que la misma
/// posición es la misma frase.
ArmaDeFinal armaDeLaFrase(String es) {
  final String t = es.toUpperCase();
  if (t.contains('HÍGADO') || t.contains('HIGADO') || t.contains('CUERPO')) return ArmaDeFinal.higado;
  if (t.contains('PATADA') || t.contains('KICK')) return ArmaDeFinal.patadaAlta;
  if (t.contains('RODILL')) return ArmaDeFinal.rodilla;
  if (t.contains('CODO')) return ArmaDeFinal.codo;
  if (t.contains('UPPERCUT')) return ArmaDeFinal.uppercut;
  if (t.contains('GANCHO') || t.contains('HOOK')) return ArmaDeFinal.gancho;
  return ArmaDeFinal.cruzado;
}

/// El arma de una sumisión, por el nombre que le da el motor.
ArmaDeFinal armaDeLaSumision(String tipo) {
  final String t = tipo.toLowerCase();
  if (t.contains('mata')) return ArmaDeFinal.mataleon;
  if (t.contains('triangulo') || t.contains('triángulo')) return ArmaDeFinal.triangulo;
  if (t.contains('armbar')) return ArmaDeFinal.armbar;
  if (t.contains('guillotina')) return ArmaDeFinal.guillotina;
  return ArmaDeFinal.kimura;
}

/// El arma por la que se le conoce, o null si no tiene.
ArmaDeFinal? firmaDe(Fighter f) {
  final ArmaDeFinal? propia = armaPorNombre(f.golpeDeFirma);
  if (propia != null) return propia;
  if (f.firmaSeguida) return null;
  return firmaDeducida(f);
}

/// La de un peleador del mundo, por su récord: siempre la misma para el
/// mismo peleador.
ArmaDeFinal? firmaDeducida(Fighter f) {
  if (f.wins < 8) return null;
  final int semilla = f.name.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0x7fffffff);
  if (f.kos >= 6 && f.kos >= f.wins * 0.45) {
    final List<ArmaDeFinal> deEstilo = switch (f.fightingStyle) {
      FightingStyle.kickboxer => const [
          ArmaDeFinal.patadaAlta, ArmaDeFinal.rodilla, ArmaDeFinal.patadaAlta, ArmaDeFinal.cruzado, ArmaDeFinal.codo,
        ],
      FightingStyle.striker => const [
          ArmaDeFinal.cruzado, ArmaDeFinal.gancho, ArmaDeFinal.cruzado, ArmaDeFinal.uppercut, ArmaDeFinal.gancho,
        ],
      FightingStyle.wrestler || FightingStyle.grappler => const [
          ArmaDeFinal.gnp, ArmaDeFinal.gnp, ArmaDeFinal.cruzado, ArmaDeFinal.codo,
        ],
      _ => const [
          ArmaDeFinal.cruzado, ArmaDeFinal.gancho, ArmaDeFinal.patadaAlta, ArmaDeFinal.rodilla, ArmaDeFinal.uppercut,
        ],
    };
    return deEstilo[semilla % deEstilo.length];
  }
  if (f.subs >= 5 && f.subs >= f.wins * 0.35) {
    const subs = [
      ArmaDeFinal.mataleon, ArmaDeFinal.guillotina, ArmaDeFinal.armbar, ArmaDeFinal.triangulo,
      ArmaDeFinal.mataleon, ArmaDeFinal.kimura,
    ];
    return subs[semilla % subs.length];
  }
  return null;
}

/// Apunta un final con [arma] a [f] y devuelve el arma si con este se la
/// gana como firma. [umbral] baja a dos si su entrenador ya la tenía.
ArmaDeFinal? apuntarFinalCon(Fighter f, ArmaDeFinal arma, {int umbral = finalesParaFirma}) {
  if (!f.firmaSeguida) {
    // La primera vez que se sigue: un veterano que llega con su arma de
    // antes (elegido al crear la carrera, o un pupilo) la conserva.
    f.golpeDeFirma ??= firmaDeducida(f)?.name;
    f.firmaSeguida = true;
  }
  f.finalesPorArma[arma.name] = (f.finalesPorArma[arma.name] ?? 0) + 1;
  if (f.golpeDeFirma != null) return null;
  if ((f.finalesPorArma[arma.name] ?? 0) < umbral) return null;
  f.golpeDeFirma = arma.name;
  return arma;
}

/// La que lleva más cerca de ser su firma, y cuántos finales lleva con ella.
(ArmaDeFinal, int)? armaFavorita(Fighter f) {
  ArmaDeFinal? mejor;
  int n = 0;
  f.finalesPorArma.forEach((k, v) {
    final ArmaDeFinal? a = armaPorNombre(k);
    if (a != null && v > n) {
      mejor = a;
      n = v;
    }
  });
  return mejor == null ? null : (mejor!, n);
}

/// Cuántos finales lleva [f] con su firma.
int finalesConLaFirma(Fighter f) {
  final ArmaDeFinal? a = firmaDe(f);
  if (a == null) return 0;
  return f.finalesPorArma[a.name] ?? (a.esSumision ? f.subs : f.kos);
}
