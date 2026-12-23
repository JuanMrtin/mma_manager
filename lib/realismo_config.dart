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

/// Los sistemas que se pueden ajustar por separado (§52.3).
enum Sistema {
  entrenamiento, potencial, recuperacion, equipoTecnico, companeros, gimnasios, entrenadores,
  relaciones, representantes, vida, escandalos, agenda, economia, patrimonio,
  organizaciones, promotoras, aficionados, comunidades, redes, prensa,
  acontecimientos, archivo, generaciones, disciplinas,
}

/// Los que hoy obedecen a la configuración. Crece fase a fase.
const Set<Sistema> kEnUso = {
  Sistema.organizaciones, Sistema.acontecimientos, Sistema.escandalos, Sistema.archivo, Sistema.relaciones,
  Sistema.equipoTecnico, Sistema.vida, Sistema.agenda,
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
          activo: !const {Sistema.vida, Sistema.escandalos, Sistema.agenda, Sistema.comunidades}.contains(s),
          profundidad: Profundidad.simple,
          gestion: Gestion.automatica,
          avisos: Avisos.importante,
        ),
      Perfil.equilibrada || Perfil.personalizada => const Ajuste(),
      Perfil.avanzada => const Ajuste(gestion: Gestion.asistida),
      Perfil.hiperrealista => const Ajuste(avisos: Avisos.todo),
    };

Frecuencia frecuenciaDe(Perfil p) => p == Perfil.rapida ? Frecuencia.baja : Frecuencia.normal;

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
          // No se apaga: pasa a su versión sencilla, que no necesita a nadie.
          res[e.key] = suyo.copia(profundidad: Profundidad.simple);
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
