// Lo que quiere la gente de tu entorno, cuando choca con lo que quieres tú: una
// sola oportunidad para dos, un cuaderno que habla de ti, un guion que no has
// escrito y un secreto que le conviene saber a alguien. Las metas, en
// lib/caracter.dart y lib/metas_de_la_gente.dart.
//
// `part` de lib/historias_escenas.dart. Lo que dice cada frase, pasa
// (test/historias_de_la_carrera_test.dart las recorre enteras).
part of 'historias_escenas.dart';

extension EscenasDeMetas on Manager {
  (Fighter?, int, Hecho?)? _candidatoDeMetas(TipoDeHistoria t, (Fighter?, int, Hecho?)? Function(Iterable<Fighter>) uno) {
    final f = currentFighter;
    switch (t) {
      case TipoDeHistoria.soloUnHueco:
        final Fighter? c = _elCampeon();
        if (!_puedesPelear || c == null || companeros.contains(c.name) || f.rank < 1 || f.rank > 5) return null;
        final l = [
          for (final x in mundo)
            if (x.weightClass == f.weightClass && _ligaDe(x)?.acronym == currentLeague?.acronym && x.rank >= 1 && x.rank <= 10 &&
                !esTuHijo(x.name) && !rivals.contains(x.name) && !noVuelve(x) && metaDe(idDe(x)) == Meta.serCampeon)
              x,
        ];
        final deAqui = [for (final x in l) if (companeros.contains(x.name)) x];
        // Si no hay ninguno en el gimnasio, alguno se ha venido al que te ha
        // llevado hasta ahí arriba.
        return uno(deAqui.isNotEmpty || playerGym != null ? deAqui : l);
      case TipoDeHistoria.elCuaderno:
        return f.wins < 5 ? null : uno([
          for (final x in equipo)
            if (x.age <= f.age && x.mediaGeneral < f.mediaGeneral && x.mediaGeneral >= f.mediaGeneral - 30 && !esTuHijo(x.name) &&
                personalidad(idDe(x))[Rasgo.competitividad] >= 30)
              x,
        ]);
      case TipoDeHistoria.elGuion:
        if (!_puedesPelear || f.socialMediaFollowers < 15000 || f.rank == 0) return null;
        return uno([
          for (final x in mundo)
            if (x.weightClass == f.weightClass && _ligaDe(x)?.acronym == currentLeague?.acronym && x.rank != 0 && x.rank <= 15 &&
                !companeros.contains(x.name) && !rivals.contains(x.name) && (nivelDe(x) - nivelDe(f)).abs() <= 6)
              x,
        ]);
      case TipoDeHistoria.seMarcha:
        if (currentLeague == null) return null;
        return uno([
          // De tu gimnasio o de quien se fía de ti.
          for (final x in [...equipo, for (final id in tuCirculo) ?persona(id)])
            if (_ligaDe(x)?.acronym == currentLeague?.acronym && x.name != currentFighter.name && !esTuHijo(x.name) && !entrenando &&
                (companeros.contains(x.name) || relacion(idDe(x), tuId).confianza >= 50) && delMundo(x.name) != null && tieneOfertasDeFuera(x))
              x,
        ]);
      default:
        return null;
    }
  }

  _Escena _escenaDeMetas(Historia h, String el, Fighter f, bool ya, int via, bool v) => switch (h.tipo) {
        TipoDeHistoria.soloUnHueco => ya ? _huecoDespues(h, f, via) : _hueco(h, f),
        TipoDeHistoria.elCuaderno => ya ? _cuadernoDespues(h, f, via) : _cuaderno(h, f),
        TipoDeHistoria.elGuion => ya ? _guionDespues(h, f, via) : _guion(h, f),
        TipoDeHistoria.seMarcha => ya ? _marchaDespues(h, f, via, v) : _marcha(h, f),
        _ => _cerrar(h),
      };

  Fighter? _elCampeon() => mundo
      .where((x) => x.rank == 0 && x.weightClass == currentFighter.weightClass && _ligaDe(x)?.acronym == currentLeague?.acronym)
      .firstOrNull;

  // ── SOLO HAY UN HUECO ─────────────────────────────────────────────────────

  _Escena _hueco(Historia h, Fighter f) {
    final Fighter? c = _elCampeon();
    if (c == null || !_puedesPelear) return _cerrar(h);
    if (!companeros.contains(f.name)) {
      vuelveAlGimnasio(f);
      h.datos['n'] = 1;
    }
    final String jefe = entrenadorPrincipal?.nombre ?? 'Quien os entrena';
    void vaEl() {
      ponerElPrimero(f);
      _sigue(h, 34, 10, {'fue': 1});
    }

    String gana() {
      prometerPelea(c.name);
      _sigueTrasFirmar(h, {'fue': 0});
      return 'La promotora escribe tu nombre: ${c.name}, por el cinturón.';
    }

    return RandomEvent(
      'Solo hay un hueco',
      _y([
        if (h.datos['n'] == 1) '${f.name} se vino a tu gimnasio hace dos meses, por lo bien que te iba a ti.',
        '${f.name} y tú vais a por el mismo cinturón, y la promotora tiene una sola fecha.',
        '$jefe ha dejado el teléfono boca abajo en el banco. «Quieren un nombre antes del lunes.»',
      ]),
      'Decir el tuyo',
      'Decir el de ${f.name}',
      (_) {
        asi(Rasgo.ambicion, 7);
        _gesto(h, TipoDeHecho.desplante);
        gestoAnte(Mirada.gimnasio, -8);
        final Personalidad p = personalidad(h.quien);
        final bool seVa = p[Rasgo.lealtad] + p[Rasgo.humildad] < p[Rasgo.ambicion] + p[Rasgo.ego];
        if (seVa) seVaDelGimnasio(f, 60);
        return _y([
          gana(),
          seVa ? '${f.name} vacía la taquilla esa misma tarde. No da un portazo; la deja abierta.' : '${f.name} te sujeta los paos igual que ayer. No habla.',
          _deja(this, moral: -4, promotora: 4),
        ]);
      },
      (_) {
        asi(Rasgo.generosidad, 7);
        _gesto(h, TipoDeHecho.ayuda);
        gestoAnte(Mirada.gimnasio, 10);
        vaEl();
        return '${f.name} no dice gracias. Dice: «¿Estás seguro?».\n${_deja(this, moral: -5)}';
      },
      optionC: 'Que lo decida el tatami',
      onOptionC: (_) {
        asi(Rasgo.competitividad, 6);
        gestoAnte(Mirada.gimnasio, 4);
        final bool ganas = _suerte((50 + (currentFighter.mediaGeneral - f.mediaGeneral) * 4).clamp(20, 80));
        if (ganas) {
          _gesto(h, TipoDeHecho.respeto);
          return _y(['Tres asaltos con la puerta cerrada. Ganas dos.', gana(), _deja(this, fatiga: 14, moral: 4)]);
        }
        vaEl();
        return 'Tres asaltos con la puerta cerrada. ${f.name} gana dos, y va él.\n${_deja(this, fatiga: 14, moral: -8)}';
      },
    );
  }

  /// La pelea prometida es la próxima: se cuenta después de pelearla.
  void _sigueTrasFirmar(Historia h, Map<String, int> datos) => _sigue(h, 40, 10, {'p': currentFighter.history.length, ...datos});

  _Escena _huecoDespues(Historia h, Fighter f, int via) {
    if (via == 0) {
      if (currentFighter.history.length <= (h.datos['p'] ?? 0)) return _espera(h, 10);
      final bool campeon = currentFighter.rank == 0, aqui = companeros.contains(f.name);
      return RandomEvent(
        campeon ? 'La primera foto con el cinturón' : 'Lo que pudo ser suyo',
        campeon
            ? 'En la foto sale todo el gimnasio.\n${aqui ? '${f.name} está en una esquina, aplaudiendo despacio.' : 'Donde se ponía ${f.name} hay un hueco. Nadie lo ha tapado.'}'
            : 'No ha podido ser.\n${aqui ? '${f.name} te quita las vendas sin mirarte.' : '${f.name} lo ha visto por la tele. No ha escrito.'}',
        aqui ? 'Prometerle la siguiente' : 'Llamarle',
        'Dejarlo estar',
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          asi(Rasgo.humildad, 4);
          acabarHistoria(h, Desenlace.respeto);
          if (!aqui) {
            vuelveAlGimnasio(f);
            return '${f.name} tarda en contestar. El lunes está en la puerta con la bolsa.\n${_deja(this, moral: 6)}';
          }
          ponerElPrimero(f);
          return 'Llamas tú mismo a la promotora. ${f.name} es el siguiente en la lista.\n${_deja(this, moral: 5, promotora: -3)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.distancia);
          return 'Hay cosas que se hablan pronto o no se hablan.\n${_deja(this, moral: -4, disciplina: 1)}';
        },
      );
    }
    if (currentFighter.rank == 0) return _cerrar(h);
    if (h.datos['d'] != 1) {
      h.datos['d'] = 1;
      if (f.rank != 0 && !disputarElCinturon(f)) return _cerrar(h);
    }
    if (f.rank == 0) {
      return RandomEvent(
        'El cinturón está en la taquilla de al lado',
        '${f.name} ha ganado el cinturón al que renunciaste.\nLo deja encima del banco y dice: «Es medio tuyo».',
        'Pedirle la mitad de verdad',
        'Seguir entrenando juntos',
        (_) {
          if (personalidad(h.quien)[Rasgo.generosidad] >= 50 && _puedesPelear) {
            seVaDelGimnasio(f, 18);
            prometerPelea(f.name);
            acabarHistoria(h, Desenlace.respeto);
            return 'Asiente. «Pero hasta entonces, cada uno en su sitio.» Será vuestra próxima pelea.\n${_deja(this, moral: 3)}';
          }
          calentar(f.name, 20);
          acabarHistoria(h, Desenlace.distancia);
          return 'Se ríe. Luego ve que lo dices en serio, y deja de reírse.\n${_deja(this, moral: -6)}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, 6);
          acabarHistoria(h, Desenlace.amistad);
          return 'Tus tardes son ahora los asaltos de un campeón.\n${_deja(this, moral: 5, ritmo: 13, meses: 12, porque: 'Entrenar cada día con un campeón')}';
        },
      );
    }
    final Fighter? c = _elCampeon();
    return RandomEvent(
      'Volvió sin él',
      '${f.name} ha perdido la pelea por el cinturón. Lleva una semana sin venir.\n«Tú lo habrías hecho mejor», ha dicho alguien. Lo oye todo el vestuario.',
      c == null ? 'Darles la razón' : 'Pedir tu turno',
      'Ir a buscarle a su casa',
      (_) {
        gestoAnte(Mirada.gimnasio, -5);
        acabarHistoria(h, Desenlace.distancia);
        if (c != null && _puedesPelear && !companeros.contains(c.name)) {
          prometerPelea(c.name);
          return 'La promotora no se lo piensa: ${c.name}, por el cinturón.\n${_deja(this, moral: 4)}';
        }
        return 'Nadie te lleva la contraria. Tampoco nadie te mira.\n${_deja(this, moral: -3)}';
      },
      (_) {
        _aprende(f, techo: 0, habilidades: 1);
        _gesto(h, TipoDeHecho.ayuda);
        gestoAnte(Mirada.gimnasio, 7);
        acabarHistoria(h, Desenlace.amistad);
        return 'Abre en pijama. El jueves estáis otra vez en el tatami.\n${_deja(this, moral: 7)}';
      },
    );
  }

  // ── EL CUADERNO ───────────────────────────────────────────────────────────

  static const String _kEnsenarle = 'Enseñarle lo que sabes', _kAOtraHora = 'Entrenar a otra hora';

  _Escena _cuaderno(Historia h, Fighter f) => RandomEvent(
        'El cuaderno de ${f.name}',
        'Se lo ha dejado abierto en el banco. No habla de él: habla de ti.\nA qué hora llegas, qué haces cuando te cansas, con qué mano mientes.',
        'Dejarlo donde estaba',
        'Escribirle lo que le falta',
        (_) {
          _aprende(f, techo: 1, habilidades: 2);
          asi(Rasgo.prudencia, 4);
          _sigue(h, 100, 50, {'fue': 0});
          return 'Al día siguiente llega diez minutos antes que tú.\n${_deja(this, moral: -3, iq: 1)}';
        },
        (_) {
          _aprende(f, techo: 3, habilidades: 3);
          asi(Rasgo.generosidad, 6);
          _gesto(h, TipoDeHecho.ayuda);
          gestoAnte(Mirada.gimnasio, 5);
          _sigue(h, 100, 50, {'fue': 1});
          return 'Lo encuentra con tu letra al lado de la suya. No lo comenta nunca.\n${_deja(this, moral: 4, ritmo: 8, meses: 8, porque: _kEnsenarle)}';
        },
        optionC: 'Empezar a venir a otra hora',
        onOptionC: (_) {
          asi(Rasgo.paciencia, -4);
          _sigue(h, 100, 50, {'fue': 2});
          return 'Entrenas de noche, con la mitad de las luces apagadas.\n${_deja(this, disciplina: 1, ritmo: -7, meses: 6, porque: _kAOtraHora)}';
        },
      );

  _Escena _cuadernoDespues(Historia h, Fighter f, int via) {
    if (!companeros.contains(f.name)) return _cerrar(h);
    final bool teGana = f.mediaGeneral >= currentFighter.mediaGeneral;
    if (via == 1) {
      return RandomEvent(
        'Otro cuaderno',
        '${f.name} te da uno nuevo, con las hojas en blanco menos la primera.\nPone lo que haces mal cuando vas ganando.',
        'Trabajar en eso con él',
        'Darle las gracias y guardarlo',
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'Tenía razón. Duele más que un golpe, y sirve para más.\n${_deja(this, iq: 1, fatiga: 7, ritmo: 12, meses: 8, porque: 'Corregir lo que nadie te decía')}';
        },
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.respeto);
          return 'Lo pones con las medallas.\n${_deja(this, moral: 6)}';
        },
      );
    }
    return RandomEvent(
      teGana ? 'Ya no toma notas' : 'Sigue tomando notas',
      teGana
          ? '${f.name} ha tirado el cuaderno a la papelera. Dice que ya no le hace falta.'
          : '${f.name} va por el segundo cuaderno. En la portada ha puesto tu apellido.',
      'Pedirle cinco asaltos de verdad',
      'Preguntarle qué ha apuntado',
      (_) {
        final bool ganas = _suerte((50 + (currentFighter.mediaGeneral - f.mediaGeneral) * 4).clamp(15, 85));
        asi(Rasgo.competitividad, 5);
        acabarHistoria(h, ganas ? Desenlace.respeto : Desenlace.reavivada);
        return ganas
            ? 'Cinco asaltos. En el último sonríe: eso no lo tenía apuntado.\n${_deja(this, fatiga: 15, moral: 7)}'
            : 'Cinco asaltos. Sabe lo que vas a hacer antes que tú.\n${_deja(this, fatiga: 15, moral: -6, iq: 1)}';
      },
      (_) {
        asi(Rasgo.humildad, 6);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        return 'Os sentáis en el suelo. Hay cosas que ni tú sabías de ti.\n${_deja(this, moral: -2, ritmo: 11, meses: 6, porque: 'Saber en qué fallas')}';
      },
    );
  }

  // ── EL GUION ──────────────────────────────────────────────────────────────

  _Escena _guion(Historia h, Fighter f) {
    if (!_puedesPelear || _ligaDe(f)?.acronym != currentLeague?.acronym) return _cerrar(h);
    final int cobra = _pago(0.35, 1500, 90000);
    return RandomEvent(
      'Semana tres: el empujón',
      'Alguien de la promotora se ha dejado un folio en la impresora. «Semana uno: se cruzan en el hotel. Semana tres: el empujón.»\nLos nombres sois ${f.name} y tú. Ni él lo sabe.',
      'Seguir el guion',
      'Enseñárselo a ${f.name}',
      (_) {
        calentar(f.name, 38);
        if (!rivals.contains(f.name)) rivals.add(f.name);
        firmarPelea(f, avances: 26, por: 1.35);
        gestoAnte(Mirada.comercial, 8);
        gestoAnte(Mirada.historia, -5);
        asi(Rasgo.materialismo, 5);
        _sigueTrasPelear(h, {'fue': 0});
        return 'El empujón sale en todas partes. El de verdad fue el segundo.\nFirmado: ${f.name}.\n${_deja(this, seguidores: _fans(0.12), promotora: 10, moral: -3)}';
      },
      (_) {
        _gesto(h, TipoDeHecho.respeto);
        gestoAnte(Mirada.promotores, -7);
        gestoAnte(Mirada.deportiva, 5);
        asi(Rasgo.responsabilidad, 5);
        _sigue(h, 50, 30, {'fue': 1});
        return 'Lo lee dos veces y se echa a reír. En la semana uno os cruzáis en el hotel, y os dais un abrazo.\n${_deja(this, promotora: -11, moral: 7)}';
      },
      optionC: 'Pedir tu parte por actuar',
      onOptionC: (_) {
        calentar(f.name, 25);
        firmarPelea(f, avances: 26, por: 1.2);
        gestoAnte(Mirada.comercial, 4);
        gestoAnte(Mirada.historia, -8);
        asi(Rasgo.materialismo, 8);
        _sigueTrasPelear(h, {'fue': 2});
        return 'Ni se molestan en negarlo. Lo pagan de la partida de «decorado».\nFirmado: ${f.name}.\n${_deja(this, dinero: cobra, seguidores: _fans(0.06))}';
      },
    );
  }

  _Escena _guionDespues(Historia h, Fighter f, int via) {
    if (via == 1) {
      return RandomEvent(
        'El folio tenía dos caras',
        'La promotora ha empezado otra historia, con otros dos.\n${f.name} te manda una foto del cartel. «Nos hemos librado», pone. Los otros dos cobran el doble.',
        'Contestarle con otra foto',
        'Llamar a la promotora',
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'La tuya es del sofá de tu casa.\n${_deja(this, moral: 6)}';
        },
        (_) {
          gestoAnte(Mirada.promotores, 4);
          acabarHistoria(h, Desenlace.pasado);
          return '«La próxima, contigo», dicen. Suena a guion.\n${_deja(this, promotora: 7, moral: -5)}';
        },
      );
    }
    return _trasPelear(h, (gano, r) => RandomEvent(
          'Se ha filtrado',
          'Alguien ha publicado el folio. Semana uno, semana tres, tu nombre y el de ${f.name}.\nLa gente repasa el vídeo del empujón, fotograma a fotograma.',
          'Decir que era verdad',
          'Decir que no sabías nada',
          (_) {
            gestoAnte(Mirada.historia, 6);
            gestoAnte(Mirada.promotores, -9);
            enfriarRivalidad(f.name);
            asi(Rasgo.responsabilidad, 5);
            acabarHistoria(h, Desenlace.respeto);
            return 'Pierdes a los que creyeron en el empujón. Te quedas con los que creen en ti.\n${_deja(this, seguidores: -_fans(0.06), promotora: -10, moral: 6)}';
          },
          (_) {
            gestoAnte(Mirada.historia, -8);
            asi(Rasgo.responsabilidad, -5);
            acabarHistoria(h, Desenlace.distancia);
            return '${via == 2 ? 'Hay un recibo que dice «decorado». Sale esa misma noche.' : '${f.name} sí lo cuenta todo. Quedas como lo que eres en ese folio: un personaje.'}\n${_deja(this, seguidores: -_fans(0.1), moral: -8)}';
          },
        ));
  }

  // ── SE MARCHA ─────────────────────────────────────────────────────────────

  _Escena _marcha(Historia h, Fighter f) {
    final League? va = dondeLeFicharian(f), hoy = currentLeague;
    final bool aqui = companeros.contains(f.name);
    if (va == null || hoy == null || _ligaDe(f)?.acronym != hoy.acronym || rivalesFirmados.contains(f.name)) return _cerrar(h);
    _esDe(h, va.acronym);
    return RandomEvent(
      'No se lo digas a nadie',
      '${f.name} va a firmar con ${va.name}. En ${hoy.name} no lo saben, y le han puesto en el próximo cartel.\n${aqui ? 'Te lo cuenta mientras se quita las vendas, sin mirarte.' : 'Te lo cuenta en el pasillo de un hotel, mirando la moqueta.'}',
      'Guardarle el secreto',
      'Decirle que lo cuente él',
      (_) {
        asi(Rasgo.lealtad, 6);
        _gesto(h, TipoDeHecho.respeto);
        ficharPorOtraLiga(f, va);
        gestoAnte(Mirada.promotores, -5);
        _sigue(h, 80, 40, {'fue': 0});
        return 'Se entera todo el mundo un martes. A ti te preguntan si lo sabías, y tardas en contestar.\n${f.name} ya es de ${va.name}.\n${_deja(this, promotora: -8, moral: 5)}';
      },
      (_) {
        final bool lo = _suerte(personalidad(h.quien)[Rasgo.responsabilidad] + 5);
        if (!lo) {
          ficharPorOtraLiga(f, va);
          _sigue(h, 80, 40, {'fue': 1, 'v': 0});
          return '«Claro», dice. No lo hace. Se va por la puerta de atrás, y firma con ${va.name}.\n${_deja(this, moral: -3)}';
        }
        gestoAnte(Mirada.gimnasio, 4);
        _sigue(h, 80, 40, {'fue': 1, 'v': 1});
        return 'Lo cuenta él, de pie, en un despacho. Le mejoran lo que tenía y se queda en ${hoy.name}.\n${_deja(this, moral: 5)}';
      },
      optionC: 'Contárselo tú a la promotora',
      onOptionC: (_) {
        _gesto(h, TipoDeHecho.desplante);
        calentar(f.name, 30);
        if (!rivals.contains(f.name)) rivals.add(f.name);
        if (aqui) seVaDelGimnasio(f, 60);
        gestoAnte(Mirada.promotores, 9);
        gestoAnte(Mirada.gimnasio, -14);
        asi(Rasgo.lealtad, -8);
        dejarHuella('echado', h.quien);
        _sigue(h, 80, 40, {'fue': 2});
        return 'Le bloquean el contrato: se queda en ${hoy.name}, contra su voluntad.\n${aqui ? 'Sabe que has sido tú. ${f.name} no vuelve por el gimnasio.' : 'Sabe que has sido tú. No hace falta que te lo diga.'}\n${_deja(this, promotora: 13, moral: -9)}';
      },
    );
  }

  _Escena _marchaDespues(Historia h, Fighter f, int via, bool v) {
    final bool fuera = _ligaDe(f)?.acronym != currentLeague?.acronym;
    if (via == 2) {
      return RandomEvent(
        'Lo que vale un favor',
        'En ${currentLeague?.name ?? 'la promotora'} te llaman «uno de los nuestros».\nEn el gimnasio, cuando entras, alguien baja la música.',
        'Pedir perdón delante de todos',
        'Cobrarte el favor',
        (_) {
          gestoAnte(Mirada.gimnasio, 9);
          asi(Rasgo.humildad, 6);
          enfriarRivalidad(f.name);
          acabarHistoria(h, Desenlace.respeto);
          return 'Nadie contesta. A la salida, alguien te aguanta la puerta.\n${_deja(this, moral: 6)}';
        },
        (_) {
          asi(Rasgo.materialismo, 6);
          acabarHistoria(h, Desenlace.distancia);
          return 'Te lo pagan sin rechistar. Con esa cara con la que se paga a los de fuera.\n${_deja(this, dinero: _pago(0.4, 1000, 80000), moral: -6)}';
        },
      );
    }
    if (!fuera || (via == 1 && v)) {
      return RandomEvent(
        'Se quedó',
        '${f.name} cobra más que tú. Lo dice sin malicia, que es peor.',
        'Pedir lo mismo',
        'Alegrarte por él',
        (_) {
          final bool dan = _suerte(45);
          if (dan) currentContractPurse = (currentContractPurse * 1.12 / 50).round() * 50;
          acabarHistoria(h, Desenlace.pasado);
          return dan
              ? 'Te suben la bolsa un doce por ciento. «Y que no se entere nadie más.»\n${_deja(this, moral: 6)}'
              : '«Lo suyo era distinto», dicen. No explican en qué.\n${_deja(this, moral: -6, promotora: -4)}';
        },
        (_) {
          asi(Rasgo.generosidad, 4);
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.amistad);
          return 'Paga él la cena. Y pide lo caro.\n${_deja(this, moral: 5)}';
        },
      );
    }
    final League? l = _ligaDe(f);
    return RandomEvent(
      'Desde el otro lado',
      '${f.name} te escribe desde ${l?.name ?? 'fuera'}. «Pagan a tiempo. El hotel tiene bañera.»\nDice que ha hablado de ti a quien manda allí.',
      'Preguntarle más',
      'Decirle que estás bien donde estás',
      (_) {
        final bool cabe = _puedesFirmar && l != null && (rachaParaVolver[l.acronym] ?? 0) == 0;
        if (cabe) currentLeagueOffer = LeagueOffer(l, 4, redondearDinero(max<int>(l.basePurse, currentContractPurse)));
        acabarHistoria(h, Desenlace.amistad);
        return cabe
            ? 'A los dos días tienes un contrato de ${l.name} en la mesa.\n${_deja(this, moral: 4)}'
            : 'Le das largas: con lo que tienes firmado, hoy no puedes ni leerlo.\n${_deja(this, moral: -2)}';
      },
      (_) {
        asi(Rasgo.lealtad, 4);
        gestoAnte(Mirada.promotores, 4);
        acabarHistoria(h, Desenlace.respeto);
        return 'Te manda una foto de la bañera.\n${_deja(this, moral: 3, promotora: 4)}';
      },
    );
  }
}
