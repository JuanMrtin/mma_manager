// ============================================================================
// CATÁLOGO DE EVENTOS ALEATORIOS
//
// Rehecho de cero en noviembre de 2026. El catálogo de antes tenía 128
// eventos y muchos decían una cosa y hacían otra: "tu rival se lesiona y se
// cancela la pelea", "te ofrecen pelear fuera", "un título interino", "tu
// rival no da el peso, ¿peso pactado?"... y la pelea seguía firmada, con el
// mismo rival y la misma fecha. Solo se movían la moral y la fatiga. Otros
// salían en cualquier momento: hablaban del corte de peso sin pelea a la
// vista. El jugador: "elimínalos todos porque hay muchos que están muy mal y
// no tienen lógica".
//
// Las reglas del catálogo nuevo:
//
//  1. **Lo que dice, pasa.** Si te cambian el rival, `scheduledFight` tiene
//     otro rival; si se aplaza, otra fecha; si te ofrecen una pelea, queda
//     firmada. Cada opción devuelve el texto que construye `Efecto` a medida
//     que aplica los cambios, así que lo que se enseña es lo que se ha hecho.
//  2. **Solo sale cuando encaja.** Cada evento mira el estado de la partida y
//     devuelve null si no tiene sentido: los de la pelea, solo con pelea
//     firmada y tiempo por delante; los de pago, solo si te llega el dinero;
//     los de fama, solo en ligas con nombre.
//  3. **Pequeños.** Un punto de un atributo, algo de fatiga o de moral, un
//     dinero acorde a tu bolsa. Ninguno decide una carrera.
//  4. **Nada que ya resuelva otra parte del juego.** Que tu rival falle el
//     peso se decide en el pesaje; la rueda de prensa y los patrocinios tienen
//     sus propias tarjetas.
// ============================================================================
import 'dart:math';
import 'azar.dart';
import 'fighter.dart';
import 'manager.dart';
import 'eventos_texto.dart';
import 'deportes_de_la_partida.dart' show DeportesDeLaPartida;
import 'grappling.dart';
import 'huevos.dart' show Apodo;
import 'peso.dart' show esPesoPesado, kg, pct1;
import 'vivir_del_deporte.dart' show VivirDelDeporte;
import 'disciplinas.dart' as dep;

/// Devuelve null si el evento no encaja con la situación actual.
typedef EventBuilder = RandomEvent? Function(Manager m, Random rng);

// ============================================================================
// Aplicador de efectos: muta y narra a la vez.
// ============================================================================
/// Puntos de habilidad que pueden regalar los sucesos en un año.
const int kMejorasDeSucesosAlAno = 3;

class Efecto {
  final Manager m;
  final List<String> _partes = [];
  Efecto(this.m);

  Fighter get _f => m.currentFighter;

  /// Apunta lo que de verdad ha cambiado. Con la moral a 98, "+6 moral" son
  /// dos puntos, y eso es lo que se dice; si ya estaba en el tope, no se dice
  /// nada.
  Efecto _apunta(num antes, num despues, String que) {
    final int d = (despues - antes).round();
    if (d != 0) _partes.add('${_s(d)} $que');
    return this;
  }

  Efecto dinero(int n) {
    m.apuntar('Eventos', n);
    _partes.add(n >= 0 ? '+${enDolares(n)}' : '-${enDolares(-n)}');
    return this;
  }

  Efecto moral(int n) {
    final int a = _f.morale;
    _f.morale = (a + n).clamp(0, 100);
    return _apunta(a, _f.morale, 'moral');
  }

  Efecto fatiga(int n) {
    final double a = m.fatigue;
    m.fatigue = (a + n).clamp(0.0, 100.0);
    return _apunta(a, m.fatigue, 'fatiga');
  }

  Efecto carisma(int n) {
    final int a = _f.charisma;
    _f.charisma = (a + n).clamp(0, 99);
    return _apunta(a, _f.charisma, 'carisma');
  }

  Efecto disciplina(int n) {
    final int a = _f.discipline;
    _f.discipline = (a + n).clamp(0, 99);
    return _apunta(a, _f.discipline, 'disciplina');
  }

  /// Una habilidad de las de [claves], con su nombre (Fighter.moverUnaHabilidad).
  /// Los sucesos suben [kMejorasDeSucesosAlAno] puntos al año como mucho: medido
  /// en seis carreras, sin tope regalaban ocho de nivel en diez años. Pasado el
  /// tope, lo que deja una buena decisión es moral.
  Efecto _habilidad(List<String> claves, int n) {
    // Lo que trabaja un boxeador en las manoplas no son las patadas.
    if (m.viveDeOtroDeporte) {
      final cuenta = dep.disciplina(m.deportePrincipal!).cuenta;
      final suyas = [for (final c in claves) if (cuenta.containsKey(c)) c];
      if (suyas.isNotEmpty) {
        claves = suyas;
      } else if (!claves.any(m.seEntrena)) {
        // Ni una se hace en tu deporte (patadas en jiu-jitsu): va a lo tuyo.
        claves = [for (final c in cuenta.keys) if (kSubSkillNames.containsKey(c)) c];
      }
    }
    if (n > 0) {
      n = min(n, m.mejorasDeSucesosQueQuedan);
      if (n <= 0) return moral(3);
      m.apuntarMejoraDeSuceso(n);
    }
    final r = _f.moverUnaHabilidad(claves, n, nuevoAzar());
    if (r != null) _partes.add('${_s(r.$2)} ${m.nombreDeHabilidad(r.$1)}');
    return this;
  }

  /// Leer mejor la pelea: sale de las habilidades tácticas.
  Efecto iq(int n) => _habilidad(const [kMovimiento, kGuardWork, kDefSub, kDefClinch], n);

  Efecto cardio(int n) {
    final int a = _f.cardio;
    _f.cardio = (a + n).clamp(0, _f.maxCardio);
    return _apunta(a, _f.cardio, 'cardio');
  }

  Efecto pegada(int n) => _habilidad(kSubSkillsByCategory['striking']!, n);

  Efecto patada(int n) => _habilidad(const [kPatadas], n);

  Efecto lucha(int n) => _habilidad(kSubSkillsByCategory['grappling']!, n);

  Efecto sumisiones(int n) => _habilidad(kSubSkillsByCategory['submissions']!, n);

  Efecto potencia(int n) {
    final int a = _f.power;
    _f.power = (a + n).clamp(0, _f.maxPower);
    return _apunta(a, _f.power, 'potencia');
  }

  Efecto defensaDerribo(int n) => _habilidad(kSubSkillsByCategory['defense']!, n);

  /// injuryProneness es RESISTENCIA a lesionarse: más es mejor.
  Efecto propension(int n) {
    final int a = _f.injuryProneness;
    _f.injuryProneness = (a + n).clamp(0, 99);
    return _apunta(a, _f.injuryProneness, 'resistencia a lesiones');
  }

  Efecto reputacion(int n) {
    m.bonusReputation += n;
    return _apunta(0, n, 'reputación');
  }

  Efecto promotora(int n) {
    final int a = m.promoterSatisfaction;
    m.promoterSatisfaction = (a + n).clamp(0, 100);
    return _apunta(a, m.promoterSatisfaction, 'satisfacción de la promotora');
  }

  /// [n] es lo que notaría un peleador de la UFA de media tabla; cada uno lo
  /// nota en proporción a su tamaño (`Fighter.gainFollowers`).
  Efecto seguidores(int n) {
    final int d = _f.gainFollowers(n);
    if (d != 0) {
      _partes.add(d > 0 ? '+${cifraCorta(d)} seguidores' : '-${cifraCorta(-d)} seguidores');
    }
    return this;
  }

  /// Una baja de [avances] (de dos días). Si no llegas a la pelea firmada, la
  /// pelea se cae, y el texto lo dice.
  Efecto lesion(int avances) {
    _partes.add(m.bajaPorEvento(avances));
    return this;
  }

  /// Kilos de golpe, que el cuerpo devuelve solo con los días.
  Efecto kilos(double n) {
    final String ahora = m.cambiarPeso(n);
    _partes.add(n < 0 ? '-${kg(-n)} (pesas $ahora)' : '+${kg(n)} (pesas $ahora)');
    return this;
  }

  /// Frase narrativa que no corresponde a ningún número.
  Efecto nota(String t) {
    _partes.add(t);
    return this;
  }

  Efecto noticia(String t) {
    m.addSocialNews(t);
    return this;
  }

  String get texto => _partes.isEmpty ? 'Sin consecuencias.' : _partes.join(' · ');

  /// Para las historias, que siguen más adelante: vacío si hoy no cambia nada
  /// (con la moral al máximo salía «Sin consecuencias» y no era verdad).
  String get deHoy => _partes.isEmpty ? '' : texto;

  static String _s(int n) => n >= 0 ? '+$n' : '$n';
}

Efecto _e(Manager m) => Efecto(m);

/// Dinero como lo enseña el resto del juego (`fmtDinero` en `widgets/kit.dart`,
/// que no se importa aquí para no meter la interfaz en la lógica).
String enDolares(int n) {
  if (n >= 1000000) return '\$${(n / 1000000).toStringAsFixed(n >= 10000000 ? 1 : 2)}M';
  if (n >= 10000) return '\$${(n / 1000).toStringAsFixed(1)}K';
  return '\$$n';
}

/// Una opción que cuesta [coste]. Los eventos de pago solo salen si te llega,
/// pero el dinero puede haberse ido entre que sale y eliges: entonces no se
/// cobra nada y se dice.
String _pagar(Manager m, int coste, Efecto Function(Efecto e) que) {
  if (m.money < coste) return _e(m).nota(notaEv('sinDinero', {'coste': enDolares(coste)})).texto;
  return que(_e(m).dinero(-coste)).texto;
}

/// Una cantidad proporcional a tu bolsa, entre [minimo] y [maximo] y
/// redondeada a 50: en la AFL un seminario no puede costar lo mismo que en la
/// UFA.
int _importe(Manager m, double fraccion, int minimo, int maximo) =>
    ((m.bolsaDeReferencia * fraccion).clamp(minimo, maximo) / 50).round() * 50;

/// Seguidores que da salir en algún sitio: más cuanto más se ve tu liga.
int _fans(Manager m, int base) => max(500, (base * (0.3 + m.exposicion) / 100).round() * 100);

/// Hay pelea firmada (no del K.O.T.S.) y faltan al menos [minimo] avances.
bool _conPelea(Manager m, int minimo) {
  final sf = m.scheduledFight;
  // Un torneo no es contra nadie todavía: lo que habla de tu rival no pega.
  return sf != null && !sf.isKotsFight && !m.esDiaDeTorneo && m.weeksUntilFight() >= minimo;
}

/// Los eventos de fama solo llaman a quien pelea en una liga con nombre: a un
/// desconocido de la AFL no le ofrecen la tele ni un anuncio nacional.
bool _sinNombre(Manager m, int prestigio) => (m.currentLeague?.prestige ?? 0) < prestigio;

/// Récord y puesto, para presentar a un rival: "12-2-0, #7".
String _ficha(Fighter r) =>
    '${r.wins}-${r.losses}-${r.draws}${r.rank >= 1 && r.rank <= 15 ? ', #${r.rank}' : ''}';

/// Las cuatro cadenas del evento [id], con sus huecos rellenos, y sus dos
/// opciones.
RandomEvent _tarjeta(String id, Map<String, String>? valores,
    String Function(Manager) a, String Function(Manager) b) {
  final t = evento(id, valores);
  return RandomEvent(t[0], t[1], t[2], t[3], a, b);
}

String _ahorras(Manager m) => _e(m).nota(notaEv('ahorras')).texto;

// ============================================================================
// EL CATÁLOGO
// ============================================================================

class _Plantilla {
  const _Plantilla(this.id, this.crear, {this.riesgo = false});
  final String id;
  final EventBuilder crear;

  /// Puede acabar en lesión: no sale en un avance de descanso.
  final bool riesgo;
}

RandomEvent? _familiaDeVisita(Manager m, Random rng) => _tarjeta('familiaDeVisita', null,
    (m) => _e(m).moral(6).fatiga(-5).texto,
    (m) => _e(m).disciplina(1).nota(notaEv('familiaDeVisita.b')).texto);

final List<_Plantilla> _kCatalogo = [
  // ── La pelea firmada ────────────────────────────────────────────────────
  // Tu rival se lesiona: o cambias de rival, o se mueve la fecha. Las dos
  // cosas pasan de verdad. Contra el campeón no hay sustituto que valga.
  _Plantilla('rivalLesionado', (m, rng) {
    if (!_conPelea(m, 5)) return null;
    final Fighter? nuevo = m.sustitutoDelRival(rng);
    if (nuevo == null) return null;
    final String rival = m.scheduledFight!.opponent.name;
    final int retraso = 12 + rng.nextInt(5);
    final String dias = '${retraso * 2}';
    return _tarjeta('rivalLesionado', {'rival': rival, 'nuevo': nuevo.name, 'ficha': _ficha(nuevo), 'dias': dias},
        (m) {
          m.cambiarRival(nuevo);
          return _e(m).nota(notaEv('rivalLesionado.a', {'nuevo': nuevo.name})).texto;
        },
        (m) {
          m.aplazarPelea(retraso);
          return _e(m).nota(notaEv('rivalLesionado.b', {'rival': rival, 'dias': dias})).texto;
        });
  }),

  _Plantilla('videoDelRival', (m, rng) {
    if (!_conPelea(m, 4)) return null;
    return _tarjeta('videoDelRival', {'rival': m.scheduledFight!.opponent.name},
        (m) => _e(m).iq(1).fatiga(-8).texto,
        (m) => _e(m).cardio(1).fatiga(8).texto);
  }),

  // Un sparring que imita al rival: contra un luchador se entrena la defensa
  // del derribo; contra un pegador, la lectura.
  _Plantilla('sparringEspejo', (m, rng) {
    if (!_conPelea(m, 5)) return null;
    final Fighter r = m.scheduledFight!.opponent;
    final int coste = _importe(m, 0.2, 200, 3000);
    if (m.money < coste * 2) return null;
    final bool luchador = r.grappling + r.submissions > r.striking + r.power;
    return _tarjeta(luchador ? 'sparringLuchador' : 'sparringPegador', {'rival': r.name, 'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => luchador ? e.defensaDerribo(2).fatiga(6) : e.iq(2).fatiga(6)),
        _ahorras);
  }),

  // Vas pesado de verdad: o pides peso pactado (pagando al rival), o dieta de
  // choque. Nunca en una pelea por el título, que no admite peso pactado.
  _Plantilla('vasPesado', (m, rng) {
    if (!_conPelea(m, 5) || m.weeksUntilFight() > 20) return null;
    final sf = m.scheduledFight!;
    if (esPesoPesado(m.pesoDeLaPelea) || m.pesajeDeTitulo || m.peleaEnOtroPeso || sf.kilosPactados > 0) return null;
    if (m.kilosDeMas < 1.5) return null;
    final double llegada = m.llegadaPrevista();
    final int multa = (sf.basePurse * 0.1 / 50).round() * 50;
    return _tarjeta('vasPesado', {
          'llegada': kg(llegada),
          'agua': pct1(m.aguaParaLlegada(llegada)),
          'limite': kg(m.limiteDeLaPelea + 2.3),
          'multa': enDolares(multa),
        },
        (m) {
          m.pactarPeso(2.3);
          return _e(m).dinero(-multa).nota(notaEv('vasPesado.a', {'limite': kg(m.limiteDeLaPelea)})).texto;
        },
        (m) => _e(m).fatiga(12).nota(notaEv('vasPesado.b', {'peso': m.dietaDeChoque()})).texto);
  }),

  _Plantilla('tobilloTorcido', riesgo: true, (m, rng) {
    if (!_conPelea(m, 6) || !m.isProfessional) return null;
    final bool seComplica = rng.nextInt(100) < 30;
    final int baja = 3 + rng.nextInt(3);
    return _tarjeta('tobilloTorcido', null,
        (m) => _e(m).fatiga(-15).moral(-3).nota(notaEv('tobilloTorcido.a')).texto,
        (m) => seComplica
            ? _e(m).lesion(baja).nota(notaEv('tobilloTorcido.b1')).texto
            : _e(m).fatiga(6).disciplina(1).nota(notaEv('tobilloTorcido.b2')).texto);
  }),

  _Plantilla('diaDePrensa', (m, rng) {
    if (!_conPelea(m, 3) || m.weeksUntilFight() > 12 || !m.isProfessional || m.currentLeague == null) return null;
    final int fans = _fans(m, 4000);
    return _tarjeta('diaDePrensa', {'rival': m.scheduledFight!.opponent.name},
        (m) => _e(m).seguidores(fans).carisma(1).fatiga(5).promotora(4).texto,
        (m) => _e(m).promotora(-4).nota(notaEv('diaDePrensa.b')).texto);
  }),

  _Plantilla('rivalProvoca', (m, rng) {
    if (!_conPelea(m, 3)) return null;
    final String rival = m.scheduledFight!.opponent.name;
    final int fans = _fans(m, 6000);
    return _tarjeta('rivalProvoca', {'rival': rival},
        (m) => _e(m)
            .seguidores(fans)
            .carisma(1)
            .noticia('${m.currentFighter.name} contesta a $rival. El pique ya está en todas partes.')
            .texto,
        (m) => _e(m).disciplina(1).nota(notaEv('rivalProvoca.b')).texto);
  }),

  // ── Sin pelea firmada ───────────────────────────────────────────────────
  // A la promotora se le cae alguien y te ofrece el sitio. Aceptar firma la
  // pelea de verdad, con la fecha y la bolsa que dice la tarjeta, y la tarjeta
  // avisa de con cuánto llegarías al pesaje.
  _Plantilla('peleaUltimaHora', (m, rng) {
    final FightOffer? o = m.ofertaDeUltimaHora(rng);
    if (o == null) return null;
    final int avances = m.avancesHasta(o.targetWeek, o.targetMonth, o.targetYear);
    final double llegada = m.llegadaPrevista(avances: avances);
    final String dias = '${avances * 2}';
    return _tarjeta('peleaUltimaHora', {
          'dias': dias,
          'rival': o.opponent.name,
          'ficha': _ficha(o.opponent),
          'bolsa': enDolares(o.purse),
          'llegada': kg(llegada),
          'agua': pct1(m.aguaParaOferta(o, llegada)),
        },
        (m) {
          m.firmarUltimaHora(o);
          return _e(m).promotora(6).nota(notaEv('peleaUltimaHora.a', {'rival': o.opponent.name, 'dias': dias})).texto;
        },
        (m) => _e(m).nota(notaEv('peleaUltimaHora.b')).texto);
  }),

  _Plantilla('vacaciones', (m, rng) {
    if (m.scheduledFight != null || m.weeksSinceLastFight > 12) return null;
    if (m.currentFighter.history.isEmpty && m.amateurHistory.isEmpty) return null;
    final int coste = _importe(m, 0.3, 300, 5000);
    if (m.money < coste * 2) return null;
    return _tarjeta('vacaciones', {'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.fatiga(-30).moral(10).kilos(1.0)),
        (m) => _e(m).disciplina(1).nota(notaEv('vacaciones.b')).texto);
  }),

  // Dos semanas fuera, en un gimnasio que sabe de una cosa más que nadie.
  for (final (id, mejora) in <(String, Efecto Function(Efecto))>[
    ('campDagestan', (e) => e.lucha(1).defensaDerribo(1)),
    ('campTailandia', (e) => e.pegada(1).cardio(1)),
    ('campBrasil', (e) => e.sumisiones(1).lucha(1)),
  ])
    _Plantilla(id, (m, rng) {
      if (m.scheduledFight != null || !m.isProfessional) return null;
      final int coste = _importe(m, 0.5, 500, 6000);
      if (m.money < coste * 2) return null;
      return _tarjeta(id, {'coste': enDolares(coste)},
          (m) => _pagar(m, coste, (e) => mejora(e).fatiga(15)), _ahorras);
    }),

  _Plantilla('clasesParticulares', (m, rng) {
    if (m.scheduledFight != null) return null;
    final int pago = _importe(m, 0.15, 100, 1500);
    return _tarjeta('clasesParticulares', {'pago': enDolares(pago)},
        (m) => _e(m).dinero(pago).fatiga(6).texto,
        (m) => _e(m).fatiga(-6).nota(notaEv('clasesParticulares.b')).texto);
  }),

  _Plantilla('criticaEntrevista', (m, rng) {
    if (m.scheduledFight != null) return null;
    final int fans = _fans(m, 5000);
    return _tarjeta('criticaEntrevista', null,
        (m) => _e(m).seguidores(fans).carisma(1).texto,
        (m) => _e(m).disciplina(1).nota(notaEv('criticaEntrevista.b')).texto);
  }),

  _Plantilla('dosDerrotas', (m, rng) {
    final h = m.currentFighter.history;
    if (h.length < 2 || h[0].result != 'L' || h[1].result != 'L' || m.weeksSinceLastFight > 20) return null;
    return _tarjeta('dosDerrotas', null,
        (m) => _e(m).iq(1).fatiga(6).texto,
        (m) => _e(m).moral(5).nota(notaEv('dosDerrotas.b')).texto);
  }),

  // ── Gimnasio ────────────────────────────────────────────────────────────
  _Plantilla('seminarioLucha', (m, rng) {
    final int coste = _importe(m, 0.25, 150, 2500);
    if (m.money < coste * 2) return null;
    return _tarjeta('seminarioLucha', {'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.lucha(1).defensaDerribo(1).fatiga(5)), _ahorras);
  }),

  _Plantilla('seminarioBoxeo', (m, rng) {
    final int coste = _importe(m, 0.25, 150, 2500);
    if (m.money < coste * 2) return null;
    return _tarjeta('seminarioBoxeo', {'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.pegada(1).iq(1).fatiga(5)), _ahorras);
  }),

  _Plantilla('novatoPideAyuda', (m, rng) => _tarjeta('novatoPideAyuda', null,
      (m) => _e(m).iq(1).moral(3).fatiga(3).texto,
      (m) => _e(m).nota(notaEv('novatoPideAyuda.b')).texto)),

  _Plantilla('consejoVeterano', (m, rng) {
    if (m.currentFighter.age > 25) return null;
    return _tarjeta('consejoVeterano', null,
        (m) => _e(m).iq(1).fatiga(3).texto,
        (m) => _e(m).nota(notaEv('consejoVeterano.b')).texto);
  }),

  _Plantilla('companeroSeCalienta', riesgo: true, (m, rng) {
    if (!m.isProfessional) return null;
    final bool teHiere = rng.nextInt(100) < 20;
    final int baja = 2 + rng.nextInt(2);
    return _tarjeta('companeroSeCalienta', null,
        (m) => teHiere
            ? _e(m).lesion(baja).nota(notaEv('companeroSeCalienta.a1')).texto
            : _e(m).moral(4).fatiga(6).nota(notaEv('companeroSeCalienta.a2')).texto,
        (m) => _e(m).disciplina(1).nota(notaEv('companeroSeCalienta.b')).texto);
  }),

  _Plantilla('fisioRecuperacion', (m, rng) {
    if (m.fatigue < 35) return null;
    final int coste = _importe(m, 0.12, 100, 1500);
    if (m.money < coste * 2) return null;
    return _tarjeta('fisioRecuperacion', {'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.fatiga(-20)), _ahorras);
  }),

  _Plantilla('rodillasCargadas', riesgo: true, (m, rng) {
    if (m.currentFighter.age < 32 || m.fatigue < 40 || !m.isProfessional) return null;
    final bool ceden = rng.nextInt(100) < 25;
    final int baja = 2 + rng.nextInt(3);
    return _tarjeta('rodillasCargadas', null,
        (m) => _e(m).fatiga(-15).texto,
        (m) => ceden
            ? _e(m).lesion(baja).nota(notaEv('rodillasCargadas.b1')).texto
            : _e(m).fatiga(4).nota(notaEv('rodillasCargadas.b2')).texto);
  }),

  // ── Dinero ──────────────────────────────────────────────────────────────
  _Plantilla('fotosMarcaLocal', (m, rng) {
    final int pago = max(150, (_importe(m, 0.3, 150, 4000) * (0.5 + m.exposicion) / 50).round() * 50);
    return _tarjeta('fotosMarcaLocal', {'pago': enDolares(pago)},
        (m) => _e(m).dinero(pago).fatiga(3).texto,
        (m) => _e(m).nota(notaEv('fotosMarcaLocal.b')).texto);
  }),

  // Una revisión al año: en el emulador salió dos veces en 2029 la carta "del
  // año pasado".
  _Plantilla('cartaHacienda', (m, rng) {
    if (m.money < 8000 || m.anoDeHacienda == m.year) return null;
    final int deuda = ((m.money * 0.03).clamp(300, 12000) / 50).round() * 50;
    final bool ganas = rng.nextBool();
    return _tarjeta('cartaHacienda', {'deuda': enDolares(deuda)},
        (m) {
          m.anoDeHacienda = m.year;
          return _e(m).dinero(-deuda).texto;
        },
        (m) {
          m.anoDeHacienda = m.year;
          return ganas
              ? _e(m).dinero(-(deuda ~/ 10)).nota(notaEv('cartaHacienda.b1')).texto
              : _e(m).dinero(-(deuda * 1.2).round()).nota(notaEv('cartaHacienda.b2')).texto;
        });
  }),

  _Plantilla('cocheAveriado', (m, rng) {
    if (m.money < 1500) return null;
    final int coste = ((m.money * 0.02).clamp(250, 1500) / 50).round() * 50;
    return _tarjeta('cocheAveriado', {'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.nota(notaEv('cocheAveriado.a'))),
        (m) => _e(m).fatiga(8).moral(-3).nota(notaEv('cocheAveriado.b')).texto);
  }),

  // ── Fama ────────────────────────────────────────────────────────────────
  _Plantilla('podcast', (m, rng) {
    final int fans = _fans(m, 5000);
    return _tarjeta('podcast', null,
        (m) => _e(m).seguidores(fans).carisma(1).fatiga(3).texto,
        (m) => _e(m).nota(notaEv('podcast.b')).texto);
  }),

  _Plantilla('teleNacional', (m, rng) {
    if (_sinNombre(m, 40)) return null;
    final int pago = _importe(m, 0.1, 500, 5000);
    final int fans = _fans(m, 20000);
    return _tarjeta('teleNacional', {'pago': enDolares(pago)},
        (m) => _e(m).dinero(pago).seguidores(fans).carisma(2).fatiga(4).texto,
        (m) => _e(m).nota(notaEv('teleNacional.b')).texto);
  }),

  _Plantilla('anuncioNacional', (m, rng) {
    if (_sinNombre(m, 40) || (m.scheduledFight != null && m.weeksUntilFight() < 8)) return null;
    final int pago = _importe(m, 0.3, 2000, 30000);
    return _tarjeta('anuncioNacional', {'pago': enDolares(pago)},
        (m) => _e(m).dinero(pago).fatiga(8).carisma(1).texto,
        (m) => _e(m).nota(notaEv('anuncioNacional.b')).texto);
  }),

  _Plantilla('homenajeCampeon', (m, rng) {
    final liga = m.currentLeague;
    if (liga == null || !m.isProfessional || m.currentFighter.rank != 0 || !Manager.ligaTieneTitulo(liga)) return null;
    final int fans = _fans(m, 15000);
    return _tarjeta('homenajeCampeon', {'liga': liga.name},
        (m) => _e(m).seguidores(fans).moral(8).reputacion(2).fatiga(4).texto,
        (m) => _e(m).nota(notaEv('homenajeCampeon.b')).texto);
  }),

  // ── Vida ────────────────────────────────────────────────────────────────
  _Plantilla('bodaAmigo', (m, rng) {
    if (m.scheduledFight != null && m.weeksUntilFight() < 6) return null;
    return _tarjeta('bodaAmigo', null,
        (m) => _e(m).moral(8).fatiga(4).kilos(0.6).texto,
        (m) => _e(m).moral(-5).nota(notaEv('bodaAmigo.b')).texto);
  }),

  const _Plantilla('familiaDeVisita', _familiaDeVisita),

  _Plantilla('charlaColegio', (m, rng) => _tarjeta('charlaColegio', null,
      (m) => _e(m).reputacion(1).carisma(1).fatiga(2).texto,
      (m) => _e(m).nota(notaEv('charlaColegio.b')).texto)),

  _Plantilla('ninoHospital', (m, rng) {
    final int fans = _fans(m, 3000);
    return _tarjeta('ninoHospital', null,
        (m) => _e(m).moral(6).seguidores(fans).fatiga(2).texto,
        (m) => _e(m).moral(2).nota(notaEv('ninoHospital.b')).texto);
  }),

  // ── Torneo de grappling (lib/grappling.dart) ───────────────────────────
  // Sin golpes y sin récord: medallas, algo de dinero y horas de tapiz.
  _Plantilla('torneoGrappling', riesgo: true, (m, rng) {
    if (!m.cabeUnTorneoDeGrappling) return null;
    final TorneoDeGrappling t = m.torneoDeGrappling;
    if (m.money < t.inscripcion * 2) return null;
    return _tarjeta('torneoGrappling', {
          'torneo': t.nombre,
          'como': t.porInvitacion
              ? notaEv('torneoGrappling.invitado')
              : notaEv('torneoGrappling.inscripcion', {'coste': enDolares(t.inscripcion)}),
          'premio': enDolares(t.premioOro),
        },
        (m) => m.money < t.inscripcion
            ? _e(m).nota(notaEv('sinDinero', {'coste': enDolares(t.inscripcion)})).texto
            : m.competirEnGrappling(rng: rng),
        (m) => _e(m).fatiga(-4).nota(notaEv('torneoGrappling.b')).texto);
  }),

  // ── Más eventos (22 de noviembre de 2026) ──────────────────────────────
  _Plantilla('sparringVisitante', riesgo: true, (m, rng) {
    if (!m.isProfessional) return null;
    final bool teHiere = rng.nextInt(100) < 12;
    final int baja = 2 + rng.nextInt(2);
    return _tarjeta('sparringVisitante', null,
        (m) => teHiere
            ? _e(m).iq(1).lesion(baja).texto
            : _e(m).iq(1).pegada(1).fatiga(9).nota(notaEv('sparringVisitante.a')).texto,
        (m) => _e(m).fatiga(-4).nota(notaEv('sparringVisitante.b')).texto);
  }),

  _Plantilla('documentalLocal', (m, rng) {
    if (m.scheduledFight != null && m.weeksUntilFight() < 6) return null;
    final int fans = _fans(m, 6000);
    return _tarjeta('documentalLocal', null,
        (m) => _e(m).seguidores(fans).carisma(1).fatiga(3).texto,
        (m) => _e(m).disciplina(1).nota(notaEv('documentalLocal.b')).texto);
  }),

  _Plantilla('firmasTienda', (m, rng) {
    if (_sinNombre(m, 20)) return null;
    final int pago = _importe(m, 0.08, 200, 4000);
    final int fans = _fans(m, 2500);
    return _tarjeta('firmasTienda', {'pago': enDolares(pago)},
        (m) => _e(m).dinero(pago).seguidores(fans).fatiga(3).texto,
        (m) => _e(m).nota(notaEv('firmasTienda.b')).moral(1).texto);
  }),

  _Plantilla('retoViral', (m, rng) {
    final int fans = _fans(m, 9000);
    return _tarjeta('retoViral', null,
        (m) => _e(m).seguidores(fans).carisma(1).fatiga(5).nota(notaEv('retoViral.a')).texto,
        (m) => _e(m).moral(-1).nota(notaEv('retoViral.b')).texto);
  }),

  _Plantilla('mudanzaGimnasio', (m, rng) {
    if (m.scheduledFight != null && m.weeksUntilFight() < 8) return null;
    final int coste = _importe(m, 0.25, 600, 4000);
    if (m.money < coste * 2) return null;
    return _tarjeta('mudanzaGimnasio', {'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.fatiga(-10).moral(4).disciplina(1).nota(notaEv('mudanzaGimnasio.a'))),
        _ahorras);
  }),

  _Plantilla('nuevaNutricionista', (m, rng) {
    final int coste = _importe(m, 0.12, 150, 2000);
    if (m.money < coste * 2) return null;
    return _tarjeta('nuevaNutricionista', {'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.kilos(-0.8).disciplina(1).nota(notaEv('nuevaNutricionista.a'))),
        _ahorras);
  }),

  _Plantilla('clinicaInfantil', (m, rng) => _tarjeta('clinicaInfantil', null,
      (m) => _e(m).moral(6).reputacion(1).fatiga(3).nota(notaEv('clinicaInfantil.a')).texto,
      (m) => _e(m).fatiga(-5).nota(notaEv('clinicaInfantil.b')).texto)),

  _Plantilla('pullaEnRedes', (m, rng) {
    if (!m.isProfessional || m.currentLeague == null) return null;
    final int fans = _fans(m, 7000);
    return _tarjeta('pullaEnRedes', null,
        (m) => _e(m).seguidores(fans).carisma(1).promotora(2).nota(notaEv('pullaEnRedes.a')).texto,
        (m) => _e(m).disciplina(1).nota(notaEv('pullaEnRedes.b')).texto);
  }),

  _Plantilla('comentaristaTele', (m, rng) {
    final liga = m.currentLeague;
    if (liga == null || _sinNombre(m, 30)) return null;
    final int pago = _importe(m, 0.1, 400, 6000);
    return _tarjeta('comentaristaTele', {'liga': liga.name, 'pago': enDolares(pago)},
        (m) => _e(m).dinero(pago).iq(1).carisma(1).fatiga(2).nota(notaEv('comentaristaTele.a')).texto,
        (m) => _e(m).fatiga(-3).nota(notaEv('comentaristaTele.b')).texto);
  }),

  _Plantilla('excompaneroRival', (m, rng) {
    if (!_conPelea(m, 4)) return null;
    final int coste = _importe(m, 0.15, 200, 3000);
    if (m.money < coste * 2) return null;
    return _tarjeta('excompaneroRival', {'rival': m.scheduledFight!.opponent.name, 'coste': enDolares(coste)},
        (m) => _pagar(m, coste, (e) => e.iq(2).nota(notaEv('excompaneroRival.a'))),
        (m) => _e(m).disciplina(1).moral(2).nota(notaEv('excompaneroRival.b')).texto);
  }),
];

/// Los constructores del catálogo, en orden. Los tests los recorren.
List<EventBuilder> get kEventBuilders => [for (final p in _kCatalogo) p.crear];

/// Los nombres de los eventos del catálogo, en el mismo orden.
List<String> get kEventIds => [for (final p in _kCatalogo) p.id];

/// El evento [id] tal como saldría ahora, o null si no encaja.
RandomEvent? crearEvento(String id, Manager m, Random rng) =>
    _kCatalogo.firstWhere((p) => p.id == id).crear(m, rng);

/// Los eventos que se parecen cuentan como uno para no repetirse: los dos
/// seminarios, los tres viajes a entrenar fuera. Visto en el emulador: el de
/// lucha justo detrás del de boxeo.
String _familia(String id) {
  if (id.startsWith('seminario')) return 'seminario';
  if (id.startsWith('camp')) return 'camp';
  return id;
}

/// Elige un evento que encaje con la situación. Baraja y devuelve el primero
/// aplicable que no haya salido hace poco; solo si no queda ninguno repite.
/// Ninguno que pueda lesionar sale en un avance de descanso: si el jugador ha
/// elegido descansar, no se le puede lesionar.
/// Las que le pasan a cualquiera que compita, sea en la jaula o no.
const Set<String> _kDeCualquiera = {
  'vacaciones', 'clasesParticulares', 'fisioRecuperacion', 'fotosMarcaLocal', 'cartaHacienda', 'cocheAveriado', 'bodaAmigo', 'familiaDeVisita', 'charlaColegio', 'ninoHospital',
  'documentalLocal', 'nuevaNutricionista', 'clinicaInfantil',
};

RandomEvent buildRandomEvent(Manager m, Random rng) {
  final orden = List<_Plantilla>.from(_kCatalogo)..shuffle(rng);
  // Huevo de Pascua: con el apodo "The Notorious" la polémica te busca a ti.
  if (m.apodo == Apodo.notorious && rng.nextInt(100) < 60) {
    const polemica = {'rivalProvoca', 'criticaEntrevista', 'podcast', 'diaDePrensa'};
    final primero = orden.where((p) => polemica.contains(p.id)).toList();
    orden
      ..removeWhere((p) => polemica.contains(p.id))
      ..insertAll(0, primero);
  }
  final recientes = {for (final id in m.eventosRecientes) _familia(id)};
  for (final repetir in [false, true]) {
    for (final p in orden) {
      if (m.viveDeOtroDeporte && !_kDeCualquiera.contains(p.id)) continue;
      if (!repetir && recientes.contains(_familia(p.id))) continue;
      if (p.riesgo && m.descansando) continue;
      final ev = p.crear(m, rng);
      if (ev == null) continue;
      m.recordarEvento(p.id);
      return ev;
    }
  }
  return _familiaDeVisita(m, rng)!;
}

// ============================================================================
// MOMENTOS: sucesos que NO interrumpen
//
// El problema de "más contenido" es que la vía obvia — subir la frecuencia de
// los eventos con popup — hace que avanzar días se convierta en cerrar
// ventanas. Los momentos son la otra mitad: pasan solos, se aplican solos y se
// leen de un vistazo en el Dashboard. Cero toques.
//
// Sus efectos son pequeños a propósito (±1 punto, algo de fatiga o moral,
// calderilla). No deciden una carrera, pero acumulados hacen que las semanas
// entre peleas pesen: el cuerpo se carga, la moral se mueve y hay que
// gestionarlo. Esa es la forma de que el juego avance más despacio sin que
// avanzar sea un peaje.
// ============================================================================

/// Devuelve la línea a mostrar, o null si el momento no encaja ahora.
typedef MomentBuilder = String? Function(Manager m, Random rng);

final List<MomentBuilder> kMomentBuilders = <MomentBuilder>[
  // ── Gimnasio y cuerpo ───────────────────────────────────────────────────
  (m, r) => _e(m).fatiga(4).nota('Doble sesión. Las piernas se quejan.').texto,
  (m, r) => _e(m).fatiga(-6).nota('Sesión ligera de movilidad. El cuerpo lo agradece.').texto,
  (m, r) => _e(m).iq(1).nota('Tarde de vídeo con el coach analizando a tu división.').texto,
  (m, r) => _e(m).cardio(1).fatiga(6).nota('Series en la pista hasta vaciarte.').texto,
  (m, r) => _e(m).lucha(1).fatiga(5).nota('Rondas de lucha con el equipo de wrestling.').texto,
  (m, r) => _e(m).sumisiones(1).fatiga(4).nota('Sesión de solo grappling. Cae el gi empapado.').texto,
  (m, r) => _e(m).pegada(1).fatiga(5).nota('Mil repeticiones del mismo cruzado en el saco.').texto,
  (m, r) => _e(m).defensaDerribo(1).fatiga(4).nota('Sprawls hasta que el coach se cansa antes que tú.').texto,
  (m, r) => _e(m).potencia(1).fatiga(7).nota('Trabajo de fuerza explosiva. Mañana no te levantas.').texto,
  (m, r) => _e(m).fatiga(6).moral(-2).nota('Sparring duro. Te llevas más golpes de los que te gustaría.').texto,
  (m, r) => _e(m).fatiga(-10).moral(3).nota('Día libre de verdad. Sofá y nada más.').texto,
  (m, r) => _e(m).fatiga(8).moral(-3).nota('Noche mala. Duermes cuatro horas y entrenas igual.').texto,
  (m, r) => _e(m).disciplina(1).nota('Llegas el primero al gym toda la semana.').texto,
  (m, r) => _e(m).fatiga(-5).propension(1).nota('Sesión de fisio incluida en la cuota. Bien aprovechada.').texto,
  (m, r) => _e(m).moral(4).nota('El coach te dice delante de todos que has mejorado.').texto,
  (m, r) => _e(m).moral(-4).nota('Un chaval nuevo te aguanta el ritmo. No sienta bien.').texto,
  (m, r) => _e(m).iq(1).nota('Te quedas viendo entrenar a los veteranos. Se aprende mirando.').texto,
  (m, r) => _e(m).fatiga(5).nota('Rueda de sparring con cinco compañeros seguidos.').texto,

  // ── Dinero pequeño ──────────────────────────────────────────────────────
  (m, r) => _e(m).dinero(-60).nota('Renovación de la licencia federativa.').texto,
  (m, r) => _e(m).dinero(-90).nota('Reconocimiento médico obligatorio.').texto,
  (m, r) => _e(m).dinero(-45).nota('Guantes nuevos: los viejos ya olían a rendición.').texto,
  (m, r) => _e(m).dinero(-70).nota('Se te rompe el protector bucal en pleno sparring.').texto,
  (m, r) => _e(m).dinero(150).nota('Una tienda del barrio te compra unas fotos para su escaparate.').texto,
  (m, r) => _e(m).dinero(120).nota('Das una clase suelta a un grupo de principiantes.').texto,
  (m, r) => _e(m).dinero(-110).nota('Multa de tráfico volviendo del gym de madrugada.').texto,
  (m, r) => _e(m).dinero(140).nota('Vendes material viejo por internet.').texto,

  // ── Redes y prensa, sin decisión ────────────────────────────────────────
  (m, r) => _e(m).seguidores(2000 + r.nextInt(6) * 1000).nota('Subes un clip de sparring y funciona.').texto,
  (m, r) => _e(m).seguidores(1500).carisma(1).nota('Un perfil grande de MMA comparte una foto tuya.').texto,
  (m, r) => _e(m).seguidores(-1200).nota('Semana sin publicar nada. El algoritmo no perdona.').texto,
  (m, r) => _e(m).seguidores(3000).nota('Sales de fondo en el vídeo de otro peleador y te etiquetan.').texto,
  (m, r) => _e(m).carisma(1).nota('Una radio local te llama cinco minutos al aire.').texto,
  (m, r) => _e(m).seguidores(2500).moral(2).nota('Un comentario tuyo se hace pequeño-viral en el grupo del gym.').texto,

  // ── Vida ────────────────────────────────────────────────────────────────
  (m, r) => _e(m).moral(5).nota('Comida familiar de domingo. Desconectas dos horas.').texto,
  (m, r) => _e(m).moral(-5).nota('Discusión en casa por las horas que echas fuera.').texto,
  (m, r) => _e(m).moral(3).fatiga(-4).nota('Paseo largo sin móvil. Hacía falta.').texto,
  (m, r) => _e(m).moral(4).nota('Te reconocen en la frutería del barrio. Sonríes todo el día.').texto,
  (m, r) => _e(m).disciplina(1).moral(-2).nota('Dices que no a una cena. Otra vez.').texto,

  // ── Contextuales ────────────────────────────────────────────────────────
  (m, r) => m.injuredWeeks > 0
      ? _e(m).moral(-4).nota('Otra semana viendo entrenar a los demás desde el banquillo.').texto
      : null,
  (m, r) => m.fatigue > 70
      ? _e(m).moral(-4).nota('Estás fundido y se nota en todo lo que haces.').texto
      : null,
  (m, r) => m.fatigue < 15
      ? _e(m).moral(3).iq(1).nota('Llegas fresco a cada sesión. Así se entrena bien.').texto
      : null,
  (m, r) => m.money < 0
      ? _e(m).moral(-5).nota('Otra llamada del banco. Cuesta concentrarse.').texto
      : null,
  (m, r) => m.currentFighter.socialMediaFollowers > 200000
      ? _e(m).seguidores(4000).nota('Tu cuenta crece sola. Ya no hace falta empujar.').texto
      : null,
  (m, r) => m.scheduledFight != null
      ? _e(m).fatiga(4).moral(2).nota('Cuenta atrás para la pelea. El gym va a otra intensidad.').texto
      : null,
  // Antes salía siempre, aunque no hubiera pelea ni dieta.
  (m, r) => m.scheduledFight != null && m.weeksUntilFight() <= 12
      ? _e(m).moral(-3).nota('Cena de cumpleaños de un amigo, y tú a dieta para la pelea.').texto
      : null,
  (m, r) => m.currentFighter.age >= 34
      ? _e(m).fatiga(4).nota('Recuperarse a tu edad lleva un día más de lo que llevaba.').texto
      : null,
  // ── Más momentos (22 de noviembre de 2026) ─────────────────────────────
  (m, r) => _e(m).fatiga(5).defensaDerribo(1).nota('Mañana de wrestling contra la reja. Te duelen hasta las orejas.').texto,
  (m, r) => _e(m).iq(1).fatiga(2).nota('El coach te para el sparring para corregirte la guardia. Diez veces.').texto,
  (m, r) => _e(m).cardio(1).fatiga(7).nota('Cuestas a primera hora con el equipo. Alguien vomita; no eres tú.').texto,
  (m, r) => _e(m).fatiga(-7).moral(2).nota('Sauna y baño de hielo después del entreno. Sales nuevo.').texto,
  (m, r) => _e(m).sumisiones(1).fatiga(3).nota('Un cinturón negro de paso te enseña un detalle del triángulo que no conocías.').texto,
  (m, r) => _e(m).moral(-3).fatiga(3).nota('Te cazan con una patada en el sparring y todo el gimnasio lo ha visto.').texto,
  (m, r) => _e(m).dinero(-80).nota('Vendas, cinta y protector nuevo. El material no se paga solo.').texto,
  (m, r) => _e(m).dinero(100).nota('Un compañero te paga por llevarle la esquina en un amateur.').texto,
  (m, r) => _e(m).seguidores(1800).nota('Una foto tuya entrenando de madrugada se comparte más de lo esperado.').texto,
  (m, r) => _e(m).seguidores(-800).moral(-2).nota('Un comentario tuyo se malinterpreta. Te toca aguantar el chaparrón.').texto,
  (m, r) => _e(m).moral(4).nota('Un aficionado te para por la calle para decirte que le inspiras. No lo olvidas.').texto,
  (m, r) => _e(m).moral(3).fatiga(-3).nota('Tarde de cine con los tuyos. Dos horas sin pensar en el peso.').texto,
  (m, r) => _e(m).disciplina(1).nota('Rechazas la pizza del cumpleaños de tu sobrino. Te miran como a un extraterrestre.').texto,
  (m, r) => m.scheduledFight != null
      ? _e(m).moral(3).iq(1).nota('Ves la pelea de tu próximo rival en bucle. Ya le conoces los andares.').texto
      : null,
  (m, r) => m.scheduledFight != null && m.weeksUntilFight() <= 4
      ? _e(m).moral(-2).fatiga(2).nota('Los nervios de la semana de pelea no te dejan dormir bien.').texto
      : null,
  (m, r) => m.currentFighter.history.isNotEmpty && m.currentFighter.history.first.result == 'W'
      ? _e(m).moral(5).nota('Repasas tu última victoria en el móvil. Todavía se te pone la piel de gallina.').texto
      : null,
  (m, r) => m.currentFighter.history.isNotEmpty && m.currentFighter.history.first.result == 'L'
      ? _e(m).moral(-3).disciplina(1).nota('Ves otra vez tu última derrota. Duele, pero tomas nota.').texto
      : null,
  (m, r) => m.currentFighter.socialMediaFollowers > 100000
      ? _e(m).seguidores(3500).carisma(1).nota('Te paran tres veces en el aeropuerto para pedirte una foto.').texto
      : null,
];

/// Momento aleatorio, o null si ninguno aplica.
String? buildMoment(Manager m, Random rng) {
  final orden = List<MomentBuilder>.from(kMomentBuilders)..shuffle(rng);
  for (final b in orden) {
    final t = b(m, rng);
    if (t != null) return t;
  }
  return null;
}
