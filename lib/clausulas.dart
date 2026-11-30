// La letra pequeña de los patrocinios. Un contrato de marca no es solo un fijo
// al mes: lleva primas por ganar o por acabar peleas, rebajas si pierdes,
// exclusividad (no puedes llevar dos marcas de bebida), obligaciones (publicar,
// ir a eventos, que cansan) y cláusulas para salir: la moral, que rescinde y te
// reclama dinero tras un escándalo, y la de rendimiento, que deja ir a la marca
// tras una mala racha. Las que pagan por resultados dan menos fijo.
//
// En modo entrenador las marcas patrocinan a tu gimnasio: algunas pagan
// primas por las victorias de tu establo. Sin interfaz (test/clausulas_test.dart).
import 'dart:math';

import 'shop.dart';

enum TipoDeClausula {
  primaPorVictoria,
  primaPorFinal,
  rebajaPorDerrota,
  exclusividad,
  publicaciones,
  eventos,
  moral,
  rendimiento,
  primaDelEstablo,
}

enum CategoriaDeMarca { ropa, bebida, suplementos, apuestas, tecnologia, motor, local, otros }

String nombreDeCategoria(CategoriaDeMarca c) => switch (c) {
      CategoriaDeMarca.ropa => 'ropa y equipamiento',
      CategoriaDeMarca.bebida => 'bebidas',
      CategoriaDeMarca.suplementos => 'suplementos',
      CategoriaDeMarca.apuestas => 'apuestas',
      CategoriaDeMarca.tecnologia => 'tecnología',
      CategoriaDeMarca.motor => 'motor',
      CategoriaDeMarca.local => 'comercio local',
      CategoriaDeMarca.otros => 'otros',
    };

/// De qué es la marca, por su nombre y su descripción.
CategoriaDeMarca categoriaDe(Sponsor s) {
  final String t = '${s.name} ${s.description}'.toLowerCase();
  bool hay(List<String> p) => p.any(t.contains);
  if (hay(['apuesta'])) return CategoriaDeMarca.apuestas;
  if (hay(['bebida', 'energ', 'isotónic', 'isotonic', 'cerveza', 'vodka', 'zumo', 'café', 'cafeter', 'bodega'])) {
    return CategoriaDeMarca.bebida;
  }
  if (hay(['suplement', 'prote', 'nutri', 'barrita', 'vitamina', 'laboratorio'])) return CategoriaDeMarca.suplementos;
  if (hay(['coche', 'moto', 'motor', 'rent a car', 'aerolínea', 'aerolinea'])) return CategoriaDeMarca.motor;
  if (hay(['ropa', 'kimono', 'guantes', 'equipamiento', 'equipación', 'streetwear', 'protecci', 'calzado', 'vendas', 'gafas'])) {
    return CategoriaDeMarca.ropa;
  }
  if (hay(['tecnolog', 'wearable', 'reloj', 'app ', 'móvil', 'movil', 'streaming', 'cámara', 'camara', 'videojuego', 'cripto', 'banco'])) {
    return CategoriaDeMarca.tecnologia;
  }
  if (hay(['barrio', 'local', 'bar ', 'panader', 'carnicer', 'taller', 'barber', 'tatuaj', 'asador', 'tienda'])) {
    return CategoriaDeMarca.local;
  }
  return CategoriaDeMarca.otros;
}

class Clausula {
  final TipoDeClausula tipo;

  /// Lo que vale: dinero en las primas, la rebaja y la moral; publicaciones o
  /// eventos al mes en las obligaciones; derrotas seguidas en la de
  /// rendimiento.
  final int valor;

  const Clausula(this.tipo, [this.valor = 0]);

  Map<String, dynamic> toJson() => {'t': tipo.name, 'v': valor};

  static Clausula? fromJson(Object? raw) {
    if (raw is! Map) return null;
    for (final t in TipoDeClausula.values) {
      if (t.name == raw['t']) return Clausula(t, (raw['v'] as num?)?.toInt() ?? 0);
    }
    return null;
  }
}

/// La cláusula contada, para la oferta y para la app Marcas.
String textoDeClausula(Clausula c, CategoriaDeMarca categoria) => switch (c.tipo) {
      TipoDeClausula.primaPorVictoria => 'Prima de \$${c.valor} por cada victoria',
      TipoDeClausula.primaPorFinal => 'Prima de \$${c.valor} si acabas antes del límite',
      TipoDeClausula.rebajaPorDerrota => 'Te descuentan \$${c.valor} por cada derrota',
      TipoDeClausula.exclusividad => 'Exclusividad: ninguna otra marca de ${nombreDeCategoria(categoria)}',
      TipoDeClausula.publicaciones => '${c.valor} publicaciones al mes en tus redes',
      TipoDeClausula.eventos => '${c.valor} ${c.valor == 1 ? 'evento' : 'eventos'} al mes con la marca (cansan)',
      TipoDeClausula.moral => 'Cláusula moral: tras un escándalo rescinde y reclama \$${c.valor}',
      TipoDeClausula.rendimiento => 'Rendimiento: con ${c.valor} derrotas seguidas puede irse',
      TipoDeClausula.primaDelEstablo => 'Prima de \$${c.valor} por cada victoria de tu establo',
    };

/// Si la cláusula es buena para ti (primas), mala (rebajas, salidas) u
/// obligación: para pintarla.
int tonoDeClausula(TipoDeClausula t) => switch (t) {
      TipoDeClausula.primaPorVictoria || TipoDeClausula.primaPorFinal || TipoDeClausula.primaDelEstablo => 1,
      TipoDeClausula.rebajaPorDerrota || TipoDeClausula.moral || TipoDeClausula.rendimiento => -1,
      _ => 0,
    };

/// La letra pequeña de un contrato con [s]: más cláusulas cuanto más paga.
/// Devuelve las cláusulas y el fijo al mes (más bajo si paga por resultados).
(List<Clausula>, int) clausulasPara(Sponsor s, Random rng, {bool entrenando = false}) {
  final int fijo = s.monthlyIncome;
  final int nivel = fijo >= 8000 ? 3 : (fijo >= 1500 ? 2 : 1);
  final List<Clausula> c = [];
  int redondo(double x) => max(50, (x / 50).round() * 50);

  // Por resultados: la mitad de las marcas.
  if (rng.nextInt(100) < 50) {
    if (entrenando && rng.nextBool()) {
      c.add(Clausula(TipoDeClausula.primaDelEstablo, redondo(fijo * 0.25)));
    } else if (rng.nextBool()) {
      c.add(Clausula(TipoDeClausula.primaPorFinal, redondo(fijo * 0.8)));
    } else {
      c.add(Clausula(TipoDeClausula.primaPorVictoria, redondo(fijo * 0.5)));
    }
  }
  if (nivel >= 2 && rng.nextInt(100) < 30) c.add(Clausula(TipoDeClausula.rebajaPorDerrota, redondo(fijo * 0.3)));
  if (nivel >= 2 && rng.nextInt(100) < (nivel == 3 ? 70 : 35)) c.add(const Clausula(TipoDeClausula.exclusividad));
  // Obligaciones: casi todas piden algo.
  if (rng.nextInt(100) < 60) {
    c.add(Clausula(TipoDeClausula.publicaciones, 2 + rng.nextInt(3)));
  } else if (nivel >= 2) {
    c.add(Clausula(TipoDeClausula.eventos, nivel >= 3 ? 1 + rng.nextInt(2) : 1));
  }
  if (nivel == 3 || (nivel == 2 && rng.nextInt(100) < 40)) {
    c.add(Clausula(TipoDeClausula.moral, redondo(fijo * 2)));
  }
  if (nivel >= 2 && rng.nextInt(100) < 35) c.add(Clausula(TipoDeClausula.rendimiento, 2 + rng.nextInt(2)));

  // Lo que se paga por resultados se quita del fijo.
  final bool porResultados = c.any((x) => tonoDeClausula(x.tipo) > 0);
  return (c, porResultados ? redondo(fijo * 0.85) : fijo);
}

bool tieneClausula(List<Clausula> c, TipoDeClausula t) => c.any((x) => x.tipo == t);

int valorDeClausula(List<Clausula> c, TipoDeClausula t) =>
    c.where((x) => x.tipo == t).fold(0, (a, x) => a + x.valor);
