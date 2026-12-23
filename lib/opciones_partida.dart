// Las opciones avanzadas de una partida: se eligen al crearla, junto a la
// dificultad, y valen para toda la carrera. Cada una tiene un efecto de verdad
// en el juego:
//   · el mercado de promotoras vivo (lib/mercado.dart);
//   · las lesiones, en el entrenamiento y en la jaula;
//   · cuántos eventos con decisión salen;
//   · la economía: lo que pagan las bolsas de todas las ligas;
//   · los escándalos fuera de la jaula (`tentaciones`);
//   · la duración de la carrera: el cuerpo envejece unos años más tarde.
//
// Dos clases de opciones. Las que dan o quitan ventaja (lesiones, economía,
// carrera larga) son DIFICULTAD y viven aquí. Las que cambian cómo se vive el
// mundo (mercado, eventos, escándalos) son REALISMO: aquí solo se asoman, y
// quien las guarda es `ConfiguracionDeRealismo` (lib/realismo_config.dart).
// Sin interfaz (test/realismo_config_test.dart).

import 'realismo_config.dart';

enum Grado { bajo, normal, alto }

class OpcionesDePartida {
  Grado lesiones;
  Grado economia;
  bool carreraLarga;

  /// Cómo funciona cada sistema del mundo.
  final ConfiguracionDeRealismo realismo;

  OpcionesDePartida({
    bool? mercadoVivo,
    this.lesiones = Grado.normal,
    Grado? eventos,
    this.economia = Grado.normal,
    bool? tentaciones,
    this.carreraLarga = false,
    ConfiguracionDeRealismo? realismo,
  }) : realismo = realismo ?? ConfiguracionDeRealismo() {
    if (mercadoVivo != null) this.mercadoVivo = mercadoVivo;
    if (eventos != null) this.eventos = eventos;
    if (tentaciones != null) this.tentaciones = tentaciones;
  }

  bool get mercadoVivo => realismo.activo(Sistema.organizaciones);
  set mercadoVivo(bool v) =>
      realismo.poner(Sistema.organizaciones, realismo.ajuste(Sistema.organizaciones).copia(activo: v));

  bool get tentaciones => realismo.activo(Sistema.escandalos);
  set tentaciones(bool v) => realismo.poner(Sistema.escandalos, realismo.ajuste(Sistema.escandalos).copia(activo: v));

  Grado get eventos => switch (realismo.frecuencia) {
        Frecuencia.muyBaja || Frecuencia.baja => Grado.bajo,
        Frecuencia.normal => Grado.normal,
        Frecuencia.alta => Grado.alto,
      };
  set eventos(Grado g) => realismo.frecuencia = switch (g) {
        Grado.bajo => Frecuencia.baja,
        Grado.normal => Frecuencia.normal,
        Grado.alto => Frecuencia.alta,
      };

  /// Lo que se multiplica la probabilidad de lesionarse.
  double get factorLesiones => switch (lesiones) {
        Grado.bajo => 0.6,
        Grado.normal => 1.0,
        Grado.alto => 1.5,
      };

  /// Lo que se multiplica la frecuencia de los eventos con decisión.
  double get factorEventos => realismo.factorDeFrecuencia;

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
      !carreraLarga &&
      realismo.perfil == Perfil.equilibrada;

  Map<String, dynamic> toJson() => {
        'mercado': mercadoVivo,
        'lesiones': lesiones.name,
        'eventos': eventos.name,
        'economia': economia.name,
        'tentaciones': tentaciones,
        'carreraLarga': carreraLarga,
        'realismo': realismo.toJson(),
      };

  static Grado _grado(Object? v) => Grado.values.where((g) => g.name == v).firstOrNull ?? Grado.normal;

  static OpcionesDePartida fromJson(Object? raw) {
    if (raw is! Map) return OpcionesDePartida();
    final Object? realismo = raw['realismo'];
    if (realismo is Map) {
      return OpcionesDePartida(
        lesiones: _grado(raw['lesiones']),
        economia: _grado(raw['economia']),
        carreraLarga: raw['carreraLarga'] == true,
        realismo: ConfiguracionDeRealismo.fromJson(realismo),
      );
    }
    // Una partida de antes: lo que eligió al crearla, y lo demás como estaba.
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
