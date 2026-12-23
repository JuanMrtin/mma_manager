// Las promotoras en la partida: sus cuentas de cada mes, lo que deciden, por
// qué cierran, se venden o se juntan, con quién se llevan, lo que recuerdan de
// ti y lo que te piden. Las reglas, en lib/promotoras_del_mundo.dart. Sin
// interfaz (test/promotoras_mundo_test.dart).
//
// Con el sistema apagado, el mercado se mueve como antes (lib/mercado.dart).
import 'vitrina.dart';
import 'vivir_del_deporte.dart';
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'cercanos_nombres.dart';
import 'consecuencias.dart';
import 'fighter.dart';
import 'fighter_database.dart' show weightClasses;
import 'fuera_de_casa.dart';
import 'historia_de_la_partida.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'mercado.dart';
import 'negociacion.dart';
import 'premios.dart';
import 'promotoras_del_mundo.dart';
import 'regreso.dart';
import 'random_events.dart';
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'tu_gente.dart';
import 'world_sim.dart';

/// Entre una cosa que te pide una promotora y la siguiente.
const int kMesesEntreLiosDePromotora = 8;

/// Lo que tardan en pagarte lo que te aplazan.
const int kMesesDeAplazo = 5;

/// Lo que puede pasarte con una promotora.
enum LioDePromotora { aplazan, teTantean, tePidenMenos, paisNuevo, directorNuevo, recortan }

int _hash(String s) => s.codeUnits.fold(5, (a, c) => (a * 31 + c) & 0x7fffffff);

const Map<String, String> _paisDeLaZona = {
  'Europa': 'Alemania', 'Rusia': 'Rusia', 'Asia': 'Japón', 'América': 'Estados Unidos', 'Golfo': 'Turquía', 'África': 'Nigeria', //
};

extension PromotorasDeLaPartida on Manager {
  Modo get modoDePromotoras => opciones.realismo.modoDe(Sistema.promotoras);

  /// Las de esta partida. La primera vez que hacen falta, se llenan.
  PromotorasDelMundo get promotorasDelMundo {
    if (promotoras.vacio && mundo.isNotEmpty) _llenarLasPromotoras();
    return promotoras;
  }

  PromotoraViva? promotoraDe(League l) => promotorasDelMundo.casas[l.acronym];
  League? _liga(String? acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull;
  PromotoraViva? get _laTuya => currentLeague == null ? null : promotorasDelMundo.casas[currentLeague!.acronym];

  static bool _cuenta(League l) => l.acronym != 'IMAF' && l.acronym != 'DWC';

  // ── EL PRIMER DÍA ─────────────────────────────────────────────────────────

  void _llenarLasPromotoras() {
    promotoras.semilla = tecnicos.semilla == 0 ? 1 + nombresOcupados.length * 7919 : tecnicos.semilla;
    final Random r = Random(promotoras.semilla ^ 0x2f6b1d);
    final Map<String, List<Fighter>> arriba = _losDeArriba();
    for (final l in availableLeagues.where(_cuenta)) {
      promotoras.casas[l.acronym] = _nueva(l, r, arriba[l.acronym] ?? const []);
    }
    for (final a in [currentLeague?.acronym]) {
      promotoras.tuya = a ?? '';
    }
  }

  PromotoraViva _nueva(League l, Random r, List<Fighter> arriba) {
    final bool fuerte = kLigasProtegidas.contains(l.acronym);
    return PromotoraViva(
      l.acronym,
      estrategia: estrategiaDeSalida(l),
      dueno: (estadoDeLigas[l.acronym]?.multBolsa ?? 1) > 1
          ? DuenoDeLiga.fondo
          : l.prestige >= 85
              ? DuenoDeLiga.empresario
              : [DuenoDeLiga.fundador, DuenoDeLiga.fundador, DuenoDeLiga.familia, DuenoDeLiga.empresario][r.nextInt(4)],
      nombreDelDueno: _alguien(l, r),
      director: _alguien(l, r),
      directorDesde: mesDeHoy - r.nextInt(70),
      gestion: (fuerte ? 101 : 97) + r.nextInt(10),
      publico: l.prestige * (0.94 + r.nextDouble() * 0.12),
      caja: (fuerte ? 600 : 180) + r.nextInt(600),
      tele: 24,
      teleHasta: mesDeHoy + 6 + r.nextInt(54),
      tironBase: tironDeSuGente(arriba),
    );
  }

  String _alguien(League l, Random r) {
    final String z = zonaDeLaLiga(l.region);
    final n = nombresDeCasa(l.region == 'Brasil' ? 'Brasil' : l.region == 'España' ? 'España' : _paisDeLaZona[z]!);
    final List<String> ap = apellidosDePromotor[z]!;
    for (int i = 0; i < 40; i++) {
      final List<String> de = r.nextInt(3) == 0 ? n.ellas : n.ellos;
      final String x = '${de[r.nextInt(de.length)]} ${ap[r.nextInt(ap.length)]}';
      if (delMundo(x) == null && !promotoras.casas.values.any((p) => p.director == x || p.nombreDelDueno == x)) return x;
    }
    return '${n.ellos.first} ${ap.first}';
  }

  /// Los campeones de cada una.
  Map<String, List<Fighter>> _losDeArriba() {
    final Map<String, List<Fighter>> m = {};
    for (final f in mundo) {
      if (f.rank > 1) continue;
      final String? a = ligaDeEtiqueta(f.leagueTag);
      if (a != null) (m[a] ??= []).add(f);
    }
    return m;
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  Hecho? _apunta(PromotoraViva p, String que, {MotivoDeLiga? por, int importancia = 2, Hecho? causa, List<Object> quien = const [], Map<String, Object> datos = const {}}) =>
      recordar(TipoDeHecho.organizacion,
          org: p.clave, quien: quien, importancia: importancia, causa: causa, datos: {'que': que, 'por': ?por?.name, ...datos});

  /// Lo último serio que le pasó, para saber de dónde viene lo de ahora.
  Hecho? _deDondeViene(PromotoraViva p, MotivoDeLiga m) {
    final String? que = switch (m) {
      MotivoDeLiga.sinTele => 'sinTele',
      MotivoDeLiga.nocheCancelada => 'cancela',
      MotivoDeLiga.seLasLlevaron => 'asaltada',
      MotivoDeLiga.expansion => 'pais',
      MotivoDeLiga.malDirigida => 'director',
      _ => null,
    };
    for (final h in archivo.hechos.reversed) {
      if (mesDeHoy - h.cuando > 36) return null;
      if (h.org == p.clave && h.tipo == TipoDeHecho.organizacion && h.datos['que'] == que) return h;
    }
    return null;
  }

  /// Sale en las noticias si es de las que suenan, o la tuya.
  void _seCuenta(League l, String texto) {
    if (l.prestige >= 60 || l.acronym == currentLeague?.acronym) noticia(texto);
  }

  void mesDeLasPromotoras() {
    if (modoDePromotoras == Modo.apagado || mundo.isEmpty) return;
    promotorasDelMundo;
    final Random r = Random(promotoras.semilla ^ (mesDeHoy * 6151));
    final Map<String, List<Fighter>> arriba = _losDeArriba();
    for (final l in availableLeagues.where(_cuenta).toList()) {
      final PromotoraViva p = promotoras.casas[l.acronym] ??= _nueva(l, r, arriba[l.acronym] ?? const []);
      if (!ligaActiva(l)) {
        p.caja = -1;
        continue;
      }
      if (p.caja == -1 && p.rojos == 0) _vuelveAEmpezar(l, p, r, arriba[l.acronym] ?? const []);
      _cuentas(l, p, arriba[l.acronym] ?? const [], r);
      if (ligaActiva(l) && (mesDeHoy + _hash(l.acronym)) % 12 == 0) _suAno(l, p, r);
    }
    _losRoces(r);
    _elMesContigo(r);
  }

  /// Ha vuelto: gente nueva, deudas a cero y otra manera de hacer las cosas.
  void _vuelveAEmpezar(League l, PromotoraViva p, Random r, List<Fighter> arriba) {
    final PromotoraViva n = _nueva(l, r, arriba);
    p
      ..dueno = DuenoDeLiga.empresario
      ..nombreDelDueno = n.nombreDelDueno
      ..director = n.director
      ..directorDesde = mesDeHoy
      ..estrategia = Estrategia.values[r.nextInt(Estrategia.values.length)]
      ..gestion = n.gestion
      ..publico = l.prestige * 0.9
      ..caja = 700
      ..deuda = 0
      ..tele = 0
      ..teleHasta = 0
      ..sinTele = mesDeHoy
      ..gasto = 92
      ..rojos = 0
      ..seLasLlevaron = 0
      ..expansion = 0
      ..tironBase = n.tironBase;
    p.roces.clear();
    p.aliadas.clear();
  }

  void _cuentas(League l, PromotoraViva p, List<Fighter> arriba, Random r) {
    final int mes = mesDeHoy;
    final EstadoDeLiga? e = estadoDeLigas[l.acronym];
    final bool fondo = (e?.multBolsa ?? 1) > 1;
    if (!fondo && p.dueno == DuenoDeLiga.fondo) {
      // El fondo se ha ido, y se ha llevado lo suyo.
      p
        ..dueno = DuenoDeLiga.empresario
        ..nombreDelDueno = _alguien(l, r)
        ..caja = min(p.caja, 260)
        ..gasto = 104;
    }

    // El público: el que le toca, más su gente de arriba, más la moda.
    final double tiron = tironDeSuGente(arriba);
    if (p.tironBase == 0) p.tironBase = tiron;
    p.tironBase += (tiron - p.tironBase) * 0.012;
    p.moda = p.moda * 0.97 + (r.nextDouble() + r.nextDouble() + r.nextDouble() - 1.5) * 5.2;
    final double k = 1 +
        ((tiron - p.tironBase) / 90).clamp(-0.22, 0.22) +
        p.moda / 100 +
        (p.gasto - 100) * 0.003 -
        (p.seLasLlevaron > 0 && mes - p.seLasLlevaron < 14 ? 0.09 : 0);
    p.publico += (l.prestige * k - p.publico) * 0.1;

    _laTele(l, p, r);

    final int neto = entraAlMes(p, l.prestige, fondo: fondo) - saleAlMes(p, bolsas: fondo ? e!.multBolsa : 1);
    p.caja += neto;
    if (neto < 0) {
      p.rojos++;
    } else {
      p.rojos = max(0, p.rojos - 2);
    }
    // Lo que sobra paga deudas y, después, al dueño.
    if (p.deuda > 0 && p.caja > 450) {
      final int paga = min(p.deuda, p.caja - 450);
      p
        ..deuda -= paga
        ..caja -= paga;
    }
    if (p.caja > kCajaDelDueno) p.caja -= (p.caja - kCajaDelDueno) ~/ 2;

    final MotivoDeLiga porque = motivoDe(p, l.prestige, mes);
    if (p.rojos == 5 && p.gasto > 92) {
      p.gasto = max(88, p.gasto - 10);
      _apunta(p, 'recorta', por: porque, causa: _deDondeViene(p, porque));
      _seCuenta(l, '${l.name} recorta gastos: ${porQueVaAsi(porque)}.');
      _sueltanA(l, r);
    }
    if (p.caja >= 0) return;
    if (p.deuda < 700) {
      if (p.deuda == 0) _apunta(p, 'prestamo', por: porque, causa: _deDondeViene(p, porque));
      p
        ..deuda += 350
        ..caja += 350;
      return;
    }
    if (p.rojos >= kRojosDeLiga) _noPuedeMas(l, p, porque, r);
  }

  void _laTele(League l, PromotoraViva p, Random r) {
    final int mes = mesDeHoy;
    final double t = tironDeLaCasa(p, l.prestige);
    if (p.tele > 0 && mes < p.teleHasta) return;
    if (p.tele > 0) {
      final bool sigue = r.nextDouble() < (t >= 1 ? 0.96 : 0.96 - (1 - t) * 2.4) || l.acronym == 'UFA';
      if (sigue) {
        p
          ..tele = (24 * pow(t, 1.4)).round().clamp(14, 34)
          ..teleHasta = mes + 30 + r.nextInt(31);
        return;
      }
      p
        ..tele = 0
        ..sinTele = mes;
      _apunta(p, 'sinTele', por: MotivoDeLiga.pocoPublico);
      _seCuenta(l, '${l.name} se queda sin televisión: nadie renueva por lo que pedía.');
      return;
    }
    if (mes - p.sinTele >= 5 && mes % 3 == _hash(l.acronym) % 3 && r.nextDouble() < 0.2 * t) {
      p
        ..tele = (19 * t).round().clamp(12, 24)
        ..teleHasta = mes + 24 + r.nextInt(25);
      _apunta(p, 'tele');
      _seCuenta(l, '${l.name} vuelve a la televisión.');
    }
  }

  /// Dos o tres que cobran y no llenan se buscan otro sitio.
  void _sueltanA(League l, Random r) {
    final List<Fighter> l2 = [
      for (final f in mundo)
        if (ligaDeEtiqueta(f.leagueTag) == l.acronym && f.rank > 15 && f.age >= 30 && f.winStreak == 0 &&
            f.name != currentFighter.name && !companeros.contains(f.name) && !rivalesFirmados.contains(f.name) &&
            f.name != currentOffer?.opponent.name)
          f,
    ]..shuffle(r);
    for (final f in l2.take(2)) {
      buscarleOtraCasa(f, l);
    }
  }

  /// No llega a fin de mes y ya nadie le presta: se junta, se vende o cierra.
  void _noPuedeMas(League l, PromotoraViva p, MotivoDeLiga por, Random r) {
    final Hecho? causa = _deDondeViene(p, por);
    final bool abierto = mercadoVivo;
    final double t = tironDeLaCasa(p, l.prestige);
    if (abierto && !kLigasProtegidas.contains(l.acronym) && l.prestige < 70 && puedeDesaparecer(l, ligaActiva) && r.nextInt(100) < 38) {
      // La vecina con la que se junta tiene que estar para ello.
      final List<League> vecinas = [
        for (final x in availableLeagues.where(_cuenta))
          if (x.acronym != l.acronym && ligaActiva(x) && x.region == l.region && x.prestige >= l.prestige - 6 && x.prestige < 80 &&
              x.prestige - l.prestige <= 30 && !kLigasProtegidas.contains(x.acronym) &&
              (promotoras.casas[x.acronym]?.caja ?? 0) > 350 && (p.roces[x.acronym] ?? 0) < 60)
            x,
      ]..sort((a, b) => (promotoras.casas[b.acronym]!.caja).compareTo(promotoras.casas[a.acronym]!.caja));
      if (vecinas.isNotEmpty) {
        final PromotoraViva g = promotoras.casas[vecinas.first.acronym]!;
        fusionarLigas(l, vecinas.first, motivo: por, causa: causa);
        g
          ..caja -= 180
          ..publico += 3;
        return;
      }
    }
    if (abierto && !kLigasNoComprables.contains(l.acronym) && l.prestige >= 25 && l.prestige <= 85 && t >= 0.84 && r.nextInt(100) < 34) {
      _laCompraUnFondo(l, p, por, causa, r);
      return;
    }
    // Quien ya cerró una vez hace poco encuentra antes un comprador que un cura.
    final bool yaCerro = archivo.hechos.any((h) =>
        h.org == l.acronym && h.tipo == TipoDeHecho.organizacion && h.datos['que'] == 'quiebra' && mesDeHoy - h.cuando < 144);
    if (abierto && !yaCerro && puedeDesaparecer(l, ligaActiva) && r.nextInt(100) < 50) {
      quebrarLiga(l, motivo: por, causa: causa);
      return;
    }
    // Alguien pone el dinero, y con el dinero entran otras ideas.
    p
      ..dueno = r.nextInt(4) == 0 ? DuenoDeLiga.television : DuenoDeLiga.empresario
      ..nombreDelDueno = _alguien(l, r)
      ..caja = 480
      ..deuda = 0
      ..rojos = 0
      ..gasto = 95
      ..gestion = 99 + r.nextInt(8);
    if (p.dueno == DuenoDeLiga.television) {
      p
        ..tele = 24
        ..teleHasta = mesDeHoy + 48;
    }
    final Hecho? h = _apunta(p, 'dueno', por: por, importancia: 3, causa: causa, datos: {'n': p.nombreDelDueno});
    _seCuenta(l, '${l.name} cambia de manos: la compra ${p.nombreDelDueno} y paga las deudas.');
    _directorNuevo(l, p, r, causa: h);
  }

  void _laCompraUnFondo(League l, PromotoraViva p, MotivoDeLiga por, Hecho? causa, Random r) {
    comprarLiga(l, motivo: por, causa: causa);
    p
      ..dueno = DuenoDeLiga.fondo
      ..nombreDelDueno = _alguien(l, r)
      ..estrategia = Estrategia.estrellas
      ..caja = 900
      ..deuda = 0
      ..rojos = 0
      ..gasto = 100;
    final League? mia = currentLeague;
    if (mia != null && mia.acronym == l.acronym) {
      alBuzon(l.name, 'Un fondo ha comprado ${l.name}. A quien acabe contrato le van a ofrecer el doble.', tipo: 'mercado');
    }
  }

  // ── UNA VEZ AL AÑO ────────────────────────────────────────────────────────

  void _suAno(League l, PromotoraViva p, Random r) {
    final bool fuerte = kLigasProtegidas.contains(l.acronym);
    p.gestion = (p.gestion + r.nextInt(9) - 4 + (p.gestion < 96 ? 1 : p.gestion > 106 ? -1 : 0)).clamp(fuerte ? 97 : 88, 113);
    if (p.expansion > 0 && mesDeHoy - p.expansion > 24) {
      // Dos años después se sabe si salió bien.
      final bool bien = tironDeLaCasa(p, l.prestige) >= 0.97;
      _apunta(p, bien ? 'paisBien' : 'paisMal', datos: {'donde': p.donde});
      if (!bien) p.caja -= 60;
      p.expansion = 0;
      if (bien) p.moda += 5;
    }
    // Una noche grande que se cae la semana de antes: el pabellón se paga igual.
    if (r.nextInt(100) < (l.acronym == 'UFA' ? 3 : 8)) {
      p
        ..cancelo = mesDeHoy
        ..caja -= 240
        ..moda -= 4;
      _apunta(p, 'cancela');
      _seCuenta(l, '${l.name} cancela su noche grande a cuatro días: se lesiona la estelar y devuelve las entradas.');
    }
    final SaludDeLiga s = saludDe(p);
    if (r.nextInt(100) < (s.index >= SaludDeLiga.enApuros.index ? 40 : 11)) _directorNuevo(l, p, r);
    if (p.rojos == 0 && p.gasto < 100) p.gasto = min(100, p.gasto + 4);
    if (s == SaludDeLiga.sobrada) {
      if (p.gasto < 112 && r.nextInt(100) < 45) p.gasto += 4;
      final List<String> paises = kDondeCrecer[zonaDeLaLiga(l.region)] ?? const [];
      if (p.expansion == 0 && paises.isNotEmpty && l.prestige >= 35 && r.nextInt(100) < 24) {
        p
          ..expansion = mesDeHoy
          ..donde = paises[r.nextInt(paises.length)]
          ..caja -= 220;
        _apunta(p, 'pais', por: MotivoDeLiga.buenMomento, datos: {'donde': p.donde});
        _seCuenta(l, '${l.name} se lanza a ${p.donde}: hará eventos allí los dos próximos años.');
      } else if (mercadoVivo && l.acronym != 'UFA' && l.prestige >= 45 && r.nextInt(100) < 9) {
        _vaAPorOtra(l, p, r);
      }
    }
    // De vez en cuando compran una que va bien, no una que se hunde.
    if (mercadoVivo && !kLigasNoComprables.contains(l.acronym) && l.prestige >= 25 && l.prestige <= 85 && p.dueno != DuenoDeLiga.fondo &&
        tironDeLaCasa(p, l.prestige) > 1.06 && r.nextInt(100) < 3) {
      _laCompraUnFondo(l, p, MotivoDeLiga.buenMomento, null, r);
    }
    _quizaSeAlie(l, p, r);
  }

  void _directorNuevo(League l, PromotoraViva p, Random r, {Hecho? causa}) {
    final Estrategia antes = p.estrategia;
    p
      ..director = _alguien(l, r)
      ..directorDesde = mesDeHoy;
    if (r.nextInt(100) < 62) p.estrategia = Estrategia.values[r.nextInt(Estrategia.values.length)];
    // El que llega no arrastra las peleas del que se fue.
    p.roces.updateAll((_, v) => v ~/ 2);
    _apunta(p, 'director', causa: causa, datos: {'n': p.director, if (p.estrategia != antes) 'e': p.estrategia.name});
    _seCuenta(l, '${p.director} hará desde ahora los combates de ${l.name}.');
  }

  /// Con dinero de sobra y cuentas pendientes, va a por la gente de otra.
  void _vaAPorOtra(League l, PromotoraViva p, Random r) {
    final List<League> v = [
      for (final x in availableLeagues.where(_cuenta))
        if (x.acronym != l.acronym && x.acronym != 'UFA' && x.acronym != 'AFL' && ligaActiva(x) && (x.prestige - l.prestige).abs() <= 20 &&
            x.prestige <= l.prestige + 4 && !p.aliadas.contains(x.acronym))
          x,
    ];
    if (v.isEmpty) return;
    int ganas(League x) => (p.roces[x.acronym] ?? 0) + (saludDe(promotoras.casas[x.acronym]!).index * 12) + r.nextInt(30);
    final Map<String, int> g = {for (final x in v) x.acronym: ganas(x)};
    v.sort((a, b) => g[b.acronym]!.compareTo(g[a.acronym]!));
    final League x = v.first;
    final List<Fighter> f = asaltarPlantilla(l, x, motivo: MotivoDeLiga.buenMomento, causa: _ultimoEntre(l.acronym, x.acronym));
    if (f.isEmpty) return;
    final PromotoraViva otra = promotoras.casas[x.acronym]!;
    p.caja -= 260;
    otra.seLasLlevaron = mesDeHoy;
    _apunta(otra, 'asaltada', importancia: 3, quien: f.take(5).toList(), datos: {'otra': l.acronym});
    _roce(l.acronym, x.acronym, 40);
  }

  Hecho? _ultimoEntre(String a, String b) => archivo.hechos.reversed
      .where((h) => h.tipo == TipoDeHecho.organizacion && ((h.org == a && h.datos['otra'] == b) || (h.org == b && h.datos['otra'] == a)))
      .firstOrNull;

  void _roce(String a, String b, int n) {
    final PromotoraViva? x = promotoras.casas[a], y = promotoras.casas[b];
    if (x == null || y == null) return;
    x.roces[b] = min(100, (x.roces[b] ?? 0) + n);
    y.roces[a] = min(100, (y.roces[a] ?? 0) + n);
    if (x.roces[b]! >= 40 && (x.aliadas.remove(b) | y.aliadas.remove(a))) _apunta(x, 'rompen', datos: {'otra': b});
  }

  void _losRoces(Random r) {
    if (mesDeHoy % 4 != 0) return;
    for (final p in promotoras.casas.values) {
      p.roces.updateAll((_, v) => v - 2);
      p.roces.removeWhere((_, v) => v <= 0);
    }
  }

  void _quizaSeAlie(League l, PromotoraViva p, Random r) {
    if (p.aliadas.isNotEmpty || l.prestige < 35 || l.acronym == 'UFA' || r.nextInt(100) >= 7) return;
    final List<League> v = [
      for (final x in availableLeagues.where(_cuenta))
        if (x.acronym != l.acronym && x.acronym != 'UFA' && ligaActiva(x) && zonaDeLaLiga(x.region) != zonaDeLaLiga(l.region) &&
            (x.prestige - l.prestige).abs() <= 18 && (promotoras.casas[x.acronym]?.aliadas.isEmpty ?? false) &&
            (p.roces[x.acronym] ?? 0) == 0)
          x,
    ];
    if (v.isEmpty) return;
    final League x = v[r.nextInt(v.length)];
    p.aliadas.add(x.acronym);
    promotoras.casas[x.acronym]!.aliadas.add(l.acronym);
    _apunta(p, 'alianza', datos: {'otra': x.acronym});
    _seCuenta(l, '${l.name} y ${x.name} se dan la mano: sus campeones podrán cruzarse.');
  }

  // ── LO QUE EMPUJA EN EL RESTO ─────────────────────────────────────────────

  /// Lo que cada una ve en alguien, para los fichajes del año.
  double gustoDeLasPromotoras(League l, Fighter f) {
    if (modoDePromotoras == Modo.apagado) return 0;
    final PromotoraViva? p = promotorasDelMundo.casas[l.acronym];
    if (p == null) return 0;
    return 0.6 * loQueVeEn(p.estrategia, f, suRegion: _liga(ligaDeEtiqueta(f.leagueTag))?.region ?? '', region: l.region);
  }

  /// Lo que puede gastarse cada una en fichar (1: lo normal).
  Map<String, double> get bolsilloDeLasPromotoras => modoDePromotoras == Modo.apagado
      ? const {}
      : {
          for (final p in promotorasDelMundo.casas.values)
            p.clave: switch (saludDe(p)) {
              SaludDeLiga.sobrada => 1.2,
              SaludDeLiga.bien => 1,
              SaludDeLiga.justa => 0.95,
              SaludDeLiga.enApuros => 0.75,
              SaludDeLiga.enLasUltimas => 0.5,
            },
        };

  /// Lo que paga hoy sobre lo suyo.
  double loQuePagaHoy(League l) {
    if (modoDePromotoras == Modo.apagado) return 1;
    final PromotoraViva? p = promotoraDe(l);
    return p == null
        ? 1
        : switch (saludDe(p)) {
            SaludDeLiga.sobrada => 1.08,
            SaludDeLiga.bien => 1,
            SaludDeLiga.justa => 0.97,
            SaludDeLiga.enApuros => 0.9,
            SaludDeLiga.enLasUltimas => 0.82,
          };
  }

  /// De 18 por cien: aliadas la montan, las que se odian no.
  int probDeSuperpelea(League a, League b) {
    final PromotoraViva? p = modoDePromotoras == Modo.apagado ? null : promotoraDe(a);
    if (p == null) return 18;
    if (p.aliadas.contains(b.acronym)) return 42;
    return (p.roces[b.acronym] ?? 0) >= 40 ? 4 : 18;
  }

  // ── LO TUYO CON CADA UNA ──────────────────────────────────────────────────

  LoVuestroCon loTuyoCon(String acr) => promotorasDelMundo.contigo[acr] ??= LoVuestroCon();

  // ── VOLVER (lib/regreso.dart) ─────────────────────────────────────────────

  /// Tu sitio de hoy, por si te vas. En cada avance y antes de que se acabe el
  /// contrato: al irte ya no hay puesto que mirar.
  void apuntarTuSitio() {
    final League? l = currentLeague;
    if (l == null || !isProfessional || isRetired || entrenando || viveDeOtroDeporte || !_cuenta(l)) return;
    loTuyoCon(l.acronym).sitio = ComoTeFuiste(currentFighter.rank, currentFighter.weightClass, mesDeHoy, currentContractPurse);
  }

  bool _fueEn(FightRecord h, League l) => h.leagueName == l.name || h.leagueName == l.acronym || h.leagueName == l.siglas;

  /// Si ya has sido de [l], aunque te fueras sin pelear.
  bool hasSidoDe(League l) =>
      currentLeague?.acronym == l.acronym ||
      !entrenando && promotorasDelMundo.contigo[l.acronym]?.sitio != null ||
      currentFighter.history.any((h) => _fueEn(h, l));

  /// Cómo te fuiste de [l]. Las partidas de antes no lo apuntaban: se saca de tus
  /// peleas allí. Lo apuntado es de cuando peleas tú: tu pupilo, por las suyas.
  ComoTeFuiste? comoTeFuisteDe(League l) {
    if (promotorasDelMundo.contigo[l.acronym]?.sitio case final ComoTeFuiste c when !entrenando) return c;
    final h = [for (final x in currentFighter.history) if (_fueEn(x, l)) x];
    if (h.isEmpty) return null;
    final int g = h.where((x) => x.result == 'W').length, p = h.where((x) => x.result == 'L').length;
    final int puesto = h.first.porTitulo && h.first.result == 'W'
        ? 0
        : h.any((x) => x.porTitulo && x.result == 'W')
            ? 4
            : g >= 4 && g > p
                ? 12
                : 99;
    return ComoTeFuiste(puesto, currentFighter.weightClass, h.first.ano > 0 ? h.first.ano * 12 + h.first.mes : mesDeHoy - 12, 0);
  }

  /// El sitio que te guardan en [l] si vuelves hoy, o null si nunca has estado
  /// (o si es la tuya).
  SitioAlVolver? sitioAlVolver(League l) {
    if (currentLeague?.acronym == l.acronym || !_cuenta(l) || !Manager.ligaTieneTitulo(l) || !ligaActiva(l)) return null;
    final ComoTeFuiste? c = comoTeFuisteDe(l);
    if (c == null) return null;
    final f = currentFighter;
    final bool teEcharon = rachaParaVolver.containsKey(l.acronym) || promotorasDelMundo.contigo[l.acronym]?.salida == Salida.teEcharon;
    if (c.puesto > 15) return const SitioAlVolver(99);
    final top = [for (final x in getLeagueRanking(l)) if (x.name != f.name && x.rank >= 6 && x.rank <= 15) nivelDe(x)];
    final s = sitioDeQuienVuelve(
      puesto: c.puesto,
      mesesFuera: max(0, mesDeHoy - c.mes),
      derrotas: f.history.takeWhile((h) => !_fueEn(h, l)).where((h) => h.result == 'L').length,
      victorias: f.history.takeWhile((h) => !_fueEn(h, l)).where((h) => h.result == 'W').length,
      mismoPeso: c.peso == f.weightClass,
      nivel: nivelDe(f),
      nivelTop15: top.isEmpty ? 0 : top.reduce((a, b) => a + b) / top.length,
    );
    return teEcharon && s.porElCinturon ? SitioAlVolver(max(3, s.puesto), eraCampeon: true) : s;
  }

  /// El puesto con el que [f], del mundo, entra en [l]: quien fue campeón allí no
  /// vuelve al montón; los demás, sin ranking.
  int puestoAlLlegar(Fighter f, League l) {
    if (f.age >= 39 || !vitrina.de(f.id).any((p) => p.tipo == TipoDePieza.cinturon && p.org == l.acronym)) return 99;
    final top = [for (final x in getLeagueRanking(l)) if (x.weightClass == f.weightClass && x.rank >= 6 && x.rank <= 15) nivelDe(x)];
    return top.isEmpty || nivelDe(f) >= top.reduce((a, b) => a + b) / top.length - 3 ? 6 : 99;
  }

  /// Lo que pagan a quien ya fue alguien allí: cerca de lo que cobraba.
  int bolsaDeVuelta(League l, int bolsa) {
    final s = sitioAlVolver(l);
    if (s == null || s.puesto > 15) return bolsa;
    return max(bolsa, redondearDinero((comoTeFuisteDe(l)?.bolsa ?? 0) * (s.eraCampeon ? 1.0 : 0.85)));
  }

  /// Cómo te recibirían, para la oferta. Vacío si no has estado o no te guardan
  /// nada.
  String comoVolveriasA(League l) => switch (sitioAlVolver(l)) {
        SitioAlVolver(porElCinturon: true) => 'Nadie te quitó el cinturón. Tu primera pelea sería por él.',
        SitioAlVolver(eraCampeon: true, puesto: final int n) when n <= 15 => 'Vuelves como excampeón: entrarías en el #$n.',
        SitioAlVolver(puesto: final int n) when n <= 15 => 'Se acuerdan de ti: entrarías en el #$n.',
        _ => '',
      };

  /// Cómo te fue en [l]: ganadas, perdidas, empates, por el título y cinturones.
  ({int g, int p, int e, int titulos}) tuPasoPor(League l) {
    int g = 0, p = 0, e = 0, t = 0;
    for (final h in currentFighter.history) {
      if (h.leagueName != l.name) continue;
      if (h.result == 'W') {
        g++;
        if (h.porTitulo) t++;
      } else if (h.result == 'L') {
        p++;
      } else {
        e++;
      }
    }
    return (g: g, p: p, e: e, titulos: t);
  }

  /// Para «gente de casa», lo tuyo es donde naces, no donde peleas.
  double _loQueVeEnTi(League l, PromotoraViva p) {
    final bool deAlli = l.region == paisDelJugador ||
        zonaDeLaLiga(l.region) == zonaDelPais(paisDelJugador) && (l.region == 'Europa' || zonaDelPais(paisDelJugador) != 'Europa');
    return loQueVeEn(p.estrategia, currentFighter, suRegion: deAlli ? l.region : '', region: l.region);
  }

  bool teLlamarian(League l) {
    if (modoDePromotoras == Modo.apagado) return true;
    final LoVuestroCon? c = promotorasDelMundo.contigo[l.acronym];
    if (c != null && c.saldo <= -55) return false;
    final PromotoraViva? p = promotoras.casas[l.acronym];
    return p == null || saludDe(p) != SaludDeLiga.enLasUltimas;
  }

  /// Las ganas que te tiene, en puntos de prestigio.
  double loQueTeQuiere(League l) {
    final PromotoraViva? p = modoDePromotoras == Modo.apagado ? null : promotoraDe(l);
    if (p == null) return 0;
    return _loQueVeEnTi(l, p) + (promotoras.contigo[l.acronym]?.saldo ?? 0) / 16 + creditoDeHistoria(l) * 1.2;
  }

  /// La que te espera porque le diste tu palabra.
  League? get laQueTeEspera {
    final (String, int)? p = promotoras.palabra;
    if (p == null || mesDeHoy > p.$2) return null;
    final League? l = _liga(p.$1);
    return l != null && ligaActiva(l) && currentFighter.reputation + currentAgent.reputationBonus >= l.minReputation - 25 ? l : null;
  }

  /// Después de pelear para ella.
  void trasPelearParaElla({required bool gano, required bool final_, required bool titulo}) {
    final League? l = currentLeague;
    if (l == null || modoDePromotoras == Modo.apagado || entrenando || !_cuenta(l)) return;
    loTuyoCon(l.acronym)
      ..mover((gano ? 3 : 1) + (final_ && gano ? 1.5 : 0) + (titulo ? 2 : 0))
      ..ultimoMes = mesDeHoy;
  }

  /// La bolsa que te pidieron esperar.
  void teLaDejanADeber(int cuanto) {
    final League? l = currentLeague;
    if (!promotoras.aplazada || l == null || cuanto <= 0) return;
    promotoras.aplazada = false;
    promotoras.pendientes.add((org: l.acronym, cuanto: cuanto, mes: mesDeHoy + kMesesDeAplazo, parte: false));
    apuntar('Bolsa aplazada', -cuanto);
    avisosDeTemporada.add('${l.name} te debe esta bolsa: ${enDolares(cuanto)}. Quedasteis en que la cobrarías dentro de $kMesesDeAplazo meses.');
  }

  /// Cierra. Devuelve lo que te debía y ya no cobrarás.
  int cierraLoVuestro(League l) {
    int n = 0;
    for (final x in promotoras.pendientes.where((x) => x.org == l.acronym)) {
      n += x.cuanto;
    }
    promotoras.pendientes.removeWhere((x) => x.org == l.acronym);
    promotoras.aplazada = false;
    if (promotoras.palabra?.$1 == l.acronym) promotoras.palabra = null;
    return n;
  }

  void _elMesContigo(Random r) {
    // Lo que te deben.
    for (final x in promotoras.pendientes.toList()) {
      if (mesDeHoy < x.mes) continue;
      final League? l = _liga(x.org);
      promotoras.pendientes.remove(x);
      if (l == null || !ligaActiva(l)) continue;
      final PromotoraViva? p = promotoras.casas[x.org];
      if (!x.parte && p != null && saludDe(p) == SaludDeLiga.enLasUltimas) {
        promotoras.pendientes.add((org: x.org, cuanto: x.cuanto, mes: mesDeHoy + 3, parte: false));
        alBuzon(l.name, 'No llegan a pagarte los ${enDolares(x.cuanto)} este mes. Te piden tres más.', tipo: 'mercado');
        continue;
      }
      apuntar(x.parte ? 'Tu parte de la promotora' : 'Bolsa atrasada', x.cuanto);
      alBuzon(l.name, x.parte ? 'Salieron adelante. Tu parte: ${enDolares(x.cuanto)}.' : 'Cobras lo que te debían: ${enDolares(x.cuanto)}.', tipo: 'mercado');
      loTuyoCon(x.org).mover(8);
    }
    if (entrenando || isRetired || !isProfessional) return;
    _miraDondeEstas();
    final League? l = currentLeague;
    if (l != null && _cuenta(l)) {
      final LoVuestroCon c = loTuyoCon(l.acronym);
      c
        ..saldo += ((promoterSatisfaction - 50) * 1.4 - c.saldo) * 0.05
        ..ultimoMes = mesDeHoy;
    }
    if (fuera != null || pendingEvent != null || modoDePromotoras == Modo.automatico) return;
    final int cada = (kMesesEntreLiosDePromotora / opciones.realismo.factorDeFrecuencia).round();
    if (mesDeHoy - promotoras.ultimaDecision < cada || r.nextInt(100) >= 26) return;
    for (final x in [...LioDePromotora.values]..shuffle(r)) {
      final RandomEvent? e = lioConTuPromotora(x, r);
      if (e == null) continue;
      promotoras.ultimaDecision = mesDeHoy;
      traer(e);
      return;
    }
  }

  /// Si ya no estás donde estabas: cómo te fuiste, y si faltaste a tu palabra.
  void _miraDondeEstas() {
    final String hoy = currentLeague?.acronym ?? '', antes = promotoras.tuya;
    if (hoy == antes) return;
    promotoras.tuya = hoy;
    final League? vieja = _liga(antes);
    if (vieja != null && _cuenta(vieja)) {
      final LoVuestroCon c = loTuyoCon(antes);
      final bool cerro = !ligaActiva(vieja);
      c.salida = cerro
          ? Salida.cerro
          : rachaParaVolver.containsKey(antes)
              ? Salida.teEcharon
              : c.saldo < -30
                  ? Salida.portazo
                  : Salida.porContrato;
      if (c.salida == Salida.teEcharon) c.mover(-10);
    }
    final League? nueva = currentLeague;
    if (nueva == null || !_cuenta(nueva)) return;
    final (String, int)? dada = promotoras.palabra;
    if (dada != null) {
      promotoras.palabra = null;
      final League? esperaba = _liga(dada.$1);
      if (dada.$1 == hoy) {
        loTuyoCon(hoy).mover(12);
      } else if (esperaba != null && mesDeHoy <= dada.$2) {
        loTuyoCon(dada.$1).mover(-40);
        gestoAnte(Mirada.promotores, -6);
        alBuzon(esperaba.name, 'Nos diste tu palabra y has firmado con ${nueva.name}. No hace falta que contestes.', tipo: 'mercado');
      }
    }
    // Volver a donde ya estuviste.
    final LoVuestroCon? c = promotoras.contigo[hoy];
    final paso = tuPasoPor(nueva);
    if (c != null && c.salida != Salida.ninguna && paso.g + paso.p > 0) {
      final int anos = max(1, (mesDeHoy - c.ultimoMes) ~/ 12);
      recordar(TipoDeHecho.organizacion, org: hoy, quien: [tuId], importancia: 3, datos: {'que': 'vuelves', 'n': anos});
      alBuzon(nueva.name, 'Vuelves a ${nueva.name}. Aquí te fuiste con ${paso.g}-${paso.p}. ${comoTeRecibirian(c.saldo)}', tipo: 'mercado');
      final int fuiste = creditoDeHistoria(nueva);
      if (fuiste >= 3) {
        promoterSatisfaction = min(100, promoterSatisfaction + fuiste * 3);
        noticia('${currentFighter.name} vuelve a ${nueva.name}. En el pasillo de los vestuarios sigue colgada su foto con el cinturón.');
      }
      if (c.saldo >= 15) promoterSatisfaction = min(100, promoterSatisfaction + 12);
      if (c.saldo <= -15) promoterSatisfaction = max(0, promoterSatisfaction - 12);
      c.salida = Salida.ninguna;
    }
  }

  // ── LO QUE TE PIDEN ───────────────────────────────────────────────────────

  void _contentos(int n) => promoterSatisfaction = (promoterSatisfaction + n).clamp(0, 100);

  /// Lo que puede pasarte con una promotora, o null si hoy no pega.
  RandomEvent? lioConTuPromotora(LioDePromotora x, Random r) {
    final League? l = currentLeague;
    final PromotoraViva? p = _laTuya;
    if (l == null || p == null || !_cuenta(l) || contrato == null) return null;
    final bool mal = saludDe(p).index >= SaludDeLiga.enApuros.index;
    return switch (x) {
      LioDePromotora.aplazan => mal && scheduledFight != null && !promotoras.aplazada && !scheduledFight!.boxeo ? _aplazan(l, p, r) : null,
      LioDePromotora.teTantean => _teTantean(l, p, r),
      LioDePromotora.tePidenMenos => mal && currentFighter.rank <= 5 && fightsLeftOnContract >= 2 ? _tePidenMenos(l, p, r) : null,
      LioDePromotora.paisNuevo =>
        p.expansion > 0 && mesDeHoy - p.expansion <= 18 && scheduledFight == null && currentFighter.rank <= 10 ? _paisNuevo(l, p, r) : null,
      LioDePromotora.directorNuevo => mesDeHoy - p.directorDesde <= 5 && scheduledFight == null &&
              _loQueVeEnTi(l, p) < 0
          ? _directorSinTi(l, p, r)
          : null,
      LioDePromotora.recortan => mal ? _recortan(l, p, r) : null,
    };
  }

  RandomEvent _aplazan(League l, PromotoraViva p, Random r) {
    final int debe = scheduledFight!.basePurse;
    return RandomEvent(
      'Nos ha surgido un problema',
      '${p.director} cierra la puerta antes de hablar. A ${l.name} no le salen las cuentas: ${porQueVaAsi(motivoDe(p, l.prestige, mesDeHoy))}.\n'
          'Te pide pelear igual y cobrar dentro de $kMesesDeAplazo meses.',
      'Peleo. Ya me pagaréis',
      'Primero el dinero, luego la jaula',
      (m) {
        m.promotoras.aplazada = true;
        p.caja += 40;
        m._contentos(12);
        m.loTuyoCon(l.acronym).mover(14);
        m.asi(Rasgo.generosidad, 3);
        return 'Te da la mano demasiado rato.\nEsta bolsa te la quedan a deber. Si cierran antes, no hay a quién llamar.';
      },
      (m) {
        m.asi(Rasgo.materialismo, 3);
        m._contentos(-10);
        if (r.nextInt(100) < 60) {
          p.caja -= 60;
          return 'Hace dos llamadas delante de ti. Con la segunda, suda.\nCobrarás ${enDolares(debe)} la misma noche. De quién era ese dinero no te lo dice.';
        }
        m.apuntar('Bolsas', debe ~/ 4);
        m.scheduledFight!.basePurse = (debe * 0.75).round();
        return 'Te paga un cuarto ahora, en un sobre con el membrete de otra empresa.\nEl resto, la noche de la pelea.';
      },
    );
  }

  RandomEvent? _teTantean(League l, PromotoraViva p, Random r) {
    if (fightsLeftOnContract > 2 || currentFighter.rank > 15 || promotoras.palabra != null) return null;
    final List<League> c = [
      for (final x in availableLeagues.where(_cuenta))
        if (x.acronym != l.acronym && ligaActiva(x) && x.prestige >= l.prestige - 4 && x.prestige <= l.prestige + 22 &&
            currentFighter.reputation + currentAgent.reputationBonus >= x.minReputation - 15 && teLlamarian(x) &&
            !p.aliadas.contains(x.acronym))
          x,
    ];
    if (c.isEmpty) return null;
    final Map<String, double> g = {for (final x in c) x.acronym: loQueTeQuiere(x) + (p.roces[x.acronym] ?? 0) / 20 + r.nextDouble() * 3};
    c.sort((a, b) => g[b.acronym]!.compareTo(g[a.acronym]!));
    final League x = c.first;
    final PromotoraViva q = promotoras.casas[x.acronym]!;
    return RandomEvent(
      'Un café que no existe',
      '${q.director} hace los combates de ${x.name}. Ha venido hasta tu ciudad y ha elegido la mesa del fondo.\n'
          'Te quiere cuando acabes tu contrato, pero necesita saberlo hoy. ${l.name} no puede enterarse.',
      'Darle tu palabra',
      'Dejar el café a medias',
      (m) {
        m.promotoras.palabra = (x.acronym, m.mesDeHoy + 30);
        m.loTuyoCon(x.acronym).mover(10);
        m.asi(Rasgo.ambicion, 3);
        if (r.nextInt(100) < 34) {
          m._contentos(-18);
          m._roce(l.acronym, x.acronym, 22);
          return 'Os dais la mano. Será la primera en llamarte, y pagará más.\nAl salir, alguien os hace una foto. Por la noche la tiene ${p.director}.';
        }
        return 'Os dais la mano. Será la primera en llamarte, y pagará más.\nEn ${l.name} no lo sabe nadie. De momento.';
      },
      (m) {
        m.asi(Rasgo.lealtad, 4);
        m.gestoAnte(Mirada.promotores, 3);
        m.loTuyoCon(x.acronym).mover(-6);
        return 'Le dices que ahora no. Paga los dos cafés.\nNo se levanta contigo. Se queda mirando la calle.';
      },
      optionC: 'Contárselo a los tuyos',
      onOptionC: (m) {
        m._contentos(14);
        m._roce(l.acronym, x.acronym, 28);
        m.loTuyoCon(x.acronym).mover(-30);
        m.asi(Rasgo.profesionalidad, 2);
        return '${p.director} te escucha sin interrumpir y apunta un nombre.\nEn ${x.name} ya saben quién se lo contó.';
      },
    );
  }

  RandomEvent _tePidenMenos(League l, PromotoraViva p, Random r) {
    final int hoy = currentContractPurse, menos = redondearDinero(hoy * 0.75);
    final int parte = redondearDinero(hoy * fightsLeftOnContract * 0.9);
    return RandomEvent(
      'Los números encima de la mesa',
      '${p.nombreDelDueno} te enseña las cuentas de ${l.name}. Son peores de lo que decían.\n'
          '«Si las figuras no bajáis, en un año no hay cinturón que ganar.»',
      'Bajarte la bolsa un cuarto',
      'Un contrato es un contrato',
      (m) {
        m.currentContractPurse = menos;
        m.contrato
          ?..bolsa = redondearDinero(m.contrato!.bolsa * 0.75)
          ..bonus = redondearDinero(m.contrato!.bonus * 0.75);
        p
          ..caja += 220
          ..rojos = 0;
        m._contentos(20);
        m.loTuyoCon(l.acronym).mover(22);
        m.gestoAnte(Mirada.promotores, 5);
        m.asi(Rasgo.lealtad, 4);
        return 'Desde hoy, ${enDolares(menos)} por pelea. Otros dos hacen lo mismo al enterarse.\nLa empresa respira. Cuánto, no lo sabe nadie.';
      },
      (m) {
        p.caja -= 60;
        m._contentos(-14);
        m.loTuyoCon(l.acronym).mover(-12);
        m.asi(Rasgo.materialismo, 3);
        return 'Recoge los papeles de uno en uno. «Estás en tu derecho.»\nEsa semana echan a cuatro de la oficina. Uno te llevaba las toallas.';
      },
      optionC: 'Bajar, a cambio de una parte',
      onOptionC: (m) {
        m.currentContractPurse = menos;
        m.contrato
          ?..bolsa = redondearDinero(m.contrato!.bolsa * 0.75)
          ..bonus = redondearDinero(m.contrato!.bonus * 0.75);
        p.caja += 160;
        m.promotoras.pendientes.add((org: l.acronym, cuanto: parte, mes: m.mesDeHoy + 24, parte: true));
        m._contentos(6);
        m.asi(Rasgo.ambicion, 3);
        return 'Desde hoy, ${enDolares(menos)} por pelea. Y un papel con tu nombre: si en dos años siguen abiertos, ${enDolares(parte)} para ti.\nSi no, el papel no vale nada.';
      },
    );
  }

  RandomEvent _paisNuevo(League l, PromotoraViva p, Random r) => RandomEvent(
        'Tu cara en el aeropuerto',
        '${l.name} quiere abrirse sitio en ${p.donde} y allí no la conoce nadie.\n'
            '${p.director} te pide que vayas tú por delante: diez días de entrevistas, mercados y colegios.',
        'Hacer la maleta',
        'Tengo que entrenar',
        (m) {
          final int n = 2500 + m.currentFighter.charisma * 120 + r.nextInt(4000);
          m.currentFighter
            .gainFollowers(n);
          m.fatigue = min(100, m.fatigue + 14);
          m.parar(5, 'Estás en ${p.donde}, de promoción');
          p
            ..caja += 70
            ..moda += 4;
          m._contentos(12);
          m.loTuyoCon(l.acronym).mover(10);
          m.asi(Rasgo.sociabilidad, 3);
          return 'Diez días sin pisar un tatami y con la misma sonrisa.\nEn ${p.donde} ya hay niños que saben decir tu nombre. Lo dicen mal, pero lo dicen.';
        },
        (m) {
          m._contentos(-7);
          m.asi(Rasgo.disciplina, 3);
          return 'Mandan a otro. Lo ves en un cartel de cinco metros, con tu sitio.\nTú has hecho diez días buenos de gimnasio.';
        },
      );

  RandomEvent _directorSinTi(League l, PromotoraViva p, Random r) => RandomEvent(
        'Quien manda ahora no te mira',
        '${p.director} acaba de llegar a ${l.name} y pasa las fichas de la plantilla como quien tira cartas.\n'
            '${queBusca(p.estrategia)} Con la tuya se para poco.',
        'Pedir que te suelten',
        'Convencerle',
        (m) {
          m.asi(Rasgo.autoconfianza, 4);
          m.loTuyoCon(l.acronym).mover(-6);
          m.quedarLibre('${m.currentFighter.name} y ${l.name} separan sus caminos.');
          return 'No discute. Tarda más en encontrar el sello que en decir que sí.\nEres agente libre, sin puesto y sin fecha.';
        },
        (m) {
          final int mano = 30 + m.currentFighter.charisma ~/ 3 + (m.currentFighter.rank <= 5 ? 20 : 0);
          m.asi(Rasgo.perseverancia, 3);
          if (r.nextInt(100) < mano.clamp(20, 85)) {
            m._contentos(14);
            m.loTuyoCon(l.acronym).mover(8);
            m.adelantarLaOferta();
            return 'Le hablas de lo que viene, no de lo que has hecho. Saca tu ficha del montón.\n«Una noche. Enséñamelo.»';
          }
          m._contentos(-12);
          m.loTuyoCon(l.acronym).mover(-5);
          m.enfriarLasOfertas(21);
          return 'Asiente a todo. Eso es lo peor.\nPasan las semanas y el teléfono no suena.';
        },
        optionC: 'Callarte y ganar',
        onOptionC: (m) {
          m._contentos(-4);
          m.currentFighter.morale = min(100, m.currentFighter.morale + 6);
          m.asi(Rasgo.disciplina, 3);
          return 'No dices nada. Pegas su foto por dentro de la taquilla.\nEl próximo que se cruce contigo no tiene la culpa.';
        },
      );

  RandomEvent? _recortan(League l, PromotoraViva p, Random r) {
    final List<Fighter> c = [
      for (final f in equipo)
        if (ligaDeEtiqueta(f.leagueTag) == l.acronym && f.rank > 5 && f.name != currentFighter.name) f,
    ];
    if (c.isEmpty) return null;
    final Fighter f = c[r.nextInt(c.length)];
    return RandomEvent(
      'Una lista en la impresora',
      'Alguien de ${l.name} se ha dejado una hoja en la impresora del hotel. Son los que van a echar.\n'
          'El cuarto nombre es ${f.name}, tu compañero. Desayuna a dos mesas de ti.',
      'Dar la cara por ${f.name}',
      'Contárselo a él',
      (m) {
        m._contentos(-12);
        m.asi(Rasgo.lealtad, 5);
        if (m.currentFighter.rank <= 10 || r.nextInt(100) < 45) {
          p.caja -= 20;
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 3);
          return 'Le dices a ${p.director} que si va él, vas tú detrás. Tacha el nombre de mala gana.\n${f.name} no lo sabrá por ti. Se acaba enterando.';
        }
        m.buscarleOtraCasa(f, l);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 3);
        return '«Tú también tienes contrato», te contesta. Suena a otra cosa.\nLe echan igual. ${f.name} te da un abrazo que dura demasiado.';
      },
      (m) {
        m.buscarleOtraCasa(f, l);
        m.recordar(TipoDeHecho.respeto, quien: [m.idDe(f), m.tuId], importancia: 2);
        m.asi(Rasgo.responsabilidad, 3);
        return 'Lee su nombre dos veces y dobla la hoja.\nEsa tarde ya ha firmado con otra promotora. No le ha dado tiempo a que le echen.';
      },
      optionC: 'Dejar la hoja donde estaba',
      onOptionC: (m) {
        m.buscarleOtraCasa(f, l);
        m._contentos(4);
        m.asi(Rasgo.lealtad, -4);
        if (r.nextInt(100) < 50) {
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId, m.idDe(f)], importancia: 3);
          return 'Le echan el lunes. El martes sabe que tú viste la lista.\nNo te pide explicaciones. Deja de sentarse contigo.';
        }
        return 'Le echan el lunes. Te lo cuenta y pones cara de sorpresa.\nTe sale demasiado bien.';
      },
    );
  }

  // ── CONTARLO ──────────────────────────────────────────────────────────────

  List<(Hecho, String)> historiaDeLaPromotora(League l) => [
        for (final h in archivo.hechos.reversed)
          if (h.tipo == TipoDeHecho.organizacion && (h.org == l.acronym || h.datos['otra'] == l.acronym && h.datos['que'] == 'fusion'))
            if (contarDeLaPromotora(h) case final String t when t.isNotEmpty) (h, t),
      ];

  String contarDeLaPromotora(Hecho h) {
    final String otra = _liga('${h.datos['otra']}')?.name ?? '';
    final String quien = h.quien.isEmpty ? '' : nombreDeId(h.quien.first);
    final Object? n = h.datos['n'], donde = h.datos['donde'];
    final MotivoDeLiga? m = MotivoDeLiga.values.where((x) => x.name == h.datos['por']).firstOrNull;
    final String por = m == null || m == MotivoDeLiga.buenMomento ? '' : ' · ${porQueVaAsi(m)}';
    final Estrategia? e = Estrategia.values.where((x) => x.name == h.datos['e']).firstOrNull;
    return switch (h.datos['que']) {
      'quiebra' => 'Cierra$por',
      'relanzamiento' => 'Vuelve con dueños nuevos',
      'fondo' => 'La compra un fondo de inversión$por',
      'finDelDinero' => 'Se va el fondo que la compró',
      'fusion' => '${_liga(h.org)?.name ?? ''} se une a $otra$por',
      'guerraDeFichajes' => 'Se lleva a la gente de $otra',
      'asaltada' => h.quien.length > 1 ? '$otra le quita a $quien y a ${h.quien.length - 1} más' : '$otra le quita a $quien',
      'sinTele' => 'Se queda sin televisión',
      'cancela' => 'Cancela una noche grande y devuelve las entradas',
      'tele' => 'Vuelve a la televisión',
      'recorta' => 'Recorta gastos$por',
      'prestamo' => 'Pide dinero prestado$por',
      'dueno' => 'La compra $n y paga las deudas$por',
      'director' => e == null ? '$n hace los combates' : '$n hace los combates · ahora busca: ${nombreDeLaEstrategia(e).toLowerCase()}',
      'pais' => 'Se lanza a $donde',
      'paisBien' => 'En $donde ya la conocen',
      'paisMal' => 'Se vuelve de $donde sin llenar',
      'alianza' => 'Se alía con $otra',
      'rompen' => 'Rompe con $otra',
      'vuelves' => n == 1 ? 'Vuelves tú, un año después' : 'Vuelves tú, $n años después',
      _ => '',
    };
  }

  /// Los campeones que más duraron en [l]: nombre, peso, años y defensas.
  List<({String nombre, String peso, int desde, int hasta, int defensas})> epocasDe(League l) {
    final res = <({String nombre, String peso, int desde, int hasta, int defensas})>[];
    historiaTitulos.forEach((k, lista) {
      if (!k.startsWith('${l.acronym}_')) return;
      for (final Reinado x in lista) {
        res.add((nombre: x.nombre, peso: k.substring(l.acronym.length + 1), desde: x.desdeAno, hasta: x.hastaAno, defensas: x.defensas));
      }
    });
    return res..sort((a, b) => b.defensas.compareTo(a.defensas));
  }

  /// Sus campeones de hoy, tú entre ellos si toca.
  List<Fighter> campeonesDe(League l) => [
        for (final peso in weightClasses)
          for (final f in mundo)
            if (f.rank == 0 && f.weightClass == peso && ligaDeEtiqueta(f.leagueTag) == l.acronym) f,
        if (currentLeague?.acronym == l.acronym && currentFighter.rank == 0 && !mundo.contains(currentFighter)) currentFighter,
      ];

  /// Las abiertas, de más a menos, y las que ya no están.
  List<League> get todasLasPromotoras => [
        ...availableLeagues.where(_cuenta).where(ligaActiva).toList()..sort((a, b) => b.prestige.compareTo(a.prestige)),
        ...availableLeagues.where(_cuenta).where((l) => !ligaActiva(l)),
      ];
}
