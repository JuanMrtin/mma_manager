// Tu nombre y el de los que se cruzaron contigo: la carta que te escribes al
// empezar, el mote que te pone la prensa, la manía de la semana de la pelea, el
// reportaje de un antiguo rival, el que vuelve de la retirada solo por ti, el
// compañero que se pasa a tu peso y el que quiere enseñar lo que le hiciste.
//
// `part` de lib/historias_escenas.dart. Lo que dice cada frase, pasa
// (test/historias_de_la_carrera_test.dart las recorre enteras).
part of 'historias_escenas.dart';

/// Los motes, según cómo ganas.
const Map<String, List<String>> kMotes = {
  'ko': ['Martillo', 'Dinamita', 'El Apagón', 'Mano de Piedra'],
  'sub': ['El Nudo', 'La Anaconda', 'Candado', 'El Cepo'],
  'dec': ['El Reloj', 'El Contable', 'Quince Minutos', 'El Ajedrecista'],
};

String _comoGana(FightRecord r) => isKoMethod(r.method) ? 'ko' : r.method.toUpperCase().contains('SUB') ? 'sub' : 'dec';

extension HistoriasConNombre on Manager {
  (Fighter?, int, Hecho?)? _candidatoConNombre(TipoDeHistoria t, (Fighter?, int, Hecho?)? Function(Iterable<Fighter>) uno) {
    final f = currentFighter;
    final bool sinPelea = scheduledFight == null;
    (Fighter?, int, Hecho?)? deFuera(Iterable<int> ids) {
      final l = [for (final id in ids) if (id > 0 && id != tuId && nombreDeId(id).isNotEmpty && historias.puedeEmpezar(id, mesDeHoy, tipo: t)) id];
      return l.isEmpty ? null : (null, l[azarDeHistorias.nextInt(l.length)], null);
    }

    /// Con los que has peleado hace [meses] o más.
    Iterable<int> deEntonces(int meses, {bool ganaste = false}) => {
          for (final h in archivo.de(tuId))
            if (h.tipo == TipoDeHecho.pelea && mesDeHoy - h.cuando >= meses && h.quien.length > 1 && h.quien.take(2).contains(tuId))
              if (!ganaste || (h.quien.first == tuId && !h.datos.containsKey('r'))) h.quien.first == tuId ? h.quien[1] : h.quien.first,
        };
    switch (t) {
      case TipoDeHistoria.laCarta:
        return f.wins + f.losses > 3 || consecuencias.huellas.containsKey('carta') ? null : uno(equipo);
      case TipoDeHistoria.elMote:
        // Tres de las cinco últimas victorias, y la última, de la misma manera.
        final l = [for (final r in f.history.where((r) => r.result == 'W').take(5)) _comoGana(r)];
        return f.socialMediaFollowers < 12000 || f.winStreak < 2 || f.history.length < 5 || l.where((c) => c == l.first).length < 3 ? null : uno(equipo);
      case TipoDeHistoria.laMania:
        final sf = scheduledFight;
        return sf == null || sf.isKotsFight || f.winStreak < 4 || weeksUntilFight() < 4 || weeksUntilFight() > 12 ? null : uno(equipo);
      case TipoDeHistoria.hablaDeEl:
        if (!conReportajes) return null;
        return deFuera(deEntonces(18).where((id) => !reportajes.any((r) => {r.a, r.b}.containsAll({id, tuId}))));
      case TipoDeHistoria.vuelvePorTi:
        if (!_puedesPelear || currentLeague == null) return null;
        final perdieron = deEntonces(10, ganaste: true).toSet();
        return deFuera([
          for (final e in reserva)
            if (e.f.weightClass == f.weightClass && mesDeHoy - e.desde >= 8 && edadDeHoy(e) <= kEdadParaVolver && perdieron.contains(e.f.id) &&
                nivelDe(e.f) >= nivelDe(f) - 14 && delMundo(e.f.name) == null)
              e.f.id,
        ]);
      case TipoDeHistoria.subeATuPeso:
        return uno([
          for (final x in equipo)
            if (x.weightClass != f.weightClass && [1, -1].any((k) => categoriaVecina(x.weightClass, k) == f.weightClass) && x.rank != 0 &&
                currentLeague != null && _ligaDe(x)?.acronym == currentLeague!.acronym && !esTuHijo(x.name) && x.wins + x.losses >= 5)
              x,
        ]);
      case TipoDeHistoria.loQueLeHiciste:
        if (!sinPelea || injuredWeeks > 0 || parado != null || estasFuera) return null;
        return deFuera(deEntonces(30, ganaste: true).where((id) => persona(id) == null && (archivo.fichas[id]?.fin ?? 0) > 0));
      default:
        return null;
    }
  }

  _Escena _escenaConNombre(Historia h, String el, Fighter? f, bool ya, int via, bool v) => switch (h.tipo) {
        TipoDeHistoria.laCarta => ya ? _cartaDespues(h, el) : _carta(h),
        TipoDeHistoria.laCartaAbierta => _cartaAbierta(h),
        TipoDeHistoria.elMote => ya ? _moteDespues(h, via) : _mote(h),
        TipoDeHistoria.laMania => ya ? _maniaDespues(h, via) : _mania(h, el),
        TipoDeHistoria.hablaDeEl => ya ? _hablaDespues(h, el, via) : _habla(h, el),
        TipoDeHistoria.vuelvePorTi => ya ? _porTiDespues(h, el, via, v) : _porTi(h, el),
        TipoDeHistoria.subeATuPeso => ya ? _subeDespues(h, f!, via) : _sube(h, f!),
        TipoDeHistoria.loQueLeHiciste => ya ? _hicisteDespues(h, el, via) : _hiciste(h, el),
        _ => _cerrar(h),
      };

  // ── LA CARTA ──────────────────────────────────────────────────────────────

  _Escena _carta(Historia h) {
    final String jefe = entrenadorPrincipal?.nombre ?? 'El del gimnasio';
    final Cercano? c = conVida ? losQueLlaman.where((c) => c.papel != Papel.hijo).firstOrNull : null;
    void queda(String que) {
      dejarHuella('carta');
      consecuencias.deQue['carta'] = que;
      _sigue(h, 25, 15, {'fue': 0});
    }

    return RandomEvent(
      'Una hoja y un boli',
      '$jefe se lo pide a todos los que empiezan.\n«Escribe quién vas a ser. Y no me lo enseñes.»\nTe deja en el vestuario, con la hoja encima de las rodillas.',
      'Escribir que serás campeón',
      'Escribir que no vas a cambiar',
      (_) {
        queda('campeon');
        asi(Rasgo.ambicion, 6);
        return 'Lo escribes grande, para que no quepa nada más.\n${_deja(this, moral: 5, disciplina: 1)}';
      },
      (_) {
        queda('igual');
        asi(Rasgo.humildad, 6);
        return 'Cierras el sobre con saliva. Se queda torcido.\n${_deja(this, moral: 7)}';
      },
      optionC: c == null ? null : 'Escribir solo un nombre',
      onOptionC: c == null
          ? null
          : (_) {
              queda('nombre>${c.clave}');
              asi(Rasgo.lealtad, 6);
              c.cerca = min(100, c.cerca + 4);
              return '${c.nombre}. Y debajo, nada. Se entiende igual.\n${_deja(this, moral: 6)}';
            },
    );
  }

  _Escena _cartaDespues(Historia h, String el) => RandomEvent(
        'El sobre estaba abierto',
        '$el lo ha encontrado detrás de tu taquilla.\nDice que no lo ha leído. Se le nota que sí.',
        'Leerla en alto, delante de todos',
        'Guardarla donde no mire nadie',
        (_) {
          gestoAnte(Mirada.gimnasio, 7);
          asi(Rasgo.sociabilidad, 4);
          acabarHistoria(h, Desenlace.amistad);
          return 'Nadie se ríe. Al día siguiente hay cuatro sobres más detrás de las taquillas.\n${_deja(this, moral: 4)}';
        },
        (_) {
          asi(Rasgo.prudencia, 4);
          acabarHistoria(h, Desenlace.pasado);
          return 'Un libro que no va a abrir nadie. Página cien.\n${_deja(this, disciplina: 1)}';
        },
      );

  /// Los años que tiene la carta.
  int get _anosDeLaCarta => switch (consecuencias.huellas['carta']) { (final int mes, _) => (mesDeHoy - mes) ~/ 12, _ => 0 };

  bool get _fuisteCampeon => currentFighter.titleWins > 0 || currentFighter.rank == 0 || vitrina.de(tuId).any((p) => p.tipo == TipoDePieza.cinturon);

  /// Lo que pone, leído hoy.
  String _loQuePone(bool alFinal) {
    final String que = consecuencias.deQue['carta'] ?? '';
    if (que == 'campeon') {
      return _fuisteCampeon
          ? '«Voy a ser campeón.» Lo escribió alguien que no sabía lo que costaba.'
          : alFinal
              ? '«Voy a ser campeón.» No fue. Miras la letra y te cae bien quien la escribió.'
              : '«Voy a ser campeón.» Todavía no. La doblas por los mismos pliegues.';
    }
    if (que == 'igual') {
      return currentFighter.socialMediaFollowers >= 100000
          ? '«No voy a cambiar.» Piensas en a quién se lo preguntarías. No sale nadie rápido.'
          : '«No voy a cambiar.» La letra sí. Lo demás, casi todo en su sitio.';
    }
    final Cercano? c = casa.todos.where((c) => 'nombre>${c.clave}' == que).firstOrNull;
    if (c == null) return 'Solo pone un nombre. Ya no contesta a ese teléfono.';
    return c.esta ? 'Solo pone un nombre: ${c.nombre}.' : 'Solo pone un nombre: ${c.nombre}. Hay cartas que llegan tarde.';
  }

  _Escena _cartaAbierta(Historia h) => RandomEvent(
        'Esa letra era tuya',
        'Buscando otra cosa se cae un sobre de un libro. Está amarillo.\nHan pasado $_anosDeLaCarta años.',
        'Abrirlo',
        'Dejarlo para el último día',
        (_) {
          final String que = consecuencias.deQue['carta'] ?? '', pone = _loQuePone(false);
          consecuencias.deQue['carta'] = 'leida';
          acabarHistoria(h, Desenlace.pasado);
          hito('Abres la carta que te escribiste', detalle: pone);
          if (que == 'campeon' && !_fuisteCampeon) {
            return '$pone\n${_deja(this, moral: -3, disciplina: 1, ritmo: 11, meses: 8, porque: 'Una hoja que escribiste hace años')}';
          }
          if (que == 'igual' && currentFighter.socialMediaFollowers >= 100000) {
            asi(Rasgo.humildad, 6);
            return '$pone\n${_deja(this, moral: -5, iq: 1)}';
          }
          final Cercano? c = casa.todos.where((c) => 'nombre>${c.clave}' == que && c.esta).firstOrNull;
          if (c != null) {
            c.cerca = min(100, c.cerca + 15);
            return _y([pone, 'Llamas a las once de la noche. «¿Ha pasado algo?» «No, nada. Quería oírte.»', _deja(this, moral: 9)]);
          }
          return '$pone\n${_deja(this, moral: que.startsWith('nombre') ? -6 : 9)}';
        },
        (_) {
          asi(Rasgo.paciencia, 6);
          acabarHistoria(h, Desenlace.pasado);
          return 'Otra vez al libro. Ahora ya sabes que está ahí.\n${_deja(this, moral: 3, disciplina: 1)}';
        },
      );

  /// El día que lo dejas, si queda una carta sin leer: se abre.
  void abrirLaCartaDelFinal() {
    final String que = consecuencias.deQue['carta'] ?? '';
    if (que.isEmpty || que == 'leida' || _anosDeLaCarta < 1) return;
    final String pone = _loQuePone(true);
    consecuencias.deQue['carta'] = 'leida';
    hito('Abres la carta que te escribiste', detalle: pone);
    alBuzon('Un sobre amarillo', 'Lo escribiste hace $_anosDeLaCarta años, antes de todo.\n$pone', tipo: 'gente', importante: true);
  }

  // ── EL MOTE ───────────────────────────────────────────────────────────────

  _Escena _mote(Historia h) {
    final FightRecord? u = currentFighter.history.where((r) => r.result == 'W').firstOrNull;
    if (u == null) return _cerrar(h);
    final String como = _comoGana(u), viejo = currentFighter.nickname;
    final l = [for (final x in kMotes[como]!) if (x != viejo) x];
    final String mote = l[h.quien % l.length];
    consecuencias.deQue[h.tipo.name] = '$mote>$viejo';
    final int estilo = kMotes.keys.toList().indexOf(como);
    return RandomEvent(
      'Así te llaman',
      _y([
        'La crónica de hoy no pone tu nombre. Pone «$mote».',
        'En la grada había una pancarta. La última letra bajaba por la pared.',
        viejo.isEmpty ? 'Nunca habías tenido un mote.' : 'Hasta ayer eras «$viejo».',
      ]),
      'Que se quede',
      'Decir que ya tienes nombre',
      (_) {
        currentFighter.nickname = mote;
        gestoAnte(Mirada.comercial, 6);
        _sigue(h, 60, 30, {'fue': 0, 's': estilo, 'p': currentFighter.history.length});
        return 'Desde hoy, en los carteles eres «$mote».\n${_deja(this, seguidores: _fans(0.05), promotora: 4)}';
      },
      (_) {
        gestoAnte(Mirada.deportiva, 4);
        _sigue(h, 25, 15, {'fue': 1, 's': estilo});
        return 'Lo dices dos veces, despacio. En la rueda de prensa lo apuntan mal las dos.\n${_deja(this, moral: 5, promotora: -3)}';
      },
    );
  }

  _Escena _moteDespues(Historia h, int via) {
    final p = (consecuencias.deQue[h.tipo.name] ?? '>').split('>');
    final String mote = p.first, viejo = p.last;
    final f = currentFighter;
    void vuelveElDeAntes() => f.nickname = viejo;
    if (mote.isEmpty) return _cerrar(h);
    if (via == 1) {
      return RandomEvent(
        'Ya estaba impreso',
        'Cuatro mil carteles. Debajo de tu cara pone «$mote».\n«Tirarlos vale dinero», dice la chica de la imprenta. No es culpa suya.',
        'Que se queden así',
        'Pedir que los hagan otra vez',
        (_) {
          f.nickname = mote;
          gestoAnte(Mirada.comercial, 5);
          acabarHistoria(h, Desenlace.pasado);
          return 'Al tercer día te giras cuando alguien dice «$mote» por la calle.\n${_deja(this, promotora: 6, seguidores: _fans(0.04), moral: -3)}';
        },
        (_) {
          gestoAnte(Mirada.comercial, -5);
          asi(Rasgo.ego, 4);
          acabarHistoria(h, Desenlace.respeto);
          return 'Los vuelven a imprimir. Los otros los tiene un coleccionista.\n${_deja(this, promotora: -8, moral: 7)}';
        },
      );
    }
    if (f.nickname != mote) return _cerrar(h);
    if (f.history.length <= (h.datos['p'] ?? 0)) return _espera(h, 20);
    final FightRecord u = f.history.first;
    if (u.result == 'W' && _comoGana(u) == kMotes.keys.elementAt(h.datos['s'] ?? 0)) {
      return RandomEvent(
        'Una camiseta con tu mote',
        'Un chico de la grada lleva «$mote» pintado con rotulador en una camiseta blanca.\nAlguien de la promotora también lo ha visto, y ha hecho una cuenta en una servilleta.',
        'Venderlas',
        'Pintarle la suya de verdad',
        (_) {
          gestoAnte(Mirada.comercial, 5);
          asi(Rasgo.materialismo, 4);
          acabarHistoria(h, Desenlace.pasado);
          return 'Se acaban en una tarde. La del chico era mejor.\n${_deja(this, dinero: _pago(0.35, 800, 70000))}';
        },
        (_) {
          gestoAnte(Mirada.historia, 5);
          asi(Rasgo.generosidad, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'La firmas encima del rotulador. Dice que no la va a lavar nunca, y se le cree.\n${_deja(this, moral: 7, seguidores: _fans(0.03))}';
        },
      );
    }
    return RandomEvent(
      '«¿Y ese es $mote?»',
      u.result == 'W'
          ? 'Has ganado, pero no como dice el mote. Lo comenta alguien detrás de ti, en la cola del aeropuerto.'
          : 'Has perdido. Con un mote así, el chiste se hace solo. Lo oyes tres veces antes de llegar a casa.',
      'Volver a ser lo que esperan',
      'Quitártelo',
      (_) {
        gestoAnte(Mirada.comercial, 5);
        asi(Rasgo.competitividad, 5);
        acabarHistoria(h, Desenlace.pasado);
        return 'Desde el lunes entrenas solo lo que sale en los vídeos.\n${_deja(this, seguidores: _fans(0.04), disciplina: -2, ritmo: -7, meses: 6, porque: 'Entrenar para el mote')}';
      },
      (_) {
        vuelveElDeAntes();
        gestoAnte(Mirada.deportiva, 5);
        asi(Rasgo.humildad, 5);
        acabarHistoria(h, Desenlace.respeto);
        return _y([
          viejo.isEmpty ? 'En el siguiente cartel solo pone tu nombre. Ocupa menos y se lee mejor.' : 'En el siguiente cartel vuelves a ser «$viejo».',
          _deja(this, moral: 6, seguidores: -_fans(0.03)),
        ]);
      },
    );
  }

  // ── LA MANÍA ──────────────────────────────────────────────────────────────

  static const List<String> _kCosas = ['los pantalones', 'los calcetines', 'los guantes de calentar'];

  _Escena _mania(Historia h, String el) {
    if (scheduledFight == null) return _cerrar(h);
    final String cosa = _kCosas[h.datos['c'] ??= h.quien % _kCosas.length];
    return RandomEvent(
      'No están en la bolsa',
      'Llevas ${currentFighter.winStreak} seguidas ganadas con $cosa de siempre. Nadie los ha lavado sin permiso.\nFaltan días para la pelea y en la bolsa no están.',
      'Volver a por ellos, sea donde sea',
      'Pelear con otros',
      (_) {
        asi(Rasgo.perseverancia, 4);
        _sigueTrasPelear(h, {'fue': 0});
        return 'Seis horas de carretera, ida y vuelta. Estaban encima de la lavadora.\n${_deja(this, fatiga: 11, moral: 8)}';
      },
      (_) {
        asi(Rasgo.prudencia, 4);
        _sigueTrasPelear(h, {'fue': 1});
        return 'Son nuevos. Hacen ruido al andar.\n${_deja(this, moral: -7, disciplina: 1)}';
      },
      optionC: 'Pedirle los suyos a $el',
      onOptionC: (_) {
        _gesto(h, TipoDeHecho.respeto);
        gestoAnte(Mirada.gimnasio, 4);
        _sigueTrasPelear(h, {'fue': 2});
        return 'Te los da sin preguntar. «Con esos perdí yo», dice cuando ya te vas.\n${_deja(this, moral: -2)}';
      },
    );
  }

  _Escena _maniaDespues(Historia h, int via) => _trasPelear(h, (gano, r) {
        final String cosa = _kCosas[h.datos['c'] ?? 0];
        if (!gano) {
          return RandomEvent(
            'Lo sabías',
            via == 0
                ? 'Los llevabas puestos, y has perdido igual.\nEn el vestuario te quedas mirando $cosa como si te debieran una explicación.'
                : 'No los llevabas, y has perdido.\nEn casa están $cosa de siempre, encima de la lavadora.',
            'Echarles la culpa',
            'Ver la pelea entera, sin parar',
            (_) {
              asi(Rasgo.responsabilidad, -5);
              acabarHistoria(h, Desenlace.pasado);
              return 'Duermes mejor. No es lo mismo que aprender algo.\n${_deja(this, moral: 6, disciplina: -2)}';
            },
            (_) {
              asi(Rasgo.responsabilidad, 6);
              acabarHistoria(h, Desenlace.pasado);
              return 'En el segundo asalto bajas la mano. Las cuatro veces.\n${_deja(this, moral: -4, iq: 1, ritmo: 9, meses: 5, porque: 'Ver lo que hiciste mal')}';
            },
          );
        }
        return RandomEvent(
          via == 0 ? 'Van contigo a todas partes' : 'No eran ellos',
          via == 0
              ? 'Otra más con $cosa de siempre. Ya tienen un agujero.\nAlguien de tu esquina propone enmarcarlos.'
              : 'Has ganado sin $cosa de siempre.\nLlevas dos días sin saber si eso es bueno.',
          'Dárselos a un chaval que empieza',
          via == 0 ? 'Seguir hasta que se rompan' : 'Tirarlos sin mirar',
          (_) {
            asi(Rasgo.generosidad, 4);
            gestoAnte(Mirada.gimnasio, 5);
            acabarHistoria(h, Desenlace.amistad);
            return 'Le quedan enormes. Pelea el sábado con ellos, y no se los quita en el coche.\n${_deja(this, moral: 5)}';
          },
          (_) {
            acabarHistoria(h, Desenlace.pasado);
            if (via == 0) {
              asi(Rasgo.disciplina, -3);
              return 'El agujero ya es parte del plan.\n${_deja(this, moral: 7, disciplina: -1)}';
            }
            asi(Rasgo.prudencia, 4);
            return 'El cubo está lleno y hay que empujar. Quien gana eres tú: eso ya no se te olvida.\n${_deja(this, disciplina: 2, iq: 1)}';
          },
        );
      });

  // ── VEINTE MINUTOS Y UNA SILLA ────────────────────────────────────────────

  _Escena _habla(Historia h, String el) {
    void va(TuVoz v) => _sigue(h, 12, 8, {'fue': v.index - 1});
    return RandomEvent(
      'Veinte minutos y una silla',
      'Preparan un reportaje sobre $el, y quieren que hables tú.\nHay una silla, dos focos y una sola pregunta: «¿Cómo era tenerle delante?».',
      'Contar lo bueno',
      'Contarlo todo',
      (_) {
        _gesto(h, TipoDeHecho.respeto);
        asi(Rasgo.generosidad, 4);
        va(TuVoz.bien);
        return 'Hablas de su derecha, y de una noche que no viste venir. Se te pasan los veinte minutos.\n${_deja(this, moral: 4)}';
      },
      (_) {
        _gesto(h, TipoDeHecho.desplante);
        gestoAnte(Mirada.historia, 4);
        if (delMundo(el) != null) calentar(el, 18);
        va(TuVoz.verdad);
        return 'Cuentas lo del pasillo del hotel. El del sonido levanta la cabeza.\n${_deja(this, seguidores: _fans(0.05), moral: -2)}';
      },
      optionC: 'No sentarte en esa silla',
      onOptionC: (_) {
        asi(Rasgo.sociabilidad, -3);
        gestoAnte(Mirada.comercial, -3);
        va(TuVoz.callas);
        return 'Lo dices por teléfono. Al otro lado, alguien apaga un foco.\n${_deja(this, disciplina: 1)}';
      },
    );
  }

  _Escena _hablaDespues(Historia h, String el, int via) {
    final TuVoz voz = TuVoz.values[(via + 1).clamp(1, 3)];
    if (h.datos['d'] != 1) {
      h.datos['d'] = 1;
      final Hecho? u = archivo.entre(tuId, h.quien).where((x) => x.tipo == TipoDeHecho.pelea).lastOrNull;
      if (u == null || !conReportajes) return _cerrar(h);
      publicarReportaje(Reportaje(TipoDeReportaje.entrevista, a: h.quien, b: tuId, desde: u.cuando, cuando: mesDeHoy, voz: voz));
    }
    return RandomEvent(
      'Lo han estrenado',
      switch (voz) {
        TuVoz.verdad => 'El reportaje de $el ya está en Prensa. Al final sales tú.\nHan dejado la frase que pediste que quitaran.',
        TuVoz.callas => 'El reportaje de $el ya está en Prensa. Al final sale una silla vacía.\nDebajo han puesto tu nombre.',
        _ => 'El reportaje de $el ya está en Prensa. Al final sales tú.\nTe ha escrito esta mañana: «No sabía que pensabas eso».',
      },
      'Escribir a $el',
      'No leer lo que dicen',
      (_) {
        asi(Rasgo.humildad, 4);
        _gesto(h, TipoDeHecho.respeto);
        enfriarRivalidad(el);
        acabarHistoria(h, voz == TuVoz.verdad ? Desenlace.respeto : Desenlace.amistad);
        return voz == TuVoz.verdad
            ? 'Contesta a las tres horas: «Era verdad. Pero era mía». Y luego un pulgar.\n${_deja(this, moral: 3)}'
            : 'Quedáis para comer un día. Los dos sabéis que no, y da igual.\n${_deja(this, moral: 6)}';
      },
      (_) {
        asi(Rasgo.disciplina, 3);
        acabarHistoria(h, Desenlace.pasado);
        return 'El móvil se pasa la tarde boca abajo, vibrando contra la mesa.\n${_deja(this, disciplina: 1, seguidores: _fans(0.02))}';
      },
    );
  }

  // ── VUELVE POR TI ─────────────────────────────────────────────────────────

  EnReserva? _enReserva(int id) => reserva.where((e) => e.f.id == id).firstOrNull;

  _Escena _porTi(Historia h, String el) {
    final EnReserva? e = _enReserva(h.quien);
    final League? l = currentLeague;
    if (e == null || l == null || !_puedesPelear) return _cerrar(h);
    final int edad = edadDeHoy(e);
    return RandomEvent(
      'Una foto pegada en un saco',
      '$el lo dejó. Tiene $edad años y una vida tranquila.\nHa vuelto a entrenar. En el saco ha pegado una foto tuya, de la noche que le ganaste.',
      'Firmar con él',
      'Decirle que se quede en casa',
      (_) {
        if (!vuelveALaJaula(e, PorQueVuelve.porTi, azarDeHistorias, en: l)) {
          acabarHistoria(h, Desenlace.pasado);
          return 'No pasa el reconocimiento médico. Se lleva la foto doblada en el bolsillo.\n${_deja(this, moral: -3)}';
        }
        prometerPelea(el);
        gestoAnte(Mirada.historia, 4);
        asi(Rasgo.competitividad, 5);
        _sigueTrasFirmar(h, {'fue': 0, 'e': edad});
        return '$el firma con ${l.name}. Será vuestra próxima pelea.\n${_deja(this, promotora: 6, seguidores: _fans(0.05))}';
      },
      (_) {
        _gesto(h, TipoDeHecho.desplante);
        _sigue(h, 30, 20, {'fue': 1, 'e': edad, 'v': personalidad(h.quien)[Rasgo.ego] + personalidad(h.quien)[Rasgo.competitividad] >= 105 ? 1 : 0});
        return '«Tú ya no estás para esto», le dices. Se hace un silencio de los que se recuerdan.\n${_deja(this, moral: -3)}';
      },
      optionC: 'Ir a verle antes de contestar',
      onOptionC: (_) {
        _gesto(h, TipoDeHecho.ayuda);
        asi(Rasgo.generosidad, 5);
        gestoAnte(Mirada.historia, 5);
        acabarHistoria(h, Desenlace.amistad);
        return 'Hacéis tres asaltos sin público. Al acabar despega él mismo la foto.\n${_deja(this, moral: 8, fatiga: 7, iq: 1)}';
      },
    );
  }

  _Escena _porTiDespues(Historia h, String el, int via, bool v) {
    final int edad = h.datos['e'] ?? 38;
    if (via == 0) {
      final f = currentFighter;
      if (f.history.length <= (h.datos['p'] ?? 0) || f.history.first.opponentName != el) {
        return peleaHablada(el) || scheduledFight?.opponent.name == el ? _espera(h, 10) : _cerrar(h);
      }
      final Fighter? x = delMundo(el);
      if (x == null) return _cerrar(h);
      final bool gano = f.history.first.result == 'W';
      return gano
          ? RandomEvent(
              'Se ha sentado en el centro',
              '$el se quita los guantes y los deja en la lona. A los $edad años, y esta vez sí.\nEl árbitro no sabe si apartarse.',
              'Sentarte a su lado',
              'Levantarle tú la mano',
              (_) {
                cuelgaLosGuantes(x);
                _gesto(h, TipoDeHecho.respeto);
                asi(Rasgo.humildad, 6);
                gestoAnte(Mirada.historia, 8);
                acabarHistoria(h, Desenlace.amistad);
                return 'No habláis. Es la foto del año y ninguno de los dos mira a la cámara.\n$el lo deja para siempre.\n${_deja(this, moral: 8)}';
              },
              (_) {
                cuelgaLosGuantes(x);
                _gesto(h, TipoDeHecho.respeto);
                gestoAnte(Mirada.comercial, 5);
                acabarHistoria(h, Desenlace.respeto);
                return 'El pabellón se pone de pie. Por él, y un poco por ti.\n$el lo deja para siempre.\n${_deja(this, moral: 4, seguidores: _fans(0.08))}';
              },
            )
          : RandomEvent(
              'La foto ya no está en el saco',
              '$el tiene $edad años y te ha ganado.\nEn el vestuario le oyes reír al otro lado de la pared.',
              'Pedir otra',
              'Llevarle tú la foto',
              (_) {
                if (_puedesPelear) prometerPelea(el);
                calentar(el, 20);
                asi(Rasgo.competitividad, 6);
                acabarHistoria(h, Desenlace.reavivada);
                return _y([_puedesPelear || peleaHablada(el) ? 'Dice que sí antes de que acabes la frase. Será vuestra próxima pelea.' : 'Dice que sí. Cuándo, ya se verá.', _deja(this, moral: 3)]);
              },
              (_) {
                _gesto(h, TipoDeHecho.respeto);
                enfriarRivalidad(el);
                asi(Rasgo.humildad, 6);
                acabarHistoria(h, Desenlace.respeto);
                return 'La firmáis los dos. La cuelga en su cocina.\n${_deja(this, moral: 6, iq: 1)}';
              },
            );
    }
    final EnReserva? e = _enReserva(h.quien);
    if (v && e != null && currentLeague != null) vuelveALaJaula(e, PorQueVuelve.porTi, azarDeHistorias, en: currentLeague);
    if (v && delMundo(el) != null) {
      return RandomEvent(
        'Ha firmado sin ti',
        '$el ha vuelto igual. En la presentación hay una silla vacía a su lado.\n«Es para quien no quiso venir», dice.',
        'Sentarte en ella',
        'Dejar que hable solo',
        (_) {
          calentar(el, 25);
          gestoAnte(Mirada.comercial, 5);
          acabarHistoria(h, Desenlace.reavivada);
          final bool puede = _puedesPelear;
          if (puede) prometerPelea(el);
          return _y([puede ? 'Apareces a mitad de una pregunta. Será vuestra próxima pelea.' : 'Apareces a mitad de una pregunta. Ahora falta que os pongan fecha.', _deja(this, promotora: 6, seguidores: _fans(0.06))]);
        },
        (_) {
          asi(Rasgo.paciencia, 5);
          acabarHistoria(h, Desenlace.distancia);
          return 'La silla sale en todos los vídeos. Alguien le ha puesto un sombrero.\n${_deja(this, seguidores: -_fans(0.03), disciplina: 1)}';
        },
      );
    }
    return RandomEvent(
      'Vende el saco',
      '$el ha puesto un anuncio: saco de cuero, muy usado, marcas de una foto.\nPide poco.',
      'Comprárselo',
      'Llamarle',
      (_) {
        final int vale = min(max(0, money), _pago(0.02, 150, 1200));
        gestoAnte(Mirada.historia, 4);
        acabarHistoria(h, Desenlace.respeto);
        return 'No pones tu nombre. Te lo manda con una nota: «Ya sabía que eras tú».\n${_deja(this, dinero: -vale, moral: 5)}';
      },
      (_) {
        _gesto(h, TipoDeHecho.respeto);
        asi(Rasgo.humildad, 5);
        acabarHistoria(h, Desenlace.amistad);
        return '«Tenías razón», dice. «Pero podías habérmelo dicho de otra manera.»\n${_deja(this, moral: 3, iq: 1)}';
      },
    );
  }

  // ── SE PASA A TU PESO ─────────────────────────────────────────────────────

  _Escena _sube(Historia h, Fighter f) {
    final String tuyo = currentFighter.weightClass, el = f.name;
    if (f.weightClass == tuyo) return _cerrar(h);
    return RandomEvent(
      'La báscula del rincón',
      '$el se ha pesado tres veces seguidas.\n«Donde estoy ya no puedo más. Me voy a pasar a tu peso.»\nLo dice mirando los números, no a ti.',
      'Decirle que cabéis los dos',
      'Pedirle que aguante un año',
      (_) {
        moverDePeso(f, tuyo, puesto: currentFighter.rank >= 1 && currentFighter.rank <= 10 ? currentFighter.rank + 4 : 99);
        _gesto(h, TipoDeHecho.ayuda);
        gestoAnte(Mirada.gimnasio, 6);
        asi(Rasgo.generosidad, 5);
        _sigue(h, 60, 40, {'fue': 0});
        return '$el ya es de tu peso. El lunes come por primera vez en dos años.\n${_deja(this, moral: 3, ritmo: 8, meses: 8, porque: 'Entrenar con alguien de tu peso')}';
      },
      (_) {
        f
          ..cardio = max(35, f.cardio - 3)
          ..chin = max(35, f.chin - 2);
        _gesto(h, TipoDeHecho.desplante);
        asi(Rasgo.ambicion, 4);
        _sigue(h, 50, 30, {'fue': 1});
        return '«Un año», repite. Y se vuelve a pesar.\n${_deja(this, moral: -4)}';
      },
      optionC: 'Decirle que entonces no entrenáis juntos',
      onOptionC: (_) {
        moverDePeso(f, tuyo, puesto: currentFighter.rank >= 1 && currentFighter.rank <= 10 ? currentFighter.rank + 4 : 99);
        seVaDelGimnasio(f, 60);
        calentar(el, 22);
        _gesto(h, TipoDeHecho.desplante);
        gestoAnte(Mirada.gimnasio, -6);
        asi(Rasgo.competitividad, 5);
        _sigue(h, 60, 40, {'fue': 2});
        return '$el ya es de tu peso, y vacía la taquilla. Os cruzáis en la escalera.\n${_deja(this, moral: -5)}';
      },
    );
  }

  _Escena _subeDespues(Historia h, Fighter f, int via) {
    final String el = f.name;
    if (via == 1) {
      if (!companeros.contains(el)) return _cerrar(h);
      return RandomEvent(
        'El suelo de la ducha',
        'Han encontrado a $el en la ducha, sentado, con el agua cayéndole encima.\nFaltaban ochocientos gramos.',
        'Llevarle tú a cambiarse de peso',
        'Decirle que esto es el oficio',
        (_) {
          moverDePeso(f, currentFighter.weightClass);
          _gesto(h, TipoDeHecho.ayuda);
          gestoAnte(Mirada.gimnasio, 6);
          acabarHistoria(h, Desenlace.amistad);
          return 'Firma el papel con la mano temblando. $el ya es de tu peso.\n${_deja(this, moral: 5)}';
        },
        (_) {
          seVaDelGimnasio(f, 60);
          _gesto(h, TipoDeHecho.desplante);
          gestoAnte(Mirada.gimnasio, -9);
          acabarHistoria(h, Desenlace.distancia);
          return 'Asiente. El viernes vacía la taquilla.\n${_deja(this, moral: -6, disciplina: 1)}';
        },
      );
    }
    if (f.weightClass != currentFighter.weightClass || _ligaDe(f)?.acronym != currentLeague?.acronym) return _cerrar(h);
    if (!_puedesPelear) {
      h.datos['n'] = (h.datos['n'] ?? 0) + 1;
      return h.datos['n']! > 5 ? _cerrar(h) : _espera(h, 10);
    }
    final bool juntos = companeros.contains(el);
    return RandomEvent(
      'Ya preguntan por los dos',
      juntos
          ? 'La promotora quiere a $el contra ti. Os llaman el mismo día, con diez minutos de diferencia.\nLe ves colgar al otro lado del tatami.'
          : 'La promotora quiere a $el contra ti. «Se conocen de sobra», han puesto en el correo.',
      'Decir que sí',
      'No pelear nunca contra él',
      (_) {
        if (juntos) seVaDelGimnasio(f, 18);
        prometerPelea(el);
        asi(Rasgo.competitividad, 5);
        gestoAnte(Mirada.gimnasio, juntos ? -4 : 0);
        acabarHistoria(h, juntos ? Desenlace.distancia : Desenlace.reavivada);
        return _y([juntos ? 'Desde mañana, cada uno en un gimnasio. $el no vuelve por el gimnasio hasta entonces.' : 'Contesta antes que tú.', 'Será vuestra próxima pelea.', _deja(this, promotora: 8)]);
      },
      (_) {
        consecuencias.nuncaContra.add(idDe(f));
        _gesto(h, TipoDeHecho.respeto);
        asi(Rasgo.lealtad, 7);
        gestoAnte(Mirada.gimnasio, 7);
        gestoAnte(Mirada.promotores, -5);
        acabarHistoria(h, Desenlace.amistad);
        return 'Lo ponéis por escrito en una hoja cualquiera: nunca entre vosotros.\n${_deja(this, promotora: -7, moral: 7)}';
      },
    );
  }

  // ── LO QUE LE HICISTE ─────────────────────────────────────────────────────

  _Escena _hiciste(Historia h, String el) => RandomEvent(
        'Cuatro chavales los sábados',
        '$el ya no pelea. Los sábados enseña a cuatro chavales en un garaje.\n«Llevo años intentando explicarles lo que me hiciste aquella noche. No me sale.»',
        'Ir el sábado',
        'Mandarle el vídeo con tus notas',
        (_) {
          _gesto(h, TipoDeHecho.ayuda);
          asi(Rasgo.generosidad, 6);
          gestoAnte(Mirada.historia, 5);
          _sigue(h, 90, 40, {'fue': 0});
          return 'Se lo haces a él, despacio, delante de los cuatro. Aplauden. Él también.\n${_deja(this, fatiga: 6, moral: 7)}';
        },
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          _sigue(h, 90, 40, {'fue': 1});
          return 'Al apuntarlo entiendes por qué funcionó. No era por lo que creías.\n${_deja(this, iq: 1, moral: 2)}';
        },
        optionC: 'Decirle que siga intentándolo',
        onOptionC: (_) {
          _gesto(h, TipoDeHecho.desplante);
          asi(Rasgo.ego, 4);
          _sigue(h, 90, 40, {'fue': 2});
          return 'Se ríe por educación. Oyes a uno de los chavales preguntar qué has dicho.\n${_deja(this, moral: -3)}';
        },
      );

  _Escena _hicisteDespues(Historia h, String el, int via) {
    if (via == 2) {
      return RandomEvent(
        'Ya le sale',
        'En un torneo de barrio, un chico de quince años ha ganado con tu golpe. El de aquella noche.\nEn la esquina estaba $el.',
        'Ir a ver al chico',
        'Colgar el vídeo',
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          asi(Rasgo.humildad, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'Te corrige el pie. Tiene razón.\n${_deja(this, moral: 5, iq: 1)}';
        },
        (_) {
          gestoAnte(Mirada.comercial, 4);
          acabarHistoria(h, Desenlace.pasado);
          return '«Patente registrada», pones. $el no le da a me gusta.\n${_deja(this, seguidores: _fans(0.05))}';
        },
      );
    }
    final Fighter? x = persona(h.datos['x'] ??= _unChaval()?.id ?? 0);
    if (x == null) return _cerrar(h);
    return RandomEvent(
      'El mejor de los cuatro',
      '$el ha venido con uno de los suyos: ${x.name}, ${x.age} años.\n«Yo ya no sé qué más enseñarle», dice. El chico no suelta la bolsa.',
      'Que se quede a entrenar contigo',
      'Que siga con $el',
      (_) {
        vuelveAlGimnasio(x);
        _aprende(x, techo: 2, habilidades: 2);
        _gesto(h, TipoDeHecho.ayuda);
        gestoAnte(Mirada.gimnasio, 5);
        acabarHistoria(h, Desenlace.amistad);
        return 'El lunes. ${x.name} vuelve a entrenar contigo cada día.\n${_deja(this, moral: 5, ritmo: 5, meses: 8, porque: 'Alguien que te mira las manos')}';
      },
      (_) {
        _aprende(x, techo: 1, habilidades: 1);
        _gesto(h, TipoDeHecho.respeto);
        asi(Rasgo.prudencia, 4);
        acabarHistoria(h, Desenlace.respeto);
        return '$el se queda un segundo de más con la mano en el hombro del chico.\n${_deja(this, moral: 7)}';
      },
    );
  }

  /// Un chaval del mundo que aún no es de nadie.
  Fighter? _unChaval() {
    final l = [
      for (final x in mundo)
        if (x.age <= 21 && x.wins + x.losses <= 8 && x.pais == paisDelJugador && !companeros.contains(x.name) && !esTuHijo(x.name) && !noVuelve(x)) x,
    ];
    final m = l.isNotEmpty ? l : [for (final x in mundo) if (x.age <= 22 && !companeros.contains(x.name) && !esTuHijo(x.name) && !noVuelve(x)) x];
    if (m.isEmpty) return null;
    final x = m[azarDeHistorias.nextInt(m.length)];
    idDe(x);
    return x;
  }
}
