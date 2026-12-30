// Lo que les pasa a los gimnasios en la partida: quién entrena en cada uno, sus
// cuentas del mes, lo que deciden una vez al año, los que se van, los que
// chocan y quién hereda la escuela de quién. Las reglas, en
// lib/gimnasios_del_mundo.dart. Sin interfaz (test/gimnasios_mundo_test.dart).
import 'dart:math';

import 'archivo.dart';
import 'base.dart';
import 'caracter.dart';
import 'consecuencias.dart';
import 'entrenadores_rivales.dart';
import 'equipo.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'gimnasios_del_mundo.dart';
import 'gym.dart';
import 'historias.dart';
import 'historias_escenas.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'prospectos.dart';
import 'realismo_config.dart';
import 'tecnico.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'reputaciones.dart';
import 'world_sim.dart';
import 'oferta_frases.dart';

/// Dónde entrena alguien y con quién.
class DondeEntrena {
  final String gimnasio;
  final String entrenador;

  /// El gimnasio, si es de los que se siguen de cerca.
  final GimnasioVivo? casa;
  const DondeEntrena(this.gimnasio, this.entrenador, [this.casa]);
}

int _hash(String s) => s.codeUnits.fold(11, (a, c) => (a * 31 + c) & 0x7fffffff);

int prestigioDe(Fighter f) {
  final String? acr = ligaDeEtiqueta(f.leagueTag);
  return acr == null ? 0 : (_prestigios[acr] ?? 0);
}

final Map<String, int> _prestigios = {for (final l in availableLeagues) l.acronym: l.prestige};
final Map<String, String> _regiones = {for (final l in availableLeagues) l.acronym: l.region};

extension GimnasiosDeLaPartida on Manager {
  Modo get modoDeGimnasios => opciones.realismo.modoDe(Sistema.gimnasios);

  /// Los de esta partida. La primera vez que hacen falta, se llenan.
  GimnasiosDelMundo get gimnasiosDelMundo {
    if (gimnasios.vacio && mundo.isNotEmpty) _llenarLosGimnasios();
    return gimnasios;
  }

  GimnasioVivo? gimnasioPorClave(String clave) => gimnasios.casas[clave];

  /// En el que entrenas tú, si no es tuyo.
  GimnasioVivo? get tuCasa => playerGym == null ? gimnasiosDelMundo.casas[currentGym?.clave] : null;

  // ── QUIÉN ENTRENA DÓNDE ───────────────────────────────────────────────────

  /// Dónde entrena [f] y con quién. Todo el mundo entrena en algún sitio; de los
  /// grandes y de su gente se sabe todo, y del resto, dónde y con quién.
  DondeEntrena dondeEntrena(Fighter f) {
    if (identical(f, currentFighter) || f.name == currentFighter.name || companeros.contains(f.name)) {
      final GimnasioVivo? g = tuCasa;
      return DondeEntrena(playerGym?.name ?? currentGym?.name ?? '',
          entrenador?.nombre ?? entrenadorPrincipal?.nombre ?? '', g);
    }
    GimnasioVivo? g = gimnasiosDelMundo.donde(idDe(f));
    final int prestigio = prestigioDe(f);
    if (g == null && prestigio >= 80) {
      // En una liga grande nadie entrena en cualquier sitio.
      final l = [for (final x in gimnasios.abiertos) if (x.nivel >= 4) x];
      if (l.isNotEmpty) {
        g = l[_hash(f.name) % l.length];
        gimnasios.llevar(idDe(f), g, mesDeHoy);
      }
    }
    if (g != null) return DondeEntrena(g.nombre, entrenadorDeLaCasa(g)?.nombre ?? '', g);
    final EntrenadorRival e = entrenadorDe(f.name, prestigio: min(prestigio, 79));
    return DondeEntrena(e.gimnasio, e.nombre);
  }

  Tecnico? entrenadorDeLaCasa(GimnasioVivo g) => tecnicos.fichas[tecnicos.enGimnasio[g.clave] ?? ''];

  /// Los que entrenan en [g] y siguen peleando, de mejor a peor.
  List<Fighter> genteDe(GimnasioVivo g) {
    final l = <Fighter>[
      for (final id in g.gente.keys) ?persona(id),
      if (tuCasa?.clave == g.clave) ...[
        for (final f in equipo) if (!g.gente.containsKey(idDe(f))) f,
      ],
    ];
    int peso(Fighter f) => prestigioDe(f) * 100 + (f.rank == 0 ? 60 : f.rank <= 15 ? 40 - f.rank : 0);
    return l..sort((a, b) => peso(b).compareTo(peso(a)));
  }

  /// Los gimnasios donde se puede entrenar: los de siempre y los que han ido
  /// abriendo.
  List<Gym> get todosLosGimnasios => [
        ...availableGyms,
        if (modoDeGimnasios != Modo.apagado)
          for (final g in gimnasiosDelMundo.casas.values)
            if (g.clave.startsWith('casa.')) gymDe(g),
      ];

  Gym? gymPorClave(String clave) =>
      availableGyms.where((g) => g.clave == clave).firstOrNull ??
      (gimnasios.casas[clave] == null ? null : gymDe(gimnasios.casas[clave]!));

  static final Map<String, Gym> _hechos = {};

  /// Cambias de gimnasio porque quieres: si está en otra ciudad, te mudas.
  /// Devuelve lo que ha pasado, o por qué no se puede.
  String entrenarEn(Gym g) {
    final String? no = porQueNoPuedesIr(g);
    if (no != null) return no;
    final int coste = costeDeIrA(g);
    final BaseDeOperaciones? allí = teMudasPor(g) ? baseDelGimnasio(g) : null;
    if (allí != null) {
      apuntar('Mudanza', -coste);
      mudarteConElGimnasio(g);
    }
    currentGym = g;
    cerrarLaCharlaSiYaNoEsTuyo();
    return allí == null ? 'Entrenas en ${g.name}.' : 'Entrenas en ${g.name} y te mudas a ${allí.ciudad}.';
  }

  String siglasDeLaLiga(String? acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull?.siglas ?? '';

  /// Un gimnasio del mundo como sitio donde entrenar.
  static Gym gymDe(GimnasioVivo g) {
    final Gym? fijo = availableGyms.where((x) => x.clave == g.clave).firstOrNull;
    if (fijo != null) return fijo;
    final GymTier t = g.tier;
    return _hechos['${g.clave}|${g.nombre}|${t.name}|${g.especialidad.name}'] ??= Gym(
      clave: g.clave,
      name: g.nombre,
      description: queEsLaFilosofia(g.filosofia),
      specialty: g.especialidad,
      monthlyCost: const [450, 1300, 3600, 6500][t.index],
      qualityMultiplier: t.index + 1,
      tier: t,
      minReputation: const [0, 18, 55, 88][t.index],
      region: g.region,
    );
  }

  /// Cambia a [f] de gimnasio, y queda escrito por qué. [a] null: se queda sin
  /// uno de los conocidos.
  Hecho? mudar(Fighter f, GimnasioVivo? a, String motivo, {Hecho? causa}) {
    final GimnasiosDelMundo x = gimnasiosDelMundo;
    final int id = idDe(f);
    final GimnasioVivo? de = x.donde(id);
    if (de?.clave == a?.clave) return null;
    x.llevar(id, a, mesDeHoy);
    final (int veces, int ultima) = x.mudanzas[id] ?? (0, 0);
    if (de != null) x.mudanzas[id] = (mesDeHoy - ultima > 36 ? 1 : veces + 1, mesDeHoy);
    final int p = prestigioDe(f);
    if (de != null && p >= 80 && f.rank <= 5) de.sinFigura = mesDeHoy;
    // Si entrenaba contigo, ya no.
    if (de != null && de.clave == tuCasa?.clave && entrenador == null && companeros.remove(f.name)) {
      olvidarSparrings();
      momento('${f.name} se va de ${de.nombre}.');
    }
    return recordar(TipoDeHecho.gimnasio,
        quien: [f],
        causa: causa,
        importancia: p >= 80 && f.rank <= 5 ? 2 : 1,
        datos: {'que': a?.clave ?? '', 'de': de?.clave ?? '', 'por': motivo});
  }

  // ── EL PRIMER DÍA ─────────────────────────────────────────────────────────

  void _llenarLosGimnasios() {
    final int mes = mesDeHoy;
    for (final c in kCasasDeSiempre) {
      gimnasios.casas[c.clave] = GimnasioVivo(
        clave: c.clave,
        nombre: c.nombre,
        region: c.region,
        ciudad: c.ciudad,
        fundado: c.fundado,
        fundador: c.fundador,
        especialidad: c.especialidad,
        filosofia: c.filosofia,
        dueno: c.dueno,
        hoy: c.hoy.toDouble(),
        siempre: c.siempre.toDouble(),
        nivel: c.nivel,
        tecnicos: c.tecnicos,
        cerrado: consecuencias.cerrados.contains(c.clave) ? mes : 0,
      );
      _asegurarEntrenador(gimnasios.casas[c.clave]!, llamado: c.entrenador);
    }
    gimnasios.semilla = tecnicos.semilla;
    final Random r = Random(gimnasios.semilla ^ 0x51ed270b);
    for (final g in gimnasios.casas.values) {
      g.gestion = 95 + r.nextInt(13);
      g.caja = redondeaCien(gastoDe(g) * (2 + r.nextInt(9)));
    }

    // Quién entrena dónde: primero los tuyos, luego cada sitio con la gente de
    // su zona y su nivel.
    final GimnasioVivo? mia = playerGym == null && entrenador == null ? gimnasios.casas[currentGym?.clave] : null;
    if (mia != null) {
      for (final f in equipo) {
        gimnasios.llevar(idDe(f), mia, mes - r.nextInt(30));
      }
    }
    final Set<String> mios = {...companeros, currentFighter.name};
    final Map<String, List<Fighter>> porRegion = {};
    for (final f in mundo) {
      if (f.age > 38 || f.wins + f.losses == 0 || mios.contains(f.name)) continue;
      final String? reg = _regiones[ligaDeEtiqueta(f.leagueTag) ?? ''];
      if (reg != null) (porRegion[reg] ??= []).add(f);
    }
    for (final l in porRegion.values) {
      l.shuffle(r);
      l.sort((a, b) => _tirones(b).compareTo(_tirones(a)));
    }
    for (final c in kCasasDeSiempre) {
      final GimnasioVivo g = gimnasios.casas[c.clave]!;
      if (!g.abierto || c.entrenador != null) continue;
      _llenar(g, [for (final reg in kCanteraDe[g.region] ?? const {'España'}) ...?porRegion[reg]], (g.plazas * 0.7).round(), r);
    }
    // Las esquinas de élite: los del ranking de las ligas grandes que quedan.
    final List<GimnasioVivo> elite = [for (final c in kCasasDeSiempre) if (c.entrenador != null) gimnasios.casas[c.clave]!];
    for (final f in mundo) {
      if (f.rank > 15 || mios.contains(f.name) || prestigioDe(f) < 80 || gimnasios.donde(idDe(f)) != null) continue;
      // El de siempre: el que le tocaba por su nombre.
      final String suyo = entrenadorDe(f.name, prestigio: 99).nombre;
      final GimnasioVivo g = elite.firstWhere((x) => x.fundador == suyo, orElse: () => elite.first);
      if (g.gente.length < g.plazas) gimnasios.llevar(idDe(f), g, mes - r.nextInt(48));
    }
  }

  static double _tirones(Fighter f) => (f.rank <= 5 ? 2 : f.rank <= 15 ? 1 : 0) + prestigioDe(f) / 100;

  void _llenar(GimnasioVivo g, List<Fighter> de, int hasta, Random r) {
    final (double minimo, double maximo) = nivelDeLaCasa(g.nivel);
    for (final f in de) {
      if (g.gente.length >= hasta) break;
      final double n = nivelDe(f);
      if (n < minimo || n > maximo || noVuelve(f) || gimnasios.donde(idDe(f)) != null) continue;
      if (!leEncaja(g.especialidad, f) && r.nextInt(3) > 0) continue;
      if (r.nextInt(100) < 45) continue;
      gimnasios.llevar(idDe(f), g, mesDeHoy - r.nextInt(48));
    }
  }

  void _asegurarEntrenador(GimnasioVivo g, {String? llamado}) {
    if (tecnicos.enGimnasio.containsKey(g.clave) || !g.abierto) return;
    final Tecnico t = tecnicos.nuevo(
      region: g.region,
      nivel: g.tier,
      ano: year,
      llamado: llamado,
      ocupado: (n) => delMundo(n) != null,
      masFama: llamado == null ? 0 : 8,
    );
    tecnicos.enGimnasio[g.clave] = t.clave;
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  Random _azarDelMes(int asunto) => Random(gimnasios.semilla ^ (mesDeHoy * 7919) ^ asunto);

  void mesDeLosGimnasios() {
    if (modoDeGimnasios == Modo.apagado || mundo.isEmpty) return;
    gimnasiosDelMundo;
    _ponerteAlDiaConTuCasa();
    final Random r = _azarDelMes(1);
    for (final g in gimnasios.casas.values.toList()) {
      if (!g.abierto) continue;
      _cuentasDelMes(g, r);
      if (g.abierto && (mesDeHoy + _hash(g.clave)) % 12 == 0) _suAno(g, r);
    }
    _mesDeLosConflictos(r);
  }

  /// Los que entrenan contigo, en su sitio: tu gimnasio propio no es de estos.
  void _ponerteAlDiaConTuCasa() {
    final GimnasioVivo? g = entrenador == null ? tuCasa : null;
    for (final f in equipo) {
      gimnasios.llevar(idDe(f), g, mesDeHoy);
    }
  }

  void _cuentasDelMes(GimnasioVivo g, Random r) {
    final int mes = mesDeHoy;
    double gente = 0;
    int figuras = 0;
    for (final id in g.gente.keys.toList()) {
      final Fighter? f = persona(id);
      if (f == null) {
        gimnasios.llevar(id, null, mes);
        continue;
      }
      final int p = prestigioDe(f);
      gente += loQueSuena(f, p);
      figuras += loQueDeja(f, p);
    }
    final Tecnico? t = entrenadorDeLaCasa(g);
    if (t == null) {
      if (g.sinEntrenador == 0) g.sinEntrenador = mes;
      // El tuyo lo eliges tú.
      if (mes - g.sinEntrenador >= 2 && !_esLaTuya(g)) _buscarEntrenador(g, r);
    } else {
      g.sinEntrenador = 0;
    }
    final double merece = prestigioQueMerece(g, gente: gente, ensena: t?.ensena ?? 20, fama: t?.fama ?? 0);
    g.hoy += (merece - g.hoy) * 0.07;
    if (g.hoy > g.siempre) g.siempre += (g.hoy - g.siempre) * 0.03;

    final int gasto = gastoDe(g, entrenador: t == null ? 0 : valorDelTecnico(t));
    final int neto = ingresoDe(g, figuras: figuras) - gasto;
    g.caja += neto;
    if (g.deuda > 0 && g.caja > gasto * 5) {
      final int paga = min(g.deuda, g.caja - gasto * 5);
      g
        ..deuda -= paga
        ..caja -= paga;
    }
    // Lo que sobra de verdad se lo lleva el dueño.
    if (g.caja > gasto * 36) g.caja -= (g.caja - gasto * 36) ~/ 2;
    if (neto < 0 && g.caja < gasto * 3) {
      g.enRojo++;
    } else if (g.enRojo > 0) {
      g.enRojo--;
    }
    if (g.caja >= 0) return;
    if (g.deuda < gasto * kDeudaMaxima) {
      final int cuanto = redondeaCien(gasto * 4);
      if (g.deuda == 0) _apuntar(g, 'prestamo', importancia: 2, datos: {'n': cuanto, 'por': apuroDe(g, mes, conEntrenador: t != null).name});
      g
        ..deuda += cuanto
        ..caja += cuanto;
      return;
    }
    if (g.enRojo >= kMesesEnRojo) _sigueONoSigue(g, r);
  }

  bool _esLaTuya(GimnasioVivo g) => !isRetired && entrenador == null && tuCasa?.clave == g.clave;

  /// Algo que le pasa a un gimnasio, para siempre en su historia.
  Hecho? _apuntar(GimnasioVivo g, String que,
          {List<Object> quien = const [], int importancia = 3, Hecho? causa, Map<String, Object> datos = const {}}) =>
      recordar(TipoDeHecho.institucion,
          quien: quien, importancia: importancia, causa: causa, datos: {'gim': g.clave, 'que': que, 'nom': g.nombre, ...datos});

  // ── UNA VEZ AL AÑO ────────────────────────────────────────────────────────

  void _suAno(GimnasioVivo g, Random r) {
    final int mes = mesDeHoy;
    final Tecnico? t = entrenadorDeLaCasa(g);
    final int gasto = gastoDe(g, entrenador: t == null ? 0 : valorDelTecnico(t));
    g.gestion = (g.gestion + r.nextInt(7) - 3).clamp(90, 112);
    if (r.nextInt(100) < 14) {
      final int sube = 6 + r.nextInt(9);
      g.alquiler = min(45, g.alquiler + sube);
      _apuntar(g, 'alquiler', importancia: 1, datos: {'n': sube});
    } else if (g.alquiler > 0 && r.nextInt(100) < 14) {
      g.alquiler = max(0, g.alquiler - 10);
    }
    if (t != null && opciones.realismo.activo(Sistema.entrenadores)) _elAnoDelEntrenador(g, t, r);
    _losQueSeVan(g, r);

    if (g.enRojo >= 4) {
      // Primero se recorta; luego, a un sitio más pequeño.
      if (g.tecnicos > 0) {
        g.tecnicos--;
        _apuntar(g, 'recorta', importancia: 2, datos: {'por': apuroDe(g, mes, conEntrenador: t != null).name});
      } else if (g.nivel > 1 && !_esLaTuya(g)) {
        g
          ..nivel = g.nivel - 1
          ..alquiler = 0;
        _apuntar(g, 'reduce', datos: {'por': apuroDe(g, mes, conEntrenador: t != null).name});
        _losQueNoCaben(g, r);
      }
    } else if (g.deuda == 0) {
      const pide = [0.0, 20.0, 32.0, 46.0, 72.0];
      const cuesta = [30000, 110000, 320000, 900000];
      final bool cabe = g.nivel < 4 || gimnasios.abiertos.where((x) => x.nivel == 5).length < kGimnasiosDePrimera;
      if (cabe && g.nivel < 5 && g.caja > gasto * kCajaParaAmpliar && g.caja > cuesta[g.nivel - 1] && g.hoy >= pide[g.nivel]) {
        g
          ..caja -= cuesta[g.nivel - 1]
          ..nivel = g.nivel + 1
          ..amplio = mes;
        _apuntar(g, 'amplia');
      } else if (g.tecnicos < g.nivel + 2 && g.caja > gasto * kCajaParaContratar) {
        g.tecnicos++;
        _apuntar(g, 'especialista', importancia: 1);
      } else if (g.nivel == 5 && g.sedes < 3 && g.caja > gasto * kCajaParaOtraSede) {
        final l = [for (final e in kCiudadesDeRegion.entries) if (e.key != g.region) ...e.value];
        g
          ..sedes = g.sedes + 1
          ..amplio = mes
          ..caja -= gasto * 10;
        _apuntar(g, 'sede', datos: {'donde': l[r.nextInt(l.length)]});
      }
    }
    _losQueLlegan(g, r);
  }

  /// El entrenador cumple años, aprende, se cansa y, un día, lo deja.
  void _elAnoDelEntrenador(GimnasioVivo g, Tecnico t, Random r) {
    final int edad = year - t.nacio;
    final int campeones = g.campeones.where((c) => mesDeHoy - c.$2 <= 12).length;
    // El nombre lo dan los resultados, y se va perdiendo sin ellos.
    t.fama = (t.fama + campeones * 5 + (t.fama > g.hoy ? -1 : 1)).clamp(3, 98);
    if (edad < 52 && r.nextInt(100) < 26) {
      t.ensena = min(96, t.ensena + 1);
    } else if (edad > 61 && r.nextInt(100) < 45) {
      t.ensena = max(25, t.ensena - 1);
    }
    if (edad < 62 || r.nextDouble() >= (edad - 60) * 0.055) return;
    // El tuyo se retira cuando te lo dice a ti.
    if (_esLaTuya(g)) return;
    final int id = idPorNombre(t.nombre);
    final Hecho? h = _apuntar(g, 'jubila', quien: [id], datos: {'e': edad});
    tecnicos.enGimnasio[g.clave] = '';
    g.sinEntrenador = mesDeHoy;
    if (g.siempre >= 55) noticia('${t.nombre} deja los banquillos a los $edad años. Se va de ${g.nombre}.');
    // Con quien le echa de menos se marcha alguno.
    _seVanDetras(g, r, 'entrenador', causa: h, de100: 14);
  }

  /// Alguien se hace cargo: un alumno que ya colgó los guantes, alguien libre o
  /// uno nuevo.
  Tecnico? _buscarEntrenador(GimnasioVivo g, Random r) {
    final Hecho? causa = archivo.hechos.reversed
        .take(400)
        .where((h) => h.tipo == TipoDeHecho.institucion && h.datos['gim'] == g.clave && h.datos['que'] == 'jubila')
        .firstOrNull;
    final List<int> deCasa = [
      for (final (int id, _, _) in g.campeones.reversed)
        if (persona(id) == null && (archivo.fichas[id]?.fin ?? 0) > 0 && year - archivo.fichas[id]!.fin <= 12)
          if (!tecnicos.fichas.keys.any((k) => personas.delCatalogo(k) == id)) id,
    ];
    if (deCasa.isNotEmpty && r.nextInt(100) < 60) {
      final int id = deCasa.first;
      final Tecnico t = _deLaJaulaALaEsquina(id, g.region, r, campeon: true);
      tecnicos.enGimnasio[g.clave] = t.clave;
      _apuntar(g, 'entrenador', quien: [id], causa: causa, datos: const {'deCasa': 1});
      noticia('${t.nombre} vuelve a ${g.nombre}, donde fue campeón, para llevar el gimnasio.');
      return t;
    }
    final Set<String> ocupados = {...tecnicos.enGimnasio.values, for (final s in tecnicos.fuera) ?tecnicos.porNombre(s.nombre)?.clave};
    final List<Tecnico> libres = [
      for (final t in tecnicos.fichas.values)
        if (!ocupados.contains(t.clave) && year - t.nacio < 60 && !tecnicos.aspirantes.any((a) => a.clave == t.clave)) t,
    ];
    final Tecnico t = libres.isNotEmpty && r.nextBool()
        ? libres[r.nextInt(libres.length)]
        : tecnicos.nuevo(region: g.region, nivel: g.tier, ano: year, ocupado: (n) => delMundo(n) != null, joven: r.nextInt(3) == 0);
    tecnicos.enGimnasio[g.clave] = t.clave;
    _apuntar(g, 'entrenador', quien: [idPorNombre(t.nombre)], causa: causa);
    // Quien llega trae su manera de hacer las cosas.
    if (r.nextInt(100) < 35) {
      final Filosofia nueva = Filosofia.values[r.nextInt(Filosofia.values.length)];
      if (nueva != g.filosofia) {
        g.filosofia = nueva;
        _apuntar(g, 'filosofia', importancia: 2, datos: {'f': nueva.name});
      }
    }
    return t;
  }

  /// Un peleador que ya no pelea se pone a enseñar. Haber sido bueno no dice si
  /// sabrá: eso se verá.
  Tecnico _deLaJaulaALaEsquina(int id, String region, Random r, {required bool campeon}) {
    final Ficha ficha = archivo.fichas[id]!;
    final Tecnico t = tecnicos.nuevo(
      region: region,
      nivel: GymTier.medio,
      ano: year,
      llamado: ficha.nombre,
      ocupado: (_) => false,
      pasado: campeon ? Pasado.campeon : Pasado.muchasDerrotas,
      edad: 37 + r.nextInt(6),
      masFama: campeon ? 12 : 0,
    );
    personas.esElMismo(t.clave, id);
    return t;
  }

  /// Los que ya no pintan nada allí: se les queda pequeño, no dan el nivel o el
  /// sitio se cae.
  void _losQueSeVan(GimnasioVivo g, Random r) {
    final (double minimo, double maximo) = nivelDeLaCasa(g.nivel);
    for (final id in g.gente.keys.toList()) {
      final Fighter? f = persona(id);
      if (f == null || mesDeHoy - g.gente[id]! < 10) continue;
      final double n = nivelDe(f);
      final bool figura = f.rank <= 5 && prestigioDe(f) >= 80;
      final bool leal = personalidad(id)[Rasgo.lealtad] >= 62 || g.filosofia == Filosofia.familia;
      String? motivo;
      int de100 = 0;
      if (n > maximo + 1 || (figura && g.hoy < 45)) {
        (motivo, de100) = ('pequeno', 34);
      } else if (n < minimo - 6) {
        (motivo, de100) = ('nivel', 26);
      } else if (g.enApuros) {
        (motivo, de100) = ('apuros', 20);
      } else if ((entrenadorDeLaCasa(g)?.ensena ?? 30) < 48 && f.age <= 29) {
        (motivo, de100) = ('noAprende', 14);
      } else if (figura) {
        (motivo, de100) = ('oferta', 7);
      }
      if (motivo == null || r.nextInt(100) >= (leal ? de100 ~/ 2 : de100)) continue;
      final GimnasioVivo? a = _otroSitio(f, g, r);
      if (a == null) continue;
      mudar(f, a, motivo);
      if (figura && f.rank == 0) noticia('${f.name} deja ${g.nombre} y se va a ${a.nombre}.');
    }
  }

  void _seVanDetras(GimnasioVivo g, Random r, String motivo, {Hecho? causa, required int de100, GimnasioVivo? a}) {
    for (final id in g.gente.keys.toList()) {
      final Fighter? f = persona(id);
      if (f == null || r.nextInt(100) >= de100) continue;
      final GimnasioVivo? sitio = a ?? _otroSitio(f, g, r);
      if (sitio != null) mudar(f, sitio, motivo, causa: causa);
    }
  }

  void _losQueNoCaben(GimnasioVivo g, Random r) {
    final l = [for (final id in g.gente.keys) ?persona(id)]..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
    for (final f in l.take(max(0, l.length - g.plazas))) {
      mudar(f, _otroSitio(f, g, r), 'pequeno');
    }
  }

  /// Adónde iría [f] desde [de]: que le abran la puerta, que haya sitio y, si
  /// puede ser, cerca y de lo suyo.
  GimnasioVivo? _otroSitio(Fighter f, GimnasioVivo de, Random r) {
    final double n = nivelDe(f);
    final String? suya = _regiones[ligaDeEtiqueta(f.leagueTag) ?? ''];
    final bool vetado = noVuelve(f);
    GimnasioVivo? mejor;
    double pm = -1e9;
    for (final g in gimnasios.abiertos) {
      if (g.clave == de.clave || g.gente.length >= g.plazas || (vetado && _esLaTuya(g))) continue;
      final (double minimo, double maximo) = nivelDeLaCasa(g.nivel);
      if (n < minimo - 3 || n > maximo + 3) continue;
      final double p = g.hoy +
          (leEncaja(g.especialidad, f) ? 12 : 0) +
          (g.region == de.region ? 16 : 0) +
          ((kCanteraDe[g.region] ?? const {}).contains(suya) ? 12 : 0) -
          (g.enApuros ? 25 : 0) +
          r.nextInt(26);
      if (p > pm) {
        pm = p;
        mejor = g;
      }
    }
    return mejor;
  }

  /// Los que llaman a la puerta. Una cantera mira a los jóvenes; una casa de
  /// estrellas, el ranking.
  void _losQueLlegan(GimnasioVivo g, Random r) {
    final int hay = g.plazas - g.gente.length;
    if (hay <= 0 || g.enApuros) return;
    final Set<String> cantera = kCanteraDe[g.region] ?? const {'España'};
    final (double minimo, double maximo) = nivelDeLaCasa(g.nivel);
    final l = <(Fighter, double)>[];
    for (final f in mundo) {
      if (f.age > 34 || f.wins + f.losses == 0) continue;
      final String? reg = _regiones[ligaDeEtiqueta(f.leagueTag) ?? ''];
      if (reg == null || (!cantera.contains(reg) && !(g.nivel >= 4 && f.rank <= 5))) continue;
      if (gimnasios.donde(f.id) != null || f.name == currentFighter.name || companeros.contains(f.name) || noVuelve(f)) continue;
      final double n = nivelDe(f);
      if (n < minimo || n > maximo) continue;
      l.add((
        f,
        (g.filosofia == Filosofia.cantera ? (30 - f.age) * 2.0 : 0) +
            (g.filosofia == Filosofia.estrellas ? _tirones(f) * 10 : _tirones(f) * 3) +
            (leEncaja(g.especialidad, f) ? 8 : 0) +
            r.nextInt(14),
      ));
    }
    l.sort((a, b) => b.$2.compareTo(a.$2));
    // No llega todo el mundo a la vez: unos pocos al año, y más si suena.
    final int llegan = min(hay, 1 + r.nextInt(2) + (g.hoy >= 50 ? 1 : 0) + (g.enAuge ? 2 : 0));
    for (final (f, _) in l.take(llegan)) {
      gimnasios.llevar(idDe(f), g, mesDeHoy);
    }
  }

  // ── SEGUIR, VENDERSE, UNIRSE O CERRAR ─────────────────────────────────────

  void _sigueONoSigue(GimnasioVivo g, Random r) {
    final int mes = mesDeHoy;
    final Apuro por = apuroDe(g, mes, conEntrenador: entrenadorDeLaCasa(g) != null);
    final bool tuya = _esLaTuya(g);
    if (tuya && modoDeGimnasios == Modo.completo && !historias.porTipo.containsKey(TipoDeHistoria.cierraTuGimnasio)) {
      // En el tuyo decides tú, cuando se pueda hablar de ello.
      if (pendingEvent == null && !acabaDePasarAlgo && scheduledFight == null) empezarHistoria(TipoDeHistoria.cierraTuGimnasio);
      return;
    }
    // Un comprador: quiere el nombre, no las cuentas.
    if ((g.siempre >= 42 || tuya) && mes - g.vendido > 96 && r.nextInt(100) < (tuya ? 100 : 55)) {
      final Hecho? h = _apuntar(g, 'venta', importancia: 4, datos: {'por': por.name});
      g
        ..dueno = Dueno.inversores
        ..nombreDelDueno = ''
        ..vendido = mes
        ..deuda = 0
        ..caja = redondeaCien(gastoDe(g) * 7)
        ..enRojo = 0
        ..alquiler = 0
        ..gestion = 100 + r.nextInt(9);
      if (g.filosofia == Filosofia.familia || g.filosofia == Filosofia.cantera) {
        g.filosofia = Filosofia.estrellas;
        _apuntar(g, 'filosofia', importancia: 2, causa: h, datos: {'f': g.filosofia.name});
      }
      noticia('${g.nombre} cambia de manos. Debía dinero desde hacía tiempo: ${textoDelApuro(por)}.');
      // A los de siempre no les gusta.
      if (!tuya) _seVanDetras(g, r, 'dueno', causa: h, de100: 16);
      return;
    }
    if (!tuya) {
      final otro = [
        for (final x in gimnasios.abiertos)
          if (x.clave != g.clave && x.region == g.region && x.deuda == 0 && x.caja > gastoDe(x) * 6 && x.hoy >= g.hoy - 5 && !_esLaTuya(x)) x,
      ]..sort((a, b) => b.hoy.compareTo(a.hoy));
      if (otro.isNotEmpty && r.nextInt(100) < 50 && _puedeFaltar(g)) {
        final GimnasioVivo x = otro.first;
        final Hecho? h = _apuntar(g, 'fusion', importancia: 4, datos: {'con': x.clave, 'por': por.name});
        _apuntar(x, 'absorbe', causa: h, datos: {'con': g.clave});
        x
          ..caja -= min(x.caja, g.deuda ~/ 3)
          ..siempre = min(99, x.siempre + g.siempre * 0.05);
        noticia('${g.nombre} se une a ${x.nombre}: ${textoDelApuro(por)}.');
        _seApaga(g, h, r, alli: x);
        return;
      }
      if (_puedeFaltar(g)) {
        final Hecho? h = _apuntar(g, 'cierra', importancia: 4, datos: {'por': por.name, 'n': year - g.fundado});
        noticia('Cierra ${g.nombre} después de ${year - g.fundado} años: ${textoDelApuro(por)}.');
        _seApaga(g, h, r);
        return;
      }
    }
    // Nadie lo compra y nadie quiere que cierre: lo sacan adelante entre todos.
    g
      ..deuda = g.deuda ~/ 3
      ..caja = redondeaCien(gastoDe(g) * 3)
      ..enRojo = 0
      ..alquiler = 0
      ..gestion = 100;
    _apuntar(g, 'salvado', datos: {'por': por.name});
  }

  /// Si el mundo se puede quedar sin él: que quede otro en su zona, sitio para
  /// empezar y no demasiado pocos.
  bool _puedeFaltar(GimnasioVivo g) {
    if (gimnasios.abiertos.length <= 18) return false;
    if (gimnasios.abiertos.where((x) => x.region == g.region).length < 2) return false;
    final Gym? fijo = availableGyms.where((x) => x.clave == g.clave).firstOrNull;
    if (fijo == null) return true;
    // El de tu barrio tiene su propia historia, y donde estás tú decides tú.
    if (g.clave == availableGyms.first.clave || g.clave == currentGym?.clave) return false;
    return puedeCerrar(fijo) && consecuencias.deDondeTeFuiste != g.clave && consecuencias.fuera?.gimnasio != g.clave;
  }

  /// Se apagan las luces: cada uno se busca otro sitio, y su historia se queda.
  void _seApaga(GimnasioVivo g, Hecho? h, Random r, {GimnasioVivo? alli}) {
    final int mes = mesDeHoy;
    for (final id in g.gente.keys.toList()) {
      final Fighter? f = persona(id);
      final GimnasioVivo? a = f == null
          ? null
          : alli != null && alli.gente.length < alli.plazas
              ? alli
              : _otroSitio(f, g, r);
      f == null ? gimnasios.llevar(id, null, mes) : mudar(f, a, 'cierre', causa: h);
    }
    g
      ..cerrado = mes
      ..caja = 0
      ..deuda = 0
      ..enRojo = 0;
    if (availableGyms.any((x) => x.clave == g.clave)) consecuencias.cerrados.add(g.clave);
    // Quien entrenaba allí: a otro sitio que lo necesite, a abrir el suyo o a casa.
    final Tecnico? t = entrenadorDeLaCasa(g);
    tecnicos.enGimnasio.remove(g.clave);
    if (t == null) return;
    final GimnasioVivo? libre = gimnasios.abiertos.where((x) => (tecnicos.enGimnasio[x.clave] ?? '').isEmpty && !_esLaTuya(x)).firstOrNull;
    if (libre != null) {
      tecnicos.enGimnasio[libre.clave] = t.clave;
      _apuntar(libre, 'entrenador', quien: [idPorNombre(t.nombre)], causa: h);
    } else if (year - t.nacio < 58 && gimnasios.abiertos.length < kGimnasiosAbiertos && r.nextInt(100) < 35) {
      abrirGimnasio(t, causa: h, r: r, ciudad: g.ciudad);
    }
  }

  /// Lo que ya decidiste tú sobre un gimnasio, también en su historia.
  void tuGimnasioCierra(Gym g) {
    final GimnasioVivo? x = gimnasiosDelMundo.casas[g.clave];
    if (x == null || !x.abierto) return;
    final Hecho? h = _apuntar(x, 'cierra', quien: [tuId], importancia: 4, datos: {
      'por': apuroDe(x, mesDeHoy, conEntrenador: true).name,
      'n': year - x.fundado,
    });
    _seApaga(x, h, _azarDelMes(3));
  }

  /// Lo que debe el tuyo cuando el dueño te lo cuenta: sus cuentas dicen lo
  /// mismo que él.
  void tuGimnasioDebe(Gym g, int cuanto) {
    final GimnasioVivo? x = gimnasiosDelMundo.casas[g.clave];
    if (x == null || !x.abierto) return;
    x
      ..deuda = max(x.deuda, cuanto)
      ..caja = min(x.caja, 0)
      ..enRojo = max(x.enRojo, 4);
  }

  void tuGimnasioSeSalva(Gym g) {
    final GimnasioVivo? x = gimnasiosDelMundo.casas[g.clave];
    if (x == null || !x.abierto) return;
    x
      ..deuda = 0
      ..caja = max(x.caja, redondeaCien(gastoDe(x) * 6))
      ..enRojo = 0
      ..alquiler = 0;
    _apuntar(x, 'loSalvas', quien: [tuId], importancia: 4);
  }

  void tuGimnasioCambiaDeDueno(Gym g) {
    final GimnasioVivo? x = gimnasiosDelMundo.casas[g.clave];
    if (x == null || !x.abierto || x.vendido == mesDeHoy) return;
    x
      ..dueno = Dueno.inversores
      ..nombreDelDueno = ''
      ..vendido = mesDeHoy
      ..deuda = 0
      ..caja = max(x.caja, redondeaCien(gastoDe(x) * 8));
    _apuntar(x, 'venta', quien: [tuId], importancia: 4, datos: {'por': apuroDe(x, mesDeHoy, conEntrenador: true).name});
  }

  // ── ABRIR UNO NUEVO ───────────────────────────────────────────────────────

  /// [t] abre su propio gimnasio.
  GimnasioVivo abrirGimnasio(Tecnico t, {Hecho? causa, Random? r, String? ciudad, String? nombre}) {
    final Random x = r ?? _azarDelMes(5);
    final List<String> ciudades = kCiudadesDeRegion[t.region] ?? kCiudadesDeRegion['España']!;
    final String apellido = apellidoDe(t.nombre);
    final Set<String> usados = {for (final g in gimnasios.casas.values) g.nombre};
    final String como = nombre ??
        ['Gimnasio $apellido', 'Escuela $apellido', 'Academia $apellido', 'Club $apellido'].firstWhere((n) => !usados.contains(n),
            orElse: () => 'Gimnasio ${t.nombre}');
    final GimnasioVivo g = GimnasioVivo(
      clave: 'casa.n${++gimnasios.creados}',
      nombre: como,
      region: t.region,
      ciudad: ciudad ?? ciudades[x.nextInt(ciudades.length)],
      fundado: year,
      fundador: t.nombre,
      especialidad: GymSpecialty.values[x.nextInt(GymSpecialty.values.length)],
      filosofia: Filosofia.values[x.nextInt(Filosofia.values.length)],
      dueno: Dueno.entrenador,
      hoy: 8 + t.fama * 0.2,
      siempre: 6,
      nivel: t.fama >= 55 ? 2 : 1,
      tecnicos: 0,
      gestion: 96 + x.nextInt(12),
    );
    g.caja = redondeaCien(gastoDe(g) * 8);
    gimnasios.casas[g.clave] = g;
    tecnicos.enGimnasio
      ..removeWhere((_, c) => c == t.clave)
      ..[g.clave] = t.clave;
    _apuntar(g, 'funda', quien: [idPorNombre(t.nombre)], importancia: 4, causa: causa);
    return g;
  }

  // ── EL AÑO ────────────────────────────────────────────────────────────────

  /// Los que han colgado los guantes: alguno se queda a enseñar.
  void seRetiranDelMundo(List<Fighter> retirados) {
    if (modoDeGimnasios == Modo.apagado || gimnasios.vacio) return;
    final Random r = _azarDelMes(7);
    int abiertos = 0;
    for (final f in retirados) {
      final int id = idDe(f);
      final GimnasioVivo? g = gimnasios.donde(id);
      gimnasios.llevar(id, null, mesDeHoy);
      final bool campeon = f.titleWins > 0 || f.rank == 0 || (g?.campeones.any((c) => c.$1 == id) ?? false);
      if (g == null || archivo.fichas[id] == null || (!campeon && f.rank > 15)) continue;
      final Hecho? causa = archivo.de(id).where((h) => h.tipo == TipoDeHecho.retirada).lastOrNull;
      final int dado = r.nextInt(100);
      if (abiertos == 0 && dado < (campeon ? 16 : 7) && gimnasios.abiertos.length < kGimnasiosAbiertos) {
        abiertos++;
        final Tecnico t = _deLaJaulaALaEsquina(id, g.region, r, campeon: campeon);
        final GimnasioVivo nuevo = abrirGimnasio(t, causa: causa, r: r);
        noticia('${f.name} cuelga los guantes y abre su gimnasio en ${nuevo.ciudad}: ${nuevo.nombre}.');
      }
    }
  }

  /// Un cinturón ganado entrenando allí.
  void cinturonParaSuGimnasio(Fighter f, String org) {
    if (gimnasios.vacio || (_prestigios[org] ?? 0) < 35) return;
    final int id = idDe(f);
    final GimnasioVivo? g = f.name == currentFighter.name ? (entrenador == null ? tuCasa : null) : gimnasios.donde(id);
    if (g == null || !g.abierto || g.campeones.any((c) => c.$1 == id && c.$3 == org && mesDeHoy - c.$2 < 36)) return;
    g.campeones.add((id, mesDeHoy, org));
    if (g.campeones.length > 60) g.campeones.removeAt(0);
  }

  /// Lo que se espera de cada uno, una vez al año: sube o baja por lo que ha
  /// vivido, con tope, y lo que sube en el mundo es lo que baja.
  void anoDelPotencial() {
    if (opciones.realismo.modoDe(Sistema.potencial) == Modo.apagado || modoDeGimnasios == Modo.apagado || mundo.isEmpty) return;
    gimnasiosDelMundo;
    final Random r = _azarDelMes(11);
    final List<(Fighter, int, String)> suben = [], bajan = [];
    for (final g in gimnasios.abiertos) {
      final Tecnico? t = entrenadorDeLaCasa(g);
      for (final e in g.gente.entries) {
        final Fighter? f = persona(e.key);
        if (f == null || identical(f, currentFighter)) continue;
        final (int veces, int ultima) = gimnasios.mudanzas[e.key] ?? (0, 0);
        int kos = 0;
        for (final h in f.history) {
          if (h.result != 'L' || !h.method.contains('KO')) break;
          kos++;
        }
        final x = cambioDeTecho(
          f,
          ensena: t?.ensena ?? 35,
          encaja: leEncaja(g.especialidad, f),
          enApuros: g.enApuros,
          mesesAlli: mesDeHoy - e.value,
          mudanzasRecientes: mesDeHoy - ultima <= 18 ? veces : 0,
          kosSeguidos: kos,
          fijo: kProspectosFijos.containsKey(f.nombreOriginal ?? f.name),
          nivel: nivelDe(f),
          dado: r.nextDouble(),
        );
        if (x != null) (x.$1 > 0 ? suben : bajan).add((f, x.$1, x.$2));
      }
    }
    suben.shuffle(r);
    bajan.shuffle(r);
    // Se reparte de uno en uno, para que el nivel del mundo no se mueva.
    int saldo = 0;
    while (saldo >= 0 ? bajan.isNotEmpty || (saldo > -1 && suben.isNotEmpty) : suben.isNotEmpty) {
      final (Fighter f, int n, String por) = saldo > 0 || (suben.isEmpty && bajan.isNotEmpty)
          ? bajan.removeLast()
          : saldo < 0 || suben.isNotEmpty
              ? suben.removeLast()
              : bajan.removeLast();
      saldo += moverTechoDe(f, n, por);
      if (saldo > 0 && bajan.isEmpty || saldo < 0 && suben.isEmpty) break;
    }
  }

  /// Cambia lo que se espera de [f], hasta los topes. Devuelve lo que se movió.
  int moverTechoDe(Fighter f, int cuanto, String por) {
    final int id = idDe(f);
    final (int total, int ano, int este) = gimnasios.techos[id] ?? (0, 0, 0);
    final int yaEste = ano == year ? este : 0;
    int n = cuanto.clamp(-kTechoNpcAlAno - min(0, yaEste), kTechoNpcAlAno - max(0, yaEste));
    n = n.clamp(-kTechoNpcEnTotal - total, kTechoNpcEnTotal - total);
    final int nuevo = (f.potentialCap + n).clamp(min(f.potentialCap, nivelDe(f).ceil()), max(f.potentialCap, kTechoDelMundo));
    n = nuevo - f.potentialCap;
    if (n == 0) return 0;
    f.potentialCap = nuevo;
    gimnasios.techos[id] = (total + n, year, yaEste + n);
    recordar(TipoDeHecho.proyeccion, quien: [f], importancia: n.abs() > 1 ? 2 : 1, datos: {
      'n': n,
      'por': por,
      if (gimnasios.donde(id) case final GimnasioVivo g) ...{'gim': g.clave, if (entrenadorDeLaCasa(g) case final Tecnico t) 'con': t.nombre},
    });
    return n;
  }

  // ── DOS A POR LO MISMO ────────────────────────────────────────────────────

  void _mesDeLosConflictos(Random r) {
    if (!opciones.realismo.activo(Sistema.companeros) || !opciones.realismo.activo(Sistema.conflictos)) return;
    final int mes = mesDeHoy;
    for (final c in gimnasios.conflictos) {
      if (c.estado != EstadoDelConflicto.abierto && !(c.estado == EstadoDelConflicto.sinArreglo && mes - c.ultimo >= 12 && r.nextInt(100) < 12)) continue;
      _sigueElConflicto(c, r);
    }
    gimnasios.conflictos.removeWhere((c) => c.estado != EstadoDelConflicto.abierto && mes - c.ultimo > 72);
    for (final g in gimnasios.abiertos) {
      if (r.nextInt(100) >= 9 || gimnasios.conflictos.any((c) => c.donde == g.clave && c.estado == EstadoDelConflicto.abierto)) continue;
      final Map<String, List<Fighter>> porCinturon = {};
      for (final id in g.gente.keys) {
        final Fighter? f = persona(id);
        if (f != null && f.rank <= 5) (porCinturon['${f.leagueTag}|${f.weightClass}'] ??= []).add(f);
      }
      final l = [for (final x in porCinturon.values) if (x.length >= 2) x];
      if (l.isEmpty) continue;
      final List<Fighter> dos = (l[r.nextInt(l.length)]..sort((a, b) => a.rank.compareTo(b.rank))).take(2).toList();
      final int a = idDe(dos[0]), b = idDe(dos[1]);
      if (gimnasios.conflictos.any((c) => c.entre(a, b))) continue;
      empiezaUnConflicto(g, a, b, r);
    }
  }

  ConflictoDeGimnasio empiezaUnConflicto(GimnasioVivo g, int a, int b, Random r) {
    // Quien más tiempo lleva suele tener al entrenador de su parte; con uno
    // paciente, ninguno.
    final Tecnico? t = entrenadorDeLaCasa(g);
    final bool tira = r.nextInt(100) < (t?.habla == FormaDeHablar.calida ? 25 : t?.habla == FormaDeHablar.seca ? 65 : 48);
    final int antiguo = (g.gente[a] ?? mesDeHoy) <= (g.gente[b] ?? mesDeHoy) ? a : b;
    // Quien aprieta es el de abajo.
    final Hecho? h = recordar(TipoDeHecho.provocacion,
        quien: [b, a], importancia: 2, datos: {'que': 'mismoCinturon', 'gim': g.clave});
    final c = ConflictoDeGimnasio(g.clave, a, b, desde: mesDeHoy, origen: h?.id ?? 0, prefiere: tira ? antiguo : 0);
    gimnasios.conflictos.add(c);
    return c;
  }

  void _sigueElConflicto(ConflictoDeGimnasio c, Random r) {
    final GimnasioVivo? g = gimnasios.casas[c.donde];
    final Fighter? a = persona(c.a), b = persona(c.b);
    if (g == null || !g.abierto || a == null || b == null || !g.gente.containsKey(c.a) || !g.gente.containsKey(c.b)) {
      c
        ..estado = EstadoDelConflicto.seFueUno
        ..ultimo = mesDeHoy;
      return;
    }
    if (_esLaTuya(g) && !c.preguntado && companeros.contains(a.name) && companeros.contains(b.name)) {
      if (modoDeGimnasios == Modo.completo && pendingEvent == null && !acabaDePasarAlgo && injuredWeeks == 0 && scheduledFight == null) {
        c.preguntado = true;
        pendingEvent = _dosDeLosTuyos(c, g, a, b);
      }
      return;
    }
    final Tecnico? t = entrenadorDeLaCasa(g);
    final Personalidad pa = personalidad(c.a), pb = personalidad(c.b);
    acabaElConflicto(
        c,
        comoSigue(
          mano: t == null ? 10 : (t.ensena + (t.habla == FormaDeHablar.calida ? 25 : 0)).clamp(0, 100),
          tiraPorUno: c.prefiere != 0,
          egoA: pa[Rasgo.ego],
          egoB: pb[Rasgo.ego],
          meses: mesDeHoy - c.desde,
          dado: r.nextDouble(),
        ),
        r);
  }

  /// Cómo queda, y lo que recuerda cada uno.
  void acabaElConflicto(ConflictoDeGimnasio c, EstadoDelConflicto e, Random r, {int seVa = 0}) {
    if (e == EstadoDelConflicto.abierto) return;
    final GimnasioVivo? g = gimnasios.casas[c.donde];
    final Hecho? origen = archivo.hecho(c.origen);
    c
      ..estado = e
      ..ultimo = mesDeHoy;
    if (e == EstadoDelConflicto.enPaz) {
      recordar(TipoDeHecho.respeto, quien: [c.b, c.a], importancia: 2, causa: origen, datos: {'que': 'mismoCinturon', 'gim': c.donde});
      return;
    }
    if (e == EstadoDelConflicto.sinArreglo) {
      recordar(TipoDeHecho.desplante, quien: [c.b, c.a], importancia: 2, causa: origen, datos: {'que': 'mismoCinturon', 'gim': c.donde});
      return;
    }
    // Se va quien no tiene al entrenador de su parte; si no tira por nadie, el
    // que peor lo lleva.
    final int quien = seVa != 0
        ? seVa
        : c.prefiere != 0
            ? (c.prefiere == c.a ? c.b : c.a)
            : personalidad(c.a)[Rasgo.ego] >= personalidad(c.b)[Rasgo.ego]
                ? c.a
                : c.b;
    final Fighter? f = persona(quien);
    final Hecho? h = recordar(TipoDeHecho.desplante,
        quien: [quien, quien == c.a ? c.b : c.a], importancia: 2, causa: origen, datos: {'que': 'seVa', 'gim': c.donde});
    if (f == null || g == null) return;
    final GimnasioVivo? otro = _otroSitio(f, g, r);
    mudar(f, otro, 'conflicto', causa: h);
    if (prestigioDe(f) >= 80 && otro != null) {
      noticia('${f.name} deja ${g.nombre}: dos en el mismo gimnasio querían el mismo cinturón.');
    }
  }

  RandomEvent _dosDeLosTuyos(ConflictoDeGimnasio c, GimnasioVivo g, Fighter a, Fighter b) {
    final Random r = _azarDelMes(13);
    final Tecnico? t = entrenadorDeLaCasa(g);
    final Fighter favorito = c.prefiere == c.b ? b : a, otro = identical(favorito, a) ? b : a;
    return RandomEvent(
      'Dos de los tuyos, un cinturón',
      '${a.name} y ${b.name} quieren lo mismo y solo cabe uno. Ya no se dan la mano al acabar.\n'
          '${c.prefiere != 0 && t != null ? '${t.nombre} dice que no toma partido, pero siempre coge las manoplas con ${favorito.name}.' : 'Nadie del gimnasio quiere meterse.'}\n'
          'Los dos te preguntan a ti.',
      'Sentarles a hablar',
      'Decir que le toca a ${otro.name}',
      (m) {
        m.asi(Rasgo.cooperacion, 4);
        final int mano = 45 + (m.casa.gestos[Mirada.gimnasio] ?? 0) - m.personalidad(c.a)[Rasgo.ego] ~/ 6 - m.personalidad(c.b)[Rasgo.ego] ~/ 6 + 18;
        if (r.nextInt(100) < mano.clamp(20, 80)) {
          m.acabaElConflicto(c, EstadoDelConflicto.enPaz, r);
          m.gestoAnte(Mirada.gimnasio, 9);
          for (final x in [c.a, c.b]) {
            m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, x], importancia: 3);
          }
          return 'Tres horas en el vestuario con la puerta cerrada. Salen sin mirarse, pero salen juntos.\nEl que llegue primero, que pelee. El otro le hará los asaltos.';
        }
        m.gestoAnte(Mirada.gimnasio, 2);
        m.acabaElConflicto(c, EstadoDelConflicto.sinArreglo, r);
        return 'Empieza bien. A los diez minutos, uno de los dos tira una silla.\nSiguen entrenando allí, cada uno en una esquina.';
      },
      (m) {
        m.asi(Rasgo.lealtad, 3);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, idDe(otro)], importancia: 3);
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, idDe(favorito)], importancia: 3);
        m.gestoAnte(Mirada.gimnasio, -4);
        m.acabaElConflicto(c, EstadoDelConflicto.seFueUno, r, seVa: idDe(favorito));
        return '${otro.name} no se lo esperaba. ${favorito.name} tampoco.\nEl lunes hay una taquilla vacía, y a quien se fue lo vas a volver a ver.';
      },
      optionC: 'No es asunto tuyo',
      onOptionC: (m) {
        m.asi(Rasgo.prudencia, 3);
        m.gestoAnte(Mirada.gimnasio, -2);
        return 'Les dices que lo arreglen ellos. Durante semanas se entrena sin música.\nLo que pase entre ellos ya no depende de ti.';
      },
    );
  }

  // ── LO QUE SE LEE ─────────────────────────────────────────────────────────

  /// Lo que ha pasado en [g], lo último primero.
  List<(Hecho, String)> historiaDe(GimnasioVivo g) => [
        for (final h in archivo.hechos.reversed)
          if (h.tipo == TipoDeHecho.institucion && h.datos['gim'] == g.clave)
            if (contarDelGimnasio(h) case final String t when t.isNotEmpty) (h, t),
      ];

  String _nombreDeCasa(Object? clave) => gimnasios.casas['$clave']?.nombre ?? availableGyms.where((g) => g.clave == clave).firstOrNull?.name ?? '';

  String contarDelGimnasio(Hecho h) {
    final String quien = h.quien.isEmpty ? '' : nombreDeId(h.quien.first);
    final Apuro? a = Apuro.values.where((x) => x.name == h.datos['por']).firstOrNull;
    final String por = a == null ? '' : ' · ${textoDelApuro(a)}';
    final Object? n = h.datos['n'], edad = h.datos['e'], donde = h.datos['donde'];
    final String otro = _nombreDeCasa(h.datos['con']);
    return switch (h.datos['que']) {
      'funda' => 'Lo abre $quien',
      'amplia' => 'Se cambia a un local más grande',
      'reduce' => 'Se muda a un local más pequeño$por',
      'especialista' => 'Contrata a un especialista más',
      'recorta' => 'Prescinde de un técnico$por',
      'prestamo' => 'Pide un préstamo de \$${cifraClara((n as num?)?.toInt() ?? 0)}$por',
      'alquiler' => 'Le suben el alquiler un $n%',
      'sede' => 'Abre otra sede en $donde',
      'jubila' => '$quien lo deja a los $edad años',
      'entrenador' => h.datos.containsKey('deCasa') ? '$quien, campeón de la casa, se queda a llevarlo' : 'Llega $quien para llevar el equipo',
      'filosofia' => 'Cambia la manera de entrenar: ${nombreDeFilosofia(Filosofia.values.where((f) => f.name == h.datos['f']).firstOrNull ?? Filosofia.familia).toLowerCase()}',
      'venta' => 'Cambia de dueño$por',
      'fusion' => 'Se une a $otro$por',
      'absorbe' => 'Se le une $otro',
      'cierra' => 'Cierra después de $n años$por',
      'salvado' => 'Lo salvan entre todos los que entrenan allí',
      'loSalvas' => 'Lo salvas tú',
      _ => '',
    };
  }

  /// Por qué [f] cambió de sitio, en una línea.
  String porQueSeMudo(Hecho h) {
    final String a = _nombreDeCasa(h.datos['que']), de = _nombreDeCasa(h.datos['de']);
    final String motivo = switch (h.datos['por']) {
      'pequeno' => 'se le quedaba pequeño',
      'nivel' => 'no daba el nivel de allí',
      'apuros' => 'aquello se caía',
      'noAprende' => 'no aprendía',
      'oferta' => 'le hicieron una buena oferta',
      'entrenador' => 'se fue su entrenador',
      'dueno' => 'cambió el dueño',
      'cierre' => 'cerró',
      'conflicto' => 'dos querían el mismo cinturón',
      _ => '',
    };
    if (de.isEmpty) return '';
    final String que = a.isEmpty ? 'Deja $de' : 'De $de a $a';
    return motivo.isEmpty ? que : '$que · $motivo';
  }

  /// Su última mudanza, en una línea. Vacío si no se sabe de ninguna.
  String ultimaMudanza(Fighter f) {
    final Hecho? h = archivo.de(idDe(f)).where((x) => x.tipo == TipoDeHecho.gimnasio).lastOrNull;
    return h == null ? '' : porQueSeMudo(h);
  }

  /// La última vez que cambió lo que se espera de [f], y por qué. Vacío si nunca.
  String ultimoCambioDeTecho(Fighter f) {
    final Hecho? h = archivo.de(idDe(f)).where((x) => x.tipo == TipoDeHecho.proyeccion).lastOrNull;
    if (h == null) return '';
    final Object? por = h.datos['por'], con = h.datos['con'];
    return porQueCambiaElTecho('$por', entrenador: con == null ? '' : '$con', gimnasio: _nombreDeCasa(h.datos['gim']));
  }

  /// Los años que pasaste tú en un gimnasio: desde y hasta (0: sigues).
  List<(int, int)> tusAnosEn(String clave) {
    final l = <(int, int)>[];
    int desde = 0;
    for (final h in archivo.de(tuId)) {
      if (h.tipo != TipoDeHecho.gimnasio || h.quien.first != tuId) continue;
      if (h.datos['que'] == clave) {
        if (desde == 0) desde = h.ano;
      } else if (desde != 0) {
        l.add((desde, h.ano));
        desde = 0;
      }
    }
    if (desde != 0) l.add((desde, playerGym == null && currentGym?.clave == clave ? 0 : year));
    return l;
  }

  // ── LO QUE TE DA A TI ─────────────────────────────────────────────────────

  /// Lo que cambia tu ritmo el gimnasio donde entrenas, en tanto por ciento, y
  /// en qué. Lo que enseñan de verdad allí se te pega; uno que se cae, estorba.
  int ritmoDeTuCasa(String? area) {
    if (!peleasTu || fuera != null || modoDeGimnasios == Modo.apagado || gimnasios.vacio) return 0;
    final GimnasioVivo? g = tuCasa;
    if (g == null) return 0;
    final bool suyo = switch (g.especialidad) {
      GymSpecialty.striking => area == 'striking',
      GymSpecialty.wrestling => area == 'grappling' || area == 'defense',
      GymSpecialty.bjj => area == 'submissions',
      GymSpecialty.grappling => area == 'grappling' || area == 'submissions',
      _ => false,
    };
    return (suyo ? 6 : 0) + (g.enApuros ? -6 : (g.enAuge && g.hoy >= 55 ? 2 : 0));
  }
}
