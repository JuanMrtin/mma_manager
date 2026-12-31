// Cambiar de vida: de un deporte a la jaula, de la jaula a un deporte, y de uno a
// otro. Quién te quiere y por qué, lo que se puede pedir antes de firmar y lo que
// hay que dejar atrás para irte (test/universo_test.dart).
//
//   · Lo que vales y lo que vendes son dos cosas. Un campeón de lucha sin
//     seguidores y un boxeador famoso que no sabe parar un derribo reciben
//     ofertas distintas por motivos distintos.
//   · Un gran nombre fuera no es un gran peleador dentro: se llega con lo que se
//     llega (Manager.castigoPorVenirDeFuera).
//   · Nadie se va con una fecha firmada ni con un contrato en exclusiva a medias.
//     Se cumple, se espera o se paga.
import 'dart:math';

import 'memoria.dart';
import 'carrera_deportes.dart';
import 'casas.dart';
import 'deportes_de_la_partida.dart';
import 'disciplinas.dart';
import 'familias.dart';
import 'fighter.dart';
import 'hitos.dart';
import 'league.dart';
import 'manager.dart';
import 'archivo.dart';
import 'consecuencias.dart';
import 'fuera_de_casa.dart';
import 'permisos.dart';
import 'promotoras_de_la_partida.dart';
import 'random_events.dart';
import 'transferencias.dart';
import 'tu_casa.dart';
import 'tu_gente.dart';
import 'universo.dart';
import 'vivir_del_deporte.dart';

/// Lo que traes de otro sitio cuando llegas de nuevo: lo que pone el cartel.
class CartelDeFuera {
  /// En la escala de lib/merito.dart: 5 o más es una llegada sonada.
  final int puntos;

  /// «campeón unificado de boxeo»; null, sin título que anunciar.
  final String? titulo;

  /// El mes en que se ganó lo que se anuncia.
  final int desde;
  const CartelDeFuera(this.puntos, [this.titulo, this.desde = 0]);
  static const CartelDeFuera ninguno = CartelDeFuera(0);
  bool get sonado => puntos >= 5 && titulo != null;
}

/// Con estos combates ya habla tu récord de ahí, no el de fuera.
const int kCombatesConCartel = 6;

/// Una puerta de la jaula a la que puedes llamar tú.
class Puerta {
  final League liga;
  final int peleas, bolsa;
  final String porque;
  const Puerta(this.liga, this.peleas, this.bolsa, this.porque);
  bool get amateur => bolsa == 0;
}

extension CambioDeDeporte on Manager {
  // ── TU CARTEL DE FUERA ────────────────────────────────────────────────────

  /// Lo que se anuncia de ti al llegar a [d] (null, la jaula): tus títulos en
  /// todo lo demás. Deja de contar cuando ya llevas unos combates allí.
  CartelDeFuera cartelDeFueraPara(Deporte? d) {
    var mejor = CartelDeFuera.ninguno;
    int sitios = 0;
    void cuenta(CartelDeFuera c) {
      // Lo que ya has peleado aquí desde entonces habla por ti: el cartel de
      // fuera dura los primeros combates, los tengas de antes o no.
      if (c.puntos == 0 || peleasDesde(d, c.desde) >= kCombatesConCartel) return;
      if (c.puntos >= 3) sitios++;
      if (c.puntos > mejor.puntos) mejor = c;
    }

    for (final x in deportesTocados) {
      if (x.deporte != d) cuenta(_cartelEn(x));
    }
    if (d != null) cuenta(_cartelDeLaJaula());
    // Campeón en dos cosas distintas: eso no lo trae casi nadie.
    return sitios >= 2 ? CartelDeFuera(mejor.puntos + 1, mejor.titulo, mejor.desde) : mejor;
  }

  /// Los combates que llevas en [d] (null, la jaula) desde el mes [desde].
  /// Solo se mira: preguntar no abre una ficha.
  int peleasDesde(Deporte? d, int desde) {
    final f = currentFighter;
    if (d != null) return losDeportes.siHay(idDe(f), d)?.combates.where((c) => c.cuando >= desde).length ?? 0;
    return f.history.where((r) => _mesDe(r) >= desde).length;
  }

  /// El mes de una pelea de la jaula; 0 en las de partidas muy antiguas.
  int _mesDe(FightRecord r) => r.ano == 0 ? 0 : r.ano * 12 + r.mes.clamp(1, 12) - 1;

  CartelDeFuera _cartelEn(FichaDeporte x) {
    final String que = disciplina(x.deporte).nombre.toLowerCase();
    final int invicto = x.d == 0 && x.v >= 15 ? 1 : 0;
    final Set<String> mundiales = {};
    bool sigue = false, torneo = false, juegos = false, internacional = false, nacional = false;
    int desde = 0;
    for (final t in x.titulos) {
      final o = orgDeDeporte(t.org);
      if (o == null || t.puesto != 1) continue;
      if (o.nivel.index >= NivelDeOrg.nacional.index) desde = max(desde, t.desde);
      if (t.juegos) juegos = true;
      switch (o.nivel) {
        case NivelDeOrg.mundial:
          if (t.torneo) {
            torneo = true;
          } else {
            mundiales.add(t.org);
            if (t.hasta == 0) sigue = true;
          }
        case NivelDeOrg.internacional:
          internacional = true;
        case NivelDeOrg.nacional:
          nacional = true;
        default:
          break;
      }
    }
    if (juegos) return CartelDeFuera(6 + invicto, 'campeón olímpico de $que', desde);
    if (mundiales.length >= 2) {
      return sigue
          ? CartelDeFuera(7 + invicto, 'campeón unificado de $que', desde)
          : CartelDeFuera(5 + invicto, 'excampeón unificado de $que', desde);
    }
    if (torneo || mundiales.isNotEmpty) {
      // Lo más alto de la universidad es su campeonato nacional, no un mundial.
      if (x.deporte == Deporte.universitaria) return CartelDeFuera(5 + invicto, 'campeón nacional de $que', desde);
      return sigue || torneo
          ? CartelDeFuera(5 + invicto, 'campeón del mundo de $que', desde)
          : CartelDeFuera(4 + invicto, 'excampeón del mundo de $que', desde);
    }
    if (internacional) return CartelDeFuera(3 + invicto, 'campeón internacional de $que', desde);
    return nacional ? CartelDeFuera(1 + invicto, 'campeón nacional de $que', desde) : CartelDeFuera(invicto, null, desde);
  }

  CartelDeFuera _cartelDeLaJaula() {
    League? mejor;
    int desde = 0;
    for (final r in currentFighter.history) {
      if (!r.porTitulo || r.result != 'W') continue;
      final League? l = availableLeagues.where((x) => x.name == r.leagueName || x.acronym == r.leagueName).firstOrNull;
      if (l == null || (mejor != null && l.prestige < mejor.prestige)) continue;
      desde = mejor == null || l.prestige > mejor.prestige ? _mesDe(r) : max(desde, _mesDe(r));
      mejor = l;
    }
    if (mejor == null || mejor.prestige < 40) return CartelDeFuera.ninguno;
    final int puntos = mejor.prestige >= 95 ? 7 : (mejor.prestige >= 80 ? 5 : 3);
    return CartelDeFuera(puntos, 'campeón de la ${mejor.siglas}', desde);
  }

  /// Lo que se paga de más por quien llega con nombre (1, nada).
  double extraPorCartel(CartelDeFuera c) => 1 + max(0, c.puntos - 3) * 0.3;
  // ── LO QUE VALES Y LO QUE VENDES ──────────────────────────────────────────

  /// Lo que vale tu historial de fuera para quien ficha para la jaula (0-100).
  int get valorDeportivo {
    double mejor = 0;
    for (final f in deportesTocados) {
      double p = min(16, f.v * 1.6) + 4;
      for (final t in f.titulos) {
        final o = orgDeDeporte(t.org);
        if (o == null || t.puesto > 3) continue;
        final double q = const [22.0, 36.0, 58.0, 78.0, 96.0][o.nivel.index] * (t.puesto == 1 ? 1 : 0.82) + (t.juegos ? 8 : 0);
        p = max(p, q);
      }
      if (f.racha <= -2) p -= 8;
      mejor = max(mejor, p * (0.5 + pasaALaJaula(f.deporte) * 0.85));
    }
    // Quien no sabe quedarse de pie tiene un agujero que lo ve cualquiera.
    if (max(currentFighter.takedownDefense, currentFighter.grappling) < 60) mejor *= 0.82;
    // De lejos se le ve a uno mejor de joven.
    return (mejor - max(0, currentFighter.age - 31) * 3).clamp(0, 100).round();
  }

  /// Lo que vendes, sepas pelear en una jaula o no (0-100).
  int get valorComercial => (log(max(1, currentFighter.socialMediaFollowers) / 1500) / ln10 * 26).clamp(0, 100).round();

  /// Lo que piensan los que fichan, en una frase.
  String get comoTeVenDesdeLaJaula {
    final CartelDeFuera cartel = cartelDeFueraPara(null);
    if (cartel.sonado) return 'Saben quién eres: ${cartel.titulo}.';
    final int d = valorDeportivo, c = valorComercial;
    if (d < 25 && c < 30) return 'Allí todavía no sabe nadie quién eres.';
    if (c >= d + 20) return 'Les interesa tu nombre. De cómo pelearías, hablan menos.';
    if (d >= c + 20) return 'Les interesa lo que sabes hacer. Entradas, de momento, no vendes.';
    return 'Les gusta lo que haces y lo que llevas detrás.';
  }

  // ── LA JAULA TE LLAMA ─────────────────────────────────────────────────────

  /// Las que te cogerían hoy, de menos a más.
  List<League> _lasQueTeQuieren() {
    double v = max(valorDeportivo * 0.92, (valorDeportivo + valorComercial) / 2 + (valorComercial >= 70 ? 12 : 0));
    // Un campeón del mundo de fuera interesa también arriba del todo.
    if (cartelDeFueraPara(null).sonado) v = max(v, 92);
    return [
      for (final l in availableLeagues)
        if (l.prestige > 0 && l.acronym != 'DWC' && ligaActiva(l) && l.prestige <= v * 1.12 && l.prestige >= v * 0.55) l,
    ]..sort((a, b) => a.prestige.compareTo(b.prestige));
  }

  void quizaTeQuiereLaJaula(Random r) {
    final o = universo.oferta;
    if (o != null) {
      if (currentAbsWeek < o.hasta) return;
      universo.oferta = null;
      alBuzon(ligaPorClave(o.liga)?.siglas ?? o.liga, 'La oferta ha caducado. Han fichado a otro para ese hueco.', tipo: 'aviso');
      return;
    }
    final Deporte? d = deportePrincipal;
    // Sin dedicarle nada a la jaula, ninguna promotora de MMA te llama: cada
    // uno con su disciplina.
    if (!viveDeOtroDeporte || d == null || universo.jaulaDedicas == 0 || currentFighter.age < 19 || injuredWeeks > 0 || pendingEvent != null) return;
    if (mesDeHoy - universo.ultimaOferta < 11 || currentFighter.age > 37) return;
    final int v = max(valorDeportivo, valorComercial);
    if (v < 34 || r.nextInt(1000) >= (25 + (v - 34) * 1.4) * (universo.jaulaDedicas > 0 ? 1.7 : 1)) return;
    final l = _lasQueTeQuieren();
    if (l.isEmpty) return;
    laJaulaTeLlama(l[max(0, l.length - 1 - r.nextInt(min(3, l.length)))], r);
  }

  League? ligaPorClave(String clave) => availableLeagues.where((l) => l.acronym == clave).firstOrNull;

  /// El papel de [l], sin más: lo que valen tus peleas y las que piden.
  OfertaDeCambio ponerOfertaDeLaJaula(League l, Random r) {
    final int c = valorComercial, v = valorDeportivo;
    final int peleas = c > v + 20 ? 1 + r.nextInt(2) : 3 + r.nextInt(2);
    final CartelDeFuera cartel = cartelDeFueraPara(null);
    final int bolsa = _aMano((l.basePurse * (0.85 + c / 55 + v / 200) * extraPorCartel(cartel)).round());
    universo
      ..ultimaOferta = mesDeHoy
      ..oferta = OfertaDeCambio(l.acronym, peleas: peleas, bolsa: bolsa, prima: c >= 45 || cartel.sonado ? _aMano(bolsa ~/ 2) : 0, deportivo: v, comercial: c, hasta: currentAbsWeek + 24);
    return universo.oferta!;
  }

  /// [l] pone una oferta encima de la mesa.
  void laJaulaTeLlama(League l, Random r) {
    final int c = valorComercial, v = valorDeportivo;
    final OfertaDeCambio q = ponerOfertaDeLaJaula(l, r);
    final int peleas = q.peleas, bolsa = q.bolsa;
    final Deporte d = deportePrincipal ?? deDondeVienes(null) ?? Deporte.boxeo;
    alBuzon(l.siglas, 'Quieren que pelees en la jaula. La oferta está en la app Deportes.', tipo: 'aviso');
    traer(RandomEvent(
      'Una llamada de la jaula',
      '${l.name} te ha visto en ${disciplina(d).nombre.toLowerCase()}. $peleas ${peleas == 1 ? 'pelea' : 'peleas'}, ${enDolares(bolsa)} cada una.\n'
          '${c > v + 20 ? '«La gente pagaría por verlo», dice el que llama. De si sabrías defenderte, no dice nada.' : '«Con seis meses de trabajo serías un problema para cualquiera», dice el que llama.'}',
      'Decirles que os sentáis',
      'Ahora no',
      (m) => 'Quedáis en hablar. Tienes algo más de un mes para decidirte.\nLa oferta está en la app Deportes: se puede discutir punto por punto.',
      (m) {
        m.universo.oferta = null;
        return 'Dan las gracias y cuelgan rápido.\nEsa noche vuelves al entrenamiento de siempre, y nadie te pregunta nada.';
      },
    ));
  }

  /// Una cifra como se diría en voz alta.
  int aMano(int n) => _aMano(n);

  int _aMano(int n) => n >= 100000 ? (n / 5000).round() * 5000 : n >= 5000 ? (n / 500).round() * 500 : max(100, (n / 50).round() * 50);

  List<PideAlCambiar> get loQuePuedesPedirAlCambiar {
    final o = universo.oferta;
    if (o == null) return const [];
    final League? l = ligaPorClave(o.liga);
    return [
      for (final p in PideAlCambiar.values)
        if (!o.pedido.contains(p) && (p != PideAlCambiar.menos || o.peleas > 1))
          if (p != PideAlCambiar.libertad || (l != null && deportePrincipal != null && haceFaltaPermiso(exclusividadDe(l), grupoDe(deportePrincipal!)))) p,
    ];
  }

  String pedirAlCambiar(PideAlCambiar p, {Random? rng}) {
    final Random r = rng ?? azarDeHistorias;
    final o = universo.oferta;
    if (o == null || !loQuePuedesPedirAlCambiar.contains(p)) return '';
    final League l = ligaPorClave(o.liga)!;
    o.pedido.add(p);
    final int cuesta = switch (p) {
      PideAlCambiar.dinero => 8,
      PideAlCambiar.prima => 4,
      PideAlCambiar.menos => 14,
      PideAlCambiar.asequible => 6,
      PideAlCambiar.tiempo => 0,
      PideAlCambiar.libertad => exclusividadDe(l) == Exclusividad.total ? 38 : 18,
    };
    final int cede = 40 + max(o.comercial, o.deportivo) * 4 ~/ 10 + (tienesRepresentante ? 12 : 0) - cuesta - (o.pedido.length - 1) * 8;
    if (r.nextInt(100) >= cede) {
      o.paciencia--;
      if (o.paciencia <= 0) {
        universo.oferta = null;
        return 'Se levantan de la mesa. «Cuando sepas lo que quieres, llamas tú».';
      }
      return switch (p) {
        PideAlCambiar.dinero => '«Eso lo cobra quien ya ha ganado aquí dentro».',
        PideAlCambiar.prima => 'No firman cheques por adelantado. A ti, no.',
        PideAlCambiar.menos => 'Montar tu debut cuesta dinero. Quieren recuperarlo.',
        PideAlCambiar.asequible => '«Aquí no se elige». Se ríe solo uno de los dos.',
        PideAlCambiar.tiempo => 'La fecha es la fecha.',
        PideAlCambiar.libertad => 'Lo tachan antes de que acabes la frase.',
      };
    }
    o.concedido.add(p);
    switch (p) {
      case PideAlCambiar.dinero:
        o.bolsa = _aMano((o.bolsa * (1.15 + r.nextDouble() * 0.15)).round());
      case PideAlCambiar.prima:
        o.prima += _aMano((o.bolsa * 0.6).round());
      case PideAlCambiar.menos:
        o.peleas--;
      default:
        break;
    }
    return switch (p) {
      PideAlCambiar.dinero => 'Miran un papel, se miran entre ellos y dicen que sí.',
      PideAlCambiar.prima => 'Al firmar cobras una parte. El resto, peleando.',
      PideAlCambiar.menos => 'Una menos. Lo apuntan sin ganas.',
      PideAlCambiar.asequible => 'El primero será alguien con el que se pueda empezar.',
      PideAlCambiar.tiempo => 'No te pondrán fecha en medio año.',
      PideAlCambiar.libertad => 'Podrás seguir compitiendo en lo tuyo. Queda escrito.',
    };
  }

  /// Lo que te ata a tu deporte y no deja que te vayas hoy; null, nada.
  String? get trabaParaDejarTuDeporte {
    if (isRetired && !entrenando) return 'Ya no compites.';
    if (currentFighter.age < 18) return 'Hasta los 18 no se puede firmar para la jaula.';
    final sf = scheduledFight;
    if (sf != null) return 'Tienes una fecha firmada: ${sf.boxeo ? nombreDeLaNoche : sf.opponent.name}. Primero, eso.';
    if (fuera != null || parado != null) return 'Ahora mismo estás en otra cosa.';
    for (final f in deportesTocados) {
      final c = f.contrato;
      // Dentro de la misma promotora, un papel se cambia por el otro.
      if (c != null && c.exclusiva && _esDeLaMismaCasa(c.org, universo.oferta?.liga)) continue;
      if (c != null && c.exclusiva) return 'Tienes ${c.quedan} ${c.quedan == 1 ? 'combate' : 'combates'} en exclusiva con ${orgDeDeporte(c.org)?.nombre ?? ''}. O los cumples o pagas por irte.';
    }
    return null;
  }

  bool _esDeLaMismaCasa(String org, String? liga) => liga != null && casaDeLaOrg(org)?.liga == liga;

  String aceptarElCambio() {
    final o = universo.oferta;
    if (o == null) return '';
    final String? no = trabaParaDejarTuDeporte;
    if (no != null) return no;
    final League? l = ligaPorClave(o.liga);
    if (l == null) return 'Ya no existe esa promotora.';
    final Deporte? d = deportePrincipal;
    for (final f in deportesTocados) {
      if (f.contrato != null && _esDeLaMismaCasa(f.contrato!.org, l.acronym) && !(o.concedido.contains(PideAlCambiar.libertad) && f.deporte == d)) f.contrato = null;
    }
    universo
      ..oferta = null
      ..pausa = null;
    pasarAVivirDe(null);
    firmarCon(l, peleas: o.peleas, bolsa: o.bolsa);
    if (o.prima > 0) apuntar('Bolsas', o.prima);
    universo
      ..rivalAsequible = o.concedido.contains(PideAlCambiar.asequible)
      ..sinPeleaHasta = currentAbsWeek + (o.concedido.contains(PideAlCambiar.tiempo) ? 90 : 30);
    if (o.concedido.contains(PideAlCambiar.libertad) && d != null) universo.permisos.add(Permiso(l.acronym, grupo: grupoDe(d)));
    _dejaHuella(d, null);
    return 'Firmas con ${l.name}: ${o.peleas} ${o.peleas == 1 ? 'pelea' : 'peleas'} a ${enDolares(currentContractPurse)}.\n${o.prima > 0 ? 'Cobras ${enDolares(o.prima)} por firmar.\n' : ''}'
        '${d == null ? '' : kCostumbre[d]!}';
  }

  void dejarHuellaDelCambio(Deporte? de, Deporte? a) => _dejaHuella(de, a);

  /// Queda en la memoria del mundo y en tu historia.
  void _dejaHuella(Deporte? de, Deporte? a) {
    final String t = a == null
        ? de == null
            ? 'Vuelves a la jaula'
            : 'De ${disciplina(de).nombre.toLowerCase()} a la jaula'
        : de == null
            ? 'De la jaula a ${disciplina(a).nombre.toLowerCase()}'
            : 'De ${disciplina(de).nombre.toLowerCase()} a ${disciplina(a).nombre.toLowerCase()}';
    ponerHito(TipoHito.otro, t);
    recordar(TipoDeHecho.vida, quien: [idDe(currentFighter)], importancia: 4, datos: {'que': 'cambioDeDeporte', 'de': de?.name ?? '', 'a': a?.name ?? ''});
    noticia(a == null ? '${currentFighter.name} deja ${de == null ? 'lo suyo' : disciplina(de).nombre.toLowerCase()} y se pasa a la jaula.' : '${currentFighter.name} deja ${de == null ? 'la jaula' : disciplina(de).nombre.toLowerCase()} por ${disciplina(a).nombre.toLowerCase()}.');
  }

  // ── LLAMAS TÚ ─────────────────────────────────────────────────────────────

  /// A qué puertas de la jaula puedes llamar hoy.
  List<Puerta> get puertasDeLaJaula {
    final l = <Puerta>[];
    final League? imaf = ligaPorClave('IMAF');
    final CartelDeFuera cartel = cartelDeFueraPara(null);
    // A un campeón del mundo de otra cosa no se le apunta a un torneo amateur.
    if (!isProfessional && amateurFightsCompleted == 0 && imaf != null && !cartel.sonado) {
      l.add(Puerta(imaf, 3, 0, 'De amateur, tres combates. Es por donde entra casi todo el mundo.'));
    }
    // A un campeón del mundo le cogen el teléfono hasta en la primera.
    final double hasta = cartel.sonado ? 100 : max(valorDeportivo * 0.55, universo.jaula * 0.22).clamp(8, 60);
    if (isProfessional || universo.jaula >= 28 || valorDeportivo >= 34 || cartel.sonado) {
      final q = [for (final x in availableLeagues) if (x.prestige > 0 && x.acronym != 'DWC' && ligaActiva(x) && x.prestige <= hasta) x]..sort((a, b) => b.prestige.compareTo(a.prestige));
      for (final x in q.take(2)) {
        l.add(Puerta(x, cartel.sonado ? 3 : 2, _aMano((x.basePurse * (0.8 + valorComercial / 90) * extraPorCartel(cartel)).round()),
            cartel.sonado ? 'Saben quién eres: ${cartel.titulo}.' : valorDeportivo >= 34 ? 'Por lo que has hecho en lo tuyo.' : 'Te han visto entrenar con guantillas.'));
      }
    }
    return l;
  }

  String entrarPor(Puerta p) {
    final String? no = trabaParaDejarTuDeporte;
    if (no != null) return no;
    final Deporte? d = deportePrincipal;
    universo.oferta = null;
    pasarAVivirDe(null);
    _dejaHuella(d, null);
    if (p.amateur) {
      currentLeagueOffer = LeagueOffer(p.liga, p.peleas, 0);
      return 'Te apuntas al ${p.liga.name}. La invitación está en Inicio.\n${d == null ? '' : kCostumbre[d]!}';
    }
    firmarCon(p.liga, peleas: p.peleas, bolsa: p.bolsa);
    universo.sinPeleaHasta = currentAbsWeek + 25;
    return 'Firmas con ${p.liga.name}: ${p.peleas} peleas a ${enDolares(currentContractPurse)}.\n${d == null ? '' : kCostumbre[d]!}';
  }

  // ── DEJAR LA JAULA, O CAMBIAR DE TAPIZ ────────────────────────────────────

  /// Lo que cuesta irte de tu promotora sin cumplir.
  int get loQueCuestaIrte => _aMano((currentContractPurse * max(1, fightsLeftOnContract) * 0.5).round());

  /// Por qué no puedes pasar a vivir de [d] hoy; null, puedes.
  String? trabaParaVivirDe(Deporte d) {
    if (entrenando) return 'Ahora lo tuyo es entrenar a otros.';
    if (isRetired) return 'Ya no compites.';
    if (modoDeDeportes.name == 'apagado') return 'Los otros deportes están apagados en esta partida.';
    if (d == deportePrincipal) return 'Ya vives de esto.';
    if (d == Deporte.universitaria) return 'A la universidad se entra con dieciocho años y una beca. Ese tren ya pasó.';
    if (currentFighter.age < edadMinimaEn(d)) return 'Hay que tener ${edadMinimaEn(d)} años.';
    if (reality != null || isInKots || enGrandPrix || fuera != null || parado != null) return 'Ahora mismo estás en otra cosa.';
    if (scheduledFight != null || currentOffer != null) return 'Primero, lo que tienes firmado.';
    if (currentFighter.age > disciplina(d).declive + 5) return 'A tu edad, de ${disciplina(d).nombre.toLowerCase()} no se vive. Competir de vez en cuando, sí.';
    if (isProfessional && currentLeague != null && lasOtrasDeTuCasa.any((o) => o.deporte == d)) return 'Tienes contrato con ${currentLeague!.siglas}, y también organiza esto: háblalo con ellos.';
    if (isProfessional && currentLeague != null) return 'Tienes contrato con ${currentLeague!.siglas}: te quedan $fightsLeftOnContract ${fightsLeftOnContract == 1 ? 'pelea' : 'peleas'}.';
    for (final f in deportesTocados) {
      final c = f.contrato;
      if (f.deporte != d && c != null && c.exclusiva) return 'Tienes contrato en exclusiva con ${orgDeDeporte(c.org)?.nombre ?? ''}. O lo cumples o pagas por irte.';
    }
    return null;
  }

  String vivirDe(Deporte d) {
    final String? no = trabaParaVivirDe(d);
    if (no != null) return no;
    final Deporte? de = deportePrincipal;
    pasarAVivirDe(d);
    _dejaHuella(de, d);
    final Deporte? base = deDondeVienes(d);
    final CartelDeFuera cartel = cartelDeFueraPara(d);
    if (cartel.sonado) {
      addSocialNews('${currentFighter.name}, ${cartel.titulo}, prueba suerte en ${disciplina(d).nombre.toLowerCase()}.');
      currentFighter.gainFollowers(currentFighter.socialMediaFollowers * cartel.puntos ~/ 50);
    }
    if (de != null && sonFamilia(de, d)) {
      return 'Desde hoy lo tuyo es ${disciplina(d).nombre.toLowerCase()}. ${comoSeViveDe(d)}\nMisma academia, mismo maestro: casi todo lo que sabías te sirve. En lo de antes puedes seguir compitiendo.';
    }
    return 'Desde hoy vives de ${disciplina(d).nombre.toLowerCase()}. ${comoSeViveDe(d)}\n'
        '${cartel.sonado ? 'Llegas como ${cartel.titulo}: las grandes noches no se hacen esperar, pero los rivales tampoco te van a regalar nada.\n' : ''}'
        '${base == null ? 'Empiezas de cero, con gente que lleva en esto desde los seis años.' : 'De ${disciplina(base).nombre.toLowerCase()} te traes algo, y también esto: ${_enMinuscula(kCostumbreFuera[base]!)}'}';
  }

  String _enMinuscula(String t) => t[0].toLowerCase() + t.substring(1);

  /// Pagas y quedas libre de tu promotora.
  String comprarTuSalida() {
    final League? l = currentLeague;
    if (l == null || !isProfessional) return '';
    if (scheduledFight != null) return 'Con una pelea firmada no hay salida que valga.';
    final int cuesta = loQueCuestaIrte;
    if (money < cuesta) return 'Pedirían ${enDolares(cuesta)}, y no los tienes.';
    apuntar('Multas', -cuesta);
    loTuyoCon(l.acronym).mover(-12);
    salirDeTuContrato('${currentFighter.name} compra su salida de ${l.name}.');
    return 'Pagas ${enDolares(cuesta)} y ${l.siglas} te suelta.\n«La puerta queda cerrada con educación», dice el papel. Con otras palabras.';
  }

  // ── EL ÚLTIMO CURSO ───────────────────────────────────────────────────────

  RandomEvent ultimoCurso() => RandomEvent(
        'El último curso',
        'Se acabó la elegibilidad. Te dan una placa, una foto con el entrenador y una caja para vaciar la taquilla.\nDe aquí se sale por dos sitios, y por ninguno te lleva nadie de la mano.',
        'Seguir luchando, a lo olímpico',
        'Ponerte las guantillas',
        (m) {
          m.pasarAVivirDe(Deporte.libre);
          m._dejaHuella(Deporte.universitaria, Deporte.libre);
          return 'Otra colchoneta, otras reglas, y los rusos.\nEl suelo ya no se puntúa igual: aquí no te vale quedarte encima.';
        },
        (m) {
          m.pasarAVivirDe(null);
          m._dejaHuella(Deporte.universitaria, null);
          return 'Hay un gimnasio a dos calles del campus donde preguntan por ti desde el año pasado.\nEl primer día te pegan en la cara y te ríes de los nervios. El segundo, ya no.';
        },
      )..viviendoDe = Deporte.universitaria.name;
}
