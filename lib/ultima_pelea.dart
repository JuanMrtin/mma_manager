// La última pelea. El jugador (diciembre de 2026): «anuncias que lo dejas y
// eliges rival, ciudad y quién va en tu esquina; vuelven los que pasaron por tu
// carrera; y si ganas, la tentación: una más».
//
//   · Se anuncia desde «Colgar los guantes», con promotora y sin nada firmado.
//   · En los tres meses que faltan pasan tres cosas, sacadas de lo que has
//     vivido: quien te conoció al empezar, los de casa, un viejo rival.
//   · Al terminar decides en la jaula: cumplir tu palabra, una más o hacer como
//     si no lo hubieras dicho. Cada vuelta atrás se paga: la gente se lo cree
//     menos, y a quien se lo prometiste, también.
//
// Si la noche se cae (te quedas sin promotora, te lesionas...), se busca otra
// fecha o se deja ahí: nunca se queda a medias. Sin interfaz
// (test/ultima_pelea_test.dart); la pantalla, en lib/ultima_pelea_screen.dart.
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'cercanos.dart';
import 'cicatrices.dart';
import 'consecuencias.dart';
import 'fighter.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'negociacion.dart';
import 'vivir_del_deporte.dart';
import 'reputaciones.dart';
import 'sede.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'world_sim.dart' show ligaDeEtiqueta;

/// Avances hasta la noche: tres meses para despedirse bien.
const int kAvancesHastaLaUltima = 44;

/// Cuántas veces te vuelven a llamar después de despedirte.
const int kDespedidas = 3;

enum EstadoDeLaUltima { firmada, decidir, dejalo }

enum PorQueEl { teGano, enemigo, elMejor, elJoven }

class RivalDeLaUltima {
  final Fighter el;
  final PorQueEl porque;
  const RivalDeLaUltima(this.el, this.porque);
}

class CiudadDeLaUltima {
  final Sede sede;
  final String porque;

  /// Lo que multiplica tu bolsa: un pabellón grande paga más que tu barrio.
  final double bolsa;
  const CiudadDeLaUltima(this.sede, this.porque, this.bolsa);
}

/// Quien va contigo esa noche, además de tu esquina de siempre.
class Acompanante {
  /// La clave de uno de los tuyos, o vacío si es del gimnasio.
  final String clave;
  final String nombre, porque;
  const Acompanante(this.clave, this.nombre, this.porque);
}

class UltimaPelea {
  EstadoDeLaUltima estado;

  /// Quién va contigo.
  String nombre, clave;

  /// Las escenas que ya han pasado y a quién le prometiste que era la última.
  final Set<String> vistas;
  String prometido;

  /// Las veces que has dicho «una más», y cómo quedó la de hoy.
  int vueltas;
  bool gano;
  String metodo, lugar;

  UltimaPelea({
    this.estado = EstadoDeLaUltima.firmada,
    this.nombre = '',
    this.clave = '',
    Set<String>? vistas,
    this.prometido = '',
    this.vueltas = 0,
    this.gano = false,
    this.metodo = '',
    this.lugar = '',
  }) : vistas = vistas ?? {};

  List<Object> toRow() =>
      [estado.name, nombre, clave, vistas.toList(), prometido, vueltas, gano ? 1 : 0, metodo, lugar];

  static UltimaPelea? fromRow(Object? r) {
    if (r is! List || r.length < 9) return null;
    return UltimaPelea(
      estado: EstadoDeLaUltima.values.where((e) => e.name == r[0]).firstOrNull ?? EstadoDeLaUltima.dejalo,
      nombre: '${r[1]}',
      clave: '${r[2]}',
      vistas: {if (r[3] is List) for (final x in r[3] as List) '$x'},
      prometido: '${r[4]}',
      vueltas: (r[5] as num).toInt(),
      gano: r[6] == 1,
      metodo: '${r[7]}',
      lugar: '${r[8]}',
    );
  }
}

extension LaUltimaPelea on Manager {
  UltimaPelea? get _u => ultimaPelea;

  /// Está anunciada y por pelear.
  bool get hayUltimaPelea => _u?.estado == EstadoDeLaUltima.firmada;

  /// La noche firmada es la de tu despedida.
  bool get esLaUltimaNoche => hayUltimaPelea && (scheduledFight?.despedida ?? false);

  /// Has peleado la última y falta decidir qué haces.
  bool get decidesSiEraLaUltima => !isRetired && !entrenando && _u?.estado == EstadoDeLaUltima.decidir;

  /// Por qué no puedes anunciarla hoy; null si puedes.
  String? get porQueNoHayUltimaPelea {
    if (entrenando || isRetired || !isProfessional || viveDeOtroDeporte) return 'Hoy no se puede.';
    if (_u != null && _u!.estado != EstadoDeLaUltima.dejalo) return 'Ya la has anunciado.';
    if (currentLeague == null) return 'Sin promotora no hay quien te la organice.';
    if (scheduledFight != null || segundaFecha != null) return 'Pelea antes la que ya tienes firmada.';
    if (injuredWeeks > 0 || suspendido) return 'Cuando te den el alta.';
    if (currentFighter.history.length < 5) return 'Aún no has peleado lo bastante como para despedirte.';
    if (rivalesDeLaUltima.isEmpty) return 'No hay a quién ponerte delante.';
    return null;
  }

  // ── Elegir ────────────────────────────────────────────────────────────────

  /// Contra quién: gente de verdad de tu carrera, a un nivel al que puedas
  /// pelear.
  List<RivalDeLaUltima> get rivalesDeLaUltima {
    final f = currentFighter;
    final League? l = currentLeague;
    if (l == null) return const [];
    final Set<String> ya = {f.name, ...companeros};
    bool vale(Fighter? x) =>
        x != null && !ya.contains(x.name) && x.weightClass == f.weightClass && (x.mediaGeneral - f.mediaGeneral).abs() <= 16;
    final List<RivalDeLaUltima> sale = [];
    void pon(Fighter? x, PorQueEl p) {
      if (x == null || !vale(x)) return;
      ya.add(x.name);
      sale.add(RivalDeLaUltima(x, p));
    }

    final Set<String> ganados = {for (final r in f.history) if (r.result == 'W') r.opponentName};
    final Iterable<Fighter> teGanaron = [
      for (final r in f.history)
        if (r.result == 'L' && !ganados.contains(r.opponentName)) ?delMundo(r.opponentName),
    ].where(vale);
    pon(teGanaron.firstOrNull, PorQueEl.teGano);
    final List<String> calientes = [...rivals]..sort((a, b) => calorCon(b).compareTo(calorCon(a)));
    pon(calientes.map(delMundo).where(vale).firstOrNull, PorQueEl.enemigo);
    final List<Fighter> arriba = [
      for (final x in getLeagueRanking(l))
        if (x.name != f.name && x.weightClass == f.weightClass) ?delMundo(x.name),
    ];
    pon(arriba.where(vale).firstOrNull, PorQueEl.elMejor);
    pon((arriba.where((x) => vale(x) && x.age <= 25).toList()..sort((a, b) => a.age.compareTo(b.age))).firstOrNull,
        PorQueEl.elJoven);
    if (sale.length < 2) pon(arriba.where(vale).lastOrNull, PorQueEl.elMejor);
    return sale;
  }

  /// Dónde: tu casa, donde empezaste, donde ganaste algo o la noche grande.
  List<CiudadDeLaUltima> get ciudadesDeLaUltima {
    final List<CiudadDeLaUltima> l = [];
    void pon(Sede? s, String porque, double bolsa) {
      if (s != null && !l.any((c) => c.sede.ciudad == s.ciudad)) l.add(CiudadDeLaUltima(s, porque, bolsa));
    }

    Sede? conNombre(String? n) => n == null || n.isEmpty ? null : sedesDelMundo.where((s) => s.nombre == n).firstOrNull;
    final List<FightRecord> h = currentFighter.history;
    pon(sedesDelMundo.where((s) => s.pais == paisDelJugador).firstOrNull ??
        Sede(paisDelJugador, paisDelJugador, husoDe(paisDelJugador)), 'En casa, con los tuyos.', 1.35);
    pon(conNombre(h.reversed.map((r) => r.lugar).where((x) => x.isNotEmpty).firstOrNull), 'Donde empezó todo.', 1.3);
    pon(conNombre(h.where((r) => r.porTitulo && r.result == 'W').firstOrNull?.lugar), 'Donde ganaste el cinturón.', 1.45);
    final League? liga = currentLeague;
    if (liga != null) {
      final Sede grande = ligaDeGira(liga.acronym)
          ? sedesDelMundo.firstWhere((s) => s.ciudad == 'Las Vegas')
          : sedePara(liga.acronym, liga.region, Random(tuId));
      pon(grande, 'La noche que más paga.', 1.6);
    }
    return l.take(4).toList();
  }

  /// Quién va contigo. Los de casa que siguen cerca, quien te enseñó y quien te
  /// entrena hoy.
  List<Acompanante> get quienTeAcompana {
    asegurarLosTuyos();
    final List<Acompanante> l = [];
    void pon(Cercano? c, String porque) {
      if (c != null && l.length < 4 && !l.any((x) => x.nombre == c.nombre)) l.add(Acompanante(c.clave, c.nombre, porque));
    }

    Cercano? de(bool Function(Papel) p, [int edad = 0]) =>
        (casa.de(p).where((c) => c.cerca >= 35 && c.edad(year) >= edad).toList()..sort((a, b) => b.cerca.compareTo(a.cerca)))
            .firstOrNull;
    pon(de((p) => p == Papel.mentor), 'Quien te enseñó a dar el primer puñetazo.');
    pon(de((p) => p == Papel.hijo, 12), 'Ha crecido viéndote por la tele.');
    pon(de((p) => p.padres), 'Nunca ha querido verte pelear de cerca.');
    pon(de((p) => p.hermanos || p == Papel.amigo), 'Estaba antes de la primera pelea.');
    final String? hoy = entrenadorPrincipal?.nombre;
    if (hoy != null && l.length < 4) l.add(Acompanante('', hoy, 'Quien te ha traído hasta aquí.'));
    if (l.isEmpty) l.add(const Acompanante('', 'Tu esquina', 'Los de todas las noches.'));
    return l;
  }

  int bolsaDeLaUltima(CiudadDeLaUltima c) => redondearDinero(bolsaDeTuPelea * c.bolsa);

  // ── Anunciarla ────────────────────────────────────────────────────────────

  void _firmarLaUltima(Fighter el, Sede sede, double por, int avances) {
    // La promotora se guarda un sitio más: la noche no se puede quedar sin contrato.
    fightsLeftOnContract = max(fightsLeftOnContract, 2);
    contractSize = max(contractSize, fightsLeftOnContract);
    currentOffer = null;
    firmarPelea(el, avances: avances, por: por, sede: sede);
    scheduledFight
      ?..despedida = true
      ..fueraDeLiga = ligaDeEtiqueta(el.leagueTag) != currentLeague?.acronym;
  }

  void anunciarLaUltima(Fighter el, CiudadDeLaUltima donde, Acompanante con) {
    if (porQueNoHayUltimaPelea != null) return;
    ultimaPelea = UltimaPelea(nombre: con.nombre, clave: con.clave);
    _firmarLaUltima(el, donde.sede, donde.bolsa, kAvancesHastaLaUltima);
    gestoAnte(Mirada.historia, 8);
    gestoAnte(Mirada.aficion, 6);
    currentFighter.gainFollowers(max(400, currentFighter.socialMediaFollowers ~/ 12));
    currentFighter.morale = min(100, currentFighter.morale + 8);
    hito('Anuncias tu última pelea', detalle: '${el.name}, en ${donde.sede.ciudad}.');
    addSocialNews('${currentFighter.name} lo deja: su última pelea será contra ${el.name}, en ${donde.sede.ciudad}.');
  }

  // ── Lo que pasa hasta esa noche ───────────────────────────────────────────

  /// Quién de tu carrera estará en el pabellón: antiguos rivales, quien te
  /// entrenó y los tuyos. Los mismos cada vez que se mira.
  List<(String, String)> get vuelvenPorTi {
    if (_u == null) return const [];
    final List<(String, String)> l = [];
    final List<FightRecord> h = currentFighter.history;
    final String hoy = scheduledFight?.opponent.name ?? '';
    void rival(FightRecord? r, String que) {
      if (r != null && r.opponentName != hoy && !l.any((x) => x.$1 == r.opponentName)) l.add((r.opponentName, que));
    }

    rival(h.lastOrNull, 'Tu primera pelea fue contra él.');
    rival(h.where((r) => r.porTitulo && r.result == 'W').lastOrNull, 'Le quitaste el cinturón.');
    rival(h.where((r) => r.result == 'L').firstOrNull, 'Te ganó, y ha venido igual.');
    for (final s in tecnicos.fuera.where((s) => s.nombre != _u!.nombre).take(2)) {
      l.add((s.nombre, 'Trabajó contigo y se marchó.'));
    }
    for (final c in casa.estan.where((c) => c.papel.familia && c.nombre != _u!.nombre && c.cerca >= 30).take(2)) {
      l.add((c.nombre, 'En la primera fila.'));
    }
    return l.take(6).toList();
  }

  /// Lo que toca hoy, si toca algo: se mira en cada avance y no pisa nada.
  void diaDeLaDespedida() {
    final UltimaPelea? u = _u;
    if (u == null || isRetired || entrenando || pendingEvent != null) return;
    if (u.estado != EstadoDeLaUltima.firmada) return;
    if (!esLaUltimaNoche) {
      // Con otra cosa firmada, un parón o la baja, se espera.
      if (scheduledFight == null && injuredWeeks == 0 && !suspendido && currentLeagueOffer == null) {
        pendingEvent = _seCayoLaNoche(u);
      }
      return;
    }
    final int faltan = weeksUntilFight();
    final List<String> guion = _guionDeLaDespedida(u);
    for (final (i, en) in const [(0, 36), (1, 23), (2, 10)]) {
      if (faltan > en || i >= guion.length || u.vistas.length > i) continue;
      pendingEvent = _escenaDeLaDespedida(u, guion[i]);
      return;
    }
  }

  Cercano? get _quienTePregunta =>
      (casa.estan.where((c) => c.papel.familia && c.clave != _u?.clave && c.edad(year) >= 8).toList()
            ..sort((a, b) => b.cerca.compareTo(a.cerca)))
          .firstOrNull ??
      casa.estan.where((c) => c.papel.familia).firstOrNull;

  Fighter? get _viejoRival {
    final String hoy = scheduledFight?.opponent.name ?? '';
    return [
      for (final r in currentFighter.history)
        if (r.opponentName != hoy && r.result != 'NC') ?delMundo(r.opponentName),
    ].where((x) => x.weightClass == currentFighter.weightClass && !companeros.contains(x.name)).lastOrNull;
  }

  /// Las tres de esta despedida. Lo ya visto se queda en su sitio.
  List<String> _guionDeLaDespedida(UltimaPelea u) {
    final List<String> otras = [
      'guantes',
      if (_viejoRival != null) 'antiguo',
      'medico',
      'entradas',
    ]..removeWhere(u.vistas.contains);
    final int giro = (tuId + u.vueltas * 7) % otras.length;
    return [
      ...u.vistas,
      if (_quienTePregunta != null && !u.vistas.contains('pregunta')) 'pregunta',
      ...otras.skip(giro),
      ...otras.take(giro),
    ];
  }

  RandomEvent _escenaDeLaDespedida(UltimaPelea u, String cual) {
    final f = currentFighter;
    String Function(Manager) hace(String Function() que) => (_) {
          u.vistas.add(cual);
          return que();
        };
    void animo(int n) => f.morale = (f.morale + n).clamp(0, 100);
    switch (cual) {
      case 'pregunta':
        final Cercano c = _quienTePregunta!;
        return RandomEvent(
          '¿De verdad es la última?',
          '${c.nombre} te lo pregunta mientras friega los platos, sin mirarte.',
          'Prometérselo',
          'Decir que no lo sabes',
          hace(() {
            u.prometido = c.clave;
            c.acercar(9);
            animo(5);
            return '${c.nombre} deja el plato y te abraza. Ahora es una promesa.';
          }),
          hace(() {
            c.acercar(-6);
            asi(Rasgo.humildad, 3);
            return '«Ya». Sigue fregando.';
          }),
        );
      case 'antiguo':
        final Fighter x = _viejoRival!;
        return RandomEvent(
          'Alguien que se acuerda de ti',
          '${x.name} se planta en tu gimnasio con la bolsa al hombro. «Me han dicho que lo dejas. Una semana de sparring, por los viejos tiempos».',
          'Entrenar juntos esa semana',
          'Tomar un café y ya',
          hace(() {
            scheduledFight?.avancesConPlan += 3;
            fatigue = min(100, fatigue + 14);
            enfriarRivalidad(x.name);
            recordar(TipoDeHecho.ayuda, quien: [x, tuId], importancia: 3, datos: {'que': 'sparring'});
            return 'Os dais más de lo que habíais hablado. El plan sale mejor, y acabas la semana con el cuerpo pesado.';
          }),
          hace(() {
            enfriarRivalidad(x.name);
            recordar(TipoDeHecho.respeto, quien: [tuId, x], importancia: 3);
            animo(4);
            return 'Dos horas hablando de golpes que ninguno de los dos recuerda igual.';
          }),
        );
      case 'medico':
        final Senales s = senalesDe(f);
        return RandomEvent(
          'El último reconocimiento',
          '${s.ceja >= 2 ? 'El médico te pasa el dedo por la ceja y no dice nada.' : 'El médico mira la pantalla más tiempo del normal.'} «Puedes pelear. Yo entrenaría la mitad».',
          'Hacerle caso',
          'Entrenar como siempre',
          hace(() {
            fatigue = max(0, fatigue - 22);
            scheduledFight?.avancesConPlan = max(0, (scheduledFight?.avancesConPlan ?? 0) - 2);
            return 'Llegas más descansado, y con el plan menos trabajado.';
          }),
          hace(() {
            fatigue = min(100, fatigue + 12);
            scheduledFight?.avancesConPlan += 2;
            asi(Rasgo.perseverancia, 4);
            return 'Tus piernas se quejan cada mañana. El plan, en cambio, sale solo.';
          }),
        );
      case 'entradas':
        return RandomEvent(
          'Llenar el pabellón',
          'La promotora quiere que recorras cinco ciudades en una semana para vender tu despedida.',
          'Ir',
          'Quedarte entrenando',
          hace(() {
            final int extra = redondearDinero((scheduledFight?.basePurse ?? 0) * 0.15);
            scheduledFight?.basePurse += extra;
            fatigue = min(100, fatigue + 18);
            f.gainFollowers(max(300, f.socialMediaFollowers ~/ 20));
            return 'Tu bolsa sube \$$extra. Vuelves con sueño y con la voz rota.';
          }),
          hace(() {
            promoterSatisfaction = max(0, promoterSatisfaction - 6);
            scheduledFight?.avancesConPlan += 2;
            return 'La promotora tuerce el gesto. Tú ganas una semana de trabajo.';
          }),
        );
      default:
        final String quien = casa.estan.where((c) => c.papel == Papel.mentor).firstOrNull?.nombre ?? 'El dueño de tu primer gimnasio';
        return RandomEvent(
          'Tus primeros guantes',
          '$quien los ha guardado todos estos años en una caja de zapatos. Aún llevan tu nombre a rotulador.',
          'Salir con ellos al cuello esa noche',
          'Dárselos a un chaval del gimnasio',
          hace(() {
            animo(9);
            gestoAnte(Mirada.historia, 4);
            return 'Los cuelgas en el retrovisor del coche hasta el día de la pelea.';
          }),
          hace(() {
            gestoAnte(Mirada.gimnasio, 9);
            gestoAnte(Mirada.aficion, 3);
            asi(Rasgo.generosidad, 6);
            return 'Le quedan grandes. No se los quita en toda la tarde.';
          }),
        );
    }
  }

  RandomEvent _seCayoLaNoche(UltimaPelea u) {
    final RivalDeLaUltima? otro = currentLeague == null ? null : rivalesDeLaUltima.firstOrNull;
    if (otro == null) {
      return RandomEvent(
        'Tu última noche se ha caído',
        'No hay pabellón, no hay cartel y nadie sabe decirte cuándo.',
        'Dejarlo aquí',
        'Seguir hasta tener otra',
        (_) => _adiosSinNoche(),
        (_) {
          ultimaPelea = null;
          return 'Guardas las guantillas en la bolsa. Todavía no.';
        },
      );
    }
    return RandomEvent(
      'Tu última noche se ha caído',
      'La promotora te ofrece otra fecha, dentro de dos meses, contra ${otro.el.name}.',
      'Aceptar la fecha nueva',
      'Dejarlo aquí',
      (_) {
        _firmarLaUltima(otro.el, ciudadesDeLaUltima.first.sede, 1.2, 30);
        return 'Hay fecha: ${otro.el.name}, en ${scheduledFight?.sede?.ciudad ?? ''}.';
      },
      (_) => _adiosSinNoche(),
    );
  }

  String _adiosSinNoche() {
    ultimaPelea?.estado = EstadoDeLaUltima.dejalo;
    retire('Anunció su última pelea y la noche nunca llegó.', voluntaria: true);
    return 'Nadie aplaude en un gimnasio vacío. Apagas tú la luz.';
  }

  // ── La jaula, después ─────────────────────────────────────────────────────

  /// La pelea ha terminado: lo que queda es decidir.
  void trasLaUltimaPelea(ScheduledFight sf, {required bool gano, required String metodo}) {
    final UltimaPelea? u = _u;
    if (u == null || !sf.despedida) return;
    u
      ..estado = EstadoDeLaUltima.decidir
      ..gano = gano
      ..metodo = metodo
      ..lugar = sf.sede?.ciudad ?? '';
    casa.porClave(u.clave)?.acercar(12);
  }

  /// Lo que te ofrecen por volver. 0 si ya no te llaman.
  int get ofertaPorUnaMas {
    final UltimaPelea? u = _u;
    if (u == null || currentLeague == null || u.vueltas >= kDespedidas - 1) return 0;
    return redondearDinero(bolsaDeTuPelea * (u.gano ? 2.0 : 1.2));
  }

  /// A quién se lo prometiste, si sigue ahí.
  Cercano? get aQuienSeLoPrometiste {
    final Cercano? c = casa.porClave(_u?.prometido);
    return c != null && c.esta ? c : null;
  }

  /// Cumplir tu palabra.
  void cumplirYRetirarte() {
    final UltimaPelea? u = _u;
    if (u == null || isRetired) return;
    u.estado = EstadoDeLaUltima.dejalo;
    gestoAnte(Mirada.historia, u.vueltas == 0 ? 14 : 5);
    gestoAnte(Mirada.aficion, u.vueltas == 0 ? 10 : 3);
    aQuienSeLoPrometiste?.acercar(15);
    final String donde = u.lugar.isEmpty ? '' : ' en ${u.lugar}';
    retire(
        u.gano
            ? 'Ganó su última pelea$donde y dejó las guantillas en el centro de la jaula.'
            : 'Perdió su última pelea$donde, y el pabellón se quedó de pie hasta que salió.',
        voluntaria: true);
  }

  void _romperTuPalabra(UltimaPelea u, int cuanto) {
    gestoAnte(Mirada.historia, -cuanto);
    gestoAnte(Mirada.aficion, -cuanto);
    asi(Rasgo.ego, 6);
    if (aQuienSeLoPrometiste case final Cercano c) {
      c.acercar(-24);
      if (c.papel == Papel.pareja) vida.confianza = max(0, vida.confianza - 18);
      recordar(TipoDeHecho.desplante, quien: [tuId], importancia: 4, datos: {'que': 'promesa'});
    }
    u.prometido = '';
  }

  /// La tentación. Devuelve contra quién.
  String unaMas() {
    final UltimaPelea? u = _u;
    final int bolsa = ofertaPorUnaMas;
    final List<RivalDeLaUltima> l = rivalesDeLaUltima;
    if (u == null || bolsa == 0 || l.isEmpty) return '';
    final String ultimo = currentFighter.history.firstOrNull?.opponentName ?? '';
    final Fighter el = (l.where((x) => x.el.name != ultimo).firstOrNull ?? l.first).el;
    _romperTuPalabra(u, 6 + 4 * u.vueltas);
    u
      ..estado = EstadoDeLaUltima.firmada
      ..vueltas += 1
      ..vistas.clear();
    // El cuerpo ya se había despedido.
    pelearPeor(1 + u.vueltas, 12, 'Una más');
    _firmarLaUltima(el, ciudadesDeLaUltima.last.sede, 1, kAvancesHastaLaUltima);
    scheduledFight?.basePurse = bolsa;
    addSocialNews('${currentFighter.name} dijo que era la última. Habrá otra: contra ${el.name}.');
    return el.name;
  }

  /// Hacer como si no lo hubieras dicho.
  void seguirComoSiNada() {
    final UltimaPelea? u = _u;
    if (u == null) return;
    _romperTuPalabra(u, 11);
    ultimaPelea = null;
    addSocialNews('${currentFighter.name} no se retira. «Me lo he pensado mejor».');
  }

  /// Lo que pesa la despedida en cómo te recuerdan.
  int get loQueDejaTuDespedida => _u == null || _u!.metodo.isEmpty ? 0 : 7 - 6 * _u!.vueltas;
}
