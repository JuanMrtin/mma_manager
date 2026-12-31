// La configuración de realismo de una partida: un solo sitio que dice a cada
// sistema del juego cómo tiene que funcionar (ESPECIFICACION_REALISMO.md, §2,
// §20.1 y §52).
//
// Cuatro cosas distintas, y ninguna es la dificultad:
//   · activo: si ese sistema está en la partida;
//   · profundidad: simple o completa;
//   · gestión: quién decide, tú, tú con una propuesta delante o el juego solo;
//   · avisos: cuánto te cuenta.
//
// Los sistemas preguntan con [modoDe] y no miran nada más: así todos entienden
// lo mismo por "automático" o "simplificado". Cada uno entra en [kEnUso] cuando
// de verdad obedece; hasta entonces no se enseña en ninguna pantalla.
//
// Cambiar algo nunca borra datos: apagar un sistema deja de generar cosas y
// encenderlo sigue desde hoy, sin inventar lo que no pasó.
//
// Sin interfaz (test/realismo_config_test.dart).
import 'dart:convert';

/// Los sistemas que se pueden ajustar por separado (§52.3).
enum Sistema {
  entrenamiento, potencial, recuperacion, equipoTecnico, companeros, gimnasios, entrenadores,
  relaciones, representantes, vida, escandalos, agenda, economia, patrimonio,
  organizaciones, promotoras, aficionados, comunidades, rumores, redes, prensa,
  acontecimientos, archivo, generaciones, disciplinas,
  // Los de la Fase 10.
  familia, amistades, caracter, historias, rivalidades, conflictos, opiniones, preparacion,
  inversiones, documentales, premios, records, eternos, cronologia,
}

/// Los que hoy obedecen a la configuración. Crece fase a fase.
const Set<Sistema> kEnUso = {
  Sistema.organizaciones, Sistema.acontecimientos, Sistema.escandalos, Sistema.archivo, Sistema.relaciones,
  Sistema.equipoTecnico, Sistema.vida, Sistema.agenda, Sistema.gimnasios, Sistema.entrenadores, Sistema.companeros,
  Sistema.potencial, Sistema.representantes, Sistema.promotoras, Sistema.aficionados, Sistema.comunidades, Sistema.rumores,
  Sistema.economia, Sistema.patrimonio, Sistema.generaciones, Sistema.disciplinas, Sistema.redes, Sistema.prensa,
  Sistema.entrenamiento, Sistema.recuperacion, Sistema.familia, Sistema.amistades, Sistema.caracter, Sistema.historias,
  Sistema.rivalidades, Sistema.conflictos, Sistema.opiniones, Sistema.preparacion, Sistema.inversiones,
  Sistema.documentales, Sistema.premios, Sistema.records, Sistema.eternos, Sistema.cronologia,
};

enum Profundidad { simple, completa }

enum Gestion { manual, asistida, automatica }

enum Avisos { importante, normal, todo }

enum Frecuencia { muyBaja, baja, normal, alta }

/// Cómo tiene que funcionar un sistema: la única pregunta que hacen los demás.
enum Modo { apagado, automatico, simplificado, completo }

enum Perfil { rapida, equilibrada, avanzada, hiperrealista, personalizada }

class Ajuste {
  final bool activo;
  final Profundidad profundidad;
  final Gestion gestion;
  final Avisos avisos;

  const Ajuste({
    this.activo = true,
    this.profundidad = Profundidad.completa,
    this.gestion = Gestion.manual,
    this.avisos = Avisos.normal,
  });

  Ajuste copia({bool? activo, Profundidad? profundidad, Gestion? gestion, Avisos? avisos}) => Ajuste(
        activo: activo ?? this.activo,
        profundidad: profundidad ?? this.profundidad,
        gestion: gestion ?? this.gestion,
        avisos: avisos ?? this.avisos,
      );

  @override
  bool operator ==(Object other) =>
      other is Ajuste &&
      other.activo == activo &&
      other.profundidad == profundidad &&
      other.gestion == gestion &&
      other.avisos == avisos;

  @override
  int get hashCode => Object.hash(activo, profundidad, gestion, avisos);

  List<dynamic> toJson() => [activo ? 1 : 0, profundidad.name, gestion.name, avisos.name];

  static Ajuste fromJson(Object? raw, Ajuste siFalta) {
    if (raw is! List || raw.length < 4) return siFalta;
    return Ajuste(
      activo: raw[0] != 0,
      profundidad: _de(Profundidad.values, raw[1], siFalta.profundidad),
      gestion: _de(Gestion.values, raw[2], siFalta.gestion),
      avisos: _de(Avisos.values, raw[3], siFalta.avisos),
    );
  }
}

T _de<T extends Enum>(List<T> valores, Object? nombre, T siFalta) =>
    valores.where((v) => v.name == nombre).firstOrNull ?? siFalta;

/// Lo que necesita un sistema a fondo para tener sentido (§2.5). Con
/// profundidad simple no exige nada: usa su versión sencilla.
const Map<Sistema, List<Sistema>> kDependencias = {
  Sistema.gimnasios: [Sistema.entrenadores, Sistema.companeros],
  Sistema.relaciones: [Sistema.archivo],
  Sistema.representantes: [Sistema.economia],
  Sistema.promotoras: [Sistema.economia, Sistema.organizaciones],
  Sistema.patrimonio: [Sistema.economia],
  Sistema.comunidades: [Sistema.aficionados],
  Sistema.rumores: [Sistema.aficionados],
  Sistema.familia: [Sistema.vida],
  Sistema.amistades: [Sistema.vida],
  Sistema.agenda: [Sistema.vida],
  Sistema.historias: [Sistema.relaciones],
  Sistema.conflictos: [Sistema.companeros],
  Sistema.opiniones: [Sistema.potencial],
  Sistema.inversiones: [Sistema.economia],
  Sistema.eternos: [Sistema.generaciones],
};

/// Un cambio que hiciste con la partida en marcha.
class CambioDeAjuste {
  final int ano;
  final int mes;
  final Sistema sistema;
  final Ajuste antes;
  final Ajuste despues;

  const CambioDeAjuste(this.ano, this.mes, this.sistema, this.antes, this.despues);

  List<dynamic> toJson() => [ano, mes, sistema.name, antes.toJson(), despues.toJson()];

  static CambioDeAjuste? fromJson(Object? raw) {
    if (raw is! List || raw.length < 5 || raw[0] is! int || raw[1] is! int) return null;
    final Sistema? s = Sistema.values.where((x) => x.name == raw[2]).firstOrNull;
    if (s == null) return null;
    return CambioDeAjuste(raw[0] as int, raw[1] as int, s, Ajuste.fromJson(raw[3], const Ajuste()),
        Ajuste.fromJson(raw[4], const Ajuste()));
  }
}

/// Los ajustes con los que empieza cada perfil. Equilibrada es el juego tal
/// como es hoy: las partidas de antes entran por ahí y no notan nada.
Ajuste ajusteDe(Perfil p, Sistema s) => switch (p) {
      Perfil.rapida => Ajuste(
          activo: !const {
            Sistema.vida, Sistema.familia, Sistema.amistades, Sistema.escandalos, Sistema.agenda, Sistema.comunidades,
            Sistema.conflictos, Sistema.inversiones,
          }.contains(s),
          profundidad: Profundidad.simple,
          gestion: Gestion.automatica,
          avisos: Avisos.importante,
        ),
      Perfil.equilibrada || Perfil.personalizada => const Ajuste(),
      Perfil.avanzada => const Ajuste(gestion: Gestion.asistida),
      Perfil.hiperrealista => const Ajuste(avisos: Avisos.todo),
    };

Frecuencia frecuenciaDe(Perfil p) => switch (p) {
      Perfil.rapida => Frecuencia.baja,
      Perfil.equilibrada || Perfil.personalizada => Frecuencia.normal,
      Perfil.avanzada || Perfil.hiperrealista => Frecuencia.alta,
    };

class ConfiguracionDeRealismo {
  static const int version = 1;

  /// Cambios que se recuerdan.
  static const int kCambiosGuardados = 60;

  /// De qué perfil partiste. Es un punto de partida: se puede tocar todo.
  Perfil origen;

  /// El nombre de tu configuración, si se lo pusiste.
  String nombre;

  /// El día que se creó la partida (AAAA-MM-DD). Vacío en las de antes: no se
  /// inventa.
  final String creada;

  Frecuencia frecuencia;
  final Map<Sistema, Ajuste> _ajustes;
  final List<CambioDeAjuste> cambios;

  ConfiguracionDeRealismo({
    this.origen = Perfil.equilibrada,
    this.nombre = '',
    this.creada = '',
    Frecuencia? frecuencia,
    Map<Sistema, Ajuste>? ajustes,
    List<CambioDeAjuste>? cambios,
  })  : frecuencia = frecuencia ?? frecuenciaDe(origen),
        _ajustes = {...?ajustes},
        cambios = cambios ?? [];

  Ajuste ajuste(Sistema s) => _ajustes[s] ?? ajusteDe(origen, s);

  /// El perfil que enseñar: si has tocado algo, es tuyo.
  Perfil get perfil {
    if (frecuencia != frecuenciaDe(origen)) return Perfil.personalizada;
    return Sistema.values.every((s) => ajuste(s) == ajusteDe(origen, s)) ? origen : Perfil.personalizada;
  }

  /// Cómo tiene que funcionar [s] ahora mismo.
  Modo modoDe(Sistema s) {
    final Ajuste a = ajuste(s);
    if (!a.activo) return Modo.apagado;
    if (a.gestion == Gestion.automatica) return Modo.automatico;
    return a.profundidad == Profundidad.simple ? Modo.simplificado : Modo.completo;
  }

  bool activo(Sistema s) => ajuste(s).activo;

  /// Lo que se multiplica la frecuencia de los eventos con decisión.
  double get factorDeFrecuencia => switch (frecuencia) {
        Frecuencia.muyBaja => 0.35,
        Frecuencia.baja => 0.6,
        Frecuencia.normal => 1.0,
        Frecuencia.alta => 1.6,
      };

  /// Los otros sistemas que también habría que cambiar para poner [nuevo] en
  /// [s]: los que necesita, si se enciende a fondo; los que lo necesitan, si se
  /// apaga. Vacío si no arrastra a nadie. Se enseña antes de aplicar nada.
  Map<Sistema, Ajuste> loQueArrastra(Sistema s, Ajuste nuevo) {
    final Map<Sistema, Ajuste> res = {};
    void mirar(Sistema x, Ajuste a) {
      if (a.activo && a.profundidad == Profundidad.completa) {
        for (final n in kDependencias[x] ?? const <Sistema>[]) {
          final Ajuste suyo = res[n] ?? ajuste(n);
          if (suyo.activo || n == s) continue;
          res[n] = suyo.copia(activo: true);
          mirar(n, res[n]!);
        }
      }
      if (!a.activo) {
        for (final e in kDependencias.entries) {
          final Ajuste suyo = res[e.key] ?? ajuste(e.key);
          if (!e.value.contains(x) || !suyo.activo || suyo.profundidad == Profundidad.simple || e.key == s) continue;
          // Si tiene versión sencilla, pasa a ella, que no necesita a nadie; si
          // solo está o no está, se apaga con él.
          final bool sencilla = kOpciones[e.key]?.simple != null;
          res[e.key] = sencilla ? suyo.copia(profundidad: Profundidad.simple) : suyo.copia(activo: false);
          if (!sencilla) mirar(e.key, res[e.key]!);
        }
      }
    }

    mirar(s, nuevo);
    return res;
  }

  /// Cambia un sistema y lo que arrastra, y lo deja apuntado.
  void cambiar(Sistema s, Ajuste nuevo, {required int ano, required int mes}) {
    final Map<Sistema, Ajuste> todo = {...loQueArrastra(s, nuevo), s: nuevo};
    todo.forEach((x, a) {
      final Ajuste antes = ajuste(x);
      if (antes == a) return;
      _ajustes[x] = a;
      cambios.add(CambioDeAjuste(ano, mes, x, antes, a));
    });
    if (cambios.length > kCambiosGuardados) cambios.removeRange(0, cambios.length - kCambiosGuardados);
  }

  /// Pasa a [p] con la partida en marcha: lo que cambie queda apuntado.
  void cambiarDePerfil(Perfil p, {required int ano, required int mes}) => ponerEntera(ConfiguracionDeRealismo(origen: p), ano: ano, mes: mes);

  /// Coge los ajustes de [otra] (un perfil o una de las guardadas).
  void ponerEntera(ConfiguracionDeRealismo otra, {required int ano, required int mes}) {
    final antes = {for (final s in Sistema.values) s: ajuste(s)};
    origen = otra.origen;
    nombre = otra.nombre;
    frecuencia = otra.frecuencia;
    _ajustes
      ..clear()
      ..addAll(otra._ajustes);
    for (final s in Sistema.values) {
      if (ajuste(s) != antes[s]) cambios.add(CambioDeAjuste(ano, mes, s, antes[s]!, ajuste(s)));
    }
    if (cambios.length > kCambiosGuardados) cambios.removeRange(0, cambios.length - kCambiosGuardados);
  }

  ConfiguracionDeRealismo copia() => ConfiguracionDeRealismo.fromJson(jsonDecode(jsonEncode(toJson())) as Map);

  /// Que nada quede a medias: lo que le falte a cada sistema, se arregla.
  void cuadrar() {
    for (int i = 0; i < Sistema.values.length; i++) {
      bool toco = false;
      for (final e in kDependencias.entries) {
        final Ajuste a = ajuste(e.key);
        if (!a.activo || a.profundidad == Profundidad.simple || e.value.every(activo)) continue;
        _ajustes[e.key] = kOpciones[e.key]?.simple != null ? a.copia(profundidad: Profundidad.simple) : a.copia(activo: false);
        toco = true;
      }
      if (!toco) return;
    }
  }

  /// Lo que se nota si se cambia por [otra], agrupado: lo que se enciende, lo
  /// que se apaga, lo que se simplifica, lo que pasa a ir solo y el resto.
  Map<String, List<Sistema>> loQueCambia(ConfiguracionDeRealismo otra) {
    final Map<String, List<Sistema>> l = {};
    for (final s in diferencias(otra)) {
      final OpcionDeRealismo? o = kOpciones[s];
      if (o == null) continue;
      final bool antes = activo(s) || o.apagado == null, luego = otra.activo(s) || o.apagado == null;
      final Ajuste a = otra.ajuste(s), b = ajuste(s);
      final String como = antes && !luego
          ? 'Se apagan'
          : !antes && luego
              ? 'Se encienden'
              : a.gestion == Gestion.automatica && b.gestion != Gestion.automatica && o.solo != null
                  ? 'Van solos'
                  : a.profundidad == Profundidad.simple && b.profundidad != Profundidad.simple && o.simple != null
                      ? 'Más sencillos'
                      : a.gestion == Gestion.asistida && o.asistida && b.gestion != Gestion.asistida
                          ? 'Con consejo'
                          : a.gestion == Gestion.manual && b.gestion != Gestion.manual && (o.solo != null || o.asistida)
                              ? 'Los llevas tú'
                              : a.profundidad == Profundidad.completa && b.profundidad != Profundidad.completa && o.simple != null
                                  ? 'Más a fondo'
                                  : 'Te cuentan otra cosa';
      (l[como] ??= []).add(s);
    }
    return l;
  }

  /// En qué se diferencia de [otra]: los sistemas que cambiarían.
  List<Sistema> diferencias(ConfiguracionDeRealismo otra) =>
      [for (final s in Sistema.values) if (_loQueSeNota(s, ajuste(s)) != _loQueSeNota(s, otra.ajuste(s))) s];

  /// Un ajuste al crear la partida: todavía no hay nada que apuntar.
  void poner(Sistema s, Ajuste nuevo) => _ajustes[s] = nuevo;

  Map<String, dynamic> toJson() => {
        'v': version,
        'origen': origen.name,
        if (nombre.isNotEmpty) 'nombre': nombre,
        if (creada.isNotEmpty) 'creada': creada,
        'frecuencia': frecuencia.name,
        'ajustes': {
          for (final e in _ajustes.entries)
            if (e.value != ajusteDe(origen, e.key)) e.key.name: e.value.toJson(),
        },
        if (cambios.isNotEmpty) 'cambios': [for (final c in cambios) c.toJson()],
      };

  static ConfiguracionDeRealismo fromJson(Map raw) {
    final Perfil origen = _de(Perfil.values, raw['origen'], Perfil.equilibrada);
    final Object? a = raw['ajustes'], c = raw['cambios'], n = raw['nombre'], dia = raw['creada'];
    return ConfiguracionDeRealismo(
      origen: origen,
      nombre: n is String ? n : '',
      creada: dia is String ? dia : '',
      frecuencia: _de(Frecuencia.values, raw['frecuencia'], frecuenciaDe(origen)),
      ajustes: {
        if (a is Map)
          for (final s in Sistema.values)
            if (a.containsKey(s.name)) s: Ajuste.fromJson(a[s.name], ajusteDe(origen, s)),
      },
      cambios: [
        if (c is List)
          for (final x in c) ?CambioDeAjuste.fromJson(x),
      ],
    );
  }
}

/// Dónde sale cada sistema en la pantalla (§2.3).
enum Apartado {
  vida('Vida personal'), relaciones('Relaciones'), carrera('Carrera deportiva'), mundo('Mundo del MMA'),
  economia('Dinero'), medios('Medios y popularidad'), historia('Historia');

  final String nombre;
  const Apartado(this.nombre);
}

/// Lo que se puede tocar de un sistema, con sus palabras. Solo se ofrece lo que
/// de verdad cambia algo: si [simple] es null, no tiene versión sencilla; si
/// [solo] es null, nadie lo lleva por ti; si [apagado] es null, no se apaga.
class OpcionDeRealismo {
  final Apartado apartado;
  final String nombre, que;
  final String? simple, solo, apagado;

  /// Con una propuesta delante: alguien de los tuyos dice lo que haría.
  final bool asistida;

  /// Manda correos al buzón: se puede elegir cuánto te cuenta.
  final bool cuenta;

  /// Hay algo más que contar si lo quieres todo.
  final bool todo;
  const OpcionDeRealismo(this.apartado, this.nombre, this.que, {this.simple, this.solo, this.apagado, this.asistida = false, this.cuenta = false, this.todo = false});
}

const Map<Sistema, OpcionDeRealismo> kOpciones = {
  Sistema.vida: OpcionDeRealismo(Apartado.vida, 'Tu vida fuera', 'Los tuyos te llaman, te piden y te necesitan.',
      solo: 'Sigue pasando, pero lo resuelve alguien de casa y te enteras por el buzón.', apagado: 'Nadie te llama. Los tuyos siguen ahí, como estaban.', asistida: true),
  Sistema.familia: OpcionDeRealismo(Apartado.vida, 'Pareja e hijos', 'Conocer a alguien, la boda, los niños y lo que cuesta pasar tanto fuera.',
      apagado: 'Tu casa se queda como está hoy.'),
  Sistema.amistades: OpcionDeRealismo(Apartado.vida, 'Amistades', 'Los de siempre: lo que te dan y lo que te piden.', apagado: 'Tus amigos no te meten en nada.'),
  Sistema.agenda: OpcionDeRealismo(Apartado.vida, 'Tu tiempo', 'Catorce tardes al mes que se reparten entre todo.', apagado: 'El reparto de siempre, sin tocarlo.'),
  Sistema.caracter: OpcionDeRealismo(Apartado.vida, 'Tu carácter', 'Lo que decides te va haciendo de una manera.', apagado: 'Eres como eres hoy, decidas lo que decidas.'),
  Sistema.acontecimientos: OpcionDeRealismo(Apartado.vida, 'Sucesos del día a día', 'Lo que pasa cualquier semana y pide que elijas.',
      solo: 'Los pequeños los resuelve tu gente y te los cuenta.', apagado: 'No te interrumpe nada que no sea una pelea, una oferta o una historia.', asistida: true, cuenta: true, todo: true),
  Sistema.escandalos: OpcionDeRealismo(Apartado.vida, 'Escándalos', 'Polémicas fuera de la competición.', apagado: 'No te metes en ninguna.'),
  Sistema.relaciones: OpcionDeRealismo(Apartado.relaciones, 'Relaciones', 'Cada uno se acuerda de lo que hiciste, tiene sus metas y cambia con los años.',
      apagado: 'Nadie cambia de idea sobre nadie y no empieza ninguna historia.', asistida: true),
  Sistema.historias: OpcionDeRealismo(Apartado.relaciones, 'Historias que siguen', 'Lo que decides hoy vuelve meses o años después.',
      simple: 'Solo las que son ahora o nunca. Las que ya empezaron, se acaban.', apagado: 'Las que ya empezaron se acaban, y no empieza ninguna más.', asistida: true),
  Sistema.rivalidades: OpcionDeRealismo(Apartado.relaciones, 'Rivalidades', 'Hay quien te la tiene jurada, y se nota en la taquilla.', apagado: 'Las que hay se enfrían y no nace ninguna.'),
  Sistema.companeros: OpcionDeRealismo(Apartado.relaciones, 'Compañeros', 'Los de tu gimnasio tienen su carrera y su carácter.', apagado: 'Entrenan contigo y nada más.'),
  Sistema.conflictos: OpcionDeRealismo(Apartado.relaciones, 'Conflictos de gimnasio', 'Dos que quieren lo mismo en la misma sala.', apagado: 'En los gimnasios hay paz.'),
  Sistema.entrenamiento: OpcionDeRealismo(Apartado.carrera, 'Entrenar', 'Qué se trabaja cada día.', solo: 'Tu entrenador elige lo que se trabaja. Tú decides si se entrena o se descansa.'),
  Sistema.preparacion: OpcionDeRealismo(Apartado.carrera, 'Preparar la pelea', 'El plan para cada rival.', solo: 'El plan lo pone tu esquina. Acierta lo que acierte quien la lleva.', asistida: true),
  Sistema.recuperacion: OpcionDeRealismo(Apartado.carrera, 'Recuperarte', 'Cuándo parar y cuándo apretar.', solo: 'Si llegas muy cargado, tu equipo te para ese día.'),
  Sistema.equipoTecnico: OpcionDeRealismo(Apartado.carrera, 'Tu equipo', 'Los que trabajan contigo cobran, negocian y a veces se van.',
      simple: 'Hay ofertas, pero sin conversaciones largas.', solo: 'Tu representante lo negocia y te cuenta cómo queda.', apagado: 'Se quedan y cobran lo de hoy.'),
  Sistema.representantes: OpcionDeRealismo(Apartado.carrera, 'Representantes', 'Cómo negocia el tuyo, qué promete y si lo cumple.',
      simple: 'Hacen su trabajo sin que tengas que estar encima.', apagado: 'Un contrato y un porcentaje, sin más.'),
  Sistema.potencial: OpcionDeRealismo(Apartado.carrera, 'Techo que se mueve', 'Hasta dónde puede llegar cada uno cambia con su vida, poco a poco y por algo.', apagado: 'El techo de los demás es el que tenían.'),
  Sistema.opiniones: OpcionDeRealismo(Apartado.carrera, 'Opiniones que fallan', 'Entrenadores, ojeadores y prensa dicen lo que creen que vales. No siempre aciertan.', apagado: 'Nadie opina de hasta dónde llegas.'),
  Sistema.disciplinas: OpcionDeRealismo(Apartado.carrera, 'Otros deportes', 'Competir en boxeo, judo o lo que quieras, con su gente y sus títulos.',
      simple: 'Compites cuando tú buscas, sin que vengan a buscarte.', solo: 'Tu equipo firma lo que te conviene.', apagado: 'Solo la jaula, y las llamadas de siempre.'),
  Sistema.organizaciones: OpcionDeRealismo(Apartado.mundo, 'Mercado de promotoras', 'Quiebran, se fusionan, las compran y se roban a los mejores.', apagado: 'Las promotoras de hoy, para siempre.', cuenta: true),
  Sistema.promotoras: OpcionDeRealismo(Apartado.mundo, 'Promotoras por dentro', 'Dueños, dinero, manías y lo que recuerdan de ti.', simple: 'Se mueven solas, sin pedirte nada.', apagado: 'El mercado decide sin mirar sus cuentas.'),
  Sistema.gimnasios: OpcionDeRealismo(Apartado.mundo, 'Gimnasios por dentro', 'Cuentas, fichajes, buenas y malas rachas, y cierres.', simple: 'Se mueven solos y no te meten en sus líos.', apagado: 'Los gimnasios de hoy, siempre igual.'),
  Sistema.entrenadores: OpcionDeRealismo(Apartado.mundo, 'Entrenadores del mundo', 'Cambian de sitio, se jubilan y salen nuevos.', apagado: 'Cada uno sigue donde está.'),
  Sistema.economia: OpcionDeRealismo(Apartado.economia, 'Tu bolsillo', 'Cómo vives, lo que debes y lo que cuesta soltar.', simple: 'Las cuentas salen solas, sin decisiones.', apagado: 'Un coste de vida fijo y nada más.'),
  Sistema.patrimonio: OpcionDeRealismo(Apartado.economia, 'Coche y negocios a medias', 'Meterte en algo con otros, y ver cómo acaba.', apagado: 'Nadie te ofrece entrar en nada.'),
  Sistema.inversiones: OpcionDeRealismo(Apartado.economia, 'Inversiones', 'Poner dinero a trabajar, con su riesgo.', apagado: 'Las que tienes vencen, y no hay más.'),
  Sistema.redes: OpcionDeRealismo(Apartado.medios, 'Redes', 'Todo el mundo publica de todo.', simple: 'Solo lo tuyo y lo grande.'),
  Sistema.prensa: OpcionDeRealismo(Apartado.medios, 'Prensa', 'Crónicas, previas, fichajes y breves de todo el mundo.', simple: 'Solo lo tuyo y lo grande.', cuenta: true),
  Sistema.aficionados: OpcionDeRealismo(Apartado.medios, 'La afición', 'Públicos distintos que quieren cosas distintas.', simple: 'Se nota si te quieren, sin más detalle.', apagado: 'Solo cuentan los seguidores.', cuenta: true),
  Sistema.comunidades: OpcionDeRealismo(Apartado.medios, 'Peñas', 'Grupos con nombre, manías y memoria.', apagado: 'No hay peñas.'),
  Sistema.rumores: OpcionDeRealismo(Apartado.medios, 'Rumores', 'Se oyen cosas. Algunas son verdad.', apagado: 'Solo se cuenta lo que ya ha pasado.'),
  Sistema.documentales: OpcionDeRealismo(Apartado.medios, 'Documentales y reportajes', 'El tuyo, si quieres hacerlo, y los del mundo: reinados, rivalidades, sitios que cerraron.',
      simple: 'Sale alguno de vez en cuando.', apagado: 'No se rueda ninguno más. Los que hay se quedan.'),
  Sistema.archivo: OpcionDeRealismo(Apartado.historia, 'Memoria del mundo', 'Todo lo que pasa queda escrito.', simple: 'Se guarda lo tuyo y lo importante.', apagado: 'Desde hoy, solo se apunta lo tuyo.'),
  Sistema.generaciones: OpcionDeRealismo(Apartado.historia, 'Épocas y escuelas', 'Quién mandó, quién enseñó a quién y qué queda de cada uno.', simple: 'Se lleva la cuenta, sin decisiones.', apagado: 'Tu vitrina y nada más.'),
  Sistema.eternos: OpcionDeRealismo(Apartado.historia, 'Los Eternos', 'El muro donde entran los grandes, por votación.', apagado: 'No se vota. Quien está, está.'),
  Sistema.premios: OpcionDeRealismo(Apartado.historia, 'Premios del año', 'La gala de enero.', apagado: 'No hay gala.'),
  Sistema.records: OpcionDeRealismo(Apartado.historia, 'Récords', 'Las mejores marcas de cada promotora.', apagado: 'Se siguen contando, sin avisos.'),
  Sistema.cronologia: OpcionDeRealismo(Apartado.historia, 'Tu película', 'Tu carrera contada por capítulos.', apagado: 'Quedan los hitos de siempre.'),
};

/// Un ajuste, sin lo que en ese sistema no cambia nada.
(bool, bool, bool, bool, Avisos?) _loQueSeNota(Sistema s, Ajuste a) {
  final OpcionDeRealismo? o = kOpciones[s];
  if (o == null) return (true, true, false, false, null);
  final bool activo = a.activo || o.apagado == null;
  if (!activo) return (false, false, false, false, null);
  return (
    true,
    a.profundidad == Profundidad.completa || o.simple == null,
    a.gestion == Gestion.automatica && o.solo != null,
    a.gestion == Gestion.asistida && o.asistida,
    !o.cuenta ? null : a.avisos == Avisos.todo && !o.todo ? Avisos.normal : a.avisos,
  );
}

/// Lo que nunca se apaga, elijas lo que elijas.
const List<String> kSiempre = [
  'La edad, el nivel y el cansancio cuentan igual.',
  'Los demás pelean, suben, bajan y se retiran.',
  'Los rankings y los cinturones cambian de manos.',
  'Ningún ajuste te hace más fuerte ni te da más dinero. Eso es la dificultad.',
];

String nombreDelPerfil(Perfil p) => switch (p) {
      Perfil.rapida => 'Rápida',
      Perfil.equilibrada => 'Equilibrada',
      Perfil.avanzada => 'Avanzada',
      Perfil.hiperrealista => 'Hiperrealista',
      Perfil.personalizada => 'A tu gusto',
    };

String queEsElPerfil(Perfil p) => switch (p) {
      Perfil.rapida => 'Entrenar, pelear y subir. Tu equipo lleva lo demás y te cuenta lo importante.',
      Perfil.equilibrada => 'La recomendada. Todo está, sin que nada te ahogue.',
      Perfil.avanzada => 'Más decisiones, y siempre alguien de los tuyos que te dice lo que haría.',
      Perfil.hiperrealista => 'Todo a fondo, todo lo decides tú y nadie te sopla nada.',
      Perfil.personalizada => 'Cada sistema, como tú quieras.',
    };

String nombreDeLaFrecuencia(Frecuencia f) => switch (f) {
      Frecuencia.muyBaja => 'Muy baja',
      Frecuencia.baja => 'Baja',
      Frecuencia.normal => 'Normal',
      Frecuencia.alta => 'Alta',
    };

String nombreDeLosAvisos(Avisos a) => switch (a) {
      Avisos.importante => 'Lo importante',
      Avisos.normal => 'Lo normal',
      Avisos.todo => 'Todo',
    };
