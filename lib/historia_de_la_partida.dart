// La historia dentro de la partida: tu vitrina, cómo se te mide, los Eternos,
// las épocas, las escuelas y lo que alguien descubre mirando el archivo. Las
// reglas, en lib/vitrina.dart, legado.dart, eternos.dart y eras.dart; las
// decisiones, en lib/historia_escenas.dart.
//
// Todo sale de lo que pasó: el registro de los cinturones, tus peleas y el
// archivo. Volver a mirarlo no cambia nada (test/historia_partida_test.dart).
import 'dart:math';

import 'aficion_de_la_partida.dart';
import 'archivo.dart';
import 'eras.dart';
import 'eternos.dart';
import 'fighter.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_del_mundo.dart';
import 'gym.dart' show Gym;
import 'historia_escenas.dart';
import 'hitos.dart';
import 'honores.dart';
import 'vivir_del_deporte.dart';
import 'league.dart';
import 'legado.dart';
import 'manager.dart';
import 'memoria.dart';
import 'peso.dart' show nombrePeso;
import 'premios.dart';
import 'promotoras_de_la_partida.dart';
import 'realismo_config.dart';
import 'reportajes.dart';
import 'que_fue_de.dart';
import 'reputaciones.dart';
import 'tecnico.dart';
import 'tu_gente.dart';
import 'vitrina.dart';
import 'carrera_deportes.dart';
import 'disciplinas.dart';
import 'world_sim.dart' show ligaDeEtiqueta;

/// Algo que alguien encontró tirando del hilo: el tipo, de quién va, dónde y
/// cuándo se contó.
enum TipoDeHallazgo { elMismoGimnasio, leGanasteAntes, seLoDevolvio, superaAlMaestro, volvioAnosDespues, dosPesos, aprendioAqui, ultimoCampeon }

class Hallazgo {
  final TipoDeHallazgo tipo;
  final int a, b, n, cuando;
  final String org, donde;
  const Hallazgo(this.tipo, this.a, {this.b = 0, this.n = 0, this.org = '', this.donde = '', required this.cuando});

  String get huella => '${tipo.name}|$a|$b|$org';
  List<Object> toRow() => [tipo.name, a, b, n, org, donde, cuando];
  static Hallazgo? fromRow(Object? r) {
    if (r is! List || r.length < 7) return null;
    final t = TipoDeHallazgo.values.where((x) => x.name == r[0]).firstOrNull;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return t == null ? null : Hallazgo(t, n(1), b: n(2), n: n(3), org: '${r[4]}', donde: '${r[5]}', cuando: n(6));
  }
}

class LaHistoria {
  final Vitrina vitrina;
  final LosEternos eternos;
  final Linajes linajes;
  final List<Hallazgo> hallazgos;

  /// Las decisiones ya tomadas (una vez por carrera) y el mes de la última.
  final Set<String> hechas;
  int ultima;

  /// Los reportajes publicados, el más reciente primero (lib/reportajes.dart).
  final List<Reportaje> reportajes;

  LaHistoria({Vitrina? vitrina, LosEternos? eternos, Linajes? linajes, List<Hallazgo>? hallazgos, Set<String>? hechas, this.ultima = 0, List<Reportaje>? reportajes})
      : vitrina = vitrina ?? Vitrina(),
        eternos = eternos ?? LosEternos(),
        linajes = linajes ?? Linajes(),
        hallazgos = hallazgos ?? [],
        hechas = hechas ?? {},
        reportajes = reportajes ?? [];

  Map<String, dynamic> toJson() => {
        'v': vitrina.toJson(),
        'e': eternos.toJson(),
        'l': linajes.toJson(),
        'h': [for (final h in hallazgos) h.toRow()],
        'x': [...hechas],
        'u': ultima,
        if (reportajes.isNotEmpty) 'rp': [for (final r in reportajes) r.toRow()],
      };

  static LaHistoria fromJson(Object? raw) {
    if (raw is! Map) return LaHistoria();
    return LaHistoria(
      vitrina: Vitrina.fromJson(raw['v']),
      eternos: LosEternos.fromJson(raw['e']),
      linajes: Linajes.fromJson(raw['l']),
      hallazgos: [for (final x in (raw['h'] as List? ?? const [])) ?Hallazgo.fromRow(x)],
      hechas: {for (final x in (raw['x'] as List? ?? const [])) '$x'},
      ultima: (raw['u'] as num?)?.toInt() ?? 0,
      reportajes: [for (final x in (raw['rp'] as List? ?? const [])) ?Reportaje.fromRow(x)],
    );
  }
}

League? _liga(String? acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull;
League? _ligaLlamada(String nombre) => availableLeagues.where((l) => l.name == nombre || l.acronym == nombre).firstOrNull;

/// Las siglas de una promotora como se enseñan; el muro de todos es el del MMA.
String siglasDelMuro(String org) => org == kMuroDelMma ? 'MMA' : _liga(org)?.siglas ?? _siglasDeDeporte(org) ?? org;

/// Las de un cinturón de otro deporte: las iniciales de su nombre.
String? _siglasDeDeporte(String org) => orgDeDeporte(org)?.nombre.split(' ').where((x) => x.length > 2 || x == x.toUpperCase()).map((x) => x[0].toUpperCase()).join();

extension HistoriaDeLaPartida on Manager {
  Modo get modoDeHistoria => opciones.realismo.modoDe(Sistema.generaciones);
  Vitrina get vitrina => laHistoria.vitrina;
  LosEternos get eternos => laHistoria.eternos;
  Linajes get linajes => laHistoria.linajes;

  String siglasDeOrg(String org) => orgDeDeporte(org)?.nombre ?? siglasDelMuro(org);

  // ── LA VITRINA ────────────────────────────────────────────────────────────

  /// Mete en la vitrina lo que falte. Sale del registro de los cinturones, de
  /// las peleas y de los premios: se puede llamar cuando se quiera.
  void ponerAlDiaLaVitrina() {
    _losCinturonesDe(currentFighter);
    if (entrenando) {
      for (final n in companeros) {
        final Fighter? f = delMundo(n);
        if (f != null) _losCinturonesDe(f);
      }
    }
    _losPremios();
    if (!entrenando) _losRecuerdos(currentFighter);
    _dondeEstaCadaCosa();
  }

  void _losCinturonesDe(Fighter f) {
    final int id = idDe(f);
    for (final e in historiaTitulos.entries) {
      if (!e.value.any((r) => r.nombre == f.name)) continue;
      final int corte = e.key.indexOf('_');
      final String org = e.key.substring(0, corte), peso = e.key.substring(corte + 1);
      final League? l = _liga(org);
      for (int i = 0; i < e.value.length; i++) {
        final Reinado r = e.value[i];
        if (r.nombre != f.name) continue;
        final int desde = cuandoEs(r.desdeAno, r.desdeMes);
        final bool puesto = r.vigente && leagueChampions[e.key]?.fighterName == f.name;
        final int hasta = r.vigente ? (puesto ? 0 : mesDeHoy) : cuandoEs(r.hastaAno, r.hastaMes);
        final int defensas = puesto ? leagueChampions[e.key]!.defenses : r.defensas;
        final (Noche? como, List<Noche> noches) = _nochesDe(f, l, peso, desde, puesto ? 1 << 30 : hasta);
        final Reinado? luego = i + 1 < e.value.length ? e.value[i + 1] : null;
        final bool perdio = !puesto && luego != null && cuandoEs(luego.desdeAno, luego.desdeMes) == hasta && _perdioCon(f, luego.nombre, hasta);
        vitrina.reinado(
          de: id, org: org, peso: peso, nombre: 'Cinturón de ${l?.siglas ?? org}', ambito: ambitoDeLaLiga(l?.prestige ?? 0),
          desde: desde, hasta: hasta, defensas: defensas, como: como, noches: noches,
          fin: puesto
              ? FinDelReinado.sigue
              : perdio
                  ? FinDelReinado.perdido
                  : id == tuId && isRetired && !entrenando && hasta >= mesDeHoy - 1
                      ? FinDelReinado.alRetirarte
                      : FinDelReinado.vacante,
          aQuien: perdio ? luego.nombre : '',
        );
      }
    }
  }

  bool _perdioCon(Fighter f, String rival, int cuando) =>
      f.history.any((h) => h.result == 'L' && h.opponentName == rival && h.ano > 0 && (cuandoEs(h.ano, h.mes) - cuando).abs() <= 1);

  /// La noche en que lo ganó y las que lo defendió. Las peleas no dicen el peso:
  /// lo dice el archivo, si lo recuerda.
  (Noche?, List<Noche>) _nochesDe(Fighter f, League? l, String peso, int desde, int hasta) {
    Noche? como;
    final List<Noche> d = [];
    if (l == null) return (null, d);
    final int id = idDe(f);
    for (final h in f.history) {
      if (!h.porTitulo || h.result != 'W' || h.ano == 0 || _ligaLlamada(h.leagueName)?.acronym != l.acronym) continue;
      final int c = cuandoEs(h.ano, h.mes);
      if (c < desde || c > hasta) continue;
      final int rival = idPorNombre(h.opponentName);
      final Hecho? x = archivo.de(id).where((x) => x.tipo == TipoDeHecho.pelea && x.cuando == c && x.quien.contains(rival)).firstOrNull;
      if (x != null && x.peso.isNotEmpty && x.peso != peso) continue;
      final Noche n = Noche(cuando: c, rival: h.opponentName, id: rival, metodo: h.method, asalto: h.round, evento: h.evento, lugar: h.lugar);
      // La primera del reinado es la que se lo dio; las demás, defensas.
      if (c == desde) {
        como = n;
      } else {
        d.add(n);
      }
    }
    return (como, d);
  }

  /// De quién es un premio de ese año: tuyo mientras peleabas, y luego de quien
  /// entrenas.
  int _deQuien(int ano) {
    if (!entrenando) return tuId;
    final int hasta = hitos.where((h) => h.tipo == TipoHito.retirada || h.titulo == 'Te haces entrenador').firstOrNull?.ano ?? 0;
    return ano > hasta ? idDe(currentFighter) : tuId;
  }

  /// Cinturones y medallas de los otros deportes, cada uno con el suyo.
  void _losDeOtrosDeportes() {
    for (final e in losDeportes.fichas.entries) {
      for (final f in e.value.values) {
        for (final t in f.titulos) {
          final o = orgDeDeporte(t.org);
          if (o == null) continue;
          final x = disciplina(f.deporte);
          final Ambito a = switch (o.nivel) {
            NivelDeOrg.mundial => o.criterio == Acceso.taquilla ? Ambito.especial : Ambito.mundial,
            NivelDeOrg.internacional => Ambito.internacional,
            NivelDeOrg.nacional => Ambito.nacional,
            _ => Ambito.regional,
          };
          if (t.torneo) {
            vitrina.meter(Pieza(id: 'd|${f.deporte.name}|${t.org}|${t.desde}|${t.puesto}|${e.key}', tipo: TipoDePieza.medalla, ambito: t.juegos ? Ambito.mundial : a, disciplina: f.deporte.name,
                nombre: t.juegos ? kLosJuegos : o.nombre, detalle: const ['', 'oro', 'plata', 'bronce'][t.puesto.clamp(1, 3)], de: e.key, cuando: t.desde));
            continue;
          }
          final suyos = [for (final c in f.combates) if (c.org == t.org && c.cat == t.cat && c.titulo && c.salio == Salio.gana && c.cuando >= t.desde && (t.hasta == 0 || c.cuando <= t.hasta)) c];
          Noche n(CombateDeporte c) => Noche(cuando: c.cuando, rival: c.rival, id: c.rivalId, metodo: c.como, asalto: c.asalto, evento: o.nombre, lugar: c.donde);
          final perdio = f.combates.where((c) => c.org == t.org && c.cat == t.cat && c.titulo && c.salio == Salio.pierde && c.cuando == t.hasta).firstOrNull;
          vitrina.reinado(de: e.key, org: t.org, peso: x.nombreDeCategoria(t.cat), nombre: 'Cinturón de ${o.nombre}', ambito: a, disciplina: f.deporte.name, desde: t.desde, hasta: t.hasta,
              defensas: t.defensas, como: suyos.isEmpty ? null : n(suyos.first), noches: [for (final c in suyos.skip(1)) n(c)],
              fin: t.hasta == 0 ? FinDelReinado.sigue : perdio != null ? FinDelReinado.perdido : FinDelReinado.vacante, aQuien: perdio?.rival ?? '');
        }
      }
    }
  }

  void _losPremios() {
    final Map<String, int> vez = {};
    // Los del palmarés entran por los dos lados: se cuentan por año.
    for (final p in [...palmares]..sort((a, b) => a.ano.compareTo(b.ano))) {
      final String k = '${p.ano}|${p.titulo}';
      final int n = vez[k] = (vez[k] ?? 0) + 1;
      final String id = 'p|$k|$n';
      if (vitrina.pieza(id) != null) continue;
      final (TipoDePieza t, Ambito a, String d) = queEsElPremio(p.titulo);
      vitrina.meter(Pieza(id: id, tipo: t, ambito: a, disciplina: d, nombre: p.titulo,
          de: p.titulo == 'Entrenador del año' ? tuId : _deQuien(p.ano), cuando: p.ano * 12));
    }
    for (final s in medallasDeGrappling) {
      final x = s.split('|');
      if (x.length < 3) continue;
      final int ano = int.tryParse(x[2]) ?? 0;
      vitrina.meter(Pieza(id: 'g|$s', tipo: TipoDePieza.medalla,
          ambito: x[1].contains('Mundial') ? Ambito.mundial : x[1].contains('Nacional') || x[1].contains('nacional') ? Ambito.nacional : Ambito.regional,
          disciplina: 'grappling', nombre: x[1], detalle: x[0], de: _deQuien(ano), cuando: ano * 12));
    }
    _losDeOtrosDeportes();
    for (final h in hitos) {
      if (h.tipo != TipoHito.record) continue;
      final String que = h.detalle.split(':').first;
      final int de = _deQuien(h.ano);
      vitrina.meter(Pieza(id: 'r|${h.titulo}|$que|$de', tipo: TipoDePieza.placa, nombre: h.titulo, detalle: h.detalle, de: de, cuando: cuandoEs(h.ano, h.mes)));
    }
    for (final h in universo.honores) {
      if (h.finalista || h.rechazado) continue;
      vitrina.meter(Pieza(id: 'h|${h.clave}|${h.cuando}', tipo: TipoDePieza.placa, nombre: h.titulo, detalle: h.motivo, de: tuId, cuando: h.cuando));
    }
    for (final e in eternos.dentro) {
      if (e.quien != tuId) continue;
      vitrina.meter(Pieza(id: 'e|${e.org}|${e.quien}', tipo: TipoDePieza.placa, org: e.org == kMuroDelMma ? '' : e.org,
          nombre: 'Los Eternos', detalle: '${e.porcentaje}', de: tuId, cuando: cuandoEs(e.ano, kMesDeLaNoche)));
    }
  }

  void _losRecuerdos(Fighter f) {
    final int id = idDe(f);
    Noche n(FightRecord h) => Noche(cuando: h.ano > 0 ? cuandoEs(h.ano, h.mes) : 0, rival: h.opponentName, id: idPorNombre(h.opponentName),
        metodo: h.method, asalto: h.round, evento: h.evento, lugar: h.lugar);
    void uno(String clave, String nombre, FightRecord h) {
      final Noche x = n(h);
      vitrina.meter(Pieza(id: 'm|$clave|$id', tipo: TipoDePieza.recuerdo, nombre: nombre, de: id, cuando: x.cuando, veces: [x],
          org: _ligaLlamada(h.leagueName)?.acronym ?? ''));
    }

    final viejas = [for (final h in f.history.reversed) if (h.result != 'NC') h];
    if (viejas.isEmpty) return;
    uno('debut', 'Los guantes del debut', viejas.first);
    final FightRecord? final1 = viejas.where((h) => h.result == 'W' && isFinishMethod(h.method)).firstOrNull;
    if (final1 != null) uno('final', 'La primera que no llegó a los jueces', final1);
    for (final h in viejas.where((h) => h.nota >= 9.5).take(3)) {
      uno('noche${h.ano}.${h.mes}', 'Los guantes de una noche redonda', h);
    }
    if (isRetired) uno('adios', 'Los guantes de la última', viejas.last);
    // Los bonos: una placa de cada, con las noches.
    for (final h in viejas) {
      if (h.bono.isEmpty) continue;
      final Pieza p = vitrina.meter(Pieza(id: 'b|${h.bono}|$id', tipo: TipoDePieza.premio, nombre: h.bono, de: id, cuando: n(h).cuando));
      if (!p.veces.any((v) => v.cuando == n(h).cuando && v.rival == h.opponentName)) p.veces.add(n(h));
    }
    // Dos cinturones a la vez.
    final suyos = [for (final p in vitrina.de(id)) if (p.tipo == TipoDePieza.cinturon && p.disciplina == 'mma') p];
    for (int i = 0; i < suyos.length; i++) {
      for (int j = i + 1; j < suyos.length; j++) {
        if (suyos[i].org != suyos[j].org) continue;
        for (final a in suyos[i].reinados) {
          for (final b in suyos[j].reinados) {
            final int cuando = max(a.desde, b.desde);
            if ((a.vigente || a.hasta > cuando) && (b.vigente || b.hasta > cuando)) {
              vitrina.meter(Pieza(id: 'x|doble|${suyos[i].org}|$id', tipo: TipoDePieza.placa, org: suyos[i].org, nombre: 'Doble campeón',
                  detalle: '${suyos[i].peso}|${suyos[j].peso}', de: id, cuando: cuando));
            }
          }
        }
      }
    }
  }

  /// Lo vendido en un apuro (lib/economia_de_la_partida.dart) no está en la
  /// pared, y lo prestado vuelve cuando toca.
  void _dondeEstaCadaCosa() {
    for (final p in vitrina.todas) {
      final bool vendido = bolsillo.vendido.isNotEmpty && p.tipo == TipoDePieza.cinturon && p.de == tuId && p.org == bolsillo.vendido;
      if (vendido && p.donde == DondeEsta.enCasa) p.donde = DondeEsta.vendida;
      if (!vendido && p.donde == DondeEsta.vendida) p.donde = DondeEsta.enCasa;
    }
  }

  /// Una pieza tuya que se pueda enseñar: en casa y que no lleves puesta.
  Pieza? unaPiezaTuya(bool Function(Pieza) va) => vitrina.enOrden(mesDeHoy, de: tuId).where((p) => p.enCasa && va(p)).firstOrNull;

  void _losPrestamos() {
    for (final p in vitrina.todas) {
      if (p.hasta == 0 || mesDeHoy < p.hasta || p.donde != DondeEsta.enElMuseo) continue;
      final String org = p.conQuien;
      p
        ..hasta = 0
        ..conQuien = '';
      if (org != kMuroDelMma && _liga(org) != null && !ligaActiva(_liga(org)!)) {
        p.donde = DondeEsta.perdida;
        alBuzon(siglasDeOrg(org), 'La promotora cerró con tu cinturón en una caja. Nadie sabe en qué nave está.', tipo: 'aviso');
        continue;
      }
      p.donde = DondeEsta.enCasa;
      alBuzon(siglasDeOrg(org), 'Tu cinturón vuelve a casa. En el libro de visitas hay tres páginas para ti.', tipo: 'aviso');
    }
  }

  // ── CÓMO SE TE MIDE ───────────────────────────────────────────────────────

  /// Todos los reinados que recuerda el archivo.
  List<ReinadoDelMundo> get reinadosDelMundo {
    final (int sig, List<ReinadoDelMundo> l)? c = _reinados[this];
    if (c != null && c.$1 == archivo.siguiente) return c.$2;
    final l = reinadosDelArchivo(archivo.hechos);
    // Los que siguen puestos llevan sus defensas de hoy.
    for (final r in l) {
      if (r.hasta == 0) r.defensas = leagueChampions['${r.org}_${r.peso}']?.defenses ?? r.defensas;
    }
    _reinados[this] = (archivo.siguiente, l);
    return l;
  }

  Set<int> get _campeonesDeAlgo => {for (final r in reinadosDelMundo) if ((_liga(r.org)?.prestige ?? 0) >= 40) r.quien};

  /// A quién ganó que fuera, o acabara siendo, campeón.
  List<String> campeonesALosQueGano(Fighter f) {
    final Set<int> c = _campeonesDeAlgo;
    return {for (final h in f.history) if (h.result == 'W' && c.contains(idPorNombre(h.opponentName))) h.opponentName}.toList();
  }

  HistorialEnCasa historialCon(League l) {
    final f = currentFighter;
    final int id = idDe(f);
    int titulos = 0, defensas = 0;
    for (final p in vitrina.de(id)) {
      if (p.tipo != TipoDePieza.cinturon || p.org != l.acronym) continue;
      titulos += p.reinados.length;
      defensas += p.defensas;
    }
    return historialEnCasa(l.acronym, f.history.where((h) => _ligaLlamada(h.leagueName)?.acronym == l.acronym),
        titulos: titulos, defensas: defensas, saldo: (promotorasDelMundo.contigo[l.acronym]?.saldo ?? 0).round());
  }

  /// Lo que pesa haber sido alguien en esa casa cuando vuelves: victorias que se
  /// te dan por hechas al elegir tus rivales.
  int creditoDeHistoria(League l) {
    if (!currentFighter.history.any((h) => _ligaLlamada(h.leagueName)?.acronym == l.acronym)) return 0;
    final h = historialCon(l);
    return (eternos.esta(tuId, l.acronym) ? 5 : h.deLosGrandes ? 4 : h.titulos > 0 ? 3 : 0);
  }

  /// Lo que sube tu bolsa donde ya fuiste campeón, sobre la de cualquiera.
  double bolsaPorHistoria(League l) => switch (creditoDeHistoria(l)) { >= 4 => 1.2, 3 => 1.1, _ => 1 };

  List<HistorialEnCasa> get tusCasas {
    ponerAlDiaLaVitrina();
    final Set<String> orgs = {for (final h in currentFighter.history) ?_ligaLlamada(h.leagueName)?.acronym};
    return [for (final o in orgs) historialCon(_liga(o)!)]..sort((a, b) => b.valor.compareTo(a.valor));
  }

  /// Las siete medidas de quien pelea, cada una con su porqué.
  List<Medida> get tusMedidas {
    ponerAlDiaLaVitrina();
    final f = currentFighter;
    final int id = idDe(f);
    final sobre = campeonesALosQueGano(f);
    final g = loGanado(vitrina.de(id), f.history, sobreCampeones: sobre.length);
    final int prestigio = currentLeague?.prestige ?? 0;
    final List<Medida> l = [];

    final int nivel = isRetired && !entrenando ? 0 : ((f.mediaGeneral - 48) * 2.1 - fatigue * 0.1).round().clamp(0, 99);
    l.add(Medida(Dimension.nivel, nivel, [
      if (isRetired && !entrenando) 'Ya no peleas' else 'Cómo estás de forma',
      if (f.winStreak >= 3) 'Vienes ganando' else if (f.history.isNotEmpty && f.history.first.result == 'L') 'Vienes de perder',
      if (!isRetired && f.age >= f.edadDelDeclive()) 'Los años',
    ]));
    l.add(Medida(Dimension.legado, enEscala(g.puntos), [
      if (g.mundiales > 0) 'Has sido campeón de una grande',
      if (g.defensasMundiales + g.defensasOtras > 0) 'Lo defendiste',
      if (sobre.isNotEmpty) 'Ganaste a campeones',
      if (g.records > 0) 'Un récord lleva tu nombre',
      if (g.mundiales + g.otros == 0) 'Aún sin cinturón',
    ]));
    l.add(Medida(Dimension.estrella, (12 * log(1 + f.socialMediaFollowers / 1500) + tiron * 0.18).round().clamp(0, 99), [
      'Los que te siguen',
      if (tiron >= 60) 'Lo que dejas en cada pelea',
      if (f.charisma >= 75) 'Cómo hablas',
    ]));
    final int fiel = opciones.realismo.activo(Sistema.aficionados) ? tuAficion.fidelidad.round() : 45;
    l.add(Medida(Dimension.aficion, fiel, [if (fiel >= 60) 'Te siguen ganes o pierdas' else if (fiel < 35) 'Se van a la primera derrota' else 'Unos se quedan y otros no']));
    // Entrenando, lo que se mide es a quien entrenas: cómo te ven a ti no cuenta.
    final ven = conVida && !entrenando ? comoTeVen : const <Vista>[];
    final suyos = [for (final v in ven) if (const {Mirada.profesional, Mirada.entrenadores, Mirada.gimnasio}.contains(v.mirada)) v.valor];
    final int respeto = suyos.isEmpty ? 50 : suyos.reduce((a, b) => a + b) ~/ suyos.length;
    l.add(Medida(Dimension.prestigio, (respeto + min(18, sobre.length * 4) + min(14, linajes.alumnosDe(id).length * 5)).clamp(0, 99).toInt(), [
      if (respeto >= 60) 'Lo que cuentan los del oficio',
      if (sobre.isNotEmpty) 'A quién has ganado',
      if (linajes.alumnosDe(id).isNotEmpty) 'Los que han aprendido de ti',
      if (respeto < 40) 'Dicen que cuesta trabajar contigo',
      if (respeto >= 40 && respeto < 60 && sobre.isEmpty) 'Aún se lo están pensando',
    ]));
    if (currentLeague != null) {
      final h = historialCon(currentLeague!);
      l.add(Medida(Dimension.casa, h.valor, [
        if (h.titulos > 0) 'Fuiste campeón aquí',
        if (h.defensas > 0) 'Defendiste su cinturón',
        if (h.peleas >= 8) 'Las noches que llevas aquí' else 'Aún llevas pocas noches aquí',
      ]));
    }
    final enSuPeso = [for (final p in vitrina.de(id)) if (p.tipo == TipoDePieza.cinturon && p.peso == f.weightClass) p];
    final double dePeso = enSuPeso.fold(0.0, (a, p) => a + p.reinados.length * (p.ambito == Ambito.mundial ? 26 : 9) + p.defensas * (p.ambito == Ambito.mundial ? 12 : 4)) +
        sobre.length * 6 + (f.rank <= 15 && prestigio >= 40 ? (16 - f.rank) * prestigio / 100 : 0);
    l.add(Medida(Dimension.division, enEscala(dePeso, medio: 48), [
      if (enSuPeso.isNotEmpty) 'Los cinturones de tu peso',
      if (f.rank <= 15 && currentLeague != null) 'Tu puesto en el ranking',
      if (sobre.isNotEmpty) 'A quién has ganado',
      if (enSuPeso.isEmpty && sobre.isEmpty && (f.rank > 15 || currentLeague == null)) 'Tu peso aún no te conoce',
    ]));
    return l;
  }

  /// Dos carreras juntas. Sin ganador: con lo que hay que saber antes de opinar.
  Comparacion comparar(int a, int b) {
    final ra = [for (final r in reinadosDelMundo) if (r.quien == a) r], rb = [for (final r in reinadosDelMundo) if (r.quien == b) r];
    String anos(List<ReinadoDelMundo> l) => l.isEmpty ? '-' : '${l.first.desde ~/ 12}-${(l.last.hasta == 0 ? mesDeHoy : l.last.hasta) ~/ 12}';
    int meses(List<ReinadoDelMundo> l) => l.fold(0, (s, r) => s + r.meses(mesDeHoy));
    int df(List<ReinadoDelMundo> l) => l.fold(0, (s, r) => s + r.defensas);
    String rec(int id) {
      final Fighter? f = id == tuId && !entrenando ? currentFighter : persona(id);
      return f != null ? '${f.wins}-${f.losses}-${f.draws}' : archivo.fichas[id]?.record ?? '-';
    }

    /// Cuántos campeones tuvo ese cinturón en los diez años de alrededor: si
    /// cambiaba mucho de manos, defenderlo era otra cosa.
    int competencia(List<ReinadoDelMundo> l) => l.isEmpty
        ? 0
        : reinadosDelMundo.where((r) => r.org == l.first.org && r.peso == l.first.peso && (r.desde - l.first.desde).abs() <= 60).map((r) => r.quien).toSet().length;
    final int ca = competencia(ra), cb = competencia(rb);
    final sep = ra.isEmpty || rb.isEmpty ? 0 : (ra.first.desde - rb.first.desde).abs() ~/ 12;
    return Comparacion([
      ('Récord', rec(a), rec(b)),
      ('Cinturones', '${ra.length}', '${rb.length}'),
      ('Defensas', '${df(ra)}', '${df(rb)}'),
      ('Meses de campeón', '${meses(ra)}', '${meses(rb)}'),
      ('Su época', anos(ra), anos(rb)),
      ('Muros en los que está', '${eternos.de(a).length}', '${eternos.de(b).length}'),
    ], [
      if (sep >= 5) 'Les separan $sep años: no pelearon contra la misma gente.',
      if (ra.isNotEmpty && rb.isNotEmpty && ra.first.org != rb.first.org) 'No era la misma promotora, ni las mismas reglas.',
      if ((ca - cb).abs() >= 3) 'El cinturón de ${nombreDeId(ca > cb ? a : b)} cambiaba mucho más de manos.',
      if (archivo.entre(a, b).any((h) => h.tipo == TipoDeHecho.titulo || h.tipo == TipoDeHecho.pelea)) 'Se vieron las caras.' else 'Nunca pelearon entre ellos.',
    ]);
  }

  // ── LOS ETERNOS ───────────────────────────────────────────────────────────

  LosEternos get losEternos {
    if (eternos.vacio) _levantarLosMuros();
    return eternos;
  }

  void _levantarLosMuros() {
    if (eternos.semilla == 0) eternos.semilla = 1 + Random(archivo.siguiente * 7919 + mesDeHoy).nextInt(1 << 30);
    eternos.muros.putIfAbsent(kMuroDelMma, () => Muro(kMuroDelMma, pesos: pesosDe(''), espera: 3, plazas: 2));
    for (final l in availableLeagues) {
      if (l.prestige < kPrestigioConMuro || l.acronym == 'IMAF' || l.acronym == 'DWC' || !ligaActiva(l) || eternos.muros.containsKey(l.acronym)) continue;
      final Random r = Random(eternos.semilla ^ l.acronym.codeUnits.fold(7, (a, x) => a * 31 + x));
      eternos.muros[l.acronym] = Muro(l.acronym,
          pesos: pesosDe(promotorasDelMundo.casas[l.acronym]?.estrategia.name ?? 'campeones'), espera: 1 + r.nextInt(3), plazas: l.prestige >= 90 ? 3 : 2);
    }
  }

  /// Lo que deja alguien, visto desde un muro. Del mundo se sabe lo que está
  /// escrito: sus cinturones, su récord y la gente que movía.
  Meritos meritosDe(Fighter f, String org, {Set<int>? campeonesDeAlgo}) {
    final int id = idDe(f);
    final bool tu = id == tuId;
    double ti = 0, de = 0;
    for (final r in reinadosDelMundo) {
      if (r.quien != id || (org != kMuroDelMma && r.org != org)) continue;
      final double w = org == kMuroDelMma ? pow((_liga(r.org)?.prestige ?? 0) / 100, 1.6).toDouble() : 1;
      ti += w;
      de += r.defensas * w;
    }
    final aqui = [for (final h in f.history) if (org == kMuroDelMma || _ligaLlamada(h.leagueName)?.acronym == org) h];
    final Set<int> campeones = campeonesDeAlgo ?? _campeonesDeAlgo;
    final int buenos = {for (final h in aqui) if (h.result == 'W' && campeones.contains(idPorNombre(h.opponentName))) h.opponentName}.length;
    final int pub = (13 * log(1 + seguidoresDe(f) / 4000)).round();
    return Meritos({
      Criterio.titulos: enEscala(ti * 34, medio: 34),
      Criterio.defensas: enEscala(de * 15, medio: 36),
      Criterio.rivales: enEscala(buenos * 18, medio: 34),
      Criterio.longevidad: enEscala(f.wins * 1.5 + max(0, f.age - 31) * 3.0, medio: 32),
      Criterio.publico: (pub + (tu && opciones.realismo.activo(Sistema.aficionados) ? (tuAficion.fidelidad - 45) * 0.4 : 0)).round().clamp(0, 99).toInt(),
      Criterio.finales: f.wins == 0 ? 0 : ((f.kos + f.subs) * 100 / f.wins * min(1, f.wins / 14)).round().clamp(0, 99),
      Criterio.ensenar: loQueEnseno(id),
      if (org != kMuroDelMma)
        Criterio.casa: (enEscala(aqui.length * 4.5 + ti * 16, medio: 40) + (tu ? (promotorasDelMundo.contigo[org]?.saldo ?? 0) ~/ 4 : 0)).clamp(0, 99),
    });
  }

  /// De 0 a 100, lo que dejó en otros: los cinturones de los que salieron de él.
  int loQueEnseno(int id) => enEscala(linajes.haciaAbajo(id).fold(0.0, (a, x) => a + (4 + x.$1.titulos.length * 13) / x.$2), medio: 40);

  /// Quien lo deja, a la lista de los muros que le conocen.
  void seVanAlMuro(Iterable<Fighter> gente) {
    if (modoDeHistoria == Modo.apagado) return;
    losEternos;
    final Set<int> campeones = _campeonesDeAlgo;
    for (final f in gente) {
      final int id = idDe(f);
      final Set<String> orgs = {
        kMuroDelMma,
        ?ligaDeEtiqueta(f.leagueTag),
        for (final r in reinadosDelMundo) if (r.quien == id) r.org,
        if (id == tuId) for (final h in f.history) ?_ligaLlamada(h.leagueName)?.acronym,
      };
      for (final o in orgs) {
        final Muro? m = eternos.muros[o];
        if (m == null || m.cerrado > 0) continue;
        final Meritos x = meritosDe(f, o, campeonesDeAlgo: campeones);
        if (notaPara(m, x) >= 30 || (id == tuId && notaPara(m, x) >= 20)) eternos.proponer(Candidato(id, o, fin: year, meritos: x));
      }
    }
  }

  /// Los que han hecho campeones a otros también cuentan. Una vez al año.
  void _losQueEnsenan() {
    final Muro? m = eternos.muros[kMuroDelMma];
    if (m == null) return;
    for (final id in {for (final l in linajes.lazos) if (l.titulos.isNotEmpty) l.maestro}) {
      final int n = loQueEnseno(id);
      for (final c in eternos.candidatos.where((c) => c.quien == id)) {
        c.meritos = c.meritos.con(Criterio.ensenar, n);
      }
      if (n >= 62 && !eternos.esta(id, kMuroDelMma) && eternos.candidato(id, kMuroDelMma) == null && id != idDe(currentFighter)) {
        // Con media carrera en la esquina ya se le espera: no hay que retirarse.
        eternos.proponer(Candidato(id, kMuroDelMma, fin: year - m.espera, meritos: Meritos({Criterio.ensenar: n, Criterio.longevidad: 50, Criterio.rivales: 40})));
      }
    }
  }

  bool eresCandidato(String org) => eternos.candidato(tuId, org) != null;

  /// Alguien con quien compartiste algo: lo tuyo está en el archivo.
  bool esDeLosTuyos(int id) => id != tuId && id > 0 && archivo.entre(tuId, id).isNotEmpty;

  void _calendarioDeLosEternos() {
    final int mes = mesDeHoy % 12 + 1, ano = mesDeHoy ~/ 12;
    losEternos;
    for (final m in eternos.muros.values) {
      final League? l = _liga(m.org);
      if (l != null && m.cerrado == 0 && !ligaActiva(l)) {
        m.cerrado = ano;
        final int n = eternos.deMuro(m.org).length;
        if (n > 0) noticia('El muro de los Eternos de ${l.siglas} se queda en un almacén, con $n nombres. La promotora cerró.');
      } else if (l != null && m.cerrado > 0 && ligaActiva(l)) {
        m.cerrado = 0;
      }
    }
    if (mes == 1) {
      _levantarLosMuros();
      _losQueEnsenan();
    }
    if (!opciones.realismo.activo(Sistema.eternos)) return;
    if (mes == kMesDeLaLista) {
      final tuyas = [for (final m in eternos.muros.values) if (eternos.candidato(tuId, m.org) case final Candidato c when m.cerrado == 0 && ano - c.fin >= m.espera && c.votos.isEmpty) m];
      for (final m in tuyas) {
        alBuzon('Los Eternos', 'Tu nombre está en la lista de los Eternos de ${siglasDeOrg(m.org)}. Se vota en junio.', tipo: 'premio');
      }
    }
    if (mes == kMesDelVoto) _seVota(ano);
    if (mes == kMesDeLaNoche) _laNocheDelMuro(ano);
  }

  void _seVota(int ano) {
    for (final m in eternos.muros.values.toList()) {
      final Candidato? tuya = eternos.candidato(tuId, m.org);
      final int antes = tuya?.votos.length ?? 0;
      final l = eternos.votacion(m, ano);
      if (l.any((e) => e.quien == tuId)) {
        alBuzon('Los Eternos', 'Te han votado. Tu nombre va al muro de ${siglasDeOrg(m.org)} con ${l.firstWhere((e) => e.quien == tuId).porcentaje} de cada 100 votos.', tipo: 'premio');
      } else if (tuya != null && tuya.votos.length > antes) {
        final int v = tuya.ultimoVoto;
        alBuzon('Los Eternos', v >= kCorteDeEntrada
            ? 'Te votaron $v de cada 100 en el muro de ${siglasDeOrg(m.org)}. Bastaba, pero no había sitio para todos.'
            : 'Te votaron $v de cada 100 en el muro de ${siglasDeOrg(m.org)}. Hacen falta $kCorteDeEntrada.', tipo: 'premio');
      }
      for (final e in l.where((e) => e.quien != tuId && (m.org == kMuroDelMma || esDeLosTuyos(e.quien))).take(2)) {
        noticia(e.intentos >= 5
            ? '${nombreDeId(e.quien)} entra en los Eternos de ${siglasDeOrg(m.org)} al intento ${e.intentos}.'
            : '${nombreDeId(e.quien)} entra en los Eternos de ${siglasDeOrg(m.org)}.');
      }
    }
  }

  void _laNocheDelMuro(int ano) {
    for (final e in eternos.elegidos) {
      if (e.presenta.isNotEmpty) continue;
      if (e.quien == tuId) {
        e.presenta = 'Un vídeo';
        continue;
      }
      // Le presenta su maestro, o a quien le quitó algo; si no se sabe, nadie.
      final int maestro = linajes.maestrosDe(e.quien).firstOrNull?.maestro ?? 0;
      final int rival = reinadosDelMundo.where((r) => r.quien == e.quien && r.a > 0).lastOrNull?.a ?? 0;
      final String delMaestro = maestro > 0 ? nombreDeId(maestro) : '';
      e.presenta = delMaestro.isNotEmpty ? delMaestro : rival > 0 ? nombreDeId(rival) : '';
    }
    for (final e in eternos.laNoche()) {
      final bool tu = e.quien == tuId;
      recordar(TipoDeHecho.honor, quien: [e.quien], org: e.org == kMuroDelMma ? '' : e.org, importancia: tu ? 5 : 4,
          ano: ano, mes: kMesDeLaNoche, datos: {'que': 'eterno', 'muro': e.org, 'v': e.porcentaje});
      if (!tu) continue;
      bonusReputation += 6;
      currentFighter.gainFollowers(e.org == kMuroDelMma ? 60000 : 25000);
      if (e.org != kMuroDelMma) loTuyoCon(e.org).mover(12);
      gestoAnte(Mirada.historia, 8);
      hito('Entras en los Eternos de ${siglasDeOrg(e.org)}', detalle: e.presenta.isEmpty ? '' : 'Te presenta ${e.presenta}.');
      ponerAlDiaLaVitrina();
    }
  }

  // ── LAS ESCUELAS ──────────────────────────────────────────────────────────

  /// Alguien gana un cinturón: queda quién le enseñó.
  void laEscuelaDe(Fighter f, String org) {
    final int id = idDe(f);
    final String titulo = '$org|${f.weightClass}|${mesDeHoy ~/ 12}';
    if ((entrenando && (identical(f, currentFighter) || companeros.contains(f.name))) || (f.name == ahijado && !identical(f, currentFighter))) {
      linajes.unir(tuId, id, mesDeHoy, donde: playerGym?.name ?? currentGym?.name ?? '', titulo: titulo);
      return;
    }
    final GimnasioVivo? g = identical(f, currentFighter) ? tuCasa : gimnasiosDelMundo.donde(id);
    final Gym? tuyo = identical(f, currentFighter) ? currentGym : null;
    final Tecnico? t = g != null ? entrenadorDeLaCasa(g) : tecnicos.fichas[tecnicos.enGimnasio[tuyo?.clave] ?? ''];
    if (t == null) return;
    linajes.unir(idPorNombre(t.nombre), id, g?.gente[id] ?? mesDeHoy, donde: g?.nombre ?? tuyo?.name ?? '', titulo: titulo);
  }

  // ── LO QUE ALGUIEN DESCUBRE ───────────────────────────────────────────────

  /// Tirar del hilo del archivo: una historia que nadie había contado, o null.
  Hallazgo? buscarHallazgo(Random r) {
    final Set<String> ya = {for (final h in laHistoria.hallazgos) h.huella};
    final rs = [for (final x in reinadosDelMundo) if ((_liga(x.org)?.prestige ?? 0) >= 40) x];
    final List<Hallazgo> l = [];
    void pon(TipoDeHallazgo t, int a, {int b = 0, int n = 0, String org = '', String donde = ''}) {
      final h = Hallazgo(t, a, b: b, n: n, org: org, donde: donde, cuando: mesDeHoy);
      if (a > 0 && !ya.contains(h.huella) && seSabeQuien(h)) l.add(h);
    }

    // Dos del mismo gimnasio, campeones el mismo año.
    for (final g in gimnasiosDelMundo.casas.values) {
      for (int i = 0; i < g.campeones.length; i++) {
        for (int j = i + 1; j < g.campeones.length; j++) {
          final x = g.campeones[i], y = g.campeones[j];
          if (x.$1 != y.$1 && (x.$2 - y.$2).abs() <= 12) pon(TipoDeHallazgo.elMismoGimnasio, x.$1, b: y.$1, n: x.$2 ~/ 12, donde: g.nombre);
        }
      }
    }
    if (!entrenando) {
      for (final h in currentFighter.history) {
        if (h.result != 'W' || h.ano == 0) continue;
        final int id = idPorNombre(h.opponentName);
        final x = rs.where((x) => x.quien == id && x.desde > cuandoEs(h.ano, h.mes) + 6).firstOrNull;
        if (x != null) pon(TipoDeHallazgo.leGanasteAntes, id, b: tuId, n: h.ano, org: x.org);
      }
    }
    for (int i = 0; i < rs.length; i++) {
      final x = rs[i];
      final luego = rs.skip(i + 1).where((y) => y.org == x.org && y.peso == x.peso).take(2).toList();
      if (luego.length == 2 && luego[1].quien == x.quien && luego[1].a == luego[0].quien && x.quienSeLoQuita == luego[0].quien) {
        pon(TipoDeHallazgo.seLoDevolvio, x.quien, b: luego[0].quien, org: x.org);
      }
      final vuelve = rs.skip(i + 1).where((y) => y.quien == x.quien && y.org == x.org && y.peso == x.peso && x.hasta > 0 && y.desde - x.hasta >= 36).firstOrNull;
      if (vuelve != null) pon(TipoDeHallazgo.volvioAnosDespues, x.quien, n: (vuelve.desde - x.hasta) ~/ 12, org: x.org);
      final otro = rs.where((y) => y.quien == x.quien && y.org == x.org && y.peso != x.peso).firstOrNull;
      if (otro != null) pon(TipoDeHallazgo.dosPesos, x.quien, org: x.org);
    }
    for (final z in linajes.lazos) {
      final int suyos = rs.where((x) => x.quien == z.maestro).length, del = rs.where((x) => x.quien == z.alumno).length;
      if (suyos > 0 && del > suyos) pon(TipoDeHallazgo.superaAlMaestro, z.alumno, b: z.maestro, donde: z.donde);
      final antes = linajes.maestrosDe(z.maestro).where((y) => y.donde == z.donde && y.donde.isNotEmpty).firstOrNull;
      if (antes != null) pon(TipoDeHallazgo.aprendioAqui, z.maestro, b: z.alumno, donde: z.donde);
    }
    for (final h in archivo.hechos) {
      if (h.tipo != TipoDeHecho.organizacion || h.datos['que'] != 'quiebra') continue;
      final x = rs.where((x) => x.org == h.org && x.desde < h.cuando && (x.hasta == 0 || x.hasta >= h.cuando)).firstOrNull;
      if (x != null) pon(TipoDeHallazgo.ultimoCampeon, x.quien, n: h.ano, org: h.org);
    }
    if (l.isEmpty) return null;
    // Lo tuyo, delante.
    final mio = [for (final h in l) if (h.a == tuId || h.b == tuId) h];
    final de = mio.isNotEmpty && r.nextInt(3) > 0 ? mio : l;
    return de[r.nextInt(de.length)];
  }

  /// Si de los dos se sabe aún el nombre: sin él, la historia no se cuenta.
  bool seSabeQuien(Hallazgo h) => nombreDeId(h.a).isNotEmpty && (h.b == 0 || nombreDeId(h.b).isNotEmpty);

  String contarHallazgo(Hallazgo h) {
    final String a = nombreDeId(h.a), b = nombreDeId(h.b), org = siglasDeOrg(h.org);
    return switch (h.tipo) {
      TipoDeHallazgo.elMismoGimnasio => '$a y $b ganaron su cinturón con meses de diferencia. Se cambiaban en el mismo vestuario: ${h.donde}.',
      TipoDeHallazgo.leGanasteAntes => 'Antes de ser campeón de $org, $a perdió con $b. Fue en ${h.n}, y casi nadie lo vio.',
      TipoDeHallazgo.seLoDevolvio => '$b le quitó el cinturón de $org a $a. Y $a fue a buscarlo a la siguiente.',
      TipoDeHallazgo.superaAlMaestro => '$b fue campeón y luego se puso a enseñar. Su alumno $a ya tiene más cinturones que él.',
      TipoDeHallazgo.volvioAnosDespues => '$a perdió el cinturón de $org y tardó ${h.n} años en volver a tocarlo.',
      TipoDeHallazgo.dosPesos => '$a es de los pocos que han sido campeones de $org en dos pesos.',
      TipoDeHallazgo.aprendioAqui => '$a aprendió en ${h.donde}. Años después, en la misma sala, enseñó a $b.',
      TipoDeHallazgo.ultimoCampeon => '$a fue el último campeón de $org. Cuando cerró, en ${h.n}, nadie le pidió el cinturón.',
    };
  }

  // ── LAS ÉPOCAS ────────────────────────────────────────────────────────────

  Set<String> get _grandes => {for (final l in availableLeagues) if (l.prestige >= 55) l.acronym};

  /// Las de cada cinturón de las grandes, la más reciente primero.
  List<Era> get erasDelMundo {
    final Map<String, List<ReinadoDelMundo>> por = {};
    final g = _grandes;
    for (final r in reinadosDelMundo) {
      if (g.contains(r.org)) (por['${r.org}_${r.peso}'] ??= []).add(r);
    }
    return [for (final l in por.values) ...erasDe(l, mesDeHoy)]..sort((a, b) => b.desde.compareTo(a.desde));
  }

  /// De cinco en cinco años, desde que hay memoria.
  List<Epoca> get epocas {
    if (archivo.hechos.isEmpty) return const [];
    final int primero = archivo.hechos.first.ano, hoy = mesDeHoy ~/ 12;
    final List<Epoca> l = [];
    for (int a = primero; a <= hoy; a += 5) {
      l.add(epocaDe(reinadosDelMundo, archivo.hechos, a, min(a + 4, hoy), grandes: _grandes, hoy: mesDeHoy));
    }
    return l.reversed.toList();
  }

  String contarEra(Era e) {
    final String org = siglasDeOrg(e.org), peso = nombrePeso(e.peso).toLowerCase();
    return switch (e.tipo) {
      TipoDeEra.dominio => 'El $peso de $org fue de ${nombreDeId(e.quien.first)}.',
      TipoDeEra.dosNombres => 'El $peso de $org se lo repartieron ${nombreDeId(e.quien[0])} y ${nombreDeId(e.quien[1])}.',
      TipoDeEra.carrusel => 'El $peso de $org no tuvo dueño: ${e.campeones} campeones en tres años.',
    };
  }

  /// Lo grande de un año, en una línea cada cosa; '' si no es para la crónica.
  String cronicaDe(Hecho h) {
    final String quien = nombreDeId(h.quien.firstOrNull ?? 0), otro = h.quien.length > 1 ? nombreDeId(h.quien[1]) : '';
    final String org = siglasDeOrg(h.org);
    final int p = _liga(h.org)?.prestige ?? 0;
    return switch (h.tipo) {
      TipoDeHecho.titulo when quien.isEmpty || p < 55 => '',
      TipoDeHecho.titulo when otro.isNotEmpty => '$quien le quita el cinturón de $org a $otro.',
      TipoDeHecho.titulo => '$quien gana el cinturón de $org, que no tenía dueño.',
      TipoDeHecho.tituloVacante when quien.isNotEmpty && p >= 80 => '$quien deja libre el cinturón de $org.',
      TipoDeHecho.retirada when quien.isNotEmpty && (h.importancia >= 4 || h.quien.first == tuId) => '$quien cuelga los guantes.',
      TipoDeHecho.honor when quien.isNotEmpty && h.datos['que'] == 'honor' => h.datos['no'] == 1 ? '$quien rechaza un reconocimiento: ${h.datos['t']}.' : '$quien recibe un reconocimiento: ${h.datos['t']}.',
      TipoDeHecho.honor when quien.isNotEmpty => '$quien entra en los Eternos de ${siglasDeOrg('${h.datos['muro'] ?? h.org}')}.',
      TipoDeHecho.organizacion when h.datos['que'] == 'quiebra' => 'Cierra $org.',
      TipoDeHecho.organizacion when h.datos['que'] == 'fusion' => '$org y ${siglasDeOrg('${h.datos['otra'] ?? ''}')} se juntan.',
      _ => '',
    };
  }

  // ── CADA MES ──────────────────────────────────────────────────────────────

  void mesDeLaHistoria() {
    ponerAlDiaLaVitrina();
    _losPrestamos();
    mesDeLosReportajes();
    mesDeLosRecuerdos();
    mesDeLosHonores(Random(eternos.semilla ^ (mesDeHoy * 7919)));
    final Modo modo = modoDeHistoria;
    if (modo == Modo.apagado) return;
    _calendarioDeLosEternos();
    final Random r = Random(eternos.semilla ^ (mesDeHoy * 6151));
    if (r.nextInt(100) < 16) {
      final Hallazgo? h = buscarHallazgo(r);
      if (h != null) {
        laHistoria.hallazgos.insert(0, h);
        if (laHistoria.hallazgos.length > 60) laHistoria.hallazgos.removeLast();
        if (h.a == tuId || h.b == tuId) alBuzon('Hemeroteca', contarHallazgo(h), tipo: 'prensa');
      }
    }
    if (modo != Modo.completo) {
      if (eternos.elegidos.any((e) => e.quien == tuId && e.presenta.isEmpty)) presentarteSolo();
      return;
    }
    final RandomEvent? e = escenaDeHoy(r);
    if (e != null) traer(e);
  }
}

final Expando<(int, List<ReinadoDelMundo>)> _reinados = Expando();
