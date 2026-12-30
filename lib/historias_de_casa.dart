// Las decisiones que pesan: tu familia, el amigo de siempre, lo que callas y lo
// que cuentas. Siguen las reglas de lib/historias.dart, y además:
//
//   · Ninguna opción es la buena evidente. Lo que se gana y lo que se pierde
//     está en sitios distintos: el cuerpo, la cabeza, el dinero, la gente.
//   · Una parte llega meses o años después.
//   · Quien te falla lo hace por algo que ya se veía: cómo es, cómo estabais o
//     lo que le hiciste.
//   · Lo que haces te va haciendo ([LosTuyosEnLaPartida.asi]) y cambia cómo te
//     ven.
//
// Una frase por línea: cada una se traduce entera. (test/historias_de_casa_test.dart)
part of 'historias_escenas.dart';

typedef _Escena = RandomEvent?;

/// Aplica lo que cambia hoy y lo cuenta en una línea aparte. Si no peleas tú,
/// lo tuyo no se le carga a tu pupilo.
String _deja(Manager m, {int moral = 0, int fatiga = 0, int dinero = 0, int seguidores = 0, int promotora = 0, int iq = 0, int cardio = 0, int pegada = 0, int lucha = 0, int disciplina = 0,
    int potencia = 0,    int techo = 0, int ritmo = 0, int meses = 0, int kilos = 0, String porque = ''}) {
  final Efecto e = Efecto(m);
  if (dinero != 0) e.dinero(dinero);
  if (m.peleasTu) {
    if (moral != 0) e.moral(moral);
    if (fatiga != 0) e.fatiga(fatiga);
    if (promotora != 0 && m.currentLeague != null) e.promotora(promotora);
    if (seguidores != 0) e.seguidores(seguidores);
    // Lo que además te hace mejor o peor. Lo que sube tiene tope al año.
    if (iq != 0) e.iq(iq);
    if (cardio != 0) e.cardio(cardio);
    if (pegada != 0) e.pegada(pegada);
    if (potencia != 0) e.potencia(potencia);
    if (lucha != 0) e.lucha(lucha);
    if (disciplina != 0) e.disciplina(disciplina);
  }
  // Hasta dónde llegas y lo rápido que mejoras: en su línea, con sus palabras.
  if (kilos != 0 && m.peleasTu) m.cambiarDePeso(kilos.toDouble());
  return [
    e.deHoy,
    if (kilos != 0 && m.peleasTu)
      kilos == 1 ? 'Un kilo más en la báscula.' : kilos > 1 ? '$kilos kilos más en la báscula.' : kilos == -1 ? 'Un kilo menos en la báscula.' : '${-kilos} kilos menos en la báscula.',
    if (techo != 0) m.moverTecho(techo, porque),
    if (ritmo != 0) m.cambiarElRitmo(ritmo, meses, porque),
  ].where((x) => x.isNotEmpty).join('\n');
}

extension EscenasDeCasa on Manager {
  // ── A quién le puede pasar ────────────────────────────────────────────────

  (Fighter?, int, Hecho?)? _candidatoDeCasa(TipoDeHistoria t) {
    if (!conVida) return null;
    asegurarLosTuyos();
    final Random r = azarDeHistorias;
    bool libre(int id) => historias.puedeEmpezar(id, _mesDeHoy, tipo: t);
    (Fighter?, int, Hecho?)? uno(Iterable<Cercano> gente) {
      final l = [for (final c in gente) if (libre(idDeCercano(c))) c];
      return l.isEmpty ? null : (null, idDeCercano(l[r.nextInt(l.length)]), null);
    }

    (Fighter?, int, Hecho?)? peleador(Iterable<Fighter> gente) {
      final l = [for (final f in gente) if (!identical(f, currentFighter) && libre(idDe(f))) f];
      if (l.isEmpty) return null;
      final Fighter f = l[r.nextInt(l.length)];
      return (f, idDe(f), null);
    }

    final int fans = currentFighter.socialMediaFollowers;
    final Iterable<Cercano> estan = losQueLlaman;
    final bool caiste = currentFighter.history.firstOrNull?.result == 'L';
    switch (t) {
      case TipoDeHistoria.hospital:
        // Hacen falta años o que la salud ya diera avisos.
        return uno([
          for (final c in estan)
            if (c.papel.padres && c.edad(year) >= 48 && r.nextInt(100) < (78 - c.salud) * 2) c,
        ]);
      case TipoDeHistoria.negocioAMedias:
        if (money < 15000) return null;
        return uno([
          for (final c in estan)
            if ((c.papel.hermanos || c.papel == Papel.amigo) && c.edad(year) >= 21 && c.cerca >= 40) c,
        ]);
      case TipoDeHistoria.tuNombre:
        if (fans < 20000) return null;
        return uno([for (final c in estan) if ((c.papel.hermanos || c.papel == Papel.amigo) && c.edad(year) >= 18) c]);
      case TipoDeHistoria.exclusiva:
        if (fans < 30000) return null;
        return uno([for (final c in estan) if (c.papel == Papel.amigo || c.papel.hermanos) c]);
      case TipoDeHistoria.coartada:
        return uno([
          for (final c in estan)
            if ((c.papel == Papel.amigo || c.papel.hermanos) && c.edad(year) >= 20 && c.cerca >= 45) c,
        ]);
      case TipoDeHistoria.prometeme:
        if (!caiste || !isKoMethod(currentFighter.history.first.method) || (currentFighter.age < 28 && derrotasSeguidas(currentFighter) < 2)) {
          return null;
        }
        return uno([for (final c in estan) if (c.papel.padres && c.cerca >= 35) c]);
      case TipoDeHistoria.otraCiudad:
        if (vida.estado != EstadoSentimental.pareja && vida.estado != EstadoSentimental.casado) return null;
        // Quien tiene un gimnasio, o entrena a otros, no se lo lleva en una caja.
        if (playerGym != null || entrenando) return null;
        return uno([for (final c in estan) if (c.papel == Papel.pareja) c]);
      case TipoDeHistoria.enElColegio:
        return uno([for (final c in estan) if (c.papel == Papel.hijo && c.edad(year) >= 7 && c.edad(year) <= 15) c]);
      case TipoDeHistoria.amigoEnElEquipo:
        if (money < 20000 || !isProfessional) return null;
        return uno([for (final c in estan) if (c.papel == Papel.amigo && c.cerca >= 45) c]);
      case TipoDeHistoria.secreto:
        return peleador([for (final f in equipo) if (delMundo(f.name) != null) f]);
      case TipoDeHistoria.loQueSabes:
        if (fans < 15000) return null;
        return peleador([
          for (final n in {...companeros, ...rivals})
            if (n != scheduledFight?.opponent.name)
              if (delMundo(n) case final Fighter f) f,
        ]);
      case TipoDeHistoria.nadieLoVeLimpio:
        final ScheduledFight? sf = scheduledFight;
        if (sf == null || sf.isKotsFight || sf.boxeo || sf.kick || weeksUntilFight() < 4 || weeksUntilFight() > 14) return null;
        final Fighter? f = delMundo(sf.opponent.name);
        return f == null ? null : peleador([f]);
      case TipoDeHistoria.elPrimerGimnasio:
        if (money < 12000 || currentFighter.wins + currentFighter.losses < 8) return null;
        // Es el de tu barrio: si ya cerró, o ya lo salvaste, está contada.
        if (consecuencias.cerrados.contains(_kBarrio) || consecuencias.sinCuota.contains(_kBarrio)) return null;
        return uno([for (final c in estan) if (c.papel == Papel.mentor) c]);
      case TipoDeHistoria.paraQue:
        // Tras una mala racha, al llegar arriba o cuando el reloj aprieta.
        final bool momento = peleasTu
            ? derrotasSeguidas(currentFighter) >= 2 || (currentLeague != null && currentFighter.rank == 0) || currentFighter.age >= 32
            : r.nextInt(3) == 0;
        if (!momento) return null;
        final l = estan.where((c) => c.papel != Papel.hijo && libre(idDeCercano(c))).toList()
          ..sort((a, b) => b.cerca.compareTo(a.cerca));
        return l.isEmpty ? null : (null, idDeCercano(l.first), null);
      case TipoDeHistoria.vivirSolo:
        final padres = [for (final c in estan) if (c.papel.padres) c];
        if (padres.length != 1) return null;
        return uno([for (final c in padres) if (c.edad(year) >= 70 || c.salud < 45) c]);
      case TipoDeHistoria.amigoCampeon:
        if (scheduledFight != null || rivalPedido != null || currentLeague == null) return null;
        final int yo = currentFighter.rank;
        return peleador([
          for (final f in equipo)
            if (f.weightClass == currentFighter.weightClass && _ligaDe(f)?.acronym == currentLeague!.acronym)
              if ((f.rank == 0 && yo >= 1 && yo <= 6) || (yo == 0 && f.rank >= 1 && f.rank <= 4)) f,
        ]);
      default:
        return null;
    }
  }

  // ── Lo que se lee en cada etapa ───────────────────────────────────────────

  _Escena _escenaDeCasa(Historia h, String el) {
    final Cercano? c = cercano(h.quien);
    final bool primera = h.etapa == Etapa.encuentro;
    // Quien ya no está no vuelve a llamar. Lo del hospital sigue con los demás.
    if (c != null && !c.esta && h.tipo != TipoDeHistoria.hospital) return _cerrar(h);
    return switch (h.tipo) {
      TipoDeHistoria.hospital => primera ? _hospital(h, c!) : _hospitalDespues(h, c!),
      TipoDeHistoria.negocioAMedias => primera ? _negocio(h, c!) : _negocioDespues(h, c!),
      TipoDeHistoria.tuNombre => primera ? _tuNombre(h, c!) : _tuNombreDespues(h, c!),
      TipoDeHistoria.exclusiva => primera ? _exclusiva(h, c!) : _exclusivaDespues(h, c!),
      TipoDeHistoria.coartada => primera ? _coartada(h, c!) : _coartadaDespues(h, c!),
      TipoDeHistoria.prometeme => primera ? _prometeme(h, c!) : _prometemeDespues(h, c!),
      TipoDeHistoria.otraCiudad => primera ? _otraCiudad(h, c!) : _otraCiudadDespues(h, c!),
      TipoDeHistoria.enElColegio => primera ? _colegio(h, c!) : _colegioDespues(h, c!),
      TipoDeHistoria.amigoEnElEquipo => primera ? _amigoEquipo(h, c!) : _amigoEquipoDespues(h, c!),
      TipoDeHistoria.elPrimerGimnasio => primera ? _primerGimnasio(h, c!) : _primerGimnasioDespues(h, c!),
      TipoDeHistoria.paraQue => primera ? _paraQue(h, c!) : _paraQueDespues(h, c!),
      TipoDeHistoria.vivirSolo => primera ? _vivirSolo(h, c!) : _vivirSoloDespues(h, c!),
      TipoDeHistoria.secreto => primera ? _secreto(h, el) : _secretoDespues(h, el),
      TipoDeHistoria.loQueSabes => primera ? _loQueSabes(h, el) : _loQueSabesDespues(h, el),
      TipoDeHistoria.nadieLoVeLimpio => primera ? _nadieLoVeLimpio(h, el) : _nadieLoVeLimpioDespues(h, el),
      TipoDeHistoria.amigoCampeon => primera ? _amigoCampeon(h, el) : _amigoCampeonDespues(h, el),
      _ => null,
    };
  }

  /// La pelea que hay encima, en una frase. Vacío si no hay.
  /// Un torneo es dentro de meses y no es contra nadie: solo cuenta si está cerca.
  String get _yHayPelea => !peleasTu || scheduledFight == null
      ? ''
      : esDiaDeTorneo
          ? (_torneoCerca ? '${orgDeLaNoche!.nombre}: faltan ${weeksUntilFight() * 2} días.' : '')
          : 'La pelea contra ${scheduledFight!.opponent.name} es en ${weeksUntilFight() * 2} días.';

  bool get _torneoCerca => esDiaDeTorneo && weeksUntilFight() <= 20;

  /// El otro que cuenta en casa, si lo hay.
  Cercano? _otroDeCasa(Cercano menos) =>
      casa.estan.where((c) => c != menos && (c.papel.hermanos || c.papel.padres)).firstOrNull;

  void _bien(Historia h, Cercano c, int n, [Desenlace d = Desenlace.amistad]) {
    c.acercar(n);
    if (c.papel == Papel.pareja) {
      vida.tension = (vida.tension - n).clamp(0, 100);
      confiar((n / 3).round());
    }
    acabarHistoria(h, d);
  }

  void _mal(Historia h, Cercano c, int n, [Desenlace d = Desenlace.distancia]) {
    c.acercar(-n);
    if (c.papel == Papel.pareja) {
      vida.tension = (vida.tension + n).clamp(0, 100);
      confiar(-(n / 2).round());
    }
    acabarHistoria(h, d);
  }

  bool _suerte(num porCiento) => azarDeHistorias.nextInt(100) < porCiento;

  // ── EL HOSPITAL ───────────────────────────────────────────────────────────

  _Escena _hospital(Historia h, Cercano c) {
    final bool torneo = peleasTu && esDiaDeTorneo && weeksUntilFight() <= 10;
    final bool pelea = peleasTu && scheduledFight != null && !esDiaDeTorneo;
    return RandomEvent(
      'Te llaman del hospital',
      '${c.nombre}, ${c.papel.texto}, lleva desde anoche en el hospital.\n'
          'Los médicos no prometen nada.\n$_yHayPelea',
      pelea ? 'Ir y aplazar la pelea' : torneo ? 'Ir y no competir' : 'Dejarlo todo e ir',
      'Llamar cada noche',
      (m) {
        c.acercar(18);
        m.asi(Rasgo.lealtad, 5);
        m._gesto(h, TipoDeHecho.ayuda);
        m._sigue(h, 8, 8, {'fue': 1});
        if (pelea) {
          m.aplazarPelea(10);
          m.parar(2, 'En el hospital, con los tuyos');
          return 'La promotora te dice que lo entiende. Tarda un segundo de más en decirlo.\n'
              'Duermes tres noches en una silla.\n${_deja(m, promotora: -10, fatiga: 12, cardio: -1)}';
        }
        if (torneo) m.seCaeTuPelea('Está en el hospital, con los suyos.');
        m.parar(2, 'En el hospital, con los tuyos');
        final String r = 'Duermes tres noches en una silla. Cuando abre los ojos, estás.\n${_deja(m, fatiga: 12)}';
        return torneo ? 'El día del torneo leen tu nombre dos veces. Tú no estás.\n$r' : r;
      },
      (m) {
        c.acercar(-6);
        m.asi(Rasgo.ambicion, 4);
        if (pelea || torneo) m.cabezaEnCasa = true;
        m._sigue(h, 8, 8, {'fue': 0});
        return 'Dice que está bien, que no te preocupes. Al colgar, no te lo crees.\n${_deja(m, moral: -4, disciplina: 1)}';
      },
    );
  }

  _Escena _hospitalDespues(Historia h, Cercano c) {
    final bool fuiste = h.datos['fue'] == 1;
    final String n = c.nombre;
    if (h.datos['fin'] == 1) return _loQueNoSeDijo(h, c);
    if (!c.esta) return _cerrar(h);
    // Se decide al llegar, una vez: si el juego se cierra, no se vuelve a tirar.
    final int sale = h.datos['sale'] ??= azarDeHistorias.nextDouble() < riesgoDeNoSalir(c.salud, c.edad(year)) ? 0 : 1;
    final Cercano? otro = _otroDeCasa(c);
    if (sale == 0) {
      return RandomEvent(
        fuiste ? 'Estabas allí' : 'No llegaste a tiempo',
        fuiste
            ? '$n se va una madrugada, sin ruido.\nLo último que hablasteis fue de una tontería. Os reísteis.'
            : 'El teléfono suena a las cinco de la mañana.\n$n ha muerto, y tú estabas a cientos de kilómetros.',
        fuiste ? 'Decir unas palabras en el funeral' : 'Ir y aguantar las miradas',
        fuiste ? 'Quedarte junto a los tuyos, sin hablar' : 'Dedicarle la próxima pelea',
        (m) {
          m._deLuto(c);
          otro?.acercar(fuiste ? 12 : -8);
          if (!fuiste && otro != null) {
            m._sigue(h, 250, 200, {'fin': 1, 'otro': m.idDeCercano(otro)});
          } else {
            m.acabarHistoria(h, Desenlace.pasado);
          }
          return fuiste
              ? 'Se te corta la voz a la mitad. Nadie mira el reloj.\n${_deja(m, moral: -10)}'
              : 'Nadie te dice nada. Eso es lo peor.\n${_deja(m, moral: -14)}';
        },
        (m) {
          m._deLuto(c);
          if (fuiste) {
            otro?.acercar(9);
            m.acabarHistoria(h, Desenlace.pasado);
            return 'Hay abrazos que duran más de lo normal. No hace falta decir nada.\n${_deja(m, moral: -10)}';
          }
          otro?.acercar(-16);
          m.casa.promesas['dedicada'] = [h.quien, m.currentAbsWeek];
          if (otro != null) {
            m._sigue(h, 250, 200, {'fin': 1, 'otro': m.idDeCercano(otro)});
          } else {
            m.acabarHistoria(h, Desenlace.distancia);
          }
          return 'Escribes su nombre en la cinta de las manos. En casa preguntan por qué no viniste.\n${_deja(m, moral: -8)}';
        },
      );
    }
    final int coste = _pago(0.12, 1500, 20000);
    return RandomEvent(
      fuiste ? '$n vuelve a casa' : 'Ha salido adelante sin ti',
      fuiste
          ? '$n sale del hospital, pero necesitará ayuda unos meses.'
          : '$n ya está en casa.\nCuando llamas, se pone otra persona. Dice que está descansando.',
      fuiste ? 'Pagar a alguien que le ayude' : 'Presentarte con la maleta',
      fuiste ? 'Turnarte con los tuyos' : 'Mandar dinero',
      (m) {
        c.salud = (c.salud + 12).clamp(5, 90);
        if (fuiste) {
          m._bien(h, c, 4);
          return 'La primera semana protesta. La segunda ya son íntimos.\n${_deja(m, dinero: -coste)}';
        }
        m.asi(Rasgo.humildad, 3);
        m._bien(h, c, 14, Desenlace.respeto);
        return 'Abre la puerta y no dice nada. Pone otro plato en la mesa.\n${_deja(m, fatiga: 6, moral: 4)}';
      },
      (m) {
        c.salud = (c.salud + 8).clamp(5, 90);
        if (fuiste) {
          m.asi(Rasgo.responsabilidad, 4);
          otro?.acercar(10);
          m._bien(h, c, 12);
          return 'Martes y jueves son tuyos. Llegas al gimnasio con ojeras.\n${_deja(m, fatiga: 14, moral: 5, disciplina: 1, ritmo: -8, meses: 5, porque: 'Dos días por semana, con los tuyos')}';
        }
        m._mal(h, c, 10);
        return 'El dinero llega. La llamada para dar las gracias, no.\n${_deja(m, dinero: -coste)}';
      },
    );
  }

  /// Casi dos años después, con quien sí estuvo.
  /// Se va, y tú no estás para nada unos días. Con la pelea encima, sales con
  /// la cabeza en otro sitio.
  void _deLuto(Cercano c) {
    seVa(c);
    if (!peleasTu) return;
    if (scheduledFight != null) {
      cabezaEnCasa = true;
    } else {
      parar(4, 'De luto');
    }
  }

  _Escena _loQueNoSeDijo(Historia h, Cercano c) {
    final Cercano? otro = cercano(h.datos['otro'] ?? 0);
    if (otro == null || !otro.esta) return _cerrar(h);
    return RandomEvent(
      'Lo que no se dijo',
      'Es la primera vez que ${otro.nombre} saca el tema.\n«Preguntó por ti hasta el final. Le dije que estabas de camino.»',
      'Escuchar hasta el final',
      'Contar por qué no fuiste',
      (m) {
        m.asi(Rasgo.humildad, 5);
        otro.acercar(20);
        m.acabarHistoria(h, Desenlace.amistad);
        return 'Hablas poco. Al despedirte, ${otro.nombre} te abraza por primera vez en mucho tiempo.\n${_deja(m, moral: 5)}';
      },
      (m) {
        otro.acercar(m.comoEsEl(otro)[Rasgo.tolerancia] >= 50 ? 8 : -12);
        m.acabarHistoria(h, Desenlace.distancia);
        return m.comoEsEl(otro)[Rasgo.tolerancia] >= 50
            ? '«Ya lo sé», dice ${otro.nombre}. «Solo quería que tú también lo supieras.»'
            : '${otro.nombre} se levanta a mitad de frase. Hay cuentas que no salen.\n${_deja(m, moral: -5)}';
      },
    );
  }

  // ── EL NEGOCIO ────────────────────────────────────────────────────────────

  static const List<Oficio> _kOficioDelNegocio = [Oficio.tienda, Oficio.cocina, Oficio.taller, Oficio.obra];
  static const List<String> _kNegocios = ['una tienda de material deportivo', 'una cafetería', 'un taller de motos', 'una empresa de reformas'];

  _Escena _negocio(Historia h, Cercano c) {
    final int pone = h.datos['c'] ??= ((money * 0.12).clamp(4000, 120000) / 500).round() * 500;
    final int cual = h.datos['n'] ??= azarDeHistorias.nextInt(_kNegocios.length);
    final Personalidad p = comoEsEl(c);
    // Lo que se ve venir, si se quiere mirar.
    final int cabeza = p[Rasgo.responsabilidad] + p[Rasgo.disciplina] + p[Rasgo.perseverancia] - 150;
    h.datos['v'] ??= cabeza;
    return RandomEvent(
      '${c.nombre} tiene una idea',
      '${c.nombre}, ${c.papel.texto}, quiere abrir ${_kNegocios[cual]} y te pide ${enDolares(pone)}.\n'
          '${cabeza >= 12 ? 'Trae los números hechos y un local ya mirado.' : cabeza <= -12 ? 'Es la tercera idea en dos años. Las otras no pasaron de la servilleta.' : 'Se le ilumina la cara al contarlo. De los números habláis poco.'}',
      'Poner el dinero',
      'Decir que no',
      (m) {
        c.acercar(8);
        m.asi(Rasgo.generosidad, 4);
        m._gesto(h, TipoDeHecho.ayuda);
        m._sigue(h, 150, 60, {'fue': 1});
        return 'Brindáis con zumo en un local vacío.\n${_deja(m, dinero: -pone)}';
      },
      (m) {
        c.acercar(-7);
        m.asi(Rasgo.prudencia, 3);
        m._sigue(h, 150, 60, {'fue': 0});
        return '«Lo entiendo», dice ${c.nombre}. Y cambia de tema demasiado rápido.';
      },
    );
  }

  _Escena _negocioDespues(Historia h, Cercano c) {
    final int pone = h.datos['c'] ?? 5000;
    final bool pusiste = h.datos['fue'] == 1;
    final int va = h.datos['va'] ??= _suerte((48 + (h.datos['v'] ?? 0)).clamp(12, 88)) ? 1 : 0;
    final String n = c.nombre;
    // Vive de ello, o ya no.
    c.oficio = va == 1 ? _kOficioDelNegocio[(h.datos['n'] ?? 0) % _kOficioDelNegocio.length] : Oficio.buscando;
    if (pusiste && va == 1) {
      final int gana = (pone * 1.7 / 100).round() * 100;
      return RandomEvent(
        'El negocio de $n funciona',
        'Hay cola los sábados.\n$n te enseña las cuentas y te ofrece devolvértelo todo, con tu parte.',
        'Cobrar y cerrar el trato',
        'Dejarle tu parte',
        (m) {
          m._bien(h, c, 6);
          return 'Os dais la mano como dos socios y os reís como dos críos.\n${_deja(m, dinero: gana)}';
        },
        (m) {
          m.asi(Rasgo.generosidad, 6);
          m._bien(h, c, 18);
          return 'Recuperas lo que pusiste y ni un céntimo más. $n tarda en poder hablar.\n${_deja(m, dinero: pone, moral: 6)}';
        },
      );
    }
    if (pusiste) {
      final int deuda = (pone * 0.5 / 100).round() * 100;
      return RandomEvent(
        'El negocio de $n cierra',
        '$n lleva semanas sin cogerte el teléfono.\nTe enteras por un proveedor: debe ${enDolares(deuda)}, y dio tu nombre.',
        'Pagar lo que se debe',
        'Que dé la cara',
        (m) {
          m.asi(Rasgo.responsabilidad, 4);
          m._bien(h, c, 8, Desenlace.respeto);
          return '$n te promete que te lo devolverá. Los dos sabéis que no.\n${_deja(m, dinero: -deuda, moral: -3)}';
        },
        (m) {
          m.gestoAnte(Mirada.comercial, -7);
          c.cosas.add('resentido');
          m._mal(h, c, 20);
          return 'El proveedor lo cuenta donde quieren oírle. $n no aparece en la siguiente comida familiar.\n${_deja(m, seguidores: -2000)}';
        },
      );
    }
    if (va == 1) {
      return RandomEvent(
        'Lo hizo sin ti',
        '$n abrió igual, con un préstamo. Y va bien.\nTe llega la invitación para el segundo local.',
        'Ir y reconocerlo',
        'Mandar unas flores',
        (m) {
          m.asi(Rasgo.humildad, 4);
          m._bien(h, c, 14, Desenlace.respeto);
          return '«No lo vi», le dices. $n te pone un delantal y te manda a servir mesas.\n${_deja(m, moral: 4)}';
        },
        (m) {
          m._mal(h, c, 6);
          return 'Las flores salen en una foto, en una esquina. Tú, no.';
        },
      );
    }
    return RandomEvent(
      'Lo de $n no salió',
      '$n lo intentó por su cuenta y lo ha perdido casi todo.\nNo te lo cuenta: se lo notas.',
      'Ofrecerle ayuda ahora',
      'Callarte lo que piensas',
      (m) {
        m.asi(Rasgo.generosidad, 4);
        m._bien(h, c, 14);
        return 'Le cuesta aceptarlo más que a ti dárselo.\n${_deja(m, dinero: -(pone ~/ 3))}';
      },
      (m) {
        m._mal(h, c, 4, Desenlace.pasado);
        return 'Hay un «te lo dije» en la mesa. Nadie lo coge.';
      },
    );
  }

  // ── TU NOMBRE ─────────────────────────────────────────────────────────────

  _Escena _tuNombre(Historia h, Cercano c) => RandomEvent(
        'Tu cara en un mercadillo',
        'Un aficionado te pide que le firmes una camiseta tuya que no conoces.\n'
            'La vende ${c.nombre}, ${c.papel.texto}. Lleva meses haciéndolo.',
        'Dejarlo pasar',
        'Pararlo hoy',
        (m) {
          c.acercar(3);
          m._sigue(h, 30, 30, {'fue': 1});
          return 'Te guardas la camiseta. La costura es horrible.';
        },
        (m) {
          c.acercar(-9);
          m.asi(Rasgo.profesionalidad, 3);
          m._sigue(h, 30, 30, {'fue': 0});
          return '«Pensé que te haría gracia», dice ${c.nombre}. No os la hace a ninguno.';
        },
      );

  _Escena _tuNombreDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    if (h.datos['fue'] == 1) {
      final int multa = _pago(0.1, 1500, 25000);
      final String marca = activeSponsors.firstOrNull?.sponsor.name ?? '';
      return RandomEvent(
        'Una carta de abogados',
        '${marca.isEmpty ? 'La promotora tiene los derechos de tu imagen y ha visto las camisetas.' : '$marca paga por tu imagen y ha visto las camisetas.'}\n'
            'Quieren saber quién las hace.',
        'Decir que fue idea tuya',
        'Dar el nombre de $n',
        (m) {
          m.asi(Rasgo.lealtad, 6);
          m.gestoAnte(Mirada.comercial, -8);
          m._bien(h, c, 20);
          return 'Pagas tú y firmas un papel feo. $n no lo olvidará.\n${_deja(m, dinero: -multa)}';
        },
        (m) {
          m.asi(Rasgo.lealtad, -6);
          m.gestoAnte(Mirada.comercial, 3);
          c.cosas.add('resentido');
          m._mal(h, c, 26);
          return 'La carta llega a otra dirección. Esa noche no contesta nadie en el grupo de la familia.\n${_deja(m, moral: -5)}';
        },
      );
    }
    return RandomEvent(
      'El silencio de $n',
      'Desde lo de las camisetas, $n te contesta con monosílabos.',
      'Proponerle hacerlo bien, a medias',
      'Esperar a que se le pase',
      (m) {
        m.asi(Rasgo.generosidad, 3);
        m._bien(h, c, 16);
        return 'Con contrato, con etiqueta y con una costura decente. Se vende.\n${_deja(m, dinero: m._pago(0.15, 1000, 30000), seguidores: 1500)}';
      },
      (m) {
        final bool pasa = m.comoEsEl(c)[Rasgo.tolerancia] >= 48;
        pasa ? m._bien(h, c, 4, Desenlace.pasado) : m._mal(h, c, 8);
        return pasa ? 'Un domingo vuelve a hacer una broma. Ya está.' : 'No se le pasa. Es de guardarlas.';
      },
    );
  }

  // ── LA EXCLUSIVA ──────────────────────────────────────────────────────────

  _Escena _exclusiva(Historia h, Cercano c) {
    final Personalidad p = comoEsEl(c);
    // Lo contó él, si había de dónde: lo que le tira el dinero, lo poco que os
    // veis o lo que le hiciste. Si no, fue otro.
    final int motivos = (p[Rasgo.materialismo] - p[Rasgo.lealtad]) ~/ 2 +
        (55 - c.cerca) +
        (c.cosas.contains('resentido') ? 35 : 0) +
        (c.oficio == Oficio.buscando ? 15 : 0);
    h.datos['f'] ??= _suerte((38 + motivos).clamp(8, 90)) ? 1 : 0;
    return RandomEvent(
      'Eso solo lo sabía una persona',
      'Un programa cuenta algo tuyo con pelos y señales: las noches sin dormir, el miedo antes de salir.\n'
          'Solo se lo habías contado a ${c.nombre}, ${c.papel.texto}.'
          '${c.cerca < 45 ? '\nHace tiempo que casi no os veis.' : c.oficio == Oficio.buscando ? '\nSabes que anda sin trabajo.' : ''}',
      'Preguntárselo a la cara',
      'Dejar de hablarle',
      (m) {
        m.asi(Rasgo.prudencia, 3);
        m._sigue(h, 3, 4, {'fue': 1});
        return 'Le escribes: «Tenemos que vernos». Contesta con un «vale» y nada más.\n${_deja(m, moral: -4)}';
      },
      (m) {
        c.acercar(-30);
        m.asi(Rasgo.impulsividad, 4);
        m._sigue(h, 90, 90, {'fue': 0});
        return 'Bloqueas su número. En el gimnasio pegas más fuerte de la cuenta.\n${_deja(m, moral: -6, pegada: 1, disciplina: -2, ritmo: -8, meses: 3, porque: 'Entrenar con rabia')}';
      },
    );
  }

  _Escena _exclusivaDespues(Historia h, Cercano c) {
    final bool preguntaste = h.datos['fue'] == 1, culpable = h.datos['f'] == 1;
    final String n = c.nombre;
    if (preguntaste && culpable) {
      return RandomEvent(
        '$n baja la mirada',
        c.cosas.contains('resentido')
            ? '«Cuando te necesité, miraste para otro lado», dice $n.\nNo pide perdón. Tampoco lo niega.'
            : '«Me hacía falta el dinero», dice $n.\n«Pensé que no te enterarías nunca.»',
        'Perdonarle',
        'Levantarte de la mesa',
        (m) {
          m.asi(Rasgo.generosidad, 5);
          c.cosas.remove('resentido');
          m._bien(h, c, 12, Desenlace.respeto);
          return 'Tardáis en volver a hablar de cosas importantes. Pero habláis.';
        },
        (m) {
          m._mal(h, c, 40);
          return 'Dejas el dinero del café encima de la mesa. Son muchos años en un gesto.\n${_deja(m, moral: -6)}';
        },
      );
    }
    if (preguntaste) {
      final Cercano? otro = casa.estan
          .where((x) => x != c && (x.papel.hermanos || x.papel == Papel.amigo))
          .fold<Cercano?>(null, (a, b) => a == null || b.cerca < a.cerca ? b : a);
      return RandomEvent(
        'No fue $n',
        '$n te mira como si no te conociera. «¿De verdad has pensado que fui yo?»\n'
            '${otro == null ? 'Un técnico del programa lo confirma: la grabación salió del hotel.' : 'Luego te enseña un mensaje: quien preguntaba por ti en ese programa era ${otro.nombre}.'}',
        'Pedir perdón por dudar',
        otro == null ? 'Denunciar al hotel' : 'Ir a buscar a ${otro.nombre}',
        (m) {
          m.asi(Rasgo.humildad, 6);
          otro?.acercar(-10);
          m._bien(h, c, 10);
          return '«Me ha dolido», dice $n. «Pero has venido a preguntarlo.»';
        },
        (m) {
          c.acercar(-6);
          if (otro == null) {
            m.acabarHistoria(h, Desenlace.pasado);
            return 'Meses de papeles para una disculpa por correo.\n${_deja(m, dinero: m._pago(0.08, 800, 9000))}';
          }
          otro
            ..acercar(-28)
            ..cosas.add('resentido');
          m.acabarHistoria(h, Desenlace.distancia);
          return '${otro.nombre} no abre la puerta. Desde dentro dice que lo hizo por ti, para que se te conociera.\n${_deja(m, moral: -4)}';
        },
      );
    }
    if (!culpable) {
      return RandomEvent(
        'La verdad, tarde',
        'Un cámara que ya no trabaja en aquel programa te lo cuenta sin darle importancia.\n'
            'La grabación salió de un hotel. $n nunca dijo nada.',
        'Ir a su casa',
        'Dejarlo como está',
        (m) {
          m.asi(Rasgo.humildad, 7);
          final bool abre = m.comoEsEl(c)[Rasgo.tolerancia] + c.cerca >= 70;
          abre ? m._bien(h, c, 34) : m._mal(h, c, 0);
          return abre
              ? 'Te deja un rato largo en el portal. Luego baja con dos sillas.\n${_deja(m, moral: 6)}'
              : 'Te escucha desde la puerta. «Meses», dice. «Has tardado meses.» Y cierra despacio.\n${_deja(m, moral: -6)}';
        },
        (m) {
          m.asi(Rasgo.humildad, -6);
          m._mal(h, c, 5);
          return 'Borras el contacto del cámara. El de $n ya lo habías borrado.\n${_deja(m, moral: -5)}';
        },
      );
    }
    return RandomEvent(
      'Una carta de $n',
      'Escrita a mano. Reconoce lo que hizo y dice lo que le pagaron.\nEl dinero va dentro del sobre.',
      'Llamarle',
      'Devolver el sobre sin abrir la boca',
      (m) {
        m.asi(Rasgo.generosidad, 5);
        m._bien(h, c, 26, Desenlace.respeto);
        return 'Habláis cuarenta minutos. Los diez primeros, de nada.\n${_deja(m, moral: 4)}';
      },
      (m) {
        m._mal(h, c, 5);
        return 'El sobre vuelve por donde vino. Al menos ya sabes la verdad.';
      },
    );
  }

  // ── LA COARTADA ───────────────────────────────────────────────────────────

  _Escena _coartada(Historia h, Cercano c) => RandomEvent(
        '«Di que estaba contigo»',
        '${c.nombre}, ${c.papel.texto}, dio un golpe a un coche aparcado y se fue sin dejar una nota.\n'
            'El dueño tiene un testigo. ${c.nombre} se juega el trabajo y te pide que digas que esa noche estabais juntos.',
        'Decir que estabais juntos',
        'No mentir por nadie',
        (m) {
          c.acercar(14);
          m.asi(Rasgo.lealtad, 5);
          m.asi(Rasgo.profesionalidad, -5);
          m._sigue(h, 25, 30, {'fue': 1});
          return 'Lo dices sin pestañear. Te sorprende lo fácil que es.\n${_deja(m, moral: -2, disciplina: -2)}';
        },
        (m) {
          c.acercar(-16);
          m.asi(Rasgo.profesionalidad, 5);
          m._sigue(h, 25, 30, {'fue': 0});
          return '«Tú también has necesitado que alguien callara», dice ${c.nombre}. Y no le falta razón.';
        },
      );

  _Escena _coartadaDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    if (h.datos['fue'] == 1) {
      // Cuanta más gente te conoce, más fácil que alguien te viera en otro sitio.
      final int fama = (log(1 + currentFighter.socialMediaFollowers / 1000) * 7).round();
      final int sale = h.datos['s'] ??= _suerte((24 + fama).clamp(20, 75)) ? 1 : 0;
      if (sale == 1) {
        return RandomEvent(
          'Alguien tenía una foto',
          'Un aficionado se hizo una foto contigo esa misma noche, en otro barrio.\nLa publica sin mala intención. El dueño del coche la ve.',
          'Reconocerlo en público',
          'Decir que te equivocaste de día',
          (m) {
            m.asi(Rasgo.responsabilidad, 6);
            m.gestoAnte(Mirada.profesional, -5);
            m.gestoAnte(Mirada.aficion, 6);
            m._mal(h, c, 6, Desenlace.respeto);
            return 'Tres minutos de vídeo, sin guion. Pagas el coche y das la cara.\n'
                '$n también tiene que darla.\n${_deja(m, dinero: -m._pago(0.05, 900, 5000), moral: -3)}';
          },
          (m) {
            m.asi(Rasgo.profesionalidad, -5);
            m.gestoAnte(Mirada.medios, -9);
            m.gestoAnte(Mirada.comercial, -7);
            m._bien(h, c, 10);
            return 'No se lo cree nadie. A partir de hoy, cada cosa que digas la mirarán dos veces.\n${_deja(m, seguidores: -4000)}';
          },
        );
      }
      return RandomEvent(
        'Nadie se enteró',
        'El asunto se archiva. $n respira.\nEl dueño del coche, un hombre mayor, va ahora en autobús.',
        'Que $n le pague el arreglo',
        'No volver a hablar de ello',
        (m) {
          m.asi(Rasgo.responsabilidad, 5);
          m._bien(h, c, 4, Desenlace.respeto);
          return 'Un sobre sin nombre en un buzón. $n protesta, pero lo echa.\n${_deja(m, moral: 3)}';
        },
        (m) {
          m._bien(h, c, 8);
          return 'Cada vez que ves un autobús te acuerdas. Se te pasará.\n${_deja(m, moral: -3)}';
        },
      );
    }
    c.oficio = Oficio.buscando;
    return RandomEvent(
      '$n se ha quedado sin trabajo',
      'Era lo que temía. No te llama para contártelo.\nTe enteras por la familia de otro.',
      'Buscarle algo',
      'Respetar su silencio',
      (m) {
        m.asi(Rasgo.generosidad, 4);
        c.oficio = Oficio.reparto;
        m._bien(h, c, 18, Desenlace.respeto);
        return 'Llamas a tres personas. La tercera necesita a alguien el lunes.\n${_deja(m, moral: 3)}';
      },
      (m) {
        c.cosas.add('resentido');
        m._mal(h, c, 8);
        return 'Hiciste lo correcto. No sienta como dicen.\n${_deja(m, moral: -2)}';
      },
    );
  }

  // ── PROMÉTEME ─────────────────────────────────────────────────────────────

  _Escena _prometeme(Historia h, Cercano c) {
    final String z = currentFighter.history.first.opponentName;
    return RandomEvent(
      '«No quiero volver a verte así»',
      '${c.nombre}, ${c.papel.texto}, vio la pelea contra $z en directo. Entera.\n'
          '«Prométeme que si vuelve a pasar, lo dejas.»',
      'Prometérselo',
      'Decirle que esto lo decides tú',
      (m) {
        c.acercar(10);
        m.casa.promesas['dejarlo'] = [h.quien, m.currentAbsWeek];
        m._sigue(h, 20, 10, {'fue': 1, 'kos': m._kosEncajados});
        return 'Lo dices mirándole a los ojos. Pesa más que cualquier contrato.\n${_deja(m, moral: 2, iq: 1, pegada: -1, ritmo: -8, meses: 6, porque: 'Una promesa en casa')}';
      },
      (m) {
        c.acercar(-10);
        m.asi(Rasgo.ambicion, 4);
        m._sigue(h, 20, 10, {'fue': 0, 'kos': m._kosEncajados});
        return '${c.nombre} recoge los platos. «Entonces no me invites más.»\n${_deja(m, moral: -3, pegada: 1)}';
      },
    );
  }

  int get _kosEncajados =>
      currentFighter.history.where((r) => r.result == 'L' && isKoMethod(r.method)).length;

  _Escena _prometemeDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    final FightRecord? r = _haPeleado(currentFighter, h);
    if (r == null) return _espera(h, 10);
    final bool prometiste = h.datos['fue'] == 1;
    final bool otraVez = _kosEncajados > (h.datos['kos'] ?? 0);
    if (prometiste && otraVez) {
      return RandomEvent(
        'La promesa',
        'Ha vuelto a pasar. Te despiertas en el vestuario y $n espera a los pies de la camilla.\n'
            'No dice nada. No hace falta.',
        'Cumplirla: lo dejo hoy',
        'Romperla',
        (m) {
          m.asi(Rasgo.lealtad, 10);
          m.casa.promesas.remove('dejarlo');
          m._bien(h, c, 25);
          m.retire('Le hizo una promesa a ${c.papel.texto} y la cumplió.', voluntaria: true);
          return 'Te quitas las vendas despacio. $n las guarda en el bolso.';
        },
        (m) {
          m.asi(Rasgo.lealtad, -10);
          m.casa.promesas.remove('dejarlo');
          m._mal(h, c, 35);
          return '«Una más», dices. $n se levanta y se va sin cerrar la puerta.\n${_deja(m, moral: -9, pegada: 1, iq: -1, ritmo: 10, meses: 6, porque: 'Pelear contra tu propia promesa')}';
        },
      );
    }
    if (r.result == 'W') {
      return RandomEvent(
        prometiste ? '$n en la grada' : 'La radio de la cocina',
        prometiste
            ? 'Has ganado, y $n estaba en la grada.\nCasi toda la pelea, con los ojos tapados.'
            : 'Has ganado. $n no quiso ir.\nTe esperaba en la cocina, con la radio puesta.',
        'Darle los guantes de la pelea',
        'Decirle que ya te lo dije',
        (m) {
          m.asi(Rasgo.humildad, 3);
          m._bien(h, c, 14);
          return 'Los cuelga al lado de tu foto de la comunión.\n${_deja(m, moral: 7)}';
        },
        (m) {
          m._mal(h, c, 6, Desenlace.pasado);
          return '«Hoy», contesta $n. «Has ganado hoy.»\n${_deja(m, moral: 2)}';
        },
      );
    }
    // Perdió, pero no así: la promesa sigue.
    if (prometiste) return _espera(h, 12);
    return _cerrar(h);
  }

  // ── OTRA CIUDAD ───────────────────────────────────────────────────────────

  _Escena _otraCiudad(Historia h, Cercano c) {
    final int coste = _pago(0.1, 2500, 15000);
    return RandomEvent(
      'El trabajo de su vida',
      'A ${c.nombre} le han dado el puesto que lleva años buscando. Está a cuatro horas de aquí.\n'
          'Tiene que contestar el viernes.\n$_yHayPelea',
      'Mudaros',
      'Pedirle que diga que no',
      (m) {
        m.vida.tension = (m.vida.tension - 35).clamp(0, 100);
        m.asi(Rasgo.lealtad, 4);
        m._sigue(h, 90, 60, {'fue': 1});
        final String gimnasio = m._mudaros();
        return 'Cajas y dos viajes. Los de siempre quedan lejos.\n'
            '$gimnasio${_deja(m, dinero: -coste, fatiga: 12, ritmo: -12, meses: 5, porque: 'Empezar en otra ciudad')}';
      },
      (m) {
        m.vida.tension = (m.vida.tension + 25).clamp(0, 100);
        m.asi(Rasgo.ambicion, 5);
        m._sigue(h, 60, 50, {'fue': 0});
        return '${c.nombre} llama delante de ti y dice que no. Luego sale a dar una vuelta y tarda en volver.\n${_deja(m, moral: -3)}';
      },
    );
  }

  /// Cambiáis de ciudad: el gimnasio y los de siempre quedan a cuatro horas, y
  /// unos días se van en cajas. Devuelve lo que cambia, con su salto de línea.
  String _mudaros() {
    for (final x in casa.estan) {
      if (x.papel != Papel.hijo && x.papel != Papel.pareja && !x.cosas.contains('enCasa')) x.acercar(-7);
    }
    final Gym? antes = currentGym;
    final Gym? otro = peleasTu && playerGym == null && antes != null ? sitiosParaIr().firstOrNull : null;
    final String pelea = parar(3, 'De mudanza');
    if (otro == null) return pelea;
    irseA(otro);
    consecuencias.lejosDeAqui[antes!.clave] = mesDeHoy + 120;
    return 'Desde hoy entrenas en ${otro.name}.\n$pelea';
  }

  _Escena _otraCiudadDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    if (h.datos['fue'] == 1) {
      final Cercano? amigo = casa.estan.where((x) => x.papel == Papel.amigo).firstOrNull;
      return RandomEvent(
        'La ciudad nueva',
        'A $n se le nota en la cara: fue buena idea.\n'
            '${amigo == null ? 'A ti todavía te cuesta encontrar tu sitio.' : 'A ti te llegan las fotos de ${amigo.nombre} y los demás, sin ti.'}',
        'Echar raíces aquí',
        'Ir y venir cada quince días',
        (m) {
          m._bien(h, c, 12);
          return 'Aprendes el nombre del panadero. Eso cuenta.\n${_deja(m, moral: 5, iq: 1)}';
        },
        (m) {
          for (final x in m.casa.estan) {
            if (x.papel != Papel.hijo && x.papel != Papel.pareja) x.acercar(9);
          }
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Cuatro horas de ida y cuatro de vuelta. Los tuyos lo saben.\n${_deja(m, fatiga: 10, moral: 3, ritmo: -8, meses: 8, porque: 'Ocho horas de coche cada quince días')}';
        },
      );
    }
    if (vida.tension >= 60) {
      return RandomEvent(
        '$n ha vuelto a llamar',
        'El puesto sigue libre. Esta vez no te pregunta.\n«Me voy el lunes. Puedes venir o puedes no venir.»',
        'Irte también',
        'Quedarte',
        (m) {
          m.vida.tension = 30;
          m._bien(h, c, 0);
          return 'Metes las guantillas en la primera caja. Lo demás ya se verá.\n${m._mudaros()}${_deja(m, dinero: -m._pago(0.1, 2500, 15000), fatiga: 12)}';
        },
        (m) {
          m.asi(Rasgo.ambicion, 5);
          final String reparto = m.separarse();
          c.ex = true;
          m.acabarHistoria(h, Desenlace.distancia);
          return 'El lunes ayudas a bajar las maletas. Os abrazáis en la acera como si fuera a volver.\n${reparto.isEmpty ? '' : '$reparto\n'}${_deja(m, moral: -14)}';
        },
      );
    }
    return RandomEvent(
      'Lo que dejó pasar',
      'Le dieron el puesto a otra persona, y $n la conoce.\nNo te lo echa en cara. Lo cuenta mirando el plato.',
      'Ayudarle a montar lo suyo aquí',
      'Darle las gracias por quedarse',
      (m) {
        m._bien(h, c, 26);
        return 'Una mesa, un ordenador y una placa en la puerta. Está feliz.\n${_deja(m, dinero: -m._pago(0.12, 2000, 25000))}';
      },
      (m) {
        m._bien(h, c, 8, Desenlace.respeto);
        return 'Lo agradece. Era lo mínimo, y lo sabéis.';
      },
    );
  }

  // ── EN EL COLEGIO ─────────────────────────────────────────────────────────

  _Escena _colegio(Historia h, Cercano c) {
    final bool caiste = peleasTu && currentFighter.history.firstOrNull?.result == 'L';
    return RandomEvent(
      'Te llaman del colegio',
      '${c.nombre}, ${c.papel.texto}, ha pegado a un compañero.\n'
          '${caiste ? 'El otro le había enseñado el vídeo de tu derrota delante de todos.' : 'El otro decía que lo que haces no es un trabajo.'}',
      'Hablar con la otra familia',
      'Enseñarle a defenderse',
      (m) {
        c.cosas.add('hablando');
        c.acercar(3);
        m.asi(Rasgo.responsabilidad, 4);
        m._sigue(h, 150, 100, {'fue': 1});
        return 'Dos padres sentados en sillas de niño. Acabáis hablando de lo mal que dormís.';
      },
      (m) {
        c.cosas.add('defenderse');
        c.acercar(9);
        m._sigue(h, 150, 100, {'fue': 0});
        return 'Empezáis por la guardia. ${c.nombre} se la toma más en serio que muchos profesionales.\n${_deja(m, moral: 3, iq: 1)}';
      },
    );
  }

  _Escena _colegioDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    final bool hablaste = h.datos['fue'] == 1;
    return RandomEvent(
      hablaste ? 'Una redacción de $n' : '$n quiere competir',
      hablaste
          ? 'El tema era «Alguien a quien admiro». $n no ha escrito sobre ti.\nHa escrito sobre el día que te sentaste a hablar.'
          : 'Es un torneo infantil, el sábado.\n$_yHayPelea',
      hablaste ? 'Enmarcarla' : 'Ir a su esquina',
      hablaste ? 'Guardarla sin decir nada' : 'Decirle que otro día',
      (m) {
        m._bien(h, c, 14);
        return hablaste
            ? 'La cuelgas entre los cinturones. Es lo primero que mira quien entra.\n${_deja(m, moral: 8)}'
            : 'Pierde el primero y gana el segundo. Tú gritas más que en tus peleas.\n${_deja(m, moral: 6, fatiga: 4)}';
      },
      (m) {
        if (hablaste) {
          m._bien(h, c, 5);
          return 'La llevas doblada en la cartera. $n lo descubrirá dentro de unos años.\n${_deja(m, moral: 5)}';
        }
        m.asi(Rasgo.ambicion, 3);
        m._mal(h, c, 14);
        return 'Le lleva otro padre. $n miró a la grada antes de cada asalto.\n${_deja(m, moral: -4)}';
      },
    );
  }

  // ── EL AMIGO EN EL EQUIPO ─────────────────────────────────────────────────

  _Escena _amigoEquipo(Historia h, Cercano c) {
    final Personalidad p = comoEsEl(c);
    h.datos['v'] ??= p[Rasgo.responsabilidad] + p[Rasgo.profesionalidad] - 100;
    final int v = h.datos['v']!;
    return RandomEvent(
      '${c.nombre} quiere trabajar contigo',
      '${c.nombre}, ${c.papel.texto}, se ofrece a llevarte los viajes, los papeles y lo que haga falta.\n'
          '${v >= 10 ? 'Es la persona más ordenada que conoces.' : v <= -10 ? 'Llegó tarde hasta a tu debut.' : 'Ganas no le faltan. Experiencia, sí.'}',
      'Meterle en el equipo',
      'No mezclar las cosas',
      (m) {
        c
          ..acercar(12)
          ..cosas.add('contigo');
        m._sigue(h, 50, 40, {'fue': 1});
        return 'Se compra una carpeta. La enseña a todo el mundo.\n${_deja(m, moral: 3)}';
      },
      (m) {
        c.acercar(-6);
        m.asi(Rasgo.prudencia, 3);
        m._sigue(h, 50, 40, {'fue': 0});
        return '«Claro, claro», dice ${c.nombre}. Lo dice dos veces.';
      },
    );
  }

  _Escena _amigoEquipoDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    if (h.datos['fue'] != 1) {
      if (c.cerca < 25) return _cerrar(h);
      return RandomEvent(
        'Donde acabó $n',
        '$n lleva la agenda de otro peleador. Lo hace bien.\nOs cruzáis en un hotel, cada uno con su acreditación.',
        'Invitarle a cenar',
        'Saludarle de lejos',
        (m) {
          m._bien(h, c, 14, Desenlace.respeto);
          return 'Durante la cena no habláis de trabajo. Casi os sale.';
        },
        (m) {
          m._mal(h, c, 10);
          return 'Levantas la mano. Levanta la mano. Ya está.';
        },
      );
    }
    final int va = h.datos['va'] ??= _suerte((50 + (h.datos['v'] ?? 0)).clamp(15, 88)) ? 1 : 0;
    if (va == 1) {
      return RandomEvent(
        '$n se ha hecho imprescindible',
        'Ni un vuelo perdido, ni un papel sin firmar.\nTe pide un sueldo de verdad.',
        'Pagarle lo que vale',
        'Pedirle un poco más de tiempo',
        (m) {
          m._bien(h, c, 12);
          c.oficio = Oficio.oficina;
          final int sueldo = m._pago(0.012, 300, 3000);
          m.pagarPor(c, 'Quien te lleva los papeles', sueldo, 36);
          return 'Firma sin leerlo. Luego lo lee entero, porque es así.\nCobra ${enDolares(sueldo)} al mes.\n${_deja(m, moral: 4, ritmo: 5, meses: 36, porque: 'Alguien que te quita los papeles de encima')}';
        },
        (m) {
          c.cosas.remove('contigo');
          m._mal(h, c, 14);
          return 'Aguanta un mes. Después te devuelve la carpeta, con todo al día.';
        },
      );
    }
    final int pierde = _pago(0.1, 1200, 14000);
    return RandomEvent(
      'El error de $n',
      '$n mandó los papeles a la dirección que no era.\nTe cuesta ${enDolares(pierde)} y una llamada muy larga con la promotora.',
      'Despedirle',
      'Darle otra oportunidad',
      (m) {
        c.cosas
          ..remove('contigo')
          ..add('resentido');
        m.asi(Rasgo.profesionalidad, 5);
        m._mal(h, c, 30);
        return '«Soy yo», dice $n. «Lo sé», dices tú. Es la conversación más corta de vuestra vida.\n${_deja(m, dinero: -pierde, moral: -5)}';
      },
      (m) {
        m.asi(Rasgo.lealtad, 5);
        m.gestoAnte(Mirada.promotores, -5);
        m._bien(h, c, 14);
        return 'Desde ese día revisa todo tres veces. Y tú, una cuarta.\n${_deja(m, dinero: -pierde, promotora: -5)}';
      },
    );
  }

  // ── EL PRIMER GIMNASIO ────────────────────────────────────────────────────

  _Escena _primerGimnasio(Historia h, Cercano c) {
    final int debe = h.datos['c'] ??= ((money * 0.15).clamp(6000, 90000) / 500).round() * 500;
    return RandomEvent(
      'Cierra el gimnasio donde empezaste',
      '${c.nombre}, ${c.papel.texto}, debe ${enDolares(debe)} de alquiler.\n'
          'No te lo pide. Solo llama para que vengas a por tus guantes viejos.',
      'Pagar la deuda',
      'Ir a por los guantes',
      (m) {
        c.acercar(25);
        m.asi(Rasgo.generosidad, 7);
        m.gestoAnte(Mirada.aficion, 6);
        m._gesto(h, TipoDeHecho.ayuda);
        m.ponerHito(TipoHito.vida, 'Salvas el gimnasio donde empezaste');
        m.consecuencias.sinCuota.add(_kBarrio);
        m._sigue(h, 330, 150, {'fue': 1});
        return '${c.nombre} cuelga tus guantes en la entrada. «Aquí se quedan.»\n${_deja(m, dinero: -debe, moral: 6)}';
      },
      (m) {
        c.oficio = Oficio.jubilado;
        m._sigue(h, 60, 60, {'fue': 0});
        // Si aún entrenabas allí, te toca buscar otro sitio.
        final Gym? otro = m.cerrarGimnasio(availableGyms.firstWhere((g) => g.clave == _kBarrio));
        return 'Huele igual que siempre. ${c.nombre} apaga las luces una a una y te deja la última.\n'
            '${otro == null ? '' : 'Desde hoy entrenas en ${otro.name}.\n'}${_deja(m, moral: -4)}';
      },
      optionC: 'Pagar la mitad y haceros socios',
      onOptionC: (m) {
        // Entra algo cada mes, y también se lleva tus tardes.
        c.acercar(16);
        m.asi(Rasgo.responsabilidad, 6);
        m._gesto(h, TipoDeHecho.ayuda);
        m.ponerHito(TipoHito.vida, 'Socio del gimnasio donde empezaste');
        m.consecuencias.sinCuota.add(_kBarrio);
        final int alMes = max(100, debe ~/ 40 ~/ 50 * 50);
        m.pagarCadaMes('Tu parte del gimnasio del barrio', alMes, 36);
        m._sigue(h, 330, 150, {'fue': 1});
        return '${c.nombre} escribe el contrato en una servilleta. Cobras ${enDolares(alMes)} al mes y te toca abrir los lunes.\n'
            '${_deja(m, dinero: -(debe ~/ 2), moral: 4, ritmo: -5, meses: 24, porque: 'Llevar medio gimnasio')}';
      },
    );
  }

  _Escena _primerGimnasioDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'El cartel de la entrada',
        'Cuarenta chavales entrenan hoy en el gimnasio que salvaste.\n$n quiere ponerle tu nombre.',
        'Que lleve el suyo',
        'Aceptar',
        (m) {
          m.asi(Rasgo.humildad, 6);
          m._bien(h, c, 20);
          return '$n mira el cartel un buen rato. «Está torcido», dice, y se le quiebra la voz.\n${_deja(m, moral: 9)}';
        },
        (m) {
          m.gestoAnte(Mirada.historia, 6);
          m._bien(h, c, 8, Desenlace.respeto);
          // El gimnasio cambia de nombre en todas partes.
          final String nuevo = [m.tuNombreDeSiempre, 'Gym'].join(' ');
          m.renombrarGimnasio(_kBarrio, nuevo);
          return 'Desde hoy el gimnasio del barrio se llama $nuevo.\nMás de uno pasará por delante para hacerse la foto.\n${_deja(m, moral: 6, seguidores: 5000)}';
        },
      );
    }
    return RandomEvent(
      'Donde estaba el gimnasio',
      'Ahora venden colchones.\n$n pasa por allí todos los días. Le pilla de paso, dice.',
      'Buscarle un sitio en tu gimnasio',
      'Invitarle a tu próxima gran noche',
      (m) {
        m.asi(Rasgo.lealtad, 5);
        m._bien(h, c, 20);
        c.oficio = Oficio.gimnasio;
        return 'Enseña a caer a los que empiezan. Nadie se queja de que grite.\n${_deja(m, moral: 6)}';
      },
      (m) {
        m._bien(h, c, 8, Desenlace.respeto);
        return 'Se presenta con la chaqueta de las ocasiones y no se sienta en toda la noche.\n${_deja(m, moral: 3)}';
      },
    );
  }

  // ── ¿PARA QUÉ? ────────────────────────────────────────────────────────────

  /// Las dos cosas entre las que dudas hoy.
  (Meta, Meta) get _dudasDeHoy {
    if (!peleasTu) return (Meta.ayudarAOtros, Meta.estabilidad);
    if (currentLeague != null && currentFighter.rank == 0) return (Meta.legado, Meta.ganarDinero);
    if (derrotasSeguidas(currentFighter) >= 2) return (Meta.recuperarLaConfianza, Meta.estabilidad);
    return (Meta.serCampeon, money < 100000 ? Meta.estabilidad : Meta.ayudarAOtros);
  }

  _Escena _paraQue(Historia h, Cercano c) {
    final (Meta a, Meta b) = _dudasDeHoy;
    return RandomEvent(
      '¿Para qué?',
      '${peleasTu ? (derrotasSeguidas(currentFighter) >= 2 ? 'Llevas ${derrotasSeguidas(currentFighter)} derrotas seguidas y esta noche no duermes.' : currentFighter.rank == 0 && currentLeague != null ? 'Tienes el cinturón encima de la mesa de la cocina. Y ahora, ¿qué?' : 'Te duele algo nuevo cada mañana.') : 'Un domingo tranquilo, sin nada que hacer. Hacía años.'}\n'
          '${c.nombre} te lo pregunta sin rodeos: «¿Qué es lo que quieres?»',
      kLoQuePersigues[a]!,
      kLoQuePersigues[b]!,
      (m) {
        m.perseguir(a);
        m._sigue(h, 170, 60, {'fue': 1});
        return 'Lo dices en voz alta por primera vez. ${c.nombre} asiente y apaga la tele.\n${_deja(m, moral: 5)}';
      },
      (m) {
        m.perseguir(b);
        m._sigue(h, 170, 60, {'fue': 0});
        return 'Decirlo quita un peso. ${c.nombre} no parece sorprenderse.\n${_deja(m, moral: 4)}';
      },
    );
  }

  _Escena _paraQueDespues(Historia h, Cercano c) {
    final Meta? meta = casa.meta;
    if (meta == null) return _cerrar(h);
    final String n = c.nombre;
    if (metaCumplida) {
      return RandomEvent(
        'Lo que querías',
        '$n se acuerda de aquella conversación. «Pues ya lo tienes.»\nY es verdad.',
        'Celebrarlo con los tuyos',
        'Querer más',
        (m) {
          for (final x in m.casa.estan) {
            x.acercar(6);
          }
          m.casa.meta = null;
          m.ponerHito(TipoHito.vida, 'Consigues lo que perseguías');
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Una mesa larga, y nadie mira el móvil.\n${_deja(m, moral: 12)}';
        },
        (m) {
          m.asi(Rasgo.ambicion, 6);
          m.casa.meta = null;
          m.ponerHito(TipoHito.vida, 'Consigues lo que perseguías');
          m._mal(h, c, 4, Desenlace.respeto);
          return '$n se ríe. «Lo sabía.» Pero se ríe menos que antes.\n${_deja(m, moral: 5)}';
        },
      );
    }
    return RandomEvent(
      'Sigue sin llegar',
      '$n te recuerda lo que dijiste aquella noche.\nHa pasado un año largo y todavía no lo tienes.',
      'Seguir a por ello',
      'Admitir que ya no es lo que quieres',
      (m) {
        m.asi(Rasgo.perseverancia, 5);
        m.acabarHistoria(h, Desenlace.respeto);
        return '«Entonces deja de mirar el techo y duérmete», dice $n.\n${_deja(m, moral: 4, disciplina: 2, techo: 1, porque: 'Seguir creyendo cuando no llegaba')}';
      },
      (m) {
        m.casa.meta = null;
        m._bien(h, c, 8);
        return 'No es rendirse. Es otra cosa, y todavía no tiene nombre.\n${_deja(m, moral: 6, fatiga: -8, disciplina: -2, techo: -1, porque: 'Dejar de perseguirlo')}';
      },
    );
  }

  // ── VIVIR SOLO ────────────────────────────────────────────────────────────

  _Escena _vivirSolo(Historia h, Cercano c) {
    final int alMes = _pago(0.012, 500, 4000);
    return RandomEvent(
      '${c.nombre} ya no puede vivir sin ayuda',
      '${c.nombre}, ${c.papel.texto}, se dejó anoche el fuego encendido. No ha pasado nada.\nEsta vez.',
      'Que se venga contigo',
      'Buscar la mejor residencia',
      (m) {
        c
          ..cosas.add('enCasa')
          ..acercar(14);
        m.asi(Rasgo.responsabilidad, 6);
        if (m.vida.conPareja) m.vida.tension = (m.vida.tension + 15).clamp(0, 100);
        m._sigue(h, 90, 90, {'fue': 1});
        return 'Trae tres maletas y una lámpara horrible. La lámpara va al salón.\n${_deja(m, fatiga: 8, disciplina: 1)}';
      },
      (m) {
        c
          ..acercar(-10)
          ..salud = (c.salud + 10).clamp(5, 90);
        m.pagarPor(c, 'Residencia', alMes, 240);
        m._sigue(h, 90, 90, {'fue': 0});
        return 'Jardín, médico y tres compañeros de cartas. ${c.nombre} dice que está bien. Lo dice mirando la puerta.\nCuesta ${enDolares(alMes)} al mes.';
      },
    );
  }

  /// Alguien que le cuida unas horas, mientras viva: devuelve lo que cuesta.
  String _pagarAyuda(Cercano c) {
    final int alMes = _pago(0.008, 300, 2500);
    pagarPor(c, 'Ayuda en casa', alMes, 240);
    return 'Cuesta ${enDolares(alMes)} al mes.';
  }

  _Escena _vivirSoloDespues(Historia h, Cercano c) {
    final String n = c.nombre;
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Las noches con $n',
        '$n se despierta de madrugada y te encuentra viendo peleas.\n'
            '${vida.conPareja ? '${vida.pareja} te dice que la casa se ha quedado pequeña.' : 'Se sienta a tu lado y pregunta quién gana.'}',
        'Seguir así',
        'Pagar ayuda en casa',
        (m) {
          m._bien(h, c, 14);
          if (m.vida.conPareja) m.vida.tension = (m.vida.tension + 10).clamp(0, 100);
          return 'Aprende los nombres de todos tus rivales. No le cae bien ninguno.\n${_deja(m, fatiga: 8, moral: 6)}';
        },
        (m) {
          m._bien(h, c, 4);
          if (m.vida.conPareja) m.vida.tension = (m.vida.tension - 12).clamp(0, 100);
          return 'Alguien viene por las mañanas. Todos dormís mejor.\n${m._pagarAyuda(c)}';
        },
      );
    }
    return RandomEvent(
      'Domingo de visita',
      '$n te ha guardado el postre. Lleva guardándolo tres domingos.',
      'Ir todos los domingos',
      'Llevarle a ver tu próxima pelea',
      (m) {
        m._bien(h, c, 16);
        return 'Los domingos dejan de ser de descanso. Compensa.\n${_deja(m, fatiga: 6, moral: 5)}';
      },
      (m) {
        m._bien(h, c, 9, Desenlace.respeto);
        return 'Vienen también los tres de las cartas. Nadie anima más.\n${_deja(m, moral: 5)}';
      },
    );
  }

  // ── EL SECRETO ────────────────────────────────────────────────────────────

  _Escena _secreto(Historia h, String el) => RandomEvent(
        '«Esto no sale de aquí»',
        '$el se quita la venda y te enseña la mano. Está rota.\n'
            'Va a pelear igual y te pide que no se lo digas a nadie.',
        'Guardar el secreto',
        'Decírselo al médico del equipo',
        (m) {
          m.asi(Rasgo.lealtad, 4);
          m._sigue(h, 12, 8, {'fue': 1});
          return 'Le ayudas a vendarse. Aprieta los dientes y sonríe.';
        },
        (m) {
          m.asi(Rasgo.profesionalidad, 5);
          m.gestoAnte(Mirada.entrenadores, 5);
          m._gesto(h, TipoDeHecho.desplante);
          m._sigue(h, 12, 8, {'fue': 0});
          if (m.persona(h.quien) case final Fighter f) m.quedaDeBaja(f, 2);
          return 'Le hacen una placa. $el sale de la consulta y pasa por tu lado sin mirarte.\n${_deja(m, moral: -2)}';
        },
      );

  _Escena _secretoDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    if (h.datos['fue'] == 0) {
      return RandomEvent(
        '$el, con la mano curada',
        'Dos meses parado y una mano que vuelve a cerrar bien.\n$el te espera a la salida del gimnasio.',
        'Decirle que lo volverías a hacer',
        'Pedirle perdón',
        (m) {
          final bool lo = m.personalidad(h.quien)[Rasgo.ego] < 55;
          m.asi(Rasgo.profesionalidad, 3);
          if (lo) m._gesto(h, TipoDeHecho.respeto, suyo: true);
          m.acabarHistoria(h, lo ? Desenlace.amistad : Desenlace.distancia);
          return lo ? '«Lo sé», dice $el. «Por eso he venido.»\n${_deja(m, moral: 5)}' : '«Pues la próxima vez no te enseño nada.»';
        },
        (m) {
          m.asi(Rasgo.humildad, 4);
          m._gesto(h, TipoDeHecho.respeto);
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Os quedáis un rato apoyados en la pared, sin prisa.\n${_deja(m, moral: 3)}';
        },
      );
    }
    final FightRecord? r = _haPeleado(f, h);
    if (r == null) return _espera(h);
    if (r.result == 'W') {
      return RandomEvent(
        '$el ganó con una mano',
        '$el ha ganado a ${r.opponentName}.\nEn el vestuario levanta la mano buena y te señala.',
        'Decirle que no vuelva a pedírtelo',
        'Chocarla',
        (m) {
          m.asi(Rasgo.prudencia, 3);
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Se ríe. Luego ve que lo dices en serio y deja de reírse.';
        },
        (m) {
          m._gesto(h, TipoDeHecho.ayuda);
          m.acabarHistoria(h, Desenlace.amistad);
          return 'La historia de la mano rota crecerá con los años.\n${_deja(m, moral: 6)}';
        },
      );
    }
    return RandomEvent(
      'Lo que callaste',
      '$el ha perdido contra ${r.opponentName}, y la mano ya no es la que era.\nEl entrenador pregunta quién lo sabía.',
      'Levantar la mano',
      'Mirar al suelo',
      (m) {
        m.asi(Rasgo.responsabilidad, 6);
        m.gestoAnte(Mirada.entrenadores, -4);
        m.gestoAnte(Mirada.gimnasio, 5);
        m.acabarHistoria(h, Desenlace.respeto);
        return 'La bronca es larga. $el te mira y baja la cabeza: sabe que podrías haberte callado.\n${_deja(m, moral: -4)}';
      },
      (m) {
        m.asi(Rasgo.responsabilidad, -6);
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Nadie dice nada. $el tampoco. Pero lo sabéis los dos.\n${_deja(m, moral: -6)}';
      },
    );
  }

  // ── LO QUE SABES ──────────────────────────────────────────────────────────

  _Escena _loQueSabes(Historia h, String el) {
    final int paga = _pago(0.12, 1000, 30000);
    final bool rival = calorCon(el) >= 20 || rivals.contains(el);
    return RandomEvent(
      'Un café con un periodista',
      'Sabe que $el pasó por algo feo en su casa y que tú estabas cerca.\n'
          'Solo le falta que alguien lo confirme. Ofrece ${enDolares(paga)}.'
          '${rival ? '\nNo es que os llevéis bien, precisamente.' : ''}',
      'Contar lo que sabes',
      'Pagar el café e irte',
      (m) {
        m.asi(Rasgo.lealtad, -6);
        m._gesto(h, TipoDeHecho.desplante);
        m._sigue(h, 15, 20, {'fue': 1});
        return 'Sale el domingo, sin tu nombre. «Alguien de su entorno», pone.\n${_deja(m, dinero: paga)}';
      },
      (m) {
        m.asi(Rasgo.lealtad, 4);
        m.gestoAnte(Mirada.medios, -2);
        m._sigue(h, 15, 20, {'fue': 0});
        return 'Deja su tarjeta en la mesa. La dejas donde está.';
      },
    );
  }

  _Escena _loQueSabesDespues(Historia h, String el) {
    if (persona(h.quien) == null) return _cerrar(h);
    if (h.datos['fue'] == 0) {
      return RandomEvent(
        '$el sabe que callaste',
        'La historia salió igual, por otro lado. El periodista le contó a $el quién no quiso hablar.\nTe llega un mensaje suyo, de dos líneas.',
        'Contestarle',
        'No darle importancia',
        (m) {
          m._gesto(h, TipoDeHecho.respeto, suyo: true);
          m.gestoAnte(Mirada.gimnasio, 4);
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Os debéis una comida desde hoy.\n${_deja(m, moral: 5)}';
        },
        (m) {
          m.gestoAnte(Mirada.gimnasio, 2);
          m.acabarHistoria(h, Desenlace.respeto);
          return 'No hace falta que se sepa. Se sabe.';
        },
      );
    }
    final int sale = h.datos['s'] ??= _suerte(60) ? 1 : 0;
    if (sale == 0) {
      return RandomEvent(
        '$el te pide consejo',
        '$el no sabe quién habló. Te lo cuenta a ti, justo a ti.\n«¿Tú qué harías?»',
        'Confesar que fuiste tú',
        'Decirle que lo olvide',
        (m) {
          m.asi(Rasgo.responsabilidad, 7);
          m.calentar(el, 22);
          m.acabarHistoria(h, Desenlace.reavivada);
          return 'Tarda en entenderlo. Después te pide que te vayas.\n${_deja(m, moral: -5)}';
        },
        (m) {
          m.asi(Rasgo.profesionalidad, -4);
          m.acabarHistoria(h, Desenlace.pasado);
          return 'Te da las gracias. Son las gracias que peor te han sentado en la vida.\n${_deja(m, moral: -8)}';
        },
      );
    }
    return RandomEvent(
      '$el ya sabe quién habló',
      'Alguien del programa se fue de la lengua.\n$el lo cuenta en público, con tu nombre y con lo que cobraste.',
      'Reconocerlo',
      'Negarlo',
      (m) {
        m.asi(Rasgo.responsabilidad, 5);
        m.gestoAnte(Mirada.gimnasio, -7);
        m.calentar(el, 18);
        m.acabarHistoria(h, Desenlace.reavivada);
        return 'Donas el dinero. No arregla nada, pero ya no lo tienes.\n${_deja(m, dinero: -m._pago(0.12, 1000, 30000), seguidores: -2000)}';
      },
      (m) {
        m.gestoAnte(Mirada.gimnasio, -12);
        m.gestoAnte(Mirada.medios, -5);
        m.calentar(el, 28);
        m.acabarHistoria(h, Desenlace.reavivada);
        return 'Hay un recibo con tu firma. Tarda dos días en aparecer.\n${_deja(m, seguidores: -6000, moral: -7)}';
      },
    );
  }

  // ── NADIE LO VE LIMPIO ────────────────────────────────────────────────────

  _Escena _nadieLoVeLimpio(Historia h, String el) => RandomEvent(
        'Tu rival no debería pelear',
        'Alguien del gimnasio de $el te escribe sin dar su nombre.\n'
            '«Le tumbaron entrenando hace unos días. No sabía ni qué día era. Nadie se lo ha dicho a la comisión.»',
        'Avisar a la comisión',
        'Guardarte el mensaje',
        (m) {
          m.asi(Rasgo.profesionalidad, 6);
          m.gestoAnte(Mirada.profesional, 5);
          m.aplazarPelea(8);
          m._sigue(h, 3, 3, {'fue': 1});
          return 'Le hacen pruebas y retrasan la pelea dieciséis días.\n'
              'A la promotora no le ha gustado enterarse por ti.\n${_deja(m, promotora: -8, moral: 2)}';
        },
        (m) {
          m.asi(Rasgo.ambicion, 4);
          m._sigue(h, 3, 3, {'fue': 0});
          return 'Borras el mensaje. Luego te das cuenta de que te lo sabes de memoria.\n${_deja(m, moral: -3)}';
        },
      );

  _Escena _nadieLoVeLimpioDespues(Historia h, String el) {
    if (scheduledFight?.opponent.name == el) return _espera(h, max<int>(1, weeksUntilFight()) + 2);
    final FightRecord? r = currentFighter.history.firstOrNull;
    if (r == null || r.opponentName != el || r.ano * 12 + r.mes - 1 < (h.datos['m'] ?? 0)) return _cerrar(h);
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Una llamada de $el',
        '${r.result == 'W' ? 'Le ganaste, y aun así llama.' : 'Acaba de ganarte, y te llama.'}\n'
            '«Me enteré de que fuiste tú quien avisó. El médico dice que me salvaste de algo gordo.»',
        'Quitarle importancia',
        'Preguntarle cómo está',
        (m) {
          m._gesto(h, TipoDeHecho.respeto, suyo: true);
          m.acabarHistoria(h, Desenlace.respeto);
          return '«Tú habrías hecho lo mismo.» Al otro lado se callan un segundo de más.\n${_deja(m, moral: 5)}';
        },
        (m) {
          m._gesto(h, TipoDeHecho.ayuda);
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Media hora de teléfono. Os deseáis suerte para las que vengan.\n${_deja(m, moral: 7)}';
        },
      );
    }
    if (r.result != 'W' || !isKoMethod(r.method)) {
      return RandomEvent(
        'El mensaje que borraste',
        'La pelea acabó y $el está bien.\nEsta vez no pasó nada.',
        'Prometerte que no habrá otra',
        'Convencerte de que exageraban',
        (m) {
          m.asi(Rasgo.responsabilidad, 3);
          m.acabarHistoria(h, Desenlace.pasado);
          return 'Es fácil prometerlo cuando ha salido bien.';
        },
        (m) {
          m.asi(Rasgo.responsabilidad, -3);
          m.acabarHistoria(h, Desenlace.pasado);
          return 'Seguramente. Seguro que sí.';
        },
      );
    }
    return RandomEvent(
      '$el pasó la noche en el hospital',
      'Tu mano fue buena. Quizá no hacía falta que fuera tan buena.\nLe tienen en observación y no dejan entrar a la prensa.',
      'Ir a verle y contárselo',
      'Mandar un mensaje de ánimo',
      (m) {
        m.asi(Rasgo.responsabilidad, 7);
        final bool perdona = m.personalidad(h.quien)[Rasgo.tolerancia] >= 50;
        m._gesto(h, perdona ? TipoDeHecho.respeto : TipoDeHecho.desplante);
        m.acabarHistoria(h, perdona ? Desenlace.respeto : Desenlace.reavivada);
        return perdona
            ? '«Yo también lo sabía», dice. «Y salí igual.»\n${_deja(m, moral: 2)}'
            : 'Escucha hasta el final y señala la puerta.\n${_deja(m, moral: -8)}';
      },
      (m) {
        m.asi(Rasgo.responsabilidad, -5);
        m.acabarHistoria(h, Desenlace.pasado);
        return 'Contesta con un pulgar hacia arriba. Tú sabes lo que no has dicho.\n${_deja(m, moral: -9)}';
      },
    );
  }

  // ── EL CINTURÓN ES DE UN AMIGO ────────────────────────────────────────────

  _Escena _amigoCampeon(Historia h, String el) {
    final bool tuyo = currentFighter.rank == 0;
    return RandomEvent(
      tuyo ? '$el es quien más lo merece' : 'El cinturón lo tiene $el',
      tuyo
          ? 'La promotora quiere que defiendas contra $el, de tu gimnasio.\nLleváis años partiéndoos la cara a diario, y luego la cena.'
          : 'Te ofrecen pelear por el título. Lo tiene $el, de tu gimnasio.\nCasi todo lo que sabes de defender lo aprendiste a su lado.',
      'Aceptar la pelea',
      'Decir que contra $el, no',
      (m) {
        m.prometerPelea(el);
        m.asi(Rasgo.ambicion, 6);
        m._sigue(h, 4, 4, {'fue': 1});
        return 'La promotora ya tiene los dos nombres.\nAl día siguiente hay dos turnos de entrenamiento: el tuyo y el suyo.\n${_deja(m, seguidores: 7000, moral: -4, iq: -1)}';
      },
      (m) {
        m.asi(Rasgo.lealtad, 7);
        m._gesto(h, TipoDeHecho.respeto);
        m._sigue(h, 60, 50, {'fue': 0});
        return 'En la promotora no lo entienden. $el no dice nada, pero ese día se queda a recoger contigo.\n${_deja(m, promotora: -12, lucha: 1)}';
      },
    );
  }

  _Escena _amigoCampeonDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    if (h.datos['fue'] == 1) {
      // Hasta que peleéis, cada uno en su sitio.
      if (companeros.contains(el)) seVaDelGimnasio(f, 10);
      return RandomEvent(
        'La taquilla vacía de $el',
        'Se ha llevado todo menos una cosa: el protector que le regalaste.\nEstá encima del banco, a la vista.',
        'Guardárselo hasta después',
        'Dejarlo donde está',
        (m) {
          m._gesto(h, TipoDeHecho.respeto);
          m.acabarHistoria(h, Desenlace.respeto);
          return 'Lo metes en tu bolsa. Pase lo que pase, se lo vas a devolver.\n${_deja(m, moral: 3)}';
        },
        (m) {
          m.calentar(el, 18);
          m.acabarHistoria(h, Desenlace.reavivada);
          return 'Al día siguiente no está. Alguien ha hecho una foto y ya es noticia.\n${_deja(m, seguidores: 4000)}';
        },
      );
    }
    if (f.rank != 0 && currentFighter.rank != 0) {
      return RandomEvent(
        'El cinturón ya no está en casa',
        '$el no es campeón. Lo tiene alguien de fuera.\n«Tenías que haber peleado tú conmigo», te dice. «Al menos se habría quedado aquí.»',
        'Ir a por él, por los dos',
        'Decirle que no te arrepientes',
        (m) {
          m.perseguir(Meta.serCampeon);
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Desde mañana, $el lleva tu campamento. No acepta un no.\n${_deja(m, moral: 8, iq: 1, ritmo: 12, meses: 5, porque: 'Un campeón en tu campamento')}';
        },
        (m) {
          m._gesto(h, TipoDeHecho.ayuda);
          m.acabarHistoria(h, Desenlace.amistad);
          return 'Te da un golpe en el hombro. Fuerte. Es su manera.\n${_deja(m, moral: 6)}';
        },
      );
    }
    return RandomEvent(
      'Otra vez la misma pregunta',
      'Un año después, en cada entrevista: «¿Cuándo peleas con $el?»\n$el te mira desde la otra silla.',
      'Repetir que nunca',
      'Decir que todo tiene un precio',
      (m) {
        m.asi(Rasgo.lealtad, 4);
        m.acabarHistoria(h, Desenlace.amistad);
        return 'Los periodistas suspiran. $el sonríe por primera vez en toda la mañana.\n${_deja(m, moral: 4)}';
      },
      (m) {
        m.asi(Rasgo.lealtad, -4);
        m.calentar(el, 12);
        m.acabarHistoria(h, Desenlace.distancia);
        return 'Es una broma. Casi todos se ríen.\n${_deja(m, seguidores: 3000)}';
      },
    );
  }
}

/// Lo que se puede perseguir, dicho por ti.
const Map<Meta, String> kLoQuePersigues = {
  Meta.serCampeon: 'Ser campeón',
  Meta.estabilidad: 'Que a los míos no les falte nada',
  Meta.ayudarAOtros: 'Que a otros les cueste menos',
  Meta.legado: 'Que se acuerden de mí',
  Meta.ganarDinero: 'Asegurar el futuro',
  Meta.recuperarLaConfianza: 'Volver a creer en mí',
};
