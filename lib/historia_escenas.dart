// Las decisiones que trae lo que has ganado y lo que dejas: el museo, el
// colegio de tu hijo, quién te presenta la noche en que entras en el muro...
// Salen de la situación, una vez por carrera cada una, y lo que dicen, pasa: si
// prestas el cinturón, no está en casa hasta que vuelve.
//
// (test/historia_partida_test.dart)
import 'dart:math';

import 'aficion_de_la_partida.dart';
import 'archivo.dart';
import 'caracter.dart';
import 'cercanos.dart';
import 'consecuencias.dart';
import 'eternos.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'gimnasios_del_mundo.dart' show redondeaCien;
import 'historia_de_la_partida.dart';
import 'hitos.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'promotoras_de_la_partida.dart';
import 'random_events.dart';
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'vitrina.dart';

enum EscenaDeLaHistoria {
  // La vitrina.
  elMuseo, elColegio, enElGimnasio, elRobo, losGuantesDelRival, elAnterior, laSubasta, lasReplicas, laMedalla,
  // Los Eternos.
  quienTePresenta, elDiscurso, aUnosVotos, presentarAOtro, tuVoto,
  // Lo que queda.
  laComparacion, elLibro, tuCalle, elQueTeImita, laManeraDeTuMaestro, elAlumnoDeEnfrente,
}

/// Meses, como poco, entre dos de estas. Las de la noche del muro no esperan.
const int kMesesEntreEscenas = 7;

extension HistoriaEscenas on Manager {
  bool _nueva(EscenaDeLaHistoria x) => !laHistoria.hechas.contains(x.name);
  void _ya(EscenaDeLaHistoria x) => laHistoria.hechas.add(x.name);
  void _animo(int n) => currentFighter.morale = (currentFighter.morale + n).clamp(5, 100);
  bool get _conAficion => opciones.realismo.activo(Sistema.aficionados);
  void _fieles(int n) {
    if (_conAficion) tuAficion.fidelidad = (tuAficion.fidelidad + n).clamp(3, 97);
  }

  /// Lo que se decide este mes, si toca algo.
  RandomEvent? escenaDeHoy(Random r) {
    if (pendingEvent != null || fuera != null) return null;
    // La llamada y la noche tienen fecha.
    if (eternos.elegidos.any((e) => e.quien == tuId && e.presenta.isEmpty)) return _quienTePresenta(eternos.elegidos.firstWhere((e) => e.quien == tuId && e.presenta.isEmpty));
    final Eterno? hoy = eternos.dentro.where((e) => e.quien == tuId && e.dijo.isEmpty && e.ano == mesDeHoy ~/ 12).firstOrNull;
    if (hoy != null) return _elDiscurso(hoy);
    if (!cabeOtraDecision || mesDeHoy - laHistoria.ultima < kMesesEntreEscenas) return null;
    if (r.nextInt(100) >= (30 * opciones.realismo.factorDeFrecuencia).round()) return null;
    for (final x in [...EscenaDeLaHistoria.values]..shuffle(r)) {
      final RandomEvent? e = escenaDeLaHistoria(x, r);
      if (e == null) continue;
      laHistoria.ultima = mesDeHoy;
      contarDecision();
      return e;
    }
    return null;
  }

  /// Una de ellas, o null si hoy no pega.
  RandomEvent? escenaDeLaHistoria(EscenaDeLaHistoria x, Random r) {
    if (!_nueva(x)) return null;
    ponerAlDiaLaVitrina();
    bool cinturon(Pieza p) => p.tipo == TipoDePieza.cinturon;
    final yo = currentFighter;
    switch (x) {
      case EscenaDeLaHistoria.quienTePresenta || EscenaDeLaHistoria.elDiscurso:
        return null;
      case EscenaDeLaHistoria.elMuseo:
        final p = unaPiezaTuya((p) => cinturon(p) && !p.puesto && _ligaDe(p.org) != null && ligaActiva(_ligaDe(p.org)!));
        return p == null ? null : _elMuseo(p);
      case EscenaDeLaHistoria.elColegio:
        final p = unaPiezaTuya(cinturon);
        final hijo = conVida ? casa.estan.where((c) => c.papel == Papel.hijo && c.edad(year) >= 6 && c.edad(year) <= 13).firstOrNull : null;
        return p == null || hijo == null ? null : _elColegio(p, hijo);
      case EscenaDeLaHistoria.enElGimnasio:
        final p = unaPiezaTuya((p) => cinturon(p) && !p.puesto);
        return p == null || (currentGym == null && playerGym == null) ? null : _enElGimnasio(p);
      case EscenaDeLaHistoria.elRobo:
        final l = [for (final p in vitrina.de(tuId)) if (p.enCasa && !p.puesto && p.tipo != TipoDePieza.recuerdo) p];
        return l.length < 3 ? null : _elRobo(l[r.nextInt(l.length)]);
      case EscenaDeLaHistoria.losGuantesDelRival:
        if (entrenando) return null;
        for (final p in vitrina.de(tuId)) {
          if (!p.enCasa || p.tipo != TipoDePieza.recuerdo || p.veces.isEmpty) continue;
          final Fighter? f = persona(p.veces.first.id);
          if (f != null && f.age >= 33 && yo.history.any((h) => h.result == 'W' && h.opponentName == f.name)) return _losGuantes(p, f);
        }
        return null;
      case EscenaDeLaHistoria.elAnterior:
        final p = vitrina.de(tuId).where((p) => p.puesto && p.enCasa).firstOrNull;
        final antes = p == null
            ? null
            : reinadosDelMundo.where((x) => x.org == p.org && x.peso == p.peso && x.quien != tuId && x.hasta > 0 && persona(x.quien) == null).lastOrNull;
        return antes == null || entrenando ? null : _elAnterior(p!, antes.quien);
      case EscenaDeLaHistoria.laSubasta:
        final p = unaPiezaTuya((p) => p.tipo == TipoDePieza.recuerdo);
        return p == null || yo.socialMediaFollowers < 40000 ? null : _laSubasta(p);
      case EscenaDeLaHistoria.lasReplicas:
        final p = unaPiezaTuya((p) => cinturon(p) && p.ambito == Ambito.mundial);
        return p == null ? null : _lasReplicas(p);
      case EscenaDeLaHistoria.laMedalla:
        final p = unaPiezaTuya((p) => p.tipo == TipoDePieza.medalla || p.tipo == TipoDePieza.premio);
        return p == null ? null : _laMedalla(p);
      case EscenaDeLaHistoria.aUnosVotos:
        final c = eternos.candidatos.where((c) => c.quien == tuId && c.votos.isNotEmpty && c.ultimoVoto >= 35 && c.ultimoVoto < kCorteDeEntrada).firstOrNull;
        return c == null ? null : _aUnosVotos(c);
      case EscenaDeLaHistoria.presentarAOtro:
        final e = eternos.elegidos.where((e) => e.quien != tuId && e.presenta.isEmpty && esDeLosTuyos(e.quien)).firstOrNull;
        return e == null ? null : _presentarAOtro(e);
      case EscenaDeLaHistoria.tuVoto:
        if (!eternos.esta(tuId, kMuroDelMma)) return null;
        final m = eternos.muros[kMuroDelMma]!;
        final l = [for (final c in eternos.candidatos) if (c.org == kMuroDelMma && c.quien != tuId) c]
          ..sort((a, b) => notaPara(m, b.meritos).compareTo(notaPara(m, a.meritos)));
        final amigo = l.where((c) => esDeLosTuyos(c.quien)).firstOrNull;
        final mejor = l.where((c) => c != amigo).firstOrNull;
        return amigo == null || mejor == null ? null : _tuVoto(amigo, mejor);
      case EscenaDeLaHistoria.laComparacion:
        if (entrenando) return null;
        final p = vitrina.de(tuId).where(cinturon).firstOrNull;
        final o = p == null ? null : reinadosDelMundo.where((x) => x.org == p.org && x.peso == p.peso && x.quien != tuId).lastOrNull;
        return o == null || nombreDeId(o.quien).isEmpty ? null : _laComparacion(p!, o.quien);
      case EscenaDeLaHistoria.elLibro:
        final Hecho? feo = archivo.de(tuId).reversed.where((h) => h.tipo == TipoDeHecho.desplante && h.quien.length > 1 && h.quien[1] == tuId && nombreDeId(h.quien.first).isNotEmpty).firstOrNull;
        return feo == null || yo.titleWins == 0 ? null : _elLibro(feo.quien.first);
      case EscenaDeLaHistoria.tuCalle:
        final p = vitrina.de(tuId).where((p) => cinturon(p) && p.ambito == Ambito.mundial).firstOrNull;
        return p == null || (!isRetired && yo.age < 34) ? null : _tuCalle();
      case EscenaDeLaHistoria.elQueTeImita:
        final f = entrenando || yo.titleWins == 0 ? null : jovenQuePromete(r);
        return f == null ? null : _elQueTeImita(f);
      case EscenaDeLaHistoria.laManeraDeTuMaestro:
        final l = entrenando ? linajes.maestrosDe(tuId).firstOrNull : null;
        // Sin nombre que ponerle no hay escena: la frase salía empezando en blanco.
        return l == null || nombreDeId(l.maestro).isEmpty ? null : _laManera(l.maestro);
      case EscenaDeLaHistoria.elAlumnoDeEnfrente:
        final l = entrenando ? linajes.alumnosDe(tuId).where((l) => persona(l.alumno) == null && !companeros.contains(nombreDeId(l.alumno))).firstOrNull : null;
        return l == null || playerGym == null ? null : _elAlumnoDeEnfrente(l.alumno);
    }
  }

  League? _ligaDe(String org) => availableLeagues.where((l) => l.acronym == org).firstOrNull;

  // ── La vitrina ────────────────────────────────────────────────────────────

  RandomEvent _elMuseo(Pieza p) {
    final String s = siglasDeOrg(p.org);
    void dejarlo(Manager m, int meses) {
      final Pieza x = m.vitrina.pieza(p.id)!;
      x
        ..donde = DondeEsta.enElMuseo
        ..hasta = m.mesDeHoy + meses
        ..conQuien = p.org;
      m.loTuyoCon(p.org).mover(10);
    }

    return RandomEvent(
      'Detrás de un cristal',
      '$s abre una sala con sus campeones. Hay una vitrina vacía y un cartel con tu nombre ya impreso.\nQuieren tu cinturón. Un año.',
      'Llevarlo tú en la mano',
      'Decirles que se queda en casa',
      (m) {
        m._ya(EscenaDeLaHistoria.elMuseo);
        dejarlo(m, 12);
        m.gestoAnte(Mirada.promotores, 4);
        m.currentFighter.gainFollowers(4000);
        return 'Un hombre con guantes blancos lo coge como si estuviera vivo.\nEn casa queda la marca en la pared. Vuelve dentro de un año.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.elMuseo);
        m.loTuyoCon(p.org).mover(-4);
        m._animo(3);
        return 'Ponen una foto.\nTú sabes que el de verdad está a dos metros de tu cama.';
      },
      optionC: 'Seis meses, y que pinten tu gimnasio de barrio',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.elMuseo);
        dejarlo(m, 6);
        m.asi(Rasgo.generosidad, 4);
        m._fieles(5);
        m.noticia('$s pinta y arregla el gimnasio de barrio donde empezó ${m.tuNombreDeSiempre}. Era el trato por prestar su cinturón.');
        return 'El responsable se ríe. Tú no.\nEn abril hay dos hombres con rodillos en la calle donde creciste.';
      },
    );
  }

  RandomEvent _elColegio(Pieza p, Cercano hijo) => RandomEvent(
        'El día de los oficios',
        '${hijo.nombre} tiene que contar en clase a qué se dedican en casa.\nQuiere llevarse el cinturón de ${siglasDeOrg(p.org)}. En la mochila.',
        'Meterlo en la mochila',
        'Que lleve una foto',
        (m) {
          m._ya(EscenaDeLaHistoria.elColegio);
          hijo.acercar(10);
          m._animo(5);
          if (m.azarDeHistorias.nextInt(4) == 0) {
            m.vitrina.pieza(p.id)!.detalle = 'Le falta un remache.';
            return 'Vuelve con un remache menos y sin explicación.\nEn la placa hay una huella de chocolate del tamaño de un pulgar. No la limpias.';
          }
          return 'Vuelve entero. ${hijo.nombre} no ha dejado que lo toque nadie.\nEl profesor te manda una foto: veintiséis brazos en alto.';
        },
        (m) {
          m._ya(EscenaDeLaHistoria.elColegio);
          hijo.acercar(-6);
          return 'Se lleva la foto sin decir nada.\nPor la noche te enteras de que ha contado a qué se dedica su abuelo.';
        },
        optionC: 'Ir tú a la clase',
        onOptionC: (m) {
          m._ya(EscenaDeLaHistoria.elColegio);
          hijo.acercar(16);
          m.parar(2, 'el colegio');
          m._animo(6);
          return 'Pierdes un día de trabajo sentándote en una silla de treinta centímetros.\nUna niña pregunta si duele. «Solo cuando pierdes», dices. ${hijo.nombre} te mira todo el rato.';
        },
      );

  RandomEvent _enElGimnasio(Pieza p) {
    final bool tuyo = playerGym != null;
    final String sitio = tuyo ? playerGym!.name : currentGym!.name;
    return RandomEvent(
      'La pared del fondo',
      'En $sitio hay un hueco junto al reloj. Los chavales lo miran cada vez que les faltan diez segundos.\nTu cinturón de ${siglasDeOrg(p.org)} cabría ahí.',
      'Colgarlo',
      'Dejarlo en casa',
      (m) {
        m._ya(EscenaDeLaHistoria.enElGimnasio);
        m.vitrina.pieza(p.id)!
          ..donde = DondeEsta.enElGimnasio
          ..conQuien = sitio;
        m.gestoAnte(Mirada.gimnasio, 9);
        m.asi(Rasgo.cooperacion, 4);
        for (final n in m.companeros.take(8)) {
          m.recordar(TipoDeHecho.respeto, quien: [m.idPorNombre(n), m.tuId], importancia: 1, datos: {'que': 'cinturonEnLaPared'});
        }
        return 'Lo cuelgas con dos tornillos y un nivel.\nEsa tarde nadie pide que paren el reloj.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.enElGimnasio);
        m.asi(Rasgo.ego, 2);
        m._animo(2);
        return 'En el hueco ponen un póster de otro.\nEn tu salón, por las noches, la placa coge la luz de la calle.';
      },
      optionC: 'Colgarlo solo la semana de los exámenes',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.enElGimnasio);
        m.gestoAnte(Mirada.gimnasio, 5);
        m._animo(3);
        return 'Se lo prestas a los que suben de grado. Una semana.\nCuando lo recoges, alguien ha dejado una nota en la correa: «Gracias».';
      },
    );
  }

  RandomEvent _elRobo(Pieza p) {
    final int cuesta = redondeaCien((money * 0.12).clamp(800, 40000));
    void fuera(Manager m) => m.vitrina.pieza(p.id)!.donde = DondeEsta.perdida;
    return RandomEvent(
      'La puerta abierta',
      'Vuelves de entrenar y la luz del pasillo está encendida.\nHan ido a por la vitrina. Falta una pieza: ${p.nombre}.',
      'Ofrecer ${enDolares(cuesta)} por ella',
      'Denunciarlo y esperar',
      (m) {
        m._ya(EscenaDeLaHistoria.elRobo);
        if (m.azarDeHistorias.nextInt(100) < 80) {
          m.apuntar('Tu casa', -cuesta);
          return 'A los tres días hay una bolsa de deporte en el felpudo. Nadie llama al timbre.\nEstá todo menos el orgullo. Pagas y no preguntas.';
        }
        fuera(m);
        m._animo(-9);
        return 'Llaman muchos. Ninguno la tiene.\nEl hueco se queda. Sigues teniendo aquella noche; el objeto, no.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.elRobo);
        if (m.azarDeHistorias.nextInt(100) < 35) {
          m._animo(3);
          return 'Aparece en un mercadillo, a dos calles, entre un tostador y unos patines.\nLa policía te la devuelve con una etiqueta y un número.';
        }
        fuera(m);
        m._animo(-8);
        return 'Te dan una copia de la denuncia. Eso es todo lo que te dan.\nEn la ficha pondrá siempre lo que ganaste. En la pared, nada.';
      },
      optionC: 'Contarlo en redes',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.elRobo);
        m._fieles(3);
        m.currentFighter.gainFollowers(3000);
        if (m.azarDeHistorias.nextInt(100) < 55) {
          m.asi(Rasgo.humildad, 2);
          return 'Tu gente la encuentra antes que nadie: alguien reconoce la foto en un anuncio.\nTe la traen cuatro desconocidos con la camiseta puesta.';
        }
        fuera(m);
        m._animo(-8);
        return 'Miles la buscan una semana. Luego pasa otra cosa y dejan de buscarla.\nNo aparece.';
      },
    );
  }

  RandomEvent _losGuantes(Pieza p, Fighter f) {
    final n = p.veces.first;
    return RandomEvent(
      'Los guantes de aquella noche',
      '${f.name} abre una sala en su ciudad. Te escribe por primera vez desde que os pegasteis en ${n.cuando ~/ 12}.\n«Aún los tienes, ¿verdad? Me gustaría que estuvieran aquí. Perdí, pero fue mi mejor noche».',
      'Mandárselos firmados',
      'No: son tuyos',
      (m) {
        m._ya(EscenaDeLaHistoria.losGuantesDelRival);
        m.vitrina.pieza(p.id)!
          ..donde = DondeEsta.regalada
          ..conQuien = f.name;
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, f], importancia: 3, datos: {'que': 'guantes'});
        m.calentar(f.name, -30);
        m.asi(Rasgo.generosidad, 4);
        return 'Los mete en un marco, sangre incluida.\nDebajo ha puesto los dos nombres. El tuyo, primero.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.losGuantesDelRival);
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, f], importancia: 2, datos: {'que': 'guantes'});
        m._animo(2);
        return '«Claro. Lo entiendo», escribe.\nEsa noche los sacas de la caja. Huelen todavía.';
      },
      optionC: 'Llevárselos y entrenar con su gente',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.losGuantesDelRival);
        m.vitrina.pieza(p.id)!
          ..donde = DondeEsta.regalada
          ..conQuien = f.name;
        m.parar(4, 'el viaje');
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, f], importancia: 4, datos: {'que': 'guantes'});
        m.calentar(f.name, -60);
        m.currentFighter.moverUnaHabilidad(const [kMovimiento, kDefClinch], 1, m.azarDeHistorias);
        return 'Cuatro días en su ciudad. Te enseña lo que vio en ti aquella noche y tú nunca supiste.\nUno de sus chavales te pregunta quién ganó. ${f.name} contesta por ti.';
      },
    );
  }

  RandomEvent _elAnterior(Pieza p, int quien) {
    final String n = nombreDeId(quien);
    return RandomEvent(
      'El que lo llevó antes',
      '$n fue campeón de ${siglasDeOrg(p.org)} antes que tú. Te espera a la salida, con una chaqueta que le viene grande.\n«¿Me dejas cogerlo un momento?».',
      'Ponérselo en las manos',
      'Decirle que tienes prisa',
      (m) {
        m._ya(EscenaDeLaHistoria.elAnterior);
        m.recordar(TipoDeHecho.respeto, quien: [m.tuId, quien], importancia: 3, datos: {'que': 'elAnterior'});
        m.currentFighter.moverUnaHabilidad(const [kMovimiento, kDefClinch], 1, m.azarDeHistorias);
        m.asi(Rasgo.humildad, 4);
        return 'No se lo pone. Le da la vuelta y busca una marca en la correa. Sigue ahí.\nLuego te dice algo de tu guardia que nadie te había dicho.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.elAnterior);
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, quien], importancia: 2, datos: {'que': 'elAnterior'});
        m.asi(Rasgo.ego, 4);
        m.gestoAnte(Mirada.historia, -3);
        return '«Claro, campeón. A mí también me esperaba siempre alguien».\nSe queda en la acera. Tú también, un rato, dentro del coche.';
      },
      optionC: 'Llevártelo a cenar',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.elAnterior);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, quien], importancia: 3, datos: {'que': 'elAnterior'});
        m.apuntar('Coste de vida', -200);
        m._animo(5);
        m.gestoAnte(Mirada.historia, 4);
        return 'El cinturón cena en una silla, entre los dos.\n$n te cuenta el día siguiente a perderlo. Es lo único que nadie te había contado.';
      },
    );
  }

  RandomEvent _laSubasta(Pieza p) {
    final int n = redondeaCien((currentFighter.socialMediaFollowers * 0.05).clamp(1500, 60000));
    return RandomEvent(
      'Lote número siete',
      'El hospital de tu ciudad hace una subasta. Te piden algo tuyo que tenga historia.\nEn la estantería están ${p.nombre.toLowerCase()}.',
      'Darlos',
      'Dar dinero y quedártelos',
      (m) {
        m._ya(EscenaDeLaHistoria.laSubasta);
        m.vitrina.pieza(p.id)!
          ..donde = DondeEsta.regalada
          ..conQuien = 'El hospital';
        m._fieles(6);
        m.asi(Rasgo.generosidad, 5);
        m.gestoAnte(Mirada.comercial, 5);
        m.noticia('Los guantes de ${m.tuNombreDeSiempre} se venden por ${enDolares(n)} en una subasta para el hospital.');
        return 'Pujan dos. Gana una mujer que no sabe quién eres: su hijo sí.\n${enDolares(n)} para una máquina que tiene un nombre larguísimo.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.laSubasta);
        final int doy = min(redondeaCien(n * 0.4), max(0, m.money ~/ 4));
        m.apuntar('Donaciones', -doy);
        m._fieles(2);
        return 'Firmas un papel por ${enDolares(doy)} y te sientas al fondo.\nEl lote siete es una bicicleta.';
      },
      optionC: 'Darlos, y subir tú a venderlos',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.laSubasta);
        m.vitrina.pieza(p.id)!
          ..donde = DondeEsta.regalada
          ..conQuien = 'El hospital';
        m._fieles(m.currentFighter.charisma >= 65 ? 9 : 4);
        m.currentFighter.charisma = min(95, m.currentFighter.charisma + 1);
        m.asi(Rasgo.sociabilidad, 3);
        return m.currentFighter.charisma >= 65
            ? 'Cuentas aquella noche con el micro en la mano y la sala se calla.\nSe van por el triple de lo que pedían.'
            : 'Te lías con las cifras y vendes el lote ocho dos veces.\nLa gente se ríe contigo, no de ti. Se van bien pagados.';
      },
    );
  }

  RandomEvent _lasReplicas(Pieza p) {
    final int abogado = redondeaCien((money * 0.05).clamp(1500, 20000)), alMes = redondeaCien((currentFighter.socialMediaFollowers * 0.002).clamp(200, 4000));
    return RandomEvent(
      'Por veinte dólares',
      'En la puerta del pabellón venden tu cinturón. En plástico, con tu nombre mal escrito.\nEl puesto tiene cola.',
      'Ponerles un abogado',
      'Comprar uno y seguir andando',
      (m) {
        m._ya(EscenaDeLaHistoria.lasReplicas);
        m.apuntar('Abogado', -abogado);
        m.asi(Rasgo.materialismo, 2);
        if (m.azarDeHistorias.nextInt(2) == 0) {
          m.apuntar('Marcas', abogado * 3);
          return 'Ganas. Te pagan ${enDolares(abogado * 3)} y retiran el puesto.\nEl mes que viene hay otro, dos calles más abajo.';
        }
        return 'La fábrica no existe. La dirección es un descampado.\nEl abogado sí existe, y cobra: ${enDolares(abogado)}.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.lasReplicas);
        m._fieles(4);
        m._animo(4);
        return 'El del puesto no te reconoce. Te hace descuento.\nLo cuelgas en el baño. Es el que más gracia hace a las visitas.';
      },
      optionC: 'Hacerlas tú, bien hechas',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.lasReplicas);
        m.pagarCadaMes('Tus réplicas', alMes, 18);
        m.gestoAnte(Mirada.comercial, 3);
        m._fieles(-2);
        return 'Buscas un taller y firmas. ${enDolares(alMes)} al mes, año y medio.\nAlgunos dicen que lo has puesto en venta. Lo que vendes es plástico, contestas.';
      },
    );
  }

  RandomEvent _laMedalla(Pieza p) => RandomEvent(
        'Habitación 214',
        'Vas a firmar unas fotos y un crío te pregunta si duele que te cosan. A él le cosen mañana.\nLlevas en la bolsa ${p.tipo == TipoDePieza.medalla ? 'la medalla' : 'el premio'} que venías de recoger de una exposición.',
        'Dejarlo en la mesilla',
        'Contarle la verdad: sí, duele',
        (m) {
          m._ya(EscenaDeLaHistoria.laMedalla);
          m.vitrina.pieza(p.id)!
            ..donde = DondeEsta.regalada
            ..conQuien = 'Habitación 214';
          m.asi(Rasgo.generosidad, 5);
          m._animo(8);
          return 'No dice nada. Lo aprieta hasta que se le marca en la mano.\nNo lo cuentas en ningún sitio.';
        },
        (m) {
          m._ya(EscenaDeLaHistoria.laMedalla);
          m._animo(5);
          m.asi(Rasgo.responsabilidad, 2);
          return '«Un poco. Luego pica», le dices. Le enseñas la ceja.\nSe pasa la tarde buscando una cicatriz mejor que la tuya.';
        },
        optionC: 'Dejárselo hasta que salga',
        onOptionC: (m) {
          m._ya(EscenaDeLaHistoria.laMedalla);
          m._animo(7);
          m._fieles(3);
          return 'Le haces firmar un recibo en una servilleta.\nTe lo devuelve su padre a las tres semanas, con el recibo. El crío quería venir, pero tenía partido.';
        },
      );

  // ── Los Eternos ───────────────────────────────────────────────────────────

  /// Con el sistema en automático te presenta quien más cerca tienes.
  void presentarteSolo() {
    for (final e in eternos.elegidos.where((e) => e.quien == tuId && e.presenta.isEmpty)) {
      e
        ..presenta = _losQuePuedenPresentarte.firstOrNull?.$1 ?? 'Un vídeo'
        ..dijo = 'gracias';
    }
  }

  /// Tu gente para esa noche: tu maestro, alguien de casa y alguien a quien
  /// ganaste.
  List<(String, int, String)> get _losQuePuedenPresentarte {
    final int maestro = linajes.maestrosDe(tuId).firstOrNull?.maestro ?? 0;
    final Cercano? suyo = conVida ? ([...casa.estan.where((c) => c.papel != Papel.hijo || c.edad(year) >= 14)]..sort((a, b) => b.cerca.compareTo(a.cerca))).firstOrNull : null;
    final Fighter? rival = entrenando ? null : [for (final h in currentFighter.history) if (h.porTitulo) ?delMundo(h.opponentName)].firstOrNull;
    return [
      if (maestro > 0 && nombreDeId(maestro).isNotEmpty) (nombreDeId(maestro), maestro, '${nombreDeId(maestro)}, que te enseñó'),
      if (suyo != null) (suyo.nombre, idDeCercano(suyo), '${suyo.nombre}, de los tuyos'),
      if (rival != null) (rival.name, idDe(rival), '${rival.name}, que te conoce de dentro'),
      ('Un vídeo de tus peleas', 0, 'Un vídeo de tus peleas'),
      ('Nadie: subes tú', 0, 'Nadie: subes tú'),
    ];
  }

  RandomEvent _quienTePresenta(Eterno e) {
    final l = _losQuePuedenPresentarte.take(3).toList();
    String Function(Manager) elegir(int i) => (m) {
          e.presenta = l[i].$2 == 0 ? (i == l.length - 1 && l[i].$1.startsWith('Nadie') ? '' : 'Un vídeo') : l[i].$1;
          if (e.presenta.isEmpty) e.presenta = 'Nadie';
          if (l[i].$2 == 0) {
            m.asi(Rasgo.autoconfianza, 3);
            return l[i].$1.startsWith('Nadie')
                ? 'Cruzas el escenario sin que nadie diga tu nombre.\nNo hace falta. Lo dice la gente.'
                : 'Bajan las luces y sales tú, veinte años antes, con otra cara.\nNadie habla por ti. Es julio, y hace frío.';
          }
          m.recordar(TipoDeHecho.respeto, quien: [m.tuId, l[i].$2], importancia: 4, datos: {'que': 'tePresenta'});
          m.cercano(l[i].$2)?.acercar(14);
          m._animo(6);
          return '${l[i].$1} tarda en contestar. Oyes una silla arrastrarse.\n«No tengo traje», dice. Eso es que sí. Será en julio.';
        };
    return RandomEvent(
      'Alguien tiene que decir tu nombre',
      'Te han votado para el muro de los Eternos de ${siglasDeOrg(e.org)}: ${e.porcentaje} de cada 100.\nLa noche es en julio. Sube alguien, cuenta quién eres y te llama. ¿Quién?',
      l[0].$3,
      l[1].$3,
      elegir(0),
      elegir(1),
      optionC: l.length > 2 ? l[2].$3 : null,
      onOptionC: l.length > 2 ? elegir(2) : null,
    );
  }

  RandomEvent _elDiscurso(Eterno e) {
    final Hecho? cuenta = archivo.de(tuId).reversed.where((h) => h.tipo == TipoDeHecho.desplante && h.quien.length > 1 && h.quien[1] == tuId && nombreDeId(h.quien.first).isNotEmpty).firstOrNull;
    final String quien = cuenta == null ? '' : nombreDeId(cuenta.quien.first);
    return RandomEvent(
      'Tres minutos',
      '${e.presenta == 'Nadie' ? 'Subes sin que nadie te llame.' : e.presenta == 'Un vídeo' ? 'Acaba el vídeo y subes.' : '${e.presenta} dice tu nombre y subes.'}\nDetrás de ti destapan una placa de los Eternos de ${siglasDeOrg(e.org)}. El papel que traías escrito tiembla. Hay un micro y tres minutos.',
      'Dar las gracias, uno por uno',
      'Hablar de las derrotas',
      (m) {
        e.dijo = 'gracias';
        for (final c in m.casa.estan) {
          c.acercar(6);
        }
        m.gestoAnte(Mirada.entrenadores, 6);
        m.gestoAnte(Mirada.gimnasio, 6);
        m._animo(8);
        return 'Se te olvida uno y lo dices bajando la escalera, sin micro. Es al que más se oye.\nEn casa ven la repetición tres veces.';
      },
      (m) {
        e.dijo = 'derrotas';
        m._fieles(8);
        m.gestoAnte(Mirada.historia, 6);
        m.asi(Rasgo.humildad, 5);
        return '«De las que gané ya habéis hablado vosotros».\nCuentas la peor noche de tu vida delante de dos mil personas. Se levantan antes de que acabes.';
      },
      optionC: quien.isEmpty ? 'Decir solo «ya está»' : 'Decir lo que nadie dice de $quien',
      onOptionC: (m) {
        if (quien.isEmpty) {
          e.dijo = 'corto';
          m.asi(Rasgo.autoconfianza, 3);
          m.currentFighter.gainFollowers(20000);
          return '«Ya está», dices. Y bajas.\nAl día siguiente está en camisetas.';
        }
        e.dijo = 'cuentas';
        m.recordar(TipoDeHecho.provocacion, quien: [m.tuId, cuenta!.quien.first], importancia: 4, datos: {'que': 'discurso'}, causa: cuenta);
        m.currentFighter.gainFollowers(30000);
        m.gestoAnte(Mirada.medios, 8);
        m.gestoAnte(Mirada.promotores, -6);
        return 'La sala se queda sin aire. Lo cuentas todo, con fechas.\nMañana no se hablará de tu carrera. Te sientas más ligero, y más solo.';
      },
    );
  }

  RandomEvent _aUnosVotos(Candidato c) => RandomEvent(
        'A unos votos',
        'Te votaron ${c.ultimoVoto} de cada 100 para el muro de ${siglasDeOrg(c.org)}. Hacen falta $kCorteDeEntrada.\nUn periodista te dice, bajito, que hay votos que se mueven con una cena.',
        'Llamar uno por uno',
        'No mover un dedo',
        (m) {
          m._ya(EscenaDeLaHistoria.aUnosVotos);
          m.gestoAnte(Mirada.medios, 4);
          m.asi(Rasgo.ego, 4);
          m.apuntar('Coste de vida', -900);
          c.meritos = c.meritos.con(Criterio.publico, c.meritos[Criterio.publico] + 14).con(Criterio.casa, c.meritos[Criterio.casa] + 6);
          return 'Doce cenas. En la séptima cuentas tu mejor pelea y te das cuenta de que la cuentas igual que en la sexta.\nAlgunos te votarán. Tú sabrás por qué.';
        },
        (m) {
          m._ya(EscenaDeLaHistoria.aUnosVotos);
          m.asi(Rasgo.paciencia, 5);
          m.gestoAnte(Mirada.historia, 4);
          return '«Que miren las cintas», dices.\nLas cintas llevan ahí veinte años. No tienen prisa.';
        },
        optionC: 'Pedir que te borren de la lista',
        onOptionC: (m) {
          m._ya(EscenaDeLaHistoria.aUnosVotos);
          m.eternos.candidatos.remove(c);
          m.laHistoria.hechas.add('borrado.${c.org}');
          m._fieles(5);
          m.gestoAnte(Mirada.medios, -6);
          m.noticia('${m.tuNombreDeSiempre} pide que le quiten de la lista de los Eternos de ${m.siglasDeOrg(c.org)}: «No voy a examinarme de esto».');
          return 'La carta tiene dos líneas. Tardan más en creérsela que en leerla.\nYa no te votarán. Ya no esperarás junio.';
        },
      );

  RandomEvent _presentarAOtro(Eterno e) {
    final String n = nombreDeId(e.quien);
    return RandomEvent(
      'Di tú mi nombre',
      '$n entra en los Eternos de ${siglasDeOrg(e.org)}. Te llama a las once de la noche.\n«Tiene que ser alguien que estuviera allí. ¿Lo dices tú?».',
      'Ir y presentarle',
      'Decirle que no puedes',
      (m) {
        m._ya(EscenaDeLaHistoria.presentarAOtro);
        e.presenta = m.tuNombreDeSiempre;
        m.parar(4, 'la ceremonia');
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, e.quien], importancia: 4, datos: {'que': 'lePresentas'});
        m.asi(Rasgo.lealtad, 5);
        m.currentFighter.gainFollowers(6000);
        return 'Llevas el discurso doblado en ocho.\nNo lo miras. Cuentas lo que pasó, y $n se tapa la cara.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.presentarAOtro);
        e.presenta = 'Un vídeo';
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, e.quien], importancia: 3, datos: {'que': 'lePresentas'});
        return '«Nada, tranquilo. Ya pongo un vídeo».\nEsa noche buscas la retransmisión. Hay un hueco de tres segundos donde iba tu nombre.';
      },
      optionC: 'Que suba quien le enseñó, y tú al lado',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.presentarAOtro);
        final int maestro = m.linajes.maestrosDe(e.quien).firstOrNull?.maestro ?? 0;
        // De un maestro del que no queda ni el nombre no se puede ir a buscar.
        final String suNombre = maestro > 0 && maestro != m.tuId ? m.nombreDeId(maestro) : '';
        e.presenta = suNombre.isEmpty ? m.tuNombreDeSiempre : suNombre;
        m.parar(2, 'la ceremonia');
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, e.quien], importancia: 3, datos: {'que': 'lePresentas'});
        m.asi(Rasgo.humildad, 4);
        return e.presenta == m.tuNombreDeSiempre
            ? 'No hay nadie más. «Entonces tú», dice.\nSubes. Dices su nombre despacio, para que dure.'
            : 'Vas a buscar a ${e.presenta} en coche.\nHabla él. Tú le sujetas el micro, que le tiembla la mano.';
      },
    );
  }

  RandomEvent _tuVoto(Candidato amigo, Candidato mejor) {
    final String a = nombreDeId(amigo.quien), b = nombreDeId(mejor.quien);
    void sube(Candidato c, int n) => c.meritos = c.meritos.con(Criterio.titulos, c.meritos[Criterio.titulos] + n).con(Criterio.rivales, c.meritos[Criterio.rivales] + n);
    return RandomEvent(
      'El sobre de los que votan',
      'Los que están en el muro votan. Este año te mandan el sobre.\nEn la lista está $a, que es de los tuyos. Y $b, que hizo más. Solo puedes marcar uno.',
      'Marcar a $a',
      'Marcar a $b',
      (m) {
        m._ya(EscenaDeLaHistoria.tuVoto);
        sube(amigo, 10);
        m.asi(Rasgo.lealtad, 4);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, amigo.quien], importancia: 3, datos: {'que': 'voto'});
        return 'Cierras el sobre deprisa.\n$a nunca te pregunta. Te manda un jamón en Navidad.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.tuVoto);
        sube(mejor, 10);
        m.asi(Rasgo.responsabilidad, 4);
        m.gestoAnte(Mirada.historia, 5);
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, amigo.quien], importancia: 2, datos: {'que': 'voto'});
        return 'Los votos son secretos. Dura dos semanas.\n$a te saluda igual que siempre, un segundo más tarde que siempre.';
      },
      optionC: 'Devolverlo en blanco',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.tuVoto);
        m.asi(Rasgo.prudencia, 3);
        m.gestoAnte(Mirada.medios, -3);
        return 'En el acta pone: un voto en blanco. Todo el mundo sabe de quién.\nNadie te lo reprocha. Nadie te lo agradece.';
      },
    );
  }

  // ── Lo que queda ──────────────────────────────────────────────────────────

  RandomEvent _laComparacion(Pieza p, int quien) {
    final String n = nombreDeId(quien);
    return RandomEvent(
      'Quién era mejor',
      'Un programa pone tu foto junto a la de $n. Los dos fuisteis campeones de ${siglasDeOrg(p.org)} en el mismo peso.\nTe llaman en directo. «¿Tú o ${n.split(' ').first}?».',
      'Decir que tú',
      'Decir que $n',
      (m) {
        m._ya(EscenaDeLaHistoria.laComparacion);
        m.asi(Rasgo.autoconfianza, 4);
        m.currentFighter.gainFollowers(9000);
        m.recordar(TipoDeHecho.provocacion, quien: [m.tuId, quien], importancia: 2, datos: {'que': 'comparacion'});
        if (m.persona(quien) != null) m.calentar(n, 15);
        return '«Yo. Y él también lo sabe».\nEl vídeo dura nueve segundos. Lo ven tres millones.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.laComparacion);
        m.asi(Rasgo.humildad, 4);
        m._fieles(4);
        m.recordar(TipoDeHecho.respeto, quien: [m.tuId, quien], importancia: 3, datos: {'que': 'comparacion'});
        return 'El presentador esperaba otra cosa y se queda sin programa.\n$n te manda un mensaje: «No era verdad. Gracias».';
      },
      optionC: 'Decir que no pelearon contra la misma gente',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.laComparacion);
        m.gestoAnte(Mirada.medios, 3);
        m.gestoAnte(Mirada.historia, 5);
        return 'Hablas cuatro minutos de reglas, de pesos y de quién había entonces.\nLo cortan a veinte segundos. Los que saben buscan los otros tres y pico.';
      },
    );
  }

  RandomEvent _elLibro(int quien) {
    final String n = nombreDeId(quien);
    final int adelanto = redondeaCien((currentFighter.socialMediaFollowers * 0.04).clamp(4000, 150000));
    return RandomEvent(
      'Capítulo nueve',
      'Una editorial te da ${enDolares(adelanto)} por tu vida. Han leído el borrador.\n«El capítulo nueve es el libro», dicen. El nueve es lo que te hizo $n.',
      'Publicarlo entero',
      'Quitar el capítulo nueve',
      (m) {
        m._ya(EscenaDeLaHistoria.elLibro);
        m.apuntar('Libro', adelanto);
        m.recordar(TipoDeHecho.provocacion, quien: [m.tuId, quien], importancia: 4, datos: {'que': 'libro'});
        m.cercano(quien)?.acercar(-30);
        m.gestoAnte(Mirada.medios, 6);
        m.asi(Rasgo.lealtad, -4);
        return 'Se vende. Se vende muchísimo.\n$n compra uno, lo lee de pie en la tienda y lo deja en su sitio.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.elLibro);
        final int menos = redondeaCien(adelanto * 0.45);
        m.apuntar('Libro', menos);
        m.asi(Rasgo.tolerancia, 5);
        m._animo(4);
        return 'Te pagan ${enDolares(menos)}: sin el nueve vale menos.\nEl libro pasa del ocho al diez. Quien tenga que darse cuenta, se dará.';
      },
      optionC: 'Mandárselo antes a $n',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.elLibro);
        final int algo = redondeaCien(adelanto * 0.7);
        m.apuntar('Libro', algo);
        m.recordar(TipoDeHecho.reencuentro, quien: [m.tuId, quien], importancia: 3, datos: {'que': 'libro'});
        m.cercano(quien)?.acercar(12);
        m.asi(Rasgo.responsabilidad, 3);
        return 'Vuelve con notas al margen. Una fecha mal, un nombre mal. Al final: «Fue así. Lo siento».\nLo publicáis con las notas. Te dan ${enDolares(algo)}.';
      },
    );
  }

  RandomEvent _tuCalle() => RandomEvent(
        'La placa de la esquina',
        'El ayuntamiento quiere ponerle tu nombre a una calle. La del polideportivo donde empezaste.\nEl concejal sonríe. El tejado del polideportivo tiene un cubo debajo.',
        'Ir a descubrir la placa',
        'Que se gasten eso en el tejado',
        (m) {
          m._ya(EscenaDeLaHistoria.tuCalle);
          m.vitrina.meter(Pieza(id: 'q|calle|${m.tuId}', tipo: TipoDePieza.placa, nombre: 'Tu calle', de: m.tuId, cuando: m.mesDeHoy));
          m._animo(8);
          m.gestoAnte(Mirada.aficion, 4);
          m.ponerHito(TipoHito.vida, 'Una calle lleva tu nombre');
          final Cercano? c = m.conVida ? m.casa.estan.where((c) => c.papel.padres || c.papel.hermanos).firstOrNull : null;
          return c == null
              ? 'Tiras de la cortinilla y se atasca. A la tercera sale.\nUn vecino hace una foto a la placa, no a ti.'
              : 'Tiras de la cortinilla y se atasca. A la tercera sale.\n${c.nombre} hace una foto a la placa, no a ti.';
        },
        (m) {
          m._ya(EscenaDeLaHistoria.tuCalle);
          m._fieles(10);
          m.asi(Rasgo.humildad, 5);
          m.noticia('${m.tuNombreDeSiempre} cambia una calle con su nombre por el tejado del polideportivo de su barrio.');
          return 'Al concejal se le va la sonrisa. Hay testigos: arreglan el tejado.\nEn la esquina alguien escribe tu nombre con rotulador. Lo borran. Lo vuelven a escribir.';
        },
        optionC: 'Que lleve el nombre de quien te enseñó',
        onOptionC: (m) {
          m._ya(EscenaDeLaHistoria.tuCalle);
          final int maestro = m.linajes.maestrosDe(m.tuId).firstOrNull?.maestro ?? 0;
          m.asi(Rasgo.lealtad, 6);
          m.gestoAnte(Mirada.entrenadores, 10);
          if (maestro == 0) return 'Buscas en la memoria al primero que te corrigió la guardia. El conserje.\nLa calle se llama como el conserje. Vino con toda la familia.';
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, maestro], importancia: 4, datos: {'que': 'calle'});
          return 'La placa pone ${m.nombreDeId(maestro)}.\nSe queda mirándola con las manos en los bolsillos. «La letra es fea», dice. No se va en una hora.';
        },
      );

  RandomEvent _elQueTeImita(Fighter f) => RandomEvent(
        'Igual que tú',
        '${f.name}, ${f.age} años, sale con tu música, tu pantalón y tu manera de tocarse la nariz.\nLe preguntan por qué. «Porque de pequeño ponía sus peleas para dormir».',
        'Llamarle',
        'Mandarle tu pantalón',
        (m) {
          m._ya(EscenaDeLaHistoria.elQueTeImita);
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, f], importancia: 3, datos: {'que': 'idolo'});
          f.moverUnaHabilidad(const [kJab, kMovimiento], 2, m.azarDeHistorias);
          m.asi(Rasgo.cooperacion, 3);
          return 'No se cree que seas tú y te cuelga. A la segunda, llora.\nLe dices una cosa: que cambie la música. Mejora desde ese día.';
        },
        (m) {
          m._ya(EscenaDeLaHistoria.elQueTeImita);
          final Pieza? p = m.unaPiezaTuya((p) => p.tipo == TipoDePieza.recuerdo);
          if (p != null) {
            p
              ..donde = DondeEsta.regalada
              ..conQuien = f.name;
          }
          m.recordar(TipoDeHecho.respeto, quien: [f, m.tuId], importancia: 3, datos: {'que': 'idolo'});
          m.currentFighter.gainFollowers(5000);
          return p == null
              ? 'Le mandas el de la última pelea. Le queda grande.\nPelea con él. La foto le da la vuelta al mundo.'
              : 'Metes también en la caja ${p.nombre.toLowerCase()}.\nLos cuelga en su cuarto. La foto le da la vuelta al mundo.';
        },
        optionC: 'Decir en público que todavía no es nadie',
        onOptionC: (m) {
          m._ya(EscenaDeLaHistoria.elQueTeImita);
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId, f], importancia: 3, datos: {'que': 'idolo'});
          m.asi(Rasgo.ego, 5);
          m._fieles(-5);
          f.moverUnaHabilidad(const [kCruzado, kGancho], 2, m.azarDeHistorias);
          m.calentar(f.name, 25);
          return 'Lo ve en el vestuario, con la cinta a medio poner.\nEsa noche no se toca la nariz. Y gana de una manera que no es la tuya.';
        },
      );

  RandomEvent _laManera(int maestro) {
    final String n = nombreDeId(maestro);
    return RandomEvent(
      'Así se ha hecho siempre',
      '$n te enseñó de una manera: dos horas de lo mismo, sin música y sin explicar.\nTu gente te pide otra. En la pared aún está su frase.',
      'Seguir con la de $n',
      'Hacerlo a tu manera',
      (m) {
        m._ya(EscenaDeLaHistoria.laManeraDeTuMaestro);
        m.entrenador?.confianza = ((m.entrenador?.confianza ?? 50) - 5).clamp(0, 100);
        if (!m.entrenador!.sinPupilo) m.currentFighter.moverUnaHabilidad(const [kJab, kSprawl, kControlSuelo], 2, m.azarDeHistorias);
        m.recordar(TipoDeHecho.respeto, quien: [m.tuId, maestro], importancia: 3, datos: {'que': 'suManera'});
        m.asi(Rasgo.disciplina, 4);
        return 'Se quejan un mes. Al segundo dejan de quejarse.\nAl tercero, uno corrige a otro con las palabras de $n. No sabe de quién son.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.laManeraDeTuMaestro);
        m.entrenador?.confianza = ((m.entrenador?.confianza ?? 50) + 9).clamp(0, 100);
        m.asi(Rasgo.adaptabilidad, 4);
        m.recordar(TipoDeHecho.cambio, quien: [m.tuId], importancia: 2, datos: {'que': 'tuManera'});
        return 'Pintas encima de la frase. La primera semana es un caos.\n$n pasa por la puerta, escucha la música y sigue andando. Pero sonríe.';
      },
      optionC: 'Invitar a $n a dar una clase',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.laManeraDeTuMaestro);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, maestro], importancia: 3, datos: {'que': 'clase'});
        if (!m.entrenador!.sinPupilo) m.currentFighter.moverUnaHabilidad(const [kJab, kMovimiento], 1, m.azarDeHistorias);
        m.entrenador?.confianza = ((m.entrenador?.confianza ?? 50) + 4).clamp(0, 100);
        return 'Entra, apaga la música y no dice buenas tardes.\nA la salida, los chavales te miran distinto: ahora saben de dónde vienes.';
      },
    );
  }

  RandomEvent _elAlumnoDeEnfrente(int alumno) {
    final String n = nombreDeId(alumno);
    return RandomEvent(
      'Al otro lado de la calle',
      '$n, que aprendió contigo, ha alquilado el local de enfrente. Desde tu puerta se lee el cartel.\nHay dos de los tuyos mirando el escaparate.',
      'Cruzar y ayudarle a colgar los sacos',
      'Bajar los precios',
      (m) {
        m._ya(EscenaDeLaHistoria.elAlumnoDeEnfrente);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, alumno], importancia: 4, datos: {'que': 'enfrente'});
        m.pagarCadaMes('Los que se van enfrente', -redondeaCien(m.costeDeTuGimnasio * 0.05 + 100), 12);
        m.gestoAnte(Mirada.entrenadores, 9);
        m.asi(Rasgo.generosidad, 5);
        return 'Se te van unos cuantos y lo notas en caja un año.\nLos sacos los cuelga con tu nudo. La escuela ya no cabe en un solo lado de la calle.';
      },
      (m) {
        m._ya(EscenaDeLaHistoria.elAlumnoDeEnfrente);
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, alumno], importancia: 3, datos: {'que': 'enfrente'});
        m.pagarCadaMes('La guerra de precios', -redondeaCien(m.costeDeTuGimnasio * 0.12 + 200), 6);
        m.asi(Rasgo.competitividad, 5);
        return 'Medio año de carteles tapando carteles.\n$n cierra en primavera. En el escaparate deja tu primera foto juntos, mirando hacia tu puerta.';
      },
      optionC: 'Proponerle una sola puerta',
      onOptionC: (m) {
        m._ya(EscenaDeLaHistoria.elAlumnoDeEnfrente);
        m.recordar(TipoDeHecho.juntos, quien: [alumno, m.tuId], importancia: 3, datos: {'que': 'socioDeGimnasio'});
        m.pagarCadaMes('La clase de $n', redondeaCien(m.costeDeTuGimnasio * 0.06 + 150), 12);
        m.gestoAnte(Mirada.gimnasio, 6);
        return 'Lleva las clases de la tarde. Trae a los suyos.\nEl local de enfrente se queda con el cartel puesto y las luces apagadas.';
      },
    );
  }
}
