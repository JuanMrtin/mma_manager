// Lo que hiciste hace años y vuelve. Cada una solo puede salir si antes
// decidiste algo concreto (`dejarHuella` en lib/consecuencias.dart): quien cogió
// el sobre no vive lo mismo que quien lo denunció. Con ellas, la letra pequeña:
// un contrato del que no se sabe todo hasta que ya está firmado.
//
// Sin interfaz (test/historias_que_vuelven_test.dart).
part of 'historias_escenas.dart';

extension HistoriasQueVuelven on Manager {
  /// A quién le toca lo que vuelve, si es que hiciste aquello y hace bastante.
  (Fighter?, int, Hecho?)? _candidatoDeLoQueVuelve(
      TipoDeHistoria t, (Fighter?, int, Hecho?)? Function(Iterable<Fighter>) uno, int golpeo, int lucha) {
    final f = currentFighter;
    final bool sinPelea = scheduledFight == null;
    bool hiciste(String que, int meses) => huellaDe(que, meses) != null;
    switch (t) {
      case TipoDeHistoria.elVideoDelPasillo:
        return hiciste('sobre', 30) && sinPelea && parado == null && money >= 8000 ? uno(equipo) : null;
      case TipoDeHistoria.otroSobre:
        return hiciste('denuncia', 36) && currentLeague != null ? uno(equipo) : null;
      case TipoDeHistoria.elQueEchaste:
        final Fighter? x = persona(huellaDe('echado', 30) ?? 0);
        final bool puede = x != null && _puedesPelear && delMundo(x.name) != null && !companeros.contains(x.name) &&
            x.weightClass == f.weightClass && _ligaDe(x)?.acronym == currentLeague?.acronym;
        return puede ? uno([x]) : null;
      case TipoDeHistoria.hijoDelRival:
        final int? quien = huellaDe('ayudaste', 48);
        return quien != null && nombreDeId(quien).isNotEmpty ? uno(equipo) : null;
      case TipoDeHistoria.seleccionDeLucha:
        return hiciste('lucha', 30) && sinPelea && f.age <= 34 && lucha >= golpeo - 4 ? uno(equipo) : null;
      case TipoDeHistoria.sinSuelo:
        final FightRecord? u = f.history.firstOrNull;
        final bool cayo = u != null && u.result == 'L' && !isKoMethod(u.method) && mesDeHoy - (u.ano * 12 + u.mes - 1) <= 3;
        return hiciste('soloManos', 20) && cayo && golpeo > lucha ? uno(equipo) : null;
      case TipoDeHistoria.laPuertaVetada:
        return hiciste('portazo', 30) && _laDelPortazo != null && money >= 12000 ? uno(equipo) : null;
      case TipoDeHistoria.dosHimnos:
        final l = (consecuencias.deQue[TipoDeHistoria.otraBandera.name] ?? '').split('>');
        if (!hiciste('bandera', 18) || l.length != 2 || paisDelJugador != l[1] || !_puedesPelear || f.rank == 0) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.rank != 0 && x.weightClass == f.weightClass && (x.mediaGeneral - f.mediaGeneral).abs() <= 6 && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y) y,
        ]);
      case TipoDeHistoria.laMemoria:
        return hiciste('golpes', 24) && f.age >= 32 && sinPelea ? uno(equipo) : null;
      case TipoDeHistoria.laCartaAbierta:
        return hiciste('carta', 48) && (consecuencias.deQue['carta'] ?? 'leida') != 'leida' && sinPelea ? uno(equipo) : null;
      case TipoDeHistoria.alumnoDeAlli:
        if (!hiciste('fuera', 30)) return null;
        final List<String> de = consecuencias.deQue['fuera'] == 'Asia' ? const ['Japón', 'Tailandia', 'Corea del Sur', 'China'] : const ['EE.UU.'];
        return uno([
          for (final x in mundo)
            if (x.age <= 25 && de.contains(x.pais) && x.wins >= x.losses && !companeros.contains(x.name)) x,
        ]);
      default:
        return null;
    }
  }

  /// El gimnasio del que te fuiste dando un portazo, si sigue abierto.
  Gym? get _laDelPortazo {
    final Gym? g = gymPorClave(consecuencias.deQue['portazo'] ?? '');
    return g == null || estaCerrado(g) || !puedeCerrar(g) || currentGym?.clave == g.clave ? null : g;
  }

  _Escena _escenaQueVuelve(Historia h, String el, Fighter? f, bool ya, int via, bool v) => switch (h.tipo) {
        TipoDeHistoria.letraPequena => ya ? _letraDespues(h, via, v) : _letra(h),
        TipoDeHistoria.elVideoDelPasillo => ya ? _videoDespues(h, v) : _video(h),
        TipoDeHistoria.otroSobre => _otroSobre(h, el),
        TipoDeHistoria.elQueEchaste => ya ? _echasteDespues(h, f!) : _echaste(h, f!),
        TipoDeHistoria.hijoDelRival => _hijo(h),
        TipoDeHistoria.seleccionDeLucha => _seleccion(h, el, f),
        TipoDeHistoria.sinSuelo => _sinSuelo(h, el),
        TipoDeHistoria.laPuertaVetada => _portazo(h),
        TipoDeHistoria.dosHimnos => ya ? _himnosDespues(h) : _himnos(h, f!),
        TipoDeHistoria.laMemoria => _memoria(h, el),
        TipoDeHistoria.alumnoDeAlli => _deAlli(h, f!),
        _ => _cerrar(h),
      };

  // ── EL REPRESENTANTE Y LA LETRA PEQUEÑA ───────────────────────────────────

  static const String _kSusMarcas = 'Quien lleva tus marcas', _kSuMitad = 'Lo que firmaste sin leer';

  _Escena _letra(Historia h) {
    final int da = h.datos['c'] ??= _pago(0.3, 1500, 60000);
    final int leer = _pago(0.03, 200, 4000), alMes = max(100, da ~/ 8 ~/ 50 * 50);
    return RandomEvent(
      'Lleva a tres campeones',
      'Un representante quiere llevar tus marcas: ${enDolares(da)} hoy y ${enDolares(alMes)} al mes.\n'
          'El contrato tiene veinte hojas. «Las lees luego, que se enfría la comida.»',
      'Firmar en la mesa',
      'Pagar a quien lo lea antes',
      (_) {
        asi(Rasgo.impulsividad, 4);
        pagarCadaMes(_kSusMarcas, alMes, 12);
        gestoAnte(Mirada.comercial, 5);
        _sigue(h, 50, 25, {'fue': 0, 'v': _suerte(55) ? 1 : 0});
        return 'Lo celebra más que tú. No suelta el bolígrafo en toda la cena.\n${_deja(this, dinero: da, moral: 6)}';
      },
      (_) {
        asi(Rasgo.prudencia, 5);
        _sigue(h, 4, 4, {'fue': 1, 'v': _suerte(55) ? 1 : 0});
        return '«Claro, claro», dice, y mira el reloj.\n${_deja(this, dinero: -leer)}';
      },
      optionC: 'Acabar de comer y marcharte',
      onOptionC: (_) {
        gestoAnte(Mirada.comercial, -3);
        acabarHistoria(h, Desenlace.pasado);
        return 'El postre estaba bueno. No sabrás nunca lo que ponía.\n${_deja(this, disciplina: 1, moral: 1)}';
      },
    );
  }

  int _suMitad(int alMes) => -max(100, alMes * 3 ~/ 2);

  _Escena _letraDespues(Historia h, int via, bool mala) {
    final int da = h.datos['c'] ?? 2000, alMes = max(100, da ~/ 8 ~/ 50 * 50);
    if (via == 1) {
      return mala
          ? RandomEvent(
              'La hoja diecisiete',
              'La abogada ha subrayado una sola frase: se queda con la mitad de todo durante diez años.\n«Lo demás está bien escrito», dice.',
              'Pedir que la quite',
              'No contestarle nunca',
              (_) {
                if (_suerte(40)) {
                  pagarCadaMes(_kSusMarcas, max(50, alMes ~/ 2), 12);
                  acabarHistoria(h, Desenlace.respeto);
                  return 'La quita, y con ella la mitad de lo que daba.\n${_deja(this, dinero: da ~/ 2, moral: 5)}';
                }
                acabarHistoria(h, Desenlace.distancia);
                return 'Se levanta sin pagar la cuenta. Te toca a ti.\n${_deja(this, dinero: -100, moral: -2)}';
              },
              (_) {
                gestoAnte(Mirada.comercial, 2);
                acabarHistoria(h, Desenlace.pasado);
                return 'Al año, tres campeones le llevan a juicio. Tú lo lees desayunando.\n${_deja(this, moral: 6, disciplina: 1)}';
              },
            )
          : RandomEvent(
              'Veinte hojas limpias',
              'La abogada no ha encontrado nada raro. Ni una coma.\nEntretanto, el representante ha bajado la oferta a la mitad.',
              'Firmar por la mitad',
              'Dejarlo pasar',
              (_) {
                pagarCadaMes(_kSusMarcas, max(50, alMes ~/ 2), 12);
                gestoAnte(Mirada.comercial, 5);
                acabarHistoria(h, Desenlace.respeto);
                return 'La prudencia también se paga. Al menos duermes.\n${_deja(this, dinero: da ~/ 2, moral: 4)}';
              },
              (_) {
                acabarHistoria(h, Desenlace.pasado);
                return 'Firma con otro esa misma tarde.\n${_deja(this, moral: -5, disciplina: 1)}';
              },
            );
    }
    if (!mala) {
      return RandomEvent(
        'Era de fiar',
        'Todo ha llegado a su hora: el dinero, las marcas y las flores a tu gente.\nQuiere seguir dos años más, con el doble de anuncios.',
        'Seguir con él',
        'Dejarlo aquí',
        (_) {
          pagarCadaMes(_kSusMarcas, alMes * 2, 24);
          gestoAnte(Mirada.comercial, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Sales en marquesinas. Entrenas entre foto y foto.\n${_deja(this, seguidores: _fans(0.08), ritmo: -14, meses: 18, porque: 'Entrenar entre foto y foto')}';
        },
        (_) {
          dejarDePagar(_kSusMarcas);
          acabarHistoria(h, Desenlace.respeto);
          return 'Os despedís con un abrazo de los que no se fingen.\n${_deja(this, moral: 4, ritmo: 6, meses: 6, porque: 'Pensar solo en pelear')}';
        },
      );
    }
    final int romper = min(max(0, money ~/ 2), da * 2);
    return RandomEvent(
      'La hoja diecisiete',
      'La lees hoy, porque hoy no ha llegado el dinero.\nDurante año y medio, eres tú quien le paga: ${enDolares(-_suMitad(alMes))} al mes. Romper cuesta ${enDolares(romper)}.',
      'Pagar y romper',
      'Aguantar hasta el final',
      (_) {
        dejarDePagar(_kSusMarcas);
        acabarHistoria(h, Desenlace.distancia);
        return 'Cuenta el dinero delante de ti. Dos veces.\n${_deja(this, dinero: -romper, moral: -3)}';
      },
      (_) {
        dejarDePagar(_kSusMarcas);
        pagarCadaMes(_kSuMitad, _suMitad(alMes), 18);
        asi(Rasgo.paciencia, 5);
        acabarHistoria(h, Desenlace.distancia);
        return 'Cuelgas la hoja diecisiete en la nevera, para no olvidarte.\n${_deja(this, moral: -8, disciplina: 2)}';
      },
    );
  }

  // ── QUIEN COGIÓ EL SOBRE ──────────────────────────────────────────────────

  _Escena _video(Historia h) {
    final int pide = h.datos['c'] ??= min(money ~/ 2, _pago(1.2, 4000, 200000)) ~/ 50 * 50;
    return RandomEvent(
      'El vídeo del pasillo',
      'Un hombre te enseña una grabación de hace años: tú, un pasillo y un sobre.\nPide ${enDolares(pide)} por borrarla. Dice que solo hay una copia.',
      'Pagar',
      'Contarlo tú antes',
      (_) {
        _sigue(h, 90, 60, {'fue': 0, 'v': _suerte(50) ? 1 : 0});
        return 'La borra delante de ti y te da la mano. Eso es lo peor.\n${_deja(this, dinero: -pide, moral: -9)}';
      },
      (_) => _confesar(h),
      optionC: 'Decirle que la publique',
      onOptionC: (_) {
        if (_suerte(45)) {
          acabarHistoria(h, Desenlace.pasado);
          return 'No la publica. Pasas un año mirando el teléfono.\n${_deja(this, moral: -6, disciplina: 1)}';
        }
        _teSancionan(180, 'Un año de sanción');
        acabarHistoria(h, Desenlace.pasado);
        return 'A la hora de comer ya la ha visto todo el mundo. Un año de sanción.\n${_deja(this, seguidores: -_fans(0.35), promotora: -30, moral: -20)}';
      },
    );
  }

  void _teSancionan(int avances, String porque) {
    parar(avances, porque);
    gestoAnte(Mirada.deportiva, avances >= 180 ? -22 : -8);
    gestoAnte(Mirada.historia, avances >= 180 ? -16 : 4);
    consecuencias.huellas.remove('sobre');
  }

  String _confesar(Historia h) {
    _teSancionan(90, 'Medio año de sanción');
    asi(Rasgo.responsabilidad, 9);
    acabarHistoria(h, Desenlace.respeto);
    return 'Lo cuentas con todos los nombres, empezando por el tuyo. Medio año de sanción.\n${_deja(this, seguidores: -_fans(0.12), promotora: -18, moral: 14)}';
  }

  _Escena _videoDespues(Historia h, bool otra) {
    if (!otra) {
      return RandomEvent(
        'El número que no conoces',
        'No ha vuelto a llamar. Cada vez que suena el teléfono, miras quién es antes de respirar.',
        'Cambiar de número',
        'Contarlo de una vez',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'El nuevo suena igual.\n${_deja(this, moral: 3)}';
        },
        (_) => scheduledFight == null && parado == null ? _confesar(h) : _confesarLuego(h),
      );
    }
    final int pide = min(money ~/ 2, h.datos['c'] ?? 4000) ~/ 50 * 50;
    return RandomEvent(
      'Había otra copia',
      'El mismo hombre, el mismo abrigo. «Esta sí que es la última.»\nPide ${enDolares(pide)}.',
      'Pagar otra vez',
      'Contarlo tú',
      (_) {
        pesarCadaMes(-1, 18, 'Pagar para que no se sepa');
        acabarHistoria(h, Desenlace.pasado);
        return 'Ya ni finge que la borra.\n${_deja(this, dinero: -pide, moral: -12)}';
      },
      (_) => scheduledFight == null && parado == null ? _confesar(h) : _confesarLuego(h),
    );
  }

  /// Con una pelea firmada, la sanción cae igual: te quedas sin ella.
  String _confesarLuego(Historia h) {
    if (scheduledFight != null) seCaeTuPelea('Lo ha contado todo.');
    return _confesar(h);
  }

  // ── QUIEN LO DENUNCIÓ ─────────────────────────────────────────────────────

  _Escena _otroSobre(Historia h, String el) => RandomEvent(
        'El mismo sobre',
        '$el ha encontrado un sobre en su taquilla. Te lo enseña a ti antes que a nadie.\nSabe lo que hiciste, y lo que te costó.',
        'Ir a declarar juntos',
        'Decirle que lo devuelva y calle',
        (_) {
          gestoAnte(Mirada.historia, 10);
          gestoAnte(Mirada.gimnasio, 8);
          gestoAnte(Mirada.promotores, -8);
          asi(Rasgo.responsabilidad, 5);
          _gesto(h, TipoDeHecho.ayuda);
          acabarHistoria(h, Desenlace.amistad);
          return 'Esta vez hay dos sillas en la sala. Se tarda la mitad.\n${_deja(this, promotora: -14, moral: 10)}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, -8);
          asi(Rasgo.prudencia, 6);
          _gesto(h, TipoDeHecho.desplante);
          acabarHistoria(h, Desenlace.distancia);
          return 'Lo devuelve. No vuelve a contarte nada.\n${_deja(this, promotora: 6, moral: -9)}';
        },
      );

  // ── A QUIEN ECHASTE ───────────────────────────────────────────────────────

  _Escena _echaste(Historia h, Fighter f) {
    if (!_puedesPelear) return _cerrar(h);
    if (h.datos['a'] != 1) {
      h.datos['a'] = 1;
      _aprende(f, techo: 3, habilidades: 3);
    }
    return RandomEvent(
      'La tarde del aparcamiento',
      '${f.name} va ${f.wins}-${f.losses} y cuenta lo mismo en cada entrevista: un aparcamiento, y tú pidiéndole que se fuera.\nPodría pelear con cualquiera. Te quiere a ti.',
      'Darle la pelea',
      'Llamarle y pedirle perdón',
      (_) {
        calentar(f.name, 25);
        firmarPelea(f, avances: 26, por: 1.5);
        _sigueTrasPelear(h, {'fue': 0});
        return 'Firmado. En el cartel han puesto un coche de fondo.\n${_deja(this, seguidores: _fans(0.1), promotora: 8)}';
      },
      (_) {
        calentar(f.name, -80);
        rivals.remove(f.name);
        asi(Rasgo.humildad, 7);
        gestoAnte(Mirada.gimnasio, 9);
        _gesto(h, TipoDeHecho.respeto);
        consecuencias.huellas.remove('echado');
        acabarHistoria(h, Desenlace.amistad);
        return 'Te deja hablar hasta el final. «Has tardado», dice.\n${_deja(this, moral: 9, promotora: -5)}';
      },
    );
  }

  _Escena _echasteDespues(Historia h, Fighter f) => _trasPelear(h, (gano, r) {
        final String el = f.name;
        if (r.opponentName != el) {
          return RandomEvent('Se quedó sin esa noche', 'Al final no fue contra $el. Los dos sabéis que falta algo.', 'Mandarle un mensaje', 'Dejarlo así', (_) {
            calentar(el, -20);
            acabarHistoria(h, Desenlace.respeto);
            return 'Contesta con un pulgar. Con él, eso es mucho.\n${_deja(this, moral: 3)}';
          }, (_) {
            acabarHistoria(h, Desenlace.pasado);
            return 'Algún día, o nunca.\n${_deja(this, moral: -1)}';
          });
        }
        return RandomEvent(
          gano ? 'Otro aparcamiento' : 'Tenía razón',
          gano ? 'Le has ganado. $el está apoyado en tu coche, con hielo en un ojo.\nNo ha venido a pelear.' : '$el te ha ganado. Esta vez nadie puede decir que se fue porque no aguantaba.',
          gano ? 'Decirle que vuelva al gimnasio' : 'Darle la mano',
          gano ? 'Pedirle que se aparte' : 'Irte al vestuario',
          (_) {
            calentar(el, -60);
            rivals.remove(el);
            _gesto(h, TipoDeHecho.respeto);
            acabarHistoria(h, Desenlace.amistad);
            if (gano) {
              consecuencias.seFueron.remove(h.quien);
              vuelveAlGimnasio(f);
              gestoAnte(Mirada.gimnasio, 10);
              return 'El lunes está en la puerta, como si nada. $el vuelve a entrenar contigo.\n${_deja(this, moral: 10, ritmo: 12, meses: 8, porque: 'Volver a perder asaltos')}';
            }
            asi(Rasgo.humildad, 6);
            return 'Te aprieta la mano un segundo de más.\n${_deja(this, moral: 4)}';
          },
          (_) {
            calentar(el, 20);
            asi(Rasgo.ego, 6);
            gestoAnte(Mirada.gimnasio, -7);
            acabarHistoria(h, Desenlace.reavivada);
            return gano ? 'Se aparta. Al arrancar, le ves por el espejo.\n${_deja(this, moral: -3, disciplina: 1)}' : 'Él se queda en la jaula, buscándote con la mirada.\n${_deja(this, moral: -8)}';
          },
        );
      });

  // ── EL HIJO DE QUIEN AYUDASTE ─────────────────────────────────────────────

  _Escena _hijo(Historia h) {
    final String padre = nombreDeId(huellaDe('ayudaste', 0) ?? 0);
    if (padre.isEmpty) return _cerrar(h);
    return RandomEvent(
      'Una chaqueta que conoces',
      'En la puerta del gimnasio espera un chaval con una chaqueta que le queda grande.\nEs el hijo de $padre. «Mi padre dice que aquí se puede preguntar.»',
      'Que entre',
      'Mandarle a otro gimnasio',
      (_) {
        gestoAnte(Mirada.gimnasio, 7);
        gestoAnte(Mirada.historia, 5);
        asi(Rasgo.generosidad, 5);
        acabarHistoria(h, Desenlace.amistad);
        return 'Le vendas las manos tú. Tiembla menos que la primera vez que temblaste tú.\n${_deja(this, moral: 11, iq: 1, ritmo: -6, meses: 12, porque: 'Enseñar a quien acaba de llegar')}';
      },
      (_) {
        asi(Rasgo.prudencia, 3);
        acabarHistoria(h, Desenlace.distancia);
        return 'Da las gracias y dobla la esquina despacio, por si le llamas.\n${_deja(this, moral: -6, ritmo: 5, meses: 6, porque: 'Pensar solo en pelear')}';
      },
    );
  }

  // ── DOS AÑOS DESPUÉS DE LOS DOS AÑOS ──────────────────────────────────────

  _Escena _seleccion(Historia h, String el, Fighter? f) => RandomEvent(
        'Te llaman los que te tumbaban',
        'La selección de lucha te quiere dos meses con ellos.\nCuando empezaste a luchar, te derribaban hasta los juveniles.',
        'Ir los dos meses',
        'Mandar a $el en tu lugar',
        (_) {
          enfriarLasOfertas(30);
          acabarHistoria(h, Desenlace.respeto);
          return _y([
            'Te tumban menos. Al final, alguno te pide la revancha.',
            cambiarElRitmo(36, 8, 'Entrenar con la selección', area: 'grappling'),
            cambiarElRitmo(-18, 6, 'Entrenar con la selección', area: 'striking'),
            _deja(this, fatiga: 14, lucha: 2),
          ]);
        },
        (_) {
          if (f != null) {
            f
              ..grappling = min(97, f.grappling + 5)
              ..potentialCap = min(97, f.potentialCap + 2);
          }
          gestoAnte(Mirada.gimnasio, 9);
          asi(Rasgo.generosidad, 5);
          _gesto(h, TipoDeHecho.ayuda);
          acabarHistoria(h, Desenlace.amistad);
          return '$el vuelve derribando a todo el mundo. También a ti.\n${_deja(this, moral: 5)}';
        },
      );

  _Escena _sinSuelo(Historia h, String el) => RandomEvent(
        'Te lo dijeron hace años',
        'Otra derrota sin que nadie te haya hecho daño de pie.\n$el no dice «te lo dije». Se le nota mucho.',
        'Empezar a luchar, a tu edad',
        'Pegar antes de que lleguen',
        (_) {
          dejarDePelearPeor('Todos saben por dónde atacarte');
          asi(Rasgo.humildad, 6);
          consecuencias.huellas.remove('soloManos');
          acabarHistoria(h, Desenlace.respeto);
          return _y([
            'El profesor tiene once años menos que tú. Le llamas de usted.',
            cambiarElRitmo(26, 14, 'Empezar a luchar tarde', area: 'grappling'),
            cambiarElRitmo(24, 14, 'Empezar a luchar tarde', area: 'defense'),
            cambiarElRitmo(-22, 14, 'Empezar a luchar tarde', area: 'striking'),
            _deja(this, moral: -5, disciplina: 2),
          ]);
        },
        (_) {
          asi(Rasgo.ego, 4);
          acabarHistoria(h, Desenlace.pasado);
          return _y([
            'Un minuto da para mucho si no guardas nada.',
            cambiarElRitmo(24, 10, 'Vivir del primer minuto', area: 'striking'),
            pelearPeor(2, 10, 'Vivir del primer minuto'),
            _deja(this, moral: 5, cardio: -1),
          ]);
        },
      );

  // ── LA PUERTA DEL PORTAZO ─────────────────────────────────────────────────

  _Escena _portazo(Historia h) {
    final Gym? g = _laDelPortazo;
    if (g == null) return _cerrar(h);
    final int debe = h.datos['c'] ??= ((money * 0.2).clamp(4000, 80000) / 500).round() * 500;
    return RandomEvent(
      'Un aviso en una puerta que conoces',
      '${g.name} cierra a final de mes. La última vez que saliste por ahí fue dando un portazo.\nCon ${enDolares(debe)} seguirían abiertos. Dentro hay gente que no te habla.',
      'Pagarlo sin decir quién eres',
      'Cambiar de acera',
      (_) {
        consecuencias.vetado.remove(g.clave);
        consecuencias.sinCuota.add(g.clave);
        gestoAnte(Mirada.gimnasio, 16);
        asi(Rasgo.generosidad, 7);
        if (persona(huellaDe('portazo', 0) ?? 0) case final Fighter x) {
          calentar(x.name, -80);
          rivals.remove(x.name);
        }
        consecuencias.huellas.remove('portazo');
        acabarHistoria(h, Desenlace.amistad);
        return 'Se enteran, claro. Un lunes hay una llave en tu buzón: ya puedes volver a ${g.name}.\n${_deja(this, dinero: -debe, moral: 9)}';
      },
      (_) {
        cerrarGimnasio(g);
        gestoAnte(Mirada.gimnasio, -8);
        acabarHistoria(h, Desenlace.distancia);
        return 'En primavera es una frutería. ${g.name} no volverá a abrir.\n${_deja(this, moral: -7)}';
      },
    );
  }

  // ── TU CIUDAD, CON OTRA BANDERA ───────────────────────────────────────────

  static const String _kPitos = 'Pitos en tu propia ciudad';

  _Escena _himnos(Historia h, Fighter f) {
    final l = (consecuencias.deQue[TipoDeHistoria.otraBandera.name] ?? '').split('>');
    if (!_puedesPelear || l.length != 2) return _cerrar(h);
    final Sede? s = sedesDelMundo.where((s) => s.pais == l[0]).firstOrNull;
    return RandomEvent(
      'Tu ciudad, con la otra bandera',
      'La estelar es donde naciste y pagan el doble. El rival es ${f.name}.\nSonará el himno de ${l[1]}. Las entradas se han acabado, y no van a animarte.',
      'Firmar',
      'Decir que allí no',
      (_) {
        firmarPelea(f, avances: 26, por: 2, sede: s);
        asi(Rasgo.tolerancia, 4);
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['La pelea está firmada. Tu gente ha pedido entradas y no sabe qué bandera llevar.', pelearPeor(2, 3, _kPitos), _deja(this, promotora: 8, seguidores: _fans(0.06))]);
      },
      (_) {
        enfriarLasOfertas(20);
        acabarHistoria(h, Desenlace.distancia);
        return 'Va otro. Le aplauden mucho.\n${_deja(this, promotora: -8, moral: -3)}';
      },
    );
  }

  _Escena _himnosDespues(Historia h) => _trasPelear(h, (gano, r) {
        dejarDePelearPeor(_kPitos);
        return RandomEvent(
          gano ? 'Primero pitaron' : 'Te aplaudieron al caer',
          gano ? 'Has ganado delante de los tuyos, que ya no lo son. Hay un silencio raro.\nAlguien, arriba, empieza a aplaudir.' : 'Fue lo único que celebraron en toda la noche.\nEn la primera fila, alguien de tu familia mira al suelo.',
          'Pedir el micrófono',
          'Salir sin mirar a la grada',
          (_) {
            gestoAnte(Mirada.aficion, gano ? 14 : 8);
            asi(Rasgo.humildad, 5);
            acabarHistoria(h, Desenlace.respeto);
            return 'Dices el nombre de tu calle. Con eso basta.\n${_deja(this, seguidores: _fans(gano ? 0.2 : 0.08), moral: gano ? 14 : 4)}';
          },
          (_) {
            asi(Rasgo.ego, 4);
            gestoAnte(Mirada.aficion, -5);
            acabarHistoria(h, Desenlace.distancia);
            return 'El autobús sale por la puerta de atrás.\n${_deja(this, moral: -5, disciplina: 1)}';
          },
        );
      });

  // ── LO QUE DEJARON LOS GOLPES ─────────────────────────────────────────────

  _Escena _memoria(Historia h, String el) {
    final f = currentFighter;
    return RandomEvent(
      'El nombre de tu calle',
      'Has llamado a $el con el nombre de otro. Dos veces.\nEl médico pone dos pruebas tuyas juntas, la de entonces y la de hoy. No hace falta que explique nada.',
      'Dejarlo hoy',
      'Firmar que lo sabes y seguir',
      (_) {
        gestoAnte(Mirada.historia, 6);
        acabarHistoria(h, Desenlace.respeto);
        retire('Un médico puso dos pruebas juntas y no hizo falta explicar nada.', voluntaria: true);
        return 'Escribes en un papel la fecha de hoy, para acordarte siempre.';
      },
      (_) {
        f.chin = max(35, f.chin - 5);
        asi(Rasgo.ego, 6);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Cada golpe cuenta el doble desde hoy. El papel ya no lo encuentras.', pelearPeor(2, 24, 'Los golpes de tantos años'), _deja(this, moral: -6, techo: -2, porque: 'Los golpes de tantos años')]);
      },
      optionC: 'Pelear menos y sin golpes al entrenar',
      onOptionC: (_) {
        enfriarLasOfertas(75);
        f.chin = min(f.maxChin, f.chin + 2);
        consecuencias.huellas.remove('golpes');
        asi(Rasgo.prudencia, 7);
        acabarHistoria(h, Desenlace.respeto);
        return 'Cinco meses sin una llamada, porque así lo has pedido. Haces crucigramas.\n${_deja(this, moral: 4, fatiga: -15, ritmo: -18, meses: 14, porque: 'Cuidarte la cabeza')}';
      },
    );
  }

  // ── ALGUIEN DE AQUEL AÑO ──────────────────────────────────────────────────

  _Escena _deAlli(Historia h, Fighter f) {
    final int alMes = _pago(0.015, 150, 1500);
    return RandomEvent(
      'Ha cruzado medio mundo',
      '${f.name} te vio entrenar cuando vivías fuera. Tú no te acuerdas de él.\nHa llegado con una mochila y sin billete de vuelta.',
      'Que se quede: ${enDolares(alMes)} al mes',
      'Pagarle el billete',
      (_) {
        vuelveAlGimnasio(f);
        pagarCadaMes('La habitación de ${f.name}', -alMes, 12);
        _aprende(f, techo: 3, habilidades: 2);
        _gesto(h, TipoDeHecho.ayuda);
        gestoAnte(Mirada.gimnasio, 5);
        acabarHistoria(h, Desenlace.amistad);
        return 'Entrena como se entrenaba allí. Te habías olvidado de lo que dolía.\n${_deja(this, moral: 5, fatiga: 6, ritmo: 11, meses: 12, porque: 'Entrenar otra vez como allí')}';
      },
      (_) {
        acabarHistoria(h, Desenlace.respeto);
        return 'En el control se gira y te hace una reverencia. No la merecías.\n${_deja(this, dinero: -min(max(0, money), 900), moral: -4)}';
      },
    );
  }
}
