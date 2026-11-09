// El mundo envejece.
//
// Aviso del jugador: "los peleadores a medida que pasan los años deben
// retirarse y que aparezcan nuevas promesas; no es normal Gaethje en 2040".
//
// La base de datos era una foto fija: nadie cumplía años, nadie se retiraba y
// nadie llegaba. Una carrera de veinte años terminaba peleando contra el mismo
// roster de 2026. Aquí vive todo lo que le pasa al mundo cada año, separado del
// Manager y sin depender de la UI:
//
//   1. Todos cumplen un año. Los jóvenes mejoran hacia su potencial y los
//      veteranos pierden físico.
//   2. Suman peleas a su récord.
//   3. Los mayores se retiran.
//   4. Los que han crecido suben de promotora; los que se han quedado cortos
//      bajan.
//   5. Las plazas libres las ocupan promesas nuevas, con nombres que no se
//      repiten y un techo propio: de ahí salen los campeones de 2040.
//   6. Se recalcula el top 15 de cada división.
import 'dart:math';

import 'fighter.dart';
import 'league.dart';
import 'name_pools.dart';

/// Etiquetas de la base de datos que forman cada liga. La primera es la que se
/// pone a quien llega nuevo. `RIZ`, `DPT` y `RFC` no estaban: tres peleadores de
/// la base no pertenecían a ninguna promotora.
const Map<String, List<String>> kEtiquetasPorLiga = {
  'ONI': ['ONE', 'VFC', 'FIRST'],
  'PFC': ['PFL', 'CFC'],
  'RIZ': ['RIZIN', 'RISING', 'RIZ'],
  'OKT': ['OKT', 'HEX', 'OKTAGON'],
  'M2':  ['M1', 'M2'],
  'AMK': ['AMC', 'AMK'],
  'ACL': ['ACA'],
  'KSV': ['KOC', 'KSW'],
  'CWL': ['CW'],
  'SHO': ['SHO'],
  'DPT': ['ABYSS', 'DEEP', 'DPT'],
  'RFC': ['SFC', 'ROAD', 'RFC'],
  'CBC': ['GC'],
  'AKL': ['AKO'],
  'WOW': ['WOW'],
  'DWC': ['DWCS'],
  'UFA': ['UFA'],
  'AFL': ['AFL'],
  // De momento solo tienen ligeros y plumas: los demás pesos se llenan al repasarlos.
  'SLV': ['SLV'],
  'JSK': ['JSK'],
  'BKC': ['BKC'],
  'FUR': ['FUR'],
  'HXM': ['HXM'],
  'FNT': ['FNT'],
  'LGA': ['LGA'],
  'GWR': ['GWR'],
};

String etiquetaPrincipal(String acronimo) =>
    kEtiquetasPorLiga[acronimo]?.first ?? acronimo;

/// Liga a la que pertenece una etiqueta, o null si no es de ninguna.
String? ligaDeEtiqueta(String etiqueta) {
  for (final e in kEtiquetasPorLiga.entries) {
    if (e.value.contains(etiqueta)) return e.key;
  }
  return null;
}

/// Nivel general de un peleador: la media de lo que se pone en juego al pelear.
double nivelDe(Fighter f) =>
    (f.striking + f.grappling + f.submissions + f.takedownDefense + f.power +
        f.cardio + f.chin + f.fightIq) /
    8.0;

/// Culturas de los nombres que salen en cada región.
const Map<String, List<String>> _culturasPorRegion = {
  'España': ['es', 'es', 'br', 'fr'],
  'África': ['fr', 'ar', 'pt'],
  'Latam/EE.UU.': ['es', 'br', 'en'],
  'Japón': ['jp'],
  'Corea del Sur': ['kr', 'kr', 'cn'],
  'Rep. Checa/Eslovaquia': ['sl', 'pl', 'de'],
  'Rusia': ['sl', 'ar'],
  'Reino Unido': ['en', 'en', 'fr'],
  'Polonia': ['pl', 'pl', 'sl'],
  'Singapur/Asia': ['cn', 'kr', 'jp', 'br'],
  'EE.UU.': ['en', 'en', 'br', 'es', 'ar', 'sl'],
  'Brasil': ['br', 'br', 'es'],
  'China': ['cn', 'cn', 'kr'],
  'Francia': ['fr', 'fr', 'ar'],
  'Balcanes': ['sl', 'sl', 'pl'],
  'Golfo Pérsico': ['ar', 'ar', 'sl', 'br'],
};

/// Las regiones de Europa, para que un fichaje prefiera quedarse cerca: un
/// español de WOW tira antes a Cage Warlords, Oktagen o KSV que al Golfo.
const Set<String> _europa = {
  'España', 'Reino Unido', 'Francia', 'Balcanes', 'Rep. Checa/Eslovaquia', 'Polonia',
};

bool _mismoContinente(String? a, String? b) => a != null && b != null && _europa.contains(a) && _europa.contains(b);

/// Las canteras de la UFA: de donde ficha de verdad la UFC. El jugador: "de WOW
/// también pasan a la UFC, se está igualando con Cage Warriors". Sin esto el
/// campeón de WOW (75) perdía siempre frente a la gente de 80 de la PFC o la
/// ONE, y en ocho años no subía nadie.
const Set<String> kCanterasUfa = {'WOW', 'CWL', 'LGA'};

const List<String> _apodos = [
  'The Prospect', 'El Prodigio', 'Sin Miedo', 'The Kid', 'Hielo', 'La Promesa',
  'Rayo', 'Sniper', 'The Natural', 'Lobo Joven', 'Fenómeno', 'The Hammer',
  'Cobra', 'Dinamita', 'Silent', 'El Relámpago', 'The Rising', 'Titán',
  'Nómada', 'Vendaval',
];

/// Nombre que no existe aún en [usados]. Lo añade al conjunto.
String generarNombre(String region, Random rng, Set<String> usados) {
  final culturas = _culturasPorRegion[region] ?? const ['en', 'es', 'br', 'sl'];
  for (int i = 0; i < 400; i++) {
    final c = culturas[rng.nextInt(culturas.length)];
    final nombres = kExtraFirstNames[c] ?? kExtraFirstNames['en']!;
    final apellidos = kExtraLastNames[c] ?? kExtraLastNames['en']!;
    final nombre = '${nombres[rng.nextInt(nombres.length)]} '
        '${apellidos[rng.nextInt(apellidos.length)]}';
    if (usados.add(nombre)) return nombre;
  }
  // Mil cruces agotados: prácticamente imposible, pero nunca repetir.
  int n = 2;
  while (true) {
    final nombre = 'Novato $n';
    if (usados.add(nombre)) return nombre;
    n++;
  }
}

/// Desde este prestigio, el top 10 del peso del jugador pelea semana a semana
/// (`Manager._simulateNpcRankedFights`) y no se le suman peleas al cerrar el
/// año. Por debajo pelea en el cierre de año, como todos.
const int kPrestigioPeleasSemanales = 20;

/// Por debajo de este prestigio están las ligas regionales: las únicas donde
/// debutan promesas. A Oktagen, KSV, la ACL o la UFA se llega subiendo.
const int kPrestigioLigaDeEntrada = 48;

/// Una promesa recién llegada a [liga], unos puntos por debajo de su nivel y
/// con margen para crecer. Lo que decide si acabará arriba es `potentialCap`.
/// Debuta como profesional: 0-0.
Fighter nuevaPromesa(League liga, String peso, double mediaLiga, Random rng,
    Set<String> usados) {
  final int edad = 19 + rng.nextInt(6);
  final double nivel = mediaLiga - 2 - rng.nextDouble() * 6;
  final int anosHasta27 = (27 - edad).clamp(1, 8);

  // La mayoría crece un par de puntos al año; una de cada treinta es una joya
  // que puede plantarse en la élite antes de los 25.
  // Una de cada treinta es una joya y una de cada siete tiene techo alto: si
  // todas crecían igual, nadie nacido abajo llegaba nunca a la élite.
  final bool joya = rng.nextInt(30) == 0;
  final bool techoAlto = joya || rng.nextInt(7) == 0;
  final double crecimiento =
      0.8 + rng.nextDouble() * 1.8 + (techoAlto ? 1.6 : 0) + (joya ? 1.2 : 0);
  final int techo = (nivel + anosHasta27 * crecimiento).round().clamp(50, 97);

  // Perfil: nadie sale igual en todo.
  final int sesgo = rng.nextInt(3); // 0 pegador, 1 luchador, 2 completo
  int stat(int mas) =>
      (nivel + mas - 3 + rng.nextInt(7)).round().clamp(30, 95);

  final f = Fighter(
    name: generarNombre(liga.region, rng, usados),
    nickname: rng.nextInt(3) == 0 ? '' : _apodos[rng.nextInt(_apodos.length)],
    age: edad,
    weightClass: peso,
    striking: stat(sesgo == 0 ? 4 : (sesgo == 1 ? -3 : 0)),
    grappling: stat(sesgo == 1 ? 4 : (sesgo == 0 ? -3 : 0)),
    submissions: stat(sesgo == 1 ? 2 : -2),
    takedownDefense: stat(sesgo == 1 ? 3 : 0),
    power: stat(sesgo == 0 ? 4 : 0),
    cardio: stat(1),
    chin: stat(0),
    discipline: 50 + rng.nextInt(40),
    injuryProneness: 55 + rng.nextInt(35),
    fightIq: stat(-1),
    charisma: 30 + rng.nextInt(55),
  );

  f
    ..rank = 99
    ..leagueTag = etiquetaPrincipal(liga.acronym)
    ..wins = 0
    ..losses = 0
    ..kos = 0
    ..subs = 0
    ..potentialCap = techo
    ..talent = joya ? 85 + rng.nextInt(14) : 30 + rng.nextInt(50);
  return f;
}

/// Un fichaje de una promotora que no está en el juego: llega con carrera
/// hecha y el nivel de la división. Solo para las ligas grandes que no
/// encuentran a nadie dentro; la UFA ficha siempre de dentro.
Fighter fichajeDeFuera(League liga, String peso, double nivelDivision, Random rng,
    Set<String> usados) {
  final f = nuevaPromesa(liga, peso, nivelDivision + 3, rng, usados);
  f.age = 24 + rng.nextInt(7);
  final int victorias = 8 + rng.nextInt(9);
  final int derrotas = 1 + rng.nextInt(5);
  final int kos = rng.nextInt((victorias ~/ 2) + 1);
  f
    ..wins = victorias
    ..losses = derrotas
    ..kos = kos
    ..subs = rng.nextInt(((victorias - kos) ~/ 2) + 1)
    ..potentialCap = (nivelDivision + 3 + rng.nextInt(4)).round().clamp(50, 97);
  return f;
}

/// Lo que ha pasado en el mundo este año, para contarlo.
class BalanceAnual {
  final List<Fighter> retirados = [];
  final List<Fighter> debutantes = [];
  final List<Fighter> fichados = [];

  /// Fichajes con destino, para las noticias: [fighter, liga destino].
  final Map<Fighter, League> destinos = {};
}

/// Retirado notable, para que el mundo tenga memoria.
class LeyendaRetirada {
  final String nombre;
  final String record;
  final int edad;
  final int ano;
  final String liga;
  final bool fueCampeon;

  LeyendaRetirada(this.nombre, this.record, this.edad, this.ano, this.liga,
      this.fueCampeon);

  List<Object> toRow() => [nombre, record, edad, ano, liga, fueCampeon ? 1 : 0];

  factory LeyendaRetirada.fromRow(List<dynamic> r) => LeyendaRetirada(
      r[0] as String, r[1] as String, r[2] as int, r[3] as int, r[4] as String,
      (r[5] as int) == 1);
}

/// Probabilidad de retirarse este año, entre 0 y 1.
///
/// Se calibra contra la realidad del deporte: la mayoría cuelga los guantes
/// entre los 33 y los 40, y por encima de los 42 solo quedan casos raros.
double probabilidadRetiro(Fighter f, {double mediaLiga = 0}) {
  final int e = f.age;
  double p;
  if (e < 30) {
    p = 0.004;
  } else if (e < 33) {
    p = 0.015;
  } else if (e < 35) {
    p = 0.05;
  } else if (e == 35) {
    p = 0.12;
  } else if (e == 36) {
    p = 0.19;
  } else if (e == 37) {
    p = 0.28;
  } else if (e == 38) {
    p = 0.38;
  } else if (e == 39) {
    p = 0.50;
  } else if (e == 40) {
    p = 0.62;
  } else if (e == 41) {
    p = 0.74;
  } else {
    p = 0.86;
  }
  // Quien sigue arriba aguanta algo más; quien ya no compite se va antes.
  // Aviso del jugador: "que se vayan retirando los más viejos con el paso de
  // los años". Medido antes: los de 38 o más pasaban de 151 a 228 en diez años.
  if (f.rank == 0) {
    p *= 0.6;
  } else if (f.rank <= 5) {
    p *= 0.75;
  } else if (f.rank > 15) {
    p *= 1.25;
  }
  if (mediaLiga > 0 && nivelDe(f) < mediaLiga - 6) p *= 1.4;
  // Un veterano que ya no está al nivel de su liga cuelga los guantes.
  if (e >= 34 && mediaLiga > 0 && nivelDe(f) < mediaLiga - 2) p *= 1.3;
  return p.clamp(0.0, 0.97);
}

void _ajustarStats(Fighter f, int Function(String) delta) {
  int c(int v, String s) => (v + delta(s)).clamp(30, 99);
  f.striking = c(f.striking, 'tec');
  f.grappling = c(f.grappling, 'tec');
  f.submissions = c(f.submissions, 'tec');
  f.takedownDefense = c(f.takedownDefense, 'tec');
  f.fightIq = c(f.fightIq, 'iq');
  f.power = c(f.power, 'fis');
  f.cardio = c(f.cardio, 'fis');
  f.chin = c(f.chin, 'fis');
}

/// Un año de evolución: crecer hasta los 27, mantenerse, y caer.
void evolucionar(Fighter f, Random rng) {
  final int e = f.age;
  if (e <= 26) {
    // Los de la base llevan un techo genérico; nadie se queda sin margen por
    // haber nacido antes de que existiera esta simulación.
    final double nivel = nivelDe(f);
    if (nivel >= f.potentialCap) return;
    // Cuanto más margen hasta su techo, más rápido sube: una promesa de 60
    // con techo de 88 tiene que poder llegar antes de los 27.
    final double margen = f.potentialCap - nivel;
    final int paso = margen >= 16 ? 4 : (margen >= 8 ? 2 : 1);
    _ajustarStats(f, (_) => rng.nextInt(paso + 2));
  } else if (e >= 33) {
    final int fuerza = e >= 38 ? 3 : (e >= 35 ? 2 : 1);
    _ajustarStats(f, (tipo) {
      if (tipo == 'iq') return 0; // La cabeza es lo último que se va
      if (tipo == 'fis') return -rng.nextInt(fuerza + 1);
      return -rng.nextInt(fuerza);
    });
  }
}

/// Peleas que recuerda cada peleador del mundo: las últimas, para su ficha.
/// Pocas a propósito: el mundo entero va en la partida guardada.
const int kHistorialNpc = 5;

/// Anota una pelea en el historial de un peleador del mundo, en su sitio por
/// fecha: la más reciente primero. Las del cierre de año llegan después de las
/// peleas de ranking de ese mismo año, y no van delante de ellas.
void anotarPelea(Fighter f, FightRecord r) {
  final int cuando = r.ano * 12 + r.mes;
  int i = 0;
  while (i < f.history.length && f.history[i].ano * 12 + f.history[i].mes > cuando) {
    i++;
  }
  f.history.insert(i, r);
  if (f.history.length > kHistorialNpc) {
    f.history.removeRange(kHistorialNpc, f.history.length);
  }
}

/// Las peleas del año de un peleador que no se simula pelea a pelea.
///
/// Aviso del jugador: "que se pueda ver el historial de peleas de cada
/// peleador". Antes solo subían las cifras del récord; ahora cada pelea queda
/// apuntada, contra alguien de su división.
void sumarPeleasDelAno(Fighter f, double mediaLiga, Random rng,
    {List<Fighter> rivales = const [], String liga = '', int ano = 0}) {
  final int peleas = 1 + rng.nextInt(3);
  final List<Fighter> posibles = rivales.where((r) => !identical(r, f)).toList();
  final double pGana =
      (0.5 + (nivelDe(f) - mediaLiga) * 0.03).clamp(0.2, 0.85);
  final double pKo = f.wins > 0 ? (f.kos / f.wins).clamp(0.05, 0.75) : 0.3;
  final double pSub = f.wins > 0 ? (f.subs / f.wins).clamp(0.03, 0.5) : 0.15;
  for (int i = 0; i < peleas; i++) {
    String resultado;
    String metodo;
    if (rng.nextDouble() < pGana) {
      f.wins++;
      f.winStreak++;
      resultado = 'W';
      final double d = rng.nextDouble();
      if (d < pKo) {
        f.kos++;
        metodo = 'KO';
      } else if (d < pKo + pSub) {
        f.subs++;
        metodo = 'SUB';
      } else {
        metodo = 'DEC';
      }
    } else {
      f.losses++;
      f.winStreak = 0;
      resultado = 'L';
      final double d = rng.nextDouble();
      metodo = d < 0.35 ? 'KO' : (d < 0.55 ? 'SUB' : 'DEC');
    }
    if (posibles.isNotEmpty && ano > 0) {
      anotarPelea(
          f,
          FightRecord(
            opponentName: posibles[rng.nextInt(posibles.length)].name,
            result: resultado,
            method: metodo,
            round: metodo == 'DEC' ? 3 : 1 + rng.nextInt(3),
            leagueName: liga,
            ano: ano,
            mes: ((i + 1) * 12 ~/ (peleas + 1)).clamp(1, 12),
          ));
    }
  }
}

/// Simula un año entero sobre [mundo], que se modifica en el sitio.
///
/// [intocables] son los nombres que no se tocan (el jugador y sus rivales
/// firmados). [rangoJugador] reserva su puesto en [ligaJugador]: el top 15 se
/// recalcula alrededor de él, nunca lo mueve.
BalanceAnual simularAno({
  required List<Fighter> mundo,
  required Map<String, int> objetivos,
  required Set<String> intocables,
  required Set<String> yaRegistradosFuera,
  required Random rng,
  String? ligaJugador,
  String? pesoJugador,
  int? rangoJugador,
  Map<String, double>? nivelesBase,
  int ano = 0,
}) {
  final balance = BalanceAnual();
  final Set<String> usados = {
    ...yaRegistradosFuera,
    ...mundo.map((f) => f.name),
  };

  final ligas = availableLeagues
      .where((l) => l.acronym != 'IMAF')
      .toList();
  final escalera = ligas.where((l) => l.acronym != 'DWC').toList()
    ..sort((a, b) => a.prestige.compareTo(b.prestige));

  // Nivel medio por liga, para comparar a cada uno con su entorno.
  final Map<String, double> media = {};
  {
    final suma = <String, double>{};
    final cuenta = <String, int>{};
    for (final f in mundo) {
      final a = ligaDeEtiqueta(f.leagueTag);
      if (a == null) continue;
      suma[a] = (suma[a] ?? 0) + nivelDe(f);
      cuenta[a] = (cuenta[a] ?? 0) + 1;
    }
    for (final a in suma.keys) {
      media[a] = suma[a]! / cuenta[a]!;
    }
  }

  // 1, 2 y 3. Envejecer, pelear y decidir quién sigue.
  final Map<String, List<Fighter>> division = {};
  final Map<String, List<Fighter>> porPeso = {};
  for (final f in mundo) {
    division.putIfAbsent('${f.leagueTag}|${f.weightClass}', () => []).add(f);
    porPeso.putIfAbsent(f.weightClass, () => []).add(f);
  }
  final Map<String, String> nombreLiga = {
    for (final l in availableLeagues) l.acronym: l.name,
  };
  final Map<String, int> prestigio = {
    for (final l in availableLeagues) l.acronym: l.prestige,
  };
  final List<Fighter> retirados = [];
  for (final f in mundo) {
    if (intocables.contains(f.name)) continue;
    final String? a = ligaDeEtiqueta(f.leagueTag);
    final double m = media[a] ?? 70;
    f.age++;
    evolucionar(f, rng);
    // El top 10 de la división del jugador ya pelea durante el año, pero solo
    // en las ligas que tienen peleas semanales. Antes se le saltaba en todas:
    // en la AFL o WOW el top 10 de tu peso no peleaba nunca y su récord se
    // quedaba congelado (se vio en la ficha del rival, sin una sola pelea).
    final bool seSimulaAParte = f.weightClass == pesoJugador &&
        f.rank >= 1 && f.rank <= 10 &&
        (prestigio[a] ?? 0) >= kPrestigioPeleasSemanales;
    if (!seSimulaAParte) {
      // Solo en su división (alguien recién llegado a una categoría vacía): el
      // rival sale de su peso en otra liga, para que la pelea quede apuntada.
      final List<Fighter> suyos = division['${f.leagueTag}|${f.weightClass}'] ?? const [];
      sumarPeleasDelAno(f, m, rng,
          rivales: suyos.length > 1 ? suyos : (porPeso[f.weightClass] ?? const []),
          liga: nombreLiga[a] ?? '',
          ano: ano);
    }
    if (rng.nextDouble() < probabilidadRetiro(f, mediaLiga: m)) {
      retirados.add(f);
    }
  }
  mundo.removeWhere(retirados.contains);
  balance.retirados.addAll(retirados);

  // 4. Mercado.
  //
  // Aviso del jugador: "en 2030 en WOW ya son casi todos nuevos; que las ligas
  // metan jóvenes poco a poco, no que lo sustituyan todo a los tres años". Y:
  // "que la UFC fiche de otras promotoras a quien se lo merezca, y que los
  // creados desde cero no aparezcan directamente en la UFC".
  //
  // Antes cada división subía hasta cuatro peleadores al año al escalón de
  // arriba con solo rozar su media, y cualquier hueco, el de la UFA incluido,
  // se tapaba con una promesa inventada que ya traía récord. Medido en cuatro
  // años: Oktagen conservaba el 41% de su plantilla y la UFA recibía 61
  // inventados.
  //
  // Ahora: (a) quien ya no da el nivel baja; (b) cada división cubre sus
  // huecos fichando a los mejores de las ligas de debajo, con preferencia por
  // los de su región y por los grandes prospectos; una estrella se ficha
  // aunque no haya hueco; y (c) las promesas, con 0-0, solo nacen en las
  // ligas de entrada. Así los nombres de la base van subiendo de verdad.
  final porDivision = <String, List<Fighter>>{};
  for (final f in mundo) {
    if (intocables.contains(f.name)) continue;
    porDivision.putIfAbsent('${f.leagueTag}|${f.weightClass}', () => []).add(f);
  }
  final Set<Fighter> yaMovidos = {};
  final ligaPorAcronimo = {for (final l in ligas) l.acronym: l};
  // El escalón siguiente es el de la próxima liga que tiene ese peso. Las
  // promotoras nuevas solo traen los pesos ya repasados: sin esto, la gente de
  // los demás pesos subía a divisiones que nadie repone ni recorta, y el mundo
  // engordaba sin parar.
  League? conPeso(int desde, int paso, String peso) {
    for (int j = desde; j >= 0 && j < escalera.length; j += paso) {
      if (objetivos.containsKey('${escalera[j].acronym}|$peso')) return escalera[j];
    }
    return null;
  }

  void mover(Fighter f, League destino, {bool fichaje = false}) {
    f.leagueTag = etiquetaPrincipal(destino.acronym);
    f.rank = 99;
    yaMovidos.add(f);
    if (fichaje) {
      balance.fichados.add(f);
      balance.destinos[f] = destino;
    }
  }

  // 4a. Los que ya no dan el nivel bajan: a una liga de su región si la hay por
  //     debajo, y si no, al escalón anterior que tenga su peso. Antes bajaban
  //     siempre al de al lado, y un brasileño de Selva Fight acababa en la
  //     liga africana.
  League? bajarA(int i, String peso) {
    final String region = escalera[i].region;
    for (int j = i - 1; j >= 0; j--) {
      if (escalera[j].region == region && objetivos.containsKey('${escalera[j].acronym}|$peso')) {
        return escalera[j];
      }
    }
    return conPeso(i - 1, -1, peso);
  }

  for (int i = escalera.length - 1; i >= 1; i--) {
    final arriba = escalera[i];
    final double mArriba = media[arriba.acronym] ?? 90;
    for (final tag in kEtiquetasPorLiga[arriba.acronym] ?? [arriba.acronym]) {
      for (final e in porDivision.entries) {
        if (!e.key.startsWith('$tag|')) continue;
        final abajo = bajarA(i, e.key.substring(tag.length + 1));
        if (abajo == null) continue;
        for (final f in e.value) {
          if (yaMovidos.contains(f) || f.rank <= 15) continue;
          if (nivelDe(f) < mArriba - 9 && rng.nextInt(100) < 30) mover(f, abajo);
        }
      }
    }
  }

  // 4b. Fichajes: de arriba abajo, para que un mismo peleador no suba dos veces.
  final actual = nivelesDeDivision(mundo);
  final cuenta = <String, int>{};
  for (final f in mundo) {
    final String? a = ligaDeEtiqueta(f.leagueTag);
    if (a == null) continue;
    final k = '$a|${f.weightClass}';
    cuenta[k] = (cuenta[k] ?? 0) + 1;
  }
  String? regionDe(Fighter f) => ligaPorAcronimo[ligaDeEtiqueta(f.leagueTag)]?.region;
  // Ninguna división pierde más de dos peleadores al año por fichajes (uno si
  // es pequeña, menos de 60; con el mínimo de 50, una de 40 ya no es pequeña
  // y Selva Fight se quedaba sin la mitad de su gente en cuatro años): si no,
  // varias ligas de arriba vaciaban a la vez la misma (Oktagen se quedaba con
  // un 28% de su plantilla en cuatro años).
  final Map<String, int> salidas = {};
  String origenDe(Fighter f) => '${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}';

  for (int i = escalera.length - 1; i >= 1; i--) {
    final liga = escalera[i];
    final String prefijo = '${liga.acronym}|';
    for (final clave in objetivos.keys.where((k) => k.startsWith(prefijo)).toList()) {
      final String peso = clave.substring(prefijo.length);
      // El listón es el nivel con el que nació la división, o el de ahora si
      // ha subido. Con el de ahora era un trinquete: cada año se fichaba a
      // quien se quedaba a seis puntos de una media ya más baja, y la ACL
      // perdía tres puntos en veinte años.
      final double hoy = actual[clave] ?? media[liga.acronym] ?? 70;
      final double nivel = max(hoy, nivelesBase?[clave] ?? hoy);
      // Como mucho cinco fichajes por división y año (siete en la UFA): los
      // huecos se cubren poco a poco, no vaciando de golpe las ligas de abajo.
      // Una división grande pierde más gente al año, y con cinco no la reponía:
      // el ligero de la PFC (89) se quedaba siete por debajo. El tope crece con
      // ella, uno por cada doce.
      final bool esUfa = liga.acronym == 'UFA';
      final int tope = max(esUfa ? 7 : 5, objetivos[clave]! ~/ 12);
      final int huecos = (objetivos[clave]! - (cuenta[clave] ?? 0)).clamp(0, tope);

      // Se ficha de los cuatro escalones de debajo; las grandes, de cualquier
      // liga con nombre. Nadie salta de la liga de debut a la élite.
      //
      // Una liga regional solo ficha en su región: la AFL es la cantera de WOW,
      // y un español de la AFL no acababa en la liga africana. Y una
      // internacional ficha al campeón y al top 5 de cualquier regional, aunque
      // esté lejos en la escalera: sin eso WOW era un callejón sin salida, nadie
      // que llegaba allí subía nunca. El listón de nivel es el mismo.
      final bool regional = liga.prestige < kPrestigioLigaDeEntrada;
      final List<Fighter> candidatos = [];
      for (int j = i - 1; j >= 0; j--) {
        if (regional && escalera[j].region != liga.region) continue;
        final bool cerca = j >= i - 4 || regional;
        final bool deNombre = liga.prestige >= 75 && escalera[j].prestige >= 28;
        final bool saltoRegional = !regional && escalera[j].prestige < kPrestigioLigaDeEntrada;
        if (!cerca && !deNombre && !saltoRegional) continue;
        // Entre ligas de nivel parecido (Oktagen, Cage Warlords, M-2...) no se
        // asciende: solo se mueve quien destaca. Si no, se fichaban unas a
        // otras a la gente de media tabla y nadie duraba en su liga.
        final bool parecida = (media[liga.acronym] ?? 0) - (media[escalera[j].acronym] ?? 0) < 2;
        for (final tag in kEtiquetasPorLiga[escalera[j].acronym] ?? [escalera[j].acronym]) {
          for (final f in porDivision['$tag|$peso'] ?? const <Fighter>[]) {
            if (yaMovidos.contains(f) || f.age > 33) continue;
            if (!cerca && !deNombre && f.rank > 5) continue;
            if (parecida && nivelDe(f) < nivel + 1) continue;
            if ((salidas[origenDe(f)] ?? 0) >= ((porDivision['${f.leagueTag}|$peso']?.length ?? 0) < 60 ? 1 : 2)) continue;
            candidatos.add(f);
          }
        }
      }
      // La UFA mira sus canteras: el campeón y el top 3 cuentan más, y más aún
      // si son jóvenes o casi no han perdido. Y se les valora por lo que pueden
      // llegar a ser: tres puntos más al pasar el listón. Sin eso, la UFA llenaba
      // sus huecos con la gente de 80 de la PFC antes de mirar al campeón de WOW
      // (75), y en ocho años no subía nadie de WOW.
      double cantera(Fighter f) {
        if (!esUfa || f.rank > 3 || !kCanterasUfa.contains(ligaDeEtiqueta(f.leagueTag))) return 0;
        return 7 + (f.age <= 27 || f.losses <= 1 ? 2 : 0);
      }

      double atractivo(Fighter f) =>
          nivelDe(f) +
          (f.rank == 0 ? 3 : (f.rank >= 1 && f.rank <= 5 ? 1.5 : 0)) +
          (f.losses == 0 && f.wins >= 5 ? 2 : 0) +
          (f.age <= 25 ? 1 : 0) +
          (regionDe(f) == liga.region ? 2 : (_mismoContinente(regionDe(f), liga.region) ? 1 : 0)) +
          cantera(f);
      candidatos.sort((a, b) => atractivo(b).compareTo(atractivo(a)));

      // Primero quien llega al nivel; si faltan, quien se queda a poco. Si
      // aun así no hay, en las grandes la división espera: nada de inventarse a
      // nadie arriba. En las regionales debuta alguien nuevo (paso 5).
      final List<Fighter> fichados = [];
      // La UFA no tiene a quién más recurrir: acepta a quien se quede a nueve.
      // Las demás, a seis solo si no han perdido nivel: si lo han perdido, el
      // hueco lo cubre un fichaje de fuera, que llega con el nivel corregido.
      final List<double> umbrales =
          esUfa ? [3.0, 6.0, 9.0] : (hoy >= nivel - 0.5 ? [3.0, 6.0] : [3.0]);
      for (final umbral in umbrales) {
        for (final f in candidatos) {
          if (fichados.length >= huecos) break;
          if (fichados.contains(f) || nivelDe(f) + (cantera(f) > 0 ? 3 : 0) < nivel - umbral) continue;
          fichados.add(f);
        }
      }
      // Una estrella se ficha aunque no haya hueco, y sale el peor de la casa.
      final List<Fighter> estrellas =
          candidatos.where((f) => !fichados.contains(f) && nivelDe(f) >= nivel + 1.5).toList();
      if (estrellas.isNotEmpty && rng.nextInt(100) < 35) {
        final abajo = conPeso(i - 1, -1, peso);
        final List<Fighter> peores = [
          for (final tag in kEtiquetasPorLiga[liga.acronym] ?? [liga.acronym])
            ...(porDivision['$tag|$peso'] ?? const <Fighter>[])
                .where((f) => !yaMovidos.contains(f) && f.rank > 15),
        ]..sort((a, b) => nivelDe(a).compareTo(nivelDe(b)));
        if (abajo != null && peores.isNotEmpty) {
          mover(peores.first, abajo);
          fichados.add(estrellas.first);
        }
      }
      for (final f in fichados) {
        final String origen = '${ligaDeEtiqueta(f.leagueTag)}|$peso';
        salidas[origenDe(f)] = (salidas[origenDe(f)] ?? 0) + 1;
        cuenta[origen] = (cuenta[origen] ?? 1) - 1;
        cuenta[clave] = (cuenta[clave] ?? 0) + 1;
        mover(f, liga, fichaje: true);
      }
    }
  }

  // 5. Promesas: solo en las ligas regionales, y con 0-0. A las grandes se
  //    llega subiendo.
  //
  // El nivel de entrada se mide contra el que tenía la división al empezar el
  // mundo, no contra el de ahora. Antes se medía contra el de ahora, y como los
  // mejores suben cada año y las promesas entran unos puntos por debajo, la
  // media bajaba un poco cada año y la siguiente hornada salía aún más baja:
  // WOW perdía 8 puntos en 20 años. Si la división está por debajo de su
  // nivel, las promesas que llegan vienen más hechas.
  final actualTrasMercado = nivelesDeDivision(mundo);
  double nivelDeEntrada(String clave) {
    final String acr = clave.split('|').first;
    final double base = nivelesBase?[clave] ?? nivelesBase?[acr] ?? actualTrasMercado[clave] ?? media[acr] ?? 70;
    final double ahora = actualTrasMercado[clave] ?? base;
    return base + ((base - ahora) * 2).clamp(0.0, 6.0);
  }
  objetivos.forEach((clave, objetivo) {
    final partes = clave.split('|');
    final liga = ligaPorAcronimo[partes[0]];
    if (liga == null) return;
    final int faltan = objetivo - (cuenta[clave] ?? 0);
    if (faltan <= 0) return;
    if (liga.prestige < kPrestigioLigaDeEntrada) {
      for (int n = 0; n < faltan; n++) {
        final nuevo = nuevaPromesa(
            liga, partes[1], nivelDeEntrada(clave), rng, usados);
        mundo.add(nuevo);
        balance.debutantes.add(nuevo);
      }
    } else if (liga.acronym != 'UFA') {
      // Una grande que no ha encontrado a nadie dentro ficha fuera, como en la
      // realidad: hay promotoras que no están en el juego. Sin esto Oktagen
      // pasaba de 142 a 48 peleadores en cuatro años y la élite se vaciaba.
      // Como mucho doce por división y año: con cinco, y la plantilla mínima de
      // 50, las de primera fila se vaciaban (Oktagen, de 401 a 213 en 15 años).
      for (int n = 0; n < faltan.clamp(0, 12); n++) {
        final nuevo = fichajeDeFuera(liga, partes[1], nivelDeEntrada(clave) + 2, rng, usados);
        mundo.add(nuevo);
        balance.debutantes.add(nuevo);
      }
    }
  });

  // 6. Top 15: rinde el nivel, con la inercia de quien ya estaba arriba.
  final divisiones = <String, List<Fighter>>{};
  for (final f in mundo) {
    final String? a = ligaDeEtiqueta(f.leagueTag);
    if (a == null) continue;
    divisiones.putIfAbsent('$a|${f.weightClass}', () => []).add(f);
  }
  divisiones.forEach((clave, roster) {
    final partes = clave.split('|');
    final bool esLaDelJugador =
        partes[0] == ligaJugador && partes[1] == pesoJugador;
    final int reservado = (esLaDelJugador ? rangoJugador : null) ?? -1;

    double puntos(Fighter f) {
      final double inercia = (f.rank >= 1 && f.rank <= 15) ? (16 - f.rank) * 0.5 : 0;
      final double juventud = f.age <= 30 ? 0.8 : 0;
      return nivelDe(f) + inercia + juventud + f.winStreak.clamp(0, 5) * 0.6;
    }

    // Un rival firmado llega a la pelea con el puesto con el que se anunció.
    bool fijo(Fighter f) => intocables.contains(f.name) && f.rank >= 1 && f.rank <= 15;
    final Set<int> firmados = roster.where(fijo).map((f) => f.rank).toSet();

    final candidatos = roster.where((f) => f.rank != 0 && !fijo(f)).toList()
      ..sort((a, b) => puntos(b).compareTo(puntos(a)));
    int puesto = 1;
    for (final f in candidatos) {
      while (puesto == reservado || firmados.contains(puesto)) {
        puesto++;
      }
      f.rank = puesto <= 15 ? puesto : 99;
      puesto++;
    }
  });

  return balance;
}

/// Nivel medio de cada división (`liga|peso`) y de cada liga entera (`liga`).
/// Una división con menos de cinco peleadores no tiene media propia.
Map<String, double> nivelesDeDivision(List<Fighter> mundo) {
  final suma = <String, double>{};
  final cuenta = <String, int>{};
  for (final f in mundo) {
    final String? a = ligaDeEtiqueta(f.leagueTag);
    if (a == null) continue;
    for (final k in [a, '$a|${f.weightClass}']) {
      suma[k] = (suma[k] ?? 0) + nivelDe(f);
      cuenta[k] = (cuenta[k] ?? 0) + 1;
    }
  }
  return {
    for (final k in suma.keys)
      if (!k.contains('|') || cuenta[k]! >= 5) k: suma[k]! / cuenta[k]!,
  };
}

/// Tamaño de cada división al arrancar: lo que el mercado intenta mantener.
/// Lo que tiene cada división como mínimo, cada año. Era 18 (lo justo para un
/// top 15 con relevo). Aviso del jugador: "que las ligas mantengan todos los
/// años más plantilla, 40-70 es poco".
const int kPlantillaMinima = 50;

/// La UFA no rellena: a ella solo se llega fichado de otra liga, y su plantilla
/// es la de la base. Aviso del jugador: "que los creados desde cero no
/// aparezcan directamente en la UFC".
const int kPlantillaMinimaUfa = 18;

Map<String, int> objetivosDeDivision(List<Fighter> mundo) {
  final Map<String, int> out = {};
  for (final f in mundo) {
    final String? a = ligaDeEtiqueta(f.leagueTag);
    if (a == null) continue;
    final k = '$a|${f.weightClass}';
    out[k] = (out[k] ?? 0) + 1;
  }
  return out.map((k, v) => MapEntry(k, max(v, minimoDePlantilla(k))));
}

/// El mínimo de una división (`ACR|peso`). La Contender es una prueba de una
/// noche, no una liga con plantilla: se queda como está.
int minimoDePlantilla(String division) =>
    division.startsWith('UFA|') || division.startsWith('DWC|') ? kPlantillaMinimaUfa : kPlantillaMinima;

/// Lleva cada división hasta su objetivo con peleadores que ya tienen carrera:
/// lo que tendría una liga real, no una hornada de debutantes. Se usa al crear
/// el mundo y al cargar una partida de antes del mínimo nuevo; durante el
/// juego las divisiones se mantienen con las promesas y los fichajes del año.
/// Devuelve cuántos ha añadido.
int rellenarPlantillasDelMundo(List<Fighter> mundo, Map<String, int> objetivos, Random rng,
    {Map<String, double>? nivelesBase}) {
  final Map<String, int> cuenta = {};
  final Set<String> usados = mundo.map((f) => f.name).toSet();
  for (final f in mundo) {
    final String? a = ligaDeEtiqueta(f.leagueTag);
    if (a == null) continue;
    final k = '$a|${f.weightClass}';
    cuenta[k] = (cuenta[k] ?? 0) + 1;
  }
  final niveles = nivelesBase ?? nivelesDeDivision(mundo);
  final ligaPorAcronimo = {for (final l in availableLeagues) l.acronym: l};
  int n = 0;
  objetivos.forEach((clave, objetivo) {
    final partes = clave.split('|');
    final League? liga = ligaPorAcronimo[partes[0]];
    if (liga == null || liga.acronym == 'UFA' || liga.acronym == 'DWC') return;
    final double nivel = niveles[clave] ?? niveles[partes[0]] ?? 60;
    for (int i = cuenta[clave] ?? 0; i < objetivo; i++) {
      final f = nuevaPromesa(liga, partes[1], nivel + 2, rng, usados);
      // Con carrera hecha, a su edad: no todos son debutantes.
      f.age = 20 + rng.nextInt(14);
      final int peleas = rng.nextInt(max(1, (f.age - 19) * 2));
      f.wins = (peleas * (0.45 + rng.nextDouble() * 0.35)).round();
      f.losses = peleas - f.wins;
      f.kos = rng.nextInt(f.wins + 1) ~/ 2;
      f.subs = rng.nextInt(f.wins - f.kos + 1) ~/ 2;
      mundo.add(f);
      n++;
    }
  });
  return n;
}
