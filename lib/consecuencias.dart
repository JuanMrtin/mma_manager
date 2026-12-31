// Lo que deja cada decisión, y que la partida respeta en todas partes: un
// gimnasio que cierra no vuelve a abrir si nadie lo salva, quien se fue mal no
// vuelve al mes siguiente, una deuda se paga cada mes y lo que decides cambia
// hasta dónde puedes llegar (tu techo) y lo rápido que mejoras (tu ritmo).
//
//   · Perder tu gimnasio nunca acaba la carrera: te vas a otro.
//   · El techo se mueve con tope al año y en la carrera, y siempre queda dicho
//     por qué (se lee en el centro de desarrollo).
//   · El ritmo cambia unos meses y vuelve a lo de siempre.
//
// Las decisiones, en lib/historias_del_oficio.dart. Sin interfaz
// (test/fuera_de_casa_test.dart).
import 'dart:math';

import 'fighter.dart';
import 'gym.dart';
import 'manager.dart';
import 'archivo.dart' show TipoDeHecho;
import 'memoria.dart';
import 'reputaciones.dart';
import 'tecnicos_de_la_partida.dart';
import 'fuera_de_casa.dart';
import 'separacion.dart';
import 'tu_gente.dart';
import 'gimnasios_de_la_partida.dart';
import 'deportes_de_la_partida.dart';
import 'techo_vivo.dart';

/// Lo que se mueve el techo por lo que decides: al año y en toda la carrera.
const int kTechoSubeAlAno = 3, kTechoBajaAlAno = 4;
const int kTechoSubeEnTotal = 10, kTechoBajaEnTotal = 10;

/// Entre cuánto se mueve el ritmo, con todo junto.
const double kRitmoMinimo = 0.6, kRitmoMaximo = 1.35;

/// Lo que da de más un rival que sabe tu plan.
const double kCastigoPorPlanFiltrado = 0.03;

/// Lo que solo vale en el gimnasio donde empezó.
const List<String> kPagosDelGimnasio = ['Clases de la noche'];
const List<String> kRachasDelGimnasio = [
  'Dar clase cuando ya no puedes más',
  'Mandar en el gimnasio',
  'Escuchar a quien te ve todos los días',
  'Hacer lo de siempre',
  'El último campamento de un amigo',
  'Aprender de un compañero',
];

/// Algo que pagas (o cobras, si es positivo) cada mes durante un tiempo.
/// El seguro que firmaste (lib/historias_a_la_larga.dart).
const String kSeguroMedico = 'Tu seguro médico';

class PagoAlMes {
  final String concepto;
  final int alMes;
  int meses;
  PagoAlMes(this.concepto, this.alMes, this.meses);
}

/// Unos meses mejorando más deprisa o más despacio, y por qué.
class Racha {
  final String porque;
  final int porCiento;

  /// Hasta qué mes (absoluto), sin incluirlo.
  final int hasta;

  /// Solo en lo de una categoría (`kSubSkillsByCategory`), 'fisico' o todo ('').
  final String area;

  /// Aún no sabes si te viene bien o mal: se nota, pero no se dice.
  final bool secreta;
  const Racha(this.porque, this.porCiento, this.hasta, {this.area = '', this.secreta = false});

  List<Object> toRow() => [porque, porCiento, hasta, if (area.isNotEmpty || secreta) area, if (secreta) 1];

  static Racha? fromRow(List l) => l.length < 3 || l[1] is! num || l[2] is! num
      ? null
      : Racha('${l[0]}', (l[1] as num).toInt(), (l[2] as num).toInt(),
          area: l.length > 3 ? '${l[3]}' : '', secreta: l.length > 4);
}

/// Unos días en los que no entrenas: un rodaje, una mudanza, un mes en casa.
class Pausa {
  final String porque;

  /// Hasta qué avance.
  final int hasta;

  /// Si te lleva a otro sitio: tampoco te pasa lo de casa.
  final bool lejos;
  const Pausa(this.porque, this.hasta, {this.lejos = false});
}

/// Una vez que cambió tu techo.
class CambioDeTecho {
  final int mes, cuanto;
  final String porque;
  const CambioDeTecho(this.mes, this.cuanto, this.porque);
}

class Consecuencias {
  /// Gimnasios que ya no abren, por su clave.
  final Set<String> cerrados = {};

  /// Donde no te dejan entrar, y hasta qué mes.
  final Map<String, int> vetado = {};

  /// Donde no pagas cuota: lo salvaste, o te quieren allí.
  final Set<String> sinCuota = {};

  /// Donde la cuota ha subido, en tanto por ciento.
  final Map<String, int> cuota = {};

  /// Quien se fue y no vuelve a entrenar contigo, hasta qué mes.
  final Map<int, int> seFueron = {};
  final List<PagoAlMes> pagos = [];
  final List<Racha> rachas = [];

  /// Lo que te quita forma la noche de la pelea, unos meses.
  final List<Racha> forma = [];

  /// Lo que le hace a tu ánimo cada mes un sitio o una persona.
  final List<Racha> animo = [];

  /// Vives en otro país hasta este mes (0: no), y de qué gimnasio te fuiste.
  int viviendoFuera = 0;
  String deDondeTeFuiste = '';

  /// La única marca que puedes llevar, y hasta qué mes.
  (String, int)? unicaMarca;

  /// Quien ha entrenado contigo y sabe lo que haces, hasta qué mes.
  final Map<int, int> teConocen = {};

  /// Lo que hiciste y puede volver años después: en qué mes, y con quién
  /// (lib/historias_que_vuelven.dart).
  final Map<String, (int, int)> huellas = {};

  /// La pelea que ya está hablada con la promotora: con quién y hasta qué mes.
  (int, int)? prometida;

  /// Con quién prometiste no pelear nunca: la promotora no te lo ofrece.
  final Set<int> nuncaContra = {};

  /// Los días en los que no entrenas, si es que toca.
  Pausa? pausa;

  /// Compañeros de baja: su número y el gimnasio al que vuelven.
  final Map<int, String> deBaja = {};

  /// Gimnasios que quedan a horas de donde vives, hasta qué mes.
  final Map<String, int> lejosDeAqui = {};
  final List<CambioDeTecho> techo = [];

  /// Cuánto movió el techo cómo te estrenaste (null: aún se está formando).
  int? formacion;

  /// El techo con el que empezó la carrera (null en las partidas de antes), y
  /// lo que van sumando las finalizaciones hacia romperlo.
  int? salida;
  int rotura = 0;

  /// Sesiones entrenando reventado de los años ya repasados.
  int castigo = 0;

  /// El repaso de cada año (cuándo y con cuántas sesiones), las veces que
  /// entrenaste reventado desde entonces y la última noche que movió el techo.
  int repaso = 0, sesionesEnElRepaso = 0, alLimite = 0, ultimaGranNoche = -1;

  /// Los agentes con los que acabaste mal.
  final Set<String> agentesFuera = {};

  /// El rival que sabe lo que preparas (0: nadie).
  int sabeTuPlan = 0;

  /// El mes del último vídeo de sparring que se te filtró.
  int filtracion = 0;

  /// Medio año en las montañas, si estás allí (lib/fuera_de_casa.dart).
  FueraDeCasa? fuera;

  /// Desde qué mes estás en este gimnasio, y en cuál.
  String gimnasio = '';
  int gimnasioDesde = 0;

  /// De qué gimnasio, marca o instalación va cada historia abierta.
  final Map<String, String> deQue = {};

  Map<String, dynamic> toJson() => {
        if (cerrados.isNotEmpty) 'cerrados': [...cerrados],
        if (vetado.isNotEmpty) 'vetado': {...vetado},
        if (sinCuota.isNotEmpty) 'sinCuota': [...sinCuota],
        if (cuota.isNotEmpty) 'cuota': {...cuota},
        if (seFueron.isNotEmpty) 'seFueron': {for (final e in seFueron.entries) '${e.key}': e.value},
        if (pagos.isNotEmpty) 'pagos': [for (final p in pagos) [p.concepto, p.alMes, p.meses]],
        if (rachas.isNotEmpty) 'rachas': [for (final r in rachas) r.toRow()],
        if (forma.isNotEmpty) 'forma': [for (final r in forma) r.toRow()],
        if (animo.isNotEmpty) 'animo': [for (final r in animo) r.toRow()],
        if (viviendoFuera != 0) 'viviendoFuera': [viviendoFuera, deDondeTeFuiste],
        if (unicaMarca case final u?) 'unicaMarca': [u.$1, u.$2],
        if (huellas.isNotEmpty) 'huellas': {for (final e in huellas.entries) e.key: [e.value.$1, e.value.$2]},
        if (prometida case final p?) 'prometida': [p.$1, p.$2],
        if (nuncaContra.isNotEmpty) 'nuncaContra': [...nuncaContra],
        if (teConocen.isNotEmpty) 'teConocen': {for (final e in teConocen.entries) '${e.key}': e.value},
        if (pausa case final p?) 'pausa': [p.porque, p.hasta, p.lejos ? 1 : 0],
        if (deBaja.isNotEmpty) 'baja': {for (final e in deBaja.entries) '${e.key}': e.value},
        if (lejosDeAqui.isNotEmpty) 'lejosDeAqui': {...lejosDeAqui},
        if (techo.isNotEmpty) 'techo': [for (final t in techo) [t.mes, t.cuanto, t.porque]],
        if (formacion != null) 'formacion': formacion,
        if (salida != null) 'salida': salida,
        if (rotura != 0) 'rotura': rotura,
        if (castigo != 0) 'castigo': castigo,
        if (repaso != 0) 'repaso': [repaso, sesionesEnElRepaso],
        if (alLimite != 0) 'alLimite': alLimite,
        if (ultimaGranNoche >= 0) 'granNoche': ultimaGranNoche,
        if (agentesFuera.isNotEmpty) 'agentes': [...agentesFuera],
        if (sabeTuPlan != 0) 'plan': sabeTuPlan,
        if (filtracion != 0) 'filtracion': filtracion,
        if (fuera != null) 'fuera': fuera!.toJson(),
        if (gimnasio.isNotEmpty) 'gimnasio': [gimnasio, gimnasioDesde],
        if (deQue.isNotEmpty) 'deQue': {...deQue},
      };

  static Consecuencias fromJson(Object? raw) {
    final c = Consecuencias();
    if (raw is! Map) return c;
    Iterable<String> textos(String k) => raw[k] is List ? (raw[k] as List).whereType<String>() : const [];
    Map<String, int> cifras(String k) => {
          if (raw[k] is Map)
            for (final e in (raw[k] as Map).entries)
              if (e.value is num) '${e.key}': (e.value as num).toInt(),
        };
    Iterable<List> filas(String k) =>
        raw[k] is List ? (raw[k] as List).whereType<List>().where((l) => l.length == 3) : const [];
    c.cerrados.addAll(textos('cerrados'));
    c.sinCuota.addAll(textos('sinCuota'));
    c.agentesFuera.addAll(textos('agentes'));
    c.vetado.addAll(cifras('vetado'));
    c.cuota.addAll(cifras('cuota'));
    cifras('seFueron').forEach((k, v) {
      if (int.tryParse(k) case final int id) c.seFueron[id] = v;
    });
    for (final l in filas('pagos')) {
      if (l[1] is num && l[2] is num) c.pagos.add(PagoAlMes('${l[0]}', (l[1] as num).toInt(), (l[2] as num).toInt()));
    }
    List<Racha> rachas(String k) =>
        raw[k] is List ? [...(raw[k] as List).whereType<List>().map(Racha.fromRow).whereType<Racha>()] : const [];
    c.rachas.addAll(rachas('rachas'));
    c.forma.addAll(rachas('forma'));
    c.animo.addAll(rachas('animo'));
    if (raw['viviendoFuera'] case [final num hasta, final String de]) {
      c
        ..viviendoFuera = hasta.toInt()
        ..deDondeTeFuiste = de;
    }
    if (raw['unicaMarca'] case [final String quien, final num hasta]) c.unicaMarca = (quien, hasta.toInt());
    if (raw['huellas'] is Map) {
      (raw['huellas'] as Map).forEach((k, v) {
        if (v case [final num mes, final num quien]) c.huellas['$k'] = (mes.toInt(), quien.toInt());
      });
    }
    if (raw['prometida'] case [final num quien, final num hasta]) c.prometida = (quien.toInt(), hasta.toInt());
    if (raw['nuncaContra'] case final List<dynamic> l) c.nuncaContra.addAll(l.whereType<num>().map((x) => x.toInt()));
    cifras('teConocen').forEach((k, v) {
      if (int.tryParse(k) case final int id) c.teConocen[id] = v;
    });
    if (raw['pausa'] case [final String p, final num hasta, final num lejos]) {
      c.pausa = Pausa(p, hasta.toInt(), lejos: lejos == 1);
    }
    if (raw['baja'] is Map) {
      (raw['baja'] as Map).forEach((k, v) {
        if (int.tryParse('$k') case final int id) c.deBaja[id] = '$v';
      });
    }
    c.lejosDeAqui.addAll(cifras('lejosDeAqui'));
    for (final l in filas('techo')) {
      if (l[0] is num && l[1] is num) c.techo.add(CambioDeTecho((l[0] as num).toInt(), (l[1] as num).toInt(), '${l[2]}'));
    }
    c.formacion = (raw['formacion'] as num?)?.toInt();
    c.salida = (raw['salida'] as num?)?.toInt();
    c.rotura = (raw['rotura'] as num?)?.toInt() ?? 0;
    c.castigo = (raw['castigo'] as num?)?.toInt() ?? 0;
    if (raw['repaso'] case [final num cuando, final num sesiones]) {
      c
        ..repaso = cuando.toInt()
        ..sesionesEnElRepaso = sesiones.toInt();
    }
    c.alLimite = (raw['alLimite'] as num?)?.toInt() ?? 0;
    c.ultimaGranNoche = (raw['granNoche'] as num?)?.toInt() ?? -1;
    c.sabeTuPlan = (raw['plan'] as num?)?.toInt() ?? 0;
    c.filtracion = (raw['filtracion'] as num?)?.toInt() ?? 0;
    c.fuera = FueraDeCasa.fromJson(raw['fuera']);
    if (raw['gimnasio'] case [final String g, final num d]) {
      c
        ..gimnasio = g
        ..gimnasioDesde = d.toInt();
    }
    if (raw['deQue'] is Map) (raw['deQue'] as Map).forEach((k, v) => c.deQue['$k'] = '$v');
    return c;
  }
}

/// Lo que puede moverse el techo hoy si se pide [cuanto], con lo que ya se ha
/// movido ([antes]). Los topes van por año y por carrera.
int techoQueCabe(int cuanto, List<CambioDeTecho> antes, int mes) {
  final int total = antes.fold(0, (a, t) => a + t.cuanto);
  final Iterable<int> delAno = [for (final t in antes) if (mes - t.mes < 12) t.cuanto];
  if (cuanto > 0) {
    final int subido = delAno.where((x) => x > 0).fold(0, (a, b) => a + b);
    return max(0, min(cuanto, min(kTechoSubeAlAno - subido, kTechoSubeEnTotal - total)));
  }
  final int bajado = -delAno.where((x) => x < 0).fold(0, (a, b) => a + b);
  return -max(0, min(-cuanto, min(kTechoBajaAlAno - bajado, kTechoBajaEnTotal + total)));
}

extension LoQueDejaCadaDecision on Manager {
  // ── Lo que vuelve ─────────────────────────────────────────────────────────

  /// Apunta que hiciste [que], por si algún día vuelve.
  void dejarHuella(String que, [int quien = 0]) => consecuencias.huellas[que] = (mesDeHoy, quien);

  /// Si hiciste [que] hace [meses] o más: con quién fue. Null si no.
  int? huellaDe(String que, int meses) => switch (consecuencias.huellas[que]) {
        (final int mes, final int quien) when mesDeHoy - mes >= meses => quien,
        _ => null,
      };

  /// La promotora te da su palabra: tu próxima oferta es contra [el], en cuanto
  /// los dos podáis pelear.
  void prometerPelea(String el) {
    rivalPedido = el;
    consecuencias.prometida = (idPorNombre(el), mesDeHoy + 12);
  }

  /// Si la pelea con [el] está hablada, y no solo pedida.
  bool peleaHablada(String el) => switch (consecuencias.prometida) {
        (final int id, final int hasta) => mesDeHoy <= hasta && id == idPorNombre(el),
        _ => false,
      };

  // ── Tu techo y tu ritmo ───────────────────────────────────────────────────

  /// Cambia hasta dónde puedes llegar. Devuelve la frase, o '' si no se mueve.
  String moverTecho(int cuanto, String porque) {
    if (!peleasTu) return '';
    final f = currentFighter;
    int n = techoQueCabe(cuanto, consecuencias.techo, mesDeHoy);
    final int nuevo = (f.potentialCap + n).clamp(55, 97);
    // A quien ya está por encima del tope no se le quita nada al subir.
    n = n > 0 && nuevo < f.potentialCap ? 0 : nuevo - f.potentialCap;
    if (n == 0) return '';
    f.potentialCap += n;
    consecuencias.techo.add(CambioDeTecho(mesDeHoy, n, porque));
    return n > 0 ? 'Puedes llegar más lejos que antes: sube tu techo.' : 'Has perdido algo que no vuelve: baja tu techo.';
  }

  /// [porCiento] de más o de menos en lo que mejoras, durante [meses]. En una
  /// sola cosa con [area]; con [secreta] no se dice hasta que se vea.
  String cambiarElRitmo(int porCiento, int meses, String porque, {String area = '', bool secreta = false}) {
    if (!peleasTu || porCiento == 0) return '';
    consecuencias.rachas
      ..removeWhere((r) => r.porque == porque && r.area == area)
      ..add(Racha(porque, porCiento, mesDeHoy + meses, area: area, secreta: secreta));
    if (secreta) return '';
    if (area.isNotEmpty) {
      final String que = switch (area) {
        'striking' => 'El golpeo',
        'grappling' => 'La lucha',
        'submissions' => 'El suelo',
        'defense' => 'La defensa',
        _ => 'El físico',
      };
      return porCiento > 0 ? '$que mejora más deprisa durante $meses meses.' : '$que mejora más despacio durante $meses meses.';
    }
    return porCiento > 0 ? 'Mejoras más deprisa durante $meses meses.' : 'Mejoras más despacio durante $meses meses.';
  }

  /// Lo que se deja antes de tiempo: ni se cobra ni pesa más.
  void dejarDePagar(String concepto) => consecuencias.pagos.removeWhere((p) => p.concepto == concepto);
  void dejarDeNotar(String porque) => consecuencias.rachas.removeWhere((r) => r.porque == porque);

  Iterable<Racha> get rachasDeHoy => consecuencias.rachas.where((r) => r.hasta > mesDeHoy);

  double _ritmo(bool Function(Racha) cuenta, [String? area]) {
    if (!peleasTu) return 1;
    final int n = rachasDeHoy.where(cuenta).fold<int>(0, (a, r) => a + r.porCiento) + ritmoDeTuCasa(area);
    return n == 0 ? 1 : (1 + n / 100).clamp(kRitmoMinimo, kRitmoMaximo);
  }

  /// Lo que multiplica cada sesión, sea de lo que sea.
  double get ritmoDeMejora => _ritmo((r) => r.area.isEmpty);

  /// Lo mismo contando lo que solo toca a [clave] (null: el físico).
  double ritmoDe(String? clave) => _ritmo(
      (r) => r.area.isEmpty || (clave == null ? r.area == 'fisico' : kSubSkillsByCategory[r.area]?.contains(clave) ?? false),
      clave == null ? null : kSubSkillsByCategory.entries.where((e) => e.value.contains(clave)).firstOrNull?.key);

  /// Lo que se ve en Desarrollo: sin lo que aún no sabes.
  double get ritmoQueSeVe => _ritmo((r) => !r.secreta);

  /// Lo que era secreto ya se sabe.
  void destapar(String porque) {
    for (int i = 0; i < consecuencias.rachas.length; i++) {
      final Racha r = consecuencias.rachas[i];
      if (r.porque == porque && r.secreta) consecuencias.rachas[i] = Racha(r.porque, r.porCiento, r.hasta, area: r.area);
    }
  }

  /// [cuanto] de ánimo cada mes, durante [meses]. No se avisa: se nota.
  void pesarCadaMes(int cuanto, int meses, String porque) {
    if (!peleasTu) return;
    consecuencias.animo
      ..removeWhere((r) => r.porque == porque)
      ..add(Racha(porque, cuanto, mesDeHoy + meses));
  }

  void dejarDePesar(String porque) => consecuencias.animo.removeWhere((r) => r.porque == porque);

  static const String kVivirFuera = 'Vivir en otro país';

  /// Le viste lesionado en la jaula y decidiste: lo que piensan después él, el
  /// público y la promotora. Devuelve la frase del resultado.
  String trasVerleLesionado(Fighter rival, {required bool aprovechaste, required bool gano}) {
    final f = currentFighter;
    final int fans = max(300, (f.socialMediaFollowers * 0.03 / 100).round() * 100);
    if (aprovechaste) {
      gestoAnte(Mirada.aficion, -6);
      gestoAnte(Mirada.deportiva, 3);
      calentar(rival.name, 25);
      f.socialMediaFollowers = max(0, f.socialMediaFollowers - fans);
      return 'Fuiste a por su lesión. ${rival.name} no lo va a olvidar, y parte del público tampoco.';
    }
    gestoAnte(Mirada.aficion, 9);
    gestoAnte(Mirada.historia, 5);
    calentar(rival.name, -30);
    f.socialMediaFollowers += fans * 2;
    recordar(TipoDeHecho.respeto, quien: [tuId, idDe(rival)], importancia: 4, datos: {'que': 'lesion'});
    if (!gano) {
      promoterSatisfaction = max(0, promoterSatisfaction - 4);
      return 'Pediste que le mirara el médico y acabaste perdiendo. Nadie te lo echa en cara, y casi nadie lo habría hecho.';
    }
    return 'Pediste que le mirara el médico. ${rival.name} te busca en el pasillo para darte la mano.';
  }

  // ── Vivir en otro país ────────────────────────────────────────────────────

  bool get vivesEnOtroPais => peleasTu && consecuencias.viviendoFuera > mesDeHoy;

  /// Te vas a entrenar a [g] durante [meses]. Los gimnasios de casa quedan a un
  /// vuelo, y los tuyos también.
  void vivirFuera(Gym g, int meses) {
    final Gym? antes = currentGym;
    final c = consecuencias
      ..viviendoFuera = mesDeHoy + meses
      ..deDondeTeFuiste = antes?.clave ?? '';
    for (final x in todosLosGimnasios) {
      if (x.region != g.region) c.lejosDeAqui[x.clave] = mesDeHoy + meses;
    }
    irseA(g, conTuEntrenador: false);
  }

  /// Vuelves: al gimnasio de antes si sigue abierto. Devuelve cuál es.
  Gym? volverDeFuera() {
    final c = consecuencias;
    c
      ..viviendoFuera = 0
      ..lejosDeAqui.clear();
    final Gym? suyo = gymPorClave(c.deDondeTeFuiste);
    final Gym? de = suyo != null && sePuedeEntrenarEn(suyo) ? suyo : null;
    if (playerGym != null) return null;
    if (de == null) return _aOtroSitio(const []);
    irseA(de, conTuEntrenador: false);
    return de;
  }

  // ── Días sin entrenar y noches peores ─────────────────────────────────────

  /// Lo que te tiene sin entrenar hoy, o null.
  Pausa? get parado {
    final Pausa? p = consecuencias.pausa;
    return p != null && peleasTu && !isRetired && p.hasta > currentAbsWeek ? p : null;
  }

  /// Los avances que te quedan sin entrenar.
  int get avancesParado => parado == null ? 0 : parado!.hasta - currentAbsWeek;

  /// No entrenas en [avances] (de dos días), y mientras no hay pelea: la
  /// firmada se retrasa. Devuelve la frase, o ''.
  String parar(int avances, String porque, {bool lejos = false}) {
    if (!peleasTu || avances <= 0) return '';
    deSparring = null;
    consecuencias.pausa = Pausa(porque, currentAbsWeek + avances, lejos: lejos);
    if (scheduledFight == null) {
      enfriarLasOfertas(avances);
      return '';
    }
    return retrasarLaPelea(avances);
  }

  /// La pelea firmada se retrasa si cae dentro de [avances] o justo después.
  String retrasarLaPelea(int avances) {
    final sf = scheduledFight;
    if (sf == null || weeksUntilFight() > avances + 7) return '';
    if (torneoQueNoEspera) {
      if (weeksUntilFight() > avances) return '';
      seCaeTuPelea('El torneo no espera.');
      return 'Ese torneo ya no lo haces.\n';
    }
    final String rival = sf.opponent.name;
    aplazarPelea(avances - weeksUntilFight() + 8);
    return 'La pelea contra $rival se retrasa hasta que puedas.\n';
  }

  /// Unos meses llegando peor a las peleas ([porCiento] de tu nivel).
  String pelearPeor(int porCiento, int meses, String porque) {
    if (!peleasTu) return '';
    consecuencias.forma
      ..removeWhere((r) => r.porque == porque)
      ..add(Racha(porque, porCiento, mesDeHoy + meses));
    return 'Durante $meses meses llegarás algo peor a las peleas.';
  }

  void dejarDePelearPeor(String porque) => consecuencias.forma.removeWhere((r) => r.porque == porque);

  /// Lo que te quita todo ello la noche de la pelea.
  double get castigoPorLoQueArrastras => !peleasTu
      ? 0
      : consecuencias.forma.where((r) => r.hasta > mesDeHoy).fold(0, (a, r) => a + r.porCiento).clamp(0, 5) / 100;

  // ── Los gimnasios ─────────────────────────────────────────────────────────

  bool estaCerrado(Gym g) =>
      consecuencias.cerrados.contains(g.clave) || (gimnasioPorClave(g.clave)?.abierto == false);
  bool teVetan(Gym g) => (consecuencias.vetado[g.clave] ?? 0) > mesDeHoy;
  bool quedaLejos(Gym g) => (consecuencias.lejosDeAqui[g.clave] ?? 0) > mesDeHoy;
  bool sePuedeEntrenarEn(Gym g) => !estaCerrado(g) && !teVetan(g) && !quedaLejos(g);

  /// Los que te abren la puerta hoy.
  List<Gym> get gimnasiosAbiertos => [
        for (final g in todosLosGimnasios)
          if (sePuedeEntrenarEn(g) && (currentFighter.reputation >= g.minReputation || g.clave == currentGym?.clave)) g,
      ];

  /// Lo que pagas al mes en [g].
  int cuotaDe(Gym g) =>
      consecuencias.sinCuota.contains(g.clave) ? 0 : g.monthlyCost * (100 + (consecuencias.cuota[g.clave] ?? 0)) ~/ 100;

  /// Meses en el gimnasio de ahora.
  int get mesesEnElGimnasio {
    final String hoy = playerGym != null ? 'tuyo' : (currentGym?.clave ?? '');
    if (consecuencias.gimnasio != hoy) {
      consecuencias
        ..gimnasio = hoy
        ..gimnasioDesde = mesDeHoy;
      _seQuedaAlli();
    }
    return mesDeHoy - consecuencias.gimnasioDesde;
  }

  /// Al cambiar de gimnasio, lo que hacías en el otro se queda allí.
  void _seQuedaAlli() {
    kPagosDelGimnasio.forEach(dejarDePagar);
    kRachasDelGimnasio.forEach(dejarDeNotar);
  }

  /// Adónde podrías ir, de mejor a peor: que te dejen, que puedas pagarlo y de
  /// lo que ya tienes para abajo antes que lejos de casa.
  List<Gym> sitiosParaIr({bool mejores = false}) {
    final Gym? hoy = currentGym;
    final l = [
      for (final g in gimnasiosAbiertos)
        if (g.clave != hoy?.clave && (cuotaDe(g) * 4 <= max(0, money) || g.tier == GymTier.basico))
          if (!mejores || g.tier.index > (hoy?.tier.index ?? 0)) g,
    ];
    int lejos(Gym g) => (hoy == null || g.region == hoy.region ? 0 : 1);
    return l
      ..sort((a, b) {
        // Si te buscan sitio, primero los de tu zona; si buscas uno mejor, el mejor.
        final int nivel = b.tier.index.compareTo(a.tier.index), zona = lejos(a).compareTo(lejos(b));
        return mejores ? (nivel != 0 ? nivel : zona) : (zona != 0 ? zona : nivel);
      });
  }

  /// Si puede cerrar sin dejarte en la calle: queda otro para empezar.
  bool puedeCerrar(Gym g) =>
      !estaCerrado(g) && availableGyms.any((x) => x.clave != g.clave && x.minReputation == 0 && sePuedeEntrenarEn(x));

  /// Entrenas en [g] desde hoy. [con]: quien se viene contigo. Tu entrenador
  /// también, si os lleváis bien.
  void irseA(Gym g, {Iterable<String> con = const [], bool conTuEntrenador = true}) {
    final t = entrenadorPrincipal;
    if (conTuEntrenador && t != null && estadoDe(t.nombre).lealtad >= 60) llevarA(t, g.clave);
    currentGym = g;
    mudarteConElGimnasio(g);
    consecuencias
      ..gimnasio = g.clave
      ..gimnasioDesde = mesDeHoy;
    _seQuedaAlli();
    rehacerElEquipo(con);
    cerrarLaCharlaSiYaNoEsTuyo();
  }

  /// [g] cierra para siempre. Si entrenabas ahí, te vas a otro: lo devuelve.
  Gym? cerrarGimnasio(Gym g, {Iterable<String> con = const []}) {
    if (!puedeCerrar(g)) return null;
    consecuencias
      ..cerrados.add(g.clave)
      ..sinCuota.remove(g.clave)
      ..cuota.remove(g.clave);
    final Gym? otro = playerGym == null && currentGym?.clave == g.clave ? _aOtroSitio(con) : null;
    // Y se cierra para todos los que entrenaban allí.
    tuGimnasioCierra(g);
    return otro;
  }

  /// No te dejan volver a [g] en [meses]. Si entrenabas ahí, te vas a otro.
  Gym? vetarteEn(Gym g, int meses, {Iterable<String> con = const []}) {
    consecuencias.vetado[g.clave] = mesDeHoy + meses;
    return playerGym == null && currentGym?.clave == g.clave ? _aOtroSitio(con) : null;
  }

  Gym _aOtroSitio(Iterable<String> con) {
    // Del nivel que tenías o menos: lo mejor hay que ir a buscarlo.
    final int tenias = currentGym?.tier.index ?? 0;
    final List<Gym> l = sitiosParaIr();
    final Gym g = l.where((x) => x.tier.index <= tenias).firstOrNull ??
        l.firstOrNull ??
        availableGyms.firstWhere((x) => x.minReputation == 0 && !estaCerrado(x));
    irseA(g, con: con);
    return g;
  }

  // ── Los que entrenan contigo ──────────────────────────────────────────────

  bool noVuelve(Fighter f) => f.id > 0 && (consecuencias.seFueron[f.id] ?? 0) > mesDeHoy;

  /// Deja de entrenar contigo, y no vuelve en [meses] salvo que lo arregles.
  void seVaDelGimnasio(Fighter f, int meses) {
    consecuencias.seFueron[idDe(f)] = mesDeHoy + meses;
    companeros.remove(f.name);
    olvidarSparrings();
  }

  /// Lesionado: no entrena en [meses] y luego vuelve, si sigues en el mismo sitio.
  void quedaDeBaja(Fighter f, int meses) {
    if (!companeros.contains(f.name)) return;
    seVaDelGimnasio(f, meses);
    consecuencias.deBaja[idDe(f)] = _aqui;
  }

  /// Vuelve de la baja. False si ya no entrenáis en el mismo gimnasio.
  bool vuelveDeLaBaja(Fighter f) {
    final String? donde = consecuencias.deBaja.remove(idDe(f));
    if (donde != null && donde == _aqui) vuelveAlGimnasio(f);
    return companeros.contains(f.name);
  }

  String get _aqui => playerGym != null ? 'tuyo' : (currentGym?.clave ?? '');

  /// La mitad del gimnasio se marcha (menos [salvo]).
  void seVaMedioGimnasio(int meses, {String salvo = ''}) {
    final List<Fighter> l = [for (final f in equipo) if (f.name != salvo) f];
    for (final f in l.take((l.length + 1) ~/ 2)) {
      seVaDelGimnasio(f, meses);
    }
  }

  void vuelveAlGimnasio(Fighter f) {
    consecuencias.seFueron.remove(idDe(f));
    consecuencias.deBaja.remove(idDe(f));
    if (!companeros.contains(f.name)) companeros.add(f.name);
    olvidarSparrings();
  }

  // ── Lo demás ──────────────────────────────────────────────────────────────

  void pagarCadaMes(String concepto, int alMes, int meses) => consecuencias.pagos.add(PagoAlMes(concepto, alMes, meses));

  int get pagosDelMes => consecuencias.pagos.fold(0, (a, p) => a + p.alMes);

  /// Lo que pierdes la noche de la pelea si el rival sabe lo que preparas, o si
  /// entrenasteis juntos y ya te conoce.
  double get castigoPorPlanFiltrado {
    final int id = scheduledFight?.opponent.id ?? 0;
    if (id == 0) return 0;
    if (consecuencias.sabeTuPlan == id) return kCastigoPorPlanFiltrado;
    return (consecuencias.teConocen[id] ?? 0) > mesDeHoy ? kCastigoPorPlanFiltrado * 2 / 3 : 0;
  }

  /// Rompes con tu agente, y no vuelve a llamarte.
  void romperConElAgente() {
    final String clave = currentAgent.clave;
    // Rompes con causa: no se paga nada.
    representantes.tuya?.multa = false;
    fireAgent();
    consecuencias.agentesFuera.add(clave);
  }

  /// Cada mes, en todos los oficios.
  void mesDeLasConsecuencias() {
    final c = consecuencias;
    // El seguro es de quien pelea: al dejarlo, se acaba.
    if (!peleasTu) dejarDePagar(kSeguroMedico);
    mesDelTecho();
    for (final p in c.pagos.toList()) {
      apuntar(p.concepto, p.alMes);
      if (--p.meses <= 0) c.pagos.remove(p);
    }
    mesDeLaManutencion();
    // Se acabó el año y no dijiste nada: vuelves.
    if (c.viviendoFuera != 0 && !vivesEnOtroPais) {
      dejarDePagar(kVivirFuera);
      volverDeFuera();
    }
    if (vivesEnOtroPais) {
      for (final p in casa.estan) {
        p.acercar(-2);
      }
      if (vida.conPareja) vida.tension = (vida.tension + 3).clamp(0, 100);
    }
    if (peleasTu) {
      final int peso = c.animo.where((r) => r.hasta > mesDeHoy).fold(0, (a, r) => a + r.porCiento);
      if (peso != 0) currentFighter.morale = (currentFighter.morale + peso).clamp(0, 100);
    }
    c.animo.removeWhere((r) => r.hasta <= mesDeHoy);
    c.teConocen.removeWhere((_, m) => m <= mesDeHoy);
    if (c.unicaMarca case (_, final int hasta) when hasta <= mesDeHoy) c.unicaMarca = null;
    c.rachas.removeWhere((r) => r.hasta <= mesDeHoy);
    c.vetado.removeWhere((_, m) => m <= mesDeHoy);
    for (final e in c.deBaja.entries.toList()) {
      if ((c.seFueron[e.key] ?? 0) > mesDeHoy) continue;
      final Fighter? f = persona(e.key);
      f == null || delMundo(f.name) == null ? c.deBaja.remove(e.key) : vuelveDeLaBaja(f);
    }
    c.seFueron.removeWhere((_, m) => m <= mesDeHoy);
    c.forma.removeWhere((r) => r.hasta <= mesDeHoy);
    c.lejosDeAqui.removeWhere((_, m) => m <= mesDeHoy);
    if (parado == null) c.pausa = null;
    if (c.sabeTuPlan != 0 && scheduledFight == null && rivalPedido == null) c.sabeTuPlan = 0;
    if (peleasTu) mesesEnElGimnasio;
  }
}
