// Lo que se lee en las historias de lib/historias.dart, salvo los reencuentros
// (están en Manager, sección "LAS HISTORIAS"). Para cada una: a quién le puede
// pasar hoy, qué te dicen, qué puedes hacer y qué viene después.
//
//   · Nada se inventa: la racha, el récord, la liga y si ganó o perdió desde que
//     hablasteis salen del mundo. Si aún no ha peleado, la historia espera.
//   · Cada etapa espera tu decisión; la siguiente llega semanas después.
//   · Lo que haces queda en el archivo, y cuenta la próxima vez con esa persona.
//   · Una frase por línea ('\n'): cada una se traduce entera.
//
// Sin interfaz (test/historias_escenas_test.dart).
import 'promotoras_de_la_partida.dart';
import 'dart:math';

import 'archivo.dart';
import 'cercanos.dart';
import 'cercanos_nombres.dart' show nombresDeCasa;
import 'consecuencias.dart';
import 'gym.dart';
import 'catalogo.dart' show esquinaGuardada;
import 'shop.dart';
import 'peso.dart' show categoriaVecina;
import 'negociacion.dart' show redondearDinero;
import 'sede.dart' show Sede, sedesDelMundo;
import 'tecnico.dart' show Tecnico;
import 'tecnicos_de_la_partida.dart';
import 'traduccion/traducir.dart';
import 'hitos.dart' show TipoHito;
import 'reputaciones.dart';
import 'realismo_de_la_partida.dart';
import 'separacion.dart';
import 'tu_gente.dart';
import 'vivir_del_deporte.dart';
import 'realismo_config.dart' show Sistema;
import 'vida.dart' show Custodia, EstadoSentimental, Regimen, kConfianzaDeSiempre, kNombresDeHijo;
import 'caracter.dart';
import 'fighter.dart';
import 'historias.dart';
import 'fuera_de_casa.dart';
import 'manager.dart';
import 'memoria.dart';
import 'random_events.dart' show Efecto, enDolares;
import 'world_sim.dart' show ligaDeEtiqueta, nivelDe;
import 'league.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_del_mundo.dart';
import 'metas_de_la_gente.dart';
import 'historia_de_la_partida.dart';
import 'idas_y_vueltas.dart';
import 'reportajes.dart';
import 'vitrina.dart' show TipoDePieza;
import 'deportes_de_la_partida.dart';

part 'historias_de_casa.dart';
part 'historias_del_oficio.dart';
part 'historias_del_camino.dart';
part 'historias_de_la_carrera.dart';
part 'historias_de_la_carrera_dos.dart';
part 'historias_de_las_montanas.dart';
part 'historias_que_vuelven.dart';
part 'historias_de_metas.dart';
part 'historias_con_nombre.dart';
part 'historias_de_la_vida.dart';
part 'historias_a_la_larga.dart';
part 'historias_del_techo.dart';

/// Lo que se espera a que el otro pelee, en avances: después, la historia se
/// cierra sola (90 son seis meses).
const int kEsperaDeHistoria = 90;

/// Las que valen para quien vive de otro deporte: lo de casa y lo tuyo.
const Set<TipoDeHistoria> kHistoriasDeCualquiera = {
  TipoDeHistoria.hospital, TipoDeHistoria.negocioAMedias, TipoDeHistoria.exclusiva, TipoDeHistoria.coartada, TipoDeHistoria.otraCiudad, TipoDeHistoria.enElColegio,
  TipoDeHistoria.amigoEnElEquipo, TipoDeHistoria.vivirSolo, TipoDeHistoria.crisis, TipoDeHistoria.trasLaRuptura, TipoDeHistoria.deudaDeCasa, TipoDeHistoria.elSofa,
  TipoDeHistoria.videoViejo, TipoDeHistoria.accidente, TipoDeHistoria.telefono, TipoDeHistoria.unPerro, TipoDeHistoria.laParte, TipoDeHistoria.seLeOlvida, TipoDeHistoria.prestamo,
  TipoDeHistoria.laCustodia, TipoDeHistoria.losPapeles, TipoDeHistoria.sinNomina, TipoDeHistoria.seMudaCon, TipoDeHistoria.elOtro, TipoDeHistoria.elEmbargo, TipoDeHistoria.vivirContigo,
  TipoDeHistoria.laExEnferma, TipoDeHistoria.donante, TipoDeHistoria.elSobrino, TipoDeHistoria.noLlega, TipoDeHistoria.dejaElInstituto, TipoDeHistoria.entranEnCasa,
  TipoDeHistoria.elLibro, TipoDeHistoria.losInsultos, TipoDeHistoria.tuCaraFalsa,
  TipoDeHistoria.medioHermano, TipoDeHistoria.laCasaDelPueblo, TipoDeHistoria.unaCamaDeMas, TipoDeHistoria.noOye, TipoDeHistoria.elQueSeFue,
  TipoDeHistoria.novecientosKm, TipoDeHistoria.cierraLaFabrica,
};

extension EscenasDeHistoria on Manager {
  int get _mesDeHoy => year * 12 + min<int>(month, 12) - 1;

  // ── A quién le puede pasar ────────────────────────────────────────────────

  /// Si lo de [t] puede pasar hoy: no estás en otro sitio, y si es en el
  /// tatami, tampoco de baja.
  bool cabeHoy(TipoDeHistoria t) {
    if (!peleasTu) return true;
    if (fuera != null) return false;
    if (parado?.lejos ?? false) return false;
    // Con los de casa a un vuelo, lo que pasa allí pasa sin ti.
    if (vivesEnOtroPais && (t.deCasa || t.deTuGimnasio) && !t.deFuera) return false;
    return !t.enElTatami || (!estasFuera && injuredWeeks == 0 && parado == null);
  }

  /// Con quién podría empezar hoy una historia de [t], y el hecho del que sale
  /// (null: aún no hay ninguno, da el paso ahora). Null si hoy no encaja.
  (Fighter?, int, Hecho?)? candidatoPara(TipoDeHistoria t) {
    if (t.soloPeleando && (!peleasTu || !isProfessional)) return null;
    if (viveDeOtroDeporte && !kHistoriasDeCualquiera.contains(t)) return null;
    if (!cabeHoy(t) || (t.ocupaTusNoches && historias.abiertas.any((h) => h.tipo.ocupaTusNoches))) return null;
    if (t.delTecho) return _candidatoDelTecho(t);
    if (t.aLaLarga) return _candidatoALaLarga(t);
    if (t.deLaVida) return _candidatoDeLaVida(t);
    if (t.deLaCarrera) return _candidatoDeLaCarrera(t);
    if (t.nueva) return _candidatoDelOficio(t);
    if (t.deCasa) return _candidatoDeCasa(t);
    // Con solo tus negocios no hay gimnasio en el que pase lo demás.
    if (isRetired && !entrenando && t != TipoDeHistoria.prestamo) return null;
    final Random r = azarDeHistorias;
    bool libre(int id) => id > 0 && id != tuId && historias.puedeEmpezar(id, _mesDeHoy, tipo: t);
    bool vale(Fighter f) =>
        !identical(f, currentFighter) && f.name != scheduledFight?.opponent.name && libre(idDe(f));
    (Fighter?, int, Hecho?)? uno(List<Fighter> l, [Hecho? Function(Fighter)? origen]) {
      if (l.isEmpty) return null;
      final Fighter f = l[r.nextInt(l.length)];
      return (f, idDe(f), origen?.call(f));
    }

    final Hecho? ultima = archivo.de(tuId).where((h) => h.tipo == TipoDeHecho.pelea).lastOrNull;
    final int hace = ultima == null ? 999 : _mesDeHoy - ultima.cuando;
    final bool ganaste = ultima != null && !ultima.datos.containsKey('r') && ultima.quien.first == _quienPelea(ultima);
    Hecho? vuestraPelea(int id) =>
        archivo.entre(tuId, id).where((h) => h.tipo == TipoDeHecho.pelea && h.quien.indexOf(id) < 2).lastOrNull;

    switch (t) {
      case TipoDeHistoria.viejoRival || TipoDeHistoria.viejoCompanero:
        return null;

      case TipoDeHistoria.campamento:
        if (!ganaste || hace > 8 || fatigue > 55 || (scheduledFight != null && weeksUntilFight() < 14)) return null;
        final int nivel = currentLeague?.prestige ?? 0;
        return uno([
          for (final f in mundo)
            if (f.weightClass == currentFighter.weightClass &&
                f.rank >= 0 &&
                f.rank <= 15 &&
                (_ligaDe(f)?.prestige ?? 0) >= max(20, nivel) &&
                !companeros.contains(f.name) &&
                !ultima.quien.contains(f.id) &&
                vale(f))
              f,
        ], (_) => ultima);

      case TipoDeHistoria.malaRacha:
        return uno([for (final f in equipo) if (derrotasSeguidas(f) >= 2 && vale(f)) f]);

      case TipoDeHistoria.prestamo:
        if (money < 30000) return null;
        final List<(int, Hecho)> gente = [];
        for (final id in {for (final h in archivo.de(tuId)) ...h.quien}) {
          if (!libre(id) || nombreDeId(id).isEmpty || nombreDeId(id) == scheduledFight?.opponent.name) continue;
          final Relacion2 x = _comoOsLlevais(id);
          if (x.confianza >= 52 && x.rivalidad < 40) gente.add((id, archivo.entre(tuId, id).last));
        }
        if (gente.isEmpty) return null;
        final (int id, Hecho h) = gente[r.nextInt(gente.length)];
        return (persona(id), id, h);

      case TipoDeHistoria.despedida:
        for (final h in archivo.de(tuId).reversed) {
          if (h.tipo != TipoDeHecho.pelea) continue;
          for (final id in h.quien) {
            if (!libre(id) || persona(id) != null || (archivo.fichas[id]?.fin ?? 0) == 0) continue;
            final Hecho? adios = archivo.de(id).where((x) => x.tipo == TipoDeHecho.retirada).lastOrNull;
            if (adios != null && _mesDeHoy - adios.cuando <= 5) return (null, id, h);
          }
        }
        return null;

      case TipoDeHistoria.revancha:
        if (rivalPedido != null || scheduledFight != null) return null;
        return uno([
          for (final f in mundo)
            if (f.weightClass == currentFighter.weightClass &&
                f.id > 0 &&
                _ligaDe(f)?.acronym == currentLeague?.acronym &&
                archivo.entre(tuId, f.id).isNotEmpty &&
                vale(f))
              if (vuestraPelea(f.id) case final Hecho h
                  when h.quien.first == f.id &&
                      !h.datos.containsKey('r') &&
                      _mesDeHoy - h.cuando >= 5 &&
                      _mesDeHoy - h.cuando <= 36)
                f,
        ], (f) => vuestraPelea(f.id));

      case TipoDeHistoria.chaval:
        if (!ganaste || hace > 10) return null;
        return uno([
          for (final f in mundo)
            if (f.age <= 22 &&
                f.pais == paisDelJugador &&
                f.wins + f.losses >= 1 &&
                f.wins + f.losses <= 6 &&
                f.wins >= f.losses &&
                !companeros.contains(f.name) &&
                vale(f))
              f,
        ], (_) => ultima);

      case TipoDeHistoria.trasElKo:
        if (!ganaste || hace > 3 || !isKoMethod('${ultima.datos['m'] ?? ''}')) return null;
        final Fighter? f = persona(ultima.quien[1]);
        return f == null || !vale(f) ? null : (f, idDe(f), ultima);

      case TipoDeHistoria.charla:
        return uno([
          for (final n in calorDeRivalidad.keys)
            if (calorCon(n) >= 25)
              if (delMundo(n) case final Fighter f when vale(f) && vuestraPelea(idDe(f)) != null) f,
        ], (f) => vuestraPelea(idDe(f)));

      case TipoDeHistoria.favor:
        final ScheduledFight? sf = scheduledFight;
        if (sf == null || sf.isKotsFight || weeksUntilFight() < 6) return null;
        final Fighter? el = delMundo(sf.opponent.name);
        if (el == null) return null;
        return uno([
          for (final h in el.history)
            if (h.ano > 0 && (h.result == 'W' || h.result == 'L'))
              if (delMundo(h.opponentName) case final Fighter f
                  when vale(f) &&
                      f.name != currentFighter.name &&
                      (companeros.contains(f.name) || _comoOsLlevais(idDe(f)).respeto >= 58))
                f,
        ]);

      case TipoDeHistoria.pacto:
        return uno([
          for (final f in equipo)
            if (f.weightClass == currentFighter.weightClass &&
                _ligaDe(f)?.acronym == currentLeague?.acronym &&
                currentLeague != null &&
                vale(f))
              f,
        ]);

      default:
        return null;
    }
  }

  /// Empieza una historia de [t] si hoy encaja con alguien.
  bool empezarHistoria(TipoDeHistoria t) {
    final c = candidatoPara(t);
    if (c == null) return false;
    final (Fighter? f, int id, Hecho? de) = c;
    final Hecho? origen = de ??
        recordar(TipoDeHecho.contacto, quien: [f ?? id, tuId], importancia: 3, datos: {'que': t.name});
    if (origen == null) return false;
    final Historia h = Historia(t, id, origen.id, toca: currentAbsWeek);
    historias.empezar(h, _mesDeHoy);
    contarHistoria(h);
    return true;
  }

  // ── Lo que se lee en cada etapa ───────────────────────────────────────────

  /// La escena que toca, o null si aún hay que esperar o ya no tiene sentido
  /// (entonces la historia queda cerrada).
  RandomEvent? escenaDe(Historia h, String el, Hecho origen) {
    if (h.tipo.soloPeleando && !peleasTu) return _cerrar(h);
    // Lo que se empezó en la jaula no sigue mientras vives de otro deporte
    // (en el boxeo no se aprende a no caerte): espera a que vuelvas, o se cierra.
    if (h.tipo.deLaCarrera && viveDeOtroDeporte && !kHistoriasDeCualquiera.contains(h.tipo)) return _espera(h, 8);
    if (h.tipo.delTecho) return _escenaDelTecho(h, el);
    if (h.tipo.aLaLarga) return _escenaALaLarga(h, el);
    if (h.tipo.deLaVida) return _escenaDeLaVida(h, el);
    if (h.tipo.deLaCarrera) return _escenaDeLaCarrera(h, el);
    if (h.tipo.delCamino) return _escenaDelCamino(h, el);
    if (h.tipo.nueva) return _escenaDelOficio(h, el);
    if (h.tipo.deCasa) return _escenaDeCasa(h, el);
    if (scheduledFight?.opponent.name == el) {
      // Lo que tengáis que deciros, en la jaula. Una deuda espera a después.
      return h.tipo == TipoDeHistoria.prestamo ? _espera(h, max<int>(0, weeksUntilFight()) + 4) : _cerrar(h);
    }
    final bool primera = h.etapa == Etapa.encuentro;
    return switch (h.tipo) {
      TipoDeHistoria.viejoRival || TipoDeHistoria.viejoCompanero => null,
      TipoDeHistoria.campamento => primera ? _campamento(h, el, origen) : _campamentoDespues(h, el),
      TipoDeHistoria.malaRacha => primera ? _malaRacha(h, el) : _malaRachaDespues(h, el),
      TipoDeHistoria.prestamo => primera ? _prestamo(h, el) : _prestamoDespues(h, el),
      TipoDeHistoria.despedida => primera ? _despedida(h, el, origen) : _despedidaDespues(h, el),
      TipoDeHistoria.revancha => primera ? _revancha(h, el) : _revanchaDespues(h, el),
      TipoDeHistoria.chaval => primera ? _chaval(h, el) : _chavalDespues(h, el),
      TipoDeHistoria.trasElKo => primera ? _trasElKo(h, el) : _trasElKoDespues(h, el),
      TipoDeHistoria.charla => primera ? _charla(h, el) : _charlaDespues(h, el),
      TipoDeHistoria.favor => primera ? _favor(h, el) : _favorDespues(h, el),
      TipoDeHistoria.pacto => primera ? _pacto(h, el) : _pactoDespues(h, el),
      _ => null,
    };
  }

  // Te llaman para entrenar.
  RandomEvent? _campamento(Historia h, String el, Hecho origen) {
    final String z = nombreDeId(origen.quien.length > 1 ? origen.quien[1] : 0);
    if (z.isEmpty) return _cerrar(h);
    final int pago = _pago(0.01, 50, 750);
    return RandomEvent(
      '$el te quiere en su campamento',
      '$el te vio ganar a $z.\n'
          'Prepara su próxima pelea y busca a alguien con tu estilo para ocho días de sparring.\n'
          'Paga ${enDolares(pago)} al día. No entrenarás lo tuyo hasta volver, y te puedes lesionar.',
      'Hacer la maleta',
      'Quedarte en casa',
      (m) {
        m._gesto(h, TipoDeHecho.ayuda);
        m._sigue(h, 8, 8, {'fue': 1});
        m.irDeSparring(h.quien, sesiones: 4, pago: pago * 2);
        return 'Billete, bolsa y protector. Mañana a primera hora te esperan en su jaula.';
      },
      (m) {
        if (m.personalidad(h.quien)[Rasgo.ego] >= 55) {
          m._sigue(h, 8, 8, {'fue': 0});
        } else {
          m.acabarHistoria(h, Desenlace.pasado);
        }
        return 'Le dices que no puedes. Buscará a otra persona.\n${Efecto(m).fatiga(-4).deHoy}';
      },
    );
  }

  RandomEvent? _campamentoDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    if (h.datos['fue'] == 0) {
      return RandomEvent(
        '$el habla de ti',
        '$el cuenta en una entrevista que te llamó para su campamento y no quisiste ir.\n'
            'Lo dice sonriendo, pero lo dice.',
        'Dar tu versión',
        'Dejarlo pasar',
        (m) {
          m.calentar(el, 10);
          m.acabarHistoria(h, Desenlace.distancia);
          return 'Contestas en redes y la gente se divide.\n${Efecto(m).seguidores(3500).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.pasado);
          return 'En dos días nadie se acuerda.\n${Efecto(m).disciplina(1).deHoy}';
        },
      );
    }
    final Personalidad p = personalidad(h.quien);
    final bool mismoSitio =
        f.weightClass == currentFighter.weightClass && _ligaDe(f)?.acronym == currentLeague?.acronym;
    if (mismoSitio && p[Rasgo.ambicion] + p[Rasgo.ego] - p[Rasgo.lealtad] >= 60) {
      return RandomEvent(
        '$el te quiere enfrente',
        'Le ha bastado una semana entrenando contigo.\n'
            '$el dice en un programa que ya sabe cómo ganarte y pide la pelea.',
        'Aceptar el reto',
        'Contar cómo fueron los asaltos',
        (m) {
          final String queda = m.pactarPelea(el);
          m.calentar(el, 20);
          m.acabarHistoria(h, Desenlace.reavivada);
          m.addSocialNews('$el y ${m.currentFighter.name} entrenaron juntos. Ahora quieren pelear.');
          return 'Le dices a la promotora que adelante.\n$queda\n'
              '${Efecto(m).seguidores(6000).deHoy}';
        },
        (m) {
          m.calentar(el, 10);
          m.acabarHistoria(h, Desenlace.distancia);
          return 'Cuentas quién acabó buscando aire. No le hace ninguna gracia.\n'
              '${Efecto(m).carisma(1).seguidores(2500).deHoy}';
        },
      );
    }
    final FightRecord? r = _haPeleado(f, h);
    if (r == null) return _espera(h);
    if (r.result == 'W') {
      return RandomEvent(
        '$el se acuerda de ti',
        '$el ha ganado a ${r.opponentName}.\nEn la entrevista ha dicho que la pelea se ganó en el campamento, contigo.',
        'Pedirle que venga al tuyo',
        'Felicitarle y ya está',
        (m) {
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Te devuelve la semana, y sin cobrar.\n${Efecto(m).iq(1).moral(5).fatiga(6).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Comparte tu mensaje con todos sus seguidores.\n${Efecto(m).seguidores(4000).deHoy}';
        },
      );
    }
    return RandomEvent(
      'La derrota de $el',
      '$el no ha podido con ${r.opponentName}.\nEn su equipo se preguntan si llegó con demasiados asaltos encima.',
      'Llamarle',
      'No meterte',
      (m) {
        m.acabarHistoria(h, Desenlace.respeto);
        return 'Te da las gracias. Hoy no le ha llamado casi nadie.\n${Efecto(m).moral(4).deHoy}';
      },
      (m) {
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Es cosa de su equipo. Tú sigues con lo tuyo.\n${Efecto(m).disciplina(1).deHoy}';
      },
    );
  }

  // Alguien de tu gimnasio no levanta cabeza.
  RandomEvent? _malaRacha(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    final int n = derrotasSeguidas(f);
    if (n < 2) return _cerrar(h);
    return RandomEvent(
      '$el no levanta cabeza',
      'Lleva $n derrotas seguidas, la última contra ${f.history.first.opponentName}.\n'
          'Esta semana $el entrena en una esquina del gimnasio y casi no habla.',
      'Quedarte después de entrenar',
      'Darle espacio',
      (m) {
        // La ayuda es de verdad: llega algo mejor a la próxima.
        f.fightIq = min(99, f.fightIq + 2);
        f.morale = (f.morale + 10).clamp(0, 100);
        m._gesto(h, TipoDeHecho.ayuda);
        m._sigue(h, 10, 8, {'fue': 1});
        return 'Una hora más cada tarde, trabajando lo que falla. No lo dice, pero lo agradece.\n'
            '${Efecto(m).fatiga(8).disciplina(1).deHoy}';
      },
      (m) {
        m._sigue(h, 10, 8, {'fue': 0});
        return 'Cada cual lleva estas cosas a su manera.';
      },
    );
  }

  RandomEvent? _malaRachaDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    final bool ayudaste = h.datos['fue'] == 1;
    if (f == null) {
      return RandomEvent(
        'El mensaje de $el',
        '$el deja las peleas.\nTe escribe antes de contarlo en público.',
        'Organizarle una despedida en el gimnasio',
        'Desearle suerte',
        (m) {
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Tortilla, fotos viejas y algún discurso. No falta nadie.\n${Efecto(m).dinero(-300).moral(7).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Te contesta con un abrazo por escrito.';
        },
      );
    }
    // Se cambió de gimnasio: solo sigue si le echaste una mano.
    if (!ayudaste && !companeros.contains(f.name)) return _cerrar(h);
    final FightRecord? r = _haPeleado(f, h);
    if (r == null) return _espera(h);
    if (r.result == 'W') {
      return RandomEvent(
        '$el vuelve a ganar',
        ayudaste
            ? '$el ha ganado a ${r.opponentName} y rompe la mala racha.\nBaja de la jaula y lo primero que hace es buscarte.'
            : '$el ha ganado a ${r.opponentName} y rompe la mala racha.\nEn el gimnasio te saluda y sigue de largo.',
        ayudaste ? 'Celebrarlo por todo lo alto' : 'Reconocer que no estuviste',
        ayudaste ? 'Decirle que el mérito es suyo' : 'Felicitarle sin más',
        (m) {
          m.acabarHistoria(h, ayudaste ? Desenlace.amistad : Desenlace.respeto);
          return ayudaste
              ? 'La noche se alarga. Hacía falta.\n${Efecto(m).moral(9).fatiga(4).deHoy}'
              : 'Te mira, asiente y te pasa las guantillas. Asunto cerrado.\n${Efecto(m).moral(3).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, ayudaste ? Desenlace.respeto : Desenlace.pasado);
          return ayudaste
              ? 'Se le ilumina la cara. El lunes es quien abre el gimnasio.\n${Efecto(m).moral(4).disciplina(1).deHoy}'
              : 'Un «gracias» y poco más.';
        },
      );
    }
    return RandomEvent(
      'Otra derrota de $el',
      '$el ha vuelto a caer, esta vez contra ${r.opponentName}.\nTe pregunta si tiene sentido seguir.',
      'Decirle que siga',
      'Pedirle que lo piense bien',
      (m) {
        f.morale = (f.morale + 15).clamp(0, 100);
        m.acabarHistoria(h, Desenlace.amistad);
        return 'Se queda pensando. Al día siguiente llega antes que nadie.\n${Efecto(m).moral(3).deHoy}';
      },
      (m) {
        m.acabarHistoria(h, Desenlace.respeto);
        return 'No era lo que quería oír, pero sabe que se lo dices de frente.\n${Efecto(m).disciplina(1).deHoy}';
      },
    );
  }

  // Alguien de confianza te pide dinero.
  RandomEvent? _prestamo(Historia h, String el) {
    final int c = h.datos['c'] ??= ((money * 0.04).clamp(1000, 25000) / 500).round() * 500;
    return RandomEvent(
      '$el te pide dinero',
      '$el pasa por un mal momento y le cuesta decírtelo.\nNecesita ${enDolares(c)} y promete devolvértelos en unos meses.',
      'Dejárselo',
      'Decirle que no',
      (m) {
        if (m.money < c) {
          m.acabarHistoria(h, Desenlace.pasado);
          return 'Miras la cuenta y no te llega. Se lo dices tal cual y lo entiende.';
        }
        final Personalidad p = m.personalidad(h.quien);
        final double paga = 0.05 + (p[Rasgo.responsabilidad] + p[Rasgo.lealtad]) / 160;
        m._gesto(h, TipoDeHecho.ayuda);
        m._sigue(h, 45, 30, {'fue': 1, 'paga': m.azarDeHistorias.nextDouble() < paga.clamp(0.15, 0.9) ? 1 : 0});
        return 'Se lo mandas esa misma tarde. No hacéis papeles.\n${Efecto(m).dinero(-c).deHoy}';
      },
      (m) {
        m.acabarHistoria(h, Desenlace.distancia);
        return 'Dice que lo entiende. La conversación se acaba pronto.';
      },
    );
  }

  RandomEvent? _prestamoDespues(Historia h, String el) {
    final int c = h.datos['c'] ?? 1000;
    if (h.datos['paga'] == 1) {
      return RandomEvent(
        '$el cumple su palabra',
        'Te espera a la salida del gimnasio con un sobre.\nDentro están los ${enDolares(c)} que le dejaste.',
        'Coger el sobre',
        'Decirle que se lo quede',
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Os dais la mano. Las cuentas, claras.\n${Efecto(m).dinero(c).deHoy}';
        },
        (m) {
          m._gesto(h, TipoDeHecho.ayuda);
          m.acabarHistoria(h, Desenlace.amistad);
          return 'No sabe qué decir. Eso no se le olvida.\n${Efecto(m).moral(10).deHoy}';
        },
      );
    }
    return RandomEvent(
      '$el no da señales',
      'El plazo ya pasó y los ${enDolares(c)} no han vuelto.\n$el ha dejado de contestar a tus mensajes.',
      'Reclamárselo',
      'Darlo por perdido',
      (m) {
        m.acabarHistoria(h, Desenlace.distancia);
        if (m.azarDeHistorias.nextInt(100) < 45) {
          return 'Discutís. Te devuelve la mitad y te bloquea en todas partes.\n'
              '${Efecto(m).dinero(c ~/ 2).moral(-3).deHoy}';
        }
        return 'Promete que el mes que viene. Los dos sabéis que no.\n${Efecto(m).moral(-5).deHoy}';
      },
      (m) {
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Dinero que se va, lección que se queda.\n${Efecto(m).disciplina(1).deHoy}';
      },
    );
  }

  // Un antiguo rival cuelga los guantes.
  RandomEvent? _despedida(Historia h, String el, Hecho origen) {
    final int ano = origen.ano;
    final String que = origen.datos.containsKey('r')
        ? 'En $ano peleasteis y nadie ganó.'
        : origen.quien.first == h.quien
            ? 'En $ano te ganó.'
            : 'En $ano le ganaste.';
    return RandomEvent(
      'La despedida de $el',
      '$el deja las peleas y reúne en una cena a los rivales que le marcaron.\n$que\nQuiere que vayas.',
      'Ir y decir unas palabras',
      'Mandar un mensaje',
      (m) {
        m._gesto(h, TipoDeHecho.respeto);
        m._sigue(h, 20, 15, {'fue': 1});
        return 'Cuentas aquella noche desde tu lado. Se ríe todo el salón.\n'
            '${Efecto(m).moral(6).seguidores(2500).deHoy}';
      },
      (m) {
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Lo leen en voz alta entre los demás. Aplauso corto.';
      },
    );
  }

  RandomEvent? _despedidaDespues(Historia h, String el) => RandomEvent(
        '$el echa de menos el gimnasio',
        'Lleva unas semanas sin peleas y no sabe qué hacer con las mañanas.\n'
            '$el se ofrece a venir unos días y contarte lo que vio cuando te tuvo delante.',
        'Que venga',
        'Invitarle a tu próxima pelea',
        (m) {
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Te enseña dos manías que tienes y no veías.\n${Efecto(m).iq(1).defensaDerribo(1).fatiga(5).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Le guardas un sitio en primera fila.\n${Efecto(m).moral(5).deHoy}';
        },
      );

  // Quien te ganó presume de ello.
  RandomEvent? _revancha(Historia h, String el) => RandomEvent(
        '$el presume de aquella noche',
        'Le preguntan por la mejor victoria de su carrera.\n$el no lo duda: la que consiguió contra ti.',
        'Pedir la revancha en público',
        'Callar y entrenar',
        (m) {
          m._gesto(h, TipoDeHecho.provocacion);
          m.calentar(el, 12);
          m._sigue(h, 4, 5, {'fue': 1});
          m.addSocialNews('${m.currentFighter.name} quiere la revancha con $el y lo dice delante de todos.');
          return 'Lo dices claro y mirando a cámara. Ahora le toca contestar.\n${Efecto(m).seguidores(4000).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.pasado);
          return 'Pegas la frase en la taquilla. Cada mañana la lees.\n${Efecto(m).disciplina(2).fatiga(3).deHoy}';
        },
      );

  RandomEvent? _revanchaDespues(Historia h, String el) {
    final Manager m0 = this;
    if (h.datos['fue'] == 3) return _revanchaTarde(h, el);
    final Fighter? rival = persona(h.quien);
    if (rival == null || scheduledFight != null) return _cerrar(h);
    // Si ya no estáis en la misma promotora y el mismo peso, no hay a quién decir que sí.
    if (currentLeague != null && (_ligaDe(rival)?.acronym != currentLeague!.acronym || rival.weightClass != currentFighter.weightClass)) return _cerrar(h);
    final Personalidad p = personalidad(h.quien);
    final double acepta = 0.5 + (p[Rasgo.ego] + p[Rasgo.competitividad] - 2 * p[Rasgo.prudencia]) / 200;
    if (suerteFija(h.quien, h.origen) < acepta.clamp(0.15, 0.85)) {
      return RandomEvent(
        '$el te contesta',
        'Dice que cuando quieras y donde quieras.\nLa promotora ya ha llamado para ver si va en serio.',
        'Decir que sí',
        'Esperar a estar mejor',
        (m) {
          final String queda = m.pactarPelea(el);
          m.acabarHistoria(h, Desenlace.reavivada);
          return '$queda\n${Efecto(m).moral(6).deHoy}';
        },
        (m) {
          m._sigue(h, 45, 25, {'fue': 3});
          return 'Llegará. Prefieres que sea con todo a favor.\n${_deja(m, disciplina: 1, ritmo: 9, meses: 5, porque: 'Preparar la revancha')}';
        },
        optionC: m0._puedesPelear ? 'Solo si pagan el doble' : null,
        onOptionC: !m0._puedesPelear
            ? null
            : (m) {
                final Fighter? f = m.persona(h.quien);
                final bool misma = f != null && m._ligaDe(f)?.acronym == m.currentLeague?.acronym && f.weightClass == m.currentFighter.weightClass && f.rank != 0;
                if (misma && m.azarDeHistorias.nextInt(100) < 42) {
                  m.firmarPelea(f, avances: 24, por: 2);
                  m.acabarHistoria(h, Desenlace.reavivada);
                  return 'Se miran, suman y firman. La revancha es tuya y vale el doble.\n${Efecto(m).moral(8).deHoy}';
                }
                m.calentar(el, 8);
                m.acabarHistoria(h, Desenlace.distancia);
                return 'La promotora cuelga y se busca a otro. Sin revancha.\n${Efecto(m).promotora(-8).deHoy}';
              },
      );
    }
    return RandomEvent(
      '$el no quiere revancha',
      'Dice que ya te ganó y que no mira atrás.\nSu equipo pide que le dejes en paz.',
      'Insistir',
      'Pasar página',
      (m) {
        m.calentar(el, 10);
        if (m.azarDeHistorias.nextInt(100) < 35) {
          m.rivalPedido = el;
          m.acabarHistoria(h, Desenlace.reavivada);
          return 'Tanto insistes que la promotora se interesa. Habrá que ver la próxima oferta.\n'
              '${Efecto(m).seguidores(3000).deHoy}';
        }
        m.acabarHistoria(h, Desenlace.distancia);
        return 'Silencio. La gente empieza a cansarse del tema.\n${Efecto(m).seguidores(1000).moral(-3).deHoy}';
      },
      (m) {
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Quitas la frase de la taquilla. Hay más rivales.\n${Efecto(m).moral(5).deHoy}';
      },
    );
  }

  // Esperaste. Él no.
  RandomEvent? _revanchaTarde(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (scheduledFight != null) return _espera(h, max<int>(0, weeksUntilFight()) + 4);
    final bool misma = f != null && f.weightClass == currentFighter.weightClass && _ligaDe(f)?.acronym == currentLeague?.acronym;
    if (!misma || !teAdelanta(f)) return _cerrar(h);
    _aprende(f, techo: 1, habilidades: 1);
    return RandomEvent(
      'Esperaste, y él no',
      '${currentFighter.rank == 0 ? 'Mientras tú te preparabas, $el se ha puesto el primero de la lista para quitarte el cinturón.' : f.rank == 0 ? 'Mientras tú te preparabas, $el ha llegado al cinturón.' : 'Mientras tú te preparabas, la promotora ha puesto a $el por delante de ti: es el número ${f.rank}.'}\n'
          'La revancha ya no le hace falta.',
      'Pedírsela igual',
      'Que sea él quien la pida',
      (m) {
        if (m.azarDeHistorias.nextInt(100) < 45) {
          m.prometerPelea(el);
          m.calentar(el, 10);
          m.acabarHistoria(h, Desenlace.reavivada);
          return 'Acepta por orgullo. Será tu próxima pelea.\n${Efecto(m).moral(5).deHoy}';
        }
        m.acabarHistoria(h, Desenlace.distancia);
        return '«Que se ponga a la cola.» Llegaste a tenerla en la mano.\n${Efecto(m).moral(-7).deHoy}';
      },
      (m) {
        m.asi(Rasgo.paciencia, 5);
        m.acabarHistoria(h, Desenlace.pasado);
        return 'No la pide. Tú sigues entrenando como si la hubiera pedido.\n${_deja(m, moral: -3, ritmo: 12, meses: 6, porque: 'Preparar la revancha')}';
      },
    );
  }

  // Alguien que empieza te escribe. Un año después, el mundo dirá.
  RandomEvent? _chaval(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    return RandomEvent(
      '$el quiere aprender de ti',
      '$el tiene ${f.age} años y un récord de ${f.wins}-${f.losses}.\n'
          '${entrenando ? 'Te pide una mañana en tu gimnasio: dice que contigo se mejora.' : 'Te pide una mañana de entrenamiento: dice que empezó por verte pelear.'}',
      'Que venga el sábado',
      'Ahora no puedes',
      (m) {
        f
          ..fightIq = min(99, f.fightIq + 2)
          ..striking = min(99, f.striking + 1)
          ..grappling = min(99, f.grappling + 1);
        m._gesto(h, TipoDeHecho.ayuda);
        m._sigue(h, 150, 60, {'fue': 1});
        return 'Llega una hora antes, se va al final y lo apunta todo en una libreta.\n'
            '${Efecto(m).moral(4).fatiga(4).deHoy}';
      },
      (m) {
        m._gesto(h, TipoDeHecho.desplante);
        m._sigue(h, 150, 60, {'fue': 0});
        return 'Lo lee y no contesta.';
      },
    );
  }

  RandomEvent? _chavalDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    final League? l = f == null ? null : _ligaDe(f);
    if (f == null || l == null) return _cerrar(h);
    final String como = 'Hace casi un año $el te escribió para entrenar contigo.\n'
        'Hoy va ${f.wins}-${f.losses} y pelea en la ${l.siglas}.';
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        '$el no se olvida',
        '$como\nEn su última entrevista ha contado lo de aquel sábado.',
        'Repetir la sesión',
        'Compartir la entrevista',
        (m) {
          m.acabarHistoria(h, Desenlace.amistad);
          if (!m.entrenando) m.irDeSparring(h.quien, sesiones: 1);
          return 'Quedáis para el sábado. Esta vez también quieres aprender algo tú.\n${Efecto(m).moral(5).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'A la gente le gusta la historia.\n${Efecto(m).seguidores(3500).moral(3).deHoy}';
        },
      );
    }
    return RandomEvent(
      '$el se acuerda',
      '$como\nEn su última entrevista ha contado que nunca tuviste tiempo.',
      'Escribirle y pedir perdón',
      viveDeOtroDeporte ? 'No contestar' : 'Que hable la jaula',
      (m) {
        final bool bien = m.personalidad(h.quien)[Rasgo.generosidad] >= 45;
        m.acabarHistoria(h, bien ? Desenlace.respeto : Desenlace.distancia);
        return bien
            ? 'Te contesta con la foto de aquella libreta, aún vacía. Quedáis para un sábado.\n${Efecto(m).moral(4).deHoy}'
            : 'Lo lee y no contesta. Ahora sabes lo que se siente.';
      },
      (m) {
        m.calentar(el, 8);
        m.acabarHistoria(h, Desenlace.pasado);
        return 'No todo el mundo puede atender a todo el mundo.\n${Efecto(m).disciplina(1).deHoy}';
      },
    );
  }

  // Lo que pasa después de noquear a alguien.
  RandomEvent? _trasElKo(Historia h, String el) => RandomEvent(
        '$el no ha vuelto al gimnasio',
        'Desde tu nocaut nadie ha visto entrenar a $el.\nEn su equipo dicen que está bien, pero que le cuesta volver.',
        'Ir a verle',
        'Es parte del oficio',
        (m) {
          m._gesto(h, TipoDeHecho.respeto);
          m._sigue(h, 25, 15, {'fue': 1});
          return 'Habláis de todo menos de la pelea.\n${Efecto(m).moral(4).deHoy}';
        },
        (m) {
          m._sigue(h, 25, 15, {'fue': 0});
          return 'En este oficio hoy cae uno y mañana otro.\n${Efecto(m).disciplina(1).deHoy}';
        },
      );

  RandomEvent? _trasElKoDespues(Historia h, String el) {
    if (persona(h.quien) == null) {
      return RandomEvent(
        '$el no vuelve',
        '$el deja las peleas.\nAquella noche contigo fue la última.',
        'Estar a su lado cuando lo cuente',
        'Mandarle un mensaje',
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'La foto de los dos sale en todas partes.\n${Efecto(m).seguidores(5000).moral(-2).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.pasado);
          return 'Te da las gracias. Dice que no te guarda nada.';
        },
      );
    }
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        '$el vuelve a entrenar',
        '$el ya está de vuelta en el gimnasio.\nCuenta que, de todo este deporte, a verle solo fuiste tú.',
        'Proponerle entrenar un día',
        'Quitarle importancia',
        (m) {
          m.acabarHistoria(h, Desenlace.amistad);
          m.irDeSparring(h.quien, sesiones: 1);
          return 'Te dice que sí antes de que acabes la frase.\n${Efecto(m).moral(5).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Cualquiera habría hecho lo mismo, dices. Nadie lo hizo.\n${Efecto(m).carisma(1).deHoy}';
        },
      );
    }
    return RandomEvent(
      '$el esperaba una llamada',
      '$el ya está de vuelta y habla de aquella noche.\nDice que el golpe se le pasó antes que tu silencio.',
      'Llamarle ahora',
      'Contestar que esto es pelear',
      (m) {
        m.acabarHistoria(h, Desenlace.respeto);
        return 'Tarde, pero llamas. Acaba siendo una charla larga.\n${Efecto(m).moral(3).deHoy}';
      },
      (m) {
        m.calentar(el, 15);
        m.acabarHistoria(h, Desenlace.reavivada);
        return 'La frase da la vuelta al mundo.\n${Efecto(m).seguidores(4000).deHoy}';
      },
    );
  }

  // Dos que no se tragan, en la misma mesa.
  RandomEvent? _charla(Historia h, String el) => RandomEvent(
        'Quieren sentaros juntos',
        'Un programa os propone grabar una charla a $el y a ti.\nCreen que lo que tenéis pendiente interesa a mucha gente.',
        'Aceptar',
        'Ni hablar',
        (m) {
          m._sigue(h, 3, 4, {'fue': 1});
          return 'Cerráis fecha. Los dos equipos piden mesas separadas en el camerino.';
        },
        (m) {
          m.calentar(el, 5);
          m.acabarHistoria(h, Desenlace.distancia);
          return 'Se quedan sin programa. $el cuenta que no te atreviste.';
        },
      );

  RandomEvent? _charlaDespues(Historia h, String el) => RandomEvent(
        'Cámaras encendidas',
        'Tienes a $el al otro lado de la mesa.\nLa primera pregunta va directa a vuestra pelea.',
        'Buscarle las cosquillas',
        'Hablar en serio',
        (m) {
          m.calentar(el, 20);
          m.acabarHistoria(h, Desenlace.reavivada);
          m.addSocialNews('${m.currentFighter.name} y $el acaban a gritos en un programa. El vídeo ya es viral.');
          return 'Acabáis de pie y a gritos. El corte lo ve todo el mundo.\n${Efecto(m).seguidores(9000).deHoy}';
        },
        (m) {
          m.calentar(el, -30);
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Os decís cosas que no se habían dicho. Al apagar las cámaras seguís hablando.\n'
              '${Efecto(m).carisma(1).seguidores(4000).moral(4).deHoy}';
        },
      );

  // Alguien que ya tuvo delante a tu próximo rival.
  RandomEvent? _favor(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    final ScheduledFight? sf = scheduledFight;
    if (f == null || sf == null) return _cerrar(h);
    final String rival = sf.opponent.name;
    final FightRecord? r = f.history.where((x) => x.opponentName == rival).firstOrNull;
    if (r == null) return _cerrar(h);
    return RandomEvent(
      '$el conoce a tu rival',
      '$el ya peleó con $rival, en ${r.ano}.\n'
          '${r.result == 'W' ? 'Aquella noche ganó: ${metodoEnPalabras(r.method)}.' : 'Aquella noche perdió: ${metodoEnPalabras(r.method)}.'}\n'
          'Se ofrece a contarte todo lo que vio.',
      'Escuchar con atención',
      'Tu plan ya está hecho',
      (m) {
        m._gesto(h, TipoDeHecho.ayuda, suyo: true);
        m._sigue(h, max<int>(1, m.weeksUntilFight()) + 1, 2, {'fue': 1, 'rival': m.idPorNombre(rival)});
        return 'Por dónde entra, qué hace cuando se cansa y qué mano baja primero.\n${Efecto(m).iq(1).moral(3).deHoy}';
      },
      (m) {
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Le das las gracias y sigues con lo que habíais trabajado.\n${Efecto(m).disciplina(1).deHoy}';
      },
    );
  }

  RandomEvent? _favorDespues(Historia h, String el) {
    final int rival = h.datos['rival'] ?? 0;
    final Hecho? pelea = archivo
        .entre(tuId, rival)
        .where((x) => x.tipo == TipoDeHecho.pelea && x.cuando >= (h.datos['m'] ?? 0))
        .lastOrNull;
    // La pelea se cayó, o cambió el rival: no hay nada que agradecer.
    if (pelea == null || pelea.datos.containsKey('r')) return _cerrar(h);
    final String nombre = nombreDeId(rival);
    if (pelea.quien.first == tuId) {
      return RandomEvent(
        'El consejo de $el',
        'Le ganaste a $nombre, y lo que te contó $el ayudó.\nHoy te busca con una sonrisa de oreja a oreja.',
        'Invitarle a cenar',
        'Darle las gracias en público',
        (m) {
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Repetís la pelea entera con los cubiertos.\n${Efecto(m).dinero(-150).moral(6).deHoy}';
        },
        (m) {
          m._gesto(h, TipoDeHecho.respeto);
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Su nombre sale en todas las crónicas. Le hacía falta.\n${Efecto(m).seguidores(2000).moral(3).deHoy}';
        },
      );
    }
    return RandomEvent(
      '$el no se lo quita de la cabeza',
      'Perdiste contra $nombre.\n$el cree que te contó mal alguna cosa y lo lleva peor que tú.',
      'Quitarle ese peso',
      'Decirle que se equivocó',
      (m) {
        m.acabarHistoria(h, Desenlace.amistad);
        return 'La pelea la perdiste tú, y así se lo dices. Respira.\n${Efecto(m).moral(5).deHoy}';
      },
      (m) {
        m._gesto(h, TipoDeHecho.desplante);
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Baja la cabeza. No volverá a ofrecerse.';
      },
    );
  }

  // Dos del mismo gimnasio, el mismo peso y la misma promotora.
  RandomEvent? _pacto(Historia h, String el) => RandomEvent(
        '$el te propone un pacto',
        '$el y tú entrenáis juntos, sois del mismo peso y peleáis en la misma promotora.\n'
            'Te propone no pelear nunca entre vosotros, os ofrezcan lo que os ofrezcan.',
        'Darle la mano',
        'Nada de promesas',
        (m) {
          m._gesto(h, TipoDeHecho.respeto);
          m._sigue(h, 60, 45, {'fue': 1});
          return 'Trato hecho, sin testigos.\n${Efecto(m).moral(4).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.pasado);
          return 'Lo entiende. Desde hoy los asaltos entre vosotros van un poco más en serio.\n'
              '${Efecto(m).disciplina(1).deHoy}';
        },
      );

  RandomEvent? _pactoDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null || !companeros.contains(f.name) || f.weightClass != currentFighter.weightClass) return _cerrar(h);
    final Personalidad p = personalidad(h.quien);
    final bool cumple = p[Rasgo.lealtad] + 12 >= p[Rasgo.ambicion];
    if (cumple) {
      return RandomEvent(
        '$el mantiene el pacto',
        'Un periodista le pregunta si pelearía contigo.\n$el contesta que hay cosas que no están en venta.',
        'Decir lo mismo en público',
        'Agradecérselo en privado',
        (m) {
          m._gesto(h, TipoDeHecho.respeto);
          m.acabarHistoria(h, Desenlace.amistad);
          return 'A la promotora no le hace gracia. A la gente, sí.\n${Efecto(m).seguidores(3000).moral(5).deHoy}';
        },
        (m) {
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Un gesto con la cabeza entre asalto y asalto. Con eso basta.\n${Efecto(m).moral(5).deHoy}';
        },
      );
    }
    return RandomEvent(
      '$el rompe el pacto',
      'Un periodista le pregunta si pelearía contigo.\n$el contesta que por un cinturón pelearía con cualquiera.',
      'Hablarlo en el vestuario',
      'Contestarle en público',
      (m) {
        m.acabarHistoria(h, Desenlace.respeto);
        return 'Dice que se le escapó. Le crees a medias.\n${Efecto(m).disciplina(1).deHoy}';
      },
      (m) {
        m.calentar(el, 20);
        m.acabarHistoria(h, Desenlace.reavivada);
        return 'Desde hoy, en el gimnasio cada uno entrena en una punta.\n${Efecto(m).seguidores(5000).moral(-3).deHoy}';
      },
    );
  }

  // ── Piezas ────────────────────────────────────────────────────────────────

  /// Las derrotas seguidas con las que llega hoy.
  int derrotasSeguidas(Fighter f) => f.history.takeWhile((r) => r.result == 'L').length;

  League? _ligaDe(Fighter f) {
    if (identical(f, currentFighter)) return currentLeague;
    final String? acr = ligaDeEtiqueta(f.leagueTag);
    return acr == null ? null : availableLeagues.where((l) => l.acronym == acr).firstOrNull;
  }

  /// Quién peleaba de tu lado en [h]: tú o tu pupilo.
  int _quienPelea(Hecho h) => (h.datos['s'] as num?)?.toInt() ?? tuId;

  Relacion2 _comoOsLlevais(int id) {
    final r = relacion(id, tuId);
    return (confianza: r.confianza, respeto: r.respeto, rivalidad: r.rivalidad);
  }

  /// Su última pelea, si es de después de que hablarais.
  FightRecord? _haPeleado(Fighter f, Historia h) {
    final FightRecord? r = f.history.firstOrNull;
    if (r == null || (r.result != 'W' && r.result != 'L')) return null;
    return r.ano * 12 + r.mes - 1 > (h.datos['m'] ?? 0) ? r : null;
  }

  /// Todavía no hay nada que contar. Si se alarga demasiado, se deja.
  RandomEvent? _espera(Historia h, [int cuanto = 6]) {
    h.datos['t'] ??= currentAbsWeek;
    if (currentAbsWeek - h.datos['t']! > kEsperaDeHistoria) return _cerrar(h);
    h.toca = currentAbsWeek + cuanto;
    return null;
  }

  RandomEvent? _cerrar(Historia h) {
    historias.abiertas.remove(h);
    return null;
  }

  void _sigue(Historia h, int minimo, int mas, Map<String, int> datos) {
    h
      ..etapa = Etapa.sigue
      ..toca = currentAbsWeek + minimo + azarDeHistorias.nextInt(mas)
      ..datos.addAll({'m': _mesDeHoy, ...datos});
  }

  /// Lo que le haces (o te hace, [suyo]), al archivo.
  void _gesto(Historia h, TipoDeHecho t, {bool suyo = false}) => recordar(
        t,
        quien: suyo ? [h.quien, tuId] : [tuId, h.quien],
        importancia: 3,
        causa: archivo.hecho(h.origen),
        datos: {'que': h.tipo.name},
      );

  int _pago(double parte, int minimo, int maximo) =>
      ((bolsaDeReferencia * parte).clamp(minimo, maximo) / 50).round() * 50;
}

/// Lo que hace falta de una relación para elegir con quién.
typedef Relacion2 = ({int confianza, int respeto, int rivalidad});
