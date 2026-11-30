// El informe del rival: lo que un equipo de verdad prepara antes de una pelea.
// No son sus números (esos se ven en la ficha y en el plan de pelea), sino lo
// que cuenta su carrera: cómo gana, cómo pierde, cómo llega, cuánto aguanta
// en los asaltos largos y qué pasa cuando su estilo se cruza con el tuyo.
//
// Sale de su récord (victorias por KO, por sumisión y a los puntos), de su
// historial de peleas guardado y de su estilo.
//
// Sin interfaz (test/tanda6_test.dart).
import 'fighter.dart';
import 'firma.dart';

/// Un dato del informe que merece titular, con su tono.
class DatoDelInforme {
  final String texto;

  /// 1 le favorece a él (peligro para ti), -1 te favorece a ti, 0 neutro.
  final int tono;

  const DatoDelInforme(this.texto, this.tono);
}

class InformeDelRival {
  /// Cómo gana, en peleas: KO, sumisión y decisión.
  final int ganaKo, ganaSub, ganaDec;

  /// Cómo ha perdido en las peleas que se le conocen.
  final int pierdeKo, pierdeSub, pierdeDec;

  /// Sus últimas peleas, de la más reciente a la más antigua: 'W', 'L', 'D'.
  final List<String> forma;

  /// Peleas que se le conocen con detalle (para decir "en sus últimas N").
  final int conocidas;

  /// Las que llegaron al tercer asalto o más y cómo le fueron.
  final int tardeGanadas, tardePerdidas;

  final String estilo;
  final String choque;
  final List<DatoDelInforme> datos;

  const InformeDelRival({
    required this.ganaKo,
    required this.ganaSub,
    required this.ganaDec,
    required this.pierdeKo,
    required this.pierdeSub,
    required this.pierdeDec,
    required this.forma,
    required this.conocidas,
    required this.tardeGanadas,
    required this.tardePerdidas,
    required this.estilo,
    required this.choque,
    required this.datos,
  });

  int get victorias => ganaKo + ganaSub + ganaDec;

  /// El porcentaje de sus victorias que terminó antes del límite.
  int get pctFinalizador => victorias == 0 ? 0 : ((ganaKo + ganaSub) * 100 / victorias).round();
}

bool _esSub(String metodo) => metodo.toUpperCase().contains('SUB');

/// El informe de [rival] visto por [yo].
InformeDelRival informeDe(Fighter rival, Fighter yo) {
  final int ko = rival.kos.clamp(0, rival.wins);
  final int sub = rival.subs.clamp(0, rival.wins - ko);
  final int dec = rival.wins - ko - sub;

  int pKo = 0, pSub = 0, pDec = 0, tardeG = 0, tardeP = 0;
  final List<String> forma = [];
  final List<FightRecord> peleas = [for (final r in rival.history) if (r.result != 'NC') r];
  for (final r in peleas) {
    if (forma.length < 5) forma.add(r.result);
    if (r.round >= 3) {
      if (r.result == 'W') tardeG++;
      if (r.result == 'L') tardeP++;
    }
    if (r.result != 'L') continue;
    if (isKoMethod(r.method)) {
      pKo++;
    } else if (_esSub(r.method)) {
      pSub++;
    } else {
      pDec++;
    }
  }

  final List<DatoDelInforme> datos = [];
  final int pct = rival.wins == 0 ? 0 : ((ko + sub) * 100 / rival.wins).round();
  if (rival.wins >= 4 && pct >= 70) {
    datos.add(DatoDelInforme('Finalizador: el $pct% de sus victorias, antes del límite.', 1));
  } else if (rival.wins >= 6 && pct <= 30) {
    datos.add(const DatoDelInforme('Gana a los puntos: rara vez termina una pelea.', -1));
  }
  final ArmaDeFinal? firma = firmaDe(rival);
  if (firma != null) {
    datos.add(DatoDelInforme('Su arma: ${firma.conArticulo}. Es con lo que acaba las peleas.', 1));
  }
  if (ko >= sub * 2 && ko >= 3) datos.add(DatoDelInforme('Pega para dormir: $ko KO en su carrera.', 1));
  if (sub >= ko && sub >= 3) datos.add(DatoDelInforme('Peligro en el suelo: $sub sumisiones.', 1));
  if (peleas.length >= 6 && pKo == 0) {
    datos.add(DatoDelInforme('En sus últimas ${peleas.length} peleas nadie le ha noqueado.', 1));
  } else if (pKo >= 2) {
    datos.add(DatoDelInforme('Le han noqueado $pKo veces en sus últimas ${peleas.length}.', -1));
  }
  if (pSub >= 2) datos.add(DatoDelInforme('Le han sometido $pSub veces: sufre abajo.', -1));
  if (tardeP >= 2 && tardeP > tardeG) {
    datos.add(const DatoDelInforme('Se apaga en los asaltos largos: pierde más de lo que gana a partir del tercero.', -1));
  } else if (tardeG >= 3 && tardeG > tardeP * 2) {
    datos.add(const DatoDelInforme('Crece en los asaltos largos.', 1));
  }
  final int racha = forma.takeWhile((x) => x == 'W').length;
  final int rachaMala = forma.takeWhile((x) => x == 'L').length;
  // Sin historial guardado, la racha sale de su ficha.
  final int rachaReal = forma.isEmpty ? rival.winStreak : racha;
  if (rachaReal >= 3) datos.add(DatoDelInforme('Viene lanzado: $rachaReal victorias seguidas.', 1));
  if (rachaMala >= 2) datos.add(DatoDelInforme('Llega tocado: $rachaMala derrotas seguidas.', -1));
  if (rival.age >= 35) datos.add(DatoDelInforme('Tiene ${rival.age} años: los asaltos largos le pesan más.', -1));
  if (rival.proFights <= 3) datos.add(const DatoDelInforme('Apenas tiene peleas: nadie sabe bien qué trae.', 0));

  return InformeDelRival(
    ganaKo: ko,
    ganaSub: sub,
    ganaDec: dec,
    pierdeKo: pKo,
    pierdeSub: pSub,
    pierdeDec: pDec,
    forma: forma,
    conocidas: peleas.length,
    tardeGanadas: tardeG,
    tardePerdidas: tardeP,
    estilo: nombreDelEstilo(rival.fightingStyle),
    choque: choqueDeEstilos(yo, rival),
    datos: datos,
  );
}

String nombreDelEstilo(FightingStyle s) => switch (s) {
      FightingStyle.allAround => 'Completo',
      FightingStyle.striker => 'Pegador',
      FightingStyle.kickboxer => 'Kickboxer',
      FightingStyle.wrestler => 'Luchador',
      FightingStyle.grappler => 'Grappler',
      FightingStyle.bjj => 'Jiu-jitsu',
    };

/// Qué pasa cuando tu estilo se cruza con el suyo: lo que diría un analista.
String choqueDeEstilos(Fighter yo, Fighter rival) {
  final int tuPie = yo.striking, suPie = rival.striking;
  final int tuSuelo = (yo.grappling + yo.submissions) ~/ 2;
  final int suSuelo = (rival.grappling + rival.submissions) ~/ 2;
  final bool eresMejorDePie = tuPie - suPie >= 5;
  final bool esMejorDePie = suPie - tuPie >= 5;
  final bool eresMejorAbajo = tuSuelo - suSuelo >= 5;
  final bool esMejorAbajo = suSuelo - tuSuelo >= 5;
  if (eresMejorDePie && esMejorAbajo) {
    return rival.takedownDefense >= yo.grappling && yo.takedownDefense >= rival.grappling
        ? 'El clásico: tú de pie, él en el suelo. Gana quien lleve la pelea a su terreno, y vuestras defensas '
            'de derribo están igualadas.'
        : yo.takedownDefense >= rival.grappling
            ? 'Tú de pie, él en el suelo, y tu defensa del derribo aguanta su lucha: la pelea es tuya si no te '
                'dejas llevar a la reja.'
            : 'Tú de pie, él en el suelo, pero su lucha supera tu defensa del derribo: va a llegar abajo.';
  }
  if (esMejorDePie && eresMejorAbajo) {
    return rival.takedownDefense >= yo.grappling
        ? 'Él de pie y tú abajo, pero su defensa del derribo es buena: te va a costar llevarle al suelo.'
        : 'Él de pie y tú abajo, y tu lucha supera su defensa del derribo: el suelo es tu camino.';
  }
  if (eresMejorDePie && eresMejorAbajo) return 'Eres mejor en todas partes: el riesgo es una mano perdida.';
  if (esMejorDePie && esMejorAbajo) return 'Es mejor que tú en todas partes: toca una noche perfecta o un golpe de suerte.';
  if (esMejorDePie) return 'De pie te supera; en el suelo estáis parejos. No le regales la distancia.';
  if (eresMejorDePie) return 'De pie le superas; en el suelo estáis parejos. Mantén la pelea donde mandas.';
  if (esMejorAbajo) return 'En el suelo te supera; de pie estáis parejos. Que la pelea no baje.';
  if (eresMejorAbajo) return 'En el suelo le superas; de pie estáis parejos. Tu camino pasa por el derribo.';
  return 'Estilos parecidos y niveles parecidos: decidirán el cardio y los detalles.';
}
