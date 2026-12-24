// Decisiones que se pagan (o se agradecen) mucho después: un seguro que no
// firmaste, un contrato «para siempre», un volante del médico en el fondo de la
// bolsa. Siguen las reglas de lib/historias_del_oficio.dart: ninguna es la
// buena, lo que dice la frase pasa y cada una sale una vez por carrera.
//
// Las siete últimas (`TipoDeHistoria.vuelveALaLarga`) solo salen si años antes
// decidiste aquello: `dejarHuella` en la primera, `huellaDe` en su candidato.
// (test/historias_a_la_larga_test.dart)
part of 'historias_escenas.dart';

const String _kVideos = 'Todos han visto tus vídeos';
const String _kElPecho = 'Lo del pecho';
const String _kSinDormir = 'Las noches sin dormir';
const String _kNominaDeOtro = 'La nómina de un compañero';
const String _kSueldoSecreto = 'Un sueldo para tus padres';
const String _kServilleta = 'El diez por ciento de la servilleta';

extension EscenasALaLarga on Manager {
  // ── A quién le puede pasar ────────────────────────────────────────────────

  (Fighter?, int, Hecho?)? _candidatoALaLarga(TipoDeHistoria t) {
    if (t.deCasa && !conVida) return null;
    if (conVida) asegurarLosTuyos();
    final Random r = azarDeHistorias;
    final f = currentFighter;
    bool libre(int id) => id > 0 && historias.puedeEmpezar(id, _mesDeHoy, tipo: t);
    (Fighter?, int, Hecho?)? deCasa(bool Function(Cercano) vale) {
      final l = [for (final c in losQueLlaman) if (vale(c) && libre(idDeCercano(c))) c];
      return l.isEmpty ? null : (null, idDeCercano(l[r.nextInt(l.length)]), null);
    }

    (Fighter?, int, Hecho?)? uno(Iterable<Fighter> gente) {
      final l = [for (final x in gente) if (!identical(x, f) && x.name != f.name && x.name != scheduledFight?.opponent.name && libre(idDe(x))) x];
      if (l.isEmpty) return null;
      final Fighter x = l[r.nextInt(l.length)];
      return (x, idDe(x), null);
    }

    final ScheduledFight? sf = scheduledFight;
    final int semanas = sf == null ? 0 : weeksUntilFight();
    final bool normal = sf != null && !sf.isKotsFight && !sf.boxeo && !sf.kick && !sf.reality && !sf.granPrix && !sf.superpelea && !sf.nacional;
    final int fans = f.socialMediaFollowers;
    final int peleas = f.wins + f.losses;
    final fuera = {for (final i in hijosFueraDeCasa) 'hijo.$i'};
    (Fighter?, int, Hecho?)? elRival() {
      final Fighter? x = sf == null ? null : delMundo(sf.opponent.name);
      return x == null || !libre(idDe(x)) ? null : (x, idDe(x), null);
    }

    bool hiciste(String que, int meses) => huellaDe(que, meses) != null;

    switch (t) {
      case TipoDeHistoria.medioHermano:
        return tuEdad > 38 ? null : deCasa((c) => c.papel.padres && c.edad(year) >= tuEdad + 22);
      case TipoDeHistoria.laCasaDelPueblo:
        return deCasa((c) => c.papel.hermanos && c.edad(year) >= 20);
      case TipoDeHistoria.unaCamaDeMas:
        if (vida.hijos > 0 || vida.bebeEnCamino > 0 || vida.estado.index < EstadoSentimental.pareja.index || vida.meses < 12 || tuEdad < 26) return null;
        if (historias.abiertas.any((h) => h.tipo == TipoDeHistoria.noLlega)) return null;
        return deCasa((c) => c.papel == Papel.pareja);
      case TipoDeHistoria.elCorazon:
        return deCasa((c) => (c.papel.padres && c.edad(year) >= 45) || (c.papel.hermanos && c.edad(year) >= 25));
      case TipoDeHistoria.tuMadreYEl:
        if (entrenadorPrincipal == null || tecnicos.oferta != null || casa.estan.any((c) => c.papel == Papel.padre)) return null;
        return deCasa((c) => c.papel == Papel.madre && c.edad(year) <= 68);
      case TipoDeHistoria.noOye:
        return deCasa((c) => c.papel == Papel.hijo && !fuera.contains(c.clave) && c.edad(year) >= 3 && c.edad(year) <= 9);
      case TipoDeHistoria.elQueSeFue:
        return casa.todos.any((c) => c.papel == Papel.padre) ? null : deCasa((c) => c.papel == Papel.madre);
      case TipoDeHistoria.novecientosKm:
        return deCasa((c) => c.papel == Papel.amigo && c.edad(year) >= 20 && !c.cosas.contains('contigo'));
      case TipoDeHistoria.cierraLaFabrica:
        return deCasa((c) =>
            c.papel.padres && c.edad(year) >= 46 && c.edad(year) <= 63 && !const {Oficio.jubilado, Oficio.buscando, Oficio.casa}.contains(c.oficio));
      case TipoDeHistoria.suPaciente:
        return !normal || semanas < 4 || semanas > 14 ? null : deCasa((c) => c.oficio == Oficio.hospital && c.edad(year) >= 21);
      case TipoDeHistoria.unPlatoMas:
        if (sf != null || currentLeague == null || _quienCena() == null) return null;
        return deCasa((c) => c.papel.hermanos && c.edad(year) >= 20 && c.edad(year) <= 42);

      case TipoDeHistoria.laJaulaRota:
        return currentLeague == null || fightsLeftOnContract <= 0 || peleas < 4 ? null : uno(equipo);
      case TipoDeHistoria.elBrazo:
        return peleas < 5 ? null : uno(equipo);
      case TipoDeHistoria.doscientasCamaras:
        return fans < 40000 ? null : uno(equipo);
      case TipoDeHistoria.elSeguro:
        return money < 2000 || peleas < 2 ? null : uno(equipo);
      case TipoDeHistoria.doceVideos:
        return fans < 15000 || f.wins < 6 || f.wins <= f.losses ? null : uno(equipo);
      case TipoDeHistoria.seQuemaSuGimnasio:
        if (currentLeague == null || (currentGym == null && playerGym == null)) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.rank != 0 && x.weightClass == f.weightClass && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y) y,
        ]);
      case TipoDeHistoria.noDuermes:
        return peleas < 4 || sf != null && semanas < 8 ? null : uno(equipo);
      case TipoDeHistoria.laRiada:
        return sf != null && semanas < 12 ? null : uno(equipo);
      case TipoDeHistoria.deLuto || TipoDeHistoria.laLibreta:
        return !normal || semanas < 4 || semanas > 12 ? null : elRival();
      case TipoDeHistoria.sinFotos:
        return peleas < 3 ? null : uno(equipo);
      case TipoDeHistoria.quinceDias:
        return money < 4000 ? null : uno([for (final x in equipo) if (x.pais.isNotEmpty && x.pais != paisDeBase && x.pais != paisDelJugador) x]);
      case TipoDeHistoria.suHijoNoSirve:
        final Tecnico? e = entrenadorPrincipal;
        if (e == null || tecnicos.oferta != null || year - e.nacio < 42) return null;
        final int id = idPorNombre(e.nombre);
        return libre(id) ? (null, id, null) : null;
      case TipoDeHistoria.desdeUnaCama:
        return agentContract == null || currentLeague == null || agentContract!.monthsRemaining < 4 ? null : uno(equipo);
      case TipoDeHistoria.laServilleta:
        return f.wins < 6 || currentContractPurse < 2000 ? null : uno(equipo);
      case TipoDeHistoria.loVioEnTuVideo:
        final FightRecord? u = f.history.where((x) => x.result == 'W').firstOrNull;
        return fans < 30000 || u == null ? null : uno(equipo);
      case TipoDeHistoria.elAdelanto:
        if (currentLeague == null || const {'DWC', 'IMAF'}.contains(currentLeague!.acronym) || currentLeagueOffer != null) return null;
        return fightsLeftOnContract < 1 || fightsLeftOnContract > 4 || f.winStreak < 2 || currentContractPurse < 1000 ? null : uno(equipo);
      case TipoDeHistoria.diezCentimetros:
        return fans < 10000 || money > 400000 ? null : uno(equipo);

      // Lo que decidiste hace años.
      case TipoDeHistoria.elDesmayo:
        return hiciste('corazon', 20) && parado == null ? uno(equipo) : null;
      case TipoDeHistoria.laCicatriz:
        return hiciste('brazo', 84) ? uno(equipo) : null;
      case TipoDeHistoria.tuDoble:
        return hiciste('escaneado', 30) ? uno(equipo) : null;
      case TipoDeHistoria.laFactura:
        return hiciste('seguro', 3) && injuredWeeks >= 7 ? uno(equipo) : null;
      case TipoDeHistoria.videoSiete:
        if (!hiciste('curso', 18) || currentLeague == null) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.rank != 0 && x.weightClass == f.weightClass && x.age <= 28 && x.winStreak >= 1 && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y) y,
        ]);
      case TipoDeHistoria.laEspalda:
        return hiciste('tatuaje', 24) ? uno(equipo) : null;
      case TipoDeHistoria.laPlaza:
        if (!hiciste('riada', 30) || !_puedesPelear || f.rank == 0) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.rank != 0 && x.weightClass == f.weightClass && (x.mediaGeneral - f.mediaGeneral).abs() <= 7 && !companeros.contains(x.name) && !consecuencias.nuncaContra.contains(idDe(x)))
              if (delMundo(x.name) case final Fighter y) y,
        ]);
      default:
        return null;
    }
  }

  // ── Piezas ────────────────────────────────────────────────────────────────

  /// Alguien de tu peso y tu promotora que podría sentarse a tu mesa.
  Fighter? _quienCena() {
    final League? l = currentLeague;
    if (l == null) return null;
    final f = currentFighter;
    return [
      for (final x in getLeagueRanking(l))
        if (x.rank != 0 && x.name != f.name && x.weightClass == f.weightClass && (x.age - f.age).abs() <= 9 && !companeros.contains(x.name) &&
            !rivals.contains(x.name) && !consecuencias.nuncaContra.contains(idDe(x)))
          ?delMundo(x.name),
    ].firstOrNull;
  }

  /// Tu bolsa del contrato, [por] veces mayor sin pasar del techo de la liga.
  /// Vacío si no sube.
  String _subeTuBolsa(double por) {
    final League? l = currentLeague;
    if (l == null || currentContractPurse <= 0) return '';
    final int nueva = min(Manager.techoDeContrato(l), (currentContractPurse * por / 50).round() * 50);
    if (nueva <= currentContractPurse) return '';
    currentContractPurse = nueva;
    return 'Te suben la bolsa.';
  }

  /// Uno más en la familia, con el nombre que dejó apuntado la historia.
  Cercano _nuevoHermano(Historia h, Cercano c, int cerca) {
    final String nombre = consecuencias.deQue[h.tipo.name] ??= _otroNombre(nombresDeCasa(paisDelJugador).ellos);
    return casa.porClave('cerca.medioHermano') ??
        (() {
          final x = Cercano(
            clave: 'cerca.medioHermano',
            nombre: nombre,
            papel: Papel.hermano,
            nacio: max(c.nacio + 17, year - tuEdad - 6),
            oficio: Oficio.buscando,
            semilla: 1 + azarDeHistorias.nextInt(1 << 30),
            cerca: cerca,
            salud: 90,
          );
          casa.todos.add(x);
          ponerHito(TipoHito.vida, 'Conoces a tu hermano $nombre');
          return x;
        })();
  }

  String _otroNombre(List<String> de) {
    final l = [for (final n in de) if (casa.deNombre(n) == null) n];
    return l.isEmpty ? de.first : l[azarDeHistorias.nextInt(l.length)];
  }

  void _lealtadDe(String entrenador, int n) {
    if (entrenadorPrincipal?.nombre == entrenador) cambiarLealtad(entrenador, n);
  }

  _Escena _escenaALaLarga(Historia h, String el) {
    final bool ya = h.etapa != Etapa.encuentro;
    final int via = h.datos['fue'] ?? 0;
    final bool v = h.datos['v'] == 1;
    if (h.tipo.deCasa) {
      final Cercano? c = cercano(h.quien);
      if (c == null || !c.esta) return _cerrar(h);
      return switch (h.tipo) {
        TipoDeHistoria.medioHermano => ya ? _medioHermanoDespues(h, c, via) : _medioHermano(h, c),
        TipoDeHistoria.laCasaDelPueblo => ya ? _delPuebloDespues(h, c, via) : _delPueblo(h, c),
        TipoDeHistoria.unaCamaDeMas => ya ? _camaDespues(h, c) : _cama(h, c),
        TipoDeHistoria.elCorazon => ya ? _corazonDespues(h, c, v) : _corazon(h, c),
        TipoDeHistoria.tuMadreYEl => ya ? _tuMadreDespues(h, c, via, v) : _tuMadre(h, c),
        TipoDeHistoria.noOye => ya ? _noOyeDespues(h, c, via, v) : _noOye(h, c),
        TipoDeHistoria.elQueSeFue => ya ? _seFueDespues(h, c, via, v) : _seFue(h, c),
        TipoDeHistoria.novecientosKm => ya ? _kmDespues(h, c, via) : _km(h, c),
        TipoDeHistoria.cierraLaFabrica => ya ? _fabricaDespues(h, c, via) : _fabrica(h, c),
        TipoDeHistoria.suPaciente => ya ? _pacienteDespues(h, c, via, v) : _paciente(h, c),
        TipoDeHistoria.unPlatoMas => ya ? _platoDespues(h, c, via) : _plato(h, c),
        _ => _cerrar(h),
      };
    }
    if (h.tipo == TipoDeHistoria.suHijoNoSirve) {
      if (entrenadorPrincipal?.nombre != el) return _cerrar(h);
      return ya ? _suHijoDespues(h, el, via, v) : _suHijo(h, el);
    }
    final Fighter? f = persona(h.quien);
    if (f == null || delMundo(f.name) == null) return _cerrar(h);
    if (!const {TipoDeHistoria.deLuto, TipoDeHistoria.laLibreta}.contains(h.tipo) && scheduledFight?.opponent.name == el) return _cerrar(h);
    return switch (h.tipo) {
      TipoDeHistoria.laJaulaRota => ya ? _jaulaDespues(h, f, via, v) : _jaula(h, f),
      TipoDeHistoria.elBrazo => ya ? _brazoDespues(h, el, via) : _brazo(h, el),
      TipoDeHistoria.doscientasCamaras => _camaras(h, el),
      TipoDeHistoria.elSeguro => _seguro(h, el),
      TipoDeHistoria.doceVideos => _videos(h, f),
      TipoDeHistoria.seQuemaSuGimnasio => ya ? _seQuemaDespues(h, f, via) : _seQuema(h, f),
      TipoDeHistoria.noDuermes => ya ? _noDuermesDespues(h, el, via) : _noDuermes(h, el),
      TipoDeHistoria.laRiada => ya ? _riadaDespues(h, el) : _riada(h, el),
      TipoDeHistoria.deLuto => ya ? _lutoDespues(h, el, via) : _luto(h, el),
      TipoDeHistoria.laLibreta => ya ? _libretaDespues(h, el, via, v) : _libreta(h, el),
      TipoDeHistoria.sinFotos => ya ? _sinFotosDespues(h, el, v) : _sinFotos(h, el),
      TipoDeHistoria.quinceDias => ya ? _quinceDiasDespues(h, f, v) : _quinceDias(h, f),
      TipoDeHistoria.desdeUnaCama => ya ? _agenteDespues(h, el, via) : _agente(h, el),
      TipoDeHistoria.laServilleta => ya ? _servilletaDespues(h, via, v) : _servilleta(h, el),
      TipoDeHistoria.loVioEnTuVideo => ya ? _loVioDespues(h, el, via) : _loVio(h, el),
      TipoDeHistoria.elAdelanto => ya ? _adelantoDespues(h, el, via) : _adelanto(h, el),
      TipoDeHistoria.diezCentimetros => _diez(h, el),
      TipoDeHistoria.elDesmayo => ya ? _otraVez(h, el) : _desmayo(h, el),
      TipoDeHistoria.laCicatriz => _cicatriz(h, el),
      TipoDeHistoria.tuDoble => _doble(h, el),
      TipoDeHistoria.laFactura => _factura(h, el),
      TipoDeHistoria.videoSiete => _videoSiete(h, el),
      TipoDeHistoria.laEspalda => _espalda(h, el),
      TipoDeHistoria.laPlaza => _plaza(h, f),
      _ => _cerrar(h),
    };
  }

  // ── TIENE TU NARIZ ────────────────────────────────────────────────────────

  _Escena _medioHermano(Historia h, Cercano c) => _elige(
        'Tiene tu nariz',
        'Un hombre te espera a la salida con una foto vieja. En la foto está ${c.nombre}, ${c.papel.texto}, mucho antes de ti.\n«Creo que soy tu hermano.»',
        ('Llevarle a casa a cenar', () {
          final x = _nuevoHermano(h, c, 50);
          c.acercar(-10);
          asi(Rasgo.sociabilidad, 5);
          _sigue(h, 80, 40, {'fue': 1});
          return _y(['${x.nombre} se sienta en el borde del sofá, como quien no quiere arrugarlo. ${c.nombre} no sale de la cocina.', _deja(this, moral: 3)]);
        }),
        ('Preguntar antes a ${c.nombre}', () {
          c.acercar(6);
          asi(Rasgo.prudencia, 4);
          _sigue(h, 18, 10, {'fue': 0});
          return _y(['Tarda mucho en contestar. «Pensé que no lo sabrías nunca.»', _deja(this, moral: -4)]);
        }),
        ('Decirle que se equivoca', () {
          _sigue(h, 100, 50, {'fue': 2});
          return _y(['Guarda la foto con cuidado. «Tranquilo. Solo quería verte de cerca.»', _deja(this, moral: -5)]);
        }),
      );

  _Escena _medioHermanoDespues(Historia h, Cercano c, int via) {
    if (via == 0) {
      return _elige(
        'Once cartas sin abrir',
        '${c.nombre} saca una caja de zapatos de encima del armario. Hay once cartas, una por cumpleaños.\nNo abrió ninguna.',
        ('Llevárselas a él', () {
          final x = _nuevoHermano(h, c, 62);
          c.acercar(8);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['${x.nombre} las reconoce por la letra. Las leéis en un banco, en orden.', _deja(this, moral: 8)]);
        }),
        ('Dejar la caja donde estaba', () {
          c.acercar(5);
          pesarCadaMes(-1, 8, 'Una caja encima del armario');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['${c.nombre} te da las gracias. Es lo peor que podía decirte.', _deja(this, moral: -5)]);
        }),
      );
    }
    if (via == 2) {
      return _elige(
        'La foto, en portada',
        'Alguien ha publicado la foto vieja al lado de una tuya. La nariz es la misma.\nÉl no ha dicho una palabra. A ${c.nombre} le tiemblan las manos.',
        ('Ir a buscarle', () {
          final x = _nuevoHermano(h, c, 38);
          gestoAnte(Mirada.aficion, 5);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Vive a cuarenta minutos de ti. ${x.nombre} abre la puerta y no se sorprende.', _deja(this, moral: 5, seguidores: _fans(0.02))]);
        }),
        ('Decir que es un montaje', () {
          gestoAnte(Mirada.aficion, -7);
          gestoAnte(Mirada.medios, -6);
          c.acercar(-8);
          acabarHistoria(h, Desenlace.distancia);
          return _y(['Dos días después sale la prueba de sangre. No era un montaje.', _deja(this, moral: -8, seguidores: -_fans(0.04))]);
        }),
      );
    }
    final Cercano? x = casa.porClave('cerca.medioHermano');
    if (x == null || !x.esta) return _cerrar(h);
    return _elige(
      'El domingo pide algo',
      '${x.nombre} lleva meses viniendo los domingos. Hoy no ha tocado el plato.\n«Necesito trabajo. De lo que sea.»',
      ('Que lleve tus cosas', () {
        x
          ..oficio = Oficio.oficina
          ..acercar(16);
        pagarPor(x, 'El sueldo de tu hermano', 450, 18);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Llega antes que nadie y no pierde una maleta. Le pagas ${enDolares(450)} al mes, año y medio.', _deja(this, moral: 4, ritmo: 6, meses: 10, porque: 'Alguien que lleva tus cosas')]);
      }),
      ('No mezclar las cosas', () {
        x.acercar(-18);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Dice que lo entiende. El domingo siguiente llama para avisar de que no viene.', _deja(this, moral: -5)]);
      }),
      ('Presentarle a alguien que contrata', () {
        final bool sale = _suerte(60);
        x
          ..oficio = sale ? Oficio.taller : Oficio.buscando
          ..acercar(sale ? 10 : -4);
        acabarHistoria(h, sale ? Desenlace.amistad : Desenlace.respeto);
        return _y([sale ? 'Empieza en un taller. El primer sueldo se lo gasta en invitaros a todos.' : 'Le hacen una prueba y no le llaman. A ti sí: para pedirte entradas.', _deja(this, moral: sale ? 5 : -2)]);
      }),
    );
  }

  // ── LA CASA DEL PUEBLO ────────────────────────────────────────────────────

  _Escena _delPueblo(Historia h, Cercano c) {
    final int mitad = _pago(1.2, 5000, 60000);
    return _elige(
      'Un tejado con goteras',
      'Vuestro abuelo os ha dejado la casa del pueblo, a medias.\n${c.nombre} quiere venderla ya. Tú aprendiste a andar en ese corral.',
      ('Venderla', () {
        c.acercar(8);
        _sigue(h, 90, 50, {'fue': 0});
        return _y(['Firmáis en diez minutos. Cuatro generaciones en diez minutos.', _deja(this, dinero: mitad, moral: -5)]);
      }),
      ('Decir que no se vende', () {
        c.acercar(-16);
        asi(Rasgo.lealtad, 4);
        h.datos['n'] = mitad;
        _sigue(h, 70, 40, {'fue': 2});
        return _y(['${c.nombre} se levanta sin terminar de comer. «Media casa es mía.»', _deja(this, moral: -3)]);
      }),
      money < mitad + 1500
          ? null
          : ('Comprar su mitad', () {
              c.acercar(7);
              _sigue(h, 90, 50, {'fue': 1});
              return _y(['Te quedas la llave. Pesa más de lo que recordabas.', _deja(this, dinero: -mitad, moral: 5)]);
            }),
    );
  }

  _Escena _delPuebloDespues(Historia h, Cercano c, int via) {
    if (via == 1) {
      return _elige(
        'Aquí no llama nadie',
        'No hay cobertura y el corral sigue igual. Pasas un fin de semana arreglando el tejado y duermes nueve horas.\n${c.nombre} pregunta si puede llevar a los suyos en agosto.',
        ('Que sea suya en verano', () {
          _bien(h, c, 18);
          return _y(['Te manda una foto cada día. En todas hay alguien mojado.', _deja(this, moral: 6)]);
        }),
        ('Guardarla para ti', () {
          _mal(h, c, 8, Desenlace.respeto);
          return _y(['Vuelves cada mes, tú solo, con una manta y una nevera.', _deja(this, moral: 4, fatiga: -20, ritmo: 8, meses: 8, porque: 'La casa del pueblo')]);
        }),
      );
    }
    if (via == 2) {
      final int mitad = h.datos['n'] ?? _pago(1.2, 5000, 60000);
      return _elige(
        'Una carta de su abogado',
        '${c.nombre} no ha llamado. Ha llamado su abogado: o pagas su mitad o la vende un juez.',
        ('Pagarle lo que pide', () {
          _bien(h, c, 6, Desenlace.respeto);
          return _y(['La casa es tuya. El primer invierno se cae medio tejado.', _deja(this, dinero: -_alcanza((mitad * 1.2).round()), moral: 2)]);
        }),
        ('Que la venda el juez', () {
          _mal(h, c, 14);
          return _y(['La compra alguien que no ha estado nunca en el pueblo. Os llega la mitad a cada uno, con prisa y mal pagada.', _deja(this, dinero: (mitad * 0.7).round(), moral: -7)]);
        }),
      );
    }
    return _elige(
      'Un cartel de pisos',
      'Pasas por el pueblo. Donde estaba la casa hay una valla y un cartel con piscina.\nEl limonero sigue en pie, por poco.',
      ('Llevarte el limonero', () {
        _bien(h, c, 10);
        return _y(['Tres hombres, una grúa y ${c.nombre} dando órdenes. Agarra en su terraza.', _deja(this, dinero: -_alcanza(600), moral: 7)]);
      }),
      ('No volver a pasar por allí', () {
        pesarCadaMes(-1, 6, 'La casa que ya no está');
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Das un rodeo de media hora. Lo darás siempre.', _deja(this, moral: -5)]);
      }),
    );
  }

  // ── UNA CAMA DE MÁS ───────────────────────────────────────────────────────

  _Escena _cama(Historia h, Cercano c) {
    final String nino = consecuencias.deQue[h.tipo.name] ??= _otroNombre(kNombresDeHijo);
    return _elige(
      'Una cama de más',
      '${c.nombre} ha ido a una charla sobre niños de acogida. Vuelve con un papel y un nombre: $nino, nueve años, seis meses en vuestra casa.\nNo te lo pide. Lo deja en la nevera.',
      ('Pintar la habitación', () {
        _tension(-14);
        confiar(8);
        c.acercar(12);
        asi(Rasgo.generosidad, 6);
        _sigue(h, 84, 14, {'fue': 1});
        return _y(['$nino llega con una bolsa de basura por maleta. La primera noche duerme con los zapatos puestos.', _deja(this, moral: 4, ritmo: -10, meses: 6, porque: 'Un niño de acogida en casa')]);
      }),
      ('Quitar el papel de la nevera', () {
        _tension(14);
        confiar(-8);
        c.acercar(-12);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['El imán se queda ahí, sin sujetar nada. ${c.nombre} no lo mueve.', _deja(this, moral: -5)]);
      }),
      ('Probar los fines de semana', () {
        _tension(-4);
        c.acercar(4);
        _sigue(h, 84, 14, {'fue': 2});
        return _y(['$nino llega los viernes y se va los domingos. Los domingos no cena.', _deja(this, moral: 2, ritmo: -5, meses: 6, porque: 'Un niño de acogida en casa')]);
      }),
    );
  }

  _Escena _camaDespues(Historia h, Cercano c) {
    final String nino = consecuencias.deQue[h.tipo.name] ?? '';
    if (nino.isEmpty || !vida.conPareja || vida.hijos > 0) return _cerrar(h);
    return _elige(
      'Seis meses después',
      'Han llamado: $nino se va el viernes a otra casa. O se queda para siempre, si firmáis.\nHace dos días que no deshace la cama.',
      ('Firmar', () {
        adoptar(nino, 9);
        _tension(-16);
        confiar(10);
        c.acercar(14);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Firma él también, con su nombre y el tuyo detrás. $nino ya es tu hijo.', _deja(this, moral: 12, ritmo: -9, meses: 10, porque: 'Ser padre de golpe')]);
      }),
      ('Despedirle bien', () {
        _tension(12);
        c.acercar(-12);
        pesarCadaMes(-1, 8, 'La habitación pintada');
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Le compras una maleta de verdad y metes dentro tu sudadera, la que siempre te quitaba. ${c.nombre} no baja a la puerta.', _deja(this, moral: -10)]);
      }),
    );
  }

  // ── UNO DE CADA DOS ───────────────────────────────────────────────────────

  _Escena _corazon(Historia h, Cercano c) => _elige(
        'Uno de cada dos',
        'A ${c.nombre} le han encontrado algo en el corazón. Viene de familia.\nEl médico te da un volante a ti también. «En casa, uno de cada dos.»',
        ('Hacerte la prueba', () {
          asi(Rasgo.prudencia, 5);
          c.acercar(6);
          _sigue(h, 8, 6, {'fue': 1, 'v': _suerte(38) ? 1 : 0});
          return _y(['Tumbado, con cables en el pecho. El aparato tarda mucho en callarse.', _deja(this, dinero: -_alcanza(_pago(0.04, 200, 2500)), moral: -3)]);
        }),
        ('Guardar el volante en la bolsa', () {
          asi(Rasgo.prudencia, -6);
          dejarHuella('corazon');
          pesarCadaMes(-1, 10, 'Un volante sin usar');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Debajo de las vendas, donde no se ve. A ${c.nombre} le dices que ya has pedido hora.', _deja(this, moral: -3)]);
        }),
      );

  _Escena _corazonDespues(Historia h, Cercano c, bool v) => v
      ? _elige(
          'El médico no sonríe',
          'Lo tienes. Leve, de momento.\n«Puede seguir peleando. A un hijo mío le diría que no.»',
          ('Seguir, con una revisión cada mes', () {
            pagarCadaMes('El cardiólogo', -300, 24);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Pagas ${enDolares(300)} al mes por que alguien te escuche el pecho. Aprendes a parar antes.', _deja(this, moral: -4, cardio: -1, disciplina: 2, techo: -1, porque: 'El corazón')]);
          }),
          ('Parar medio año y operarte', () {
            final String pelea = parar(90, 'La operación del corazón');
            c.acercar(12);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Medio año sin entrenar. ${c.nombre} y tú tenéis la misma cicatriz.', pelea.trimRight(), _deja(this, dinero: -_alcanza(_pago(0.4, 4000, 45000)), moral: -6, cardio: 2)]);
          }),
        )
      : _elige(
          'Tú no',
          'Ni rastro. Se lo cuentas a ${c.nombre} y no sabéis qué cara poner ninguno de los dos.',
          ('Pagarle el mejor hospital', () {
            c.salud = min(99, c.salud + 14);
            _bien(h, c, 12);
            return _y(['Protesta por el precio desde la camilla. Sale andando.', _deja(this, dinero: -_alcanza(_pago(0.35, 3000, 40000)), moral: 6)]);
          }),
          ('Ir a cada revisión', () {
            c.salud = min(99, c.salud + 5);
            _bien(h, c, 20);
            return _y(['Conoces ya a todas las enfermeras. Una te pide que no le pegues a la máquina de bebidas.', _deja(this, moral: 5, ritmo: -7, meses: 5, porque: 'Los martes, en el hospital')]);
          }),
        );

  _Escena _desmayo(Historia h, String el) => _elige(
        'El techo del gimnasio',
        'Estabas en el saco. Ahora ves el techo, y a $el sujetándote la cabeza.\nEn el fondo de la bolsa sigue el volante, doblado en cuatro.',
        ('Ir hoy al médico', () {
          final bool grave = _suerte(60);
          final String pelea = parar(grave ? 90 : 20, 'El corazón');
          acabarHistoria(h, Desenlace.respeto);
          return _y([
            grave ? '«Con la prueba, hace años, esto era una tarde.» Medio año sin entrenar.' : '«Ha tenido suerte. Hoy.» Cuarenta días sin tocar un saco.',
            pelea.trimRight(),
            _deja(this, dinero: -_alcanza(_pago(grave ? 0.5 : 0.15, 2500, 50000)), moral: -7, techo: grave ? -2 : 0, porque: 'El corazón'),
          ]);
        }),
        ('Decir que no has comido', () {
          asi(Rasgo.prudencia, -5);
          _sigue(h, 45, 30, {'fue': 1});
          return _y(['Te comes un plátano delante de todos. $el no se lo cree.', pelearPeor(3, 10, _kElPecho), _deja(this, moral: -5)]);
        }),
      );

  _Escena _otraVez(Historia h, String el) => _elige(
        'Otra vez el techo',
        'Esta vez ha sido en mitad de un asalto. $el ha llamado a la ambulancia antes de que abrieras los ojos.',
        ('Dejar que te operen', () {
          dejarDePelearPeor(_kElPecho);
          final String pelea = parar(90, 'La operación del corazón');
          gestoAnte(Mirada.gimnasio, 4);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Medio año sin entrenar. $el va a verte los domingos y te cuenta quién ha ocupado tu saco.', pelea.trimRight(), _deja(this, dinero: -_alcanza(_pago(0.5, 5000, 60000)), moral: -8, techo: -2, porque: 'El corazón')]);
        }),
        ('Firmar el alta y salir andando', () {
          asi(Rasgo.perseverancia, 5);
          gestoAnte(Mirada.gimnasio, -6);
          acabarHistoria(h, Desenlace.distancia);
          pesarCadaMes(-2, 12, 'Un corazón que avisa');
          return _y(['En la acera te tomas el pulso con dos dedos. Lo harás todos los días.', pelearPeor(5, 14, _kElPecho), _deja(this, moral: -6, techo: -1, porque: 'El corazón')]);
        }),
      );

  // ── DOS PLATOS EN EL FREGADERO ────────────────────────────────────────────

  _Escena _tuMadre(Historia h, Cercano c) {
    final String? e = entrenadorPrincipal?.nombre;
    if (e == null) return _cerrar(h);
    consecuencias.deQue[h.tipo.name] = e;
    return _elige(
      'Dos platos en el fregadero',
      'Vas a casa de ${c.nombre} sin avisar. Hay dos platos en el fregadero y una chaqueta que conoces.\nEs la de $e, tu entrenador.',
      ('Sacar un tercer plato', () {
        c.acercar(14);
        cambiarLealtad(e, 14);
        _sigue(h, 90, 50, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
        return _y(['Nadie sabe qué decir hasta el postre. Luego no os calláis.', _deja(this, moral: 3)]);
      }),
      ('Pedirle a $e que lo deje', () {
        c.acercar(-10);
        cambiarLealtad(e, -20);
        _sigue(h, 90, 50, {'fue': 0});
        return _y(['Lo deja. En el gimnasio ya solo te habla de la guardia.', _deja(this, moral: -4, ritmo: -9, meses: 7, porque: 'Un silencio con tu entrenador')]);
      }),
      ('Irte sin que te vean', () {
        pesarCadaMes(-1, 6, 'Lo que viste en el fregadero');
        _sigue(h, 90, 50, {'fue': 1, 'v': _suerte(40) ? 1 : 0});
        return _y(['Cierras despacio. A la mañana siguiente, $e lleva la chaqueta puesta.', _deja(this, moral: -3)]);
      }),
    );
  }

  _Escena _tuMadreDespues(Historia h, Cercano c, int via, bool v) {
    final String e = consecuencias.deQue[h.tipo.name] ?? '';
    if (e.isEmpty) return _cerrar(h);
    if (via == 0) {
      return _elige(
        'Cena sola',
        '${c.nombre} no te lo reprocha. Te lo cuenta su vecina: desde aquello cena sola, con la tele puesta.',
        ('Decirle que te equivocaste', () {
          _lealtadDe(e, 22);
          _bien(h, c, 18);
          dejarDeNotar('Un silencio con tu entrenador');
          return _y(['«Ya eres mayor», dice. El viernes hay dos platos otra vez.', _deja(this, moral: 6)]);
        }),
        ('Cenar con ella los jueves', () {
          _bien(h, c, 12, Desenlace.respeto);
          return _y(['Tres platos distintos y ninguna pregunta. Ella recoge; tú secas.', _deja(this, moral: 3, ritmo: -4, meses: 6, porque: 'Los jueves, con tu madre')]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Una invitación escrita a mano',
        '${c.nombre} y $e se casan en abril. Ella ha escrito tu nombre dos veces, por los nervios.',
        ('Llevarla del brazo', () {
          _lealtadDe(e, 18);
          _bien(h, c, 18);
          ponerHito(TipoHito.vida, 'Se casa tu madre');
          return _y(['$e te mira como en los descansos: «respira».', _deja(this, moral: 11)]);
        }),
        ('Sentarte al fondo', () {
          _lealtadDe(e, -8);
          _mal(h, c, 8, Desenlace.respeto);
          return _y(['Aplaudes cuando aplauden. Te vas antes del baile.', _deja(this, moral: -4)]);
        }),
      );
    }
    return _elige(
      'Los dos te preguntan por el otro',
      '${c.nombre} y $e ya no se hablan. Ella quiere saber si él está bien. Él, si ella pregunta.\nTú estás en medio.',
      ('Ponerte del lado de tu madre', () {
        _lealtadDe(e, -22);
        _bien(h, c, 14);
        return _y(['$e lo entiende. Entenderlo no le hace gracia.', _deja(this, moral: -2, ritmo: -7, meses: 5, porque: 'Un entrenador dolido')]);
      }),
      ('No llevar recados', () {
        _lealtadDe(e, 6);
        _mal(h, c, 9, Desenlace.respeto);
        return _y(['«Pregúntaselo tú», repites, a los dos. Tardan un mes en hacerlo.', _deja(this, disciplina: 1)]);
      }),
    );
  }

  // ── NO SE HA GIRADO ───────────────────────────────────────────────────────

  _Escena _noOye(Historia h, Cercano c) => _elige(
        'No se ha girado',
        'Se te cae una bandeja a dos metros de ${c.nombre}. No se gira.\nEl médico lo confirma: no oye casi nada, y no sabe desde cuándo.',
        ('Operarle', () {
          c.acercar(4);
          _sigue(h, 40, 20, {'fue': 1, 'v': _suerte(65) ? 1 : 0});
          return _y(['Cuatro horas de quirófano. Pasas las cuatro de pie.', _deja(this, dinero: -_alcanza(_pago(0.5, 4000, 60000)), moral: -4, fatiga: 6)]);
        }),
        ('Aprender todos a hablar con las manos', () {
          c.acercar(16);
          asi(Rasgo.paciencia, 6);
          _sigue(h, 70, 30, {'fue': 2});
          return _y(['Tres noches por semana, con una profesora que se ríe de tus dedos torcidos.', _deja(this, moral: 3, ritmo: -11, meses: 8, porque: 'Aprender a hablar con las manos')]);
        }),
        ('Pedir otra opinión', () {
          c.acercar(-4);
          _sigue(h, 80, 30, {'fue': 0});
          return _y(['Te dan cita para dentro de cinco meses. La coges.', _deja(this, moral: -5)]);
        }),
      );

  _Escena _noOyeDespues(Historia h, Cercano c, int via, bool v) {
    if (via == 2) {
      return _elige(
        'Desde la primera fila',
        '${c.nombre} te corrige los gestos con cara de profesor. En su clase ya hay seis niños que saben decir «otra vez» sin voz.',
        ('Que te hable desde la grada', () {
          _bien(h, c, 14);
          return _y(['Mientras los demás gritan, tú le miras las manos. Lo entiendes todo.', _deja(this, moral: 9, iq: 1)]);
        }),
        ('Contarlo para que otros aprendan', () {
          gestoAnte(Mirada.aficion, 8);
          _bien(h, c, 5);
          return _y(['El vídeo os lo piden cuarenta colegios. ${c.nombre} se aburre a la tercera entrevista.', _deja(this, moral: 5, seguidores: _fans(0.05))]);
        }),
      );
    }
    if (via == 0) {
      return _elige(
        'La misma respuesta, cinco meses después',
        'La segunda opinión es igual que la primera. En el colegio dicen que ${c.nombre} va un curso por detrás.',
        ('Operarle ya', () {
          _bien(h, c, 8, Desenlace.respeto);
          return _y(['Sale bien. Lo primero que oye es a ti pidiéndole perdón.', _deja(this, dinero: -_alcanza(_pago(0.55, 4500, 65000)), moral: 4)]);
        }),
        ('Un profesor en casa', () {
          pagarPor(c, 'Un profesor en casa', 400, 14);
          _bien(h, c, 9, Desenlace.respeto);
          return _y(['Pagas ${enDolares(400)} al mes, catorce meses. A veces te sientas a su lado y aprendes tú.', _deja(this, moral: 3)]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Lo primero que oye',
        'Le encienden el aparato. ${c.nombre} mira la puerta, el suelo, tu boca.\n«¿Siempre ha sonado así?»',
        ('Enseñarle todos los ruidos', () {
          _bien(h, c, 14);
          return _y(['Un tren, un perro, tus nudillos en la mesa. Se queda con el perro.', _deja(this, moral: 11)]);
        }),
        ('Volver a casa sin hablar', () {
          _bien(h, c, 9);
          return _y(['Demasiado para un día. Apoya la oreja en tu pecho y se duerme.', _deja(this, moral: 7, fatiga: -10)]);
        }),
      );
    }
    return _elige(
      'El aparato, en un cajón',
      'No ha funcionado. ${c.nombre} lo ha guardado con los calcetines.\n«Me gustaba más antes», dice, demasiado alto.',
      ('Intentarlo otra vez', () {
        final bool sale = _suerte(50);
        sale ? _bien(h, c, 8) : _mal(h, c, 8);
        return _y([sale ? 'Otro médico, otro aparato. Esta vez se gira.' : 'Otro médico, otro aparato, el mismo cajón.', _deja(this, dinero: -_alcanza(_pago(0.4, 3000, 45000)), moral: sale ? 9 : -9)]);
      }),
      ('Aprender tú sus manos', () {
        _bien(h, c, 20);
        return _y(['Tardas medio año en contarle un chiste. Se ríe antes de que acabes.', _deja(this, moral: 6, ritmo: -9, meses: 6, porque: 'Aprender a hablar con las manos')]);
      }),
    );
  }

  // ── VEINTE AÑOS TARDE ─────────────────────────────────────────────────────

  _Escena _seFue(Historia h, Cercano c) => _elige(
        'Veinte años tarde',
        'Alguien ha dejado una nota para ti. La firma «papá».\nSe fue cuando tenías seis años. ${c.nombre} nunca ha dicho su nombre delante de ti.',
        ('Quedar con él', () {
          c.acercar(-8);
          _sigue(h, 30, 20, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
          return _y(['Habla de ti como si hubiera estado. Se sabe tu vida por los periódicos.', _deja(this, moral: -2)]);
        }),
        ('Romper la nota', () {
          c.acercar(6);
          asi(Rasgo.ego, 4);
          _sigue(h, 110, 50, {'fue': 0});
          return _y(['En cuatro trozos. Luego te pasas la noche sabiendo en qué papelera están.', _deja(this, moral: -4)]);
        }),
        ('Enseñársela a ${c.nombre}', () {
          c.acercar(10);
          _sigue(h, 30, 20, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
          return _y(['La lee de pie. «Ve. Pero no le prestes nada.»', _deja(this, moral: 1)]);
        }),
      );

  _Escena _seFueDespues(Historia h, Cercano c, int via, bool v) {
    if (via == 0) {
      return _elige(
        'Una caja a tu nombre',
        'Tu padre ha muerto. Llega una caja llena de recortes. Sales en todos, también en los de los días malos.',
        ('Abrirla con ${c.nombre}', () {
          _bien(h, c, 16);
          return _y(['En el fondo hay una foto de los tres. Ella no la tenía.', _deja(this, moral: 3)]);
        }),
        ('Guardarla cerrada', () {
          pesarCadaMes(-1, 10, 'La caja de tu padre');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Va contigo a cada mudanza. Nunca la abres.', _deja(this, moral: -8, disciplina: 1)]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Por qué ha venido ahora',
        'Está enfermo. No te lo dice: se le cae un informe al sacar la cartera.\nLe quedan meses.',
        ('Estar con él hasta el final', () {
          c.acercar(-5);
          asi(Rasgo.generosidad, 7);
          acabarHistoria(h, Desenlace.amistad);
          ponerHito(TipoHito.vida, 'Te despides de tu padre');
          return _y(['Un otoño entero. No le perdonas, pero le sujetas la mano.', _deja(this, moral: -4, ritmo: -12, meses: 5, porque: 'Un otoño en el hospital')]);
        }),
        ('Despedirte hoy', () {
          c.acercar(4);
          acabarHistoria(h, Desenlace.pasado);
          pesarCadaMes(-1, 6, 'Una despedida corta');
          return _y(['Un apretón de manos. Tiene la derecha igual que tú.', _deja(this, moral: -6)]);
        }),
      );
    }
    return _elige(
      'Lo que venía a buscar',
      'Debe dinero. Te lo dice el tercer día, mirando la mesa.\nNo es mucho para ti. Para él es todo.',
      ('Pagarlo y no verle más', () {
        c.acercar(-6);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Cuenta los billetes delante de ti. No levanta la vista.', _deja(this, dinero: -_alcanza(_pago(0.3, 2000, 25000)), moral: -5)]);
      }),
      ('Levantarte de la mesa', () {
        _bien(h, c, 8, Desenlace.pasado);
        gestoAnte(Mirada.medios, 3);
        return _y(['A la semana lo cuenta en una revista, con fotos tuyas de cuando tenías cinco años.', _deja(this, moral: -6, seguidores: _fans(0.03))]);
      }),
    );
  }

  // ── NOVECIENTOS KILÓMETROS ────────────────────────────────────────────────

  _Escena _km(Historia h, Cercano c) => _elige(
        'Novecientos kilómetros',
        'Las tres de la mañana. ${c.nombre} llama desde una gasolinera, a novecientos kilómetros. Llevaba dos meses sin contestar a nadie.\n«Ven a por mí.»\n$_yHayPelea'.trimRight(),
        ('Coger las llaves', () {
          c.acercar(20);
          asi(Rasgo.lealtad, 7);
          _sigue(h, 14, 10, {'fue': 1});
          return _y(['Amanece por el camino. Está sentado en un bordillo, con una mochila de niño.', _deja(this, moral: 4, fatiga: 14)]);
        }),
        ('Mandarle un billete', () {
          c.acercar(-7);
          _sigue(h, 12, 10, {'fue': 0});
          return _y(['Autobús de las siete, ventanilla. «Vale», dice. Cuelga él.', _deja(this, dinero: -_alcanza(150), moral: -3)]);
        }),
        ('Avisar a su familia', () {
          c.acercar(-12);
          asi(Rasgo.responsabilidad, 4);
          _sigue(h, 70, 30, {'fue': 2});
          return _y(['Van sus padres. En el coche de vuelta nadie pone la radio.', _deja(this, moral: -2)]);
        }),
      );

  _Escena _kmDespues(Historia h, Cercano c, int via) {
    if (via == 1) {
      return _elige(
        'La habitación del fondo',
        '${c.nombre} lleva un mes en tu casa. Hoy se ha afeitado y ha hecho la cena.\nPregunta si puede quedarse hasta el verano.',
        ('Hasta el verano', () {
          if (vida.conPareja) _tension(10);
          _bien(h, c, 14);
          return _y(['Arregla la persiana, el grifo y una puerta que no estaba rota.', _deja(this, moral: 6, ritmo: -5, meses: 5, porque: 'Un amigo en la habitación del fondo')]);
        }),
        ('Buscarle un piso', () {
          pagarPor(c, 'El alquiler de un amigo', 350, 8);
          _bien(h, c, 5, Desenlace.respeto);
          return _y(['Un cuarto con ventana. Le pagas ${enDolares(350)} al mes hasta que pueda él.', _deja(this, moral: 3)]);
        }),
      );
    }
    if (via == 2) {
      return _elige(
        'Te lo cuenta su madre',
        'Está mejor. Come, duerme y trabaja por las mañanas.\nNo quiere hablar contigo. «Te llamó a ti», dice su madre.',
        ('Ir a verle igual', () {
          final bool bien = _suerte(60);
          bien ? _bien(h, c, 24) : _mal(h, c, 14);
          return _y([bien ? 'Te deja en la puerta diez minutos. Luego abre.' : 'Se ve luz por debajo de la puerta. No abre.', _deja(this, moral: bien ? 8 : -7)]);
        }),
        ('Escribirle', () {
          _bien(h, c, 6, Desenlace.respeto);
          return _y(['Dos folios. Contesta a los tres meses, con una palabra: «Vale».', _deja(this, moral: 1)]);
        }),
      );
    }
    return _elige(
      'Un asiento vacío',
      'La compañía te devuelve el billete. ${c.nombre} no subió al autobús.\nEl teléfono está apagado.',
      ('Ir a buscarle', () {
        final String pelea = parar(6, 'Buscar a un amigo');
        final bool sale = _suerte(65);
        sale ? _bien(h, c, 26) : _mal(h, c, 6, Desenlace.pasado);
        return _y([sale ? 'Doce días y once pueblos. Está fregando platos en un hostal. «Has venido», dice.' : 'Doce días y once pueblos. En el último le habían visto el día antes.', pelea.trimRight(), _deja(this, moral: sale ? 9 : -9, fatiga: 8)]);
      }),
      ('Esperar a que llame', () {
        _mal(h, c, 45);
        pesarCadaMes(-2, 8, 'Un teléfono apagado');
        return _y(['Llama en primavera, a otra persona.', _deja(this, moral: -8)]);
      }),
    );
  }

  // ── TREINTA AÑOS Y UNA CAJA ───────────────────────────────────────────────

  _Escena _fabrica(Historia h, Cercano c) => _elige(
        'Treinta años y una caja',
        'Han cerrado donde trabajaba ${c.nombre}, ${c.papel.texto}. Volvió a casa con una caja y la taza de siempre.\nA ti te dice que está de vacaciones.',
        ('Pagarle un sueldo sin que lo sepa', () {
          c.oficio = Oficio.oficina;
          pagarPor(c, _kSueldoSecreto, 600, 20);
          _sigue(h, 80, 40, {'fue': 1});
          return _y(['Le llega una carta de una empresa que te has inventado. Trabajará desde casa, contando cajas. Son ${enDolares(600)} al mes.', _deja(this, moral: 3)]);
        }),
        ('Ofrecerle trabajo contigo', () {
          c
            ..oficio = Oficio.gimnasio
            ..acercar(8);
          pagarPor(c, _kSueldoSecreto, 500, 20);
          _sigue(h, 70, 40, {'fue': 2});
          return _y(['«No quiero limosna.» Al día siguiente está allí a las siete, con la fiambrera. Cobra ${enDolares(500)} al mes.', _deja(this, moral: 4)]);
        }),
        ('Seguirle la mentira', () {
          c
            ..oficio = Oficio.buscando
            ..acercar(-4);
          _sigue(h, 45, 25, {'fue': 0});
          return _y(['«Qué bien, vacaciones.» Los dos miráis la taza.', _deja(this, moral: -5)]);
        }),
      );

  _Escena _fabricaDespues(Historia h, Cercano c, int via) {
    if (via == 1) {
      return _elige(
        'La dirección de la empresa',
        '${c.nombre} ha ido a dar las gracias en persona. En esa dirección hay una peluquería.\nTe espera en tu portal con la carta en la mano.',
        ('Reconocerlo', () {
          dejarDePagarPor(c, _kSueldoSecreto);
          c.oficio = Oficio.buscando;
          final bool bien = _suerte(55);
          bien ? _bien(h, c, 14) : _mal(h, c, 16);
          return _y([bien ? '«Contaba las cajas de verdad», dice, y le da la risa.' : '«Contaba las cajas de verdad.» Te devuelve hasta el último sobre.', _deja(this, moral: bien ? 6 : -8)]);
        }),
        ('Jurar que será un error', () {
          asi(Rasgo.responsabilidad, -4);
          _mal(h, c, 10);
          return _y(['Asiente. Desde ese día firma las hojas con otro nombre, por si te das cuenta.', _deja(this, moral: -5)]);
        }),
      );
    }
    if (via == 2) {
      return _elige(
        'Llega antes que tú',
        '${c.nombre} abre, barre y discute el precio de las toallas. Ha ahorrado más de lo que cobra.\nAhora también opina de cómo trabajas.',
        ('Dejarle opinar', () {
          _bien(h, c, 16);
          return _y(['Una de cada diez veces tiene razón. Esa vez la repite todo el mes.', _deja(this, moral: 6, ritmo: 5, meses: 8, porque: 'Alguien que te mira de cerca')]);
        }),
        ('Pedirle que se quede en la oficina', () {
          _mal(h, c, 9, Desenlace.respeto);
          return _y(['Cierra la puerta con cuidado. Las toallas vuelven a subir de precio.', _deja(this, disciplina: 1, moral: -2)]);
        }),
      );
    }
    return _elige(
      'Un banco del parque',
      'Son las once de un martes. ${c.nombre} está en un banco, con la ropa de trabajar y la fiambrera cerrada.\nNo te ha visto.',
      ('Sentarte a su lado', () {
        c.oficio = Oficio.reparto;
        _bien(h, c, 20);
        return _y(['Compartís la fiambrera. En abril encuentra algo: repartir. Conoce todas las calles.', _deja(this, moral: 6)]);
      }),
      ('Cambiar de acera', () {
        _mal(h, c, 6);
        pesarCadaMes(-1, 9, 'Un banco del parque');
        return _y(['Le ahorras el mal trago. A ti no.', _deja(this, moral: -7)]);
      }),
    );
  }

  // ── SU PACIENTE DE LAS SEIS ───────────────────────────────────────────────

  _Escena _paciente(Historia h, Cercano c) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null) return _cerrar(h);
    final String rival = sf.opponent.name;
    consecuencias.deQue[h.tipo.name] = rival;
    return _elige(
      'Su paciente de las seis',
      '${c.nombre} trabaja en el hospital. Esta tarde ha entrado en consulta $rival, tu rival.\n«No puedo contarte nada», dice. Y se queda en la puerta.',
      ('Hablar de otra cosa', () {
        c.acercar(9);
        asi(Rasgo.profesionalidad, 6);
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['Cenáis lentejas y habláis del tiempo. No le quitas el ojo de encima.', _deja(this, disciplina: 1)]);
      }),
      ('Preguntarle qué tiene', () {
        c.acercar(-9);
        sf.videoDelRival = true;
        asi(Rasgo.ambicion, 5);
        _sigueTrasPelear(h, {'fue': 1, 'v': _suerte(48) ? 1 : 0});
        return _y(['«La rodilla izquierda.» Lo dice tan bajo que casi no lo oyes. Ahora sabes lo que esconde.', _deja(this, moral: -2)]);
      }),
      ('Pedirle que no le atienda más', () {
        c.acercar(-4);
        _sigueTrasPelear(h, {'fue': 2});
        return _y(['Cambia el turno con alguien. En el hospital preguntan por qué.', _deja(this, moral: -1)]);
      }),
    );
  }

  _Escena _pacienteDespues(Historia h, Cercano c, int via, bool v) {
    final String rival = consecuencias.deQue[h.tipo.name] ?? '';
    if (rival.isEmpty) return _cerrar(h);
    return _trasPelear(h, (gano, r) {
      if (via == 1 && v) {
        final int abogado = _pago(0.12, 1200, 15000);
        return _elige(
          'Quién abrió ese historial',
          'El hospital ha revisado quién miró la ficha de $rival después de su turno.\nHan citado a ${c.nombre} el lunes a las ocho.',
          ('Decir que se lo pediste tú', () {
            gestoAnte(Mirada.promotores, -8);
            gestoAnte(Mirada.aficion, -8);
            enfriarLasOfertas(20);
            _bien(h, c, 12, Desenlace.respeto);
            return _y(['${c.nombre} conserva el trabajo. Tú sales en todas partes. Tardarán en volver a llamarte.', _deja(this, promotora: -12, moral: -4, seguidores: -_fans(0.05))]);
          }),
          ('Pagarle un abogado', () {
            final bool sale = _suerte(45);
            if (!sale) c.oficio = Oficio.buscando;
            sale ? _bien(h, c, 4, Desenlace.respeto) : _mal(h, c, 20);
            return _y([sale ? 'Un mes sin sueldo y una nota en su expediente. No vuelve a hablarte del trabajo.' : 'Años de turnos y una caja de cartón. ${c.nombre} se queda sin trabajo.', _deja(this, dinero: -_alcanza(abogado), moral: sale ? -3 : -10)]);
          }),
        );
      }
      if (via == 1) {
        return _elige(
          'Nadie se ha enterado',
          gano ? 'Le has buscado la rodilla toda la noche. ${c.nombre} apagó la tele en el primer asalto.' : 'Ni sabiendo lo de la rodilla. ${c.nombre} apagó la tele en el primer asalto.',
          ('Pedirle perdón', () {
            _bien(h, c, 14, Desenlace.respeto);
            return _y(['«A ti te lo perdono. A mí, ya veré.»', _deja(this, moral: -1)]);
          }),
          ('Decirle que nadie lo sabrá', () {
            _mal(h, c, 14);
            return _y(['«Lo sé yo.» Pide el traslado a otra planta.', _deja(this, moral: gano ? 2 : -5)]);
          }),
        );
      }
      if (via == 2) {
        return _elige(
          'El turno de noche',
          'Por pedir aquel cambio, a ${c.nombre} le han dado las noches. Cena a las siete de la mañana.',
          ('Desayunar a esa hora', () {
            _bien(h, c, 16);
            return _y(['Tu desayuno y su cena, en la misma mesa. Os dais las buenas noches al revés.', _deja(this, moral: 5, ritmo: -5, meses: 4, porque: 'Madrugar para verle')]);
          }),
          ('Decirle que valió la pena', () {
            _mal(h, c, 11);
            return _y(['«A mí no me lo preguntaste.»', _deja(this, moral: -3)]);
          }),
        );
      }
      return _elige(
        'Lo que dice de ti en consulta',
        '$rival vuelve a que le miren la rodilla. Le cuenta a ${c.nombre} que eres de los pocos que pelean limpio.\nNo sabe con quién habla.',
        ('Decirle quién es', () {
          calentar(rival, -25);
          gestoAnte(Mirada.deportiva, 6);
          _bien(h, c, 6);
          return _y(['$rival tarda en entenderlo. Luego te manda un mensaje: «Podías haberlo sabido».', _deja(this, moral: 7)]);
        }),
        ('Que no lo sepa nunca', () {
          _bien(h, c, 13);
          return _y(['Es vuestro secreto. El único que no pesa.', _deja(this, moral: 5)]);
        }),
      );
    });
  }

  // ── UN PLATO MÁS ──────────────────────────────────────────────────────────

  _Escena _plato(Historia h, Cercano c) {
    final Fighter? x = _quienCena();
    if (x == null) return _cerrar(h);
    final String otro = x.name;
    consecuencias.deQue[h.tipo.name] = otro;
    return _elige(
      'Un plato más el domingo',
      '${c.nombre} trae a alguien a cenar. Es $otro: tu peso y tu promotora.\nOs dais la mano un segundo de más.',
      ('Prometer que no pelearéis', () {
        consecuencias.nuncaContra.add(idDe(x));
        c.acercar(14);
        asi(Rasgo.lealtad, 6);
        _sigue(h, 90, 50, {'fue': 0});
        return _y(['Contra quien sea, nunca entre vosotros. ${c.nombre} respira y pasa el pan.', _deja(this, moral: 4)]);
      }),
      ('Avisar de que es trabajo', () {
        c.acercar(-7);
        _sigue(h, 70, 40, {'fue': 1});
        return _y(['«Si nos juntan, nos juntan.» $otro asiente. ${c.nombre} se levanta a por agua y tarda.', _deja(this, disciplina: 1)]);
      }),
      ('Pedirle a ${c.nombre} que lo deje', () {
        c.acercar(-22);
        calentar(otro, 12);
        _sigue(h, 90, 50, {'fue': 2});
        return _y(['«¿Tú te estás oyendo?» El domingo siguiente sobran dos platos.', _deja(this, moral: -6)]);
      }),
    );
  }

  _Escena _platoDespues(Historia h, Cercano c, int via) {
    final String otro = consecuencias.deQue[h.tipo.name] ?? '';
    final Fighter? x = delMundo(otro);
    if (x == null) return _cerrar(h);
    if (via == 2) {
      return _elige(
        'Se casan en abril',
        'No lo dejó. Te enteras por una foto: ${c.nombre} y $otro, con dos anillos.\nNo hay sobre con tu nombre.',
        ('Presentarte en la boda', () {
          consecuencias.nuncaContra.add(idDe(x));
          calentar(otro, -30);
          _bien(h, c, 30);
          return _y(['Hay un sitio vacío en la primera mesa. Llevaba toda la mañana guardado.\nEn la jaula, nunca entre vosotros.', _deja(this, moral: 9)]);
        }),
        ('Mandar un regalo', () {
          _mal(h, c, 6);
          return _y(['Lo devuelven sin abrir. El envío lo pagas dos veces.', _deja(this, dinero: -_alcanza(400), moral: -6)]);
        }),
      );
    }
    // Ya no sois del mismo peso o de la misma casa: esa pelea no la pide nadie.
    if (x.rank == 0 || x.weightClass != currentFighter.weightClass || _ligaDe(x)?.acronym != currentLeague?.acronym) return _cerrar(h);
    if (!_puedesPelear) return _espera(h, 10);
    void pelea(double por) {
      consecuencias.nuncaContra.remove(idDe(x));
      firmarPelea(x, avances: 26, por: por);
    }

    if (via == 0) {
      return _elige(
        'La pelea que pide todo el mundo',
        'La promotora pone una vez y media tu bolsa en la mesa. El rival es $otro.\n${c.nombre} te ha mandado una foto del domingo. Nada más.',
        ('Mantener la palabra', () {
          enfriarLasOfertas(16);
          _bien(h, c, 16);
          return _y(['Dices que no y no explicas por qué. Tardarán en volver a llamarte.', _deja(this, promotora: -10, moral: 4)]);
        }),
        ('Firmar', () {
          pelea(1.5);
          calentar(otro, 25);
          _mal(h, c, 34);
          return _y(['Firmado. ${c.nombre} quita tu foto del pasillo.', _deja(this, promotora: 8, moral: -8)]);
        }),
      );
    }
    return _elige(
      'Él ya ha firmado',
      'Os quieren juntos. $otro ha dicho que sí esta mañana.\n${c.nombre} no coge el teléfono a ninguno de los dos.',
      ('Firmar tú también', () {
        pelea(1.25);
        _mal(h, c, 20);
        return _y(['Firmado. Esa noche ${c.nombre} no va a sentarse con nadie.', _deja(this, promotora: 6, moral: -5)]);
      }),
      ('Decir que no', () {
        consecuencias.nuncaContra.add(idDe(x));
        enfriarLasOfertas(12);
        _bien(h, c, 20);
        return _y(['Donde sea, contra quien sea, y nunca entre vosotros. Tardarán en volver a llamarte.', _deja(this, promotora: -9, moral: 3)]);
      }),
    );
  }

  // ── LA PUERTA DE LA JAULA ─────────────────────────────────────────────────

  _Escena _jaula(Historia h, Fighter f) {
    final String el = f.name;
    return _elige(
      'La puerta de la jaula',
      '$el se ha roto el tobillo. La puerta de la jaula no cerraba, y tú lo viste.\nLa promotora te llama antes de que llegue la ambulancia.',
      ('Contar lo que viste', () {
        quedaDeBaja(f, 6);
        gestoAnte(Mirada.gimnasio, 9);
        gestoAnte(Mirada.promotores, -8);
        asi(Rasgo.responsabilidad, 6);
        _sigue(h, 60, 30, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
        return _y(['Hablas once minutos con un micrófono delante. $el estará meses sin entrenar.', _deja(this, promotora: -14, moral: 4)]);
      }),
      ('Firmar que cerraba bien', () {
        quedaDeBaja(f, 6);
        asi(Rasgo.materialismo, 7);
        _sigue(h, 100, 50, {'fue': 2, 'v': _suerte(50) ? 1 : 0});
        return _y(['Un folio, una firma y un sobre. $el estará meses sin entrenar y no sabe nada del folio.', _deja(this, dinero: _pago(0.6, 800, 25000), promotora: 12, moral: -7)]);
      }),
      ('Decir que no estabas mirando', () {
        quedaDeBaja(f, 6);
        gestoAnte(Mirada.gimnasio, -4);
        _sigue(h, 60, 30, {'fue': 0, 'v': 0});
        return _y(['$el, desde la camilla, te busca con los ojos. Estará meses sin entrenar.', _deja(this, moral: -5)]);
      }),
    );
  }

  _Escena _jaulaDespues(Historia h, Fighter f, int via, bool v) {
    final String el = f.name;
    if (via == 1 && v) {
      return _elige(
        'Le han dado la razón',
        'Un juez cree lo que contaste. Le pagan a $el la operación y un año entero.\nEn cada jaula hay ahora alguien que solo mira la puerta.',
        ('Ir con él a celebrarlo', () {
          _gesto(h, TipoDeHecho.ayuda);
          gestoAnte(Mirada.historia, 5);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Baila con una muleta. Es lo peor que has visto en tu vida.', _deja(this, moral: 10, fatiga: 4)]);
        }),
        ('Volver a la jaula ese mismo día', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['La promotora te saluda por tu apellido. Entrenas como si hubiera cámaras.', _deja(this, moral: 3, ritmo: 8, meses: 4, porque: 'Algo que demostrar'), _deja(this, promotora: 4)]);
        }),
      );
    }
    if (via == 1) {
      return _elige(
        'No hay pruebas',
        'El juez dice que es tu palabra contra un papel. El próximo cartel sale sin tu nombre.\n$el quiere recurrir.',
        ('Recurrir con él', () {
          enfriarLasOfertas(18);
          gestoAnte(Mirada.gimnasio, 11);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Pagas la mitad y vas a todas las vistas. Tardarán en volver a llamarte.', _deja(this, dinero: -_alcanza(_pago(0.15, 1200, 16000)), promotora: -8, moral: 3)]);
        }),
        ('Pedir perdón a la promotora', () {
          gestoAnte(Mirada.gimnasio, -12);
          acabarHistoria(h, Desenlace.distancia);
          return _y(['«Pude equivocarme.» $el lo lee en el vestuario, en voz alta.', _deja(this, promotora: 16, moral: -8)]);
        }),
      );
    }
    if (via == 2 && v) {
      return _elige(
        'La misma puerta',
        'Otro evento, otro tobillo. Esta vez es un chico de veinte años.\nNadie sabe que hace meses firmaste que cerraba bien.',
        ('Contarlo todo ahora', () {
          gestoAnte(Mirada.aficion, -7);
          gestoAnte(Mirada.promotores, -10);
          gestoAnte(Mirada.historia, 5);
          asi(Rasgo.responsabilidad, 8);
          enfriarLasOfertas(20);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Llevas el sobre, vacío, y lo pones en la mesa. Tardarán en volver a llamarte.', _deja(this, promotora: -20, moral: 6, seguidores: -_fans(0.04))]);
        }),
        ('Seguir callado', () {
          pesarCadaMes(-2, 14, 'Una puerta que no cerraba');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Mandas flores al hospital, sin tarjeta.', _deja(this, moral: -9)]);
        }),
      );
    }
    return _elige(
      via == 2 ? 'Vuelve cojeando' : 'Le faltaba un testigo',
      via == 2 ? '$el ya corre un poco. Dice que fue mala suerte.\nTe pide que le sujetes las manoplas.' : '$el perdió el juicio. «Solo hacía falta uno que lo hubiera visto.»\nTe lo dice sin mirarte.',
      ('Decirle la verdad', () {
        vuelveDeLaBaja(f);
        seVaDelGimnasio(f, 30);
        gestoAnte(Mirada.gimnasio, -9);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Deja las manoplas en el suelo, juntas. $el ya no entrena aquí.', _deja(this, moral: -3, disciplina: 1)]);
      }),
      ('Pagarle la rehabilitación y callarte', () {
        vuelveDeLaBaja(f);
        pesarCadaMes(-1, 12, 'Lo que no le dijiste');
        acabarHistoria(h, Desenlace.pasado);
        return _y(['«No sé cómo devolvértelo», dice. Se lo dice a todo el mundo.', _deja(this, dinero: -_alcanza(_pago(0.12, 900, 12000)), moral: -6)]);
      }),
    );
  }

  // ── MEDIO SEGUNDO DE MÁS ──────────────────────────────────────────────────

  _Escena _brazo(Historia h, String el) => _elige(
        'Medio segundo de más',
        'Clase abierta, un sábado. Un chico de diecisiete aguanta la palanca por orgullo y tú aprietas medio segundo de más.\nSuena. $el corre a por hielo.',
        ('Ir con él al hospital', () {
          dejarHuella('brazo');
          asi(Rasgo.responsabilidad, 6);
          _sigue(h, 25, 15, {'fue': 1});
          return _y(['Le cuentas en la ambulancia todas las veces que te has roto algo. Pide la lista completa.', _deja(this, dinero: -_alcanza(_pago(0.05, 300, 4000)), moral: -5)]);
        }),
        ('Dejar que hable el abogado', () {
          gestoAnte(Mirada.gimnasio, -4);
          _sigue(h, 35, 20, {'fue': 0});
          return _y(['«No escribas, no llames.» No escribes y no llamas.', _deja(this, moral: -8)]);
        }),
      );

  _Escena _brazoDespues(Historia h, String el, int via) => via == 1
      ? _elige(
          'Falta tu firma',
          'La escayola tiene treinta firmas y un hueco. El chico te guarda el rotulador.\nSu padre no te da la mano.',
          ('Pagarle la rehabilitación entera', () {
            gestoAnte(Mirada.aficion, 4);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Su padre tarda cuatro meses en saludarte. El día que lo hace, aprieta.', _deja(this, dinero: -_alcanza(_pago(0.12, 900, 12000)), moral: 5)]);
          }),
          ('Enseñarle a pelear con el otro brazo', () {
            asi(Rasgo.paciencia, 5);
            acabarHistoria(h, Desenlace.amistad);
            return _y(['Dos tardes por semana. Para explicárselo tienes que entenderlo tú primero.', _deja(this, moral: 7, iq: 1, ritmo: -4, meses: 4, porque: 'Las tardes con el chico de la escayola')]);
          }),
        )
      : _elige(
          'Un sobre con membrete',
          'La familia del chico pide dinero. Pide poco.\nAbajo, a mano: «Esperábamos que preguntara por él».',
          ('Pagar lo que piden', () {
            acabarHistoria(h, Desenlace.distancia);
            return _y(['Transferencia hecha. En el concepto no sabes qué poner.', _deja(this, dinero: -_alcanza(_pago(0.2, 1500, 20000)), moral: -4)]);
          }),
          ('Ir a juicio', () {
            final bool ganas = _suerte(50);
            gestoAnte(Mirada.aficion, -9);
            acabarHistoria(h, Desenlace.distancia);
            return _y([ganas ? 'Ganas. El chico sale por la otra puerta, con el brazo torcido.' : 'Pierdes. El juez pregunta por qué no llamaste.', _deja(this, dinero: ganas ? 0 : -_alcanza(_pago(0.4, 3000, 40000)), moral: ganas ? -6 : -9, seguidores: -_fans(0.03))]);
          }),
        );

  _Escena _cicatriz(Historia h, String el) {
    final cronicas = currentFighter.chronicInjuries;
    return _elige(
      'Una cicatriz en el codo',
      'Te has abierto la ceja y $el te lleva a que te cosan. El médico es muy joven y tiene una cicatriz en el codo.\n«Medio segundo de más», dice, sin levantar la vista.',
      ('Pedirle perdón otra vez', () {
        final bool cura = cronicas.isNotEmpty;
        if (cura) cronicas.removeAt(0);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['«Si no me lo rompes, no estudio esto.» Doce puntos que no dejan marca.', cura ? 'También te mira lo que arrastras desde hace años. Una de tus lesiones viejas deja de molestar.' : '', _deja(this, moral: 11, fatiga: -8)]);
      }),
      ('Preguntarle si quiere cuidarte', () {
        pagarCadaMes('El médico de la cicatriz', -300, 24);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Le pagas ${enDolares(300)} al mes. Se sienta junto a la jaula y no se pierde un detalle.', _deja(this, moral: 7, fatiga: -12, ritmo: 7, meses: 18, porque: 'Un médico que te conoce')]);
      }),
    );
  }

  // ── DOSCIENTAS CÁMARAS ────────────────────────────────────────────────────

  _Escena _camaras(Historia h, String el) => _elige(
        'Doscientas cámaras',
        'Un videojuego quiere escanearte entero. $el te hace fotos con la malla puesta.\nHay dos contratos en la mesa. En uno pone «cinco años». En el otro, «para siempre».',
        ('Firmar el de cinco años', () {
          dejarHuella('escaneado', 1);
          gestoAnte(Mirada.comercial, 4);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Tres horas haciendo muecas. Tu doble parpadea antes que tú.', _deja(this, dinero: _pago(0.5, 1500, 40000), seguidores: _fans(0.02))]);
        }),
        ('Firmar el otro', () {
          dejarHuella('escaneado', 2);
          gestoAnte(Mirada.comercial, 5);
          asi(Rasgo.materialismo, 5);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Pagan cuatro veces más. Tu doble parpadea antes que tú.', _deja(this, dinero: _pago(2, 6000, 160000), seguidores: _fans(0.02))]);
        }),
        ('Quitarte la malla', () {
          gestoAnte(Mirada.comercial, -5);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['En el juego sale $el. Le han puesto más mandíbula.', _deja(this, moral: 3)]);
        }),
      );

  _Escena _doble(Historia h, String el) {
    if (huellaDe('escaneado', 0) == 2) {
      return _elige(
        'Tu doble no envejece',
        'Tu doble sale en un anuncio riéndose de alguien que está en el suelo. Tú no has grabado nada.\n«Para siempre» era esto.',
        ('Llevarles a juicio', () {
          final bool ganas = _suerte(40);
          gestoAnte(Mirada.comercial, -5);
          acabarHistoria(h, ganas ? Desenlace.respeto : Desenlace.distancia);
          return _y([
            ganas ? 'El juez ve el anuncio dos veces. Lo retiran y te pagan.' : 'El juez lee la palabra en voz alta: «siempre».',
            _deja(this, dinero: ganas ? _pago(0.8, 3000, 70000) : -_alcanza(_pago(0.3, 2000, 30000)), moral: ganas ? 8 : -8),
          ]);
        }),
        ('Salir a decir que no eres tú', () {
          final String marca = quizaSeVaUnaMarca(30);
          gestoAnte(Mirada.aficion, 3);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['La mitad te cree. La otra mitad pregunta cuánto te pagaron.', marca, _deja(this, moral: -4, seguidores: -_fans(0.03))]);
        }),
      );
    }
    final int alMes = _pago(0.06, 200, 5000);
    return _elige(
      'Cinco años más',
      'El juego se ha vendido en medio mundo y tu contrato se acaba. Quieren que firmes otra vez.\n$el lleva la cuenta de cuántas veces te ha noqueado en su casa.',
      ('Pedir una parte de cada copia', () {
        final bool sale = _suerte(65);
        if (sale) pagarCadaMes('Tu doble del videojuego', alMes, 30);
        acabarHistoria(h, Desenlace.respeto);
        return _y([sale ? 'Hacen números delante de ti. Cobras ${enDolares(alMes)} al mes mientras se venda.' : 'Te sustituyen por alguien que no pidió nada.', _deja(this, moral: sale ? 7 : -5)]);
      }),
      ('Retirar tu cara', () {
        asi(Rasgo.autoconfianza, 4);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Un martes, millones de personas buscan tu nombre y sale un hueco gris.', _deja(this, moral: 4, seguidores: -_fans(0.03))]);
      }),
    );
  }

  // ── LA PÁGINA ONCE ────────────────────────────────────────────────────────

  _Escena _seguro(Historia h, String el) {
    final int buena = _pago(0.03, 150, 900), barata = max(50, buena ~/ 3 ~/ 50 * 50);
    return _elige(
      'La página once',
      '$el todavía debe la mitad de su rodilla. Te enseña su póliza: en la página once pone que pelear no entra.\nTú no tienes ninguna.',
      ('La que lo cubre todo', () {
        dejarHuella('seguro', 2);
        pagarCadaMes(kSeguroMedico, -buena, 240);
        asi(Rasgo.prudencia, 5);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Pagas ${enDolares(buena)} al mes. Lees las treinta páginas. $el te subraya la once.', _deja(this, disciplina: 1)]);
      }),
      ('La barata', () {
        dejarHuella('seguro', 1);
        pagarCadaMes(kSeguroMedico, -barata, 240);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Pagas ${enDolares(barata)} al mes. Firmas sin pasar de la página dos.', _deja(this, moral: 2)]);
      }),
      ('Ninguna', () {
        dejarHuella('seguro', 3);
        asi(Rasgo.prudencia, -5);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['«A mí tampoco me iba a pasar», dice $el.', _deja(this, moral: 1)]);
      }),
    );
  }

  _Escena _factura(Historia h, String el) {
    if (injuredWeeks <= 0) return _cerrar(h);
    final bool paga = consecuencias.pagos.any((p) => p.concepto == kSeguroMedico);
    final int cual = huellaDe('seguro', 0) ?? 3;
    if (paga && cual == 2) {
      return _elige(
        'La factura dice cero',
        'Sigues de baja. El sobre del hospital pesa, pero abajo del todo pone cero.\n$el lo mira a contraluz.',
        ('Pedir al mejor cirujano', () {
          final int quita = max(1, injuredWeeks ~/ 3);
          injuredWeeks -= quita;
          acabarHistoria(h, Desenlace.respeto);
          return _y(['También entra. Vuelves ${quita * 2} días antes de lo previsto.', _deja(this, moral: 7)]);
        }),
        ('Curarte sin prisa', () {
          final cronicas = currentFighter.chronicInjuries;
          final bool cura = cronicas.isNotEmpty;
          if (cura) cronicas.removeAt(0);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Todas las sesiones, hasta la última.', cura ? 'Una de tus lesiones viejas deja de molestar.' : '', _deja(this, moral: 5, fatiga: -25, disciplina: 1)]);
        }),
      );
    }
    final bool barata = paga && cual == 1;
    final int debes = _pago(barata ? 0.35 : 0.6, barata ? 1800 : 3500, 60000);
    return _elige(
      barata ? 'Otra vez la página once' : 'Cuatro hojas de factura',
      barata ? 'Cubre la ambulancia. No cubre la jaula.\nPiden ${enDolares(debes)} para acabar de curarte.' : 'Sigues de baja y ha llegado la factura entera: ${enDolares(debes)}.\n$el no dice nada. No hace falta.',
      ('Pagarla', () {
        acabarHistoria(h, Desenlace.respeto);
        if (barata) dejarDePagar(kSeguroMedico);
        return _y([barata ? 'La pagas, y rompes la póliza por la página once.' : 'La pagas. Es más de lo que ganaste haciéndote daño.', _deja(this, dinero: -_alcanza(debes), moral: -5)]);
      }),
      ('Acabar de curarte en casa', () {
        final String baja = bajaPorEvento(injuredWeeks + 12);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['$el te presta sus muletas y unas gomas. $baja.', _deja(this, moral: -6, techo: -1, porque: 'Una lesión mal curada')]);
      }),
    );
  }

  // ── DOCE VÍDEOS ───────────────────────────────────────────────────────────

  _Escena _videos(Historia h, Fighter f) {
    final String el = f.name;
    return _elige(
      'Doce vídeos',
      'Te pagan por enseñar en doce vídeos cómo haces lo que mejor haces. Es lo que te ha dado de comer.\n$el pregunta si también vas a contar lo del pie.',
      ('Contarlo todo', () {
        dejarHuella('curso');
        gestoAnte(Mirada.aficion, 5);
        asi(Rasgo.generosidad, 4);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['También lo del pie. El vídeo siete lo ven medio millón de personas.', pelearPeor(2, 14, _kVideos), _deja(this, dinero: _pago(1.2, 3000, 90000), seguidores: _fans(0.05))]);
      }),
      ('Enseñar solo lo de siempre', () {
        gestoAnte(Mirada.aficion, -4);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Doce vídeos de cómo ponerse las vendas. Pagan la mitad y piden que no vuelvas.', _deja(this, dinero: _pago(0.4, 1000, 30000), moral: -2)]);
      }),
      ('Enseñárselo solo a los tuyos', () {
        if (companeros.contains(el)) _aprende(f, techo: 1, habilidades: 2);
        gestoAnte(Mirada.gimnasio, 9);
        _gesto(h, TipoDeHecho.ayuda);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Una tarde, con la persiana bajada. A la semana, $el te lo hace a ti.', _deja(this, moral: 5, ritmo: 7, meses: 6, porque: 'Defenderte de lo tuyo')]);
      }),
    );
  }

  _Escena _videoSiete(Historia h, String el) {
    final bool libre = scheduledFight == null && rivalPedido == null && currentLeague != null && delMundo(el)?.weightClass == currentFighter.weightClass;
    return _elige(
      'El vídeo siete',
      '$el acaba de ganar con lo tuyo, clavado. En la entrevista te da las gracias.\n«Lo vi cuarenta veces.»',
      ('Buscarle la vuelta a lo tuyo', () {
        dejarDePelearPeor(_kVideos);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Te pasas un mes perdiendo contra ti mismo.', cambiarElRitmo(14, 8, 'Defenderte de tu propio golpe', area: 'defense'), _deja(this, iq: 1, fatiga: 8)]);
      }),
      (libre ? 'Pedir esa pelea' : 'Contestarle en público', () {
        calentar(el, 18);
        if (libre) prometerPelea(el);
        gestoAnte(Mirada.aficion, 4);
        acabarHistoria(h, Desenlace.reavivada);
        return _y([libre ? '«Hay un vídeo trece.» La promotora no se lo piensa. Será tu próxima pelea.' : '«Hay un vídeo trece.» Lo repiten en todas partes.', _deja(this, moral: 6, seguidores: _fans(0.03))]);
      }),
    );
  }

  // ── HUELE A GOMA QUEMADA ──────────────────────────────────────────────────

  _Escena _seQuema(Historia h, Fighter f) {
    final String el = f.name;
    return _elige(
      'Huele a goma quemada',
      'Se ha quemado el gimnasio de $el. Esta noche no tienen ni vendas.\nEn el vuestro caben diez más. Nadie lo dice en voz alta.',
      ('Decirlo tú', () {
        vuelveAlGimnasio(f);
        consecuencias.teConocen[idDe(f)] = mesDeHoy + 24;
        calentar(el, -30);
        gestoAnte(Mirada.aficion, 5);
        asi(Rasgo.cooperacion, 6);
        _sigue(h, 60, 30, {'fue': 1});
        return _y(['Llegan once, con olor a humo. $el entrena contigo desde hoy.', _deja(this, moral: 4, ritmo: 9, meses: 5, porque: 'Entrenar con los que vinieron del incendio')]);
      }),
      ('Pasar una caja para recoger dinero', () {
        calentar(el, -12);
        gestoAnte(Mirada.aficion, 3);
        _sigue(h, 90, 40, {'fue': 0});
        return _y(['Pones tú el primer billete, para que se vea cuánto toca.', _deja(this, dinero: -_alcanza(_pago(0.08, 500, 8000)), moral: 2)]);
      }),
      ('Entrenar como cualquier día', () {
        calentar(el, 6);
        _sigue(h, 50, 30, {'fue': 2});
        return _y(['Nadie habla en el vestuario. La bolsa te huele a humo, y no es verdad.', _deja(this, moral: -4)]);
      }),
    );
  }

  _Escena _seQuemaDespues(Historia h, Fighter f, int via) {
    final String el = f.name;
    if (via == 1) {
      if (!companeros.contains(el)) return _cerrar(h);
      return _elige(
        'Ya tienen techo',
        'Han reabierto. $el descuelga su toalla. Después de tantos meses sabe de ti cosas que no sabe nadie.\nY tú de él.',
        ('Regalarle el saco viejo', () {
          seVaDelGimnasio(f, 24);
          _gesto(h, TipoDeHecho.ayuda);
          gestoAnte(Mirada.gimnasio, 4);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Lo cuelgan en la entrada. $el ya no entrena aquí, y ya sabe cómo te mueves.', _deja(this, moral: 7)]);
        }),
        ('Pedirle que se quede', () {
          final bool si = _suerte(45);
          if (!si) seVaDelGimnasio(f, 24);
          acabarHistoria(h, si ? Desenlace.amistad : Desenlace.respeto);
          return _y([si ? '«Los míos también caben», dice. La promotora ya no sabe cómo juntaros.' : '«Aquello es mi casa.» $el ya no entrena aquí, y ya sabe cómo te mueves.', _deja(this, moral: si ? 6 : -3)]);
        }),
      );
    }
    if (via == 2) {
      return _elige(
        'Dos listas',
        '$el cuenta en una entrevista quién ayudó y quién no.\nTú sales en la segunda.',
        ('Decir que lleva razón', () {
          calentar(el, -10);
          gestoAnte(Mirada.aficion, 3);
          asi(Rasgo.humildad, 5);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Una frase, sin excusas. Se habla más de ella que del incendio.', _deja(this, moral: -2)]);
        }),
        ('Contestarle', () {
          calentar(el, 24);
          gestoAnte(Mirada.aficion, -5);
          acabarHistoria(h, Desenlace.reavivada);
          return _y(['«No soy bombero.» La frase va en una camiseta. La venden ellos.', _deja(this, moral: 1, seguidores: _fans(0.03))]);
        }),
      );
    }
    return _elige(
      'Un ladrillo con tu nombre',
      'Han levantado el gimnasio de $el con lo de la caja. Cada ladrillo de la entrada lleva un nombre.\nEl tuyo está abajo, donde se ata la gente los cordones.',
      ('Ir a la inauguración', () {
        calentar(el, -20);
        gestoAnte(Mirada.deportiva, 5);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Te aplauden los que deberían silbarte.', _deja(this, moral: 8)]);
      }),
      ('Dejarlo en el ladrillo', () {
        asi(Rasgo.humildad, 5);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Mandas una nota: «Que no arda». La enmarcan.', _deja(this, moral: 4, disciplina: 1)]);
      }),
    );
  }

  // ── LAS CUATRO Y DOCE ─────────────────────────────────────────────────────

  _Escena _noDuermes(Historia h, String el) => _elige(
        'Las cuatro y doce',
        'Llevas tres semanas viendo las cuatro y doce en el reloj. Hoy te has quedado dormido de pie, contra el saco.\n$el te ha echado una toalla por encima.',
        ('Parar diez días', () {
          final String pelea = parar(5, 'Volver a dormir');
          _sigue(h, 25, 15, {'fue': 1});
          return _y(['Diez días sin saco y sin teléfono. Al sexto, duermes cinco horas.', pelea.trimRight(), _deja(this, fatiga: -25, moral: -2)]);
        }),
        ('Cansarte más para caer', () {
          asi(Rasgo.perseverancia, 4);
          _sigue(h, 35, 20, {'fue': 0});
          return _y(['Doblas sesión hasta las once de la noche. A las cuatro y doce sigues mirando el reloj.', pelearPeor(3, 8, _kSinDormir), _deja(this, fatiga: 20)]);
        }),
        ('Contárselo a alguien que sepa', () {
          asi(Rasgo.prudencia, 5);
          _sigue(h, 25, 15, {'fue': 1});
          return _y(['No te da nada. Te pregunta qué pasó hace tres semanas. Tardas en contestar.', _deja(this, dinero: -_alcanza(_pago(0.05, 300, 4000)), fatiga: -10)]);
        }),
      );

  _Escena _noDuermesDespues(Historia h, String el, int via) => via == 0
      ? _elige(
          'La rotonda',
          'Abres los ojos y el coche está subido a una rotonda. Hay flores en el parabrisas.\nNadie ha salido herido.',
          ('Parar un mes', () {
            dejarDePelearPeor(_kSinDormir);
            final String pelea = parar(15, 'Volver a dormir');
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Le das las llaves a $el. «Hasta que duerma.» Un mes sin entrenar.', pelea.trimRight(), _deja(this, fatiga: -40, moral: 4)]);
          }),
          ('No contárselo a nadie', () {
            pesarCadaMes(-2, 9, 'La rotonda');
            acabarHistoria(h, Desenlace.pasado);
            return _y(['Quitas las flores una a una. $el pregunta por la abolladura.', _deja(this, dinero: -_alcanza(900), moral: -6, techo: -1, porque: 'Meses sin dormir')]);
          }),
        )
      : _elige(
          'Ocho horas',
          'Te despierta la luz. Son las nueve y cuarto y no has oído nada.\n$el ha llamado seis veces: habías quedado a las siete.',
          ('Guardar esas horas', () {
            acabarHistoria(h, Desenlace.respeto);
            return _y(['El teléfono duerme en la cocina. Nadie te encuentra antes de las ocho.', _deja(this, moral: 6, ritmo: 9, meses: 10, porque: 'Dormir ocho horas')]);
          }),
          ('Recuperar lo que has perdido', () {
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Entrenas como quien debe dinero. $el te mira el reloj de reojo.', _deja(this, moral: 3, fatiga: 16, cardio: 1, disciplina: 1)]);
          }),
        );

  // ── EL BARRO ──────────────────────────────────────────────────────────────

  _Escena _riada(Historia h, String el) => _elige(
        'El barro llega a las ventanas',
        'El río se ha llevado medio pueblo, a una hora de aquí. $el tiene allí a los suyos.\nPiden palas. Famosos ya han ido tres, con cámara.',
        ('Ir con una pala', () {
          dejarHuella('riada');
          final String pelea = parar(8, 'El barro del pueblo');
          gestoAnte(Mirada.aficion, 7);
          asi(Rasgo.generosidad, 7);
          _sigue(h, 80, 40, {'fue': 1});
          return _y(['Dieciséis días sacando barro de casas que no son tuyas. Nadie te pide una foto.', pelea.trimRight(), _deja(this, moral: 8, fatiga: 10, cardio: 1)]);
        }),
        ('Mandar dinero', () {
          gestoAnte(Mirada.aficion, 2);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Llega antes que los camiones. $el te da las gracias en nombre de una calle.', _deja(this, dinero: -_alcanza(_pago(0.2, 1000, 20000)), moral: 2)]);
        }),
        ('Pelear gratis para ellos', () {
          dejarHuella('riada');
          final bool dano = _suerte(35);
          gestoAnte(Mirada.aficion, 9);
          gestoAnte(Mirada.promotores, -6);
          _sigue(h, 80, 40, {'fue': 1});
          return _y([
            dano ? 'Llenas un pabellón y te llevas un codo mal puesto. ${bajaPorEvento(8)}.' : 'Llenas un pabellón y sales con un ojo morado y cuatro furgonetas de comida.',
            _deja(this, promotora: -10, moral: 7, seguidores: _fans(0.04)),
          ]);
        }),
      );

  _Escena _riadaDespues(Historia h, String el) => _elige(
        'Una raya en la pared',
        'En el pueblo han pintado una raya donde llegó el agua. Debajo están los nombres de los que fueron.\nEl tuyo está mal escrito.',
        ('No decir nada', () {
          asi(Rasgo.humildad, 6);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['$el se da cuenta. Os reís hasta el coche.', _deja(this, moral: 8)]);
        }),
        ('Preguntar qué falta', () {
          gestoAnte(Mirada.historia, 5);
          gestoAnte(Mirada.gimnasio, 5);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Un tejado para la escuela. Lo pagas, y pides que no pongan ninguna placa.', _deja(this, dinero: -_alcanza(_pago(0.25, 1500, 25000)), moral: 10)]);
        }),
      );

  _Escena _plaza(Historia h, Fighter f) {
    if (!_puedesPelear) return _espera(h, 10);
    final String el = f.name;
    return _elige(
      'Una jaula en la plaza',
      'El pueblo del barro tiene plaza nueva y quiere que la estrenes tú. Contra $el.\nPueden pagar la mitad de lo que cobras.',
      ('Pelear en la plaza', () {
        firmarPelea(f, avances: 24, por: 0.5);
        gestoAnte(Mirada.aficion, 11);
        gestoAnte(Mirada.historia, 6);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Firmado. Bajan sillas de todas las casas. En una pone tu nombre, y esta vez bien escrito.', _deja(this, moral: 12)]);
      }),
      ('Decirles que no puedes', () {
        gestoAnte(Mirada.aficion, -4);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['«Otra vez será», dice la alcaldesa. Estrena la plaza una orquesta.', _deja(this, moral: -5)]);
      }),
    );
  }

  // ── EL JUEVES LO ENTIERRA ─────────────────────────────────────────────────

  _Escena _luto(Historia h, String el) {
    if (scheduledFight?.opponent.name != el) return _cerrar(h);
    return _elige(
      'El jueves entierra a su padre',
      'A $el se le ha muerto su padre. La pelea sigue en pie: la promotora no ha dicho nada y él tampoco.\n$_yHayPelea',
      ('Pedir tú que la retrasen', () {
        aplazarPelea(16);
        calentar(el, -25);
        gestoAnte(Mirada.aficion, 7);
        _sigueTrasPelear(h, {'fue': 1});
        return _y(['La pelea contra $el se retrasa un mes. La promotora ya había vendido las entradas.', _deja(this, promotora: -9, moral: 3)]);
      }),
      ('Seguir adelante', () {
        asi(Rasgo.competitividad, 5);
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['Nadie te pregunta. Tú tampoco preguntas a nadie.', _deja(this, disciplina: 1, moral: -4)]);
      }),
      ('Ir al entierro', () {
        calentar(el, -30);
        asi(Rasgo.generosidad, 5);
        _sigueTrasPelear(h, {'fue': 2});
        return _y(['Te quedas al fondo, con la gorra en la mano. $el te ve y baja la cabeza.', _deja(this, moral: -2, fatiga: 4)]);
      }),
    );
  }

  _Escena _lutoDespues(Historia h, String el, int via) => _trasPelear(h, (gano, r) {
        if (via == 0) {
          return _elige(
            gano ? 'Aplauden al otro' : 'Señala al techo',
            gano ? 'Has ganado, y la grada entera aplaude a $el.' : '$el ha ganado señalando al techo. La grada llora, y tú estás en medio.',
            ('Levantarle el brazo', () {
              gestoAnte(Mirada.aficion, 6);
              calentar(el, -20);
              acabarHistoria(h, Desenlace.respeto);
              return _y(['Le dices algo al oído. Es lo único que se ve en todas las repeticiones.', _deja(this, moral: gano ? 4 : 2)]);
            }),
            (gano ? 'Celebrarlo como siempre' : 'Irte al vestuario', () {
              gestoAnte(Mirada.aficion, -9);
              calentar(el, 12);
              acabarHistoria(h, Desenlace.distancia);
              return _y([gano ? 'Te subes a la reja y silban. Bajas.' : 'Las cámaras te siguen por el pasillo. No tienes nada que decir.', _deja(this, moral: gano ? -2 : -5, seguidores: -_fans(0.03))]);
            }),
          );
        }
        return _elige(
          'El reloj de su padre',
          '$el te busca en el vestuario. Lleva un reloj que le queda grande.\n«Quería que lo supieras: se acordó de ti al final.»',
          ('Dedicarle la noche', () {
            gestoAnte(Mirada.historia, 5);
            gestoAnte(Mirada.aficion, 4);
            acabarHistoria(h, Desenlace.amistad);
            return _y(['Un nombre que nadie conocía, dicho delante de miles de personas.', _deja(this, moral: gano ? 9 : 6)]);
          }),
          ('Quedarte el abrazo', () {
            acabarHistoria(h, Desenlace.amistad);
            return _y(['No lo cuenta ninguno de los dos.', _deja(this, moral: gano ? 7 : 5, disciplina: 1)]);
          }),
        );
      });

  // ── UNA LIBRETA EN EL ASCENSOR ────────────────────────────────────────────

  _Escena _libreta(Historia h, String el) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.opponent.name != el) return _cerrar(h);
    return _elige(
      'Una libreta en el ascensor',
      'Vienes de la rueda de prensa. En el suelo del ascensor hay una libreta con el nombre de $el en la tapa.\nDentro está todo: qué te va a hacer, y en qué asalto.',
      ('Leerla entera', () {
        sf.videoDelRival = true;
        asi(Rasgo.ambicion, 5);
        _sigueTrasPelear(h, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
        return _y(['Bajas y subes cuatro veces, con la puerta cerrándose. Ahora sabes lo que prepara.', _deja(this, moral: -2)]);
      }),
      ('Devolverla cerrada', () {
        calentar(el, -12);
        gestoAnte(Mirada.deportiva, 6);
        asi(Rasgo.profesionalidad, 6);
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['La dejas en recepción con una goma puesta. Te la aprendes de no abrirla.', _deja(this, moral: 3)]);
      }),
      ('Arrancar una hoja y devolverla', () {
        sf.videoDelRival = true;
        calentar(el, 14);
        _sigueTrasPelear(h, {'fue': 1, 'v': _suerte(75) ? 1 : 0});
        return _y(['La página tres. $el pasará la semana preguntándose quién la tiene. Ahora sabes lo que prepara.', _deja(this, moral: 2)]);
      }),
    );
  }

  _Escena _libretaDespues(Historia h, String el, int via, bool v) => _trasPelear(h, (gano, r) {
        if (via == 1 && v) {
          return _elige(
            'La cámara del ascensor',
            'Un vídeo de veinte segundos: tú, la libreta y la página tres.\nLo ha visto todo el mundo antes que tú.',
            ('Reconocerlo', () {
              gestoAnte(Mirada.aficion, -5);
              acabarHistoria(h, Desenlace.respeto);
              return _y(['«La leí. Cualquiera la habría leído.» No cualquiera, contestan.', _deja(this, moral: -2, seguidores: -_fans(0.03))]);
            }),
            ('Decir que era tuya', () {
              gestoAnte(Mirada.aficion, -11);
              gestoAnte(Mirada.medios, -8);
              calentar(el, 25);
              final String marca = quizaSeVaUnaMarca(35);
              acabarHistoria(h, Desenlace.distancia);
              return _y(['Alguien amplía la imagen. En la tapa se lee el nombre de $el.', marca, _deja(this, moral: -8, seguidores: -_fans(0.06))]);
            }),
          );
        }
        if (via == 1) {
          return _elige(
            'La página tres',
            gano ? 'Hizo lo que ponía en la página tres, y tú ya estabas allí.\nTodos dicen que fue instinto.' : 'Hizo lo que ponía en la página tres. Lo sabías y aun así llegaste tarde.',
            ('Mandársela por correo', () {
              calentar(el, 20);
              acabarHistoria(h, Desenlace.reavivada);
              return _y(['Sin remite. $el no necesita remite.', _deja(this, moral: 3)]);
            }),
            ('Tirarla', () {
              pesarCadaMes(-1, 6, 'La página tres');
              acabarHistoria(h, Desenlace.pasado);
              return _y(['En una papelera a tres calles. Luego vuelves a comprobarlo.', _deja(this, moral: -4)]);
            }),
          );
        }
        return _elige(
          'La goma seguía puesta',
          '$el ha preguntado en recepción quién devolvió la libreta.\nTe espera fuera del pabellón, con dos bocadillos.',
          ('Comer con él', () {
            calentar(el, -30);
            _gesto(h, TipoDeHecho.respeto);
            acabarHistoria(h, Desenlace.amistad);
            return _y(['Te cuenta la página tres. Era muy buena.', _deja(this, moral: 7, iq: 1)]);
          }),
          ('Decirle que la próxima la lees', () {
            gestoAnte(Mirada.aficion, 3);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Se ríe con la boca llena. Lo cuenta en todas las entrevistas.', _deja(this, moral: 5, seguidores: _fans(0.02))]);
          }),
        );
      });

  // ── LOS MARTES, CON LA PUERTA CERRADA ─────────────────────────────────────

  _Escena _sinFotos(Historia h, String el) => _elige(
        'Sin fotos y sin nombres',
        'Una casa de acogida busca a alguien que enseñe a soltarse de un agarre. Los martes, con la puerta cerrada.\n$el dice que te lo piden a ti porque no preguntas.',
        ('Dar la clase tú', () {
          asi(Rasgo.generosidad, 6);
          _sigue(h, 50, 30, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
          return _y(['Son nueve. La primera tarde no se quita el abrigo ninguna.', _deja(this, moral: 4, ritmo: -5, meses: 8, porque: 'Los martes, con la puerta cerrada')]);
        }),
        ('Pagar a una profesora', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Sabe más que tú de esto. Lo ves en cómo coloca las sillas.', _deja(this, dinero: -_alcanza(_pago(0.1, 700, 9000)), moral: 4)]);
        }),
        ('Decir que los martes no puedes', () {
          pesarCadaMes(-1, 5, 'Los martes');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Es verdad: los martes entrenas. $el no contesta.', _deja(this, moral: -4)]);
        }),
      );

  _Escena _sinFotosDespues(Historia h, String el, bool v) => v
      ? _elige(
          'Alguien en la acera',
          'Hay un hombre enfrente desde hace media hora. Una de las nueve se ha encerrado en el vestuario.\n$el ya se está quitando la chaqueta.',
          ('Cerrar con llave y llamar', () {
            asi(Rasgo.prudencia, 5);
            gestoAnte(Mirada.gimnasio, 6);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['Tardan once minutos. Se lo llevan. El martes siguiente vienen las nueve.', _deja(this, moral: 8, disciplina: 1)]);
          }),
          ('Salir tú', () {
            final bool mal = _suerte(50);
            acabarHistoria(h, mal ? Desenlace.distancia : Desenlace.respeto);
            if (!mal) return _y(['No le tocas. Te pones delante y esperas. Se va, y no vuelve.', _deja(this, moral: 7, fatiga: 4)]);
            gestoAnte(Mirada.promotores, -6);
            final String marca = quizaSeVaUnaMarca(25);
            return _y(['Te empuja él primero. En el vídeo solo sale lo segundo.', marca, _deja(this, moral: -3, promotora: -10, seguidores: -_fans(0.02))]);
          }),
        )
      : _elige(
          'Una nota por debajo de la puerta',
          '«No hizo falta pegarle. Me solté como nos enseñó y corrí.»\nNo está firmada.',
          ('Llevarla en la bolsa', () {
            acabarHistoria(h, Desenlace.amistad);
            pesarCadaMes(1, 12, 'Una nota sin firma');
            return _y(['Entre las vendas y el protector. Va contigo a todas las peleas.', _deja(this, moral: 9)]);
          }),
          ('Leérsela a las demás', () {
            gestoAnte(Mirada.gimnasio, 6);
            acabarHistoria(h, Desenlace.amistad);
            return _y(['Nadie dice nada. Luego una se quita el abrigo.', _deja(this, moral: 11)]);
          }),
        );

  // ── QUINCE DÍAS ───────────────────────────────────────────────────────────

  _Escena _quinceDias(Historia h, Fighter f) {
    final String el = f.name;
    return _elige(
      'Quince días',
      '$el abre un sobre en el vestuario. Tiene quince días para salir del país.\nCon un contrato de trabajo podría quedarse. El tuyo valdría.',
      ('Contratarle', () {
        pagarCadaMes(_kNominaDeOtro, -450, 14);
        gestoAnte(Mirada.gimnasio, 8);
        asi(Rasgo.lealtad, 6);
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 70, 40, {'fue': 1, 'v': _suerte(75) ? 1 : 0});
        return _y(['Puesto: «asistente». Le pagas ${enDolares(450)} al mes, y asiste a que no te caigas.', _deja(this, moral: 5)]);
      }),
      ('Pagarle un abogado', () {
        gestoAnte(Mirada.gimnasio, 4);
        _sigue(h, 60, 30, {'fue': 0, 'v': _suerte(48) ? 1 : 0});
        return _y(['Gana tiempo, que es lo que venden los abogados.', _deja(this, dinero: -_alcanza(_pago(0.12, 1000, 9000)), moral: 2)]);
      }),
      ('Decirle que no puedes', () {
        seVaDelGimnasio(f, 40);
        gestoAnte(Mirada.gimnasio, -7);
        pesarCadaMes(-1, 6, 'Quince días');
        acabarHistoria(h, Desenlace.distancia);
        return _y(['«No pasa nada», dice. A los quince días, $el ya no entrena aquí.', _deja(this, moral: -6)]);
      }),
    );
  }

  _Escena _quinceDiasDespues(Historia h, Fighter f, bool v) {
    final String el = f.name;
    if (!companeros.contains(el)) return _cerrar(h);
    final bool cobra = consecuencias.pagos.any((p) => p.concepto == _kNominaDeOtro);
    if (v) {
      return _elige(
        'Un carné de plástico',
        '$el lo enseña a todo el que entra. Sale con los ojos cerrados y le da igual.\nPuede quedarse.',
        ('Montarle una fiesta', () {
          dejarDePagar(_kNominaDeOtro);
          _aprende(f, techo: 1, habilidades: 1);
          gestoAnte(Mirada.gimnasio, 7);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Baila con el carné colgado del cuello.', cobra ? 'Ya no necesita que le pagues: ha encontrado otro trabajo.' : '', _deja(this, moral: 9, fatiga: 5)]);
        }),
        ('Pedirle que entrene contigo cada mañana', () {
          dejarDePagar(_kNominaDeOtro);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['A las siete, todos los días. No falta uno.', _deja(this, moral: 4, ritmo: 9, meses: 9, porque: 'Alguien que no falta ni un día')]);
        }),
      );
    }
    return _elige(
      'Denegado',
      'Una palabra en medio de la hoja. $el la ha leído tantas veces que se le ha roto por el doblez.\nEl vuelo sale el sábado.',
      ('Llevarle al aeropuerto', () {
        dejarDePagar(_kNominaDeOtro);
        seVaDelGimnasio(f, 40);
        gestoAnte(Mirada.gimnasio, 5);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Cabe todo en una bolsa de deporte. $el ya no entrena aquí.', _deja(this, moral: -7)]);
      }),
      ('Recurrir', () {
        final bool sale = _suerte(35);
        dejarDePagar(_kNominaDeOtro);
        if (!sale) seVaDelGimnasio(f, 40);
        acabarHistoria(h, sale ? Desenlace.amistad : Desenlace.pasado);
        return _y([sale ? 'Una jueza que ve las peleas lo lee dos veces. Se queda.' : 'Otra hoja, la misma palabra. $el ya no entrena aquí.', _deja(this, dinero: -_alcanza(_pago(0.15, 1200, 12000)), moral: sale ? 10 : -8)]);
      }),
    );
  }

  // ── EL HIJO DE TU ENTRENADOR ──────────────────────────────────────────────

  _Escena _suHijo(Historia h, String el) => _elige(
        'Lo saben todos menos su padre',
        'El hijo de $el debuta el mes que viene. No está preparado, y lo sabe todo el gimnasio menos su padre.\n$el te pregunta cómo le ves.',
        ('Decirle la verdad', () {
          cambiarLealtad(el, -14);
          asi(Rasgo.responsabilidad, 5);
          _sigue(h, 50, 30, {'fue': 1});
          return _y(['«Gracias por la sinceridad.» No vuelve a mirarte en toda la semana.', _deja(this, moral: -3)]);
        }),
        ('Decirle que está listo', () {
          cambiarLealtad(el, 8);
          _sigue(h, 18, 8, {'fue': 0, 'v': _suerte(62) ? 1 : 0});
          return _y(['Se le ilumina la cara. Al chico, detrás, se le apaga.', _deja(this, moral: -4)]);
        }),
        ('Prepararle tú', () {
          cambiarLealtad(el, 10);
          _sigue(h, 18, 8, {'fue': 2, 'v': _suerte(35) ? 1 : 0});
          return _y(['Seis semanas pegándole flojo y diciéndole la verdad fuerte.', _deja(this, moral: 2, fatiga: 6, ritmo: -8, meses: 3, porque: 'Preparar al hijo de tu entrenador')]);
        }),
      );

  _Escena _suHijoDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      return _elige(
        'Lo dejó él solo',
        'El chico no llegó a debutar. Se ha matriculado en una escuela de cocina y silba por los pasillos.\n$el tarda meses en decírtelo.',
        ('No recordarle nada', () {
          cambiarLealtad(el, 26);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['«Fuiste el único», dice, vendándote. Aprieta de más.', _deja(this, moral: 7)]);
        }),
        ('Preguntarle por qué no te creyó', () {
          cambiarLealtad(el, 8);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['«Porque era mío.» Desde entonces te cree a la primera.', _deja(this, moral: 2, ritmo: 7, meses: 8, porque: 'Un entrenador que te escucha')]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Cuarenta segundos',
        'El hijo de $el ha durado cuarenta segundos. Está bien, dicen los médicos. No habla.\n$el pasa la noche en una silla de plástico.',
        ('Reconocer que lo sabías', () {
          cambiarLealtad(el, via == 2 ? 6 : -22);
          acabarHistoria(h, via == 2 ? Desenlace.respeto : Desenlace.distancia);
          return _y([via == 2 ? '«Tú al menos estuviste con él.» Te hace sitio en la silla de al lado.' : '«Te lo pregunté.» Es todo lo que dice.', _deja(this, moral: via == 2 ? 1 : -3)]);
        }),
        ('Decir que fue mala suerte', () {
          cambiarLealtad(el, 6);
          pesarCadaMes(-1, 9, 'Cuarenta segundos');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Te lo agradece. En el pasillo, el chico te mira y lo sabe.', _deja(this, moral: -7)]);
        }),
      );
    }
    return _elige(
      'Gana por los pelos',
      'El hijo de $el ha ganado. Nadie sabe muy bien cómo, y él menos.\nYa preguntan por la segunda.',
      ('Decirle al chico que lo deje ahora', () {
        cambiarLealtad(el, -8);
        asi(Rasgo.responsabilidad, 4);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['«¿Puedo?», pregunta. Se retira invicto, con dieciocho años.', _deja(this, moral: 6)]);
      }),
      ('Dejar que lo disfruten', () {
        cambiarLealtad(el, 14);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['$el pone el vídeo en el descanso. Todos los descansos.', _deja(this, moral: 5)]);
      }),
    );
  }

  // ── DESDE UNA CAMA ────────────────────────────────────────────────────────

  _Escena _agente(Historia h, String el) {
    if (agentContract == null) return _cerrar(h);
    final String a = currentAgent.name;
    consecuencias.deQue[h.tipo.name] = a;
    return _elige(
      'Contesta desde una cama',
      '$a, que lleva tus contratos, tarda en contestar. $el le ha visto en el hospital, con una carpeta encima de la manta.\nSerán seis meses.',
      ('Esperar a que vuelva', () {
        enfriarLasOfertas(24);
        gestoAnte(Mirada.representantes, 9);
        asi(Rasgo.lealtad, 6);
        _sigue(h, 70, 25, {'fue': 1});
        return _y(['Le llevas uvas y ninguna pregunta. Tardarán en volver a llamarte.', _deja(this, moral: 3)]);
      }),
      ('Buscar a otra persona', () {
        romperConElAgente();
        gestoAnte(Mirada.representantes, -9);
        _sigue(h, 50, 30, {'fue': 0});
        return _y(['«Es lo que yo te habría aconsejado», dice, y se gira hacia la pared. Te quedas sin agente.', _deja(this, moral: -7)]);
      }),
      ('Llevar tú los papeles', () {
        gestoAnte(Mirada.representantes, 5);
        _sigue(h, 70, 25, {'fue': 1});
        return _y(['Contratos por la noche, sacos por la mañana. Aprendes lo que es una cláusula.', _deja(this, fatiga: 6, ritmo: -11, meses: 5, porque: 'Llevar tú los papeles')]);
      }),
    );
  }

  _Escena _agenteDespues(Historia h, String el, int via) {
    final String a = consecuencias.deQue[h.tipo.name] ?? '';
    if (a.isEmpty) return _cerrar(h);
    if (via == 0) {
      return _elige(
        'Carpetas por fechas',
        'Escribe la familia de $a. Tienen tus carpetas, ordenadas por peleas, con una nota en cada una.\nPreguntan qué hacen con ellas.',
        ('Ir a buscarlas', () {
          gestoAnte(Mirada.representantes, 7);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['En la última pone: «Vale el doble. No lo sabe.»', _deja(this, moral: 5)]);
        }),
        ('Que las tiren', () {
          pesarCadaMes(-1, 6, 'Unas carpetas');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Contestan con un «de acuerdo». Sin nada más.', _deja(this, moral: -5)]);
        }),
      );
    }
    if (agentContract == null || currentAgent.name != a) return _cerrar(h);
    return _elige(
      'Ocho kilos menos',
      '$a vuelve con ocho kilos menos y la misma carpeta. Se sabe tu contrato de memoria: ha tenido tiempo.\n«Déjame hacer una llamada.»',
      ('Que llame', () {
        final String sube = _subeTuBolsa(1.2);
        gestoAnte(Mirada.representantes, 4);
        acabarHistoria(h, Desenlace.amistad);
        return _y([sube.isEmpty ? 'Habla veinte minutos y cuelga sonriendo. Te consigue un pago aparte.' : 'Habla veinte minutos y cuelga sonriendo.', sube, _deja(this, dinero: sube.isEmpty ? _pago(0.25, 800, 12000) : 0, moral: 7)]);
      }),
      ('Que descanse un mes más', () {
        gestoAnte(Mirada.representantes, 9);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Se enfada. A la semana te llama desde una playa.', _deja(this, moral: 6, fatiga: -6)]);
      }),
    );
  }

  // ── UNA SERVILLETA ────────────────────────────────────────────────────────

  _Escena _servilleta(Historia h, String el) {
    final int alMes = _pago(0.05, 150, 4000);
    return _elige(
      'Una servilleta',
      'A los diecisiete firmaste en una servilleta: «el diez por ciento, siempre», a cambio de unos guantes y un billete de autobús.\nQuien la guardó tiene ahora un abogado. $el pregunta si pone tu nombre entero.',
      ('Pagar lo que pone', () {
        pagarCadaMes(_kServilleta, -alMes, 30);
        asi(Rasgo.lealtad, 6);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Pagas ${enDolares(alMes)} al mes. Los guantes eran buenos.', _deja(this, moral: 2)]);
      }),
      ('Ir a juicio', () {
        _sigue(h, 60, 30, {'fue': 1, 'v': _suerte(52) ? 1 : 0});
        return _y(['Tu abogado pide verla. La saca de una funda de plástico.', _deja(this, dinero: -_alcanza(_pago(0.15, 1200, 18000)), moral: -2)]);
      }),
      ('Invitarle a comer', () {
        asi(Rasgo.sociabilidad, 5);
        _sigue(h, 20, 10, {'fue': 2, 'v': _suerte(58) ? 1 : 0});
        return _y(['Mismo sitio, misma mesa. Las servilletas ahora son de papel malo.', _deja(this, moral: 1)]);
      }),
    );
  }

  _Escena _servilletaDespues(Historia h, int via, bool v) {
    if (v && via == 1) {
      return _elige(
        'No vale nada',
        'El juez la mira a contraluz. «Tenía usted diecisiete años.»\nQuien la guardó sale sin despedirse. La servilleta se queda en la mesa.',
        ('Llevársela', () {
          acabarHistoria(h, Desenlace.respeto);
          asi(Rasgo.generosidad, 5);
          return _y(['La alcanzas en la calle con ella y con unos billetes dentro. No sabe qué decir.', _deja(this, dinero: -_alcanza(_pago(0.08, 600, 8000)), moral: 7)]);
        }),
        ('Enmarcarla', () {
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Al lado de tu primer contrato. La letra es peor en el contrato.', _deja(this, moral: 3)]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Solo quería que te acordaras',
        'En los postres rompe la servilleta. «No era por el dinero.»\nTe pregunta si guardas los guantes.',
        ('Decir que sí', () {
          acabarHistoria(h, Desenlace.amistad);
          pesarCadaMes(1, 8, 'Quien te compró los guantes');
          return _y(['Es verdad. Le mandas uno, y te quedas el otro.', _deja(this, moral: 9)]);
        }),
        ('Decir la verdad: los tiraste', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['«Eran malísimos», dice. Os reís hasta que os miran.', _deja(this, moral: 6, disciplina: 1)]);
        }),
      );
    }
    final int todo = _pago(0.9, 4000, 90000), alMes = max(100, todo ~/ 24 ~/ 50 * 50);
    return _elige(
      'Sí que vale',
      via == 1 ? 'El juez se pone las gafas. «Aquí hay una fecha, una cifra y dos firmas.»' : 'Se come el postre, se limpia y vuelve a pedir el diez por ciento. Esta vez viene con su abogado.',
      ('Pagarlo de una vez', () {
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Le das el dinero y él te da la servilleta. Tiene una mancha de tomate.', _deja(this, dinero: -_alcanza(todo), moral: -5)]);
      }),
      ('Pagarlo a plazos', () {
        pagarCadaMes(_kServilleta, -alMes, 27);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Pagas ${enDolares(alMes)} al mes. Cada recibo lleva la foto de la servilleta.', _deja(this, moral: -6)]);
      }),
    );
  }

  // ── LO VIO EN TU VÍDEO ────────────────────────────────────────────────────

  _Escena _loVio(Historia h, String el) => _elige(
        'Lo vio en tu vídeo',
        'Un niño de diez años le ha hecho a otro, en el recreo, lo que tú hiciste en tu última victoria. El otro está bien.\n$el te enseña la noticia: en la foto sales tú.',
        ('Quitar el vídeo', () {
          gestoAnte(Mirada.medios, 4);
          _sigue(h, 40, 25, {'fue': 1});
          return _y(['Era el que más se había visto. Lo borras en dos toques.', _deja(this, moral: -2, seguidores: -_fans(0.03))]);
        }),
        ('Ir al colegio', () {
          gestoAnte(Mirada.aficion, 7);
          asi(Rasgo.responsabilidad, 6);
          _sigue(h, 40, 25, {'fue': 2});
          return _y(['Sesenta niños en el suelo del gimnasio. La primera pregunta es si duele.', _deja(this, moral: 5, fatiga: 4)]);
        }),
        ('Decir que tú no eres su padre', () {
          gestoAnte(Mirada.aficion, -8);
          asi(Rasgo.ego, 6);
          _sigue(h, 30, 20, {'fue': 0});
          return _y(['Tienes parte de razón. Es la parte que nadie copia.', _deja(this, moral: 1, seguidores: _fans(0.02))]);
        }),
      );

  _Escena _loVioDespues(Historia h, String el, int via) {
    if (via == 1) {
      return _elige(
        'Lo tienen otros mil',
        'Lo borraste tú, y ahora está en mil sitios, con música y sin tu nombre.\n$el te enseña uno en el que se oye reír a alguien.',
        ('Grabar cómo se para un golpe', () {
          gestoAnte(Mirada.aficion, 7);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Lo ve la décima parte de gente. A ti te vale esa.', _deja(this, moral: 6, iq: 1)]);
        }),
        ('Dejarlo correr', () {
          acabarHistoria(h, Desenlace.pasado);
          return _y(['A la semana hay otro vídeo de otro.', _deja(this, moral: -3, disciplina: 1)]);
        }),
      );
    }
    if (via == 2) {
      return _elige(
        'Vienen los dos',
        'Los dos niños del recreo están en la puerta del gimnasio, cada uno con su madre.\nQuieren aprender a hacerlo bien. Juntos.',
        ('Ponerles a entrenar juntos', () {
          gestoAnte(Mirada.gimnasio, 6);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['La primera lección es soltar. Tardan un mes en aprenderla.', _deja(this, moral: 9)]);
        }),
        ('Decirles que vuelvan con catorce', () {
          asi(Rasgo.prudencia, 4);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Apuntan la fecha en la mano. Las madres te dan las gracias con los ojos.', _deja(this, moral: 4, disciplina: 1)]);
        }),
      );
    }
    return _elige(
      'Una reunión de padres',
      'Tu frase está impresa en la puerta de un colegio. Las marcas preguntan a $el si es verdad que lo dijiste.',
      ('Ir a la reunión', () {
        gestoAnte(Mirada.aficion, 6);
        asi(Rasgo.humildad, 5);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Una hora de pie, escuchando. Al final alguien te acerca una silla.', _deja(this, moral: -1, fatiga: 4)]);
      }),
      ('No contestar', () {
        final String marca = quizaSeVaUnaMarca(45);
        gestoAnte(Mirada.comercial, -6);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['La hoja sigue en la puerta hasta junio.', marca, _deja(this, moral: -4, seguidores: -_fans(0.03))]);
      }),
    );
  }

  // ── UN CHEQUE HOY ─────────────────────────────────────────────────────────

  _Escena _adelanto(Historia h, String el) {
    final League? l = currentLeague;
    if (l == null) return _cerrar(h);
    final int n = redondearDinero((currentContractPurse * 1.4).round());
    consecuencias.deQue[h.tipo.name] = l.acronym;
    return _elige(
      'Un cheque con fecha de hoy',
      'La promotora te da ${enDolares(n)} ahora mismo. A cambio, tres peleas más con la bolsa que ya tienes.\n$el cuenta con los dedos y se calla.',
      ('Coger el cheque', () {
        fightsLeftOnContract += 3;
        contractSize += 3;
        asi(Rasgo.paciencia, -4);
        _sigue(h, 90, 50, {'fue': 1});
        return _y(['Lo cobras antes de comer. Tienes tres peleas más por cumplir.', _deja(this, dinero: n, promotora: 8, moral: 3)]);
      }),
      ('Dejarlo en la mesa', () {
        asi(Rasgo.paciencia, 5);
        _sigue(h, 80, 40, {'fue': 0});
        return _y(['Lo dejan ahí un rato, por si acaso. Miras por la ventana.', _deja(this, promotora: -3, disciplina: 1)]);
      }),
    );
  }

  _Escena _adelantoDespues(Historia h, String el, int via) {
    if (currentLeague == null || currentLeague!.acronym != consecuencias.deQue[h.tipo.name] || fightsLeftOnContract <= 0) return _cerrar(h);
    if (via == 1) {
      return _elige(
        'Lo que cobra el nuevo',
        'Han fichado a alguien con peor récord que tú. Cobra el triple.\nTú tienes ${enDolares(currentContractPurse)} por pelea, firmados.',
        ('Pedir que lo cambien', () {
          final String sube = _suerte(38) ? _subeTuBolsa(1.3) : '';
          if (sube.isEmpty) enfriarLasOfertas(14);
          acabarHistoria(h, sube.isEmpty ? Desenlace.distancia : Desenlace.respeto);
          return _y([sube.isEmpty ? 'Te enseñan tu firma, y debajo la fecha del cheque. Tardarán en volver a llamarte.' : 'Protestan, se miran y sacan otra hoja.', sube, _deja(this, promotora: sube.isEmpty ? -13 : -5, moral: sube.isEmpty ? -6 : 7)]);
        }),
        ('Cumplir lo que firmaste', () {
          asi(Rasgo.profesionalidad, 6);
          gestoAnte(Mirada.promotores, 7);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['No lo mencionas nunca. Ellos sí: «Ese cumple».', _deja(this, promotora: 10, moral: -4, disciplina: 1)]);
        }),
      );
    }
    return _elige(
      'Vuelven con otra hoja',
      'Ahora la promotora no trae un cheque: trae una bolsa más alta y dos peleas más.\n$el levanta las cejas.',
      ('Firmar', () {
        final String sube = _subeTuBolsa(1.25);
        fightsLeftOnContract += 2;
        contractSize += 2;
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Esperar valía dinero. Tienes dos peleas más por cumplir.', sube, _deja(this, promotora: 7, moral: 6)]);
      }),
      ('Esperar a quedar libre', () {
        asi(Rasgo.ambicion, 5);
        gestoAnte(Mirada.representantes, 4);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['«Tú sabrás», dicen. Sabes.', _deja(this, promotora: -6, moral: 4, ritmo: 6, meses: 6, porque: 'Pelear por el próximo contrato')]);
      }),
    );
  }

  // ── DIEZ CENTÍMETROS ──────────────────────────────────────────────────────

  _Escena _diez(Historia h, String el) {
    final int alMes = _pago(0.05, 150, 2500);
    final bool cabe = _cabeOtraMarca;
    return _elige(
      'Diez centímetros',
      'Una marca de colchones quiere tatuarse en tu espalda. Diez centímetros, de los que no se van.\n$el pregunta si pagan por letra.',
      ('Tumbarte en la camilla', () {
        dejarHuella('tatuaje');
        gestoAnte(Mirada.comercial, 4);
        asi(Rasgo.materialismo, 6);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Cuatro horas boca abajo. Pone «Duerme como un campeón».', _deja(this, dinero: _pago(1.5, 4000, 90000), moral: -1)]);
      }),
      ('Ofrecerles uno que se borre', () {
        if (cabe) firmarMarca('Colchones Sueño Largo', '', alMes, 8);
        acabarHistoria(h, Desenlace.respeto);
        return _y([cabe ? 'Aceptan. Pagan ${enDolares(alMes)} al mes, ocho meses, por una pegatina que se despega al sudar.' : 'Con las marcas que llevas no hay sitio. Pagan una noche y se van.', _deja(this, dinero: cabe ? 0 : _pago(0.1, 300, 6000), moral: 2)]);
      }),
      ('Volver a ponerte la camiseta', () {
        gestoAnte(Mirada.comercial, -3);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['«Piénsatelo.» Lo has pensado. $el se queda la tarjeta.', _deja(this, moral: 3, disciplina: 1)]);
      }),
    );
  }

  _Escena _espalda(Historia h, String el) => _elige(
        'Lo que llevas en la espalda',
        'Los dueños de aquella marca de colchones se han fugado con el dinero de cuatro mil clientes.\nSu frase sale en todas tus fotos.',
        ('Borrártelo', () {
          final String pelea = parar(6, 'La espalda en carne viva');
          gestoAnte(Mirada.aficion, 3);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Duele el doble que ponérselo. Doce días sin que nadie te agarre.', pelea.trimRight(), _deja(this, dinero: -_alcanza(_pago(0.1, 800, 9000)), moral: 2)]);
        }),
        ('Pelear con él al aire', () {
          final String marca = quizaSeVaUnaMarca(45);
          gestoAnte(Mirada.aficion, -8);
          asi(Rasgo.ego, 4);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Hay cuatro mil personas que no pueden verte de espaldas.', marca, _deja(this, moral: -4, seguidores: -_fans(0.04))]);
        }),
        ('Llevarlo tachado', () {
          gestoAnte(Mirada.aficion, 9);
          asi(Rasgo.responsabilidad, 5);
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Una raya gorda y, debajo, el teléfono de los afectados. $el sujeta el espejo.', _deja(this, moral: 6, fatiga: 4, seguidores: _fans(0.03))]);
        }),
      );
}
