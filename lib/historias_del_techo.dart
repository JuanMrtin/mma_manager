// Decisiones que mueven hasta dónde llegas. Ninguna es la buena: lo que sube tu
// techo se paga hoy en otra cosa, y lo cómodo te frena sin avisar. El cambio de
// techo llega meses después, cuando ya se ha visto a qué dedicaste el tiempo.
// Siguen las reglas de lib/historias_del_oficio.dart: lo que dice la frase pasa
// y cada una sale una vez por carrera. (test/historias_del_techo_test.dart)
part of 'historias_escenas.dart';

const String _kGuardiaNueva = 'La guardia nueva';
const String _kPuliendo = 'Puliendo lo de siempre';
const String _kElHombro = 'El hombro que cruje';
const String _kTeGana = 'El que te gana cada día';
const String _kLaGira = 'La gira de exhibiciones';
const String _kLasHoras = 'Las horas que nadie ve';
const String _kParar = 'El cuerpo pide parar';
const String _kFisio = 'El fisio del hombro';
const String _kElAnalista = 'El analista de vídeo';

extension EscenasDelTecho on Manager {
  // ── A quién le puede pasar ────────────────────────────────────────────────

  (Fighter?, int, Hecho?)? _candidatoDelTecho(TipoDeHistoria t) {
    final Random r = azarDeHistorias;
    final f = currentFighter;
    final int peleas = f.wins + f.losses;
    final l = [
      for (final x in equipo)
        if (!identical(x, f) && x.name != f.name && x.name != scheduledFight?.opponent.name && historias.puedeEmpezar(idDe(x), _mesDeHoy, tipo: t)) x,
    ];
    if (l.isEmpty) return null;
    final bool sinPelea = scheduledFight == null;
    final bool encaja = switch (t) {
      TipoDeHistoria.desaprender => peleas >= 3 && f.age <= 29 && sinPelea,
      TipoDeHistoria.elHombro => peleas >= 6 && f.age >= 26 && sinPelea,
      TipoDeHistoria.elQueTeZurra => peleas >= 2 && f.age <= 32,
      TipoDeHistoria.laGira => f.socialMediaFollowers >= 5000 && sinPelea,
      TipoDeHistoria.lasHoras => money >= 8000 && peleas >= 3,
      TipoDeHistoria.pideParar => fatigue >= 50 && (sinPelea || weeksUntilFight() > 14),
      _ => false,
    };
    if (!encaja) return null;
    final Fighter x = l[r.nextInt(l.length)];
    return (x, idDe(x), null);
  }

  _Escena _escenaDelTecho(Historia h, String el) {
    final bool ya = h.etapa != Etapa.encuentro;
    final int via = h.datos['fue'] ?? 0;
    return switch (h.tipo) {
      TipoDeHistoria.desaprender => ya ? _guardiaDespues(h, via) : _guardia(h),
      TipoDeHistoria.elHombro => ya ? _hombroDespues(h, via) : _hombro(h),
      TipoDeHistoria.elQueTeZurra => ya ? _zurraDespues(h, el, via) : _zurra(h, el),
      TipoDeHistoria.laGira => ya ? _giraDespues(h, via) : _gira(h),
      TipoDeHistoria.lasHoras => ya ? _horasDespues(h, via) : _horas(h),
      TipoDeHistoria.pideParar => ya ? _pararDespues(h, via) : _pararOSeguir(h),
      _ => _cerrar(h),
    };
  }

  // ── EMPEZAR DE CERO ───────────────────────────────────────────────────────

  _Escena _guardia(Historia h) => _elige(
        'Así no llegas',
        'Tu entrenador de golpeo te para a media sesión.\n«Con esa guardia ganas aquí. Arriba no. Hay que rehacerla entera, y vas a estar meses peor.»',
        ('Rehacerla entera', () {
          _sigue(h, 90, 40, {'fue': 0});
          return _y(['Vuelves a golpear el saco como el primer día.', pelearPeor(3, 6, _kGuardiaNueva), _deja(this, moral: -4)]);
        }),
        ('Pulir la que tienes', () {
          _sigue(h, 90, 40, {'fue': 1});
          return _y(['«Tú mandas», dice. No vuelve a sacar el tema.', _deja(this, moral: 3, ritmo: 10, meses: 8, porque: _kPuliendo)]);
        }),
      );

  _Escena _guardiaDespues(Historia h, int via) {
    if (via == 0) {
      return _elige(
        'La guardia sale sola',
        'Hace meses que no piensas en los pies. Ayer paraste una mano que antes no veías venir.',
        ('Enseñársela al mundo', () {
          dejarDePelearPeor(_kGuardiaNueva);
          acabarHistoria(h, Desenlace.respeto);
          gestoAnte(Mirada.aficion, 3);
          return _y(['Cuelgas el vídeo del antes y el después.', _deja(this, techo: 3, porque: _kGuardiaNueva, seguidores: _fans(0.02))]);
        }),
        ('Guardártela para la pelea', () {
          dejarDePelearPeor(_kGuardiaNueva);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Nadie fuera del gimnasio sabe que ahora eres otro.', _deja(this, techo: 3, porque: _kGuardiaNueva, moral: 6)]);
        }),
      );
    }
    return _elige(
      'Te han cogido la medida',
      'En el vídeo de tu último sparring se ve claro: quien te conoce ya sabe por dónde entrarte.',
      ('Aceptar que es tarde', () {
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Seguirás ganando a muchos. A unos pocos, ya no.', _deja(this, techo: -2, porque: _kPuliendo, moral: -5)]);
      }),
      ('Parchearlo a deshora', () {
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Entrenas de noche lo que no quisiste cambiar de día.', _deja(this, techo: -1, porque: _kPuliendo, fatiga: 25)]);
      }),
    );
  }

  // ── EL HOMBRO ─────────────────────────────────────────────────────────────

  _Escena _hombro(Historia h) => _elige(
        'El hombro cruje',
        'El médico mira la resonancia sin prisa.\n«Aguanta. No sé cuánto. Si lo opero ahora, son tres meses parado y sales mejor que entraste.»',
        ('Operarte ya', () {
          _sigue(h, 70, 30, {'fue': 0});
          return _y(['Te despiertas con el brazo en cabestrillo.', parar(45, _kElHombro), _deja(this, dinero: -min(money, 3000), moral: -5)]);
        }),
        ('Fisio y paciencia', () {
          pagarCadaMes(_kFisio, 300, 8);
          _sigue(h, 70, 30, {'fue': 1});
          return _y(['Gomas, hielo y ${enDolares(300)} al mes durante ocho meses.', _deja(this, ritmo: -8, meses: 6, porque: _kElHombro)]);
        }),
        ('Tirar con él', () {
          _sigue(h, 70, 30, {'fue': 2, 'mal': azarDeHistorias.nextBool() ? 1 : 0});
          return _y(['No le cuentas a nadie lo que ha dicho.', _deja(this, moral: 4)]);
        }),
      );

  _Escena _hombroDespues(Historia h, int via) {
    if (via == 0) {
      return _elige(
        'El hombro nuevo',
        'Tres meses de goma y uno de rabia. Hoy has levantado más que antes de operarte.',
        ('Volver poco a poco', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['El médico te enseña las dos resonancias juntas.', _deja(this, techo: 2, porque: _kElHombro, moral: 4)]);
        }),
        ('Volver a por todo', () {
          acabarHistoria(h, Desenlace.amistad);
          return _y(['En la primera semana ya estás haciendo sparring.', _deja(this, techo: 1, porque: _kElHombro, fatiga: 20, ritmo: 8, meses: 4)]);
        }),
      );
    }
    if (via == 1) {
      return _elige(
        'Ya casi no suena',
        'El fisio aprieta donde dolía y esperas el latigazo. No llega.',
        ('Seguir con las gomas', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['No ganas nada que se vea. No pierdes nada.', _deja(this, moral: 4)]);
        }),
        ('Dejarlo ya', () {
          dejarDePagar(_kFisio);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Te ahorras la cuota. El hombro toma nota.', _deja(this, techo: -1, porque: _kElHombro, moral: 2)]);
        }),
      );
    }
    final bool mal = h.datos['mal'] == 1;
    return _elige(
      mal ? 'Se ha roto' : 'Ha aguantado',
      mal ? 'Fue un jab en un sparring cualquiera. Oíste el ruido antes que el dolor.' : 'Meses dándole y no ha vuelto a sonar. Unas veces sale bien.',
      (mal ? 'Operarte ahora' : 'No tentar más la suerte', () {
        acabarHistoria(h, Desenlace.respeto);
        return mal
            ? _y(['Lo que era una limpieza es una reconstrucción.', parar(60, _kElHombro), _deja(this, techo: -3, porque: _kElHombro, moral: -8)])
            : _y(['Cambias dos ejercicios y sigues.', _deja(this, moral: 3, ritmo: 6, meses: 4, porque: _kElHombro)]);
      }),
      (mal ? 'Aprender a pelear con uno' : 'Seguir igual', () {
        acabarHistoria(h, Desenlace.distancia);
        return mal
            ? _y(['Te haces experto en esconderlo.', _deja(this, techo: -4, porque: _kElHombro, iq: 1)])
            : _y(['El médico ya no te pregunta.', _deja(this, moral: 5, fatiga: 10)]);
      }),
    );
  }

  // ── EL QUE TE GANA ────────────────────────────────────────────────────────

  _Escena _zurra(Historia h, String el) => _elige(
        'Te gana cada día',
        '$el te pasa por encima en cada sesión. Vuelves a casa sin ganas de cenar.\nPodrías pedir otros compañeros.',
        ('Seguir con $el', () {
          pesarCadaMes(-1, 6, _kTeGana);
          _sigue(h, 80, 30, {'fue': 0});
          return _y(['Mañana a la misma hora.', _deja(this, moral: -5, ritmo: 10, meses: 6, porque: _kTeGana)]);
        }),
        ('Buscar a tu medida', () {
          _sigue(h, 80, 30, {'fue': 1});
          return _y(['Vuelves a ganar asaltos y a dormir bien.', _deja(this, moral: 6)]);
        }),
      );

  _Escena _zurraDespues(Historia h, String el, int via) {
    if (via == 0) {
      return _elige(
        'Hoy le has ganado el asalto',
        '$el escupe el protector y se te queda mirando.\n«¿Desde cuándo haces eso?»',
        ('Contarle cómo', () {
          dejarDePesar(_kTeGana);
          final Fighter? f = persona(h.quien);
          if (f != null) estadoEnElGimnasio(f.name).animo = (estadoEnElGimnasio(f.name).animo + 12).clamp(0, 100);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Os quedáis media hora repitiendo la entrada.', _deja(this, techo: 2, porque: _kTeGana, moral: 6)]);
        }),
        ('Callarte y repetirlo', () {
          dejarDePesar(_kTeGana);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Mañana vuelve a intentar pasarte por encima. No puede.', _deja(this, techo: 2, porque: _kTeGana, iq: 1, moral: 3)]);
        }),
      );
    }
    return _elige(
      'Aquí ya nadie te aprieta',
      'Llevas meses ganando en el gimnasio. Tu entrenador dice que se nota, y no lo dice contento.',
      ('Volver con $el', () {
        acabarHistoria(h, Desenlace.reavivada);
        return _y(['$el no hace preguntas. Te tira a los dos minutos.', _deja(this, moral: -6, ritmo: 8, meses: 6, porque: _kTeGana)]);
      }),
      ('Quedarte como estás', () {
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Ganar cada tarde también se entrena. Otra cosa, no.', _deja(this, techo: -2, porque: _kTeGana, moral: 4)]);
      }),
    );
  }

  // ── LA GIRA ───────────────────────────────────────────────────────────────

  _Escena _gira(Historia h) {
    final int bolsa = max(4000, min(120000, currentFighter.socialMediaFollowers ~/ 8));
    return _elige(
      'Seis meses de gira',
      'Un organizador pone ${enDolares(bolsa)} sobre la mesa: exhibiciones, fotos y cenas, un fin de semana tras otro.\nEntrenar, lo que se pueda.',
      ('Firmar la gira', () {
        _sigue(h, 80, 30, {'fue': 0});
        return _y(['La primera noche te pagan antes de ponerte los guantes.', _deja(this, dinero: bolsa, seguidores: _fans(0.04), ritmo: -20, meses: 6, porque: _kLaGira)]);
      }),
      ('Quedarte en el gimnasio', () {
        _sigue(h, 80, 30, {'fue': 1});
        return _y(['Ves las fotos de quien sí fue.', _deja(this, moral: -4, ritmo: 6, meses: 6, porque: _kLaGira)]);
      }),
    );
  }

  _Escena _giraDespues(Historia h, int via) {
    if (via == 0) {
      return _elige(
        'La maleta sin deshacer',
        'Vuelves con dinero y con la sensación de que tus compañeros van ahora un paso por delante.',
        ('Encerrarte a recuperar', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Se recupera casi todo. Casi.', _deja(this, techo: -1, porque: _kLaGira, fatiga: 25, ritmo: 10, meses: 4)]);
        }),
        ('Disfrutar lo ganado', () {
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Un mes de sofá y restaurantes.', _deja(this, techo: -2, porque: _kLaGira, moral: 8)]);
        }),
      );
    }
    return _elige(
      'Lo que no se vio',
      'Fueron meses sin una foto que enseñar. Hoy tu entrenador ha grabado el entreno para enseñárselo a los nuevos.',
      ('Seguir sin ruido', () {
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Nadie te ha visto crecer.', _deja(this, techo: 1, porque: _kLaGira, moral: 4)]);
      }),
      ('Publicar el vídeo', () {
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Se comparte más que cualquier gira.', _deja(this, techo: 1, porque: _kLaGira, seguidores: _fans(0.03))]);
      }),
    );
  }

  // ── LAS HORAS ─────────────────────────────────────────────────────────────

  _Escena _horas(Historia h) => _elige(
        'Dos horas cada noche',
        'Un analista te ofrece estudiar contigo: ${enDolares(500)} al mes durante un año y dos horas de vídeo cada noche.',
        ('Contratarle', () {
          pagarCadaMes(_kElAnalista, 500, 12);
          _sigue(h, 110, 40, {'fue': 0});
          return _y(['La primera noche te enseña tres cosas que haces sin saberlo.', _deja(this, fatiga: 8, iq: 1)]);
        }),
        ('Prefieres sudar', () {
          _sigue(h, 110, 40, {'fue': 1});
          return _y(['«El vídeo no pega», le dices.', _deja(this, moral: 3, cardio: 1)]);
        }),
      );

  _Escena _horasDespues(Historia h, int via) {
    if (via == 0) {
      return _elige(
        'Lo ves antes de que pase',
        'En el sparring supiste lo que venía medio segundo antes. El analista dice que eso ya es tuyo.',
        ('Renovar otro año', () {
          dejarDePagar(_kElAnalista);
          pagarCadaMes(_kElAnalista, 500, 12);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Firmáis en una servilleta.', _deja(this, techo: 2, porque: _kLasHoras, iq: 1, fatiga: 8)]);
        }),
        ('Seguir por tu cuenta', () {
          dejarDePagar(_kElAnalista);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Te deja sus apuntes.', _deja(this, techo: 2, porque: _kLasHoras, moral: 3)]);
        }),
      );
    }
    return _elige(
      'La misma trampa dos veces',
      'Te han hecho dos veces en un mes lo mismo. En el vídeo se veía venir desde lejos.',
      ('Sentarte a mirar', () {
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Tarde, pero aprendes a mirarte.', _deja(this, iq: 1, fatiga: 10, moral: -3)]);
      }),
      ('Arreglarlo sudando', () {
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Hay cosas que no se arreglan con más rondas.', _deja(this, techo: -1, porque: _kLasHoras, cardio: 1, moral: -3)]);
      }),
    );
  }

  // ── PARAR O SEGUIR ────────────────────────────────────────────────────────

  _Escena _pararOSeguir(Historia h) => _elige(
        'El cuerpo pide parar',
        'Te levantas cansado y te acuestas cansado. El preparador lo dice sin rodeos: «Dos meses, o te paras tú o te para él.»',
        ('Parar de verdad', () {
          _sigue(h, 60, 20, {'fue': 0});
          return _y(['La primera semana no sabes qué hacer con las tardes.', parar(30, _kParar), _deja(this, fatiga: -60, moral: -3)]);
        }),
        ('Ni un día', () {
          _sigue(h, 60, 20, {'fue': 1});
          return _y(['Te pones las vendas. Pesan.', _deja(this, fatiga: 10, ritmo: 8, meses: 3, porque: _kParar)]);
        }),
      );

  _Escena _pararDespues(Historia h, int via) {
    if (via == 0) {
      return _elige(
        'Vuelves con hambre',
        'El primer día de vuelta pegas como hace un año. Se te había olvidado cómo era no estar roto.',
        ('Guardar un día libre', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Los domingos, ni el gimnasio en foto.', _deja(this, techo: 2, porque: _kParar, moral: 5)]);
        }),
        ('Recuperar lo perdido', () {
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Dobles sesiones desde el primer lunes.', _deja(this, techo: 1, porque: _kParar, fatiga: 20, ritmo: 10, meses: 4)]);
        }),
      );
    }
    return _elige(
      'El cuerpo cobra',
      'Llevas semanas sin mejorar nada y ayer te quedaste dormido en el coche, en la puerta del gimnasio.',
      ('Parar ahora, tarde', () {
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Lo que no paraste a tiempo cuesta el doble.', parar(30, _kParar), _deja(this, techo: -2, porque: _kParar, fatiga: -50)]);
      }),
      ('Apretar los dientes', () {
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Sigues yendo. Algo se ha quedado por el camino.', _deja(this, techo: -3, porque: _kParar, moral: -5)]);
      }),
    );
  }
}
