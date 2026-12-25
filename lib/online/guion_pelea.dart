/// El guion de una pelea online: qué hace cada uno y en qué milisegundo. No
/// sabe nada del dibujo: la animación (2D hoy, 3D si llega) solo lo sigue.
///
/// Para que se vea fluida, las acciones van de una en una: ninguna empieza
/// antes de que acabe la anterior, y si en un minuto pasan más golpes de los
/// que caben, se enseñan menos en vez de amontonarlos.
library;

import 'dart:math';

import '../fight_engine.dart';
import '../firma.dart';
import 'pelea_online.dart';
import 'reglas_online.dart';

/// Un asalto dura 60 s en pantalla; cada minuto del motor, 12.
const int kMsPorMinuto = 12000;
const int kMsPorAsalto = 5 * kMsPorMinuto;

/// El hueco mínimo entre una acción y la siguiente.
const int kMsDeRespiro = 60;

/// Los golpes que como mucho se enseñan en un minuto del motor.
const int kGolpesPorMinuto = 16;

/// El reloj de la jaula (5:00 a 0:00) para un momento del asalto.
String relojDeCombate(int ms) {
  final int queda = 300 - (ms.clamp(0, kMsPorAsalto) * 300 ~/ kMsPorAsalto);
  return '${queda ~/ 60}:${(queda % 60).toString().padLeft(2, '0')}';
}

/// Añadir al final, nunca en medio: el número es lo que viaja.
enum Accion {
  jab(380),
  directo(420),
  gancho(460),
  uppercut(480),
  codo(460),
  rodilla(560),
  patadaBaja(520),
  patadaCuerpo(640),
  patadaAlta(720),
  golpeEnElSuelo(400),
  derribo(1100),
  derriboParado(800),
  intentoDeSumision(1800),
  caida(1500),
  clinch(600),
  separacion(500),
  levantarse(800),
  pase(700),
  finDeLaPelea(2500),
  /// Van al suelo sin derribo (tras una caída o porque uno lo arrastra).
  alSuelo(900);

  const Accion(this.ms);

  /// Lo que dura su animación.
  final int ms;
}

enum Zona { cabeza, cuerpo, piernas }

class Suceso {
  const Suceso(this.asalto, this.ms, this.quien, this.accion,
      {this.zona = Zona.cabeza, this.acierta = true, this.posicion = FightState.standing});

  factory Suceso.deLista(List<dynamic> l) => Suceso(
        l[0] as int,
        l[1] as int,
        l[2] as int,
        Accion.values[l[3] as int],
        zona: Zona.values[l[4] as int],
        acierta: l[5] == 1,
        posicion: FightState.values[l[6] as int],
      );

  final int asalto;

  /// Desde la campana del asalto.
  final int ms;

  /// 0 es A, 1 es B.
  final int quien;
  final Accion accion;
  final Zona zona;
  final bool acierta;

  /// La posición en la que ocurre (o a la que lleva, si la cambia).
  final FightState posicion;

  int get fin => ms + accion.ms;

  List<int> aLista() =>
      [asalto, ms, quien, accion.index, zona.index, acierta ? 1 : 0, posicion.index];
}

bool _suelo(FightState s) => s != FightState.standing && s != FightState.clinch;

Accion _golpe(Zona zona, FightState posicion, EstiloOnline estilo, Random r) {
  if (_suelo(posicion)) return Accion.golpeEnElSuelo;
  final int d = r.nextInt(10);
  if (posicion == FightState.clinch) {
    if (zona != Zona.cabeza) return Accion.rodilla;
    return d < 5 ? Accion.codo : Accion.uppercut;
  }
  final int patea = switch (estilo) {
    EstiloOnline.kickboxer => 4,
    EstiloOnline.striker => 1,
    _ => 2,
  };
  return switch (zona) {
    Zona.piernas => Accion.patadaBaja,
    Zona.cuerpo => d < patea + 2 ? Accion.patadaCuerpo : (d < 8 ? Accion.gancho : Accion.directo),
    Zona.cabeza => d < patea - 1
        ? Accion.patadaAlta
        : d < 5
            ? Accion.jab
            : d < 7
                ? Accion.directo
                : d < 9
                    ? Accion.gancho
                    : Accion.uppercut,
  };
}

Accion _golpeFinal(ArmaDeFinal? arma, FightState posicion) => switch (arma) {
      ArmaDeFinal.cruzado => Accion.directo,
      ArmaDeFinal.gancho || ArmaDeFinal.higado => Accion.gancho,
      ArmaDeFinal.uppercut => Accion.uppercut,
      ArmaDeFinal.patadaAlta => Accion.patadaAlta,
      ArmaDeFinal.patadaBaja => Accion.patadaBaja,
      ArmaDeFinal.rodilla => Accion.rodilla,
      ArmaDeFinal.codo => Accion.codo,
      _ => _suelo(posicion) ? Accion.golpeEnElSuelo : Accion.directo,
    };

/// Una acción antes de ponerle hora.
typedef _Paso = ({int quien, Accion accion, Zona zona, bool acierta, FightState posicion});

List<_Paso> _golpesDe(Fotograma f, int q, FightState posicion, EstiloOnline estilo, int cupo,
    Random r) {
  final int dados = f.golpes[q], total = dados + f.fallados[q];
  if (total == 0 || cupo == 0) return const [];
  final int enseno = min(total, cupo);
  // Se reparte como fue: si entró la mitad, se ve entrar la mitad.
  final int entran = dados == 0 ? 0 : max(1, (dados * enseno / total).round());
  final List<Zona> zonas = [
    for (final z in Zona.values) ...List.filled(f.zonas[q][z.index], z),
  ]..shuffle(r);
  return [
    for (int i = 0; i < enseno; i++)
      () {
        final bool acierta = i < entran;
        final Zona zona = acierta && i < zonas.length ? zonas[i] : Zona.cabeza;
        return (
          quien: q,
          accion: _golpe(zona, posicion, estilo, r),
          zona: zona,
          acierta: acierta,
          posicion: posicion,
        );
      }(),
  ];
}

List<_Paso> _pasosDelMinuto(Fotograma f, FightState desde, List<EstiloOnline> estilos, Random r) {
  final List<_Paso> pasos = [];
  _Paso paso(int q, Accion a, FightState p, {bool acierta = true}) =>
      (quien: q, accion: a, zona: Zona.cabeza, acierta: acierta, posicion: p);

  final int total = [0, 1].fold(0, (s, q) => s + f.golpes[q] + f.fallados[q]);
  List<int> cupo = [
    for (int q = 0; q < 2; q++)
      total <= kGolpesPorMinuto
          ? f.golpes[q] + f.fallados[q]
          : ((f.golpes[q] + f.fallados[q]) * kGolpesPorMinuto / total).round(),
  ];

  FightState p = desde;
  final FightState acaba = f.posicion;
  final bool hayDerribo = f.derribos[0] + f.derribos[1] > 0;
  // Si el minuto cambia de sitio, la mitad de los golpes van antes y la mitad después.
  final bool cambia = _suelo(p) != _suelo(acaba) || (p == FightState.clinch) != (acaba == FightState.clinch) || hayDerribo;
  List<_Paso> tanda(FightState en, int parte) {
    final List<_Paso> g = [
      for (int q = 0; q < 2; q++)
        ..._golpesDe(f, q, en, estilos[q], cambia ? (cupo[q] + parte) ~/ 2 : cupo[q], r),
    ]..shuffle(r);
    return g;
  }

  pasos.addAll(tanda(p, 1));

  // Los derribos que no salen y el que sale.
  for (int q = 0; q < 2; q++) {
    final int parados = min(2, max(0, f.intentosDeDerribo[q] - f.derribos[q]));
    for (int i = 0; i < parados; i++) {
      pasos.add(paso(q, Accion.derriboParado, p, acierta: false));
    }
  }
  for (int q = 0; q < 2; q++) {
    if (f.derribos[q] > 0) {
      if (_suelo(p)) pasos.add(paso(1 - q, Accion.levantarse, p = FightState.standing));
      pasos.add(paso(q, Accion.derribo, p = FightState.groundGuard));
    }
  }

  final int manda = f.mandaA ? 0 : 1;
  for (int q = 0; q < 2; q++) {
    for (int i = 0; i < min(2, f.caidas[q]); i++) {
      pasos.add(paso(q, Accion.caida, p));
    }
  }

  if (p != acaba) {
    if (_suelo(p) && !_suelo(acaba)) {
      pasos.add(paso(manda, Accion.levantarse, FightState.standing));
      if (acaba == FightState.clinch) pasos.add(paso(manda, Accion.clinch, acaba));
    } else if (!_suelo(p) && _suelo(acaba)) {
      pasos.add(paso(manda, Accion.alSuelo, acaba));
    } else if (_suelo(p)) {
      pasos.add(paso(manda, Accion.pase, acaba));
    } else {
      pasos.add(paso(manda, acaba == FightState.clinch ? Accion.clinch : Accion.separacion, acaba));
    }
    p = acaba;
  }

  for (int q = 0; q < 2; q++) {
    for (int i = 0; i < min(2, f.sumisiones[q]); i++) {
      pasos.add(paso(q, Accion.intentoDeSumision, p));
    }
  }
  if (cambia) pasos.addAll(tanda(p, 0));
  return pasos;
}

/// Quita golpes (nunca lo importante) hasta que quepa en [hueco] milisegundos.
void _ajustar(List<_Paso> pasos, int hueco) {
  int dura() => pasos.fold(0, (s, p) => s + p.accion.ms + kMsDeRespiro);
  bool prescindible(_Paso p) => p.accion.index <= Accion.golpeEnElSuelo.index;
  while (dura() > hueco && pasos.isNotEmpty) {
    final int fallo = pasos.lastIndexWhere((p) => prescindible(p) && !p.acierta);
    final int golpe = fallo >= 0 ? fallo : pasos.lastIndexWhere(prescindible);
    final int otro = golpe >= 0 ? golpe : pasos.lastIndexWhere((p) => p.accion == Accion.derriboParado);
    pasos.removeAt(otro >= 0 ? otro : 0);
  }
}

/// El guion de todo lo peleado en [r]. El de un asalto no cambia aunque
/// después se peleen más.
List<Suceso> guionDe(ResultadoOnline r, FichaOnline a, FichaOnline b, int semilla) {
  final List<EstiloOnline> estilos = [a.estilo, b.estilo];
  final List<Suceso> guion = [];
  FightState posicion = FightState.standing;
  int asalto = 0;
  // Cuándo queda libre la pantalla dentro del asalto.
  int libre = 0;
  for (int i = 0; i < r.fotogramas.length; i++) {
    final Fotograma f = r.fotogramas[i];
    if (f.asalto != asalto) {
      asalto = f.asalto;
      posicion = FightState.standing;
      libre = 0;
    }
    final Random azar = Random((semilla * 31 + i) % 2147483647);
    final List<_Paso> pasos = _pasosDelMinuto(f, posicion, estilos, azar);
    posicion = f.posicion;

    final bool esElFinal = r.terminada && i == r.fotogramas.length - 1 && !r.metodo.startsWith('DEC');
    final int inicio = max(libre, (f.minuto - 1) * kMsPorMinuto);
    int fin = f.minuto * kMsPorMinuto;
    int? msDelFinal;
    if (esElFinal) {
      msDelFinal = r.segundoFinal > 0 ? r.segundoFinal * (kMsPorAsalto ~/ 300) : fin;
      msDelFinal = max(msDelFinal, inicio);
      // El golpe (o la llave) que lo acaba va justo antes, y es del que gana.
      final int? gana = r.ganador == 'a' ? 0 : (r.ganador == 'b' ? 1 : null);
      final bool porGolpe = r.metodo == 'KO' || r.metodo == 'TKO';
      final bool porLlave = r.metodo.startsWith('SUB');
      Accion? remate;
      if (gana != null && (porGolpe || porLlave)) {
        remate = porLlave ? Accion.intentoDeSumision : _golpeFinal(r.arma, f.posicion);
        msDelFinal = max(msDelFinal, inicio + remate.ms + kMsDeRespiro);
      }
      fin = msDelFinal - (remate == null ? 0 : remate.ms + kMsDeRespiro);
      _ajustar(pasos, fin - inicio);
      if (remate != null) {
        pasos.add((
          quien: gana!,
          accion: remate,
          zona: r.arma == ArmaDeFinal.higado
              ? Zona.cuerpo
              : (r.arma == ArmaDeFinal.patadaBaja ? Zona.piernas : Zona.cabeza),
          acierta: true,
          posicion: f.posicion,
        ));
        fin = msDelFinal;
      }
    } else {
      _ajustar(pasos, fin - inicio);
    }

    // El hueco que sobra se reparte al azar entre las acciones.
    final int ocupado = pasos.fold(0, (s, p) => s + p.accion.ms + kMsDeRespiro);
    final int sobra = max(0, fin - inicio - ocupado);
    // Repartido a lo largo del minuto, sin montones ni silencios largos.
    final List<int> cortes = [
      for (int k = 0; k < pasos.length; k++) (sobra * (k + azar.nextDouble()) / pasos.length).floor(),
    ];
    int t = inicio;
    for (int k = 0; k < pasos.length; k++) {
      final _Paso p = pasos[k];
      final int ms = t + cortes[k];
      guion.add(Suceso(asalto, ms, p.quien, p.accion,
          zona: p.zona, acierta: p.acierta, posicion: p.posicion));
      t += p.accion.ms + kMsDeRespiro;
      libre = ms + p.accion.ms + kMsDeRespiro;
    }
    if (esElFinal) {
      final int quien = r.ganador == 'b' ? 1 : 0;
      guion.add(Suceso(asalto, max(msDelFinal!, libre), quien, Accion.finDeLaPelea,
          posicion: f.posicion));
    }
  }
  return guion;
}

double _mezcla(double a, double b, double t) => a + (b - a) * t;

/// Las barras de un lado en un momento: bajan a golpes, según le van entrando,
/// y nunca suben dentro del asalto (lo del taburete se ve al empezar el otro).
Barras barrasEn(ResultadoOnline r, List<Suceso> guion, int asalto, int ms, int lado) {
  final List<Fotograma> del = [for (final f in r.fotogramas) if (f.asalto == asalto) f];
  if (del.isEmpty) return r.fotogramas.last.despues[lado];
  final int i = (ms ~/ kMsPorMinuto).clamp(0, del.length - 1);
  final Fotograma f = del[i];
  final int desde = i * kMsPorMinuto;
  int recibidos = 0, total = 0;
  for (final s in guion) {
    if (s.asalto != asalto || s.quien == lado || !s.acierta) continue;
    if (s.ms < desde || s.ms >= desde + kMsPorMinuto) continue;
    total++;
    // La barra baja a mitad del golpe, que es cuando llega.
    if (s.ms + s.accion.ms ~/ 2 <= ms) recibidos++;
  }
  final double t = ms >= desde + kMsPorMinuto
      ? 1
      : total > 0
          ? recibidos / total
          : ((ms - desde) / kMsPorMinuto).clamp(0.0, 1.0);
  final Barras de = f.antes[lado], a = f.despues[lado];
  return (
    cabeza: _mezcla(de.cabeza, min(de.cabeza, a.cabeza), t),
    cuerpo: _mezcla(de.cuerpo, min(de.cuerpo, a.cuerpo), t),
    piernas: _mezcla(de.piernas, min(de.piernas, a.piernas), t),
    aire: _mezcla(de.aire, min(de.aire, a.aire), t),
  );
}
