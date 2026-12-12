// Las opciones avanzadas de una partida: se eligen al crearla, junto a la
// dificultad, y valen para toda la carrera. Cada una tiene un efecto de verdad
// en el juego:
//   · el mercado de promotoras vivo (lib/mercado.dart);
//   · las lesiones, en el entrenamiento y en la jaula;
//   · cuántos eventos con decisión salen;
//   · la economía: lo que pagan las bolsas de todas las ligas;
//   · los escándalos fuera de la jaula (`tentaciones`);
//   · la duración de la carrera: el cuerpo envejece unos años más tarde.
// Sin interfaz (test/opciones_partida_test.dart).

enum Grado { bajo, normal, alto }

class OpcionesDePartida {
  bool mercadoVivo;
  Grado lesiones;
  Grado eventos;
  Grado economia;
  bool tentaciones;
  bool carreraLarga;

  OpcionesDePartida({
    this.mercadoVivo = true,
    this.lesiones = Grado.normal,
    this.eventos = Grado.normal,
    this.economia = Grado.normal,
    this.tentaciones = true,
    this.carreraLarga = false,
  });

  /// Lo que se multiplica la probabilidad de lesionarse.
  double get factorLesiones => switch (lesiones) {
        Grado.bajo => 0.6,
        Grado.normal => 1.0,
        Grado.alto => 1.5,
      };

  /// Lo que se multiplica la frecuencia de los eventos con decisión.
  double get factorEventos => switch (eventos) {
        Grado.bajo => 0.6,
        Grado.normal => 1.0,
        Grado.alto => 1.6,
      };

  /// Lo que se multiplican las bolsas de todas las ligas.
  double get factorBolsas => switch (economia) {
        Grado.bajo => 0.8,
        Grado.normal => 1.0,
        Grado.alto => 1.25,
      };

  /// Años que se retrasa el declive y la retirada forzosa.
  int get anosDeGracia => carreraLarga ? 3 : 0;

  /// Si es la partida de siempre: así no hace falta enseñar nada.
  bool get porDefecto =>
      mercadoVivo && lesiones == Grado.normal && eventos == Grado.normal && economia == Grado.normal && tentaciones &&
      !carreraLarga;

  Map<String, dynamic> toJson() => {
        'mercado': mercadoVivo,
        'lesiones': lesiones.name,
        'eventos': eventos.name,
        'economia': economia.name,
        'tentaciones': tentaciones,
        'carreraLarga': carreraLarga,
      };

  static Grado _grado(Object? v) => Grado.values.where((g) => g.name == v).firstOrNull ?? Grado.normal;

  static OpcionesDePartida fromJson(Object? raw) {
    if (raw is! Map) return OpcionesDePartida();
    return OpcionesDePartida(
      mercadoVivo: raw['mercado'] != false,
      lesiones: _grado(raw['lesiones']),
      eventos: _grado(raw['eventos']),
      economia: _grado(raw['economia']),
      tentaciones: raw['tentaciones'] != false,
      carreraLarga: raw['carreraLarga'] == true,
    );
  }
}

/// Cómo se llama cada grado de cada opción, para la pantalla.
String nombreDelGrado(String opcion, Grado g) => switch ((opcion, g)) {
      ('lesiones', Grado.bajo) => 'Pocas',
      ('lesiones', Grado.alto) => 'Muchas',
      ('eventos', Grado.bajo) => 'Menos',
      ('eventos', Grado.alto) => 'Más',
      ('economia', Grado.bajo) => 'Dura',
      ('economia', Grado.alto) => 'Generosa',
      _ => 'Normal',
    };
