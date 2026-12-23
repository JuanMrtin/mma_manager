// Los Eternos: el muro de las promotoras y el del MMA entero. Quien entra se
// queda, aunque la promotora cierre. No es tu salón de la fama (el de tus
// carreras, lib/salon_de_la_fama.dart): este es del mundo, y te votan otros.
//
//   · Haber sido campeón no basta. Cada muro mira lo suyo: unos cuentan
//     cinturones, otros la gente que llenaba el pabellón o lo que hiciste por
//     los demás. Se puede estar en uno y no en otro.
//   · Se vota una vez al año, tras unos años sin pelear. Cada votante es de una
//     manera y se equivoca a la suya; hay quien entra al sexto intento.
//   · Quien se queda sin votos varias veces sale de la lista. Quien no era
//     campeón también entra, si dejó algo.
//   · El muro empieza vacío: antes de la partida no se inventa a nadie.
//
// Sin interfaz (test/historia_partida_test.dart).
import 'dart:math';

/// El del MMA entero, que votan periodistas de todas partes.
const String kMuroDelMma = 'MMA';

/// Desde qué prestigio una promotora tiene muro propio.
const int kPrestigioConMuro = 55;

/// Los que votan, y cuántos dicen que sí para entrar (de cada 100).
const int kVotantes = 40, kCorteDeEntrada = 65;

/// Con menos de esto, varios años seguidos, se sale de la lista.
const int kMinimoParaSeguir = 12, kAnosSinVotos = 3;

/// Años en la lista, como mucho; y candidatos a la vez en cada muro.
const int kAnosDeCandidato = 12, kCandidatosPorMuro = 14;

/// El mes de la lista, el de la votación y el de la noche.
const int kMesDeLaLista = 3, kMesDelVoto = 6, kMesDeLaNoche = 7;

/// Qué miran.
enum Criterio { titulos, defensas, rivales, longevidad, publico, finales, ensenar, casa }

String razonDe(Criterio c) => switch (c) {
      Criterio.titulos => 'Los cinturones que ganó',
      Criterio.defensas => 'Las veces que lo defendió',
      Criterio.rivales => 'A quién ganó',
      Criterio.longevidad => 'Los años que aguantó arriba',
      Criterio.publico => 'La gente que movía',
      Criterio.finales => 'Cómo acababa las peleas',
      Criterio.ensenar => 'Lo que enseñó después',
      Criterio.casa => 'Lo que fue para la casa',
    };

/// Lo que alguien dejó hecho, cada cosa de 0 a 100. Una foto del día que se
/// retira; lo que hace después (enseñar) se pone al día cada año.
class Meritos {
  final Map<Criterio, int> v;
  const Meritos(this.v);

  int operator [](Criterio c) => v[c] ?? 0;
  Meritos con(Criterio c, int n) => Meritos({...v, c: n.clamp(0, 100)});

  List<int> toRow() => [for (final c in Criterio.values) this[c]];
  static Meritos fromRow(Object? r) => Meritos({
        if (r is List)
          for (int i = 0; i < r.length && i < Criterio.values.length; i++)
            if (r[i] is num) Criterio.values[i]: (r[i] as num).toInt(),
      });
}

/// Un muro.
class Muro {
  final String org;

  /// Lo que pesa cada cosa aquí (suman 100).
  final Map<Criterio, int> pesos;

  /// Años sin pelear para que te miren, y sitios por año.
  final int espera, plazas;

  /// El primer año en que se votó (0: aún no).
  int desde;

  /// La promotora cerró: los nombres se quedan, ya no entra nadie.
  int cerrado;

  Muro(this.org, {required this.pesos, this.espera = 2, this.plazas = 2, this.desde = 0, this.cerrado = 0});

  List<Object> toRow() => [org, [for (final c in Criterio.values) pesos[c] ?? 0], espera, plazas, desde, cerrado];
  static Muro? fromRow(Object? r) {
    if (r is! List || r.length < 6 || r[0] is! String || r[1] is! List) return null;
    final List p = r[1] as List;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Muro(r[0] as String,
        pesos: {
          for (int i = 0; i < p.length && i < Criterio.values.length; i++)
            if (p[i] is num) Criterio.values[i]: (p[i] as num).toInt(),
        },
        espera: n(2), plazas: n(3), desde: n(4), cerrado: n(5));
  }

  /// Lo más importante para ellos, en orden.
  List<Criterio> get loQueMiran => ([...Criterio.values]..sort((a, b) => (pesos[b] ?? 0).compareTo(pesos[a] ?? 0))).take(3).toList();
}

/// Lo que mira cada una según a qué juega (los nombres de `Estrategia` en
/// lib/promotoras_del_mundo.dart).
Map<Criterio, int> pesosDe(String estrategia) {
  Map<Criterio, int> p(int ti, int de, int ri, int lo, int pu, int fi, int en, int ca) => {
        Criterio.titulos: ti, Criterio.defensas: de, Criterio.rivales: ri, Criterio.longevidad: lo,
        Criterio.publico: pu, Criterio.finales: fi, Criterio.ensenar: en, Criterio.casa: ca, //
      };
  return switch (estrategia) {
    'campeones' => p(28, 24, 18, 8, 6, 4, 4, 8),
    'estrellas' => p(20, 12, 10, 6, 30, 8, 2, 12),
    'espectaculo' => p(14, 8, 12, 8, 22, 24, 2, 10),
    'cantera' => p(18, 12, 8, 14, 8, 8, 18, 14),
    'deCasa' => p(18, 12, 8, 14, 12, 6, 6, 24),
    // Los periodistas: un poco de todo, y quien enseñó también es del deporte.
    _ => p(22, 16, 20, 12, 10, 6, 12, 2),
  };
}

class Candidato {
  final int quien;
  final String org;

  /// El año en que dejó de pelear.
  final int fin;
  Meritos meritos;

  /// Cada votación: año y porcentaje.
  final List<(int, int)> votos;

  Candidato(this.quien, this.org, {required this.fin, required this.meritos, List<(int, int)>? votos}) : votos = votos ?? [];

  int get ultimoVoto => votos.isEmpty ? 0 : votos.last.$2;

  /// Nadie se acuerda ya, o lleva demasiado esperando.
  bool get fuera =>
      votos.length >= kAnosDeCandidato ||
      (votos.length >= kAnosSinVotos && votos.reversed.take(kAnosSinVotos).every((v) => v.$2 < kMinimoParaSeguir));

  List<Object> toRow() => [quien, org, fin, meritos.toRow(), [for (final v in votos) ...[v.$1, v.$2]]];
  static Candidato? fromRow(Object? r) {
    if (r is! List || r.length < 5 || r[0] is! num) return null;
    final List v = r[4] is List ? r[4] as List : const [];
    return Candidato((r[0] as num).toInt(), '${r[1]}', fin: (r[2] as num).toInt(), meritos: Meritos.fromRow(r[3]), votos: [
      for (int i = 0; i + 1 < v.length; i += 2) ((v[i] as num).toInt(), (v[i + 1] as num).toInt()),
    ]);
  }
}

class Eterno {
  final int quien;
  final String org;
  final int ano, porcentaje, intentos;
  final List<Criterio> razones;

  /// Quien le presentó aquella noche ('' si no se sabe) y lo que dijo al subir.
  String presenta, dijo;

  Eterno(this.quien, this.org, this.ano, {this.porcentaje = 0, this.intentos = 1, this.razones = const [], this.presenta = '', this.dijo = ''});

  List<Object> toRow() => [quien, org, ano, porcentaje, intentos, [for (final r in razones) r.name], presenta, dijo];
  static Eterno? fromRow(Object? r) {
    if (r is! List || r.length < 8 || r[0] is! num) return null;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return Eterno(n(0), '${r[1]}', n(2),
        porcentaje: n(3),
        intentos: n(4),
        razones: [
          for (final x in (r[5] as List? ?? const []))
            ?Criterio.values.where((c) => c.name == x).firstOrNull,
        ],
        presenta: '${r[6]}',
        dijo: '${r[7]}');
  }
}

/// Lo que vale una carrera para un muro, de 0 a 100. No se enseña.
double notaPara(Muro m, Meritos x) {
  double n = 0;
  int total = 0;
  for (final c in Criterio.values) {
    n += (m.pesos[c] ?? 0) * x[c];
    total += m.pesos[c] ?? 0;
  }
  if (total == 0) return 0;
  // Quien hizo campeones a otros no necesita haberlo sido, donde eso se mira.
  return max(n / total, x[Criterio.ensenar] * ((m.pesos[Criterio.ensenar] ?? 0) >= 10 ? 0.62 : 0.3));
}

/// De cada 100 votantes, cuántos dicen que sí. Uno solo mira cinturones, otro se
/// acuerda de aquella noche: por eso no es una raya, es una cuesta. Quien lleva
/// años esperando gana alguno.
int votar(Muro m, Meritos x, {required int intento, required int semilla}) {
  final double base = notaPara(m, x) + min(intento, 8) * 0.7;
  final Random r = Random(semilla);
  int si = 0;
  for (int i = 0; i < kVotantes; i++) {
    // Lo que más le gusta a este votante tira de él.
    final Criterio suyo = Criterio.values[r.nextInt(Criterio.values.length)];
    final double gusto = (x[suyo] - base) * 0.18;
    final double dia = (r.nextDouble() + r.nextDouble() - 1) * 16;
    if (base + gusto + dia >= 44) si++;
  }
  return (si * 100 / kVotantes).round();
}

/// Por qué entró: lo que más pesó, con lo que mira ese muro.
List<Criterio> porQueEntro(Muro m, Meritos x) =>
    ([for (final c in Criterio.values) if (x[c] >= 30) c]..sort((a, b) => ((m.pesos[b] ?? 0) * x[b]).compareTo((m.pesos[a] ?? 0) * x[a])))
        .take(3)
        .toList();

/// Lo que se guarda.
class LosEternos {
  int semilla;
  final Map<String, Muro> muros;
  final List<Candidato> candidatos;
  final List<Eterno> dentro;

  /// Los que han sido elegidos este año y esperan su noche.
  final List<Eterno> elegidos;

  LosEternos({this.semilla = 0, Map<String, Muro>? muros, List<Candidato>? candidatos, List<Eterno>? dentro, List<Eterno>? elegidos})
      : muros = muros ?? {},
        candidatos = candidatos ?? [],
        dentro = dentro ?? [],
        elegidos = elegidos ?? [];

  bool get vacio => muros.isEmpty;
  bool esta(int quien, String org) => dentro.any((e) => e.quien == quien && e.org == org);
  List<Eterno> deMuro(String org) => [for (final e in dentro) if (e.org == org) e]..sort((a, b) => b.ano.compareTo(a.ano));
  List<Eterno> de(int quien) => [for (final e in dentro) if (e.quien == quien) e];
  Candidato? candidato(int quien, String org) => candidatos.where((c) => c.quien == quien && c.org == org).firstOrNull;

  /// Entra en la lista, si no está ya ni dentro.
  void proponer(Candidato c) {
    if (esta(c.quien, c.org) || candidato(c.quien, c.org) != null) return;
    candidatos.add(c);
  }

  /// Vuelve a pelear: hasta que lo deje otra vez, no se le vota.
  void vuelveAPelear(int quien) {
    candidatos.removeWhere((c) => c.quien == quien);
    elegidos.removeWhere((e) => e.quien == quien);
  }

  /// La votación de un muro. Devuelve los que entran.
  List<Eterno> votacion(Muro m, int ano) {
    if (m.cerrado > 0) return const [];
    final suyos = [for (final c in candidatos) if (c.org == m.org && ano - c.fin >= m.espera && (c.votos.isEmpty || c.votos.last.$1 < ano)) c]
      ..sort((a, b) => notaPara(m, b.meritos).compareTo(notaPara(m, a.meritos)));
    if (suyos.isEmpty) return const [];
    if (m.desde == 0) m.desde = ano;
    final List<(Candidato, int)> res = [];
    for (final c in suyos.take(kCandidatosPorMuro)) {
      final int v = votar(m, c.meritos, intento: c.votos.length, semilla: semilla ^ (c.quien * 7919) ^ (ano * 104729) ^ m.org.codeUnits.fold(7, (a, x) => a * 31 + x & 0xffffff));
      c.votos.add((ano, v));
      res.add((c, v));
    }
    res.sort((a, b) => b.$2.compareTo(a.$2));
    final List<Eterno> entran = [
      for (final (c, v) in res.where((x) => x.$2 >= kCorteDeEntrada).take(m.plazas))
        Eterno(c.quien, m.org, ano, porcentaje: v, intentos: c.votos.length, razones: porQueEntro(m, c.meritos)),
    ];
    candidatos.removeWhere((c) => c.org == m.org && (c.fuera || entran.any((e) => e.quien == c.quien)));
    elegidos.addAll(entran);
    return entran;
  }

  /// La noche: los elegidos pasan al muro.
  List<Eterno> laNoche() {
    final List<Eterno> l = [for (final e in elegidos) if (!esta(e.quien, e.org)) e];
    dentro.addAll(l);
    elegidos.clear();
    return l;
  }

  Map<String, dynamic> toJson() => {
        's': semilla,
        'm': [for (final m in muros.values) m.toRow()],
        'c': [for (final c in candidatos) c.toRow()],
        'd': [for (final e in dentro) e.toRow()],
        'e': [for (final e in elegidos) e.toRow()],
      };

  static LosEternos fromJson(Object? raw) {
    if (raw is! Map) return LosEternos();
    List l(String k) => raw[k] is List ? raw[k] as List : const [];
    return LosEternos(
      semilla: (raw['s'] as num?)?.toInt() ?? 0,
      muros: {for (final x in l('m')) if (Muro.fromRow(x) case final Muro m) m.org: m},
      candidatos: [for (final x in l('c')) ?Candidato.fromRow(x)],
      dentro: [for (final x in l('d')) ?Eterno.fromRow(x)],
      elegidos: [for (final x in l('e')) ?Eterno.fromRow(x)],
    );
  }
}
