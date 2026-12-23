// Tu país: la lista del seleccionador, quién va delante de ti en tu peso, la plaza
// para Los Juegos y la bandera. La fama no cuenta aquí: se llega con podios, con
// ranking o ganando a quien quiere tu mismo sitio.
//
//   · A un continental o a un mundial van dos por país y peso. A Los Juegos, uno.
//   · La plaza llega por el mundial del año anterior, por el ranking, por el
//     continental o, a última hora, por el preolímpico.
//   · Decir que no a la lista cuesta: un año sin que te llamen.
//
// Los datos, en lib/universo.dart. (test/universo_test.dart)
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'carrera_deportes.dart';
import 'consecuencias.dart';
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'fuera_de_casa.dart';
import 'hitos.dart';
import 'manager.dart';
import 'memoria.dart';
import 'reputaciones.dart';
import 'tatami.dart';
import 'tu_gente.dart';
import 'universo.dart';
import 'vivir_del_deporte.dart';

/// Cuántos van por país y peso.
const int kVanPorPais = 2;

/// Los próximos Juegos, contando los de este año si no han pasado.
int proximosJuegos(int ano, int mes) {
  int a = max(2028, ano);
  while (!hayJuegos(a) || (a == ano && mes > kMesDeLosJuegos)) {
    a++;
  }
  return a;
}

extension Seleccion on Manager {
  bool vaConSeleccion(OrgDeporte o) => o.federativa && o.criterio == Acceso.seleccion && o.nivel.index >= NivelDeOrg.internacional.index;

  /// Este deporte tiene selección.
  bool haySeleccion(Deporte d) => orgsDe(d).any(vaConSeleccion);

  bool sonLosJuegos(OrgDeporte o) => o.esElOlimpico && hayJuegos(year) && month <= kMesDeLosJuegos;

  /// Los de tu país en tu peso, del mejor al peor.
  List<Atleta> compatriotas(Deporte d) {
    abrirLosDeportes();
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass), yo = idDe(currentFighter);
    return [for (final a in mundoDeDeportes.gente[d] ?? const <Atleta>[]) if (a.pais == paisDelJugador && a.cat == cat && a.id != yo) a]
      ..sort((a, b) => b.nivel.compareTo(a.nivel));
  }

  /// Lo que pesa el último año además de lo que vales hoy.
  double _loQueLlevas(Deporte d) {
    double p = 0;
    for (final t in fichaDe(d).titulos) {
      if (!t.torneo || mesDeHoy - t.desde > 14) continue;
      final o = orgDeDeporte(t.org);
      if (o == null || !o.federativa) continue;
      p = max(p, switch (o.nivel) { NivelDeOrg.mundial => 9.0, NivelDeOrg.internacional => 6.0, NivelDeOrg.nacional => 4.0, _ => 0.0 } - (t.puesto - 1) * 1.2);
    }
    return p;
  }

  /// En qué puesto estás en tu país (1, el primero).
  int puestoEnTuPais(Deporte d) {
    final double yo = nivelEn(d) + _loQueLlevas(d);
    return 1 + compatriotas(d).where((a) => a.nivel > yo).length;
  }

  int _castigado(Deporte d) => universo.pasado['sinLista|${d.name}'] ?? 0;

  /// Por qué no vas con tu país a [o]; null, vas (si cumples lo demás).
  String? trabaDeLaSeleccion(OrgDeporte o) {
    if (!vaConSeleccion(o)) return null;
    if (_castigado(o.deporte) > mesDeHoy) return 'Le dijiste que no al seleccionador. Hasta el año que viene no hay sitio.';
    if (sonLosJuegos(o)) return plazaPara(o.deporte) == null ? 'Sin plaza no se va a Los Juegos.' : null;
    final int p = puestoEnTuPais(o.deporte);
    if (p <= kVanPorPais) return null;
    final l = compatriotas(o.deporte);
    return 'Van dos por país, y hoy son ${l[0].nombre} y ${l[1].nombre}.';
  }

  ViaDePlaza? plazaPara(Deporte d, [int? ano]) => universo.plazas['${d.name}|${ano ?? proximosJuegos(year, month)}'];

  bool _podio(Deporte d, NivelDeOrg n, int meses, {int hasta = 3}) => fichaDe(d).titulos.any((t) =>
      t.torneo && t.puesto <= hasta && mesDeHoy - t.desde <= meses && switch (orgDeDeporte(t.org)) { final OrgDeporte o => o.federativa && o.nivel == n, _ => false });

  /// Tu sitio en el ranking del mundo, por lo que has hecho en dos años.
  int puestoEnElRanking(Deporte d) {
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass);
    final double yo = nivelEn(d) + _loQueLlevas(d) - 4;
    return 1 + (mundoDeDeportes.gente[d] ?? const <Atleta>[]).where((a) => a.cat == cat && a.nivel > yo).length;
  }

  /// Lo que hay que hacer para llegar a Los Juegos, con lo que ya tienes.
  List<Requisito> caminoALosJuegos(Deporte d) {
    final f = fichaDe(d);
    final int ano = proximosJuegos(year, month), dos = f.combates.where((c) => mesDeHoy - c.cuando <= 24).length;
    return [
      (que: 'Podio en el mundial de ${ano - 1}', tienes: f.titulos.any((t) => t.puesto <= 3 && t.desde ~/ 12 == ano - 1 && (orgDeDeporte(t.org)?.esElOlimpico ?? false))),
      (que: 'Entre los ocho primeros del ranking, con diez combates en dos años', tienes: dos >= 10 && puestoEnElRanking(d) <= 8),
      (que: 'Oro o plata en un continental o en el circuito', tienes: _podio(d, NivelDeOrg.internacional, 16, hasta: 2)),
      (que: 'Podio nacional, y ganarse el sitio en el preolímpico', tienes: _podio(d, NivelDeOrg.nacional, 24)),
    ];
  }

  /// Las medallas con tu país: oro, plata y bronce.
  List<int> get medallasConTuPais {
    final l = [0, 0, 0];
    for (final f in deportesTocados) {
      for (final t in f.titulos) {
        final o = orgDeDeporte(t.org);
        if (t.torneo && t.puesto <= 3 && o != null && o.federativa && o.nivel.index >= NivelDeOrg.internacional.index) l[t.puesto - 1]++;
      }
    }
    return l;
  }

  // ── CADA MES ──────────────────────────────────────────────────────────────

  void mesDeLaSeleccion(Random r) {
    if (isRetired || entrenando || fuera != null) return;
    for (final f in deportesTocados) {
      final Deporte d = f.deporte;
      if (f.dejado > 0 || f.total == 0 || !haySeleccion(d) || currentFighter.age < edadMinimaEn(d)) continue;
      if (month == 1) _laLista(d);
      if (disciplina(d).olimpico && hayJuegos(year) && month < kMesDeLosJuegos) _haciaLosJuegos(d, r);
    }
    if (hayJuegos(year) && month == kMesDeLosJuegos - 1) _laBandera();
  }

  /// En enero sale la lista. Solo pregunta la primera vez y cada tantos años; lo
  /// demás, por el buzón.
  void _laLista(Deporte d) {
    if (_castigado(d) > mesDeHoy || !(_podio(d, NivelDeOrg.nacional, 16) || _podio(d, NivelDeOrg.internacional, 24) || _podio(d, NivelDeOrg.mundial, 24))) return;
    final int p = puestoEnTuPais(d);
    if (p > kVanPorPais + 1) return;
    final String clave = 'lista|${d.name}';
    final int ultima = universo.pasado[clave] ?? 0;
    universo.pasado['veces|${d.name}'] = (universo.pasado['veces|${d.name}'] ?? 0) + 1;
    final bool pregunta = pendingEvent == null && scheduledFight == null && injuredWeeks == 0 && (ultima == 0 || mesDeHoy - ultima >= 36);
    if (!pregunta) {
      alBuzon('La federación', 'Estás en la lista de la selección de ${disciplina(d).nombre.toLowerCase()} para este año.', tipo: 'aviso');
      return;
    }
    universo.pasado[clave] = mesDeHoy;
    traer(_convocatoria(d, p, primera: ultima == 0));
  }

  RandomEvent _convocatoria(Deporte d, int puesto, {required bool primera}) {
    final String dep = disciplina(d).nombre.toLowerCase();
    final rival = compatriotas(d).firstOrNull;
    return RandomEvent(
      primera ? 'Tu nombre en la lista' : 'La lista, otra vez',
      '${primera ? 'La federación ha colgado la lista de la selección de $dep. Tu apellido está el ${puesto == 1 ? 'primero' : 'último'} y mal escrito.' : 'Vuelves a estar en la lista de la selección de $dep. Ya sabes lo que es: hoteles, literas y básculas.'}\n'
          'Piden el año entero: concentraciones, viajes y lo que diga el seleccionador.',
      'El año entero con la selección',
      'Este año, no',
      (m) {
        m.fichaDe(d).aprende(7);
        final String lo = m.parar(8, 'Concentración con la selección');
        m
          ..asi(Rasgo.disciplina, 4)
          ..gestoAnte(Mirada.aficion, 3)
          ..recordar(TipoDeHecho.vida, quien: [m.idDe(m.currentFighter)], importancia: 3, datos: {'que': 'seleccion', 'd': d.name});
        m.currentFighter.morale = (m.currentFighter.morale + 6).clamp(5, 100);
        return '${lo}Dieciséis días en un centro con el suelo de goma y un reloj de pared.\nEl último entrenas contra tres, uno detrás de otro. Nadie te dice si lo has hecho bien. Te dan el chándal.';
      },
      (m) {
        m.universo.pasado['sinLista|${d.name}'] = m.mesDeHoy + 12;
        m
          ..gestoAnte(Mirada.aficion, -4)
          ..gestoAnte(Mirada.promotores, 3)
          ..asi(Rasgo.ego, 2);
        return '${rival == null ? 'El hueco se queda vacío.' : 'Va ${rival.nombre}.'} El seleccionador lo anota en una libreta y cierra la libreta.\nHasta el año que viene no te vuelven a mirar.';
      },
      optionC: 'Solo los campeonatos',
      onOptionC: (m) {
        m
          ..fatigue = (m.fatigue + 12).clamp(0, 100).toDouble()
          ..gestoAnte(Mirada.entrenadores, -3);
        m.fichaDe(d).aprende(2);
        return '«Aquí no se elige», dice. Y luego: «Vale».\nLos demás cenan juntos. Tú llegas la víspera, con tu bolsa y tu entrenador.';
      },
    );
  }

  void _darPlaza(Deporte d, ViaDePlaza v) {
    universo.plazas['${d.name}|$year'] = v;
    final String dep = disciplina(d).nombre.toLowerCase();
    ponerHito(TipoHito.otro, 'Plaza para $kLosJuegos', detalle: '${disciplina(d).nombre}. ${v.texto}');
    noticia('${currentFighter.name} estará en $kLosJuegos de $year en $dep.');
    alBuzon('El comité', 'Tienes plaza para $kLosJuegos en $dep. ${v.texto}.', tipo: 'aviso', importante: true);
    currentFighter.gainFollowers(2500);
    currentFighter.morale = (currentFighter.morale + 10).clamp(5, 100);
  }

  void _haciaLosJuegos(Deporte d, Random r) {
    if (plazaPara(d, year) != null) {
      _queNoSeEscape(d);
      return;
    }
    if (_castigado(d) > mesDeHoy || suspendido(d) || puestoEnTuPais(d) > kVanPorPais + 2) return;
    final c = caminoALosJuegos(d);
    final ViaDePlaza? v = switch (month) {
      1 when c[0].tienes => ViaDePlaza.mundial,
      2 || 3 when c[1].tienes => ViaDePlaza.ranking,
      4 || 5 when c[2].tienes => ViaDePlaza.continental,
      _ => null,
    };
    if (v == null) {
      final String k = 'preolimpico|${d.name}|$year';
      if (month != 5 || !c[3].tienes || universo.pasado.containsKey(k) || pendingEvent != null || injuredWeeks > 0) return;
      universo.pasado[k] = mesDeHoy;
      traer(_preolimpico(d));
      return;
    }
    // Solo va uno: si hay otro mejor en casa, se decide entre los dos.
    final Atleta? otro = compatriotas(d).where((a) => a.nivel > nivelEn(d) - 2).firstOrNull;
    final String k = 'uno|${d.name}|$year';
    if (otro == null) return _darPlaza(d, v);
    if (universo.pasado.containsKey(k) || pendingEvent != null || injuredWeeks > 0) return;
    universo.pasado[k] = mesDeHoy;
    traer(_soloVaUno(d, v, otro));
  }

  bool suspendido(Deporte d) => (universo.sanciones[d] ?? 0) > mesDeHoy;

  /// Con plaza, el sitio en el cuadro te lo guardan: te llaman ellos.
  void _queNoSeEscape(Deporte d) {
    if (month < 4 || scheduledFight != null || injuredWeeks > 0) return;
    final o = orgsDe(d).where((o) => o.federativa && o.nivel == NivelDeOrg.mundial).firstOrNull;
    if (o == null || losDeportes.abiertas.any((s) => s.org == o.clave) || trabaPara(o) != null) return;
    queTeLlamen(o);
  }

  /// Un combate suelto que cuenta de verdad: queda en tu récord.
  bool combateDeSeleccion(Deporte d, Atleta otro, String ronda, {Random? rng}) {
    final t = CombateDeTapiz(disciplina(d), tuEnElTapiz(d), suyoEnElTapiz(otro), rng: rng ?? azarDeHistorias)..resolver();
    final bool gano = t.ganador?.id == idDe(currentFighter);
    apuntarCombate(d, CombateDeporte(cuando: mesDeHoy, cat: otro.cat, rivalId: otro.id, rival: otro.nombre, salio: gano ? Salio.gana : Salio.pierde, como: t.resumen, asalto: t.periodo, antes: t.forma == FormaDeGanar.final_, ronda: ronda));
    fatigue = (fatigue + 9).clamp(0, 100).toDouble();
    return gano;
  }

  RandomEvent _soloVaUno(Deporte d, ViaDePlaza v, Atleta otro) => RandomEvent(
        'Solo va uno',
        '${v.texto}, el país tiene plaza en tu peso. Una. Y ${otro.nombre} también la quiere: ${otro.edad(year)} años, ${otro.record}.\n'
            'El seleccionador os ha citado a los dos en su despacho. Hay dos sillas y una carpeta.',
        'Que se decida compitiendo',
        'Que decida el seleccionador',
        (m) {
          final bool g = m.combateDeSeleccion(d, otro, 'Por la plaza');
          if (g) {
            m._darPlaza(d, v);
            return 'Un martes, sin público, con la calefacción rota. Ganas.\n${otro.nombre} se queda sentado en el borde, con la toalla en la cabeza. Le das la mano y te la coge.';
          }
          m.currentFighter.morale = (m.currentFighter.morale - 12).clamp(5, 100);
          m.recordar(TipoDeHecho.vida, quien: [m.idDe(m.currentFighter)], importancia: 3, datos: {'que': 'sinPlaza', 'd': d.name});
          return 'Un martes, sin público. Pierdes.\nEn el vestuario hay un póster de $kLosJuegos. Alguien ha escrito debajo un número de teléfono.';
        },
        (m) {
          // Mira lo que has hecho y lo que vales hoy: ni tu nombre ni el suyo.
          final double yo = m.nivelEn(d) + m._loQueLlevas(d) * 0.7;
          final bool g = yo >= otro.nivel;
          if (g) {
            m._darPlaza(d, v);
            m.gestoAnte(Mirada.entrenadores, -2);
            return 'Abre la carpeta, la cierra. «Vas tú».\n${otro.nombre} pregunta por qué. No le contesta nadie. Sale sin dar portazo, que es peor.';
          }
          m.currentFighter.morale = (m.currentFighter.morale - 9).clamp(5, 100);
          return 'Abre la carpeta, la cierra. «Va ${otro.nombre}».\nTe explica las razones con un bolígrafo. Son buenas. Da igual.';
        },
        optionC: 'Dejársela a él',
        onOptionC: (m) {
          m
            ..gestoAnte(Mirada.entrenadores, 6)
            ..gestoAnte(Mirada.profesional, 5)
            ..asi(Rasgo.generosidad, 6)
            ..recordar(TipoDeHecho.ayuda, quien: [m.idDe(m.currentFighter), otro.id], importancia: 4, datos: {'que': 'plaza', 'd': d.name});
          m.universo.pasado['cedida|${d.name}'] = m.mesDeHoy;
          return '«¿Estás seguro?», pregunta el seleccionador. Lo pregunta dos veces.\n${otro.nombre} te mira como si le hubieras hablado en otro idioma. En julio lo ves por la tele, con el sonido quitado.';
        },
      );

  RandomEvent _preolimpico(Deporte d) {
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass);
    final l = [for (final a in mundoDeDeportes.gente[d] ?? const <Atleta>[]) if (a.cat == cat && a.pais != paisDelJugador) a]..sort((a, b) => b.nivel.compareTo(a.nivel));
    final rivales = [...l.skip(6).take(9)]..shuffle(azarDeHistorias);
    rivales.sort((a, b) => a.nivel.compareTo(b.nivel));
    final cuadro = [for (final i in const [1, 4, 8]) if (rivales.isNotEmpty) rivales[min(i, rivales.length - 1)]];
    return RandomEvent(
      'El último tren',
      'Queda el preolímpico. Ciento veinte personas de cuarenta países y las plazas que han sobrado.\nTres combates en un día. Con dos no basta.',
      'Ir a por la plaza',
      'Quedarse',
      (m) {
        int van = 0;
        String cayo = '';
        for (int i = 0; i < cuadro.length; i++) {
          if (m.combateDeSeleccion(d, cuadro[i], 'Preolímpico')) {
            van++;
          } else {
            cayo = cuadro[i].nombre;
            break;
          }
        }
        if (cayo.isEmpty) {
          m._darPlaza(d, ViaDePlaza.preolimpico);
          return 'Tres. El último, con los dedos vendados juntos.\nEn la grada hay un señor de tu federación con una carpeta. Está de pie encima del asiento.';
        }
        m.currentFighter.morale = (m.currentFighter.morale - 11).clamp(5, 100);
        m.recordar(TipoDeHecho.vida, quien: [m.idDe(m.currentFighter)], importancia: 3, datos: {'que': 'sinPlaza', 'd': d.name});
        return '${const ['Caes en el primero', 'Ganas uno y caes en el segundo', 'Ganas dos y caes en el último'][van.clamp(0, 2)]}, ante $cayo.\nEl autobús del aeropuerto es el mismo que a la ida. Nadie se sienta en los mismos sitios.';
      },
      (m) {
        m.fatigue = max(0, m.fatigue - 20);
        m.gestoAnte(Mirada.aficion, -2);
        return 'Ese fin de semana duermes hasta tarde.\nEl lunes salen los nombres. Los lees dos veces, por si acaso.';
      },
    );
  }

  /// Quién lleva la bandera: con plaza, años y algo ganado para tu país.
  void _laBandera() {
    if (universo.bandera.contains(year) || universo.pasado.containsKey('bandera|$year') || pendingEvent != null) return;
    final f = deportesTocados.where((f) => plazaPara(f.deporte, year) != null).firstOrNull;
    if (f == null || currentFighter.age < 22) return;
    final m = medallasConTuPais;
    final int cuenta = m[0] * 3 + m[1] * 2 + m[2] + f.titulos.where((t) => t.juegos).length * 5;
    if (cuenta < 7) return;
    universo.pasado['bandera|$year'] = mesDeHoy;
    traer(RandomEvent(
      'La bandera',
      'Te llama el presidente del comité. Quieren que lleves la bandera de tu país en la inauguración de $kLosJuegos.\nSon cinco horas de pie. Compites a la mañana siguiente.',
      'Llevar la bandera',
      'Que la lleve otro',
      (m) {
        m.universo
          ..bandera.add(m.year)
          ..honores.add(Honor('bandera.${m.year}', TipoDeHonor.pais, 'Abanderado en $kLosJuegos', quien: 'El comité', motivo: 'Por lo que has ganado para tu país', cuando: m.mesDeHoy));
        m
          ..fatigue = (m.fatigue + 14).clamp(0, 100).toDouble()
          ..ponerHito(TipoHito.vida, 'Llevas la bandera en $kLosJuegos')
          ..recordar(TipoDeHecho.honor, quien: [m.idDe(m.currentFighter)], importancia: 5, datos: {'que': 'honor', 't': 'Abanderado en $kLosJuegos'})
          ..noticia('${m.currentFighter.name} llevará la bandera en la inauguración de $kLosJuegos.');
        m.currentFighter.gainFollowers(max(8000, m.currentFighter.socialMediaFollowers ~/ 12));
        m.currentFighter.morale = (m.currentFighter.morale + 12).clamp(5, 100);
        return 'Pesa menos de lo que parece. En el túnel huele a pintura.\nCuando sales, el ruido te empuja hacia atrás. Te duelen los pies hasta el miércoles.';
      },
      (m) {
        m
          ..gestoAnte(Mirada.entrenadores, 4)
          ..gestoAnte(Mirada.aficion, -3)
          ..asi(Rasgo.disciplina, 4);
        return 'Lo ves desde la cama de la villa, con las piernas en alto.\nLa lleva una regatista. Llora un poco. Apagas a las once.';
      },
    ));
  }
}
