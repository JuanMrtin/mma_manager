// Tu carrera contada como una película: capítulos que salen de lo que pasó, y
// solo de eso. Dos carreras distintas no dan ni los mismos capítulos ni los
// mismos títulos. Sin interfaz: la página está en lib/vitrina_screen.dart.
// (test/pelicula_test.dart)
import 'fighter.dart';
import 'historia_de_la_partida.dart';
import 'hitos.dart';
import 'manager.dart';
import 'memoria.dart';
import 'tu_gente.dart';
import 'vitrina.dart';

enum DeQueVa { empezar, quienTeEnsena, laPrimeraQueDuele, elNombre, elCinturon, losAnosBuenos, loQueSePierde, volver, fuera, final_ }

class Capitulo {
  final DeQueVa va;
  final String titulo;

  /// Lo que se ve, una frase por línea.
  final List<String> lineas;

  /// Meses absolutos: de cuándo a cuándo.
  final int desde, hasta;

  /// Cuánto pesa en la carrera: el que más pesa le pone título a la película.
  final int peso;
  const Capitulo(this.va, this.titulo, this.lineas, {required this.desde, this.hasta = 0, this.peso = 1});
}

int _mes(FightRecord r) => r.ano * 12 + (r.mes > 0 ? r.mes - 1 : 0);

extension TuPelicula on Manager {
  /// Los capítulos, en el orden en que pasaron. Vacío hasta la tercera pelea.
  List<Capitulo> get tuPelicula {
    final List<FightRecord> h = [for (final r in currentFighter.history.reversed) if (r.ano > 0) r];
    if (h.length < 3) return const [];
    final List<Capitulo> l = [_empezar(h.first), ?_quienTeEnseno(h.first), ?_laPrimeraQueDolio(h), ?_elNombre(h), ?_elCinturon(h), ?_losAnosBuenos(h), ?_loQuePerdiste(h), ?_volviste(h), ?_fuera()];
    l.sort((a, b) => a.desde.compareTo(b.desde));
    return [...l, _elFinal(h)];
  }

  /// El título: el del capítulo que más pesa.
  String get tituloDeTuPelicula {
    final l = tuPelicula;
    if (l.isEmpty) return '';
    return l.reduce((a, b) => b.peso > a.peso ? b : a).titulo;
  }

  String _donde(FightRecord r) => r.lugar.isNotEmpty ? r.lugar : r.leagueName;

  Capitulo _empezar(FightRecord r) {
    final bool corta = r.result == 'W' && r.method != 'DEC' && r.round == 1;
    return Capitulo(
        DeQueVa.empezar,
        corta
            ? 'Menos de cinco minutos'
            : r.result == 'W'
                ? 'La primera noche'
                : 'Empezar perdiendo',
        [
          'Tu primera pelea que quedó escrita fue contra ${r.opponentName}.',
          if (_donde(r).isNotEmpty) 'Fue en ${_donde(r)}.',
          if (corta) 'No llegaste a cansarte.' else if (r.result == 'W') 'Ganaste. Nadie guardó la entrada.' else 'No ganaste. Volviste el lunes.',
        ],
        desde: _mes(r),
        peso: r.result == 'W' ? 1 : 3);
  }

  Capitulo? _quienTeEnseno(FightRecord primera) {
    final z = linajes.haciaArriba(tuId);
    if (z.isEmpty) return null;
    final String el = nombreDeId(z.first.maestro);
    if (el.isEmpty) return null;
    return Capitulo(
        DeQueVa.quienTeEnsena,
        'El de la esquina',
        [
          if (z.first.donde.isEmpty) 'Lo que sabes lo aprendiste con $el.' else 'Lo que sabes lo aprendiste con $el, en ${z.first.donde}.',
          if (z.length > 1) 'Y él, con ${nombreDeId(z[1].maestro)}.',
        ],
        desde: z.first.desde,
        peso: 3);
  }

  Capitulo? _laPrimeraQueDolio(List<FightRecord> h) {
    final int i = h.indexWhere((r) => r.result == 'L');
    if (i <= 0) return null;
    final r = h[i];
    final int j = h.indexWhere((x) => x.result == 'W', i);
    final int tarda = j < 0 ? 0 : _mes(h[j]) - _mes(r);
    return Capitulo(
        DeQueVa.laPrimeraQueDuele,
        r.method == 'KO' ? 'Despertarse en el vestuario' : i >= 8 ? 'El cero' : 'La primera que duele',
        [
          if (i == 1) 'Llegaste con una victoria y ${r.opponentName} te la quitó de la cabeza.' else 'Llevabas $i seguidas sin perder cuando apareció ${r.opponentName}.',
          if (j < 0) 'Aún no has vuelto a ganar.' else if (tarda <= 1) 'Volviste a ganar enseguida.' else 'Tardaste $tarda meses en volver a ganar.',
        ],
        desde: _mes(r),
        peso: i >= 8 ? 6 : 2);
  }

  Capitulo? _elNombre(List<FightRecord> h) {
    final Map<String, List<FightRecord>> m = {};
    for (final r in h) {
      (m[r.opponentName] ??= []).add(r);
    }
    List<FightRecord>? el;
    for (final x in m.values) {
      if (x.length > 1 && x.length > (el?.length ?? 1)) el = x;
    }
    if (el == null) return null;
    final int g = el.where((r) => r.result == 'W').length, p = el.where((r) => r.result == 'L').length;
    final String n = el.first.opponentName;
    return Capitulo(
        DeQueVa.elNombre,
        n,
        [
          'Os habéis pegado ${el.length} veces.',
          if (g > p) 'Tú, $g. $n, $p. Cuando os cruzáis en un aeropuerto, el que mira al suelo no eres tú.' else if (p > g) 'Tú, $g. $n, $p. Hay nombres que no se te dan.' else 'Vais igual. Los dos sabéis que falta una.',
        ],
        desde: _mes(el.first),
        hasta: _mes(el.last),
        peso: 3 + el.length * 2);
  }

  Pieza? get _elGrande {
    Pieza? mejor;
    int nota(Pieza p) => (Ambito.values.length - p.ambito.index) * 100 + p.defensas * 10 + p.reinados.length;
    for (final p in vitrina.todas) {
      if (p.tipo == TipoDePieza.cinturon && p.de == tuId && p.reinados.isNotEmpty && (mejor == null || nota(p) > nota(mejor))) mejor = p;
    }
    return mejor;
  }

  Capitulo? _elCinturon(List<FightRecord> h) {
    final p = _elGrande;
    if (p == null) return null;
    final r = p.reinados.first;
    final noche = [for (final x in h) if (x.porTitulo && x.result == 'W' && (_mes(x) - r.desde).abs() <= 1) x].firstOrNull;
    final int espera = r.desde - _mes(h.first);
    return Capitulo(
        DeQueVa.elCinturon,
        espera >= 96
            ? 'Casi una década'
            : noche != null && noche.method == 'DEC'
                ? 'Lo que tardan los jueces'
                : 'Pesa más de lo que parece',
        [
          'Ganas el cinturón de ${siglasDeOrg(p.org)}.',
          if (noche != null) 'Al otro lado estaba ${noche.opponentName}.',
          if (espera >= 24) 'Habían pasado ${espera ~/ 12} años desde la primera noche.',
          if (p.defensas > 0) 'Lo defendiste. Hubo quien dijo que no.',
        ],
        desde: r.desde,
        peso: 8 + (4 - p.ambito.index).clamp(0, 4) * 2);
  }

  Capitulo? _losAnosBuenos(List<FightRecord> h) {
    int mejor = 0, fin = 0, racha = 0;
    for (final (i, r) in h.indexed) {
      racha = r.result == 'W' ? racha + 1 : 0;
      if (racha > mejor) {
        mejor = racha;
        fin = i;
      }
    }
    if (mejor < 5) return null;
    final a = h[fin - mejor + 1], b = h[fin];
    return Capitulo(DeQueVa.losAnosBuenos, mejor >= 10 ? 'Nadie sabía cómo' : 'Los años buenos',
        ['$mejor seguidas, de ${a.opponentName} a ${b.opponentName}.', if (mejor >= 10) 'Los rivales empezaron a tener lesiones muy oportunas.' else 'Fue la época en que cogías todos los teléfonos.'],
        desde: _mes(a), hasta: _mes(b), peso: mejor);
  }

  Capitulo? _loQuePerdiste(List<FightRecord> h) {
    for (final p in vitrina.todas) {
      if (p.tipo != TipoDePieza.cinturon || p.de != tuId) continue;
      for (final r in p.reinados) {
        if (r.fin != FinDelReinado.perdido) continue;
        return Capitulo(
            DeQueVa.loQueSePierde,
            'La mochila vuelve ligera',
            [
              if (r.aQuien.isEmpty) 'Pierdes el cinturón de ${siglasDeOrg(p.org)}.' else 'El cinturón de ${siglasDeOrg(p.org)} se lo lleva ${r.aQuien}.',
              if (p.reinados.length > 1) 'No fue la última vez que lo tuviste.' else 'Esa noche conduces tú, sin radio.',
            ],
            desde: r.hasta,
            peso: p.reinados.length > 1 ? 7 : 5);
      }
    }
    int peor = 0, fin = 0, racha = 0;
    for (final (i, r) in h.indexed) {
      racha = r.result == 'L' ? racha + 1 : 0;
      if (racha > peor) {
        peor = racha;
        fin = i;
      }
    }
    if (peor < 3) return null;
    return Capitulo(DeQueVa.loQueSePierde, 'El teléfono no suena', ['$peor derrotas seguidas. La última, con ${h[fin].opponentName}.', 'Hubo quien te lo dijo con cariño y quien no.'],
        desde: _mes(h[fin - peor + 1]), hasta: _mes(h[fin]), peso: 4 + peor);
  }

  Capitulo? _volviste(List<FightRecord> h) {
    int mejor = 0;
    FightRecord? con;
    for (int i = 1; i < h.length; i++) {
      final int hueco = _mes(h[i]) - _mes(h[i - 1]);
      if (h[i].result == 'W' && hueco > mejor) {
        mejor = hueco;
        con = h[i];
      }
    }
    if (con == null || mejor < 14) return null;
    return Capitulo(DeQueVa.volver, mejor >= 30 ? 'Te daban por retirado' : 'Volver', ['$mejor meses sin pelear.', 'Vuelves contra ${con.opponentName} y ganas.'], desde: _mes(con), peso: mejor >= 30 ? 9 : 4);
  }

  Capitulo? _fuera() {
    final v = [for (final x in hitos) if (x.tipo == TipoHito.vida) x];
    if (v.isEmpty) return null;
    // Los de verdad y repartidos por la carrera, no cuatro del mismo mes.
    final List<Hito> l = [];
    for (final x in v) {
      if (l.length < 5 && (l.isEmpty || (x.ano * 12 + x.mes) - (l.last.ano * 12 + l.last.mes) >= 5 || v.length < 5)) l.add(x);
    }
    return Capitulo(DeQueVa.fuera, 'Lo que no salió por la tele', [for (final x in l) '${x.ano}: ${x.titulo}'],
        desde: l.first.ano * 12 + l.first.mes - 1, hasta: l.last.ano * 12 + l.last.mes - 1, peso: 1 + l.length);
  }

  Capitulo _elFinal(List<FightRecord> h) {
    final u = h.last;
    if (!isRetired && !entrenando) {
      return Capitulo(DeQueVa.final_, 'Sin terminar', ['La última fue contra ${u.opponentName}.', scheduledFight != null ? 'Y hay otra con fecha.' : 'La siguiente no tiene nombre todavía.'],
          desde: _mes(u), hasta: mesDeHoy, peso: 0);
    }
    final int m = _mes(u);
    return Capitulo(
        DeQueVa.final_,
        u.result == 'W' ? 'Irse ganando' : 'La última',
        [
          'La última noche fue contra ${u.opponentName}.',
          if (u.result == 'W') 'Ganaste. Casi nadie puede decirlo.' else 'No salió. Te quedaste un rato sentado antes de cortar las vendas.',
          if (eternos.de(tuId).isNotEmpty) 'Tu nombre está en un muro.',
        ],
        desde: m,
        hasta: mesDeHoy,
        peso: u.result == 'W' ? 6 : 3);
  }
}
