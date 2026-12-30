// Tu gente, en la partida: quién te entrena, qué le pasa, quién se lo quiere
// llevar, lo que le dices, lo que decide y lo que viene después. Las reglas
// están en lib/oferta_al_tecnico.dart y quién es cada uno, en
// lib/tecnico.dart. Las pantallas, en lib/tecnico_screen.dart.
//
// Con el sistema apagado (lib/realismo_config.dart) no hay entrenador con
// nombre ni ofertas: el equipo funciona como siempre.
// (test/tecnicos_en_la_partida_test.dart)
import 'consecuencias.dart';
import 'dart:math';

import 'archivo.dart';
import 'azar.dart';
import 'caracter.dart';
import 'catalogo.dart';
import 'equipo_tecnico.dart';
import 'fighter.dart';
import 'gym.dart';
import 'league.dart';
import 'fuera_de_casa.dart';
import 'manager.dart';
import 'memoria.dart';
import 'mensajes.dart';
import 'oferta_al_tecnico.dart';
import 'oferta_frases.dart';
import 'oferta_giros.dart';
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'shop.dart';
import 'tecnico.dart';
import 'tecnicos_despues.dart';
import 'tu_gente.dart';
import 'equipo.dart';
import 'gimnasios_de_la_partida.dart';
import 'entrenadores_rivales.dart';

/// El papel de quien te entrena.
const String kEntrenadorPrincipal = 'Entrenador principal';

/// Dónde trabaja quien se vino contigo a tu gimnasio.
const String kEnTuGimnasio = 'propio';

/// Alguien que podría entrenarte ahora.
class Aspirante {
  final String clave;

  /// Lo que pide que le pongas tú al mes.
  final int plus;
  final PorQueSuena porQue;
  const Aspirante(this.clave, this.plus, this.porQue);

  List<Object> toRow() => [clave, plus, porQue.name];

  static Aspirante? fromRow(Object? r) {
    if (r is! List || r.length < 3) return null;
    final PorQueSuena? q = PorQueSuena.values.where((x) => x.name == r[2]).firstOrNull;
    return q == null ? null : Aspirante('${r[0]}', (r[1] as num).toInt(), q);
  }
}

enum PorQueSuena { deLaCasa, conNombre, conOficio, recomendado }

/// Lo que se guarda de todo esto.
class TecnicosDePartida {
  int _semilla;
  int _creados;

  /// Los entrenadores de esta partida, por su clave ('entrenador.3').
  final Map<String, Tecnico> fichas;

  /// Quién entrena en cada gimnasio: clave del gimnasio → del entrenador (''
  /// si ahora mismo no hay nadie).
  final Map<String, String> enGimnasio;

  /// La oferta que hay en marcha, y cómo ha acabado la última hasta que lo lees.
  OfertaAlTecnico? oferta;
  ComoAcabo? acabo;

  /// Los que se fueron y dónde están.
  final List<SitioNuevo> fuera;

  /// Entre quiénes eliges, y el avance en que se decide sin ti.
  final List<Aspirante> aspirantes;
  int eligeAntes;

  /// Hasta qué avance se nota que alguien se fue, y cuánto.
  int bajonHasta;
  double bajon;

  /// Hasta qué avance os estáis conociendo quien llega y tú.
  int acopleHasta;

  /// El mes de la última oferta.
  int ultima;

  /// Las escenas del día a día que ya han salido, el mes de la última y el de lo
  /// último con alguien que se fue (lib/tecnicos_despues.dart).
  final Set<String> escenas;
  int ultimaEscena, ultimoEco;

  TecnicosDePartida({
    int semilla = 0,
    int creados = 0,
    Map<String, Tecnico>? fichas,
    Map<String, String>? enGimnasio,
    this.oferta,
    this.acabo,
    List<SitioNuevo>? fuera,
    List<Aspirante>? aspirantes,
    this.eligeAntes = 0,
    this.bajonHasta = 0,
    this.bajon = 0,
    this.acopleHasta = 0,
    this.ultima = 0,
    Set<String>? escenas,
    this.ultimaEscena = 0,
    this.ultimoEco = 0,
  })  : escenas = escenas ?? {},
        _semilla = semilla,
        _creados = creados,
        fichas = fichas ?? {},
        enGimnasio = enGimnasio ?? {},
        fuera = fuera ?? [],
        aspirantes = aspirantes ?? [];

  /// Uno nuevo. Cada carrera tira de su propia semilla: los entrenadores de una
  /// no son los de otra.
  Tecnico nuevo(
      {required String region,
      required GymTier nivel,
      required int ano,
      required bool Function(String) ocupado,
      bool joven = false,
      int masEnsena = 0,
      int masFama = 0,
      String? llamado,
      Pasado? pasado,
      int? edad}) {
    if (_semilla == 0) _semilla = 1 + nuevoAzar().nextInt(1 << 30);
    final String clave = 'entrenador.${++_creados}';
    return fichas[clave] = crearTecnico(
      Random(_semilla + _creados * 7919),
      clave: clave,
      region: region,
      nivel: nivel,
      ano: ano,
      joven: joven,
      masEnsena: masEnsena,
      masFama: masFama,
      llamado: llamado,
      siendo: pasado,
      edadHoy: edad,
      ocupado: (n) =>
          ocupado(n) || fichas.values.any((t) => t.nombre == n) || kEntrenadoresDeElite.any((e) => e.nombre == n),
    );
  }

  int get semilla => _semilla;

  Tecnico? porNombre(String nombre) => fichas.values.where((t) => t.nombre == nombre).firstOrNull;

  Map<String, dynamic> toJson() => {
        'semilla': _semilla,
        'creados': _creados,
        'fichas': [for (final t in fichas.values) t.toRow()],
        'en': enGimnasio,
        if (oferta != null) 'oferta': oferta!.toJson(),
        if (acabo != null) 'acabo': acabo!.toRow(),
        if (fuera.isNotEmpty) 'fuera': [for (final s in fuera) s.toRow()],
        if (aspirantes.isNotEmpty) 'aspirantes': [for (final a in aspirantes) a.toRow()],
        'n': [eligeAntes, bajonHasta, acopleHasta, ultima, ultimaEscena, ultimoEco],
        if (escenas.isNotEmpty) 'escenas': [...escenas],
        'bajon': bajon,
      };

  static TecnicosDePartida fromJson(Object? d) {
    if (d is! Map) return TecnicosDePartida();
    List l(String k) => d[k] is List ? d[k] as List : const [];
    int n(int i) => l('n').length > i ? (l('n')[i] as num).toInt() : 0;
    return TecnicosDePartida(
      semilla: (d['semilla'] as num?)?.toInt() ?? 0,
      creados: (d['creados'] as num?)?.toInt() ?? 0,
      fichas: {
        for (final x in l('fichas'))
          if (Tecnico.fromRow(x) case final Tecnico t) t.clave: t,
      },
      enGimnasio: {
        if (d['en'] is Map)
          for (final e in (d['en'] as Map).entries) '${e.key}': '${e.value}',
      },
      oferta: OfertaAlTecnico.fromJson(d['oferta']),
      acabo: ComoAcabo.fromRow(d['acabo']),
      fuera: [
        for (final x in l('fuera'))
          if (SitioNuevo.fromRow(x) case final SitioNuevo s) s,
      ],
      aspirantes: [
        for (final x in l('aspirantes'))
          if (Aspirante.fromRow(x) case final Aspirante a) a,
      ],
      eligeAntes: n(0),
      bajonHasta: n(1),
      acopleHasta: n(2),
      ultima: n(3),
      ultimaEscena: n(4),
      ultimoEco: n(5),
      escenas: {for (final x in l('escenas')) '$x'},
      bajon: (d['bajon'] as num?)?.toDouble() ?? 0,
    );
  }
}

extension TecnicosDeLaPartida on Manager {
  Modo get modoDelEquipo => opciones.realismo.modoDe(Sistema.equipoTecnico);

  int get _mes => year * 12 + min<int>(month, 12) - 1;

  // ── QUIÉN HAY ─────────────────────────────────────────────────────────────

  String? get _miSitio => playerGym != null ? kEnTuGimnasio : currentGym?.clave;

  /// Quien te entrena. Null si lo llevas tú, si no tienes a nadie o con el
  /// sistema apagado.
  Tecnico? get entrenadorPrincipal {
    if (modoDelEquipo == Modo.apagado || entrenando || isRetired) return null;
    final String? sitio = _miSitio;
    if (sitio == null) return null;
    final String? clave = tecnicos.enGimnasio[sitio];
    if (clave != null) return tecnicos.fichas[clave];
    if (sitio == kEnTuGimnasio) return null;
    final Gym g = currentGym!;
    final Tecnico t =
        tecnicos.nuevo(region: g.region, nivel: g.tier, ano: year, ocupado: (n) => delMundo(n) != null);
    tecnicos.enGimnasio[sitio] = t.clave;
    return t;
  }

  /// Tu gimnasio se ha quedado sin entrenador.
  bool get sinEntrenador =>
      modoDelEquipo != Modo.apagado && !entrenando && !isRetired && tecnicos.enGimnasio[_miSitio] == '';

  /// Todos los que trabajan para ti, con quien te entrena el primero.
  List<(String, String)> get cuerpoTecnico => [
        // El maestro de las montañas no trabaja para ti.
        if (fuera == null)
          if (entrenadorPrincipal case final Tecnico t) (t.nombre, kEntrenadorPrincipal),
        ...miEquipo,
      ];

  bool esPrincipal(String nombre) => entrenadorPrincipal?.nombre == nombre;

  /// Lo que cobra al mes sin contar lo que le pones tú. A quien te entrena se
  /// lo paga su gimnasio; en el tuyo, tú.
  int baseDe(String nombre) {
    final Tecnico? t = tecnicos.porNombre(nombre);
    if (t == null) return sueldoDelEquipo(nombre);
    // Siempre acaba en 50: los demás cobran cifras redondas, y nadie cobra lo mismo que otro.
    return (valorDelTecnico(t) * (0.82 + 0.16 * suerteFija(int.tryParse(t.clave.split('.').last) ?? 0, 40))) ~/ 100 * 100 + 50;
  }

  // ── LO QUE COBRA CADA UNO ─────────────────────────────────────────────────
  // Cada persona cobra lo suyo. Toda pantalla que enseñe un sueldo lo pide
  // aquí, y es lo que se paga: con una subida, cambia en todas a la vez.

  /// La esquina cobra por pelea; los demás, al mes.
  bool cobraPorPelea(String nombre) => availableCorners.skip(1).any((c) => c.name == nombre);

  /// Lo que le has subido (0 si no es de los tuyos).
  int subidaDe(String nombre) => equipoTecnico[nombre]?.subida ?? 0;

  /// Lo que son [alMes] dólares de más en lo que cobra: una pelea, tres meses.
  int deMas(String nombre, int alMes) => cobraPorPelea(nombre) ? alMes * kMesesPorPelea : alMes;

  /// [alMes] en total, como lo cobra: por pelea o al mes.
  int enSuPaga(String nombre, int alMes) => cobraPorPelea(nombre)
      ? availableCorners.firstWhere((c) => c.name == nombre).costPerFight + deMas(nombre, alMes - baseDe(nombre))
      : alMes;

  /// Lo que cobra hoy, o lo que cobraría con [plus] de subida.
  int pagaDe(String nombre, {int? plus}) => enSuPaga(nombre, baseDe(nombre) + (plus ?? subidaDe(nombre)));

  String cadaCuanto(String nombre) => cobraPorPelea(nombre) ? 'por pelea' : 'al mes';

  /// «$1450/mes», «$4300/pelea», o nada si no cobra.
  String textoDeLaPaga(String nombre) {
    final int x = pagaDe(nombre);
    return x <= 0 ? '' : '\$${cifraClara(x)}/${cobraPorPelea(nombre) ? 'pelea' : 'mes'}';
  }

  int _viajesDe(String nombre) =>
      modoDelEquipo != Modo.apagado && (equipoTecnico[nombre]?.acuerdos.contains(Gesto.viajes) ?? false) ? kViajesACasa : 0;

  /// Lo que cuesta al mes tu gimnasio, con lo que cobra hoy cada técnico.
  int get costeDeTuGimnasio {
    final PlayerGym? g = playerGym;
    if (g == null) return 0;
    int x = g.totalMonthlyCost;
    for (final c in g.coaches) {
      x += subidaDe(c.name) + _viajesDe(c.name);
    }
    final String? n = entrenadorPrincipal?.nombre;
    return n == null ? x : x + pagaDe(n) + _viajesDe(n);
  }

  /// Lo que pagas al mes a los que no son de tu gimnasio: el staff, y lo que le
  /// pones de más a quien te entrena (su sueldo lo paga el suyo).
  int get costeDeTuEquipo {
    int x = 0;
    for (final s in personal) {
      x += pagaDe(s.name) + _viajesDe(s.name);
    }
    if (currentCorner != availableCorners.first) x += _viajesDe(currentCorner.name);
    final String? n = playerGym == null ? entrenadorPrincipal?.nombre : null;
    return n == null ? x : x + subidaDe(n) + _viajesDe(n);
  }

  /// Lo que se lleva tu esquina cada noche.
  int get pagaDeTuEsquina => currentCorner == availableCorners.first ? 0 : pagaDe(currentCorner.name);

  /// Lo que se llevan de cada bolsa, en %.
  int get porcentajeDelEquipo => modoDelEquipo == Modo.apagado
      ? 0
      : [for (final (n, _) in cuerpoTecnico) estadoDe(n).porcentaje].fold(0, (a, b) => a + b);

  /// Lo que ganas peleando, repartido al mes.
  int get bolsaAlMes => (bolsaDeReferencia * 3) ~/ 12;

  /// Lo que se habla de ti, de 0 a 1: cuanto más suenas, más miran a quien te
  /// entrena.
  double get loQueSuenas {
    final Fighter f = currentFighter;
    final double liga = (currentLeague?.prestige ?? 10) / 100;
    final double puesto = f.rank == 0 ? 1 : (f.rank <= 5 ? 0.8 : (f.rank <= 15 ? 0.6 : 0.35));
    return (liga * puesto).clamp(0.05, 1.0);
  }

  int mercadoDe(String nombre) {
    final Tecnico? t = tecnicos.porNombre(nombre);
    final double tuyo = 1 + 0.4 * loQueSuenas;
    return t != null ? redondea(valorDelTecnico(t) * tuyo) : redondea(sueldoDelEquipo(nombre) * (0.95 + 0.4 * loQueSuenas));
  }

  Iterable<FightRecord> _peleasJuntos(String nombre) {
    final int desde = _mes - estadoDe(nombre).meses;
    return currentFighter.history.where((h) => h.ano > 0 && h.ano * 12 + h.mes - 1 >= desde);
  }

  SituacionDelTecnico situacionDelTecnico(String nombre) {
    final EstadoDelMiembro e = estadoDe(nombre);
    final Tecnico? t = tecnicos.porNombre(nombre);
    final int id = idPorNombre(nombre);
    final List<FightRecord> juntos = _peleasJuntos(nombre).toList();
    final String zona = currentGym?.region ?? 'España';
    int seguidas = 0;
    for (final h in currentFighter.history) {
      if (h.result != 'L') break;
      seguidas++;
    }
    return SituacionDelTecnico(
      lealtad: e.lealtad,
      meses: e.meses,
      sueldo: baseDe(nombre) + e.subida + bolsaAlMes * e.porcentaje ~/ 100,
      mercado: mercadoDe(nombre),
      edad: t == null ? 45 : year - t.nacio,
      p: personalidad(id),
      meta: metaDe(id),
      prestigio: currentLeague?.prestige ?? 20,
      derrotasSeguidas: seguidas,
      victoriasJuntos: juntos.where((h) => h.result == 'W').length,
      titulosJuntos: juntos.where((h) => h.result == 'W' && h.porTitulo).length,
      sinReconocer: e.reconocido < 0 ? e.meses : _mes - e.reconocido,
      lejosDeCasa: t != null && playerGym == null && t.region != zona,
      conDeudas: t?.lleva == LoQueLleva.deudas,
      conLosSuyosLejos: (t?.lleva == LoQueLleva.padres || t?.lleva == LoQueLleva.hijos) &&
          !e.acuerdos.contains(Gesto.viajes) &&
          !e.acuerdos.contains(Gesto.menosHoras),
      quiereLocal: t?.lleva == LoQueLleva.local && !e.acuerdos.contains(Gesto.socio),
      sinCinturon: t?.lleva == LoQueLleva.sinCinturon,
      conElCuerpoRoto: t?.lleva == LoQueLleva.cuerpo && !e.acuerdos.contains(Gesto.menosHoras),
      ensena: t?.ensena ?? 50,
      quejas: {for (final q in e.quejas.entries) q.key: _mes - q.value},
      vida: _loQueLePasaEsteAno(id, t),
      caidas: _peleasJuntos(nombre)
          .where((h) => h.result == 'L' && h.method.contains('KO') && _mes - (h.ano * 12 + h.mes - 1) <= 24)
          .length,
      otroTieneMas: [for (final (n, _) in cuerpoTecnico) if (n != nombre) estadoDe(n)].any((x) =>
          x.subida > e.subida + 300 || (x.acuerdos.contains(Gesto.mando) && !e.acuerdos.contains(Gesto.mando))),
    );
  }

  /// Lo que la vida le trae este año. Cada carrera, lo suyo.
  Set<Motivo> _loQueLePasaEsteAno(int id, Tecnico? t) {
    final int suyo = id ^ tecnicos.semilla;
    final int edad = t == null ? 42 : year - t.nacio;
    final Set<Motivo> x = {};
    for (final Motivo m in kCosasDeLaVida) {
      final double p = switch (m) {
        Motivo.amor => edad < 56 ? 0.05 : 0.02,
        Motivo.salud => edad >= 48 ? 0.06 : 0.015,
        Motivo.television => (t?.fama ?? 30) >= 45 ? 0.06 : 0.015,
        Motivo.pupilo => t == null ? 0.02 : 0.06,
        Motivo.seleccion => t?.pasado == Pasado.olimpismo ? 0.09 : 0.03,
        _ => 0.045,
      };
      if (suerteFija(suyo, year * 20 + m.index) < p) x.add(m);
    }
    final EstadoDelMiembro e = estadoDe(nombreDeId(id));
    // Si ya hace las dos cosas, eso ya está arreglado.
    if (e.acuerdos.contains(Gesto.compartir)) x.removeAll({Motivo.television, Motivo.seleccion, Motivo.pupilo});
    return x;
  }

  FormaDeHablar formaDeHablar(String nombre) =>
      tecnicos.porNombre(nombre)?.habla ??
      switch (caracterDelMiembro(nombre)) {
        CaracterDelMiembro.leal => FormaDeHablar.calida,
        CaracterDelMiembro.ambicioso => FormaDeHablar.directa,
        CaracterDelMiembro.conflictivo => FormaDeHablar.seca,
        CaracterDelMiembro.tranquilo => FormaDeHablar.ironica,
      };

  // ── LO QUE SE NOTA AL ENTRENAR ────────────────────────────────────────────

  /// Lo que rinde una sesión según quién te entrena y cómo estáis.
  double get factorDelEntrenador {
    if (modoDelEquipo == Modo.apagado) return 1;
    double x = 1;
    final Tecnico? t = entrenadorPrincipal;
    if (t != null) {
      final EstadoDelMiembro e = estadoDe(t.nombre);
      x = 0.965 + t.ensena / 100 * 0.065;
      if (e.lealtad < 40) x -= 0.03;
      if (e.lealtad >= 80) x += 0.01;
      if (e.acuerdos.contains(Gesto.menosHoras)) x -= 0.015;
      if (e.acuerdos.contains(Gesto.cuidarte)) x -= 0.01;
      if (e.acuerdos.contains(Gesto.compartir)) x -= 0.02;
      if (currentAbsWeek < tecnicos.acopleHasta) x -= 0.03;
    } else if (sinEntrenador) {
      x = 0.93;
    }
    if (currentAbsWeek < tecnicos.bajonHasta) x -= tecnicos.bajon;
    return x;
  }

  // ── LO QUE PUEDES HACER SIN QUE TE LO PIDAN ───────────────────────────────

  /// Le pones [plus] al mes en total. Devuelve cómo se lo toma.
  String ponerleSueldo(String nombre, int plus) {
    final EstadoDelMiembro e = estadoDe(nombre);
    final int antes = e.subida;
    if (plus == antes) return 'Todo sigue igual.';
    final int hace = e.sueldos.isEmpty ? 99 : _mes - e.sueldos.last.$1;
    e.subida = max(0, plus);
    e.sueldos.add((_mes, e.subida));
    final Personalidad p = personalidad(idPorNombre(nombre));
    if (plus < antes) {
      cambiarLealtad(nombre, -(8 + ((antes - plus) / max(1, baseDe(nombre)) * 40).round().clamp(0, 14)));
      e.quejas[Queja.subidaNegada] = _mes;
      return 'Se lo bajas. No dice nada, y eso es lo peor.';
    }
    e.quejas.remove(Queja.subidaNegada);
    // Una subida al mes no compra a nadie: la primera es la que se agradece.
    final double cuanto = (plus - antes) / max(1, baseDe(nombre));
    final int sube = hace < 4 ? 1 : (3 + cuanto * 30 * p.factor(Rasgo.materialismo, 0.6)).round().clamp(2, 14);
    cambiarLealtad(nombre, sube);
    if (cuanto >= 0.3) _elRestoSeEntera(nombre);
    if (hace < 4) return 'Te da las gracias, pero esto ya no es una sorpresa.';
    return p[Rasgo.materialismo] >= 55
        ? 'Le cambia la cara. Se lo cuenta a alguien por teléfono antes de salir por la puerta.'
        : 'Te da las gracias. Dice que no hacía falta, y que se le nota que sí.';
  }

  /// Los demás se enteran de que a uno le pagas más.
  void _elRestoSeEntera(String menosA) {
    for (final (n, _) in cuerpoTecnico) {
      if (n != menosA && personalidad(idPorNombre(n))[Rasgo.materialismo] >= 52) cambiarLealtad(n, -4);
    }
  }

  bool puedesReconocer(String nombre) {
    final int r = estadoDe(nombre).reconocido;
    return r < 0 || _mes - r >= 6;
  }

  /// Dices su nombre delante de un micrófono.
  String reconocerEnPublico(String nombre) {
    if (!puedesReconocer(nombre)) return 'Lo dijiste hace poco. Repetirlo lo estropea.';
    final EstadoDelMiembro e = estadoDe(nombre);
    final Personalidad p = personalidad(idPorNombre(nombre));
    e.reconocido = _mes;
    cambiarLealtad(nombre, (6 * p.factor(Rasgo.reconocimiento, 0.8)).round().clamp(2, 11));
    noticia('$tuNombreDeSiempre: «Sin $nombre yo no estaría aquí»');
    recordar(TipoDeHecho.respeto, quien: [tuId, idPorNombre(nombre)], importancia: 2, datos: {'que': 'gracias'});
    _cumplir(nombre, Gesto.promesaNombre);
    return p[Rasgo.reconocimiento] >= 55
        ? 'Recorta la página y la cuelga en el gimnasio. Hace como si la hubiera colgado otro.'
        : 'Al día siguiente te dice que no hacía falta. Pero te corrige menos que otros días.';
  }

  bool puedesPreguntarle(String nombre) {
    final int h = estadoDe(nombre).hablado;
    return h < 0 || _mes - h >= 1;
  }

  /// Le preguntas cómo está. Te lo cuenta si se fía.
  String preguntarle(String nombre, {double? dado}) {
    final EstadoDelMiembro e = estadoDe(nombre);
    if (!puedesPreguntarle(nombre)) return 'Ya habéis hablado hace nada.';
    e.hablado = _mes;
    final Tecnico? t = tecnicos.porNombre(nombre);
    final Personalidad p = personalidad(idPorNombre(nombre));
    final List<Causa> causas = causasDe(situacionDelTecnico(nombre));
    final OfertaAlTecnico? o = tecnicos.oferta;
    final bool seFia = (dado ?? azarDeHistorias.nextDouble()) * 100 < e.lealtad * 0.75 + p[Rasgo.sociabilidad] * 0.45;
    if (!seFia) {
      e.sabes = null;
      return causas.isEmpty && o?.quien != nombre
          ? 'Dice que todo bien. Y parece verdad.'
          : 'Dice que todo bien, pero tarda en contestar.';
    }
    cambiarLealtad(nombre, 1);
    e.sabes = o?.quien == nombre ? o!.motivo : causas.firstOrNull?.motivo;
    final List<String> dice = [];
    if (t != null && !t.contado && t.lleva != LoQueLleva.nada && e.meses >= 3) {
      t.contado = true;
      dice.add(loQueLleva(t));
    }
    if (o != null && o.quien == nombre && o.fase == Fase.rumor) {
      // Lo adelanta: mejor que te lo diga antes de que se cierre.
      _aLaMesa(o, lePreguntaste: true);
      dice.add('Te lo cuenta: le han llamado. Quiere hablarlo contigo antes de contestar.');
    } else {
      dice.add(e.sabes == null ? 'Está a gusto. Te lo dice sin que tengas que insistir.' : loQueLePasa(e.sabes!));
    }
    return dice.join('\n');
  }

  bool puedesDarleDias(String nombre) {
    final int l = estadoDe(nombre).libre;
    return (l < 0 || _mes - l >= 8) && scheduledFight == null;
  }

  /// Dos semanas en casa. Entrenas peor esos días.
  String darleDias(String nombre) {
    if (!puedesDarleDias(nombre)) return 'Ahora no puede ser.';
    final EstadoDelMiembro e = estadoDe(nombre);
    e.libre = _mes;
    final SituacionDelTecnico s = situacionDelTecnico(nombre);
    final bool loNecesita =
        causasDe(s).any((c) => c.motivo == Motivo.familia || c.motivo == Motivo.cansancio) || s.lejosDeCasa;
    cambiarLealtad(nombre, loNecesita ? 9 : 4);
    _notarSuFalta(avances: 7, cuanto: esPrincipal(nombre) ? 0.05 : 0.02);
    return loNecesita
        ? 'No sabe qué decir. Se va esa misma tarde, y vuelve con otra cara.'
        : 'Se va dos semanas. Vuelve con ganas y con una libreta nueva.';
  }

  int redondeaOferta(num x) => redondea(x);

  void _notarSuFalta({required int avances, required double cuanto}) {
    final TecnicosDePartida x = tecnicos;
    final bool sigue = currentAbsWeek < x.bajonHasta;
    x
      ..bajon = sigue ? max(x.bajon, cuanto) : cuanto
      ..bajonHasta = max(sigue ? x.bajonHasta : 0, currentAbsWeek + avances);
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  /// Cada mes: lo que cuestan, lo prometido, los que se fueron y si a alguien
  /// le llaman.
  void mesDeLosTecnicos({Random? azar}) {
    if (modoDelEquipo == Modo.apagado) return;
    final Random r = azar ?? azarDeHistorias;
    if (entrenadorPrincipal case final Tecnico t) {
      final EstadoDelMiembro e = estadoDe(t.nombre);
      e.meses++;
      if (money < 0 && e.subida > 0) cambiarLealtad(t.nombre, -4);
    }
    for (final (n, _) in cuerpoTecnico) {
      final EstadoDelMiembro e = estadoDe(n);
      if (money < -500 && (e.subida > 0 || !esPrincipal(n))) e.quejas[Queja.impago] = _mes;
      e.quejas.removeWhere((_, cuando) => _mes - cuando >= kMesesDeQueja);
      _mirarLasPromesas(n);
    }
    _mesDeLosQueSeFueron(r);
    if (modoDelEquipo == Modo.completo && !entrenando) {
      mesDeLosEcos(r);
      quizaUnaEscena(r);
    }
    if (tecnicos.oferta != null || tecnicos.acabo != null || sinEntrenador) return;
    if (!isProfessional && !entrenando) return;
    if (injuredWeeks > 0 || _mes - tecnicos.ultima < kMesesEntreOfertas) return;
    if (scheduledFight != null && weeksUntilFight() <= 8) return;
    for (final (n, rol) in [...cuerpoTecnico]..shuffle(r)) {
      final EstadoDelMiembro e = estadoDe(n);
      if (e.oferta >= 0 && _mes - e.oferta < kMesesEntreOfertasIguales) continue;
      final SituacionDelTecnico s = situacionDelTecnico(n);
      final List<Causa> c = causasDe(s);
      final double p = probDeOferta(s, c, suena: loQueSuenas) * opciones.factorEventos;
      if (r.nextDouble() < p) {
        final List<Causa> hoy = cualPesaHoy(c, {for (final m in Motivo.values) if (tecnicos.escenas.contains('m:${m.name}')) m}, r);
        tecnicos.escenas.add('m:${hoy.first.motivo.name}');
        empezarOferta(n, rol, s, hoy, r);
        return;
      }
    }
  }

  /// Una llamada para [nombre]. Con [causas] vacías no pasa nada: nadie se va
  /// sin motivo.
  OfertaAlTecnico? empezarOferta(String nombre, String papel, SituacionDelTecnico s, List<Causa> causas, Random r) {
    if (causas.isEmpty) return null;
    final Motivo m = causas.first.motivo;
    final Destino destino = destinoDe(m);
    final EstadoDelMiembro e = estadoDe(nombre);
    final Tecnico? t = tecnicos.porNombre(nombre);
    e.oferta = _mes;
    tecnicos.ultima = _mes;

    // A quien está muy a gusto le llaman y dice que no antes de que preguntes.
    if (s.lealtad >= 78 && causas.first.fuerza < 0.5 && r.nextInt(100) < 32) {
      cambiarLealtad(nombre, 3);
      final o = OfertaAlTecnico(quien: nombre, papel: papel, principal: t != null, causas: causas, destino: destino,
          sitio: '', base: baseDe(nombre), ofrecen: 0, dado: 0, dado2: 0, toca: 0, voz: r.nextInt(1000)); //
      _seAcabo(o, Final.rechaza, const ['Nadie más lo sabe. Te lo ha contado a ti.']);
      return null;
    }

    final int cobra = s.sueldo;
    final double mas = switch (destino) {
      Destino.otroGimnasio => 1.15 + r.nextDouble() * 0.5 + (m == Motivo.dinero ? 0.15 : 0),
      Destino.suLocal => 0.6 + r.nextDouble() * 0.3,
      Destino.conLosSuyos => 0.65 + r.nextDouble() * 0.25,
      Destino.dejarlo => 0.7 + r.nextDouble() * 0.3,
      Destino.conSuPupilo => 0.35 + r.nextDouble() * 0.2,
      Destino.television => 1.1 + r.nextDouble() * 0.6,
      Destino.seleccion => 0.85 + r.nextDouble() * 0.3,
      Destino.viajar => 0.2 + r.nextDouble() * 0.2,
    };
    final int ofrecen = max(cobra ~/ 2, redondea(max(cobra, destino == Destino.otroGimnasio ? s.mercado * 0.85 : 0) * mas));
    final Personalidad p = s.p;
    final bool farol = m == Motivo.dinero &&
        destino == Destino.otroGimnasio &&
        r.nextInt(100) < (12 + (p[Rasgo.ego] - 50) ~/ 3 + (50 - p[Rasgo.humildad]) ~/ 5).clamp(6, 30);
    // Quien habla poco y no está a gusto no te lo dice: lo lees por ahí.
    // Y quien se guarda lo suyo te cuenta otra cosa.
    final bool seLoGuarda = !farol &&
        m != Motivo.dinero && m != Motivo.techo && m != Motivo.impagos &&
        r.nextInt(100) < (18 + (62 - s.lealtad) * 0.6 + (50 - p[Rasgo.sociabilidad]) * 0.5).round().clamp(8, 60);
    final (Gancho gancho, int peleador, String sitio) =
        farol || destino != Destino.otroGimnasio ? (Gancho.unGimnasio, 0, '') : _quienEsta(r);
    final bool porOtros = !farol && s.lealtad < 58 && p[Rasgo.sociabilidad] < 52 && r.nextInt(100) < 65;
    final OfertaAlTecnico o = OfertaAlTecnico(
      quien: nombre,
      papel: papel,
      principal: t != null,
      causas: causas,
      destino: destino,
      sitio: sitio.isNotEmpty ? sitio : _quienLlama(destino, m, t, r, nombre),
      base: baseDe(nombre),
      ofrecen: gancho == Gancho.unMillonario ? redondea(ofrecen * 1.35) : ofrecen,
      peleador: peleador,
      gancho: gancho,
      fachada: seLoGuarda ? (r.nextInt(3) == 0 ? Motivo.techo : Motivo.dinero) : null,
      farol: farol,
      porOtros: porOtros,
      dado: r.nextDouble(),
      dado2: r.nextDouble(),
      voz: r.nextInt(100000),
      hecho: archivo.entre(tuId, idPorNombre(nombre)).lastOrNull?.id ?? 0,
      toca: currentAbsWeek + 3 + r.nextInt(6),
      antes: Trato(plus: e.subida, porcentaje: e.porcentaje),
      trato: Trato(plus: e.subida, porcentaje: e.porcentaje),
    );
    if (modoDelEquipo == Modo.automatico) {
      _seResuelveSolo(o);
      return null;
    }
    if (modoDelEquipo == Modo.simplificado) {
      pendingEvent = _enDosBotones(o);
      return null;
    }
    tecnicos.oferta = o;
    if (porOtros) {
      noticia('$nombre, del equipo de $tuNombreDeSiempre, negocia su marcha');
      _aLaMesa(o);
    } else {
      momento(laPista(m, destino, nombre, o.voz));
    }
    return o;
  }

  String _quienLlama(Destino d, Motivo m, Tecnico? t, Random r, String quien) {
    if (d == Destino.suLocal) return 'Gimnasio ${apellidoDe(quien)}';
    if (d != Destino.otroGimnasio && d != Destino.conLosSuyos) return '';
    final GymTier hoy = currentGym?.tier ?? tierDeTuGimnasio(playerGym?.level ?? 1);
    final List<Gym> sitios = [
      for (final g in todosLosGimnasios)
        if (g.clave != currentGym?.clave && !estaCerrado(g))
          if (d == Destino.conLosSuyos
              ? g.region == (t?.region ?? 'España') && g.tier.index <= GymTier.medio.index
              : g.tier.index >= hoy.index + (m == Motivo.techo && hoy.index < 3 ? 1 : 0) &&
                  g.tier.index <= hoy.index + 2)
            g,
    ];
    if (sitios.isEmpty) return d == Destino.conLosSuyos ? 'el barrio de siempre' : (gimnasiosAbiertos.lastOrNull ?? availableGyms.last).clave;
    return sitios[r.nextInt(sitios.length)].clave;
  }

  /// Quién está detrás, a quién llevaría y dónde ('' si da igual).
  (Gancho, int, String) _quienEsta(Random r) {
    final int dado = r.nextInt(100);
    if (dado < 14 && loQueSuenas > 0.45) return (Gancho.unMillonario, _aQuienLlevaria(r), '');
    final SitioNuevo? viejo =
        tecnicos.fuera.where((s) => s.principal && todosLosGimnasios.any((g) => g.clave == s.sitio && !estaCerrado(g)) && s.sitio != currentGym?.clave).lastOrNull;
    if (dado < 34 && viejo != null) return (Gancho.unViejoConocido, _aQuienLlevaria(r), viejo.sitio);
    int siEsta(String? n) {
      final Fighter? f = n == null || n == currentFighter.name || esCompanero(n) ? null : delMundo(n);
      return f == null ? 0 : idDe(f);
    }

    if (dado < 58) {
      final int id = siEsta(currentFighter.history.where((h) => h.result == 'L').firstOrNull?.opponentName);
      if (id > 0) return (Gancho.elDeQuienTeGano, id, '');
    }
    if (dado < 82) {
      final int id = siEsta(rivals.where((n) => delMundo(n) != null).firstOrNull);
      if (id > 0) return (Gancho.elDeTuRival, id, '');
    }
    return (Gancho.unGimnasio, _aQuienLlevaria(r), '');
  }

  /// A quién entrenaría: alguien de los tuyos en el ranking.
  int _aQuienLlevaria(Random r) {
    final League? l = currentLeague;
    if (l == null) return 0;
    final Fighter yo = currentFighter;
    final List<Fighter> cerca = [
      for (final f in getLeagueRanking(l))
        if (f.name != yo.name && !esCompanero(f.name) && f.rank <= 15 && delMundo(f.name) != null) f,
    ];
    if (cerca.isEmpty) return 0;
    final int puesto = yo.rank <= 15 ? yo.rank : 12;
    cerca.sort((a, b) => (a.rank - puesto).abs().compareTo((b.rank - puesto).abs()));
    return idDe(delMundo(cerca[r.nextInt(min(5, cerca.length))].name)!);
  }

  /// El nombre de donde le llaman.
  String nombreDelSitio(String sitio) => gymPorClave(sitio)?.name ?? sitio;

  // ── EN MARCHA ─────────────────────────────────────────────────────────────

  /// Algo de esto pide que mires, y todavía no lo has hecho.
  bool get elEquipoTeEspera {
    final OfertaAlTecnico? o = tecnicos.oferta;
    return tecnicos.acabo != null || (o != null && o.fase == Fase.sobreLaMesa && !o.visto);
  }

  /// Se fue hace poco y no quiere volver a trabajar para ti.
  bool noVolveria(String nombre) =>
      modoDelEquipo != Modo.apagado && tecnicos.fuera.any((s) => s.nombre == nombre && _mes - s.desde < 24);

  /// Los días que quedan para contestar.
  int get diasParaContestar => max(0, ((tecnicos.oferta?.toca ?? 0) - currentAbsWeek) * 2);

  void _aLaMesa(OfertaAlTecnico o, {bool lePreguntaste = false}) {
    o
      ..fase = Fase.sobreLaMesa
      ..visto = false
      ..toca = currentAbsWeek + (o.porOtros ? 4 : 8);
    final String peleador = nombreDeId(o.peleador);
    o.dicho
      ..add((0, o.porOtros ? 'Lo has leído en el móvil antes de que te lo diga.' : dondeHablais(o.voz)))
      ..add((1, loPrimero(o.loQueDice, o.voz ~/ 7)))
      ..add((1, loQueOfrecen(o, nombreDelSitio(o.sitio), peleador)));
    if (!lePreguntaste && !entrenando) {
      mensajeDe(o.principal ? kTuEntrenador : o.quien, o.porOtros ? 'Imagino que ya lo has leído. Tenemos que hablar.' : '¿Tienes un rato? Quiero hablar contigo, y no por aquí.');
    }
  }

  /// Si ya no trabajáis juntos, no hay nada que decidir: se cierra y te lo dice.
  void cerrarLaCharlaSiYaNoEsTuyo() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || cuerpoTecnico.any((x) => x.$1 == o.quien)) return;
    tecnicos.oferta = null;
    if (!entrenando) mensajeDe(o.quien, 'Ya no trabajamos juntos, así que no hay nada que decidir. Suerte.');
  }

  /// Cada avance.
  void avanceDeLosTecnicos() {
    if (modoDelEquipo == Modo.apagado || isRetired || fuera != null) return;
    cerrarLaCharlaSiYaNoEsTuyo();
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o != null) {
      if (o.fase == Fase.hastaLaPelea) {
        if (scheduledFight == null) _seMarcha(o, Final.seVaBien);
      } else if (o.espera && o.fase == Fase.sobreLaMesa && scheduledFight == null && !o.giros.contains('noche') && currentAbsWeek < o.toca - 3) {
        // Esperaba a una pelea que ya no hay.
        o.toca = currentAbsWeek + 3;
      } else if (currentAbsWeek < o.toca || pesaje != null) {
        if ((o.fase == Fase.sobreLaMesa || o.fase == Fase.pensando) && pendingEvent == null) {
          quizaUnGiro(o, azarDeHistorias);
          // Y a veces los otros se echan atrás.
          if (o.destino == Destino.otroGimnasio && !o.farol && azarDeHistorias.nextInt(1000) < 9) seCaeLaOferta(o);
        }
      } else {
        switch (o.fase) {
          case Fase.rumor:
            _aLaMesa(o);
          case Fase.sobreLaMesa:
            // No has contestado: decide con lo que tiene.
            if (o.rondas == 0) o.palabras -= 0.4;
            o
              ..fase = Fase.pensando
              ..toca = currentAbsWeek + 1;
          case Fase.pensando:
            _decide(o);
          case Fase.fingiendo:
            _seMarcha(o, Final.traicion);
          case Fase.hastaLaPelea:
            break;
        }
      }
    }
    if (sinEntrenador) {
      if (tecnicos.aspirantes.isEmpty) _buscarQuienLeSustituya(null);
      if (currentAbsWeek >= tecnicos.eligeAntes) elegirEntrenador(tecnicos.aspirantes.first);
    }
    _anteLaPelea();
  }

  // ── LA CONVERSACIÓN ───────────────────────────────────────────────────────

  Animo animoDelTecnico(OfertaAlTecnico o) =>
      animoDe(probDeQuedarse(o, situacionDelTecnico(o.quien), bolsaAlMes: bolsaAlMes));

  /// Lo que hay que pagar en el acto si dice que sí.
  int pagoDeGolpe(OfertaAlTecnico o, Trato t) => [
        for (final g in t.gestos) costeDelGesto(g, sueldo: o.base + t.plus, mercado: mercadoDe(o.quien)),
      ].fold(0, (a, b) => a + b);

  /// Lo que tiene sentido ofrecerle a esta persona.
  List<Gesto> gestosPara(OfertaAlTecnico o) {
    final EstadoDelMiembro e = estadoDe(o.quien);
    return [
      for (final g in Gesto.values)
        if (!e.acuerdos.contains(g) &&
            // Lo que solo se te ocurre cuando sabes lo que le pasa.
            (!kSoloSiLoSabes.containsKey(g) || (o.fachada == null && kSoloSiLoSabes[g]!.contains(o.motivo))) &&
            switch (g) {
              Gesto.socio => (o.principal && o.fachada != null) || o.loQueDice == Motivo.local,
              Gesto.perdon => e.quejas.isNotEmpty || e.lealtad < 45,
              Gesto.adelanto => o.motivo == Motivo.impagos || o.motivo == Motivo.dinero || e.quejas.containsKey(Queja.impago),
              Gesto.promesaPromotora => !entrenando && (currentLeague?.prestige ?? 0) < 90,
              _ => true,
            })
          g,
    ];
  }

  /// Pones [t] sobre la mesa.
  void ponerSobreLaMesa(Trato t) {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || !o.sePuedeHablar) return;
    final Trato antes = o.trato;
    final bool nada = t.igualQue(antes);
    final bool masDinero = t.plus > antes.plus || t.porcentaje > antes.porcentaje;
    final int bolsa = bolsaAlMes;
    double arreglado(Trato x) => resuelto(o.motivo, x, base: o.base, ofrecen: o.ofrecen, bolsaAlMes: bolsa);
    final bool loSuyo = arreglado(t) - arreglado(antes) >= 0.35;
    for (final String l in loQueDices(antes, t, veces: deMas(o.quien, 1))) {
      o.dicho.add((2, l));
    }
    o
      ..trato = t.copia()
      ..rondas += 1;
    final Animo a = animoDelTecnico(o);
    o.dicho
      ..add((1, loQueContesta(o, a, formaDeHablar(o.quien),
          nada: nada, arreglaLoSuyo: loSuyo, masDinero: masDinero, voz: o.voz + o.rondas)))
      ..add((0, loQueVes(a, o.voz ~/ 3 + o.rondas)));
    if (o.rondas >= kRondas) dejarQueLoPiense();
  }

  /// Una noche que vivisteis juntos, o null.
  String? recuerdoJuntos(String nombre, {int voz = 0}) {
    final List<FightRecord> l = _peleasJuntos(nombre).where((h) => h.result == 'W').toList();
    if (l.isEmpty) return null;
    final FightRecord h = l.where((x) => x.porTitulo).firstOrNull ?? l[voz % l.length];
    return h.porTitulo
        ? '¿Te acuerdas de la noche del cinturón, contra ${h.opponentName}? Lo ganamos entre los dos.'
        : '¿Te acuerdas de la noche de ${h.opponentName}? Me dijiste lo que iba a pasar, y pasó.';
  }

  void recordarleLoVuestro() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    final String? noche = o == null ? null : recuerdoJuntos(o.quien, voz: o.voz);
    if (o == null || noche == null || o.recordado || !o.sePuedeHablar) return;
    final bool bien = estadoDe(o.quien).lealtad >= 45;
    o
      ..recordado = true
      ..palabras += bien ? 0.45 : -0.15;
    o.dicho
      ..add((2, noche))
      ..add((1, contestaAlRecuerdo(bien, o.voz)));
  }

  void plantarse() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.plantado || !o.sePuedeHablar) return;
    final Personalidad p = personalidad(idPorNombre(o.quien));
    // Solo le sienta bien a quien ya dudaba de sí y te tiene ley.
    final bool bien = p[Rasgo.ego] < 45 && estadoDe(o.quien).lealtad >= 60 && o.motivo != Motivo.choque;
    o
      ..plantado = true
      ..palabras += bien ? 0.5 : -0.9;
    o.dicho
      ..add((2, kTePlantas))
      ..add((1, contestaAlPlante(bien)));
  }

  /// Que haga lo que tenga que hacer, y sin rencor.
  void darleTuBendicion() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.fase != Fase.sobreLaMesa) return;
    o
      ..bendicion = true
      ..dicho.add((2, kTuBendicion))
      ..dicho.add((1, kContestaALaBendicion));
    dejarQueLoPiense(calla: true);
  }

  void dejarQueLoPiense({bool calla = false}) {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.fase != Fase.sobreLaMesa) return;
    if (!calla) o.dicho.add((1, kSeLoPiensa));
    o
      ..fase = Fase.pensando
      ..visto = true
      ..toca = currentAbsWeek + 2 + o.voz % 3;
  }

  /// «Ahora dime qué te pasa.» Si se fía, lo cuenta. Si no había nada más,
  /// también lo sabes.
  void preguntarQuePasa() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.preguntado || o.fase != Fase.sobreLaMesa) return;
    o
      ..preguntado = true
      ..dicho.add((2, kQuePasaDeVerdad));
    final Personalidad p = personalidad(idPorNombre(o.quien));
    final double abre = 0.15 + estadoDe(o.quien).lealtad / 130 + (p[Rasgo.sociabilidad] - 50) / 200 + o.palabras * 0.2;
    if (o.farol && (o.dado2 * 7) % 1 < abre) {
      o
        ..comprobado = true
        ..dicho.add((1, 'No hay ninguna oferta. No sabía cómo decirte que quiero cobrar más.'));
    } else if (o.fachada == null) {
      o.dicho.add((1, kNoHayMasQueContar));
    } else if ((o.dado2 * 7) % 1 < abre) {
      o
        ..fachada = null
        ..palabras += 0.3
        ..dicho.add((1, loQueEraDeVerdad(o.motivo)));
    } else {
      o.dicho
        ..add((1, kNoTeLoCuenta))
        ..add((0, 'Pero ha tardado demasiado en contestar.'));
    }
  }

  bool get puedesPedirTiempo {
    final OfertaAlTecnico? o = tecnicos.oferta;
    return o != null && !o.espera && o.fase == Fase.sobreLaMesa && scheduledFight != null &&
        weeksUntilFight() > diasParaContestar ~/ 2 && weeksUntilFight() <= 45; //
  }

  /// Que espere a la pelea. Esa noche contará.
  void pedirTiempo() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || !puedesPedirTiempo) return;
    final bool si = estadoDe(o.quien).lealtad >= 40 + (o.dado * 13 % 1) * 25;
    o
      ..espera = true
      ..dicho.add((2, kTePidoTiempo))
      ..dicho.add((1, contestaALaEspera(si)));
    if (si) o.toca = currentAbsWeek + weeksUntilFight() + 3;
  }

  /// Llamas tú a quien se lo quiere llevar.
  void llamarALosOtros() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.llamaste || o.fase != Fase.sobreLaMesa || o.destino != Destino.otroGimnasio) return;
    o.llamaste = true;
    if (o.farol) {
      o
        ..comprobado = true
        ..dicho.add((0, 'Llamas. No saben de qué les hablas.'));
      return;
    }
    final double x = (o.dado * 11 + o.dado2 * 5) % 1;
    if (x < 0.12 + 0.18 * loQueSuenas) {
      o.dicho.add((0, 'Llamas a ${nombreDelSitio(o.sitio)}. No quieren problemas contigo. Retiran la oferta.'));
      seCaeLaOferta(o);
    } else if (x < 0.55) {
      o.dicho.add((0, 'Llamas a ${nombreDelSitio(o.sitio)}. Te escuchan con mucha educación y no cambian nada.'));
    } else {
      o
        ..ofrecen = redondeaOferta(o.ofrecen * 1.15)
        ..palabras -= 0.3
        ..dicho.add((0, 'Llamas a ${nombreDelSitio(o.sitio)}. Entienden que le necesitas, y suben la oferta.'))
        ..dicho.add((1, '¿Has llamado tú? ¿Para hablar de mí, sin mí?'));
    }
  }

  /// Le pides a alguien del gimnasio que hable con quien se va.
  void pedirAUnCompanero() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    final List<Fighter> l = equipo;
    if (o == null || o.mediaron || o.fase != Fase.sobreLaMesa || l.isEmpty) return;
    final String quien = l[o.voz % l.length].name;
    final double x = suerteFija(idPorNombre(quien) ^ idPorNombre(o.quien), 61);
    o
      ..mediaron = true
      ..palabras += x > 0.4 ? 0.35 : -0.15
      ..dicho.add((
        0,
        x > 0.4
            ? '$quien entra, cierra la puerta y habla diez minutos a solas con ${o.quien}. Sale con los ojos rojos.'
            : '$quien lo intenta. ${o.quien} se da cuenta de que le has mandado tú.'
      ));
  }

  /// Puedes irte tú también: su nuevo gimnasio te abre la puerta.
  bool get puedesIrteTambien {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || !o.principal || o.fase != Fase.sobreLaMesa || o.destino != Destino.otroGimnasio) return false;
    if (playerGym != null || o.peleador > 0 && scheduledFight?.opponent.id == o.peleador) return false;
    final Gym? g = gymPorClave(o.sitio);
    return g != null && sePuedeEntrenarEn(g) && currentFighter.reputation >= g.minReputation;
  }

  /// Os vais juntos.
  void irteTambien() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || !puedesIrteTambien) return;
    o.dicho.add((2, kMeVoyContigo));
    if (o.farol) {
      o
        ..comprobado = true
        ..palabras += 0.5
        ..dicho.add((1, 'No hay adónde ir. Me lo he inventado. Perdona.'));
      return;
    }
    final Gym g = gymPorClave(o.sitio)!;
    final Tecnico t = tecnicos.porNombre(o.quien)!;
    final List<String> dejas = [for (final f in equipo.take(2)) f.name];
    llevarA(t, g.clave);
    currentGym = g;
    mudarteConElGimnasio(g);
    tecnicos.oferta = null;
    cambiarLealtad(o.quien, 22);
    estadoDe(o.quien).quejas.clear();
    noticia('$tuNombreDeSiempre y ${o.quien} se marchan juntos a ${g.name}');
    hito('Os vais a ${g.name}', detalle: 'Con ${o.quien}, sin mirar atrás.');
    _seAcabo(o, Final.osVaisJuntos, [
      'Desde hoy entrenas en ${g.name}.',
      if (o.peleador > 0) 'Compartirás gimnasio con ${nombreDeId(o.peleador)}.',
      for (final n in dejas) '$n se queda donde estabais.',
    ]);
  }

  /// No esperas a que lo piense.
  void echarle() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.fase != Fase.sobreLaMesa) return;
    o.dicho.add((2, kRecogeTusCosas));
    _seMarcha(o, Final.leEchas);
  }

  /// Sin que nadie le haya llamado: buscas a otra persona para tu esquina.
  void prescindirDelEntrenador() {
    final Tecnico? t = entrenadorPrincipal;
    if (t == null || tecnicos.oferta != null || scheduledFight != null) return;
    final EstadoDelMiembro e = estadoDe(t.nombre);
    _seMarcha(
        OfertaAlTecnico(quien: t.nombre, papel: kEntrenadorPrincipal, principal: true, causas: const [Causa(Motivo.choque, 1)],
            destino: Destino.otroGimnasio, sitio: _quienLlama(Destino.otroGimnasio, Motivo.choque, t, azarDeHistorias, t.nombre),
            base: baseDe(t.nombre), ofrecen: 0, dado: 0, dado2: 0, toca: 0, voz: azarDeHistorias.nextInt(1000),
            antes: Trato(plus: e.subida), trato: Trato(plus: e.subida)), //
        Final.leEchas);
  }

  /// Quien te entrena sale de tu esquina, y queda escrito por qué. Tu gimnasio
  /// se queda sin entrenador hasta que llegue otro.
  void _saleDeTuEsquina(Tecnico t, Destino destino, Motivo motivo, Final fin, {String? sitio}) {
    final int id = idPorNombre(t.nombre);
    recordar(TipoDeHecho.separados,
        quien: [id, tuId], importancia: 4, datos: {'que': 'entrenador', 'fin': fin.name, 'por': motivo.name});
    tecnicos.oferta = null;
    tecnicos.fuera
      ..removeWhere((s) => s.nombre == t.nombre)
      ..add(SitioNuevo(
        nombre: t.nombre,
        destino: destino,
        sitio: sitio ?? '',
        peleador: 0,
        desde: _mes,
        fin: fin,
        motivo: motivo,
        principal: true,
        juntos: estadoDe(t.nombre).meses,
        campeon: false,
      ));
    _cambiarElChat(t.nombre);
    tecnicos.enGimnasio.removeWhere((_, c) => c == t.clave);
    if (sitio != null && gymPorClave(sitio) != null) tecnicos.enGimnasio[sitio] = t.clave;
    tecnicos.enGimnasio[_miSitio!] = '';
    tuGente?.remove(t.clave);
    estadoDe(t.nombre)
      ..subida = 0
      ..porcentaje = 0
      ..acuerdos.clear()
      ..promesas.clear();
  }

  /// Se jubila: no vuelve a entrenar a nadie, y te toca buscar a otro.
  void seJubilaTuEntrenador() {
    final Tecnico? t = entrenadorPrincipal;
    if (t == null) return;
    _saleDeTuEsquina(t, Destino.dejarlo, Motivo.cansancio, Final.seVaBien);
    _notarSuFalta(avances: 45, cuanto: 0.03);
    noticia('${t.nombre} se jubila después de entrenar a $tuNombreDeSiempre');
    hito('${t.nombre} se jubila', detalle: 'Te toca buscar a otra persona para tu esquina.');
    _buscarQuienLeSustituya(t.nombre);
  }

  /// Le dejas (o le dejáis) y buscas a otro. [bien]: sin portazos.
  void dejasATuEntrenador({bool bien = false}) {
    final Tecnico? t = entrenadorPrincipal;
    if (t == null) return;
    _saleDeTuEsquina(t, Destino.otroGimnasio, Motivo.choque, bien ? Final.seVaBien : Final.leEchas,
        sitio: _quienLlama(Destino.otroGimnasio, Motivo.choque, t, azarDeHistorias, t.nombre));
    if (!bien) cambiarLealtad(t.nombre, -30);
    _notarSuFalta(avances: 30, cuanto: 0.04);
    noticia('$tuNombreDeSiempre y ${t.nombre} dejan de trabajar juntos');
    _buscarQuienLeSustituya(null);
  }

  /// Quien te entrenó vuelve, y quien estuviera ahora se va por las buenas.
  void vuelveTuEntrenador(String nombre) {
    final Tecnico? t = tecnicos.porNombre(nombre);
    if (t == null || entrenadorPrincipal?.nombre == nombre) return;
    tecnicos.enGimnasio.removeWhere((_, c) => c == t.clave);
    tecnicos.fuera.removeWhere((s) => s.nombre == nombre);
    llegaUnEntrenador(quien: t);
  }

  /// Entra a entrenarte alguien que has elegido tú, en lugar de quien estaba.
  Tecnico llegaUnEntrenador({String? region, int ensena = 0, int fama = 0, int plus = 0, bool bien = true, Tecnico? quien}) {
    final Tecnico? antes = entrenadorPrincipal;
    final String sitio = _miSitio!;
    final Tecnico t = quien ?? tecnicos.nuevo(
        region: region ?? currentGym?.region ?? 'España',
        nivel: currentGym?.tier ?? tierDeTuGimnasio(playerGym?.level ?? 1),
        ano: year,
        ocupado: (n) => delMundo(n) != null,
        masEnsena: ensena,
        masFama: fama);
    if (antes != null) {
      _saleDeTuEsquina(antes, Destino.otroGimnasio, Motivo.choque, bien ? Final.seVaBien : Final.leEchas,
          sitio: _quienLlama(Destino.otroGimnasio, Motivo.choque, antes, azarDeHistorias, antes.nombre));
      cambiarLealtad(antes.nombre, bien ? -8 : -25);
    }
    tecnicos.fichas[t.clave] = t;
    if (tecnicos.enGimnasio[sitio] != t.clave) elegirEntrenador(Aspirante(t.clave, plus, PorQueSuena.conNombre));
    return t;
  }

  /// Los otros se echan atrás. Se queda, pero ya sabéis los dos que se iba.
  void seCaeLaOferta(OfertaAlTecnico o) {
    tecnicos.oferta = null;
    o.trato = o.antes.copia();
    _seQueda(o, Final.seCae);
  }

  /// Llamas a quien conoces para saber si es verdad. A veces se entera.
  String preguntarPorAhi() {
    final OfertaAlTecnico? o = tecnicos.oferta;
    if (o == null || o.comprobado || o.destino != Destino.otroGimnasio) return '';
    o.comprobado = true;
    final bool seEntera = o.dado2 > 0.72;
    if (seEntera) {
      cambiarLealtad(o.quien, -6);
      o.palabras -= 0.25;
    }
    return [
      o.farol
          ? 'Nadie sabe nada de ninguna oferta. Quiere que le subas, y no sabe cómo pedírtelo.'
          : 'Es verdad: ${nombreDelSitio(o.sitio)} le paga \$${cifraClara(enSuPaga(o.quien, o.ofrecen))} ${cadaCuanto(o.quien)}.',
      if (seEntera) 'Se ha enterado de que has preguntado. No le ha hecho gracia.',
    ].join('\n');
  }

  // ── LO QUE DECIDE ─────────────────────────────────────────────────────────

  void _decide(OfertaAlTecnico o) {
    final Final f = decide(o, situacionDelTecnico(o.quien), bolsaAlMes: bolsaAlMes);
    switch (f) {
      case Final.seQueda || Final.seQuedaAvisando || Final.eraUnFarol || Final.rechaza || Final.aMedias || Final.seCae || Final.osVaisJuntos:
        tecnicos.oferta = null;
        _seQueda(o, f);
      case Final.traicion:
        // Te dice que sí, y cobra.
        _seQueda(o, Final.seQueda);
        o
          ..fase = Fase.fingiendo
          ..visto = true
          ..toca = currentAbsWeek + 22 + o.voz % 40;
      case Final.seVaBien:
        // Con una pelea encima, te lleva hasta ella.
        if (scheduledFight != null && weeksUntilFight() <= 40) {
          o
            ..fase = Fase.hastaLaPelea
            ..visto = true;
          _seAcabo(o, f, [
            'Estará en tu esquina hasta la pelea. Después, cada uno por su lado.',
          ]);
        } else {
          _seMarcha(o, f);
        }
      case Final.seVaMal || Final.leEchas:
        _seMarcha(o, f);
    }
  }

  void _seAcabo(OfertaAlTecnico o, Final f, List<String> cambia) {
    tecnicos.acabo = ComoAcabo(
      quien: o.quien,
      papel: o.papel,
      principal: o.principal,
      fin: f,
      motivo: o.motivo,
      cobraba: pagaDe(o.quien, plus: o.antes.plus),
      cobra: pagaDe(o.quien,
          plus: const {Final.seQueda, Final.seQuedaAvisando, Final.eraUnFarol, Final.aMedias}.contains(f) ? o.trato.plus : o.antes.plus),
      frase: loQueDecide(o, f, formaDeHablar(o.quien)),
      cambia: cambia,
      voz: o.voz,
    );
  }

  void _seQueda(OfertaAlTecnico o, Final f) {
    final EstadoDelMiembro e = estadoDe(o.quien);
    final Trato t = o.trato;
    final List<String> cambia = [];
    final int sube = t.plus - o.antes.plus;
    if (sube > 0) {
      e.subida = t.plus;
      e.sueldos.add((_mes, t.plus));
      e.quejas.remove(Queja.subidaNegada);
      cambia.add('Desde hoy cobra \$${cifraClara(pagaDe(o.quien))} ${cadaCuanto(o.quien)}: \$${cifraClara(deMas(o.quien, sube))} más.');
      if (sube >= o.base * 0.3) _elRestoSeEntera(o.quien);
    }
    if (t.porcentaje > o.antes.porcentaje) {
      e.porcentaje = t.porcentaje;
      cambia.add('Se lleva el ${t.porcentaje}% de cada bolsa.');
    }
    final int golpe = pagoDeGolpe(o, t);
    if (golpe > 0) {
      apuntar('Equipo', -golpe);
      cambia.add('Le pagas \$${cifraClara(golpe)} de una vez.');
    }
    for (final g in t.gestos) {
      switch (g) {
        case Gesto.mando:
          e.acuerdos.add(g);
          for (final (n, _) in cuerpoTecnico) {
            if (n != o.quien) cambiarLealtad(n, -5);
          }
          cambia.add('En el campamento manda ${o.quien}.');
        case Gesto.menosHoras:
          e.acuerdos.add(g);
          cambia.add('Trabajará menos horas.');
        case Gesto.viajes:
          e.acuerdos.add(g);
          cambia.add('Le pagas los viajes a casa: \$$kViajesACasa al mes.');
        case Gesto.socio:
          e.acuerdos.add(g);
          noticia('${o.quien} abre su gimnasio con el dinero de $tuNombreDeSiempre');
          cambia.add('Abre su gimnasio, con tu dinero, y sigue en tu esquina.');
        case Gesto.perdon:
          e.quejas.clear();
        case Gesto.adelanto:
          e.quejas.remove(Queja.impago);
        case Gesto.promesaPromotora:
          e.promesas.add(Promesa(g, _mes + 12, currentLeague?.prestige ?? 0));
          cambia.add('Le has prometido una promotora mayor antes de un año.');
        case Gesto.promesaNombre:
          e.promesas.add(Promesa(g, _mes + 6, 0));
          cambia.add('Le debes un agradecimiento en público.');
        case Gesto.cuidarte:
          e.acuerdos.add(g);
          currentFighter.dudas = max(0, currentFighter.dudas - 8);
          cambia.add('Pruebas médicas, y menos golpes en los entrenamientos.');
        case Gesto.traerPupilo:
          final Fighter? f = jovenQuePromete(azarDeHistorias);
          if (f != null && companeros.isNotEmpty) {
            companeros.add(f.name);
            recordar(TipoDeHecho.juntos, quien: [idDe(f), tuId], importancia: 2, datos: {'que': 'pupilo'});
            cambia.add('${f.name} entrena desde hoy con vosotros.');
          } else {
            cambia.add('Su pupilo entrena desde hoy en tu gimnasio.');
          }
        case Gesto.compartir:
          e.acuerdos.add(g);
          cambia.add('Estará contigo solo parte de la semana.');
        case Gesto.escapada:
          currentFighter.morale = (currentFighter.morale + 8).clamp(0, 100);
          fatigue = max(0.0, fatigue - 15);
          cambia.add('Pasáis un mes fuera, entrenando donde nadie os conoce.');
        case Gesto.traerPareja:
          cambia.add('Su pareja se muda a la ciudad.');
        case Gesto.medicos:
          cambia.add('Le ven los mejores médicos. Poco a poco, vuelve a ser quien era.');
      }
    }
    cambiarLealtad(o.quien, switch (f) { Final.seQueda => 13, Final.aMedias => 9, Final.eraUnFarol => 4, Final.seCae => -3, _ => 3 });
    if (f != Final.seCae && f != Final.eraUnFarol) {
      recordar(TipoDeHecho.ayuda,
          quien: [idPorNombre(o.quien), tuId], importancia: 3, causa: archivo.hecho(o.hecho), datos: {'que': 'seQuedo'});
    }
    if (cambia.isEmpty) cambia.add('Todo sigue como estaba.');
    _seAcabo(o, f, cambia);
  }

  // ── SE VA ─────────────────────────────────────────────────────────────────

  void _seMarcha(OfertaAlTecnico o, Final f) {
    final EstadoDelMiembro e = estadoDe(o.quien);
    final int meses = e.meses;
    final int id = idPorNombre(o.quien);
    final String clave = tecnicos.porNombre(o.quien)?.clave ?? claveDelNombre(o.quien);
    final List<String> cambia = [];
    final bool bien = f == Final.seVaBien;
    if (f == Final.traicion) {
      final int desde = e.sueldos.isEmpty ? _mes : e.sueldos.last.$1;
      final int cobrado = max(0, (o.trato.plus - o.antes.plus) * (_mes - desde));
      if (cobrado > 0) cambia.add('Mientras tanto, te ha cobrado \$${cifraClara(cobrado)} de más.');
    } else if (o.trato.plus > o.antes.plus && o.motivo != Motivo.dinero) {
      cambia.add('Le ofreciste más dinero. No era eso.');
    }
    if (o.fachada != null && f != Final.leEchas) cambia.addAll(['No era lo que te había contado.', loQueEra(o.motivo)]);
    if (o.destino == Destino.otroGimnasio) {
      cambia.add('Se va a ${nombreDelSitio(o.sitio)}.');
      final String con = nombreDeId(o.peleador);
      if (con.isNotEmpty) cambia.add(o.principal ? 'Entrenará a $con.' : 'Trabajará con $con.');
    }

    // El hecho, con su porqué: lo demás de la historia tira de él.
    final Hecho? h = recordar(TipoDeHecho.separados,
        quien: [id, tuId], importancia: 4, causa: archivo.hecho(o.hecho),
        datos: {'que': clave.split('.').first, 'fin': f.name, 'por': o.motivo.name}); //
    if (!bien) recordar(TipoDeHecho.desplante, quien: [id, tuId], importancia: 3, causa: h);
    tecnicos.fuera
      ..removeWhere((s) => s.nombre == o.quien)
      ..add(SitioNuevo(
        nombre: o.quien,
        destino: o.destino,
        sitio: o.sitio,
        peleador: o.peleador,
        desde: _mes,
        fin: f,
        motivo: o.motivo,
        principal: o.principal,
        juntos: meses,
        campeon: persona(o.peleador)?.rank == 0,
      ));

    if (o.principal) {
      _cambiarElChat(o.quien);
      final String sitio = _miSitio!;
      tecnicos.enGimnasio[sitio] = '';
      if (gymPorClave(o.sitio) != null) tecnicos.enGimnasio[o.sitio] = clave;
      _notarSuFalta(avances: (15 + meses).clamp(20, 75), cuanto: bien ? 0.03 : 0.05);
      _buscarQuienLeSustituya(bien ? o.quien : null);
    } else {
      quitarDelEquipo(o.quien);
      _notarSuFalta(avances: 20, cuanto: bien ? 0.015 : 0.03);
    }
    tuGente?.remove(clave);
    tecnicos.oferta = null;
    cambia.add(o.principal ? 'Unos meses entrenarás peor.' : 'Se notará unas semanas.');
    if (!entrenando) {
      currentFighter.morale = (currentFighter.morale - (bien ? 5 : 11)).clamp(0, 100);
      if (!bien) currentFighter.dudas = (currentFighter.dudas + 8).clamp(0, 100);
    }
    if (!bien) {
      for (final (n, _) in cuerpoTecnico) {
        cambiarLealtad(n, -4);
      }
    }
    cambia.addAll(_quienSeVaDetras(o, id, bien: bien));

    noticia(switch (o.destino) {
      Destino.suLocal when f != Final.leEchas => '${o.quien} deja a $tuNombreDeSiempre y abre su propio gimnasio',
      _ when f == Final.leEchas => '$tuNombreDeSiempre prescinde de ${o.quien}',
      Destino.dejarlo => '${o.quien} deja los gimnasios después de trabajar con $tuNombreDeSiempre',
      Destino.television => '${o.quien} deja a $tuNombreDeSiempre para comentar peleas',
      Destino.seleccion => '${o.quien} deja a $tuNombreDeSiempre por la selección',
      _ => '${o.quien} y $tuNombreDeSiempre dejan de trabajar juntos',
    });
    if (o.principal) hito('${o.quien} deja tu esquina', detalle: f == Final.leEchas ? 'Lo decidiste tú.' : loQueEra(o.motivo));
    if (bien) {
      mensajeDe(o.quien, 'He dejado tu libreta en la taquilla. Léela antes de cada pelea.');
    }
    _seAcabo(o, f, cambia);
  }

  /// La gente del gimnasio también decide. Cada uno por lo suyo: lo que se
  /// lleva con quien se va, su lealtad y cómo ha acabado la cosa.
  List<String> _quienSeVaDetras(OfertaAlTecnico o, int id, {required bool bien}) {
    if (o.destino == Destino.dejarlo || (!o.principal && !entrenando)) return const [];
    final Random r = azarDeHistorias;
    final List<Fighter> gente = [...equipo]..shuffle(r);
    if (gente.isEmpty) return const [];
    // De un establo no se van en grupo: es tu medio de vida.
    final int tope = entrenando ? 1 : (bien ? 1 : 2);
    final List<String> seVan = [], dudan = [], siguen = [];
    for (final f in gente) {
      final int suyo = idDe(f);
      final double conEl = suerteFija(suyo ^ id, 61);
      double p = (bien ? 0.06 : 0.2) + (conEl - 0.5) * 0.3 - (personalidad(suyo)[Rasgo.lealtad] - 50) / 250;
      if (o.destino == Destino.conLosSuyos) p -= 0.1;
      final double dado = r.nextDouble();
      if (dado < p && seVan.length < tope && gente.length - seVan.length > 1) {
        seVan.add(f.name);
      } else if (dado < p + 0.18) {
        dudan.add(f.name);
      } else {
        siguen.add(f.name);
      }
    }
    for (final n in seVan) {
      companeros.remove(n);
      recordar(TipoDeHecho.separados, quien: [idPorNombre(n), tuId], importancia: 2, datos: {'que': 'pupilo'});
    }
    return [
      for (final n in seVan) '$n se va detrás.',
      for (final n in dudan.take(1)) '$n se lo está pensando.',
      for (final n in siguen.take(1)) '$n te dice que sigue contigo.',
    ];
  }

  /// Lo que os escribisteis se queda con su nombre: quien llegue empieza de
  /// cero.
  void _cambiarElChat(String nombre) {
    for (int i = 0; i < mensajes.length; i++) {
      final Mensaje x = mensajes[i];
      if (x.chat != kTuEntrenador) continue;
      mensajes[i] = Mensaje(
        de: x.mio ? x.de : nombre, chat: nombre, partes: x.partes, ano: x.ano, mes: x.mes, dia: x.dia, hora: x.hora,
        leido: x.leido, mio: x.mio, tipo: x.tipo, opciones: x.opciones, elegida: x.elegida, //
      );
    }
  }

  // ── QUIEN LLEGA ───────────────────────────────────────────────────────────

  void _buscarQuienLeSustituya(String? recomienda) {
    final GymTier nivel = currentGym?.tier ?? tierDeTuGimnasio(playerGym?.level ?? 1);
    final String region = currentGym?.region ?? 'España';
    Tecnico t({bool joven = false, int e = 0, int f = 0}) => tecnicos.nuevo(
        region: region, nivel: nivel, ano: year, ocupado: (n) => delMundo(n) != null, joven: joven, masEnsena: e, masFama: f);
    int pide(Tecnico x, double parte) => max(100, redondea(valorDelTecnico(x) * parte * (2 - empujonDe(Mirada.entrenadores))));
    final Tecnico casa = t(joven: true, e: -6, f: -12);
    final Tecnico nombre = t(e: -3, f: 20);
    final Tecnico oficio = t(e: recomienda == null ? 7 : 14, f: -10);
    tecnicos.aspirantes
      ..clear()
      ..addAll([
        Aspirante(casa.clave, 0, PorQueSuena.deLaCasa),
        Aspirante(nombre.clave, pide(nombre, 0.3), PorQueSuena.conNombre),
        Aspirante(oficio.clave, pide(oficio, 0.15), recomienda == null ? PorQueSuena.conOficio : PorQueSuena.recomendado),
      ]);
    tecnicos.eligeAntes = currentAbsWeek + 15;
    if (modoDelEquipo != Modo.completo) {
      // Se elige solo: el mejor que puedas pagar.
      final List<Aspirante> pagables = [
        for (final a in tecnicos.aspirantes)
          if (money > a.plus * 18) a,
      ]..sort((a, b) => tecnicos.fichas[b.clave]!.ensena.compareTo(tecnicos.fichas[a.clave]!.ensena));
      elegirEntrenador(pagables.firstOrNull ?? tecnicos.aspirantes.first);
    }
  }

  /// Entra [a] a entrenarte.
  String elegirEntrenador(Aspirante a) {
    final Tecnico? t = tecnicos.fichas[a.clave];
    final String? sitio = _miSitio;
    if (t == null || sitio == null) return '';
    tecnicos.enGimnasio[sitio] = t.clave;
    tecnicos.aspirantes.clear();
    final EstadoDelMiembro e = estadoDe(t.nombre);
    if (a.plus > 0) {
      e.subida = a.plus;
      e.sueldos.add((_mes, a.plus));
    }
    // A quien ya estaba en el gimnasio no hay que explicarle nada.
    tecnicos.acopleHasta = currentAbsWeek + (a.porQue == PorQueSuena.deLaCasa ? 4 : 30);
    noticia('${t.nombre} entrena desde hoy a $tuNombreDeSiempre');
    mensajeDe(
        kTuEntrenador,
        switch (t.habla) {
          FormaDeHablar.seca => 'Mañana a las ocho. Trae las manoplas.',
          FormaDeHablar.calida => 'Gracias por la confianza. Vamos a conocernos despacio y a trabajar deprisa.',
          FormaDeHablar.ironica => 'He visto tus últimas peleas. Tenemos trabajo hasta que se nos caiga el pelo.',
          FormaDeHablar.directa => 'Ya tengo tres cosas que cambiar. Te las digo mañana en persona.',
        });
    return '${t.nombre} entra a entrenarte.';
  }

  /// Quien te entrena se viene contigo a tu gimnasio.
  void llevarteloATuGimnasio(Tecnico t) {
    tecnicos.enGimnasio.removeWhere((_, c) => c == t.clave);
    tecnicos.enGimnasio[kEnTuGimnasio] = t.clave;
  }

  // ── LO PROMETIDO ──────────────────────────────────────────────────────────

  void _cumplir(String nombre, Gesto g) {
    final EstadoDelMiembro e = estadoDe(nombre);
    if (!e.promesas.any((p) => p.que == g)) return;
    e.promesas.removeWhere((p) => p.que == g);
    cambiarLealtad(nombre, 10);
    momento('$nombre no olvida que cumpliste lo que le prometiste.');
  }

  void _mirarLasPromesas(String nombre) {
    final EstadoDelMiembro e = estadoDe(nombre);
    for (final p in [...e.promesas]) {
      if (p.que == Gesto.promesaPromotora && (currentLeague?.prestige ?? 0) > p.desde) {
        _cumplir(nombre, p.que);
      } else if (_mes >= p.hasta) {
        e.promesas.remove(p);
        e.quejas[Queja.promesaRota] = _mes;
        cambiarLealtad(nombre, -22);
        recordar(TipoDeHecho.desplante, quien: [tuId, idPorNombre(nombre)], importancia: 3, datos: {'que': 'promesa'});
        mensajeDe(esPrincipal(nombre) ? kTuEntrenador : nombre,
            'Me dijiste una cosa y no ha pasado. No hace falta que contestes.');
      }
    }
  }

  // ── AÑOS DESPUÉS ──────────────────────────────────────────────────────────

  /// Quien te entrenó y hoy está en la esquina de [rival].
  SitioNuevo? exTecnicoDe(Fighter rival) {
    if (modoDelEquipo == Modo.apagado) return null;
    final int id = rival.id > 0 ? rival.id : idPorNombre(rival.name);
    return tecnicos.fuera.where((s) => s.principal && s.peleador > 0 && s.peleador == id).firstOrNull;
  }

  /// Lo que se nota que en la otra esquina hay alguien que te conoce.
  double get castigoPorQuienTeConoce {
    final SitioNuevo? s = scheduledFight == null || entrenando ? null : exTecnicoDe(scheduledFight!.opponent);
    return s == null ? 0 : loQueTeConoce(juntos: s.juntos, hace: _mes - s.desde);
  }

  /// La semana de la pelea contra quien ahora entrena a otro.
  void _anteLaPelea() {
    final sf = scheduledFight;
    if (sf == null || entrenando || pendingEvent != null || weeksUntilFight() > 9 || weeksUntilFight() < 2) return;
    final SitioNuevo? s = exTecnicoDe(sf.opponent);
    final String cual = '${s?.peleador}@${sf.targetYear}-${sf.targetMonth}';
    if (s == null || s.contada == cual) return;
    s.contada = cual;
    final int id = idPorNombre(s.nombre);
    final bool bien = s.fin == Final.seVaBien;
    pendingEvent = RandomEvent(
      '${s.nombre} en la otra esquina',
      '${bien ? 'Os cruzáis en el hotel. Lleva el chándal de ${sf.opponent.name}.' : 'En el careo hay una cara que conoces detrás de ${sf.opponent.name}. No te mira.'}\n'
          'Sabe por dónde respiras, qué mano bajas y a qué hora empiezas a dudar.',
      bien ? 'Darle un abrazo' : 'Acercarte a saludar',
      'Cambiarlo todo en el plan',
      (m) {
        m.recordar(TipoDeHecho.respeto, quien: [m.tuId, id], importancia: 3);
        m.currentFighter.morale = (m.currentFighter.morale + 4).clamp(0, 100);
        return bien
            ? '«Hoy no te puedo desear suerte», te dice. Y te abraza igual.'
            : 'Le tiendes la mano. Tarda un segundo de más en dártela.';
      },
      (m) {
        m.recordar(TipoDeHecho.reencuentro, quien: [m.tuId, id], importancia: 3);
        m.fatigue = (m.fatigue + 6).clamp(0.0, 100.0);
        m.currentFighter.dudas = max(0, m.currentFighter.dudas - 4);
        s.contada = '$cual!';
        return 'Pasas dos noches cambiando lo que siempre haces. Llegas con más cansancio, pero ya no te lee igual.';
      },
    );
  }

  /// Si cambiaste el plan, te conoce menos.
  bool get cambiasteElPlan => scheduledFight != null && (exTecnicoDe(scheduledFight!.opponent)?.contada.endsWith('!') ?? false);

  /// La noche en que peleaste contra su peleador.
  void trasPelearContraSuPeleador(Fighter rival, {required bool gano}) {
    final SitioNuevo? s = entrenando ? null : exTecnicoDe(rival);
    if (s == null) return;
    final bool bien = s.fin == Final.seVaBien;
    recordar(TipoDeHecho.reencuentro, quien: [tuId, idPorNombre(s.nombre)], importancia: 3);
    mensajeDe(
        s.nombre,
        gano
            ? (bien ? 'Me has ganado con lo que te enseñé yo. No sé si reír o llorar.' : 'Has cambiado. Esto no te lo enseñé yo.')
            : (bien ? 'No lo he disfrutado. Quería que lo supieras.' : 'Te dije que la ibas a necesitar.'));
    if (gano) currentFighter.morale = (currentFighter.morale + 6).clamp(0, 100);
  }

  void _mesDeLosQueSeFueron(Random r) {
    for (final s in tecnicos.fuera) {
      if (s.peleador > 0) {
        final Fighter? f = persona(s.peleador);
        if (f == null) {
          s.peleador = 0;
        } else if (f.rank == 0 && !s.campeon) {
          s.campeon = true;
          noticia('${f.name} es campeón con ${s.nombre} en la esquina, que antes trabajó con $tuNombreDeSiempre');
          if (s.fin == Final.seVaBien && s.principal) mensajeDe(s.nombre, 'Ya tengo mi noche grande. Una parte es tuya.');
        } else if (f.rank != 0 && s.campeon) {
          s.campeon = false;
        }
      }
    }
    // Pide volver: solo quien te entrenó, sin nadie a quien entrenar y pasado
    // un tiempo.
    if (entrenando || pendingEvent != null || acabaDePasarAlgo || tecnicos.oferta != null || sinEntrenador) return;
    final Tecnico? ahora = entrenadorPrincipal;
    if (ahora == null || modoDelEquipo != Modo.completo) return;
    for (final s in tecnicos.fuera) {
      if (!s.principal || s.peleador > 0 || s.destino == Destino.dejarlo || s.destino == Destino.suLocal || s.fin == Final.leEchas) continue;
      if (_mes - s.desde < 18 || _mes - s.desde > 120 || r.nextInt(100) >= 4) continue;
      final Tecnico? t = tecnicos.porNombre(s.nombre);
      if (t == null || year - t.nacio >= 68) continue;
      pendingEvent = _quiereVolver(s, t, ahora);
      return;
    }
  }

  RandomEvent _quiereVolver(SitioNuevo s, Tecnico t, Tecnico ahora) {
    final int anos = max(2, (_mes - s.desde + 6) ~/ 12);
    return RandomEvent(
      '${s.nombre} quiere volver',
      'Hace $anos años que se fue. Aparece en la puerta del gimnasio con la misma bolsa de deporte.\n'
          '${s.fin == Final.seVaBien ? '«Me equivoqué. O no. Pero quiero volver.»' : '«No me fui bien. Si me dices que no, lo entiendo.»'}\n'
          'Para que entre, ${ahora.nombre} tiene que salir.',
      'Abrirle la puerta',
      'Seguir con ${ahora.nombre}',
      (m) {
        final String? sitio = m._miSitio;
        if (sitio == null) return 'Ya no es momento.';
        m._cambiarElChat(ahora.nombre);
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, m.idPorNombre(ahora.nombre)], importancia: 3);
        m.tecnicos.fuera.remove(s);
        m.llevarA(t, sitio);
        m.cambiarLealtad(t.nombre, 15);
        m.hito('${t.nombre} vuelve a tu esquina', detalle: 'Hacía $anos años que no trabajabais juntos.');
        return '${ahora.nombre} recoge sus cosas sin hacer ruido.\n${t.nombre} cuelga la chaqueta donde la colgaba antes.';
      },
      (m) {
        s.contada = 'no';
        m.cambiarLealtad(ahora.nombre, 12);
        m.tecnicos.fuera.remove(s);
        return 'Le dices que no. ${ahora.nombre} se entera esa misma tarde, y no lo va a olvidar.';
      },
    );
  }

  void llevarA(Tecnico t, String sitio) {
    tecnicos.enGimnasio.removeWhere((k, c) => c == t.clave && k != sitio);
    tecnicos.enGimnasio[sitio] = t.clave;
    tecnicos.acopleHasta = currentAbsWeek + 6;
  }

  /// Has cambiado de gimnasio y [clave] se queda en el otro.
  void leDejasteAtras(String clave) {
    final Tecnico? t = tecnicos.fichas[clave];
    if (t == null) return;
    final EstadoDelMiembro e = estadoDe(t.nombre);
    final bool bien = e.lealtad >= 60;
    _cambiarElChat(t.nombre);
    if (e.meses >= 3) {
      mensajeDe(t.nombre, bien
          ? 'Me alegro por ti, de verdad. Llámame la noche antes de cada pelea.'
          : 'Me he enterado en recepción. Podías habérmelo dicho tú.');
    }
    cambiarLealtad(t.nombre, -10);
    e
      ..subida = 0
      ..porcentaje = 0
      ..acuerdos.clear()
      ..promesas.clear();
  }

  // ── SIN TI ────────────────────────────────────────────────────────────────

  /// Lo que ofrecería quien lleva tu dinero con cabeza.
  Trato _tratoRazonable(OfertaAlTecnico o) {
    final int falta = max(0, o.ofrecen - o.base);
    final Trato t = o.antes.copia();
    if (o.destino == Destino.otroGimnasio && money > falta * 18) t.plus = max(t.plus, falta);
    final List<Gesto> baratos = [
      for (final g in gestosPara(o))
        if (g != Gesto.socio && g != Gesto.adelanto && g != Gesto.promesaPromotora && g != Gesto.promesaNombre) g,
    ]..sort((a, b) => arregla(b, o.motivo).compareTo(arregla(a, o.motivo)));
    if (baratos.isNotEmpty && arregla(baratos.first, o.motivo) > 0) t.gestos.add(baratos.first);
    return t;
  }

  /// Decide y aplica de una vez, sin escenas. La marcha a la pelea no espera.
  ComoAcabo? _deUnaVez(OfertaAlTecnico o) {
    if (!cuerpoTecnico.any((x) => x.$1 == o.quien)) return null;
    tecnicos.oferta = o;
    Final f = decide(o, situacionDelTecnico(o.quien), bolsaAlMes: bolsaAlMes);
    if (f == Final.traicion) f = Final.seVaMal;
    if (f == Final.seVaBien || f == Final.seVaMal) {
      _seMarcha(o, f);
    } else {
      tecnicos.oferta = null;
      _seQueda(o, f);
    }
    final ComoAcabo x = tecnicos.acabo!;
    tecnicos.acabo = null;
    return x;
  }

  void _seResuelveSolo(OfertaAlTecnico o) {
    o.trato = _tratoRazonable(o);
    final ComoAcabo? x = _deUnaVez(o);
    if (x == null) return;
    alBuzon(x.quien, ['${x.quien}: ${nombreDelFinal(x.fin).toLowerCase()}.', ...x.cambia].join('\n'), tipo: 'equipo');
  }

  RandomEvent _enDosBotones(OfertaAlTecnico o) {
    final Trato t = _tratoRazonable(o)..plus = max(o.antes.plus, o.ofrecen - o.base);
    final int sube = t.plus - o.antes.plus;
    String cuenta(ComoAcabo? x) => x == null ? 'Ya no es momento.' : ['«${x.frase}»', ...x.cambia].join('\n');
    return RandomEvent(
      'Se quieren llevar a ${o.quien}',
      '${loQueLePasa(o.motivo)}\n'
          '${o.destino == Destino.otroGimnasio ? 'Le ofrecen \$${cifraClara(enSuPaga(o.quien, o.ofrecen))} ${cadaCuanto(o.quien)} en ${nombreDelSitio(o.sitio)}.' : 'No es por dinero: tiene otro plan.'}',
      sube > 0 ? 'Subirle \$${cifraClara(deMas(o.quien, sube))} ${cadaCuanto(o.quien)}' : 'Pedirle que se quede',
      'Dejarle ir',
      (m) {
        o.trato = t;
        return cuenta(m._deUnaVez(o));
      },
      (m) {
        o.bendicion = true;
        return cuenta(m._deUnaVez(o));
      },
    );
  }
}
