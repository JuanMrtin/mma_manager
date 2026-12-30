// Lo que se guarda de vivir entre deportes: de cuál vives, cómo vas en la jaula,
// lo que fuiste capaz de hacer, los permisos, las plazas, los honores y la oferta
// que haya encima de la mesa. Solo datos (test/universo_test.dart); lo
// que pasa con ellos, en lib/vivir_del_deporte.dart, lib/permisos.dart,
// lib/seleccion.dart, lib/honores.dart y lib/cambio_de_deporte.dart.
import 'casas.dart';
import 'disciplinas.dart';

int _n(Object? x) => (x as num?)?.toInt() ?? 0;

/// Una parte de tu vida: de qué deporte vivías. Sin deporte, la jaula.
class Etapa {
  final Deporte? deporte;
  final int desde;
  int hasta;
  Etapa(this.deporte, this.desde, {this.hasta = 0});
  List<Object> toRow() => [deporte?.name ?? '', desde, hasta];
  static Etapa? fromRow(Object? r) => r is List && r.length >= 3 ? Etapa(Deporte.de(r[0]), _n(r[1]), hasta: _n(r[2])) : null;
}

/// Los deportes, según lo que le importa a quien te paga por pelear en otro sitio.
enum Grupo {
  suelo('Sin golpes', 'Jiu-jitsu, grappling y lo que se gana en el suelo.'),
  federado('De federación', 'Judo, lucha, karate, taekwondo, boxeo amateur… Con tu país o tu club.'),
  golpeo('A golpes', 'Boxeo, kickboxing, muay thai: cobras por pelear y te pueden noquear.'),
  duro('Sin guantes', 'Bare knuckle y lethwei. Cortes, manos rotas y cicatrices.');

  const Grupo(this.titulo, this.texto);
  final String titulo, texto;
}

Grupo grupoDe(Deporte d) => switch (d) {
      Deporte.jiujitsu || Deporte.sinGi || Deporte.soloSumision || Deporte.combateDeSuelo => Grupo.suelo,
      Deporte.boxeo || Deporte.kickboxing || Deporte.muayThai || Deporte.sanda || Deporte.combatSambo => Grupo.golpeo,
      Deporte.sinGuantes || Deporte.lethwei || Deporte.callejera => Grupo.duro,
      _ => Grupo.federado,
    };

/// Con qué condición te dejan.
enum Condicion {
  parte('Se quedan una parte de tu bolsa'),
  otraPelea('Tu contrato se alarga una pelea'),
  unaVez('Es por una vez'),
  sinPiernas('Nada de llaves a las piernas');

  const Condicion(this.titulo);
  final String titulo;
}

/// Un sí por escrito: para una organización o, si se negoció en el contrato, para
/// todo un grupo.
class Permiso {
  /// La promotora que lo da.
  final String liga;

  /// Para quién ('' si es para el grupo entero).
  final String org;
  final Grupo? grupo;

  /// Mes en que caduca; 0, con el contrato.
  final int hasta;
  final Set<Condicion> condiciones;
  Permiso(this.liga, {this.org = '', this.grupo, this.hasta = 0, Set<Condicion>? condiciones}) : condiciones = condiciones ?? {};
  List<Object> toRow() => [liga, org, grupo?.name ?? '', hasta, [for (final c in condiciones) c.name]];
  static Permiso? fromRow(Object? r) {
    if (r is! List || r.length < 5) return null;
    return Permiso('${r[0]}', org: '${r[1]}', grupo: Grupo.values.where((g) => g.name == r[2]).firstOrNull, hasta: _n(r[3]),
        condiciones: {for (final x in (r[4] as List? ?? const [])) ?Condicion.values.where((c) => c.name == x).firstOrNull});
  }
}

/// Por dónde se llega a Los Juegos.
enum ViaDePlaza {
  mundial('Por tu podio en el mundial del año anterior'),
  ranking('Por el ranking'),
  continental('Por el continental'),
  preolimpico('En el preolímpico');

  const ViaDePlaza(this.texto);
  final String texto;
}

enum TipoDeHonor {
  deporte('Del deporte'),
  prensa('De la prensa'),
  pais('De tu país'),
  publico('De la gente'),
  salon('Salones de la fama'),
  homenaje('Homenajes');

  const TipoDeHonor(this.titulo);
  final String titulo;
}

/// Algo que te dieron. No se borra nunca.
class Honor {
  /// Qué es, para no dártelo dos veces ("rey.boxeo", "orden.oro").
  final String clave;
  final TipoDeHonor tipo;
  final String titulo, quien, motivo;
  final int cuando;

  /// Estuviste entre los finalistas y se lo llevó otro.
  final bool finalista;

  /// No quisiste recogerlo.
  bool rechazado;
  Honor(this.clave, this.tipo, this.titulo, {required this.quien, required this.motivo, required this.cuando, this.finalista = false, this.rechazado = false});
  List<Object> toRow() => [clave, tipo.name, titulo, quien, motivo, cuando, finalista ? 1 : 0, rechazado ? 1 : 0];
  static Honor? fromRow(Object? r) {
    if (r is! List || r.length < 8) return null;
    final t = TipoDeHonor.values.where((t) => t.name == r[1]).firstOrNull;
    return t == null ? null : Honor('${r[0]}', t, '${r[2]}', quien: '${r[3]}', motivo: '${r[4]}', cuando: _n(r[5]), finalista: _n(r[6]) == 1, rechazado: _n(r[7]) == 1);
  }
}

/// Lo que se puede poner sobre la mesa al cambiar de deporte.
enum PideAlCambiar {
  dinero('Más bolsa'),
  prima('Una prima por firmar'),
  menos('Menos peleas'),
  asequible('Un primer rival a tu medida'),
  tiempo('Medio año para prepararte'),
  libertad('Seguir compitiendo en lo tuyo');

  const PideAlCambiar(this.titulo);
  final String titulo;
}

/// Una promotora de la jaula que te quiere, vengas de donde vengas.
class OfertaDeCambio {
  final String liga;
  int peleas, bolsa, prima;

  /// Lo que piensan que vales deportivamente y lo que creen que vendes (0-100).
  final int deportivo, comercial;

  /// Avance en que caduca, y la paciencia que les queda.
  final int hasta;
  int paciencia;
  final Set<PideAlCambiar> pedido, concedido;
  OfertaDeCambio(this.liga, {required this.peleas, required this.bolsa, this.prima = 0, required this.deportivo, required this.comercial, required this.hasta, this.paciencia = 3,
      Set<PideAlCambiar>? pedido, Set<PideAlCambiar>? concedido})
      : pedido = pedido ?? {},
        concedido = concedido ?? {};
  List<Object> toRow() => [liga, peleas, bolsa, prima, deportivo, comercial, hasta, paciencia, [for (final p in pedido) p.name], [for (final p in concedido) p.name]];
  static OfertaDeCambio? fromRow(Object? r) {
    if (r is! List || r.length < 10) return null;
    Set<PideAlCambiar> s(Object? l) => {for (final x in (l as List? ?? const [])) ?PideAlCambiar.values.where((p) => p.name == x).firstOrNull};
    return OfertaDeCambio('${r[0]}', peleas: _n(r[1]), bolsa: _n(r[2]), prima: _n(r[3]), deportivo: _n(r[4]), comercial: _n(r[5]), hasta: _n(r[6]), paciencia: _n(r[7]),
        pedido: s(r[8]), concedido: s(r[9]));
  }
}

class Universo {
  /// El deporte del que vives y de quién es (por número). Sin él, la jaula.
  Deporte? principal;
  int principalDe;
  final List<Etapa> etapas;

  /// Lo hecho que estás a la jaula (0-100). -1: siempre has sido de ella.
  double jaula;

  /// Lo que le das a prepararte para ella mientras vives de otra cosa (0-3).
  int jaulaDedicas;

  /// Lo más alto que has tenido cada habilidad: de ahí se vuelve antes.
  final Map<String, int> picos;

  /// Media medida de olvido, hasta que hace un punto.
  double olvido;

  final List<Permiso> permisos;

  /// Suspendido por la federación de un deporte, hasta qué mes.
  final Map<Deporte, int> sanciones;

  /// "judo|2028" → por dónde llegó la plaza.
  final Map<String, ViaDePlaza> plazas;

  /// Los años en que llevaste la bandera.
  final Set<int> bandera;
  final List<Honor> honores;
  OfertaDeCambio? oferta;
  int ultimaOferta;

  /// El contrato de la jaula que te guardan mientras pruebas otra cosa de la
  /// misma promotora (lib/tu_casa.dart).
  EnPausa? pausa;

  /// Situaciones que ya han pasado, y en qué mes.
  final Map<String, int> pasado;

  /// Tu primer rival en la jaula será de los que se pueden ganar; y hasta qué
  /// avance no te programan nada.
  bool rivalAsequible;
  int sinPeleaHasta;

  /// Los capítulos de la guía que ya se te han abierto y los que has leído.
  final Set<String> abiertos, leidos;

  Universo({this.principal, this.principalDe = 0, List<Etapa>? etapas, this.jaula = -1, this.jaulaDedicas = 0, Map<String, int>? picos, this.olvido = 0, List<Permiso>? permisos,
      Map<Deporte, int>? sanciones, Map<String, ViaDePlaza>? plazas, Set<int>? bandera, List<Honor>? honores, this.oferta, this.ultimaOferta = 0, Map<String, int>? pasado,
      this.rivalAsequible = false, this.sinPeleaHasta = 0, this.pausa, Set<String>? abiertos, Set<String>? leidos})
      : etapas = etapas ?? [],
        picos = picos ?? {},
        permisos = permisos ?? [],
        sanciones = sanciones ?? {},
        plazas = plazas ?? {},
        bandera = bandera ?? {},
        honores = honores ?? [],
        pasado = pasado ?? {},
        abiertos = abiertos ?? {},
        leidos = leidos ?? {};

  Map<String, dynamic> toJson() => {
        if (principal != null) 'p': principal!.name, if (principalDe > 0) 'q': principalDe, if (etapas.isNotEmpty) 'e': [for (final e in etapas) e.toRow()],
        'j': (jaula * 10).round(), if (jaulaDedicas > 0) 'jd': jaulaDedicas, if (picos.isNotEmpty) 'pi': picos, if (olvido > 0) 'ol': (olvido * 100).round(),
        if (permisos.isNotEmpty) 'pe': [for (final p in permisos) p.toRow()], if (sanciones.isNotEmpty) 'sa': {for (final e in sanciones.entries) e.key.name: e.value},
        if (plazas.isNotEmpty) 'pl': {for (final e in plazas.entries) e.key: e.value.name}, if (bandera.isNotEmpty) 'b': [...bandera],
        if (honores.isNotEmpty) 'h': [for (final h in honores) h.toRow()], if (oferta != null) 'o': oferta!.toRow(), if (ultimaOferta > 0) 'u': ultimaOferta,
        if (pasado.isNotEmpty) 'x': pasado, if (rivalAsequible) 'ra': 1, if (sinPeleaHasta > 0) 'sp': sinPeleaHasta, if (pausa != null) 'pa': pausa!.toRow(),
        if (abiertos.isNotEmpty) 'ga': [...abiertos], if (leidos.isNotEmpty) 'gl': [...leidos],
      };

  static Universo fromJson(Object? raw) {
    if (raw is! Map) return Universo();
    Map<String, int> enteros(Object? m) => {for (final e in (m as Map? ?? const {}).entries) '${e.key}': _n(e.value)};
    return Universo(
      principal: Deporte.de(raw['p']), principalDe: _n(raw['q']), etapas: [for (final x in (raw['e'] as List? ?? const [])) ?Etapa.fromRow(x)],
      jaula: raw['j'] is num ? _n(raw['j']) / 10 : -1, jaulaDedicas: _n(raw['jd']).clamp(0, 3), picos: enteros(raw['pi']), olvido: _n(raw['ol']) / 100,
      permisos: [for (final x in (raw['pe'] as List? ?? const [])) ?Permiso.fromRow(x)],
      sanciones: {for (final e in enteros(raw['sa']).entries) if (Deporte.de(e.key) case final Deporte d) d: e.value},
      plazas: {for (final e in (raw['pl'] as Map? ?? const {}).entries) '${e.key}': ViaDePlaza.values.where((v) => v.name == e.value).firstOrNull ?? ViaDePlaza.ranking},
      bandera: {for (final x in (raw['b'] as List? ?? const [])) _n(x)}, honores: [for (final x in (raw['h'] as List? ?? const [])) ?Honor.fromRow(x)],
      oferta: OfertaDeCambio.fromRow(raw['o']), ultimaOferta: _n(raw['u']), pasado: enteros(raw['x']), rivalAsequible: _n(raw['ra']) == 1, sinPeleaHasta: _n(raw['sp']), pausa: EnPausa.fromRow(raw['pa']),
      abiertos: {for (final x in (raw['ga'] as List? ?? const [])) '$x'}, leidos: {for (final x in (raw['gl'] as List? ?? const [])) '$x'},
    );
  }
}
