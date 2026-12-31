// La afición en la partida: quién te sigue y qué piensa, las peñas del mundo
// mes a mes, los rumores y lo que la grada te pide. Las reglas, en
// lib/aficion.dart; se guarda en `Manager.aficion`.
//
// Las peñas no miran al jugador: miran el archivo (lib/archivo.dart). Un
// cinturón, una retirada o una promotora que cierra las mueve igual, sea de
// quien sea. Sin interfaz (test/aficion_test.dart).
import 'vivir_del_deporte.dart';
import 'dart:math';

import 'aficion.dart';
import 'archivo.dart';
import 'azar.dart';
import 'caracter.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_del_mundo.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'promotoras_de_la_partida.dart';
import 'promotoras_del_mundo.dart';
import 'random_events.dart';
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'tu_gente.dart';
import 'world_sim.dart' show ligaDeEtiqueta;

const int kMesesEntrePeticiones = 6;

/// Desde este prestigio, una promotora tiene peñas propias.
const int kPrestigioConPena = 55;

/// Lo que la grada te pide, o te hace.
enum LoQuePiden { nombre, ultimaFila, insultos, carta, pitos, entradas, leyenda, portal, pancarta, autobus }

League? _liga(String? acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull;

extension AficionDeLaPartida on Manager {
  Modo get modoDeAficion => opciones.realismo.modoDe(Sistema.aficionados);
  bool get _conPenas => modoDeAficion == Modo.completo && opciones.realismo.activo(Sistema.comunidades);
  bool get _conRumores => opciones.realismo.activo(Sistema.rumores);

  /// La de esta partida. La primera vez que hace falta, se llena.
  LaAficion get laAficion {
    if (aficion.vacia && mundo.isNotEmpty) _llenar();
    return aficion;
  }

  /// Lo que piensan de quien pelea: tú, o el pupilo al que entrenas.
  TuAficion get tuAficion =>
      laAficion.gente[idDe(currentFighter)] ??= TuAficion(desde: mesDeHoy, fidelidad: 44 + (currentFighter.charisma - 60) * 0.15);

  Map<Publico, double> get quienesTeSiguen {
    final f = currentFighter;
    final e = escaparate;
    return repartoDe(
      seguidores: f.socialMediaFollowers,
      fidelidad: tuAficion.fidelidad,
      campeon: e.puesto == 0,
      puesto: e.puesto,
      prestigio: e.prestigio,
      finales: e.finales,
      carisma: f.charisma,
      bronca: calorDeRivalidad.values.fold(0, max),
      legado: f.legacyScore,
      prestigioDelGimnasio: tuCasa?.hoy.round() ?? 30,
    );
  }

  int get tusFieles => fielesDe(currentFighter.socialMediaFollowers, tuAficion.fidelidad);

  /// Los que siguen a cualquiera: lo mismo que a ti te correspondería.
  int seguidoresDe(Fighter f) {
    if (identical(f, currentFighter)) return f.socialMediaFollowers;
    final int p = _liga(ligaDeEtiqueta(f.leagueTag))?.prestige ?? 10;
    final double puesto = f.rank == 0 ? 4 + 11 * p / 100 : f.rank <= 5 ? 1.5 + 3.5 * p / 100 : f.rank <= 15 ? 1.2 + 1.3 * p / 100 : 1;
    return (1200 * exp(p * 0.044) * puesto * (1 + 0.03 * min(f.wins, 30)) * (0.5 + f.charisma / 80) * (1 + 0.15 * min(f.titleWins, 6))).round();
  }

  Pena? penaDe(Fighter f) => laAficion.de(TipoDePena.persona, '${idDe(f)}');

  /// Cómo se llama. Las que se quedaron con lo de antes lo llevan en el nombre.
  String nombreDeLaPena(Pena p) {
    if (p.tipo == TipoDePena.persona) {
      final int id = int.tryParse(p.clave) ?? 0;
      final String entero = nombreDeId(id);
      final String n = apellidoDe(entero);
      // De quien ya no queda ni el nombre, sin él: «La grada de » no es nada.
      if (n.isEmpty) return p.deAntes ? 'Los de antes' : 'Los de siempre';
      if (p.deAntes) return 'Los de antes, $n';
      if (p.nombre >= 100) {
        final String apodo = currentFighter.nickname.isEmpty ? n : currentFighter.nickname;
        return switch (p.nombre) {
          100 => 'Los del $apodo',
          101 => 'Barrio $n',
          _ => 'La Lona de $n',
        };
      }
      return switch (p.nombre % 5) {
        0 => 'Peña $n',
        1 => 'La grada de $n',
        2 => 'Familia $n',
        3 => 'Fondo $n',
        _ => 'Los de $n',
      };
    }
    return switch (p.tipo) {
      TipoDePena.gimnasio => 'Los del ${(gimnasiosDelMundo.casas[p.clave]?.nombre ?? p.clave).split(' (').first}',
      TipoDePena.promotora => 'Fieles a ${_liga(p.clave)?.siglas ?? p.clave}',
      TipoDePena.pais => p.nombre.isEven ? 'Marea de ${p.clave}' : 'Los de ${p.clave}',
      _ => 'Peña del ${kPesosDePena[p.clave] ?? p.clave}',
    };
  }

  // ── EL PRIMER DÍA ─────────────────────────────────────────────────────────

  Pena _nace(TipoDePena t, String clave, Random r, {required double gente, double? fiel, int nacio = 0, Fighter? f, int? desde, bool deAntes = false}) {
    final (Publico, Publico) alma = switch (t) {
      TipoDePena.persona => _almaDe(f),
      TipoDePena.gimnasio => (Publico.gimnasio, Publico.analitico),
      TipoDePena.promotora => (Publico.espectaculo, Publico.casual),
      TipoDePena.pais => (Publico.tierra, Publico.fiel),
      TipoDePena.peso => (Publico.analitico, Publico.deportivo),
    };
    final Pena p = Pena(aficion.siguiente++, t, clave,
        nombre: r.nextInt(10),
        desde: desde ?? mesDeHoy,
        gente: gente,
        fiel: fiel ?? 40 + r.nextInt(25).toDouble(),
        alma: alma.$1,
        alma2: alma.$2,
        costumbre: r.nextInt(kCostumbres.length),
        viejos: desde == null ? 4 : 25,
        nacio: nacio,
        deAntes: deAntes);
    aficion.penas[p.id] = p;
    if (nacio > 0) p.cuentan.add(nacio);
    return p;
  }

  (Publico, Publico) _almaDe(Fighter? f) {
    if (f == null) return (Publico.fiel, Publico.historico);
    final double finales = (f.kos + f.subs) / max(1, f.wins);
    final Publico a = finales > 0.72 ? Publico.espectaculo : f.charisma >= 84 ? Publico.polemico : f.fightIq >= 88 ? Publico.analitico : Publico.deportivo;
    return (a, f.rank == 0 ? Publico.moda : Publico.tierra);
  }

  double _genteQueTocaA(Fighter f, double fiel) => fielesDe(seguidoresDe(f), fiel).toDouble();

  void _llenar() {
    aficion.semilla = tecnicos.semilla == 0 ? 1 + nombresOcupados.length * 6007 : tecnicos.semilla;
    aficion.ultimoHecho = archivo.hechos.lastOrNull?.id ?? 0;
    aficion.ultimaDecision = mesDeHoy;
    final Random r = Random(aficion.semilla ^ 0x51c3);
    final List<Fighter> arriba = [
      for (final f in mundo)
        if (f.rank <= 1 && (_liga(ligaDeEtiqueta(f.leagueTag))?.prestige ?? 0) >= 75) f,
    ]..sort((a, b) => seguidoresDe(b).compareTo(seguidoresDe(a)));
    for (final f in arriba.take(22)) {
      final double fiel = 38 + r.nextInt(38).toDouble();
      _nace(TipoDePena.persona, '${idDe(f)}', r, gente: _genteQueTocaA(f, fiel), fiel: fiel, f: f, desde: mesDeHoy - 6 - r.nextInt(70));
    }
    for (final l in availableLeagues.where((l) => l.prestige >= kPrestigioConPena && ligaActiva(l) && l.acronym != 'DWC')) {
      _nace(TipoDePena.promotora, l.acronym, r, gente: 40 * exp(l.prestige * 0.07), desde: mesDeHoy - 40 - r.nextInt(120));
    }
    final Map<String, int> paises = {};
    for (final f in mundo) {
      if (f.rank <= 15 && (_liga(ligaDeEtiqueta(f.leagueTag))?.prestige ?? 0) >= 60) paises[paisDe(f)] = (paises[paisDe(f)] ?? 0) + 1;
    }
    for (final e in (paises.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).take(8)) {
      _nace(TipoDePena.pais, e.key, r, gente: 1500.0 * e.value, fiel: 60 + r.nextInt(20).toDouble(), desde: mesDeHoy - 60 - r.nextInt(120));
    }
    for (final g in (gimnasiosDelMundo.casas.values.where((g) => g.abierto).toList()..sort((a, b) => b.hoy.compareTo(a.hoy))).take(5)) {
      _nace(TipoDePena.gimnasio, g.clave, r, gente: _genteDelGimnasio(g), fiel: 62, desde: mesDeHoy - 30 - r.nextInt(120));
    }
    for (final w in kPesosDePena.keys.take(2)) {
      _nace(TipoDePena.peso, w, r, gente: 2500 + r.nextInt(2500).toDouble(), fiel: 55, desde: mesDeHoy - 50);
    }
  }

  double _genteDelGimnasio(GimnasioVivo g) => pow(g.hoy, 2) * 0.9;

  // ── EL MES ────────────────────────────────────────────────────────────────

  void mesDeLaAficion() {
    if (modoDeAficion == Modo.apagado || mundo.isEmpty) return;
    laAficion;
    final Random r = Random(aficion.semilla ^ (mesDeHoy * 4793));
    final TuAficion t = tuAficion;
    final int desdeUltima = currentFighter.history.isEmpty ? 99 : mesDeHoy - (currentFighter.history.first.ano * 12 + currentFighter.history.first.mes - 1);
    t.unMes(activo: desdeUltima <= 12 && !isRetired);
    _loQueHaPasado(r);
    if (_conPenas) {
      _lasPenas(r);
      _tuPena(r);
      if (mesDeHoy % 12 == 5) _unAnoMas(r);
      _aniversarios(r);
    }
    if (_conRumores) _losRumores(r);
    _elMesContigo(r);
  }

  /// Lo nuevo del archivo, mirado desde la grada.
  void _loQueHaPasado(Random r) {
    final int tu = tuId;
    final List<Hecho> nuevos = [];
    for (final h in archivo.hechos.reversed) {
      if (h.id <= aficion.ultimoHecho) break;
      nuevos.add(h);
    }
    if (nuevos.isEmpty) return;
    aficion.ultimoHecho = nuevos.first.id;
    for (final h in nuevos.reversed) {
      if (!entrenando && h.quien.firstOrNull == tu) _loTuyo(h);
      if (_conPenas) _loDelMundo(h, r);
    }
  }

  /// Lo que haces fuera de la jaula. La pelea se cuenta en [trasPelearParaLosTuyos].
  void _loTuyo(Hecho h) {
    final LoQuePaso? x = switch (h.tipo) {
      TipoDeHecho.provocacion => const LoQuePaso(Suceso.bronca),
      TipoDeHecho.respeto => const LoQuePaso(Suceso.nobleza),
      TipoDeHecho.ayuda => const LoQuePaso(Suceso.gesto),
      TipoDeHecho.desplante => const LoQuePaso(Suceso.desplante),
      TipoDeHecho.gimnasio => const LoQuePaso(Suceso.otroGimnasio),
      TipoDeHecho.fichaje => const LoQuePaso(Suceso.otraPromotora),
      TipoDeHecho.retirada => const LoQuePaso(Suceso.seRetira),
      _ => null,
    };
    if (x == null) return;
    // Lo que se ve en público pesa; lo demás se sabe a medias.
    tuAficion.siente(x, k: switch (h.tipo) {
      TipoDeHecho.gimnasio || TipoDeHecho.fichaje || TipoDeHecho.retirada => 1,
      TipoDeHecho.provocacion => 0.7,
      _ => 0.35,
    });
  }

  void _loDelMundo(Hecho h, Random r) {
    Pena? de(int i) => i < h.quien.length ? aficion.de(TipoDePena.persona, '${h.quien[i]}') : null;
    switch (h.tipo) {
      case TipoDeHecho.titulo:
        final Fighter? c = persona(h.quien.firstOrNull ?? 0);
        final int p = _liga(h.org)?.prestige ?? 0;
        if (c == null) return;
        Pena? suya = de(0);
        // El de la UFA siempre junta a gente; en las demás, el que cae bien.
        if (suya == null && !identical(c, currentFighter) && p >= 75 && (h.org == 'UFA' || r.nextInt(100) < 20 + (c.charisma - 60))) {
          final double fiel = 34 + r.nextInt(30).toDouble();
          suya = _nace(TipoDePena.persona, '${idDe(c)}', r, gente: _genteQueTocaA(c, fiel) * 0.5, fiel: fiel, nacio: h.id, f: c);
          aficion.apuntar(mesDeHoy, Movida.nace, suya.id);
        }
        if (suya == null) return;
        suya
          ..fiel = min(97, suya.fiel + 2)
          ..gente *= 1.12;
        _loCuentan(suya, h);
        final Pena? otra = de(1);
        if (otra != null) _sePican(suya, otra, 20 + r.nextInt(14));
      case TipoDeHecho.retirada:
        final Pena? p = de(0);
        if (p == null || p.recuerdo) return;
        p
          ..recuerdo = true
          ..viejos = min(95, p.viejos + 12)
          ..fiel = min(97, p.fiel + 7);
        _loCuentan(p, h);
        aficion.apuntar(mesDeHoy, Movida.sigueSinEl, p.id);
      case TipoDeHecho.fichaje:
        final Pena? p = de(0);
        if (p == null) return;
        p.fiel = max(10, p.fiel - 3);
        if (p.gente > 1500 && r.nextInt(100) < 24) _separte(p, r);
      case TipoDeHecho.provocacion:
        final Pena? a = de(0), b = de(1);
        if (a != null && b != null) _sePican(a, b, 16);
      case TipoDeHecho.respeto:
        final Pena? a = de(0), b = de(1);
        if (a != null && b != null) _sePican(a, b, -16);
      case TipoDeHecho.organizacion:
        final Pena? p = aficion.de(TipoDePena.promotora, h.org);
        if (p == null) return;
        if (h.datos['que'] case 'quiebra' || 'fusion') {
          p.recuerdo = true;
          _loCuentan(p, h);
          aficion.apuntar(mesDeHoy, Movida.sigueSinEl, p.id);
        } else if (h.datos['que'] == 'relanzamiento') {
          p
            ..recuerdo = false
            ..gente *= 1.4;
        }
      default:
        break;
    }
  }

  void _loCuentan(Pena p, Hecho h) {
    p.cuentan
      ..remove(h.id)
      ..insert(0, h.id);
    if (p.cuentan.length > 6) p.cuentan.removeLast();
  }

  void _sePican(Pena a, Pena b, int n) {
    final int antes = a.con[b.id] ?? 0;
    a.contra(b.id, n);
    b.contra(a.id, n);
    final int hoy = a.con[b.id] ?? 0;
    if (antes < kCalorDePenas && hoy >= kCalorDePenas) aficion.apuntar(mesDeHoy, Movida.seEnfrentan, a.id, b.id);
    if (antes >= 15 && hoy <= 0) aficion.apuntar(mesDeHoy, Movida.hacenLasPaces, a.id, b.id);
  }

  /// Unos se quedan con cómo era antes.
  Pena? _separte(Pena p, Random r) {
    if (aficion.penas.values.any((x) => x.deAntes && x.clave == p.clave)) return null;
    final double cuantos = p.gente * (0.15 + r.nextDouble() * 0.2);
    p.gente -= cuantos;
    final Pena n = _nace(p.tipo, p.clave, r, gente: cuantos, fiel: 72, deAntes: true)..viejos = 60;
    n.alma = Publico.historico;
    _sePican(p, n, 34);
    aficion.apuntar(mesDeHoy, Movida.seParte, p.id, n.id);
    return n;
  }

  void _lasPenas(Random r) {
    for (final p in aficion.penas.values.toList()) {
      // Lo que toca, según a quién siguen y cómo le va.
      final Fighter? f = p.tipo == TipoDePena.persona ? persona(int.tryParse(p.clave) ?? 0) : null;
      if (p.tipo == TipoDePena.persona && f == null && !p.recuerdo) p.recuerdo = true;
      final GimnasioVivo? g = p.tipo == TipoDePena.gimnasio ? gimnasiosDelMundo.casas[p.clave] : null;
      if (g != null && !g.abierto) p.recuerdo = true;
      if (p.recuerdo || p.deAntes) {
        // Sin su referente se van yendo, pero los que quedan ya no se van.
        p
          ..gente *= p.fiel >= 75 ? 0.9935 : 0.988
          ..viejos = min(98, p.viejos + 0.25);
      } else {
        final double toca = switch (p.tipo) {
          TipoDePena.persona => _genteQueTocaA(f!, p.fiel),
          TipoDePena.gimnasio => g == null ? p.gente : _genteDelGimnasio(g),
          TipoDePena.promotora => 40 * exp((promotoras.casas[p.clave]?.publico ?? _liga(p.clave)?.prestige ?? 50) * 0.07),
          _ => p.gente,
        };
        p
          ..gente += (toca - p.gente) * 0.05
          ..viejos += ((mesDeHoy - p.desde) / 12 * 3.2 - p.viejos).clamp(-1, 1) * 0.2;
        if (f != null) {
          final int mal = f.history.takeWhile((h) => h.result == 'L').length;
          p.fiel = (p.fiel + (mal >= 3 ? -0.5 : 0.08)).clamp(12, 97);
        }
      }
      for (final o in p.con.keys.toList()) {
        if (!aficion.penas.containsKey(o)) {
          p.con.remove(o);
        } else if (mesDeHoy % 3 == 0) {
          p.contra(o, -p.con[o]!.sign);
        }
      }
      if (p.gente < 90 && p.clave != '${idDe(currentFighter)}') _seApaga(p);
    }
    // Más no caben: se apagan, o se juntan con las de su país, las que ya casi
    // no quedan. Las recién nacidas tienen un año para demostrar algo.
    for (final (bool recuerdo, int tope) in const [(false, kPenasDePersona), (true, kPenasDeRecuerdo)]) {
      final l = [
        for (final p in aficion.penas.values)
          if (p.tipo == TipoDePena.persona && (p.recuerdo || p.deAntes) == recuerdo && p.clave != '${idDe(currentFighter)}') p,
      ]..sort((a, b) => (a.gente * a.fiel).compareTo(b.gente * b.fiel));
      int sobran = l.length - tope;
      for (final p in l) {
        if (sobran-- <= 0) break;
        if (!recuerdo && mesDeHoy - p.desde < 12) continue;
        _seJuntaConLosSuyos(p);
      }
    }
  }

  void _seJuntaConLosSuyos(Pena p) {
    final int id = int.tryParse(p.clave) ?? 0;
    final Fighter? f = persona(id);
    final Pena? casa = aficion.de(TipoDePena.pais, f == null ? archivo.fichas[id]?.pais ?? '' : paisDe(f));
    if (casa == null) return _seApaga(p);
    casa
      ..gente += p.gente * 0.5
      ..viejos = min(95, casa.viejos + (p.recuerdo ? 2 : 0));
    if (p.cuentan.isNotEmpty) {
      casa.cuentan.insert(0, p.cuentan.first);
      if (casa.cuentan.length > 6) casa.cuentan.removeLast();
    }
    aficion
      ..apagadas[p.id] = nombreDeLaPena(p)
      ..penas.remove(p.id)
      ..apuntar(mesDeHoy, Movida.seUne, p.id, casa.id);
  }

  void _seApaga(Pena p) {
    aficion
      ..apagadas[p.id] = nombreDeLaPena(p)
      ..penas.remove(p.id)
      ..apuntar(mesDeHoy, Movida.seApaga, p.id);
  }

  /// Una vez al año: los que se comparan se pican, y donde sale una generación
  /// buena, nace una marea.
  void _unAnoMas(Random r) {
    // Los dos mejores de un peso, o el de ahora y el de antes: no hay cena de
    // aficionados sin esa discusión.
    final Map<String, List<Pena>> porPeso = {};
    for (final p in aficion.penas.values.where((p) => p.tipo == TipoDePena.persona && !p.deAntes)) {
      final int id = int.tryParse(p.clave) ?? 0;
      final String peso = persona(id)?.weightClass ?? archivo.fichas[id]?.peso ?? '';
      if (peso.isNotEmpty) (porPeso[peso] ??= []).add(p);
    }
    for (final l in porPeso.values) {
      if (l.length < 2 || r.nextInt(100) >= 60) continue;
      l.sort((a, b) => b.gente.compareTo(a.gente));
      final Pena a = l.first, b = l[1 + r.nextInt(min(3, l.length - 1))];
      // Con el que ya no pelea, la discusión acaba muchas veces en respeto.
      _sePican(a, b, (a.recuerdo || b.recuerdo) && r.nextBool() ? -22 : 24 + r.nextInt(18));
    }
    final Map<String, int> paises = {};
    for (final f in mundo) {
      if (f.rank <= 10 && (_liga(ligaDeEtiqueta(f.leagueTag))?.prestige ?? 0) >= 75) paises[paisDe(f)] = (paises[paisDe(f)] ?? 0) + 1;
    }
    for (final p in aficion.penas.values) {
      if (p.tipo == TipoDePena.pais) p.gente += (1500.0 * (paises[p.clave] ?? 0) + p.gente * 0.4 - p.gente) * 0.3;
    }
    for (final e in paises.entries) {
      if (e.value < 5 || aficion.de(TipoDePena.pais, e.key) != null) continue;
      aficion.apuntar(mesDeHoy, Movida.nace, _nace(TipoDePena.pais, e.key, r, gente: 700.0 * e.value, fiel: 60).id);
      break;
    }
  }

  /// La tuya: nace cuando hay unos cuantos que irían contigo a donde fuera.
  void _tuPena(Random r) {
    final f = currentFighter;
    final TuAficion t = tuAficion;
    Pena? p = penaDe(f);
    if (p == null) {
      if (!isProfessional || isRetired || f.wins < 3 || t.fidelidad < 47 || tusFieles < 18) return;
      p = _nace(TipoDePena.persona, '${idDe(f)}', r,
          gente: tusFieles.toDouble(), fiel: t.fidelidad, f: f, nacio: archivo.de(idDe(f)).where((h) => h.tipo == TipoDeHecho.pelea).lastOrNull?.id ?? 0);
      p.alma = _losMasTuyos;
      aficion.apuntar(mesDeHoy, Movida.nace, p.id);
      if (peleasTu) alBuzon(nombreDeLaPena(p), 'Somos ${tusFieles} y ya tenemos pancarta. Avisa de cuándo peleas.', tipo: 'aficion');
      return;
    }
    if (isRetired) p.recuerdo = true;
    p
      ..fiel = t.fidelidad
      ..gente += (tusFieles - p.gente) * 0.25;
    if (peleasTu && mesDeHoy % 12 == 0) p.alma = _losMasTuyos;
  }

  Publico get _losMasTuyos => (quienesTeSiguen.entries.toList()
        ..sort((a, b) => (b.value * tuAficion.de(b.key)).compareTo(a.value * tuAficion.de(a.key))))
      .first
      .key;

  /// Lo que se recuerda sin que nadie lo pida.
  void _aniversarios(Random r) {
    if (r.nextInt(100) >= 45) return;
    for (final (int anos, int minimo) in const [(5, 4), (10, 4), (20, 5)]) {
      final Hecho? h = archivo.hechos
          .where((h) => h.cuando == mesDeHoy - anos * 12 && h.importancia >= minimo && h.tipo == TipoDeHecho.titulo && h.quien.isNotEmpty)
          .firstOrNull;
      if (h == null) continue;
      final Pena? p = aficion.de(TipoDePena.persona, '${h.quien.first}') ?? aficion.de(TipoDePena.promotora, h.org);
      if (p == null) continue;
      _dice(p, 'Hace $anos años, ${nombreDeId(h.quien.first)} salió de la jaula con el cinturón de ${_liga(h.org)?.siglas ?? h.org}. Yo estaba.');
      return;
    }
  }

  void _dice(Pena p, String texto) {
    final String n = nombreDeLaPena(p);
    enRedes(autor: n, arroba: '@${n.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '')}', texto: texto, seguidores: max(300, p.gente.round()));
  }

  // ── TUS PELEAS ────────────────────────────────────────────────────────────

  /// Lo que se pican las dos gradas en la pelea firmada, de 0 a 100.
  int picadosCon(Fighter rival) {
    if (modoDeAficion == Modo.apagado) return 0;
    final Pena? mia = penaDe(currentFighter), suya = penaDe(rival);
    final int entre = mia == null || suya == null ? 0 : mia.con[suya.id] ?? 0;
    return max(entre, (calorCon(rival.name) * 0.7).round()).clamp(0, 100);
  }

  /// Por cuánto multiplican la taquilla.
  double enLaTaquilla(String rival) {
    if (modoDeAficion == Modo.apagado) return 1;
    final Fighter? el = delMundo(rival);
    return pesoEnTaquilla(tuAficion.fidelidad, picados: el == null ? 0 : picadosCon(el));
  }

  double get paraLasMarcas =>
      modoDeAficion == Modo.apagado ? 1 : pesoParaLasMarcas(tuAficion.fidelidad, tuAficion.conjunto(quienesTeSiguen));

  /// Los que se van tras una derrota.
  double get seVanSiPierdes => modoDeAficion == Modo.apagado ? 0.015 : seVanConUnaDerrota(tuAficion.fidelidad, conHonor: false);

  /// En campo neutral, los que viajan contigo pueden hacer que juegues en casa.
  bool llenasTuLaGrada(Fighter rival) {
    if (modoDeAficion == Modo.apagado || tuAficion.fidelidad < 74) return false;
    return tusFieles > 400 && tusFieles > 3 * (penaDe(rival)?.gente ?? _genteQueTocaA(rival, 46));
  }

  /// La grada, después de tu pelea. [resultado]: 'W', 'L' o 'D'.
  void trasPelearParaLosTuyos({
    required String rival,
    required String resultado,
    required double nota,
    required bool finalizo,
    required bool titulo,
  }) {
    if (modoDeAficion == Modo.apagado || resultado == 'NC') return;
    final TuAficion t = tuAficion;
    final Fighter? el = delMundo(rival);
    final int nivel = currentFighter.mediaGeneral - (el?.mediaGeneral ?? currentFighter.mediaGeneral);
    final LoQuePaso x = LoQuePaso(
      switch (resultado) { 'W' => Suceso.victoria, 'L' => Suceso.derrota, _ => Suceso.empate },
      nota: nota,
      finalizo: finalizo,
      sorpresa: resultado == 'W' ? nivel <= -5 : nivel >= 6,
    );
    t.siente(x);
    if (titulo && resultado == 'W') t.siente(const LoQuePaso(Suceso.cinturon));
    final Hecho? h = archivo.de(idDe(currentFighter)).where((h) => h.tipo == TipoDeHecho.pelea).lastOrNull;
    if (h != null && (titulo || x.sorpresa || nota >= 8.2 || (x.conHonor && nota >= 6.2))) {
      t.cuentan.insert(0, h.id);
      if (t.cuentan.length > 8) t.cuentan.removeLast();
    }
    if (aficion.prometido) {
      aficion.prometido = false;
      final bool cumple = finalizo && resultado == 'W' || nota >= 7.2;
      t.siente(LoQuePaso(cumple ? Suceso.promesaCumplida : Suceso.mentira), k: cumple ? 1 : 0.7);
      alBuzon('La grada', cumple ? 'Prometiste una guerra. Hay gente que no ha podido dormir.' : 'Prometiste una guerra. Se han ido antes del último asalto.', tipo: 'aficion');
    }
    if (!entrenando) {
      // Pitan esta noche o no pitan: la de hace dos peleas ya no cuenta. Y otra
      // vez la misma escena, solo pasados dos años.
      final bool hacePoco = aficion.hechas.any((h) => h.startsWith('pitos.') && mesDeHoy - (int.tryParse(h.substring(6)) ?? 0) < 24);
      if (x.aburrida && !hacePoco) {
        aficion.hechas.add('pitan');
      } else {
        aficion.hechas.remove('pitan');
      }
      if (aficion.hechas.remove('fila.si')) {
        mensajeDe('Evaristo', resultado == 'W' ? 'He llegado a casa sin voz. No me he sentado ni un minuto.' : 'Perdiste y me dio igual. Te vi.');
      }
    }
    if (!_conPenas) return;
    final Pena? mia = penaDe(currentFighter), suya = el == null ? null : penaDe(el);
    if (mia != null && suya != null) _sePican(mia, suya, x.conHonor || nota >= 7.5 && !finalizo ? -9 : 12);
    // Quien más lo ha sentido, lo dice.
    final List<Publico> hablan = [...Publico.values]..sort((a, b) => loQueSiente(b, x).abs().compareTo(loQueSiente(a, x).abs()));
    final Random r = nuevoAzar();
    final Publico p = hablan[r.nextInt(3)];
    final String frase = loQueGritan(p, loQueSiente(p, x) >= 0, apellidoDe(currentFighter.name), r);
    if (mia != null) _dice(mia, frase);
  }

  /// No das el peso, y se entera todo el mundo.
  void noDisteElPeso() {
    if (modoDeAficion != Modo.apagado) tuAficion.siente(const LoQuePaso(Suceso.noDaElPeso));
  }

  // ── LOS RUMORES ───────────────────────────────────────────────────────────

  String textoDelRumor(Rumor x) {
    final String quien = switch (x.tipo) {
      TipoDeRumor.seRetira || TipoDeRumor.ficha => nombreDeId(int.tryParse(x.de) ?? 0),
      TipoDeRumor.cierra || TipoDeRumor.laCompran => _liga(x.de)?.name ?? x.de,
      TipoDeRumor.gimnasioCierra || TipoDeRumor.dejasTuGimnasio => (gimnasiosDelMundo.casas[x.de]?.nombre ?? x.de).split(' (').first,
      TipoDeRumor.teVas => currentFighter.name,
    };
    final String a = _liga(x.a)?.siglas ?? x.a;
    return switch (x.tipo) {
      TipoDeRumor.seRetira => '$quien lo deja antes de un año.',
      TipoDeRumor.cierra => '$quien no llega a final de año.',
      TipoDeRumor.laCompran => 'Alguien está comprando $quien.',
      TipoDeRumor.gimnasioCierra => 'En $quien ya están vendiendo los sacos.',
      TipoDeRumor.ficha => '$quien tiene firmado con $a.',
      TipoDeRumor.teVas => '$quien se va a $a. Está hecho.',
      TipoDeRumor.dejasTuGimnasio => '${currentFighter.name} entrena a escondidas en $quien.',
    };
  }

  /// Lo que dice la realidad: verdad, mentira, o todavía nada (null).
  bool? _yaSeSabe(Rumor x) {
    final bool si = switch (x.tipo) {
      TipoDeRumor.seRetira => persona(int.tryParse(x.de) ?? 0) == null,
      TipoDeRumor.cierra => !ligaActiva(_liga(x.de)!),
      TipoDeRumor.laCompran => _paso(x, const {'fondo', 'dueno', 'fusion'}),
      TipoDeRumor.gimnasioCierra => !(gimnasiosDelMundo.casas[x.de]?.abierto ?? false),
      TipoDeRumor.ficha => ligaDeEtiqueta(persona(int.tryParse(x.de) ?? 0)?.leagueTag ?? '') == x.a,
      TipoDeRumor.teVas => currentLeague?.acronym == x.a,
      TipoDeRumor.dejasTuGimnasio => tuCasa?.clave == x.de,
    };
    return si ? true : (mesDeHoy >= x.hasta ? false : null);
  }

  bool _paso(Rumor x, Set<String> que) {
    for (final h in archivo.hechos.reversed) {
      if (h.cuando < x.mes) return false;
      if (h.org == x.de && h.tipo == TipoDeHecho.organizacion && que.contains(h.datos['que'])) return true;
    }
    return false;
  }

  /// Los que ya habían decidido dejarlo, y se supo.
  Set<int> get losQueLoDejan => _conRumores
      ? {
          for (final x in aficion.rumores)
            if (x.tipo == TipoDeRumor.seRetira && aficion.decididos.contains(int.tryParse(x.de) ?? 0)) int.parse(x.de),
        }
      : const {};

  double yaTeniaFirmado(League l, Fighter f) => l.acronym == 'UFA' &&
          aficion.decididos.contains(f.id) && aficion.rumores.any((x) => x.tipo == TipoDeRumor.ficha && x.de == '${f.id}')
      ? 14
      : 0;

  void _losRumores(Random r) {
    for (final x in aficion.rumores.where((x) => x.estado == EstadoDelRumor.enElAire).toList()) {
      final bool? si = _yaSeSabe(x);
      if (si == null) continue;
      x.estado = si ? EstadoDelRumor.eraVerdad : EstadoDelRumor.eraMentira;
      aficion.decididos.remove(int.tryParse(x.de));
      final (int a, int b) = aficion.aciertos[x.fuente] ?? (0, 0);
      aficion.aciertos[x.fuente] = si ? (a + 1, b) : (a, b + 1);
      if (!x.tuyo || !peleasTu) continue;
      if (x.respuesta == RespuestaAlRumor.loNiegas && si) {
        tuAficion.siente(const LoQuePaso(Suceso.mentira));
        gestoAnte(Mirada.medios, -7);
        alBuzon('Redes', 'Tu «no es verdad» lleva todo el día dando vueltas, con la foto de la firma al lado.', tipo: 'aficion');
      } else if (x.respuesta == RespuestaAlRumor.juegas && !si) {
        tuAficion.siente(const LoQuePaso(Suceso.desplante), k: 0.5);
        alBuzon('Redes', 'No te ibas a ninguna parte. Los que te creyeron no se ríen.', tipo: 'aficion');
      }
    }
    while (aficion.rumores.length > 24) {
      aficion.rumores.removeLast();
    }
    final int vivos = aficion.rumores.where((x) => x.estado == EstadoDelRumor.enElAire).length;
    if (vivos >= 5 || r.nextInt(100) >= 26) return;
    final Rumor? x = _unRumor(r);
    if (x == null) return;
    aficion.rumores.insert(0, x);
    if (x.tuyo) {
      if (pendingEvent == null && fuera == null) traer(_loQueDicenDeTi(x));
    } else {
      final Pena? p = aficion.penas.values.where((p) => !p.recuerdo && p.clave != '${idDe(currentFighter)}').elementAtOrNull(r.nextInt(max(1, aficion.penas.length - 4)));
      if (p != null) _dice(p, '${kFuentes[x.fuente].$1}: ${textoDelRumor(x)}');
    }
  }

  /// Uno nuevo. Si la fuente es de fiar, casi siempre hay algo detrás.
  Rumor? _unRumor(Random r) {
    final int fuente = r.nextInt(kFuentes.length);
    final bool algo = r.nextInt(100) < kFuentes[fuente].$2;
    Rumor nuevo(TipoDeRumor t, String de, {String a = '', int meses = 12}) =>
        Rumor(t, de, a: a, mes: mesDeHoy, hasta: mesDeHoy + meses, fuente: fuente);
    T? una<T>(Iterable<T> l) => l.isEmpty ? null : l.elementAt(r.nextInt(l.length));
    bool ya(String de) => aficion.rumores.any((x) => x.de == de && mesDeHoy - x.mes < 30);
    final bool tuyoHaceNada = aficion.rumores.any((x) => x.tuyo && mesDeHoy - x.mes < 20);
    int decidido(Fighter f) {
      if (algo) aficion.decididos.add(idDe(f));
      return idDe(f);
    }

    final List<TipoDeRumor> l = [
      ...TipoDeRumor.values.where((t) => t != TipoDeRumor.teVas && t != TipoDeRumor.dejasTuGimnasio),
      if (!tuyoHaceNada && peleasTu && isProfessional && currentLeague != null) TipoDeRumor.teVas,
      if (!tuyoHaceNada && peleasTu && playerGym == null && tuCasa != null) TipoDeRumor.dejasTuGimnasio,
    ]..shuffle(r);
    // Quien sabe algo, casi siempre es de alguien que ya lo ha decidido.
    if (algo && r.nextInt(100) < 70) {
      l.sort((a, b) => (a == TipoDeRumor.seRetira || a == TipoDeRumor.ficha ? 0 : 1).compareTo(b == TipoDeRumor.seRetira || b == TipoDeRumor.ficha ? 0 : 1));
    }
    final List<Fighter> famosos = [
      for (final p in aficion.penas.values)
        if (p.tipo == TipoDePena.persona && !p.recuerdo && p.clave != '${idDe(currentFighter)}' && !ya(p.clave)) ?persona(int.tryParse(p.clave) ?? 0),
    ];
    for (final t in l) {
      switch (t) {
        case TipoDeRumor.seRetira:
          final Fighter? f = una(famosos.where((f) => algo ? f.age >= 36 && f.rank != 0 : f.age < 34));
          if (f != null) return nuevo(t, '${decidido(f)}');
        case TipoDeRumor.ficha:
          final Fighter? f = una(mundo.where((f) =>
              f.rank == 0 && f.age <= 32 && ligaDeEtiqueta(f.leagueTag) != 'UFA' &&
              ((_liga(ligaDeEtiqueta(f.leagueTag))?.prestige ?? 0) >= 45) && (algo ? f.winStreak >= 4 : f.winStreak < 3) && !ya('${idDe(f)}')));
          if (f != null) return nuevo(t, '${decidido(f)}', a: 'UFA', meses: 14);
        case TipoDeRumor.cierra || TipoDeRumor.laCompran:
          if (modoDePromotoras == Modo.apagado) continue;
          final PromotoraViva? p = una(promotorasDelMundo.casas.values.where((p) {
            final League? l = _liga(p.clave);
            if (l == null || !ligaActiva(l) || l.prestige < 40 || ya(p.clave) || l.acronym == 'UFA') return false;
            final int s = saludDe(p).index;
            return algo ? s == SaludDeLiga.enLasUltimas.index && p.rojos >= 6 : s <= SaludDeLiga.justa.index;
          }));
          if (p != null) return nuevo(t, p.clave, meses: 16);
        case TipoDeRumor.gimnasioCierra:
          final GimnasioVivo? g = una(gimnasiosDelMundo.casas.values.where((g) => g.abierto && !ya(g.clave) && (algo ? g.enApuros : !g.enApuros)));
          if (g != null) return nuevo(t, g.clave, meses: 16);
        case TipoDeRumor.teVas:
          final String? palabra = promotoras.palabra?.$1;
          final League? x = algo && palabra != null
              ? _liga(palabra)
              : una(availableLeagues.where((l) =>
                  ligaActiva(l) && l.acronym != 'DWC' && l.acronym != 'IMAF' && l.acronym != currentLeague!.acronym && (l.prestige - currentLeague!.prestige).abs() <= 22 && l.prestige >= 30));
          if (x != null && !ya('tu')) return nuevo(t, 'tu', a: x.acronym);
        case TipoDeRumor.dejasTuGimnasio:
          final GimnasioVivo? g = una(gimnasiosDelMundo.casas.values.where((g) => g.abierto && g.clave != tuCasa!.clave && g.hoy >= tuCasa!.hoy && !ya(g.clave)));
          if (g != null) return nuevo(t, g.clave);
      }
    }
    return null;
  }

  RandomEvent _loQueDicenDeTi(Rumor x) {
    final bool liga = x.tipo == TipoDeRumor.teVas;
    return RandomEvent(
      'Lo has leído tú también',
      '«${textoDelRumor(x)}»\n${kFuentes[x.fuente].$1}. Tienes cuarenta llamadas perdidas y son las nueve de la mañana.',
      'Negarlo con tu nombre',
      'No decir nada',
      (m) {
        x.respuesta = RespuestaAlRumor.loNiegas;
        m._contentos(liga ? 5 : 0);
        m.tuAficion.siente(const LoQuePaso(Suceso.gesto), k: 0.4);
        return 'Grabas once segundos en el coche. «No es verdad».\nAhora más vale que no lo sea.';
      },
      (m) {
        x.respuesta = RespuestaAlRumor.callas;
        m._contentos(liga ? -5 : 0);
        m.gestoAnte(Mirada.medios, 2);
        return liga && !m.viveDeOtroDeporte && m.currentLeague != null ? 'Cenas con el teléfono boca abajo.\nEn ${m.currentLeague?.siglas ?? ''} se fijan en que no has dicho que no.' : 'Entrenas como cualquier día. Nadie pregunta, y se nota que nadie pregunta.';
      },
      optionC: 'Subir una foto de una maleta',
      onOptionC: (m) {
        x.respuesta = RespuestaAlRumor.juegas;
        final int n = m.currentFighter.gainFollowers(2600);
        m._contentos(liga ? -9 : 0);
        m.tuAficion.siente(const LoQuePaso(Suceso.bronca), k: 0.8);
        if (!liga) m.gestoAnte(Mirada.gimnasio, -5);
        return 'Una maleta, un guiño y nada más. +$n seguidores antes de comer.\n${liga ? 'El que hace los combates te escribe: «Muy gracioso».' : 'En el vestuario, tu taquilla tiene un cartel: «Se alquila».'}';
      },
    );
  }

  // ── LO QUE TE PIDEN ───────────────────────────────────────────────────────

  void _contentos(int n) => promoterSatisfaction = (promoterSatisfaction + n).clamp(0, 100);

  void _elMesContigo(Random r) {
    if (!peleasTu || !isProfessional || isRetired) return;
    if (aficion.hechas.contains('portal.$_mesPasado') && vida.conPareja) {
      aficion.hechas.remove('portal.$_mesPasado');
      vida.tension = min(100, vida.tension + 14);
      mensajeDe(vida.pareja, 'Lleva semanas ahí abajo. ¿Cuándo pensabas decírmelo?');
    }
    if (fuera != null || pendingEvent != null || modoDeAficion != Modo.completo) return;
    final int cada = (kMesesEntrePeticiones / opciones.realismo.factorDeFrecuencia).round();
    final bool pitan = aficion.hechas.contains('pitan');
    if (mesDeHoy - aficion.ultimaDecision < (pitan ? 2 : cada) || (!pitan && r.nextInt(100) >= 28)) return;
    for (final q in [if (pitan) LoQuePiden.pitos, ...[...LoQuePiden.values]..shuffle(r)]) {
      final RandomEvent? e = loQueTePiden(q, r);
      if (e == null) continue;
      aficion.ultimaDecision = mesDeHoy;
      traer(e);
      return;
    }
  }

  int get _mesPasado => mesDeHoy - 2;

  /// Una que solo pasa una vez en la carrera.
  bool _yaPaso(LoQuePiden q) => aficion.hechas.contains(q.name);

  int _cuestaComoATi(double parte, int minimo, int maximo) => redondeaCien((money * parte).clamp(minimo, maximo));

  /// Lo que te piden, o null si hoy no pega.
  RandomEvent? loQueTePiden(LoQuePiden q, Random r) {
    if (_yaPaso(q)) return null;
    final Pena? p = penaDe(currentFighter);
    final sf = scheduledFight;
    final RandomEvent? e = switch (q) {
      LoQuePiden.nombre => p != null && mesDeHoy - p.desde <= 60 ? _elNombre(p) : null,
      LoQuePiden.ultimaFila => currentFighter.history.length >= 8 && sf != null ? _laUltimaFila() : null,
      LoQuePiden.insultos => sf != null && p != null && picadosCon(sf.opponent) >= 22 ? _losInsultos(p, sf.opponent, r) : null,
      LoQuePiden.carta => p != null && _acabasDeCambiar ? _laCarta(p, r) : null,
      LoQuePiden.pitos => aficion.hechas.contains('pitan') && currentFighter.history.firstOrNull?.result == 'W' ? _losPitos() : null,
      LoQuePiden.entradas => sf != null && tiron >= 45 && (currentLeague?.prestige ?? 0) >= 35 && !sf.isKotsFight ? _lasEntradas(sf.basePurse) : null,
      LoQuePiden.leyenda => currentFighter.rank <= 3 && currentLeague != null ? _laLeyenda(r) : null,
      LoQuePiden.portal => currentFighter.socialMediaFollowers >= 30000 ? _elDelPortal(r) : null,
      LoQuePiden.pancarta => p != null && sf == null && currentLeague != null && currentFighter.rank >= 1 && currentFighter.rank <= 5 && tuAficion.fidelidad >= 50 ? _laPancarta(p) : null,
      LoQuePiden.autobus => p != null && sf?.sede != null && sf!.sede!.pais != paisDelJugador ? _elAutobus(p, sf.sede!.ciudad) : null,
    };
    return e;
  }

  bool get _acabasDeCambiar {
    for (final h in archivo.de(tuId).reversed) {
      if (mesDeHoy - h.cuando > 3) return false;
      if (h.quien.firstOrNull == tuId && (h.tipo == TipoDeHecho.gimnasio || h.tipo == TipoDeHecho.fichaje)) return true;
    }
    return false;
  }

  RandomEvent _elNombre(Pena p) {
    String pinta(Manager m, int n, Publico quien) {
      m.aficion.hechas.add(LoQuePiden.nombre.name);
      p.nombre = n;
      m.tuAficion
        ..siente(const LoQuePaso(Suceso.gesto), k: 0.6)
        ..opinan[quien] = min(96, m.tuAficion.de(quien) + 8);
      return 'Lo pintan esa misma noche en una sábana vieja. Se corre la última letra.\nDesde hoy son «${m.nombreDeLaPena(p)}».';
    }

    final String apodo = currentFighter.nickname;
    return RandomEvent(
      'Una sábana y un bote de pintura',
      'Son ${max(12, p.gente.round())}, y llevan viniendo desde que no había que hacer cola. Quieren un nombre y no se ponen de acuerdo.\nTe pasan el bote.',
      apodo.isEmpty ? 'Con mi apellido' : 'Con mi apodo',
      'Con el nombre del barrio',
      (m) => pinta(m, 100, Publico.fiel),
      (m) => pinta(m, 101, Publico.tierra),
      optionC: 'Por el gimnasio donde empecé',
      onOptionC: (m) => pinta(m, 102, Publico.gimnasio),
    );
  }

  RandomEvent _laUltimaFila() {
    final int cuesta = _cuestaComoATi(0.01, 900, 4000);
    return RandomEvent(
      'La última fila',
      'Evaristo tiene setenta y un años y las entradas de todas tus peleas en una caja de galletas. A esta no puede ir: el viaje se le va de precio.\nNo te pide nada. Te lo cuenta su hija.',
      'Pagarle el viaje',
      'Llamarle por teléfono',
      (m) {
        m.aficion.hechas.addAll(['ultimaFila', 'fila.si']);
        m.apuntar('Tu afición', -cuesta);
        m.tuAficion.siente(const LoQuePaso(Suceso.gesto));
        m.asi(Rasgo.generosidad, 4);
        m.gestoAnte(Mirada.aficion, 6);
        return 'Un billete, un hotel y un asiento en la segunda fila: ${enDolares(cuesta)}.\nPregunta si puede llevar la caja.';
      },
      (m) {
        m.aficion.hechas.add('ultimaFila');
        m.tuAficion.siente(const LoQuePaso(Suceso.gesto), k: 0.5);
        m.asi(Rasgo.humildad, 2);
        return 'Habláis veinte minutos y casi todo lo dice él.\nLa noche de la pelea la verá en el bar, con el sonido apagado.';
      },
      optionC: 'No puedes con todos',
      onOptionC: (m) {
        m.aficion.hechas.add('ultimaFila');
        m.tuAficion.siente(const LoQuePaso(Suceso.desplante), k: 0.5);
        m.asi(Rasgo.materialismo, 2);
        return 'Es verdad: no puedes con todos.\nSu hija no vuelve a escribir.';
      },
    );
  }

  RandomEvent _losInsultos(Pena p, Fighter rival, Random r) => RandomEvent(
        'Los tuyos se han pasado',
        '«${nombreDeLaPena(p)}» lleva tres días escribiendo a la familia de ${rival.name}. A su hermana, a su madre.\nUno de ellos te etiqueta. Está orgulloso.',
        'Pararlo delante de todos',
        'Llamarle a él',
        (m) {
          m.tuAficion.siente(const LoQuePaso(Suceso.nobleza));
          final Pena? otros = m._separte(p, r);
          m.calentar(rival.name, -14);
          if (m.penaDe(rival) case final Pena s) m._sePican(p, s, -30);
          m.gestoAnte(Mirada.medios, 6);
          m.recordar(TipoDeHecho.respeto, quien: [m.tuId, m.idDe(rival)], importancia: 3);
          return 'Dices que esos no van contigo. Con nombre y apellidos de la peña.\n${otros == null ? 'Unos cuantos bajan la cabeza. Otros, la pancarta.' : 'Esa noche se parten en dos: «${m.nombreDeLaPena(otros)}» ya tiene su propia cuenta.'}';
        },
        (m) {
          m.calentar(rival.name, -10);
          m.recordar(TipoDeHecho.respeto, quien: [m.tuId, m.idDe(rival)], importancia: 3);
          m.asi(Rasgo.responsabilidad, 3);
          return 'Tarda en cogerlo. «Mi madre no ha querido cenar».\nLe dices que lo sientes y que os veis en la jaula. Fuera no lo sabe nadie, y en redes sigue igual.';
        },
        optionC: 'Así se vende una pelea',
        onOptionC: (m) {
          m.calentar(rival.name, 16);
          if (m.penaDe(rival) case final Pena s) m._sePican(p, s, 30);
          m.tuAficion.siente(const LoQuePaso(Suceso.bronca));
          m.gestoAnte(Mirada.medios, -8);
          m.asi(Rasgo.impulsividad, 3);
          return 'No escribes nada. Le das a me gusta.\nLa promotora está encantada con las entradas. ${rival.name} ha impreso la captura y la ha pegado en su saco.';
        },
      );

  RandomEvent _laCarta(Pena p, Random r) => RandomEvent(
        'Doscientas firmas',
        'Ha llegado un sobre grande. «${nombreDeLaPena(p)}» no entiende por qué te has ido, y lo ha escrito a mano.\nLa última línea dice: «Solo queríamos enterarnos por ti».',
        'Ir a verles',
        'Contestarles por escrito',
        (m) {
          m.tuAficion.siente(const LoQuePaso(Suceso.gesto), k: 1.2);
          m.fatigue = min(100, m.fatigue + 7);
          m.asi(Rasgo.humildad, 3);
          return 'Un bar, dos mesas juntas y tres horas de preguntas. Acabas de madrugada y al día siguiente se nota.\nNo les has convencido a todos. Se quedan todos.';
        },
        (m) {
          m.tuAficion.siente(const LoQuePaso(Suceso.gesto), k: 0.3);
          return 'Dos párrafos. Los lee tu representante y quita uno.\nLo enmarcan igual.';
        },
        optionC: 'Es tu carrera',
        onOptionC: (m) {
          m.tuAficion.siente(const LoQuePaso(Suceso.desplante));
          m.asi(Rasgo.autoconfianza, 4);
          final Pena? o = m._separte(p, r);
          return 'El sobre se queda en la mesa de la entrada hasta que alguien lo recicla.\n${o == null ? 'En la siguiente pelea hay huecos donde se ponían.' : 'Los más viejos se van por su lado. Ahora se llaman «${m.nombreDeLaPena(o)}».'}';
        },
      );

  RandomEvent _losPitos() => RandomEvent(
        'Pitos con el brazo en alto',
        'Ganaste. Mientras te levantaban la mano, media grada pitaba y la otra media buscaba el abrigo.\nTe ponen el micro delante.',
        '«La próxima será una guerra»',
        '«He ganado. Ese es mi trabajo»',
        (m) {
          m.aficion
            ..yaPitaron(m.mesDeHoy)
            ..prometido = true;
          m.tuAficion.opinan[Publico.espectaculo] = min(96, m.tuAficion.de(Publico.espectaculo) + 7);
          m.asi(Rasgo.impulsividad, 2);
          return 'Los pitos se callan de golpe.\nTu entrenador cierra los ojos. Lo has dicho delante de todos.';
        },
        (m) {
          m.aficion.yaPitaron(m.mesDeHoy);
          m.tuAficion
            ..opinan[Publico.deportivo] = min(96, m.tuAficion.de(Publico.deportivo) + 6)
            ..opinan[Publico.analitico] = min(96, m.tuAficion.de(Publico.analitico) + 6)
            ..opinan[Publico.espectaculo] = max(5, m.tuAficion.de(Publico.espectaculo) - 9);
          m.asi(Rasgo.disciplina, 3);
          return 'Pitan más. Uno de la segunda fila, con una libreta, asiente.';
        },
        optionC: 'Pitarles tú a ellos',
        onOptionC: (m) {
          m.aficion.yaPitaron(m.mesDeHoy);
          m.tuAficion.siente(const LoQuePaso(Suceso.bronca));
          m.tuAficion.fidelidad = max(8, m.tuAficion.fidelidad - 4);
          final int n = m.currentFighter.gainFollowers(3200);
          m.asi(Rasgo.ego, 3);
          return 'Te llevas dos dedos a la boca y les pitas de vuelta. Es lo único que se verá de esa noche.\n+$n seguidores. Muchos vienen a verte perder.';
        },
      );

  RandomEvent _lasEntradas(int bolsa) {
    final int parte = redondeaCien(max(1000, bolsa * 0.18)), regalo = _cuestaComoATi(0.02, 1500, 9000);
    return RandomEvent(
      'El precio de verte',
      'Las entradas de tu pelea han subido al doble. Al que hace los números le brillan los ojos: ${enDolares(parte)} más para ti.\nAbajo, los de siempre están echando cuentas en la servilleta.',
      'El mercado manda',
      'Pedir que las bajen',
      (m) {
        m.aficion.hechas.add('entradas');
        m.apuntar('Taquilla', parte);
        m.tuAficion.siente(const LoQuePaso(Suceso.desplante), k: 0.8);
        m._contentos(6);
        m.asi(Rasgo.materialismo, 3);
        return '${enDolares(parte)}, y el pabellón lleno.\nEn la zona donde cantaban hay gente con copa que pregunta quién eres.';
      },
      (m) {
        m.aficion.hechas.add('entradas');
        m._contentos(-11);
        m.tuAficion.siente(const LoQuePaso(Suceso.gesto), k: 1.3);
        m.gestoAnte(Mirada.promotores, -5);
        return 'La reunión dura cuatro minutos. Las bajan, y te lo van a recordar.\nEsa noche no se te oye ni a ti.';
      },
      optionC: 'Comprar cien y repartirlas',
      onOptionC: (m) {
        m.aficion.hechas.add('entradas');
        m.apuntar('Tu afición', -regalo);
        m.tuAficion.siente(const LoQuePaso(Suceso.gesto));
        m.asi(Rasgo.generosidad, 3);
        return 'Cien entradas, ${enDolares(regalo)}. Las repartes tú en la puerta del gimnasio.\nLa ciento uno era un niño. Entra también.';
      },
    );
  }

  RandomEvent? _laLeyenda(Random r) {
    final Pena? p = (laAficion.penas.values
            .where((p) =>
                p.recuerdo && !p.deAntes && p.tipo == TipoDePena.persona && archivo.fichas[int.tryParse(p.clave) ?? 0]?.peso == currentFighter.weightClass)
            .toList()
          ..sort((a, b) => b.gente.compareTo(a.gente)))
        .firstOrNull;
    if (p == null) return null;
    final int id = int.parse(p.clave);
    final String el = nombreDeId(id);
    void contra(Manager m, int n) {
      m.aficion.hechas.add('leyenda');
      if (m.penaDe(m.currentFighter) case final Pena mia) m._sePican(mia, p, n);
    }

    return RandomEvent(
      'Con él no te compares',
      'Alguien ha puesto tu nombre al lado del de $el en una encuesta. Vas ganando.\nLos que le vieron pelear llevan dos días sin hablar de otra cosa. Te preguntan.',
      'Sacar su camiseta en el pesaje',
      '«Su época ya pasó»',
      (m) {
        contra(m, -35);
        m.tuAficion.siente(const LoQuePaso(Suceso.homenaje));
        m.recordar(TipoDeHecho.respeto, quien: [m.tuId, id], importancia: 3);
        return 'Está descolorida y te queda grande. No dices nada.\n«${m.nombreDeLaPena(p)}» comparte la foto. Ellos no comparten nada.';
      },
      (m) {
        contra(m, 45);
        m.tuAficion.siente(const LoQuePaso(Suceso.bronca), k: 1.2);
        m.tuAficion.opinan[Publico.historico] = max(5, m.tuAficion.de(Publico.historico) - 12);
        m.recordar(TipoDeHecho.provocacion, quien: [m.tuId, id], importancia: 3);
        m.asi(Rasgo.ego, 4);
        return 'La frase da la vuelta al mundo.\n$el la escucha en su cocina y sube un poco el volumen de la radio.';
      },
      optionC: 'Pedirle una tarde',
      onOptionC: (m) {
        contra(m, -20);
        m.tuAficion.siente(const LoQuePaso(Suceso.homenaje), k: 0.6);
        final String que = (Efecto(m)..iq(1)).texto;
        m.asi(Rasgo.humildad, 3);
        m.fatigue = min(100, m.fatigue + 5);
        return 'Os veis en un tatami vacío. Le duelen las manos y no las usa: te coloca con la voz.\n$que';
      },
    );
  }

  RandomEvent _elDelPortal(Random r) => RandomEvent(
        'Sabe dónde vives',
        'Lleva cuatro tardes sentado enfrente del portal. No molesta. Tiene una carpeta con fotos tuyas, también de las que no has subido.\n${vida.conPareja ? '${vida.pareja} todavía no se ha fijado.' : 'El portero te pregunta si es familia.'}',
        'Cruzar y hablar con él',
        'Llamar a la policía',
        (m) {
          m.aficion.hechas.add('portal');
          if (r.nextInt(100) < 60) {
            m.tuAficion.fidelidad = min(97, m.tuAficion.fidelidad + 1);
            m.asi(Rasgo.tolerancia, 3);
            return 'Se levanta tan deprisa que se le caen las fotos. Las recogéis entre los dos.\nTe da la carpeta y no vuelve.';
          }
          if (m.vida.conPareja) m.vida.tension = min(100, m.vida.tension + 10);
          m.fatigue = min(100, m.fatigue + 8);
          return 'Ahora sabe tu nombre de pila, y tú el suyo. A la mañana siguiente trae dos cafés.\nTardas un mes en dormir una noche entera.';
        },
        (m) {
          m.aficion.hechas.add('portal');
          m.asi(Rasgo.prudencia, 3);
          m.tuAficion.siente(const LoQuePaso(Suceso.desplante), k: 0.15);
          return 'Dos agentes, cinco minutos, mucha educación.\nSe va andando. En la esquina se gira y te saluda con la mano.';
        },
        optionC: 'No decírselo a nadie',
        onOptionC: (m) {
          m.aficion.hechas.addAll(['portal', 'portal.${m.mesDeHoy}']);
          m.fatigue = min(100, m.fatigue + 4);
          return 'Entras por el garaje. Un día, y otro.\nLas llaves las llevas ya en la mano desde la calle de atrás.';
        },
      );

  RandomEvent _laPancarta(Pena p) => RandomEvent(
        'Quieren verte por el cinturón',
        '«${nombreDeLaPena(p)}» ha colgado una pancarta de doce metros enfrente de las oficinas de ${currentLeague!.siglas}: tu cara y una fecha en blanco.\nEn la oficina no saben si reírse.',
        'Hacerte una foto con ella',
        '«Eso me lo gano dentro»',
        (m) {
          m.aficion.hechas.add('pancarta');
          m._contentos(-7);
          m.adelantarLaOferta();
          m.currentFighter.gainFollowers(1800);
          m.tuAficion.siente(const LoQuePaso(Suceso.gesto), k: 0.6);
          return 'Sales con el pulgar arriba. Por la tarde la han quitado.\nTe darán pelea antes. Contra quién lo deciden ellos, y tu puesto sigue siendo el que es.';
        },
        (m) {
          m.aficion.hechas.add('pancarta');
          m._contentos(8);
          m.tuAficion.opinan[Publico.deportivo] = min(96, m.tuAficion.de(Publico.deportivo) + 8);
          m.asi(Rasgo.paciencia, 3);
          return 'Se lo dices a ellos antes que a nadie. La doblan entre seis.\nEn la oficina alguien apunta tu nombre, esta vez a boli.';
        },
      );

  RandomEvent _elAutobus(Pena p, String ciudad) {
    final int cuesta = _cuestaComoATi(0.012, 1200, 6000);
    return RandomEvent(
      'Cuarenta y tres en un arcén',
      'El autobús de «${nombreDeLaPena(p)}» se ha quedado tirado a mitad de camino de $ciudad. Llevan nueve horas y una nevera.\nMañana peleas. Te mandan un vídeo cantando.',
      'Mandarles otro autobús',
      'Ir a recibirles de madrugada',
      (m) {
        m.aficion.hechas.add('autobus');
        m.apuntar('Tu afición', -cuesta);
        m.tuAficion.siente(const LoQuePaso(Suceso.gesto));
        m.asi(Rasgo.generosidad, 2);
        return '${enDolares(cuesta)} a las once de la noche, sin factura.\nLlegan con el himno en la segunda estrofa.';
      },
      (m) {
        m.aficion.hechas.add('autobus');
        m.fatigue = min(100, m.fatigue + 12);
        m.tuAficion.siente(const LoQuePaso(Suceso.gesto), k: 1.4);
        return 'Las cuatro de la mañana, en chándal, en una estación. Lloran dos que no lo van a reconocer nunca.\nHas dormido tres horas y vas a pelear con eso.';
      },
      optionC: 'Apagar el teléfono',
      onOptionC: (m) {
        m.aficion.hechas.add('autobus');
        m.fatigue = max(0, m.fatigue - 6);
        m.tuAficion.fidelidad = max(8, m.tuAficion.fidelidad - 2.5);
        m.asi(Rasgo.disciplina, 3);
        return 'Duermes nueve horas. Es lo que tocaba.\nDieciséis no llegan. Lo sabrás después.';
      },
    );
  }

  // ── PARA ENSEÑARLO ────────────────────────────────────────────────────────

  /// Lo que se cuenta en una peña, en una línea.
  String loQueSeCuenta(Hecho h) {
    final String quien = nombreDeId(h.quien.firstOrNull ?? 0), otro = h.quien.length > 1 ? nombreDeId(h.quien[1]) : '';
    final String org = _liga(h.org)?.siglas ?? h.org;
    return switch (h.tipo) {
      TipoDeHecho.titulo when otro.isNotEmpty && !h.datos.containsKey('sin') => '$quien le gana el cinturón de $org a $otro',
      TipoDeHecho.titulo => '$quien, campeón de $org',
      TipoDeHecho.retirada => 'La última noche de $quien',
      TipoDeHecho.pelea when h.datos['r'] != null => '$quien y $otro, y nadie ganó',
      TipoDeHecho.pelea => '$quien le gana a $otro',
      TipoDeHecho.organizacion => 'El día que cerró $org',
      _ => '',
    };
  }

  String contarMovida(({int mes, Movida que, int a, int b}) x) {
    String n(int id) {
      final Pena? p = aficion.penas[id];
      if (p == null) return aficion.apagadas[id] ?? '';
      // Sin nombre no se cuenta: serían «los de siempre» contra «los de siempre».
      final String s = nombreDeLaPena(p);
      return s == 'Los de siempre' || s == 'Los de antes' ? '' : s;
    }
    final String a = n(x.a), b = n(x.b);
    if (a.isEmpty || (b.isEmpty && x.b != 0)) return '';
    return switch (x.que) {
      Movida.nace => 'Se juntan por primera vez: $a',
      Movida.seParte => '$a se parte. Los que se van: $b',
      Movida.seUne => '$a ya son pocos y se juntan con $b',
      Movida.seApaga => '$a deja de quedar',
      Movida.seEnfrentan => '$a y $b ya no se sientan juntos',
      Movida.hacenLasPaces => '$a y $b se dan la mano',
      Movida.sigueSinEl => '$a sigue quedando, aunque ya no haya a quién ver',
    };
  }
}

const Map<String, String> kPesosDePena = {
  'Flyweight (125 lbs)': 'peso mosca',
  'Heavyweight (265 lbs)': 'peso pesado',
  'Lightweight (155 lbs)': 'peso ligero',
};

/// Lo que se lee al salir del pabellón.
String loQueGritan(Publico p, bool bien, String tu, Random r) {
  final List<String> l = switch ((p, bien)) {
    (Publico.deportivo, true) => ['A ese no se le ganaba así como así. $tu sí.', 'Quien no vea lo que ha hecho $tu esta noche no sabe de esto.'],
    (Publico.deportivo, false) => ['$tu no puede perder esa pelea. No esa.', 'Con ese rival hacía falta más.'],
    (Publico.espectaculo, true) => ['He tirado el refresco y no me arrepiento. $tu.', 'No me he sentado. Nadie se ha sentado.'],
    (Publico.espectaculo, false) => ['Me he sabido el techo del pabellón de memoria.', 'Quince minutos de mi vida, $tu.'],
    (Publico.fiel, true) => ['Pase lo que pase, aquí. $tu.', 'Hoy hemos cantado más que nunca.'],
    (Publico.fiel, false) => ['Hoy no toca cantar.', 'Nos vamos a casa callados. A la próxima volvemos.'],
    (Publico.moda, true) => ['Yo siempre dije que $tu.', 'Ya podéis subiros, que hay sitio. Poco.'],
    (Publico.moda, false) => ['Bueno, ¿y quién viene ahora?', 'Se acabó $tu. Siguiente.'],
    (Publico.tierra, true) => ['En el pueblo han tocado las campanas por $tu.', 'De aquí. Es de aquí.'],
    (Publico.tierra, false) => ['Mañana en el bar no se habla de $tu.', 'Hoy no se ha acordado de nosotros.'],
    (Publico.gimnasio, true) => ['Ese gancho lo hemos visto mil veces un martes por la mañana.', 'Mañana hay entreno a las siete. $tu también.'],
    (Publico.gimnasio, false) => ['Mañana, a las siete. Como siempre.', 'En el gimnasio lo hace. Lo juro.'],
    (Publico.historico, true) => ['Guardad la entrada de hoy. $tu.', 'Dentro de veinte años diré que estuve.'],
    (Publico.historico, false) => ['He visto a los grandes. Hoy no he visto a uno.', 'No guardo la entrada.'],
    (Publico.polemico, true) => ['Que me digan a mí que esos jueces ven la misma pelea.', '$tu, coge el micro. Coge el micro.'],
    (Publico.polemico, false) => ['Mucho abrazo y poca sal.', '¿Y no va a decir nada $tu?'],
    (Publico.analitico, true) => ['Minuto 3, mirad el pie izquierdo de $tu. Ahí está la pelea.', 'Ha ganado con el plan, no con las manos.'],
    (Publico.analitico, false) => ['Cuatro veces el mismo error. Cuatro.', '$tu no ha tenido un plan B.'],
    (Publico.casual, true) => ['No sé quién es $tu, pero he despertado a mi mujer.', '¿Alguien tiene el vídeo?'],
    (Publico.casual, false) => ['Me dijeron que esto era emocionante.', 'Me he dormido en el segundo.'],
  };
  return l[r.nextInt(l.length)];
}
