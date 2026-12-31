// Los otros deportes dentro de la partida: buscar dónde competir, hablarlo,
// prepararlo y pelearlo, y el mundo que se mueve sin ti. Los deportes y quién los
// organiza, en lib/disciplinas.dart; la gente, en lib/deportistas.dart; tu
// carrera, en lib/carrera_deportes.dart.
//
//   · Las llamadas de siempre del boxeo y del kickboxing siguen igual, con la
//     misma frecuencia. Esto es lo que haces tú sin esperar a que llamen.
//   · Solo hay una fecha a la vez, sea del deporte que sea: no se puede estar en
//     dos sitios.
//   · Lo que se aprende de un deporte es de ese deporte. A la jaula vuelve muy
//     poco, y el tiempo que le das se lo quitas a ella.
//
// (test/deportes_partida_test.dart)
import 'dart:math';

import 'archivo.dart';
import 'boxeo.dart';
import 'caracter.dart';
import 'cambio_de_deporte.dart';
import 'carrera_deportes.dart';
import 'casas.dart';
import 'comision.dart';
import 'consecuencias.dart';
import 'cuerpo_de_la_partida.dart';
import 'deberes.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'fight_engine.dart';
import 'fighter.dart';
import 'fighter_database.dart' show weightClasses;
import 'fuera_de_casa.dart';
import 'historias_de_deportes.dart';
import 'historias_del_universo.dart';
import 'hitos.dart';
import 'kickboxing.dart';
import 'league.dart';
import 'manager.dart';
import 'techo_vivo.dart';
import 'memoria.dart';
import 'mente.dart';
import 'name_overrides.dart';
import 'permisos.dart';
import 'peso.dart' show limiteKg;
import 'promotoras_de_la_partida.dart';
import 'random_events.dart' show enDolares;
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'sede.dart';
import 'sedes_de_deportes.dart';
import 'seleccion.dart';
import 'tatami.dart';
import 'tu_casa.dart';
import 'tu_gente.dart';
import 'universo.dart';
import 'vivir_del_deporte.dart';
import 'world_sim.dart';

/// Lo que cuesta al mes cada maestro, por cada tramo de dedicación.
const List<int> kPrecioDelMaestro = [0, 180, 1100];
const List<String> kMaestros = ['Con lo que hay en tu gimnasio', 'El maestro del barrio', 'Alguien que ha estado arriba'];
const List<String> kDedicaciones = ['Nada', 'Una tarde a la semana', 'Media semana', 'Casi todo'];

/// Lo que queda de cada sesión para la jaula según cuánto le das a lo otro.
const List<double> kLoQueQuitaOtroDeporte = [1, 0.95, 0.8, 0.55];

/// El último mundo que se miró entero: se completa una vez por partida abierta.
MundoDeDeportes? _deportesAlDia;

/// Lo que pide una organización y si lo tienes.
typedef Requisito = ({String que, bool tienes});

/// Un torneo de un día: tus rivales, ronda a ronda, si vas pasando.
class CuadroDeTorneo {
  final OrgDeporte org;
  final int cat;
  final List<Atleta> rivales;
  final bool juegos;
  final List<CombateDeTapiz> hechos = [];
  CuadroDeTorneo(this.org, this.cat, this.rivales, {this.juegos = false});

  /// Has perdido un combate.
  bool get caiste => hechos.any((x) => x.acabado && x.ganador == x.b);

  static const List<String> _rondas = ['Octavos', 'Cuartos', 'Semifinal', 'Final'];

  /// Un solo rival: no hay cuadro ni medallas, hay una bolsa.
  bool get suelta => rivales.length == 1;
  String ronda(int i) => suelta ? (org.porVeladas ? 'Combate' : 'Superpelea') : _rondas[_rondas.length - rivales.length + i];
  String get nombre => juegos ? kLosJuegos : org.nombre;
  bool gano(CombateDeTapiz c) => identical(c.ganador, c.a);
  bool get acabado => hechos.isNotEmpty && (!gano(hechos.last) || hechos.length == rivales.length);

  /// 1 oro, 2 plata, 3 bronce, 0 nada.
  int get puesto => !acabado || (suelta && !gano(hechos.last))
      ? 0
      : gano(hechos.last)
          ? 1
          : hechos.length == rivales.length
              ? 2
              : hechos.length == rivales.length - 1
                  ? 3
                  : 0;
}

/// Lo que queda contado de una noche o de un torneo.
class CierreDeDeporte {
  final String titulo, texto;
  final bool bien;
  const CierreDeDeporte(this.titulo, this.texto, {this.bien = false});
}

/// Dentro de cuánto se considera que algo es ya, en avances: tres meses.
const int kPronto = 45;

/// Más lejos que esto no se firma nada: es el de dentro de dos años.
const int kAlOtroAno = 130;

extension DeportesDeLaPartida on Manager {
  /// Quien vive de otro deporte los tiene encendidos, digan lo que digan las
  /// opciones: apagados no le llamaba nadie nunca más.
  Modo get modoDeDeportes {
    final Modo m = opciones.realismo.modoDe(Sistema.disciplinas);
    return m == Modo.apagado && viveDeOtroDeporte ? Modo.completo : m;
  }

  MundoDeDeportes get mundoDeDeportes => losDeportes.mundo;
  FichaDeporte fichaDe(Deporte d) => losDeportes.ficha(idDe(currentFighter), d);
  List<FichaDeporte> get deportesTocados => losDeportes.tocados(idDe(currentFighter));

  /// Lo firmado, si es de otro deporte.
  Deporte? get deporteDeLaNoche {
    final s = scheduledFight;
    if (s == null || !s.boxeo) return null;
    return Deporte.de(s.deporte) ?? (s.kick ? Deporte.kickboxing : Deporte.boxeo);
  }

  OrgDeporte? get orgDeLaNoche => scheduledFight == null ? null : orgDeDeporte(scheduledFight!.orgDeporte);
  /// La noche va al tapiz: un cuadro o un combate suelto contra alguien.
  bool get esNocheDeTapiz => deporteDeLaNoche != null && disciplina(deporteDeLaNoche!).formato == Formato.torneo;
  /// Un cuadro, sin rival firmado. Un combate suelto de tapiz, con su rival,
  /// cuenta como cualquier pelea: se aplaza, sale con su nombre y no es torneo.
  bool get esDiaDeTorneo => esNocheDeTapiz && scheduledFight!.atleta <= 0;

  // ── EL MUNDO ──────────────────────────────────────────────────────────────

  /// Llena los deportes la primera vez: en una partida nueva o en una de antes.
  void abrirLosDeportes() {
    losDeportes.mundo.nombreDeFuera = nombreDeId;
    if (_deportesAlDia == losDeportes.mundo) return;
    _deportesAlDia = losDeportes.mundo;
    final Set<String> ocupados = nombresOcupados;
    final Random r = Random(1 + ocupados.length * 7717 + year);
    if (!losDeportes.mundo.vacio) {
      losDeportes.mundo.paisDeCasa = paisDelJugador;
      if (losDeportes.mundo.completar(rng: r, ano: year, mes: month, nuevoId: personas.nuevo, usados: ocupados, nombreVisible: NameOverrides.de)) pedirGuardadoDelMundo();
      return;
    }
    final m = losDeportes.mundo..paisDeCasa = paisDelJugador;
    m.sembrar(rng: r, ano: year, mes: month, nuevoId: personas.nuevo, usados: ocupados, nombreVisible: NameOverrides.de);
    // Los de las noches de siempre también viven de esto.
    for (final (Deporte d, List<Boxeador> l) in [(Deporte.boxeo, kBoxeadores), (Deporte.kickboxing, kKickboxers)]) {
      final Disciplina x = disciplina(d);
      final o = orgsDe(d).firstWhere((o) => o.nivel == NivelDeOrg.mundial && o.criterio == Acceso.deportiva);
      for (final b in l) {
        if (m.porNombre(b.nombre).isNotEmpty) continue;
        final int id = personas.nuevo();
        m.entra(Atleta(id: id, nombre: b.nombre, pais: x.paises[r.nextInt(x.paises.length)], deporte: d, cat: r.nextInt(x.kilos.length), nivel: b.nivel.toDouble(),
            techo: b.nivel + 1, nacio: year - 25 - r.nextInt(7), org: o.clave)
          ..v = b.victorias
          ..d = b.derrotas
          ..antes = b.kos
          ..puntos = b.nivel * 10);
      }
    }
    losDeportes
      ..ultimoMes = mesDeHoy
      ..ultimoAno = year;
    // Lo que ya habías hecho antes de que se llevara la cuenta entera.
    final int id = idDe(currentFighter);
    if (victoriasBoxeo + derrotasBoxeo + empatesBoxeo > 0) {
      final f = losDeportes.ficha(id, Deporte.boxeo);
      if (f.total == 0) f..vAntes = victoriasBoxeo..dAntes = derrotasBoxeo..eAntes = empatesBoxeo..hecho = 18..cima = 18..desde = mesDeHoy;
    }
    if (victoriasKick + derrotasKick + empatesKick > 0) {
      final f = losDeportes.ficha(id, Deporte.kickboxing);
      if (f.total == 0) f..vAntes = victoriasKick..dAntes = derrotasKick..eAntes = empatesKick..hecho = 20..cima = 20..desde = mesDeHoy;
    }
    pedirGuardadoDelMundo();
  }

  /// Quien llama a la puerta en las noches de siempre: los de la lista mientras
  /// siguen en activo y, cuando se van, los que mandan en cada momento.
  List<Boxeador> boxeadoresDeHoy({required bool kick}) {
    final List<Boxeador> deSalida = kick ? kKickboxers : kBoxeadores;
    if (mundoDeDeportes.vacio) return deSalida;
    final Deporte d = kick ? Deporte.kickboxing : Deporte.boxeo;
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass);
    if (year < 2034) {
      // Los nombres de salida, solo los de tu peso: a un ligero le llamaba un pesado.
      final mios = [
        for (final b in deSalida)
          if ((mundoDeDeportes.gente[d]?.where((a) => a.nombre == b.nombre).firstOrNull?.cat ?? cat) == cat) b,
      ];
      if (mios.isNotEmpty) return mios;
    }
    final o = orgsDe(d).firstWhere((o) => o.nivel == NivelDeOrg.mundial && o.criterio == Acceso.deportiva);
    final l = mundoDeDeportes.ranking(o.clave, cat).where((a) => a.id != idDe(currentFighter)).take(deSalida.length).toList();
    return l.isEmpty ? deSalida : [for (final a in l) _comoBoxeador(a)];
  }

  Boxeador _comoBoxeador(Atleta a) =>
      Boxeador(a.nombre, '', a.nivel.round(), (a.nivel - 8 + suerteFija(a.id, 3) * 14).round().clamp(40, 96), (70 + suerteFija(a.id, 4) * 20).round(), a.v, a.d, a.antes);

  void mesDeLosDeportes() {
    final Modo modo = modoDeDeportes;
    if (modo == Modo.apagado) return;
    abrirLosDeportes();
    if (losDeportes.ultimoMes >= mesDeHoy) return;
    losDeportes.ultimoMes = mesDeHoy;
    final int ano = mesDeHoy ~/ 12, mes = mesDeHoy % 12 + 1;
    final Random r = azarDeHistorias;
    final int yo = idDe(currentFighter);
    final int antes = mundoDeDeportes.sucesos.length;
    final SucesoDeDeporte? ultimo = mundoDeDeportes.sucesos.firstOrNull;
    dejarLosCinturonesDeOtrosDeportes();
    mundoDeDeportes.pasarMes(ano: ano, mes: mes, rng: r, deFuera: {yo, tuId});
    _losTronosQueYaNoSonTuyos(yo);
    _elPlazoDelCinturon(yo);
    if (losDeportes.ultimoAno < ano) {
      losDeportes.ultimoAno = ano;
      mundoDeDeportes.pasarAno(ano: ano, rng: r, nuevoId: personas.nuevo, usados: {...nombresOcupados}, intocables: {
        ..._conFechaContigo,
        for (final s in losDeportes.abiertas) if (s.propuesta != null) s.propuesta!.rivalId,
      });
      if (modo != Modo.simplificado) {
        _losQueCambian(r, ano);
        losQueCruzanDentroDeSuCasa(r, ano);
      }
      pedirGuardadoDelMundo();
    }
    _lasNoticias(ultimo, antes, r);
    if (entrenando || !isRetired) {
      mesDeVivirDelDeporte(r);
      mesDeLaSeleccion(r);
      _entrenarLosDeportes(r);
      _elContratoPide(r);
      if (modo != Modo.simplificado) _quizaTeBuscan(r);
      mesDeTuCasa(r);
      final e = escenaDeDeporteDeHoy(r);
      if (e != null) traer(e);
    }
    // Lo que solo le pasa a quien ha llegado hasta ahí, compitas o no.
    mesDelUniverso(r);
  }

  /// Lo que se cuenta fuera: los cinturones del boxeo y lo que pasa en Los Juegos.
  void _lasNoticias(SucesoDeDeporte? ultimo, int antes, Random r) {
    int n = 0;
    for (final s in mundoDeDeportes.sucesos) {
      if (identical(s, ultimo) || n >= 1) break;
      if (s.que == QuePaso.campeon && r.nextInt(100) < 22 && s.nombre.isNotEmpty) {
        noticia('${s.nombre}, campeón en ${orgDeDeporte(s.org)?.nombre ?? ''} (${disciplina(s.deporte).nombre.toLowerCase()}).');
        n++;
      }
    }
  }

  /// Se cumple el plazo: lo dicen, y dan unos meses más.
  void _elPlazoDelCinturon(int yo) {
    for (final e in (losDeportes.fichas[yo] ?? const <Deporte, FichaDeporte>{}).values) {
      for (final t in e.titulos) {
        if (t.torneo || t.hasta > 0) continue;
        final o = orgDeDeporte(t.org);
        final Trono? suyo = o == null ? null : mundoDeDeportes.trono(t.org, t.cat);
        if (suyo == null || suyo.id != yo || mesDeHoy - suyo.ultima != o!.plazoDeDefensa) continue;
        alBuzon(o.nombre, 'Se ha cumplido el plazo para defender el cinturón. Te damos ${o.mesesSinDefender - o.plazoDeDefensa} meses más. Después queda vacante.', tipo: 'aviso');
      }
    }
  }

  /// Retirado, los cinturones de los otros deportes quedan vacantes.
  void dejarLosCinturonesDeOtrosDeportes() {
    if (!isRetired) return;
    final int yo = idDe(currentFighter);
    final List<String> tuyos = [for (final e in mundoDeDeportes.tronos.entries) if (e.value.id == yo) e.key];
    for (final k in tuyos) {
      final List<String> p = k.split('|');
      final o = orgDeDeporte(p[0]);
      if (o == null) continue;
      final int cat = int.parse(p[1]);
      mundoDeDeportes.dejaElTrono(o, cat, mesDeHoy);
      for (final f in (losDeportes.fichas[yo] ?? const <Deporte, FichaDeporte>{}).values) {
        for (final t in f.titulos) {
          if (t.hasta == 0 && t.org == o.clave && t.cat == cat) t.hasta = mesDeHoy;
        }
      }
      noticia('${currentFighter.name} deja vacante el cinturón de ${o.nombre}.');
    }
  }

  void _losTronosQueYaNoSonTuyos(int yo) {
    for (final e in (losDeportes.fichas[yo] ?? const <Deporte, FichaDeporte>{}).values) {
      for (final t in e.titulos) {
        if (t.torneo || t.hasta > 0) continue;
        if (mundoDeDeportes.trono(t.org, t.cat)?.id == yo) continue;
        t.hasta = mesDeHoy;
        final o = orgDeDeporte(t.org);
        if (o != null) alBuzon(o.nombre, 'Se acabó el plazo para defenderlo. El cinturón queda vacante.\nLo que ganaste sigue siendo tuyo.', tipo: 'aviso');
      }
    }
  }

  // ── CUÁNTO SABES DE CADA UNO ──────────────────────────────────────────────

  /// Lo que se te da, sin que nadie te lo haya enseñado (-5 a +6). No se dice
  /// hasta que llevas un tiempo.
  double aptitudPara(Deporte d, [Fighter? f]) => suerteFija(idDe(f ?? currentFighter) + losDeportes.semilla * 31, 9000 + d.index) * 11 - 5;

  double nivelEn(Deporte d, [Fighter? de]) {
    final Fighter f = de ?? currentFighter;
    final Disciplina x = disciplina(d);
    final double h = losDeportes.siHay(idDe(f), d)?.hecho ?? 0;
    final double base = x.baseDe(f);
    // Ni entrenándolo años llega entero lo que sabes hacer en la jaula: lo que
    // falta lo pone lo que se te dé.
    // Cada deporte tiene su edad: donde manda la chispa se baja antes.
    final double anos = max(0, f.age - x.declive - opciones.anosDeGracia) * 0.7;
    return (base * (x.traslado + (0.94 - x.traslado) * h / 100) + aptitudPara(d, f) * h / 100 + max(0, h - 65) / 35 * 3 - anos).clamp(15.0, 98.0);
  }

  /// Hasta dónde llegarías dándole años. Aparte de lo de la jaula.
  double techoEn(Deporte d) => (disciplina(d).baseDe(currentFighter) * 0.94 + aptitudPara(d) + 3).clamp(20.0, 98.0);

  /// Cómo se te ve en un deporte, sin números.
  String comoSeTeVe(Deporte d) {
    final double h = losDeportes.siHay(idDe(currentFighter), d)?.hecho ?? 0;
    if (h < 1) return 'No lo has tocado';
    if (h < 12) return 'Acabas de llegar';
    if (h < 30) return 'Se te nota de dónde vienes';
    if (h < 55) return 'Ya te mueves como ellos';
    if (h < 80) return 'Uno más';
    return 'Pareces de aquí de toda la vida';
  }

  /// Lo que dice quien te enseña. Hace falta tiempo para saberlo.
  String loQueDiceElMaestro(Deporte d) {
    final double h = losDeportes.siHay(idDe(currentFighter), d)?.hecho ?? 0;
    if (h < 15) return 'Es pronto para decir nada.';
    final double a = aptitudPara(d);
    if (a > 3) return 'Hay cosas que no se enseñan. Tú ya las traías.';
    if (a > 0) return 'Aprendes a buen ritmo.';
    if (a > -3) return 'Lo que sacas aquí lo sacas trabajando.';
    return 'No es lo tuyo. Se puede llegar igual, pero más tarde.';
  }

  /// Cómo te queda una organización: la sensación, no la cuenta.
  String comoTeQueda(OrgDeporte o) {
    final double dif = nivelEn(o.deporte) - o.liston;
    final bool aCiegas = (losDeportes.siHay(idDe(currentFighter), o.deporte)?.hecho ?? 0) < 12;
    final String t = dif < -14
        ? 'Te queda muy lejos'
        : dif < -6
            ? 'Te viene grande'
            : dif < 4
                ? 'De tu nivel'
                : 'Te queda pequeña';
    return aCiegas ? '$t, a ojo' : t;
  }

  double _porLaEdad(Deporte d) {
    final int e = currentFighter.age;
    return e <= 23 ? 1.25 : e <= 28 ? 1.05 : e <= 33 ? 0.85 : 0.62;
  }

  void dedicarA(Deporte d, int cuanto) {
    final f = fichaDe(d);
    f.dedicas = cuanto.clamp(0, 3);
    if (cuanto > 0) {
      llegarA(d);
      f.dejado = 0;
      // No hay semana para dos.
      int resto = 3 - f.dedicas;
      for (final o in deportesTocados) {
        if (o.deporte == d) continue;
        if (o.dedicas > resto) o.dedicas = resto;
        resto -= o.dedicas;
      }
    }
  }

  void elegirMaestro(Deporte d, int cual) => fichaDe(d).maestro = cual.clamp(0, 2);

  /// Lo que le das a los demás deportes, de 0 a 3.
  int get cuantoDedicas => min(3, [for (final f in (losDeportes.fichas[idDe(currentFighter)] ?? const <Deporte, FichaDeporte>{}).values) f.dedicas].fold(0, (a, b) => a + b));

  int costeDeLosMaestros() => [for (final f in deportesTocados) kPrecioDelMaestro[f.maestro] * f.dedicas].fold(0, (a, b) => a + b);

  void _entrenarLosDeportes(Random r) {
    final Fighter f = currentFighter;
    final bool parados = injuredWeeks > 3 || fuera != null || parado != null;
    for (final x in deportesTocados) {
      if (x.dedicas == 0 || parados) {
        if (x.hecho > x.cima * 0.6) x.hecho = max(x.cima * 0.6, x.hecho - 0.5);
        continue;
      }
      final int coste = kPrecioDelMaestro[x.maestro] * x.dedicas;
      if (coste > 0 && money < coste) {
        x.maestro = 0;
        alBuzon('Tu maestro', 'Este mes no le has podido pagar. Vuelves a entrenar con lo que hay.', tipo: 'dinero');
      } else if (coste > 0) {
        apuntar('Otros deportes', -coste);
      }
      x.aprende(const [0.0, 0.9, 2.0, 3.4][x.dedicas] * _porLaEdad(x.deporte) * const [0.8, 1.0, 1.4][x.maestro] * (0.7 + f.fightIq / 230) * empujeAlAprender(x.deporte));
      fatigue = (fatigue + x.dedicas * 3).clamp(0, 100);
      if (x.anoDeSubidas != year) {
        x
          ..anoDeSubidas = year
          ..subidas = 0;
      }
      if (x.subidas < 2 && r.nextInt(100) < x.dedicas * 7) {
        final s = f.moverUnaHabilidad(disciplina(x.deporte).ensena, 1, r);
        if (s != null && s.$2 > 0) {
          x.subidas++;
          final String que = nombreDeHabilidad(s.$1);
          alBuzon('Tu maestro', viveDeOtroDeporte ? 'Se te nota lo que has trabajado: $que +1.' : 'Algo de esto sí te lo llevas a la jaula: $que +1.', tipo: 'aviso');
        }
      }
    }
  }

  // ── BUSCAR ────────────────────────────────────────────────────────────────

  /// Alguien que conoces y que viene de ese deporte.
  String? contactoEn(Deporte d) {
    final f = losDeportes.siHay(idDe(currentFighter), d);
    if (f != null && f.total >= 3) {
      final c = f.combates.reversed.where((c) => c.rival.isNotEmpty).firstOrNull;
      if (c != null) return c.rival;
    }
    for (final n in companeros) {
      final Fighter? x = delMundo(n);
      if (x != null && suerteFija(x.id, 700 + d.index) < 0.10) return x.name;
    }
    return null;
  }

  bool get tienesRepresentante => agentContract != null;

  /// Si tu contrato de la jaula tiene algo que decir (lib/permisos.dart).
  bool pidePermiso(Deporte d) =>
      tuExclusividad != null && haceFaltaPermiso(tuExclusividad!, grupoDe(d));

  /// El torneo del pueblo, sin golpes, no lo mira nadie. Y para lo de tu propia
  /// promotora no hay papel que pedir: se habla con ella (lib/tu_casa.dart).
  bool pidePermisoPara(OrgDeporte o) =>
      pidePermiso(o.deporte) && !esDeTuCasa(o) && (o.nivel.index >= NivelDeOrg.nacional.index || grupoDe(o.deporte).index >= Grupo.golpeo.index);

  int seguidoresPara(OrgDeporte o) => switch (o.clave) {
        'bx.gigantes' => 400000,
        'sg.escuela' => 60000,
        'gr.millon' => 150000,
        _ => 35000,
      };

  /// Si has hecho podio en [o] en los dos últimos años.
  bool podioEn(OrgDeporte o) =>
      fichaDe(o.deporte).titulos.any((t) => t.org == o.clave && t.puesto <= 3 && !losDeportes.gastados.contains('${t.org}|${t.desde}') && (t.hasta == 0 || mesDeHoy - max(t.desde, t.hasta) <= 24));

  /// La plaza vale por todos los podios que hicieron falta para tenerla.
  bool _conPlaza(OrgDeporte o) => sonLosJuegos(o) && plazaPara(o.deporte) != null;

  /// Tres derrotas seguidas cierran puertas, pero no para siempre: se gana algo
  /// más abajo, o se deja pasar un año.
  bool vienesDeCaer(OrgDeporte o) {
    final f = losDeportes.siHay(idDe(currentFighter), o.deporte);
    return f != null && f.combates.isNotEmpty && f.racha <= -3 && o.criterio == Acceso.deportiva && o.nivel.index >= NivelDeOrg.nacional.index && mesDeHoy - f.combates.last.cuando < 13;
  }

  /// Sin un duro no te quedas en casa: a lo de aquí, en lo tuyo, te lleva el club.
  bool pagaElClub(OrgDeporte o) => viveDeOtroDeporte && o.deporte == deportePrincipal && o.nivel.index <= NivelDeOrg.nacional.index && money < o.inscripcion;

  /// A un cinturón no se llega de nuevo: hacen falta victorias, o haber tenido
  /// uno de los de abajo.
  int victoriasPara(OrgDeporte o) => o.tipo != TipoDeOrg.organismo
      ? 0
      : switch (o.nivel) { NivelDeOrg.mundial => 16, NivelDeOrg.internacional => 10, _ => 5 } * (o.deporte == Deporte.boxeo ? 10 : 6) ~/ 10;

  bool tienesCartel(OrgDeporte o) {
    if (o.tipo != TipoDeOrg.organismo || _conNombrePara(o) || esDeTuCasa(o)) return true;
    final f = losDeportes.siHay(idDe(currentFighter), o.deporte);
    if (f == null) return false;
    // Los combates de antes de los cinturones también cuentan.
    if (f.v >= victoriasPara(o)) return true;
    return f.titulos.any((t) => !t.torneo && (orgDeDeporte(t.org)?.nivel.index ?? -1) >= o.nivel.index - 1);
  }

  List<Requisito> loQuePide(OrgDeporte o) {
    final f = losDeportes.siHay(idDe(currentFighter), o.deporte);
    final x = disciplina(o.deporte);
    return [
      if (o.inscripcion > 0) pagaElClub(o) ? (que: 'La inscripción la paga tu club', tienes: true) : (que: 'Pagar la inscripción: ${enDolares(o.inscripcion)}', tienes: money >= o.inscripcion),
      if (o.criterio == Acceso.seleccion)
        if (escalonesDeAbajo(o) case final List<OrgDeporte> l when l.isNotEmpty) (que: 'Un podio en los dos últimos años: ${l.first.nombre}', tienes: l.any(podioEn) || _conPlaza(o)),
      if (vaConSeleccion(o))
        sonLosJuegos(o) ? (que: 'La plaza de tu país para $kLosJuegos', tienes: plazaPara(o.deporte) != null) : (que: 'Ser de los dos primeros de tu país en tu peso', tienes: trabaDeLaSeleccion(o) == null),
      if (vienesDeCaer(o)) (que: 'No venir de perder tres seguidas', tienes: false),
      if (o.criterio == Acceso.taquilla) (que: 'Que la gente sepa quién eres: ${cifraCorta(seguidoresPara(o))} seguidores', tienes: currentFighter.socialMediaFollowers >= seguidoresPara(o)),
      if (o.criterio == Acceso.deportiva) ...[
        (que: 'Saber competir a sus reglas', tienes: (f?.hecho ?? 0) >= (o.nivel.index >= NivelDeOrg.internacional.index ? 25 : 8)),
        if (o.tipo == TipoDeOrg.organismo)
          (que: '${victoriasPara(o)} victorias, o haber tenido un cinturón del escalón de abajo', tienes: tienesCartel(o))
        else if (o.nivel.index >= NivelDeOrg.internacional.index)
          (que: 'Un historial en ${x.nombre.toLowerCase()}, o un nombre hecho fuera', tienes: (f?.total ?? 0) >= 4 || _conNombrePara(o) || esDeTuCasa(o)),
      ],
      if (o.criterio != Acceso.taquilla && o.nivel.index >= NivelDeOrg.internacional.index)
        (que: 'No pasar de ${x.declive + 3} años', tienes: currentFighter.age <= x.declive + 3),
      if (pidePermisoPara(o)) (que: 'El permiso de ${currentLeague!.name}', tienes: permisoPara(o) != null),
      if (laFederacionTieneQueVer(o)) (que: 'Que la federación de judo no ponga pegas', tienes: loQueDiceLaFederacion(o) == null),
    ];
  }

  bool get _nombreEnLaJaula => (currentLeague?.prestige ?? 0) >= 60 && currentFighter.rank <= 10;

  /// Un nombre en la jaula, o un título gordo de otro deporte: llegas con
  /// cartel, no como un desconocido.
  bool _conNombrePara(OrgDeporte o) => _nombreEnLaJaula || cartelDeFueraPara(o.deporte).sonado;

  /// Por qué ahora mismo no puedes ni preguntar; null, puedes.
  String? trabaPara(OrgDeporte o) {
    final String? t = trabaDeSiempre(o);
    if (t != null) return t;
    final Solicitud? no = losDeportes.solicitudes.where((s) => s.org == o.clave && s.estado == EstadoDeSolicitud.rechazada).firstOrNull;
    if (no != null && currentAbsWeek - no.responde < 30) return 'Te dijeron que no hace poco. Espera un par de meses.';
    return null;
  }

  /// Lo mismo, sin contar lo que ya te hayan contestado.
  String? trabaDeSiempre(OrgDeporte o) {
    if (modoDeDeportes == Modo.apagado) return 'Los otros deportes están apagados en esta partida.';
    if (isRetired && !entrenando) return 'Ya no compites.';
    if (reality != null || isInKots || enGrandPrix) return 'Estás en medio de un torneo.';
    if (fuera != null) return 'Aquí arriba no hay cobertura ni para preguntar.';
    if (currentFighter.age < edadMinimaEn(o.deporte)) return 'Con ${currentFighter.age} años no te dejan. Hay que tener ${edadMinimaEn(o.deporte)}.';
    if (o.deporte == Deporte.universitaria && deportePrincipal != Deporte.universitaria) return 'Hay que estar en la universidad.';
    if (o.deporte == Deporte.universitaria && currentFighter.age >= kUltimoAnoDeUniversidad) return 'Tus años de universidad se acabaron.';
    if (suspendidoEn(o.deporte) > 0) return 'La federación te tiene suspendido ${suspendidoEn(o.deporte) - mesDeHoy} meses.';
    final ContratoDeporte? c = losDeportes.siHay(idDe(currentFighter), o.deporte)?.contrato;
    // Un cinturón se pelea en las noches de tu promotora: no rompe el contrato.
    if (c != null && c.exclusiva && c.org != o.clave && o.tipo != TipoDeOrg.organismo && !esAliada(o)) return 'Tienes contrato en exclusiva con ${orgDeDeporte(c.org)?.nombre ?? ''}.';
    if (elProximoSonLosJuegos(o) && !hayJuegos(year)) return 'Lo próximo son $kLosJuegos. Las plazas se reparten ese mismo año.';
    if (o.cada > 1 && cuantoFaltaPara(o) > kAlOtroAno) return 'Es cada dos años. El próximo, en ${fechaDentroDe(cuantoFaltaPara(o)).$3}.';
    if (losDeportes.abiertas.any((s) => s.org == o.clave)) return 'Ya estás hablando con ellos.';
    if (losDeportes.abiertas.length >= 3) return 'Tres conversaciones a la vez ya son muchas.';
    return null;
  }

  Solicitud buscarEn(OrgDeporte o, Via via, {Random? rng}) {
    if (loLlevaTuCasa(o)) return pedirALaCasa(o, PideALaCasa.especial, rng: rng);
    abrirLosDeportes();
    final Random r = rng ?? azarDeHistorias;
    // Donde se entra pagando no hay a quién convencer.
    final int espera = o.criterio == Acceso.abierta
        ? 0
        : switch (via) { Via.tu => 5 + r.nextInt(7), Via.contacto => 2 + r.nextInt(4), Via.representante => 2 + r.nextInt(3), _ => 0 };
    final s = Solicitud(losDeportes.siguiente++, o.clave, via, currentAbsWeek, responde: currentAbsWeek + espera);
    losDeportes.apuntarSolicitud(s);
    if (espera == 0) _contestan(s, r);
    return s;
  }

  /// Cada avance: contestan, se cansan, o se pasa el plazo.
  void avanceDeLosDeportes() {
    if (modoDeDeportes == Modo.apagado) return;
    _loTuyoTeLlama();
    for (final s in losDeportes.abiertas) {
      // Lo que va con calendario tiene su día: pensárselo no lo mueve.
      if (s.propuesta case final PropuestaDeporte p when (orgDeDeporte(s.org)?.meses.isNotEmpty ?? false)) {
        p.dentroDe--;
        if (p.dentroDe < 3) s.responde = currentAbsWeek;
      }
      if (currentAbsWeek < s.responde) continue;
      switch (s.estado) {
        case EstadoDeSolicitud.enviada:
          _contestan(s, azarDeHistorias);
        default:
          s
            ..estado = EstadoDeSolicitud.caducada
            ..propuesta = null;
      }
    }
  }

  void _no(Solicitud s, PorQueNo por, [String con = '']) {
    s
      ..estado = EstadoDeSolicitud.rechazada
      ..porque = por
      ..responde = currentAbsWeek
      ..dicen = por.texto.replaceAll('{0}', con);
    alBuzon(orgDeDeporte(s.org)!.nombre, s.dicen, tipo: 'aviso');
  }

  /// Lo que piensan de ti. Puede salir mal aunque lo tengas todo.
  void _contestan(Solicitud s, Random r) {
    if (s.pide != null) return contestaLaCasa(s, r);
    final o = orgDeDeporte(s.org)!;
    final Disciplina x = disciplina(o.deporte);
    final f = fichaDe(o.deporte);
    final Fighter yo = currentFighter;
    final int cat = x.categoriaPara(yo.weightClass);
    if (s.via == Via.tu && !_conNombrePara(o) && o.nivel.index >= NivelDeOrg.internacional.index && r.nextInt(100) < 16) return _no(s, PorQueNo.silencio);
    if (f.contrato != null && f.contrato!.exclusiva && f.contrato!.org != o.clave && o.tipo != TipoDeOrg.organismo) return _no(s, PorQueNo.exclusiva);
    // Lo primero que hacen es llamar a tu promotora.
    if (s.via != Via.ellos && loQueDiceTuPromotora(o) != null) return _no(s, PorQueNo.permiso);
    if (o.criterio != Acceso.taquilla && o.nivel.index >= NivelDeOrg.internacional.index && yo.age > x.declive + 3) return _no(s, PorQueNo.edad);
    if (o.criterio == Acceso.seleccion) {
      final l = escalonesDeAbajo(o);
      if (l.isNotEmpty && !l.any(podioEn) && !_conPlaza(o)) return _no(s, PorQueNo.escalon, l.first.nombre);
      if (trabaDeLaSeleccion(o) != null) return _no(s, PorQueNo.pais);
    }
    if (o.criterio == Acceso.taquilla) {
      if (yo.socialMediaFollowers < seguidoresPara(o) * (s.via == Via.representante ? 0.75 : 1)) return _no(s, PorQueNo.nombre);
      s.interes = (50 + yo.socialMediaFollowers / seguidoresPara(o) * 8).round().clamp(40, 95);
      return _proponen(s, o, cat, r);
    }
    // Lo que se ve desde fuera no es exacto.
    final double visto = nivelEn(o.deporte) + (s.via == Via.contacto ? 3 : 0) + (_nombreEnLaJaula ? 4 : 0) + r.nextInt(7) - 3;
    final double dif = visto - (o.liston - 9);
    // Un campeón de otra cosa vende entradas aunque sus reglas las aprenda allí.
    s.interes = (50 + dif * 2.4 + min(12, f.v) + (cartelDeFueraPara(o.deporte).sonado ? 18 : 0)).round().clamp(10, 95);
    if (o.criterio == Acceso.deportiva && s.via != Via.ellos) {
      if (vienesDeCaer(o)) return _no(s, PorQueNo.racha);
      if (!tienesCartel(o)) return _no(s, PorQueNo.verde);
      if (dif < -7 || (o.nivel.index >= NivelDeOrg.internacional.index && f.total < 4 && !_conNombrePara(o))) return _no(s, PorQueNo.verde);
      if (r.nextInt(100) < 9) return _no(s, PorQueNo.hueco);
      if (dif < 1 || f.total == 0) {
        s
          ..estado = EstadoDeSolicitud.prueba
          ..responde = currentAbsWeek + 12
          ..dicen = 'Un día en su gimnasio, con dos de los suyos. Si les gusta, hablan.';
        alBuzon(o.nombre, 'Queremos verte antes de hablar de nada. Un día, a puerta cerrada.', tipo: 'aviso');
        return;
      }
    }
    _proponen(s, o, cat, r);
  }

  /// El día de prueba: se gasta un par de días y se sale sabiendo algo más.
  String hacerLaPrueba(Solicitud s, {Random? rng}) {
    final Random r = rng ?? azarDeHistorias;
    final o = orgDeDeporte(s.org)!;
    final f = fichaDe(o.deporte);
    if (s.estado != EstadoDeSolicitud.prueba) return '';
    if (injuredWeeks > 0) return 'Con una lesión no te van a ver bien. Tienen paciencia unas semanas.';
    if (f.desde == 0) f.desde = mesDeHoy;
    f.aprende(2.5);
    fatigue = (fatigue + 14).clamp(0, 100);
    final double dif = nivelEn(o.deporte) - (o.liston - 9) + r.nextDouble() * 8 - 3 - fatigue / 25;
    if (dif > -3) {
      s.interes = (50 + dif * 3).round().clamp(35, 90);
      if (s.pide != null) s.dice = DicenEnLaCasa.si;
      _proponen(s, o, disciplina(o.deporte).categoriaPara(currentFighter.weightClass), r);
      return 'Cinco asaltos con dos que no te conocen. Al acabar, uno te pregunta dónde entrenas.\nEl que manda se guarda el cronómetro. «Hablamos», dice.';
    }
    s
      ..estado = EstadoDeSolicitud.rechazada
      ..porque = PorQueNo.verde
      ..responde = currentAbsWeek
      ..dicen = PorQueNo.verde.texto;
    currentFighter.morale = (currentFighter.morale - 4).clamp(5, 100);
    return 'Te pasas la mañana llegando medio segundo tarde.\nTe dan la mano y una botella de agua. No te dan fecha.';
  }

  /// Los avances que faltan para el próximo mes de los de [o] (mitad de mes).
  /// Avances hasta el próximo en [o]; 0 donde se compite todo el año.
  int cuantoFaltaPara(OrgDeporte o) => o.meses.isEmpty ? 0 : _hastaElTorneo(o);

  int _hastaElTorneo(OrgDeporte o) => proximasFechas(o, 1).firstOrNull ?? 30;

  /// Los avances que faltan para cada una de las [cuantas] próximas.
  List<int> proximasFechas(OrgDeporte o, int cuantas) {
    final List<int> l = [];
    // A una final de conferencia se va con el autobús ya en marcha.
    final int alMenos = o.tipo == TipoDeOrg.universidad ? 4 : o.deBarrio ? 5 : 9;
    for (int i = 0; i < 40; i++) {
      final int m = (month - 1 + i) % 12 + 1, ano = year + (month - 1 + i) ~/ 12;
      final int faltan = i * 15 + o.alDia - week;
      final bool este = o.esElOlimpico && hayJuegos(ano) ? m == kMesDeLosJuegos : o.seCelebraEn(ano) && o.meses.contains(m);
      if (este && faltan >= alMenos) l.add(faltan);
      if (l.length >= cuantas) break;
    }
    return l;
  }

  /// En año de Juegos, el mundial es ese.
  bool elProximoSonLosJuegos(OrgDeporte o) => o.esElOlimpico && hayJuegos(fechaDentroDe(_hastaElTorneo(o)).$3);

  /// Dónde es: lo de casa, en tu país; lo continental, en tu continente.
  Sede sedeDe(OrgDeporte o, {int? dentroDe}) {
    if (o.ciudad.isEmpty) return Sede(paisDelJugador, paisDelJugador, husoDe(paisDelJugador));
    if (o.meses.isNotEmpty) {
      final f = fechaDentroDe(dentroDe ?? _hastaElTorneo(o));
      final Sede? s = sedeDelAno(o, f.$3, f.$2, paisDelJugador);
      if (s != null) return s;
    }
    final String c = continenteDe(paisDelJugador);
    if (!o.continental || continenteDe(o.pais) == c) return Sede(o.ciudad, o.pais, o.huso);
    return switch (c) {
      'América' => const Sede('Ciudad de Panamá', 'Panamá', -5),
      'Asia' => const Sede('Bangkok', 'Tailandia', 7),
      'África' => const Sede('Casablanca', 'Marruecos', 1),
      _ => const Sede('Budapest', 'Hungría', 1),
    };
  }

  /// Los otros cinturones del mundo que van en la misma noche: quien gana al
  /// campeón de una casa se lleva todo lo que traiga puesto.
  List<OrgDeporte> tambienEnJuego(OrgDeporte o, int cat, int rival) => o.tipo != TipoDeOrg.organismo || o.nivel != NivelDeOrg.mundial
      ? const []
      : [
          for (final y in orgsDe(o.deporte))
            if (y.clave != o.clave && y.tipo == TipoDeOrg.organismo && y.nivel == NivelDeOrg.mundial)
              if (mundoDeDeportes.trono(y.clave, cat)?.id case final int id when id == rival || id == idDe(currentFighter)) y,
        ];

  /// Los cinturones que defiendes hoy.
  List<OrgDeporte> tusCinturonesEn(Deporte d) =>
      [for (final t in losDeportes.siHay(idDe(currentFighter), d)?.titulos ?? const <TituloDeporte>[]) if (!t.torneo && t.hasta == 0) ?orgDeDeporte(t.org)];

  /// El que lleva más tiempo esperando a que lo defiendas (medio año o casi).
  OrgDeporte? cinturonPorDefender(Deporte d) {
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass);
    final l = [for (final o in tusCinturonesEn(d)) if (mundoDeDeportes.trono(o.clave, cat) case final Trono t when mesDeHoy - t.ultima >= 4 && trabaPara(o) == null) (o, t.ultima)]
      ..sort((a, b) => a.$2.compareTo(b.$2));
    return l.firstOrNull?.$1;
  }

  /// La propuesta de siempre, para que tu promotora le ponga sus condiciones.
  void ponerPropuesta(Solicitud s, OrgDeporte o, Random r) => _proponen(s, o, disciplina(o.deporte).categoriaPara(currentFighter.weightClass), r);

  double get _famaPara => (0.8 + currentFighter.socialMediaFollowers / 400000).clamp(0.8, 3.0);

  void _proponen(Solicitud s, OrgDeporte o, int cat, Random r) {
    abrirLosDeportes();
    // Uno de cada dos años, con el de este ya pasado, no se ofrece hoy.
    if (o.cada > 1 && _hastaElTorneo(o) > kAlOtroAno) {
      if (s.via != Via.ellos) return _no(s, PorQueNo.bienal);
      s.estado = EstadoDeSolicitud.caducada;
      return;
    }
    final f = fichaDe(o.deporte);
    final Disciplina x = disciplina(o.deporte);
    final int yo = idDe(currentFighter);
    PropuestaDeporte p;
    if (!o.porVeladas && o.criterio == Acceso.taquilla) {
      // Los que venden entradas no montan un cuadro: te buscan a uno.
      final l = [for (final a in mundoDeDeportes.ranking(o.clave, cat)) if (a.id != yo) a];
      final CartelDeFuera cartel = cartelDeFueraPara(o.deporte);
      final Atleta rival = l.isEmpty ? mundoDeDeportes.gente[o.deporte]!.first : _unoParaTi(l, nivelEn(o.deporte), f.combates.where((c) => c.org == o.clave && c.salio == Salio.gana).length + (cartel.sonado ? 3 : 0), r);
      final int bolsa = _redondo((o.paga * (0.3 + currentFighter.socialMediaFollowers / seguidoresPara(o) * 0.15).clamp(0.3, 2.5) * (0.85 + s.interes / 300) * extraPorCartel(cartel)).round());
      p = PropuestaDeporte(rivalId: rival.id, rival: rival.nombre, bolsa: bolsa, prima: _redondo(bolsa ~/ 2), dentroDe: _hastaElTorneo(o));
    } else if (!o.porVeladas) {
      p = PropuestaDeporte(bolsa: o.paga, dentroDe: _hastaElTorneo(o), titulo: true);
    } else {
      final l = [for (final a in mundoDeDeportes.ranking(o.clave, cat)) if (a.id != yo) a];
      final int aqui = f.combates.where((c) => c.org == o.clave && c.salio == Salio.gana).length;
      final bool campeon = f.titulos.any((t) => !t.torneo && t.hasta == 0 && t.org == o.clave && t.cat == cat);
      // El título se gana ganando ahí. En las noches de taquilla no hay cola.
      // A un cinturón sin plantilla se llega con una eliminatoria; en una casa, haciendo cola.
      // En una velada de clubes no hay cinturón: se va a pelear.
      final bool titulo = !(o.meses.isEmpty && o.clave.endsWith('.velada')) && (campeon || (o.comparte ? aqui >= 1 && f.racha >= 1 : aqui >= 3 && f.racha >= 2 && r.nextInt(100) < 55));
      final Atleta rival = l.isEmpty
          ? _deTuPeso(o, cat)
          : titulo
              ? (campeon ? _paraDefender(o, cat, l, r) : l.first)
              : _unoParaTi(l, nivelEn(o.deporte), aqui + (cartelDeFueraPara(o.deporte).sonado ? 3 : 0), r);
      final double puesto = titulo ? 1.6 : (0.55 + aqui * 0.12).clamp(0.55, 1.1);
      int bolsa = o.criterio == Acceso.taquilla ? (o.paga * (0.35 + currentFighter.socialMediaFollowers / seguidoresPara(o) * 0.18)).round() : (o.paga * puesto * _famaPara).round();
      bolsa = _redondo((bolsa * (0.85 + s.interes / 300) * extraPorCartel(cartelDeFueraPara(o.deporte))).round().clamp(100, 25000000));
      // Lo firmado es lo que se cobra; por el cinturón, algo más.
      final ContratoDeporte? mio = f.contrato;
      if (mio != null && mio.org == o.clave) bolsa = titulo ? max(mio.bolsa, _redondo((mio.bolsa * 1.4).round())) : mio.bolsa;
      final bool serie = o.tipo != TipoDeOrg.organismo && s.interes >= 62 && !titulo && o.nivel.index >= NivelDeOrg.nacional.index && f.contrato == null;
      p = PropuestaDeporte(rivalId: rival.id, rival: rival.nombre, bolsa: bolsa, prima: _redondo(bolsa ~/ 3), titulo: titulo,
          dentroDe: o.meses.isNotEmpty ? _hastaElTorneo(o) : (o.nivel.index >= NivelDeOrg.internacional.index ? 26 + r.nextInt(14) : o.deBarrio ? 7 + r.nextInt(7) : 14 + r.nextInt(10)), combates: serie ? 3 : 1, exclusiva: serie);
    }
    if (p.rivalId > 0 || o.meses.isNotEmpty) p.dentroDe = fechaQueCabe(o, p.dentroDe);
    s
      ..estado = EstadoDeSolicitud.propuesta
      ..propuesta = p
      ..paciencia = 3
      ..responde = currentAbsWeek + max(8, min(14, p.dentroDe - 4))
      ..dicen = '';
    if (s.via != Via.casa && (s.via != Via.tu || o.criterio != Acceso.abierta)) {
      alBuzon(o.nombre, x.formato == Formato.torneo && p.rivalId == 0 ? 'Tienes sitio en el cuadro. Contesta antes de que se lo demos a otro.' : o.deporte == deportePrincipal && !entrenando ? 'Tenemos algo para ti. Lo tienes en Inicio.' : 'Tenemos algo para ti. Está en la app Deportes.', tipo: 'aviso');
    }
    // Sin tocar nada: lo lleva quien te representa.
    if (modoDeDeportes == Modo.automatico && s.via != Via.casa && trabaParaFirmar(s) == null && s.interes >= 45) firmarPropuesta(s);
  }

  /// Un aspirante; o, de vez en cuando, el campeón de otra casa.
  Atleta _paraDefender(OrgDeporte o, int cat, List<Atleta> l, Random r) {
    if (o.tipo == TipoDeOrg.organismo && o.nivel == NivelDeOrg.mundial && r.nextInt(100) < 30) {
      final otros = [
        for (final y in orgsDe(o.deporte))
          if (y.clave != o.clave && y.tipo == TipoDeOrg.organismo && y.nivel == NivelDeOrg.mundial)
            if (mundoDeDeportes.porId(mundoDeDeportes.trono(y.clave, cat)?.id ?? 0) case final Atleta a when a.cat == cat && a.id != idDe(currentFighter)) a,
      ];
      if (otros.isNotEmpty) return otros[r.nextInt(otros.length)];
    }
    return l[r.nextInt(min(3, l.length))];
  }

  int _redondo(int n) => n >= 100000 ? (n / 5000).round() * 5000 : n >= 5000 ? (n / 500).round() * 500 : (n / 50).round() * 50;

  /// Para empezar, alguien de tu altura o por debajo; el que gana, sube.
  /// Cuando en esa casa no hay nadie de tu peso: el más parejo que haya.
  Atleta _deTuPeso(OrgDeporte o, int cat) {
    final int yo = idDe(currentFighter);
    final double mio = nivelEn(o.deporte);
    final l = [for (final a in mundoDeDeportes.gente[o.deporte]!) if (a.id != yo) a]
      ..sort((a, b) => ((a.cat - cat).abs() * 100 + (a.nivel - mio).abs()).compareTo((b.cat - cat).abs() * 100 + (b.nivel - mio).abs()));
    return l.first;
  }

  Atleta _unoParaTi(List<Atleta> l, double nivel, int ganadas, Random r) {
    final o = [...l]..sort((a, b) => a.nivel.compareTo(b.nivel));
    final int i = min(o.length - 1, ganadas + r.nextInt(2));
    return o[i];
  }

  // ── NEGOCIAR Y FIRMAR ─────────────────────────────────────────────────────

  List<Pide> loQuePuedesPedir(Solicitud s) {
    final p = s.propuesta;
    if (p == null || p.rivalId == 0) return const [];
    return [
      for (final q in Pide.values)
        if (!s.pedido.contains(q) &&
            (q != Pide.uno || p.combates > 1 && p.tipo == TipoDeContrato.serie) &&
            (q != Pide.rival || !p.titulo) &&
            (q != Pide.tiempo || (orgDeDeporte(s.org)?.meses.isEmpty ?? true)))
          q,
    ];
  }

  String pedir(Solicitud s, Pide q, {Random? rng}) {
    final Random r = rng ?? azarDeHistorias;
    final p = s.propuesta;
    final o = orgDeDeporte(s.org)!;
    if (p == null || !loQuePuedesPedir(s).contains(q)) return '';
    s
      ..estado = EstadoDeSolicitud.negociando
      ..pedido.add(q);
    final int cede = s.interes ~/ 2 + 18 + (s.via == Via.representante ? 12 : 0) - s.pedido.length * 7 - (q == Pide.rival ? 6 : 0);
    if (r.nextInt(100) >= cede) {
      s.paciencia--;
      if (s.paciencia <= 0 || (s.interes < 35 && r.nextInt(100) < 40)) {
        s
          ..estado = EstadoDeSolicitud.caducada
          ..propuesta = null
          ..responde = currentAbsWeek
          ..dicen = 'Recogen los papeles. «Ya si eso, el año que viene».';
        return s.dicen;
      }
      return s.dicen = switch (q) {
        Pide.dinero => '«Es lo que hay». Lo dicen sin levantar la vista.',
        Pide.tiempo => 'La fecha está puesta y el pabellón, pagado.',
        Pide.rival => '«Si no quieres pelear con él, ¿con quién quieres?».',
        Pide.uno => 'Uno solo no les compensa el cartel.',
      };
    }
    switch (q) {
      case Pide.dinero:
        p.bolsa = _redondo((p.bolsa * (1.14 + r.nextDouble() * 0.2)).round());
      case Pide.tiempo:
        p.dentroDe += 12;
      case Pide.rival:
        final l = [for (final a in mundoDeDeportes.ranking(o.clave, disciplina(o.deporte).categoriaPara(currentFighter.weightClass))) if (a.id != p.rivalId && a.id != idDe(currentFighter)) a]
          ..sort((a, b) => a.nivel.compareTo(b.nivel));
        if (l.isNotEmpty) {
          p
            ..rivalId = l.first.id
            ..rival = l.first.nombre
            ..bolsa = _redondo((p.bolsa * 0.85).round());
        }
      case Pide.uno:
        p
          ..combates = 1
          ..exclusiva = false;
    }
    return s.dicen = switch (q) {
      Pide.dinero => 'Tachan una cifra y escriben otra al lado.',
      Pide.tiempo => 'Te dan casi un mes más.',
      Pide.rival => 'Te ponen a ${p.rival}. Y la bolsa baja un poco.',
      Pide.uno => 'Uno, y luego ya se verá.',
    };
  }

  /// Por qué no puedes firmar hoy; null, puedes.
  String? trabaParaFirmar(Solicitud s) {
    // Lo ya firmado va delante.
    pasaLaSegundaFecha();
    final p = s.propuesta;
    final o = orgDeDeporte(s.org)!;
    if (p == null) return 'No hay nada que firmar.';
    if (isRetired && !entrenando) return 'Ya no compites.';
    final sf = scheduledFight;
    if (sf != null) {
      if (p.tipo.esDeCambio) return trabaParaCambiarte;
      if (!cabeOtraFecha(o)) return 'Tienes una fecha firmada contra ${sf.opponent.name}. No se puede estar en dos sitios.';
      final c = comoCae(o, p.dentroDe);
      if (c.encaje == Encaje.noCabe) return 'Tienes otra fecha a ${c.entreMedias * 2} días de esa. No se puede estar en dos sitios.';
    }
    if (reality != null || isInKots || enGrandPrix || fuera != null) return 'Ahora mismo estás en otra cosa.';
    if (injuredWeeks >= p.dentroDe) return 'No llegas: sigues de baja ese día.';
    if (suspensionMedica >= p.dentroDe) return 'La comisión no te deja competir ese día.';
    if (parado != null && avancesParado >= p.dentroDe) return 'Ese día no estás.';
    if (o.inscripcion > 0 && money < o.inscripcion && !pagaElClub(o)) return 'No te llega para la inscripción.';
    return null;
  }

  /// Lo que se queda cada uno de una bolsa de [bruto].
  ({int promotora, int representante, int neto}) loQueQueda(OrgDeporte o, int bruto) {
    final int promo = sePagaPorIr(o) ? (bruto * kParteDelPermiso).round() : 0;
    final int rep = agentContract != null ? ((bruto - promo) * currentAgent.feePercentage / 100).round() : 0;
    return (promotora: promo, representante: rep, neto: bruto - promo - rep);
  }

  /// Al cambiar de categoría, lo que te habían puesto sobre la mesa era contra
  /// gente de la de antes: ponen a alguien de la tuya, y el cinturón no viaja.
  void rivalesDeTuPeso() {
    for (final s in losDeportes.abiertas) {
      final p = s.propuesta;
      final o = orgDeDeporte(s.org);
      if (p == null || o == null || p.rivalId <= 0) continue;
      final int cat = disciplina(o.deporte).categoriaPara(currentFighter.weightClass);
      final Atleta? antes = mundoDeDeportes.porId(p.rivalId);
      if (antes == null || antes.cat == cat) continue;
      final l = [for (final a in mundoDeDeportes.ranking(o.clave, cat)) if (a.id != idDe(currentFighter)) a];
      final Atleta? a = l.isEmpty ? null : l.last;
      p
        ..rivalId = a?.id ?? 0
        ..rival = a?.nombre ?? ''
        ..titulo = false;
    }
  }

  String firmarPropuesta(Solicitud s, {bool aunqueSea = false}) {
    rivalesDeTuPeso();
    final String? no = trabaParaFirmar(s);
    if (no != null) return no;
    final o = orgDeDeporte(s.org)!;
    if (losDeportes.sinPermiso != o.clave) {
      final String? niegan = loQueDiceTuPromotora(o);
      if (niegan != null) return '${currentLeague!.siglas} no firma el permiso. «$niegan»';
    }
    final String? federacion = loQueDiceLaFederacion(o);
    if (federacion != null && !aunqueSea) return 'La federación de judo no te deja: $federacion';
    final String castigo = federacion == null ? '' : '\n${sancionarEnJudo()}';
    final p = s.propuesta!;
    final Disciplina x = disciplina(o.deporte);
    final f = fichaDe(o.deporte);
    final int cat = x.categoriaPara(currentFighter.weightClass);
    if (f.desde == 0) f.desde = mesDeHoy;
    f.dejado = 0;
    if (o.inscripcion > 0 && !pagaElClub(o)) apuntar('Otros deportes', -o.inscripcion);
    // Quien se retiró entre medias no pelea: entra otro.
    Atleta? a = p.rivalId > 0 ? mundoDeDeportes.porId(p.rivalId) : null;
    final bool cuadro = x.formato == Formato.torneo && p.rivalId == 0;
    // En un torneo, el nombre del cartel es el del favorito.
    final otros = mundoDeDeportes.ranking(o.clave, cat).where((a) => a.id != idDe(currentFighter));
    a ??= (cuadro ? otros.firstOrNull : otros.lastOrNull) ?? mundoDeDeportes.gente[o.deporte]!.first;
    final d = fechaDentroDe(p.dentroDe);
    final Sede sede = sedeDe(o, dentroDe: p.dentroDe);
    final nueva = ScheduledFight(comoRival(a), d.$1, d.$2, d.$3, p.bolsa, sede: sede)
      ..boxeo = true
      ..kick = x.ring?.patadas ?? false
      ..deporte = o.deporte.name
      ..orgDeporte = o.clave
      ..atleta = cuadro ? 0 : a.id
      ..tituloDeporte = p.titulo
      ..primaDeporte = p.prima;
    ponerLaFecha(nueva);
    currentOffer = null;
    final String cambio = p.tipo.esDeCambio ? '\n${cambiarteDentroDeLaCasa(o)}' : '';
    if (p.combates > 1 && (f.contrato == null || p.tipo.esDeCambio)) {
      f.contrato = ContratoDeporte(o.clave, quedan: p.combates, bolsa: p.bolsa, prima: p.prima, exclusiva: p.exclusiva, hasta: mesDeHoy + p.combates * 7, tipo: p.tipo, desde: mesDeHoy);
    }
    s
      ..estado = EstadoDeSolicitud.firmada
      ..responde = currentAbsWeek;
    // A espaldas de tu promotora: se enteran, y se paga.
    if (losDeportes.sinPermiso == o.clave) {
      losDeportes.sinPermiso = '';
      final League? l = currentLeague;
      if (l != null) {
        final int multa = min(max(0, money), max(2000, currentContractPurse ~/ 4));
        apuntar('Multas', -multa);
        loTuyoCon(l.acronym).mover(-18);
        alBuzon(l.siglas, 'Has firmado en ${o.nombre} sin nuestro permiso. Está en tu contrato: ${enDolares(multa)} de multa.\nDe esto hablaremos más.', tipo: 'aviso');
      }
    }
    if (o.nivel.index >= NivelDeOrg.internacional.index) {
      noticia(cuadro
          ? '${currentFighter.name} competirá en ${_nombreDelTorneo(o, d.$3, d.$2)}: ${x.nombre.toLowerCase()}.'
          : '${currentFighter.name} firma en ${o.nombre}: ${x.nombre.toLowerCase()} contra ${a.nombre}.');
    }
    if (f.total == 0) recordar(TipoDeHecho.vida, quien: [idDe(currentFighter)], importancia: 3, datos: {'que': 'deporte', 'd': o.deporte.name});
    return '${cuadro ? 'Estás en el cuadro.' : 'Firmado contra ${a.nombre}.'}$castigo${cambio.trimRight()}';
  }

  String _nombreDelTorneo(OrgDeporte o, int ano, int mes) =>
      o.esElOlimpico && hayJuegos(ano) && mes == kMesDeLosJuegos ? kLosJuegos : o.nombre;

  void dejarDeHablar(Solicitud s) => s
    ..estado = EstadoDeSolicitud.abandonada
    ..propuesta = null
    ..responde = currentAbsWeek;

  /// Romper un contrato a medias se paga.
  String romperElContrato(Deporte d) {
    final f = fichaDe(d);
    final c = f.contrato;
    if (c == null) return '';
    final int multa = min(max(0, money), c.bolsa * c.quedan ~/ 3);
    if (multa > 0) apuntar('Otros deportes', -multa);
    f.contrato = null;
    gestoAnte(Mirada.promotores, -5);
    return 'Pagas ${enDolares(multa)} y te vas. En ${orgDeDeporte(c.org)?.nombre ?? ''} no te lo van a olvidar.';
  }

  /// Con contrato, ellos ponen fecha; si no cumples, se acaba.
  void _elContratoPide(Random r) {
    for (final f in deportesTocados) {
      final c = f.contrato;
      if (c == null) continue;
      if (c.quedan <= 0) {
        if (!acabaElDeLaCasa(f, c, r)) f.contrato = null;
        continue;
      }
      if (mesDeHoy > c.hasta) {
        if (acabaElDeLaCasa(f, c, r, vencido: true)) continue;
        f.contrato = null;
        gestoAnte(Mirada.promotores, -3);
        alBuzon(orgDeDeporte(c.org)?.nombre ?? '', 'El contrato vence con ${c.quedan} ${c.quedan == 1 ? 'combate' : 'combates'} sin hacer. No lo renuevan.', tipo: 'aviso');
        continue;
      }
      final int ultimo = f.combates.lastOrNull?.cuando ?? 0;
      final OrgDeporte suya = orgDeDeporte(c.org)!;
      // Con una pelea lejana en lo tuyo, la otra cabe antes o después.
      if (scheduledFight != null && (c.tipo == TipoDeContrato.serie || !cabeOtraFecha(suya) || weeksUntilFight() < kLejosDeTuPelea)) continue;
      if (injuredWeeks > 0 || suspendido || mesDeHoy - ultimo < 2 || losDeportes.abiertas.any((s) => s.org == c.org) || cuantoFaltaPara(suya) > kAlOtroAno) continue;
      _teLlaman(suya, r);
    }
  }

  /// Te llaman ellos, con una propuesta ya encima de la mesa.
  Solicitud queTeLlamen(OrgDeporte o, {int contra = 0}) {
    final s = _teLlaman(o, azarDeHistorias);
    final Atleta? a = contra > 0 ? mundoDeDeportes.porId(contra) : null;
    final p = s.propuesta;
    if (a != null && p != null) {
      s.propuesta = PropuestaDeporte(rivalId: a.id, rival: a.nombre, bolsa: _redondo((o.paga * 1.6 * _famaPara).round()), prima: _redondo(o.paga ~/ 2), dentroDe: max(24, p.dentroDe), titulo: true);
    }
    return s;
  }

  Solicitud _teLlaman(OrgDeporte o, Random r) {
    final s = Solicitud(losDeportes.siguiente++, o.clave, Via.ellos, currentAbsWeek, responde: currentAbsWeek + 10, interes: 58 + r.nextInt(20));
    losDeportes.apuntarSolicitud(s);
    _proponen(s, o, disciplina(o.deporte).categoriaPara(currentFighter.weightClass), r);
    return s;
  }

  /// Donde te dejan competir hoy, de lo más alto a lo de casa.
  List<OrgDeporte> dondePuedesHoy(Deporte d) => [
        for (final n in NivelDeOrg.values.reversed)
          for (final o in orgsDe(d))
            if (o.nivel == n && trabaPara(o) == null && nivelEn(d) >= o.liston - 12 && loQuePide(o).every((r) => r.tienes)) o,
      ];

  /// Viviendo de otro deporte, las ofertas llegan solas, como en la jaula: las
  /// pide el calendario, sin tener que ir a buscarlas.
  void _loTuyoTeLlama() {
    final Deporte? d = deportePrincipal;
    if (d == null || entrenando || isRetired || scheduledFight != null || injuredWeeks > 3 || suspendido || fuera != null || parado != null) return;
    if (reality != null || isInKots || enGrandPrix) return;
    final f = fichaDe(d);
    if (losDeportes.abiertas.any((s) => orgDeDeporte(s.org)!.deporte == d)) return;
    // El cinturón se defiende o se pierde: ponen aspirante, tengas contrato o no.
    final OrgDeporte? toca = cinturonPorDefender(d);
    if (toca != null && azarDeHistorias.nextInt(100) < 14) {
      _teLlaman(toca, azarDeHistorias);
      return;
    }
    if (f.contrato != null || losDeportes.abiertas.any((s) => orgDeDeporte(s.org)!.deporte == d)) return;
    // Decir que no a uno enfría a los demás unos días.
    if (losDeportes.solicitudes.any((s) => (s.estado == EstadoDeSolicitud.abandonada || s.estado == EstadoDeSolicitud.caducada) && currentAbsWeek - s.responde < 4)) return;
    final ultimo = f.combates.lastOrNull;
    if (ultimo != null) {
      final bool velada = disciplina(d).formato == Formato.velada;
      final bool arriba = (orgDeDeporte(ultimo.org)?.nivel.index ?? 0) >= NivelDeOrg.internacional.index;
      // Abajo no se para: en cuanto acaba una, hay otra.
      final bool abajo = orgDeDeporte(ultimo.org)?.deBarrio ?? false;
      if (mesDeHoy - ultimo.cuando < (abajo ? 0 : velada ? (arriba ? 2 : 1) : 1)) return;
    }
    final Random r = azarDeHistorias;
    // A quien está empezando le sale algo casi cada semana.
    final bool empieza = ultimo == null || (orgDeDeporte(ultimo.org)?.nivel.index ?? 0) <= NivelDeOrg.nacional.index;
    if (r.nextInt(100) >= (empieza ? 45 : 22)) return;
    // Nadie llama para dentro de medio año.
    final l = [for (final o in dondePuedesHoy(d)) if (cuantoFaltaPara(o) <= kPronto) o];
    if (l.isEmpty) return;
    // Quien te vio ganar en su casa quiere que vuelvas.
    final OrgDeporte? casa = ultimo == null || ultimo.salio != Salio.gana ? null : l.where((o) => o.clave == ultimo.org && o.porVeladas && o.nivel == NivelDeOrg.mundial && o.tipo != TipoDeOrg.organismo).firstOrNull;
    // Lo normal es lo que toca; si no, algo de lo de arriba, sea cual sea.
    final p = siguientePasoEn(d);
    final int arriba = max(3, l.where((o) => o.nivel == l.first.nivel).length);
    final OrgDeporte o = casa != null && r.nextInt(100) < 40
        ? casa
        : p != null && l.contains(p.org) && r.nextInt(100) < 55
            ? p.org
            : l[r.nextInt(empieza && r.nextBool() ? l.length : min(l.length, arriba))];
    _teLlaman(o, r);
  }

  /// De vez en cuando, alguien ha oído hablar de ti.
  void _quizaTeBuscan(Random r) {
    // Lo que ganaste fuera también hay que defenderlo.
    if (scheduledFight == null && injuredWeeks == 0 && !suspendido && fuera == null && losDeportes.abiertas.isEmpty) {
      for (final f in deportesTocados) {
        final OrgDeporte? o = f.dejado > 0 || f.deporte == deportePrincipal ? null : cinturonPorDefender(f.deporte);
        if (o == null || r.nextInt(100) >= 35) continue;
        _teLlaman(o, r);
        return;
      }
    }
    if (mesDeHoy - losDeportes.ultimaLlamada < 14 || scheduledFight != null || injuredWeeks > 0 || suspendido || fuera != null) return;
    if (losDeportes.abiertas.isNotEmpty || r.nextInt(100) >= 7) return;
    final l = [
      for (final o in kOrgsDeDeporte)
        if (o.nivel.index >= NivelDeOrg.nacional.index && o.criterio != Acceso.abierta && o.criterio != Acceso.seleccion)
          if (trabaPara(o) == null && (!pidePermisoPara(o) || permisoPara(o) != null || (fichaDe(o.deporte).total > 0 && analizarPermiso(o).veredicto != Veredicto.no)))
            if (o.criterio == Acceso.taquilla ? currentFighter.socialMediaFollowers >= seguidoresPara(o) : (tienesCartel(o) && nivelEn(o.deporte) >= o.liston - 7 && (fichaDe(o.deporte).total >= 3 || _conNombrePara(o))))
              o,
    ];
    if (l.isEmpty) return;
    losDeportes.ultimaLlamada = mesDeHoy;
    _teLlaman(l[r.nextInt(l.length)], r);
  }

  // ── LA NOCHE ──────────────────────────────────────────────────────────────

  /// [a] como rival del motor de la jaula.
  Fighter comoRival(Atleta a) {
    final int n = a.nivel.round();
    int cerca(int k, int menos, int ancho) => (n - menos + suerteFija(a.id, k) * ancho).round().clamp(30, 97);
    return Fighter(
      name: a.nombre, nickname: '', age: a.edad(year), weightClass: currentFighter.weightClass, striking: n, grappling: 20, submissions: 10,
      takedownDefense: 30, power: cerca(3, 10, 16), cardio: cerca(5, 4, 12).clamp(70, 95), chin: (70 + suerteFija(a.id, 4) * 20).round(), discipline: 85,
      injuryProneness: 75, fightIq: n, charisma: 60,
    )
      ..id = a.id
      ..pais = a.pais
      ..wins = a.v
      ..losses = a.d
      ..draws = a.e
      ..kos = a.antes;
  }

  /// Tú en el cartel de otro deporte: el récord y lo que vales, los de allí.
  Fighter comoTePresentas(Deporte d) {
    final Fighter f = currentFighter;
    final x = fichaDe(d);
    return Fighter(
      name: f.name, nickname: f.nickname, age: f.age, weightClass: f.weightClass, striking: nivelEn(d).round(), grappling: f.grappling, submissions: f.submissions,
      takedownDefense: f.takedownDefense, power: f.power, cardio: f.cardio, chin: f.chin, discipline: f.discipline, injuryProneness: f.injuryProneness, fightIq: f.fightIq, charisma: f.charisma,
    )
      ..id = f.id
      ..pais = paisDelJugador
      ..rank = x.campeon ? 0 : tuPuestoEn(d) ?? 99
      ..wins = x.v
      ..losses = x.d
      ..draws = x.e;
  }

  /// Los dos que suben al ring en un combate de golpeo del cuadro, que se pelea
  /// con el motor de la jaula (kRingDeTorneo). Son copias: lo que se lleven en
  /// este combate no se queda en la ficha.
  (Fighter, Fighter) paraElRing(CuadroDeTorneo c) {
    final Deporte d = c.org.deporte;
    final Fighter yo = comoTePresentas(d), rival = comoRival(c.rivales[c.hechos.length]);
    final double n = nivelEn(d), h = (losDeportes.siHay(idDe(currentFighter), d)?.hecho ?? 0) / 100;
    // Lo mismo que hasta la noche de una velada (prepararseParaElDeporte).
    int con(int tienes, double mira) => tienes + max(0, ((mira - tienes) * h).round());
    yo
      ..fightIq = con(yo.fightIq, n)
      ..power = con(yo.power, n - 6)
      ..cardio = con(yo.cardio, (n - 2).clamp(70, 92).toDouble())
      // Las marcas de tu cara van contigo: la ceja se abre igual aquí.
      ..cicatrices = misCicatrices;
    if (d == Deporte.sanda) {
      // Proyectar y que no te proyecten es del deporte, no de la jaula.
      for (final (f, v) in [(yo, n.round()), (rival, rival.striking)]) {
        f
          ..grappling = (v - 4).clamp(20, 97)
          ..takedownDefense = v.clamp(20, 97);
      }
    }
    return (yo, rival);
  }

  /// Apunta en el cuadro un combate que se ha peleado en la jaula.
  void apuntarLoDeLaJaula(CombateDeTapiz c, FightEngine e, Fighter yo, Fighter rival) {
    final bool deA = e.fightWinner != null ? e.wonBy(yo) : e.sigStrikesA >= e.sigStrikesB;
    final String metodo = e.winMethod;
    final int centro = e.jueces.length ~/ 2;
    c
      ..acabado = true
      ..ganador = deA ? c.a : c.b
      ..periodo = e.asaltoFinal
      ..forma = metodo == 'DQ'
          ? FormaDeGanar.faltas
          : metodo.contains('Toalla')
              ? FormaDeGanar.abandono
              : metodo == 'DEC' || metodo == 'DRAW' || metodo == 'NC'
                  ? FormaDeGanar.arbitro
                  : FormaDeGanar.final_
      // Como lo diría el acta: KO o TKO.
      ..tecnica = metodo.startsWith('TKO') ? 'TKO' : 'KO';
    // El marcador de cada asalto: cuántos jueces lo vieron de cada uno (con
    // cinco) o la tarjeta del juez de en medio.
    for (int r = 0; r < e.roundScoresA.length; r++) {
      final List<int> x = e.roundScoresA[r], y = e.roundScoresB[r];
      c.cerrados.add(e.jueces.length == 5
          ? ([for (int j = 0; j < 5; j++) if (x[j] > y[j]) 1].length, [for (int j = 0; j < 5; j++) if (y[j] > x[j]) 1].length)
          : (x[centro], y[centro]));
    }
    if (e.jueces.length == 5) {
      for (int j = 0; j < 5; j++) {
        c.tarjetas[j] = (e.judgeScoresA[j], e.judgeScoresB[j]);
        final int dif = e.judgeScoresA[j] - e.judgeScoresB[j];
        if (dif > 0 || (dif == 0 && deA)) {
          c.a.periodos++;
        } else {
          c.b.periodos++;
        }
      }
    }
    // Golpes limpios y, en sanda, proyecciones; en los demás, caídas.
    final bool proyecta = c.disciplina.deporte == Deporte.sanda;
    c.a
      ..total = e.sigStrikesA
      ..puntos = e.sigStrikesA
      ..marcados = proyecta ? e.takedownsA : e.knockdownsA
      ..faltas = e.faltas.where((f) => f.deA).length
      ..gas = yo.currentStamina.clamp(0, 100).toDouble();
    c.b
      ..total = e.sigStrikesB
      ..puntos = e.sigStrikesB
      ..marcados = proyecta ? e.takedownsB : e.knockdownsB
      ..faltas = e.faltas.where((f) => !f.deA).length
      ..gas = rival.currentStamina.clamp(0, 100).toDouble();
  }

  /// Lo que toca trabajar después de perder en lo tuyo: lo más flojo de lo que
  /// cuenta ahí.
  String _deberesDe(Disciplina x) {
    final f = currentFighter;
    final l = [for (final k in x.cuenta.keys) if (f.subSkills.containsKey(k)) k]..sort((a, b) => f.subSkills[a]!.compareTo(f.subSkills[b]!));
    if (l.length < 2 || entrenando || x.deporte != deportePrincipal) return '';
    deberes = Deberes(foco: 'lo que falló', motivo: 'Lo ha visto en la grabación.', claves: l.take(2).toList());
    return '\nTu entrenador ha visto la grabación entera. Entrenar ${nombreDeHabilidad(l[0])} y ${nombreDeHabilidad(l[1])} rinde más las próximas semanas.';
  }

  /// Hasta la noche, lo que vales es lo que vales en ese deporte.
  void prepararseParaElDeporte() {
    final Deporte? d = deporteDeLaNoche;
    if (d == null || scheduledFight!.deporte.isEmpty || modsDeCorte.containsKey('striking')) return;
    final Fighter f = currentFighter;
    final double n = nivelEn(d), h = (losDeportes.siHay(idDe(f), d)?.hecho ?? 0) / 100;
    modDeHoy('striking', n.round() - f.striking);
    // Los años en un deporte también son leer un combate, saber dosificarse y
    // meter el cuerpo en el golpe: lo que en la ficha no se ve.
    int hasta(int tienes, double mira) => max(0, ((mira - tienes) * h).round());
    modDeHoy('fightIq', hasta(f.fightIq, n));
    modDeHoy('power', hasta(f.power, n - 6));
    modDeHoy('cardio', hasta(f.cardio, (n - 2).clamp(70, 92).toDouble()));
  }

  /// El motor de la jaula, con las reglas de esta noche.
  void ponerLasReglas(FightEngine e) {
    final Deporte? d = deporteDeLaNoche;
    final ReglasDeRing? r = d == null ? null : disciplina(d).ring;
    // En la calle se pelea como en la jaula, con derribos y suelo.
    final bool calle = r?.suelo ?? false;
    e
      ..deporte = calle ? null : d
      ..boxeo = !calle
      ..kick = !calle && (r?.patadas ?? false)
      ..maxRounds = asaltosDeLaNoche
      ..minutosPropios = r?.minutos
      ..sinJueces = orgDeLaNoche?.sinJueces ?? false
      ..guantesPropios = r?.guantes;
  }

  /// Lo que se pelea esta noche, en una línea: "Boxeo, a 12 asaltos".
  String get reglasDeLaNoche {
    final Deporte? d = deporteDeLaNoche;
    if (d == null) return '';
    final x = disciplina(d);
    return x.ring == null ? '${x.nombre}, ${x.nombreDeCategoria(x.categoriaPara(currentFighter.weightClass))}' : '${x.nombre}, a $asaltosDeLaNoche asaltos';
  }

  /// Los de esta noche, según quién la monta y si hay un cinturón.
  int get asaltosDeLaNoche {
    final o = orgDeLaNoche;
    if (o != null) return o.asaltos(titulo: scheduledFight!.tituloDeporte);
    final Deporte? d = deporteDeLaNoche;
    return (d == null ? null : disciplina(d).ring?.asaltos) ?? 3;
  }

  /// El nombre de la noche.
  String get nombreDeLaNoche {
    final o = orgDeLaNoche;
    final s = scheduledFight;
    if (o == null || s == null) return nocheDeBoxeo;
    return _nombreDelTorneo(o, s.targetYear, s.targetMonth);
  }

  double _k(double puntosTuyos, double suyos) => 1 / (1 + pow(10, (suyos - puntosTuyos) / 120).toDouble());

  /// Un combate, en tu ficha y en la del otro. El único sitio donde se apunta.
  void apuntarCombate(Deporte d, CombateDeporte c, {double bola = 1}) {
    final f = fichaDe(d);
    if (f.desde == 0) f.desde = mesDeHoy;
    if (f.puntos == 0) f.puntos = nivelEn(d) * 10 - 20;
    f.combates.add(c);
    f.aprende(c.ronda.isEmpty ? 4.5 : 1.8);
    final Atleta? a = mundoDeDeportes.porId(c.rivalId);
    final double esperado = _k(f.puntos, a?.puntos ?? f.puntos);
    final double paso = c.salio == Salio.gana ? 26 * (1 - esperado) : c.salio == Salio.pierde ? -26 * esperado : 0;
    f.puntos += paso;
    if (a == null) return;
    a.puntos -= paso;
    switch (c.salio) {
      case Salio.gana:
        a
          ..d += 1
          ..racha = min(-1, a.racha - 1);
      case Salio.pierde:
        a
          ..v += 1
          ..antes += c.antes ? 1 : 0
          ..racha = max(1, a.racha + 1);
      case Salio.empata:
        a.e++;
      case Salio.nulo:
        break;
    }
    pedirGuardadoDelMundo();
  }

  void _titulo(OrgDeporte o, int cat, Salio s, Atleta? a) {
    final f = fichaDe(o.deporte);
    final int yo = idDe(currentFighter);
    final TituloDeporte? mio = f.titulos.where((t) => !t.torneo && t.hasta == 0 && t.org == o.clave && t.cat == cat).firstOrNull;
    if (s == Salio.gana) {
      if (mio != null) {
        mio.defensas++;
      } else {
        f.titulos.add(TituloDeporte(o.clave, cat, mesDeHoy));
        ponerHito(TipoHito.titulo, 'Campeón en ${o.nombre}', detalle: disciplina(o.deporte).nombre);
        recordar(TipoDeHecho.vida, quien: [yo, if (a != null) a.id], importancia: 5, datos: {'que': 'tituloDeporte', 'o': o.clave});
      }
      mundoDeDeportes.seSienta(o, cat, yo, currentFighter.name, mesDeHoy, otro: a?.nombre ?? '');
    } else if (s == Salio.pierde && a != null) {
      if (mio != null) mio.hasta = mesDeHoy;
      mundoDeDeportes.seSienta(o, cat, a.id, a.nombre, mesDeHoy, otro: currentFighter.name);
    } else if (mio != null) {
      // Un empate no quita cinturones.
      mundoDeDeportes.trono(o.clave, cat)?.ultima = mesDeHoy;
    }
  }

  /// Los seguidores que da ganar ahí.
  int _gente(OrgDeporte o) => switch (o.nivel) {
        NivelDeOrg.local => 300,
        NivelDeOrg.regional => 900,
        NivelDeOrg.nacional => 3000,
        NivelDeOrg.internacional => 18000,
        NivelDeOrg.mundial => o.criterio == Acceso.taquilla ? 160000 : 70000,
      };

  /// Se cierra una noche en el ring.
  CierreDeDeporte cerrarLaVelada(ResultadoBoxeo r) {
    final sf = scheduledFight!;
    final o = orgDeLaNoche!;
    final Disciplina x = disciplina(o.deporte);
    final f = fichaDe(o.deporte);
    final Fighter yo = currentFighter;
    final int cat = x.categoriaPara(yo.weightClass);
    final Atleta? a = mundoDeDeportes.porId(sf.atleta);
    final Salio s = r.empate ? Salio.empata : r.gano ? Salio.gana : Salio.pierde;
    final int bruto = sf.basePurse + (r.gano ? sf.primaDeporte : 0);
    final q = loQueQueda(o, bruto);
    clearWeightCutEffects();
    apuntar('Bolsas', q.neto);
    apuntarCombate(o.deporte, CombateDeporte(cuando: mesDeHoy, org: o.clave, cat: cat, rivalId: sf.atleta, rival: sf.opponent.name, salio: s, como: r.metodo,
        asalto: r.asalto, antes: r.antesDelLimite, titulo: sf.tituloDeporte, cobro: q.neto, donde: sf.sede?.nombre ?? ''));
    // El rival y tú, medidos en ese deporte y no por la jaula.
    final int rivalAqui = a?.nivel.round() ?? sf.opponent.mediaGeneral;
    String? rompes;
    if (s != Salio.nulo) {
      granNoche(
          gano: s == Salio.gana,
          titulo: sf.tituloDeporte && s == Salio.gana,
          rivalMedia: rivalAqui,
          tuMedia: nivelEn(o.deporte).round(),
          metodo: r.metodo,
          asalto: r.asalto,
          tresSeguidas: f.combates.length >= 3 && f.combates.reversed.take(3).every((x) => x.salio == Salio.pierde));
    }
    if (s == Salio.gana && r.antesDelLimite) rompes = _romperEnDeporte(o.deporte, rivalAqui);
    formarElTecho();
    if (o.deporte == Deporte.boxeo) {
      s == Salio.gana ? victoriasBoxeo++ : s == Salio.pierde ? derrotasBoxeo++ : empatesBoxeo++;
    } else if (o.deporte == Deporte.kickboxing) {
      s == Salio.gana ? victoriasKick++ : s == Salio.pierde ? derrotasKick++ : empatesKick++;
    }
    final otrosCinturones = sf.tituloDeporte ? tambienEnJuego(o, cat, sf.atleta) : const <OrgDeporte>[];
    if (sf.tituloDeporte) {
      for (final y in [o, ...otrosCinturones]) {
        _titulo(y, cat, s, a);
      }
    }
    if (f.contrato != null && f.contrato!.org == o.clave && f.contrato!.quedan > 0) f.contrato!.quedan--;
    final String como = r.antesDelLimite ? '${r.metodo} en el asalto ${r.asalto}' : r.metodo.toLowerCase();
    final String rival = sf.opponent.name;
    final bool arriba = o.nivel.index >= NivelDeOrg.internacional.index;
    String texto;
    if (s == Salio.gana) {
      yo.gainFollowers(_gente(o) * (sf.tituloDeporte ? 2 : 1));
      yo.morale = (yo.morale + (sf.tituloDeporte ? 16 : 8)).clamp(5, 100);
      if (arriba) bonusReputation += sf.tituloDeporte ? 8 : 3;
      texto = sf.tituloDeporte ? 'Ganas a $rival por $como. El cinturón de ${o.nombre} se va contigo.' : 'Ganas a $rival por $como.';
      if (otrosCinturones.isNotEmpty) {
        texto += '\nY no vas solo con uno: ${otrosCinturones.map((y) => y.nombre).join(', ')}.';
        final todos = [for (final y in orgsDe(o.deporte)) if (!y.comparte && y.tipo == TipoDeOrg.organismo && y.nivel == NivelDeOrg.mundial) y.clave];
        final tuyos = tusCinturonesEn(o.deporte).map((y) => y.clave).toSet();
        if (todos.length > 1 && tuyos.containsAll(todos) && !hitos.any((h) => h.titulo == 'Campeón indiscutido' && h.detalle == x.nombre)) {
          ponerHito(TipoHito.titulo, 'Campeón indiscutido', detalle: x.nombre);
          texto += '\nEn tu peso ya no hay otro campeón. Solo tú.';
        }
      }
    } else if (s == Salio.empata) {
      yo.gainFollowers(_gente(o) ~/ 3);
      texto = 'Empate con $rival.';
    } else {
      yo.gainFollowers(_gente(o) ~/ 6);
      yo.morale = (yo.morale - 9).clamp(5, 100);
      if (r.antesDelLimite) {
        secuelasDe('KO');
        yo.dudas = (yo.dudas + dudasPorDerrota('KO', saludCabeza: r.cabeza, rachaDerrotas: 1) * 6 ~/ 10).clamp(0, 100);
      }
      texto = '$rival gana por $como.';
      if (otrosCinturones.isNotEmpty) texto += '\nSe lleva todo lo que había en la mesa: ${[o, ...otrosCinturones].map((y) => y.nombre).join(', ')}.';
    }
    if (arriba) noticia(s == Salio.gana ? '${yo.name} gana a $rival en ${o.nombre} por $como.' : s == Salio.empata ? '${yo.name} y $rival empatan en ${o.nombre}.' : '$rival gana a ${yo.name} en ${o.nombre} por $como.');
    texto += '\n${_enQueSeVa(q)}';
    if (s == Salio.pierde) texto += _deberesDe(x);
    texto += loQueDejaEnTuCasa(o, s, titulo: sf.tituloDeporte);
    if (f.total == 1 && currentFighter.history.isNotEmpty) texto += '\nTu primera en ${x.nombre.toLowerCase()}. Va aparte del récord de la jaula.';
    if (rompes != null) texto += '\n$rompes';
    fatigue = (fatigue + 18).clamp(0, 100);
    // La baja médica, antes de que pase delante la otra fecha: si no llegas, se cae.
    final Suspension? sus = suspensionTrasPelea(perdio: s == Salio.pierde, metodo: r.antesDelLimite ? 'KO' : 'DEC', saludCabeza: r.cabeza);
    if (sus != null) {
      final String t = suspender(sus);
      if (t.isNotEmpty) texto += '\n$t';
    }
    _seAcaba();
    weeksSinceLastFight = 0;
    advanceWeek();
    revisarLogrosDeDeporte();
    return CierreDeDeporte(s == Salio.gana ? 'Victoria' : s == Salio.empata ? 'Empate' : 'Derrota', texto, bien: s == Salio.gana);
  }

  String _enQueSeVa(({int promotora, int representante, int neto}) q) => [
        'Cobras ${enDolares(q.neto)}.',
        if (q.promotora > 0) 'Tu promotora se queda ${enDolares(q.promotora)}.',
        if (q.representante > 0) 'Tu representante, ${enDolares(q.representante)}.',
      ].join(' ');

  void _seAcaba() {
    if (orgDeLaNoche != null) gastarPermiso(orgDeLaNoche!);
    scheduledFight = null;
    assignedReferee = null;
    pasaLaSegundaFecha();
  }

  // ── EL TORNEO ─────────────────────────────────────────────────────────────

  EnElTapiz tuEnElTapiz(Deporte d, {int hechos = 0}) => EnElTapiz(idDe(currentFighter), currentFighter.name,
      nivelEn(d) - fatigue / 18 - losDeportes.tocado * 4 - castigoPorLoQueArrastras * 40, cardio: currentFighter.cardio.toDouble())
    ..gas = (100 - hechos * 9).clamp(55, 100).toDouble();

  EnElTapiz suyoEnElTapiz(Atleta a, {int hechos = 0}) => EnElTapiz(a.id, a.nombre, a.nivel, cardio: 72 + suerteFija(a.id, 5) * 18)
    ..gas = (100 - hechos * 9).clamp(55, 100).toDouble();

  /// El cuadro de hoy: contra quién te tocaría en cada ronda si vas pasando.
  CuadroDeTorneo cuadroDeHoy({Random? rng}) {
    final Random r = rng ?? azarDeHistorias;
    final o = orgDeLaNoche!;
    final sf = scheduledFight!;
    final Disciplina x = disciplina(o.deporte);
    final int cat = x.categoriaPara(currentFighter.weightClass);
    final int rondas = o.nivel.index >= NivelDeOrg.internacional.index ? 4 : 3;
    final int yo = idDe(currentFighter);
    // Donde se va a un combate, nunca hay cuadro.
    if (sf.atleta > 0 || o.porVeladas) {
      return CuadroDeTorneo(o, cat, [
        mundoDeDeportes.porId(sf.atleta) ?? mundoDeDeportes.ranking(o.clave, cat).firstWhere((a) => a.id != yo, orElse: () => _deTuPeso(o, cat)),
      ]);
    }
    final gente = <Atleta>[
      for (final a in mundoDeDeportes.ranking(o.clave, cat)) if (a.id != yo) a,
    ];
    // Lo que falta para el cuadro viene de los demás: primero, los más cerca.
    final otros = [for (final a in mundoDeDeportes.gente[o.deporte]!) if (a.cat == cat && a.org != o.clave && a.id != yo && !gente.contains(a) && mundoDeDeportes.cabe(o, a.pais) && (!o.deCasa || orgDeDeporte(a.org)!.deCasa)) a]
      ..sort((a, b) => (a.nivel - o.liston).abs().compareTo((b.nivel - o.liston).abs()));
    final int hacen = (1 << rondas) - 1;
    for (final a in otros) {
      if (gente.length >= hacen) break;
      gente.add(a);
    }
    while (gente.length < hacen) {
      final cerca = [for (final a in mundoDeDeportes.gente[o.deporte]!) if ((a.cat - cat).abs() == 1 && !gente.contains(a) && a.id != yo) a]
        ..sort((a, b) => (a.nivel - o.liston).abs().compareTo((b.nivel - o.liston).abs()));
      gente.add(cerca[r.nextInt(min(6, cerca.length))]);
    }
    final pool = gente.take(hacen).toList()..shuffle(r);
    final rivales = <Atleta>[];
    int desde = 0;
    for (int i = 0; i < rondas; i++) {
      // Por tu lado del cuadro llega quien haya podido con los suyos.
      List<Atleta> g = pool.sublist(desde, desde + (1 << i));
      desde += 1 << i;
      while (g.length > 1) {
        g = [for (int k = 0; k < g.length; k += 2) r.nextDouble() < 1 / (1 + exp(-(g[k].nivel - g[k + 1].nivel) / 6.5)) ? g[k] : g[k + 1]];
      }
      rivales.add(g.first);
    }
    // El sorteo ya se sabía: un compañero en la primera ronda.
    final Fighter? c = losDeportes.primero > 0 ? persona(losDeportes.primero) : null;
    if (c != null) {
      rivales[0] = Atleta(id: c.id, nombre: c.name, pais: paisDe(c), deporte: o.deporte, cat: cat, nivel: x.baseDe(c) * x.traslado + 5, techo: 90, nacio: year - c.age, org: o.clave, enLaJaula: true);
    }
    return CuadroDeTorneo(o, cat, rivales, juegos: _nombreDelTorneo(o, sf.targetYear, sf.targetMonth) == kLosJuegos);
  }

  CombateDeTapiz siguienteCombate(CuadroDeTorneo c, {Random? rng}) => CombateDeTapiz(
      disciplina(c.org.deporte), tuEnElTapiz(c.org.deporte, hechos: c.hechos.length), suyoEnElTapiz(c.rivales[c.hechos.length], hechos: c.hechos.length), rng: rng ?? azarDeHistorias, reglas: c.org.tapizPropio);

  /// El torneo entero sin ti delante.
  CuadroDeTorneo jugarElTorneoSolo({Random? rng}) {
    final c = cuadroDeHoy(rng: rng);
    while (!c.acabado) {
      c.hechos.add(siguienteCombate(c, rng: rng)..resolver());
    }
    return c;
  }

  /// Una superpelea: se cobra por subir y algo más por ganar. No hay medallas.
  CierreDeDeporte _cerrarLaSuperpelea(CuadroDeTorneo c, Random r) {
    final o = c.org;
    final sf = scheduledFight!;
    final f = currentFighter;
    final Atleta a = c.rivales.first;
    final m = c.hechos.first;
    final bool gano = c.gano(m);
    final bool porElCinturon = sf.tituloDeporte && o.porVeladas;
    final q = loQueQueda(o, sf.basePurse + (gano ? sf.primaDeporte : 0));
    apuntarCombate(o.deporte, CombateDeporte(cuando: mesDeHoy, org: o.clave, cat: c.cat, rivalId: a.id, rival: a.nombre, salio: gano ? Salio.gana : Salio.pierde, como: m.resumen, asalto: m.periodo,
        antes: m.forma == FormaDeGanar.final_, titulo: porElCinturon, ronda: c.ronda(0), cobro: q.neto, donde: sf.sede?.nombre ?? ''));
    if (porElCinturon) _titulo(o, c.cat, gano ? Salio.gana : Salio.pierde, a);
    final String? rompes = _lasNochesDelTapiz(o.deporte, titulo: porElCinturon && gano, vencidos: [if (gano) a.nivel.round()],
        finalizados: [if (gano && m.forma == FormaDeGanar.final_) a.nivel.round()]);
    final contrato = fichaDe(o.deporte).contrato;
    if (contrato != null && contrato.org == o.clave && contrato.quedan > 0) contrato.quedan--;
    if (q.neto > 0) apuntar('Bolsas', q.neto);
    gastarPermiso(o);
    f
      ..gainFollowers(gano ? _gente(o) * (porElCinturon ? 2 : 1) : _gente(o) ~/ 6)
      ..morale = (f.morale + (gano ? 10 : -5)).clamp(5, 100);
    fatigue = (fatigue + 14).clamp(0, 100);
    if (o.nivel.index >= NivelDeOrg.internacional.index) noticia('${f.name} ${gano ? 'gana a' : 'cae ante'} ${a.nombre} en ${o.nombre} (${disciplina(o.deporte).nombre.toLowerCase()}).');
    String texto = porElCinturon
        ? (gano ? 'Le ganas a ${a.nombre}. El cinturón de ${o.nombre} se va contigo.' : '${a.nombre} gana, y el cinturón de ${o.nombre} es suyo.')
        : gano ? 'Una sola pelea, sin cuadro y sin mañana. ${a.nombre} te levanta el brazo.' : 'Una sola pelea y es de ${a.nombre}. Os quedáis hablando en el centro, sentados.';
    texto += '\n${_enQueSeVa(q)}';
    texto += loQueDejaEnTuCasa(o, gano ? Salio.gana : Salio.pierde, titulo: porElCinturon);
    if (rompes != null) texto += '\n$rompes';
    _seAcaba();
    losDeportes
      ..tocado = 0
      ..primero = 0;
    advanceWeek();
    revisarLogrosDeDeporte();
    return CierreDeDeporte(gano ? 'Ganas' : 'Pierdes', texto, bien: gano);
  }

  /// Las noches del tapiz también mueven el techo: un oro grande, ganar a
  /// alguien mejor, acabar antes, o tres derrotas seguidas.
  String? _lasNochesDelTapiz(Deporte d, {required bool titulo, required List<int> vencidos, required List<int> finalizados}) {
    final f = fichaDe(d);
    final int tu = nivelEn(d).round();
    final int mejor = vencidos.isEmpty ? 0 : vencidos.reduce(max);
    granNoche(
        gano: titulo || mejor >= tu + 4,
        titulo: titulo,
        rivalMedia: mejor,
        tuMedia: tu,
        metodo: '',
        asalto: 0,
        tresSeguidas: f.combates.length >= 3 && f.combates.reversed.take(3).every((x) => x.salio == Salio.pierde));
    String? rompes;
    for (final int nivel in finalizados) {
      rompes = _romperEnDeporte(d, nivel) ?? rompes;
    }
    formarElTecho();
    return rompes;
  }

  /// Acabar antes de tiempo siendo joven, en cualquier deporte.
  String? _romperEnDeporte(Deporte d, int rival) {
    if (!peleasTu) return null;
    final ganadas = fichaDe(d).combates.where((x) => x.salio == Salio.gana).toList();
    return romperElTecho(
        quality: ((rival - nivelEn(d) + 8.0) / 16.0).clamp(0.0, 1.5),
        finishRate: ganadas.isEmpty ? 0.0 : ganadas.where((x) => x.antes).length / ganadas.length);
  }

  CierreDeDeporte cerrarElTorneo(CuadroDeTorneo c, {Random? rng}) {
    final Random r = rng ?? azarDeHistorias;
    if (c.suelta) return _cerrarLaSuperpelea(c, r);
    final o = c.org;
    final Disciplina x = disciplina(o.deporte);
    final f = fichaDe(o.deporte);
    final sf = scheduledFight!;
    final Fighter yo = currentFighter;
    final int puesto = c.puesto;
    final int premio = switch (puesto) { 1 => o.paga, 2 => o.paga * 2 ~/ 5, 3 => o.paga ~/ 5, _ => 0 } * (c.juegos ? 2 : 1);
    final int rep = agentContract != null ? premio * currentAgent.feePercentage ~/ 100 : 0;
    for (int i = 0; i < c.hechos.length; i++) {
      final m = c.hechos[i];
      final bool g = c.gano(m);
      apuntarCombate(o.deporte, CombateDeporte(cuando: mesDeHoy, org: o.clave, cat: c.cat, rivalId: c.rivales[i].id, rival: c.rivales[i].nombre, salio: g ? Salio.gana : Salio.pierde,
          como: m.resumen, asalto: m.periodo, antes: m.forma == FormaDeGanar.final_, titulo: i == c.rivales.length - 1, ronda: c.ronda(i), cobro: i == c.hechos.length - 1 ? premio - rep : 0, donde: sf.sede?.nombre ?? ''));
    }
    if (premio > 0) apuntar('Bolsas', premio - rep);
    final String? rompes = _lasNochesDelTapiz(o.deporte,
        titulo: puesto == 1 && o.nivel.index >= NivelDeOrg.nacional.index,
        vencidos: [for (int i = 0; i < c.hechos.length; i++) if (c.gano(c.hechos[i])) c.rivales[i].nivel.round()],
        finalizados: [for (int i = 0; i < c.hechos.length; i++) if (c.gano(c.hechos[i]) && c.hechos[i].forma == FormaDeGanar.final_) c.rivales[i].nivel.round()]);
    if (puesto > 0) f.titulos.add(TituloDeporte(o.clave, c.cat, mesDeHoy, hasta: mesDeHoy, torneo: true, puesto: puesto, juegos: c.juegos));
    final int cuando = mesDeHoy;
    if (puesto == 1) {
      mundoDeDeportes.seSienta(o, c.cat, idDe(yo), yo.name, cuando, otro: c.rivales.last.nombre);
      if (o.nivel.index >= NivelDeOrg.nacional.index) {
        ponerHito(TipoHito.titulo, 'Oro: ${c.nombre}', detalle: x.nombre);
        recordar(TipoDeHecho.vida, quien: [idDe(yo)], importancia: c.juegos ? 5 : 4, datos: {'que': 'tituloDeporte', 'o': o.clave});
      }
    } else {
      // Alguien se llevó el oro: quien te ganó, si siguió ganando.
      Atleta oro = c.rivales[c.hechos.length - 1];
      for (final a in c.rivales.skip(c.hechos.length)) {
        if (r.nextDouble() < 1 / (1 + exp(-(a.nivel - oro.nivel) / 6.5))) oro = a;
      }
      mundoDeDeportes.seSienta(o, c.cat, oro.id, oro.nombre, cuando);
      if (puesto > 0 && o.nivel.index >= NivelDeOrg.internacional.index) ponerHito(TipoHito.otro, '${puesto == 2 ? 'Plata' : 'Bronce'}: ${c.nombre}', detalle: x.nombre);
    }
    if (c.juegos) mundoDeDeportes.contar(SucesoDeDeporte(cuando, QuePaso.juegos, o.deporte, o.clave, c.cat, puesto == 1 ? idDe(yo) : mundoDeDeportes.trono(o.clave, c.cat)?.id ?? 0,
        puesto == 1 ? yo.name : nombreDeId(mundoDeDeportes.trono(o.clave, c.cat)?.id ?? 0)));
    final int gente = _gente(o) * (c.juegos ? 5 : 1);
    yo.gainFollowers(puesto == 1 ? gente : puesto > 0 ? gente ~/ 3 : gente ~/ 12);
    yo.morale = (yo.morale + switch (puesto) { 1 => 14, 2 => 3, 3 => 5, _ => -6 }).clamp(5, 100);
    if (puesto > 0 && o.nivel == NivelDeOrg.mundial) bonusReputation += c.juegos ? 10 : 4;
    fatigue = (fatigue + 8 + c.hechos.length * 5).clamp(0, 100);
    final int ganados = c.hechos.where(c.gano).length;
    if (o.nivel.index >= NivelDeOrg.internacional.index && puesto > 0) {
      noticia('${yo.name}, ${const ['', 'oro', 'plata', 'bronce'][puesto]} en ${c.nombre} (${x.nombre.toLowerCase()}).');
    }
    final String cabeza = const ['Fuera', 'Oro', 'Plata', 'Bronce'][puesto];
    String texto = switch (puesto) {
      1 => c.juegos ? 'Cuatro años son mil cuatrocientos sesenta días. Esto ha durado una tarde.\nSuena tu himno y no te acuerdas de la letra.' : 'Cuatro caras distintas y ninguna ha podido contigo.',
      2 => 'Caes en la final ante ${c.rivales.last.nombre}. En la foto, los dos miráis al mismo sitio.',
      3 => 'Te quedas a una de la final. Hay bronce para los dos que caen ahí.',
      _ => ganados == 0 ? 'Un combate y a la ducha. El autobús sale a las ocho.' : 'Pasas ${ganados == 1 ? 'una ronda' : '$ganados rondas'} y te paran ahí.',
    };
    if (o.nivel.index < NivelDeOrg.internacional.index && puesto == 1) texto = '${c.hechos.length} combates en un día y los ganas todos. Te cuelgan la medalla en el pasillo.';
    if (premio > 0) texto += '\nEl premio son ${enDolares(premio)}${rep > 0 ? ', menos ${enDolares(rep)} de tu representante' : ''}.';
    if (puesto == 1 && o.nivel.index < NivelDeOrg.mundial.index) {
      final sube = orgsDe(o.deporte).where((y) => y.criterio == Acceso.seleccion && escalonesDeAbajo(y).contains(o)).firstOrNull;
      if (sube != null) texto += '\nCon esto te pueden seleccionar para ${sube.nombre}.';
    }
    if (puesto != 1) texto += _deberesDe(x);
    if (rompes != null) texto += '\n$rompes';
    _seAcaba();
    final int tocado = losDeportes.tocado;
    losDeportes
      ..tocado = 0
      ..primero = 0;
    if (tocado > 0 && r.nextInt(100) < (tocado == 2 ? 55 : 14)) {
      texto += '\nEn el último giro la rodilla dice basta. ${bajaPorEvento(tocado == 2 ? 30 + r.nextInt(25) : 8)}.';
    } else if (r.nextInt(100) < 5) {
      texto += '\nTe llevas un golpe en la rodilla. ${bajaPorEvento(3 + r.nextInt(4))}.';
    }
    advanceWeek();
    // De la conferencia a la final nacional hay tres semanas: te apuntan ellos.
    if (o.clave == 'un.conferencia' && puesto > 0 && injuredWeeks == 0) {
      final OrgDeporte n = orgDeDeporte('un.nacional')!;
      if (trabaPara(n) == null) queTeLlamen(n);
    }
    revisarLogrosDeDeporte();
    return CierreDeDeporte(cabeza, texto, bien: puesto > 0);
  }

  // ── LOS QUE CAMBIAN DE DEPORTE ────────────────────────────────────────────

  static const Map<Deporte, int> _vanALaJaula = {
    Deporte.libre: 5, Deporte.sambo: 3, Deporte.combatSambo: 6, Deporte.judo: 3, Deporte.kickboxing: 4, Deporte.greco: 2, Deporte.sinGi: 3, Deporte.muayThai: 2, Deporte.karate: 1, Deporte.boxeo: 1, Deporte.callejera: 3,
  };

  /// Los que te esperan con fecha, la primera o la segunda: ni se retiran ni
  /// cambian de deporte antes de pelear contigo.
  Set<int> get _conFechaContigo => {for (final p in [scheduledFight, segundaFecha]) if (p != null && p.atleta > 0) p.atleta};

  /// Cada año, alguno prueba en la jaula y alguno de la jaula prueba fuera.
  void _losQueCambian(Random r, int ano) {
    final int hoy = mesDeHoy;
    // A la jaula: joven, con algo ganado y sin sitio más arriba.
    final sacos = [for (final e in _vanALaJaula.entries) for (int i = 0; i < e.value; i++) e.key]..shuffle(r);
    for (final d in sacos.take(2)) {
      final l = [
        for (final a in mundoDeDeportes.gente[d] ?? const <Atleta>[])
          if (!a.enLaJaula && a.edad(ano) >= 20 && a.edad(ano) <= 29 && a.nivel >= 78 && !_conFechaContigo.contains(a.id) && !losDeportes.abiertas.any((s) => s.propuesta?.rivalId == a.id)) a,
      ];
      if (l.isEmpty) continue;
      final a = l[r.nextInt(l.length)];
      final Fighter? f = _aLaJaula(a, r, ano);
      if (f == null) continue;
      mundoDeDeportes
        ..sale(a, hoy)
        ..contar(SucesoDeDeporte(hoy, QuePaso.aLaJaula, d, a.org, a.cat, a.id, a.nombre, currentLeague?.acronym ?? ''));
      noticia('${a.nombre} deja ${disciplina(d).nombre.toLowerCase()} y debuta en la jaula: ${ligaDeEtiqueta(f.leagueTag) ?? ''}.');
    }
    // Al ring: un pegador de la jaula con años y con nombre.
    if (r.nextInt(100) < 70) {
      final l = [
        for (final f in mundo)
          if (f.age >= 31 && f.age <= 37 && f.striking >= 82 && f.striking > f.grappling + 4 && !companeros.contains(f.name) && f.id > 0 && f.id != idDe(currentFighter) && mundoDeDeportes.porId(f.id) == null) f,
      ];
      if (l.isNotEmpty) {
        final f = l[r.nextInt(l.length)];
        final Deporte d = r.nextInt(100) < 45 ? Deporte.boxeo : r.nextBool() ? Deporte.kickboxing : Deporte.sinGuantes;
        final o = orgsDe(d).where((o) => o.criterio == Acceso.taquilla).firstOrNull ?? orgsDe(d).lastWhere((o) => o.nivel == NivelDeOrg.internacional);
        final a = Atleta(id: f.id, nombre: f.name, pais: paisDe(f), deporte: d, cat: disciplina(d).categoriaPara(f.weightClass), nivel: disciplina(d).baseDe(f) * disciplina(d).traslado + 6,
            techo: 90, nacio: ano - f.age, org: o.clave, enLaJaula: true);
        mundoDeDeportes
          ..entra(a)
          ..contar(SucesoDeDeporte(hoy, QuePaso.alRing, d, o.clave, a.cat, a.id, a.nombre));
        noticia('${f.name} prueba en ${disciplina(d).nombre.toLowerCase()}: debuta con ${o.nombre}.');
      }
    }
  }

  /// La misma persona, ahora en la jaula: buena en lo suyo y verde en lo demás.
  Fighter? _aLaJaula(Atleta a, Random r, int ano) {
    final Disciplina x = disciplina(a.deporte);
    final double kg = x.kilos[a.cat] == 0 ? 120 : x.kilos[a.cat];
    final String peso = weightClasses.reduce((p, q) => (limiteKg(q) - kg).abs() < (limiteKg(p) - kg).abs() ? q : p);
    final ligas = [
      for (final l in availableLeagues)
        if (l.prestige >= 20 && l.prestige <= 50 && ligaActiva(l) && mundo.any((f) => f.weightClass == peso && f.leagueTag == etiquetaPrincipal(l.acronym))) l,
    ];
    if (ligas.isEmpty) return null;
    final League liga = ligas[r.nextInt(ligas.length)];
    final Fighter f = nuevaPromesa(liga, peso, 60, r, {...nombresOcupados});
    final bool dePie = x.ring != null || a.deporte == Deporte.karate;
    final int bueno = (a.nivel - 6).round();
    f
      ..name = a.nombre
      ..id = a.id
      ..age = a.edad(ano)
      ..pais = a.pais
      ..striking = dePie ? bueno : max(48, f.striking - 6)
      ..grappling = dePie ? max(42, f.grappling - 8) : bueno
      ..submissions = a.deporte == Deporte.sinGi || a.deporte == Deporte.sambo ? bueno : max(44, f.submissions - 4)
      ..takedownDefense = dePie ? f.takedownDefense : bueno - 2
      ..potentialCap = max(f.potentialCap, min(96, (a.nivel + 1).round()));
    entraEnElMundo(f);
    return f;
  }
}
