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

import 'pelea_rapida.dart';

import 'fighter.dart';
import 'prospectos.dart';
import 'league.dart';
import 'mercado.dart' show prestigioDeFabrica;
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
  // Noviembre de 2026: las promotoras que faltaban, de momento con su ligero
  // y su pluma.
  'MPL': ['MPL'],
  'ALP': ['ALP'],
  'NZF': ['NZF'],
  'SHB': ['SHB'],
  'OCG': ['OCG'],
  'OPF': ['OPF'],
  'CFF': ['CFF'],
  'PNK': ['PNK'],
  'ARS': ['ARS'],
  'RCH': ['RCH'],
  'BCF': ['BCF'],
};

String etiquetaPrincipal(String acronimo) =>
    kEtiquetasPorLiga[acronimo]?.first ?? acronimo;

/// Liga a la que pertenece una etiqueta, o null si no es de ninguna.
String? ligaDeEtiqueta(String etiqueta) => _ligaPorEtiqueta[etiqueta];

/// [kEtiquetasPorLiga] al revés, hecho una vez. Antes se recorrían todas las
/// ligas en cada pregunta, y el mundo pregunta cientos de miles de veces al
/// cerrar el año: era lo que más tardaba del cambio de año. La primera liga
/// que nombra una etiqueta es la suya, como en el recorrido.
final Map<String, String> _ligaPorEtiqueta = () {
  final Map<String, String> m = {};
  for (final e in kEtiquetasPorLiga.entries) {
    for (final String etiqueta in e.value) {
      m.putIfAbsent(etiqueta, () => e.key);
    }
  }
  return m;
}();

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
  // Kazajistán, Uzbekistán, Kirguistán: nombres musulmanes y rusos.
  'Asia Central': ['ar', 'sl', 'ar'],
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
  // Los cruces de esa región, casi agotados: pasa en partidas de quince años o
  // más (la UFA llegó a tener de campeón a un «Novato 180», 22-12-2026). Con
  // dos apellidos hay miles más, y siguen siendo de donde toca.
  for (int i = 0; i < 400; i++) {
    final c = culturas[rng.nextInt(culturas.length)];
    final nombres = kExtraFirstNames[c] ?? kExtraFirstNames['en']!;
    final apellidos = kExtraLastNames[c] ?? kExtraLastNames['en']!;
    final String uno = apellidos[rng.nextInt(apellidos.length)];
    final String dos = apellidos[rng.nextInt(apellidos.length)];
    if (uno == dos) continue;
    // En español y portugués van sueltos; en el resto, con guion.
    final String une = c == 'es' || c == 'br' ? ' ' : '-';
    final nombre = '${nombres[rng.nextInt(nombres.length)]} $uno$une$dos';
    if (usados.add(nombre)) return nombre;
  }
  // Prácticamente imposible, pero nunca repetir.
  int n = 2;
  while (true) {
    final nombre = 'Novato $n';
    if (usados.add(nombre)) return nombre;
    n++;
  }
}

/// Desde este prestigio, el top 10 del peso del jugador pelea semana a semana
/// (`Manager._simulateNpcRankedFights`); el cierre de año solo le completa
/// hasta su objetivo. Por debajo pelea en el cierre de año, como todos.
const int kPrestigioPeleasSemanales = 20;

/// Por debajo de este prestigio están las ligas regionales: las únicas donde
/// debutan promesas. A Oktagen, KSV, la ACL o la UFA se llega subiendo.
const int kPrestigioLigaDeEntrada = 48;

/// Si [l] es de las ligas donde se empieza, por lo que es de fábrica: una
/// regional que se hace fuerte absorbiendo a otra sigue dando debuts. Con el
/// prestigio del momento, al pasar de 48 dejaba de debutar gente en ella y no
/// la cubría nadie (visto a treinta años: de 2.180 peleadores a 1.720).
bool esLigaDeEntrada(League l) => prestigioDeFabrica(l) < kPrestigioLigaDeEntrada;

/// Una promesa recién llegada a [liga], unos puntos por debajo de su nivel y
/// con margen para crecer. Lo que decide si acabará arriba es `potentialCap`.
/// Debuta como profesional: 0-0.
Fighter nuevaPromesa(League liga, String peso, double mediaLiga, Random rng,
    Set<String> usados) {
  final int edad = 19 + rng.nextInt(6);
  final double nivel = mediaLiga - 2 - rng.nextDouble() * 6;
  final int anosHasta29 = (29 - edad).clamp(1, 10);

  // La mayoría crece un par de puntos al año; una de cada treinta es una joya
  // que puede plantarse en la élite antes de los 25.
  // Una de cada treinta es una joya y una de cada siete tiene techo alto: si
  // todas crecían igual, nadie nacido abajo llegaba nunca a la élite.
  final bool joya = rng.nextInt(30) == 0;
  final bool techoAlto = joya || rng.nextInt(7) == 0;
  // Puntos de media por año que puede llegar a subir (evolucionar sube como
  // mucho cuatro): la joya llega a la élite, pero en seis u ocho años.
  final double crecimiento =
      0.4 + rng.nextDouble() * 0.9 + (techoAlto ? 0.7 : 0) + (joya ? 1.0 : 0);
  int techo = (nivel + anosHasta29 * crecimiento).round().clamp(50, kTechoDelMundo);
  // La joya tiene techo de campeón aunque nazca en la AFL. Con el techo
  // sacado de su nivel, una joya de 55 se quedaba en 85-90: sin la gente de la
  // base, que se va retirando, el mejor de un peso de la UFA llegaba a 88.
  if (joya) techo = max(techo, 87 + rng.nextInt(10)).clamp(50, kTechoDelMundo);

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
    ..creado = true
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

/// Lo que ha pasado en el mundo este año, para contarlo.
class BalanceAnual {
  final List<Fighter> retirados = [];
  final List<Fighter> debutantes = [];
  final List<Fighter> fichados = [];

  /// Los que la UFA corta por acumular derrotas.
  final List<Fighter> cortadosUfa = [];

  /// Fichajes con destino, para las noticias: [fighter, liga destino].
  final Map<Fighter, League> destinos = {};

  /// Las noches de la Contender del año (los ganadores ya están en la UFA).
  final List<CombateDeContender> contender = [];
}

// ── LA CONTENDER ─────────────────────────────────────────────────────────────
//
// El jugador (diciembre de 2026): "algunos peleadores pone que son del Contender
// Series, eso no es así; los que pelean ahí, que sea porque se lo merecen y
// entran o no, igual que nosotros". La Contender no tiene plantilla: cada año
// invita a los prospectos que vienen ganando en las ligas por debajo de las
// grandes, los empareja por nivel y el que gana firma con la UFA. El que pierde
// vuelve a su liga, y con otra racha puede volver a intentarlo.

/// Combates de la Contender por peso y año en el mundo (la de verdad, unos
/// cincuenta al año entre todos los pesos).
const int kNochesDeContenderPorPeso = 4;

/// Las Contender que se recuerdan en la partida (la pestaña del ranking).
const int kContenderGuardadas = 160;

/// Un combate de la Contender, del mundo o del jugador.
class CombateDeContender {
  final int ano;
  final String peso;
  final String ganador;
  final String perdedor;

  /// La liga de la que venía cada uno.
  final String ligaGanador;
  final String ligaPerdedor;
  final String metodo;
  final int asalto;

  /// El récord del ganador después de la pelea.
  final String record;

  /// Si fue la del jugador.
  final bool jugador;

  /// Si el ganador firmó con la UFA. Como en la de verdad, no siempre: si su
  /// liga ya ha perdido este año a todos los que puede soltar, se queda.
  final bool contrato;

  const CombateDeContender({
    required this.ano,
    required this.peso,
    required this.ganador,
    required this.perdedor,
    required this.ligaGanador,
    required this.ligaPerdedor,
    required this.metodo,
    required this.asalto,
    required this.record,
    this.jugador = false,
    this.contrato = true,
  });

  CombateDeContender sinContrato() => CombateDeContender(
      ano: ano, peso: peso, ganador: ganador, perdedor: perdedor, ligaGanador: ligaGanador,
      ligaPerdedor: ligaPerdedor, metodo: metodo, asalto: asalto, record: record, jugador: jugador, contrato: false);

  List<Object> toRow() =>
      [ano, peso, ganador, perdedor, ligaGanador, ligaPerdedor, metodo, asalto, record, jugador ? 1 : 0, contrato ? 1 : 0];

  static CombateDeContender? fromRow(Object? raw) {
    if (raw is! List || raw.length < 10) return null;
    return CombateDeContender(
      ano: (raw[0] as num).toInt(),
      peso: raw[1] as String,
      ganador: raw[2] as String,
      perdedor: raw[3] as String,
      ligaGanador: raw[4] as String,
      ligaPerdedor: raw[5] as String,
      metodo: raw[6] as String,
      asalto: (raw[7] as num).toInt(),
      record: raw[8] as String,
      jugador: raw[9] == 1,
      contrato: raw.length < 11 || raw[10] == 1,
    );
  }
}

/// El nombre de la Contender, como queda en los historiales.
String get nombreDeLaContender =>
    availableLeagues.where((l) => l.acronym == 'DWC').firstOrNull?.name ?? 'Contender Series';

String get _nombreDeLaUfa => availableLeagues.where((l) => l.acronym == 'UFA').firstOrNull?.name ?? 'UFA';

/// Si la liga es de las que mandan gente a la Contender: con nombre, pero por
/// debajo de las grandes (de ahí no se va a una prueba: se ficha directamente).
bool ligaDeCanteraParaLaContender(League? l) =>
    l != null && !const {'UFA', 'DWC', 'IMAF'}.contains(l.acronym) && l.prestige >= 12 && l.prestige < 75;

/// Si un peleador del mundo se ha ganado la llamada de la Contender: lo mismo
/// que se le pide al jugador (`Manager.puedeIrALaContender`). Viene ganando (dos
/// seguidas como poco), lleva cinco victorias y no más de tres derrotas, es
/// joven, no es campeón (defiende su cinturón) y nunca ha peleado en la UFA.
/// De quien aún no tiene historial (la base, el primer año) no se sabe la
/// racha: le vale un récord de prospecto de verdad, dos derrotas como mucho.
bool meritoParaLaContender(Fighter f) {
  if (f.rank == 0 || f.age > 31 || f.wins < 5 || f.losses > 3) return false;
  if (f.history.isEmpty && f.winStreak == 0) {
    if (f.losses > 2) return false;
  } else if (f.winStreak < 2 || (f.history.isNotEmpty && f.history.first.result != 'W')) {
    return false;
  }
  final String ufa = _nombreDeLaUfa;
  if (f.pasoPorLaUfa || f.history.any((r) => r.leagueName == ufa)) return false;
  final String? acr = ligaDeEtiqueta(f.leagueTag);
  return ligaDeCanteraParaLaContender(availableLeagues.where((l) => l.acronym == acr).firstOrNull);
}

/// La Contender del año en el mundo: en cada peso con UFA, los que más lo
/// merecen, emparejados por nivel (el mejor con el segundo, el tercero con el
/// cuarto...). Apunta las peleas en los dos historiales; quien gana queda
/// devuelto en la lista, y quien lo llama lo sube a la UFA.
List<CombateDeContender> temporadaDeLaContender({
  required List<Fighter> mundo,
  required Set<String> pesosConUfa,
  required Set<String> intocables,
  required Random rng,
  int ano = 0,
  int porPeso = kNochesDeContenderPorPeso,
}) {
  final String nombre = nombreDeLaContender;
  final Map<String, List<Fighter>> candidatos = {};
  for (final f in mundo) {
    if (intocables.contains(f.name) || !pesosConUfa.contains(f.weightClass)) continue;
    if (meritoParaLaContender(f)) candidatos.putIfAbsent(f.weightClass, () => []).add(f);
  }
  final List<CombateDeContender> out = [];
  candidatos.forEach((peso, lista) {
    double merito(Fighter f) => nivelDe(f) + f.winStreak.clamp(0, 6) * 0.5 + (f.age <= 26 ? 1 : 0);
    lista.sort((a, b) => merito(b).compareTo(merito(a)));
    for (int k = 0; k + 1 < lista.length && k ~/ 2 < porPeso; k += 2) {
      final Fighter a = lista[k], b = lista[k + 1];
      // De agosto a octubre, como la de verdad, y en el mes que mejor les venga
      // a los dos según lo que ya hayan peleado este año.
      final List<int> peleados = [
        if (ano > 0)
          for (final r in [...a.history, ...b.history])
            if (r.ano == ano) r.mes,
      ];
      int hueco(int m) => peleados.fold(12, (d, x) => min(d, (x - m).abs()));
      int mes = 8 + (k ~/ 2) % 3;
      for (final int otro in const [8, 9, 10]) {
        if (hueco(otro) > hueco(mes)) mes = otro;
      }
      final PeleaRapida p = pelearRapido(a, b, rng, ano: ano, mes: mes);
      final Fighter g = p.ganaA ? a : b, l = p.ganaA ? b : a;
      g.wins++;
      g.winStreak++;
      if (p.metodo == 'KO') g.kos++;
      if (p.metodo == 'SUB') g.subs++;
      l.losses++;
      l.winStreak = 0;
      if (isKoMethod(p.metodo) && rng.nextInt(100) < (l.age >= 30 ? 70 : 45)) l.chin = max(30, l.chin - 1);
      final String ligaG = ligaDeEtiqueta(g.leagueTag) ?? '', ligaL = ligaDeEtiqueta(l.leagueTag) ?? '';
      if (ano > 0) {
        anotarPelea(g, FightRecord(opponentName: l.name, result: 'W', method: p.metodo, round: p.asalto,
            leagueName: nombre, ano: ano, mes: mes));
        anotarPelea(l, FightRecord(opponentName: g.name, result: 'L', method: p.metodo, round: p.asalto,
            leagueName: nombre, ano: ano, mes: mes));
      }
      out.add(CombateDeContender(
        ano: ano,
        peso: peso,
        ganador: g.name,
        perdedor: l.name,
        ligaGanador: ligaG,
        ligaPerdedor: ligaL,
        metodo: p.metodo,
        asalto: p.asalto,
        record: '${g.wins}-${g.losses}${g.draws > 0 ? '-${g.draws}' : ''}',
      ));
    }
  });
  return out;
}

/// Saca de la Contender a quien la base o una partida de antes tenía en ella
/// como si fuera su liga: cada uno va a la liga de cantera de su peso cuyo nivel
/// mejor le cuadra (sin pasarse por arriba). Devuelve cuántos se han movido.
/// Quita también las plazas de la Contender de [objetivos] y [niveles].
int sacarDeLaContender(List<Fighter> mundo,
    {required Map<String, int> objetivos, Map<String, double>? niveles, bool Function(League)? activa}) {
  final List<League> cantera = [
    for (final l in availableLeagues)
      if (ligaDeCanteraParaLaContender(l) && (activa == null || activa(l))) l,
  ];
  final Map<String, double> nivel = niveles ?? nivelesDeDivision(mundo);
  int movidos = 0;
  for (final f in mundo) {
    if (ligaDeEtiqueta(f.leagueTag) != 'DWC') continue;
    final double n = nivelDe(f);
    League? mejor;
    double mejorDistancia = double.infinity;
    for (final l in cantera) {
      final String k = '${l.acronym}|${f.weightClass}';
      if (!objetivos.containsKey(k)) continue;
      final double suya = nivel[k] ?? nivel[l.acronym] ?? 70;
      // Mejor una liga un poco por debajo que una por encima de su nivel.
      final double d = (suya - n).abs() + (suya > n ? (suya - n) : 0);
      if (d < mejorDistancia) {
        mejorDistancia = d;
        mejor = l;
      }
    }
    if (mejor == null) continue;
    f.leagueTag = etiquetaPrincipal(mejor.acronym);
    f.rank = 99;
    movidos++;
  }
  objetivos.removeWhere((k, _) => k.startsWith('DWC|'));
  niveles?.removeWhere((k, _) => k == 'DWC' || k.startsWith('DWC|'));
  return movidos;
}

/// Retirado notable, para que el mundo tenga memoria.
class LeyendaRetirada {
  final String nombre;
  final String record;
  final int edad;
  final int ano;
  final String liga;
  final bool fueCampeon;

  /// Lo que tenía al retirarse (`fortunaEstimada`): sigue en la lista de los
  /// más ricos y le rinde con los años. 0 en las partidas de antes.
  final int fortuna;

  LeyendaRetirada(this.nombre, this.record, this.edad, this.ano, this.liga,
      this.fueCampeon, {this.fortuna = 0});

  List<Object> toRow() => [nombre, record, edad, ano, liga, fueCampeon ? 1 : 0, fortuna];

  factory LeyendaRetirada.fromRow(List<dynamic> r) => LeyendaRetirada(
      r[0] as String, r[1] as String, r[2] as int, r[3] as int, r[4] as String,
      (r[5] as int) == 1,
      fortuna: r.length > 6 ? (r[6] as num).toInt() : 0);
}

/// Probabilidad de retirarse este año, entre 0 y 1.
///
/// Se calibra contra la realidad del deporte: la mayoría cuelga los guantes
/// entre los 33 y los 40, y por encima de los 42 solo quedan casos raros.
/// Si un campeón escucha ofertas de una liga mayor este año. El joven con
/// techo e invicto da el salto; el veterano asentado se queda a defender.
double probabilidadDeSaltoDeCampeon(Fighter f) {
  double p = f.age <= 25
      ? 0.40
      : f.age <= 28
          ? 0.28
          : f.age <= 31
              ? 0.15
              : 0.06;
  if (f.potentialCap - nivelDe(f) >= 6) p += 0.10;
  if (f.losses == 0 && f.wins >= 6) p += 0.08;
  return p.clamp(0.03, 0.55);
}

double probabilidadRetiro(Fighter f, {double mediaLiga = 0}) {
  final int e = f.age;
  // Con 45 ya no sigue nadie: salía gente de 49 peleando.
  if (e >= 45) return 1;
  // Aviso del jugador: "han pasado seis años y las ligas ya están casi
  // totalmente reemplazadas, sobre todo WOW; que vaya aún más lento". Medido
  // antes: en seis años se retiraba el 44% de la base, y en WOW el 36% de su
  // gente, con una edad mediana de 28. Ahora se retira mucho menos quien está
  // entre los 30 y los 35 (en el circuito español se pelea hasta pasados los
  // 35); los veteranos, como antes, que el jugador pidió que se fueran
  // retirando los más viejos.
  double p;
  if (e < 30) {
    p = 0.003;
  } else if (e < 33) {
    p = 0.008;
  } else if (e < 35) {
    p = 0.015;
  } else if (e == 35) {
    p = 0.08;
  } else if (e == 36) {
    p = 0.17;
  } else if (e == 37) {
    p = 0.27;
  } else if (e == 38) {
    p = 0.38;
  } else if (e == 39) {
    p = 0.5;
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
  // Con el cinturón se aguanta más: se retira quien lo pierde, no quien lo tiene.
  if (f.rank == 0) {
    p *= 0.45;
  } else if (f.rank <= 5) {
    p *= 0.75;
  }
  if (mediaLiga > 0 && nivelDe(f) < mediaLiga - 6) p *= 1.1;
  // Un veterano que ya no está al nivel de su liga cuelga los guantes.
  if (e >= 34 && mediaLiga > 0 && nivelDe(f) < mediaLiga - 2) p *= 1.3;
  // Quien pierde más de lo que gana deja de tener sitio en una liga con nombre
  // y deja el circuito (o pelea donde nadie lo apunta). En la vida real los
  // récords negativos casi no se ven en las plantillas: se van antes.
  final int t = f.wins + f.losses;
  if (t >= 6 && f.rank != 0) {
    final double pct = porcentajeDeVictorias(f);
    // Poco: lo que limpia las ligas son los cortes. Con más (+0,30 y +0,15)
    // se retiraban un 14% más al año y las plantillas no se reponían.
    if (pct < 0.4) {
      p += 0.10;
    } else if (pct < 0.5) {
      p += 0.04;
    }
  }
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

/// Techo máximo de cualquier peleador del mundo: el mejor de la historia ronda
/// los 95 de media (la UFA de hoy tiene su mejor en 94-96).
const int kTechoDelMundo = 96;

/// La proyección de un peleador de la base al nacer el mundo: hasta dónde
/// puede llegar todavía. El jugador (noviembre de 2026): "que los peleadores
/// tengan proyección, algunos más, otros menos, pero que vayan mejorando".
///
/// Se crece hasta los 29-31 años: un chaval de 21 tiene ocho años por delante
/// y uno de 30, poco más que oficio. Uno de cada veinticinco es una joya que
/// puede subir dos o tres puntos por año; uno de cada seis tiene techo alto; la
/// mitad crece a su ritmo, y el resto ya está cerca de lo que va a ser. Antes
/// todos tenían el mismo techo genérico de 84: los buenos no crecían nada y
/// los de abajo crecían todos igual.
void asignarProyeccion(Fighter f, Random rng) {
  final double nivel = nivelDe(f);
  final int e = f.age;
  final int anos = (29 - e).clamp(0, 12);
  // El perfil cuenta, como al ojear de verdad: quien ya está alto para su
  // edad y gana casi siempre tiene más papeletas de ser un gran prospecto; el
  // que lleva muchas derrotas, menos. Se adelanta la tirada (hasta 30 puntos).
  final double precoz = (nivel - (60 + (e - 20).clamp(0, 10) * 1.2)) / 2 +
      (f.wins + f.losses >= 3 ? (f.wins - f.losses * 2) / 2 : 0) +
      (f.losses == 0 && f.wins >= 5 ? 4 : 0);
  final int tirada = (rng.nextInt(100) - precoz.clamp(-15.0, 30.0)).round().clamp(0, 99);
  final double porAno = tirada < 4
      ? 2.0 + rng.nextDouble()
      : tirada < 20
          ? 1.2 + rng.nextDouble() * 0.7
          : tirada < 70
              ? 0.5 + rng.nextDouble() * 0.6
              : 0.1 + rng.nextDouble() * 0.4;
  double margen = anos * porAno;
  // De los 27 a los 31 todavía se gana oficio, aunque poco.
  if (e >= 27 && e <= 31) margen = max(margen, 0.3 + rng.nextDouble() * 1.2);
  f.potentialCap = (nivel + margen).round().clamp(nivel.round(), max(nivel.round(), kTechoDelMundo));
  // El talento acompaña al techo: quien tiene mucho margen aprende rápido.
  f.talent = (30 + porAno * 22 + rng.nextInt(10)).round().clamp(15, 97);
}
// Los prospectos señalados por el jugador (`kProspectosFijos`), en lib/prospectos.dart.
// fighter_database.dart, con la base: son datos, y retocar.py los renombra con ella.

/// La proyección de toda la base, la misma cada vez para cada peleador (la
/// semilla sale de su nombre).
void proyectarBase(List<Fighter> base) {
  // El listón de los prospectos: el nivel del 15.º mejor de la UFA en cada
  // peso, con ranking o sin él. Con el último del ranking se quedaban en
  // media tabla: en la UFA hay muchos sin puesto por encima de ese nivel.
  final Map<String, List<double>> niveles = {};
  for (final f in base) {
    if (ligaDeEtiqueta(f.leagueTag) == 'UFA') (niveles[f.weightClass] ??= []).add(nivelDe(f));
  }
  final Map<String, double> listonUfa = {
    for (final e in niveles.entries)
      e.key: (e.value..sort((a, b) => b.compareTo(a)))[min(14, e.value.length - 1)],
  };
  for (final f in base) {
    int h = 0x811c9dc5;
    for (final c in f.name.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0x7fffffff;
    }
    asignarProyeccion(f, Random(h));
    final int? prospecto = kProspectosFijos[f.name];
    final double? liston = listonUfa[f.weightClass];
    if (prospecto == null || liston == null) continue;
    final Random r = Random(h ^ 0x5bd1e995);
    final int techo = (liston + (prospecto == 2 ? 2 + r.nextInt(4) : r.nextInt(2) - 2)).round();
    f.potentialCap = max(f.potentialCap, min(techo, kTechoDelMundo));
    f.talent = max(f.talent, prospecto == 2 ? 88 + r.nextInt(8) : 76 + r.nextInt(6));
  }
}

/// Sube el nivel de [f] en [cuanto] puntos de media, repartidos entre los
/// ocho atributos que cuentan (más a los más flojos, como pasa al entrenar).
void _subirNivel(Fighter f, double cuanto, Random rng) {
  int puntos = (cuanto * 8).round();
  while (puntos > 0) {
    final List<(String, int)> stats = [
      ('striking', f.striking), ('grappling', f.grappling), ('submissions', f.submissions),
      ('takedownDefense', f.takedownDefense), ('power', f.power), ('cardio', f.cardio),
      ('chin', f.chin), ('fightIq', f.fightIq),
    ];
    // Una de cada dos veces, al más flojo de tres al azar; si no, a cualquiera.
    String elegido;
    if (rng.nextBool()) {
      final tres = [for (int i = 0; i < 3; i++) stats[rng.nextInt(8)]]..sort((a, b) => a.$2.compareTo(b.$2));
      elegido = tres.first.$1;
    } else {
      elegido = stats[rng.nextInt(8)].$1;
    }
    switch (elegido) {
      case 'striking': f.striking = min(99, f.striking + 1);
      case 'grappling': f.grappling = min(99, f.grappling + 1);
      case 'submissions': f.submissions = min(99, f.submissions + 1);
      case 'takedownDefense': f.takedownDefense = min(99, f.takedownDefense + 1);
      case 'power': f.power = min(99, f.power + 1);
      case 'cardio': f.cardio = min(99, f.cardio + 1);
      case 'chin': f.chin = min(99, f.chin + 1);
      default: f.fightIq = min(99, f.fightIq + 1);
    }
    puntos--;
  }
}

/// Un año de evolución: crecer hasta los 29-31 hacia su techo, poco a poco;
/// mantenerse, y caer desde los 33.
void evolucionar(Fighter f, Random rng) {
  final int e = f.age;
  final double nivel = nivelDe(f);
  // Los prospectos señalados (kProspectosFijos) siguen creciendo hasta los 33:
  // los de 29-31 no llegaban nunca a su techo.
  final bool prospecto = kProspectosFijos.containsKey(f.nombreOriginal ?? f.name);
  // Sin recorrido no se llega a la élite: un 6-0 no puede estar en 89.
  final double tope = f.wins + f.losses <= 6 ? min(f.potentialCap.toDouble(), 86.5) : f.potentialCap.toDouble();
  if ((e <= 31 || (prospecto && e <= 33)) && nivel < tope) {
    // Lo que sube en un año: más cuanto más joven y más margen le queda, y
    // nunca de golpe (como mucho cuatro puntos de media en un año). Antes
    // subía hasta cinco puntos en cada atributo cada año hasta los 26, y una
    // promesa con techo alto se plantaba en la élite con 4-1.
    final double margen = f.potentialCap - nivel;
    final double ritmo = prospecto
        ? (e <= 23 ? 0.40 : 0.32)
        : (e <= 23 ? 0.40 : (e <= 26 ? 0.32 : (e <= 29 ? 0.24 : 0.16)));
    final double sube = min(tope - nivel, (margen * ritmo * (0.7 + rng.nextDouble() * 0.6)).clamp(0.3, 4.0));
    _subirNivel(f, sube, rng);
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

/// Aviso del jugador: "los peleadores NPC pelean demasiado, sobre todo las
/// estrellas como Topuria; que peleen una vez al año las estrellas y dos o
/// tres los normales como mucho". En la UFC un campeón o un top 5 pelea una
/// vez al año, o poco más; el resto, dos o tres. Medido antes del arreglo:
/// Topuria (#1) peleaba 4,3 veces al año, porque era el aspirante de todas las
/// peleas por el título simuladas, y los campeones del peso del jugador,
/// hasta 5.
///
/// Estrella: campeón o top 5 de la UFA, o campeón de la PFC, la ONI o Rizen.
bool esEstrella(Fighter f) {
  final String? liga = ligaDeEtiqueta(f.leagueTag);
  if (liga == 'UFA') return f.rank >= 0 && f.rank <= 5;
  if (liga == 'PFC' || liga == 'ONI' || liga == 'RIZ') return f.rank == 0;
  return false;
}

/// Campeón o top 5 de su liga, sea la que sea: pelea menos y mejor elegido.
/// Aviso del jugador: "no es normal que en 2028 Mor Dieng esté 9-5": con tres
/// peleas al año, el top 5 de WOW hacía nueve en tres temporadas.
bool esDeArriba(Fighter f) => f.rank >= 0 && f.rank <= 5;

/// Peleas como mucho en un año natural.
int peleasMaximasAlAno(Fighter f) => esEstrella(f) ? 1 : (esDeArriba(f) ? 2 : 3);

/// Meses como mínimo entre una pelea y la siguiente.
int mesesEntrePeleas(Fighter f) {
  final int base = esEstrella(f) ? 10 : (esDeArriba(f) ? 5 : 3);
  final h = f.history;
  if (h.isEmpty) return base;
  // Tras perder por el título, medio año hasta volver.
  if (h.first.result == 'L' && h.first.porTitulo) return max(base, 6);
  // Tras caer por KO, la comisión le aparta: no vuelve antes de cuatro meses.
  if (h.first.result == 'L' && isKoMethod(h.first.method)) return max(base, 4);
  return base;
}

/// Si perdió una pelea por el título en los últimos doce meses: no repite
/// aspirante tan pronto.
bool perdioPorElTituloHacePoco(Fighter f, int ano, int mes) => f.history.any((r) =>
    r.porTitulo && r.result == 'L' && r.ano > 0 && (ano * 12 + mes) - (r.ano * 12 + r.mes) < 12);

/// Peleas de [f] en el año [ano], según su historial.
int peleasDelAno(Fighter f, int ano) => f.history.where((r) => r.ano == ano).length;

/// Como mucho en dos años seguidos, caigan como caigan.
int topeEnDosAnos(Fighter f) => peleasMaximasAlAno(f) * 2 + 1;

/// ¿Puede [f] pelear en [mes] de [ano]? No si ya ha hecho las de su año, ni si
/// su última pelea fue hace menos de lo que necesita para recuperarse.
bool puedePelear(Fighter f, int ano, int mes) {
  if (peleasDelAno(f, ano) >= peleasMaximasAlAno(f)) return false;
  // Por año natural se colaban: tres en 2026, tres en 2027 y dos antes de abril.
  if (f.history.where((r) => r.ano > 0 && (ano * 12 + mes) - (r.ano * 12 + r.mes) < 24).length >= topeEnDosAnos(f)) return false;
  if (f.history.isEmpty || f.history.first.ano == 0) return true;
  final ultima = f.history.first;
  return (ano * 12 + mes) - (ultima.ano * 12 + ultima.mes) >= mesesEntrePeleas(f);
}

/// En qué meses caben [n] peleas más en un año con peleas ya en [ocupados]:
/// lo más lejos posible de las demás. Antes iban siempre a los mismos meses y
/// había quien salía con dos peleas en junio (22-12-2026).
List<int> mesesLibres(List<int> ocupados, int n) {
  if (ocupados.isEmpty) return [for (int i = 0; i < n; i++) ((i + 1) * 12 ~/ (n + 1)).clamp(1, 12)];
  final List<int> todos = [...ocupados], nuevos = [];
  for (int i = 0; i < n; i++) {
    int mejor = 1, lejos = -1;
    for (int mes = 1; mes <= 12; mes++) {
      final int d = todos.map((x) => (x - mes).abs()).reduce(min);
      if (d > lejos) (mejor, lejos) = (mes, d);
    }
    todos.add(mejor);
    nuevos.add(mejor);
  }
  return nuevos..sort();
}

/// Las peleas del año de un peleador que no se simula pelea a pelea.
///
/// Aviso del jugador: "que se pueda ver el historial de peleas de cada
/// peleador". Antes solo subían las cifras del récord; ahora cada pelea queda
/// apuntada, contra alguien de su división. Completa hasta su objetivo del año
/// (una si es estrella; de una a tres si no), contando las que ya hizo en las
/// peleas de ranking o por el título de ese año.
void sumarPeleasDelAno(Fighter f, double mediaLiga, Random rng,
    {List<Fighter> rivales = const [], String liga = '', int ano = 0}) {
  final int objetivo = esEstrella(f) ? 1 : (esDeArriba(f) ? 1 + rng.nextInt(2) : 1 + rng.nextInt(3));
  int peleas = max(0, objetivo - (ano > 0 ? peleasDelAno(f, ano) : 0));
  if (ano > 0) peleas = min(peleas, max(0, topeEnDosAnos(f) - peleasDelAno(f, ano) - peleasDelAno(f, ano - 1)));
  // Los rivales sin él, sin copiar la división entera para cada peleador: se
  // salta su sitio al contar. Sale el mismo rival que con la lista copiada.
  final int suSitio = peleas > 0 ? rivales.indexWhere((r) => identical(r, f)) : -1;
  final int cuantos = rivales.length - (suSitio >= 0 ? 1 : 0);
  Fighter rivalNumero(int k) => rivales[suSitio >= 0 && k >= suSitio ? k + 1 : k];
  final double pBase = 0.5 + (nivelDe(f) - mediaLiga) * 0.03;
  final List<int> meses =
      mesesLibres([if (ano > 0) for (final r in f.history) if (r.ano == ano) r.mes], peleas);
  for (int i = 0; i < peleas; i++) {
    final double pGana = (pBase + colchonDeRecord(f.wins + f.losses)).clamp(0.2, 0.9);
    String resultado;
    String metodo;
    int asalto;
    // El rival primero: el método sale de los dos estilos (pelea_rapida.dart).
    // Antes, al ganar, de sus porcentajes; al perder, al azar.
    final Fighter? rival = cuantos <= 0 ? null : rivalNumero(rng.nextInt(cuantos));
    if (rng.nextDouble() < pGana) {
      f.wins++;
      f.winStreak++;
      resultado = 'W';
      (metodo, asalto) = rival == null ? metodoYAsalto(f, f, rng) : metodoYAsalto(f, rival, rng);
      if (metodo == 'KO') f.kos++;
      if (metodo == 'SUB') f.subs++;
    } else {
      f.losses++;
      f.winStreak = 0;
      resultado = 'L';
      (metodo, asalto) = rival == null ? metodoDeDerrota(f, rng) : metodoYAsalto(rival, f, rng);
      // Cada KO se queda en la barbilla, más pasados los treinta.
      if (isKoMethod(metodo) && rng.nextInt(100) < (f.age >= 30 ? 70 : 45)) f.chin = max(30, f.chin - 1);
    }
    if (rival != null && ano > 0) {
      anotarPelea(
          f,
          FightRecord(
            opponentName: rival.name,
            result: resultado,
            method: metodo,
            round: asalto,
            leagueName: liga,
            ano: ano,
            mes: meses[i],
          ));
    }
  }
}

/// Lo que se suma a la probabilidad de ganar en los primeros combates. Aviso
/// del jugador (diciembre de 2026): "la mayoría tienen récord regular incluso en
/// la UFC; que haya invictos, prospectos y de todo". En la vida real los
/// primeros rivales se eligen (debutantes, gente de relleno), y por eso los
/// prospectos llegan 8-0 o 10-1. Sin esto cada liga ganaba la mitad de sus
/// peleas y, en veinte años, la mediana de la UFA era 11-7.
double colchonDeRecord(int peleas) => peleas < 4 ? 0.18 : (peleas < 8 ? 0.10 : (peleas < 12 ? 0.04 : 0.0));

/// Parte de victorias de su carrera (1 sin peleas).
double porcentajeDeVictorias(Fighter f) {
  final int t = f.wins + f.losses;
  return t == 0 ? 1.0 : f.wins / t;
}

/// ¿Corta la UFA a [f]? Como la de verdad: más derrotas que victorias, tres
/// seguidas fuera del top 5, dos seguidas sin estar clasificado, o un récord
/// flojo (menos del 60%) fuera del top 15 tras una derrota. Aviso del jugador
/// (diciembre de 2026): "la mayoría tienen récord regular incluso en la UFC".
/// Antes solo se cortaba con más derrotas que victorias o tres seguidas, y
/// quedaban 11-11 en el top 8.
bool cortaLaUfa(Fighter f) {
  if (f.rank == 0) return false;
  final List<String> ultimas = [for (final r in f.history.take(3)) r.result];
  bool seguidas(int n) => ultimas.length >= n && ultimas.take(n).every((r) => r == 'L');
  final bool clasificado = f.rank >= 1 && f.rank <= 15;
  if (f.losses > f.wins) return true;
  if (f.rank > 5 && seguidas(3)) return true;
  if (!clasificado && seguidas(2)) return true;
  if (!clasificado && ultimas.isNotEmpty && ultimas.first == 'L' && porcentajeDeVictorias(f) < 0.6) return true;
  // Del 6 al 15 se aguanta más, pero no con un récord que no es de la élite.
  if (f.rank > 5 && porcentajeDeVictorias(f) < 0.55 && ultimas.where((r) => r == 'L').length >= 2) return true;
  return false;
}

/// ¿Deja ir una liga con nombre que no es la UFA a [f]?
bool cortaUnaGrande(Fighter f) {
  if (f.rank == 0 || (f.rank >= 1 && f.rank <= 5)) return false;
  final List<String> ultimas = [for (final r in f.history.take(3)) r.result];
  // Un récord claramente negativo: un 5-6 aún se queda (RIZIN, la KSW o la
  // ONE aguantan a sus veteranos más que la UFC).
  if (f.losses > f.wins + 1) return true;
  return f.rank > 10 && ultimas.length == 3 && ultimas.every((r) => r == 'L');
}

/// El récord con el que se ficha en [liga]: la UFA quiere el doble de
/// victorias que derrotas (los que llegan suelen traer 8-1, 10-3 o 12-4); las
/// grandes, un 60%; las demás, no perder más de lo que se gana.
bool recordParaFichar(Fighter f, League liga) {
  final double pct = porcentajeDeVictorias(f);
  if (liga.acronym == 'UFA') return f.wins >= 2 * f.losses;
  if (liga.prestige >= 75) return pct >= 0.6;
  return f.losses <= f.wins;
}

/// Simula un año entero sobre [mundo], que se modifica en el sitio.
///
/// [intocables] son los nombres que no se tocan (el jugador y sus rivales
/// firmados). [rangoJugador] reserva su puesto en [ligaJugador]: el top 15 se
/// recalcula alrededor de él, nunca lo mueve.
///
/// [sinRelleno]: cumplen años y evolucionan, pero sus peleas las lleva el
/// jugador (su establo entrenando, su promotora): el año no les inventa otras.
/// [atados]: tienen pelea con fecha o contrato con la promotora del jugador:
/// ni cambian de liga, ni van a la Contender, ni se retiran este año.
BalanceAnual simularAno({
  required List<Fighter> mundo,
  required Map<String, int> objetivos,
  required Set<String> intocables,
  required Set<String> yaRegistradosFuera,
  Set<String> sinRelleno = const {},
  Set<String> atados = const {},
  required Random rng,
  String? ligaJugador,
  String? pesoJugador,
  int? rangoJugador,
  Map<String, int> rangosReservados = const {},
  Map<String, double>? nivelesBase,
  int ano = 0,
  // Lo que cada promotora ve en alguien, y lo que puede gastarse (1: lo suyo).
  double Function(League, Fighter)? gusto,
  Map<String, double> bolsillo = const {},
  // Los que ya habían decidido dejarlo este año, y alguien lo contó.
  Set<int> loDejan = const {},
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
  final List<Fighter> retirados = [];
  for (final f in mundo) {
    if (intocables.contains(f.name)) continue;
    final String? a = ligaDeEtiqueta(f.leagueTag);
    final double m = media[a] ?? 70;
    f.age++;
    evolucionar(f, rng);
    // El cierre de año completa las peleas de cada uno hasta su objetivo,
    // contando las que ya hizo (el top 10 de la división del jugador pelea
    // durante el año, y los campeones defienden). Antes el top 10 se saltaba y
    // el campeón no: sumaba sus defensas y otras tres, y llegaba a cinco.
    // Solo en su división (alguien recién llegado a una categoría vacía): el
    // rival sale de su peso en otra liga, para que la pelea quede apuntada.
    final List<Fighter> suyos = division['${f.leagueTag}|${f.weightClass}'] ?? const [];
    if (!sinRelleno.contains(f.name)) {
      sumarPeleasDelAno(f, m, rng,
          rivales: suyos.length > 1 ? suyos : (porPeso[f.weightClass] ?? const []),
          liga: nombreLiga[a] ?? '',
          ano: ano);
    }
    if (!atados.contains(f.name) && (rng.nextDouble() < probabilidadRetiro(f, mediaLiga: m) || loDejan.contains(f.id))) {
      retirados.add(f);
    }
  }
  // Con un conjunto: con la lista se miraba cada uno contra todos los retirados.
  final Set<Fighter> fuera = retirados.toSet();
  mundo.removeWhere(fuera.contains);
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
    if (intocables.contains(f.name) || atados.contains(f.name)) continue;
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

  // 4·0. La UFA corta a quien acumula derrotas: más derrotas que victorias en
  //      su carrera, o tres seguidas fuera del top 5. Aviso del jugador: "en la
  //      UFC se ven récords de NPC y de peleadores reales en negativo, eso no
  //      puede ser, no se ve nunca; que los echen a otras compañías y vengan
  //      otros". Van a la siguiente liga con su peso; sus huecos los cubren los
  //      fichajes de abajo.
  final int iUfa = escalera.indexWhere((l) => l.acronym == 'UFA');

  if (iUfa > 0) {
    for (final e in porDivision.entries) {
      if (!e.key.startsWith('UFA|')) continue;
      final String peso = e.key.substring(4);
      final destino = bajarA(iUfa, peso);
      if (destino == null) continue;
      // Los cortados se reparten entre las grandes de debajo, como los de la
      // UFC entre la PFL, la ONE, la KSW u Oktagon. Todos a la de su región (la
      // PFC) la llenaban de gente de la UFA: subía casi cuatro puntos en veinte
      // años.
      final List<League> salidas = [
        for (int j = iUfa - 1; j >= 0; j--)
          if (escalera[j].prestige >= 60 && objetivos.containsKey('${escalera[j].acronym}|$peso')) escalera[j],
      ];
      for (final f in e.value) {
        if (yaMovidos.contains(f) || f.rank == 0) continue;
        if (cortaLaUfa(f)) {
          mover(f, salidas.isEmpty ? destino : salidas[rng.nextInt(salidas.length)]);
          balance.cortadosUfa.add(f);
        }
      }
    }
  }

  // 4·1. Las demás ligas con nombre (de Shoto Pro a la PFC) también dejan ir a
  //      quien pierde claramente más de lo que gana (dos derrotas más que
  //      victorias) o encadena tres derrotas fuera de su
  //      top 10. Antes solo bajaba quien perdía nivel, y en veinte años el 41%
  //      de la PFC tenía récord negativo. Las de debajo (la AFL, WOW...) son las
  //      de quien empieza o se busca la vida: ahí se queda todo el mundo.
  for (int i = escalera.length - 1; i >= 1; i--) {
    final liga = escalera[i];
    if (liga.acronym == 'UFA' || liga.prestige < 28) continue;
    for (final tag in kEtiquetasPorLiga[liga.acronym] ?? [liga.acronym]) {
      for (final e in porDivision.entries) {
        if (!e.key.startsWith('$tag|')) continue;
        final String peso = e.key.substring(tag.length + 1);
        final destino = bajarA(i, peso);
        if (destino == null) continue;
        // Una división corta se queda con quien tiene: no se despide a nadie
        // por debajo de su plantilla (los pesados de la KSV se quedaban en 21).
        int quedan = e.value.where((f) => f.rank != 0 && !yaMovidos.contains(f)).length;
        final int objetivo = objetivos['${liga.acronym}|$peso'] ?? 0;
        for (final f in e.value) {
          if (quedan <= objetivo) break;
          if (yaMovidos.contains(f) || f.rank == 0) continue;
          if (cortaUnaGrande(f)) {
            mover(f, destino);
            quedan--;
          }
        }
      }
    }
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
          // La mitad que antes (30%): también vaciaba las ligas poco a poco.
          if (nivelDe(f) < mArriba - 9 && rng.nextInt(100) < 15) mover(f, abajo);
        }
      }
    }
  }

  // 4b. Fichajes: de arriba abajo, para que un mismo peleador no suba dos veces.
  //
  // Aviso del jugador: "al final de todos los años los campeones se van muchas
  // veces y queda vacante el título; algunos se irán, o a lo mejor un #5 que
  // es promesa y joven". Medido antes: el 35% de los campeones se iba fichado
  // cada año. Ahora cada campeón decide una vez al año si escucha ofertas,
  // según su edad, su techo y si llega invicto (probabilidadDeSaltoDeCampeon).
  final Set<Fighter> campeonesQueSeQuedan = {
    for (final f in mundo)
      if (f.rank == 0 && rng.nextDouble() >= probabilidadDeSaltoDeCampeon(f)) f,
  };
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
  // Hecho una vez por etiqueta y peso: se pregunta por cada candidato de cada
  // división, y montar el texto cada vez era lo que más tardaba de los fichajes.
  final Map<String, Map<String, String>> origenes = {};
  String origenDe(Fighter f) =>
      (origenes[f.leagueTag] ??= {})[f.weightClass] ??= '${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}';
  // Cuántos pueden salir aún de la división de f este año. El tope se cuenta
  // también con los que ya van en la lista de esta ronda: antes solo se miraba
  // al hacer la lista, y la ACL se llevaba once del wélter de AMK en un año.
  // Lo mismo si se ficha lejos: con un tope mayor WOW perdía a dos tercios de
  // su gente en seis años, y el jugador ya pidió que las ligas se renueven
  // poco a poco.
  //
  // El tope es uno de cada doce al año (al menos uno). Medido (diciembre de
  // 2026): con el de antes (uno, dos o tres) las grandes necesitaban unos 65
  // fichajes por peso y año y las regionales solo daban 30; el resto eran
  // inventados, y sin ellos Cage Warlords caía de 461 a 171 en veinte años.
  // porDivision no cambia durante el mercado: el tope de cada división tampoco.
  final Map<String, Map<String, int>> topes = {};
  int topeDeSalidas(Fighter f) => (topes[f.leagueTag] ??= {})[f.weightClass] ??=
      max(1, (porDivision['${f.leagueTag}|${f.weightClass}']?.length ?? 0) ~/ 12);

  // De una liga sin nombre (la AFL, WOW), las grandes se llevan uno por peso y
  // año: el resto de su cupo es para su liga natural (de la AFL a WOW). Las
  // grandes se miran primero, y se llevaban el cupo entero: a WOW le llegaban
  // de la AFL 20 peleadores reales en seis años en vez de 100. Con todas las
  // regionales, las grandes medianas (Cage Warlords, Oktagen) se quedaban sin
  // cantera y caían a menos de la mitad.
  final Map<String, int> saltosArriba = {};
  bool deRegional(Fighter f) => (ligaPorAcronimo[ligaDeEtiqueta(f.leagueTag)]?.prestige ?? 0) < 28;

  bool puedeSalir(Fighter f, List<Fighter> yaElegidos, {bool aUnaGrande = false}) {
    final String o = origenDe(f);
    final int yaVan = yaElegidos.where((g) => origenDe(g) == o).length;
    if (aUnaGrande && deRegional(f) && (saltosArriba[o] ?? 0) + yaVan >= 1) return false;
    return (salidas[o] ?? 0) + yaVan < topeDeSalidas(f);
  }

  // 4·C. La Contender del año: los que se la han ganado, y el que gana, a la
  //      UFA si su liga aún puede soltarlo este año (como en la de verdad, no
  //      todos los ganadores firman). Antes de los fichajes, que ya cuentan
  //      con ellos.
  final League? ufa = ligaPorAcronimo['UFA'];
  if (ufa != null) {
    final noches = temporadaDeLaContender(
      mundo: [for (final f in mundo) if (!yaMovidos.contains(f)) f],
      pesosConUfa: {
        for (final k in objetivos.keys)
          if (k.startsWith('UFA|')) k.substring(4),
      },
      intocables: {...intocables, ...atados},
      rng: rng,
      ano: ano,
    );
    for (final c in noches) {
      final Fighter? g = (porPeso[c.peso] ?? const <Fighter>[]).where((f) => f.name == c.ganador).firstOrNull;
      if (g == null || yaMovidos.contains(g) || !puedeSalir(g, const [], aUnaGrande: true)) {
        balance.contender.add(c.sinContrato());
        continue;
      }
      final String o = origenDe(g);
      salidas[o] = (salidas[o] ?? 0) + 1;
      if (deRegional(g)) saltosArriba[o] = (saltosArriba[o] ?? 0) + 1;
      cuenta[o] = (cuenta[o] ?? 1) - 1;
      cuenta['UFA|${c.peso}'] = (cuenta['UFA|${c.peso}'] ?? 0) + 1;
      mover(g, ufa, fichaje: true);
      balance.contender.add(c);
    }
  }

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
      // Las grandes ya no se rellenan con inventados: todo lo que pierden
      // (retiradas, cortes, bajadas) lo reponen fichando. La UFC de verdad
      // ficha más de cien peleadores al año; con siete por peso la UFA pasaba
      // de 664 a 315 en veinte años.
      final int tope = esLigaDeEntrada(liga)
          ? max(5, objetivos[clave]! ~/ 12)
          : max(esUfa ? 12 : 8, objetivos[clave]! ~/ 6);
      final double puede = bolsillo[liga.acronym] ?? 1;
      final int huecos = (objetivos[clave]! - (cuenta[clave] ?? 0)).clamp(0, max(3, (tope * puede).round()));

      // Se ficha de los cuatro escalones de debajo; las grandes, de cualquier
      // liga con nombre. Nadie salta de la liga de debut a la élite.
      //
      // Una liga regional solo ficha en su región: la AFL es la cantera de WOW,
      // y un español de la AFL no acababa en la liga africana. Y una
      // internacional ficha al campeón y al top 5 de cualquier regional, aunque
      // esté lejos en la escalera: sin eso WOW era un callejón sin salida, nadie
      // que llegaba allí subía nunca. El listón de nivel es el mismo.
      final bool regional = esLigaDeEntrada(liga);
      final List<Fighter> candidatos = [];
      for (int j = i - 1; j >= 0; j--) {
        if (regional && escalera[j].region != liga.region) continue;
        final bool cerca = j >= i - 4 || regional;
        final bool deNombre = liga.prestige >= 75 && escalera[j].prestige >= 28;
        final bool saltoRegional = !regional && esLigaDeEntrada(escalera[j]);
        if (!cerca && !deNombre && !saltoRegional) continue;
        // Entre ligas de nivel parecido (Oktagen, Cage Warlords, M-2...) no se
        // asciende: solo se mueve quien destaca. Si no, se fichaban unas a
        // otras a la gente de media tabla y nadie duraba en su liga.
        final bool parecida = (media[liga.acronym] ?? 0) - (media[escalera[j].acronym] ?? 0) < 2;
        for (final tag in kEtiquetasPorLiga[escalera[j].acronym] ?? [escalera[j].acronym]) {
          for (final f in porDivision['$tag|$peso'] ?? const <Fighter>[]) {
            if (yaMovidos.contains(f) || f.age > 33 || campeonesQueSeQuedan.contains(f)) continue;
            // La UFA y las grandes miran el récord, no solo el nivel.
            if (!recordParaFichar(f, liga)) continue;
            if (!cerca && !deNombre && f.rank > 5) continue;
            if (parecida && nivelDe(f) < nivel + 1) continue;
            if (!puedeSalir(f, const [], aUnaGrande: !regional)) continue;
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

      // Una promesa joven del top 5 vale por lo que puede llegar a ser.
      double promesa(Fighter f) =>
          f.age <= 26 && f.rank >= 1 && f.rank <= 5 ? ((f.potentialCap - nivelDe(f)) / 4).clamp(0.0, 3.0) : 0.0;

      double atractivo(Fighter f) =>
          nivelDe(f) +
          (f.rank == 0 ? 3 : (f.rank >= 1 && f.rank <= 5 ? 1.5 : 0)) +
          promesa(f) +
          (f.losses == 0 && f.wins >= 5 ? 2 : 0) +
          (f.age <= 25 ? 1 : 0) +
          (regionDe(f) == liga.region ? 2 : (_mismoContinente(regionDe(f), liga.region) ? 1 : 0)) +
          cantera(f) +
          // Un 12-1 antes que un 15-8 del mismo nivel.
          (regional ? 0 : ((porcentajeDeVictorias(f) - 0.72) * 10).clamp(-3.0, 3.0)) +
          // Los de la base (gente real) antes que los creados por el juego.
          (f.creado ? 0 : 1.5) +
          (gusto?.call(liga, f) ?? 0);
      // Cada uno se valora una vez, no en cada comparación: el orden es el mismo.
      final Map<Fighter, double> valor = {for (final f in candidatos) f: atractivo(f)};
      candidatos.sort((a, b) => valor[b]!.compareTo(valor[a]!));

      // Primero quien llega al nivel; si faltan, quien se queda a poco. Si
      // aun así no hay, en las grandes la división espera: nada de inventarse a
      // nadie arriba. En las regionales debuta alguien nuevo (paso 5).
      final List<Fighter> fichados = [];
      // La UFA no tiene a quién más recurrir: acepta a quien se quede a nueve.
      // Las demás, a seis solo si no han perdido nivel: si lo han perdido, el
      // hueco lo cubre un fichaje de fuera, que llega con el nivel corregido.
      //
      // Aviso del jugador: "han pasado seis años y las ligas ya están casi
      // totalmente reemplazadas, sobre todo WOW". Una regional cubre sus
      // huecos con su cantera aunque se quede a nueve, como la UFA: WOW, con
      // los profesionales de la AFL, que son gente real; antes no le llegaban
      // y los huecos se tapaban con promesas inventadas.
      final List<double> umbrales = esUfa || regional
          ? [3.0, 6.0, 9.0]
          : (hoy >= nivel - 0.5 ? [3.0, 6.0] : [3.0]);
      for (final umbral in umbrales) {
        for (final f in candidatos) {
          if (fichados.length >= huecos) break;
          if (fichados.contains(f) || nivelDe(f) + (cantera(f) > 0 ? 3 : 0) < nivel - umbral) continue;
          if (!puedeSalir(f, fichados, aUnaGrande: !regional)) continue;
          fichados.add(f);
        }
      }
      // Si con los de cerca no llega, se mira en cualquier liga de debajo, de
      // cualquier región: la UFC ficha en Brasil, en Rusia o en Japón. Antes
      // esos huecos los tapaba un inventado con carrera ("fichaje de fuera").
      // Solo las grandes: una regional ficha en su región. Y nunca de una liga
      // sin nombre (WOW, la AFL): de esas ya se ficha a su top 5 arriba; si no,
      // las grandes se llevaban el cupo de salidas de la AFL y WOW se quedaba
      // sin su cantera.
      if (!regional && fichados.length < huecos) {
        final Set<Fighter> vistos = {...candidatos};
        final List<Fighter> lejos = [];
        for (int j = i - 1; j >= 0; j--) {
          if (escalera[j].prestige < 28) continue;
          for (final tag in kEtiquetasPorLiga[escalera[j].acronym] ?? [escalera[j].acronym]) {
            for (final f in porDivision['$tag|$peso'] ?? const <Fighter>[]) {
              if (vistos.contains(f) || yaMovidos.contains(f) || f.age > 33 || campeonesQueSeQuedan.contains(f)) continue;
              if (!recordParaFichar(f, liga)) continue;
              if (!puedeSalir(f, const [], aUnaGrande: true)) continue;
              lejos.add(f);
            }
          }
        }
        final Map<Fighter, double> valorLejos = {for (final f in lejos) f: atractivo(f)};
        lejos.sort((a, b) => valorLejos[b]!.compareTo(valorLejos[a]!));
        for (final umbral in [3.0, 6.0, 9.0]) {
          for (final f in lejos) {
            if (fichados.length >= huecos) break;
            if (fichados.contains(f) || nivelDe(f) < nivel - umbral) continue;
            if (!puedeSalir(f, fichados, aUnaGrande: true)) continue;
            fichados.add(f);
          }
        }
      }
      // Una estrella se ficha aunque no haya hueco, y sale el peor de la casa.
      final List<Fighter> estrellas =
          candidatos.where((f) => !fichados.contains(f) && nivelDe(f) >= nivel + 1.5).toList();
      if (estrellas.isNotEmpty && rng.nextInt(100) < 35 * puede) {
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
        if (!regional && deRegional(f)) saltosArriba[origenDe(f)] = (saltosArriba[origenDe(f)] ?? 0) + 1;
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
    if (esLigaDeEntrada(liga)) {
      for (int n = 0; n < faltan; n++) {
        final nuevo = nuevaPromesa(
            liga, partes[1], nivelDeEntrada(clave), rng, usados);
        mundo.add(nuevo);
        balance.debutantes.add(nuevo);
      }
    } else {
      // Las grandes (la UFA incluida) se llenan fichando de las ligas de
      // debajo (paso 4b), y nunca se crea a nadie en ellas. El jugador
      // (diciembre de 2026): "que se vayan creando en ligas menores y vayan
      // ascendiendo a las mayores, que empiecen de 0 y vayan escalando". Antes
      // llegaba un "fichaje de fuera" inventado con carrera si la división
      // bajaba de su mínimo.
      //
      // Si aun así falta gente, se busca en cualquier liga con nombre de
      // debajo, aunque se quede a cinco del nivel (a diez y en cualquier liga,
      // si la división baja de su mínimo). Solo de divisiones que no se quedan
      // cortas, y nunca a un campeón. Lo mismo si la división cae del 88% de su
      // plantilla: las grandes medianas (Oktagen) fichan después de las de
      // arriba y se quedaban con las sobras.
      final int bajoMinimo0 = minimoDePlantilla(clave) - (cuenta[clave] ?? 0);
      int bajoMinimo = max(bajoMinimo0, (objetivo * 0.88).ceil() - (cuenta[clave] ?? 0));
      if (bajoMinimo > 0) {
        final int iLiga = escalera.indexWhere((l) => l.acronym == liga.acronym);
        final bool urge = bajoMinimo0 > 0;
        final double liston = nivelDeEntrada(clave) - (urge ? 10 : 5);
        final List<Fighter> reales = [
          for (int j = iLiga - 1; j >= 0; j--)
            if (escalera[j].prestige >= (urge ? 12 : 28))
              for (final tag in kEtiquetasPorLiga[escalera[j].acronym] ?? [escalera[j].acronym])
                for (final f in porDivision['$tag|${partes[1]}'] ?? const <Fighter>[])
                  if (!yaMovidos.contains(f) && f.rank != 0 && f.age <= 33 && recordParaFichar(f, liga) &&
                      nivelDe(f) >= liston &&
                      (cuenta[origenDe(f)] ?? 0) > (objetivos[origenDe(f)] ?? 0) * 0.85)
                    f,
        ]..sort((a, b) => (nivelDe(b) + (b.creado ? 0 : 1.5)).compareTo(nivelDe(a) + (a.creado ? 0 : 1.5)));
        for (final f in reales) {
          if (bajoMinimo <= 0) break;
          if ((cuenta[origenDe(f)] ?? 0) <= (objetivos[origenDe(f)] ?? 0) * 0.85) continue;
          cuenta[origenDe(f)] = (cuenta[origenDe(f)] ?? 1) - 1;
          cuenta[clave] = (cuenta[clave] ?? 0) + 1;
          mover(f, liga, fichaje: true);
          bajoMinimo--;
        }
      }
    }
  });

  // 6. Top 15: rinde el nivel, con la inercia de quien ya estaba arriba. En
  //    la UFA, además, hace falta recorrido (`mejorPuestoEnLaUfa`).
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
    final int reservado = (esLaDelJugador ? rangoJugador : rangosReservados[clave]) ?? -1;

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
    final bool ufa = partes[0] == 'UFA';
    int puesto = 1;
    while (candidatos.isNotEmpty) {
      while (puesto == reservado || firmados.contains(puesto)) {
        puesto++;
      }
      // El mejor de los que pueden estar en este puesto; si no hay ninguno con
      // recorrido, el mejor sin más.
      int i = ufa ? candidatos.indexWhere((f) => mejorPuestoEnLaUfa(f.wins) <= puesto) : 0;
      if (i < 0) i = 0;
      final f = candidatos.removeAt(i);
      f.rank = puesto <= 15 ? puesto : 99;
      puesto++;
    }
  });

  return balance;
}

/// El mejor puesto del top 15 de la UFA al que llega quien tiene [victorias]
/// en su carrera (y, si se sabe, [victoriasEnLaUfa]). Aviso del jugador: "no
/// es normal que el número 3 de la UFC tenga 4-1". En la UFC de verdad el top
/// 5 lo ocupa gente con diez victorias o más (el que menos, Josh Hokit, 10-0)
/// y el top 10, con ocho; del 11 al 15 entra quien despunta (Brando Peričić,
/// 7-1). El jugador necesita, además, haber ganado allí: tres victorias para el
/// top 5, dos para el top 10. Solo la UFA: en la ONE o Rizen hay clasificados
/// con cinco o seis victorias, como en las de verdad.
int mejorPuestoEnLaUfa(int victorias, {int? victoriasEnLaUfa}) {
  final int enLaUfa = victoriasEnLaUfa ?? 99;
  if (victorias >= 10 && enLaUfa >= 3) return 1;
  if (victorias >= 8 && enLaUfa >= 2) return 6;
  return 11;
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
    // La Contender no tiene plantilla: es una noche a la que se llega por méritos.
    if (a == null || a == 'DWC') continue;
    final k = '$a|${f.weightClass}';
    out[k] = (out[k] ?? 0) + 1;
  }
  return out.map((k, v) => MapEntry(k, max(v, minimoDePlantilla(k))));
}

/// El mínimo de una división (`ACR|peso`). La Contender es una prueba de una
/// noche, no una liga con plantilla: se queda como está.
int minimoDePlantilla(String division) {
  final String acr = division.split('|').first;
  if (acr == 'UFA' || acr == 'DWC') return kPlantillaMinimaUfa;
  // Las grandes, como la UFA: a ellas se llega fichado de otra liga, y su
  // plantilla es la de la base. El jugador (diciembre de 2026): "que todos los
  // que lleguen a la UFC y a las ligas grandes vengan de otras y no sean
  // inventados". Antes se rellenaban hasta 50 por peso: unos 1.300 inventados
  // con carrera en las grandes al nacer el mundo (329 en la M-2, 172 en Rizen).
  final League? liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
  if (liga != null && !esLigaDeEntrada(liga)) return kPlantillaMinimaUfa;
  if (kLigasDeNoviembre.contains(acr)) return kPlantillaMinimaNuevas;
  return kPlantillaMinima;
}

/// Las promotoras creadas en noviembre de 2026 con la gente de Fight Matrix.
const Set<String> kLigasDeNoviembre = {'MPL', 'ALP', 'NZF', 'SHB', 'OCG', 'OPF', 'CFF', 'PNK', 'ARS', 'RCH', 'BCF'};

/// Su plantilla mínima: 30, no 50. Con 50 se llenaban de inventados, y el
/// jugador las pidió para meter peleadores reales.
const int kPlantillaMinimaNuevas = 30;

/// Lleva cada división hasta su objetivo con peleadores que ya tienen carrera:
/// lo que tendría una liga real, no una hornada de debutantes. Se usa al crear
/// el mundo y al cargar una partida de antes del mínimo nuevo; durante el
/// juego las divisiones se mantienen con las promesas y los fichajes del año.
/// Devuelve cuántos ha añadido o ascendido.
int rellenarPlantillasDelMundo(List<Fighter> mundo, Map<String, int> objetivos, Random rng,
    {Map<String, double>? nivelesBase, Set<String> intocables = const {}, Set<String> ocupados = const {}}) {
  final Map<String, int> cuenta = {};
  final Set<String> usados = {...ocupados, ...mundo.map((f) => f.name)};
  for (final f in mundo) {
    final String? a = ligaDeEtiqueta(f.leagueTag);
    if (a == null) continue;
    final k = '$a|${f.weightClass}';
    cuenta[k] = (cuenta[k] ?? 0) + 1;
  }
  final niveles = nivelesBase ?? nivelesDeDivision(mundo);
  final ligaPorAcronimo = {for (final l in availableLeagues) l.acronym: l};

  // Las grandes no se rellenan con creados: una división con menos de 18
  // reales (la M-2, el pesado de Oni) asciende a los mejores sin puesto de las
  // ligas de debajo, de arriba abajo; y las de debajo se rellenan luego. El
  // jugador: "que se creen en ligas menores y vayan ascendiendo a mayores".
  bool esGrande(String acr) {
    final League? l = ligaPorAcronimo[acr];
    return l != null && acr != 'UFA' && acr != 'DWC' && !esLigaDeEntrada(l);
  }

  final List<String> grandes = objetivos.keys.where((k) => esGrande(k.split('|').first)).toList()
    ..sort((a, b) =>
        ligaPorAcronimo[b.split('|').first]!.prestige.compareTo(ligaPorAcronimo[a.split('|').first]!.prestige));
  int n = 0; // creados y ascendidos: lo que cambia en el mundo
  for (final clave in grandes) {
    final partes = clave.split('|');
    final League liga = ligaPorAcronimo[partes[0]]!;
    int falta = min(objetivos[clave]!, kPlantillaMinimaUfa) - (cuenta[clave] ?? 0);
    if (falta <= 0) continue;
    String origen(Fighter f) => '${ligaDeEtiqueta(f.leagueTag)}|${f.weightClass}';
    final List<Fighter> candidatos = mundo.where((f) {
      if (f.weightClass != partes[1] || intocables.contains(f.name)) return false;
      if ((f.rank >= 1 && f.rank <= 15) || f.rank == 0 || f.age > 34 || f.wins < f.losses) return false;
      final League? o = ligaPorAcronimo[ligaDeEtiqueta(f.leagueTag)];
      return o != null && o.acronym != 'DWC' && o.prestige < liga.prestige;
    }).toList()
      ..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
    for (final f in candidatos) {
      if (falta <= 0) break;
      final String o = origen(f);
      // De otra grande, solo si no la deja por debajo de su mínimo.
      if (esGrande(o.split('|').first) && (cuenta[o] ?? 0) <= kPlantillaMinimaUfa) continue;
      cuenta[o] = (cuenta[o] ?? 1) - 1;
      cuenta[clave] = (cuenta[clave] ?? 0) + 1;
      f
        ..leagueTag = etiquetaPrincipal(liga.acronym)
        ..rank = 99;
      falta--;
      n++;
    }
  }

  objetivos.forEach((clave, objetivo) {
    final partes = clave.split('|');
    final League? liga = ligaPorAcronimo[partes[0]];
    if (liga == null || liga.acronym == 'UFA' || liga.acronym == 'DWC') return;
    // En las grandes no se crea a nadie (ver arriba).
    if (!esLigaDeEntrada(liga)) return;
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
