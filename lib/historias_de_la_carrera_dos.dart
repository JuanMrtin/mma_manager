// La segunda mitad de las decisiones de carrera: la cabeza, la familia, el
// cuerpo, el dinero y lo que solo pasa una vez. Las reglas, en
// lib/historias_de_la_carrera.dart.
part of 'historias_escenas.dart';

extension EscenasDeLaCarreraDos on Manager {
  _Escena _escenaDelCuerpo(Historia h, String el, Fighter? f, bool ya, int via, bool v) => switch (h.tipo) {
        TipoDeHistoria.justoAntes => ya ? _justoDespues(h, el, via, v) : _justoAntes(h, el),
        TipoDeHistoria.alLimite => ya ? _limiteDespues(h, el, via, v) : _limite(h, el),
        TipoDeHistoria.loCronico => ya ? _cronicoDespues(h, el, via, v) : _cronico(h, el),
        TipoDeHistoria.masMusculo => ya ? _musculoDespues(h, el, via) : _musculo(h, el),
        TipoDeHistoria.elDeLaVelocidad => ya ? _velocidadDespues(h, el, via) : _velocidad(h, el),
        TipoDeHistoria.cambiarDeEstilo => ya ? _estiloDespues(h, el, via, v) : _estilo(h, el),
        TipoDeHistoria.noSubeMas => ya ? _noSubeDespues(h, el, via, v) : _noSube(h, el),
        TipoDeHistoria.demasiadosGolpes => ya ? _golpesDespues(h, el, via, v) : _golpes(h, el),
        TipoDeHistoria.experimento => ya ? _experimentoDespues(h, el, via, v) : _experimento(h, el),
        TipoDeHistoria.marcaConPasado => ya ? _marcaDespues(h, el, via, v) : _marca(h, el),
        TipoDeHistoria.soloUnaMarca => ya ? _soloUnaDespues(h, el, via) : _soloUna(h, el),
        TipoDeHistoria.escandaloDelEntrenador => ya ? _escandaloDespues(h, el, via, v) : _escandalo(h, el),
        TipoDeHistoria.talentoDeOtro => ya ? _talentoDespues(h, f!, via) : _talento(h, f!),
        TipoDeHistoria.lejosDeCasa => ya ? _lejosDeCasaDespues(h, el, via) : _lejosDeCasa(h, f!),
        TipoDeHistoria.antiguoRival => ya ? _antiguoDespues(h, f!, via, v) : _antiguo(h, f!),
        TipoDeHistoria.otraBandera => ya ? _banderaDespues(h, el, via) : _bandera(h, el),
        TipoDeHistoria.laDeTuVida => ya ? _tuDecisionDespues(h, el, via) : _tuDecision(h, el),
        _ => _escenaQueVuelve(h, el, f, ya, via, v),
      };

  // ── TU PRIMER NOCAUT EN CONTRA ────────────────────────────────────────────

  static const String _kObsesion = 'Entrenar para que no vuelva a pasar', _kOtraForma = 'Aprender a pelear de otra manera';

  _Escena _primerKo(Historia h, String el) => RandomEvent(
        'El primer cero',
        'Era tu primera derrota y ni siquiera la recuerdas.\n$el te ha enseñado el vídeo una vez. No quieres verlo dos.',
        'Entrenar el doble',
        'Descansar y volver con calma',
        (_) {
          asi(Rasgo.perseverancia, 5);
          _sigue(h, 50, 20, {'fue': 0});
          return 'Duermes en el gimnasio tres noches por semana.\n${_deja(this, disciplina: 3, fatiga: 20, ritmo: 18, meses: 5, porque: _kObsesion)}';
        },
        (_) {
          parar(22, 'Descansar después del nocaut');
          asi(Rasgo.prudencia, 5);
          _sigue(h, 30, 10, {'fue': 1});
          return 'Mes y medio sin guantes. La primera semana no sabes qué hacer con las manos.\n${_deja(this, moral: 12, fatiga: -20, cardio: -1)}';
        },
        optionC: 'Cambiar tu forma de pelear',
        onOptionC: (_) {
          asi(Rasgo.adaptabilidad, 7);
          _sigue(h, 90, 30, {'fue': 2});
          return _y([
            'Borras la pizarra entera. Desde los pies.',
            cambiarElRitmo(34, 14, _kOtraForma, area: 'defense'),
            cambiarElRitmo(16, 14, _kOtraForma, area: 'grappling'),
            _deja(this, pegada: -2, moral: -3),
          ]);
        },
      );

  _Escena _primerKoDespues(Historia h, String el, int via) => switch (via) {
        0 => RandomEvent(
            'No te acuerdas del martes',
            'Has entrenado cuarenta días seguidos. $el te esconde las llaves del gimnasio.\n«Te van a noquear otra vez. De sueño.»',
            'Pedirle las llaves',
            'Dormir',
            (_) {
              acabarHistoria(h, Desenlace.distancia);
              return _y([
                'Te las da. No vuelve a esconder nada, ni a decir nada.',
                pelearPeor(3, 5, 'No saber parar'),
                _deja(this, fatiga: 25, disciplina: 2, pegada: 1, moral: -6),
              ]);
            },
            (_) {
              dejarDeNotar(_kObsesion);
              acabarHistoria(h, Desenlace.amistad);
              return 'Catorce horas. Al despertar, el vídeo ya no te da miedo.\n${_deja(this, fatiga: -30, moral: 10, iq: 1)}';
            },
          ),
        1 => viveDeOtroDeporte ? _espera(h, 10) : RandomEvent(
            'El primer golpe al volver',
            'Vuelves a subir a la jaula y $el lanza un cruzado flojo.\nCierras los ojos antes de que llegue.',
            'Pedir otro. Y otro',
            'Volver poco a poco',
            (_) {
              asi(Rasgo.autoconfianza, 4);
              acabarHistoria(h, Desenlace.respeto);
              return 'Al vigésimo ya los tienes abiertos.\n${_deja(this, fatiga: 10, moral: 7, disciplina: 1)}';
            },
            (_) {
              acabarHistoria(h, Desenlace.respeto);
              return 'Un mes de asaltos con los ojos medio abiertos.\n${_deja(this, moral: 3, ritmo: -8, meses: 3, porque: 'Volver después del nocaut')}';
            },
          ),
        _ => RandomEvent(
            'Nadie reconoce al del vídeo',
            'Ya no cambias golpes: los haces fallar.\n$el dice que ganas más y que gustas menos.',
            'Seguir por aquí',
            'Recuperar algo del de antes',
            (_) {
              gestoAnte(Mirada.aficion, -4);
              acabarHistoria(h, Desenlace.respeto);
              return 'Cuesta mucho pegarte. También cuesta aplaudirte.\n${_deja(this, iq: 1, seguidores: -_fans(0.05), techo: 1, porque: 'Reinventarte después de caer')}';
            },
            (_) {
              dejarDeNotar(_kOtraForma);
              gestoAnte(Mirada.aficion, 4);
              acabarHistoria(h, Desenlace.respeto);
              return 'Vuelve la izquierda. Esta vez, con la derecha bien alta.\n${_deja(this, pegada: 2, moral: 6)}';
            },
          ),
      };

  // ── SE METE CON TU FAMILIA ────────────────────────────────────────────────

  static const String _kRabia = 'Pelear con rabia';

  _Escena _familia(Historia h, String el) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.opponent.name != el) return _cerrar(h);
    return RandomEvent(
      'Con los tuyos, no',
      '$el ha hablado de tu familia delante de treinta cámaras.\nSe ha reído solo. Ahora te miran todos a ti.',
      'Entrar en su juego',
      'No darle ni una palabra',
      (_) {
        sf.basePurse = redondearDinero((sf.basePurse * 1.25).round());
        calentar(el, 40);
        asi(Rasgo.impulsividad, 7);
        gestoAnte(Mirada.medios, 6);
        _sigueTrasPelear(h, {'fue': 0});
        return _y([
          'Vuelan dos sillas. Mañana no se hablará de otra cosa y la bolsa sube un 25 %.',
          pelearPeor(3, 4, _kRabia),
          _deja(this, seguidores: _fans(0.15), moral: 4),
        ]);
      },
      (_) {
        asi(Rasgo.paciencia, 7);
        _sigueTrasPelear(h, {'fue': 1});
        return 'Te levantas y te vas. En casa han visto el vídeo. Nadie saca el tema.\n${_deja(this, moral: -6, disciplina: 2)}';
      },
      optionC: 'Retarle a repetirlo en la jaula',
      onOptionC: (_) {
        calentar(el, 12);
        gestoAnte(Mirada.aficion, 7);
        gestoAnte(Mirada.promotores, 4);
        asi(Rasgo.profesionalidad, 6);
        _sigueTrasPelear(h, {'fue': 2});
        return '«Dímelo cuando cierren la puerta.» No gritas. Se oye en toda la sala.\n${_deja(this, seguidores: _fans(0.06), moral: 5)}';
      },
    );
  }

  _Escena _familiaDespues(Historia h, String el, int via) => _trasPelear(h, (gano, r) {
        dejarDePelearPeor(_kRabia);
        final bool fueEl = r.opponentName == el;
        return RandomEvent(
          gano && fueEl ? '$el pide hablar contigo' : 'Lo que dijo sigue ahí',
          gano && fueEl
              ? 'Tiene un ojo cerrado y ya no hay cámaras.\n«Lo de tu familia no iba en serio. Me lo pidieron.»'
              : 'La pelea ya ha pasado, pero en casa todavía bajan la voz cuando sale $el en la tele.',
          gano && fueEl ? 'Darle la mano' : 'Sentarte a hablarlo en casa',
          gano && fueEl ? 'Dejarle con la mano en el aire' : 'Esperar a que se les pase',
          (_) {
            if (gano && fueEl) {
              calentar(el, -40);
              _gesto(h, TipoDeHecho.respeto);
              gestoAnte(Mirada.aficion, 5);
            } else {
              for (final c in casa.estan.take(2)) {
                c.acercar(10);
              }
            }
            acabarHistoria(h, Desenlace.respeto);
            return gano && fueEl
                ? 'Alguien hace una foto de lejos. Es la que se recordará.\n${_deja(this, moral: 6)}'
                : 'Se ríen imitándole. Ya no da miedo.\n${_deja(this, moral: 8)}';
          },
          (_) {
            if (gano && fueEl) {
              calentar(el, 20);
            } else {
              for (final c in casa.estan.take(2)) {
                c.acercar(-6);
              }
            }
            acabarHistoria(h, gano && fueEl ? Desenlace.reavivada : Desenlace.distancia);
            return gano && fueEl
                ? 'Se la guarda en el bolsillo. Volveréis a veros.\n${_deja(this, seguidores: 4000, promotora: 4)}'
                : 'Se les pasa. O dejan de contártelo.\n${_deja(this, moral: -4)}';
          },
        );
      });

  // ── YA NO TIENES GANAS ────────────────────────────────────────────────────

  static const String _kSinGanas = 'Entrenar sin ganas';

  _Escena _sinGanas(Historia h, String el) => RandomEvent(
        'Cinco minutos en el coche',
        'Has aparcado delante del gimnasio y no te bajas.\nHace meses que no te apetece. $el da un golpecito en el cristal.',
        'Bajarte y entrenar',
        'Parar medio año',
        (_) {
          asi(Rasgo.disciplina, 5);
          _sigue(h, 60, 25, {'fue': 0, 'v': _suerte(50) ? 1 : 0});
          return 'Entrenas. Bien, incluso. Eso es lo peor.\n${_deja(this, disciplina: 2, moral: -5, ritmo: -12, meses: 5, porque: _kSinGanas)}';
        },
        (_) {
          parar(90, 'Medio año sin pelear');
          final int? puesto = bajarPuestos(3);
          asi(Rasgo.prudencia, 5);
          _sigue(h, 92, 6, {'fue': 1});
          return _y([
            'Cuelgas las guantillas en el retrovisor y arrancas.',
            'Medio año sin entrenar ni pelear.',
            if (puesto != null) 'Bajas al puesto $puesto.',
            _deja(this, moral: 25, fatiga: -40, cardio: -3, promotora: -8),
          ]);
        },
        optionC: 'Dejarlo para siempre',
        onOptionC: (_) {
          acabarHistoria(h, Desenlace.pasado);
          retire('Un día se quedó en el coche y entendió que ya estaba.', voluntaria: true);
          return 'Pones el intermitente y sales despacio. $el se queda en la acera, con la mano levantada.';
        },
      );

  _Escena _sinGanasDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      return RandomEvent(
        'Huele a linimento',
        'Medio año después empujas la puerta. Nadie dice nada.\n$el te lanza unas vendas sin mirarte.',
        'Ponértelas',
        'Quedarte solo a mirar',
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'Te falta el aire a los dos minutos y te ríes solo.\n${_deja(this, moral: 14, fatiga: 8, ritmo: 16, meses: 6, porque: 'Volver con ganas')}';
        },
        (_) {
          parar(15, 'Un mes más mirando');
          acabarHistoria(h, Desenlace.pasado);
          return 'Miras un mes entero. Un día te descubres moviendo los pies.\n${_deja(this, moral: 10, iq: 2, cardio: -1)}';
        },
      );
    }
    dejarDeNotar(_kSinGanas);
    return v
        ? RandomEvent(
            'Un martes cualquiera',
            'Nadie sabe por qué, pero hoy te has quedado una hora más.\n$el apaga las luces y tú sigues dándole al saco a oscuras.',
            'Quedarte otra hora',
            'Irte con ganas de más',
            (_) {
              acabarHistoria(h, Desenlace.respeto);
              return 'Vuelve. No sabes de dónde, pero vuelve.\n${_deja(this, moral: 14, fatiga: 8, ritmo: 14, meses: 6, porque: 'Volver a querer estar aquí')}';
            },
            (_) {
              acabarHistoria(h, Desenlace.respeto);
              return 'Mañana no te quedarás en el coche.\n${_deja(this, moral: 18, disciplina: 1)}';
            },
          )
        : RandomEvent(
            'El cuerpo va solo',
            'Entrenas, comes, duermes. $el te ha preguntado algo dos veces y no le has oído.\nEl médico lo llama agotamiento.',
            'Hacerle caso y parar',
            'Decir que se te pasará',
            (_) {
              parar(45, 'Tres meses parado por agotamiento');
              acabarHistoria(h, Desenlace.amistad);
              return _y(['Tres meses. Deberían haber sido antes.', _deja(this, moral: 22, fatiga: -40, cardio: -2)]);
            },
            (_) {
              acabarHistoria(h, Desenlace.distancia);
              return _y(['No se te pasa. Aprendes a que no se note.', pelearPeor(3, 8, 'Pelear sin ganas'), _deja(this, moral: -10, disciplina: 1, techo: -1, porque: 'Seguir cuando no podías más')]);
            },
          );
  }

  // ── EL VÍDEO QUE HA VISTO TODO EL MUNDO ───────────────────────────────────

  static const String _kPlato = 'Vivir de plató en plató';

  _Escena _viral(Historia h, String el) {
    final int alMes = _pago(0.12, 600, 60000);
    return RandomEvent(
      'Veinte millones de veces',
      'Tu nocaut está en todos los teléfonos. Hay una canción con tu nombre.\n'
          'Te ofrecen medio año de platós: ${enDolares(alMes)} al mes.\n$el pregunta si mañana vienes a entrenar.',
      'Aprovechar el momento',
      'Apagar el teléfono y entrenar',
      (_) {
        pagarCadaMes('Los platós', alMes, 6);
        gestoAnte(Mirada.comercial, 8);
        gestoAnte(Mirada.deportiva, -5);
        _sigue(h, 88, 12, {'fue': 0});
        return 'Maquillaje, focos y las mismas tres preguntas.\n${_deja(this, seguidores: _fans(0.5), fatiga: 12, moral: 8, ritmo: -20, meses: 6, porque: _kPlato)}';
      },
      (_) {
        gestoAnte(Mirada.deportiva, 8);
        gestoAnte(Mirada.comercial, -6);
        asi(Rasgo.humildad, 5);
        _sigue(h, 60, 20, {'fue': 1});
        return 'La canción dura tres semanas. Tú, no.\n${_deja(this, seguidores: _fans(0.08), disciplina: 2, ritmo: 13, meses: 5, porque: 'Desaparecer y entrenar')}';
      },
    );
  }

  _Escena _viralDespues(Historia h, String el, int via) {
    if (via == 1) {
      return RandomEvent(
        'Ya nadie se acuerda',
        'Un chico te para por la calle y te pregunta si eres quien canta la canción.\nEl nocaut más visto del mes ya es de otro.',
        'Reírte y seguir andando',
        'Pensar que lo dejaste escapar',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Le firmas el brazo igual. $el lo cuenta en el gimnasio durante semanas.\n${_deja(this, moral: 7)}';
        },
        (_) {
          asi(Rasgo.materialismo, 5);
          acabarHistoria(h, Desenlace.pasado);
          return 'La próxima vez dirás que sí. Si hay próxima vez.\n${_deja(this, moral: -5, pegada: 1)}';
        },
      );
    }
    return RandomEvent(
      'Ya solo te llaman para bailar',
      'El presentador se equivoca con tu récord y el público no lo nota.\nEn el gimnasio, $el te ha sacado el aire en un minuto.',
      'Dejar la tele del todo',
      'Firmar otro medio año',
      (_) {
        dejarDePagar('Los platós');
        dejarDeNotar(_kPlato);
        gestoAnte(Mirada.deportiva, 5);
        acabarHistoria(h, Desenlace.respeto);
        return 'Te desmaquillas en el coche.\n${_deja(this, disciplina: 1, fatiga: 8, seguidores: -_fans(0.06), moral: 3)}';
      },
      (_) {
        pagarCadaMes('Los platós', _pago(0.15, 800, 80000), 6);
        gestoAnte(Mirada.deportiva, -7);
        acabarHistoria(h, Desenlace.pasado);
        return 'Aprendes a bailar.\n${_deja(this, seguidores: _fans(0.2), ritmo: -22, meses: 6, techo: -1, porque: 'Vivir de la fama y no del gimnasio')}';
      },
    );
  }

  // ── TU AMIGO QUIERE SER COMO TÚ ───────────────────────────────────────────

  _Escena _amigo(Historia h, Cercano c) {
    final int cuota = max(120, _pago(0.01, 100, 600));
    return RandomEvent(
      '${c.nombre} quiere pelear',
      '${c.nombre} ha dejado el trabajo. Quiere ser profesional y que hables por él.\nEntrena con el alma. Con lo demás, no llega.',
      'Recomendarle a tu promotora',
      'Decirle la verdad',
      (_) {
        c.acercar(14);
        gestoAnte(Mirada.promotores, -5);
        asi(Rasgo.lealtad, 5);
        _sigue(h, 70, 30, {'fue': 0, 'v': _suerte(22) ? 1 : 0});
        return 'Llamas. «Porque lo pides tú», dicen, y lo apuntan.\n${_deja(this, promotora: -6, moral: 5)}';
      },
      (_) {
        c.acercar(-20);
        asi(Rasgo.responsabilidad, 5);
        _sigue(h, 110, 50, {'fue': 1, 'v': _suerte(55) ? 1 : 0});
        return '«No te va a llegar.» Asiente muchas veces. Luego deja de asentir.\n${_deja(this, moral: -8)}';
      },
      optionC: 'Pagarle otro gimnasio: ${enDolares(cuota)} al mes',
      onOptionC: (_) {
        c.acercar(6);
        pagarCadaMes('El gimnasio de ${c.nombre}', -cuota, 12);
        _sigue(h, 110, 50, {'fue': 2, 'v': _suerte(40) ? 1 : 0});
        return 'Allí nadie sabe que es tu amigo. Los dos lo preferís así.\n${_deja(this, moral: 3)}';
      },
    );
  }

  _Escena _amigoDespues(Historia h, Cercano c, int via, bool v) {
    final String n = c.nombre;
    if (via == 1) {
      return v
          ? RandomEvent(
              'Una furgoneta con su nombre',
              '$n ha montado un taller y ya tiene a dos empleados.\nAparca delante del gimnasio y toca el claxon.',
              'Salir a verla',
              'Encargarle tu coche',
              (_) {
                _bien(h, c, 25);
                return '«Tenías razón. Tardé un año en perdonártelo.»\n${_deja(this, moral: 12)}';
              },
              (_) {
                _bien(h, c, 18);
                return 'Te cobra lo justo y te regala el lavado.\n${_deja(this, dinero: -400, moral: 8)}';
              },
            )
          : RandomEvent(
              'Peleó sin decírtelo',
              '$n peleó el sábado en un polideportivo. Lo pararon en el primer asalto.\nTe enteras por un vídeo.',
              'Ir a su casa',
              'Esperar a que llame',
              (_) {
                _bien(h, c, 20);
                return 'Abre con un ojo cerrado. «Tres minutos. Fueron los mejores.»\n${_deja(this, moral: 6, fatiga: 3)}';
              },
              (_) {
                _mal(h, c, 15);
                return 'No llama.\n${_deja(this, moral: -8)}';
              },
            );
    }
    if (v) {
      return RandomEvent(
        'Pues ha ganado',
        '$n ha ganado su primera pelea. Fea, larga y suya.\nHa dicho tu nombre por el micrófono. Tres veces.',
        'Ayudarle con la segunda',
        'Decirle que lo deje aquí',
        (_) {
          _bien(h, c, 18);
          return 'Le sujetas el saco los domingos.\n${_deja(this, moral: 9, iq: 1, ritmo: -5, meses: 4, porque: 'Entrenar a tu amigo los domingos')}';
        },
        (_) {
          _mal(h, c, 10, Desenlace.respeto);
          return 'Se queda con el uno y el cero. Te mira raro, pero se queda.\n${_deja(this, moral: 2)}';
        },
      );
    }
    dejarDePagar('El gimnasio de $n');
    c.salud = (c.salud - 12).clamp(5, 100);
    final int medico = _pago(0.08, 800, 12000);
    return RandomEvent(
      'Se lo llevaron en camilla',
      '$n cayó en el primer asalto y tardó en despertar.\n${via == 0 ? 'La promotora te ha llamado a ti, no a él.' : 'Su madre te ha llamado a ti.'}',
      'Pagar el hospital y quedarte',
      'Decirle que ya se lo avisaste',
      (_) {
        if (via == 0) gestoAnte(Mirada.promotores, -5);
        asi(Rasgo.generosidad, 5);
        _bien(h, c, 16);
        return 'Dos noches en una silla. No vuelve a pelear.\n${_deja(this, dinero: -medico, moral: -4, fatiga: 8, promotora: via == 0 ? -6 : 0)}';
      },
      (_) {
        if (via == 0) gestoAnte(Mirada.promotores, -5);
        _mal(h, c, 40);
        return 'No era verdad: le dijiste que sí.\n${_deja(this, moral: -12, promotora: via == 0 ? -6 : 0)}';
      },
    );
  }

  // ── LE TOCA A TU PAREJA ───────────────────────────────────────────────────

  static const String _kSuTurno = 'Entrenar cuando la casa te deja', _kAyuda = 'Ayuda en casa';

  _Escena _turno(Historia h, Cercano c) {
    final int ayuda = _pago(0.03, 250, 5000);
    return RandomEvent(
      'Le toca a ${c.nombre}',
      '${c.nombre} lleva años cuadrando su vida con tus peleas.\nHa conseguido la plaza que quería: un año entero, mañana y tarde.\n«Ahora me toca a mí.»',
      'Encargarte tú de la casa',
      'Decirle que ahora no puedes',
      (_) {
        c.acercar(25);
        vida.tension = (vida.tension - 25).clamp(0, 100);
        asi(Rasgo.generosidad, 7);
        _sigue(h, 150, 30, {'fue': 0});
        return 'Entrenas de noche, cuando ya no queda nadie.\n${_deja(this, moral: 6, ritmo: -17, meses: 11, porque: _kSuTurno)}';
      },
      (_) {
        c.acercar(-25);
        vida.tension = (vida.tension + 30).clamp(0, 100);
        asi(Rasgo.ambicion, 7);
        _sigue(h, 60, 30, {'fue': 1});
        return 'Dobla la carta y la guarda en un cajón. No da un portazo.\n${_deja(this, moral: -5, ritmo: 12, meses: 8, porque: 'Poner la carrera por delante')}';
      },
      optionC: 'Pagar a alguien que ayude: ${enDolares(ayuda)} al mes',
      onOptionC: (_) {
        pagarCadaMes(_kAyuda, -ayuda, 12);
        c.acercar(4);
        vida.tension = (vida.tension + 6).clamp(0, 100);
        _sigue(h, 150, 30, {'fue': 2});
        return 'Se arregla. Casi nadie cena con nadie, pero se arregla.\n${_deja(this, moral: -1)}';
      },
    );
  }

  _Escena _turnoDespues(Historia h, Cercano c, int via) {
    if (!vida.conPareja) return _cerrar(h);
    if (via == 0) {
      return RandomEvent(
        'Su nombre en una puerta',
        '${c.nombre} ha terminado el año. Hay una placa con su nombre.\nTe has perdido muchos asaltos. Eso también lo sabe.',
        'Decir que mereció la pena',
        'Pedirle un año para ti',
        (_) {
          _bien(h, c, 18);
          return 'Os hacéis una foto debajo de la placa.\n${_deja(this, moral: 16, disciplina: 1)}';
        },
        (_) {
          dejarDeNotar(_kSuTurno);
          _bien(h, c, 2, Desenlace.respeto);
          return 'Trato hecho. Ya sabe lo que es querer algo así.\n${_deja(this, moral: 6, ritmo: 20, meses: 10, porque: 'Un año entero para ti')}';
        },
      );
    }
    if (via == 2) {
      return RandomEvent(
        'Quien os ayuda sabe más de casa que tú',
        'Sabe dónde están los calcetines, qué se cena y de qué se ríe ${c.nombre}.\nTú has tenido que preguntar.',
        'Volver a cenar en casa',
        'Seguir así, que funciona',
        (_) {
          _bien(h, c, 16);
          return 'La primera noche quemas el arroz.\n${_deja(this, moral: 9, ritmo: -6, meses: 4, porque: 'Volver a cenar en casa')}';
        },
        (_) {
          _mal(h, c, 14);
          return 'Funciona. ${c.nombre} también ha aprendido a no esperarte.\n${_deja(this, moral: -6)}';
        },
      );
    }
    return RandomEvent(
      'La carta del cajón',
      'La plaza se la dieron a otra persona. ${c.nombre} lo ha leído en voz alta, sin tono.\nHace semanas que duerme de espaldas.',
      'Pedir perdón y cambiar',
      'Decir que era vuestro mejor momento',
      (_) {
        dejarDeNotar('Poner la carrera por delante');
        _bien(h, c, 20, Desenlace.respeto);
        return 'No lo arregla. Pero esa noche se da la vuelta.\n${_deja(this, moral: -2, ritmo: -8, meses: 6, porque: 'Estar más en casa')}';
      },
      (_) {
        c.acercar(-30);
        acabarHistoria(h, Desenlace.distancia);
        if (vida.tension >= 55 || _suerte(45)) {
          final String reparto = separarse();
          return '«Era el tuyo.» Se lleva dos maletas y la carta. Lo dejáis.\n${reparto.isEmpty ? '' : '$reparto\n'}${_deja(this, moral: -25)}';
        }
        vida.tension = (vida.tension + 30).clamp(0, 100);
        return '«Era el tuyo.» Cierra la puerta despacio.\n${_deja(this, moral: -12)}';
      },
    );
  }

  // ── NECESITAN QUE GANE EL OTRO ────────────────────────────────────────────

  static const String _kEntregada = 'Pelear sabiendo que no debes ganar';

  _Escena _noGanes(Historia h, String el) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || currentLeague == null || sf.opponent.name != el) return _cerrar(h);
    _esDe(h, currentLeague!.acronym);
    final int sobre = h.datos['c'] ??= redondearDinero(max(5000, sf.basePurse * 2));
    return RandomEvent(
      'Un sobre encima de la mesa',
      'Un directivo cierra la puerta. «$el tiene que ganar. Tú solo tienes que cansarte pronto.»\n'
          'En el sobre hay ${enDolares(sobre)}. Nadie más lo sabe.',
      'Coger el sobre',
      'Dejarlo en la mesa',
      (_) {
        asi(Rasgo.materialismo, 8);
        _sigueTrasPelear(h, {'fue': 0, 'v': _suerte(45) ? 1 : 0});
        return _y([
          'La mitad ahora. La otra mitad, si pierdes. Pesa menos de lo que pensabas.',
          pelearPeor(5, 3, _kEntregada),
          _deja(this, dinero: sobre ~/ 2, moral: -14),
        ]);
      },
      (_) {
        asi(Rasgo.profesionalidad, 8);
        gestoAnte(Mirada.promotores, -6);
        _sigueTrasPelear(h, {'fue': 1});
        return 'Se lo guarda sin prisa. «No hemos hablado.»\n${_deja(this, promotora: -15, moral: 5)}';
      },
      optionC: 'Denunciarlo',
      onOptionC: (_) {
        gestoAnte(Mirada.promotores, -14);
        gestoAnte(Mirada.aficion, 8);
        gestoAnte(Mirada.historia, 6);
        asi(Rasgo.responsabilidad, 9);
        dejarHuella('denuncia');
        _sigueTrasPelear(h, {'fue': 2, 'v': _suerte(55) ? 1 : 0});
        return 'Tres horas declarando. Al salir, tu teléfono tiene diecisiete llamadas del mismo número.\n${_deja(this, promotora: -30, seguidores: _fans(0.08), moral: -4)}';
      },
    );
  }

  _Escena _noGanesDespues(Historia h, String el, int via, bool v) {
    final int sobre = h.datos['c'] ?? 5000;
    final League? l = _laLiga(h);
    // Lo que llega meses después de haber cobrado.
    if (h.datos['fin'] == 1) {
      if (!v) {
        return RandomEvent(
          'Nadie ha preguntado',
          'El directivo se ha jubilado y $el es una estrella.\nTú eres quien sabe por qué.',
          'Devolver el dinero sin decir de quién es',
          'Vivir con ello',
          (_) {
            asi(Rasgo.responsabilidad, 6);
            acabarHistoria(h, Desenlace.pasado);
            return 'Un hospital recibe una donación sin nombre.\n${_deja(this, dinero: -min(money, sobre), moral: 14)}';
          },
          (_) {
            pesarCadaMes(-1, 24, 'Lo que hiciste por un sobre');
            dejarHuella('sobre');
            acabarHistoria(h, Desenlace.pasado);
            return 'Se vive. Despacio y sin ver peleas viejas.\n${_deja(this, moral: -8, techo: -1, porque: 'Saber que te dejaste ganar')}';
          },
        );
      }
      return RandomEvent(
        'Han encontrado el otro sobre',
        'La comisión investiga al directivo. En su libreta está tu nombre, con una cifra al lado.\nTe citan el lunes.',
        'Contarlo todo',
        'Negarlo todo',
        (_) {
          suspensionMedica = 0;
          parar(90, 'Medio año de sanción');
          gestoAnte(Mirada.deportiva, -14);
          gestoAnte(Mirada.historia, -10);
          if (l != null && currentLeague?.acronym == l.acronym) teRompenElContrato('${l.name} rompe el contrato con ${currentFighter.name}.');
          acabarHistoria(h, Desenlace.pasado);
          return 'Medio año de sanción, el dinero devuelto y sin promotora. Al menos duermes.\n${_deja(this, dinero: -min(money, sobre), seguidores: -_fans(0.2), moral: -6)}';
        },
        (_) {
          if (_suerte(40)) {
            gestoAnte(Mirada.medios, -8);
            dejarHuella('sobre');
            acabarHistoria(h, Desenlace.pasado);
            return 'No pueden probarlo. Todos saben que no han podido probarlo.\n${_deja(this, seguidores: -_fans(0.12), moral: -10)}';
          }
          parar(180, 'Un año de sanción');
          gestoAnte(Mirada.deportiva, -25);
          gestoAnte(Mirada.historia, -18);
          if (l != null && currentLeague?.acronym == l.acronym) teRompenElContrato('${l.name} rompe el contrato con ${currentFighter.name}.');
          final String marca = quizaSeVaUnaMarca(100);
          acabarHistoria(h, Desenlace.pasado);
          return _y([
            'Hay un vídeo del pasillo. Un año de sanción y sin promotora.',
            marca,
            _deja(this, dinero: -min(money, sobre * 2), seguidores: -_fans(0.35), moral: -22, techo: -2, porque: 'La sanción que te paró un año'),
          ]);
        },
      );
    }
    return _trasPelear(h, (gano, r) {
      dejarDePelearPeor(_kEntregada);
      final bool fueEl = r.opponentName == el;
      if (via == 0) {
        if (gano && fueEl) {
          return RandomEvent(
            'Se te olvidó perder',
            'Le ganaste. $el no era el trato, y el directivo te espera junto a tu coche.',
            'Devolver lo que cobraste',
            'Decirle que te denuncie',
            (_) {
              acabarHistoria(h, Desenlace.pasado);
              return 'Lo cuenta dos veces. No vuelve a saludarte.\n${_deja(this, dinero: -min(money, sobre ~/ 2), promotora: -18, moral: 8)}';
            },
            (_) {
              asi(Rasgo.autoconfianza, 5);
              gestoAnte(Mirada.promotores, -8);
              if (currentLeague != null && fightsLeftOnContract <= 2 && currentFighter.rank != 0) {
                final String nombre = currentLeague!.name;
                teRompenElContrato('$nombre rompe el contrato con ${currentFighter.name}.');
                acabarHistoria(h, Desenlace.reavivada);
                return 'No puede. Pero sí puede romper tu contrato, y lo hace esa misma noche.\n${_deja(this, moral: 6)}';
              }
              enfriarLasOfertas(75);
              acabarHistoria(h, Desenlace.reavivada);
              return 'No puede. Pero sí puede no llamarte: cinco meses sin pelea.\n${_deja(this, promotora: -30, moral: 6)}';
            },
          );
        }
        return RandomEvent(
          gano ? 'Ni siquiera era con $el' : 'La otra mitad',
          gano ? 'La pelea cambió y el sobre se quedó a medias. Nadie te lo reclama.' : 'El público pitó. Un chaval te preguntó qué te había pasado.\nEl sobre está en tu taquilla.',
          gano ? 'Olvidarlo' : 'Cogerlo',
          gano ? 'Devolverlo' : 'Dejarlo ahí',
          (_) {
            _sigue(h, 120, 90, {'fin': 1});
            return gano ? 'Se te olvida. Casi.\n${_deja(this, moral: -3)}' : 'Le dijiste al chaval que tenías fiebre.\n${_deja(this, dinero: sobre ~/ 2, moral: -8, promotora: 14)}';
          },
          (_) {
            _sigue(h, 120, 90, {'fin': 1});
            return 'La taquilla se queda cerrada una semana. Alguien viene a vaciarla.\n${_deja(this, moral: 2, dinero: gano ? -min(money, sobre ~/ 2) : 0, promotora: -4)}';
          },
        );
      }
      if (via == 1) {
        return RandomEvent(
          gano && fueEl ? 'El directivo no aplaude' : 'Tú no te cansaste',
          gano && fueEl
              ? 'Eres el único problema que tiene hoy la promotora. $el era su cartel de verano.\nTu próxima llamada va a tardar.'
              : 'Has perdido, pero de pie y hasta el final.\nEl directivo te mira desde el pasillo. No sabe qué cara poner.',
          'Pedir explicaciones',
          'Callar y seguir ganándotelo',
          (_) {
            enfriarLasOfertas(gano && fueEl ? 60 : 25);
            gestoAnte(Mirada.promotores, -5);
            acabarHistoria(h, Desenlace.reavivada);
            return 'Te hablan de calendario y de sede. Pasarán meses sin llamarte.\n${_deja(this, promotora: -10, moral: 6)}';
          },
          (_) {
            enfriarLasOfertas(gano && fueEl ? 35 : 10);
            asi(Rasgo.paciencia, 5);
            acabarHistoria(h, Desenlace.respeto);
            return 'Alguien de la oficina te manda un mensaje sin firmar: «Gracias».\n${_deja(this, disciplina: 2, moral: 3)}';
          },
        );
      }
      return v
          ? RandomEvent(
              'Se lo llevan por la puerta de atrás',
              'Han echado al directivo y a otros tres.\nLa promotora ahora te trata con mucho cuidado. Algunos compañeros, no te tratan.',
              'Dar una entrevista',
              'No añadir nada',
              (_) {
                gestoAnte(Mirada.medios, 8);
                gestoAnte(Mirada.promotores, -5);
                acabarHistoria(h, Desenlace.respeto);
                return 'Sales en portada, con tu nombre bien escrito.\n${_deja(this, seguidores: _fans(0.15), promotora: 8, moral: 6)}';
              },
              (_) {
                gestoAnte(Mirada.deportiva, 9);
                acabarHistoria(h, Desenlace.respeto);
                return 'Un veterano te da la mano sin decir por qué.\n${_deja(this, promotora: 18, moral: 9)}';
              },
            )
          : RandomEvent(
              'Falta de pruebas',
              'El caso se cierra. El directivo sigue en su despacho y tú, en su lista.\nTe ofrecen salir por la puerta sin hacer ruido.',
              currentLeague != null && currentFighter.rank != 0 ? 'Irte de la promotora' : 'Buscar apoyos fuera',
              'Quedarte y aguantar',
              (_) {
                if (currentLeague != null && currentFighter.rank != 0 && scheduledFight == null) {
                  final String nombre = currentLeague!.name;
                  teRompenElContrato('$nombre y ${currentFighter.name} separan sus caminos.');
                }
                acabarHistoria(h, Desenlace.pasado);
                return 'Dejas la acreditación en el mostrador. Fuera hace sol.\n${_deja(this, moral: 8)}';
              },
              (_) {
                enfriarLasOfertas(75);
                asi(Rasgo.perseverancia, 7);
                acabarHistoria(h, Desenlace.reavivada);
                return 'Cinco meses sin una llamada. Entrenas igual.\n${_deja(this, disciplina: 3, moral: -10)}';
              },
            );
    });
  }

  // ── EL JOVEN QUIERE TU CINTURÓN ───────────────────────────────────────────

  _Escena _joven(Historia h, Fighter f) {
    if (currentFighter.rank != 0 || !_puedesPelear) return _cerrar(h);
    final bool leAyudaste = archivo.entre(tuId, idDe(f)).any((x) => x.tipo == TipoDeHecho.ayuda);
    final bool sube = motivoParaNoCambiar(1) == null;
    return RandomEvent(
      'Tenía tu póster en la pared',
      '${f.name} tiene ${f.age} años y va ${f.wins}-${f.losses}. Quiere tu cinturón y lo pide con educación.\n'
          '${leAyudaste ? 'Lo primero que sabe lo aprendió de ti.' : 'Aprendió a pelear viendo tus vídeos.'}',
      'Darle la pelea',
      'Retirarte con el cinturón puesto',
      (_) {
        firmarPelea(f, avances: 30, por: 1.4);
        gestoAnte(Mirada.historia, 6);
        asi(Rasgo.competitividad, 5);
        _sigueTrasPelear(h, {'fue': 0});
        return 'Os dais la mano. La suya no tiembla.\n${_deja(this, seguidores: _fans(0.08), promotora: 12)}';
      },
      (_) {
        gestoAnte(Mirada.historia, 10);
        acabarHistoria(h, Desenlace.respeto);
        retire('Se marchó siendo campeón, antes de que nadie pudiera quitárselo.', voluntaria: true);
        return 'Dejas las guantillas en el centro de la jaula. El cinturón se va contigo.';
      },
      optionC: sube ? 'Dejar el cinturón y subir de peso' : null,
      onOptionC: !sube
          ? null
          : (_) {
              dejarElCinturon();
              cambiarDeCategoria(1);
              asi(Rasgo.ambicion, 6);
              gestoAnte(Mirada.promotores, 4);
              _sigue(h, 90, 40, {'fue': 2});
              return 'El cinturón se queda en la mesa. Desde hoy peleas una categoría por encima, y allí no eres el campeón de nadie.\n${_deja(this, moral: 6, promotora: 5)}';
            },
    );
  }

  _Escena _jovenDespues(Historia h, String el, int via) {
    if (via == 2) {
      final Fighter? f = persona(h.quien);
      return RandomEvent(
        '«Nunca me la dio»',
        '$el sale en la tele.\n${f?.rank == 0 ? 'Tiene el cinturón que dejaste.' : 'Sigue detrás del cinturón que dejaste.'}\nDice que le habría gustado ganártelo a ti.',
        'Decirle que suba cuando quiera',
        'Desearle suerte',
        (_) {
          calentar(el, 18);
          acabarHistoria(h, Desenlace.reavivada);
          return '«Aquí arriba hay sitio.» La promotora ya está haciendo números.\n${_deja(this, seguidores: _fans(0.06), promotora: 6)}';
        },
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          gestoAnte(Mirada.historia, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'Te contesta con una foto: tu póster, todavía en la pared.\n${_deja(this, moral: 8)}';
        },
      );
    }
    return _trasPelear(h, (gano, r) {
      final bool fueEl = r.opponentName == el;
      return gano
          ? RandomEvent(
              'Todavía no',
              '${fueEl ? '$el llora con la cabeza en tu hombro.' : 'Sigues siendo quien manda.'}\nTe duele todo.\n¿Cuántas de estas te quedan?',
              'Las que hagan falta',
              'Ninguna: hoy es el día',
              (_) {
                acabarHistoria(h, Desenlace.respeto);
                return _y(['Mañana no podrás levantarte. Pasado, sí.', pelearPeor(1, 12, 'Los años'), _deja(this, moral: 14, seguidores: _fans(0.1))]);
              },
              (_) {
                gestoAnte(Mirada.historia, 14);
                acabarHistoria(h, Desenlace.amistad);
                retire('Defendió el cinturón una última vez y dejó las guantillas en la lona.', voluntaria: true);
                return 'Coges el micrófono y no hace falta que digas nada.';
              },
            )
          : RandomEvent(
              'El póster se lo queda él',
              '${fueEl ? '$el te levanta el brazo aunque el cinturón sea suyo.' : 'El cinturón ya es de otro.'}\nEn el vestuario nadie pone música.',
              'Pedir la revancha',
              'Darle un consejo',
              (_) {
                revanchaPorElTitulo ??= el;
                calentar(el, 12);
                acabarHistoria(h, Desenlace.reavivada);
                return 'La promotora dice que sí antes de que acabes la frase.\n${_deja(this, moral: 5, disciplina: 2)}';
              },
              (_) {
                if (persona(h.quien) case final Fighter f) _aprende(f, techo: 1, habilidades: 1);
                _gesto(h, TipoDeHecho.ayuda);
                gestoAnte(Mirada.historia, 9);
                acabarHistoria(h, Desenlace.amistad);
                return '«Baja menos la izquierda.» Se lo apunta en la venda.\n${_deja(this, moral: 9)}';
              },
            );
    });
  }

  // ── LA LESIÓN, A DÍAS DE LA PELEA ─────────────────────────────────────────

  static const String _kInfiltrada = 'Pelear infiltrado';

  _Escena _justoAntes(Historia h, String el) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null) return _cerrar(h);
    return RandomEvent(
      'Las costillas',
      '$el te ha dado una rodilla sin querer y no puedes toser.\nQuedan ${weeksUntilFight() * 2} días para ${sf.opponent.name}.\nEl médico dice que puedes pelear. Lo dice mirando al suelo.',
      'Cancelar la pelea',
      'Pelear con el permiso del médico',
      (_) {
        seCaeTuPelea('Costillas rotas.');
        injuredWeeks = max(injuredWeeks, 12);
        enfriarLasOfertas(25);
        final int? puesto = bajarPuestos(1);
        asi(Rasgo.prudencia, 6);
        _sigue(h, 28, 10, {'fue': 0});
        return _y([
          'Llamas tú. Al otro lado, alguien rompe un cartel.',
          'Casi un mes de baja y sin bolsa.',
          if (puesto != null) 'Bajas al puesto $puesto.',
          _deja(this, promotora: -8, moral: -6),
        ]);
      },
      (_) {
        final bool mal = _suerte(45);
        asi(Rasgo.impulsividad, 4);
        gestoAnte(Mirada.promotores, 4);
        _sigueTrasPelear(h, {'fue': 1, 'v': mal ? 1 : 0});
        return _y(['Dos pinchazos y una faja. Te ríes una vez y no vuelves a reírte.', pelearPeor(3, 3, _kInfiltrada), _deja(this, promotora: 6)]);
      },
    );
  }

  _Escena _justoDespues(Historia h, String el, int via, bool v) {
    if (via == 0) {
      return RandomEvent(
        'El que te sustituyó',
        'La pelea se hizo sin ti. A quien fue le salió bien: ahora le llaman a él.\nTú ya puedes toser.',
        'Pedir su sitio',
        'Volver despacio',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Vuelves antes de lo que querrían tus costillas.\n${_deja(this, promotora: 7, fatiga: 12, moral: 4)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Primero caminar. Luego correr. $el no te deja saltarte nada.\n${_deja(this, moral: 5, disciplina: 1, ritmo: 8, meses: 4, porque: 'Curarte bien')}';
        },
      );
    }
    return _trasPelear(h, (gano, r) {
      dejarDePelearPeor(_kInfiltrada);
      if (!v) {
        return RandomEvent(
          'Aguantaron',
          '${gano ? 'Ganaste con dos costillas rotas.' : 'Perdiste, pero las costillas aguantaron.'}\nEl médico te pide que no lo cuentes.\n$el no se lo cree.',
          'Contarlo',
          'Guardar el secreto',
          (_) {
            gestoAnte(Mirada.aficion, 7);
            acabarHistoria(h, Desenlace.respeto);
            return 'Al médico le abren un expediente. A ti te hacen un mural.\n${_deja(this, seguidores: _fans(0.08), promotora: -7)}';
          },
          (_) {
            gestoAnte(Mirada.promotores, 5);
            acabarHistoria(h, Desenlace.respeto);
            return 'Te debe una, y los médicos no olvidan.\n${_deja(this, promotora: 6, disciplina: 1)}';
          },
        );
      }
      return RandomEvent(
        'Una astilla',
        [if (gano) 'Ganaste.', 'La costilla se movió y rozó el pulmón.', 'El médico que te dio permiso ya no contesta.'].join('\n'),
        'Parar tres meses',
        'Volver al mes',
        (_) {
          injuredWeeks = max(injuredWeeks, 45);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Tres meses de sofá. $el te trae la comida y la culpa.', _anulaSiNoLlegas(), _deja(this, moral: -8, cardio: -2)]);
        },
        (_) {
          injuredWeeks = max(injuredWeeks, 14);
          currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.costillas, InjurySeverity.moderada));
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Cada vez que respiras hondo, está ahí. Esa lesión se queda contigo.', _anulaSiNoLlegas(), _deja(this, cardio: -1)]);
        },
      );
    });
  }

  // ── EL CAMPAMENTO EXTREMO ─────────────────────────────────────────────────

  _Escena _limite(Historia h, String el) {
    final int coste = _pago(0.12, 600, 20000);
    return RandomEvent(
      'Hasta vomitar',
      'Un preparador trabaja en una nave sin calefacción. Cuesta ${enDolares(coste)}.\n'
          'Sus peleadores no se cansan nunca. Los que terminan.\n$el conoce a dos que no terminaron.',
      'Ir a la nave',
      'Prepararte como siempre',
      (_) {
        final bool roto = _suerte(45);
        asi(Rasgo.perseverancia, 6);
        _sigue(h, 9, 3, {'fue': 0, 'v': roto ? 1 : 0});
        return _y(['Primer día: tres cubos en la puerta. Uno es para ti.', _deja(this, dinero: -coste, fatiga: 25, cardio: 3, disciplina: 2)]);
      },
      (_) {
        _sigue(h, 9, 3, {'fue': 1});
        return 'El plan de siempre, a la hora de siempre.\n${_deja(this, moral: 3, fatiga: -6)}';
      },
    );
  }

  _Escena _limiteDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      return RandomEvent(
        'Las dudas de las tres',
        'No puedes dormir. Piensas en la nave y en quien esté allí a estas horas.',
        'Salir a correr',
        'Fiarte de lo hecho',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'La ciudad es tuya hasta las cinco.\n${_deja(this, cardio: 1, fatiga: 9)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Te das la vuelta y duermes nueve horas.\n${_deja(this, moral: 6, fatiga: -10)}';
        },
      );
    }
    return v
        ? RandomEvent(
            'Las piernas no responden',
            'Te levantas y no puedes cerrar los puños. La orina sale oscura.\nEl preparador dice que falta lo mejor.',
            'Salir de la nave',
            'Llegar hasta el final',
            (_) {
              injuredWeeks = max(injuredWeeks, 4);
              acabarHistoria(h, Desenlace.amistad);
              return _y(['$el te recoge a las once de la noche. No enciende la radio.', _anulaSiNoLlegas(), _deja(this, fatiga: -10, cardio: -1, moral: -4)]);
            },
            (_) {
              acabarHistoria(h, Desenlace.distancia);
              return _y([
                'Terminas. Te dan una camiseta.',
                pelearPeor(3, 3, 'Pasarte de la raya'),
                _deja(this, disciplina: 3, fatiga: 25, techo: -1, cardio: 1, porque: 'Lo que te dejaste en aquella nave'),
              ]);
            },
          )
        : RandomEvent(
            'El cubo está vacío',
            'Último día. Has hecho lo que el primero te parecía imposible.\nEl preparador te ofrece quedarte otra semana.',
            'Otra semana',
            'Volver a casa',
            (_) {
              acabarHistoria(h, Desenlace.respeto);
              return 'La siguiente es peor. Claro.\n${_deja(this, cardio: 2, fatiga: 22, moral: -4)}';
            },
            (_) {
              acabarHistoria(h, Desenlace.respeto);
              return 'Te da la mano. Dicen que nunca lo hace.\n${_deja(this, moral: 10, fatiga: -14)}';
            },
          );
  }

  // ── LO QUE NO SE CURA ─────────────────────────────────────────────────────

  _Escena _cronico(Historia h, String el) {
    final f = currentFighter;
    if (f.chronicInjuries.isEmpty || scheduledFight != null) return _cerrar(h);
    int peor = 0;
    for (int i = 1; i < f.chronicInjuries.length; i++) {
      if (f.chronicInjuries[i].peso > f.chronicInjuries[peor].peso) peor = i;
    }
    final ChronicInjury c = f.chronicInjuries[peor];
    final int coste = (contrato?.seguro ?? false) ? 0 : costeDeCirugia;
    final int rehab = _pago(0.02, 150, 3000);
    final bool llega = _llega(coste);
    return RandomEvent(
      'Lo que arrastras',
      'Ya no es una molestia: es la primera cosa en la que piensas al despertar.\n'
          'El cirujano pide ${coste == 0 ? 'solo tiempo: lo paga el seguro' : enDolares(coste)} y ${bajaDeOperarCronica(c) * 2} días de baja.',
      llega ? 'Operarte' : 'Pedir el dinero y operarte',
      'Tratarla sin quirófano',
      (_) {
        // Sin el dinero en el bolsillo, se paga a plazos.
        if (!llega) {
          apuntar('Médico', coste);
          pagarCadaMes('La operación, a plazos', -(coste * 1.2 / 12).round(), 12);
        }
        operarCronica(f.chronicInjuries.indexOf(c));
        asi(Rasgo.prudencia, 5);
        _sigue(h, bajaDeOperarCronica(c) + 2, 6, {'fue': 0, 'v': _suerte(18) ? 1 : 0});
        return _y([
          'Cuentas hacia atrás desde diez. Llegas al siete.',
          'La lesión, fuera. Ahora, ${injuredWeeks * 2} días de baja.',
          _deja(this, moral: -5, cardio: -1),
        ]);
      },
      (_) {
        pagarCadaMes('Rehabilitación', -rehab, 10);
        final bool cura = _suerte(35);
        _sigue(h, 75, 30, {'fue': 1, 'v': cura ? 1 : 0});
        return 'Tres mañanas por semana con gomas de colores.\n${_deja(this, moral: 2, ritmo: -7, meses: 6, porque: 'Entrenar con cuidado')}';
      },
    );
  }

  _Escena _cronicoDespues(Historia h, String el, int via, bool v) {
    final f = currentFighter;
    if (via == 0) {
      return v
          ? RandomEvent(
              'No ha quedado igual',
              'La operación salió bien. Eso dice el papel.\nTú notas que falta un poco de algo.',
              'Aprender a pelear así',
              'Pedir otra opinión',
              (_) {
                acabarHistoria(h, Desenlace.respeto);
                return 'Cambias el apoyo, luego el paso y luego todo.\n${_deja(this, iq: 1, pegada: -1, disciplina: 2)}';
              },
              (_) {
                acabarHistoria(h, Desenlace.pasado);
                return 'Otro médico, otro papel, lo mismo.\n${_deja(this, dinero: -_pago(0.05, 400, 6000), moral: -3, techo: -1, porque: 'Una operación que no quedó igual')}';
              },
            )
          : RandomEvent(
              'Ha dejado de doler',
              'Tardas media mañana en darte cuenta de lo que falta: el dolor.\n$el te ve sonreír a solas.',
              'Volver a tope',
              'Volver con cabeza',
              (_) {
                acabarHistoria(h, Desenlace.respeto);
                return 'Recuperas en un mes lo que perdiste en tres.\n${_deja(this, fatiga: 15, pegada: 1, moral: 8)}';
              },
              (_) {
                acabarHistoria(h, Desenlace.respeto);
                return 'Un poco más cada semana.\n${_deja(this, moral: 10, ritmo: 12, meses: 6, porque: 'Volver sin dolor')}';
              },
            );
    }
    if (f.chronicInjuries.isEmpty) return _cerrar(h);
    if (v) {
      final ChronicInjury c = f.chronicInjuries.reduce((a, b) => b.peso > a.peso ? b : a);
      f.chronicInjuries.remove(c);
      return RandomEvent(
        'Las gomas funcionaron',
        'El cirujano mira la prueba y luego te mira a ti.\n«No sé qué has hecho. Sigue haciéndolo.» La lesión ya no está.',
        'Seguir con las gomas',
        'Guardarlas en un cajón',
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Tres mañanas por semana, para siempre.\n${_deja(this, disciplina: 2, moral: 10)}';
        },
        (_) {
          dejarDePagar('Rehabilitación');
          dejarDeNotar('Entrenar con cuidado');
          acabarHistoria(h, Desenlace.pasado);
          return 'Por fin entrenas sin mirar el reloj.\n${_deja(this, moral: 12)}';
        },
      );
    }
    final ChronicInjury c = f.chronicInjuries.reduce((a, b) => b.peso > a.peso ? b : a);
    if (c.severity != InjurySeverity.grave) c.severity = InjurySeverity.values[c.severity.index + 1];
    return RandomEvent(
      'Ha ido a peor',
      'Las gomas no eran para esto. La lesión ha crecido y ahora se te nota al andar.',
      'Aprender a vivir con ella',
      'Entrenar como si no estuviera',
      (_) {
        acabarHistoria(h, Desenlace.pasado);
        return 'Hay cosas que ya no haces. Nadie más lo sabe todavía.\n${_deja(this, iq: 1, cardio: -1, techo: -1, porque: 'Una lesión que no se operó')}';
      },
      (_) {
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Está. Vaya si está.', pelearPeor(2, 10, 'Una lesión que fue a peor'), _deja(this, pegada: 1, fatiga: 12)]);
      },
    );
  }

  // ── MÁS MÚSCULO ───────────────────────────────────────────────────────────

  static const String _kHierro = 'Medio año de hierro';

  _Escena _musculo(Historia h, String el) => RandomEvent(
        'Te mueven como a una silla',
        'En los agarres te llevan a donde quieren.\nUn preparador te promete cinco kilos de músculo en medio año. No promete nada más.',
        'Ponerte fuerte',
        'Seguir ligero',
        (_) {
          Efecto(this).potencia(3);
          _sigue(h, 80, 20, {'fue': 0});
          return _y([
            'Comes seis veces al día y levantas cosas que no van a ningún sitio.',
            cambiarElRitmo(22, 7, _kHierro, area: 'fisico'),
            cambiarElRitmo(-16, 7, _kHierro, area: 'striking'),
            _deja(this, kilos: 4, cardio: -2, fatiga: 8),
          ]);
        },
        (_) {
          _sigue(h, 80, 20, {'fue': 1});
          return 'Que empujen. Tú ya no estarás ahí.\n${_deja(this, cardio: 1, moral: 3)}';
        },
      );

  _Escena _musculoDespues(Historia h, String el, int via) => via == 0
      ? RandomEvent(
          'Fuerte y lento',
          'Ahora mueves tú a los demás. En el tercer asalto, no te mueves ni tú.\n$el te ha contado los segundos que tardas en volver a la guardia.',
          'Quitarte la mitad',
          'Buscar el nocaut antes del tercero',
          (_) {
            acabarHistoria(h, Desenlace.respeto);
            return 'Te quedas con lo que sirve.\n${_deja(this, kilos: -2, cardio: 2, fatiga: 8)}';
          },
          (_) {
            Efecto(this).potencia(2);
            asi(Rasgo.impulsividad, 5);
            acabarHistoria(h, Desenlace.pasado);
            return 'Diez minutos temibles. El resto, a rezar.\n${_deja(this, pegada: 2, cardio: -2)}';
          },
        )
      : RandomEvent(
          'Te vuelven a empujar',
          'Hoy $el te ha clavado contra la reja dos minutos enteros.\nNo podías ni levantar los brazos.',
          'Trabajar solo el agarre',
          'Aprender a no llegar ahí',
          (_) {
            acabarHistoria(h, Desenlace.respeto);
            return 'Manos de cuerda y antebrazos de piedra.\n${_deja(this, lucha: 2, fatiga: 9, kilos: 1)}';
          },
          (_) {
            acabarHistoria(h, Desenlace.respeto);
            return 'La reja es lava. Tardas un mes en creértelo.\n${_deja(this, iq: 1, cardio: 1)}';
          },
        );

  // ── MEDIO AÑO DE VELOCIDAD ────────────────────────────────────────────────

  static const String _kVelocidad = 'Medio año entrenando la velocidad';

  _Escena _velocidad(Historia h, String el) {
    final int coste = _pago(0.03, 250, 5000);
    return RandomEvent(
      'El hombre del cronómetro',
      'Entrenaba a velocistas. Dice que pegas fuerte y tarde.\nQuiere medio año contigo: ${enDolares(coste)} al mes y nada de lucha.',
      'Medio año con él',
      'Seguir con un poco de todo',
      (_) {
        pagarCadaMes('El preparador de velocidad', -coste, 6);
        _sigue(h, 88, 10, {'fue': 0});
        return _y([
          'Sales. Vuelves. Sales. El cronómetro nunca está contento.',
          cambiarElRitmo(30, 6, _kVelocidad, area: 'striking'),
          cambiarElRitmo(-26, 6, _kVelocidad, area: 'grappling'),
          cambiarElRitmo(-26, 6, _kVelocidad, area: 'submissions'),
        ]);
      },
      (_) {
        _sigue(h, 88, 10, {'fue': 1});
        return 'Se guarda el cronómetro. «Llámame cuando te ganen por medio segundo.»\n${_deja(this, ritmo: 5, meses: 6, porque: 'Entrenar un poco de todo')}';
      },
    );
  }

  _Escena _velocidadDespues(Historia h, String el, int via) => via == 0
      ? RandomEvent(
          'Medio segundo',
          'Llegas antes que nadie. $el ya no ve salir la mano.\nTambién has olvidado cómo se sale de abajo.',
          'Recuperar el suelo cuanto antes',
          'Otros tres meses de velocidad',
          (_) {
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Vuelves a comer lona, pero deprisa.', cambiarElRitmo(24, 5, 'Recuperar el suelo', area: 'grappling'), _deja(this, pegada: 1)]);
          },
          (_) {
            pagarCadaMes('El preparador de velocidad', -_pago(0.03, 250, 5000), 3);
            acabarHistoria(h, Desenlace.respeto);
            return _y([
              'El cronómetro sonríe por primera vez.',
              cambiarElRitmo(26, 4, _kVelocidad, area: 'striking'),
              cambiarElRitmo(-26, 4, _kVelocidad, area: 'grappling'),
              _deja(this, pegada: 1, lucha: -1),
            ]);
          },
        )
      : RandomEvent(
          'Por medio segundo',
          'En los asaltos de hoy has visto venir la mano de $el. La has visto entera.\nY aun así ha llegado.',
          'Llamar al del cronómetro',
          'Aprender a verla antes',
          (_) {
            pagarCadaMes('El preparador de velocidad', -_pago(0.03, 250, 5000), 3);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['«Sabía que llamarías.»', cambiarElRitmo(24, 3, _kVelocidad, area: 'striking')]);
          },
          (_) {
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Horas de vídeo a cámara lenta. La mano siempre avisa.', cambiarElRitmo(16, 4, 'Leer las manos del otro', area: 'defense'), _deja(this, iq: 1, fatiga: 4)]);
          },
        );

  // ── CAMBIAR DE ESTILO ─────────────────────────────────────────────────────

  static const String _kDeTodo = 'Aprender todo lo demás', _kLoTuyo = 'Afilar lo que ya sabes';

  _Escena _estilo(Historia h, String el) {
    final f = currentFighter;
    final bool pega = f.subSkillCategoryAvg('striking') >= f.subSkillCategoryAvg('grappling');
    final String tuya = pega ? 'striking' : 'grappling', otra = pega ? 'grappling' : 'striking';
    consecuencias.deQue[h.tipo.name] = tuya;
    return RandomEvent(
      'Una sola canción',
      'Has ganado todo lo que has ganado de la misma manera.\n$el te lo dice sin mala intención: «Yo ya sé lo que vas a hacer. Y soy tu amigo».',
      'Aprender a hacer de todo',
      'Ser quien mejor lo hace',
      (_) {
        asi(Rasgo.adaptabilidad, 7);
        _sigue(h, 130, 40, {'fue': 0, 'v': 0});
        return _y([
          'Vuelves a la clase de principiantes. El profesor te pide un autógrafo.',
          cambiarElRitmo(26, 12, _kDeTodo, area: otra),
          cambiarElRitmo(-20, 12, _kDeTodo, area: tuya),
          _deja(this, moral: -4, techo: 1, porque: 'Aprender a ganar de más maneras'),
        ]);
      },
      (_) {
        asi(Rasgo.autoconfianza, 6);
        _sigue(h, 130, 40, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
        return _y([
          'Que lo sepan. Otra cosa es que puedan pararlo.',
          cambiarElRitmo(28, 12, _kLoTuyo, area: tuya),
          _deja(this, moral: 5),
        ]);
      },
    );
  }

  _Escena _estiloDespues(Historia h, String el, int via, bool v) {
    if (via == 0) {
      return RandomEvent(
        'Un poco de cada cosa',
        'Ya sabes hacerlo todo. $el pregunta, en broma, qué es lo que haces bien.',
        'Volver un poco a lo tuyo',
        'Seguir aprendiendo',
        (_) {
          dejarDeNotar(_kDeTodo);
          acabarHistoria(h, Desenlace.respeto);
          return 'Sale solo, como montar en bici. Ahora con dos ruedas más.\n${_deja(this, moral: 7, pegada: 1, lucha: 1)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Nadie sabe ya cómo prepararte una pelea.\n${_deja(this, iq: 2, moral: -3)}';
        },
      );
    }
    if (v) {
      dejarDePelearPeor('Que todos sepan lo que haces');
      return RandomEvent(
        'Tienen la receta',
        'En un seminario han puesto tu última pelea como ejemplo.\nEl título de la charla es tu nombre. El subtítulo, «cómo pararle».',
        'Apuntarte a la charla',
        'Cambiar dos cosas',
        (_) {
          asi(Rasgo.humildad, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'Te sientas en primera fila. Al ponente se le caen los papeles.\n${_deja(this, iq: 2, seguidores: 5000)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Con dos basta para que duden.', pelearPeor(1, 5, 'Que todos sepan lo que haces'), _deja(this, disciplina: 1, moral: 3)]);
        },
      );
    }
    return RandomEvent(
      'Lo saben y da igual',
      'Hoy has avisado a $el de lo que ibas a hacer. Luego se lo has hecho.\nTres veces.',
      'Ponerle nombre',
      'No contarlo por ahí',
      (_) {
        gestoAnte(Mirada.aficion, 5);
        acabarHistoria(h, Desenlace.respeto);
        return 'Los niños lo gritan en el patio.\n${_deja(this, seguidores: _fans(0.06), moral: 8)}';
      },
      (_) {
        acabarHistoria(h, Desenlace.respeto);
        return 'Que lo descubra el próximo.\n${_deja(this, pegada: 1, disciplina: 1)}';
      },
    );
  }

  // ── YA NO SUBE ────────────────────────────────────────────────────────────

  static const String _kOtroMetodo = 'Tirar el método de siempre';

  _Escena _noSube(Historia h, String el) {
    final f = currentFighter;
    f.initSubSkills();
    final String floja = kSubSkillsByCategory.keys.reduce((a, b) => f.subSkillCategoryAvg(b) < f.subSkillCategoryAvg(a) ? b : a);
    consecuencias.deQue[h.tipo.name] = floja;
    final String que = switch (floja) { 'striking' => 'De pie', 'grappling' => 'En la lucha', 'submissions' => 'En el suelo', _ => 'En defensa' };
    return RandomEvent(
      'El mismo sitio',
      '$que llevas un año igual. Las mismas horas, los mismos fallos.\n$el cree que ahí ya no hay más.',
      'Tirarlo todo y empezar de cero',
      'Apoyarte en lo demás',
      (_) {
        final bool sale = _suerte(52);
        cambiarElRitmo(sale ? 45 : -5, 12, _kOtroMetodo, area: floja, secreta: true);
        _sigue(h, 110, 30, {'fue': 0, 'v': sale ? 1 : 0});
        return 'Empiezas por cómo ponerte de pie. Durante semanas lo haces peor que nunca.\n${_deja(this, moral: -6, fatiga: 8, ritmo: -8, meses: 3, porque: 'Empezar de cero')}';
      },
      (_) {
        _sigue(h, 110, 30, {'fue': 1});
        return _y([
          'Cada cual tiene un techo en algo. El tuyo está ahí.',
          for (final k in kSubSkillsByCategory.keys)
            if (k != floja && k != kSubSkillsByCategory.keys.last) cambiarElRitmo(12, 10, 'Apoyarte en lo que haces bien', area: k),
          cambiarElRitmo(-30, 10, 'Apoyarte en lo que haces bien', area: floja),
        ]);
      },
    );
  }

  _Escena _noSubeDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      return RandomEvent(
        'Un hueco en la pared',
        'Nadie habla de lo que no sabes hacer. Tú sí lo piensas, cada noche antes de pelear.',
        'Taparlo un poco',
        'Que no lleguen a verlo',
        (_) {
          dejarDeNotar('Apoyarte en lo que haces bien');
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Un poco cada semana. Ya no da vértigo.', cambiarElRitmo(16, 6, 'Tapar el hueco', area: consecuencias.deQue[h.tipo.name] ?? kSubSkillsByCategory.keys.last)]);
        },
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Aprendes a esconderlo. También es una habilidad.\n${_deja(this, moral: 3, iq: 2)}';
        },
      );
    }
    destapar(_kOtroMetodo);
    return v
        ? RandomEvent(
            'Algo ha cedido',
            'Una tarde sale. Sin pensar, a la primera.\n$el te pide que lo repitas. Lo repites.',
            'Apretar más',
            'Asentarlo',
            (_) {
              acabarHistoria(h, Desenlace.respeto);
              return 'Era una puerta, no una pared.\n${_deja(this, fatiga: 12, techo: 2, porque: 'Romper el sitio donde te parabas')}';
            },
            (_) {
              acabarHistoria(h, Desenlace.respeto);
              return 'Cien veces bien, hasta que aburre.\n${_deja(this, disciplina: 2, techo: 1, porque: 'Romper el sitio donde te parabas')}';
            },
          )
        : RandomEvent(
            'Un año para nada',
            'Has desmontado lo que hacías y lo nuevo no ha llegado.\n$el no quiere ser quien lo diga.',
            'Volver a lo de antes',
            'Un poco más',
            (_) {
              dejarDeNotar(_kOtroMetodo);
              acabarHistoria(h, Desenlace.pasado);
              return 'Vuelve casi todo. Casi.\n${_deja(this, moral: -8, iq: 1)}';
            },
            (_) {
              acabarHistoria(h, Desenlace.pasado);
              return 'La fe también cansa.\n${_deja(this, moral: -10, disciplina: 2, techo: -1, porque: 'Insistir donde ya no había más')}';
            },
          );
  }

  // ── DEMASIADOS GOLPES EN EL GIMNASIO ──────────────────────────────────────

  static const String _kSuave = 'Asaltos sin golpes a la cabeza', _kDuro = 'Asaltos a todo lo que da';

  _Escena _golpes(Historia h, String el) => RandomEvent(
        'Las llaves, en la nevera',
        'Has tardado una hora en encontrarlas. No es la primera vez este mes.\nEl médico cuenta los golpes de los entrenamientos, no los de las peleas.',
        'Reducir los asaltos duros',
        'Entrenar como siempre',
        (_) {
          asi(Rasgo.prudencia, 7);
          _sigue(h, 100, 40, {'fue': 0});
          return '$el lo entiende. Otros te llaman blando cuando sales.\n${_deja(this, fatiga: -10, ritmo: -12, meses: 9, porque: _kSuave)}';
        },
        (_) {
          asi(Rasgo.ego, 4);
          _sigue(h, 100, 40, {'fue': 1, 'v': _suerte(60) ? 1 : 0});
          return 'Así has llegado hasta aquí. Compras un cuenco para las llaves.\n${_deja(this, pegada: 1, fatiga: 8, ritmo: 10, meses: 9, porque: _kDuro)}';
        },
      );

  _Escena _golpesDespues(Historia h, String el, int via, bool v) {
    final f = currentFighter;
    if (via == 0) {
      f.chin = min(f.maxChin, f.chin + 2);
      return RandomEvent(
        'Has encontrado las llaves',
        'A la primera. Y te acuerdas del número de tu casa de cuando eras pequeño.\nEn las peleas, eso sí, los golpes te pillan más frío.',
        'Seguir cuidándote',
        'Recuperar algún asalto duro',
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Aguantas mejor que hace un año. Y duermes.\n${_deja(this, moral: 10, disciplina: 1)}';
        },
        (_) {
          dejarDeNotar(_kSuave);
          acabarHistoria(h, Desenlace.respeto);
          return 'Uno a la semana, con $el y con casco.\n${_deja(this, fatiga: 6, pegada: 1)}';
        },
      );
    }
    if (v) f.chin = max(40, f.chin - 4);
    return v
        ? RandomEvent(
            'Un golpe tonto',
            '$el te toca con la izquierda y te sientas. Una mano floja, de calentar.\nNadie se ríe.',
            'Parar los asaltos duros',
            'Decir que has resbalado',
            (_) {
              dejarDeNotar(_kDuro);
              acabarHistoria(h, Desenlace.amistad);
              return 'Llega tarde, pero llega. Lo que has perdido de aguante no vuelve.\n${_deja(this, moral: -6, disciplina: 1)}';
            },
            (_) {
              f.chin = max(40, f.chin - 2);
              dejarHuella('golpes');
              acabarHistoria(h, Desenlace.distancia);
              return 'Secáis el suelo entre todos. Estaba seco.\n${_deja(this, moral: -8, techo: -1, porque: 'Los golpes de cada tarde')}';
            },
          )
        : RandomEvent(
            'El cuenco funciona',
            'Las llaves están donde deben y el médico no encuentra nada nuevo.\n«De momento», añade.',
            'Bajar un poco el ritmo',
            'Seguir igual',
            (_) {
              dejarDeNotar(_kDuro);
              acabarHistoria(h, Desenlace.respeto);
              return 'Nadie nota la diferencia menos tu cabeza.\n${_deja(this, moral: 6, fatiga: -10)}';
            },
            (_) {
              acabarHistoria(h, Desenlace.pasado);
              dejarHuella('golpes');
              return '«De momento» te acompaña hasta casa.\n${_deja(this, pegada: 1, moral: -3, fatiga: 6)}';
            },
          );
  }

  // ── EL EXPERIMENTO ────────────────────────────────────────────────────────

  static const String _kRaro = 'La técnica que nadie hace';

  _Escena _experimento(Historia h, String el) => RandomEvent(
        'Un golpe que no existe',
        '$el lleva meses dibujando algo en una servilleta. Nadie lo ha hecho en una pelea.\nNecesita tres meses tuyos. Puede no servir para nada.',
        'Probarlo',
        'Decirle que no es el momento',
        (_) {
          cambiarLealtad(el, 12);
          asi(Rasgo.adaptabilidad, 5);
          _sigue(h, 45, 15, {'fue': 0, 'v': _suerte(45) ? 1 : 0});
          return 'El primer mes te caes. El segundo te caes mejor.\n${_deja(this, fatiga: 8, ritmo: -20, meses: 3, porque: _kRaro)}';
        },
        (_) {
          cambiarLealtad(el, -8);
          _sigue(h, 80, 40, {'fue': 1});
          return 'Dobla la servilleta y se la guarda en la cartera.\n${_deja(this, moral: 2, ritmo: 5, meses: 3, porque: 'Trabajar lo de siempre')}';
        },
      );

  _Escena _experimentoDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      return RandomEvent(
        'La servilleta de otro',
        'En la velada de anoche alguien ha hecho algo muy parecido. Ha ganado en veinte segundos.\n$el no ha dicho nada. Ha sacado la servilleta.',
        'Pedirle perdón',
        'Pedirle que te la enseñe',
        (_) {
          cambiarLealtad(el, 14);
          asi(Rasgo.humildad, 5);
          acabarHistoria(h, Desenlace.respeto);
          return '«Bah. Tengo otra.»\n${_deja(this, moral: 3)}';
        },
        (_) {
          cambiarLealtad(el, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'Tarde, pero la aprendes. Ya la conocen todos.\n${_deja(this, fatiga: 8, pegada: 1, ritmo: 8, meses: 3, porque: 'Aprender tarde un golpe nuevo')}';
        },
      );
    }
    dejarDeNotar(_kRaro);
    return v
        ? RandomEvent(
            'Nadie lo ve venir',
            'Tres personas del gimnasio te lo han pedido repetir. Las tres han acabado sentadas.\n$el enmarca la servilleta.',
            'Guardarlo para una gran noche',
            'Enseñárselo a los demás',
            (_) {
              cambiarLealtad(el, 8);
              acabarHistoria(h, Desenlace.respeto);
              return 'Solo lo sabéis los dos y una servilleta.\n${_deja(this, pegada: 3, techo: 1, porque: 'Un golpe que nadie más sabe')}';
            },
            (_) {
              for (final f in equipo.take(3)) {
                f.striking = min(97, f.striking + 1);
              }
              gestoAnte(Mirada.gimnasio, 9);
              acabarHistoria(h, Desenlace.amistad);
              return 'En un mes lo hace medio gimnasio, y lleva tu nombre.\n${_deja(this, pegada: 1, moral: 8)}';
            },
          )
        : RandomEvent(
            'Era solo un dibujo',
            'Tres meses. Peleando no funciona: cuando sale, ya te han dado.\n$el mira la servilleta por los dos lados.',
            'Decirle que no pasa nada',
            'Decirle lo que te ha costado',
            (_) {
              cambiarLealtad(el, 12);
              acabarHistoria(h, Desenlace.amistad);
              return 'La tira él. A la semana ya tiene otra.\n${_deja(this, moral: -3, iq: 1)}';
            },
            (_) {
              cambiarLealtad(el, -18);
              acabarHistoria(h, Desenlace.distancia);
              return 'No vuelve a dibujar delante de ti.\n${_deja(this, moral: -4, disciplina: 1)}';
            },
          );
  }

  // ── LA MARCA CON PASADO ───────────────────────────────────────────────────

  static const String _kMarcaFea = 'Corvex';

  _Escena _marca(Historia h, String el) {
    if (!_cabeOtraMarca) return _cerrar(h);
    final int alMes = h.datos['c'] ??= _pago(0.14, 900, 70000);
    return RandomEvent(
      'Pagan el triple',
      '$_kMarcaFea quiere su nombre en tu pantalón: ${enDolares(alMes)} al mes durante un año.\n'
          'Hace dos años se quemó una de sus fábricas. Dentro cosían niños.\n$el ha dejado de reírse.',
      'Firmar',
      'Decir que no',
      (_) {
        firmarMarca(_kMarcaFea, 'Ropa deportiva. Muy barata.', alMes, 12);
        gestoAnte(Mirada.aficion, -8);
        gestoAnte(Mirada.comercial, 5);
        asi(Rasgo.materialismo, 7);
        _sigue(h, 60, 30, {'fue': 0, 'v': _suerte(60) ? 1 : 0});
        return 'El pantalón es cómodo. No miras la etiqueta.\n${_deja(this, seguidores: -_fans(0.04))}';
      },
      (_) {
        gestoAnte(Mirada.aficion, 6);
        gestoAnte(Mirada.comercial, -5);
        asi(Rasgo.responsabilidad, 6);
        _sigue(h, 60, 30, {'fue': 1});
        return 'Preguntan si es por el dinero. Dices que sí, por el suyo.\n${_deja(this, moral: 5)}';
      },
    );
  }

  _Escena _marcaDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      if (!_cabeOtraMarca) return _cerrar(h);
      final int alMes = max(300, (h.datos['c'] ?? 900) ~/ 3 ~/ 50 * 50);
      return RandomEvent(
        'Alguien se fijó',
        'Una cooperativa textil ha leído que dijiste que no.\nPagan ${enDolares(alMes)} al mes. Es todo lo que tienen para esto.',
        'Llevar su nombre',
        'Llevarlo gratis',
        (_) {
          firmarMarca('Cooperativa Telar', 'Ropa hecha por sus dueñas.', alMes, 12);
          acabarHistoria(h, Desenlace.respeto);
          return 'La costurera firma el pantalón por dentro.\n${_deja(this, moral: 7)}';
        },
        (_) {
          gestoAnte(Mirada.aficion, 9);
          asi(Rasgo.generosidad, 7);
          acabarHistoria(h, Desenlace.amistad);
          return 'Te mandan una bandera cosida a mano, con tu nombre.\n${_deja(this, moral: 11, seguidores: _fans(0.07))}';
        },
      );
    }
    if (!activeSponsors.any((s) => s.sponsor.name == _kMarcaFea)) return _cerrar(h);
    if (!v) {
      return RandomEvent(
        'Un año sin ruido',
        'Nadie ha vuelto a hablar de la fábrica. $_kMarcaFea paga puntual.\n$el ya no se cambia a tu lado.',
        'Dar una parte a las familias',
        'No remover nada',
        (_) {
          asi(Rasgo.generosidad, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Nadie sabe quién lo manda. $el sí, porque ha visto el papel.\n${_deja(this, dinero: -min(money, (h.datos['c'] ?? 900) * 3), moral: 9)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.distancia);
          return 'El dinero no huele. El pantalón, un poco.\n${_deja(this, moral: -6)}';
        },
      );
    }
    return RandomEvent(
      'Otra fábrica',
      'Ha vuelto a pasar. En todas las noticias sale la misma imagen: un cartel de $_kMarcaFea.\nEn el cartel sales tú.',
      'Romper el contrato',
      'Esperar a que pase',
      (_) {
        activeSponsors.removeWhere((s) => s.sponsor.name == _kMarcaFea);
        gestoAnte(Mirada.aficion, 4);
        acabarHistoria(h, Desenlace.pasado);
        return 'Pagas la multa y quitas el cartel con tus manos.\n${_deja(this, dinero: -min(money, (h.datos['c'] ?? 900) * 4), seguidores: -_fans(0.06), moral: 2)}';
      },
      (_) {
        gestoAnte(Mirada.aficion, -16);
        gestoAnte(Mirada.medios, -8);
        final int antes = activeSponsors.length;
        final otra = activeSponsors.where((s) => s.sponsor.name != _kMarcaFea).firstOrNull;
        if (otra != null && _suerte(70)) activeSponsors.remove(otra);
        acabarHistoria(h, Desenlace.pasado);
        return _y([
          'En tu próxima entrada al pabellón habrá pitos.',
          if (activeSponsors.length < antes) '${otra!.sponsor.name} rompe contigo: no quiere salir al lado.',
          pelearPeor(2, 3, 'Pitos cada vez que sales'),
          _deja(this, seguidores: -_fans(0.18), moral: -14),
        ]);
      },
    );
  }

  // ── UNA SOLA MARCA ────────────────────────────────────────────────────────

  static const String _kGigante = 'Volmar';

  _Escena _soloUna(Historia h, String el) {
    if (activeSponsors.isEmpty || consecuencias.unicaMarca != null) return _cerrar(h);
    final int hoy = activeSponsors.fold(0, (a, s) => a + s.sponsor.monthlyIncome);
    final int alMes = h.datos['c'] ??= max((hoy * 1.6 / 50).round() * 50, _pago(0.2, 2000, 120000));
    return RandomEvent(
      'Tres años, un solo nombre',
      '$_kGigante te ofrece ${enDolares(alMes)} al mes durante tres años.\n'
          'A cambio, ninguna otra marca. Ni una pegatina.\nHoy, entre todas las tuyas, cobras ${enDolares(hoy)}.',
      'Firmar los tres años',
      'Quedarte con las tuyas',
      (_) {
        activeSponsors.clear();
        firmarMarca(_kGigante, 'La marca que viste a medio deporte.', alMes, 36);
        consecuencias.unicaMarca = (_kGigante, mesDeHoy + 36);
        gestoAnte(Mirada.comercial, 8);
        _sigue(h, 260, 60, {'fue': 0});
        return 'Tapas con cinta todo lo que no sea suyo. Las otras marcas se despiden por correo.\n${_deja(this, moral: 5)}';
      },
      (_) {
        gestoAnte(Mirada.comercial, 3);
        asi(Rasgo.lealtad, 3);
        _sigue(h, 90, 40, {'fue': 1});
        return 'La ferretería de tu barrio sigue en tu pantalón, más pequeña que nunca.\n${_deja(this, moral: 4)}';
      },
    );
  }

  _Escena _soloUnaDespues(Historia h, String el, int via) {
    final int alMes = h.datos['c'] ?? 2000;
    if (via == 1) {
      return RandomEvent(
        'El anuncio de otro',
        '$_kGigante ha firmado a un peleador peor que tú. Su cara ocupa un edificio entero.',
        'Pedirles otra reunión',
        'Hacerte una foto delante',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          if (_suerte(35) && _cabeOtraMarca) {
            firmarMarca('$_kGigante Lite', 'La línea barata de una marca cara.', max(100, alMes ~/ 3 ~/ 50 * 50), 12);
            return 'Te dan la línea barata. ${enDolares(max(100, alMes ~/ 3 ~/ 50 * 50))} al mes y ningún edificio.\n${_deja(this, moral: 1)}';
          }
          return 'La secretaria toma nota. En un papel que ya tenía cosas.\n${_deja(this, moral: -5)}';
        },
        (_) {
          gestoAnte(Mirada.aficion, 5);
          acabarHistoria(h, Desenlace.pasado);
          return 'Sales con el pantalón de la ferretería. Es la foto del mes.\n${_deja(this, seguidores: _fans(0.05), moral: 6)}';
        },
      );
    }
    if (!activeSponsors.any((s) => s.sponsor.name == _kGigante)) {
      consecuencias.unicaMarca = null;
      return _cerrar(h);
    }
    final int multa = min(max(0, money), alMes * 6);
    return RandomEvent(
      'Vales el doble',
      'Ha pasado año y medio y ahora otras marcas pagarían mucho más.\nSalir de $_kGigante cuesta ${enDolares(alMes * 6)}. Quedarse, callarse.',
      'Pagar y salir',
      'Cumplir lo firmado',
      (_) {
        activeSponsors.removeWhere((s) => s.sponsor.name == _kGigante);
        consecuencias.unicaMarca = null;
        gestoAnte(Mirada.comercial, -6);
        gestoAnte(Mirada.profesional, -5);
        acabarHistoria(h, Desenlace.pasado);
        return 'Desde hoy vuelve a sonar el teléfono, y tu pantalón vuelve a estar en blanco.\n${_deja(this, dinero: -multa, moral: 4)}';
      },
      (_) {
        gestoAnte(Mirada.profesional, 7);
        acabarHistoria(h, Desenlace.respeto);
        return 'Otro año y medio con el mismo nombre. Al menos paga.\n${_deja(this, disciplina: 1, moral: -3)}';
      },
    );
  }

  // ── EL ESCÁNDALO DE TU ENTRENADOR ─────────────────────────────────────────

  _Escena _escandalo(Historia h, String el) {
    _esDe(h, el);
    int culpable() => _suerte(consecuencias.deQue['duro'] == el ? 80 : 50) ? 1 : 0;
    return RandomEvent(
      'Lo que cuentan de $el',
      'Tres antiguos alumnos dicen que $el les obligaba a pelear lesionados.\nUno tenía diecisiete años. $el lo niega y no te mira al negarlo.',
      'Defenderle en público',
      'Apartarte de él',
      (_) {
        cambiarLealtad(el, 25);
        asi(Rasgo.lealtad, 8);
        gestoAnte(Mirada.medios, -6);
        _sigue(h, 45, 25, {'fue': 0, 'v': culpable()});
        return '«Le confío mi vida.» Es el titular en todas partes.\n${_deja(this, seguidores: -_fans(0.07), moral: -3)}';
      },
      (_) {
        final int c = culpable();
        dejasATuEntrenador();
        gestoAnte(Mirada.medios, 5);
        _sigue(h, 45, 25, {'fue': 1, 'v': c});
        return 'Se lo dices por teléfono. Al otro lado no hay nadie desde hace rato.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: -10)}';
      },
      optionC: 'Esperar a que se sepa la verdad',
      onOptionC: (_) {
        cambiarLealtad(el, -12);
        gestoAnte(Mirada.gimnasio, -5);
        asi(Rasgo.prudencia, 5);
        _sigue(h, 45, 25, {'fue': 2, 'v': culpable()});
        return 'Dices que esperarás. A unos les parece poco y a otros, demasiado.\n${_deja(this, moral: -5, ritmo: -8, meses: 4, porque: 'Un gimnasio en silencio')}';
      },
    );
  }

  _Escena _escandaloDespues(Historia h, String el, int via, bool v) {
    final bool sigue = entrenadorPrincipal?.nombre == el;
    if (via != 1 && !sigue) return _cerrar(h);
    if (v) {
      if (via == 1) {
        return RandomEvent(
          'Era verdad',
          'Hay un vídeo. Se oye a $el decirle a un crío que deje de llorar.\nLa comisión le retira la licencia para siempre.',
          'Llamar al chico',
          'No hablar nunca de ello',
          (_) {
            gestoAnte(Mirada.aficion, 7);
            asi(Rasgo.responsabilidad, 6);
            acabarHistoria(h, Desenlace.pasado);
            return 'Ahora tiene veinte años y trabaja en una frutería. Le invitas a tu próxima pelea.\n${_deja(this, moral: 8)}';
          },
          (_) {
            acabarHistoria(h, Desenlace.pasado);
            return 'Tú también viste cosas. Pequeñas. Las recuerdas todas.\n${_deja(this, moral: -6)}';
          },
        );
      }
      return RandomEvent(
        'Era verdad',
        'Hay un vídeo. Se oye a $el decirle a un crío que deje de llorar.\nLa comisión le retira la licencia para siempre: ya no puede entrenarte.',
        'Pedir perdón al chico',
        'Decir que no lo sabías',
        (_) {
          dejasATuEntrenador();
          gestoAnte(Mirada.aficion, via == 0 ? 3 : 6);
          asi(Rasgo.responsabilidad, 7);
          acabarHistoria(h, Desenlace.pasado);
          return 'Vas a su casa. Abre su madre.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: -8, seguidores: -_fans(via == 0 ? 0.05 : 0.01))}';
        },
        (_) {
          dejasATuEntrenador();
          gestoAnte(Mirada.aficion, via == 0 ? -14 : -5);
          final String marca = via == 0 ? quizaSeVaUnaMarca(70) : '';
          acabarHistoria(h, Desenlace.pasado);
          return _y([
            'Es casi verdad. El casi lo ponen en letra grande.',
            marca,
            'Tu esquina se queda vacía: toca buscar a otro.',
            _deja(this, moral: -12, seguidores: -_fans(via == 0 ? 0.15 : 0.05)),
          ]);
        },
      );
    }
    if (via == 1) {
      final bool puede = tecnicos.porNombre(el) != null;
      return RandomEvent(
        'Se lo habían inventado',
        'Los tres alumnos lo han reconocido ante el juez. Querían dinero.\n$el recoge sus cosas de un almacén. Tu foto está en una caja.',
        puede ? 'Pedirle que vuelva' : 'Ir a pedirle perdón',
        'Escribirle una carta',
        (_) {
          asi(Rasgo.humildad, 6);
          if (puede && _suerte(55)) {
            vuelveTuEntrenador(el);
            acabarHistoria(h, Desenlace.amistad);
            return 'Te hace esperar en la puerta. Luego te da las manoplas: vuelve contigo.\n${_deja(this, moral: 12)}';
          }
          acabarHistoria(h, Desenlace.distancia);
          return '«Te lo habría perdonado todo menos que no me preguntaras.»\n${_deja(this, moral: -10)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Cinco borradores. Mandas el más corto. No hay respuesta.\n${_deja(this, moral: -5)}';
        },
      );
    }
    dejarDeNotar('Un gimnasio en silencio');
    return RandomEvent(
      'Se lo habían inventado',
      'Los tres alumnos lo han reconocido ante el juez. Querían dinero.\n${via == 0 ? '$el te abraza delante de todos y no puede hablar.' : '$el vuelve al trabajo. No te pregunta por qué esperaste.'}',
      via == 0 ? 'Contar lo que se sufrió' : 'Decirle que lo sientes',
      'Volver a entrenar',
      (_) {
        cambiarLealtad(el, via == 0 ? 10 : 14);
        gestoAnte(Mirada.medios, 5);
        acabarHistoria(h, Desenlace.amistad);
        return '${via == 0 ? 'Quienes te insultaron borran los mensajes.' : 'Asiente. Eso lo arregla a medias.'}\n${_deja(this, seguidores: via == 0 ? _fans(0.1) : 0, moral: 9)}';
      },
      (_) {
        cambiarLealtad(el, via == 0 ? 15 : -10);
        acabarHistoria(h, via == 0 ? Desenlace.amistad : Desenlace.distancia);
        return via == 0
            ? 'Nunca te ha entrenado nadie con tantas ganas.\n${_deja(this, ritmo: 16, meses: 8, porque: 'Un entrenador que te debe una')}'
            : 'Te corrige como a cualquiera. Antes no eras cualquiera.\n${_deja(this, moral: -5)}';
      },
    );
  }

  // ── UN TALENTO AJENO ──────────────────────────────────────────────────────

  _Escena _talento(Historia h, Fighter f) => RandomEvent(
        'Un chaval de otro gimnasio',
        '${f.name} tiene ${f.age} años y las manos rotas de pegarle a un neumático.\nNunca has visto a nadie moverse así. Es de tu peso.',
        'Ayudarle tú, por tu cuenta',
        'No decir nada a nadie',
        (_) {
          _aprende(f, techo: 6, habilidades: 4);
          _gesto(h, TipoDeHecho.ayuda);
          asi(Rasgo.generosidad, 7);
          gestoAnte(Mirada.historia, 4);
          _sigue(h, 260, 120, {'fue': 0});
          return 'Dos tardes por semana, en un parque. No le cuentas a nadie lo que ves.\n${_deja(this, moral: 7, ritmo: -5, meses: 6, porque: 'Las tardes en el parque')}';
        },
        (_) {
          asi(Rasgo.competitividad, 4);
          _sigue(h, 260, 120, {'fue': 1});
          return 'Te vas antes de que te vea. El neumático sigue sonando.\n${_deja(this, moral: -2, disciplina: 1)}';
        },
        optionC: 'Traerle a tu gimnasio',
        onOptionC: (_) {
          _aprende(f, techo: 4, habilidades: 3);
          vuelveAlGimnasio(f);
          _gesto(h, TipoDeHecho.ayuda);
          gestoAnte(Mirada.gimnasio, 8);
          _sigue(h, 150, 60, {'fue': 2});
          return 'Desde hoy entrena contigo. En dos semanas ya le miran más que a ti.\n${_deja(this, moral: 3)}';
        },
      );

  _Escena _talentoDespues(Historia h, Fighter f, int via) {
    final String el = f.name;
    if (via == 0) {
      _aprende(f);
      return RandomEvent(
        'Ya no necesita el parque',
        '$el va ${f.wins}-${f.losses}. Le han preguntado de quién aprendió y ha dicho tu nombre.\nTambién le han preguntado si pelearía contigo.',
        'Decir que sería un honor',
        'Decir que no pelearás con él',
        (_) {
          calentar(el, 5);
          gestoAnte(Mirada.historia, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Se ríe. Los dos sabéis que algún día puede pasar.\n${_deja(this, seguidores: _fans(0.05), moral: 5)}';
        },
        (_) {
          asi(Rasgo.lealtad, 6);
          gestoAnte(Mirada.promotores, -4);
          consecuencias.nuncaContra.add(idDe(f));
          acabarHistoria(h, Desenlace.amistad);
          return 'Te manda una foto del neumático. Ahora lo usa otro crío.\n${_deja(this, moral: 10, promotora: -4)}';
        },
      );
    }
    if (via == 2) {
      if (!companeros.contains(el)) return _cerrar(h);
      return RandomEvent(
        'Quiere tu taquilla',
        '$el llega el primero y se va el último. Hoy ha dejado sus cosas en tu taquilla.\nDice que creía que ya no la usabas.',
        'Dejársela',
        'Sacarle las cosas al pasillo',
        (_) {
          _aprende(f, techo: 1);
          gestoAnte(Mirada.gimnasio, 6);
          asi(Rasgo.humildad, 6);
          acabarHistoria(h, Desenlace.amistad);
          return 'La de al lado cierra igual de bien.\n${_deja(this, moral: -3, iq: 1)}';
        },
        (_) {
          calentar(el, 18);
          asi(Rasgo.ego, 5);
          acabarHistoria(h, Desenlace.distancia);
          return 'Las recoge sin decir nada. Esa tarde entrena como si fuera la final.\n${_deja(this, moral: 4, ritmo: 11, meses: 6, porque: 'Defender tu taquilla')}';
        },
      );
    }
    _aprende(f, techo: 2, habilidades: 2);
    return RandomEvent(
      'El del neumático',
      '$el sale en la tele. «Un día vino a verme alguien famoso y se fue sin hablar.»\nNo dice quién. Lo describe muy bien.',
      'Escribirle',
      'Cambiar de canal',
      (_) {
        _gesto(h, TipoDeHecho.contacto);
        acabarHistoria(h, Desenlace.respeto);
        return '«Sabía que eras tú. Aprendí el doble por si volvías.»\n${_deja(this, moral: 5)}';
      },
      (_) {
        calentar(el, 12);
        acabarHistoria(h, Desenlace.distancia);
        return 'En los otros canales también sale.\n${_deja(this, moral: -5, disciplina: 1)}';
      },
    );
  }

  // ── LA PELEA AL OTRO LADO DEL MUNDO ───────────────────────────────────────

  _Escena _lejosDeCasa(Historia h, Fighter f) {
    if (!_puedesPelear) return _cerrar(h);
    final Sede s = sedeLejana();
    return RandomEvent(
      'Dos días de avión',
      'Tu promotora quiere llenar un estadio en ${s.ciudad}. Pagan un 60 % más.\n'
          'El rival es ${f.name}. Allí comerás a la hora de dormir y pelearás a la de desayunar.',
      'Ir',
      'Pelear más cerca',
      (_) {
        firmarPelea(f, avances: 22, por: 1.6, sede: s);
        gestoAnte(Mirada.promotores, 5);
        asi(Rasgo.adaptabilidad, 4);
        _sigueTrasPelear(h, {'fue': 0});
        return 'Pasaporte, vendas y una almohada propia. La pelea ya está firmada.\n${_deja(this, promotora: 8)}';
      },
      (_) {
        enfriarLasOfertas(18);
        _sigue(h, 40, 20, {'fue': 1});
        return 'Irá otro. Tu próxima llamada tardará un poco más.\n${_deja(this, promotora: -7, moral: 2)}';
      },
    );
  }

  _Escena _lejosDeCasaDespues(Historia h, String el, int via) {
    if (via == 1) {
      return RandomEvent(
        'Setenta mil personas',
        'Ves el estadio por la tele. Está lleno y tú estás en pijama.',
        'Pedir ir a la próxima',
        'Apagar y dormir',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Te apuntan en una lista. La lista existe, lo has visto.\n${_deja(this, promotora: 6)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Mañana entrenas a las ocho, a tu hora y con los tuyos.\n${_deja(this, fatiga: -6, moral: 4)}';
        },
      );
    }
    return _trasPelear(
      h,
      (gano, r) => RandomEvent(
        gano ? 'Cantan tu nombre con otro acento' : 'El vuelo más largo',
        gano ? 'No entiendes ni una palabra, pero están de pie.\nTe piden que te quedes una semana.' : 'Catorce horas sentado, con hielo en la cara.\nNadie de la fila se atreve a preguntarte.',
        gano ? 'Quedarte esa semana' : 'Ver la pelea en el avión',
        gano ? 'Volver a casa esta noche' : 'Dormir',
        (_) {
          if (gano) gestoAnte(Mirada.comercial, 6);
          acabarHistoria(h, Desenlace.respeto);
          return gano ? 'Vuelves con dos maletas más.\n${_deja(this, seguidores: _fans(0.18), fatiga: 8, moral: 8)}' : 'Cuatro veces. A la tercera ves dónde estaba.\n${_deja(this, iq: 1, moral: -4)}';
        },
        (_) {
          for (final c in casa.estan.take(2)) {
            c.acercar(gano ? 6 : 3);
          }
          acabarHistoria(h, Desenlace.respeto);
          return gano ? 'Alguien te espera despierto.\n${_deja(this, moral: 11)}' : 'Aterrizas sin saber qué día es.\n${_deja(this, fatiga: -8, moral: 3)}';
        },
      ),
    );
  }

  // ── TU ANTIGUO RIVAL PIDE AYUDA ───────────────────────────────────────────

  _Escena _antiguo(Historia h, Fighter f) {
    final int pide = h.datos['c'] ??= min(money ~/ 3, _pago(0.25, 1500, 60000)) ~/ 50 * 50;
    return RandomEvent(
      'Viene a verte ${f.name}',
      'Peleasteis y no os habéis vuelto a hablar. Ahora está en tu puerta, con la misma chaqueta que entonces.\n«Debo ${enDolares(pide)}. No tengo a quién pedírselo.»',
      'Dárselo',
      'Cerrar la puerta',
      (_) {
        _gesto(h, TipoDeHecho.ayuda);
        asi(Rasgo.generosidad, 7);
        calentar(f.name, -40);
        _sigue(h, 130, 60, {'fue': 0, 'v': _suerte((40 + (personalidad(h.quien)[Rasgo.responsabilidad] - 50) * 0.8).clamp(10, 85)) ? 1 : 0});
        return 'No lo cuenta. Se lo mete en la chaqueta y se le olvida despedirse.\n${_deja(this, dinero: -pide, moral: 4)}';
      },
      (_) {
        _gesto(h, TipoDeHecho.desplante);
        calentar(f.name, 30);
        if (!rivals.contains(f.name)) rivals.add(f.name);
        _sigue(h, 90, 60, {'fue': 1});
        return 'Se queda un rato al otro lado. Se le oye respirar.\n${_deja(this, moral: -7)}';
      },
      optionC: 'Darle trabajo en tu gimnasio',
      onOptionC: (_) {
        final int alMes = max(200, _pago(0.02, 200, 2500));
        vuelveAlGimnasio(f);
        pagarCadaMes('El sueldo de ${f.name}', -alMes, 12);
        calentar(f.name, -25);
        _gesto(h, TipoDeHecho.ayuda);
        gestoAnte(Mirada.gimnasio, -4);
        _sigue(h, 60, 40, {'fue': 2, 'v': _suerte(50) ? 1 : 0});
        return 'Empieza el lunes: ${enDolares(alMes)} al mes. Dos de los tuyos le deben un ojo morado.\n${_deja(this, moral: 2, ritmo: 7, meses: 8, porque: 'Entrenar con quien te conoce de verdad')}';
      },
    );
  }

  _Escena _antiguoDespues(Historia h, Fighter f, int via, bool v) {
    final String el = f.name;
    final int pide = h.datos['c'] ?? 2000;
    if (via == 0) {
      return v
          ? RandomEvent(
              'Un sobre por debajo de la puerta',
              'Está todo, y cincuenta de más. «Por los intereses», pone, con mala letra.\n$el vive ahora en otra ciudad.',
              'Llamarle',
              'Devolverle los cincuenta',
              (_) {
                acabarHistoria(h, Desenlace.amistad);
                dejarHuella('ayudaste', h.quien);
                return 'Dos horas al teléfono, hablando de aquella pelea. Cada uno cree que ganó.\n${_deja(this, dinero: pide + 50, moral: 10)}';
              },
              (_) {
                dejarHuella('ayudaste', h.quien);
                acabarHistoria(h, Desenlace.amistad);
                return 'Vuelven a los tres días. Con otros cincuenta.\n${_deja(this, dinero: pide, moral: 8)}';
              },
            )
          : RandomEvent(
              'La misma chaqueta',
              '$el vuelve a estar en tu puerta. No trae el dinero. Quiere más.\nEsta vez no te mira a los ojos.',
              'Darle la mitad, por última vez',
              'Decirle que no',
              (_) {
                acabarHistoria(h, Desenlace.pasado);
                return 'No hay tercera. Los dos lo sabéis.\n${_deja(this, dinero: -min(max(0, money), pide ~/ 2), moral: -3)}';
              },
              (_) {
                calentar(el, 12);
                acabarHistoria(h, Desenlace.distancia);
                return '«Pues entonces no haber empezado.»\n${_deja(this, moral: -8, disciplina: 1)}';
              },
            );
    }
    if (via == 1) {
      return RandomEvent(
        '$el cuenta lo de la puerta',
        '«Fui a pedir ayuda y me dejó en la calle.» Lo dice sin gritar, en un programa que ve todo el mundo.',
        'Llamarle y arreglarlo',
        'Contestar que no debes nada',
        (_) {
          calentar(el, -30);
          asi(Rasgo.humildad, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'Tarde y con cámaras, pero lo arreglas.\n${_deja(this, dinero: -min(max(0, money), pide), moral: 2, seguidores: -2000)}';
        },
        (_) {
          calentar(el, 25);
          gestoAnte(Mirada.aficion, -8);
          acabarHistoria(h, Desenlace.reavivada);
          return 'Es verdad. Y suena fatal.\n${_deja(this, seguidores: -_fans(0.08), moral: -4)}';
        },
      );
    }
    if (!companeros.contains(el)) {
      dejarDePagar('El sueldo de $el');
      return _cerrar(h);
    }
    return v
        ? RandomEvent(
            'El que mejor enseña',
            '$el sabe por qué perdió contra ti y se lo explica a los demás.\nLos críos hacen cola. Los que no le querían, también.',
            'Dejarle una clase para él',
            'Pedirle que te entrene a ti',
            (_) {
              gestoAnte(Mirada.gimnasio, 9);
              dejarHuella('ayudaste', h.quien);
              acabarHistoria(h, Desenlace.amistad);
              return 'Los jueves, a las seis. Pone su nombre en la pizarra y lo repasa dos veces.\n${_deja(this, moral: 11)}';
            },
            (_) {
              dejarHuella('ayudaste', h.quien);
              acabarHistoria(h, Desenlace.amistad);
              return 'Te enseña a ganarte. Es muy incómodo.\n${_deja(this, iq: 2, fatiga: 5)}';
            },
          )
        : RandomEvent(
            'Los tuyos o $el',
            'Ha habido una pelea en el vestuario, y no de entrenar.\nTres de los tuyos te esperan en la puerta: o se va él o se van ellos.',
            'Despedirle',
            'Que se vayan ellos',
            (_) {
              dejarDePagar('El sueldo de $el');
              seVaDelGimnasio(f, 60);
              calentar(el, 35);
              acabarHistoria(h, Desenlace.distancia);
              return 'Se lleva la chaqueta y nada más. «Ya sabía yo.»\n${_deja(this, moral: -8)}';
            },
            (_) {
              seVaMedioGimnasio(18, salvo: el);
              gestoAnte(Mirada.gimnasio, -12);
              acabarHistoria(h, Desenlace.amistad);
              return 'Se van. Medio gimnasio, de golpe. $el barre lo que han dejado.\n${_deja(this, moral: -5, ritmo: -12, meses: 6, porque: 'Un gimnasio medio vacío')}';
            },
          );
  }

  // ── OTRA BANDERA ──────────────────────────────────────────────────────────

  _Escena _bandera(Historia h, String el) {
    final List<String> paises = [
      for (final p in const ['Francia', 'Emiratos', 'Reino Unido', 'EE.UU.', 'Polonia'])
        if (p != paisDelJugador && p != currentFighter.pais) p,
    ];
    final String guardado = consecuencias.deQue[h.tipo.name] ??= '$paisDelJugador>${paises[azarDeHistorias.nextInt(paises.length)]}';
    final String pais = guardado.split('>').last;
    final int alMes = h.datos['c'] ??= _pago(0.08, 500, 25000);
    return RandomEvent(
      'Otro himno',
      'Te ofrecen competir por otro país: $pais.\nHay papeles, casa y ${enDolares(alMes)} al mes durante dos años.\nTu bandera lleva en tu esquina desde el primer día. La cosió tu gente.',
      'Cambiar de bandera',
      'Seguir con la tuya',
      (_) {
        cambiarDePais(pais);
        pagarCadaMes('La federación de tu nuevo país', alMes, 24);
        gestoAnte(Mirada.aficion, -14);
        gestoAnte(Mirada.promotores, 6);
        for (final c in casa.estan) {
          if (c.papel.padres) c.acercar(-10);
        }
        ponerHito(TipoHito.vida, 'Compites por otro país: $pais');
        _sigue(h, 90, 40, {'fue': 0});
        return 'Te aprendes el himno en el avión. Desde hoy, tu público es el de allí.\n${_deja(this, seguidores: -_fans(0.22), promotora: 10, moral: -4)}';
      },
      (_) {
        gestoAnte(Mirada.aficion, 9);
        asi(Rasgo.lealtad, 6);
        _sigue(h, 90, 40, {'fue': 1});
        return 'Alguien lo filtra. Esa noche cuelgan tu bandera en un puente.\n${_deja(this, seguidores: _fans(0.06), moral: 7)}';
      },
    );
  }

  _Escena _banderaDespues(Historia h, String el, int via) {
    final List<String> l = (consecuencias.deQue[h.tipo.name] ?? '').split('>');
    if (l.length != 2) return _cerrar(h);
    if (via == 1) {
      return RandomEvent(
        'El puente',
        'La bandera sigue allí, rota por el viento. Alguien ha escrito debajo: «El dinero no lo compra todo».\nA ti este mes te vendría bien.',
        'Coserla',
        'Pedir ayuda a tu federación',
        (_) {
          gestoAnte(Mirada.aficion, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Subes de noche, con hilo y una linterna. Te graban, claro.\n${_deja(this, seguidores: _fans(0.05), moral: 6)}';
        },
        (_) {
          final int dan = _pago(0.04, 200, 5000);
          acabarHistoria(h, Desenlace.pasado);
          return 'Una beca pequeña y una foto grande.\n${_deja(this, dinero: dan, moral: 1)}';
        },
      );
    }
    return RandomEvent(
      'Pitos en tu ciudad',
      'Has vuelto unos días. En el mercado, el señor de la fruta no te ha mirado.\nEn ${l[1]} te paran para darte las gracias.',
      'Volver a tu bandera',
      'Aguantar',
      (_) {
        cambiarDePais(l[0]);
        dejarDePagar('La federación de tu nuevo país');
        gestoAnte(Mirada.aficion, 4);
        gestoAnte(Mirada.profesional, -8);
        acabarHistoria(h, Desenlace.pasado);
        return 'Devuelves una parte. Ahora no te aplauden en ninguno de los dos sitios.\n${_deja(this, dinero: -min(max(0, money), (h.datos['c'] ?? 500) * 4), seguidores: -_fans(0.05), promotora: -8, moral: 5)}';
      },
      (_) {
        asi(Rasgo.tolerancia, 6);
        dejarHuella('bandera');
        acabarHistoria(h, Desenlace.respeto);
        return 'El segundo himno ya te lo sabes sin leer.\n${_deja(this, seguidores: _fans(0.08), moral: -6)}';
      },
    );
  }

  // ── LA DECISIÓN DE TU VIDA ────────────────────────────────────────────────

  _Escena _tuDecision(Historia h, String el) {
    final bool monta = playerGym == null && money >= Manager.playerGymBuildCost && consecuencias.fuera == null;
    final Fighter? ultimo = !_puedesPelear || currentFighter.rank == 0
        ? null
        : [
            for (final x in getLeagueRanking(currentLeague!))
              if (x.weightClass == currentFighter.weightClass && x.rank != 0 && x.name != currentFighter.name && !companeros.contains(x.name))
                if (delMundo(x.name) case final Fighter y) y,
          ].firstOrNull;
    return RandomEvent(
      'Tus manos por la mañana',
      'Tardas diez minutos en poder cerrarlas. ${currentFighter.age} años.\n'
          '$el te pregunta qué vas a hacer. No habla de hoy.',
      'Seguir peleando',
      monta ? 'Retirarte y abrir tu gimnasio' : 'Retirarte',
      (_) {
        asi(Rasgo.perseverancia, 7);
        _sigue(h, 170, 40, {'fue': 0});
        return _y(['Agua caliente, vendas y otra vez al tatami.', pelearPeor(1, 14, 'Los años'), _deja(this, moral: 8, disciplina: 2)]);
      },
      (_) {
        acabarHistoria(h, Desenlace.pasado);
        if (monta) buildPlayerGym('Gimnasio ${apellidoDe(currentFighter.name)}');
        retire(monta ? 'Colgó las guantillas en la pared de su propio gimnasio.' : 'Una mañana tardó diez minutos en cerrar las manos y supo que ya estaba.', voluntaria: true);
        return monta ? 'Clavas un clavo en la pared vacía y cuelgas las guantillas. El primer alumno llega a las cinco.' : 'Las abres. Las cierras. Ya no hace falta más.';
      },
      optionC: ultimo == null ? null : 'Una última pelea',
      onOptionC: ultimo == null
          ? null
          : (_) {
              firmarPelea(ultimo, avances: 26, por: 1.5);
              gestoAnte(Mirada.historia, 8);
              _sigueTrasPelear(h, {'fue': 1});
              return 'Lo anuncias tú. Las entradas se acaban en una hora: ${ultimo.name}, y después nada.\n${_deja(this, seguidores: _fans(0.15), moral: 12)}';
            },
    );
  }

  _Escena _tuDecisionDespues(Historia h, String el, int via) {
    if (via == 0) {
      return RandomEvent(
        'Quince minutos',
        'Ahora tardas quince. Un chaval te ha pedido una foto «para mi padre».\n$el ya no pregunta.',
        'Dejarlo aquí',
        'Hasta que alguien te eche',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          retire('Lo dejó un día cualquiera, sin avisar a nadie.', voluntaria: true);
          return 'Te cambias despacio y apagas tú la luz.';
        },
        (_) {
          asi(Rasgo.ego, 5);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Pues que venga.', pelearPeor(2, 24, 'Los años'), _deja(this, moral: 10, disciplina: 1)]);
        },
      );
    }
    return _trasPelear(
      h,
      (gano, r) => RandomEvent(
        'Las guantillas en la lona',
        '${gano ? 'Has ganado.' : 'Has perdido.'}\nEl pabellón entero está de pie y nadie se va.\nDijiste que era la última. Alguien te acerca el micrófono.',
        'Cumplir tu palabra',
        'Decir que te queda una más',
        (_) {
          gestoAnte(Mirada.historia, 14);
          acabarHistoria(h, Desenlace.amistad);
          retire(gano ? 'Ganó la última y dejó las guantillas en la lona.' : 'Perdió la última y el pabellón le aplaudió diez minutos.', voluntaria: true);
          return 'No dices nada. Te las quitas y las dejas en el centro.';
        },
        (_) {
          gestoAnte(Mirada.historia, -12);
          gestoAnte(Mirada.aficion, -7);
          asi(Rasgo.ego, 7);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Aplauden, pero menos.', pelearPeor(2, 18, 'Los años'), _deja(this, moral: 5, seguidores: -_fans(0.08))]);
        },
      ),
    );
  }
}
