// Las historias: lo que pasa por algo y no acaba en un botón. Cada una nace de
// un hecho de verdad (lib/archivo.dart), tiene etapas separadas por semanas y
// termina de varias maneras según lo que hagas y cómo sea el otro.
//
// Aquí, las reglas: cuándo nace una, qué viene después y cómo acaba. Lo que se
// lee y sus efectos, en Manager, sección "LAS HISTORIAS". Una historia va en la partida, así que cerrar el juego a
// medias no la pierde. Sin interfaz (test/historias_test.dart).
import 'archivo.dart';
import 'caracter.dart';
import 'relaciones.dart';

enum TipoDeHistoria {
  /// Te cruzas años después con alguien contra quien peleaste.
  viejoRival,

  /// Alguien que trabajó contigo y se fue vuelve a aparecer.
  viejoCompanero,

  // Las de lib/historias_escenas.dart.
  /// Alguien del ranking te llama para entrenar con él.
  campamento(soloPeleando: true),

  /// Alguien de tu gimnasio encadena derrotas.
  malaRacha,

  /// Alguien de confianza te pide dinero.
  prestamo,

  /// Un antiguo rival cuelga los guantes y quiere que vayas.
  despedida(soloPeleando: true),

  /// Quien te ganó presume de ello.
  revancha(soloPeleando: true),

  /// Alguien que empieza quiere entrenar contigo. Sigue un año después.
  chaval,

  /// Alguien a quien noqueaste no vuelve al gimnasio.
  trasElKo(soloPeleando: true),

  /// Os quieren sentar juntos delante de las cámaras.
  charla(soloPeleando: true),

  /// Un conocido ya peleó con tu próximo rival.
  favor(soloPeleando: true),

  /// No pelear nunca con alguien de tu gimnasio.
  pacto(soloPeleando: true);

  const TipoDeHistoria({this.soloPeleando = false});

  /// Va de tu carrera como peleador: entrenando no sale.
  final bool soloPeleando;

  /// Solo encaja un rato: si no sale ahora, ya no sale.
  bool get deAhora => const {trasElKo, favor, despedida, charla, pacto, revancha}.contains(this);

  bool get reencuentro => this == viejoRival || this == viejoCompanero;
}

/// Dónde va. [encuentro] espera tu decisión; las demás son su respuesta.
/// [sigue] es la de las escenas: lo que pasó antes va en [Historia.datos].
enum Etapa { encuentro, propone, contesta, seEnfria, sigue }

/// Cómo acabó.
enum Desenlace { amistad, respeto, reavivada, distancia, pasado }

/// Años sin veros para que sea un reencuentro.
const int kAnosDeReencuentro = 4;

/// Lo mismo con quien trabajó contigo.
const int kAnosDeReencuentroConLosTuyos = 2;

/// Meses entre dos historias con la misma persona (un reencuentro, y las
/// demás), entre dos del mismo tipo y entre dos cualesquiera.
const int kMesesEntreHistoriasIguales = 60;
const int kMesesConLaMismaPersona = 24;
const int kMesesEntreElMismoTipo = 18;
const int kMesesEntreHistorias = 2;

/// Las que pueden estar abiertas a la vez.
const int kHistoriasAbiertas = 3;

class Historia {
  final TipoDeHistoria tipo;

  /// El número del otro (lib/persona.dart).
  final int quien;

  /// El hecho del que nace.
  final int origen;
  Etapa etapa;

  /// El avance a partir del que toca la etapa.
  int toca;

  /// Lo que hiciste y lo que hay que recordar para la etapa siguiente.
  final Map<String, int> datos;

  Historia(this.tipo, this.quien, this.origen,
      {this.etapa = Etapa.encuentro, required this.toca, Map<String, int>? datos})
      : datos = datos ?? {};

  List<Object> toRow() => [tipo.name, quien, origen, etapa.name, toca, if (datos.isNotEmpty) datos];

  static Historia? fromRow(Object? r) {
    if (r is! List || r.length < 5) return null;
    final TipoDeHistoria? t = TipoDeHistoria.values.where((x) => x.name == r[0]).firstOrNull;
    final Etapa? e = Etapa.values.where((x) => x.name == r[3]).firstOrNull;
    if (t == null || e == null || r[1] is! num || r[2] is! num || r[4] is! num) return null;
    return Historia(t, (r[1] as num).toInt(), (r[2] as num).toInt(), etapa: e, toca: (r[4] as num).toInt(), datos: {
      if (r.length > 5 && r[5] is Map)
        for (final x in (r[5] as Map).entries)
          if (x.value is num) '${x.key}': (x.value as num).toInt(),
    });
  }
}

class Historias {
  final List<Historia> abiertas = [];

  /// El mes en que empezó la última con cada uno: no se repite antes de su
  /// enfriamiento.
  final Map<int, int> ultima = {};
  int _ultimaDeTodas = -1000;

  /// El mes de la última de cada tipo.
  final Map<TipoDeHistoria, int> porTipo = {};

  /// Si hoy cabe otra: no hay muchas abiertas ni ha empezado una hace nada.
  bool cabeOtra(int mes) => abiertas.length < kHistoriasAbiertas && mes - _ultimaDeTodas >= kMesesEntreHistorias;

  bool puedeEmpezar(int quien, int mes, {TipoDeHistoria tipo = TipoDeHistoria.viejoRival}) =>
      cabeOtra(mes) &&
      mes - (ultima[quien] ?? -1000) >= (tipo.reencuentro ? kMesesEntreHistoriasIguales : kMesesConLaMismaPersona) &&
      (tipo.reencuentro || mes - (porTipo[tipo] ?? -1000) >= kMesesEntreElMismoTipo) &&
      !abiertas.any((h) => h.quien == quien);

  void empezar(Historia h, int mes) {
    abiertas.add(h);
    ultima[h.quien] = mes;
    porTipo[h.tipo] = mes;
    _ultimaDeTodas = mes;
  }

  Historia? laQueToca(int avance) => abiertas.where((h) => avance >= h.toca).firstOrNull;

  Map<String, dynamic> toJson() => {
        'abiertas': [for (final h in abiertas) h.toRow()],
        'ultima': {for (final e in ultima.entries) '${e.key}': e.value},
        'mes': _ultimaDeTodas,
        'tipos': {for (final e in porTipo.entries) e.key.name: e.value},
      };

  static Historias fromJson(Object? raw) {
    final h = Historias();
    if (raw is! Map) return h;
    if (raw['abiertas'] is List) {
      h.abiertas.addAll((raw['abiertas'] as List).map(Historia.fromRow).whereType<Historia>());
    }
    if (raw['ultima'] is Map) {
      (raw['ultima'] as Map).forEach((k, v) {
        final int? id = int.tryParse('$k');
        if (id != null && v is num) h.ultima[id] = v.toInt();
      });
    }
    if (raw['tipos'] is Map) {
      for (final t in TipoDeHistoria.values) {
        if ((raw['tipos'] as Map)[t.name] case final num v) h.porTipo[t] = v.toInt();
      }
    }
    h._ultimaDeTodas = (raw['mes'] as num?)?.toInt() ?? -1000;
    return h;
  }
}

/// Si lo vivido con alguien da para un reencuentro hoy: el tipo y el hecho del
/// que sale. Null si no hay historia o si os visteis hace poco.
(TipoDeHistoria, Hecho)? reencuentroPosible(List<Hecho> juntos, {required int tu, required int otro, required int ahora}) {
  if (juntos.isEmpty) return null;
  final int sinVeros = ahora - juntos.last.cuando;
  final Hecho? trabajo =
      juntos.where((h) => h.tipo == TipoDeHecho.juntos || h.tipo == TipoDeHecho.separados).lastOrNull;
  if (trabajo?.tipo == TipoDeHecho.juntos) return null;
  if (trabajo != null) {
    return sinVeros >= kAnosDeReencuentroConLosTuyos * 12 ? (TipoDeHistoria.viejoCompanero, trabajo) : null;
  }
  if (sinVeros < kAnosDeReencuentro * 12) return null;
  final Hecho? pelea = juntos.where((h) => h.tipo == TipoDeHecho.pelea && h.quien.contains(tu)).lastOrNull;
  return pelea == null ? null : (TipoDeHistoria.viejoRival, pelea);
}

/// Lo último que os hicisteis: una pelea o un gesto. Un título o un contrato
/// que llegue después no lo tapa.
Hecho? ultimoGesto(List<Hecho> juntos) => juntos
    .where((h) => const {
          TipoDeHecho.pelea,
          TipoDeHecho.respeto,
          TipoDeHecho.provocacion,
          TipoDeHecho.desplante,
        }.contains(h.tipo))
    .lastOrNull;

/// Cómo contesta el otro a que le tiendas la mano (o a que le busques las
/// cosquillas): lo suyo, lo que siente por ti y un poco de azar ([dado], 0-1).
Etapa respuestaDelOtro({required bool tendisteLaMano, required Personalidad suya, required Relacion siente, required double dado}) {
  if (tendisteLaMano) {
    final double abre = 0.45 +
        (siente.afecto - 50) / 100 +
        (siente.respeto - 50) / 100 +
        (suya[Rasgo.generosidad] + suya[Rasgo.sociabilidad] - suya[Rasgo.ego] - 50) / 250 -
        siente.rivalidad / 400;
    return dado < abre.clamp(0.1, 0.9) ? Etapa.propone : Etapa.seEnfria;
  }
  final double salta = 0.4 + (suya[Rasgo.impulsividad] + suya[Rasgo.ego] - 100) / 200 + siente.rivalidad / 300;
  return dado < salta.clamp(0.1, 0.9) ? Etapa.contesta : Etapa.seEnfria;
}
