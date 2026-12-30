// Los tuyos, tu tiempo y cómo te ven, en la partida. Quién es cada uno y las
// reglas, en lib/cercanos.dart, lib/tu_tiempo.dart y lib/reputaciones.dart; las
// decisiones, en lib/historias_de_casa.dart; la pantalla, en
// lib/mi_vida_screen.dart.
//
// Con la vida apagada (lib/realismo_config.dart) nada de esto corre y nada se
// borra; con la agenda apagada, no hay reparto. Sin interfaz
// (test/cercanos_test.dart).
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'cercanos.dart';
import 'economia.dart';
import 'consecuencias.dart';
import 'deportes_de_la_partida.dart';
import 'fighter.dart';
import 'hitos.dart';
import 'fuera_de_casa.dart';
import 'manager.dart';
import 'memoria.dart';
import 'random_events.dart' show Efecto;
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'separacion.dart';
import 'tu_tiempo.dart';
import 'ultima_pelea.dart';
import 'vida.dart';
import 'vivir_del_deporte.dart';

/// Decisiones al mes, como mucho, según lo que quieras que te cuenten.
int topeDeDecisiones(Avisos a) => switch (a) {
      Avisos.importante => 2,
      Avisos.normal => 5,
      Avisos.todo => 99,
    };

/// Lo que puedes hacer por tu pareja cuando quieras: cada cosa, con su coste en
/// tardes y en dinero y cada cuántos meses cabe otra vez.
enum GestoDePareja {
  cena('Cenar fuera los dos', 'Sin prisa y sin hablar de pesos.', 1, 120, 1),
  hablar('Hablar de lo que pasa', 'Con la casa muy tensa puede acabar en discusión.', 1, 0, 1),
  finDeSemana('Un fin de semana sin móvil', 'Solo vosotros dos.', 2, 250, 3),
  verte('Que venga a verte entrenar', 'Que vea lo que haces cuando no estás.', 1, 0, 2),
  detalle('Un detalle', 'Algo que ella mencionó hace semanas.', 0, 300, 3);

  const GestoDePareja(this.titulo, this.texto, this.tardes, this.precio, this.cadaMeses);

  final String titulo, texto;
  final int tardes, precio, cadaMeses;
}

extension LosTuyosEnLaPartida on Manager {
  bool get conVida => opciones.realismo.activo(Sistema.vida);
  bool get conAgenda => opciones.realismo.activo(Sistema.agenda);

  int get mesDeHoy => year * 12 + min<int>(month, 12) - 1;

  int get tuEdad => entrenador?.edad ?? currentFighter.age;

  /// Peleas tú: lo que te pasa se nota en tu cuerpo y no en el de tu pupilo.
  bool get peleasTu => !entrenando && !isRetired;

  // ── Tu pareja ─────────────────────────────────────────────────────────────

  /// Los gestos que caben hoy en tu oficio.
  List<GestoDePareja> get gestosConTuPareja => [
        for (final g in GestoDePareja.values)
          if (g != GestoDePareja.verte || peleasTu || entrenando) g,
      ];

  /// Por qué no se puede hoy, o null si se puede.
  String? porQueNoElGesto(GestoDePareja g) {
    if (!vida.conPareja) return 'Para eso hace falta pareja.';
    if (fuera != null) return 'Estás en las montañas.';
    final int? ultima = vida.gestos[g.name];
    if (ultima != null && mesDeHoy - ultima < g.cadaMeses) return 'Hace poco del último.';
    if (tardesSueltas < g.tardes) return 'Este mes no te quedan tardes.';
    if (money < g.precio) return 'No te llega.';
    return null;
  }

  String gestoConTuPareja(GestoDePareja g) {
    final String? no = porQueNoElGesto(g);
    if (no != null) return no;
    final String ella = vida.pareja;
    vida.gestos[g.name] = mesDeHoy;
    if (g.tardes > 0) casa.reparto.gastar(g.tardes, mesDeHoy);
    if (g.precio > 0) apuntar('Tu gente', -g.precio);
    void tension(int n) => vida.tension = (vida.tension + n).clamp(0, 100);
    void confianza(int n) => vida.confianza = (vida.confianza + n).clamp(0, 100);
    switch (g) {
      case GestoDePareja.cena:
        tension(-7);
        confianza(1);
        return 'Cenáis hasta que recogen las sillas. $ella vuelve del brazo.';
      case GestoDePareja.hablar:
        final bool mal = vida.tension >= 70 && azarDeHistorias.nextInt(100) < 45;
        if (mal) {
          tension(5);
          confianza(1);
          return 'Acabáis levantando la voz. Al menos $ella ha dicho lo que llevaba dentro.';
        }
        tension(vida.tension >= 70 ? -12 : -5);
        confianza(3);
        return 'Habláis hasta tarde. $ella se duerme más tranquila.';
      case GestoDePareja.finDeSemana:
        tension(-14);
        confianza(2);
        fatigue = (fatigue - 6).clamp(0.0, 100.0);
        return 'Dos días con los móviles en un cajón. $ella se ríe como al principio.';
      case GestoDePareja.verte:
        confianza(3);
        tension(-3);
        return '$ella se sienta en un banco y no abre la boca. A la salida te dice que ahora entiende el cansancio.';
      case GestoDePareja.detalle:
        tension(-8);
        return '$ella se acordaba de haberlo dicho. No esperaba que tú también.';
    }
  }

  /// Lo dejas tú. Con lo que cueste: reparto, hijos y el ánimo.
  String dejarATuPareja() {
    if (!vida.conPareja) return '';
    final String ella = vida.pareja;
    final bool hartos = vida.tension >= 70 || vida.confianza < 35;
    final String reparto = separarse();
    vida.gestos.clear();
    if (peleasTu) currentFighter.morale = (currentFighter.morale - (hartos ? 2 : 7)).clamp(0, 100);
    asegurarLosTuyos();
    return ['Lo dejas con $ella.', if (reparto.isNotEmpty) reparto].join('\n');
  }

  // ── Quiénes son ───────────────────────────────────────────────────────────

  /// Uno de los tuyos por su número, o null si no lo es.
  Cercano? cercano(int id) => casa.porClave(personas.claveDelCatalogo(id));
  int idDeCercano(Cercano c) => personas.delCatalogo(c.clave);

  /// Los que hay hoy: los de siempre, tu pareja y tus hijos. Se mira cada mes;
  /// en una partida de antes, la primera vez aparecen los que faltan.
  void asegurarLosTuyos() {
    if (casa.todos.isEmpty) {
      casa.todos.addAll(crearLosTuyos(azarDeHistorias, pais: paisDelJugador, ano: year, edad: tuEdad));
    }
    // Tu pareja: la que diga la vida (lib/vida.dart), que es quien manda.
    for (final c in casa.todos) {
      if (c.papel == Papel.pareja && c.nombre != vida.pareja) c.ex = true;
    }
    if (vida.conPareja) {
      final String clave = 'pareja.${vida.pareja}';
      Cercano? c = casa.porClave(clave);
      if (c == null) {
        c = Cercano(
          clave: clave,
          nombre: vida.pareja,
          papel: Papel.pareja,
          nacio: year - max(20, tuEdad - 3 + azarDeHistorias.nextInt(6)),
          oficio: const [Oficio.hospital, Oficio.escuela, Oficio.oficina, Oficio.tienda, Oficio.cocina][azarDeHistorias.nextInt(5)],
          semilla: 1 + azarDeHistorias.nextInt(1 << 30),
        );
        casa.todos.add(c);
      }
      c
        ..ex = false
        ..cerca = 100 - vida.tension;
    }
    for (int i = 0; i < vida.nacimientos.length; i++) {
      if (casa.porClave('hijo.$i') != null) continue;
      final libres = [for (final n in kNombresDeHijo) if (casa.deNombre(n) == null) n];
      casa.todos.add(Cercano(
        clave: 'hijo.$i',
        nombre: libres[azarDeHistorias.nextInt(libres.length)],
        papel: Papel.hijo,
        nacio: vida.nacimientos[i],
        oficio: Oficio.estudia,
        semilla: 1 + azarDeHistorias.nextInt(1 << 30),
        cerca: 85,
        salud: 99,
      ));
    }
  }

  /// Un niño de acogida que se queda: es tu hijo desde hoy, con su nombre. Solo
  /// si no hay más: los hijos van en el orden en que nacieron.
  void adoptar(String nombre, int edad) {
    if (vida.hijos > 0 || vida.nacimientos.isNotEmpty) return;
    vida
      ..hijos = 1
      ..nacimientos = [year - edad];
    casa.todos.add(Cercano(
      clave: 'hijo.0',
      nombre: nombre,
      papel: Papel.hijo,
      nacio: year - edad,
      oficio: Oficio.estudia,
      semilla: 1 + azarDeHistorias.nextInt(1 << 30),
      cerca: 70,
      salud: 99,
    ));
    ponerHito(TipoHito.vida, 'Adoptas a $nombre');
  }

  /// Cómo es uno de los tuyos.
  Personalidad comoEsEl(Cercano c) => personalidad(idDeCercano(c));

  /// Lo que ya sabes de cómo es: se conoce a quien se ve.
  List<String> loQueSabesDe(Cercano c) {
    final int cuantos = c.cerca >= 70 ? 2 : (c.cerca >= 40 ? 1 : 0);
    if (cuantos == 0) return const [];
    final Personalidad p = comoEsEl(c);
    final l = [for (final r in kComoEsAlguien.keys) if ((p[r] - 50).abs() >= 10) r]
      ..sort((a, b) => (p[b] - 50).abs().compareTo((p[a] - 50).abs()));
    return [for (final r in l.take(cuantos)) p[r] > 50 ? kComoEsAlguien[r]!.$1 : kComoEsAlguien[r]!.$2];
  }

  // ── Cada mes ──────────────────────────────────────────────────────────────

  void mesDeLosTuyos() {
    if (!conVida) return;
    asegurarLosTuyos();
    final Random r = azarDeHistorias;
    // Medio año fuera: las tardes de aquí no cuentan (lib/fuera_de_casa.dart).
    final bool lejos = fuera != null;
    if (lejos) mesLejosDeLosTuyos();
    final Map<Tarde, int> plan = repartoDeHoy;
    for (final c in casa.estan.toList()) {
      if (c.papel == Papel.pareja) continue;
      c.salud = (c.salud + saludDelMes(c.edad(year), r)).clamp(5, 99);
      if (c.oficio != Oficio.jubilado && c.papel != Papel.mentor && c.edad(year) >= 66) c.oficio = Oficio.jubilado;
      if (c.papel == Papel.hijo && c.edad(year) >= 19 && c.oficio == Oficio.estudia) c.oficio = Oficio.oficina;
      if (lejos) continue;
      final Tarde t = c.papel.familia ? Tarde.familia : Tarde.amigos;
      final int falta = cercaniaQueToca(t, plan[t]!) - c.cerca;
      if (falta.abs() > 6) c.acercar(falta.sign * (falta.abs() > 25 ? 2 : 1));
    }
    if (month.isEven) {
      for (final g in casa.gestos.entries.toList()) {
        g.value.abs() <= 1 ? casa.gestos.remove(g.key) : casa.gestos[g.key] = g.value - g.value.sign;
      }
    }
    if (!lejos) _loQueDaElReparto(plan);
  }

  // ── Tu tiempo ─────────────────────────────────────────────────────────────

  Cogidas get tardesCogidas {
    final s = segundaVida;
    final int hijos = casa.estan.where((c) => c.papel == Papel.hijo && c.edad(year) < 14 && vida.custodia[int.tryParse(c.clave.replaceFirst('hijo.', ''))] != Custodia.conSuMadre).length;
    return Cogidas(
      campamento: peleasTu && scheduledFight != null ? 3 : 0,
      marcas: min(2, activeSponsors.length),
      hijos: min(2, hijos),
      negocios: min(4, (entrenando ? 2 : 0) + (s?.promotora != null ? 2 : 0) + (s?.agencia != null ? 2 : 0) + (s?.mesa != null ? 1 : 0) + bolsillo.aMedias.fold(0, (a, x) => a + loQuePide(x.que).tardes)),
      coche: bolsillo.coche?.tardes ?? 0,
      deportes: peleasTu ? cuantoDedicas : 0,
    );
  }

  Map<Tarde, int> get repartoDeHoy =>
      conAgenda ? casa.reparto.repartido(tardesCogidas.libres) : {...kRepartoDeSiempre};

  int get tardesSueltas => fuera != null ? 0 : conAgenda ? casa.reparto.sueltas(tardesCogidas.libres, mesDeHoy) : 4;

  /// Con el reparto de siempre no se mueve nada más que lo cerca que estáis.
  void _loQueDaElReparto(Map<Tarde, int> plan) {
    final Reparto x = casa.reparto;
    if (!conAgenda || x.deSiempre) return;
    int mas(Tarde t) => plan[t]! - kRepartoDeSiempre[t]!;
    if (vida.conPareja) vida.tension = (vida.tension - mas(Tarde.familia) * 3).clamp(0, 100);
    if (mas(Tarde.medios) >= 2) gestoAnte(Mirada.medios, 1);
    if (mas(Tarde.medios) >= 2) gestoAnte(Mirada.comercial, 1);
    if (mas(Tarde.medios) <= -2) gestoAnte(Mirada.medios, -1);
    if (!peleasTu) return;
    final Fighter f = currentFighter;
    if (mas(Tarde.medios) > 0) f.gainFollowers(500 * mas(Tarde.medios));
    fatigue = (fatigue - mas(Tarde.descanso) * 3).clamp(0.0, 100.0);
    final int animo = (mas(Tarde.amigos) > 0 ? 1 : 0) + (mas(Tarde.descanso) >= 2 ? 1 : 0) - (plan[Tarde.descanso] == 0 ? 1 : 0);
    f.morale = (f.morale + animo).clamp(0, 100);
    x.estudiadas += max(0, mas(Tarde.estudio));
    if (x.estudiadas >= 15) {
      x.estudiadas -= 15;
      alBuzon('Tu cuaderno', 'Meses viendo peleas con un cuaderno. Empiezas a ver los golpes antes.\n${Efecto(this).iq(1).texto}');
    }
  }

  /// Si hoy puedes ir a verle: una vez al mes y con tardes libres.
  bool puedesVerA(Cercano c) => c.esta && !vivesEnOtroPais && c.papel != Papel.pareja && c.visita != mesDeHoy && tardesSueltas >= kTardesPorVisita;

  /// Una tarde con uno de los tuyos.
  String verA(Cercano c) {
    if (!puedesVerA(c)) return '';
    c.visita = mesDeHoy;
    casa.reparto.gastar(kTardesPorVisita, mesDeHoy);
    final bool frio = c.cerca < 35;
    c.acercar(frio ? 6 : 9);
    final String n = c.nombre;
    if (peleasTu) currentFighter.morale = (currentFighter.morale + 2).clamp(0, 100);
    if (frio) return 'Os cuesta arrancar. A la hora, $n ya se ríe de algo.';
    if (c.salud < 45) return 'Paseáis despacio. $n se para cada poco y dice que es por mirar los escaparates.';
    final List<String> l = switch (c.papel) {
      Papel.madre || Papel.padre => [
          'Coméis demasiado. $n te pregunta por todo menos por las peleas.',
          'Arregláis un grifo que llevaba meses goteando. Bueno, lo arregla $n.',
          '$n guarda en un cajón todos los recortes en los que sales. No te lo dice: lo ves tú.',
        ],
      Papel.hijo => [
          'Una tarde entera en el parque. $n quiere que le enseñes a caer.',
          '$n te gana a las cartas tres veces seguidas. Hace trampas y lo sabes.',
        ],
      Papel.mentor => [
          'El mismo saco, la misma humedad en la pared. $n te corrige la guardia nada más verte.',
          '$n te sienta a mirar a los chavales. «Ese eras tú», dice.',
        ],
      _ => [
          'Acabáis contando la misma historia de siempre. Sigue teniendo gracia.',
          '$n te cuenta sus cosas. Nadie os pide una foto en toda la tarde.',
          'Vais a ver un partido de barrio. $n discute con el árbitro.',
        ],
    };
    return l[azarDeHistorias.nextInt(l.length)];
  }

  // ── Lo que dejan tus decisiones ───────────────────────────────────────────

  /// Lo que haces te va haciendo.
  void asi(Rasgo r, int n) {
    if (conVida && opciones.realismo.activo(Sistema.caracter)) casa.manera[r] = ((casa.manera[r] ?? 0) + n).clamp(-40, 40);
  }

  void gestoAnte(Mirada m, int n) =>
      casa.gestos[m] = ((casa.gestos[m] ?? 0) + n).clamp(-kTopeDeGestos, kTopeDeGestos);

  /// Lo que eso inclina lo que te ofrecen (lib/reputaciones.dart).
  double empujonDe(Mirada m) => conVida ? empujon(casa.gestos[m] ?? 0) : 1;

  /// Lo que persigues ahora, si lo has elegido.
  void perseguir(Meta m) {
    casa
      ..meta = m
      ..metaDesde = mesDeHoy;
    recordar(TipoDeHecho.cambio, quien: [tuId], importancia: 2, datos: {'que': m.name});
  }

  /// Si lo que perseguías ya es tuyo, desde que lo elegiste.
  bool get metaCumplida {
    final Meta? m = casa.meta;
    if (m == null) return false;
    final int desde = casa.metaDesde;
    final f = currentFighter;
    return switch (m) {
      Meta.serCampeon => f.rank == 0 && currentLeague != null,
      Meta.estabilidad => money >= 100000,
      Meta.ganarDinero => money >= 1000000,
      Meta.demostrar || Meta.recuperarLaConfianza => f.winStreak >= 3,
      Meta.legado => f.titleWins >= 3,
      Meta.ayudarAOtros => archivo.de(tuId).where((h) => h.tipo == TipoDeHecho.ayuda && h.quien.first == tuId && h.cuando >= desde).length >= 3,
      _ => false,
    };
  }

  // ── Cuántas decisiones caben ──────────────────────────────────────────────

  bool get cabeOtraDecision =>
      casa.mesDeDecisiones != mesDeHoy ||
      casa.decisiones < topeDeDecisiones(opciones.realismo.ajuste(Sistema.acontecimientos).avisos);

  void contarDecision() {
    if (casa.mesDeDecisiones != mesDeHoy) {
      casa
        ..mesDeDecisiones = mesDeHoy
        ..decisiones = 0;
    }
    casa.decisiones++;
  }

  // ── Cuando alguien falta ──────────────────────────────────────────────────

  void pagarPor(Cercano c, String concepto, int alMes, int meses) {
    c.cosas.add('pago ' + concepto); // ignore: prefer_interpolation_to_compose_strings
    pagarCadaMes(concepto, -alMes, meses);
  }

  /// Se acaba lo que pagabas por [c] cada mes.
  void dejarDePagarPor(Cercano c, String concepto) {
    c.cosas.remove('pago ' + concepto); // ignore: prefer_interpolation_to_compose_strings
    dejarDePagar(concepto);
  }

  void seVa(Cercano c) {
    c.murio = max(1, mesDeHoy);
    // Lo que se pagaba por cuidarle.
    for (final x in c.cosas.where((x) => x.startsWith('pago ')).toList()) {
      dejarDePagar(x.substring(5));
      c.cosas.remove(x);
    }
    c.cosas.remove('enCasa');
    recordar(TipoDeHecho.vida, quien: [idDeCercano(c), tuId], importancia: 4, datos: {'que': 'adios'});
    ponerHito(TipoHito.vida, 'Pierdes a ${c.nombre}');
  }

  /// Ganaste la pelea que le habías dedicado a quien ya no está.
  void loQueLeDedicaste() {
    final Cercano? c = cercano((casa.promesas.remove('dedicada') ?? const [0]).first);
    if (c == null) return;
    currentFighter.morale = (currentFighter.morale + 10).clamp(0, 100);
    ponerHito(TipoHito.vida, 'Una victoria para ${c.nombre}');
    addSocialNews('${currentFighter.name} señala al cielo tras ganar. En la cinta de la mano lleva un nombre: ${c.nombre}.');
  }

  // ── En qué punto estás y cómo te ven ──────────────────────────────────────

  EtapaDeVida get etapa => etapaDeVida(
        edad: tuEdad,
        pelea: peleasTu,
        profesional: compiteDeVerdad,
        peleas: escaparate.v + escaparate.d,
        prestigio: escaparate.prestigio,
        puesto: escaparate.puesto,
        declive: currentFighter.edadDelDeclive(),
      );

  /// Lo que se habla de ti y lo que das en la jaula, en la misma escala.
  Fama get famaDeHoy => famaFrenteANivel(
        ruido: (20 + 14 * log(1 + currentFighter.socialMediaFollowers / 1000)).round().clamp(0, 100),
        nivel: ((currentFighter.mediaGeneral - 50) * 2.1).round().clamp(0, 100),
      );

  /// Cada mirada, con lo que la explica.
  /// Cómo te recuerdan al retirarte: por lo que hiciste con la gente, no solo
  /// por lo que ganaste.
  String get loQueQuedaDeTi {
    return comoTeRecuerdan(
        campeon: viveDeOtroDeporte ? fichaDe(deportePrincipal!).titulos.any((t) => t.puesto1) : currentFighter.titleWins > 0, carino: carinoQueDejas);
  }

  /// De 0 a 100: lo que hiciste por otros y lo que les hiciste, en toda la
  /// carrera, y lo que dejabas en cada pelea.
  int get carinoQueDejas {
    int bien = 0, mal = 0;
    for (final h in archivo.de(tuId)) {
      if (h.quien.firstOrNull != tuId) continue;
      if (h.tipo == TipoDeHecho.ayuda) bien += 2;
      if (h.tipo == TipoDeHecho.respeto) bien++;
      if (h.tipo == TipoDeHecho.desplante || h.tipo == TipoDeHecho.provocacion) mal += 2;
    }
    final int aficion = comoTeVen.firstWhere((v) => v.mirada == Mirada.aficion).valor;
    final double gente = bien + mal == 0 ? 0 : (bien - mal) / (bien + mal) * min(30, (bien + mal) * 1.5);
    return (50 + gente + (aficion - 50) * 0.4 + loQueDejaTuDespedida).round().clamp(0, 100);
  }

  List<Vista> get comoTeVen {
    final f = currentFighter;
    final e = escaparate;
    final int prestigio = e.prestigio;
    final List<Vista> l = [];
    void una(Mirada m, double base, List<(num, String)> cosas) {
      final int g = casa.gestos[m] ?? 0;
      final todo = [...cosas.where((c) => c.$1 != 0), if (g.abs() >= 4) (g, g > 0 ? 'Lo que has hecho últimamente' : 'Lo último que has hecho')];
      final int v = (base + todo.fold<num>(0, (a, c) => a + c.$1)).round().clamp(0, 100);
      todo.sort((a, b) => b.$1.abs().compareTo(a.$1.abs()));
      l.add(Vista(m, v, [for (final c in todo.take(3)) c.$2]));
    }

    final List<Hecho> tuyos = archivo.de(tuId);
    int cuantos(TipoDeHecho t) => tuyos.where((h) => h.tipo == t && h.quien.first == tuId && h.cuando > mesDeHoy - 60).length;
    final int ayudas = min(4, cuantos(TipoDeHecho.ayuda)), feas = min(4, cuantos(TipoDeHecho.desplante) + cuantos(TipoDeHecho.provocacion));
    if (!entrenando) {
      una(Mirada.deportiva, 22, [
        (prestigio * 0.35, viveDeOtroDeporte ? 'Dónde compites' : 'La promotora en la que peleas'),
        (e.puesto <= 15 ? 30 - e.puesto * 1.4 : 0, 'Tu puesto en el ranking'),
        ((e.racha * 3).clamp(0, 12), 'Tu racha'),
        (min(10, e.titulos * 5), viveDeOtroDeporte ? 'Lo que has ganado' : 'Tus cinturones'),
      ]);
    }
    una(Mirada.profesional, 58, [
      (-min(24, fallosDePeso * 8), 'Las veces que no diste el peso'),
      (((f.discipline - 60) * 0.35).round(), f.discipline >= 60 ? 'Tu disciplina' : 'Lo que cuentan de tus entrenamientos'),
      (casa.manera[Rasgo.profesionalidad] ?? 0, 'Cómo haces las cosas'),
    ]);
    una(Mirada.comercial, 34, [
      (min(30, 6 * log(1 + f.socialMediaFollowers / 2000)).round(), 'Los que te siguen'),
      (min(12, activeSponsors.length * 4), 'Las marcas que ya van contigo'),
      (-feas * 3, 'Tus broncas'),
    ]);
    una(Mirada.aficion, 30, [
      ((tiron * 0.4).round(), 'Lo que dejas en cada pelea'),
      (((f.charisma - 50) * 0.3).round(), f.charisma >= 50 ? 'Tu carisma' : 'Hablas poco'),
    ]);
    final int seFueron = tuyos.where((h) => h.tipo == TipoDeHecho.desplante && h.datos['que'] == 'promesa' && h.quien.first == tuId).length;
    una(Mirada.entrenadores, 52, [
      (((f.discipline - 60) * 0.4).round(), f.discipline >= 60 ? 'Trabajas' : 'Dicen que cuesta hacerte entrenar'),
      (-min(20, seFueron * 10), 'Una promesa que no cumpliste'),
      (min(9, ayudas * 3), 'Lo que has hecho por otros'),
    ]);
    una(Mirada.representantes, 40, [
      ((prestigio * 0.3).round(), 'Lo que se puede ganar contigo'),
      (casa.manera[Rasgo.lealtad] ?? 0, 'Cómo tratas a los tuyos'),
    ]);
    una(Mirada.promotores, 18, [
      ((promoterSatisfaction * 0.6).round(), 'Lo que piensa tu promotora'),
      (-min(12, fallosDePeso * 4), 'Las veces que no diste el peso'),
    ]);
    una(Mirada.medios, 44, [
      (((f.charisma - 50) * 0.4).round(), f.charisma >= 50 ? 'Das titulares' : 'No das un titular'),
      (min(9, feas * 3), 'Tus broncas venden'),
    ]);
    una(Mirada.gimnasio, 50, [
      (min(16, ayudas * 4), 'Lo que has hecho por otros'),
      (-min(16, feas * 4), 'Tus broncas'),
      (casa.manera[Rasgo.humildad] ?? 0, 'Cómo te comportas cuando no miran'),
    ]);
    una(Mirada.historia, 4, [
      (min(70, f.legacyScore * 0.12).round(), 'Lo que llevas hecho'),
      (min(26, f.titleWins * 7), 'Tus cinturones'),
    ]);
    return l;
  }

}

/// Cómo se nota un rasgo en alguien de los tuyos.
const Map<Rasgo, (String, String)> kComoEsAlguien = {
  Rasgo.lealtad: ('No falla nunca', 'A veces va a lo suyo'),
  Rasgo.generosidad: ('Da lo que no tiene', 'Lleva la cuenta de todo'),
  Rasgo.materialismo: ('El dinero le tira', 'El dinero le da igual'),
  Rasgo.responsabilidad: ('Lo que empieza, lo acaba', 'Deja las cosas a medias'),
  Rasgo.ego: ('Le cuesta pedir perdón', 'No le gusta destacar'),
  Rasgo.impulsividad: ('Habla antes de pensar', 'Se piensa mucho las cosas'),
  Rasgo.tolerancia: ('Perdona pronto', 'No olvida una'),
  Rasgo.perseverancia: ('Es de no rendirse', 'Se cansa pronto de todo'),
};
