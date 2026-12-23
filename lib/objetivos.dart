// Los objetivos de la temporada: lo que tu equipo se marca cada año, o lo que
// tu pupilo quiere si le entrenas. Tres por año, elegidos según dónde estás:
// un campeón tiene que defender, un top 5 ir a por el cinturón, alguien sin
// clasificar entrar en el ranking o firmar con una liga mayor.
//
// Se miden con las peleas de la carrera de este año (el historial), el puesto,
// los seguidores y la liga. Cumplirlos da dinero, reputación y moral; fallarlos
// al cerrar el año, algo de moral (y confianza en el entrenador).
//
// Sin interfaz (test/objetivos_test.dart).
import 'dart:math';

import 'azar.dart';

enum TipoObjetivo { victorias, peleas, finalizaciones, top, titulo, defensas, invicto, seguidores, ascenso }

class Objetivo {
  final TipoObjetivo tipo;

  /// Lo que hay que conseguir: peleas, puesto, seguidores...
  final int meta;

  /// Desde dónde se empezó (el prestigio de la liga, para el ascenso).
  final int base;

  bool cumplido;
  bool fallado;

  Objetivo(this.tipo, this.meta, {this.base = 0, this.cumplido = false, this.fallado = false});

  bool get abierto => !cumplido && !fallado;

  Map<String, dynamic> toJson() => {'t': tipo.index, 'm': meta, 'b': base, 'c': cumplido, 'f': fallado};

  static Objetivo? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final int t = (raw['t'] as num?)?.toInt() ?? -1;
    if (t < 0 || t >= TipoObjetivo.values.length) return null;
    return Objetivo(
      TipoObjetivo.values[t],
      (raw['m'] as num?)?.toInt() ?? 1,
      base: (raw['b'] as num?)?.toInt() ?? 0,
      cumplido: raw['c'] == true,
      fallado: raw['f'] == true,
    );
  }
}

/// Lo que llevas de temporada, para medir los objetivos.
class MarcadorDeTemporada {
  final int victorias, derrotas, peleas, finalizaciones, titulosGanados;

  /// El puesto: 0 campeón, 1 a 15 clasificado, otro número sin clasificar.
  final int rango;
  final int seguidores;

  /// El prestigio de tu liga ahora.
  final int prestigio;

  const MarcadorDeTemporada({
    this.victorias = 0,
    this.derrotas = 0,
    this.peleas = 0,
    this.finalizaciones = 0,
    this.titulosGanados = 0,
    this.rango = 99,
    this.seguidores = 0,
    this.prestigio = 0,
  });

  bool get clasificado => rango >= 0 && rango <= 15;
}

/// Si [o] está cumplido con lo que llevas. El de acabar invicto solo se puede
/// dar por bueno al cerrar el año ([finDeAno]).
bool cumpleObjetivo(Objetivo o, MarcadorDeTemporada m, {bool finDeAno = false}) => switch (o.tipo) {
      TipoObjetivo.victorias => m.victorias >= o.meta,
      TipoObjetivo.peleas => m.peleas >= o.meta,
      TipoObjetivo.finalizaciones => m.finalizaciones >= o.meta,
      TipoObjetivo.top => m.rango >= 0 && m.rango <= o.meta,
      TipoObjetivo.titulo => m.titulosGanados >= 1 && m.rango == 0,
      TipoObjetivo.defensas => m.titulosGanados >= o.meta,
      TipoObjetivo.invicto => finDeAno && m.peleas >= o.meta && m.derrotas == 0,
      TipoObjetivo.seguidores => m.seguidores >= o.meta,
      TipoObjetivo.ascenso => m.prestigio > o.base,
    };

/// Un objetivo que ya no se puede cumplir antes de que acabe el año.
bool objetivoImposible(Objetivo o, MarcadorDeTemporada m) => o.tipo == TipoObjetivo.invicto && m.derrotas > 0;

/// [deporte]: viviendo de otro deporte no hay peleas ni ligas.
String textoDelObjetivo(Objetivo o, {bool deporte = false}) => deporte ? _enOtroDeporte(o) : switch (o.tipo) {
      TipoObjetivo.victorias => o.meta == 1 ? 'Gana una pelea' : 'Gana ${o.meta} peleas',
      TipoObjetivo.peleas => 'Pelea ${o.meta} veces',
      TipoObjetivo.finalizaciones => o.meta == 1 ? 'Gana una pelea antes del límite' : 'Gana ${o.meta} peleas antes del límite',
      TipoObjetivo.top => 'Entra en el top ${o.meta}',
      TipoObjetivo.titulo => 'Gana un cinturón',
      TipoObjetivo.defensas => o.meta == 1 ? 'Defiende el cinturón' : 'Defiende el cinturón ${o.meta} veces',
      TipoObjetivo.invicto => 'Acaba el año sin perder (al menos ${o.meta} peleas)',
      TipoObjetivo.seguidores => 'Llega a ${_miles(o.meta)} seguidores',
      TipoObjetivo.ascenso => 'Firma con una liga mayor',
    };

String _enOtroDeporte(Objetivo o) => switch (o.tipo) {
      TipoObjetivo.victorias => o.meta == 1 ? 'Gana un combate' : 'Gana ${o.meta} combates',
      TipoObjetivo.peleas => o.meta == 1 ? 'Compite una vez' : 'Haz ${o.meta} combates',
      TipoObjetivo.finalizaciones => o.meta == 1 ? 'Gana un combate antes del final' : 'Gana ${o.meta} combates antes del final',
      TipoObjetivo.top => 'Métete entre los ${o.meta} primeros de tu categoría',
      TipoObjetivo.titulo => 'Gana un título grande',
      TipoObjetivo.defensas => o.meta == 1 ? 'Gana otra vez con el título en juego' : 'Gana ${o.meta} veces con el título en juego',
      TipoObjetivo.invicto => 'Acaba el año sin perder (al menos ${o.meta} combates)',
      TipoObjetivo.ascenso => 'Compite un escalón más arriba',
      _ => textoDelObjetivo(o),
    };

/// Cómo vas: "1/2", "#8", "41.200"...
String textoDelProgreso(Objetivo o, MarcadorDeTemporada m) => switch (o.tipo) {
      TipoObjetivo.victorias => '${min(m.victorias, o.meta)}/${o.meta}',
      TipoObjetivo.peleas => '${min(m.peleas, o.meta)}/${o.meta}',
      TipoObjetivo.finalizaciones => '${min(m.finalizaciones, o.meta)}/${o.meta}',
      TipoObjetivo.top => m.rango == 0 ? 'campeón' : (m.clasificado ? '#${m.rango}' : 'sin clasificar'),
      TipoObjetivo.titulo => m.rango == 0 ? 'campeón' : (m.clasificado ? '#${m.rango}' : 'sin clasificar'),
      TipoObjetivo.defensas => '${min(m.titulosGanados, o.meta)}/${o.meta}',
      TipoObjetivo.invicto => '${m.victorias}-${m.derrotas}',
      TipoObjetivo.seguidores => _miles(m.seguidores),
      TipoObjetivo.ascenso => o.cumplido ? 'hecho' : 'pendiente',
    };

String _miles(int n) {
  final String s = n.toString();
  final StringBuffer b = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
    b.write(s[i]);
  }
  return b.toString();
}

/// Lo que vale cumplirlo, en bolsas de tu liga: el cinturón, la que más.
double pesoDelObjetivo(TipoObjetivo t) => switch (t) {
      TipoObjetivo.titulo => 1.5,
      TipoObjetivo.defensas => 1.0,
      TipoObjetivo.top || TipoObjetivo.ascenso || TipoObjetivo.invicto => 0.8,
      TipoObjetivo.victorias || TipoObjetivo.finalizaciones => 0.5,
      TipoObjetivo.peleas || TipoObjetivo.seguidores => 0.3,
    };

/// El premio en dinero: [bolsa] es la bolsa base de tu liga.
int premioDelObjetivo(TipoObjetivo t, int bolsa) => ((bolsa * pesoDelObjetivo(t)).clamp(500, 60000) / 50).round() * 50;

/// Reputación por cumplirlo.
int reputacionDelObjetivo(TipoObjetivo t) => t == TipoObjetivo.titulo ? 4 : (pesoDelObjetivo(t) >= 0.8 ? 3 : 2);

/// Los tres objetivos del año para quien está en [m] (el marcador al empezar).
/// [mes] es el mes en que se fijan: empezados tarde, piden menos.
/// [ligaMaxima]: ya estás en la liga de más prestigio y no hay a dónde subir.
List<Objetivo> objetivosPara(MarcadorDeTemporada m, {required int mes, required bool ligaMaxima, Random? rng}) {
  final Random r = rng ?? nuevoAzar();
  final bool tarde = mes >= 7;
  int n(int x) => tarde ? max(1, x ~/ 2) : x;
  final int seguidoresMeta = ((max(m.seguidores, 1000) * (tarde ? 1.15 : 1.3)) / 500).ceil() * 500;
  final List<Objetivo> o = [];
  if (m.rango == 0) {
    o.add(Objetivo(TipoObjetivo.defensas, n(2)));
    o.add(r.nextBool() ? Objetivo(TipoObjetivo.invicto, n(2)) : Objetivo(TipoObjetivo.finalizaciones, 1));
    o.add(Objetivo(TipoObjetivo.seguidores, seguidoresMeta));
  } else if (m.clasificado && m.rango <= 5) {
    o.add(Objetivo(TipoObjetivo.titulo, 1));
    o.add(Objetivo(TipoObjetivo.victorias, n(2)));
    o.add(r.nextBool() ? Objetivo(TipoObjetivo.finalizaciones, 1) : Objetivo(TipoObjetivo.seguidores, seguidoresMeta));
  } else if (m.clasificado) {
    o.add(Objetivo(TipoObjetivo.top, 5));
    o.add(Objetivo(TipoObjetivo.victorias, n(2)));
    o.add(Objetivo(TipoObjetivo.finalizaciones, 1));
  } else {
    o.add(ligaMaxima || r.nextBool() ? Objetivo(TipoObjetivo.top, 15) : Objetivo(TipoObjetivo.ascenso, 1, base: m.prestigio));
    o.add(Objetivo(TipoObjetivo.victorias, n(3)));
    o.add(r.nextBool() ? Objetivo(TipoObjetivo.peleas, n(3)) : Objetivo(TipoObjetivo.seguidores, seguidoresMeta));
  }
  return o;
}
