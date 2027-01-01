// Para las pruebas: se montan combates como los monta la pelea y se mide lo que
// chirría (saltos, cuerpos que se pliegan, que se hunden o que se salen). No
// pinta nada ni se usa en el juego.
part of 'escena.dart';

/// El peor caso de cada cosa que se mide, y en qué acción pasa.
typedef Peores2D = Map<String, (double, String)>;

String? depurarSuelo;
int depurados = 0;

/// Los deportes de golpeo (o la MMA, con [deporte] nulo): minutos sacados de
/// los contadores, con su final.
@visibleForTesting
Peores2D medirElMovimiento2D(int peleas, {int semilla = 1, Deporte? deporte}) {
  final Peores2D peor = {};
  final Random r = Random(semilla);
  for (int pelea = 0; pelea < peleas; pelea++) {
    final _Seguimos estado = _Seguimos();
    CuentasDePelea antes = CuentasDePelea(minuto: 1);
    final int minutos = 2 + r.nextInt(5);
    for (int n = 1; n <= minutos; n++) {
      List<int> sube(List<int> v, int tope) => [v[0] + r.nextInt(tope), v[1] + r.nextInt(tope)];
      final FightState donde = switch (r.nextInt(9)) {
        0 => FightState.groundGuard,
        1 => FightState.groundSideControl,
        2 => FightState.groundMount,
        3 => FightState.groundBack,
        4 => FightState.clinch,
        _ => FightState.standing,
      };
      final List<int> golpes = sube(antes.golpes, 12);
      final CuentasDePelea despues = CuentasDePelea(
        golpes: golpes,
        lanzados: [golpes[0] + 10, golpes[1] + 10],
        zonas: [
          [for (int z = 0; z < 3; z++) antes.zonas[0][z] + r.nextInt(4)],
          [for (int z = 0; z < 3; z++) antes.zonas[1][z] + r.nextInt(4)],
        ],
        intentos: sube(antes.intentos, 3),
        derribos: sube(antes.derribos, 2),
        llaves: sube(antes.llaves, 2),
        caidas: r.nextInt(5) == 0 ? sube(antes.caidas, 2) : antes.caidas,
        faltas: r.nextInt(12) == 0 ? antes.faltas + 1 : antes.faltas,
        dePie: r.nextInt(8) == 0 ? antes.dePie + 1 : antes.dePie,
        estado: donde,
        mandaA: r.nextBool(),
        minuto: n + 1,
      );
      FinDeLaPelea2D? fin;
      if (n == minutos) {
        final (String metodo, ArmaDeFinal? arma, ZonaLesionPelea? zona) = switch (r.nextInt(9)) {
          0 => ('KO', ArmaDeFinal.values[r.nextInt(ArmaDeFinal.values.length)], null),
          1 => ('TKO', null, null),
          2 => ('SUB', ArmaDeFinal.values[r.nextInt(ArmaDeFinal.values.length)], null),
          3 => ('TKO (Lesión)', null, ZonaLesionPelea.values[r.nextInt(ZonaLesionPelea.values.length)]),
          4 => ('TKO (Corte)', null, null),
          5 => ('TKO (Toalla)', null, null),
          6 => ('DQ', null, null),
          7 => ('DEC', null, null),
          _ => ('KO', null, null),
        };
        fin = FinDeLaPelea2D.del(metodo, r.nextBool(), arma, zona: zona);
      }
      final Tramo tramo = guionDelMinuto(
          n: n, antes: antes, despues: despues, fin: fin, deporte: deporte, semilla: r.nextInt(1 << 30));
      antes = despues;
      estado
        ..sitio = tramo.posicion == FightState.standing
            ? _Sitio.pie
            : tramo.posicion == FightState.clinch
                ? _Sitio.clinch
                : _Sitio.suelo
        ..arriba = tramo.arriba;
      if (tramo.posicion != FightState.standing && tramo.posicion != FightState.clinch) estado.posSuelo = tramo.posicion;
      _montaYMide(peor, estado, tramo.sucesos, deporte, pelea,
          abre: tramo.nuevoAsalto, caso: 'pelea$pelea min$n ${tramo.posicion.name}');
    }
  }
  return peor;
}

/// Los de tapiz: el relato de un combate, de principio a fin, como se va
/// contando (de unas pocas líneas cada vez).
@visibleForTesting
void medirElRelato2D(Peores2D peor, Deporte deporte, List<Lance> relato, {int pelea = 0}) {
  final _Seguimos estado = _Seguimos();
  for (int desde = 0; desde < relato.length; desde += 3) {
    final int hasta = min(relato.length, desde + 3);
    // Como en la pantalla: se monta desde como estaban antes de contar esto.
    final (_Sitio, int, FightState) antes = (estado.sitio, estado.arriba, estado.posSuelo);
    final List<Suceso> sucesos = _sucesosDelRelato(estado, relato.sublist(0, hasta), desde,
        deporte: deporte, rival: 'Rival $pelea', saludo: true, lleno: true);
    // En la pantalla, lo que queda para la siguiente es lo que deja el reparto
    // de sucesos, no lo que deja el montaje.
    final (_Sitio, int, FightState) despues = (estado.sitio, estado.arriba, estado.posSuelo);
    estado
      ..sitio = antes.$1
      ..arriba = antes.$2
      ..posSuelo = antes.$3;
    _montaYMide(peor, estado, sucesos, deporte, pelea,
        abre: false, relato: relato.sublist(0, hasta), caso: '${deporte.name} pelea$pelea linea$desde');
    estado
      ..sitio = despues.$1
      ..arriba = despues.$2
      ..posSuelo = despues.$3;
  }
}

/// Monta un tramo como [_Combate2DState._preparar] y lo recorre midiendo.
void _montaYMide(Peores2D peor, _Seguimos estado, List<Suceso> sucesos, Deporte? deporte, int pelea,
    {required bool abre, required String caso, List<Lance>? relato}) {
  if (abre) {
    estado
      ..pared = 0
      ..corre = 0
      ..lugar = null;
  }
  int total = _kMsDeSalida;
  for (final s in sucesos) {
    total = max(total, s.fin);
  }
  total += _kMsDeCola;
  final _Montador m = _Montador(total, _estiloDe2D(deporte))
    ..sitio = estado.sitio
    ..arriba = estado.arriba
    ..posSuelo = estado.posSuelo
    ..rumbo = estado.rumbo
    ..conBorde = _lugarDe2D(deporte) != LugarDelVideo.tapiz
    ..pared = estado.pared
    ..corre = estado.corre
    ..lugar = estado.lugar
    ..ver = estado.ver
    ..ultima = estado.ultima
    ..alReves = estado.alReves
    ..plante0 = pelea % 5
    ..plante1 = (pelea ~/ 5) % 5
    ..desfase = pelea % 28
    ..msAntes = estado.reloj
    ..deRing = _lugarDe2D(deporte) == LugarDelVideo.ring
    ..veces = estado.veces;
  if (abre && !(sucesos.isNotEmpty && sucesos.first.accion == Accion.saludo)) {
    m.arbitro = _esperaP.con(tronco: 14, hD: 80, cD: 70).en(0, -1);
  }
  m.clave(0, m.neutro());
  m.arbitro = null;
  m.plano(0);
  double libre = 0;
  for (int i = 0; i < sucesos.length; i++) {
    final Suceso s = sucesos[i];
    final bool porSumision = i > 0 && sucesos[i - 1].accion == Accion.intentoDeSumision;
    if (!(porSumision && s.accion == Accion.finDeLaPelea)) m.bregar(libre, s.ms.toDouble());
    libre = s.fin.toDouble();
    if (s.accion == Accion.finDeLaPelea && porSumision) {
      if (relato == null) {
        m.accion(s, true, i);
      } else {
        m.accion(Suceso(s.ms, s.quien, Accion.celebracion), false, i);
      }
    } else {
      final bool cierra = s.accion == Accion.intentoDeSumision &&
          ((relato != null && s.lance >= 0 && s.lance < relato.length && relato[s.lance].tipo == TipoDeLance.final_) ||
              (i + 1 < sucesos.length && sucesos[i + 1].accion == Accion.finDeLaPelea && sucesos[i + 1].quien == s.quien));
      m.accion(s, cierra, i);
    }
  }
  final bool acabada =
      sucesos.isNotEmpty && (sucesos.last.accion == Accion.finDeLaPelea || sucesos.last.accion == Accion.celebracion);
  if (!acabada) m.apoyar(libre, total.toDouble());
  m.soltar();
  if (acabada) {
    m.quietos(total);
  } else {
    m.clave(total, m.neutro());
    m.plano(total);
  }
  if (relato == null) {
    estado
      ..sitio = m.sitio
      ..arriba = m.arriba
      ..posSuelo = m.posSuelo;
  }
  estado
    ..rumbo = m.rumbo
    ..pared = m.pared
    ..corre = m.corre
    ..lugar = m.lugar
    ..ver = m.ver
    ..ultima = m.claves.isEmpty ? null : (m.claves.last.a, m.claves.last.r)
    ..alReves = m.alReves
    ..reloj = estado.reloj + total;
  final _Movimiento mov = _recorre(peor, m, total, sucesos, caso);
  // De una línea a la siguiente tampoco se salta.
  final (_Postura a0, _Postura b0, _) = mov.en(0);
  final List<_Huesos?> primero = [_Huesos.de(a0), _Huesos.de(b0)];
  final List<_Huesos?>? ultimos = estado.ultimos;
  if (ultimos != null && !abre) {
    for (int q = 0; q < 2; q++) {
      final _Huesos antes = ultimos[q]!, ahora = primero[q]!;
      final double salto = max((ahora.cadera - antes.cadera).distance, (ahora.cabeza - antes.cabeza).distance);
      final String clave = 'suelo tramo|${q == 0 ? 'a' : 'b'}';
      final (double, String)? w = peor[clave];
      if (salto > 0.08 && ahora.cadera.dy > -0.36 && (w == null || salto > w.$1)) {
        peor[clave] = (salto, '$caso ${sucesos.isEmpty ? '' : sucesos.first.accion.name}');
      }
    }
  }
  final (_Postura a1, _Postura b1, _) = mov.en(1);
  estado.ultimos = [_Huesos.de(a1), _Huesos.de(b1)];
}

_Movimiento _recorre(Peores2D peor, _Montador m, int total, List<Suceso> sucesos, String caso) {
  const double paso = 16;
  m.planos.sort((a, b) => a.t.compareTo(b.t));
  final _Guion g = _Guion(
    ms: total,
    claves: m.claves,
    golpes: m.golpes,
    planos: m.planos,
    sonidos: m.sonidos,
    foto: 0.5,
    tRotulo: 2,
    rotulo: '',
    apuro: m.apuro,
    masAgarres: m.agarres,
    lentos: m.lentos,
    carteles: m.carteles,
    losDosPegan: true,
    enPelea: true,
  );
  final _Movimiento mov = _Movimiento.alPaso(g);
  // Todo golpe que entra tiene que llegar: se mide en su instante, como se
  // pinta.
  for (final _Golpe go in g.golpes) {
    if (go.suelo || !(go.apunta || _pegan.contains(go.parte))) continue;
    (_Huesos, _Huesos) crudo(double t) {
      final (_Postura a, _Postura b, _) = mov.en(t);
      return (_Huesos.de(a), _Huesos.de(b));
    }

    final (_Huesos a0, _Huesos b0) = crudo(go.t);
    final (_Huesos a, _Huesos b) = g.tocar(go.t, a0, b0, crudo);
    final Offset mano = (go.delActor ? a : b).parte(go.parte);
    final _Huesos otro = go.delActor ? b : a;
    final double hueco = _huecoHasta(otro, mano, _radioDe(go.parte));
    String donde = 'entre';
    for (final s in sucesos) {
      if (s.ms <= go.t * total && go.t * total < s.fin) donde = s.accion.name;
    }
    final String clave = 'no toca|$donde ${go.parte.name}';
    final (double, String)? p = peor[clave];
    if (p == null || hueco > p.$1) peor[clave] = (hueco, '$donde ${go.parte.name} $caso');
  }
  final String? busca = depurarSuelo;
  if (busca != null) {
    double peorV = 0, peorMs = 0;
    _Huesos? ha, hr;
    for (double ms = 0; ms <= total; ms += paso) {
      final (_Postura a, _Postura b, _) = mov.en(ms / total);
      final _Huesos x = _Huesos.de(a), y = _Huesos.de(b);
      for (final s in sucesos) {
        if (s.ms <= ms && ms < s.fin && '${s.accion.name}|${s.gesto?.name ?? ''}' == busca && ha != null) {
          for (final (_Huesos h, _Huesos p, _Huesos o) in [(x, ha, y), (y, hr!, x)]) {
            if (h.cadera.dy > -0.24 || (o.cadera.dy > -0.24 && h.cadera.dy > -0.4)) {
              final double gira = [(h.cabeza - p.cabeza).distance, (h.pieD - p.pieD).distance, (h.pieT - p.pieT).distance].reduce(max);
              final double v = (h.mira - p.mira).abs() > 1.2 && gira > 0.16 ? 10 + gira : 0;
              if (v > peorV) (peorV, peorMs) = (v, ms);
            }
          }
        }
      }
      (ha, hr) = (x, y);
    }
    if (peorV > 6 && depurados < 3) {
      depurados++;
      String pos(_Postura p) =>
          'x${p.x.toStringAsFixed(2)} y${p.alto.toStringAsFixed(2)} m${p.mira.toStringAsFixed(1)} tr${p.tronco.round()} ca${p.cabeza.round()} mD${p.mD.round()} rD${p.rD.round()} mT${p.mT.round()} rT${p.rT.round()} hD${p.hD.round()} hT${p.hT.round()}';
      String cg(_Huesos h) =>
          'cad(${h.cadera.dx.toStringAsFixed(2)},${h.cadera.dy.toStringAsFixed(2)}) cab(${h.cabeza.dx.toStringAsFixed(2)},${h.cabeza.dy.toStringAsFixed(2)})';
      print('DEP $busca $caso v${peorV.toStringAsFixed(1)} ms${peorMs.round()} sucesos ${[for (final s in sucesos) '${s.accion.name}:${s.gesto?.name}@${s.ms}-${s.fin}q${s.quien}'].join(' ')}');
      for (final c in m.claves) {
        final double cms = c.t * total;
        if (cms > peorMs - 900 && cms < peorMs + 500) print('DEP clave ${cms.round()} A ${pos(c.a)} | R ${pos(c.r)}');
      }
      for (double ms = peorMs - 48; ms <= peorMs + 16; ms += paso) {
        final (_Postura a, _Postura b, _) = mov.en(ms / total);
        print('DEP paso ${ms.round()} A ${pos(a)} ${cg(_Huesos.de(a))} | R ${pos(b)} ${cg(_Huesos.de(b))}');
      }
    }
  }
  List<_Huesos?> antes = [null, null, null];
  final List<double> lado = [0, 0];
  for (double ms = 0; ms <= total; ms += paso) {
    final (_Postura a, _Postura b, _Postura? arb) = mov.en(ms / total);
    String donde = 'entre';
    for (final s in sucesos) {
      if (s.ms <= ms && ms < s.fin) donde = '${s.accion.name} v${s.variante} ${s.gesto?.name ?? ''} q${s.quien}';
    }
    void anota(String que, double valor) {
      final String clave = '$que|${donde.split(' ').first}';
      final (double, String)? p = peor[clave];
      if (p == null || valor > p.$1) peor[clave] = (valor, '$donde ms${ms.round()} $caso');
    }

    final List<_Huesos?> ahora = [_Huesos.de(a), _Huesos.de(b), arb == null ? null : _Huesos.de(arb)];
    for (int q = 0; q < 3; q++) {
      final _Huesos? h = ahora[q], p = antes[q];
      if (h == null) continue;
      final _Postura po = q == 0 ? a : (q == 1 ? b : arb!);
      if (q < 2) {
        if (po.mira.abs() < 0.6 && po.alto < 0.3) anota('plegado', 1 - po.mira.abs());
        double hondo = 0, fuera = 0;
        for (final Offset o in [h.cadera, h.cabeza, h.punoD, h.punoT, h.pieD, h.pieT, h.rodillaD, h.rodillaT]) {
          hondo = max(hondo, o.dy);
          fuera = max(fuera, o.dx.abs() - 1.56);
        }
        if (hondo > 0.03) anota('hundido', hondo);
        if (fuera > 0 && m.conBorde) anota('fuera', fuera);
      }
      if (p == null || h.cadera.dx.abs() > 1.6) continue;
      // En la lucha de suelo no se resbala por la lona, no se da uno la vuelta
      // de golpe ni se salta de una postura a otra.
      if (q < 2) {
        void suelo(String que, double valor) {
          final String clave = '$que|${donde.replaceAll(RegExp(r' q\d$'), '')}';
          final (double, String)? w = peor[clave];
          if (w == null || valor > w.$1) peor[clave] = (valor, '$donde ms${ms.round()} $caso');
        }

        final _Huesos otro = ahora[1 - q]!;
        final bool abajo = h.cadera.dy > -0.24 && p.cadera.dy > -0.24;
        if (abajo) {
          suelo('suelo desliza', (h.cadera.dx - p.cadera.dx).abs() / paso * 1000);
        }
        if (abajo || (otro.cadera.dy > -0.24 && h.cadera.dy > -0.4)) {
          suelo('suelo salto', max((h.cadera - p.cadera).distance, (h.cabeza - p.cabeza).distance) / paso * 1000);
          // Darse la vuelta de golpe: el lado cambia en un fotograma y se ve.
          final double gira = [(h.cabeza - p.cabeza).distance, (h.pieD - p.pieD).distance, (h.pieT - p.pieT).distance].reduce(max);
          if ((h.mira - p.mira).abs() > 1.2 && gira > 0.16) suelo('suelo espejo', 1);
        }
        final double dx = h.cabeza.dx - h.cadera.dx;
        if (h.cabeza.dy > -0.3 && h.cadera.dy > -0.24) {
          if (dx.abs() > 0.15) {
            if (lado[q] != 0 && dx.sign != lado[q]) suelo('suelo vuelta', 1);
            lado[q] = dx.sign;
          }
        } else {
          lado[q] = 0;
        }
      }
      final String de = q == 2 ? 'arbitro' : 'luchador';
      anota('$de cadera', (h.cadera - p.cadera).distance / paso * 1000);
      anota('$de cabeza', (h.cabeza - p.cabeza).distance / paso * 1000);
    }
    antes = ahora;
  }
  return mov;
}
