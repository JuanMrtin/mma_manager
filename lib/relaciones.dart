// Lo que uno siente por otro, y por qué. No es una barra de amistad: son cuatro
// cosas a la vez (se puede respetar a quien no se soporta), y salen de lo que
// han vivido juntos, hecho a hecho (lib/archivo.dart). No se guardan: se leen
// del archivo, así que siempre se sabe de dónde vienen.
//
// Va en una dirección: lo que [de] siente por [a]. El tiempo lo enfría, pero lo
// gordo no se borra del todo. Sin interfaz (test/relaciones_test.dart).
import 'archivo.dart';
import 'caracter.dart';

enum TipoDeRelacion {
  amistad, confianza, respeto, admiracion, rivalidad, competencia, lealtad, desconfianza, antagonismo, mentorizacion,
  dependencia, deteriorada, rota,
}

class Relacion {
  /// De 0 a 100; 50 es ni frío ni calor.
  final int afecto, confianza, respeto;

  /// De 0 (nada) a 100.
  final int rivalidad;

  /// Los hechos que la explican, en orden.
  final List<Hecho> recuerdos;

  const Relacion({this.afecto = 50, this.confianza = 50, this.respeto = 50, this.rivalidad = 0, this.recuerdos = const []});

  static const Relacion ninguna = Relacion();

  bool get seConocen => recuerdos.isNotEmpty;

  /// Con lo que ya llevan otros sistemas del juego (la lealtad de tu técnico, el
  /// calor de una rivalidad): esa cifra manda.
  Relacion con({int? afecto, int? confianza, int? rivalidad}) => Relacion(
        afecto: afecto ?? this.afecto,
        confianza: confianza ?? this.confianza,
        respeto: respeto,
        rivalidad: rivalidad ?? this.rivalidad,
        recuerdos: recuerdos,
      );
}

/// Lo que se enfría al mes, y lo que queda siempre de lo más que hubo.
const double kEnfriaAlMes = 0.985;
const double kLoQueQueda = 0.35;

class _Cuerda {
  double v = 0, pico = 0;

  void mover(double x) {
    v = (v + x).clamp(-50, 100);
    if (v.abs() > pico.abs()) pico = v;
  }

  void enfriar(int meses) {
    if (meses <= 0) return;
    double f = 1;
    for (int i = 0; i < meses && i < 400; i++) {
      f *= kEnfriaAlMes;
    }
    final double suelo = pico * kLoQueQueda;
    // Se acerca a lo que queda, sin pasar al otro lado.
    if ((v - suelo) * (pico >= 0 ? 1 : -1) > 0) v = suelo + (v - suelo) * f;
  }
}

/// Lo que [de] siente por [a], por lo que han vivido hasta el mes [ahora].
Relacion relacionPor(List<Hecho> juntos, {required int de, required int a, required int ahora, Personalidad? de0}) {
  if (juntos.isEmpty) return Relacion.ninguna;
  final Personalidad p = de0 ?? const Personalidad({});
  final afecto = _Cuerda(), confianza = _Cuerda(), respeto = _Cuerda(), rivalidad = _Cuerda();
  int antes = juntos.first.cuando;
  void pasa(int meses) {
    for (final c in [afecto, confianza, respeto, rivalidad]) {
      c.enfriar(meses);
    }
  }

  for (final h in juntos) {
    pasa(h.cuando - antes);
    antes = h.cuando;
    final int yo = h.quien.indexOf(de), otro = h.quien.indexOf(a);
    if (yo < 0 || otro < 0) continue;
    // Entre tú y el tuyo, con el rival de los dos delante.
    final Object? mio = h.datos['s'];
    switch (h.tipo) {
      case TipoDeHecho.pelea:
        if (yo > 1 || otro > 1) {
          final int peleador = yo > 1 ? a : de;
          if (mio == peleador) {
            final bool gano = h.quien.first == peleador;
            confianza.mover(gano ? 4 : -2 * p.factor(Rasgo.ego));
            afecto.mover(gano ? 3 : 0);
            respeto.mover(gano ? 2 : 0);
          } else {
            respeto.mover(2);
            rivalidad.mover(3);
          }
          break;
        }
        final bool perdi = yo == 1 && !h.datos.containsKey('r');
        final bool titulo = h.datos.containsKey('t');
        respeto.mover(titulo ? 9 : 6);
        rivalidad.mover((titulo ? 20 : 12) + (perdi ? 6 * p.factor(Rasgo.competitividad) : 0));
        if (perdi) afecto.mover(-4 * p.factor(Rasgo.ego));
      case TipoDeHecho.titulo:
        if (yo > 1 || otro > 1) break;
        respeto.mover(yo == 1 ? 6 : 3);
        rivalidad.mover(yo == 1 ? 10 : 5);
      case TipoDeHecho.retirada:
        respeto.mover(yo == 0 ? 6 : 10);
        rivalidad.mover(-20);
      case TipoDeHecho.juntos:
        confianza.mover(12);
        afecto.mover(8);
        respeto.mover(5);
      case TipoDeHecho.separados:
        confianza.mover(-12 * p.factor(Rasgo.lealtad));
        afecto.mover(-7 * p.factor(Rasgo.lealtad));
      case TipoDeHecho.ayuda:
        final double cuanto = yo == 1 ? 1 : 0.4;
        afecto.mover(16 * cuanto);
        confianza.mover(16 * cuanto);
        respeto.mover(8 * cuanto);
      case TipoDeHecho.desplante:
        if (yo == 0) break;
        afecto.mover(-16 * p.factor(Rasgo.ego));
        confianza.mover(-14);
        rivalidad.mover(6);
      case TipoDeHecho.provocacion:
        afecto.mover(yo == 1 ? -10 * p.factor(Rasgo.impulsividad) : -4);
        rivalidad.mover(yo == 1 ? 15 * p.factor(Rasgo.impulsividad) : 8);
      case TipoDeHecho.respeto:
        respeto.mover(12);
        afecto.mover(7);
        rivalidad.mover(-8);
      case TipoDeHecho.reencuentro:
        afecto.mover(2);
      default:
        break;
    }
  }
  pasa(ahora - antes);
  int medio(_Cuerda c) => (50 + c.v).round().clamp(0, 100);
  return Relacion(
    afecto: medio(afecto),
    confianza: medio(confianza),
    respeto: medio(respeto),
    rivalidad: rivalidad.v.round().clamp(0, 100),
    recuerdos: juntos,
  );
}

/// Cómo se llama lo que hay. Puede ser más de una cosa a la vez.
Set<TipoDeRelacion> tiposDe(Relacion r, {required int de, required int a, bool seguisJuntos = false}) {
  if (!r.seConocen) return const {};
  final sep = r.recuerdos.lastWhere((h) => h.tipo == TipoDeHecho.separados || h.tipo == TipoDeHecho.juntos,
      orElse: () => const Hecho(id: 0, cuando: 0, tipo: TipoDeHecho.vida));
  final bool juntos = seguisJuntos || sep.tipo == TipoDeHecho.juntos;
  final int peleas = r.recuerdos.where((h) => h.tipo == TipoDeHecho.pelea && h.quien.take(2).toSet().containsAll({de, a})).length;
  return {
    if (r.afecto >= 62) TipoDeRelacion.amistad,
    if (r.confianza >= 62) TipoDeRelacion.confianza,
    if (r.confianza <= 38) TipoDeRelacion.desconfianza,
    if (r.respeto >= 56) TipoDeRelacion.respeto,
    if (r.respeto >= 70) TipoDeRelacion.admiracion,
    if (r.rivalidad >= 30) TipoDeRelacion.rivalidad else if (peleas > 0 && r.rivalidad > 0) TipoDeRelacion.competencia,
    if (r.rivalidad >= 45 && r.afecto <= 42) TipoDeRelacion.antagonismo,
    if (juntos && r.confianza >= 70) TipoDeRelacion.lealtad,
    if (juntos && r.recuerdos.any((h) => h.datos['que'] == 'pupilo')) TipoDeRelacion.mentorizacion,
    if (juntos) TipoDeRelacion.dependencia,
    if (r.afecto <= 42 && r.recuerdos.any((h) => h.tipo == TipoDeHecho.juntos || h.tipo == TipoDeHecho.ayuda))
      TipoDeRelacion.deteriorada,
    if (r.afecto <= 25 && r.confianza <= 30) TipoDeRelacion.rota,
  };
}
