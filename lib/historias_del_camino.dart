// Más decisiones que te hacen mejor o peor, con las reglas de
// lib/historias_del_oficio.dart: la calle, el trabajo, los estudios, quien te
// enseñó, un perro. Casi todas pasan una sola vez en la carrera, para que cada
// una sea distinta. Quién encaja, en `_candidatoDelOficio`.
//
// Una frase por línea. (test/historias_del_oficio_test.dart)
part of 'historias_escenas.dart';

extension EscenasDelCamino on Manager {
  _Escena _escenaDelCamino(Historia h, String el) {
    final bool ya = h.etapa != Etapa.encuentro;
    final bool si = h.datos['fue'] == 1;
    final Cercano? c = cercano(h.quien);
    final Fighter? f = persona(h.quien);
    if (h.tipo.deCasa ? c == null || !c.esta : f == null || delMundo(f.name) == null) return _cerrar(h);
    // Quien ya no entrena contigo no puede seguir esta historia, ni quien vas a
    // tener delante en la jaula.
    if (ya && h.tipo.entreCompaneros && !esCompanero(el)) return _cerrar(h);
    if (!h.tipo.deCasa && scheduledFight?.opponent.name == el) return _cerrar(h);
    return switch (h.tipo) {
      TipoDeHistoria.dosVoces => _dosVoces(h, el, ya, si),
      TipoDeHistoria.elProdigio => _prodigio(h, f!, ya, si),
      TipoDeHistoria.losNumeros => _numeros(h, el, ya, si),
      TipoDeHistoria.pesoPeligroso => _pesoPeligroso(h, f!, ya, si),
      TipoDeHistoria.capitan => _capitan(h, el, ya, si),
      TipoDeHistoria.deBlanco => _deBlanco(h, el, ya, si),
      TipoDeHistoria.nueveHoras => _nueveHoras(h, el, ya, si),
      TipoDeHistoria.victoriaFacil => _victoriaFacil(h, el),
      TipoDeHistoria.clasesDeNoche => _clasesDeNoche(h, el, ya, si),
      TipoDeHistoria.laMano => _laMano(h, el, ya, si),
      TipoDeHistoria.teHanGrabado => _teHanGrabado(h, f!, ya, si),
      TipoDeHistoria.ultimoCampamento => _ultimoCampamento(h, f!, ya, si),
      TipoDeHistoria.puertaCerrada => _puertaCerrada(h, el),
      TipoDeHistoria.directos => _directos(h, c!, ya, si),
      TipoDeHistoria.contratoFijo => _contratoFijo(h, c!, ya, si),
      TipoDeHistoria.fiebre => _fiebre(h, c!, ya, si),
      TipoDeHistoria.suegros => _suegros(h, c!, ya, si),
      TipoDeHistoria.telefono => _telefono(h, c!, ya, si),
      TipoDeHistoria.unPerro => _unPerro(h, c!, ya, si),
      TipoDeHistoria.laParte => _laParte(h, c!, ya, si),
      TipoDeHistoria.aLaSombra => _aLaSombra(h, c!, ya, si),
      TipoDeHistoria.enLaCalle => _enLaCalle(h, c!, ya, si),
      TipoDeHistoria.noMira => _noMira(h, c!, ya, si),
      TipoDeHistoria.seLeOlvida => _seLeOlvida(h, c!, ya, si),
      TipoDeHistoria.estudios => _estudios(h, c!, ya, si),
      TipoDeHistoria.alGramo => _alGramo(h, c!, ya, si),
      _ => _cerrar(h),
    };
  }

  void _enCasa(int n) {
    if (vida.conPareja) vida.tension = (vida.tension + n).clamp(0, 100);
  }

  // ── EN EL GIMNASIO ────────────────────────────────────────────────────────

  _Escena _dosVoces(Historia h, String el, bool ya, bool si) {
    final String? t = entrenadorPrincipal?.nombre;
    if (t == null || (ya && consecuencias.deQue[h.tipo.name] != t)) return _cerrar(h);
    if (!ya) {
      _esDe(h, t);
      return RandomEvent(
        'Dos voces en tu esquina',
        '$t te quiere a distancia. $el, que te ve todos los días, dice que así no llegarás arriba.\nHoy se han gritado delante de ti.',
        'Hacer caso a tu entrenador',
        'Hacer caso a $el',
        (_) {
          cambiarLealtad(t, 12);
          _sigue(h, 60, 20, {'fue': 1});
          return '$t asiente. $el recoge sus cosas sin prisa.\n${_deja(this, moral: 2, ritmo: -6, meses: 5, porque: 'Hacer lo de siempre')}';
        },
        (_) {
          cambiarLealtad(t, -18);
          _gesto(h, TipoDeHecho.respeto);
          _sigue(h, 60, 20, {'fue': 0});
          return 'Empezáis ese mismo día. $t mira desde la puerta.\n'
              '${_deja(this, fatiga: 6, ritmo: 15, meses: 6, porque: 'Escuchar a quien te ve todos los días')}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Lo que decía $el',
        'El vídeo de tu último entrenamiento le da la razón a $el.\n$t también lo ha visto.',
        'Decirlo en voz alta',
        'Dejarlo estar',
        (_) {
          cambiarLealtad(t, -5);
          gestoAnte(Mirada.gimnasio, 5);
          acabarHistoria(h, Desenlace.respeto);
          return '$t se quita la gorra. «Pues lo cambiamos», dice.\n${_deja(this, iq: 1, moral: 3)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Los tres lo sabéis. Nadie lo dice.\n${_deja(this, moral: -4, techo: -1, porque: 'Callar un error que veíais todos')}';
        },
      );
    }
    return RandomEvent(
      'Tu entrenador ya no te corrige',
      '$t lleva dos semanas diciéndote que todo está bien.\nEs lo peor que te ha dicho nunca.',
      'Pedirle que vuelva a gritarte',
      'Seguir a tu manera',
      (_) {
        cambiarLealtad(t, 18);
        asi(Rasgo.humildad, 4);
        acabarHistoria(h, Desenlace.respeto);
        return 'Tarda tres segundos en empezar.\n${_deja(this, moral: 5, disciplina: 1)}';
      },
      (_) {
        cambiarLealtad(t, -14);
        asi(Rasgo.ego, 5);
        acabarHistoria(h, Desenlace.distancia);
        return 'El silencio se queda a vivir en tu esquina.\n${_deja(this, moral: -2, techo: -1, porque: 'Quedarte sin quien te corrija')}';
      },
    );
  }

  _Escena _prodigio(Historia h, Fighter f, bool ya, bool si) {
    final String el = f.name;
    if (!ya) {
      return RandomEvent(
        'Te tumba un crío',
        '$el tiene ${f.age} años y hoy te ha tumbado dos veces.\nAl acabar te pide que le enseñes lo que sabes.',
        'Enseñárselo todo',
        'Decirle que aún le falta mucho',
        (_) {
          f
            ..potentialCap = min(97, f.potentialCap + 3)
            ..fightIq = min(99, f.fightIq + 3);
          asi(Rasgo.generosidad, 5);
          _gesto(h, TipoDeHecho.ayuda);
          _sigue(h, 170, 40, {'fue': 1});
          return 'Al explicarlo descubres cosas que hacías sin saber por qué.\n'
              '${_deja(this, ritmo: 10, meses: 6, porque: 'Enseñar lo que sabes')}';
        },
        (_) {
          asi(Rasgo.ego, 4);
          _gesto(h, TipoDeHecho.desplante);
          _sigue(h, 170, 40, {'fue': 0});
          return 'Esa noche te quedas una hora más que nadie.\n${_deja(this, fatiga: 10, moral: -3, pegada: 1, disciplina: 1)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        '$el ya no es un crío',
        'Hoy le ves venir y no te da tiempo.\nTe pregunta si haríais asaltos todos los días.',
        'Todos los días',
        'Que vuele por su cuenta',
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'Pierdes uno de cada dos. No te pasaba desde hacía años.\n'
              '${_deja(this, fatiga: 10, moral: -3, techo: 1, porque: 'Perder asaltos contra quien enseñaste')}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'Te da un abrazo de los que cortan la respiración.\n${_deja(this, moral: 9)}';
        },
      );
    }
    return RandomEvent(
      'Aprendió en otro sitio',
      '$el se va a otro gimnasio y sale en todas las listas de promesas.\nLe preguntan por ti: «Me enseñó lo que no hay que hacer».',
      'Felicitarle',
      'Contestarle en público',
      (_) {
        seVaDelGimnasio(f, 48);
        asi(Rasgo.humildad, 5);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        return 'Contesta al día siguiente: «Eso no me lo esperaba».\n${_deja(this, moral: -2, iq: 1)}';
      },
      (_) {
        seVaDelGimnasio(f, 48);
        calentar(el, 25);
        acabarHistoria(h, Desenlace.reavivada);
        return 'La gente ya ha hecho el cartel de esa pelea.\n${_deja(this, seguidores: 8000, moral: 2)}';
      },
    );
  }

  _Escena _numeros(Historia h, String el, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Una de cada nueve',
        '$el conoce a una analista que cuenta cada golpe.\nTu favorito llega una de cada nueve veces. Las otras ocho te deja abierto.',
        'Dejar de tirarlo',
        'Es el que levanta a la gente',
        (_) {
          asi(Rasgo.adaptabilidad, 5);
          _sigue(h, 90, 30, {'fue': 1});
          return 'Cuesta más que dejar de morderse las uñas.\n${_deja(this, pegada: -1, iq: 1, ritmo: 10, meses: 5, porque: 'Pelear con cabeza')}';
        },
        (_) {
          asi(Rasgo.autoconfianza, 4);
          _sigue(h, 90, 30, {'fue': 0});
          return 'La analista cierra el ordenador. «Suerte con la novena.»\n${_deja(this, pegada: 1, seguidores: 5000, moral: 4)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Ahora aburres',
        'Aciertas más y te aciertan menos.\nLos comentarios dicen que ya no eres tú.',
        'Seguir así',
        'Soltarte de vez en cuando',
        (_) {
          gestoAnte(Mirada.aficion, -4);
          acabarHistoria(h, Desenlace.respeto);
          return 'Nadie hace carteles con un buen porcentaje.\n${_deja(this, seguidores: -5000, techo: 1, porque: 'Pelear mejor que bonito')}';
        },
        (_) {
          gestoAnte(Mirada.aficion, 5);
          acabarHistoria(h, Desenlace.pasado);
          return 'Una locura por asalto. Ni una más, ni una menos.\n${_deja(this, seguidores: 5000, moral: 5)}';
        },
      );
    }
    return RandomEvent(
      'La novena',
      'Hoy, entrenando, ha llegado. $el lo ha grabado y lo ha visto medio mundo.\nLa analista te manda las otras ocho.',
      'Mirar las otras ocho',
      'Enmarcar la que llegó',
      (_) {
        acabarHistoria(h, Desenlace.respeto);
        return 'En la sexta apartas la vista.\n${_deja(this, iq: 1, moral: -3, ritmo: 8, meses: 4, porque: 'Mirar lo que no sale en los resúmenes')}';
      },
      (_) {
        asi(Rasgo.ego, 4);
        acabarHistoria(h, Desenlace.pasado);
        return 'Queda bien encima del sofá.\n${_deja(this, seguidores: 10000, moral: 5, techo: -1, porque: 'Creerte tus propios resúmenes')}';
      },
    );
  }

  _Escena _pesoPeligroso(Historia h, Fighter f, bool ya, bool si) {
    final String el = f.name;
    if (!ya) {
      return RandomEvent(
        'El pestillo echado',
        '$el lleva dos horas sudando encerrado en el vestuario.\nLe faltan cuatro kilos y te pide que no llames a nadie.',
        'Llamar al médico',
        'Ayudarle a dar el peso',
        (_) {
          f.morale = (f.morale - 20).clamp(0, 100);
          asi(Rasgo.responsabilidad, 6);
          _sigue(h, 14, 8, {'fue': 1});
          return 'Se lo llevan con un gotero. Te mira como si le hubieras robado.\n${_deja(this, moral: -5)}';
        },
        (_) {
          f.chin = max(40, f.chin - 2);
          asi(Rasgo.lealtad, 3);
          _gesto(h, TipoDeHecho.ayuda);
          _sigue(h, 14, 8, {'fue': 0});
          return 'Tapáis las rendijas con toallas. A las seis, da el peso.\n${_deja(this, fatiga: 8)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        '$el entrena de espaldas a ti',
        'Se quedó sin pelea y sin bolsa.\nEl médico te lo dijo solo a ti: una hora más y no lo cuenta.',
        'Decírselo',
        'Dejar que te odie un tiempo',
        (_) {
          final bool bien = _suerte(40 + personalidad(h.quien)[Rasgo.tolerancia] ~/ 2);
          if (bien) _gesto(h, TipoDeHecho.respeto);
          gestoAnte(Mirada.gimnasio, 4);
          acabarHistoria(h, bien ? Desenlace.amistad : Desenlace.distancia);
          return bien
              ? 'Se queda callado. Luego te pide que te pongas el casco.\n${_deja(this, moral: 7)}'
              : '«Era mi hora, no la tuya.»\n${_deja(this, moral: -5)}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'A los demás sí se lo ha contado el médico.\n${_deja(this, moral: -3, disciplina: 1)}';
        },
      );
    }
    return RandomEvent(
      'Un minuto entero',
      'A $el le tumban haciendo asaltos, por nada.\nTarda un minuto entero en acordarse de tu nombre.',
      'Contar lo del vestuario',
      'Pensar que fue decisión suya',
      (_) {
        asi(Rasgo.responsabilidad, 5);
        gestoAnte(Mirada.gimnasio, -3);
        acabarHistoria(h, Desenlace.respeto);
        return 'En el gimnasio cambian las normas: nadie se pesa a solas. Tú tampoco.\n${_deja(this, moral: -6, disciplina: 2)}';
      },
      (_) {
        asi(Rasgo.responsabilidad, -6);
        gestoAnte(Mirada.gimnasio, -6);
        acabarHistoria(h, Desenlace.pasado);
        return 'Te lo repites varias veces. Hace falta.\n${_deja(this, moral: -8)}';
      },
    );
  }

  _Escena _capitan(Historia h, String el, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Quieren que mandes tú',
        'Horarios, normas y broncas: la gente del gimnasio te quiere al frente.\n$el ha sido el primero en levantar la mano.',
        'Aceptar',
        'Decir que a ti se te da pelear',
        (_) {
          gestoAnte(Mirada.gimnasio, 9);
          asi(Rasgo.responsabilidad, 5);
          _sigue(h, 70, 20, {'fue': 1});
          return 'Ese día eres la última persona en irse. Y los siguientes.\n'
              '${_deja(this, moral: 5, disciplina: 2, ritmo: -8, meses: 8, porque: 'Mandar en el gimnasio')}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, -5);
          _sigue(h, 70, 20, {'fue': 0});
          return 'Lo entienden. Alguno, menos.\n${_deja(this, ritmo: 6, meses: 5, porque: 'Pensar solo en lo tuyo')}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'La quinta vez que llega tarde',
        '$el entra con el entrenamiento a medias. Es tu amigo.\nLos demás esperan a ver qué haces.',
        'Castigarle como a todos',
        'Mirar para otro lado',
        (_) {
          gestoAnte(Mirada.gimnasio, 7);
          _gesto(h, TipoDeHecho.desplante);
          acabarHistoria(h, Desenlace.respeto);
          return 'Friega el tatami entero. Mañana será el primero en llegar.\n${_deja(this, moral: -2, disciplina: 2)}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, -9);
          acabarHistoria(h, Desenlace.amistad);
          return 'El viernes llegan tarde cuatro.\n${_deja(this, moral: -3, disciplina: -2)}';
        },
      );
    }
    return RandomEvent(
      'Manda $el',
      'Al final eligieron a $el.\nHoy llegas tarde, y a quien llega tarde le toca fregar.',
      'Fregar',
      'Decir que tú no friegas',
      (_) {
        gestoAnte(Mirada.gimnasio, 6);
        asi(Rasgo.humildad, 5);
        acabarHistoria(h, Desenlace.respeto);
        return 'Lo dejas como un espejo. $el te guiña un ojo.\n${_deja(this, fatiga: 4, moral: 3)}';
      },
      (_) {
        gestoAnte(Mirada.gimnasio, -10);
        asi(Rasgo.ego, 6);
        acabarHistoria(h, Desenlace.distancia);
        return 'Lo acaba fregando el más joven. Tardarán en olvidarlo.\n${_deja(this, moral: -2)}';
      },
    );
  }

  _Escena _deBlanco(Historia h, String el, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Un cinturón blanco',
        'Una maestra de setenta años acepta enseñarte, con una condición: empezar en la clase de los niños.\n'
            '$el se ríe hasta que ve que lo estás pensando.',
        'Ponerte el cinturón blanco',
        'Darle las gracias y seguir a lo tuyo',
        (_) {
          asi(Rasgo.humildad, 7);
          _sigue(h, 90, 20, {'fue': 1});
          return 'Te sacan dos cabezas de menos y te ganan casi todos.\n'
              '${_deja(this, moral: -3, lucha: 1, ritmo: -12, meses: 6, porque: 'Empezar otra vez por el suelo')}';
        },
        (_) {
          _sigue(h, 90, 20, {'fue': 0});
          return 'Ella sonríe. «Todos dicen eso la primera vez.»\n${_deja(this, moral: 2, pegada: 1)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'El examen',
        'Te examina delante de veinte niños y sus padres.\nUno te pregunta si eres famoso.',
        'Hacerlo lo mejor que sabes',
        'Dejar que te gane el más pequeño',
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return '«Ahora ya puedes empezar a aprender», dice la maestra.\n'
              '${_deja(this, lucha: 1, moral: 4, techo: 2, porque: 'Aprender desde el cinturón blanco')}';
        },
        (_) {
          gestoAnte(Mirada.aficion, 7);
          acabarHistoria(h, Desenlace.amistad);
          return 'Levanta los brazos como si fuera un campeonato. Para él lo es.\n${_deja(this, moral: 10, seguidores: 8000)}';
        },
      );
    }
    return RandomEvent(
      '$el fue en secreto',
      'Llevaba meses yendo a esa clase, con los niños.\nHoy te ha rendido tres veces seguidas.',
      'Pedirle que te lo enseñe',
      'Trabajar solo cómo no caer',
      (_) {
        asi(Rasgo.humildad, 4);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.amistad);
        return 'Se ata un cinturón blanco en la cabeza y empieza la clase.\n'
            '${_deja(this, lucha: 1, moral: 3, ritmo: 6, meses: 4, porque: 'Aprender de un compañero')}';
      },
      (_) {
        acabarHistoria(h, Desenlace.pasado);
        return 'Te caes menos. Eso no quiere decir que sepas qué hacer abajo.\n${_deja(this, fatiga: 9, cardio: 1)}';
      },
    );
  }

  _Escena _clasesDeNoche(Historia h, String el, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Clases a las nueve de la noche',
        'El dueño te ofrece las clases de la noche: ${enDolares(700)} al mes.\n'
            'Empiezan cuando tú ya no puedes con las piernas. $el las cogería sin pensarlo.',
        'Darlas tú',
        'Dejárselas a $el',
        (_) {
          pagarCadaMes('Clases de la noche', 700, 10);
          _sigue(h, 145, 10, {'fue': 1});
          return 'Doce personas que vienen de trabajar y quieren pegarle a algo.\n'
              '${_deja(this, fatiga: 6, iq: 1, ritmo: -12, meses: 10, porque: 'Dar clase cuando ya no puedes más')}';
        },
        (_) {
          _gesto(h, TipoDeHecho.ayuda);
          _sigue(h, 145, 10, {'fue': 0});
          return '$el te invita a desayunar con el primer sueldo.\n${_deja(this, moral: 3, ritmo: 6, meses: 5, porque: 'Descansar por las noches')}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Tu peor alumna',
        'En diez meses no ha aprendido a dar un paso sin tropezar.\nHoy trae una tarta. «Es la mejor hora de mi semana», te dice.',
        'Quedarte un rato más con ella',
        'Repartir la tarta',
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'Da el paso. Uno. Lo celebráis como un título.\n${_deja(this, moral: 10, fatiga: 4)}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'Tu nutricionista no se enterará nunca.\n${_deja(this, moral: 7, disciplina: -1)}';
        },
      );
    }
    return RandomEvent(
      'Lista de espera',
      'Las clases de $el están llenas y gana más con ellas que peleando.\nTe pregunta si echas algo de menos aquel dinero.',
      'Alegrarte por él',
      'Decirle que sí, un poco',
      (_) {
        gestoAnte(Mirada.gimnasio, 5);
        acabarHistoria(h, Desenlace.amistad);
        return 'Te guarda una plaza por si un día quieres enseñar.\n${_deja(this, moral: 6)}';
      },
      (_) {
        pagarCadaMes('Clases de la noche', 300, 8);
        acabarHistoria(h, Desenlace.respeto);
        return 'Te deja la de los sábados.\n${_deja(this, fatiga: 4, moral: 2)}';
      },
    );
  }

  static const String _kLaMano = 'Pelear con la mano tocada';

  _Escena _laMano(Historia h, String el, bool ya, bool si) {
    final int operar = h.datos['c'] ??= _pago(0.08, 1500, 30000);
    if (!ya) {
      return RandomEvent(
        'El puño no cierra',
        'Por las mañanas no puedes cerrar la mano derecha.\n'
            '$el dice que a él se le pasó sin hacer nada. La doctora quiere operar: ${enDolares(operar)} y dos meses parado.',
        'Operarte ahora',
        'Vendas y hielo',
        (_) {
          injuredWeeks = max(injuredWeeks, 30);
          asi(Rasgo.prudencia, 4);
          _sigue(h, 34, 8, {'fue': 1});
          return 'Dos meses aprendiendo a abrocharte los pantalones con la izquierda.\n${_anulaSiNoLlegas()}${_deja(this, dinero: -operar, moral: -4)}';
        },
        (_) {
          asi(Rasgo.impulsividad, 4);
          _sigue(h, 60, 30, {'fue': 0});
          return 'Duele al calentar y al enfriar. En medio, casi nada.\n${pelearPeor(2, 8, _kLaMano)}\n${_deja(this, moral: 2, fatiga: 4)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'La mano nueva',
        'Se abre y se cierra como si nada.\n$el te sujeta el saco. «Con cuidado», dice.',
        'Con cuidado',
        'Con todo',
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Cada día un poco más. A las tres semanas, $el se aparta.\n${_deja(this, pegada: 1, disciplina: 1)}';
        },
        (_) {
          final bool mal = _suerte(35);
          if (mal) currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.mano, InjurySeverity.leve));
          acabarHistoria(h, Desenlace.pasado);
          return mal
              ? 'Un pinchazo, y la cara de la doctora. Esa mano te avisará siempre que llueva.\n${_deja(this, moral: -6)}'
              : 'El saco se dobla. Se gira todo el gimnasio.\n${_deja(this, pegada: 2, moral: 6)}';
        },
      );
    }
    dejarDePelearPeor(_kLaMano);
    if ((h.datos['s'] ??= _suerte(55) ? 1 : 0) == 0) {
      return RandomEvent(
        'Se pasó sola',
        'Un día te das cuenta de que hace semanas que no piensas en la mano.',
        'Reconocerle a $el que tenía razón',
        'Ir a que la miren igualmente',
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.amistad);
          return 'Te lo va a recordar el resto de tu vida.\n${_deja(this, moral: 5)}';
        },
        (_) {
          asi(Rasgo.prudencia, 3);
          acabarHistoria(h, Desenlace.pasado);
          return 'Está bien. La doctora no se lo explica.\n${_deja(this, dinero: -300, moral: 2, disciplina: 1)}';
        },
      );
    }
    return RandomEvent(
      'Un martes cualquiera',
      'Tirando a un saco, sin fuerza, la mano se rompe del todo.\n$el es el primero en llegar con el hielo.',
      'Operarte, tarde',
      'Aprender a pegar con la otra',
      (_) {
        injuredWeeks = max(injuredWeeks, 40);
        acabarHistoria(h, Desenlace.respeto);
        return 'Ahora cuesta el doble y tarda más.\n${_anulaSiNoLlegas()}'
            '${_deja(this, dinero: -operar * 2, moral: -8, pegada: -1, techo: -1, porque: 'Operarte demasiado tarde')}';
      },
      (_) {
        currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.mano, InjurySeverity.moderada));
        asi(Rasgo.adaptabilidad, 5);
        acabarHistoria(h, Desenlace.pasado);
        return 'Meses pareciendo un principiante. Luego, un problema nuevo para los demás.\n'
            '${_deja(this, pegada: -2, iq: 1, ritmo: 8, meses: 5, porque: 'Aprender a pegar con la otra')}';
      },
    );
  }

  _Escena _teHanGrabado(Historia h, Fighter f, bool ya, bool si) {
    final String el = f.name;
    if (!ya) {
      return RandomEvent(
        'Te han grabado',
        '$el te tumba en un entrenamiento y alguien sube el vídeo.\nUn millón de personas en una tarde.',
        'Compartirlo tú, con un chiste',
        'Exigir que se borre',
        (_) {
          asi(Rasgo.humildad, 5);
          gestoAnte(Mirada.aficion, 8);
          _sigue(h, 25, 15, {'fue': 1});
          return '«Se busca suelo más blando.» Es lo más leído que has escrito nunca.\n${_deja(this, seguidores: 12000, moral: 3)}';
        },
        (_) {
          asi(Rasgo.ego, 4);
          gestoAnte(Mirada.gimnasio, -5);
          gestoAnte(Mirada.medios, -4);
          _sigue(h, 25, 15, {'fue': 0});
          return 'Lo borran. Ya hay doscientas copias.\n${_deja(this, moral: -6)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'En cada aeropuerto',
        'Ahora la gente te pide que te caigas para la foto.\n$el lo cuenta en las cenas como si fuera un cinturón.',
        'Caerte',
        'Decir que ya basta',
        (_) {
          gestoAnte(Mirada.aficion, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'Una abuela te ayuda a levantarte. Ese vídeo gusta más todavía.\n${_deja(this, seguidores: 6000, moral: 4)}';
        },
        (_) {
          asi(Rasgo.competitividad, 5);
          acabarHistoria(h, Desenlace.pasado);
          return 'La próxima vez que te vean en el suelo será trabajando.\n'
              '${_deja(this, disciplina: 2, ritmo: 8, meses: 4, porque: 'Que no te recuerden por una caída')}';
        },
      );
    }
    return RandomEvent(
      'Quien sujetaba el teléfono',
      'Fue $el quien lo grabó.\nDice que no lo subió. Solo lo mandó a dos personas.',
      'Pedirle el vídeo entero',
      'Que se busque otro gimnasio',
      (_) {
        acabarHistoria(h, Desenlace.respeto);
        return 'Lo veis juntos. Antes de caer bajas la mano izquierda. Siempre.\n${_deja(this, iq: 1, moral: -2)}';
      },
      (_) {
        seVaDelGimnasio(f, 36);
        gestoAnte(Mirada.gimnasio, -6);
        acabarHistoria(h, Desenlace.distancia);
        return 'Se va sin discutir. Los demás guardan el teléfono cuando entras.\n${_deja(this, moral: 1)}';
      },
    );
  }

  _Escena _ultimoCampamento(Historia h, Fighter f, bool ya, bool si) {
    final String el = f.name;
    if (!ya) {
      return RandomEvent(
        'Lo que le queda a $el',
        '$el tiene ${f.age} años y quiere prepararse contigo una vez más.\nYa no puede exigirte nada, y lo sabe.',
        'Hacerlo con él',
        'Decirle que necesitas a alguien más fuerte',
        (_) {
          _gesto(h, TipoDeHecho.ayuda);
          gestoAnte(Mirada.gimnasio, 7);
          _sigue(h, 45, 15, {'fue': 1});
          return 'Entre asalto y asalto te cuenta cómo se peleaba antes.\n'
              '${_deja(this, moral: 5, iq: 1, ritmo: -12, meses: 4, porque: 'El último campamento de un amigo')}';
        },
        (_) {
          _gesto(h, TipoDeHecho.desplante);
          gestoAnte(Mirada.gimnasio, -5);
          _sigue(h, 45, 15, {'fue': 0});
          return '«Yo le dije lo mismo a uno, hace veinte años», contesta.\n'
              '${_deja(this, moral: -5, ritmo: 10, meses: 4, porque: 'Entrenar solo con los más fuertes')}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Unas guantillas en tu taquilla',
        'Acabáis el campamento. $el ha dejado las suyas colgadas en tu puerta.\nEstán cosidas por cuatro sitios.',
        'Usarlas',
        'Guardarlas',
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'Se rompen a la tercera semana. Las vuelves a coser.\n${_deja(this, moral: 6, disciplina: 2)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'En una caja, con las primeras tuyas.\n${_deja(this, moral: 9)}';
        },
      );
    }
    return RandomEvent(
      'La foto del campamento',
      'Doce personas alrededor de $el, con los brazos cruzados.\nTú no estás.',
      'Ir a verle entrenar',
      'Mirarla otra vez',
      (_) {
        asi(Rasgo.humildad, 4);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        return 'Te tira unas manoplas sin decir nada. Tarde, pero entras en la foto.\n${_deja(this, moral: 5, fatiga: 5)}';
      },
      (_) {
        acabarHistoria(h, Desenlace.pasado);
        return 'Buscas en qué momento dejaste de salir en ellas.\n${_deja(this, moral: -7)}';
      },
    );
  }

  _Escena _puertaCerrada(Historia h, String el) => RandomEvent(
        'A puerta cerrada',
        '$el, que tiene el cinturón, está de paso y le falta alguien para hoy.\nSin cámaras y sin testigos.',
        'Ir a por todas',
        'Ir a aprender',
        (_) {
          asi(Rasgo.impulsividad, 5);
          if (_suerte(45)) {
            currentFighter.chin = max(40, currentFighter.chin - 1);
          injuredWeeks = max(injuredWeeks, 10);
            acabarHistoria(h, Desenlace.pasado);
            return 'Te despiertas mirando una lámpara. $el te sujeta la cabeza y pregunta qué día es.\nTres semanas sin entrenar.\n${_anulaSiNoLlegas()}${_deja(this, moral: -7, fatiga: 12)}';
          }
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.respeto);
          consecuencias.teConocen[h.quien] = mesDeHoy + 30;
          return 'Al acabar no dice nada. Le pide tu número a su entrenador.\n'
              'Si un día es de verdad, ya sabe cómo te mueves.\n'
              '${_deja(this, moral: 10, fatiga: 12, techo: 1, porque: 'Aguantarle a quien tiene el cinturón')}';
        },
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.respeto);
          consecuencias.teConocen[h.quien] = mesDeHoy + 30;
          return 'Preguntas más que pegas. Contesta a todo menos a una cosa.\n'
              'Si un día es de verdad, ya sabe cómo te mueves.\n'
              '${_deja(this, iq: 1, ritmo: 10, meses: 5, porque: 'Un día con quien tiene el cinturón')}';
        },
        optionC: 'Decir que hoy no puedes',
        onOptionC: (_) {
          asi(Rasgo.paciencia, 4);
          acabarHistoria(h, Desenlace.distancia);
          return 'Se encoge de hombros y llama a otro. No ha visto nada tuyo.\n'
              '${_deja(this, moral: -3, disciplina: 1)}';
        },
      );

  _Escena _nueveHoras(Historia h, String el, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Un coche para dos',
        'El aeropuerto está cerrado por la nieve y solo queda un coche de alquiler.\nLa otra persona que lo quiere es $el.',
        'Compartirlo',
        'Dormir en el aeropuerto',
        (_) {
          asi(Rasgo.tolerancia, 5);
          calentar(el, -25);
          _gesto(h, TipoDeHecho.respeto);
          _sigue(h, 50, 30, {'fue': 1});
          return 'Nueve horas. Las dos primeras, en silencio. Luego habláis de cada golpe de aquella noche.\n${_deja(this, iq: 1, fatiga: 5)}';
        },
        (_) {
          _sigue(h, 50, 30, {'fue': 0});
          return 'Tres asientos de plástico y una maleta de almohada.\n${_deja(this, fatiga: 12, moral: -2)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Lo que se dijo en el coche',
        '$el te contó que piensa dejarlo y que no sabe hacer otra cosa.\nHoy te llama un periodista que ha oído algo.',
        'No saber nada',
        'Contarlo',
        (_) {
          asi(Rasgo.lealtad, 5);
          _gesto(h, TipoDeHecho.ayuda);
          acabarHistoria(h, Desenlace.amistad);
          return '«¿Qué coche?», preguntas.\n${_deja(this, moral: 5)}';
        },
        (_) {
          calentar(el, 35);
          gestoAnte(Mirada.medios, 6);
          _gesto(h, TipoDeHecho.desplante);
          acabarHistoria(h, Desenlace.reavivada);
          return 'Sale esa misma tarde. $el no lo desmiente. Solo te borra.\n${_deja(this, seguidores: 9000, moral: -5)}';
        },
      );
    }
    return RandomEvent(
      'El coche se quedó en el puerto',
      '$el pasó la noche dentro, a diez bajo cero.\nDice que con dos habríais salido.',
      'Invitarle a cenar algo caliente',
      'Contestar que tú dormiste bien',
      (_) {
        calentar(el, -15);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        return 'Pide sopa. Dos veces.\n${_deja(this, dinero: -120, moral: 4)}';
      },
      (_) {
        calentar(el, 20);
        acabarHistoria(h, Desenlace.reavivada);
        return 'La próxima vez que os crucéis habrá más frío que en aquel puerto.\n${_deja(this, seguidores: 5000, moral: 2)}';
      },
    );
  }

  _Escena _victoriaFacil(Historia h, String el) {
    final Fighter? facil = delMundo(consecuencias.deQue[h.tipo.name] ?? '');
    if (facil == null || scheduledFight != null || rivalPedido != null) return _cerrar(h);
    return RandomEvent(
      'Una victoria regalada',
      'La promotora te ofrece a ${facil.name}: ${facil.wins}-${facil.losses}, buena bolsa y foto con los brazos en alto.\n'
          'O a $el, a quien nadie quiere enfrentarse.',
      'Pelear contra ${facil.name}',
      'Pelear contra $el',
      (_) {
        final String queda = pactarPelea(facil.name);
        asi(Rasgo.prudencia, 4);
        gestoAnte(Mirada.aficion, -7);
        acabarHistoria(h, Desenlace.pasado);
        return 'La gente se entera antes que tú. No hacen falta los comentarios.\n$queda\n'
            '${_deja(this, dinero: _pago(0.15, 500, 60000), promotora: 5, ritmo: -12, meses: 4, porque: 'Prepararte para alguien peor')}';
      },
      (_) {
        final String queda = pactarPelea(el);
        asi(Rasgo.impulsividad, 5);
        gestoAnte(Mirada.aficion, 8);
        acabarHistoria(h, Desenlace.reavivada);
        return 'Tu esquina se sienta. Luego empieza a escribir.\n$queda\n'
            '${_deja(this, seguidores: 7000, moral: 3, ritmo: 14, meses: 4, porque: 'Prepararte para alguien mejor')}';
      },
    );
  }

  // ── EN CASA Y EN LA CALLE ─────────────────────────────────────────────────

  _Escena _directos(Historia h, Cercano c, bool ya, bool si) {
    const String pago = 'Directos de madrugada', racha = 'Dormir cuatro horas';
    if (!ya) {
      final int alMes = ((currentFighter.socialMediaFollowers / 120).clamp(300, 12000) / 100).round() * 100;
      return RandomEvent(
        'En directo hasta las tres',
        '${c.nombre} tiene un plan: tú juegas, hablas con la gente y entran ${enDolares(alMes)} al mes.\nAcabaríais cada noche a las tres.',
        'Probar',
        'Apagar la cámara y dormir',
        (_) {
          pagarCadaMes(pago, alMes, 8);
          c.acercar(10);
          _sigue(h, 70, 20, {'fue': 1});
          return 'La primera noche os reís hasta llorar. La gente también.\n'
              '${_deja(this, seguidores: 8000, moral: 5, ritmo: -18, meses: 8, porque: racha)}';
        },
        (_) {
          c.acercar(-5);
          asi(Rasgo.disciplina, 4);
          _sigue(h, 70, 20, {'fue': 0});
          return '${c.nombre} dice que la cámara es suya y que ya verás.\n${_deja(this, disciplina: 1, ritmo: 6, meses: 4, porque: 'Dormir ocho horas')}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Te duermes de pie',
        'En mitad de un ejercicio te quedas mirando el reloj.\n${c.nombre} te escribe: ayer fue vuestra mejor noche.',
        'Dejarlo',
        'Una temporada más',
        (_) {
          dejarDePagar(pago);
          dejarDeNotar(racha);
          asi(Rasgo.disciplina, 5);
          _bien(h, c, 2, Desenlace.respeto);
          return 'La despedida dura una hora. A las once estás durmiendo.\n${_deja(this, moral: -2, disciplina: 2)}';
        },
        (_) {
          _bien(h, c, 8);
          return 'Ya hay quien te para por la calle sin saber que peleas.\n'
              '${_deja(this, seguidores: 20000, cardio: -1, techo: -1, porque: 'Vivir de noche')}';
        },
      );
    }
    return RandomEvent(
      'Un muñeco con tu cara',
      '${c.nombre} hace los directos sin ti, con un muñeco vestido como tú.\nEl muñeco tiene club de fans.',
      'Salir un día de invitado',
      'Pedirle que quite el muñeco',
      (_) {
        _bien(h, c, 9);
        return 'La gente vota. Gana el muñeco.\n${_deja(this, seguidores: 9000, moral: 6)}';
      },
      (_) {
        _mal(h, c, 9);
        return 'Lo quita. En el último directo le hacen un funeral.\n${_deja(this, seguidores: -2000, moral: -2)}';
      },
    );
  }

  _Escena _contratoFijo(Historia h, Cercano c, bool ya, bool si) {
    const String pago = 'Tu otro trabajo', racha = 'Trabajar de día y entrenar de noche';
    if (!ya) {
      return RandomEvent(
        'Un contrato fijo',
        '${c.nombre} te ha conseguido trabajo en un almacén: ocho horas y ${enDolares(1400)} al mes.\nTendrías que entrenar de noche.',
        'Cogerlo',
        'Decir que vives de esto',
        (_) {
          pagarCadaMes(pago, 1400, 12);
          c.acercar(12);
          asi(Rasgo.responsabilidad, 5);
          _sigue(h, 130, 20, {'fue': 1});
          return 'A las seis, cajas. A las nueve de la noche, asaltos.\n${_deja(this, fatiga: 8, disciplina: 2, ritmo: -20, meses: 12, porque: racha)}';
        },
        (_) {
          c.acercar(-8);
          asi(Rasgo.impulsividad, 5);
          _sigue(h, 60, 30, {'fue': 0});
          return '«De esto no vive nadie», dice ${c.nombre}. Lo dice con miedo, no con mala idea.\n'
              '${_deja(this, moral: 3, ritmo: 8, meses: 6, porque: 'Jugártelo todo a una carta')}';
        },
      );
    }
    if (si && money > 90000) {
      // Ya vives de esto: el almacén se queda atrás.
      dejarDePagar(pago);
      dejarDeNotar(racha);
      return _cerrar(h);
    }
    if (si) {
      return RandomEvent(
        'Te quieren de encargado',
        'Más dinero y turno de tarde, justo cuando entrenas.\n${c.nombre} ya se lo ha contado a toda la familia.',
        'Decir que sí',
        'Dejar el trabajo',
        (_) {
          dejarDePagar(pago);
          dejarDeNotar(racha);
          pagarCadaMes(pago, 2400, 12);
          asi(Rasgo.prudencia, 6);
          _bien(h, c, 10);
          return 'Te dan una chaqueta con tu nombre. La primera de tu vida que no es de pelear.\n'
              '${_deja(this, moral: -4, techo: -2, ritmo: -25, meses: 12, porque: 'Elegir lo seguro')}';
        },
        (_) {
          dejarDePagar(pago);
          dejarDeNotar(racha);
          asi(Rasgo.ambicion, 6);
          _mal(h, c, 6, Desenlace.respeto);
          return 'Devuelves la carretilla y sales a la calle a mediodía. Habías olvidado la luz que hay a esa hora.\n'
              '${_deja(this, moral: 8, techo: 1, porque: 'Dejarlo todo por esto')}';
        },
      );
    }
    if (money > 40000) return _cerrar(h);
    return RandomEvent(
      'Cuatro bolsas de la compra',
      'Te quedan dos yogures y una caja de arroz.\n${c.nombre} aparece con cuatro bolsas y no pregunta.',
      'Darle las gracias',
      'Decir que te va bien',
      (_) {
        asi(Rasgo.humildad, 4);
        _bien(h, c, 12);
        return 'En la última hay una nota: «Come».\n${_deja(this, moral: 6, fatiga: -6)}';
      },
      (_) {
        asi(Rasgo.ego, 3);
        _mal(h, c, 6, Desenlace.respeto);
        return 'Deja las bolsas en la puerta igualmente. Las recoges cuando ya no se oye el ascensor.\n${_deja(this, moral: -3, disciplina: 1)}';
      },
    );
  }

  _Escena _fiebre(Historia h, Cercano c, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Cuarenta de fiebre',
        'Son las tres de la mañana y a ${c.nombre} no le baja la fiebre.\nA las siete tienes el entrenamiento más duro del mes.\n$_yHayPelea',
        'Quedarte a su lado',
        'Dormir en el salón y que te avisen',
        (_) {
          c.acercar(14);
          _enCasa(-10);
          asi(Rasgo.responsabilidad, 4);
          _sigue(h, 1, 2, {'fue': 1});
          return 'Paños fríos y el mismo cuento once veces.\n${_deja(this, fatiga: 14, moral: 2)}';
        },
        (_) {
          c.acercar(-6);
          _enCasa(18);
          asi(Rasgo.disciplina, 3);
          _sigue(h, 8, 6, {'fue': 0});
          return 'Oyes los pasos al otro lado de la puerta toda la noche. Tampoco duermes.\n${_deja(this, moral: -5, fatiga: 5, disciplina: 1)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Pide tortitas',
        '${c.nombre} se levanta como si nada. Tú, no.\nTu entrenador ha llamado dos veces.',
        'Hacer tortitas',
        'Ir a entrenar sin dormir',
        (_) {
          _bien(h, c, 8);
          return 'La cocina queda para el arrastre. Os quedáis en el sofá hasta la hora de comer.\n${_deja(this, moral: 9, fatiga: -10, disciplina: -1)}';
        },
        (_) {
          final bool mal = _suerte(25);
          if (mal) injuredWeeks = max(injuredWeeks, 7);
          _bien(h, c, 1, Desenlace.respeto);
          return mal
              ? 'Llegas tarde a un golpe que ves de sobra. Dos semanas parado.\n${_anulaSiNoLlegas()}${_deja(this, moral: -4)}'
              : 'No recuerdas ni un minuto, pero lo has hecho.\n${_deja(this, fatiga: 14, disciplina: 2, cardio: 1)}';
        },
      );
    }
    return RandomEvent(
      'Dice que no estabas',
      '${c.nombre} cuenta en el colegio lo de la fiebre. En su versión tú no sales.',
      'Pedirle perdón',
      'Explicarle para qué entrenas',
      (_) {
        asi(Rasgo.humildad, 4);
        _bien(h, c, 12, Desenlace.respeto);
        return '«Vale», dice. Y te da la mitad de su bocadillo.\n${_deja(this, moral: 3)}';
      },
      (_) {
        _bien(h, c, 3, Desenlace.pasado);
        return 'Escucha muy serio. «¿Y si pierdes?», pregunta.\n${_deja(this, moral: -4, disciplina: 2)}';
      },
    );
  }

  _Escena _suegros(Historia h, Cercano c, bool ya, bool si) {
    if (!vida.conPareja) return _cerrar(h);
    if (!ya) {
      return RandomEvent(
        'Cena con sus padres',
        'El padre de ${c.nombre} te pregunta qué harás cuando no puedas pelear.\nDejan de sonar los cubiertos.',
        'Decir que para entonces habrás ganado todo',
        'Reconocer que no lo sabes',
        (_) {
          _enCasa(12);
          asi(Rasgo.autoconfianza, 5);
          _sigue(h, 80, 30, {'fue': 1});
          return 'Alguien pide la sal. ${c.nombre} te aprieta la rodilla por debajo de la mesa, y no es cariño.\n'
              '${_deja(this, moral: 4, ritmo: 7, meses: 4, porque: 'Callar a tu suegro')}';
        },
        (_) {
          _enCasa(-12);
          c.acercar(8);
          asi(Rasgo.humildad, 5);
          _sigue(h, 80, 30, {'fue': 0});
          return '«Yo tampoco lo sabía a tu edad», dice, y te pasa el pan.\n${_deja(this, moral: -3)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Un recorte en la cartera',
        'Al padre de ${c.nombre} se le cae la cartera. Dentro hay un recorte de periódico contigo.\nEstá muy doblado.',
        'Hacer como que no lo has visto',
        'Ofrecerle una firma',
        (_) {
          _bien(h, c, 7);
          return 'Se lo cuentas a ${c.nombre} en el coche. Tardáis dos semáforos en dejar de reír.\n${_deja(this, moral: 8)}';
        },
        (_) {
          _enCasa(-8);
          _bien(h, c, 3, Desenlace.respeto);
          return '«Era para envolver una cosa», gruñe. Pero saca el bolígrafo.\n${_deja(this, moral: 6)}';
        },
      );
    }
    return RandomEvent(
      'Una carpeta azul',
      'El padre de ${c.nombre} te trae tres cursos y el teléfono de un amigo suyo.\nLo ha impreso todo.',
      'Apuntarte a uno',
      'Agradecérselo y guardarla',
      (_) {
        _enCasa(-10);
        _bien(h, c, 7);
        return 'Contabilidad, los miércoles. Te sientas en la última fila y apuntas más que nadie.\n${_deja(this, dinero: -600, iq: 1, fatiga: 5)}';
      },
      (_) {
        asi(Rasgo.ambicion, 4);
        _bien(h, c, 1, Desenlace.pasado);
        return 'Va al cajón de las cosas para luego.\n${_deja(this, moral: 2, ritmo: 5, meses: 4, porque: 'No pensar en el después')}';
      },
    );
  }

  _Escena _telefono(Historia h, Cercano c, bool ya, bool si) {
    if (!vida.conPareja) return _cerrar(h);
    if (!ya) {
      return RandomEvent(
        'El teléfono boca abajo',
        '${c.nombre} ha visto tres mensajes de la misma persona, a la una de la mañana.\nNo es lo que parece. Pero lo parece.',
        'Enseñarle el teléfono',
        'Decir que eso no se mira',
        (_) {
          _enCasa(-10);
          c.acercar(5);
          _sigue(h, 6, 6, {'fue': 1});
          return 'Se lo das desbloqueado. Tarda veinte minutos en devolvértelo.\n${_deja(this, moral: -3)}';
        },
        (_) {
          _enCasa(24);
          c.acercar(-10);
          asi(Rasgo.ego, 4);
          _sigue(h, 6, 6, {'fue': 0});
          return 'Tienes razón. Y esa noche no te sirve de nada tenerla.\n${_deja(this, moral: -6)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        '«Contesta tú»',
        '${c.nombre} lo ha leído todo y te cree.\nPero quiere ver qué le dices a esa persona.',
        'Escribirle que no vuelva a hacerlo',
        'Bloquearla sin contestar',
        (_) {
          _enCasa(-8);
          _bien(h, c, 9);
          return 'Dos líneas. ${c.nombre} te corrige una falta de ortografía.\n${_deja(this, moral: 6)}';
        },
        (_) {
          _bien(h, c, 4, Desenlace.respeto);
          return 'A la semana inventa que la conoces. Se cansa antes que tú.\n${_deja(this, seguidores: -1500, moral: 2)}';
        },
      );
    }
    return RandomEvent(
      'Cuatro noches en el sofá',
      'Te duele la espalda y algo más.\n${c.nombre} pasa por el salón sin encender la luz.',
      'Contarlo todo desde el principio',
      'Esperar a que se le pase',
      (_) {
        _enCasa(-22);
        _bien(h, c, 9, Desenlace.respeto);
        return '«Era tan fácil como eso», dice ${c.nombre}.\n${_deja(this, moral: 5, fatiga: 4)}';
      },
      (_) {
        _enCasa(16);
        _mal(h, c, 8);
        return 'Se le pasa. A ti te queda la espalda.\n${_deja(this, fatiga: 12, ritmo: -8, meses: 3, porque: 'Dormir en el sofá')}';
      },
    );
  }

  _Escena _unPerro(Historia h, Cercano c, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Un perro en el felpudo',
        'Está mojado, le falta media oreja y no piensa moverse.\n${c.nombre} ya le ha puesto nombre.',
        'Dejarle entrar',
        'Buscarle una familia',
        (_) {
          pagarCadaMes('El perro', -90, 132);
          c.acercar(12);
          _sigue(h, 60, 40, {'fue': 1});
          return 'Se come una zapatilla la primera noche. La izquierda.\n${_deja(this, dinero: -300, moral: 9)}';
        },
        (_) {
          c.acercar(-6);
          _sigue(h, 60, 40, {'fue': 0});
          return 'Tres días de carteles. El felpudo se queda muy grande.\n${_deja(this, moral: -3)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'A las seis, en la puerta',
        'El perro no perdona un día. Ni la lluvia ni los domingos.\n${c.nombre} se tapa la cabeza con la almohada.',
        'Salir a correr con él',
        'Hacer turnos',
        (_) {
          asi(Rasgo.disciplina, 4);
          _bien(h, c, 6);
          return 'Es el único que nunca te pregunta cómo vas.\n${_deja(this, moral: 5, fatiga: 4, cardio: 1, disciplina: 2)}';
        },
        (_) {
          _bien(h, c, 4, Desenlace.respeto);
          return 'Los días que no te toca, se sienta a mirarte.\n${_deja(this, moral: 6)}';
        },
      );
    }
    return RandomEvent(
      'Duerme en un sofá',
      'Os mandan una foto. Le han puesto un jersey.\n${c.nombre} la amplía para ver si está contento.',
      'Ir a verle',
      'Pedir una foto al mes',
      (_) {
        _bien(h, c, 9);
        return 'Se acuerda de vosotros. O de la zapatilla.\n${_deja(this, moral: 8)}';
      },
      (_) {
        _bien(h, c, 4, Desenlace.respeto);
        return 'Llega siempre el día uno. Alguna vez, con gorro.\n${_deja(this, moral: 4)}';
      },
    );
  }

  _Escena _laParte(Historia h, Cercano c, bool ya, bool si) {
    final int mitad = h.datos['c'] ??= _pago(0.25, 8000, 80000);
    if (!ya) {
      return RandomEvent(
        'La mitad de una casa',
        'La familia quiere dejar la casa repartida, para no discutir luego.\n'
            '${c.nombre} vive en ella y no tiene otra. Tu mitad son ${enDolares(mitad)}.',
        'Renunciar a tu mitad',
        'Pedir lo que te toca',
        (_) {
          c.acercar(22);
          asi(Rasgo.generosidad, 7);
          _sigue(h, 60, 40, {'fue': 1});
          return 'Firmas donde te dicen. ${c.nombre} no levanta la vista del papel.\n${_deja(this, moral: 5)}';
        },
        (_) {
          c.acercar(-22);
          asi(Rasgo.materialismo, 6);
          _sigue(h, 60, 40, {'fue': 0});
          return 'Es lo justo. Lo dice el notario, lo dice la ley, y no lo dice nadie más.\n${_deja(this, dinero: mitad, moral: -4)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'El cuarto de arriba',
        '${c.nombre} te ha preparado una habitación, con tus medallas del colegio.\nLa cama se te ha quedado corta.',
        'Quedarte a dormir',
        'Llevarte las medallas',
        (_) {
          _bien(h, c, 10);
          return 'Se oyen los mismos ruidos que cuando tenías diez años.\n${_deja(this, moral: 9, fatiga: -10)}';
        },
        (_) {
          _bien(h, c, 2, Desenlace.respeto);
          return 'Tercer puesto en salto de longitud. Nadie te lo va a quitar.\n${_deja(this, moral: 5)}';
        },
      );
    }
    return RandomEvent(
      'Una furgoneta y dos viajes',
      '${c.nombre} se ha mudado a un piso más pequeño. No te ha avisado.\nTe enteras por una vecina.',
      'Devolverle el dinero',
      'Era lo justo',
      (_) {
        asi(Rasgo.humildad, 5);
        _bien(h, c, 26, Desenlace.respeto);
        return 'Lo coge. No por el dinero: porque has ido hasta allí.\n${_deja(this, dinero: -mitad, moral: 5)}';
      },
      (_) {
        c.cosas.add('resentido');
        _mal(h, c, 10);
        return 'Lo sigue siendo. Este año no hay cena en familia.\n${_deja(this, moral: -7)}';
      },
    );
  }

  _Escena _aLaSombra(Historia h, Cercano c, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'A la sombra',
        'A ${c.nombre} ya nadie le llama por su nombre: siempre es alguien de tu familia.\nHoy te lo dice, y no es una broma.',
        'Escuchar hasta el final',
        'Decirle que se busque lo suyo',
        (_) {
          c.acercar(11);
          asi(Rasgo.tolerancia, 4);
          _sigue(h, 70, 40, {'fue': 1});
          return 'Tarda una hora. Había cosas de cuando teníais doce años.\n${_deja(this, moral: -3)}';
        },
        (_) {
          c.acercar(-15);
          asi(Rasgo.ego, 5);
          _sigue(h, 70, 40, {'fue': 0});
          return '«Eso intento», contesta. Y se va antes del postre.\n${_deja(this, moral: -2)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Algo suyo',
        '${c.nombre} abre una tienda. Te pide que no vayas a la inauguración: todos mirarían a otro lado.',
        'Quedarte en casa',
        'Ir con gorra y gafas',
        (_) {
          c.oficio = Oficio.tienda;
          _bien(h, c, 14);
          return 'A medianoche te manda una foto del primer billete. Enmarcado.\n${_deja(this, moral: 7)}';
        },
        (_) {
          c.oficio = Oficio.tienda;
          final bool bien = _suerte(45);
          bien ? _bien(h, c, 6) : _mal(h, c, 12);
          return bien
              ? 'Compras una lámpara y sales. Solo te reconoce ${c.nombre}, y se ríe.\n${_deja(this, dinero: -80, moral: 6)}'
              : 'Dura cuatro minutos. Luego hay cola, pero para hacerse fotos contigo.\n${_deja(this, seguidores: 2000, moral: -6)}';
        },
      );
    }
    return RandomEvent(
      'Otro apellido',
      'En la tarjeta de ${c.nombre} ya no pone tu apellido. Solo el de tu madre.',
      'Llamar',
      'Guardar la tarjeta',
      (_) {
        asi(Rasgo.humildad, 5);
        _bien(h, c, 14, Desenlace.respeto);
        return '«Queda bien», le dices. Al otro lado se oye respirar.\n${_deja(this, moral: 2)}';
      },
      (_) {
        _mal(h, c, 4);
        return 'En la cartera, detrás del carné, donde duele poco.\n${_deja(this, moral: -6)}';
      },
    );
  }

  _Escena _enLaCalle(Historia h, Cercano c, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Fuera de la jaula',
        'Un tipo empuja a ${c.nombre} a la salida del cine y luego te busca a ti.\nHay seis teléfonos grabando.',
        'Irte andando',
        'Contestar una sola vez',
        (_) {
          asi(Rasgo.prudencia, 6);
          c.acercar(-6);
          _sigue(h, 6, 6, {'fue': 1});
          return 'Es la calle más larga que has andado nunca.\n${_deja(this, moral: -6, disciplina: 2)}';
        },
        (_) {
          asi(Rasgo.impulsividad, 7);
          c.acercar(10);
          gestoAnte(Mirada.promotores, -6);
          _sigue(h, 12, 8, {'fue': 0});
          return 'Dura medio segundo. El ruido, bastante más.\n${_deja(this, moral: 4, seguidores: 10000, promotora: -10)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Nueve segundos de espaldas',
        'En el vídeo solo se te ve marcharte. «Cobarde» es lo más suave.\n${c.nombre} lee los comentarios en voz alta.',
        'No contestar',
        'Contar qué puede hacer una mano como la tuya',
        (_) {
          gestoAnte(Mirada.comercial, 7);
          gestoAnte(Mirada.promotores, 5);
          _bien(h, c, 3, Desenlace.respeto);
          return 'Dos marcas toman nota de cómo te portas cuando te graban.\n${_deja(this, promotora: 6, moral: -2)}';
        },
        (_) {
          gestoAnte(Mirada.aficion, 7);
          _bien(h, c, 6);
          return 'Lo explicas con una sandía. No hacen falta más preguntas.\n${_deja(this, seguidores: 7000, moral: 5)}';
        },
      );
    }
    final int multa = h.datos['c'] ??= _pago(0.3, 3000, 90000);
    return RandomEvent(
      'La mandíbula del otro',
      'Se la rompiste. Tiene abogado, un informe del hospital y seis vídeos.\nPide ${enDolares(multa)}.',
      'Pagar y pedir perdón',
      'Ir a juicio',
      (_) {
        asi(Rasgo.responsabilidad, 5);
        _bien(h, c, 4, Desenlace.respeto);
        return 'Le das la mano. Él te da la izquierda, porque la otra le tiembla.\n${_deja(this, dinero: -multa, moral: -5)}';
      },
      (_) {
        if (_suerte(45)) {
          _bien(h, c, 8);
          return '${c.nombre} declara, el juez ve el empujón y se acabó.\n${_deja(this, dinero: -multa ~/ 5, seguidores: 5000, moral: 6)}';
        }
        enfriarLasOfertas(60);
        final String pelea = retrasarLaPelea(60);
        gestoAnte(Mirada.comercial, -8);
        final String marca = quizaSeVaUnaMarca(40);
        _mal(h, c, 2, Desenlace.pasado);
        return 'Culpable. La promotora no te dejará pelear en cuatro meses.\n$pelea${marca.isEmpty ? '' : '$marca\n'}'
            '${_deja(this, dinero: -multa * 3 ~/ 2, promotora: -12, moral: -10)}';
      },
    );
  }

  _Escena _noMira(Historia h, Cercano c, bool ya, bool si) {
    final f = currentFighter;
    if (!ya) {
      if (scheduledFight == null) return _cerrar(h);
      final int espera = weeksUntilFight() + 3;
      return RandomEvent(
        'La silla con su nombre',
        '${c.nombre} no ha visto nunca una pelea tuya: se va a andar hasta que le avisan.\n$_yHayPelea\nHay una silla con su nombre en primera fila.',
        'Pedirle que venga',
        'Decirle que no hace falta',
        (_) {
          _sigue(h, espera, 4, {'fue': 1, 'n': f.history.length});
          return 'Dice que sí con la cabeza y que no con todo lo demás.\n${_deja(this, moral: 4)}';
        },
        (_) {
          c.acercar(8);
          _sigue(h, espera, 4, {'fue': 0, 'n': f.history.length});
          return 'Respira por primera vez en toda la comida.\n${_deja(this, moral: -2, disciplina: 1)}';
        },
      );
    }
    if (f.history.length <= (h.datos['n'] ?? 0)) return _cerrar(h);
    if (!si) {
      return RandomEvent(
        'Nueve kilómetros',
        'Mientras peleabas, ${c.nombre} anduvo nueve kilómetros con el teléfono en la mano.\nTe enseña las ampollas.',
        'Salir a andar juntos',
        'Comprarle unas zapatillas',
        (_) {
          _bien(h, c, 9);
          return 'No habláis de la pelea. Habláis de todo lo demás.\n${_deja(this, moral: 8)}';
        },
        (_) {
          _bien(h, c, 6);
          return 'Las estrena por el pasillo. «Para la próxima», dice.\n${_deja(this, dinero: -150, moral: 6)}';
        },
      );
    }
    if (f.history.first.result == 'W') {
      return RandomEvent(
        'Entre los dedos',
        '${c.nombre} vio la pelea entera con las manos en la cara.\n«¿Ya está? ¿Has ganado?»',
        'Guardarle la silla para siempre',
        'Prometerle que no tendrá que volver',
        (_) {
          _bien(h, c, 13);
          return 'La próxima vez se tapará solo un ojo.\n${_deja(this, moral: 12)}';
        },
        (_) {
          _bien(h, c, 9, Desenlace.respeto);
          return 'Te da un beso en la ceja, justo donde duele.\n${_deja(this, moral: 7)}';
        },
      );
    }
    return RandomEvent(
      'No debió venir',
      '${c.nombre} te vio perder desde primera fila.\nNo ha dicho una palabra en todo el camino.',
      'Parar el coche y hablar',
      'Encender la radio',
      (_) {
        _bien(h, c, 12, Desenlace.respeto);
        return 'En un arcén, a las dos de la mañana, te pregunta si te duele.\n${_deja(this, moral: 3)}';
      },
      (_) {
        _mal(h, c, 10);
        return 'Suena una canción que os gustaba. Ninguno la canta.\n${_deja(this, moral: -7)}';
      },
    );
  }

  _Escena _seLeOlvida(Historia h, Cercano c, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        '«¿Y tú quién eras?»',
        '${c.nombre} te ha explicado lo mismo tres veces en diez minutos.\nA la cuarta te ha preguntado tu nombre.',
        'Ir a verle todas las semanas',
        'Pagar a alguien que le cuide',
        (_) {
          c.acercar(18);
          asi(Rasgo.lealtad, 6);
          _sigue(h, 110, 30, {'fue': 1});
          return 'Los jueves son suyos. Unos te reconoce; otros te enseña desde el principio.\n'
              '${_deja(this, moral: -4, ritmo: -8, meses: 8, porque: 'Los jueves, con quien te enseñó')}';
        },
        (_) {
          c
            ..acercar(3)
            ..salud = (c.salud + 6).clamp(5, 95);
          _sigue(h, 110, 30, {'fue': 0});
          return 'Una mujer paciente, tres tardes por semana. Te manda notas de voz.\n${_pagarAyuda(c)}\n${_deja(this, moral: -2)}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'Un jueves bueno',
        'Hoy ${c.nombre} se acuerda de todo.\nTe corrige el pie de atrás, como hace quince años. Y tiene razón.',
        'Trabajarlo hasta que salga',
        'Grabarle mientras habla',
        (_) {
          _bien(h, c, 8);
          return 'Os dan las diez de la noche. El jueves siguiente ya no se acuerda. Tú, sí.\n'
              '${_deja(this, fatiga: 8, techo: 2, porque: 'Lo último que te enseñó')}';
        },
        (_) {
          _bien(h, c, 12);
          return 'Cuarenta y dos minutos. No los borrarás nunca.\n${_deja(this, moral: 9, iq: 1)}';
        },
      );
    }
    return RandomEvent(
      'Una libreta con tu nombre',
      'Quien cuida a ${c.nombre} te da una libreta.\nEn cada hoja, tu nombre y algo que hacías mal de joven.',
      'Leerla entera',
      'Ir a verle hoy mismo',
      (_) {
        _bien(h, c, 5, Desenlace.respeto);
        return 'Algunas cosas las sigues haciendo.\n${_deja(this, iq: 1, moral: 2, ritmo: 9, meses: 5, porque: 'La libreta de quien te enseñó')}';
      },
      (_) {
        _bien(h, c, 16);
        return 'No sabe quién eres, pero te sube la guardia con dos dedos.\n${_deja(this, moral: 6)}';
      },
    );
  }

  _Escena _estudios(Historia h, Cercano c, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Una caja con tus libros',
        '${c.nombre} ha encontrado los libros que dejaste a medias. Te faltaban seis asignaturas.\nPodrías sacarlas por la noche, en un año.',
        'Matricularte',
        'Cerrar la caja',
        (_) {
          c.acercar(12);
          asi(Rasgo.perseverancia, 5);
          _sigue(h, 160, 30, {'fue': 1});
          return 'Vuelves a tener bolígrafos.\n${_deja(this, dinero: -900, iq: 1, ritmo: -10, meses: 10, porque: 'Estudiar por las noches')}';
        },
        (_) {
          c.acercar(-6);
          _sigue(h, 90, 40, {'fue': 0});
          return '${c.nombre} la deja en un sitio donde la veas.\n${_deja(this, moral: 1, ritmo: 5, meses: 4, porque: 'Pensar solo en pelear')}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'El último examen',
        'Es la misma mañana que el entrenamiento más importante del mes.\n${c.nombre} te ha planchado una camisa.',
        'Ir al examen',
        'Ir a entrenar',
        (_) {
          ponerHito(TipoHito.vida, 'Acabas los estudios');
          _bien(h, c, 14);
          return 'Un siete. ${c.nombre} pega la nota en la nevera, entre dos fotos de pesajes.\n${_deja(this, moral: 11, iq: 1)}';
        },
        (_) {
          _mal(h, c, 14);
          return 'La camisa se queda en la percha toda la semana.\n${_deja(this, moral: -4, lucha: 1, disciplina: 1)}';
        },
      );
    }
    final int malo = _pago(0.12, 800, 20000);
    return RandomEvent(
      'Veinte páginas',
      'Te ponen delante un contrato y entiendes la mitad.\n${c.nombre} mira por encima de tu hombro y tampoco.',
      'Pedir que te lo expliquen',
      'Firmar donde pone tu nombre',
      (_) {
        asi(Rasgo.humildad, 4);
        _bien(h, c, 4, Desenlace.respeto);
        return 'En la página catorce había una trampa. Ya no está.\n${_deja(this, dinero: -400, iq: 1)}';
      },
      (_) {
        final bool mal = _suerte(55);
        _bien(h, c, 1, Desenlace.pasado);
        return mal
            ? 'En la página catorce regalabas parte de lo tuyo.\n${_deja(this, dinero: -malo, moral: -6)}'
            : 'Hubo suerte. Esta vez.\n${_deja(this, moral: 2)}';
      },
    );
  }

  _Escena _alGramo(Historia h, Cercano c, bool ya, bool si) {
    if (!ya) {
      return RandomEvent(
        'Todo al gramo',
        'Cuatro meses sin sal, sin pan y sin cenar fuera. Cada plato, a la báscula.\n${c.nombre} ha hecho su guiso.',
        'Empezar hoy',
        'Comerte el guiso',
        (_) {
          c.acercar(-6);
          asi(Rasgo.disciplina, 5);
          _sigue(h, 60, 10, {'fue': 1});
          return 'Pesas doce almendras. ${c.nombre} guarda el guiso en silencio.\n'
              '${_deja(this, moral: -6, disciplina: 2, cardio: 1, ritmo: 14, meses: 4, kilos: -3, porque: 'Comer al gramo')}';
        },
        (_) {
          c.acercar(9);
          _sigue(h, 60, 10, {'fue': 0});
          return 'Repites. Dos veces.\n${_deja(this, moral: 8, ritmo: -6, meses: 3, kilos: 1, porque: 'Comer como en casa')}';
        },
        optionC: 'Pagar a quien sepa de esto',
        onOptionC: (_) {
          final int alMes = _pago(0.02, 150, 3500);
          pagarCadaMes('Nutricionista', -alMes, 10);
          acabarHistoria(h, Desenlace.respeto);
          return 'Una nutricionista de verdad: ${enDolares(alMes)} al mes. ${c.nombre} aprende a pesar el guiso.\n'
              '${_deja(this, cardio: 1, ritmo: 8, meses: 10, porque: 'Comer con cabeza')}';
        },
      );
    }
    if (si) {
      return RandomEvent(
        'No hay quien te aguante',
        'Nunca has estado tan en forma. Ni de tan mal humor.\n${c.nombre} te lo dice con cariño y desde lejos.',
        'Seguir así',
        'Un día de pan a la semana',
        (_) {
          _mal(h, c, 8, Desenlace.respeto);
          return 'Sueñas con una barra caliente. Se te escapa entre los guantes.\n'
              '${_deja(this, moral: -8, techo: 1, porque: 'Comer al gramo cuando nadie mira')}';
        },
        (_) {
          _bien(h, c, 8);
          return 'El domingo huele a horno. ${c.nombre} te vuelve a hablar.\n${_deja(this, moral: 9)}';
        },
      );
    }
    return RandomEvent(
      'La ropa ha encogido',
      'Eso jura ${c.nombre}. La báscula tiene otra teoría: tres kilos.',
      'Correr antes de desayunar',
      'Comprar otra talla',
      (_) {
        _bien(h, c, 1, Desenlace.respeto);
        return 'Un mes de amaneceres. ${c.nombre} te espera con el café, sin azúcar.\n${_deja(this, fatiga: 12, disciplina: 2, kilos: -2)}';
      },
      (_) {
        _bien(h, c, 4);
        return 'Es más cómoda. Ese es el problema.\n${_deja(this, dinero: -200, moral: 4, cardio: -1, kilos: 2)}';
      },
    );
  }
}
