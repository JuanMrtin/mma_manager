// Las épocas y las escuelas del MMA, sacadas del archivo: quién mandó en cada
// peso y cuánto, quién enseñó a quién y qué se recuerda de cada década. Nada se
// decide aquí ni se guarda aparte: si el archivo no lo sabe, no se dice.
//
// Sin interfaz (test/historia_partida_test.dart).
import 'dart:math';

import 'archivo.dart';

/// Una etapa de alguien con un cinturón, según el archivo.
class ReinadoDelMundo {
  final int quien;
  final String org, peso;

  /// A quién se lo ganó (0: vacante o no se sabe) y cómo.
  final int a;
  final String metodo;
  final int desde;

  /// 0: sigue. [quienSeLoQuita]: 0 si lo dejó.
  int hasta, defensas, quienSeLoQuita;
  final int hecho;

  ReinadoDelMundo(this.quien, this.org, this.peso, this.desde,
      {this.a = 0, this.metodo = '', this.hasta = 0, this.defensas = 0, this.quienSeLoQuita = 0, this.hecho = 0});

  int meses(int hoy) => max(0, (hasta == 0 ? hoy : hasta) - desde);
}

/// Todos los reinados que recuerda el archivo, en orden.
List<ReinadoDelMundo> reinadosDelArchivo(Iterable<Hecho> hechos) {
  final Map<String, ReinadoDelMundo> puesto = {};
  final List<ReinadoDelMundo> todos = [];
  final titulos = [for (final h in hechos) if (h.quien.isNotEmpty && (h.tipo == TipoDeHecho.titulo || h.tipo == TipoDeHecho.tituloVacante)) h]
    ..sort((a, b) => a.cuando != b.cuando ? a.cuando.compareTo(b.cuando) : a.id.compareTo(b.id));
  for (final h in titulos) {
    final String k = '${h.org}_${h.peso}';
    if (h.tipo == TipoDeHecho.tituloVacante) {
      final r = puesto.remove(k);
      if (r != null && r.quien == h.quien.first) {
        r
          ..hasta = h.cuando
          ..defensas = (h.datos['df'] as num?)?.toInt() ?? 0;
      }
    } else if (h.tipo == TipoDeHecho.titulo) {
      final int quien = h.quien.first;
      final antes = puesto[k];
      if (antes?.quien == quien) continue;
      final int otro = h.quien.length > 1 ? h.quien[1] : 0;
      if (antes != null) {
        antes
          ..hasta = h.cuando
          ..quienSeLoQuita = otro == antes.quien ? quien : 0
          ..defensas = (h.datos['df'] as num?)?.toInt() ?? 0;
      }
      todos.add(puesto[k] = ReinadoDelMundo(quien, h.org, h.peso, h.cuando, a: otro, metodo: '${h.datos['m'] ?? ''}', hecho: h.id));
    }
  }
  return todos;
}

/// Cómo se recuerda una época de un cinturón.
enum TipoDeEra { dominio, dosNombres, carrusel }

class Era {
  final TipoDeEra tipo;
  final String org, peso;

  /// De quién fue: uno, dos o ninguno.
  final List<int> quien;
  final int desde, hasta, defensas, campeones;
  const Era(this.tipo, this.org, this.peso, this.quien, this.desde, this.hasta, {this.defensas = 0, this.campeones = 1});
}

/// Meses o defensas para que un cinturón tenga dueño de verdad; y cuántos
/// campeones en tres años para que no lo tenga nadie.
const int kMesesDeDominio = 36, kDefensasDeDominio = 4, kCampeonesDeCarrusel = 4;

/// Las eras de un cinturón, de la primera a la de hoy.
List<Era> erasDe(List<ReinadoDelMundo> suyos, int hoy) {
  final List<Era> l = [];
  int i = 0;
  while (i < suyos.length) {
    final r = suyos[i];
    if (r.meses(hoy) >= kMesesDeDominio || r.defensas >= kDefensasDeDominio) {
      l.add(Era(TipoDeEra.dominio, r.org, r.peso, [r.quien], r.desde, r.hasta, defensas: r.defensas));
      i++;
      continue;
    }
    // Dos que se lo pasan: tres cambios seguidos entre los mismos.
    if (i + 2 < suyos.length && suyos[i + 2].quien == r.quien && suyos[i + 1].quien != r.quien) {
      int j = i + 3;
      while (j < suyos.length && suyos[j].quien == suyos[j - 2].quien) {
        j++;
      }
      l.add(Era(TipoDeEra.dosNombres, r.org, r.peso, [r.quien, suyos[i + 1].quien], r.desde, suyos[j - 1].hasta, campeones: j - i));
      i = j;
      continue;
    }
    int j = i;
    while (j < suyos.length && suyos[j].desde - r.desde <= 36 && suyos[j].meses(hoy) < kMesesDeDominio && suyos[j].defensas < kDefensasDeDominio) {
      j++;
    }
    if (j - i >= kCampeonesDeCarrusel) {
      l.add(Era(TipoDeEra.carrusel, r.org, r.peso, const [], r.desde, suyos[j - 1].hasta, campeones: j - i));
      i = j;
      continue;
    }
    i++;
  }
  return l;
}

/// Una época entera del deporte: lo que se diría de ella en un párrafo.
class Epoca {
  final int desde, hasta;

  /// Los que más mandaron, con los meses de reinado y las defensas.
  final List<(int, int, int)> nombres;

  /// Las promotoras que cerraron y cuántas peleas por título hubo.
  final List<String> cayeron;
  final int cambios;

  /// De cada 100 cinturones ganados peleando, cuántos por KO y por sumisión.
  final int ko, sumision;
  const Epoca(this.desde, this.hasta, {this.nombres = const [], this.cayeron = const [], this.cambios = 0, this.ko = 0, this.sumision = 0});

  /// Con qué se ganaba entonces.
  String get comoSeGanaba => cambios < 6
      ? ''
      : ko >= 45
          ? 'Se ganaba de pie.'
          : sumision >= 32
              ? 'Se ganaba en el suelo.'
              : ko + sumision <= 48
                  ? 'Se ganaba a los puntos.'
                  : 'Se ganaba de todas las maneras.';
}

/// La de unos años ([desde] y [hasta] en años). Solo cuentan los cinturones de
/// [grandes].
Epoca epocaDe(List<ReinadoDelMundo> reinados, Iterable<Hecho> hechos, int desde, int hasta, {required Set<String> grandes, required int hoy}) {
  final int a = desde * 12, b = hasta * 12 + 11;
  final Map<int, (int, int)> suma = {};
  int cambios = 0, ko = 0, sub = 0, peleados = 0;
  for (final r in reinados) {
    if (!grandes.contains(r.org)) continue;
    final int fin = r.hasta == 0 ? hoy : r.hasta;
    final int dentro = min(fin, b) - max(r.desde, a);
    if (dentro <= 0) continue;
    final (int m, int d) = suma[r.quien] ?? (0, 0);
    suma[r.quien] = (m + dentro, d + (r.meses(hoy) == 0 ? 0 : (r.defensas * dentro / max(1, r.meses(hoy))).round()));
    if (r.desde < a || r.desde > b) continue;
    cambios++;
    if (r.metodo.isEmpty) continue;
    peleados++;
    if (r.metodo.contains('KO')) ko++;
    if (r.metodo.toUpperCase().contains('SUB')) sub++;
  }
  final nombres = [for (final e in suma.entries) (e.key, e.value.$1, e.value.$2)]
    ..sort((x, y) => (y.$2 + y.$3 * 5).compareTo(x.$2 + x.$3 * 5));
  return Epoca(
    desde,
    hasta,
    nombres: nombres.take(5).toList(),
    cambios: cambios,
    ko: peleados == 0 ? 0 : (ko * 100 / peleados).round(),
    sumision: peleados == 0 ? 0 : (sub * 100 / peleados).round(),
    cayeron: [
      for (final h in hechos)
        if (h.tipo == TipoDeHecho.organizacion && h.cuando >= a && h.cuando <= b && '${h.datos['que'] ?? ''}'.startsWith('quieb')) h.org,
    ],
  );
}

// ── LAS ESCUELAS ────────────────────────────────────────────────────────────

/// Quién enseñó a quién, dónde y desde cuándo.
class Lazo {
  final int maestro, alumno, desde;
  final String donde;

  /// Lo que ganó con él.
  final List<String> titulos;
  Lazo(this.maestro, this.alumno, this.desde, {this.donde = '', List<String>? titulos}) : titulos = titulos ?? [];

  List<Object> toRow() => [maestro, alumno, desde, donde, titulos];
  static Lazo? fromRow(Object? r) => r is List && r.length >= 5 && r[0] is num && r[1] is num && r[2] is num
      ? Lazo((r[0] as num).toInt(), (r[1] as num).toInt(), (r[2] as num).toInt(),
          donde: '${r[3]}', titulos: [for (final x in (r[4] as List? ?? const [])) '$x'])
      : null;
}

class Linajes {
  final List<Lazo> lazos;
  Linajes([List<Lazo>? l]) : lazos = l ?? [];

  /// Se apunta cuando deja algo: un cinturón, o que el alumno acabe enseñando.
  /// A la gente que pasó sin más no se la cuenta como escuela.
  Lazo? unir(int maestro, int alumno, int desde, {String donde = '', String titulo = ''}) {
    if (maestro <= 0 || alumno <= 0 || maestro == alumno || _vieneDe(maestro, alumno)) return null;
    Lazo? l = lazos.where((x) => x.maestro == maestro && x.alumno == alumno).firstOrNull;
    if (l == null) lazos.add(l = Lazo(maestro, alumno, desde, donde: donde));
    if (titulo.isNotEmpty && !l.titulos.contains(titulo)) l.titulos.add(titulo);
    return l;
  }

  /// [quien] ya aprendió, por el camino que sea, de [de]: no hay círculos.
  bool _vieneDe(int quien, int de) {
    final Set<int> vistos = {};
    final List<int> cola = [quien];
    while (cola.isNotEmpty) {
      final int x = cola.removeLast();
      if (!vistos.add(x)) continue;
      for (final l in lazos) {
        if (l.alumno != x) continue;
        if (l.maestro == de) return true;
        cola.add(l.maestro);
      }
    }
    return false;
  }

  List<Lazo> alumnosDe(int id) => [for (final l in lazos) if (l.maestro == id) l];
  List<Lazo> maestrosDe(int id) => [for (final l in lazos) if (l.alumno == id) l];

  /// De quién viene, de abajo arriba: su maestro, el maestro de su maestro...
  List<Lazo> haciaArriba(int id) {
    final List<Lazo> r = [];
    int x = id;
    while (r.length < 8) {
      final l = (maestrosDe(x)..sort((a, b) => b.titulos.length.compareTo(a.titulos.length))).firstOrNull;
      if (l == null) break;
      r.add(l);
      x = l.maestro;
    }
    return r;
  }

  /// Todos los que salieron de su escuela, con la generación de cada uno.
  List<(Lazo, int)> haciaAbajo(int id, {int hondo = 4}) {
    final List<(Lazo, int)> r = [];
    void baja(int x, int g) {
      if (g > hondo) return;
      for (final l in alumnosDe(x)) {
        r.add((l, g));
        baja(l.alumno, g + 1);
      }
    }

    baja(id, 1);
    return r;
  }

  /// Quien empezó cada escuela con al menos [minimo] alumnos, de la más larga a
  /// la más corta.
  List<(int, int, int)> escuelas({int minimo = 2}) {
    final Set<int> conMaestro = {for (final l in lazos) l.alumno};
    final List<(int, int, int)> r = [];
    for (final m in {for (final l in lazos) l.maestro}) {
      if (conMaestro.contains(m)) continue;
      final b = haciaAbajo(m);
      if (b.length < minimo) continue;
      r.add((m, b.length, b.fold(0, (a, x) => max(a, x.$2))));
    }
    return r..sort((a, b) => a.$3 != b.$3 ? b.$3.compareTo(a.$3) : b.$2.compareTo(a.$2));
  }

  List<Object> toJson() => [for (final l in lazos) l.toRow()];
  static Linajes fromJson(Object? raw) => Linajes([if (raw is List) for (final x in raw) ?Lazo.fromRow(x)]);
}
