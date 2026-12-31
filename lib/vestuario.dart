// La hora antes, en el vestuario. El jugador (diciembre de 2026): «que no se
// haga pesado, pero que tengas una charla y te sugiera qué hacer según cómo ha
// estudiado tu equipo al rival: mientras mejor sea el equipo, mejor lo
// estudiarán».
//
//   · La charla: de quien te entrena, a su manera (`FormaDeHablar`) y sobre lo
//     que hay esa noche: la revancha, el título, la última.
//   · El estudio: cuánto y con cuánto acierto lo han mirado sale del equipo que
//     tienes y del campamento que has hecho. Uno flojo ve menos y a veces se
//     equivoca; no lo sabe, pero tú ves que lo han estudiado poco.
//   · Lo que pasa: no todas las noches, y nunca más de una cosa. Queda apuntado
//     en la pelea firmada, así que cerrar el juego no la cambia.
//
// Sin interfaz (test/vestuario_test.dart); la pantalla, en
// lib/vestuario_screen.dart.
import 'dart:math';

import 'arbitros.dart';
import 'cercanos.dart';
import 'cuerpo_de_la_partida.dart';
import 'deportes_de_la_partida.dart';
import 'esquina.dart';
import 'fight_engine.dart' show Tactic;
import 'fighter.dart';
import 'informe.dart';
import 'manager.dart';
import 'memoria.dart';
import 'plan_de_pelea.dart';
import 'reputaciones.dart';
import 'tecnico.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'ultima_pelea.dart';

enum MomentoDeVestuario { nada, adelanto, espera, llamada, camilla, vendas, pasillo, musica, hombro, hablas }

/// Cómo sales: la táctica y lo primero que te dice la esquina.
typedef SalidaDelVestuario = ({Tactic tactica, ConsejoDeEsquina consejo});

enum NivelDeEstudio { poco, bien, fondo }

String nombreDelEstudio(NivelDeEstudio n) => switch (n) {
      NivelDeEstudio.poco => 'Lo han mirado por encima',
      NivelDeEstudio.bien => 'Lo han estudiado bien',
      NivelDeEstudio.fondo => 'Lo han estudiado a fondo',
    };

class EstudioDelRival {
  final NivelDeEstudio nivel;
  final List<DatoDelInforme> notas;
  final PlanDePelea ve;
  final SalidaDelVestuario sugiere;

  /// Lo que han visto es de verdad por donde se le gana.
  final bool acierta;
  const EstudioDelRival(this.nivel, this.notas, this.ve, this.sugiere, this.acierta);
}

class EscenaDeVestuario {
  final MomentoDeVestuario cual;
  final String titulo, texto;
  final List<String> opciones;
  const EscenaDeVestuario(this.cual, this.titulo, this.texto, this.opciones);
}

String _flojea(PlanDePelea p) => switch (p) {
      PlanDePelea.derribo => 'Le cuesta defender el derribo.',
      PlanDePelea.ritmo => 'Se queda sin aire antes que la mayoría.',
      PlanDePelea.barbilla => 'No aguanta bien los golpes limpios.',
      PlanDePelea.sumision => 'Debajo no sabe salir.',
      PlanDePelea.engano => 'Se come todas las fintas.',
    };

String porQueSaleAsi(PlanDePelea p) => switch (p) {
      PlanDePelea.derribo => 'Al suelo pronto, antes de que se asiente.',
      PlanDePelea.ritmo => 'Que te persiga. En el tercero será otro.',
      PlanDePelea.barbilla => 'La primera limpia que entre, detrás va todo.',
      PlanDePelea.sumision => 'Llévale abajo y no tengas prisa.',
      PlanDePelea.engano => 'Finta, espera y pega cuando se mueva.',
    };

Tactic _tacticaDe(PlanDePelea p) => switch (p) {
      PlanDePelea.derribo || PlanDePelea.sumision => Tactic.takedownHeavy,
      PlanDePelea.ritmo => Tactic.keepDistance,
      PlanDePelea.barbilla => Tactic.seekKnockout,
      PlanDePelea.engano => Tactic.balanced,
    };

ConsejoDeEsquina _consejoDe(PlanDePelea p) => switch (p) {
      PlanDePelea.barbilla => ConsejoDeEsquina.presion,
      PlanDePelea.ritmo => ConsejoDeEsquina.cuidado,
      _ => ConsejoDeEsquina.ajuste,
    };

/// De qué toca hablar esta noche.
enum TemaDeCharla { ultima, revancha, defensa, titulo, malaRacha, enemigo, estreno, racha, veterano, normal }

/// La charla, en el orden de `FormaDeHablar`: seca, cálida, irónica, directa.
const Map<TemaDeCharla, List<String>> _charla = {
  TemaDeCharla.ultima: [
    'Una más. Luego, lo que quieras.',
    'Hoy no te digo nada de la guardia. Solo que ha sido un honor.',
    'Mañana dormirás hasta las doce. Hoy todavía no.',
    'Es la última. No la pelees como si lo fuera.',
  ],
  TemaDeCharla.revancha: [
    'Ya sabes dónde te pilló.',
    'Aquella noche te vi llorar en la ducha. Hoy sales distinto.',
    'La otra vez le dejamos ganar para darle emoción.',
    'Te ganó por entrar recto. No entres recto.',
  ],
  TemaDeCharla.defensa: [
    'El cinturón está en la mesa. Que siga ahí.',
    'Has llegado con él y te vas con él. Yo te lo llevo a la jaula.',
    'Pesa poco para lo que cuesta. Tráetelo de vuelta.',
    'Viene a quitarte lo tuyo. No esperes a ver qué hace.',
  ],
  TemaDeCharla.titulo: [
    'Cinco asaltos. Los has hecho mil veces.',
    'Cuando llegaste no sabías ni vendarte. Mira dónde estamos.',
    'Si ganas, pago yo la cena. Si pierdes, también, pero callado.',
    'No salgas a ganar un cinturón. Sal a ganar el primer asalto.',
  ],
  TemaDeCharla.malaRacha: [
    'Lo de antes no cuenta. Manos arriba.',
    'Nadie en este cuarto ha dejado de creer en ti.',
    'La suerte nos debe una. O tres.',
    'Has perdido por dudar. Hoy, si lo ves, lo tiras.',
  ],
  TemaDeCharla.enemigo: [
    'Ha hablado mucho. Tú no.',
    'Sé lo que te ha dicho. Déjalo aquí, en la bolsa, y sal limpio.',
    'Podéis arreglarlo hablando. Es broma.',
    'Quiere que te enfades. Si te enfadas, gana.',
  ],
  TemaDeCharla.estreno: [
    'Respira. Es un gimnasio con más luz.',
    'Todos hemos tenido esa cara. Se quita con el primer golpe.',
    'Si te mareas, avisa. Yo ya voy mareado.',
    'Los primeros treinta segundos no pasan nunca. Aguántalos.',
  ],
  TemaDeCharla.racha: [
    'Vas bien. Nadie gana por lo de ayer.',
    'Disfrútalo, que esto que te está pasando no le pasa a casi nadie.',
    'Ya no me quedan camisas de la suerte limpias.',
    'Llevas una racha. Él ha venido a cortarla: que lo note difícil.',
  ],
  TemaDeCharla.veterano: [
    'Tú ya sabes. Yo solo sujeto el cubo.',
    'Tus piernas no son las de antes. Tu cabeza es mucho mejor.',
    'A nuestra edad, cuanto antes acabes, mejor.',
    'No corras a su ritmo. Que baile él.',
  ],
  TemaDeCharla.normal: [
    'Manos arriba. Lo demás está hecho.',
    'Has trabajado. Ahora te toca a ti disfrutarlo.',
    'Tranquilo: si sale mal, le echamos la culpa al cubo.',
    'Primer minuto, mírale los pies. Ahí te lo cuenta todo.',
  ],
};

const Map<(MomentoDeVestuario, int), (double, double)> _efectos = {
  (MomentoDeVestuario.adelanto, 0): (0.018, 0.8),
  (MomentoDeVestuario.adelanto, 1): (0, 1.15),
  (MomentoDeVestuario.espera, 0): (0.012, 1),
  (MomentoDeVestuario.espera, 1): (0, 1.35),
  (MomentoDeVestuario.llamada, 1): (0, 1.15),
  (MomentoDeVestuario.camilla, 0): (0.012, 0.95),
  (MomentoDeVestuario.camilla, 1): (0, 1.25),
  (MomentoDeVestuario.vendas, 0): (0.01, 1.1),
  (MomentoDeVestuario.vendas, 1): (0, 0.9),
  (MomentoDeVestuario.pasillo, 0): (-0.008, 1.3),
  (MomentoDeVestuario.pasillo, 1): (0, 0.85),
  (MomentoDeVestuario.musica, 0): (0, 1.2),
  (MomentoDeVestuario.musica, 1): (0, 0.85),
  (MomentoDeVestuario.hombro, 0): (0.015, 0.95),
  (MomentoDeVestuario.hablas, 0): (0, 0.75),
  (MomentoDeVestuario.hablas, 1): (-0.012, 1.25),
  (MomentoDeVestuario.hablas, 2): (-0.006, 1),
};

extension ElVestuario on Manager {
  /// Hay vestuario: una noche de verdad, en la jaula o en un ring.
  bool get hayVestuario {
    final ScheduledFight? s = scheduledFight;
    return s != null && isProfessional && !s.isKotsFight && !s.reality && !esNocheDeTapiz && s.opponent.name.isNotEmpty;
  }

  /// Lo mismo cada vez que entras esa noche.
  int get _semilla {
    final s = scheduledFight!;
    return s.targetYear * 5003 + s.targetMonth * 311 + s.targetWeek * 17 + tuId * 7 + s.opponent.name.length;
  }

  List<String> get _apuntado => (scheduledFight?.vestuario ?? '').split('|');
  MomentoDeVestuario get _momento =>
      MomentoDeVestuario.values.where((x) => x.name == _apuntado.first).firstOrNull ?? MomentoDeVestuario.nada;
  int? get _elegido => _apuntado.length > 1 ? int.tryParse(_apuntado[1]) : null;
  int get _siguio => _apuntado.length > 2 ? int.tryParse(_apuntado[2]) ?? 0 : 0;

  void _apunta(MomentoDeVestuario x, int? opcion, [int sigue = 0]) =>
      scheduledFight?.vestuario = '${x.name}|${opcion ?? ''}|$sigue';

  bool get _malaNoticia => _semilla % 5 < 2;
  bool get _seQueja => _semilla % 2 == 0;

  /// Lo que quita (o da, en negativo) a la forma de esta noche.
  double get castigoDelVestuario {
    if ((scheduledFight?.vestuario ?? '').isEmpty) return 0;
    double c = _efectos[(_momento, _elegido)]?.$1 ?? 0;
    if (_momento == MomentoDeVestuario.llamada && _elegido == 0 && _malaNoticia) c += 0.02;
    if (_momento == MomentoDeVestuario.hombro && _elegido == 1 && _seQueja) c += 0.035;
    // Salir a lo que tu equipo ha visto, si lo ha visto bien.
    return c - _siguio / 1000;
  }

  double get nerviosDelVestuario {
    if ((scheduledFight?.vestuario ?? '').isEmpty) return 1;
    if (_momento == MomentoDeVestuario.llamada && _elegido == 0) return _malaNoticia ? 1.15 : 0.75;
    return _efectos[(_momento, _elegido)]?.$2 ?? 1;
  }

  // ── El estudio ────────────────────────────────────────────────────────────

  /// De 0 a 100: quién lo mira, dónde entrenas y lo que habéis trabajado.
  int get calidadDelEstudio {
    final ScheduledFight? s = scheduledFight;
    if (s == null) return 0;
    final double q = 8 +
        (entrenando ? 70 : entrenadorPrincipal?.ensena ?? 25) * 0.34 +
        (playerGym?.level ?? currentGym?.qualityMultiplier ?? 0) * 4 +
        min(3, max(0, cuerpoTecnico.length - 1)) * 4 +
        calidadDeEsquina(esquinaDeLaPelea.healBonus, esquinaDeLaPelea.staminaBonus) * 10 +
        s.campamento * 5 +
        min(8, s.avancesConPlan) +
        (s.videoDelRival ? 12 : 0) +
        estudioDelPersonal -
        (s.pocoAviso || s.rivalSinCampamento ? 14 : 0);
    return q.round().clamp(0, 100);
  }

  NivelDeEstudio get nivelDelEstudio => switch (calidadDelEstudio) {
        < 40 => NivelDeEstudio.poco,
        < 66 => NivelDeEstudio.bien,
        _ => NivelDeEstudio.fondo,
      };

  EstudioDelRival estudioDelRival() {
    final Fighter el = scheduledFight!.opponent, yo = currentFighter;
    final bool dePie = scheduledFight!.boxeo;
    final NivelDeEstudio nivel = nivelDelEstudio;
    final List<PlanDePelea> orden = [...dePie ? kPlanesDePie : kPlanesDeJaula]
      ..sort((a, b) => suNumero(a, el).compareTo(suNumero(b, el)));
    // De sus dos puntos flojos, el que tú mejor sabes atacar.
    double da(PlanDePelea p) => efectoDelPlan(p, yo, el, kAvancesParaElPlan, dePie: dePie);
    final PlanDePelea bueno = da(orden[1]) > da(orden[0]) ? orden[1] : orden[0];
    final int falla = switch (nivel) { NivelDeEstudio.poco => 45, NivelDeEstudio.bien => 14, NivelDeEstudio.fondo => 0 };
    final bool acierta = _semilla % 100 >= falla;
    final PlanDePelea ve = acierta ? bueno : orden[orden.length - 1 - (orden.length > 3 ? _semilla % 2 : 0)];
    final List<DatoDelInforme> notas = [
      DatoDelInforme(
          nivel == NivelDeEstudio.fondo ? '${_flojea(ve)} ${suNumero(ve, el)} de 100.' : _flojea(ve), -1),
      for (final String x in loQueSeLeVe(el)) DatoDelInforme(x, -1),
      if (!dePie) ...informeDe(el, yo).datos,
    ];
    final int cuantas = switch (nivel) { NivelDeEstudio.poco => 1, NivelDeEstudio.bien => 3, NivelDeEstudio.fondo => 5 };
    // Atacarle con algo que tú no tienes no es un plan: se sale a verlas venir.
    final bool puedes = tuNumero(ve, yo) >= suNumero(ve, el) - 14;
    return EstudioDelRival(
        nivel,
        notas.take(cuantas).toList(),
        ve,
        (tactica: puedes ? _tacticaDe(ve) : Tactic.balanced, consejo: puedes ? _consejoDe(ve) : ConsejoDeEsquina.ajuste),
        acierta);
  }

  /// Sales: si es a lo que te han dicho, lo bien que lo hayan visto se nota.
  void salirDelVestuario(EstudioDelRival e, SalidaDelVestuario s) {
    final bool caso = s.tactica == e.sugiere.tactica;
    _apunta(_momento, _elegido, !caso ? 0 : (e.acierta ? calidadDelEstudio ~/ 6 : -8));
  }

  // ── La charla ─────────────────────────────────────────────────────────────

  TemaDeCharla get temaDeLaCharla {
    final Fighter f = currentFighter;
    final Fighter el = scheduledFight!.opponent;
    final List<FightRecord> h = f.history;
    if (esLaUltimaNoche) return TemaDeCharla.ultima;
    if (h.where((r) => r.opponentName == el.name).firstOrNull?.result == 'L') return TemaDeCharla.revancha;
    if (esPeleaPorTitulo(el)) return f.rank == 0 ? TemaDeCharla.defensa : TemaDeCharla.titulo;
    if (h.length >= 2 && h[0].result == 'L' && h[1].result == 'L') return TemaDeCharla.malaRacha;
    if (calorCon(el.name) >= 35) return TemaDeCharla.enemigo;
    if (h.length <= 1) return TemaDeCharla.estreno;
    if (h.length >= 4 && h.take(4).every((r) => r.result == 'W')) return TemaDeCharla.racha;
    if (f.age >= 36) return TemaDeCharla.veterano;
    return TemaDeCharla.normal;
  }

  /// Quién habla y qué dice.
  (String, String) get charlaDelVestuario {
    final Tecnico? t = entrenadorPrincipal;
    final FormaDeHablar como = t?.habla ?? FormaDeHablar.values[_semilla % FormaDeHablar.values.length];
    final String quien = entrenando ? entrenador!.nombre : t?.nombre ?? esquinaDeLaPelea.name;
    return (quien, _charla[temaDeLaCharla]![como.index]);
  }

  /// Lo que se oye por la puerta.
  String get loQueSeOye => switch (localiaDeLaPelea) {
        > 0 => 'Te vendan las manos. Fuera corean tu nombre.',
        < 0 => 'Te vendan las manos. Fuera corean el suyo.',
        _ => 'Te vendan las manos. Fuera, la gente todavía busca su asiento.',
      };

  // ── Lo que pasa ───────────────────────────────────────────────────────────

  Cercano? get _quienLlama =>
      (casa.estan.where((c) => c.papel.familia && c.edad(year) >= 10).toList()..sort((a, b) => b.cerca.compareTo(a.cerca)))
          .firstOrNull;

  String? get _elDeLaCamilla => companeros.isEmpty ? null : companeros[_semilla % companeros.length];

  /// Entras: se decide si hoy pasa algo. La segunda vez, ya está decidido.
  void entrarEnElVestuario() {
    if (!hayVestuario || scheduledFight!.vestuario.isNotEmpty) return;
    final Random r = Random(_semilla);
    MomentoDeVestuario x = MomentoDeVestuario.nada;
    if (entrenando) {
      x = MomentoDeVestuario.hablas;
    } else if (r.nextInt(100) < 55) {
      final List<MomentoDeVestuario> l = [
        MomentoDeVestuario.adelanto,
        MomentoDeVestuario.espera,
        MomentoDeVestuario.vendas,
        MomentoDeVestuario.pasillo,
        MomentoDeVestuario.musica,
        MomentoDeVestuario.hombro,
        if (_quienLlama != null) ...[MomentoDeVestuario.llamada, MomentoDeVestuario.llamada],
        if (_elDeLaCamilla != null) ...[MomentoDeVestuario.camilla, MomentoDeVestuario.camilla],
      ];
      x = l[r.nextInt(l.length)];
    }
    _apunta(x, null);
  }

  EscenaDeVestuario? get escenaDelVestuario {
    final String el = scheduledFight?.opponent.name ?? '';
    final MomentoDeVestuario x = _momento;
    return switch (x) {
      MomentoDeVestuario.nada => null,
      MomentoDeVestuario.adelanto => EscenaDeVestuario(x, 'Sales ya',
          'La pelea de antes ha durado un minuto. Un tipo con auriculares te hace señas desde la puerta.',
          const ['Salir como estás', 'Pedir cinco minutos']),
      MomentoDeVestuario.espera => EscenaDeVestuario(x, 'Media hora más',
          'La anterior se alarga y luego viene un descanso de la tele. Ya habías sudado.',
          const ['Volver a calentar', 'Sentarte y esperar']),
      MomentoDeVestuario.llamada => EscenaDeVestuario(x, 'Tu teléfono',
          '${_quienLlama?.nombre ?? 'De casa'} no llama nunca antes de una pelea. Está sonando.',
          const ['Cogerlo', 'Dárselo a tu esquina']),
      MomentoDeVestuario.camilla => EscenaDeVestuario(x, 'La camilla',
          'Traen a ${_elDeLaCamilla ?? 'un compañero'} por el pasillo con los ojos abiertos y sin mirar a nadie.',
          const ['Ir con él un momento', 'Seguir calentando']),
      MomentoDeVestuario.vendas => EscenaDeVestuario(x, 'Las vendas no valen',
          'El inspector dice que sobra cinta y corta la primera sin preguntar.',
          const ['Que te las rehagan', 'Discutírselo']),
      MomentoDeVestuario.pasillo => EscenaDeVestuario(x, 'En el pasillo',
          '$el viene de frente con los suyos. No cabéis los dos.',
          const ['Sostenerle la mirada', 'Darle la mano']),
      MomentoDeVestuario.musica => EscenaDeVestuario(x, 'No es tu canción',
          'El de sonido se ha equivocado de lista y no encuentra la tuya.',
          const ['Salir con lo que pongan', 'No salir hasta que suene']),
      MomentoDeVestuario.hombro => EscenaDeVestuario(x, 'Un chasquido',
          'Ha sido el hombro, en el último golpe a las manoplas. Nadie más lo ha oído.',
          const ['Decírselo a tu esquina', 'Callártelo']),
      MomentoDeVestuario.hablas => EscenaDeVestuario(x, 'Te está mirando',
          '${currentFighter.name} espera a que digas algo.',
          const ['Calmarle', 'Encenderle', 'Repasar el plan']),
    };
  }

  /// Lo que has hecho, si ya lo has hecho.
  String? get loQueHicisteEnElVestuario => _elegido == null ? null : _cuenta(_momento, _elegido!);

  String _cuenta(MomentoDeVestuario x, int i) => switch ((x, i)) {
        (MomentoDeVestuario.adelanto, 0) => 'Sales sin sudar y sin tiempo de darle vueltas.',
        (MomentoDeVestuario.adelanto, _) => 'Te los dan. El de los auriculares no te los perdona.',
        (MomentoDeVestuario.espera, 0) => 'Otra vez a las manoplas. Algo de aire se queda aquí.',
        (MomentoDeVestuario.espera, _) => 'Miras la pared media hora. La cabeza no se está quieta.',
        (MomentoDeVestuario.llamada, 0) =>
          _malaNoticia ? 'No quería preocuparte, dice. Ya es tarde para eso.' : 'Solo quería oírte. Cuelgas sonriendo.',
        (MomentoDeVestuario.llamada, _) => 'Tu esquina habla bajo y cuelga. «Luego te cuento».',
        (MomentoDeVestuario.camilla, 0) => 'Le aprietas la mano hasta la ambulancia. Vuelves con el cuerpo frío.',
        (MomentoDeVestuario.camilla, _) => 'Sigues a las manoplas. La imagen se queda.',
        (MomentoDeVestuario.vendas, 0) => 'Diez minutos con las manos quietas. Quedan peor que antes.',
        (MomentoDeVestuario.vendas, _) => 'Se quedan como estaban. El inspector va a buscar al árbitro.',
        (MomentoDeVestuario.pasillo, 0) => 'Nadie se aparta. Os separan entre cuatro.',
        (MomentoDeVestuario.pasillo, _) => 'Tarda, pero te la da. Los dos la tenéis helada.',
        (MomentoDeVestuario.musica, 0) => 'Sales con la canción de otro.',
        (MomentoDeVestuario.musica, _) => 'Tres minutos de silencio en directo. Al final suena.',
        (MomentoDeVestuario.hombro, 0) => 'Te lo vendan y cambian dos cosas del plan.',
        (MomentoDeVestuario.hombro, _) => _seQueja ? 'Al levantarlo, vuelve a sonar.' : 'Lo mueves otra vez. Nada.',
        (_, 0) => 'Le bajan los hombros. Respira.',
        (_, 1) => 'Golpea la taquilla y pide salir ya.',
        _ => 'Lo repite entero, sin fallar una.',
      };

  /// Decides, una vez.
  String hacerEnElVestuario(int i) {
    final MomentoDeVestuario x = _momento;
    if (_elegido != null || x == MomentoDeVestuario.nada) return loQueHicisteEnElVestuario ?? '';
    _apunta(x, i);
    switch ((x, i)) {
      case (MomentoDeVestuario.adelanto, 1):
        promoterSatisfaction = max(0, promoterSatisfaction - 4);
      case (MomentoDeVestuario.musica, 1):
        promoterSatisfaction = max(0, promoterSatisfaction - 5);
      case (MomentoDeVestuario.llamada, 0):
        _quienLlama?.acercar(4);
      case (MomentoDeVestuario.llamada, 1):
        _quienLlama?.acercar(-3);
      case (MomentoDeVestuario.camilla, 0):
        gestoAnte(Mirada.gimnasio, 5);
      case (MomentoDeVestuario.camilla, 1):
        gestoAnte(Mirada.gimnasio, -4);
      case (MomentoDeVestuario.vendas, 1):
        seQuejaElInspector();
      case (MomentoDeVestuario.pasillo, 1):
        gestoAnte(Mirada.aficion, 2);
        enfriarRivalidad(scheduledFight!.opponent.name);
      default:
    }
    return _cuenta(x, i);
  }
}
