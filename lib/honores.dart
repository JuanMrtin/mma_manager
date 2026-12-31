// Lo que te dan además de los cinturones: los premios de cada deporte y de la
// prensa, los honores de tu país, los salones de la fama y los homenajes. No se
// ganan por un título: cuentan los años, lo que hiciste fuera, a quién representaste,
// cómo te portaste y lo que dejaste. A veces no llegan, y a veces llegan tarde.
//
//   · Los de cada año salen de lo que pasó ese año, contra lo que hicieron otros.
//   · Los de tu país van por escalones, con tiempo entre uno y otro, y se pueden
//     rechazar. Lo rechazado también queda escrito.
//   · Nada de esto se borra: está en Universo.honores y en el archivo.
//
// Todo sale de la vitrina, el archivo y lo que has hecho: aquí no se inventa un
// título. (test/universo_test.dart)
import 'dart:math';

import 'aficion_de_la_partida.dart';
import 'archivo.dart';
import 'caracter.dart';
import 'cinematicas.dart';
import 'carrera_deportes.dart';
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'historia_de_la_partida.dart';
import 'hitos.dart';
import 'league.dart';
import 'legado.dart';
import 'manager.dart';
import 'memoria.dart';
import 'premios.dart';
import 'realismo_config.dart';
import 'realismo_de_la_partida.dart';
import 'reputaciones.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'universo.dart';
import 'vitrina.dart';
import 'vivir_del_deporte.dart';

// ── LOS DE TU PAÍS ───────────────────────────────────────────────────────────

/// Quién honra en cada país, con nombres del juego.
class HonoresDelPais {
  final String orden, premio, parlamento;
  const HonoresDelPais(this.orden, this.premio, this.parlamento);
}

const Map<String, HonoresDelPais> _kPaises = {
  'España': HonoresDelPais('la Real Orden del Esfuerzo Deportivo', 'Premio Princesa del Norte de los Deportes', 'el Congreso'),
  'EE.UU.': HonoresDelPais('la Orden Presidencial del Deporte', 'Medalla de Oro del Capitolio al Deporte', 'el Capitolio'),
  'Canadá': HonoresDelPais('la Orden del Arce Deportivo', 'Trofeo Nacional del Deporte', 'el Parlamento'),
  'México': HonoresDelPais('la Orden Nacional del Deporte', 'Premio Nacional del Deporte', 'la Cámara'),
  'Brasil': HonoresDelPais('la Orden del Mérito del Deporte', 'Gran Premio Brasil del Deporte', 'el Congreso'),
  'Reino Unido': HonoresDelPais('la Orden de la Corona al Deporte', 'Premio Real del Deporte', 'el Parlamento'),
  'Francia': HonoresDelPais('la Legión del Deporte', 'Gran Premio de la República al Deporte', 'la Asamblea'),
  'Japón': HonoresDelPais('la Orden del Crisantemo Deportivo', 'Premio del Pueblo al Deporte', 'la Dieta'),
  'Rusia': HonoresDelPais('la Orden del Honor Deportivo', 'Premio de la Federación al Deporte', 'el Parlamento'),
  'Irlanda': HonoresDelPais('la Orden del Trébol Deportivo', 'Premio de la Isla al Deporte', 'el Parlamento'),
};

HonoresDelPais honoresDe(String pais) => _kPaises[pais] ?? const HonoresDelPais('la Orden Nacional del Deporte', 'Premio Nacional del Deporte', 'el Parlamento');

String _del(String x) => x.startsWith('el ') ? 'del ${x.substring(3)}' : 'de $x';

/// Lo que miran. Un título solo mueve uno o dos.
enum Pilar {
  trayectoria('Trayectoria', 'Los años compitiendo y lo que has ganado en ellos.'),
  mundo('Impacto fuera', 'Lo que has ganado cuando enfrente estaba el mundo entero.'),
  pais('Con tu país', 'Las veces que competiste con su bandera, y cómo acabaron.'),
  conducta('Cómo te portas', 'Lo que dicen de ti cuando no hay cámaras. Y cuando las hay.'),
  aportas('Lo que das', 'Lo que has hecho por otros: enseñar, abrir un sitio, donar.'),
  legado('Lo que queda', 'Récords, defensas y a quién ganaste.'),
  gente('La gente', 'Cuántos saben quién eres, y cuántos te quieren.');

  const Pilar(this.titulo, this.texto);
  final String titulo, texto;
}

const Map<Pilar, double> kPesoDelPilar = {
  Pilar.trayectoria: 0.17, Pilar.mundo: 0.2, Pilar.pais: 0.14, Pilar.conducta: 0.14, Pilar.aportas: 0.09, Pilar.legado: 0.16, Pilar.gente: 0.1,
};

/// Los escalones, de abajo arriba.
enum Escalon {
  mencion('Mención al mérito deportivo', 24, 3),
  bronce('Medalla de bronce de {o}', 33, 5),
  plata('Medalla de plata de {o}', 43, 7),
  oro('Medalla de oro de {o}', 54, 9),
  cruz('Gran Cruz de {o}', 65, 11),
  premio('{p}', 72, 12);

  const Escalon(this.titulo, this.suma, this.anos);
  final String titulo;

  /// Lo que hace falta juntar, y los años compitiendo.
  final int suma, anos;
}

/// Entre un escalón y otro, por lo menos.
const int kMesesEntreHonores = 20;

// ── LOS DE CADA AÑO ──────────────────────────────────────────────────────────

/// Lo que hiciste en un año, compitieras en lo que compitieras.
class TuAno {
  int v = 0, d = 0, antes = 0;
  double titulos = 0;
  bool juegos = false, vuelta = false, primero = false;

  /// Lo más alto donde se compitió (0-1).
  double altura = 0;

  /// A quién ganaste sin que nadie lo esperara.
  String sorpresa = '';
  double nota() => max(0, (v * 7 + antes * 4 - d * 9) * (0.4 + altura * 0.6) + titulos * 22 + (juegos ? 22 : 0));
}

/// Cómo se llama el mejor de cada deporte.
String elMejorDe(Deporte d) => switch (d) {
      Deporte.boxeo || Deporte.boxeoAmateur => 'Boxeador del año',
      Deporte.judo => 'Judoka del año',
      Deporte.libre || Deporte.greco || Deporte.universitaria => 'Luchador del año',
      Deporte.jiujitsu || Deporte.sinGi || Deporte.soloSumision || Deporte.combateDeSuelo => 'Grappler del año',
      Deporte.karate => 'Karateca del año',
      Deporte.taekwondo => 'Taekwondista del año',
      Deporte.sambo || Deporte.combatSambo => 'Sambista del año',
      Deporte.muayThai || Deporte.muayAmateur => 'Nak muay del año',
      _ => 'Peleador del año',
    };

/// Cómo se llama ganar antes del final en cada uno.
String laFinalizacionDe(Deporte d) => switch (d) {
      Deporte.judo => 'Ippon del año',
      Deporte.libre || Deporte.greco || Deporte.universitaria => 'Tocado del año',
      Deporte.jiujitsu || Deporte.sinGi || Deporte.soloSumision || Deporte.combateDeSuelo || Deporte.sambo => 'Sumisión del año',
      _ => 'KO del año',
    };

/// Los de la prensa, y qué los da.
enum DePrensa {
  deportista('Deportista del año para la prensa'),
  portada('Portada del año'),
  superacion('Mejor historia de superación'),
  personalidad('Personalidad deportiva del año'),
  rivalidad('Mejor rivalidad'),
  sorpresa('Mayor sorpresa del año'),
  publico('Premio del público'),
  deportividad('Premio a la deportividad'),
  entrevista('Entrevista del año'),
  internacional('Premio a la trayectoria internacional');

  const DePrensa(this.titulo);
  final String titulo;
}

extension Honores on Manager {
  bool get _hayPremios => activo(Sistema.premios);
  List<Honor> get honores => universo.honores;
  bool tieneHonor(String clave) => honores.any((h) => h.clave == clave && !h.finalista);

  List<Pieza> get _loTuyo {
    ponerAlDiaLaVitrina();
    return vitrina.de(tuId);
  }

  static bool _esMundial(Pieza p) => p.ambito == Ambito.mundial;
  static bool _oro(Pieza p) => p.tipo == TipoDePieza.medalla && p.detalle == 'oro';

  /// Desde cuándo compites (en años). Cuentan todos los deportes.
  int get anosCompitiendo {
    int desde = mesDeHoy;
    final int id = tuId;
    for (final f in (losDeportes.fichas[id] ?? const <Deporte, FichaDeporte>{}).values) {
      if (f.combates.isNotEmpty) desde = min(desde, f.combates.map((c) => c.cuando).reduce(min));
    }
    for (final p in vitrina.de(id)) {
      if (p.cuando > 12) desde = min(desde, p.cuando);
    }
    if (!entrenando) {
      for (final r in currentFighter.history) {
        if (r.ano > 0) desde = min(desde, r.ano * 12);
      }
    }
    final int hasta = isRetired && retirementYear > 0 ? retirementYear * 12 : mesDeHoy;
    return max(0, hasta - desde) ~/ 12;
  }

  /// Cada pilar, de 0 a 100.
  Map<Pilar, int> get tusPilares {
    final l = _loTuyo;
    double mundo = 0, pais = 0, queda = 0;
    int titulos = 0;
    for (final p in l) {
      final bool juegos = p.nombre == kLosJuegos;
      if (p.tipo == TipoDePieza.cinturon) {
        titulos += p.reinados.length;
        mundo += _esMundial(p) ? 17 * p.reinados.length + p.defensas * 5 : p.ambito == Ambito.internacional ? 5 : 1;
        queda += (_esMundial(p) ? 12.0 : 3.0) * p.reinados.length + p.defensas * (_esMundial(p) ? 6 : 1.5);
      } else if (p.tipo == TipoDePieza.medalla) {
        final double cual = switch (p.detalle) { 'oro' => 1.0, 'plata' => 0.55, _ => 0.4 };
        if (_oro(p)) titulos++;
        final double v = juegos ? 34 : _esMundial(p) ? 17 : p.ambito == Ambito.internacional ? 5 : 1;
        mundo += v * cual;
        final o = kOrgsDeDeporte.where((o) => o.nombre == p.nombre).firstOrNull;
        if (juegos || (o?.federativa ?? false)) pais += (juegos ? 30 : _esMundial(p) ? 14 : p.ambito == Ambito.internacional ? 6 : 2) * cual;
        queda += v * cual * 0.6;
      } else if (p.tipo == TipoDePieza.placa && !p.id.startsWith('h|')) {
        queda += 7;
      }
    }
    pais += universo.bandera.length * 18;
    for (final e in universo.pasado.entries) {
      if (e.key.startsWith('veces|')) pais += e.value * 4;
    }
    final int anos = anosCompitiendo;
    final f = currentFighter;
    final int fallos = min(4, fallosDePeso);
    final tuyos = archivo.de(tuId);
    int cuantos(TipoDeHecho t) => tuyos.where((h) => h.tipo == t && h.quien.first == tuId).length;
    final int feas = cuantos(TipoDeHecho.desplante) + cuantos(TipoDeHecho.provocacion), buenas = cuantos(TipoDeHecho.ayuda) + cuantos(TipoDeHecho.respeto);
    int gesto(Mirada m) => casa.gestos[m] ?? 0;
    // Entrenando, los seguidores son de quien entrenas.
    final int ojos = entrenando ? 40000 : f.socialMediaFollowers;
    return {
      Pilar.trayectoria: (anos * 5 + min(30, titulos * 4) + min(20, l.length)).clamp(0, 100).toInt(),
      Pilar.mundo: enEscala(mundo, medio: 42),
      Pilar.pais: enEscala(pais, medio: 34),
      Pilar.conducta: (52 + gesto(Mirada.profesional) + gesto(Mirada.entrenadores) ~/ 2 + (casa.manera[Rasgo.profesionalidad] ?? 0) ~/ 2 + min(18, buenas * 4) - min(30, feas * 6) - fallos * 7 - (universo.pasado['sancionado'] ?? 0) * 12)
          .clamp(0, 100)
          .toInt(),
      Pilar.aportas: (min(40, patrimonio.donado ~/ 25000) + min(30, linajes.alumnosDe(tuId).length * 10) + min(24, buenas * 5) + (entrenando ? 12 : 0) + (casa.manera[Rasgo.generosidad] ?? 0) ~/ 2).clamp(0, 100).toInt(),
      Pilar.legado: enEscala(queda, medio: 46),
      Pilar.gente: ((12 * log(1 + ojos / 1500)).round() * 0.7 + (activo(Sistema.aficionados) ? tuAficion.fidelidad * 0.3 : 14)).round().clamp(0, 100),
    };
  }

  int get sumaDeTusPilares {
    final p = tusPilares;
    return kPesoDelPilar.entries.fold(0.0, (a, e) => a + (p[e.key] ?? 0) * e.value).round();
  }

  String tituloDelEscalon(Escalon e) {
    final h = honoresDe(paisDelJugador);
    return e.titulo.replaceAll('{o}', h.orden).replaceAll('{p}', h.premio);
  }

  /// El último escalón que tienes o que rechazaste.
  Escalon? get tuEscalon => Escalon.values.where((e) => honores.any((h) => h.clave == 'pais.${e.name}')).lastOrNull;

  /// El siguiente, si lo hay.
  Escalon? get siguienteEscalon => switch (tuEscalon) { null => Escalon.mencion, final e => Escalon.values.elementAtOrNull(e.index + 1) };

  /// Lo que hoy frena el siguiente, dicho sin cifras.
  List<Pilar> get loQueFalta {
    final p = tusPilares;
    return (Pilar.values.toList()..sort((a, b) => ((p[a] ?? 0)).compareTo(p[b] ?? 0))).where((x) => (p[x] ?? 0) < 50).take(3).toList();
  }

  /// Cómo te conocen: una cosa es lo que ganas y otra quién lo sabe.
  String get comoTeConocen {
    final int f = currentFighter.socialMediaFollowers;
    final p = tusPilares;
    final int bien = p[Pilar.conducta]!, gano = max(p[Pilar.mundo]!, p[Pilar.legado]!);
    if (f >= 6000000) return gano >= 70 ? 'Icono internacional' : 'Superestrella mediática';
    if (bien < 34 && f >= 200000) return 'Figura polémica';
    if (gano >= 85) return f >= 700000 ? 'Leyenda de tu deporte' : 'Leyenda para los que entienden';
    if (gano >= 48 && f < 60000) return 'Campeón al que nadie para por la calle';
    if (f >= 1200000) return gano >= 48 ? 'Campeón y estrella nacional' : 'Estrella nacional';
    final bool delMundo = deportesTocados.any((d) => d.titulos.any((t) => t.puesto == 1 && orgDeDeporte(t.org)?.nivel == NivelDeOrg.mundial));
    if (gano >= 48 || (delMundo && f >= 150000)) return 'Campeón al que ya paran por la calle';
    if (bien >= 72 && f >= 40000) return 'Alguien a quien se respeta';
    if (f >= 150000) return 'Cara conocida';
    if (gano >= 30 || f >= 60000) return 'Un nombre en tu deporte';
    return 'Te conocen los tuyos';
  }

  // ── TU AÑO ────────────────────────────────────────────────────────────────

  TuAno tuAno(int ano, [Deporte? d]) {
    final t = TuAno();
    final f = currentFighter;
    int ultima = 0, primera = 1 << 30;
    if (d == null) {
      for (final r in f.history) {
        if (r.ano == 0) continue;
        if (r.ano < ano) {
          ultima = max(ultima, r.ano * 12 + r.mes - 1);
          continue;
        }
        if (r.ano != ano) continue;
        primera = min(primera, r.ano * 12 + r.mes - 1);
        final double p = (availableLeagues.where((l) => l.name == r.leagueName || l.acronym == r.leagueName).firstOrNull?.prestige ?? 20) / 100;
        t.altura = max(t.altura, p);
        if (r.result == 'W') {
          t.v++;
          if (r.method != 'DEC') t.antes++;
          if (r.porTitulo) t.titulos += p >= 0.75 ? 1.6 : p * 0.8;
        } else if (r.result == 'L') {
          t.d++;
        }
      }
    } else {
      final x = losDeportes.siHay(idDe(f), d);
      for (final c in x?.combates ?? const <CombateDeporte>[]) {
        final int a = c.cuando ~/ 12;
        if (a < ano) ultima = max(ultima, c.cuando);
        if (a != ano) continue;
        primera = min(primera, c.cuando);
        final o = orgDeDeporte(c.org);
        t.altura = max(t.altura, (o?.nivel.index ?? 0) / NivelDeOrg.mundial.index);
        if (c.salio == Salio.gana) {
          t.v++;
          if (c.antes) t.antes++;
          final a = mundoDeDeportes.porId(c.rivalId);
          if (a != null && a.nivel > nivelEn(d) + 6) t.sorpresa = c.rival;
        } else if (c.salio == Salio.pierde) {
          t.d++;
        }
      }
      for (final y in x?.titulos ?? const <TituloDeporte>[]) {
        if (y.desde ~/ 12 != ano) continue;
        final n = orgDeDeporte(y.org)?.nivel;
        t.titulos += (switch (n) { NivelDeOrg.mundial => 1.6, NivelDeOrg.internacional => 0.7, NivelDeOrg.nacional => 0.25, _ => 0.05 }) * (y.puesto == 1 ? 1 : 0.35);
        if (y.juegos && y.puesto == 1) t.juegos = true;
      }
    }
    t
      ..primero = ultima == 0 && t.v + t.d > 0
      ..vuelta = ultima > 0 && primera - ultima >= 14 && t.v > 0;
    return t;
  }

  /// La gala de quien vive de otro deporte: los premios de ese deporte, con los
  /// que mandan en él enfrente. Null, este año no estás en ninguno.
  GalaAnual? galaDeTuDeporte(int ano, Random r) {
    final Deporte? d = deportePrincipal;
    if (d == null || !_hayPremios) return null;
    final x = disciplina(d);
    final t = tuAno(ano, d);
    final f = currentFighter;
    if (t.v + t.d == 0) return null;
    final otros = <(String, String)>[];
    for (final o in orgsDe(d).where((o) => o.nivel == NivelDeOrg.mundial)) {
      for (int c = 0; c < x.kilos.length; c++) {
        final n = mundoDeDeportes.trono(o.clave, c);
        final a = n == null ? null : mundoDeDeportes.porId(n.id);
        if (a != null && a.id != idDe(f)) otros.add((a.nombre, '${o.nombre}, ${a.record}'));
      }
    }
    otros.shuffle(r);
    if (otros.length < 3) return null;
    int i = 0;
    NominadoPremio otro(double n) {
      final o = otros[i++ % otros.length];
      return NominadoPremio(nombre: o.$1, detalle: o.$2, nota: n);
    }

    PremioGala? premio(String titulo, String lema, double nota, String detalle) => nota < 45
        ? null
        : PremioGala(titulo: titulo, lema: lema, nominados: [
            NominadoPremio(nombre: f.name, detalle: detalle, nota: nota, eresTu: true),
            for (int k = 0; k < 3; k++) otro(50.0 + r.nextInt(45)),
          ]..sort((a, b) => b.nota.compareTo(a.nota)));

    final double n = t.nota();
    final premios = [
      premio(elMejorDe(d), 'Quien mejor ha estado de enero a diciembre', n * 0.9, '${t.v}-${t.d} este año'),
      premio(laFinalizacionDe(d), 'La que más veces se ha repetido', t.antes == 0 ? 0 : (28 + min(24, t.antes * 6)) * (0.5 + t.altura * 0.7), '${t.antes} antes del final'),
      if (f.age <= 21) premio('Mejor deportista joven', 'Para quien todavía tiene toda la carrera delante', n * 1.25, '${f.age} años'),
      if (t.primero || (fichaDe(d).total <= 14 && f.age <= 24)) premio('Revelación del año', 'El nombre que nadie conocía en enero', 24 + n * 0.8, '${t.v}-${t.d} este año'),
      if (t.vuelta) premio('Mejor regreso', 'Quien se fue y ha vuelto', 40 + n * 0.6, 'Más de un año sin competir'),
      if (t.sorpresa.isNotEmpty) premio('Combate del año', 'La noche que nadie se pudo sentar', 52 + r.nextInt(20).toDouble(), 'Contra ${t.sorpresa}'),
    ].whereType<PremioGala>().toList();
    if (premios.isEmpty) return null;
    final int mejor = orgsDe(d).fold(0, (a, o) => max(a, o.paga));
    return GalaAnual(ano: ano, premios: premios, dineroPorPremio: (mejor ~/ 12).clamp(500, 20000));
  }

  /// Los de la jaula que faltaban: el regreso, el joven.
  List<(String, String, double, String)> premiosDeMasEnLaJaula(int ano) {
    final t = tuAno(ano);
    return [
      if (t.vuelta) ('Mejor regreso', 'Quien se fue y ha vuelto', 40 + t.nota() * 0.5, 'Más de un año sin pelear'),
      if (currentFighter.age <= 22) ('Mejor deportista joven', 'Para quien todavía tiene toda la carrera delante', t.nota() * 1.1, '${currentFighter.age} años'),
    ];
  }

  // ── DAR UN HONOR ──────────────────────────────────────────────────────────

  Honor _apuntar(String clave, TipoDeHonor tipo, String titulo, {required String quien, required String motivo, bool finalista = false, bool rechazado = false, int importancia = 4}) {
    final h = Honor(clave, tipo, titulo, quien: quien, motivo: motivo, cuando: mesDeHoy, finalista: finalista, rechazado: rechazado);
    honores.add(h);
    if (finalista) return h;
    final String yo = nombreDeId(tuId);
    ponerHito(TipoHito.vida, rechazado ? 'Rechazas: $titulo' : titulo, detalle: quien);
    recordar(TipoDeHecho.honor, quien: [tuId], importancia: importancia, datos: {'que': 'honor', 't': titulo, if (rechazado) 'no': 1});
    noticia(rechazado ? '$yo rechaza un reconocimiento: $titulo.' : '$yo recibe un reconocimiento: $titulo. $motivo.');
    if (!rechazado) {
      bonusReputation += importancia >= 5 ? 4 : 1;
      if (!entrenando || idDe(currentFighter) == tuId) currentFighter.gainFollowers(importancia >= 5 ? 12000 : 2500);
      if (conVida) gestoAnte(Mirada.comercial, importancia >= 5 ? 5 : 2);
    }
    return h;
  }

  String get _porQueATi {
    final p = tusPilares;
    final l = Pilar.values.toList()..sort((a, b) => (p[b] ?? 0).compareTo(p[a] ?? 0));
    return switch (l.first) {
      Pilar.trayectoria => 'Por una vida compitiendo',
      Pilar.mundo => 'Por lo que ha ganado por el mundo',
      Pilar.pais => 'Por representar a su país',
      Pilar.conducta => 'Por su ejemplo dentro y fuera',
      Pilar.aportas => 'Por lo que ha hecho por los demás',
      Pilar.legado => 'Por lo que deja en su deporte',
      Pilar.gente => 'Por acercar su deporte a la gente',
    };
  }

  // ── CADA MES ──────────────────────────────────────────────────────────────

  void mesDeLosHonores(Random r) {
    if (!_hayPremios) return;
    switch (month) {
      case 5:
        _losHomenajes(r);
      case 9:
        _losSalones(r);
      case 11:
        _laPrensa(r);
      case 12:
        _elPais(r);
      default:
    }
  }

  void _laPrensa(Random r) {
    if (isRetired || entrenando || !compiteDeVerdad) return;
    final t = tuAno(year, deportePrincipal), f = currentFighter;
    if (t.v + t.d == 0) return;
    final double n = t.nota();
    final p = tusPilares;
    final int ojos = p[Pilar.gente]!;
    final String? enemigo = nemesis;
    final l = <(DePrensa, double, String)>[
      (DePrensa.deportista, n * 0.55 + ojos * 0.35, '${t.v}-${t.d} este año'),
      (DePrensa.portada, ojos * 0.8 + n * 0.12, 'La foto que más se ha visto'),
      (DePrensa.superacion, (t.vuelta ? 58 : 0) + n * 0.15 + (t.vuelta ? r.nextInt(12) : 0), 'Más de un año sin competir, y volver'),
      (DePrensa.personalidad, ojos * 0.45 + f.charisma * 0.35, 'Por cómo cuenta las cosas'),
      if (enemigo != null) (DePrensa.rivalidad, calorCon(enemigo) * 0.55 + ojos * 0.2, 'Con $enemigo'),
      if (t.sorpresa.isNotEmpty) (DePrensa.sorpresa, 56.0 + r.nextInt(16), 'La noche contra ${t.sorpresa}'),
      if (activo(Sistema.aficionados)) (DePrensa.publico, tuAficion.fidelidad * 0.6 + ojos * 0.35, 'Lo ha votado la gente'),
      (DePrensa.deportividad, p[Pilar.conducta]! * 0.8, 'Por cómo gana y cómo pierde'),
      if (pressRating > 55) (DePrensa.entrevista, pressRating * 0.6 + r.nextInt(14), 'Una conversación larga y sin prisa'),
      if (anosCompitiendo >= 10) (DePrensa.internacional, p[Pilar.mundo]! * 0.75, '${anosCompitiendo} años compitiendo por el mundo'),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    // El mismo no sale dos años seguidos salvo el grande.
    bool hacePoco(DePrensa x) => x != DePrensa.deportista && honores.any((h) => h.clave == 'prensa.${x.name}' && mesDeHoy - h.cuando < 40);
    final c = l.where((x) => !hacePoco(x.$1)).firstOrNull;
    if (c == null || c.$2 < 50) return;
    final double otro = 50.0 + r.nextInt(34);
    // Votan personas: a veces no gana quien mejor lo ha hecho.
    final bool robo = c.$2 > otro + 6 && r.nextInt(100) < 14;
    if (c.$2 >= otro && !robo) {
      _apuntar('prensa.${c.$1.name}', c.$1 == DePrensa.publico ? TipoDeHonor.publico : TipoDeHonor.prensa, c.$1.titulo, quien: 'La prensa deportiva', motivo: c.$3, importancia: c.$1 == DePrensa.deportista ? 4 : 3);
      pressRating = min(100, pressRating + 5);
      if (c.$1 == DePrensa.deportista && pendingEvent == null) {
        traer(_discurso());
      } else {
        alBuzon('La prensa deportiva', 'Te han dado un premio: ${c.$1.titulo}. ${c.$3}.', tipo: 'prensa', importante: true);
      }
      return;
    }
    _apuntar('prensa.${c.$1.name}', TipoDeHonor.prensa, c.$1.titulo, quien: 'La prensa deportiva', motivo: 'Entre los finalistas', finalista: true);
    if (robo && pendingEvent == null) {
      traer(_seLoDanAOtro(c.$1));
    } else {
      alBuzon('La prensa deportiva', 'Finalista: ${c.$1.titulo}. Se lo ha llevado otro.', tipo: 'prensa');
    }
  }

  RandomEvent _seLoDanAOtro(DePrensa p) => RandomEvent(
        'Aplaudir sentado',
        'El sobre dice otro nombre. ${p.titulo}: tú eras el favorito de casi todos, y la sala se queda un segundo de más en silencio.\n'
            'A la salida hay once micrófonos.',
        'Felicitarle y ya está',
        'Decir lo que piensas',
        (m) {
          m
            ..gestoAnte(Mirada.medios, 4)
            ..gestoAnte(Mirada.aficion, 3)
            ..asi(Rasgo.humildad, 4);
          m.currentFighter.morale = (m.currentFighter.morale - 3).clamp(5, 100);
          return '«Se lo merece», y sonríes hacia la cámara de la izquierda.\nAl día siguiente tres columnas dicen que no se lo merecía. En ninguna sale tu frase entera.';
        },
        (m) {
          m
            ..gestoAnte(Mirada.medios, -6)
            ..gestoAnte(Mirada.comercial, -2)
            ..pressRating = max(0, m.pressRating - 4)
            ..asi(Rasgo.ego, 4);
          m.currentFighter.gainFollowers(4000);
          return '«He ganado más que él. Contad». Alguien cuenta. Tienes razón por uno.\nEl vídeo dura nueve segundos y lo ve más gente que la gala.';
        },
        optionC: 'Salir por la cocina',
        onOptionC: (m) {
          m.gestoAnte(Mirada.medios, -3);
          m.currentFighter.morale = (m.currentFighter.morale - 1).clamp(5, 100);
          return 'Un cocinero te da la mano mojada y te abre la puerta de los contenedores.\nEn casa pones el traje en la silla. No lo vuelves a mirar en un mes.';
        },
      );

  /// Subir al escenario: a quién se lo dices pesa más que el trofeo.
  RandomEvent _discurso() {
    final String? t = entrenadorPrincipal?.nombre;
    return RandomEvent(
      'Dos minutos de micrófono',
      'Deportista del año para la prensa. Te dan una pieza de cristal que pesa como un perro y te señalan un atril.\nLlevas un papel en el bolsillo. No sabes si sacarlo.',
      t == null ? 'Hablar de los tuyos' : 'Hablar de quien te entrena',
      'Hablar de lo que cuesta llegar',
      (m) {
        m
          ..gestoAnte(Mirada.entrenadores, 5)
          ..gestoAnte(Mirada.gimnasio, 5)
          ..asi(Rasgo.lealtad, 4);
        if (t != null) {
          final e = m.estadoDe(t);
          e.lealtad = (e.lealtad + 8).clamp(0, 100);
        }
        return t == null
            ? 'Dices cinco nombres que no le suenan a nadie en la sala.\nEn un bar de tu barrio hay cinco personas de pie.'
            : 'Dices su nombre y lo buscas con la mirada. Está al fondo, de pie, junto a la salida.\nNo aplaude. Se quita las gafas y las limpia con la corbata.';
      },
      (m) {
        m
          ..gestoAnte(Mirada.aficion, 6)
          ..gestoAnte(Mirada.promotores, -5)
          ..asi(Rasgo.responsabilidad, 4);
        return 'Hablas de las becas que no llegan, de los viajes en furgoneta y de los que lo dejaron con veinte años.\nLa primera fila no aplaude. La última se pone de pie.';
      },
      optionC: 'Gracias, y bajar',
      onOptionC: (m) {
        m
          ..gestoAnte(Mirada.medios, -2)
          ..asi(Rasgo.humildad, 3);
        return '«Gracias». Cuatro segundos.\nEl presentador mira al realizador. El realizador mira el reloj.';
      },
    );
  }

  void _elPais(Random r) {
    final Escalon? e = siguienteEscalon;
    if (e == null || esMenor || anosCompitiendo < e.anos || pendingEvent != null) return;
    if (honores.any((h) => h.tipo == TipoDeHonor.pais && !h.clave.startsWith('bandera') && mesDeHoy - h.cuando < kMesesEntreHonores)) return;
    final p = tusPilares;
    // Con algo muy flojo no se llega arriba, por mucho que sobre de lo demás.
    final int suma = sumaDeTusPilares;
    if (suma < e.suma || p[Pilar.conducta]! < 30 + e.index * 4 || p[Pilar.mundo]! < 22 + e.index * 10) return;
    if (r.nextInt(100) >= 45 + (suma - e.suma) * 3) return;
    // De los más altos no se baja otro después de decir que no.
    if (honores.where((h) => h.tipo == TipoDeHonor.pais && h.rechazado).length >= 2) return;
    if (e == Escalon.mencion) {
      _apuntar('pais.${e.name}', TipoDeHonor.pais, tituloDelEscalon(e), quien: 'El consejo de deportes', motivo: _porQueATi, importancia: 3);
      alBuzon('El consejo de deportes', 'Te conceden la mención al mérito deportivo. $_porQueATi.', tipo: 'aviso', importante: true);
      return;
    }
    traer(_ceremonia(e));
  }

  RandomEvent _ceremonia(Escalon e) {
    final String titulo = tituloDelEscalon(e), motivo = _porQueATi;
    final bool alta = e.index >= Escalon.cruz.index;
    final String quien = e == Escalon.premio ? 'La fundación del premio' : alta ? 'El Gobierno' : 'El consejo de deportes';
    void darlo(Manager m, {bool no = false}) => m._apuntar('pais.${e.name}', TipoDeHonor.pais, titulo, quien: quien, motivo: motivo, rechazado: no, importancia: alta ? 5 : 4);
    return RandomEvent(
      alta ? 'Una carta con escudo' : 'Un sobre del ministerio',
      '$titulo. $motivo.\n'
          '${alta ? 'Hay ceremonia, himno y una alfombra que pisan reyes y presidentes. También hay quien dice que este Gobierno solo quiere la foto.' : 'Un salón con techos altos, media hora de discursos y un ministro que no sabe decir el nombre de tu deporte.'}',
      'Ir a recogerlo',
      'Decir que no',
      (m) {
        darlo(m);
        m.currentFighter.morale = (m.currentFighter.morale + (alta ? 14 : 8)).clamp(5, 100);
        m.gestoAnte(Mirada.aficion, alta ? 5 : 2);
        m.gestoAnte(Mirada.historia, alta ? 10 : 4);
        if (alta) m.mensajeDe(m.entrenadorPrincipal?.nombre ?? 'Un antiguo compañero', 'Te he visto en la tele con corbata. No te reconocía. Enhorabuena.');
        return alta
            ? 'Te la ponen en el cuello y pesa. Alguien de tu casa llora en la tercera fila sin sacar el pañuelo.\nEn el gimnasio donde empezaste han puesto la tele encima del ring.'
            : 'El alfiler no entra a la primera. Os reís los dos.\nTu nombre sale en el boletín oficial, entre un puente y una convocatoria de plazas.';
      },
      (m) {
        darlo(m, no: true);
        m
          ..gestoAnte(Mirada.aficion, m.pressRating > 60 ? 2 : -4)
          ..gestoAnte(Mirada.comercial, -5)
          ..gestoAnte(Mirada.medios, 4)
          ..asi(Rasgo.autoconfianza, 4);
        m.currentFighter.gainFollowers(9000);
        return 'Mandas dos folios. Uno explica por qué. El otro da las gracias.\nDurante una semana opina de ti gente que no te ha visto competir nunca. La silla se queda vacía en la foto.';
      },
      optionC: 'Que lo recoja quien te enseñó',
      onOptionC: (m) {
        darlo(m);
        m
          ..gestoAnte(Mirada.entrenadores, 7)
          ..gestoAnte(Mirada.gimnasio, 6)
          ..asi(Rasgo.generosidad, 5);
        final String? t = m.entrenadorPrincipal?.nombre;
        if (t != null) {
          final s = m.estadoDe(t);
          s.lealtad = (s.lealtad + 12).clamp(0, 100);
        }
        return '${t ?? 'Quien te enseñó'} sube con una americana prestada. No sabe dónde poner las manos.\nA ti te cae una bronca del protocolo. El diploma acaba colgado en el gimnasio, al lado del extintor.';
      },
    );
  }

  // ── LOS SALONES ───────────────────────────────────────────────────────────

  /// Los votos que tendrías en el salón de un deporte (0-100), por lo ganado en él.
  int votosEnElSalon(Deporte d) {
    double x = 0;
    for (final p in _loTuyo.where((p) => p.disciplina == d.name)) {
      if (p.tipo == TipoDePieza.cinturon) {
        x += _esMundial(p) ? 24 * p.reinados.length + p.defensas * 9 : p.ambito == Ambito.internacional ? 7 : 1.5;
      } else if (p.tipo == TipoDePieza.medalla) {
        x += (p.nombre == kLosJuegos ? 40 : _esMundial(p) ? 21 : p.ambito == Ambito.internacional ? 5 : 1) * switch (p.detalle) { 'oro' => 1.0, 'plata' => 0.5, _ => 0.35 };
      }
    }
    return enEscala(x, medio: 48);
  }

  bool _loDejo(FichaDeporte f) => (f.dejado > 0 && mesDeHoy - f.dejado >= 12) || (isRetired && (f.combates.isEmpty || mesDeHoy - f.combates.map((c) => c.cuando).reduce(max) >= 12));

  void _losSalones(Random r) {
    for (final f in (losDeportes.fichas[tuId] ?? const <Deporte, FichaDeporte>{}).values) {
      final String k = 'salon.${f.deporte.name}';
      if (f.titulos.isEmpty || tieneHonor(k) || !_loDejo(f)) continue;
      final int intentos = honores.where((h) => h.clave == k).length;
      if (intentos >= 5) continue;
      final int v = votosEnElSalon(f.deporte) + r.nextInt(13) - 6 + intentos * 2;
      final x = disciplina(f.deporte);
      final String salon = 'Salón de la Fama: ${x.nombre}';
      if (v >= 65) {
        _apuntar(k, TipoDeHonor.salon, salon, quien: 'Los que votan en ${x.nombre.toLowerCase()}', motivo: 'Con el ${min(99, v)} % de los votos', importancia: 5);
        apuntarCine(cinesPendientes, Cine(tipo: TipoDeCine.salon, nombre: tuNombreDeSiempre, detalle: salon, deporte: f.deporte));
        if (pendingEvent == null) {
          traer(_laPlaca(x.nombre));
        } else {
          alBuzon('El salón de la fama', 'Has entrado en el $salon.', tipo: 'aviso', importante: true);
        }
        return;
      }
      if (v >= 45) {
        _apuntar(k, TipoDeHonor.salon, salon, quien: 'Los que votan en ${x.nombre.toLowerCase()}', motivo: 'Con el $v % de los votos. Hacía falta un 65', finalista: true);
        alBuzon('El salón de la fama', 'Este año no. Te has quedado en el $v % de los votos y hace falta un 65.', tipo: 'aviso');
        return;
      }
    }
    // El de tu país mira la carrera entera, sea del deporte que sea.
    if (!isRetired && !entrenando || tieneHonor('salon.pais')) return;
    final p = tusPilares;
    final int v = ((p[Pilar.mundo]! * 0.45 + p[Pilar.legado]! * 0.3 + p[Pilar.trayectoria]! * 0.15 + p[Pilar.gente]! * 0.1)).round();
    if (v < 58 || r.nextInt(100) >= 60) return;
    _apuntar('salon.pais', TipoDeHonor.salon, 'Salón de la Fama Nacional del Deporte', quien: 'Los que votan en tu país', motivo: _porQueATi, importancia: 5);
    apuntarCine(cinesPendientes, Cine(tipo: TipoDeCine.salon, nombre: tuNombreDeSiempre, detalle: 'Salón de la Fama Nacional del Deporte'));
    alBuzon('El salón de la fama', 'Entras en el Salón de la Fama Nacional del Deporte. $_porQueATi.', tipo: 'aviso', importante: true);
  }

  RandomEvent _laPlaca(String deporte) => RandomEvent(
        'Tu nombre en la pared',
        'Salón de la Fama: $deporte. Hay una placa con tu cara. No se te parece.\nTe piden que elijas quién la descubre contigo.',
        'Alguien a quien ganaste',
        'Los tuyos',
        (m) {
          m
            ..gestoAnte(Mirada.profesional, 6)
            ..gestoAnte(Mirada.historia, 6)
            ..asi(Rasgo.humildad, 4);
          return 'Llega con canas y una rodilla que no dobla. Tiráis del trapo cada uno de un lado.\n«Aquel día estaba malo», te dice al oído. Los dos sabéis que no.';
        },
        (m) {
          m.gestoAnte(Mirada.historia, 4);
          m.currentFighter.morale = (m.currentFighter.morale + 8).clamp(5, 100);
          return 'Tiran del trapo entre todos y se engancha. Alguien se sube a una silla.\nEn la foto oficial no hay nadie mirando a la cámara.';
        },
        optionC: 'Un crío del gimnasio',
        onOptionC: (m) {
          m
            ..gestoAnte(Mirada.gimnasio, 6)
            ..gestoAnte(Mirada.historia, 4)
            ..asi(Rasgo.generosidad, 4);
          return 'Tiene once años y no sabe quién eras. Lee la placa entera, en voz alta, y se para en el récord.\n«¿Y esta por qué la perdiste?».';
        },
      );

  // ── LOS HOMENAJES ─────────────────────────────────────────────────────────

  void _losHomenajes(Random r) {
    final p = tusPilares;
    final int suma = sumaDeTusPilares, mundo = p[Pilar.mundo]!, gente = p[Pilar.gente]!;
    final bool acabado = isRetired || entrenando || currentFighter.age >= 34;
    final l = <(String, String, String, String, bool)>[
      ('homenaje.polideportivo', 'Un polideportivo con tu nombre', 'El ayuntamiento', 'En el barrio donde empezaste', suma >= 34 && mundo >= 40),
      ('homenaje.parlamento', 'Reconocimiento en pie ${_del(honoresDe(paisDelJugador).parlamento)}', honoresDe(paisDelJugador).parlamento, 'Por lo que ganaste con tu país', p[Pilar.pais]! >= 62 && mundo >= 60),
      ('homenaje.hijo', 'Hijo predilecto de tu ciudad', 'El ayuntamiento', 'Por llevar su nombre por el mundo', suma >= 44 && gente >= 42),
      ('homenaje.torneo', 'Un torneo con tu nombre', 'La federación', 'Para que lo ganen los que vienen', acabado && suma >= 50 && p[Pilar.aportas]! >= 25),
      ('homenaje.embajador', 'Embajador de la federación', 'La federación', 'Por lo que has hecho y por cómo lo cuentas', acabado && suma >= 48 && p[Pilar.conducta]! >= 52),
      ('homenaje.documental', 'Un documental sobre tu vida', 'La televisión de tu país', 'Dos horas, con gente que hacía años que no veías', acabado && gente >= 55 && mundo >= 55),
      ('homenaje.calle', 'Una calle con tu nombre', 'El ayuntamiento', 'Es corta y tiene una panadería', acabado && suma >= 56),
      ('homenaje.estatua', 'Una estatua', 'El ayuntamiento', 'En la plaza, con los brazos en alto', isRetired && suma >= 64 && mundo >= 80),
    ];
    // Uno al año, como mucho, y el más grande de los que tocan.
    final c = l.where((x) => x.$5 && !tieneHonor(x.$1)).lastOrNull;
    if (c == null || r.nextInt(100) >= 55) return;
    _apuntar(c.$1, TipoDeHonor.homenaje, c.$2, quien: c.$3[0].toUpperCase() + c.$3.substring(1), motivo: c.$4, importancia: c.$1.endsWith('estatua') ? 5 : 3);
    alBuzon(c.$3[0].toUpperCase() + c.$3.substring(1), '${c.$2}. ${c.$4}.', tipo: 'aviso', importante: true);
  }

  // ── LOS LIBROS ────────────────────────────────────────────────────────────

  /// Los récords de un deporte: los de antes, los de ahora y tú, si llegas.
  List<({String que, String quien, String cifra, bool tuyo})> librosDe(Deporte d) {
    abrirLosDeportes();
    final int yo = tuId;
    final lg = leyendasDe(d);
    (String, int, bool)? mas(Iterable<(String, int, bool)> l) {
      final o = l.where((x) => x.$2 > 0).toList()..sort((a, b) => b.$2.compareTo(a.$2));
      return o.firstOrNull;
    }

    final f = losDeportes.fichas[yo]?[d];
    final String nombre = nombreDeId(yo);
    bool grande(String org) => orgDeDeporte(org)?.nivel == NivelDeOrg.mundial;
    final int tusMundiales = f?.titulos.where((t) => t.puesto1 && grande(t.org)).length ?? 0;
    final campeon = mas([for (final x in lg) (x.nombre, x.campeonatos, false), for (final a in mundoDeDeportes.gente[d] ?? const <Atleta>[]) (a.nombre, a.titulos, false), (nombre, tusMundiales, true)]);
    final juegos = !disciplina(d).olimpico
        ? null
        : mas([for (final x in lg) (x.nombre, x.juegos, false), (nombre, f?.titulos.where((t) => t.puesto1 && t.juegos).length ?? 0, true)]);
    final suyos = mundoDeDeportes.linaje.entries.where((e) => orgDeDeporte(e.key.split('|').first)?.deporte == d);
    final defensas = mas([
      for (final e in suyos) for (final x in e.value) (x.nombre, x.defensas, false),
      for (final e in mundoDeDeportes.tronos.entries)
        if (orgDeDeporte(e.key.split('|').first)?.deporte == d && e.value.id != yo) (nombreDeId(e.value.id), e.value.defensas, false),
      for (final t in f?.titulos ?? const <TituloDeporte>[]) (nombre, t.defensas, true),
    ]);
    int racha = 0, mejor = 0;
    for (final c in [...?f?.combates]..sort((a, b) => a.cuando.compareTo(b.cuando))) {
      racha = c.salio == Salio.gana ? racha + 1 : 0;
      mejor = max(mejor, racha);
    }
    final rachas = mas([for (final a in mundoDeDeportes.gente[d] ?? const <Atleta>[]) (a.nombre, a.racha, false), (nombre, mejor, true)]);
    final victorias = mas([for (final a in mundoDeDeportes.gente[d] ?? const <Atleta>[]) (a.nombre, a.v, false), (nombre, f?.v ?? 0, true)]);
    return [
      if (campeon != null) (que: 'Más veces campeón de lo más grande', quien: campeon.$1, cifra: '${campeon.$2}', tuyo: campeon.$3),
      if (juegos != null) (que: 'Más oros en $kLosJuegos', quien: juegos.$1, cifra: '${juegos.$2}', tuyo: juegos.$3),
      if (defensas != null) (que: 'Más defensas de un cinturón', quien: defensas.$1, cifra: '${defensas.$2}', tuyo: defensas.$3),
      if (rachas != null) (que: 'Racha más larga', quien: rachas.$1, cifra: '${rachas.$2}', tuyo: rachas.$3),
      if (victorias != null) (que: 'Más victorias', quien: victorias.$1, cifra: '${victorias.$2}', tuyo: victorias.$3),
    ];
  }

  /// Los deportes en los que has ganado algo grande.
  List<Deporte> get dondeHasMandado => [
        for (final f in (losDeportes.fichas[tuId] ?? const <Deporte, FichaDeporte>{}).values)
          if (f.titulos.any((t) => t.puesto1 && (orgDeDeporte(t.org)?.nivel.index ?? 0) >= NivelDeOrg.internacional.index)) f.deporte,
      ];
}
