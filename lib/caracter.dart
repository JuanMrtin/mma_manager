// Cómo es cada uno y qué quiere. Dos peleadores con los mismos números pueden
// hacer carreras opuestas: uno firma sin pensarlo y otro espera su momento.
//
//   · Veinte rasgos graduales, de 0 a 100. Los de base salen del número de la
//     persona (siempre los mismos) y de lo que ya se sabía de ella: su
//     disciplina, su carisma o su carácter en el equipo técnico.
//   · Cambian con la edad y con lo vivido, y la misma derrota no le hace lo
//     mismo a todos. Los cambios se leen del archivo (lib/archivo.dart): no se
//     guardan aparte y siempre se puede decir de dónde vienen.
//   · Cada uno tiene una meta, que depende de cómo es y de cómo le va, y que
//     cambia cuando cambia su vida. Algunas no las cuenta.
//
// Un rasgo inclina la balanza, nunca decide solo. No es para enseñarlo en
// números: se va conociendo. Sin interfaz (test/caracter_test.dart).
import 'archivo.dart';
import 'equipo_tecnico.dart';

enum Rasgo {
  ambicion, disciplina, paciencia, ego, humildad, lealtad, profesionalidad, sociabilidad, impulsividad, generosidad,
  materialismo, adaptabilidad, tolerancia, competitividad, responsabilidad, reconocimiento, cooperacion, autoconfianza,
  prudencia, perseverancia,
}

/// Un número fijo entre 0 y 1 para esta persona y este asunto. Mejor que
/// `Object.hash`, que cambia de una ejecución a otra.
double suerteFija(int id, int asunto) {
  int h = 0x811c9dc5;
  for (final int x in [id & 0xffff, (id >> 16) & 0xffff, asunto & 0xffff, (asunto >> 16) & 0xffff]) {
    h = ((h ^ x) * 0x01000193) & 0xffffffff;
    h ^= h >> 15;
  }
  h = ((h ^ (h >> 13)) * 0x5bd1e995) & 0xffffffff;
  return ((h ^ (h >> 16)) & 0xffffff) / 0x1000000;
}

/// Lo más que se aleja un rasgo de como nació.
const int kCambioMaximo = 25;

class Personalidad {
  final Map<Rasgo, int> _v;
  const Personalidad(this._v);

  int operator [](Rasgo r) => _v[r] ?? 50;

  /// Los que más le marcan (lejos de la media), para describirle.
  List<Rasgo> marcados({int cuantos = 3}) {
    final l = Rasgo.values.toList()..sort((a, b) => (this[b] - 50).abs().compareTo((this[a] - 50).abs()));
    return [for (final r in l.take(cuantos)) if ((this[r] - 50).abs() >= 15) r];
  }

  /// Cuánto inclina un rasgo una probabilidad: de 1 − [fuerza] a 1 + [fuerza].
  double factor(Rasgo r, [double fuerza = 0.5]) => 1 + (this[r] - 50) / 50 * fuerza;
}

/// Como nació: tres tiradas fijas (la mayoría, cerca de la media).
Personalidad personalidadBase(int id, {int? disciplina, int? carisma, CaracterDelMiembro? caracter}) {
  final Map<Rasgo, int> v = {
    for (final r in Rasgo.values)
      r: (100 * (suerteFija(id, r.index) + suerteFija(id, 100 + r.index) + suerteFija(id, 200 + r.index)) / 3).round(),
  };
  void hacia(Rasgo r, int valor, double cuanto) => v[r] = (v[r]! + (valor - v[r]!) * cuanto).round();
  void mas(Rasgo r, int cuanto) => v[r] = v[r]! + cuanto;
  if (disciplina != null) {
    hacia(Rasgo.disciplina, disciplina, 0.8);
    hacia(Rasgo.profesionalidad, disciplina, 0.5);
    hacia(Rasgo.perseverancia, disciplina, 0.3);
    hacia(Rasgo.impulsividad, 100 - disciplina, 0.3);
  }
  if (carisma != null) {
    hacia(Rasgo.sociabilidad, carisma, 0.6);
    hacia(Rasgo.reconocimiento, carisma, 0.4);
  }
  // Quien tiene mucho de uno tiene poco del otro.
  hacia(Rasgo.humildad, 100 - v[Rasgo.ego]!, 0.6);
  hacia(Rasgo.prudencia, 100 - v[Rasgo.impulsividad]!, 0.5);
  switch (caracter) {
    case CaracterDelMiembro.leal:
      mas(Rasgo.lealtad, 28);
      mas(Rasgo.cooperacion, 12);
    case CaracterDelMiembro.ambicioso:
      mas(Rasgo.ambicion, 28);
      mas(Rasgo.reconocimiento, 12);
      mas(Rasgo.lealtad, -10);
    case CaracterDelMiembro.conflictivo:
      mas(Rasgo.ego, 22);
      mas(Rasgo.impulsividad, 18);
      mas(Rasgo.tolerancia, -20);
      mas(Rasgo.cooperacion, -15);
    case CaracterDelMiembro.tranquilo:
      mas(Rasgo.paciencia, 25);
      mas(Rasgo.prudencia, 14);
      mas(Rasgo.impulsividad, -18);
    case null:
  }
  return Personalidad({for (final e in v.entries) e.key: e.value.clamp(2, 98)});
}

/// Lo que le hace a [id] un hecho en el que estuvo. A unos el éxito les da
/// calma y a otros les sube a la cabeza; una derrota endurece o hunde. La
/// respuesta depende de cómo es y de su suerte fija: no se repite igual en todos.
Map<Rasgo, int> loQueDejaUnHecho(Hecho h, int id, Personalidad p) {
  final int papel = h.quien.indexOf(id);
  if (papel < 0) return const {};
  final double s = suerteFija(id, h.id + 1000);
  switch (h.tipo) {
    case TipoDeHecho.titulo:
      if (papel == 0) {
        return s * 100 < p[Rasgo.ego]
            ? const {Rasgo.autoconfianza: 5, Rasgo.ego: 6, Rasgo.humildad: -4, Rasgo.materialismo: 2}
            : const {Rasgo.autoconfianza: 5, Rasgo.responsabilidad: 5, Rasgo.profesionalidad: 3};
      }
      return _trasUnGolpe(s, p, 5);
    case TipoDeHecho.pelea:
      if (papel > 1 || h.datos.containsKey('r')) return const {};
      if (papel == 0) return const {Rasgo.autoconfianza: 1};
      return _trasUnGolpe(s, p, 2);
    case TipoDeHecho.separados:
      return const {Rasgo.adaptabilidad: 2, Rasgo.lealtad: -1};
    case TipoDeHecho.juntos:
      return const {Rasgo.cooperacion: 1};
    case TipoDeHecho.ayuda:
      return papel == 0 ? const {Rasgo.generosidad: 2} : const {Rasgo.cooperacion: 2, Rasgo.lealtad: 2};
    case TipoDeHecho.desplante:
      return papel == 0 ? const {Rasgo.ego: 1} : const {Rasgo.lealtad: -3, Rasgo.prudencia: 2};
    case TipoDeHecho.provocacion:
      return papel == 0 ? const {Rasgo.impulsividad: 1} : const {Rasgo.competitividad: 2};
    case TipoDeHecho.respeto:
      return const {Rasgo.humildad: 1};
    case TipoDeHecho.vida:
      return papel == 0 ? const {Rasgo.responsabilidad: 2, Rasgo.prudencia: 1} : const {};
    default:
      return const {};
  }
}

Map<Rasgo, int> _trasUnGolpe(double s, Personalidad p, int fuerza) {
  final double aguante = (p[Rasgo.tolerancia] + p[Rasgo.perseverancia]) / 200;
  if (s < aguante * 0.8) return {Rasgo.disciplina: fuerza, Rasgo.perseverancia: fuerza, Rasgo.humildad: 1};
  if (s < 0.75) return {Rasgo.autoconfianza: -fuerza, Rasgo.ambicion: -(fuerza ~/ 2)};
  return {Rasgo.impulsividad: fuerza, Rasgo.tolerancia: -fuerza};
}

/// Cómo es hoy: como nació, lo que ha madurado y lo que ha vivido.
Personalidad personalidadDe(Personalidad base, {required int id, int edad = 0, Iterable<Hecho> vivido = const []}) {
  final Map<Rasgo, int> d = {};
  void mas(Rasgo r, int x) => d[r] = (d[r] ?? 0) + x;
  if (edad > 0) {
    final int anos = (edad - 27).clamp(-9, 18);
    mas(Rasgo.paciencia, (anos * 0.7).round());
    mas(Rasgo.prudencia, (anos * 0.7).round());
    mas(Rasgo.responsabilidad, (anos * 0.5).round());
    mas(Rasgo.impulsividad, (-anos * 0.7).round());
    if (edad > 33) mas(Rasgo.ambicion, -(edad - 33));
  }
  for (final h in vivido) {
    loQueDejaUnHecho(h, id, base).forEach(mas);
  }
  return Personalidad({
    for (final r in Rasgo.values) r: (base[r] + (d[r] ?? 0).clamp(-kCambioMaximo, kCambioMaximo)).clamp(1, 99),
  });
}

// ── LAS METAS ───────────────────────────────────────────────────────────────

enum Meta {
  serCampeon, ganarDinero, reconocimiento, superarAUnRival, representarASuPais, gimnasioDePrestigio, buenEntrenador,
  carreraLarga, saltoInternacional, gimnasioPropio, ayudarAOtros, estabilidad, demostrar, unRecord, legado,
  ultimaOportunidad, recuperarLaConfianza,
}

/// Su situación, para saber qué puede querer.
class Situacion {
  final bool pelea;
  final int edad;

  /// 0 campeón, 1-15, 99 sin puesto.
  final int puesto;
  final int prestigio;
  final int derrotasSeguidas;
  final int victorias;
  final int derrotas;

  /// Con quién tiene una cuenta pendiente (0: con nadie).
  final int rival;

  const Situacion({
    this.pelea = true, this.edad = 27, this.puesto = 99, this.prestigio = 40, this.derrotasSeguidas = 0,
    this.victorias = 0, this.derrotas = 0, this.rival = 0,
  });
}

/// Cuánto le tira cada meta. Cero: ahora mismo no tiene sentido.
double fuerzaDeLaMeta(Meta m, Situacion s, Personalidad p) {
  double r(Rasgo x) => p[x] / 50;
  final bool hundido = s.derrotasSeguidas >= 3, mayor = s.edad >= 34;
  if (!s.pelea) {
    return switch (m) {
      Meta.gimnasioPropio => 1.0 * r(Rasgo.ambicion) * r(Rasgo.ambicion),
      Meta.reconocimiento => 0.9 * r(Rasgo.reconocimiento) * r(Rasgo.ego),
      Meta.ganarDinero => 0.9 * r(Rasgo.materialismo),
      Meta.ayudarAOtros => 1.0 * r(Rasgo.generosidad) * r(Rasgo.cooperacion),
      Meta.estabilidad => 0.9 * r(Rasgo.prudencia) * r(Rasgo.lealtad),
      Meta.gimnasioDePrestigio => 0.8 * r(Rasgo.ambicion),
      Meta.legado => mayor ? 0.7 * r(Rasgo.perseverancia) : 0.2,
      _ => 0,
    };
  }
  return switch (m) {
    Meta.serCampeon => s.puesto == 0 || hundido
        ? 0
        : (s.puesto <= 15 ? 2.0 : (s.edad <= 26 ? 1.4 : 0.6)) * r(Rasgo.ambicion) * r(Rasgo.competitividad),
    Meta.ganarDinero => (s.puesto <= 5 ? 1.0 : 0.6) * r(Rasgo.materialismo) * r(Rasgo.materialismo),
    Meta.reconocimiento => 0.7 * r(Rasgo.reconocimiento) * r(Rasgo.ego),
    Meta.superarAUnRival => s.rival > 0 && !hundido ? 1.1 * r(Rasgo.competitividad) * r(Rasgo.ego) : 0,
    Meta.representarASuPais => s.edad <= 30 ? 0.3 * r(Rasgo.lealtad) : 0.15,
    Meta.gimnasioDePrestigio => s.puesto > 5 && s.edad <= 31 ? 0.5 * r(Rasgo.ambicion) * r(Rasgo.adaptabilidad) : 0,
    Meta.buenEntrenador => hundido || s.edad <= 24 ? 0.6 * r(Rasgo.disciplina) * r(Rasgo.humildad) : 0.1,
    Meta.carreraLarga => s.edad >= 29 ? 0.7 * r(Rasgo.prudencia) * r(Rasgo.disciplina) : 0.1,
    Meta.saltoInternacional => s.prestigio < 60 && s.edad <= 32 && !hundido ? 1.1 * r(Rasgo.ambicion) : 0,
    Meta.gimnasioPropio => s.edad >= 31 ? 0.5 * r(Rasgo.ambicion) * r(Rasgo.responsabilidad) : 0,
    Meta.ayudarAOtros => s.edad >= 30 ? 0.5 * r(Rasgo.generosidad) * r(Rasgo.cooperacion) : 0.1,
    Meta.estabilidad => (s.prestigio < 50 ? 0.7 : 0.4) * r(Rasgo.prudencia),
    Meta.demostrar => s.derrotasSeguidas == 1 || s.derrotasSeguidas == 2 ? 0.9 * r(Rasgo.ego) : 0,
    Meta.unRecord => s.puesto == 0 ? 0.9 * r(Rasgo.ambicion) : 0,
    Meta.legado => s.puesto == 0 ? 1.3 * r(Rasgo.perseverancia) : (mayor && s.puesto <= 15 ? 0.6 : 0),
    Meta.ultimaOportunidad => mayor && s.puesto != 0 && s.victorias > s.derrotas ? 1.4 * r(Rasgo.perseverancia) : 0,
    Meta.recuperarLaConfianza => hundido ? 2.0 * r(Rasgo.perseverancia) : 0,
  };
}

/// La que elige. Con [ronda] distinta puede salir otra: es la vez que la elige.
Meta elegirMeta(Situacion s, Personalidad p, {required int id, int ronda = 0}) {
  final pesos = {for (final m in Meta.values) m: fuerzaDeLaMeta(m, s, p)};
  final double total = pesos.values.fold(0, (a, b) => a + b);
  double x = suerteFija(id, 5000 + ronda) * total;
  for (final e in pesos.entries) {
    x -= e.value;
    if (x < 0 && e.value > 0) return e.key;
  }
  return Meta.estabilidad;
}

/// Lo que no se le dice a cualquiera: hay que descubrirlo.
bool metaQueSeCalla(Meta m, Personalidad p) => switch (m) {
      Meta.gimnasioPropio || Meta.gimnasioDePrestigio || Meta.ganarDinero => p[Rasgo.sociabilidad] < 70,
      Meta.superarAUnRival || Meta.recuperarLaConfianza => p[Rasgo.impulsividad] < 50,
      _ => false,
    };

/// La meta de alguien que tienes cerca, desde cuándo y cuántas ha tenido.
class MetaDePersona {
  Meta meta;
  int desde;
  int ronda;
  MetaDePersona(this.meta, this.desde, [this.ronda = 0]);

  List<Object> toRow() => [meta.name, desde, ronda];

  static MetaDePersona? fromRow(Object? r) {
    if (r is! List || r.length < 3) return null;
    final Meta? m = Meta.values.where((x) => x.name == r[0]).firstOrNull;
    return m == null ? null : MetaDePersona(m, (r[1] as num).toInt(), (r[2] as num).toInt());
  }
}

/// Lo menos que dura una meta, en meses, si sigue teniendo sentido.
const int kMesesConUnaMeta = 18;

/// Si toca que cambie de meta: la que tenía ya no tiene sentido, o hace mucho y
/// hoy hay otra que le tira bastante más.
bool tocaOtraMeta(MetaDePersona m, Situacion s, Personalidad p, int ahora) {
  final double suya = fuerzaDeLaMeta(m.meta, s, p);
  if (suya <= 0) return true;
  if (ahora - m.desde < kMesesConUnaMeta) return false;
  return Meta.values.any((x) => fuerzaDeLaMeta(x, s, p) > suya * 2.5);
}

/// Una meta que solo cabe para uno: dos del mismo sitio que quieren lo mismo.
class Choque {
  final int a, b;
  final Meta meta;
  const Choque(this.a, this.b, this.meta);
}

/// Quiénes chocan. [donde] dice por qué cinturón van ('UFA|peso').
List<Choque> choquesDeMetas(Map<int, Meta> metas, {required String Function(int id) donde, int Function(int id)? contra}) {
  final ids = metas.keys.toList()..sort();
  return [
    for (int i = 0; i < ids.length; i++)
      for (int j = i + 1; j < ids.length; j++)
        if (metas[ids[i]] == Meta.serCampeon &&
            metas[ids[j]] == Meta.serCampeon &&
            donde(ids[i]).isNotEmpty &&
            donde(ids[i]) == donde(ids[j]))
          Choque(ids[i], ids[j], Meta.serCampeon)
        else if (contra != null &&
            ((metas[ids[i]] == Meta.superarAUnRival && contra(ids[i]) == ids[j]) ||
                (metas[ids[j]] == Meta.superarAUnRival && contra(ids[j]) == ids[i])))
          Choque(ids[i], ids[j], Meta.superarAUnRival),
  ];
}
