// Para las pruebas: se montan combates como los monta la pelea y se mide lo que
// chirría (saltos, cuerpos que se pliegan, que se hunden o que se salen). No
// pinta nada ni se usa en el juego.
part of 'escena.dart';

/// El peor caso de cada cosa que se mide, y en qué acción pasa.
typedef Peores2D = Map<String, (double, String)>;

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

final Map<String, int> _dep = {};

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
  final List<String> sitios = ['empieza:${m.sitio.name}'];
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
    sitios.add('${s.accion.name}/${s.gesto?.name ?? ''}>${m.sitio.name}');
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
  if (relato != null) return _recorre(peor, m, total, sucesos, deporte, '$caso $sitios');
  estado
    ..sitio = m.sitio
    ..arriba = m.arriba
    ..posSuelo = m.posSuelo
    ..rumbo = m.rumbo
    ..pared = m.pared
    ..corre = m.corre
    ..lugar = m.lugar
    ..reloj = estado.reloj + total;
  _recorre(peor, m, total, sucesos, deporte, caso);
}

void _recorre(Peores2D peor, _Montador m, int total, List<Suceso> sucesos, Deporte? deporte, String caso) {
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
  List<_Huesos?> antes = [null, null, null];
  List<_Postura?> antesP = [null, null, null];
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
      final String de = q == 2 ? 'arbitro' : 'luchador';
      anota('$de cadera', (h.cadera - p.cadera).distance / paso * 1000);
      anota('$de cabeza', (h.cabeza - p.cabeza).distance / paso * 1000);
      // DEPURAR
      final double vc = (h.cabeza - p.cabeza).distance / paso * 1000, vk = (h.cadera - p.cadera).distance / paso * 1000;
      final bool mal = q == 2 ? (vc > 6 || vk > 3) : (vc > 14 || vk > 9);
      final String cl0 = '$de ${donde.split(' ').take(4).join(' ')}';
      if (mal && deporte != null && !_dep.containsKey(cl0)) {
        _dep[cl0] = 1;
        String pz(_Postura z) =>
            'x${z.x.toStringAsFixed(2)} y${z.alto.toStringAsFixed(2)} tr${z.tronco.round()} cb${z.cabeza.round()} m${z.mira.toStringAsFixed(1)}';
        final List<String> cl = [
          for (final k in m.claves)
            if ((k.t * total - ms).abs() < 1200)
              '\n    [${(k.t * total).round()} ${k.curva == Curves.easeIn ? 'in' : ''} a(${pz(k.a)}) r(${pz(k.r)}) j(${k.arbitro == null ? '-' : pz(k.arbitro!)})]'
        ];
        final List<String> su = [for (final z in sucesos) if (z.fin > ms - 1500 && z.ms < ms + 500) '${z.accion.name}@${z.ms}-${z.fin} q${z.quien} ${z.gesto?.name ?? ''}'];
        // ignore: avoid_print
        print('VEL q$q c${vc.toStringAsFixed(1)} k${vk.toStringAsFixed(1)} ms${ms.round()} $donde $caso\n  sucesos $su\n  antes(${pz(antesP[q]!)}) ahora(${pz(po)})${cl.join('')}');
      }
    }
    antes = ahora;
    antesP = [a, b, arb];
  }
}
