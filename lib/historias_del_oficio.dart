// Las decisiones que te hacen mejor o peor peleador: tu gimnasio, tu gente, tu
// tiempo y tu disciplina, y lo que se rompe en casa si no estás. Siguen las
// reglas de lib/historias_de_casa.dart, y además:
//
//   · Lo que cambia, cambia de verdad (lib/consecuencias.dart): si tu gimnasio
//     cierra te vas a otro, y no vuelves salvo que lo salves.
//   · Casi todas piden elegir entre crecer y no hacer daño: el techo y el ritmo
//     por un lado; los tuyos, el dinero o el cuerpo por el otro.
//   · Lo que se apunta (de qué gimnasio, qué marca) va en Consecuencias.deQue.
//
// Una frase por línea. (test/historias_del_oficio_test.dart)
part of 'historias_escenas.dart';

const String _kBarrio = 'gimnasio.barrio', _kEnLasMontanas = 'Medio año en las montañas';

extension EscenasDelOficio on Manager {
  // ── A quién le puede pasar ────────────────────────────────────────────────

  (Fighter?, int, Hecho?)? _candidatoDelOficio(TipoDeHistoria t) {
    final Random r = azarDeHistorias;
    final f = currentFighter;
    bool libre(int id) => id > 0 && historias.puedeEmpezar(id, _mesDeHoy, tipo: t);
    (Fighter?, int, Hecho?)? uno(Iterable<Fighter> gente) {
      final l = [for (final x in gente) if (!identical(x, f) && x.name != scheduledFight?.opponent.name && libre(idDe(x))) x];
      if (l.isEmpty) return null;
      final Fighter x = l[r.nextInt(l.length)];
      return (x, idDe(x), null);
    }

    (Fighter?, int, Hecho?)? deCasa(Iterable<Cercano> gente) {
      final l = [for (final c in gente) if (libre(idDeCercano(c))) c];
      return l.isEmpty ? null : (null, idDeCercano(l[r.nextInt(l.length)]), null);
    }

    // De los de casa, si la vida está encendida.
    if (t.deCasa) {
      if (!conVida) return null;
      asegurarLosTuyos();
    }
    final Iterable<Cercano> estan = t.deCasa ? losQueLlaman : const [];
    final Gym? g = playerGym == null ? currentGym : null;
    final int semanas = scheduledFight == null ? 0 : weeksUntilFight();
    final bool normal = scheduledFight != null && !scheduledFight!.isKotsFight && !scheduledFight!.boxeo && !scheduledFight!.kick;
    switch (t) {
      case TipoDeHistoria.cierraTuGimnasio:
        if (g == null || !puedeCerrar(g) || _yaTieneSuHistoria(g) || mesesEnElGimnasio < 5) return null;
        // Uno que va lanzado no cierra de un día para otro.
        if (tuCasa case final GimnasioVivo x when x.enAuge && x.hoy >= 60 && !x.enApuros) return null;
        return uno(equipo);
      case TipoDeHistoria.nuevoDueno:
        if (g == null || _yaTieneSuHistoria(g) || mesesEnElGimnasio < 5 || sitiosParaIr().isEmpty) return null;
        return uno(equipo);
      case TipoDeHistoria.teEchan:
        // No es de un día para otro: ya se notaba en cómo te miraban.
        if (g == null || (casa.gestos[Mirada.gimnasio] ?? 0) > -5 || sitiosParaIr().isEmpty) return null;
        return uno(equipo);
      case TipoDeHistoria.estancado:
        if (g == null || mesesEnElGimnasio < 16 || f.age > 33 || sitiosParaIr(mejores: true).isEmpty) return null;
        return uno(equipo);
      case TipoDeHistoria.teFichan:
        if (g == null || f.winStreak < 2 || scheduledFight != null || _quienTeFicha(g) == null) return null;
        return uno(equipo);
      case TipoDeHistoria.seVaConTuPlan:
        if (!normal || semanas < 5 || semanas > 14 || delMundo(scheduledFight!.opponent.name) == null) return null;
        return uno([
          for (final x in equipo)
            if (personalidad(idDe(x)) case final Personalidad p when p[Rasgo.ambicion] + 5 > p[Rasgo.lealtad]) x,
        ]);
      case TipoDeHistoria.sparringRoto:
        return (scheduledFight != null && semanas < 4) || injuredWeeks > 0 ? null : uno(equipo);
      case TipoDeHistoria.vestuario:
        return money < 3000 ? null : uno(equipo);
      case TipoDeHistoria.duermeEnElGimnasio:
        return money < 6000 ? null : uno([for (final x in equipo) if (x.age <= 25 && !esTuHijo(x.name)) x]);
      case TipoDeHistoria.malasCostumbres:
        if (f.winStreak < 2 && f.socialMediaFollowers < 150000) return null;
        return uno(equipo);
      case TipoDeHistoria.rehacerse:
        if (f.age > 32 || scheduledFight != null || f.history.length < 6) return null;
        return uno(equipo);
      case TipoDeHistoria.doblando:
        return f.age < 24 || injuredWeeks > 0 || f.history.length < 5 ? null : uno(equipo);
      case TipoDeHistoria.pelicula:
        return f.socialMediaFollowers < 60000 || scheduledFight != null || injuredWeeks > 0 ? null : uno(equipo);
      case TipoDeHistoria.marcaYAmigo:
        return activeSponsors.isEmpty ? null : uno(equipo);
      case TipoDeHistoria.noLePagan:
        return currentLeague == null || fightsLeftOnContract <= 0
            ? null
            : uno([for (final x in equipo) if (_ligaDe(x)?.acronym == currentLeague!.acronym) x]);
      case TipoDeHistoria.rivalEnCasa:
        if (g == null && playerGym == null) return null;
        return uno([
          for (final n in rivals)
            if (!companeros.contains(n))
              if (delMundo(n) case final Fighter x when !noVuelve(x) && x.age <= 38) x,
        ]);
      case TipoDeHistoria.victoriaDiscutida:
        final FightRecord? u = f.history.firstOrNull;
        if (u == null || u.result != 'W' || !u.method.contains('Dividida') || rivalPedido != null || scheduledFight != null) return null;
        final Fighter? x = delMundo(u.opponentName);
        return x == null || x.weightClass != f.weightClass || _ligaDe(x)?.acronym != currentLeague?.acronym ? null : uno([x]);
      case TipoDeHistoria.seInunda:
        return playerGym == null || playerGym!.facilities.isEmpty ? null : uno(equipo);
      case TipoDeHistoria.agenteDosLados:
        if (agentContract == null || !isProfessional || currentFighter.wins + currentFighter.losses < 5) return null;
        final int id = idPorNombre(currentAgent.name);
        return libre(id) ? (null, id, null) : null;
      case TipoDeHistoria.crisis:
        if (!vida.conPareja || vida.tension < 45) return null;
        return deCasa(estan.where((c) => c.papel == Papel.pareja));
      case TipoDeHistoria.trasLaRuptura:
        if (vida.conPareja) return null;
        return deCasa(estan.where((c) => c.papel == Papel.hijo && c.edad(year) < 16));
      case TipoDeHistoria.lejos:
        if (!puedesIrteLejos || f.age > 33) return null;
        return deCasa(estan.where((c) => c.papel == Papel.pareja || c.papel == Papel.madre || c.papel == Papel.padre));
      case TipoDeHistoria.deudaDeCasa:
        // Con la casa que les compraste tú no hay deuda que valga.
        return money < 8000 || patrimonio.casaDeTusPadres ? null : deCasa(estan.where((c) => c.papel.padres));
      case TipoDeHistoria.peleaTuHermano:
        return deCasa(estan.where((c) => c.papel.hermanos && c.edad(year) >= 18 && c.edad(year) <= 33));
      case TipoDeHistoria.elSofa:
        return deCasa(estan.where((c) => c.papel == Papel.amigo && c.edad(year) >= 21 && c.cerca >= 35));
      case TipoDeHistoria.laBoda:
        if (!normal || semanas < 3 || semanas > 12) return null;
        return deCasa(estan.where((c) => (c.papel.hermanos || c.papel == Papel.amigo) && c.edad(year) >= 23));
      case TipoDeHistoria.videoViejo:
        return f.socialMediaFollowers < 40000 ? null : deCasa(estan.where((c) => c.papel == Papel.amigo));
      case TipoDeHistoria.accidente:
        return deCasa(estan.where((c) => c.papel == Papel.amigo || c.papel.hermanos));

      // Las de lib/historias_del_camino.dart.
      case TipoDeHistoria.dosVoces:
        return entrenadorPrincipal == null ? null : uno(equipo);
      case TipoDeHistoria.elProdigio:
        return f.age < 24 ? null : uno([for (final x in equipo) if (x.age <= 21) x]);
      case TipoDeHistoria.losNumeros || TipoDeHistoria.deBlanco:
        return f.history.length < 6 || f.age > 34 ? null : uno(equipo);
      case TipoDeHistoria.capitan:
        // En el tuyo ya mandas, y a quien acaba de llegar no se lo piden.
        return playerGym != null || mesesEnElGimnasio < 12 ? null : uno(equipo);
      case TipoDeHistoria.pesoPeligroso || TipoDeHistoria.teHanGrabado:
        return f.history.length < 4 ? null : uno(equipo);
      case TipoDeHistoria.ultimoCampamento:
        if (mesesEnElGimnasio < 6 && playerGym == null) return null;
        return uno([for (final x in equipo) if (x.age >= 34 && x.age > f.age + 3) x]);
      case TipoDeHistoria.clasesDeNoche:
        return money > 40000 || playerGym != null || mesesEnElGimnasio < 4 ? null : uno(equipo);
      case TipoDeHistoria.laMano:
        return scheduledFight != null || injuredWeeks > 0 || f.age < 23 || f.history.length < 5 || money < 5000 ? null : uno(equipo);
      case TipoDeHistoria.nueveHoras:
        // El aeropuerto cierra por la nieve: en invierno.
        if (month > 3 && month < 12) return null;
        return uno([for (final n in rivals) if (!companeros.contains(n)) if (delMundo(n) case final Fighter x) x]);
      case TipoDeHistoria.puertaCerrada:
        if (currentLeague == null || f.rank == 0 || injuredWeeks > 0 || (scheduledFight != null && semanas < 6)) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.rank == 0 && x.weightClass == f.weightClass)
              if (delMundo(x.name) case final Fighter y) y,
        ]);
      case TipoDeHistoria.victoriaFacil:
        // Se elige entre dos peleas que se firman en el acto: las dos tienen
        // que poder firmarse hoy.
        if (!puedesFirmarPeleaHoy || rivalPedido != null || f.winStreak < 1) return null;
        final List<Fighter> liga = [
          for (final x in getLeagueRanking(currentLeague!))
            if (x.name != f.name && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y)
                if (sePuedeFirmarContra(y)) y,
        ];
        final double yo = f.mediaGeneral.toDouble();
        final flojos = [for (final x in liga) if (x.rank != 0 && x.mediaGeneral < yo - 1 && x.wins + x.losses > 4) x]
          ..sort((a, b) => a.mediaGeneral.compareTo(b.mediaGeneral));
        if (flojos.isEmpty) return null;
        final (Fighter?, int, Hecho?)? duro = uno([for (final x in liga) if (x.rank != 0 && x.mediaGeneral > yo && x.name != flojos.first.name) x]);
        if (duro != null) consecuencias.deQue[t.name] = flojos.first.name;
        return duro;
      case TipoDeHistoria.directos || TipoDeHistoria.enLaCalle:
        if (t == TipoDeHistoria.directos && f.socialMediaFollowers < 15000) return null;
        return deCasa(estan.where((c) => c.papel == Papel.amigo && c.edad(year) >= 18));
      case TipoDeHistoria.contratoFijo:
        // Cuando aún no vives de esto.
        if (money > 20000 || f.age > 28 || f.socialMediaFollowers > 60000) return null;
        return deCasa(estan.where((c) => c.papel.padres || c.papel.hermanos && c.edad(year) >= 20));
      case TipoDeHistoria.fiebre:
        return deCasa(estan.where((c) => c.papel == Papel.hijo && c.edad(year) >= 2 && c.edad(year) <= 10));
      case TipoDeHistoria.suegros || TipoDeHistoria.telefono:
        return vida.conPareja ? deCasa(estan.where((c) => c.papel == Papel.pareja)) : null;
      case TipoDeHistoria.unPerro:
        return deCasa(estan.where((c) => c.papel == Papel.pareja || c.papel == Papel.hijo && c.edad(year) >= 4 || c.papel == Papel.madre));
      case TipoDeHistoria.laParte:
        if (!estan.any((c) => c.papel.padres)) return null;
        return deCasa(estan.where((c) => c.papel.hermanos && c.edad(year) >= 24));
      case TipoDeHistoria.aLaSombra:
        return f.socialMediaFollowers < 40000 ? null : deCasa(estan.where((c) => c.papel.hermanos && c.edad(year) >= 20));
      case TipoDeHistoria.noMira:
        return !normal || semanas < 3 || semanas > 12 ? null : deCasa(estan.where((c) => c.papel.padres));
      case TipoDeHistoria.seLeOlvida:
        return deCasa(estan.where((c) => c.papel == Papel.mentor && c.edad(year) >= 62));
      case TipoDeHistoria.estudios:
        return f.age > 27 ? null : deCasa(estan.where((c) => c.papel.padres));
      case TipoDeHistoria.alGramo:
        return deCasa(estan.where((c) => c.papel == Papel.pareja || c.papel == Papel.madre || c.papel == Papel.padre));
      default:
        return null;
    }
  }

  /// A cada gimnasio le pasa una sola cosa así: el de tu barrio tiene la suya
  /// (`elPrimerGimnasio`), y al que ya salvaste o ya cambió de dueño no le vuelve
  /// a pasar.
  bool _yaTieneSuHistoria(Gym g) =>
      (g.clave == _kBarrio && conVida) || consecuencias.sinCuota.contains(g.clave) || consecuencias.cuota.containsKey(g.clave);

  _Escena _escenaDelOficio(Historia h, String el) {
    final bool primera = h.etapa == Etapa.encuentro;
    final Cercano? c = cercano(h.quien);
    // Con gimnasio propio ya no va contigo lo que pase en el de antes.
    if (playerGym != null && const {
      TipoDeHistoria.cierraTuGimnasio, TipoDeHistoria.nuevoDueno, TipoDeHistoria.teEchan, TipoDeHistoria.estancado,
      TipoDeHistoria.teFichan,
    }.contains(h.tipo)) {
      return _cerrar(h);
    }
    return switch (h.tipo) {
      TipoDeHistoria.cierraTuGimnasio => primera ? _cierra(h, el) : _cierraDespues(h, el),
      TipoDeHistoria.nuevoDueno => primera ? _nuevoDueno(h, el) : _nuevoDuenoDespues(h, el),
      TipoDeHistoria.teEchan => primera ? _teEchan(h, el) : _teEchanDespues(h, el),
      TipoDeHistoria.estancado => primera ? _estancado(h, el) : _estancadoDespues(h, el),
      TipoDeHistoria.teFichan => primera ? _teFichan(h, el) : _teFichanDespues(h, el),
      TipoDeHistoria.seVaConTuPlan => primera ? _seVaConTuPlan(h, el) : _seVaConTuPlanDespues(h, el),
      TipoDeHistoria.sparringRoto => primera ? _sparringRoto(h, el) : _sparringRotoDespues(h, el),
      TipoDeHistoria.vestuario => primera ? _vestuario(h, el) : _vestuarioDespues(h, el),
      TipoDeHistoria.duermeEnElGimnasio => primera ? _duerme(h, el) : _duermeDespues(h, el),
      TipoDeHistoria.malasCostumbres => primera ? _costumbres(h, el) : _costumbresDespues(h, el),
      TipoDeHistoria.rehacerse => primera ? _rehacerse(h, el) : _rehacerseDespues(h, el),
      TipoDeHistoria.doblando => primera ? _doblando(h, el) : _doblandoDespues(h, el),
      TipoDeHistoria.pelicula => primera ? _pelicula(h, el) : _peliculaDespues(h, el),
      TipoDeHistoria.marcaYAmigo => primera ? _marcaYAmigo(h, el) : _marcaYAmigoDespues(h, el),
      TipoDeHistoria.noLePagan => primera ? _noLePagan(h, el) : _noLePaganDespues(h, el),
      TipoDeHistoria.rivalEnCasa => primera ? _rivalEnCasa(h, el) : _rivalEnCasaDespues(h, el),
      TipoDeHistoria.victoriaDiscutida => primera ? _discutida(h, el) : _discutidaDespues(h, el),
      TipoDeHistoria.seInunda => primera ? _seInunda(h, el) : _seInundaDespues(h, el),
      TipoDeHistoria.agenteDosLados => primera ? _dosLados(h, el) : _dosLadosDespues(h, el),
      _ when c == null => _cerrar(h),
      TipoDeHistoria.crisis => primera ? _crisis(h, c) : _crisisDespues(h, c),
      TipoDeHistoria.trasLaRuptura => primera ? _trasLaRuptura(h, c) : _trasLaRupturaDespues(h, c),
      TipoDeHistoria.lejos => primera ? _lejos(h, c) : _lejosDespues(h, c),
      TipoDeHistoria.deudaDeCasa => primera ? _deuda(h, c) : _deudaDespues(h, c),
      TipoDeHistoria.peleaTuHermano => primera ? _hermano(h, c) : _hermanoDespues(h, c),
      TipoDeHistoria.elSofa => primera ? _sofa(h, c) : _sofaDespues(h, c),
      TipoDeHistoria.laBoda => primera ? _boda(h, c) : _bodaDespues(h, c),
      TipoDeHistoria.videoViejo => primera ? _video(h, c) : _videoDespues(h, c),
      TipoDeHistoria.accidente => primera ? _accidente(h, c) : _accidenteDespues(h, c),
      _ => null,
    };
  }

  // ── Piezas ────────────────────────────────────────────────────────────────

  Gym? _elGimnasio(Historia h) => gymPorClave(consecuencias.deQue[h.tipo.name] ?? '');
  void _esDe(Historia h, String que) => consecuencias.deQue[h.tipo.name] = que;

  /// Quien te quiere en su equipo: un gimnasio mejor que el tuyo.
  Gym? _quienTeFicha(Gym hoy) {
    final l = [
      for (final g in todosLosGimnasios)
        if (g.tier.index == min(hoy.tier.index + 1, GymTier.values.length - 1) && g.tier.index > hoy.tier.index)
          if (sePuedeEntrenarEn(g)) g,
    ];
    // Los de aquí cerca, antes que cruzar el mundo.
    final cerca = [for (final g in l) if (g.region == hoy.region) g];
    final de = cerca.isEmpty ? l : cerca;
    return de.isEmpty ? null : de[(mesDeHoy ~/ 12) % de.length];
  }

  bool _llega(int cuanto) => money >= cuanto;

  /// Lo que cuesta salvar un gimnasio.
  int _salvarlo(Gym g) => switch (g.tier) {
        GymTier.basico => 12000,
        GymTier.medio => 45000,
        GymTier.elite => 180000,
        GymTier.legendary => 400000,
      };

  // ── TU GIMNASIO CIERRA ────────────────────────────────────────────────────

  _Escena _cierra(Historia h, String el) {
    final Gym? g = currentGym;
    if (g == null) return _cerrar(h);
    _esDe(h, g.clave);
    final int debe = _salvarlo(g);
    tuGimnasioDebe(g, debe);
    final bool puedes = _llega(debe);
    return RandomEvent(
      'Tu gimnasio cierra',
      '${g.name} debe ${enDolares(debe)} y no llega a fin de mes.\n'
          'El dueño lo cuenta con la voz muy baja. $el ya mira otros sitios.\n'
          'Si cierra, tendrás que irte a otro y no podrás volver.',
      puedes ? 'Pagar la deuda' : 'Montar una velada para salvarlo',
      'Recoger tus cosas',
      (_) {
        asi(Rasgo.generosidad, 5);
        if (!puedes) {
          _sigue(h, 6, 5, {'via': 2});
          return 'Hacéis los carteles a mano. Peleáis todos, y todos vendéis entradas.\n${_deja(this, fatiga: 10)}';
        }
        gestoAnte(Mirada.gimnasio, 12);
        consecuencias.sinCuota.add(g.clave);
        tuGimnasioSeSalva(g);
        ponerHito(TipoHito.vida, 'Salvas tu gimnasio');
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 150, 60, {'via': 1});
        return 'Firmas delante de todos. Nadie aplaude: están llorando.\n'
            'Desde hoy no pagas cuota.\n${_deja(this, dinero: -debe, moral: 8)}';
      },
      (_) {
        final Gym? otro = cerrarGimnasio(g);
        ponerHito(TipoHito.vida, 'Cierra ${g.name}');
        _sigue(h, 1, 1, {'via': 3});
        return 'Se apagan las luces y alguien tarda en encontrar la llave. ${g.name} cierra para siempre.\n'
            '${otro == null ? '' : 'De momento entrenas en ${otro.name}.\n'}${_deja(this, moral: -6)}';
      },
    );
  }

  _Escena _cierraDespues(Historia h, String el) {
    final Gym? g = _elGimnasio(h);
    if (g == null) return _cerrar(h);
    final int debe = _salvarlo(g);
    switch (h.datos['via']) {
      case 1:
        final int parte = max(100, debe * 3 ~/ 200);
        return RandomEvent(
          'Las cuentas salen',
          '${g.name} da beneficios por primera vez en años.\nQuieren que te lleves tu parte.',
          'Cobrar tu parte',
          'Que se quede en el gimnasio',
          (_) {
            gestoAnte(Mirada.gimnasio, -4);
            pagarCadaMes('Tu parte del gimnasio', parte, 24);
            acabarHistoria(h, Desenlace.respeto);
            return 'Un sobre cada mes, durante dos años: ${enDolares(parte)}. Nadie te lo reprocha, pero lo saben todos.';
          },
          (_) {
            gestoAnte(Mirada.gimnasio, 8);
            acabarHistoria(h, Desenlace.amistad);
            return 'Con ese dinero llega material nuevo y gente de fuera a hacer asaltos.\n'
                '${_deja(this, moral: 5, ritmo: 12, meses: 8, porque: 'Tu gimnasio, mejor que nunca')}';
          },
        );
      case 2:
        final int fans = currentFighter.socialMediaFollowers;
        final bool lleno = (h.datos['s'] ??= _suerte((20 + 90 * fans / (fans + debe * 1.5)).clamp(20, 88)) ? 1 : 0) == 1;
        if (lleno) {
          return RandomEvent(
            'No cabe nadie más',
            'La cola da la vuelta a la manzana. Sobra dinero para pagar la deuda.',
            'Dejar también lo que sobra',
            'Quedarte con lo que sobra',
            (_) {
              consecuencias.sinCuota.add(g.clave);
              tuGimnasioSeSalva(g);
              gestoAnte(Mirada.gimnasio, 12);
              ponerHito(TipoHito.vida, 'Salváis ${g.name} entre todos');
              acabarHistoria(h, Desenlace.amistad);
              return '${g.name} sigue abierto, y tu cuota se acabó para siempre.\n${_deja(this, moral: 9)}';
            },
            (_) {
              gestoAnte(Mirada.gimnasio, -6);
              tuGimnasioSeSalva(g);
              acabarHistoria(h, Desenlace.pasado);
              return '${g.name} sigue abierto. $el cuenta el dinero dos veces y no dice nada.\n${_deja(this, dinero: debe ~/ 4)}';
            },
          );
        }
        final int falta = debe ~/ 2;
        final int alMes = (falta * 1.2 / 12 / 50).ceil() * 50;
        return RandomEvent(
          'Media grada vacía',
          'Llovía, y no vino casi nadie.\nFaltan ${enDolares(falta)} para salvar ${g.name}.',
          _llega(falta) ? 'Poner lo que falta' : 'Pedir un préstamo a tu nombre',
          'Asumir que se acabó',
          (_) {
            consecuencias.sinCuota.add(g.clave);
            tuGimnasioSeSalva(g);
            gestoAnte(Mirada.gimnasio, 14);
            ponerHito(TipoHito.vida, 'Salvas tu gimnasio');
            final bool hay = _llega(falta);
            if (!hay) pagarCadaMes('Préstamo del gimnasio', -alMes, 12);
            acabarHistoria(h, Desenlace.amistad);
            return '${g.name} no cierra. La cuota, para ti, ya no existe.\n'
                '${hay ? _deja(this, dinero: -falta, moral: 6) : 'Pagarás ${enDolares(alMes)} al mes durante un año.'}';
          },
          (_) {
            final Gym? otro = cerrarGimnasio(g);
            _sigue(h, 1, 1, {'via': 3});
            return 'Recogéis las sillas en silencio. ${g.name} cierra para siempre.\n'
                '${otro == null ? '' : 'De momento entrenas en ${otro.name}.\n'}${_deja(this, moral: -8)}';
          },
        );
      case 3:
        final Gym? aqui = currentGym;
        final Gym? alli = sitiosParaIr().firstOrNull;
        if (aqui == null || alli == null || persona(h.quien) == null) {
          _sigue(h, 120, 60, {'via': 4});
          return null;
        }
        return RandomEvent(
          'Cada uno por su lado',
          'La gente de siempre se reparte por la ciudad.\n'
              '$el se va a ${alli.name} (${enDolares(cuotaDe(alli))} al mes) y te ha guardado una taquilla.',
          'Irte con $el',
          'Quedarte en ${aqui.name}',
          (_) {
            irseA(alli, con: [el]);
            _gesto(h, TipoDeHecho.respeto);
            _sigue(h, 120, 60, {'via': 4});
            return 'Otra puerta, otro olor. Por lo menos hay una cara conocida.\n${_deja(this, moral: 4)}';
          },
          (_) {
            _sigue(h, 120, 60, {'via': 4});
            return 'Aquí nadie sabe cómo entrenas. Tendrás que enseñárselo.\n${_deja(this, disciplina: 1, moral: -2)}';
          },
        );
      default:
        if (!estaCerrado(g) || quedaLejos(g)) return _cerrar(h);
        final int precio = debe * 3 ~/ 2;
        final bool puedes = _llega(precio);
        return RandomEvent(
          'Se vende el local',
          'Donde estaba ${g.name} hay un cartel de una inmobiliaria.\n'
              'Por la ventana se ve tu saco, colgado todavía.\n'
              '${puedes ? 'Piden ${enDolares(precio)}.' : 'Piden ${enDolares(precio)}, y no los tienes.'}',
          puedes ? 'Comprarlo y volver a abrir' : 'Hacerle una foto al saco',
          'Pasar de largo',
          (_) {
            if (!puedes) {
              acabarHistoria(h, Desenlace.pasado);
              return 'La pones de fondo de pantalla.\n${_kNoVuelve(g)}\n${_deja(this, disciplina: 1, moral: 2)}';
            }
            consecuencias
              ..cerrados.remove(g.clave)
              ..sinCuota.add(g.clave);
            gestoAnte(Mirada.gimnasio, 10);
            ponerHito(TipoHito.vida, 'Reabres ${g.name}');
            acabarHistoria(h, Desenlace.amistad);
            return '${g.name} vuelve a encender las luces. Puedes entrenar allí cuando quieras, sin pagar.\n'
                '${_deja(this, dinero: -precio, moral: 10)}';
          },
          (_) {
            acabarHistoria(h, Desenlace.pasado);
            return '${_kNoVuelve(g)}\n${_deja(this, moral: -3)}';
          },
        );
    }
  }

  String _kNoVuelve(Gym g) => 'Meses después ponen una lavandería. ${g.name} no volverá a abrir.';

  // ── CAMBIA DE DUEÑO ───────────────────────────────────────────────────────

  _Escena _nuevoDueno(Historia h, String el) {
    final Gym? g = currentGym, otro = sitiosParaIr().firstOrNull;
    if (g == null || otro == null) return _cerrar(h);
    _esDe(h, g.clave);
    final int sube = g.monthlyCost * 160 ~/ 100;
    tuGimnasioCambiaDeDueno(g);
    return RandomEvent(
      'Han vendido tu gimnasio',
      'Una cadena se queda con ${g.name}. La cuota sube a ${enDolares(sube)}.\n'
          'Por las mañanas habrá clases de baile. $el ya ha vaciado su taquilla.',
      'Quedarte y pagar más',
      'Irte con $el',
      (_) {
        consecuencias.cuota[g.clave] = 60;
        if (persona(h.quien) case final Fighter f) seVaDelGimnasio(f, 18);
        seVaMedioGimnasio(18);
        _sigue(h, 60, 40, {'via': 1});
        return 'El primer día te piden el carné en la puerta. El vestuario está medio vacío.\n${_deja(this, moral: -3)}';
      },
      (_) {
        irseA(otro, con: [el]);
        consecuencias.cuota[g.clave] = 60;
        asi(Rasgo.lealtad, 3);
        _gesto(h, TipoDeHecho.respeto);
        _sigue(h, 90, 60, {'via': 2});
        return 'Desde hoy entrenas en ${otro.name}. $el lleva las guantillas de los dos.\n${_deja(this, moral: 3)}';
      },
    );
  }

  _Escena _nuevoDuenoDespues(Historia h, String el) {
    final Gym? g = _elGimnasio(h);
    if (g == null || !sePuedeEntrenarEn(g)) return _cerrar(h);
    if (h.datos['via'] == 1) {
      if (currentGym?.clave != g.clave) return _cerrar(h);
      return RandomEvent(
        'Tu cara en la puerta',
        'Los nuevos dueños de ${g.name} quieren tu foto en la fachada.\nA cambio, no volverías a pagar cuota.\nLos pocos que quedan de antes te miran.',
        'Poner la cara',
        'Decir que no',
        (_) {
          consecuencias.sinCuota.add(g.clave);
          gestoAnte(Mirada.gimnasio, -8);
          gestoAnte(Mirada.comercial, 4);
          acabarHistoria(h, Desenlace.distancia);
          return 'Tres metros de alto. Alguien te pinta un bigote la primera noche.\n${_deja(this, seguidores: 4000)}';
        },
        (_) {
          consecuencias.cuota[g.clave] = 100;
          gestoAnte(Mirada.gimnasio, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Al mes siguiente la cuota vuelve a subir. Los de siempre te invitan a café.\n${_deja(this, moral: 4)}';
        },
      );
    }
    return RandomEvent(
      'La cadena se va',
      'El baile no dio dinero. ${g.name} vuelve a manos de su gente, con la cuota de antes.\nTe han guardado el sitio.',
      'Volver',
      'Quedarte donde estás',
      (_) {
        consecuencias.cuota[g.clave] = 0;
        irseA(g, con: [el]);
        acabarHistoria(h, Desenlace.amistad);
        return 'La misma humedad en el techo. Nadie la había echado tanto de menos.\n${_deja(this, moral: 7)}';
      },
      (_) {
        consecuencias.cuota[g.clave] = 0;
        acabarHistoria(h, Desenlace.pasado);
        return 'Les mandas un mensaje largo. Aquí ya has empezado algo.\n${_deja(this, disciplina: 1, moral: 2)}';
      },
    );
  }

  // ── TE ECHAN ──────────────────────────────────────────────────────────────

  _Escena _teEchan(Historia h, String el) {
    final Gym? g = currentGym;
    if (g == null) return _cerrar(h);
    _esDe(h, g.clave);
    return RandomEvent(
      'La gente está harta de ti',
      'En ${g.name} se han juntado sin avisarte.\n$el habla por todos: o cambias, o te vas.',
      'Pedir perdón delante de todos',
      'Vaciar la taquilla',
      (_) {
        if (_suerte(60 + (casa.manera[Rasgo.humildad] ?? 0))) {
          casa.gestos[Mirada.gimnasio] = 0;
          asi(Rasgo.humildad, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Te tiembla la voz. $el te tira unas guantillas: «Venga, que se hace tarde».\n${_deja(this, moral: -3, disciplina: 2)}';
        }
        final Gym? otro = vetarteEn(g, 24);
        casa.gestos[Mirada.gimnasio] = 0;
        _sigue(h, 362, 60, {'via': 1});
        return 'Llegas tarde. Ya habían votado.\n${otro == null ? '' : 'Desde hoy entrenas en ${otro.name}.\n'}${_deja(this, moral: -10)}';
      },
      (_) {
        final Gym? otro = vetarteEn(g, 24);
        casa.gestos[Mirada.gimnasio] = 0;
        asi(Rasgo.ego, 5);
        _sigue(h, 362, 60, {'via': 1});
        return 'Sales sin mirar atrás. Nadie te para.\n${otro == null ? '' : 'Desde hoy entrenas en ${otro.name}.\n'}${_deja(this, moral: -5, pegada: 1)}';
      },
    );
  }

  _Escena _teEchanDespues(Historia h, String el) {
    final Gym? g = _elGimnasio(h);
    if (g == null || !sePuedeEntrenarEn(g) || currentGym?.clave == g.clave) return _cerrar(h);
    return RandomEvent(
      'La puerta de siempre',
      'Dos años después, pasas por delante de ${g.name}.\n$el está en la entrada y no aparta la mirada.',
      'Cruzar la puerta',
      'Saludar y seguir',
      (_) {
        irseA(g, con: [el]);
        asi(Rasgo.humildad, 4);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.amistad);
        return 'Nadie dice «bienvenido». Alguien te deja sitio en el banco. Vuelves a entrenar aquí.\n${_deja(this, moral: 8)}';
      },
      (_) {
        acabarHistoria(h, Desenlace.respeto);
        return 'Un gesto con la cabeza. Con eso, la cuenta queda a cero.\n${_deja(this, moral: 3)}';
      },
    );
  }

  // ── ESTANCADO ─────────────────────────────────────────────────────────────

  _Escena _estancado(Historia h, String el) {
    final Gym? g = currentGym, otro = sitiosParaIr(mejores: true).firstOrNull;
    if (g == null || otro == null) return _cerrar(h);
    _esDe(h, g.clave);
    return RandomEvent(
      'Aquí ya no aprendes',
      'Llevas ${mesesEnElGimnasio ~/ 12 >= 2 ? '${mesesEnElGimnasio ~/ 12} años' : 'más de un año'} en ${g.name} y ganas todos los asaltos.\n'
          'En ${otro.name} los perderías. Eso es justo lo que te falta.\n'
          '$el, que lleva contigo desde el principio, te pregunta qué te pasa.',
      'Irte a ${otro.name}',
      'Quedarte con los tuyos',
      (_) {
        irseA(otro);
        gestoAnte(Mirada.gimnasio, -5);
        asi(Rasgo.ambicion, 6);
        final Fighter? f = persona(h.quien);
        final bool duele = personalidad(h.quien)[Rasgo.tolerancia] < 55;
        if (duele) _gesto(h, TipoDeHecho.desplante);
        if (f != null) consecuencias.seFueron[idDe(f)] = mesDeHoy + 24;
        _sigue(h, 45, 25, {'via': 1});
        return '${duele ? '$el no baja a despedirse.' : '$el te da un abrazo y no te suelta en un rato.'}\n'
            '${_deja(this, moral: -8, techo: 2, ritmo: 20, meses: 8, porque: 'Un gimnasio donde pierdes asaltos')}';
      },
      (_) {
        asi(Rasgo.lealtad, 6);
        gestoAnte(Mirada.gimnasio, 6);
        _gesto(h, TipoDeHecho.respeto);
        _sigue(h, 90, 40, {'via': 2});
        return 'Esa noche cenáis todos juntos. Mañana, los mismos asaltos con la misma gente.\n'
            '${_deja(this, moral: 8, ritmo: -18, meses: 10, porque: 'Estancado con los de siempre')}';
      },
      optionC: 'Dar un portazo e irte a uno rival',
      onOptionC: (_) {
        // De malas: no vuelves, y los que dejas son rivales.
        consecuencias.deQue['portazo'] = g.clave;
        dejarHuella('portazo', h.quien);
        final List<String> atras = [for (final f in equipo.take(3)) f.name];
        irseA(otro, conTuEntrenador: false);
        vetarteEn(g, 600);
        for (final n in atras) {
          if (!rivals.contains(n)) rivals.add(n);
          calentar(n, 30);
        }
        gestoAnte(Mirada.gimnasio, -16);
        gestoAnte(Mirada.entrenadores, -6);
        asi(Rasgo.ego, 7);
        _gesto(h, TipoDeHecho.desplante);
        _sigue(h, 45, 25, {'via': 1});
        return 'Dices en voz alta lo que piensas de todos. Desde hoy entrenas en ${otro.name}, y aquí no vuelves.\n'
            '${_deja(this, moral: 2, techo: 2, ritmo: 22, meses: 8, porque: 'Un gimnasio donde pierdes asaltos')}';
      },
    );
  }

  _Escena _estancadoDespues(Historia h, String el) {
    final Gym? g = _elGimnasio(h), hoy = currentGym;
    if (g == null || hoy == null) return _cerrar(h);
    if (h.datos['via'] == 1) {
      if (hoy.clave == g.clave) return _cerrar(h);
      final bool puedesVolver = sePuedeEntrenarEn(g);
      return RandomEvent(
        'El último de la fila',
        'En ${hoy.name} te tumban todos los días y nadie se aprende tu nombre.\n'
            'Hoy has comido a solas en el coche.',
        'Mañana, otra vez',
        puedesVolver ? 'Volver a ${g.name}' : 'Buscar a alguien con quien hablar',
        (_) {
          asi(Rasgo.perseverancia, 6);
          acabarHistoria(h, Desenlace.distancia);
          return 'A los dos meses alguien te guarda sitio en la mesa.\n'
              '${_deja(this, moral: -7, fatiga: 12, techo: 1, lucha: 1, porque: 'Aguantar siendo el peor del gimnasio')}';
        },
        (_) {
          if (!puedesVolver) {
            acabarHistoria(h, Desenlace.pasado);
            return 'Resulta que el de la taquilla de al lado también come solo.\n${_deja(this, moral: 6)}';
          }
          irseA(g, con: [if (_suerte(60)) el]);
          consecuencias.seFueron.remove(h.quien);
          acabarHistoria(h, Desenlace.respeto);
          return 'Te reciben con bromas. Debajo de alguna hay una pregunta.\n'
              '${_deja(this, moral: 6, techo: -1, ritmo: -8, meses: 5, porque: 'Volver antes de tiempo')}';
        },
      );
    }
    if (hoy.clave != g.clave) return _cerrar(h);
    final int alMes = max(300, (bolsaDeReferencia * 0.04 / 50).round() * 50);
    return RandomEvent(
      'El mismo saco, los mismos golpes',
      'Tu entrenador repasa el vídeo y lo para a la mitad.\n«Hace un año hacías exactamente lo mismo.»',
      'Pagar a gente de fuera para tus asaltos',
      'A ti te va bien así',
      (_) {
        pagarCadaMes('Sparrings de fuera', -alMes, 10);
        acabarHistoria(h, Desenlace.respeto);
        return 'Dos días por semana vienen a buscarte las cosquillas: ${enDolares(alMes)} al mes. '
            '$el se apunta sin que se lo pidas.\n'
            '${_deja(this, ritmo: 14, meses: 10, fatiga: 6, porque: 'Sparrings de fuera')}';
      },
      (_) {
        asi(Rasgo.ambicion, -4);
        acabarHistoria(h, Desenlace.amistad);
        return 'Hay sitios donde te quieren aunque no mejores. Eso también vale algo.\n'
            '${_deja(this, moral: 7, techo: -2, porque: 'Quedarte donde ya no aprendías')}';
      },
    );
  }

  // ── TE QUIEREN EN OTRO SITIO ──────────────────────────────────────────────

  _Escena _teFichan(Historia h, String el) {
    final Gym? g = currentGym;
    final Gym? otro = g == null ? null : _quienTeFicha(g);
    if (g == null || otro == null) return _cerrar(h);
    _esDe(h, '${g.clave}>${otro.clave}');
    return RandomEvent(
      '${otro.name} te abre la puerta',
      'Entrenarías allí sin pagar cuota.\nLa condición es llegar solo: ni tu entrenador ni tu gente.\n'
          '$el estaba al lado cuando ha sonado el teléfono.',
      'Aceptar',
      'Decir que no vas sin los tuyos',
      (_) {
        final t = entrenadorPrincipal;
        irseA(otro);
        if (t != null) {
          // Tu entrenador se queda donde estabais.
          tecnicos.enGimnasio.removeWhere((k, c) => c == t.clave);
          tecnicos.enGimnasio[g.clave] = t.clave;
        }
        consecuencias.sinCuota.add(otro.clave);
        gestoAnte(Mirada.gimnasio, -10);
        gestoAnte(Mirada.entrenadores, -4);
        asi(Rasgo.lealtad, -6);
        _gesto(h, TipoDeHecho.desplante);
        _sigue(h, 50, 30, {'via': 1});
        return 'Firmas en una oficina con vistas. En el ascensor borras tres mensajes a medio escribir.\n'
            '${_deja(this, moral: -5, techo: 2, ritmo: 15, meses: 6, porque: 'Irte solo a un gimnasio grande')}';
      },
      (_) {
        gestoAnte(Mirada.gimnasio, 12);
        asi(Rasgo.lealtad, 6);
        final t = entrenadorPrincipal;
        if (t != null) cambiarLealtad(t.nombre, 12);
        _gesto(h, TipoDeHecho.respeto);
        _sigue(h, 70, 40, {'via': 2});
        return '«Tú sabrás», te dicen al otro lado, y cuelgan. $el no pregunta, pero ha oído la respuesta.\n${_deja(this, moral: 7)}';
      },
    );
  }

  _Escena _teFichanDespues(Historia h, String el) {
    final List<String> l = (consecuencias.deQue[h.tipo.name] ?? '').split('>');
    Gym? de(int i) => l.length != 2 ? null : gymPorClave(l[i]);
    final Gym? antes = de(0), otro = de(1);
    if (antes == null || otro == null) return _cerrar(h);
    if (h.datos['via'] == 1) {
      if (currentGym?.clave != otro.clave || !sePuedeEntrenarEn(antes)) return _cerrar(h);
      return RandomEvent(
        'Cinco campeones y tú',
        'En ${otro.name} hay fotos de cinturones en todas las paredes. La tuya no está.\n'
            'El entrenador jefe todavía te llama por el apellido de otro.',
        'Ganarte la foto',
        'Llamar a tu gimnasio de antes',
        (_) {
          asi(Rasgo.competitividad, 5);
          acabarHistoria(h, Desenlace.pasado);
          return 'Llegas antes y te vas después. Un día acierta con tu nombre.\n${_deja(this, fatiga: 14, moral: -4, lucha: 1, pegada: 1)}';
        },
        (_) {
          if (_suerte(45 + (casa.gestos[Mirada.gimnasio] ?? 0))) {
            irseA(antes, con: [el]);
            consecuencias.sinCuota.remove(otro.clave);
            acabarHistoria(h, Desenlace.amistad);
            return '«La llave está donde siempre», contesta $el. Vuelves a ${antes.name}.\n${_deja(this, moral: 9)}';
          }
          consecuencias.vetado[antes.clave] = mesDeHoy + 18;
          acabarHistoria(h, Desenlace.distancia);
          return 'Suena mucho rato. Luego, un mensaje: «Aquí ya no hay sitio».\n${_deja(this, moral: -9, disciplina: 1)}';
        },
      );
    }
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    if (personalidad(h.quien)[Rasgo.ambicion] < 50) {
      return RandomEvent(
        'Lo que dejaste pasar',
        '$el te da una caja. Dentro, una placa: «Por quedarte».\nLa han pagado entre todos.',
        'Colgarla en el gimnasio',
        'Llevártela a casa',
        (_) {
          gestoAnte(Mirada.gimnasio, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'Está torcida. Nadie se atreve a tocarla.\n${_deja(this, moral: 6)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.amistad);
          return 'La pones en la mesilla. Hay días que hace falta leerla.\n${_deja(this, disciplina: 2)}';
        },
      );
    }
    return RandomEvent(
      '$el ocupa tu sitio',
      'Llamaron a $el después de ti. Se va a ${otro.name}.\n«Tú dijiste que no. Yo no puedo permitírmelo.»',
      'Ayudarle con la mudanza',
      'Decirle lo que piensas',
      (_) {
        seVaDelGimnasio(f, 36);
        f.potentialCap = min(97, f.potentialCap + 2);
        _gesto(h, TipoDeHecho.ayuda);
        acabarHistoria(h, Desenlace.amistad);
        return 'Cinco cajas y un saco viejo. El saco te lo deja a ti.\n${_deja(this, moral: -3, fatiga: 4)}';
      },
      (_) {
        seVaDelGimnasio(f, 60);
        f.potentialCap = min(97, f.potentialCap + 2);
        calentar(el, 20);
        acabarHistoria(h, Desenlace.reavivada);
        return 'Se va sin contestar. Si algún día peleáis, los dos os acordaréis de esto.\n${_deja(this, pegada: 1, moral: -5)}';
      },
    );
  }

  // ── SE VA CON TU PLAN ─────────────────────────────────────────────────────

  _Escena _seVaConTuPlan(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    final sf = scheduledFight;
    if (f == null || sf == null) return _cerrar(h);
    final int riv = idDe(sf.opponent);
    final String rival = sf.opponent.name;
    return RandomEvent(
      '$el cambia de bando',
      '$el se va a entrenar con $rival. Le pagan más de lo que gana peleando.\n'
          'Ha estado en todos tus entrenamientos.\n$_yHayPelea',
      'Cambiar el plan entero',
      'No tocar nada',
      (_) {
        seVaDelGimnasio(f, 48);
        sf.plan = -1;
        _gesto(h, TipoDeHecho.desplante, suyo: true);
        _sigue(h, weeksUntilFight() + 3, 4, {'via': 1, 'riv': riv});
        return 'Tiráis meses de trabajo a la papelera y empezáis otra vez. Tendrás que elegir otro plan.\n${_deja(this, fatiga: 16, iq: 1)}';
      },
      (_) {
        seVaDelGimnasio(f, 48);
        consecuencias.sabeTuPlan = riv;
        _gesto(h, TipoDeHecho.desplante, suyo: true);
        _sigue(h, weeksUntilFight() + 3, 4, {'via': 2, 'riv': riv});
        return 'Que lo sepan. $rival llegará con respuesta para lo que mejor haces.\n${_deja(this, moral: 3)}';
      },
    );
  }

  _Escena _seVaConTuPlanDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    final FightRecord? r = currentFighter.history.firstOrNull;
    final String rival = nombreDeId(h.datos['riv'] ?? 0);
    if (f == null || r == null || r.opponentName != rival || (r.result != 'W' && r.result != 'L')) return _cerrar(h);
    if (r.result == 'W') {
      return RandomEvent(
        'No le sirvió de nada',
        'Ganaste a $rival con $el sentado en la otra esquina.\nTe espera en el pasillo, con la capucha puesta.',
        'Escuchar lo que tenga que decir',
        'Pasar por delante',
        (_) {
          asi(Rasgo.tolerancia, 4);
          vuelveAlGimnasio(f);
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.respeto);
          return 'Debía seis meses de alquiler. El lunes vuelve a entrenar contigo.\n${_deja(this, moral: 4)}';
        },
        (_) {
          calentar(el, 15);
          acabarHistoria(h, Desenlace.distancia);
          return 'Os rozáis el hombro. Ninguno se gira.\n${_deja(this, moral: 2, disciplina: 1)}';
        },
      );
    }
    final bool mismo = f.weightClass == currentFighter.weightClass && _ligaDe(f)?.acronym == currentLeague?.acronym && currentLeague != null;
    return RandomEvent(
      'Sabía cada golpe',
      '$rival da las gracias a $el delante de las cámaras.\n«Sin él, esta noche no la gano.»',
      mismo ? 'Pedir pelear contra $el' : 'Contestar en directo',
      'Apagar la tele y apuntar en qué fallaste',
      (_) {
        calentar(el, 30);
        if (mismo) prometerPelea(el);
        acabarHistoria(h, Desenlace.reavivada);
        return '${mismo ? 'La promotora ya tiene los dos nombres encima de la mesa.' : 'Dices su nombre tres veces. Mañana estará en todos lados.'}\n${_deja(this, seguidores: 5000, moral: 4)}';
      },
      (_) {
        asi(Rasgo.paciencia, 4);
        acabarHistoria(h, Desenlace.pasado);
        return 'Cuatro hojas. En la última pone: «Dejar de ser tan fácil de leer».\n'
            '${_deja(this, iq: 1, moral: -4, ritmo: 8, meses: 4, porque: 'Aprender de quien te vendió')}';
      },
    );
  }

  // ── UN GOLPE DE MÁS ───────────────────────────────────────────────────────

  _Escena _sparringRoto(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    final int medico = _pago(0.06, 400, 8000);
    return RandomEvent(
      'Un golpe de más',
      'Último asalto del día. $el cae y tarda en levantarse.\nNo era una pelea, pero pegaste como si lo fuera.',
      'Llevarle al hospital y pagarlo',
      'Decir que así se aprende',
      (_) {
        f.chin = max(40, f.chin - 1);
        quedaDeBaja(f, 1);
        asi(Rasgo.responsabilidad, 5);
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 14, 10, {'fue': 1});
        return 'Cuatro horas en una sala de espera. $el no se acuerda del último asalto.\n${_deja(this, dinero: -medico, fatiga: 5, moral: -3)}';
      },
      (_) {
        f.chin = max(40, f.chin - 1);
        asi(Rasgo.ego, 5);
        gestoAnte(Mirada.gimnasio, -7);
        _gesto(h, TipoDeHecho.desplante);
        _sigue(h, 14, 10, {'fue': 0});
        return 'Se hace un silencio raro. $el se quita las guantillas sin mirarte.\n${_deja(this, pegada: 1)}';
      },
    );
  }

  _Escena _sparringRotoDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null || !vuelveDeLaBaja(f)) return _cerrar(h);
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        '$el vuelve a ponerse el casco',
        'Un mes después, $el sube otra vez a la jaula. Contigo.\nAl primer amago, cierra los ojos.',
        'Bajar la intensidad de tus asaltos',
        'Entrenar como siempre',
        (_) {
          gestoAnte(Mirada.gimnasio, 7);
          asi(Rasgo.cooperacion, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'Al final del mes ya no los cierra. Tú llegas menos afilado.\n'
              '${_deja(this, moral: 5, ritmo: -8, meses: 3, porque: 'Asaltos más suaves')}';
        },
        (_) {
          seVaDelGimnasio(f, 24);
          acabarHistoria(h, Desenlace.distancia);
          return 'Dura dos semanas. Un día su taquilla está vacía.\n'
              '${_deja(this, moral: -4, ritmo: 8, meses: 3, porque: 'Asaltos sin freno')}';
        },
      );
    }
    final int fuera = max(250, (bolsaDeReferencia * 0.03 / 50).round() * 50);
    return RandomEvent(
      'Nadie levanta la mano',
      'Pides a alguien para hacer asaltos y todos miran al suelo.\n$el es quien menos lo mira.',
      'Pedir perdón a todos',
      'Pagar sparrings de fuera',
      (_) {
        gestoAnte(Mirada.gimnasio, 9);
        asi(Rasgo.humildad, 5);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        return 'Cuesta más que cualquier asalto. $el es quien se pone el casco primero.\n${_deja(this, moral: 3, disciplina: 1)}';
      },
      (_) {
        seVaDelGimnasio(f, 24);
        pagarCadaMes('Sparrings de fuera', -fuera, 6);
        acabarHistoria(h, Desenlace.distancia);
        return 'Vienen, cobran y se van: ${enDolares(fuera)} al mes. $el se cambia de gimnasio.\n${_deja(this, moral: -3)}';
      },
    );
  }

  // ── FALTA DINERO ──────────────────────────────────────────────────────────

  _Escena _vestuario(Historia h, String el) {
    final Personalidad p = personalidad(h.quien);
    final int faltan = h.datos['c'] ??= _pago(0.08, 300, 6000);
    h.datos['s'] ??= _suerte((42 + (p[Rasgo.materialismo] - p[Rasgo.lealtad]) * 0.6).clamp(12, 80)) ? 1 : 0;
    return RandomEvent(
      'Falta dinero en el vestuario',
      'Han desaparecido ${enDolares(faltan)} de tu bolsa.\n'
          'Todos miran a $el. Fue quien cerró anoche.',
      'Dar la cara por $el',
      'No decir nada',
      (_) {
        asi(Rasgo.lealtad, 4);
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 14, 14, {'fue': 1});
        return '«Yo respondo.» Lo dices antes de pensarlo.\n${_deja(this, dinero: -faltan)}';
      },
      (_) {
        if (persona(h.quien) case final Fighter f) seVaDelGimnasio(f, 36);
        _sigue(h, 14, 14, {'fue': 0});
        return 'Esa misma tarde le piden la llave. $el te mira a ti, no al dueño.\n${_deja(this, dinero: -faltan, moral: -3)}';
      },
    );
  }

  _Escena _vestuarioDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    final int c = h.datos['c'] ?? 500;
    if (f == null) return _cerrar(h);
    final bool fue = h.datos['s'] == 1;
    if (h.datos['fue'] == 1) {
      if (!fue) {
        return RandomEvent(
          'Detrás de la lavadora',
          'El dinero aparece dentro de una toalla.\nTodo el gimnasio le pide perdón a $el. Tú no tienes que hacerlo.',
          'Invitar a cenar a todos',
          'Pedirle que entrene más contigo',
          (_) {
            gestoAnte(Mirada.gimnasio, 8);
            acabarHistoria(h, Desenlace.amistad);
            return 'Se gasta entero esa noche. $el brinda por la lavadora.\n${_deja(this, moral: 7)}';
          },
          (_) {
            acabarHistoria(h, Desenlace.amistad);
            return 'Se queda contigo hasta que apagan las luces, todos los días.\n'
                '${_deja(this, dinero: c, ritmo: 10, meses: 5, porque: 'Alguien que daría la cara por ti')}';
          },
        );
      }
      return RandomEvent(
        'Fue $el',
        'Te lo dice en el aparcamiento, sin levantar la vista.\nTenía una deuda. Nadie más lo sabe.',
        'Que lo devuelva poco a poco, y callar',
        'Contarlo',
        (_) {
          asi(Rasgo.generosidad, 5);
          pagarCadaMes('Lo que te devuelven', c ~/ 6, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Paga cada mes, sin fallar uno. No volvéis a hablar de ello.\n${_deja(this, moral: -2, disciplina: 1)}';
        },
        (_) {
          seVaDelGimnasio(f, 60);
          gestoAnte(Mirada.gimnasio, 4);
          _gesto(h, TipoDeHecho.desplante);
          acabarHistoria(h, Desenlace.distancia);
          return 'El dueño le pide la llave. Algunos te dan la razón; otros preguntan por qué lo defendiste.\n${_deja(this, moral: -5)}';
        },
      );
    }
    if (!fue) {
      return RandomEvent(
        'No fue $el',
        'El dinero estaba detrás de la lavadora, dentro de una toalla.\nHace un mes que $el no pisa el gimnasio.',
        'Ir a buscarle',
        'Mandarle un mensaje',
        (_) {
          asi(Rasgo.humildad, 6);
          final bool vuelve = _suerte(35 + personalidad(h.quien)[Rasgo.tolerancia] ~/ 2);
          if (vuelve) vuelveAlGimnasio(f);
          acabarHistoria(h, vuelve ? Desenlace.respeto : Desenlace.distancia);
          return vuelve
              ? 'Abre, te deja hablar y va a por la bolsa de deporte. Vuelve al gimnasio.\n${_deja(this, dinero: c, moral: 5)}'
              : '«Tú estabas allí», dice, y cierra despacio.\n${_deja(this, dinero: c, moral: -7)}';
        },
        (_) {
          asi(Rasgo.responsabilidad, -5);
          gestoAnte(Mirada.gimnasio, -5);
          _gesto(h, TipoDeHecho.desplante);
          acabarHistoria(h, Desenlace.distancia);
          return 'Dos rayas azules. Nada más.\n${_deja(this, dinero: c, moral: -4)}';
        },
      );
    }
    return RandomEvent(
      'Lo han vuelto a pillar',
      '$el ha hecho lo mismo en otro gimnasio y esta vez hay denuncia.\nEl único número que se sabía de memoria era el tuyo.',
      'Pagarle un abogado',
      'No cogerlo',
      (_) {
        asi(Rasgo.generosidad, 6);
        _gesto(h, TipoDeHecho.ayuda);
        acabarHistoria(h, Desenlace.amistad);
        return 'Le cae una multa. Te jura que es la última vez, y esta vez le crees.\n${_deja(this, dinero: -c * 3, moral: 3)}';
      },
      (_) {
        asi(Rasgo.prudencia, 4);
        acabarHistoria(h, Desenlace.pasado);
        return 'Suena nueve veces. Las cuentas.\n${_deja(this, moral: -3)}';
      },
    );
  }

  // ── DUERME EN EL GIMNASIO ─────────────────────────────────────────────────

  _Escena _duerme(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    return RandomEvent(
      'La luz del fondo',
      'Vuelves de noche a por el teléfono.\n$el duerme en la colchoneta, con la mochila de almohada.',
      'Llevarle a tu casa',
      'Decírselo al dueño',
      (_) {
        asi(Rasgo.generosidad, 7);
        f
          ..fightIq = min(99, f.fightIq + 2)
          ..potentialCap = min(97, f.potentialCap + 2);
        pagarCadaMes('Una boca más en casa', -400, 6);
        if (vida.conPareja) vida.tension = (vida.tension + 14).clamp(0, 100);
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 92, 25, {'fue': 1});
        return 'Cena dos platos y friega los tuyos.\n'
            '${vida.conPareja ? '${vida.pareja} pregunta cuánto tiempo. No sabes qué contestar.\n' : ''}${_deja(this, moral: 5)}';
      },
      (_) {
        seVaDelGimnasio(f, 48);
        _sigue(h, 92, 60, {'fue': 0});
        return 'El dueño no quiere líos. Al día siguiente $el ya no está.\n${_deja(this, moral: -5)}';
      },
    );
  }

  _Escena _duermeDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Las llaves en la mesa',
        '$el ha encontrado piso.\nJunto a las llaves hay un sobre con todo lo que cree que te debe.',
        'Devolverle el sobre',
        'Quedártelo',
        (_) {
          _gesto(h, TipoDeHecho.ayuda);
          gestoAnte(Mirada.gimnasio, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'Lo escondes en su mochila. Lo descubre dos días después y te llama de todo.\n'
              '${_deja(this, moral: 6, ritmo: 10, meses: 6, porque: 'Alguien que madruga por ti')}';
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Está contado al céntimo. $el sonríe: ya no te debe nada.\n${_deja(this, dinero: 2400, moral: 2)}';
        },
      );
    }
    return RandomEvent(
      'De dónde viene $el',
      'En una entrevista le preguntan por su peor noche.\n«La que alguien me vio durmiendo en el gimnasio y no me despertó.»',
      'Llamarle',
      'Esperar a que nadie pregunte quién fue',
      (_) {
        asi(Rasgo.humildad, 5);
        final bool vuelve = _suerte(45);
        if (vuelve) vuelveAlGimnasio(f);
        acabarHistoria(h, Desenlace.respeto);
        return '${vuelve ? 'Habláis una hora. Dice que le gustaría volver a entrenar contigo.' : 'Habláis una hora. No arregla nada, pero algo afloja.'}\n${_deja(this, moral: 3)}';
      },
      (_) {
        gestoAnte(Mirada.aficion, -5);
        gestoAnte(Mirada.gimnasio, -4);
        acabarHistoria(h, Desenlace.distancia);
        return 'Preguntan. Y $el contesta.\n${_deja(this, seguidores: -4000, moral: -5)}';
      },
    );
  }

  // ── MALAS COSTUMBRES ──────────────────────────────────────────────────────

  _Escena _costumbres(Historia h, String el) => RandomEvent(
        'Otra vez tarde',
        'Es la tercera vez esta semana que llegas con el entrenamiento empezado.\n'
            '$el te lo dice sin rodeos: «Antes abrías tú».',
        'El despertador a las cinco y media',
        'Te lo has ganado: aflojar un poco',
        (_) {
          asi(Rasgo.disciplina, 6);
          if (vida.conPareja) vida.tension = (vida.tension + 8).clamp(0, 100);
          for (final c in casa.estan) {
            if (c.papel == Papel.amigo) c.acercar(-6);
          }
          _sigue(h, 60, 30, {'fue': 1});
          return 'Se acaban las cenas entre semana. Al principio llaman. Luego, menos.\n'
              '${_deja(this, moral: -4, fatiga: 6, disciplina: 3, ritmo: 14, meses: 6, porque: 'Madrugar todos los días')}';
        },
        (_) {
          asi(Rasgo.disciplina, -6);
          _sigue(h, 60, 30, {'fue': 0});
          return 'Dormir hasta las diez. Comer sin contar. Hacía años.\n'
              '${_deja(this, moral: 9, fatiga: -12, disciplina: -3, ritmo: -16, meses: 5, kilos: 2, porque: 'Aflojar cuando ibas bien')}';
        },
      );

  /// Quien te lo dice: la misma persona, o alguien de donde entrenas ahora.
  String _alguienDeAqui(String el) => esCompanero(el) ? el : (equipo.firstOrNull?.name ?? el);

  _Escena _costumbresDespues(Historia h, String quien) {
    final String el = _alguienDeAqui(quien);
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Las cinco y media',
        'Llevas meses sin fallar un día. Hoy llueve, no hay nadie, y nadie lo sabría si te quedaras en la cama.',
        'Mañana, a la misma hora',
        'Un día a la semana, para vivir',
        (_) {
          asi(Rasgo.sociabilidad, -6);
          for (final c in casa.estan) {
            c.acercar(-4);
          }
          acabarHistoria(h, Desenlace.pasado);
          return 'Vuelves calado y te preparas el desayuno para uno.\n'
              '${_deja(this, moral: -8, techo: 2, porque: 'No fallar ni un solo día')}';
        },
        (_) {
          for (final c in casa.estan) {
            c.acercar(5);
          }
          acabarHistoria(h, Desenlace.amistad);
          return 'Los domingos vuelves a tener nombre, no solo récord.\n${_deja(this, moral: 8, fatiga: -8)}';
        },
      );
    }
    final bool perdiste = currentFighter.history.firstOrNull?.result == 'L';
    return RandomEvent(
      'Se nota',
      perdiste
          ? 'Te quedaste sin aire en el segundo asalto y lo vio todo el mundo.\n$el no dice nada. No hace falta.'
          : 'Sigues ganando, pero cada vez por menos.\n$el te graba un entrenamiento y te lo pone sin decir nada.',
      'Empezar de cero el lunes',
      'Mientras ganes, qué más da',
      (_) {
        asi(Rasgo.disciplina, 5);
        acabarHistoria(h, Desenlace.respeto);
        return 'Las primeras dos semanas vomitas. La tercera, no.\n${_deja(this, moral: -5, fatiga: 15, disciplina: 3, cardio: 1, kilos: -2)}';
      },
      (_) {
        asi(Rasgo.disciplina, -6);
        acabarHistoria(h, Desenlace.distancia);
        return '$el deja de esperarte para calentar.\n'
            '${_deja(this, moral: 3, techo: -2, cardio: -2, porque: 'Dormirte cuando ibas ganando')}';
      },
    );
  }

  // ── EMPEZAR DE CERO ───────────────────────────────────────────────────────

  static const String _kRehacerse = 'Aprender a pelear otra vez';

  _Escena _rehacerse(Historia h, String el) => RandomEvent(
        'Desmontarlo todo',
        'Tu esquina propone cambiarte la guardia, los pies y la forma de respirar.\n'
            'Serán seis meses peores que ahora. Después, nadie lo sabe.\n$el lo hizo hace años y no volvió a ser el mismo.',
        'Empezar de cero',
        'Pulir lo que ya funciona',
        (_) {
          asi(Rasgo.adaptabilidad, 6);
          _sigue(h, 90, 15, {'fue': 1});
          return 'El primer día te pegan con la derecha de un principiante.\n'
            '${pelearPeor(3, 6, _kRehacerse)}\n'
              '${_deja(this, moral: -5, pegada: -1, ritmo: -25, meses: 6, porque: 'Aprender a pelear otra vez')}';
        },
        (_) {
          asi(Rasgo.prudencia, 4);
          _sigue(h, 120, 30, {'fue': 0});
          return 'Lo de siempre, un poco mejor cada semana.\n'
              '${_deja(this, ritmo: 6, meses: 6, porque: 'Pulir lo que ya funciona')}';
        },
      );

  _Escena _rehacerseDespues(Historia h, String quien) {
    final String el = _alguienDeAqui(quien);
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Ni lo de antes ni lo de ahora',
        'Has olvidado cómo peleabas y todavía no te sale lo nuevo.\nEn el gimnasio hablan bajo cuando entras.',
        'Aguantar un poco más',
        'Volver a lo que sabías',
        (_) {
          // Casi siempre sale. Cuanto más joven, más.
          dejarDePelearPeor(_kRehacerse);
          final bool sale = _suerte((104 - currentFighter.age * 1.4).clamp(50, 80));
          asi(Rasgo.perseverancia, 6);
          acabarHistoria(h, Desenlace.respeto);
          return sale
              ? 'Un martes cualquiera todo encaja. $el para el asalto y te pide que lo repitas.\n'
                  '${_deja(this, moral: 10, techo: 2, ritmo: 20, meses: 8, porque: 'Rehacerte desde abajo')}'
              : 'El martes en que todo encaja no llega.\n'
                  '${_deja(this, moral: -9, techo: -1, iq: 1, porque: 'Un cambio que no salió')}';
        },
        (_) {
          dejarDePelearPeor(_kRehacerse);
          dejarDeNotar(_kRehacerse);
          acabarHistoria(h, Desenlace.pasado);
          return 'El cuerpo lo recuerda en dos semanas. La duda se queda más.\n${_deja(this, moral: -3, pegada: 1, disciplina: -1)}';
        },
      );
    }
    return RandomEvent(
      'Todos saben lo que haces',
      'Un comentarista enseña tres peleas tuyas a la vez. En las tres haces lo mismo.\n$el cambia de canal.',
      'Meter dos cosas nuevas',
      'Que intenten pararlo',
      (_) {
        acabarHistoria(h, Desenlace.respeto);
        return 'No es una revolución, pero alguno va a llevarse un susto.\n${_deja(this, iq: 1, fatiga: 8)}';
      },
      (_) {
        asi(Rasgo.autoconfianza, 5);
        acabarHistoria(h, Desenlace.pasado);
        return 'Hay quien hizo carrera con un solo golpe. Pocos.\n'
            '${_deja(this, moral: 5, pegada: 1, techo: -1, porque: 'No querer cambiar nada')}';
      },
    );
  }

  // ── DOBLAR SESIONES ───────────────────────────────────────────────────────

  _Escena _doblando(Historia h, String el) {
    final bool tocado = currentFighter.chronicInjuries.isNotEmpty || currentFighter.age >= 31;
    return RandomEvent(
      'Dos sesiones al día',
      '${tocado ? 'El cuerpo avisa: por las mañanas te cuesta bajar la escalera.' : 'Te notas en forma. Podrías con el doble.'}\n'
          '$el dobla sesión y te pregunta si te apuntas.\nEl fisio mira tu ficha y no sonríe.',
      'Doblar',
      'Hacer caso al fisio',
      (_) {
        asi(Rasgo.ambicion, 4);
        _sigue(h, 45, 20, {'fue': 1, 't': tocado ? 1 : 0});
        return 'Mañana y tarde, seis días. El séptimo duermes catorce horas.\n'
            '${_deja(this, fatiga: 18, ritmo: 22, meses: 4, porque: 'Dos sesiones al día')}';
      },
      (_) {
        asi(Rasgo.prudencia, 5);
        _sigue(h, 60, 20, {'fue': 0});
        return 'Menos asaltos, más hielo y dormir ocho horas. Cuesta más de lo que parece.\n'
            '${_deja(this, fatiga: -25, ritmo: -8, meses: 4, porque: 'Cuidar el cuerpo')}';
      },
    );
  }

  _Escena _doblandoDespues(Historia h, String el) {
    if (h.datos['fue'] == 1) {
      final bool roto = (h.datos['s'] ??= _suerte(h.datos['t'] == 1 ? 60 : 32) ? 1 : 0) == 1;
      if (roto) {
        return RandomEvent(
          'Algo ha sonado',
          'En el último asalto de la tarde se te va la rodilla.\nNo duele. Eso es lo que asusta a $el.',
          'Parar y curarlo bien',
          'Vendarla y seguir',
          (_) {
            injuredWeeks = max(injuredWeeks, 14);
            asi(Rasgo.paciencia, 4);
            acabarHistoria(h, Desenlace.respeto);
            return 'Un mes largo mirando entrenar a los demás.\n${_anulaSiNoLlegas()}${_deja(this, moral: -6, cardio: -1)}';
          },
          (_) {
            currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.rodilla, InjurySeverity.moderada));
            acabarHistoria(h, Desenlace.pasado);
            return 'Aguanta. Pero esa rodilla ya no será la de antes.\n'
                '${_deja(this, techo: -2, fatiga: 8, porque: 'Pelear con una rodilla rota')}';
          },
        );
      }
      return RandomEvent(
        'El cuerpo dijo que sí',
        'Meses doblando y te levantas sin que te duela nada.\n$el, que empezó contigo, lo dejó hace semanas.',
        'Subir otra marcha',
        'Volver a una sesión',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Ya no sabes entrenar de otra manera.\n${_deja(this, moral: -4, fatiga: 20, techo: 1, porque: 'Doblar cuando todos paran')}';
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Saber parar también se entrena.\n${_deja(this, fatiga: -20, moral: 5, iq: 1)}';
        },
      );
    }
    return RandomEvent(
      'Lo que ganaste descansando',
      '$el siguió doblando y ha caído con una lesión.\nTú estás más fresco que en años, y algo por detrás.',
      'Ayudarle a volver',
      'Aprovechar ahora que estás fresco',
      (_) {
        if (persona(h.quien) case final Fighter f) quedaDeBaja(f, 2);
        gestoAnte(Mirada.gimnasio, 5);
        _gesto(h, TipoDeHecho.ayuda);
        acabarHistoria(h, Desenlace.amistad);
        return 'Le haces de fisio, de chófer y de payaso.\n${_deja(this, moral: 7, fatiga: 5)}';
      },
      (_) {
        if (persona(h.quien) case final Fighter f) quedaDeBaja(f, 4);
        acabarHistoria(h, Desenlace.pasado);
        return 'Los asaltos que él no hace, los haces tú.\n'
            '${_deja(this, fatiga: 10, ritmo: 12, meses: 5, porque: 'Llegar fresco')}';
      },
    );
  }

  /// La pelea firmada se cae si con esta lesión no llegas.
  String _anulaSiNoLlegas() {
    final sf = scheduledFight;
    if (sf == null || weeksUntilFight() > injuredWeeks) return '';
    if (torneoQueNoEspera) {
      seCaeTuPelea('El torneo no espera.');
      return 'Ese torneo ya no lo haces.\n';
    }
    final String rival = sf.opponent.name;
    aplazarPelea(injuredWeeks - weeksUntilFight() + 8);
    return 'La pelea contra $rival se retrasa hasta que puedas.\n';
  }

  // ── LA PELÍCULA ───────────────────────────────────────────────────────────

  _Escena _pelicula(Historia h, String el) {
    final int pagan = h.datos['c'] ??= (currentFighter.socialMediaFollowers * 0.25).clamp(20000, 900000).round() ~/ 1000 * 1000;
    return RandomEvent(
      'Una oferta del cine',
      'Un papel de matón con frase. Tres meses de rodaje y ${enDolares(pagan)}.\n'
          'Tu esquina dice que tres meses sin gimnasio no se recuperan.\nSi no vas tú, llamarán a $el.',
      'Hacer la película',
      'Quedarte entrenando',
      (_) {
        asi(Rasgo.materialismo, 5);
        gestoAnte(Mirada.entrenadores, -6);
        parar(45, 'Un rodaje', lejos: true);
        for (final x in casa.estan) {
          x.acercar(-3);
        }
        _sigue(h, 75, 30, {'fue': 1});
        return 'Te matan en el minuto doce. Lo repites once veces.\n'
            '${_deja(this, dinero: pagan, seguidores: 25000, disciplina: -2, cardio: -1, ritmo: -12, meses: 5, porque: 'Volver de un rodaje')}';
      },
      (_) {
        asi(Rasgo.disciplina, 5);
        gestoAnte(Mirada.entrenadores, 5);
        _sigue(h, 60, 30, {'fue': 0});
        return 'Rompes el guion por la mitad y vuelves al saco.\n'
            '${_deja(this, ritmo: 8, meses: 4, porque: 'Decir que no al cine')}';
      },
    );
  }

  _Escena _peliculaDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (h.datos['fue'] == 1) {
      final int otra = (h.datos['c'] ?? 40000) * 2;
      return RandomEvent(
        'Quieren una segunda parte',
        'Gustaste. Ahora ofrecen ${enDolares(otra)} y tu cara en el cartel.\n'
            'En el gimnasio ya hay quien te llama «la estrella».',
        'Volver a rodar',
        'Volver a pelear',
        (_) {
          gestoAnte(Mirada.gimnasio, -6);
          gestoAnte(Mirada.comercial, 10);
          final String pelea = parar(60, 'Otro rodaje', lejos: true);
          acabarHistoria(h, Desenlace.distancia);
          return 'Cuatro meses fuera. Te reconocen hasta los que no han visto una pelea en su vida.\n'
              '$pelea${_deja(this, dinero: otra, seguidores: 60000, techo: -2, cardio: -1, ritmo: -12, meses: 6, porque: 'Un pie fuera de la jaula')}';
        },
        (_) {
          asi(Rasgo.competitividad, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'El primer día de vuelta te tumba ${_alguienDeAqui(el)}. Nadie grita «corten».\n${_deja(this, moral: 5, disciplina: 2, fatiga: 8)}';
        },
      );
    }
    if (f == null) return _cerrar(h);
    return RandomEvent(
      '$el sale en el cine',
      'Vais todos al estreno. $el dice tu frase, y la dice bien.\nA la salida le piden fotos a él. A ti te piden que las hagas.',
      'Reírte y hacerlas',
      'Irte por la puerta de atrás',
      (_) {
        asi(Rasgo.humildad, 4);
        f.gainFollowers(20000);
        acabarHistoria(h, Desenlace.amistad);
        return 'En la última te mete a empujones.\n${_deja(this, moral: 5, seguidores: 3000)}';
      },
      (_) {
        f.gainFollowers(20000);
        acabarHistoria(h, Desenlace.pasado);
        return 'Mañana entrenas a las siete. Eso no sale en ninguna película.\n${_deja(this, disciplina: 2, moral: -3)}';
      },
    );
  }

  // ── LA MARCA O TU AMIGO ───────────────────────────────────────────────────

  _Escena _marcaYAmigo(Historia h, String el) {
    if (activeSponsors.isEmpty) return _cerrar(h);
    final s = activeSponsors.first.sponsor;
    final int prima = max(500, s.monthlyIncome * 4);
    return RandomEvent(
      'La marca o tu amigo',
      '$el dijo en un programa que ${s.name} trata mal a sus trabajadores.\n'
          'La marca te pide que dejéis de entrenar juntos, y que se sepa.\nPagan ${enDolares(prima)} por firmarlo hoy.',
      'Firmar',
      'Que se busquen a otro',
      (_) {
        if (persona(h.quien) case final Fighter f) seVaDelGimnasio(f, 48);
        asi(Rasgo.materialismo, 6);
        gestoAnte(Mirada.aficion, -7);
        gestoAnte(Mirada.gimnasio, -6);
        gestoAnte(Mirada.comercial, 5);
        _gesto(h, TipoDeHecho.desplante);
        _sigue(h, 40, 30, {'fue': 1});
        return 'La foto sale a mediodía. A las doce y cinco, $el ha vaciado la taquilla.\n${_deja(this, dinero: prima, moral: -5)}';
      },
      (_) {
        activeSponsors.removeWhere((c) => c.sponsor.name == s.name);
        asi(Rasgo.lealtad, 6);
        gestoAnte(Mirada.aficion, 7);
        gestoAnte(Mirada.gimnasio, 6);
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 40, 30, {'fue': 0, 'c': s.monthlyIncome});
        return '${s.name} rompe el contrato esa misma tarde. $el se entera por la prensa.\n${_deja(this, moral: 6, seguidores: 6000)}';
      },
    );
  }

  _Escena _marcaYAmigoDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Lo que valía $el',
        'Un periodista encuentra el papel que firmaste y publica la cifra.\n$el solo contesta: «Pensaba que valía más».',
        'Llamarle y pedirle perdón',
        'Decir que son negocios',
        (_) {
          asi(Rasgo.humildad, 5);
          final bool si = _suerte(personalidad(h.quien)[Rasgo.tolerancia] * 0.7);
          if (si) vuelveAlGimnasio(f);
          acabarHistoria(h, si ? Desenlace.respeto : Desenlace.distancia);
          return si
              ? 'Tarda en hablar. «El lunes a las siete», dice al final.\n${_deja(this, moral: 5)}'
              : 'No lo coge. Ni ese día ni ninguno.\n${_deja(this, moral: -6)}';
        },
        (_) {
          calentar(el, 15);
          gestoAnte(Mirada.aficion, -6);
          acabarHistoria(h, Desenlace.distancia);
          return 'La frase acaba en camisetas. No es la que te habría gustado.\n${_deja(this, seguidores: -8000)}';
        },
      );
    }
    final int alMes = max(200, (h.datos['c'] ?? 400) * 8 ~/ 10);
    return RandomEvent(
      'Otra marca lo vio',
      'Una empresa pequeña quiere pagarte ${enDolares(alMes)} al mes durante un año.\nLes gustó cómo dijiste que no.',
      'Aceptar',
      'Que se lo den a $el',
      (_) {
        pagarCadaMes('Una marca pequeña', alMes, 12);
        acabarHistoria(h, Desenlace.respeto);
        return 'No es tanto como antes. Pero nadie te dice con quién entrenar.\n${_deja(this, moral: 3)}';
      },
      (_) {
        asi(Rasgo.generosidad, 7);
        f.morale = (f.morale + 20).clamp(0, 100);
        gestoAnte(Mirada.gimnasio, 8);
        _gesto(h, TipoDeHecho.ayuda);
        acabarHistoria(h, Desenlace.amistad);
        return 'Es su primer contrato. Lo lee en voz alta, entero, en mitad del gimnasio.\n${_deja(this, moral: 8)}';
      },
    );
  }

  // ── NO LE PAGAN ───────────────────────────────────────────────────────────

  _Escena _noLePagan(Historia h, String el) {
    final String liga = currentLeague?.siglas ?? '';
    if (liga.isEmpty) return _cerrar(h);
    return RandomEvent(
      'A $el no le pagan',
      '$el se rompió la mandíbula peleando en $liga y el hospital reclama la factura.\n'
          'La promotora no contesta. Tú tienes entrevista esta tarde.',
      'Contarlo en directo',
      'Preguntar por dentro',
      (_) {
        _mandibulaRota(h);
        asi(Rasgo.lealtad, 5);
        gestoAnte(Mirada.aficion, 7);
        gestoAnte(Mirada.promotores, -7);
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 8, 8, {'fue': 1});
        return 'La presentadora se queda sin preguntas. $el lo ve desde el sofá, con la boca cerrada.\n${_deja(this, promotora: -14, seguidores: 9000)}';
      },
      (_) {
        _mandibulaRota(h);
        asi(Rasgo.prudencia, 4);
        _sigue(h, 14, 10, {'fue': 0});
        return '«Lo miramos», te dicen. Suena a que no lo van a mirar.\n${_deja(this, promotora: -2)}';
      },
    );
  }

  /// Con la mandíbula rota no se entrena en unos meses, y no queda igual.
  void _mandibulaRota(Historia h) {
    final Fighter? f = persona(h.quien);
    if (f == null) return;
    f.chin = max(40, f.chin - 1);
    quedaDeBaja(f, 3);
  }

  _Escena _noLePaganDespues(Historia h, String el) {
    final int factura = _pago(0.2, 3000, 40000);
    if (h.datos['fue'] == 1) {
      if (currentLeague == null) return _cerrar(h);
      return RandomEvent(
        'Han pagado, y quieren hablar contigo',
        'La factura está pagada desde el lunes.\nAhora te ponen delante una disculpa ya escrita. Solo falta tu firma.',
        'Firmar la disculpa',
        'Devolver el papel en blanco',
        (_) {
          gestoAnte(Mirada.aficion, -6);
          acabarHistoria(h, Desenlace.respeto);
          return 'La leen por megafonía. $el te dice que habría hecho lo mismo.\n${_deja(this, promotora: 12, moral: -4)}';
        },
        (_) {
          enfriarLasOfertas(24);
          asi(Rasgo.perseverancia, 5);
          gestoAnte(Mirada.aficion, 5);
          acabarHistoria(h, Desenlace.amistad);
          return 'El teléfono deja de sonar: hasta dentro de mes y medio no habrá pelea para ti.\n${_deja(this, moral: 6)}';
        },
      );
    }
    final bool pagan = (h.datos['s'] ??= _suerte(35) ? 1 : 0) == 1;
    if (pagan) {
      return RandomEvent(
        'Sin hacer ruido',
        'Han pagado la factura de $el. Nadie sabe que fuiste tú quien insistió.',
        'Que siga sin saberse',
        'Decírselo',
        (_) {
          asi(Rasgo.humildad, 5);
          gestoAnte(Mirada.promotores, 4);
          acabarHistoria(h, Desenlace.pasado);
          return 'La promotora se queda con que sabes callar.\n${_deja(this, promotora: 6)}';
        },
        (_) {
          _gesto(h, TipoDeHecho.ayuda);
          acabarHistoria(h, Desenlace.amistad);
          return '$el intenta reírse y le duele.\n${_deja(this, moral: 5)}';
        },
      );
    }
    return RandomEvent(
      'Siguen sin pagar',
      '$el ha vendido el coche para el primer plazo.\nTe pregunta si llegaste a decir algo.',
      'Pagarlo tú',
      'Reconocer que no apretaste',
      (_) {
        asi(Rasgo.generosidad, 6);
        _gesto(h, TipoDeHecho.ayuda);
        acabarHistoria(h, Desenlace.amistad);
        return 'Le dices que fue la promotora. No se lo cree.\n${_deja(this, dinero: -factura, moral: 5)}';
      },
      (_) {
        asi(Rasgo.humildad, 3);
        gestoAnte(Mirada.gimnasio, -4);
        acabarHistoria(h, Desenlace.distancia);
        return 'Asiente despacio. Con la mandíbula así no hay mucho más que decir.\n${_deja(this, moral: -7)}';
      },
    );
  }

  // ── TU RIVAL QUIERE ENTRAR ────────────────────────────────────────────────

  _Escena _rivalEnCasa(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    final bool tuyo = playerGym != null;
    final String sitio = playerGym?.name ?? currentGym?.name ?? '';
    return RandomEvent(
      '$el quiere entrenar aquí',
      '${tuyo ? '$el se presenta en $sitio con la bolsa al hombro.' : 'El dueño de $sitio te pregunta antes de darle la llave.'}\n'
          'Os pegasteis de verdad. Pocos te conocen mejor.',
      'Hacerle sitio',
      tuyo ? 'Señalarle la puerta' : 'O $el, o tú',
      (_) {
        vuelveAlGimnasio(f);
        asi(Rasgo.tolerancia, 5);
        calentar(el, -20);
        _gesto(h, TipoDeHecho.respeto);
        _sigue(h, 45, 25, {'fue': 1});
        return 'El primer asalto lo mira el gimnasio entero.\n'
            '${_deja(this, ritmo: 12, meses: 6, porque: 'Entrenar con un antiguo rival')}';
      },
      (_) {
        calentar(el, 15);
        if (tuyo) {
          acabarHistoria(h, Desenlace.distancia);
          return 'Recoge la bolsa sin discutir. En la acera se gira una vez.\n${_deja(this, moral: 2)}';
        }
        final Gym? g = currentGym;
        final int p = 55 + (casa.gestos[Mirada.gimnasio] ?? 0) * 2 + ((currentFighter.mediaGeneral - f.mediaGeneral) * 2).round();
        if (g == null || _suerte(p.clamp(15, 92))) {
          gestoAnte(Mirada.gimnasio, -4);
          acabarHistoria(h, Desenlace.distancia);
          return 'Te eligen a ti. El dueño lo dice como quien hace una cuenta.\n${_deja(this, moral: 3)}';
        }
        _esDe(h, g.clave);
        final Gym? otro = vetarteEn(g, 12);
        _sigue(h, 90, 40, {'fue': 0});
        return 'Eligen a $el. No te lo esperabas.\n${otro == null ? '' : 'Desde hoy entrenas en ${otro.name}.\n'}${_deja(this, moral: -9)}';
      },
    );
  }

  _Escena _rivalEnCasaDespues(Historia h, String el) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    if (h.datos['fue'] == 0) {
      return RandomEvent(
        '$el te manda recuerdos',
        'Ha ganado con tu esquina de antes y con tu saco.\nEn la foto del equipo está justo donde te ponías tú.',
        'Colgar la foto donde entrenas ahora',
        'No mirarla',
        (_) {
          acabarHistoria(h, Desenlace.reavivada);
          calentar(el, 12);
          return 'La ves cada mañana antes del primer golpe.\n'
              '${_deja(this, moral: -3, ritmo: 12, meses: 5, porque: 'Una foto en la pared')}';
        },
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'La has mirado.\n${_deja(this, moral: -2, disciplina: 1)}';
        },
      );
    }
    if (!companeros.contains(f.name)) return _cerrar(h);
    final Personalidad p = personalidad(h.quien);
    final bool mismo = f.weightClass == currentFighter.weightClass && currentLeague != null && _ligaDe(f)?.acronym == currentLeague!.acronym;
    if (mismo && rivalPedido == null && scheduledFight == null && p[Rasgo.ambicion] + p[Rasgo.ego] > 108) {
      return RandomEvent(
        'Vino a estudiarte',
        '$el pide la revancha en público.\nLleva meses apuntando lo que haces en una libreta. La has visto.',
        'Aceptar la revancha',
        'Echarle y no darle nada',
        (_) {
          seVaDelGimnasio(f, 60);
          final String queda = pactarPelea(el);
          calentar(el, 30);
          consecuencias.sabeTuPlan = h.quien;
          acabarHistoria(h, Desenlace.reavivada);
          return 'Tú también has visto lo suyo. Pero la libreta la tiene él.\n$queda\n${_deja(this, seguidores: 8000, moral: 4)}';
        },
        (_) {
          seVaDelGimnasio(f, 60);
          calentar(el, 20);
          acabarHistoria(h, Desenlace.distancia);
          return 'Se lleva la libreta. Tú, la lección.\n${_deja(this, disciplina: 1, moral: -3)}';
        },
      );
    }
    return RandomEvent(
      'Lo que veía $el',
      'Después de meses, $el te cuenta por qué te daba siempre con la izquierda.\nBajas la mano al respirar. Nadie te lo había dicho.',
      'Trabajarlo juntos',
      'Contarle tú lo suyo',
      (_) {
        acabarHistoria(h, Desenlace.amistad);
        return 'Un hilo atado de la muñeca a la oreja, tres semanas.\n${_deja(this, iq: 1, techo: 1, porque: 'Lo que solo ve quien te ha pegado')}';
      },
      (_) {
        f.fightIq = min(99, f.fightIq + 2);
        _gesto(h, TipoDeHecho.ayuda);
        acabarHistoria(h, Desenlace.amistad);
        return 'Os pasáis la tarde corrigiéndoos y riéndoos de aquella noche.\n${_deja(this, moral: 7, iq: 1)}';
      },
    );
  }

  // ── VICTORIA DISCUTIDA ────────────────────────────────────────────────────

  _Escena _discutida(Historia h, String el) => RandomEvent(
        'Medio mundo dice que perdiste',
        'Un juez se la dio a $el. Los otros dos, a ti.\nLlevas toda la noche viendo la pelea y no te atreves a puntuarla.',
        'Ofrecerle la revancha',
        'Lo que vale es el papel',
        (_) {
          prometerPelea(el);
          asi(Rasgo.competitividad, 5);
          gestoAnte(Mirada.aficion, 7);
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.respeto);
          return 'La promotora se frota las manos. Tu equipo, la frente.\n${_deja(this, seguidores: 7000, moral: 3)}';
        },
        (_) {
          calentar(el, 15);
          gestoAnte(Mirada.aficion, -6);
          _sigue(h, 45, 30, {'fue': 0});
          return 'En los registros pone victoria. En los comentarios, no.\n${_deja(this, moral: -3)}';
        },
      );

  _Escena _discutidaDespues(Historia h, String el) => RandomEvent(
        '$el no lo suelta',
        'Lleva una camiseta con las tarjetas de los jueces impresas.\nLa vende. Se vende bien.',
        'Ver la pelea entera con tu equipo',
        'Comprar una y firmársela',
        (_) {
          asi(Rasgo.humildad, 4);
          acabarHistoria(h, Desenlace.pasado);
          return 'Perdiste. Lo ves clarísimo en el tercero.\n'
              '${_deja(this, moral: -4, iq: 1, ritmo: 10, meses: 4, porque: 'Saber que aquella la perdiste')}';
        },
        (_) {
          calentar(el, 20);
          asi(Rasgo.ego, 5);
          acabarHistoria(h, Desenlace.reavivada);
          return 'La foto da la vuelta al mundo. $el la imprime en otra camiseta.\n${_deja(this, seguidores: 12000, moral: 4)}';
        },
      );

  // ── TU GIMNASIO SE INUNDA ─────────────────────────────────────────────────

  _Escena _seInunda(Historia h, String el) {
    final PlayerGym? g = playerGym;
    if (g == null || g.facilities.isEmpty) return _cerrar(h);
    final GymFacility que = g.facilities.where((x) => x.name == consecuencias.deQue[h.tipo.name]).firstOrNull ??
        (g.facilities.toList()..sort((a, b) => b.cost.compareTo(a.cost))).first;
    _esDe(h, que.name);
    final int coste = max(1500, que.cost * 4 ~/ 10);
    return RandomEvent(
      'Agua hasta los tobillos',
      'Ha reventado una tubería en ${g.name}. $el te llama a las cuatro de la mañana.\n'
          'Lo que más ha sufrido: ${traducir(que.name)}.\nArreglarlo cuesta ${enDolares(coste)}.',
      'Arreglarlo todo',
      'Tirarlo y seguir sin ello',
      (_) {
        _sigue(h, 14, 10, {'fue': 1});
        return 'Fontanero, electricista y dos noches sin dormir.\n${_deja(this, dinero: -coste, fatiga: 8)}';
      },
      (_) {
        g.facilities.removeWhere((x) => x.name == que.name);
        gestoAnte(Mirada.gimnasio, -5);
        _sigue(h, 14, 10, {'fue': 0});
        return 'Un hueco en el suelo y una mancha en la pared.\nTu gimnasio pierde esa instalación.\n${_deja(this, moral: -4)}';
      },
    );
  }

  _Escena _seInundaDespues(Historia h, String el) {
    final PlayerGym? g = playerGym;
    if (g == null) return _cerrar(h);
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Todos con el cubo',
        'La gente vino a achicar agua sin que se lo pidieras. $el trajo a su familia.',
        'Un mes de cuotas gratis',
        'Pizzas para todos',
        (_) {
          gestoAnte(Mirada.gimnasio, 12);
          gestoAnte(Mirada.aficion, 4);
          acabarHistoria(h, Desenlace.amistad);
          return 'Se corre la voz por el barrio.\n${_deja(this, dinero: -max(1000, g.totalMonthlyCost), moral: 7)}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'Veintidós pizzas. No queda ni el borde.\n${_deja(this, dinero: -400, moral: 5)}';
        },
      );
    }
    final GymFacility? que = availableFacilities.where((x) => x.name == consecuencias.deQue[h.tipo.name]).firstOrNull;
    final Fighter? f = persona(h.quien);
    if (que == null || f == null || !companeros.contains(f.name) || !_llega(que.cost)) return _cerrar(h);
    return RandomEvent(
      '$el busca otro sitio',
      '«Esto ya no es lo que era», te dice.\nVolver a montar lo que se perdió cuesta ${enDolares(que.cost)}.',
      'Volver a montarlo',
      'Dejar que se vaya',
      (_) {
        if (!g.facilities.any((x) => x.name == que.name)) g.facilities.add(que);
        gestoAnte(Mirada.gimnasio, 7);
        acabarHistoria(h, Desenlace.respeto);
        return 'Más nuevo que antes. $el se queda, y se lo cuenta a todo el mundo.\n${_deja(this, dinero: -que.cost)}';
      },
      (_) {
        seVaDelGimnasio(f, 24);
        acabarHistoria(h, Desenlace.distancia);
        return 'Se lleva las guantillas y el altavoz. Ahora se oye el goteo.\n${_deja(this, moral: -5)}';
      },
    );
  }

  // ── EL AGENTE QUE COBRA DOS VECES ─────────────────────────────────────────

  _Escena _dosLados(Historia h, String el) {
    if (currentAgent.name != el || agentContract == null) return _cerrar(h);
    final int suyo = h.datos['c'] ??= _pago(0.12, 500, 60000);
    return RandomEvent(
      'Las cuentas no cuadran',
      'Alguien de la promotora te enseña dos facturas de la misma pelea.\n'
          '$el te cobró a ti y también les cobró a ellos: ${enDolares(suyo)}.',
      'Romper el contrato',
      'Que te devuelva tu parte',
      (_) {
        romperConElAgente();
        asi(Rasgo.profesionalidad, 4);
        _gesto(h, TipoDeHecho.desplante);
        _sigue(h, 18, 14, {'via': 1});
        return 'Sales de su despacho sin agente. Desde hoy las puertas las abres tú.\n${_deja(this, moral: -2)}';
      },
      (_) {
        asi(Rasgo.tolerancia, 4);
        _sigue(h, 60, 30, {'via': 2});
        return 'Paga en el acto y te sirve un café. Demasiado rápido, las dos cosas.\n${_deja(this, dinero: suyo)}';
      },
      optionC: 'Contarlo delante de las cámaras',
      onOptionC: (_) {
        romperConElAgente();
        gestoAnte(Mirada.representantes, -14);
        gestoAnte(Mirada.promotores, -8);
        gestoAnte(Mirada.aficion, 7);
        asi(Rasgo.impulsividad, 6);
        _gesto(h, TipoDeHecho.provocacion);
        _sigue(h, 18, 14, {'via': 1});
        return 'Enseñas las dos facturas en directo. Te quedas sin agente, y la promotora con la cara roja.\n${_deja(this, seguidores: 14000, promotora: -14, moral: 5)}';
      },
    );
  }

  _Escena _dosLadosDespues(Historia h, String el) {
    if (h.datos['via'] == 1) {
      return RandomEvent(
        '$el cuenta su versión',
        '«Le abrí todas las puertas. Sin mi agenda, no es nadie.»\nLo dice en el programa que ven todos los promotores.',
        'Enseñar las facturas',
        'No contestar',
        (_) {
          gestoAnte(Mirada.representantes, -7);
          gestoAnte(Mirada.medios, 6);
          acabarHistoria(h, Desenlace.reavivada);
          return 'Se le acaban los clientes. A ti, las llamadas de sus amigos.\n${_deja(this, seguidores: 6000, moral: 4)}';
        },
        (_) {
          gestoAnte(Mirada.representantes, 7);
          asi(Rasgo.paciencia, 4);
          acabarHistoria(h, Desenlace.pasado);
          return 'En el gremio toman nota: sabes guardar un secreto.\n${_deja(this, moral: -3, disciplina: 1)}';
        },
      );
    }
    if (agentContract == null || currentAgent.name != el) return _cerrar(h);
    final int perdido = (h.datos['c'] ?? 1000) * 2;
    return RandomEvent(
      'La oferta que no te contó',
      'Hubo una bolsa mejor. $el la dejó pasar: en esa no cobraba por los dos lados.',
      'Se acabó',
      'Una última vez, por escrito',
      (_) {
        romperConElAgente();
        _gesto(h, TipoDeHecho.desplante);
        acabarHistoria(h, Desenlace.distancia);
        return 'Un juez te da la razón y la mitad del dinero. Te quedas sin agente.\n${_deja(this, dinero: perdido ~/ 2, moral: 3)}';
      },
      (_) {
        gestoAnte(Mirada.promotores, 5);
        acabarHistoria(h, Desenlace.respeto);
        return 'Tres hojas con cláusulas. $el las firma todas y suda en la última.\n${_deja(this, dinero: perdido, moral: -4)}';
      },
    );
  }

  // ── EN CASA NO TE ESPERAN ─────────────────────────────────────────────────

  _Escena _crisis(Historia h, Cercano c) {
    if (!vida.conPareja) return _cerrar(h);
    return RandomEvent(
      'Ya no pregunta a qué hora vuelves',
      '${c.nombre} ha cenado sin ti. Otra vez.\nHay un plato tapado y una nota: «Tenemos que hablar».\n$_yHayPelea',
      'Dejar de entrenar por las tardes',
      'Después de la próxima pelea',
      (_) {
        vida.tension = (vida.tension - 28).clamp(0, 100);
        c.acercar(14);
        asi(Rasgo.responsabilidad, 5);
        _sigue(h, 45, 20, {'fue': 1});
        return 'Las tardes son vuestras. En el gimnasio preguntan por ti.\n'
            '${_deja(this, moral: 4, fatiga: -8, ritmo: -15, meses: 4, porque: 'Las tardes, en casa')}';
      },
      (_) {
        vida.tension = (vida.tension + 18).clamp(0, 100);
        c.acercar(-10);
        asi(Rasgo.ambicion, 5);
        _sigue(h, 45, 20, {'fue': 0});
        return '«Siempre es después de la próxima.» Se va a dormir y deja la luz encendida.\n'
            '${_deja(this, moral: -4, ritmo: 6, meses: 3, porque: 'La carrera, antes que nada')}';
      },
    );
  }

  _Escena _crisisDespues(Historia h, Cercano c) {
    if (!vida.conPareja) return _cerrar(h);
    if (vida.tension < 45) {
      return RandomEvent(
        'La luz del pasillo',
        'Llegas y hay dos platos en la mesa.\n${c.nombre} te pregunta cómo te ha ido, y quiere saberlo de verdad.',
        'Prometer que seguirá así',
        'No prometer nada y fregar',
        (_) {
          asi(Rasgo.lealtad, 4);
          _bien(h, c, 12);
          return 'Las promesas pesan. Esta, menos.\n${_deja(this, moral: 9)}';
        },
        (_) {
          _bien(h, c, 8, Desenlace.respeto);
          return 'Os reís con las manos llenas de jabón.\n${_deja(this, moral: 7)}';
        },
      );
    }
    final bool casados = vida.estado == EstadoSentimental.casado;
    final int mitad = loQueSeLlevaria;
    final bool hijos = casa.estan.any((x) => x.papel == Papel.hijo && x.edad(year) < 18);
    return RandomEvent(
      casados ? 'Los papeles del divorcio' : 'Dos maletas en la entrada',
      '${c.nombre} no grita. Eso es lo que da miedo.\n'
          '${!casados ? '«Llevo un año viviendo a solas contigo.»' : mitad > 0 ? 'Os casasteis en gananciales. Si firmas, se va con ${enDolares(mitad)}.' : vida.regimen == Regimen.separacion ? 'Tenéis separación de bienes: no se lleva nada tuyo.' : 'Os casasteis en gananciales, y no hay nada que repartir.'}'
          '${hijos ? '\nY habrá que decidir dónde duermen los niños.' : ''}',
      'Pedir otra oportunidad',
      casados ? 'Firmar' : 'Dejar que se vaya',
      (_) {
        asi(Rasgo.humildad, 6);
        // Cuenta lo que hiciste cuando aún había tiempo.
        if (_suerte((h.datos['fue'] == 1 ? 78 : 42) - max(0, vida.tension - 70) + (vida.confianza - kConfianzaDeSiempre) ~/ 3)) {
          vida.tension = 35;
          final String pelea = parar(15, 'Un mes en casa');
          _bien(h, c, 10);
          return 'Un mes entero sin gimnasio y sin pelea. Es lo único que te pide.\n$pelea'
              '${_deja(this, moral: 3, ritmo: -25, meses: 3, porque: 'Salvar tu casa')}';
        }
        return _seRompe(h, c, 'Se lo piensa. Te coge la mano. Y se va igual.');
      },
      (_) => _seRompe(h, c, casados ? 'Un bolígrafo que no pinta. Hasta para eso hay que intentarlo dos veces.' : 'El ascensor tarda mucho. Ninguno dice nada.'),
    );
  }

  String _seRompe(Historia h, Cercano c, String frase) {
    acabarHistoria(h, Desenlace.distancia);
    final String reparto = separarse();
    // Los hijos lo notan antes que nadie.
    for (final x in casa.estan) {
      if (x.papel == Papel.hijo) x.acercar(-10);
    }
    if (peleasTu && scheduledFight != null) cabezaEnCasa = true;
    return '$frase\n'
        '${reparto.isEmpty ? '' : '$reparto\n'}'
        '${_deja(this, moral: -18, ritmo: -15, meses: 5, porque: 'Una casa vacía')}';
  }

  // ── FINES DE SEMANA ALTERNOS ──────────────────────────────────────────────

  _Escena _trasLaRuptura(Historia h, Cercano c) => RandomEvent(
        'Fines de semana alternos',
        '${c.nombre} ha metido el pijama en una mochila con dibujos.\nTu esquina te quería el sábado en el gimnasio.',
        'Sus fines de semana son sagrados',
        'Recogerle cuando acabes',
        (_) {
          c.acercar(20);
          asi(Rasgo.responsabilidad, 6);
          _sigue(h, 150, 60, {'fue': 1});
          return 'El sábado aprendéis a hacer tortitas. Mal.\n'
              '${_deja(this, moral: 7, ritmo: -10, meses: 8, porque: 'Los fines de semana, con tu hijo')}';
        },
        (_) {
          c.acercar(-18);
          _sigue(h, 150, 60, {'fue': 0});
          return 'Le encuentras en el banco de la entrada, con el abrigo puesto.\n${_deja(this, moral: -5, disciplina: 1)}';
        },
      );

  _Escena _trasLaRupturaDespues(Historia h, Cercano c) {
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Un dibujo en la nevera',
        '${c.nombre} ha dibujado a su familia. Sales tú, con los guantes puestos y sonriendo.',
        'Llevarlo a la próxima pelea',
        'Dejarlo en la nevera',
        (_) {
          _bien(h, c, 8);
          return 'Doblado dentro de la bolsa, entre las vendas.\n${_deja(this, moral: 10)}';
        },
        (_) {
          _bien(h, c, 5);
          return 'Lo ves cada mañana antes de salir a correr.\n${_deja(this, moral: 6, disciplina: 1)}';
        },
      );
    }
    return RandomEvent(
      '«No hace falta que vengas»',
      'Es su función del colegio y ${c.nombre} te lo dice por teléfono, muy tranquilo.\nCoincide con un entrenamiento que llevas un mes preparando.',
      'Ir de todas formas',
      'Hacerle caso',
      (_) {
        asi(Rasgo.lealtad, 5);
        _bien(h, c, 18, Desenlace.respeto);
        return 'Última fila, de pie. Te ve en la segunda canción.\n${_deja(this, moral: 7, disciplina: -1)}';
      },
      (_) {
        _mal(h, c, 15);
        return 'Entrenas mejor que nunca. Nadie te graba, y casi lo prefieres.\n${_deja(this, moral: -8, lucha: 1)}';
      },
    );
  }

  // ── MEDIO AÑO LEJOS ───────────────────────────────────────────────────────

  _Escena _lejos(Historia h, Cercano c) => !puedesIrteLejos
      ? _cerrar(h)
      : RandomEvent(
          'Medio año en las montañas',
          'Otro gimnasio, otra gente y casi sin cobertura. Ni tu equipo ni tus compañeros van contigo.\n'
              'Hasta que vuelvas no habrá peleas.\nQuien va vuelve distinto. ${c.nombre} te escucha y sigue doblando ropa.',
          'Irte',
          'Quedarte',
          (_) {
            asi(Rasgo.ambicion, 6);
            for (final x in casa.estan) {
              x.acercar(x == c ? -10 : -3);
            }
            if (vida.conPareja) vida.tension = (vida.tension + 14).clamp(0, 100);
            irteLejos(h.quien);
            ponerHito(TipoHito.vida, 'Te vas medio año a las montañas');
            _sigue(h, kMedioAno, 1, {'fue': 1});
            return 'El autobús tarda nueve horas. La última es sin asfalto.\n'
                'Entrenas en ${kEscuelaDeLasMontanas.name}. Aquí te espera todo lo demás.\n'
                '${_deja(this, moral: -5, fatiga: 8, ritmo: 25, meses: 6, porque: _kEnLasMontanas)}';
          },
          (_) {
            asi(Rasgo.lealtad, 4);
            c.acercar(12);
            if (vida.conPareja) vida.tension = (vida.tension - 18).clamp(0, 100);
            _sigue(h, 88, 30, {'fue': 0});
            return '${c.nombre} no dice nada, pero esa noche cena contigo sin prisa.\n${_deja(this, moral: 5)}';
          },
        );

  _Escena _lejosDespues(Historia h, Cercano c) {
    if (h.datos['fue'] == 1) {
      if (fuera != null || currentGym == null) return _espera(h, 4);
      final List<String> cambio = (consecuencias.deQue[h.tipo.name] ?? '').split('>');
      final String seFue = cambio.first, llego = cambio.length > 1 ? cambio[1] : '';
      return RandomEvent(
        'Todo en su sitio menos tú',
        [
          'Has vuelto a ${currentGym!.name}. Pesas lo mismo y nadie te mueve.',
          if (seFue.isNotEmpty) '$seFue ya no entrena aquí.',
          if (seFue.isNotEmpty) llego.isEmpty ? 'Su taquilla sigue vacía.' : 'En su taquilla pone $llego.',
          '${c.nombre} te cuenta estos meses en diez minutos.',
        ].join('\n'),
        'Quedarte una semana sin entrenar',
        'Enseñar en el gimnasio lo que traes',
        (_) {
          c.acercar(14);
          for (final x in casa.estan) {
            if (x != c) x.acercar(5);
          }
          if (vida.conPareja) vida.tension = (vida.tension - 20).clamp(0, 100);
          parar(4, 'Una semana en casa');
          acabarHistoria(h, Desenlace.respeto);
          return 'El tercer día vuelven las bromas.\n${_deja(this, moral: 8, fatiga: -20, lucha: 1, techo: 2, porque: _kEnLasMontanas)}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, 7);
          _mal(h, c, 8);
          return 'Tumbas a todos con una entrada que aquí nadie ha visto. En casa, el plato frío.\n${_deja(this, moral: 3, lucha: 2, techo: 2, porque: _kEnLasMontanas)}';
        },
      );
    }
    return RandomEvent(
      'El que sí fue',
      'Un rival de tu peso pasó allí el invierno. Ahora gana todas por arriba.\n${c.nombre} ve la pelea contigo y te coge la mano.',
      'Decirle que no te arrepientes',
      'Preguntar si aún quedan plazas',
      (_) {
        _bien(h, c, 12);
        return 'Es verdad. Casi siempre.\n${_deja(this, moral: 6)}';
      },
      (_) {
        _mal(h, c, 9);
        return 'Te suelta la mano. Un entrenador de allí acepta trabajar contigo por vídeo.\n'
            '${_deja(this, ritmo: 10, meses: 6, porque: 'Clases desde las montañas')}';
      },
    );
  }

  // ── LA DEUDA ──────────────────────────────────────────────────────────────

  _Escena _deuda(Historia h, Cercano c) {
    final int debe = h.datos['c'] ??= ((money * 0.2).clamp(6000, 120000) / 1800).round() * 1800;
    return RandomEvent(
      'Un cajón lleno de cartas',
      'Buscas un bolígrafo en casa de ${c.nombre} y encuentras un año de cartas del banco.\n'
          'Debe ${enDolares(debe)}. No se lo ha dicho a nadie.',
      'Hacerte cargo de la deuda',
      'Decirle que venda la casa',
      (_) {
        pagarCadaMes('Deuda familiar', -(debe ~/ 18), 18);
        c.acercar(12);
        asi(Rasgo.responsabilidad, 6);
        _sigue(h, 272, 20, {'fue': 1});
        return 'Año y medio pagando ${enDolares(debe ~/ 18)} al mes. ${c.nombre} no levanta la vista del suelo.\n${_deja(this, moral: 2)}';
      },
      (_) {
        c
          ..acercar(-14)
          ..salud = (c.salud - 5).clamp(5, 99);
        asi(Rasgo.prudencia, 4);
        _sigue(h, 90, 40, {'fue': 0});
        return '«Tienes razón», dice. Es la frase más triste que le has oído.\n${_deja(this, moral: -5)}';
      },
    );
  }

  _Escena _deudaDespues(Historia h, Cercano c) {
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'El último recibo',
        '${c.nombre} ha guardado todos los recibos en una caja de galletas.\nEl de hoy es el último.',
        'Quemarlos en el patio',
        'Guardar la caja',
        (_) {
          _bien(h, c, 14);
          return 'Bailáis alrededor de una hoguera ridícula.\n${_deja(this, moral: 10)}';
        },
        (_) {
          _bien(h, c, 10, Desenlace.respeto);
          return 'La pones junto a los trofeos. Es el que más costó.\n${_deja(this, moral: 6, disciplina: 1)}';
        },
      );
    }
    final int precio = (h.datos['c'] ?? 10000) * 3 ~/ 2;
    final bool puedes = _llega(precio);
    return RandomEvent(
      'Se vende la casa donde creciste',
      'En la cocina siguen las marcas de lo que medías cada año.\n'
          '${puedes ? 'Podrías comprarla tú, por ${enDolares(precio)}.' : 'Pide ${enDolares(precio)} una familia con dos niños.'}',
      puedes ? 'Comprarla' : 'Llevarte el marco de la puerta',
      'Ayudar con la mudanza',
      (_) {
        if (!puedes) {
          _bien(h, c, 9, Desenlace.respeto);
          return 'Lo sierras tú. ${c.nombre} sujeta la linterna.\n${_deja(this, moral: 3)}';
        }
        patrimonio.casaDeTusPadres = true;
        c.salud = (c.salud + 10).clamp(5, 95);
        _bien(h, c, 26);
        return 'Le devuelves la llave sin decir nada. ${c.nombre} la huele antes de guardarla.\n${_deja(this, dinero: -precio, moral: 9)}';
      },
      (_) {
        _bien(h, c, 4, Desenlace.pasado);
        return 'Veinte cajas y un piso donde no cabe el sofá.\n${_deja(this, fatiga: 8, moral: -3)}';
      },
    );
  }

  // ── PELEA DE LOS TUYOS ────────────────────────────────────────────────────

  _Escena _hermano(Historia h, Cercano c) => RandomEvent(
        '${c.nombre} quiere pelear',
        '${c.nombre}, ${c.papel.texto}, tiene velada en un polideportivo dentro de un mes.\n'
            'Ha usado tu apellido para que le dejen.',
        'Prepararle tú',
        'Decirle que no es lo suyo',
        (_) {
          c.acercar(12);
          _sigue(h, 14, 6, {'fue': 1});
          return 'Tiene tu misma manía de bajar las manos. Duele verlo desde fuera.\n${_deja(this, fatiga: 12, moral: 4)}';
        },
        (_) {
          c.acercar(-10);
          _sigue(h, 14, 6, {'fue': 0});
          return '«Lo mismo te dijeron a ti.» Tiene razón, y eso no ayuda.\n${_deja(this, moral: -3)}';
        },
      );

  _Escena _hermanoDespues(Historia h, Cercano c) {
    final bool fuiste = h.datos['fue'] == 1;
    final bool gana = (h.datos['s'] ??= _suerte(fuiste ? 62 : 30) ? 1 : 0) == 1;
    if (gana) {
      return RandomEvent(
        '${c.nombre} levanta los brazos',
        fuiste
            ? 'Trescientas personas y un altavoz roto. Te busca con la mirada antes que a nadie.'
            : 'Te enteras por un vídeo. En la esquina no hay nadie de la familia.',
        'Animarle a seguir',
        'Pedirle que lo deje ahí',
        (_) {
          c.salud = (c.salud - 6).clamp(5, 99);
          c.oficio = Oficio.gimnasio;
          _bien(h, c, 14);
          return 'Deja el trabajo y se pone a entrenar en serio. En casa te miran a ti.\n${_deja(this, moral: 6)}';
        },
        (_) {
          _mal(h, c, 6, Desenlace.respeto);
          return 'Se queda con el récord perfecto y con las ganas.\n${_deja(this, moral: 1, disciplina: 1)}';
        },
      );
    }
    return RandomEvent(
      'La camilla de ${c.nombre}',
      '${fuiste ? 'Tiraste la toalla, pero un golpe tarde.' : 'Nadie en su esquina supo cuándo parar.'}\n'
          'Se recuperará. Tardará meses.',
      'Subir a la ambulancia',
      'Ir a buscar al organizador',
      (_) {
        c.salud = (c.salud - 20).clamp(5, 99);
        asi(Rasgo.responsabilidad, 4);
        _bien(h, c, 14, Desenlace.respeto);
        return 'Le coges la mano todo el camino. Pregunta tres veces quién ha ganado.\n${_deja(this, moral: -8)}';
      },
      (_) {
        c.salud = (c.salud - 20).clamp(5, 99);
        asi(Rasgo.impulsividad, 6);
        gestoAnte(Mirada.medios, -5);
        _mal(h, c, 6);
        return 'Hay un empujón, un vídeo y un titular. ${c.nombre} se despierta sin ti al lado.\n'
            '${_deja(this, seguidores: 5000, promotora: -6, moral: -6)}';
      },
    );
  }

  // ── EL SOFÁ ───────────────────────────────────────────────────────────────

  _Escena _sofa(Historia h, Cercano c) => RandomEvent(
        'Alguien llama a las dos de la mañana',
        'Es ${c.nombre}, con una maleta y los ojos hinchados.\nLe han dejado. No tiene adónde ir.',
        'Preparar el sofá',
        'Pagarle un hotel',
        (_) {
          c.acercar(16);
          asi(Rasgo.lealtad, 4);
          if (vida.conPareja) vida.tension = (vida.tension + 12).clamp(0, 100);
          pagarCadaMes('Una boca más en casa', -250, 5);
          _sigue(h, 70, 20, {'fue': 1});
          return '«Solo unos días», dice. Lo dice cada semana.\n${_deja(this, fatiga: 6)}';
        },
        (_) {
          c.acercar(-6);
          _sigue(h, 70, 20, {'fue': 0});
          return 'Te da las gracias. En el taxi no se despide.\n${_deja(this, dinero: -1500)}';
        },
      );

  _Escena _sofaDespues(Historia h, Cercano c) {
    if (h.datos['fue'] == 0) {
      return RandomEvent(
        '${c.nombre} levanta cabeza',
        'Piso nuevo, trabajo nuevo.\n«Aquella noche necesitaba hablar, no una cama.»',
        'Pedirle perdón',
        'Llevarle una planta',
        (_) {
          asi(Rasgo.humildad, 4);
          _bien(h, c, 12, Desenlace.respeto);
          return 'Habláis hasta las dos de la mañana. Llegáis tarde, pero llegáis.\n${_deja(this, moral: 5)}';
        },
        (_) {
          _bien(h, c, 4, Desenlace.pasado);
          return 'Se le muere en un mes. Guarda la maceta.\n${_deja(this, moral: 2)}';
        },
      );
    }
    final String p = vida.conPareja ? vida.pareja : '';
    return RandomEvent(
      'Cinco meses de «unos días»',
      '${p.isEmpty ? '${c.nombre} ronca, canta y se acaba el café.' : '$p cuenta los días en voz alta. ${c.nombre} hace como que no lo oye.'}\n'
          'Has dormido mal toda la semana.',
      'Decirle que ya es hora',
      'Un mes más',
      (_) {
        if (p.isNotEmpty) vida.tension = (vida.tension - 18).clamp(0, 100);
        _mal(h, c, 9, Desenlace.respeto);
        return 'Lo entiende. Deja las sábanas dobladas y una nota que no lees hasta la noche.\n${_deja(this, fatiga: -10, moral: -2)}';
      },
      (_) {
        if (p.isNotEmpty) vida.tension = (vida.tension + 22).clamp(0, 100);
        c.acercar(12);
        acabarHistoria(h, Desenlace.amistad);
        return '${p.isEmpty ? 'Al final encuentra piso en tu misma calle.' : '$p se va unos días con su familia. Dice que necesita silencio.'}\n'
            '${_deja(this, fatiga: 12, ritmo: -8, meses: 3, porque: 'Dormir mal en tu propia casa')}';
      },
    );
  }

  // ── LA BODA ───────────────────────────────────────────────────────────────

  _Escena _boda(Historia h, Cercano c) => RandomEvent(
        '${c.nombre} se casa',
        'La fecha estaba puesta antes que la tuya.\n$_yHayPelea\nTu esquina dice que ni hablar. Quieren que des el discurso.',
        'Ir y dar el discurso',
        'Quedarte en el campamento',
        (_) {
          c.acercar(20);
          asi(Rasgo.lealtad, 5);
          _sigue(h, 30, 20, {'fue': 1});
          return 'Lloran hasta los camareros. El lunes la báscula no perdona.\n${_deja(this, moral: 12, fatiga: 14, kilos: 1)}';
        },
        (_) {
          c.acercar(-18);
          asi(Rasgo.disciplina, 5);
          _sigue(h, 30, 20, {'fue': 0});
          return 'Grabas un vídeo en el vestuario, entre asalto y asalto. Se oye un saco de fondo.\n${_deja(this, moral: -5, disciplina: 2)}';
        },
      );

  _Escena _bodaDespues(Historia h, Cercano c) => h.datos['fue'] == 1
      ? RandomEvent(
          'Las fotos de la boda',
          'Sales en casi todas. En una, comiendo tarta con la mano escondida.\nTu esquina también la ha visto.',
          'Enmarcarla',
          'Entrenar el doble esta semana',
          (_) {
            _bien(h, c, 6);
            return 'Dentro de veinte años nadie se acordará del pesaje.\n${_deja(this, moral: 6)}';
          },
          (_) {
            _bien(h, c, 2, Desenlace.respeto);
            return 'La tarta, asalto a asalto.\n${_deja(this, fatiga: 9, disciplina: 2, kilos: -1)}';
          },
        )
      : RandomEvent(
          'La silla vacía',
          'En todas las fotos hay un sitio con tu nombre escrito a mano.\n${c.nombre} te manda solo esa.',
          'Montarles otra boda, para vosotros',
          'Explicar que este trabajo es así',
          (_) {
            _bien(h, c, 18, Desenlace.respeto);
            return 'Veinte personas en un patio. Esta vez das el discurso.\n${_deja(this, dinero: -_pago(0.08, 800, 9000), moral: 8)}';
          },
          (_) {
            asi(Rasgo.sociabilidad, -4);
            _mal(h, c, 10);
            return '«Ya», contesta. Una sola palabra.\n${_deja(this, moral: -5)}';
          },
        );

  // ── EL VÍDEO ──────────────────────────────────────────────────────────────

  _Escena _video(Historia h, Cercano c) => RandomEvent(
        'Un vídeo de hace diez años',
        'Sales burlándote de alguien de tu clase. Se ríe todo el mundo menos esa persona.\n'
            '${c.nombre} salía a tu lado y pregunta qué vais a decir.',
        'Pedir perdón sin excusas',
        'Decir que está manipulado',
        (_) {
          asi(Rasgo.humildad, 6);
          gestoAnte(Mirada.medios, 5);
          _sigue(h, 8, 8, {'fue': 1});
          return 'Cuarenta segundos, sin música. Lo grabas a la primera.\n${_deja(this, seguidores: -5000, moral: -4)}';
        },
        (_) {
          asi(Rasgo.responsabilidad, -6);
          c.acercar(-6);
          _sigue(h, 8, 8, {'fue': 0});
          return 'Medio internet te cree. ${c.nombre} apaga el teléfono.\n${_deja(this, seguidores: 3000)}';
        },
      );

  _Escena _videoDespues(Historia h, Cercano c) {
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'Quien salía en el vídeo',
        'Te escribe. Quiere verte, sin cámaras.\n${c.nombre} se ofrece a ir contigo.',
        'Ir',
        'Contestar por escrito',
        (_) {
          gestoAnte(Mirada.aficion, 8);
          asi(Rasgo.responsabilidad, 5);
          _bien(h, c, 8);
          return 'Tiene una panadería y dos hijos. «Yo ya lo había olvidado», miente.\n${_deja(this, moral: 8)}';
        },
        (_) {
          _bien(h, c, 1, Desenlace.pasado);
          return 'Tardas tres días en escribir seis líneas.\n${_deja(this, moral: -2, disciplina: 1)}';
        },
      );
    }
    return RandomEvent(
      'El vídeo entero',
      'Aparece el original, más largo y peor.\nTodos quieren saber quién miente. Solo ${c.nombre} puede confirmarlo.',
      'Reconocerlo, tarde',
      'Echarle la culpa a ${c.nombre}',
      (_) {
        asi(Rasgo.humildad, 4);
        gestoAnte(Mirada.medios, -8);
        final String marca = quizaSeVaUnaMarca(45);
        _bien(h, c, 4, Desenlace.respeto);
        return 'La segunda disculpa siempre vale la mitad.\n${marca.isEmpty ? '' : '$marca\n'}${_deja(this, seguidores: -15000, moral: -7)}';
      },
      (_) {
        asi(Rasgo.lealtad, -10);
        c.cosas.add('resentido');
        c.oficio = Oficio.buscando;
        final String marca = quizaSeVaUnaMarca(25);
        _mal(h, c, 40);
        return 'Funciona. ${c.nombre} pierde el trabajo, y no lo va a olvidar.\n${marca.isEmpty ? '' : '$marca\n'}${_deja(this, seguidores: -3000, moral: -9)}';
      },
    );
  }

  // ── LA CUNETA ─────────────────────────────────────────────────────────────

  _Escena _accidente(Historia h, Cercano c) => RandomEvent(
        'Un coche en la cuneta',
        'Vas con ${c.nombre} y hay un coche volcado, con las luces encendidas.\nHuele a gasolina. No hay nadie más.',
        'Sacar a quien esté dentro',
        'Llamar a emergencias y no tocar nada',
        (_) {
          asi(Rasgo.impulsividad, 4);
          asi(Rasgo.generosidad, 5);
          final bool corte = peleasTu && _suerte(40);
          if (corte) injuredWeeks = max(injuredWeeks, 7);
          _sigue(h, 14, 14, {'fue': 1});
          return 'Rompes la luna con el codo. Es una mujer mayor, y pregunta por su perro.\n'
              '${corte ? 'Te cosen el brazo: dos semanas sin entrenar.\n${_anulaSiNoLlegas()}' : ''}${_deja(this, moral: 5)}';
        },
        (_) {
          asi(Rasgo.prudencia, 5);
          _sigue(h, 14, 14, {'fue': 0});
          return 'Los bomberos tardan once minutos. Los cuentas todos.\n${_deja(this, moral: -4)}';
        },
      );

  _Escena _accidenteDespues(Historia h, Cercano c) {
    if (h.datos['fue'] == 1) {
      return RandomEvent(
        'La mujer del coche',
        'Te espera a la salida con un bizcocho y el perro.\n${c.nombre} quiere grabarlo. Ella no.',
        'Guardar el teléfono',
        'Pedirle permiso para contarlo',
        (_) {
          _bien(h, c, 6);
          return 'El bizcocho está seco. Os lo coméis entero.\n${_deja(this, moral: 9)}';
        },
        (_) {
          gestoAnte(Mirada.aficion, 7);
          _bien(h, c, 2, Desenlace.respeto);
          return 'Dice que sí por educación. Se ve en el vídeo.\n${_deja(this, seguidores: 14000)}';
        },
      );
    }
    return RandomEvent(
      'Alguien grabó tu coche',
      'Se te ve de pie en el arcén, con el teléfono en la oreja.\nLa mujer se salvó. Eso casi nadie lo cuenta.',
      'Explicar lo que hiciste y por qué',
      'Esperar a que pase',
      (_) {
        asi(Rasgo.responsabilidad, 3);
        gestoAnte(Mirada.medios, 4);
        _bien(h, c, 4, Desenlace.respeto);
        return 'Un bombero lo comparte: «Hizo justo lo que hay que hacer».\n${_deja(this, seguidores: 3000, moral: 3)}';
      },
      (_) {
        gestoAnte(Mirada.aficion, -6);
        final String marca = quizaSeVaUnaMarca(25);
        acabarHistoria(h, Desenlace.pasado);
        return 'Pasa. Despacio.\n${marca.isEmpty ? '' : '$marca\n'}${_deja(this, seguidores: -7000, moral: -4)}';
      },
    );
  }
}
