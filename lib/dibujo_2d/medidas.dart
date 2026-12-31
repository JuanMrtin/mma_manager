// Para las pruebas: se montan minutos como los monta la pelea y se mide lo que
// chirría (saltos, cuerpos que se pliegan, que se hunden o que se salen). No
// pinta nada ni se usa en el juego.
part of 'escena.dart';

/// El peor caso de cada cosa que se mide, y en qué acción pasa.
@visibleForTesting
Map<String, (double, String)> medirElMovimiento2D(int peleas, {int semilla = 1}) {
  final Map<String, (double, String)> peor = {};
  final Random r = Random(semilla);
  const double paso = 16;
  for (int pelea = 0; pelea < peleas; pelea++) {
    int reloj = 0, pared = 0;
    double rumbo = 0, corre = 0;
    double? lugar;
    FightState posSuelo = FightState.groundGuard;
    final Map<Object, int> veces = {};
    CuentasDePelea antes = CuentasDePelea(minuto: 1);
    final int minutos = 2 + r.nextInt(5);
    for (int n = 1; n <= minutos; n++) {
      final bool ultimo = n == minutos;
      List<int> sube(List<int> v, int tope) => [v[0] + r.nextInt(tope), v[1] + r.nextInt(tope)];
      final FightState estado = switch (r.nextInt(9)) {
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
        estado: estado,
        mandaA: r.nextBool(),
        minuto: n + 1,
      );
      FinDeLaPelea2D? fin;
      if (ultimo) {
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
      final Tramo tramo =
          guionDelMinuto(n: n, antes: antes, despues: despues, fin: fin, semilla: r.nextInt(1 << 30));
      antes = despues;
      final List<Suceso> sucesos = tramo.sucesos;
      if (tramo.nuevoAsalto) {
        pared = 0;
        corre = 0;
        lugar = null;
      }
      int total = _kMsDeSalida;
      for (final s in sucesos) {
        total = max(total, s.fin);
      }
      total += _kMsDeCola;
      final _Montador m = _Montador(total, Estilo2D.kick)
        ..sitio = tramo.posicion == FightState.standing
            ? _Sitio.pie
            : tramo.posicion == FightState.clinch
                ? _Sitio.clinch
                : _Sitio.suelo
        ..arriba = tramo.arriba
        ..posSuelo = tramo.posicion == FightState.standing || tramo.posicion == FightState.clinch ? posSuelo : tramo.posicion
        ..rumbo = rumbo
        ..conBorde = true
        ..pared = pared
        ..corre = corre
        ..lugar = lugar
        ..plante0 = pelea % 5
        ..plante1 = (pelea ~/ 5) % 5
        ..desfase = pelea % 28
        ..msAntes = reloj
        ..veces = veces;
      if (tramo.nuevoAsalto && !(sucesos.isNotEmpty && sucesos.first.accion == Accion.saludo)) {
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
        final bool cierra = s.accion == Accion.intentoDeSumision &&
            i + 1 < sucesos.length &&
            sucesos[i + 1].accion == Accion.finDeLaPelea &&
            sucesos[i + 1].quien == s.quien;
        m.accion(s, s.accion == Accion.finDeLaPelea && porSumision ? true : cierra, i);
      }
      final bool acabada = sucesos.isNotEmpty &&
          (sucesos.last.accion == Accion.finDeLaPelea || sucesos.last.accion == Accion.celebracion);
      if (!acabada) m.apoyar(libre, total.toDouble());
      m.soltar();
      if (acabada) {
        m.quietos(total);
      } else {
        m.clave(total, m.neutro());
        m.plano(total);
      }
      posSuelo = m.posSuelo;
      rumbo = m.rumbo;
      pared = m.pared;
      corre = m.corre;
      lugar = m.lugar;
      reloj += total;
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
      List<_Huesos?> antesH = [null, null, null];
      List<_Postura?> antesP = [null, null, null];
      for (double ms = 0; ms <= total; ms += paso) {
        final (_Postura a, _Postura b, _Postura? arb) = mov.en(ms / total);
        String donde = 'entre';
        for (final s in sucesos) {
          if (s.ms <= ms && ms < s.fin) donde = '${s.accion.name} v${s.variante} q${s.quien}';
        }
        final String caso = '$donde ms${ms.round()} pelea$pelea min$n arriba${tramo.arriba} ${tramo.posicion.name}';
        void anota(String que, double valor) {
          final (double, String)? p = peor['$que|${donde.split(' ').first}'];
          if (p == null || valor > p.$1) peor['$que|${donde.split(' ').first}'] = (valor, caso);
        }

        final List<_Huesos?> ahora = [_Huesos.de(a), _Huesos.de(b), arb == null ? null : _Huesos.de(arb)];
        for (int q = 0; q < 3; q++) {
          final _Huesos? h = ahora[q], p = antesH[q];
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
            if (fuera > 0) anota('fuera', fuera);
          }
          if (p == null || h.cadera.dx.abs() > 1.6) continue;
          final String de = q == 2 ? 'arbitro' : 'luchador';
          anota('$de cadera', (h.cadera - p.cadera).distance / paso * 1000);
          anota('$de cabeza', (h.cabeza - p.cabeza).distance / paso * 1000);
          final double salto = max((h.cadera - p.cadera).distance, (h.cabeza - p.cabeza).distance) / paso * 1000;
          final _Postura? pp = antesP[q];
          final String cual = 'detalle|${donde.split(' ').first}';
          if (q < 2 && salto > 5 && pp != null && salto > (peor[cual]?.$1 ?? 0)) {
            String f(_Postura o) => 'x${o.x.toStringAsFixed(2)} h${o.alto.toStringAsFixed(2)} m${o.mira.toStringAsFixed(2)} '
                't${o.tronco.round()} c${o.cabeza.round()}';
            final String claves = [
              for (final c in m.claves)
                if ((c.t * total - ms).abs() < 260)
                  '[${(c.t * total).round()} a:${f(c.a)} / r:${f(c.r)} ${c.capas.name}]'
            ].join(' ');
            final String antesY = [
              for (final s in sucesos)
                if (s.ms < ms + 700 && s.fin > ms - 1200) '${s.accion.name}@${s.ms}-${s.fin} q${s.quien} v${s.variante} ${s.posicion.name}'
            ].join(', ');
            peor[cual] = (salto, '$caso q$q ${f(pp)} -> ${f(po)} | $antesY | claves $claves');
          }
        }
        antesH = ahora;
        antesP = [a, b, arb];
      }
    }
  }
  return peor;
}
