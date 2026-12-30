// Las decisiones de carrera: contratos, entrenadores, tu cuerpo, tu nombre.
// Siguen las reglas de lib/historias_del_oficio.dart, y además:
//
//   · Salen por tu situación: la del título roto, con el título firmado y una
//     lesión; la del aspirante joven, siendo campeón y con años.
//   · No se cuenta todo lo que puede pasar. La verdad se sortea al elegir
//     (`h.datos['v']`) y se descubre meses después.
//   · Ninguna es la buena. Lo que dice la frase, pasa: si se jubila, se va y te
//     toca buscar a otro; si firmas, cambias de promotora.
//
// La segunda mitad, en lib/historias_de_la_carrera_dos.dart. Una frase por
// línea. (test/historias_de_la_carrera_test.dart)
part of 'historias_escenas.dart';

extension EscenasDeLaCarrera on Manager {
  // ── A quién le puede pasar ────────────────────────────────────────────────

  (Fighter?, int, Hecho?)? _candidatoDeLaCarrera(TipoDeHistoria t) {
    final Random r = azarDeHistorias;
    final f = currentFighter;
    bool libre(int id) => id > 0 && historias.puedeEmpezar(id, _mesDeHoy, tipo: t);
    (Fighter?, int, Hecho?)? uno(Iterable<Fighter> gente) {
      final l = [for (final x in gente) if (!identical(x, f) && x.name != f.name && x.name != scheduledFight?.opponent.name && libre(idDe(x))) x];
      if (l.isEmpty) return null;
      final Fighter x = l[r.nextInt(l.length)];
      return (x, idDe(x), null);
    }

    (Fighter?, int, Hecho?)? deCasa(bool Function(Cercano) vale) {
      if (!conVida) return null;
      asegurarLosTuyos();
      final l = [for (final c in losQueLlaman) if (vale(c) && libre(idDeCercano(c))) c];
      return l.isEmpty ? null : (null, idDeCercano(l[r.nextInt(l.length)]), null);
    }

    final String? entrenador = entrenadorPrincipal?.nombre;
    (Fighter?, int, Hecho?)? conTuEntrenador() {
      if (entrenador == null || tecnicos.oferta != null) return null;
      final int id = idPorNombre(entrenador);
      return libre(id) ? (null, id, null) : null;
    }

    final Gym? g = playerGym == null ? currentGym : null;
    final ScheduledFight? sf = scheduledFight;
    final int semanas = sf == null ? 0 : weeksUntilFight();
    final bool normal = sf != null && !sf.isKotsFight && !sf.boxeo && !sf.kick && !sf.reality && !sf.granPrix && !sf.superpelea && !sf.nacional;
    final int peleas = f.wins + f.losses;
    final FightRecord? ultima = f.history.firstOrNull;
    final bool hacePoco = ultima != null && mesDeHoy - (ultima.ano * 12 + ultima.mes - 1) <= 2;
    // Rival con el que tienes una pelea firmada: la historia va con él.
    (Fighter?, int, Hecho?)? elRival() {
      final Fighter? x = delMundo(sf!.opponent.name);
      return x == null || !libre(idDe(x)) ? null : (x, idDe(x), null);
    }

    final int golpeo = f.subSkillCategoryAvg('striking'), lucha = f.subSkillCategoryAvg('grappling');

    switch (t) {
      case TipoDeHistoria.entrenadorDuro:
        return entrenador == null || peleas < 4 || f.age > 33 ? null : uno(equipo);
      case TipoDeHistoria.teSupera:
        return peleas < 3 ? null : uno([for (final x in equipo) if (x.mediaGeneral > f.mediaGeneral && !esTuHijo(x.name)) x]);
      case TipoDeHistoria.luchaFloja:
        return f.age > 30 || peleas < 4 || golpeo < lucha + 5 ? null : uno(equipo);
      case TipoDeHistoria.unAnoFuera:
        if (f.age > 31 || sf != null || !_puedesMoverte || _dondeIrte(g) == null) return null;
        return deCasa((c) => c.papel == Papel.pareja || c.papel.padres);
      case TipoDeHistoria.seJubila:
        final Tecnico? e = entrenadorPrincipal;
        return e == null || year - e.nacio < 60 || estadoDe(e.nombre).meses < 8 ? null : conTuEntrenador();
      case TipoDeHistoria.acapara:
        if (entrenador == null || f.age < 24 || sitiosParaIr().isEmpty || g == null) return null;
        return uno([for (final x in equipo) if (x.age <= 22 && !esTuHijo(x.name)) x]);
      case TipoDeHistoria.nidoDeCampeones:
        return g == null || !_puedesMoverte || f.age > 32 || _quienTeFicha(g) == null ? null : uno(equipo);
      case TipoDeHistoria.elGrecorromano:
        return entrenador == null || lucha > golpeo + 4 || f.age > 32 ? null : uno(equipo);
      case TipoDeHistoria.elMaestro:
        return entrenador == null || peleas < 8 || f.wins < f.losses * 2 || f.age > 33 ? null : conTuEntrenador();
      case TipoDeHistoria.contratoDeTuVida:
        return !_puedesFirmar || f.winStreak < 2 || _ligaMuyGrande() == null ? null : uno(equipo);
      case TipoDeHistoria.otroContinente:
        return !_puedesFirmar || peleas < 6 || _ligaDeAsia() == null ? null : uno(equipo);
      case TipoDeHistoria.ultimoTren:
        return !_puedesFirmar || peleas < 8 || f.age < 25 || _laGrande() == null ? null : conTuEntrenador();
      case TipoDeHistoria.elInvicto:
        if (!_puedesPelear) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.losses == 0 && x.wins >= 7 && x.rank != 0 && x.weightClass == f.weightClass && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y when y.mediaGeneral >= f.mediaGeneral - 2) y,
        ]);
      case TipoDeHistoria.rivalFacil:
        if (!_puedesPelear || f.rank == 0 || peleas < 4) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.weightClass == f.weightClass && x.rank != 0 && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y when y.mediaGeneral <= f.mediaGeneral && _teContrarresta(y)) y,
        ]);
      case TipoDeHistoria.elPesoPuede:
        if (sf != null || currentLeague == null || motivoParaNoCambiar(1) != null) return null;
        return cuerpoEn(f.weightClass).grado.index < 2 ? null : uno(equipo);
      case TipoDeHistoria.tituloRoto:
        if (!normal || semanas < 4 || semanas > 16 || f.rank == 0 || sf.opponent.rank != 0 || !esPeleaPorTitulo(sf.opponent)) return null;
        return uno(equipo);
      case TipoDeHistoria.justoAntes:
        if (!normal || semanas < 3 || semanas > 8 || esPeleaPorTitulo(sf.opponent) || injuredWeeks > 0) return null;
        return uno(equipo);
      case TipoDeHistoria.alLimite:
        return !normal || semanas < 9 || semanas > 24 ? null : uno(equipo);
      case TipoDeHistoria.primerKo:
        if (ultima == null || !hacePoco || ultima.result != 'L' || !isKoMethod(ultima.method) || f.losses != 1 || f.wins < 5) return null;
        return uno(equipo);
      case TipoDeHistoria.conTuFamilia:
        return !normal || semanas < 4 || semanas > 14 ? null : elRival();
      case TipoDeHistoria.noGanes:
        if (!normal || semanas < 4 || semanas > 14 || esPeleaPorTitulo(sf.opponent)) return null;
        // Solo si el otro interesa más que tú.
        return sf.opponent.socialMediaFollowers < f.socialMediaFollowers && sf.opponent.rank >= f.rank ? null : elRival();
      case TipoDeHistoria.sinGanas:
        return sf != null || f.morale > 45 || peleas < 8 || f.age < 25 || f.rank == 0 ? null : uno(equipo);
      case TipoDeHistoria.teHacesViral:
        return ultima == null || !hacePoco || ultima.result != 'W' || !isKoMethod(ultima.method) || f.socialMediaFollowers < 8000 ? null : uno(equipo);
      case TipoDeHistoria.elAmigoPeleador:
        return deCasa((c) => c.papel == Papel.amigo && c.edad(year) >= 19 && c.edad(year) <= 34);
      case TipoDeHistoria.elTurnoDeCasa:
        return !vida.conPareja || peleas < 5 ? null : deCasa((c) => c.papel == Papel.pareja);
      case TipoDeHistoria.elJovenAspira:
        if (f.rank != 0 || f.age < 33 || !_puedesPelear || !Manager.ligaTieneTitulo(currentLeague!) || revanchaPorElTitulo != null) return null;
        final jovenes = [
          for (final x in getLeagueRanking(currentLeague!))
            if (x.age <= 26 && x.losses <= 1 && x.wins >= 5 && x.weightClass == f.weightClass && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y) y,
        ];
        // Si a alguno le ayudaste tú, es él.
        final tuyos = [
          for (final x in jovenes)
            if (archivo.entre(tuId, idDe(x)).any((h) => h.tipo == TipoDeHecho.ayuda)) x,
        ];
        return uno(tuyos.isEmpty ? jovenes : tuyos);
      case TipoDeHistoria.loCronico:
        return sf != null || injuredWeeks > 0 || f.chronicInjuries.isEmpty ? null : uno(equipo);
      case TipoDeHistoria.masMusculo:
        // Te mueven en los agarres: ni luchas mejor de lo que pegas ni te sobra fuerza.
        return sf != null || f.age > 31 || peleas < 3 || lucha > golpeo + 2 || f.power > f.mediaGeneral + 3 ? null : uno(equipo);
      case TipoDeHistoria.elDeLaVelocidad:
        // Pegas fuerte, y tarde.
        return sf != null || f.age > 31 || peleas < 3 || f.power + 3 < golpeo ? null : uno(equipo);
      case TipoDeHistoria.cambiarDeEstilo:
        // Ganas siempre de la misma manera.
        return f.wins < 6 || peleas < 8 || f.age > 32 || (golpeo - lucha).abs() < 5 ? null : uno(equipo);
      case TipoDeHistoria.noSubeMas:
        // Hay algo muy por debajo de lo demás, y ya no te queda tanto por subir.
        final areas = [for (final k in kSubSkillsByCategory.keys) f.subSkillCategoryAvg(k)];
        return f.age < 25 || f.age > 33 || peleas < 9 || areas.reduce(max) - areas.reduce(min) < 4 || f.potentialCap - f.mediaGeneral > 12
            ? null
            : uno(equipo);
      case TipoDeHistoria.demasiadosGolpes:
        final int kos = f.history.where((x) => x.result == 'L' && isKoMethod(x.method)).length;
        return kos >= 2 || (f.age >= 30 && peleas >= 14) ? uno(equipo) : null;
      case TipoDeHistoria.experimento:
        return entrenador == null || sf != null || f.age > 33 || peleas < 5 ? null : conTuEntrenador();
      case TipoDeHistoria.marcaConPasado:
        return f.socialMediaFollowers < 15000 || !_cabeOtraMarca ? null : uno(equipo);
      case TipoDeHistoria.soloUnaMarca:
        return activeSponsors.length < 2 || consecuencias.unicaMarca != null || f.socialMediaFollowers < 60000 ? null : uno(equipo);
      case TipoDeHistoria.escandaloDelEntrenador:
        if (entrenador == null || estadoDe(entrenador).meses < 6) return null;
        // A quien ya tenía denuncias le llega antes.
        return consecuencias.deQue['duro'] == entrenador || r.nextInt(100) < 35 ? conTuEntrenador() : null;
      case TipoDeHistoria.talentoDeOtro:
        if (f.age < 26) return null;
        return uno([
          for (final x in mundo)
            if (x.age <= 21 && x.pais == paisDelJugador && x.wins >= x.losses && x.wins + x.losses >= 1 && !companeros.contains(x.name) && x.weightClass == f.weightClass) x,
        ]);
      case TipoDeHistoria.lejosDeCasa:
        if (!_puedesPelear || f.rank == 0) return null;
        return uno([
          for (final x in getLeagueRanking(currentLeague!))
            if (x.rank != 0 && x.weightClass == f.weightClass && (x.mediaGeneral - f.mediaGeneral).abs() <= 5 && !companeros.contains(x.name))
              if (delMundo(x.name) case final Fighter y) y,
        ]);
      case TipoDeHistoria.antiguoRival:
        if (money < 6000) return null;
        return uno([
          for (final n in {for (final x in f.history) x.opponentName})
            if (!companeros.contains(n))
              if (delMundo(n) case final Fighter x when x.age >= 31 && x.rank != 0 && derrotasSeguidas(x) >= 1) x,
        ]);
      case TipoDeHistoria.otraBandera:
        return sf != null || f.socialMediaFollowers < 20000 || peleas < 6 ? null : uno(equipo);
      case TipoDeHistoria.laDeTuVida:
        return sf != null || f.age < 35 || peleas < 12 ? null : uno(equipo);
      case TipoDeHistoria.letraPequena:
        return f.winStreak < 3 || f.socialMediaFollowers < 20000 || consecuencias.unicaMarca != null ? null : uno(equipo);
      case TipoDeHistoria.soloUnHueco || TipoDeHistoria.elCuaderno || TipoDeHistoria.elGuion || TipoDeHistoria.seMarcha:
        return _candidatoDeMetas(t, uno);
      case TipoDeHistoria.laCarta || TipoDeHistoria.elMote || TipoDeHistoria.laMania || TipoDeHistoria.hablaDeEl || TipoDeHistoria.vuelvePorTi ||
            TipoDeHistoria.subeATuPeso || TipoDeHistoria.loQueLeHiciste:
        return _candidatoConNombre(t, uno);
      default:
        return _candidatoDeLoQueVuelve(t, uno, golpeo, lucha);
    }
  }

  // ── Piezas ────────────────────────────────────────────────────────────────

  /// Libre para mudarte: sin medio año fuera, sin gimnasio propio.
  bool get _puedesMoverte => playerGym == null && !vivesEnOtroPais && !estasFuera && injuredWeeks == 0 && parado == null;

  bool get _sinNadaFirmado =>
      isProfessional && scheduledFight == null && currentOffer == null && currentLeagueOffer == null && injuredWeeks == 0 &&
      parado == null && !suspendido && reality == null && !enGrandPrix && !viveDeOtroDeporte;

  /// Con contrato y sin pelea: se te puede poner una delante.
  bool get _puedesPelear =>
      _sinNadaFirmado && currentLeague != null && fightsLeftOnContract > 0 && !const {'DWC', 'IMAF'}.contains(currentLeague!.acronym) &&
      revanchaPorElTitulo == null && !vaPorElDobleCinturon;

  /// Sin contrato, o con una pelea por cumplir que te perdonan.
  bool get _puedesFirmar => _sinNadaFirmado && currentFighter.rank != 0 && (currentLeague == null || fightsLeftOnContract <= 1);

  bool get _cabeOtraMarca => activeSponsors.length < 3 && consecuencias.unicaMarca == null && pendingSponsorOffer == null;

  Iterable<League> get _otrasLigas => availableLeagues.where((l) =>
      ligaActiva(l) && l.acronym != currentLeague?.acronym && !const {'DWC', 'IMAF'}.contains(l.acronym) &&
      (rachaParaVolver[l.acronym] ?? 0) == 0);
  int get _tuPrestigio => currentLeague?.prestige ?? 10;

  /// Una promotora donde hoy serías de los que pierden.
  League? _ligaMuyGrande() =>
      ([for (final l in _otrasLigas) if (l.prestige >= _tuPrestigio + 14 && l.prestige <= _tuPrestigio + 45 && l.prestige < 95 && !hasSidoDe(l)) l]
            ..sort((a, b) => b.prestige.compareTo(a.prestige)))
          .firstOrNull;
  League? _ligaDeAsia() => ([
        for (final l in _otrasLigas)
          if (const {'Japón', 'Singapur/Asia', 'Corea del Sur', 'China'}.contains(l.region) && (l.prestige - _tuPrestigio).abs() <= 22 && !hasSidoDe(l)) l,
      ]..sort((a, b) => b.prestige.compareTo(a.prestige)))
          .firstOrNull;

  /// La mejor de todas, si ya no te queda tan lejos.
  League? _laGrande() => ([for (final l in _otrasLigas) if (l.prestige >= 82 && l.prestige > _tuPrestigio + 5 && _tuPrestigio >= 40 && !hasSidoDe(l)) l]
        ..sort((a, b) => b.prestige.compareTo(a.prestige)))
      .firstOrNull;
  League? _laLiga(Historia h) => availableLeagues.where((l) => l.acronym == consecuencias.deQue[h.tipo.name]).firstOrNull;

  /// Dónde vivirías un año: lo mejor que te abra la puerta en Asia o EE. UU.
  Gym? _dondeIrte(Gym? hoy) {
    if (hoy == null || hoy.region == 'Asia' || hoy.region == 'EE.UU.') return null;
    final l = [
      for (final g in gimnasiosAbiertos)
        if ((g.region == 'Asia' || g.region == 'EE.UU.') && g.tier.index >= hoy.tier.index && money >= cuotaDe(g) * 6 + 5000) g,
    ]..sort((a, b) => b.tier.index.compareTo(a.tier.index));
    return l.firstOrNull;
  }

  /// Una parte de tus seguidores.
  int _fans(double parte) => max(500, (currentFighter.socialMediaFollowers * parte / 100).round() * 100);

  String _y(Iterable<String> frases) => frases.where((x) => x.isNotEmpty).join('\n');

  /// Lo que pasa después de tu próxima pelea. Si se cae, se acabó la historia.
  void _sigueTrasPelear(Historia h, Map<String, int> datos) {
    _sigue(h, scheduledFight == null ? 1 : max<int>(1, weeksUntilFight()) + 1, 3, {'p': currentFighter.history.length, ...datos});
  }

  _Escena _trasPelear(Historia h, RandomEvent Function(bool gano, FightRecord r) escena) {
    final f = currentFighter;
    if (f.history.length > (h.datos['p'] ?? 0)) return escena(f.history.first.result == 'W', f.history.first);
    return scheduledFight == null ? _cerrar(h) : _espera(h, max<int>(1, weeksUntilFight()) + 1);
  }

  /// Mejora a [f] de verdad: lo que aprende de ti o de otro.
  void _aprende(Fighter f, {int techo = 2, int habilidades = 2}) {
    f
      ..potentialCap = min(97, f.potentialCap + techo)
      ..striking = min(97, f.striking + habilidades)
      ..grappling = min(97, f.grappling + habilidades);
  }

  _Escena _escenaDeLaCarrera(Historia h, String el) {
    final bool ya = h.etapa != Etapa.encuentro;
    // Quien estaba delante la otra vez puede haberse ido del gimnasio.
    if (ya && h.tipo.conAlguien && !h.tipo.deEsaPersona && !companeros.contains(el) && equipo.isNotEmpty) {
      el = equipo.first.name;
    }
    final int via = h.datos['fue'] ?? 0;
    final bool v = h.datos['v'] == 1;
    final Cercano? c = cercano(h.quien);
    final Fighter? f = persona(h.quien);
    // Con un compañero que ya no está, no hay segunda parte.
    if (h.tipo.deCasa && (c == null || !c.esta)) {
      return h.tipo == TipoDeHistoria.unAnoFuera && ya ? _unAnoFueraFin(h, null) : _cerrar(h);
    }
    if (h.tipo.conAlguien && (!ya || h.tipo.deEsaPersona) && (f == null || delMundo(f.name) == null)) return _cerrar(h);
    if (!ya && h.tipo.conAlguien && !h.tipo.conTuRival && scheduledFight?.opponent.name == el) return _cerrar(h);
    if (h.tipo.conTuEntrenador && !ya && entrenadorPrincipal?.nombre != el) return _cerrar(h);
    if (h.tipo.conNombre) return _escenaConNombre(h, el, f, ya, via, v);
    return switch (h.tipo) {
      TipoDeHistoria.soloUnHueco ||
      TipoDeHistoria.elCuaderno ||
      TipoDeHistoria.elGuion ||
      TipoDeHistoria.seMarcha =>
        _escenaDeMetas(h, el, f!, ya, via, v),
      TipoDeHistoria.entrenadorDuro => ya ? _duroDespues(h, el, via, v) : _duro(h, el),
      TipoDeHistoria.teSupera => ya ? _teSuperaDespues(h, f!, via, v) : _teSupera(h, f!),
      TipoDeHistoria.luchaFloja => ya ? _luchaFlojaDespues(h, el, via) : _luchaFloja(h, el),
      TipoDeHistoria.unAnoFuera => ya ? _unAnoFueraDespues(h, c!, via) : _unAnoFuera(h, c!),
      TipoDeHistoria.seJubila => ya ? _seJubilaDespues(h, el, via, v) : _seJubila(h, el),
      TipoDeHistoria.acapara => ya ? _acaparaDespues(h, f!, via) : _acapara(h, f!),
      TipoDeHistoria.nidoDeCampeones => ya ? _nidoDespues(h, f!, via, v) : _nido(h, el),
      TipoDeHistoria.elGrecorromano => ya ? _grecoDespues(h, el, via, v) : _greco(h, el),
      TipoDeHistoria.elMaestro => ya ? _maestroDespues(h, el, via, v) : _maestro(h, el),
      TipoDeHistoria.contratoDeTuVida => ya ? _tuVidaDespues(h, el, via, v) : _tuVida(h, el),
      TipoDeHistoria.elInvicto => ya ? _invictoDespues(h, f!, via) : _invicto(h, f!),
      TipoDeHistoria.elPesoPuede => ya ? _pesoDespues(h, el, via, v) : _peso(h, el),
      TipoDeHistoria.tituloRoto => ya ? _tituloRotoDespues(h, el, via, v) : _tituloRoto(h, el),
      TipoDeHistoria.otroContinente => ya ? _continenteDespues(h, el, via, v) : _continente(h, el),
      TipoDeHistoria.ultimoTren => ya ? _trenDespues(h, el, via, v) : _tren(h, el),
      TipoDeHistoria.rivalFacil => ya ? _facilDespues(h, el, via) : _facil(h, f!),
      TipoDeHistoria.primerKo => ya ? _primerKoDespues(h, el, via) : _primerKo(h, el),
      TipoDeHistoria.conTuFamilia => ya ? _familiaDespues(h, el, via) : _familia(h, el),
      TipoDeHistoria.sinGanas => ya ? _sinGanasDespues(h, el, via, v) : _sinGanas(h, el),
      TipoDeHistoria.teHacesViral => ya ? _viralDespues(h, el, via) : _viral(h, el),
      TipoDeHistoria.elAmigoPeleador => ya ? _amigoDespues(h, c!, via, v) : _amigo(h, c!),
      TipoDeHistoria.elTurnoDeCasa => ya ? _turnoDespues(h, c!, via) : _turno(h, c!),
      TipoDeHistoria.noGanes => ya ? _noGanesDespues(h, el, via, v) : _noGanes(h, el),
      TipoDeHistoria.elJovenAspira => ya ? _jovenDespues(h, el, via) : _joven(h, f!),
      _ => _escenaDelCuerpo(h, el, f, ya, via, v),
    };
  }

  // ── EL ENTRENADOR AL QUE TEMEN ────────────────────────────────────────────

  static const String _kAGritos = 'Quien te entrena a gritos';

  _Escena _duro(Historia h, String el) {
    final Tecnico? t = entrenadorPrincipal;
    if (t == null) return _cerrar(h);
    return RandomEvent(
      'Cinco campeones y ninguno le habla',
      'Quiere entrenarte un hombre que ha hecho cinco campeones.\nLos cinco acabaron sin dirigirle la palabra.\n'
          '$el estuvo un mes con él y no quiere contarlo. ${t.nombre} tendría que irse.',
      'Trabajar con él',
      'Quedarte con ${t.nombre}',
      (_) {
        final Tecnico nuevo = llegaUnEntrenador(ensena: 15, fama: 22, plus: _pago(0.02, 200, 4000), bien: false);
        consecuencias.deQue
          ..['duro'] = nuevo.nombre
          ..[h.tipo.name] = nuevo.nombre;
        final bool bueno = _suerte(55);
        cambiarElRitmo(bueno ? 22 : -8, 14, _kAGritos, secreta: true);
        pesarCadaMes(-4, 14, _kAGritos);
        gestoAnte(Mirada.gimnasio, -5);
        _sigue(h, 80, 40, {'fue': 0, 'v': bueno ? 1 : 0});
        return _y([
          '${nuevo.nombre} no te da la mano. Te mira los pies y dice: «Todo mal».',
          '${t.nombre} ha dejado las llaves en recepción.',
          _deja(this, moral: -6, fatiga: 8, disciplina: 2),
        ]);
      },
      (_) {
        cambiarLealtad(t.nombre, 14);
        asi(Rasgo.lealtad, 5);
        final Fighter? otro = _otroDeTuPeso();
        if (otro != null) {
          _aprende(otro);
          consecuencias.deQue[h.tipo.name] = otro.name;
        }
        _sigue(h, 80, 40, {'fue': 1});
        return _y([
          '${t.nombre} no pregunta, pero esa tarde se queda una hora más contigo.',
          if (otro != null) 'A la semana, el de los cinco campeones ya tiene a otro: ${otro.name}.',
          _deja(this, moral: 6),
        ]);
      },
    );
  }

  /// Alguien de tu peso y tu promotora que no entrena contigo.
  Fighter? _otroDeTuPeso() {
    final f = currentFighter;
    final l = [
      for (final x in mundo)
        if (!identical(x, f) && x.weightClass == f.weightClass && x.rank >= 1 && x.rank <= 15 && x.age <= 32 && !companeros.contains(x.name) &&
            x.name != scheduledFight?.opponent.name && _ligaDe(x)?.acronym == currentLeague?.acronym)
          x,
    ];
    return l.isEmpty ? null : l[azarDeHistorias.nextInt(l.length)];
  }

  _Escena _duroDespues(Historia h, String el, int via, bool v) {
    final String quien = consecuencias.deQue[h.tipo.name] ?? '';
    if (via == 1) {
      if (delMundo(quien) == null) return _cerrar(h);
      return RandomEvent(
        'Los gritos se oyen desde aquí',
        '$quien ha mejorado mucho desde que entrena con el hombre al que dijiste que no.\nEn una foto sale con la mirada perdida.',
        'Estudiar lo que hace',
        'Escribirle para ver cómo está',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Todo sale de los pies. Lo copias sin que nadie te grite.\n${_deja(this, iq: 1, fatiga: 4, ritmo: 9, meses: 4, porque: 'Copiar a quien no quisiste')}';
        },
        (_) {
          asi(Rasgo.generosidad, 5);
          gestoAnte(Mirada.aficion, 4);
          acabarHistoria(h, Desenlace.respeto);
          return 'Tarda dos días en contestar. «Gracias. Nadie pregunta eso.»\n${_deja(this, moral: 5)}';
        },
      );
    }
    if (entrenadorPrincipal?.nombre != quien) {
      dejarDeNotar(_kAGritos);
      dejarDePesar(_kAGritos);
      return _cerrar(h);
    }
    destapar(_kAGritos);
    return RandomEvent(
      v ? 'Nunca has peleado tan bien' : 'Mucho grito y poco más',
      v
          ? 'En medio año con $quien has aprendido más que en tres.\nHace semanas que no duermes una noche entera.'
          : '$quien lleva medio año gritándote lo mismo.\nHoy te das cuenta de que no sabe explicarlo.',
      v ? 'Aguantar' : 'Darle más tiempo',
      'Decirle que se acabó',
      (_) {
        if (v) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Te mira los pies y no dice nada. Es lo más parecido a un elogio.\n'
              '${_deja(this, moral: -8, disciplina: 2, techo: 2, porque: 'Aguantar a quien te hizo mejor')}';
        }
        acabarHistoria(h, Desenlace.distancia);
        return 'Otros meses. Los mismos gritos.\n${_deja(this, moral: -7, techo: -1, porque: 'Quedarte con quien no sabía enseñarte')}';
      },
      (_) {
        dejarDeNotar(_kAGritos);
        dejarDePesar(_kAGritos);
        dejasATuEntrenador();
        gestoAnte(Mirada.gimnasio, 5);
        acabarHistoria(h, Desenlace.distancia);
        return 'Se ríe. «Los cinco dijeron lo mismo.» Esa noche duermes diez horas.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: 14)}';
      },
    );
  }

  // ── TU COMPAÑERO ES MEJOR ─────────────────────────────────────────────────

  static const String _kMasQueEl = 'Entrenar más que el mejor del gimnasio';

  _Escena _teSupera(Historia h, Fighter f) => RandomEvent(
        'Ya no eres quien manda aquí',
        '${f.name} te ha ganado todos los asaltos de esta semana.\nLos críos han dejado de mirarte a ti.',
        'Entrenar más que él',
        'Cambiar de compañero de asaltos',
        (_) {
          asi(Rasgo.competitividad, 6);
          _sigue(h, 50, 25, {'fue': 0, 'v': _suerte(42) ? 1 : 0});
          return 'Llegas antes y te vas después. ${f.name} se ha dado cuenta y hace lo mismo.\n'
              '${_deja(this, fatiga: 16, moral: -2, ritmo: 16, meses: 5, porque: _kMasQueEl)}';
        },
        (_) {
          seVaDelGimnasio(f, 10);
          asi(Rasgo.prudencia, 4);
          _sigue(h, 70, 30, {'fue': 1});
          return '${f.name} entrena ahora por las mañanas y tú por las tardes. Vuelves a ganar asaltos.\n'
              '${_deja(this, moral: 8, ritmo: -9, meses: 6, porque: 'Entrenar con quien te deja ganar')}';
        },
        optionC: 'Decirle que se busque otro gimnasio',
        onOptionC: (_) {
          seVaDelGimnasio(f, 120);
          if (!rivals.contains(f.name)) rivals.add(f.name);
          calentar(f.name, 35);
          gestoAnte(Mirada.gimnasio, -12);
          asi(Rasgo.ego, 7);
          _gesto(h, TipoDeHecho.desplante);
          dejarHuella('echado', h.quien);
          _sigue(h, 110, 60, {'fue': 2});
          return 'Se lo dices en el aparcamiento, para que no lo oiga nadie. Lo oyen todos.\n${f.name} no vuelve.\n${_deja(this, moral: 3)}';
        },
      );

  _Escena _teSuperaDespues(Historia h, Fighter f, int via, bool v) {
    final String el = f.name;
    if (via == 0) {
      if (v) {
        return RandomEvent(
          'El cuerpo pasa la factura',
          'Un tirón seco en el hombro, en la última serie del día.\n$el es quien te lleva a urgencias.',
          'Parar hasta que cure',
          'Volver en una semana',
          (_) {
            dejarDeNotar(_kMasQueEl);
            injuredWeeks = max(injuredWeeks, 16);
            acabarHistoria(h, Desenlace.amistad);
            return _y(['Un mes con el brazo pegado al cuerpo. $el te guarda el sitio.', _anulaSiNoLlegas(), _deja(this, moral: -5, disciplina: 1)]);
          },
          (_) {
            injuredWeeks = max(injuredWeeks, 4);
            currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.hombro, InjurySeverity.leve));
            asi(Rasgo.impulsividad, 5);
            acabarHistoria(h, Desenlace.pasado);
            return _y(['El hombro nunca vuelve a girar del todo. Esa lesión se queda contigo.', _anulaSiNoLlegas(), _deja(this, pegada: 1)]);
          },
        );
      }
      return RandomEvent(
        'Un asalto para cada uno',
        'Hoy le has ganado un asalto a $el. Limpio.\nSe ha reído y te ha pedido otro.',
        'Darle otro',
        'Preguntarle cómo te ganaba',
        (_) {
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.respeto);
          return 'Lo pierdes. Mañana habrá más.\n${_deja(this, fatiga: 6, moral: 6, techo: 1, porque: 'Medirte cada día con alguien mejor')}';
        },
        (_) {
          _aprende(f, techo: 1, habilidades: 1);
          acabarHistoria(h, Desenlace.amistad);
          return 'Os lo contáis todo. Los dos salís mejores de ahí.\n${_deja(this, iq: 1, lucha: 1)}';
        },
      );
    }
    if (via == 1) {
      _aprende(f, techo: 1);
      return RandomEvent(
        'El de por las mañanas',
        'Te cuentan que $el ha dado otro salto. Ahora entrena con gente de fuera.\nTe has quedado con los que te aplauden.',
        'Pedirle volver a hacer asaltos',
        'Seguir a lo tuyo',
        (_) {
          vuelveAlGimnasio(f);
          dejarDeNotar('Entrenar con quien te deja ganar');
          asi(Rasgo.humildad, 6);
          acabarHistoria(h, Desenlace.amistad);
          return 'Primer día: cero de cinco. Hacía meses que no aprendías tanto.\n${_deja(this, moral: -4, ritmo: 12, meses: 5, porque: 'Volver a perder asaltos')}';
        },
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Ganas todos los asaltos de la tarde. Ya no te hacen ilusión.\n${_deja(this, moral: 2, techo: -1, porque: 'Rodearte de quien no te exige')}';
        },
      );
    }
    _aprende(f);
    final bool puede = _puedesPelear && f.weightClass == currentFighter.weightClass && f.rank != 0 && _ligaDe(f)?.acronym == currentLeague?.acronym;
    return RandomEvent(
      '$el cuenta por qué se fue',
      'Sale en una entrevista: «Me pidió que me marchara porque le ganaba».\nNo ha dicho ni una mentira.',
      puede ? 'Firmar la pelea' : 'Contestarle en público',
      'Reconocer que es verdad',
      (_) {
        calentar(el, 25);
        if (puede) firmarPelea(f, avances: 26, por: 1.25);
        acabarHistoria(h, Desenlace.reavivada);
        return _y([
          puede ? 'Firmáis los dos sin leer. $el sonríe al salir.' : 'Dices que se fue porque no aguantaba. Nadie del gimnasio lo confirma.',
          _deja(this, seguidores: 9000),
        ]);
      },
      (_) {
        calentar(el, -25);
        gestoAnte(Mirada.gimnasio, 9);
        gestoAnte(Mirada.aficion, 6);
        asi(Rasgo.humildad, 7);
        consecuencias.huellas.remove('echado');
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        return '«Le tuve miedo.» Es el titular del día. Por la noche, $el te manda un mensaje de una palabra.\n${_deja(this, moral: 5)}';
      },
    );
  }

  // ── TU LUCHA NO DA ────────────────────────────────────────────────────────

  static const String _kLucha = 'Dos años luchando', _kManos = 'Vivir de tus manos';

  _Escena _luchaFloja(Historia h, String el) => RandomEvent(
        'De pie, sí. En el suelo, no',
        'Pegas como pocos y te derriban como a cualquiera.\n$el dice que así llegarás lejos. O hasta que alguien te agarre las piernas.',
        'Dos años de lucha',
        'Pegar todavía mejor',
        (_) {
          asi(Rasgo.paciencia, 6);
          _sigue(h, 170, 30, {'fue': 0});
          return _y([
            'Primer día: veinte caídas. Ninguna tuya.',
            cambiarElRitmo(38, 24, _kLucha, area: 'grappling'),
            cambiarElRitmo(-28, 24, _kLucha, area: 'striking'),
            _deja(this, moral: -5, techo: 1, porque: 'Aprender lo que peor se te daba'),
          ]);
        },
        (_) {
          asi(Rasgo.autoconfianza, 5);
          _sigue(h, 170, 30, {'fue': 1});
          return _y([
            'Si no llegan a tocarte, no te derriban.',
            cambiarElRitmo(32, 18, _kManos, area: 'striking'),
            cambiarElRitmo(-25, 18, _kManos, area: 'grappling'),
            _deja(this, moral: 5, pegada: 1),
          ]);
        },
      );

  _Escena _luchaFlojaDespues(Historia h, String el, int via) => via == 0
      ? RandomEvent(
          'Tus manos ya no suenan igual',
          'Un año luchando. Ya no te derriban, y eso era lo que querías.\nHoy has fallado tres golpes que antes no fallabas.',
          'Hacer el segundo año',
          'Volver a pegar ya',
          (_) {
            dejarHuella('lucha');
            acabarHistoria(h, Desenlace.respeto);
            return '$el te da la razón con la cabeza. Quedan muchas caídas.\n${_deja(this, lucha: 2, pegada: -1, disciplina: 2)}';
          },
          (_) {
            dejarDeNotar(_kLucha);
            acabarHistoria(h, Desenlace.pasado);
            return 'El primer cruzado suena como antes. El derribo que te sacaste de encima, también es tuyo.\n${_deja(this, moral: 7, pegada: 1)}';
          },
        )
      : RandomEvent(
          'Ya saben cómo ganarte',
          'En la previa de otra pelea hablan de ti sin que venga a cuento.\n«¿Cómo se le gana? Agárrale las piernas.» Se ríe todo el plató.',
          'Aprender a no caerte',
          'Que lo intenten',
          (_) {
            dejarDeNotar(_kManos);
            acabarHistoria(h, Desenlace.pasado);
            return _y(['Contra la reja, una y otra vez, hasta que dejan de llevarte al suelo.', cambiarElRitmo(30, 8, 'Aprender a no caerte', area: 'defense'), _deja(this, fatiga: 8)]);
          },
          (_) {
            asi(Rasgo.ego, 5);
            dejarHuella('soloManos');
            acabarHistoria(h, Desenlace.pasado);
            return _y(['Recortas el titular y lo pegas en el saco.', pelearPeor(2, 10, 'Todos saben por dónde atacarte'), _deja(this, pegada: 2, moral: 4)]);
          },
        );

  // ── UN AÑO EN OTRO PAÍS ───────────────────────────────────────────────────

  _Escena _unAnoFuera(Historia h, Cercano c) {
    final Gym? g = currentGym, alli = _dondeIrte(g);
    if (g == null || alli == null || !_puedesMoverte) return _cerrar(h);
    final int alMes = max(400, cuotaDe(alli) ~/ 2 ~/ 50 * 50);
    return RandomEvent(
      'Un año al otro lado del mundo',
      '${alli.name} tiene una plaza para un año entero.\n'
          'Vivir allí cuesta ${enDolares(alMes)} al mes, además de la cuota.\n'
          '${c.nombre} ha buscado en el mapa dónde está y no ha dicho nada más.',
      'Hacer la maleta',
      'Quedarte',
      (_) {
        vivirFuera(alli, 14);
        pagarCadaMes(LoQueDejaCadaDecision.kVivirFuera, -alMes, 13);
        c.acercar(-10);
        asi(Rasgo.adaptabilidad, 6);
        ponerHito(TipoHito.vida, 'Te vas un año a ${alli.name}');
        dejarHuella('fuera');
        consecuencias.deQue['fuera'] = alli.region;
        _sigue(h, 178, 8, {'fue': 0});
        return _y([
          'Trece horas de vuelo. Al aterrizar, nadie te entiende y todos pegan más fuerte.',
          'Desde hoy entrenas allí, con otra gente y con otro entrenador.',
          _deja(this, moral: -5, ritmo: 20, meses: 12, techo: 1, porque: 'Un año entrenando en otro país'),
        ]);
      },
      (_) {
        c.acercar(12);
        asi(Rasgo.lealtad, 4);
        final Fighter? va = equipo.firstOrNull;
        if (va != null) {
          seVaDelGimnasio(va, 13);
          consecuencias.deQue[h.tipo.name] = va.name;
        }
        _sigue(h, 190, 20, {'fue': 1});
        return _y([
          '${c.nombre} cierra el mapa. Esa noche hay postre.',
          if (va != null) 'La plaza la coge ${va.name}. Estará un año fuera.',
          _deja(this, moral: 6),
        ]);
      },
    );
  }

  _Escena _unAnoFueraDespues(Historia h, Cercano c, int via) {
    if (via == 0) return _unAnoFueraFin(h, c);
    final Fighter? va = delMundo(consecuencias.deQue[h.tipo.name] ?? '');
    if (va == null || playerGym != null) return _cerrar(h);
    _aprende(va, techo: 3, habilidades: 3);
    vuelveAlGimnasio(va);
    return RandomEvent(
      'Vuelve con otra cara',
      '${va.name} ha vuelto. Se mueve distinto y habla menos.\nTe enseña una foto de la plaza que era tuya.',
      'Pedirle que te lo enseñe todo',
      'Decir que tú no te arrepientes',
      (_) {
        acabarHistoria(h, Desenlace.amistad);
        return 'Un año entero, resumido en tardes. No es lo mismo, pero se parece.\n${_deja(this, ritmo: 13, meses: 6, porque: 'Aprender de quien sí se fue')}';
      },
      (_) {
        c.acercar(6);
        acabarHistoria(h, Desenlace.pasado);
        return 'Y es verdad. Casi todos los días.\n${_deja(this, moral: 4)}';
      },
    );
  }

  _Escena _unAnoFueraFin(Historia h, Cercano? c) {
    if (!vivesEnOtroPais) return _cerrar(h);
    final Gym? alli = currentGym;
    if (alli == null) return _cerrar(h);
    return RandomEvent(
      'Se acaba el año',
      'El billete de vuelta es para el martes.\nEn ${alli.name} ya te guardan el sitio sin que lo pidas.',
      'Volver a casa',
      'Quedarte otro año',
      (_) {
        final Gym? g = volverDeFuera();
        dejarDePagar(LoQueDejaCadaDecision.kVivirFuera);
        c?.acercar(18);
        if (vida.conPareja) vida.tension = (vida.tension - 15).clamp(0, 100);
        acabarHistoria(h, Desenlace.amistad);
        return _y([
          'En la puerta de llegadas hay un cartel con tu nombre mal escrito, a propósito.',
          if (g != null) 'Vuelves a entrenar en ${g.name}.',
          _deja(this, moral: 12, iq: 1),
        ]);
      },
      (_) {
        consecuencias.viviendoFuera = mesDeHoy + 14;
        for (final x in todosLosGimnasios) {
          if (x.region != alli.region) consecuencias.lejosDeAqui[x.clave] = mesDeHoy + 14;
        }
        dejarDePagar(LoQueDejaCadaDecision.kVivirFuera);
        pagarCadaMes(LoQueDejaCadaDecision.kVivirFuera, -max(400, cuotaDe(alli) ~/ 2 ~/ 50 * 50), 13);
        c?.acercar(-18);
        if (vida.conPareja) vida.tension = (vida.tension + 20).clamp(0, 100);
        _sigue(h, 178, 8, {'fue': 0});
        return _y([
          if (c != null) 'Se lo dices a ${c.nombre} por teléfono. Se oye la tele de fondo durante un rato.' else 'Rompes el billete. Nadie pregunta.',
          _deja(this, moral: -6, ritmo: 12, meses: 12, porque: 'Un año entrenando en otro país'),
        ]);
      },
    );
  }

  // ── TU ENTRENADOR SE JUBILA ───────────────────────────────────────────────

  static const String _kHastaElFinal = 'Seguir con él hasta el final';

  _Escena _seJubila(Historia h, String el) {
    consecuencias.deQue[h.tipo.name] = el;
    return RandomEvent(
      'Su última temporada',
      '$el te lo cuenta barriendo el tatami, sin mirarte.\n«Me retiro. Me gustaría que fueras lo último que haga bien.»',
      'Ser su último alumno',
      'Buscar ya a otro',
      (_) {
        cambiarLealtad(el, 25);
        gestoAnte(Mirada.entrenadores, 6);
        asi(Rasgo.lealtad, 8);
        _sigue(h, 110, 40, {'fue': 0});
        return 'Asiente y sigue barriendo. Barre dos veces el mismo sitio.\n'
            '${_deja(this, moral: 8, ritmo: -9, meses: 9, porque: _kHastaElFinal)}';
      },
      (_) {
        cambiarLealtad(el, -30);
        gestoAnte(Mirada.entrenadores, -6);
        asi(Rasgo.ambicion, 6);
        seJubilaTuEntrenador();
        _sigue(h, 60, 30, {'fue': 1});
        return 'Deja la escoba apoyada en la pared. A la mañana siguiente ya no está.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: -7)}';
      },
      optionC: 'Pedirle que aguante un poco más',
      onOptionC: (_) {
        cambiarLealtad(el, 8);
        _sigue(h, 60, 30, {'fue': 2, 'v': _suerte(48) ? 1 : 0});
        return '«Déjame pensarlo.» Se sienta en el banco y tarda en levantarse.\n${_deja(this, moral: 2, ritmo: -5, meses: 4, porque: 'Esperar a que tu entrenador decida')}';
      },
    );
  }

  _Escena _seJubilaDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      return RandomEvent(
        'El banco de enfrente',
        '$el va cada tarde a un parque desde el que se ve el gimnasio.\nNo entra. Mira la hora y se va.',
        'Cruzar la calle',
        'Saludar desde la puerta',
        (_) {
          cambiarLealtad(el, 25);
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.amistad);
          return 'Te corrige la guardia allí mismo, en el banco. Tenía razón.\n${_deja(this, moral: 9, iq: 1)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.distancia);
          return 'Levanta dos dedos. Al mes, el banco está vacío.\n${_deja(this, moral: -4)}';
        },
      );
    }
    if (entrenadorPrincipal?.nombre != el) return _cerrar(h);
    if (via == 2 && v) {
      return RandomEvent(
        'Un año más. Solo uno',
        '$el ha hecho cuentas, ha hablado con su mujer y ha comprado unas rodilleras.\n«Un año. Y me haces caso en todo.»',
        'Hacerle caso en todo',
        'Prometerle un cinturón',
        (_) {
          cambiarLealtad(el, 15);
          dejarDeNotar('Esperar a que tu entrenador decida');
          _sigue(h, 175, 20, {'fue': 0, 'v': 0});
          return 'A las siete de la mañana ya está en la puerta.\n${_deja(this, disciplina: 2, ritmo: 12, meses: 9, porque: 'El último año de tu entrenador')}';
        },
        (_) {
          cambiarLealtad(el, 10);
          dejarDeNotar('Esperar a que tu entrenador decida');
          asi(Rasgo.ambicion, 5);
          pesarCadaMes(-1, 10, 'Lo que le prometiste a tu entrenador');
          _sigue(h, 175, 20, {'fue': 0, 'v': 0});
          return 'Se le escapa una sonrisa. Ahora te pesa a ti.\n${_deja(this, moral: 5, ritmo: 16, meses: 9, porque: 'El último año de tu entrenador')}';
        },
      );
    }
    // Se va, elijas lo que elijas.
    return RandomEvent(
      via == 2 ? 'No puede más' : 'La última tarde',
      via == 2
          ? '$el llega tarde por primera vez en su vida. Trae las llaves en la mano.\n«Lo he intentado.»'
          : '$el te venda las manos despacio, como si no quisiera acabar.\nMañana ya no vendrá.',
      'Colgar sus manoplas en la pared',
      'Regalarle tus guantes',
      (_) {
        seJubilaTuEntrenador();
        gestoAnte(Mirada.gimnasio, 8);
        acabarHistoria(h, Desenlace.amistad);
        return 'Nadie las toca. Los nuevos preguntan de quién son.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: via == 2 ? -4 : 6)}';
      },
      (_) {
        seJubilaTuEntrenador();
        cambiarLealtad(el, 20);
        gestoAnte(Mirada.historia, 4);
        acabarHistoria(h, Desenlace.amistad);
        return '«Me quedan grandes», dice, y se los pone.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: via == 2 ? -3 : 7)}';
      },
    );
  }

  // ── ALGUIEN SE QUEDA CON TU ENTRENADOR ────────────────────────────────────

  _Escena _acapara(Historia h, Fighter f) {
    final Tecnico? t = entrenadorPrincipal;
    final Gym? g = currentGym, otro = sitiosParaIr().firstOrNull;
    if (t == null || g == null || otro == null) return _cerrar(h);
    _esDe(h, '${g.clave}>${t.nombre}');
    return RandomEvent(
      '${t.nombre} ya no te mira',
      '${f.name} tiene ${f.age} años y dicen que será campeón.\n${t.nombre} solo tiene ojos para él. Hoy te ha llamado por su nombre.',
      'Cederle el sitio y ayudarle',
      'Pelear por cada minuto',
      (_) {
        _aprende(f, techo: 3);
        gestoAnte(Mirada.gimnasio, 9);
        cambiarLealtad(t.nombre, 10);
        asi(Rasgo.generosidad, 6);
        _gesto(h, TipoDeHecho.ayuda);
        _sigue(h, 150, 60, {'fue': 0});
        return 'Le sujetas el saco. Le corriges tú, que ya te sabes las frases.\n${_deja(this, moral: 3, ritmo: -11, meses: 7, porque: 'Dejar tu sitio a quien empieza')}';
      },
      (_) {
        calentar(f.name, 22);
        gestoAnte(Mirada.gimnasio, -5);
        cambiarLealtad(t.nombre, -6);
        asi(Rasgo.competitividad, 6);
        _sigue(h, 70, 30, {'fue': 1});
        return 'Te plantas delante de ${t.nombre} hasta que te corrige. ${f.name} se cruza de brazos.\n${_deja(this, fatiga: 10, moral: -3, ritmo: 14, meses: 6, porque: 'Pelear por cada minuto de tu entrenador')}';
      },
      optionC: 'Irte a otro gimnasio',
      onOptionC: (_) {
        irseA(otro, conTuEntrenador: false);
        asi(Rasgo.ambicion, 4);
        _sigue(h, 90, 40, {'fue': 2});
        return 'Desde hoy entrenas en ${otro.name}, con otro entrenador que sí se sabe tu nombre.\n${_deja(this, moral: 4, ritmo: 6, meses: 6, porque: 'Un entrenador que te mira')}';
      },
    );
  }

  _Escena _acaparaDespues(Historia h, Fighter f, int via) {
    final String el = f.name;
    final List<String> l = (consecuencias.deQue[h.tipo.name] ?? '').split('>');
    if (l.length != 2) return _cerrar(h);
    if (via == 0) {
      return RandomEvent(
        '$el ya vuela solo',
        'Te llama antes que a nadie: le quieren en promotoras grandes.\nTe pregunta si le abres la puerta de la tuya.',
        'Hablar bien de él',
        'Decirle que busque otra',
        (_) {
          if (currentLeague != null) f.leagueTag = _etiquetaDeTuLiga();
          _aprende(f);
          _gesto(h, TipoDeHecho.ayuda);
          acabarHistoria(h, Desenlace.amistad);
          return '$el firma con tu promotora. Algún día puede tocaros a los dos.\n${_deja(this, moral: 8, promotora: 5)}';
        },
        (_) {
          seVaDelGimnasio(f, 60);
          _gesto(h, TipoDeHecho.desplante);
          asi(Rasgo.prudencia, 4);
          acabarHistoria(h, Desenlace.distancia);
          return 'Lo entiende. Demasiado bien. A la semana ya no entrena aquí.\n${_deja(this, moral: -5)}';
        },
      );
    }
    if (via == 1) {
      if (!companeros.contains(el)) return _cerrar(h);
      return RandomEvent(
        'O él o tú',
        '${l[1]} está harto de haceros de árbitro.\n«Un asalto. El que gane entrena conmigo por las mañanas.»',
        'Un asalto, y se acabó',
        'Repartiros las horas',
        (_) {
          final bool gano = _suerte((50 + (currentFighter.mediaGeneral - f.mediaGeneral) * 3).clamp(20, 85));
          calentar(el, gano ? 10 : -5);
          acabarHistoria(h, gano ? Desenlace.respeto : Desenlace.distancia);
          if (gano) seVaDelGimnasio(f, 30);
          return gano
              ? '$el se levanta y recoge su bolsa. Las mañanas son tuyas.\n${_deja(this, moral: 8, ritmo: 12, meses: 6, porque: 'Tener a tu entrenador para ti')}'
              : 'Te caza en el último minuto. Las mañanas son suyas.\n${_deja(this, moral: -9, ritmo: -12, meses: 6, porque: 'Entrenar cuando tu entrenador ya no está')}';
        },
        (_) {
          calentar(el, -20);
          gestoAnte(Mirada.gimnasio, 6);
          asi(Rasgo.cooperacion, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Días pares e impares. Al tercer mes acabáis juntos los domingos.\n${_deja(this, moral: 5)}';
        },
      );
    }
    final Gym? antes = gymPorClave(l[0]);
    if (antes == null || playerGym != null || currentGym?.clave == antes.clave || !sePuedeEntrenarEn(antes)) return _cerrar(h);
    return RandomEvent(
      'Llama ${l[1]}',
      '$el se ha ido con otro sin despedirse de nadie.\n${l[1]} no pide perdón. Solo pregunta a qué hora sueles entrenar.',
      'Volver con él',
      'Decirle que ya es tarde',
      (_) {
        irseA(antes, conTuEntrenador: false);
        cambiarLealtad(l[1], 20);
        asi(Rasgo.tolerancia, 5);
        acabarHistoria(h, Desenlace.amistad);
        return 'Vuelves a ${antes.name}. Esta vez se sabe tu nombre.\n${_deja(this, moral: 8, ritmo: 9, meses: 5, porque: 'Volver con quien te conoce')}';
      },
      (_) {
        cambiarLealtad(l[1], -10);
        acabarHistoria(h, Desenlace.pasado);
        return 'Hay un silencio. «Me lo he ganado», dice.\n${_deja(this, moral: 2, disciplina: 1)}';
      },
    );
  }

  String _etiquetaDeTuLiga() {
    final f = currentFighter;
    return mundo.where((x) => _ligaDe(x)?.acronym == currentLeague?.acronym && x.weightClass == f.weightClass).firstOrNull?.leagueTag ??
        currentLeague!.acronym;
  }

  // ── UN NIDO DE CAMPEONES ──────────────────────────────────────────────────

  static const String _kNido = 'Un gimnasio lleno de campeones';

  _Escena _nido(Historia h, String el) {
    final Gym? g = currentGym;
    final Gym? otro = g == null ? null : _quienTeFicha(g);
    if (g == null || otro == null) return _cerrar(h);
    _esDe(h, '${g.clave}>${otro.clave}');
    final int cuota = cuotaDe(otro) ~/ 2 ~/ 50 * 50;
    return RandomEvent(
      'Serías de los peores',
      '${otro.name} busca gente. En la foto de grupo hay cuatro cinturones.\n$el conoce a uno que estuvo allí. «Se aprende», dice, y cambia de tema.',
      'Entrar por la puerta grande',
      'Ser el primero en tu gimnasio',
      (_) {
        final bool sano = _suerte(52);
        irseA(otro, conTuEntrenador: false);
        cambiarElRitmo(sano ? 24 : 9, 12, _kNido, secreta: true);
        if (!sano) pesarCadaMes(-5, 12, _kNido);
        asi(Rasgo.ambicion, 6);
        _sigue(h, 60, 30, {'fue': 0, 'v': sano ? 1 : 0});
        return 'Desde hoy entrenas en ${otro.name}. Te dan la taquilla del fondo, la que no cierra.\n${_deja(this, moral: -9)}';
      },
      (_) {
        gestoAnte(Mirada.gimnasio, 7);
        asi(Rasgo.lealtad, 4);
        _sigue(h, 100, 40, {'fue': 1});
        return 'Aquí los pequeños te copian hasta la forma de vendarte.\n${_deja(this, moral: 7, ritmo: -7, meses: 8, porque: 'Ser el mejor de la sala')}';
      },
      // Repartirse los días solo cabe si no hay un avión de por medio.
      optionC: otro.region == g.region ? 'Pagar solo unos días al mes' : null,
      onOptionC: otro.region != g.region ? null : (_) {
        pagarCadaMes('Días sueltos en otro gimnasio', -max(200, cuota), 8);
        _sigue(h, 100, 40, {'fue': 2});
        return 'Dos días allí y cinco aquí. En ninguno de los dos sitios saben dónde ponerte.\n${_deja(this, fatiga: 9, ritmo: 10, meses: 8, porque: 'Entrenar en dos sitios a la vez')}';
      },
    );
  }

  _Escena _nidoDespues(Historia h, Fighter f, int via, bool v) {
    final List<String> l = (consecuencias.deQue[h.tipo.name] ?? '').split('>');
    Gym? de(int i) => l.length != 2 ? null : gymPorClave(l[i]);
    final Gym? antes = de(0), otro = de(1);
    if (antes == null || otro == null || playerGym != null) return _cerrar(h);
    if (via == 0) {
      if (currentGym?.clave != otro.clave) {
        dejarDeNotar(_kNido);
        dejarDePesar(_kNido);
        return _cerrar(h);
      }
      destapar(_kNido);
      if (v) {
        return RandomEvent(
          'Te arreglan la taquilla',
          'Alguien ha cambiado el cierre y ha pegado tu nombre encima.\nHoy has perdido todos los asaltos menos uno.',
          'Dar las gracias a todos',
          'Pedir más asaltos',
          (_) {
            gestoAnte(Mirada.gimnasio, 6);
            acabarHistoria(h, Desenlace.amistad);
            return 'Nadie dice quién ha sido. Todos miran al mismo.\n${_deja(this, moral: 10)}';
          },
          (_) {
            acabarHistoria(h, Desenlace.respeto);
            return 'Te los dan. Todos.\n${_deja(this, fatiga: 14, techo: 1, lucha: 1, porque: 'Entrenar con campeones')}';
          },
        );
      }
      return RandomEvent(
        'Lo que no sale en la foto',
        'En ${otro.name} graban a quien pierde y lo ponen en la cena.\nHoy te ha tocado a ti. Se reían cuatro cinturones.',
        'Aguantar y aprender',
        'Irte esa misma noche',
        (_) {
          acabarHistoria(h, Desenlace.distancia);
          return 'Aprendes a pegar mejor y a no contar nada.\n${_deja(this, moral: -10, pegada: 1, techo: 1, porque: 'Aguantar en el gimnasio de los campeones')}';
        },
        (_) {
          dejarDeNotar(_kNido);
          dejarDePesar(_kNido);
          final Gym? voy = sePuedeEntrenarEn(antes) ? antes : null;
          if (voy != null) irseA(voy, con: [if (delMundo(f.name) != null && !noVuelve(f)) f.name], conTuEntrenador: false);
          final Gym? luego = vetarteEn(otro, 60);
          asi(Rasgo.autoconfianza, 4);
          acabarHistoria(h, Desenlace.pasado);
          return _y([
            'Dejas la taquilla abierta. No vas a volver.',
            if ((voy ?? luego) case final Gym x) 'Desde hoy entrenas en ${x.name}.',
            _deja(this, moral: 10),
          ]);
        },
      );
    }
    if (via == 1) {
      if (!companeros.contains(f.name)) return _cerrar(h);
      return RandomEvent(
        '${f.name} sí va a ir',
        'La plaza que no quisiste sigue libre y ${f.name} ya ha hecho la maleta.\nTe pregunta si le guardarás el sitio.',
        'Decirle que sí',
        'Decirle que se arrepentirá',
        (_) {
          _aprende(f, techo: 2, habilidades: 3);
          seVaDelGimnasio(f, 24);
          _gesto(h, TipoDeHecho.respeto);
          acabarHistoria(h, Desenlace.amistad);
          return 'Su percha se queda vacía, con su nombre. Mejorará más que tú.\n${_deja(this, moral: -2, disciplina: 1)}';
        },
        (_) {
          seVaDelGimnasio(f, 60);
          _gesto(h, TipoDeHecho.desplante);
          acabarHistoria(h, Desenlace.distancia);
          return 'Se va igual. Ahora, además, sin ti.\n${_deja(this, moral: -6)}';
        },
      );
    }
    return RandomEvent(
      'Hay que elegir sitio',
      'En ${otro.name} te dicen que o vienes siempre o no vengas.\nEn tu gimnasio hace semanas que no te guardan el turno.',
      'Pasarte del todo',
      'Quedarte donde estabas',
      (_) {
        dejarDePagar('Días sueltos en otro gimnasio');
        final bool puedes = sePuedeEntrenarEn(otro);
        if (puedes) irseA(otro, conTuEntrenador: false);
        acabarHistoria(h, Desenlace.pasado);
        return _y([
          puedes ? 'Desde hoy entrenas en ${otro.name}. Ya conoces la taquilla que no cierra.' : 'Cuando vas a firmar, la plaza ya es de otro.',
          _deja(this, moral: -5, ritmo: 13, meses: 8, porque: _kNido),
        ]);
      },
      (_) {
        dejarDePagar('Días sueltos en otro gimnasio');
        dejarDeNotar('Entrenar en dos sitios a la vez');
        gestoAnte(Mirada.gimnasio, 6);
        acabarHistoria(h, Desenlace.respeto);
        return 'Te hacen barrer un mes entero. Te lo has ganado.\n${_deja(this, moral: 7, fatiga: -6)}';
      },
    );
  }

  // ── EL QUE NO HABLA TU IDIOMA ─────────────────────────────────────────────

  static const String _kSinEntender = 'No entender a quien te corrige', _kGreco = 'La lucha de verdad';

  _Escena _greco(Historia h, String el) {
    final Tecnico? t = entrenadorPrincipal;
    if (t == null) return _cerrar(h);
    return RandomEvent(
      'El luchador que no habla tu idioma',
      'Fue el mejor de su país luchando y busca a quién entrenar aquí.\nNo os entendéis ni para pedir agua.\n'
          '$el jura que nadie enseña a derribar como él. ${t.nombre} dice que eso lo dicen de todos.',
      'Traerle',
      'Seguir con ${t.nombre}',
      (_) {
        final bool bueno = _suerte(62);
        final Tecnico nuevo = llegaUnEntrenador(region: 'Montañas', ensena: bueno ? 12 : -10, fama: 5, plus: _pago(0.015, 100, 2500));
        _esDe(h, nuevo.nombre);
        cambiarElRitmo(bueno ? 42 : 4, 16, _kGreco, area: 'grappling', secreta: true);
        asi(Rasgo.adaptabilidad, 6);
        _sigue(h, 65, 25, {'fue': 0, 'v': bueno ? 1 : 0});
        return _y([
          '${nuevo.nombre} señala el suelo. Vas al suelo. Señala otra vez.',
          '${t.nombre} se marcha a otro gimnasio.',
          _deja(this, fatiga: 7, ritmo: -13, meses: 6, porque: _kSinEntender),
        ]);
      },
      (_) {
        cambiarLealtad(t.nombre, 10);
        _sigue(h, 90, 40, {'fue': 1});
        return 'Os entendéis con media palabra. Eso también cuesta años.\n${_deja(this, moral: 5, ritmo: 5, meses: 6, porque: 'Entenderte con tu entrenador')}';
      },
    );
  }

  _Escena _grecoDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      final Fighter? otro = _otroDeTuPeso();
      if (otro == null) return _cerrar(h);
      otro.grappling = min(97, otro.grappling + 4);
      return RandomEvent(
        'Alguien sí aprendió a derribar',
        '${otro.name}, de tu peso, lleva meses con aquel luchador.\nHa derribado siete veces a su último rival.',
        'Preparar la defensa',
        'Ofrecerle entrenar juntos',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Si os cruzáis, no te pillará de pie y sin mirar.', cambiarElRitmo(25, 8, 'Prepararte para que no te derriben', area: 'defense')]);
        },
        (_) {
          consecuencias.teConocen[idDe(otro)] = mesDeHoy + 36;
          acabarHistoria(h, Desenlace.respeto);
          return 'Una semana entera. Tú aprendes a caer y él aprende cómo te mueves.\n${_deja(this, lucha: 2, fatiga: 8)}';
        },
      );
    }
    final String quien = consecuencias.deQue[h.tipo.name] ?? '';
    if (entrenadorPrincipal?.nombre != quien) {
      dejarDeNotar(_kGreco);
      dejarDeNotar(_kSinEntender);
      return _cerrar(h);
    }
    destapar(_kGreco);
    if (v) {
      return RandomEvent(
        'La primera frase entera',
        '$quien ha estado estudiando tu idioma por las noches.\nHoy ha dicho: «Tú, menos fuerza. Más tarde». Y tenía razón.',
        'Aprender tú el suyo',
        'Pagarle unas clases',
        (_) {
          dejarDeNotar(_kSinEntender);
          cambiarLealtad(quien, 20);
          acabarHistoria(h, Desenlace.amistad);
          return 'Tu primera palabra es un insulto. Se ríe hasta llorar.\n${_deja(this, fatiga: 5, moral: 7, techo: 1, porque: 'Un maestro de otro mundo')}';
        },
        (_) {
          dejarDeNotar(_kSinEntender);
          cambiarLealtad(quien, 10);
          pagarCadaMes('Clases de idioma', -150, 8);
          acabarHistoria(h, Desenlace.respeto);
          return 'En dos meses ya discute contigo. En tres, gana.\n${_deja(this, moral: 3, lucha: 1)}';
        },
      );
    }
    return RandomEvent(
      'No era el idioma',
      'Por fin tenéis un traductor en el tatami.\nResulta que $quien lleva meses diciéndote «no sé».',
      'Buscar a otro',
      'Quedarte con él',
      (_) {
        dejarDeNotar(_kGreco);
        dejarDeNotar(_kSinEntender);
        dejasATuEntrenador(bien: true);
        acabarHistoria(h, Desenlace.pasado);
        return 'Te abraza al irse. Eso sí lo entendéis los dos.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: -5)}';
      },
      (_) {
        dejarDeNotar(_kSinEntender);
        cambiarLealtad(quien, 15);
        asi(Rasgo.generosidad, 5);
        gestoAnte(Mirada.entrenadores, 5);
        acabarHistoria(h, Desenlace.respeto);
        return 'Sonríe todo el día y recoge el material antes que nadie. Tú sigues sin aprender a derribar.\n${_deja(this, moral: 5, ritmo: -8, meses: 6, porque: 'Quedarte con quien no sabía enseñarte')}';
      },
    );
  }

  // ── EL MAESTRO ────────────────────────────────────────────────────────────

  static const String _kMaestro = 'Hacer todo lo que dice el maestro';
  static const String _kEsquinaDeAntes = 'esquinaDeAntesDelMaestro';

  Cornerman get esquinaDelMaestro => availableCorners.firstWhere((c) => c.clave == kEsquinaDelMaestro);

  /// Sigues entrenando con la leyenda.
  bool get conElMaestro {
    final String? el = consecuencias.deQue[TipoDeHistoria.elMaestro.name];
    return el != null && !isRetired && !entrenando && entrenadorPrincipal?.nombre == el;
  }

  /// Si ya no estáis juntos, su equipo se va con él y vuelve el tuyo de antes.
  void revisarLaEsquinaDelMaestro() {
    if (currentCorner.clave != kEsquinaDelMaestro || conElMaestro) return;
    currentCorner = esquinaGuardada(consecuencias.deQue[_kEsquinaDeAntes], null);
    if (currentCorner.clave == kEsquinaDelMaestro) currentCorner = availableCorners.first;
  }

  _Escena _maestro(Historia h, String el) => RandomEvent(
        'El maestro pone una condición',
        'Una leyenda del deporte quiere entrenarte. No coge a nadie desde hace diez años.\n'
            '«Vienes sin nadie. Ni $el, ni tu gente, ni tus costumbres.»',
        'Dejarlo todo e ir',
        'Decir que tu gente va contigo',
        (_) {
          final String antesDelMaestro = currentCorner.clave;
          for (final (n, _) in miEquipo) {
            quitarDelEquipo(n);
          }
          seVaMedioGimnasio(24);
          final bool bueno = _suerte(58);
          final Tecnico nuevo = llegaUnEntrenador(ensena: bueno ? 20 : 4, fama: 40, plus: _pago(0.03, 300, 6000), bien: false);
          _esDe(h, nuevo.nombre);
          consecuencias.deQue[_kEsquinaDeAntes] = antesDelMaestro;
          currentCorner = esquinaDelMaestro;
          cambiarElRitmo(bueno ? 20 : -4, 14, _kMaestro, secreta: true);
          if (!bueno) pesarCadaMes(-3, 14, _kMaestro);
          gestoAnte(Mirada.entrenadores, -8);
          gestoAnte(Mirada.gimnasio, -9);
          asi(Rasgo.ambicion, 8);
          _sigue(h, 85, 35, {'fue': 0, 'v': bueno ? 1 : 0});
          return _y([
            '$el te devuelve la libreta con tus notas. No falta ni una hoja.',
            'Tu esquina y medio gimnasio se quedan atrás.',
            'Desde hoy te entrena ${nuevo.nombre}.',
            'Su equipo será tu esquina: ${enDolares(esquinaDelMaestro.costPerFight)} por pelea.',
            _deja(this, moral: -10, techo: 1, porque: 'Ir con una leyenda'),
          ]);
        },
        (_) {
          cambiarLealtad(el, 25);
          for (final (n, _) in miEquipo) {
            cambiarLealtad(n, 15);
          }
          gestoAnte(Mirada.gimnasio, 9);
          asi(Rasgo.lealtad, 7);
          _gesto(h, TipoDeHecho.respeto);
          _sigue(h, 100, 40, {'fue': 1});
          return 'Cuelga sin despedirse. $el se entera por otro y no te dice nada en una semana.\n${_deja(this, moral: 9)}';
        },
      );

  _Escena _maestroDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      if (entrenadorPrincipal?.nombre != el) return _cerrar(h);
      return RandomEvent(
        'Lo que $el sabía de ti',
        '$el te enseña una caja. Dentro hay una cinta de cada una de tus peleas, con notas.\n«Le dijiste que no al mejor. Tendré que parecerme.»',
        'Verlas todas con él',
        'Decirle que no hace falta',
        (_) {
          cambiarLealtad(el, 10);
          acabarHistoria(h, Desenlace.amistad);
          return 'Tres noches. En la cinta doce encuentra lo que llevabas años buscando.\n${_deja(this, iq: 2, fatiga: 6, ritmo: 12, meses: 6, porque: 'Quien se sabe tu carrera entera')}';
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Guarda la caja. Al día siguiente ha apuntado también esta conversación.\n${_deja(this, moral: 6)}';
        },
      );
    }
    final String quien = consecuencias.deQue[h.tipo.name] ?? '';
    if (entrenadorPrincipal?.nombre != quien) {
      dejarDeNotar(_kMaestro);
      dejarDePesar(_kMaestro);
      return _cerrar(h);
    }
    destapar(_kMaestro);
    if (v) {
      return RandomEvent(
        'Un año de una sola palabra',
        '$quien solo ha dicho «otra vez» desde que llegaste.\nHoy ha dicho «bien» y se ha ido a casa.',
        'Seguir mañana a la misma hora',
        'Celebrarlo con los que quedan',
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Otra vez.\n${_deja(this, disciplina: 3, techo: 1, porque: 'Un «bien» del maestro')}';
        },
        (_) {
          gestoAnte(Mirada.gimnasio, 7);
          acabarHistoria(h, Desenlace.respeto);
          return 'Sois cuatro en una mesa de diez. Brindáis por una palabra.\n${_deja(this, moral: 10)}';
        },
      );
    }
    final int paga = _pago(0.1, 800, 30000);
    return RandomEvent(
      'La leyenda vive de serlo',
      '$quien decide lo que comes, con quién hablas y en qué gastas.\nDe pelear habla poco. Ayer te pidió ${enDolares(paga)} para «la causa».',
      'Pagar y callar',
      'Marcharte',
      (_) {
        acabarHistoria(h, Desenlace.distancia);
        return 'Hay más alumnos pagando. Ninguno pelea ya.\n${_deja(this, dinero: -paga, moral: -9, techo: -1, porque: 'Creer en una leyenda')}';
      },
      (_) {
        dejarDeNotar(_kMaestro);
        dejarDePesar(_kMaestro);
        dejasATuEntrenador();
        asi(Rasgo.autoconfianza, 6);
        acabarHistoria(h, Desenlace.pasado);
        return 'Nadie te sigue hasta la puerta. $el tampoco cogerá el teléfono en un tiempo.\nTu esquina se queda vacía: toca buscar a otro.\n${_deja(this, moral: 6)}';
      },
    );
  }

  // ── EL CONTRATO DE TU VIDA ────────────────────────────────────────────────

  _Escena _tuVida(Historia h, String el) {
    final League? l = _ligaMuyGrande();
    if (l == null || !_puedesFirmar) return _cerrar(h);
    _esDe(h, l.acronym);
    final int bolsa = redondeaOferta(l.basePurse * 1.15);
    return RandomEvent(
      'Todavía no te toca',
      '${l.name} te ofrece cuatro peleas a ${enDolares(bolsa)} cada una.\nHoy, cualquiera de sus veinte primeros te ganaría.\n$el te pide que lo pienses despacio.',
      'Firmar',
      'Seguir creciendo aquí',
      (_) {
        firmarCon(l, peleas: 4, bolsa: bolsa);
        asi(Rasgo.ambicion, 6);
        ponerHito(TipoHito.vida, 'Firmas con ${l.name}');
        _sigueTrasPelear(h, {'fue': 0});
        h.toca = currentAbsWeek + 20;
        return 'Firmas tan deprisa que rompes el papel. Desde hoy peleas en ${l.name}.\n${_deja(this, moral: 10, techo: 1, porque: 'Pelear donde no te tocaba todavía')}';
      },
      (_) {
        cerrarseLaPuertaDe(l, 200);
        asi(Rasgo.paciencia, 7);
        _sigue(h, 130, 40, {'fue': 1, 'v': _suerte(45) ? 1 : 0});
        return '«Tú mismo», dicen, y llaman al siguiente de la lista.\n${_deja(this, moral: -2, promotora: 8, ritmo: 12, meses: 7, porque: 'Crecer sin prisa')}';
      },
    );
  }

  _Escena _tuVidaDespues(Historia h, String el, int via, bool v) {
    final League? l = _laLiga(h);
    if (l == null) return _cerrar(h);
    if (via == 0) {
      if (currentLeague?.acronym != l.acronym) return _cerrar(h);
      if (currentFighter.history.length <= (h.datos['p'] ?? 0)) return _espera(h, 8);
      final bool gano = currentFighter.history.first.result == 'W';
      return gano
          ? RandomEvent(
              'No te esperaban',
              'Primera noche en ${l.name} y primera victoria.\nEn el pasillo, un campeón te aguanta la puerta.',
              'Pedir a alguien del ranking',
              'Pedir otra parecida',
              (_) {
                asi(Rasgo.ambicion, 5);
                acabarHistoria(h, Desenlace.respeto);
                return 'Se miran entre ellos y apuntan algo.\n${_deja(this, promotora: 9, seguidores: 9000)}';
              },
              (_) {
                asi(Rasgo.prudencia, 5);
                acabarHistoria(h, Desenlace.respeto);
                return 'Te dicen que aquí parecidas no hay.\n${_deja(this, moral: 6, ritmo: 10, meses: 5, porque: 'Aprender dónde estás')}';
              },
            )
          : RandomEvent(
              'Aquí pegan de otra manera',
              'Tu primera noche en ${l.name} acaba mal.\n$el te sujeta la bolsa de hielo. No dice «te lo dije», pero se le nota.',
              'Pedir tiempo para prepararte',
              'Pelear otra vez cuanto antes',
              (_) {
                enfriarLasOfertas(70);
                acabarHistoria(h, Desenlace.pasado);
                return 'Cinco meses sin que suene el teléfono. Entrenas como si fuera a sonar mañana.\n${_deja(this, promotora: -6, ritmo: 18, meses: 7, porque: 'Aprender de una paliza')}';
              },
              (_) {
                acabarHistoria(h, Desenlace.pasado);
                return _y(['La promotora lo agradece. Tu cuerpo, no.', pelearPeor(2, 5, 'Volver demasiado pronto'), _deja(this, promotora: 12, fatiga: 12)]);
              },
            );
    }
    if (!_puedesFirmar || !ligaActiva(l) || currentLeague?.acronym == l.acronym) return _espera(h, 10);
    if (v) {
      final int bolsa = redondeaOferta(l.basePurse * 1.25);
      return RandomEvent(
        'Vuelven a llamar',
        '${l.name} no se ha olvidado. Ahora son ${enDolares(bolsa)} por pelea.\nY ahora sí podrías ganar alguna.',
        'Firmar',
        'Esta es tu casa',
        (_) {
          firmarCon(l, peleas: 3, bolsa: bolsa);
          ponerHito(TipoHito.vida, 'Firmas con ${l.name}');
          acabarHistoria(h, Desenlace.respeto);
          return 'Lo lees entero antes de firmar. Desde hoy peleas en ${l.name}.\n${_deja(this, moral: 12)}';
        },
        (_) {
          cerrarseLaPuertaDe(l, 540);
          gestoAnte(Mirada.aficion, 7);
          acabarHistoria(h, Desenlace.pasado);
          return 'No habrá tercera. Tu público canta tu nombre un minuto más de lo normal.\n${_deja(this, moral: 6, promotora: 15)}';
        },
      );
    }
    return RandomEvent(
      'El que firmó en tu lugar',
      'Ha perdido las dos primeras y ha ganado la tercera.\nEn ${l.name} ya nadie se acuerda de tu nombre.',
      'Llamarles tú',
      'No darle más vueltas',
      (_) {
        asi(Rasgo.humildad, 4);
        if (_suerte(38)) {
          firmarCon(l, peleas: 2, bolsa: redondeaOferta(l.basePurse * 0.75));
          acabarHistoria(h, Desenlace.respeto);
          return 'Dos peleas y menos dinero. Lo coges. Desde hoy peleas en ${l.name}.\n${_deja(this, moral: 5)}';
        }
        acabarHistoria(h, Desenlace.pasado);
        return 'Te dejan en espera, con música. Al cuarto de hora cuelgas.\n${_deja(this, moral: -8)}';
      },
      (_) {
        acabarHistoria(h, Desenlace.pasado);
        return 'Vuelves al saco. El saco nunca te ha dejado en espera.\n${_deja(this, disciplina: 2)}';
      },
    );
  }

  // ── EL INVICTO ────────────────────────────────────────────────────────────

  _Escena _invicto(Historia h, Fighter f) {
    if (!_puedesPelear) return _cerrar(h);
    return RandomEvent(
      'Nadie quiere pelear con él',
      '${f.name} va ${f.wins}-0. Cuatro han dicho que no antes que tú.\nLa promotora paga un 40 % más a quien se atreva.',
      'Decir que sí',
      'Ser el quinto que dice que no',
      (_) {
        firmarPelea(f, avances: 24, por: 1.4);
        gestoAnte(Mirada.promotores, 7);
        gestoAnte(Mirada.aficion, 6);
        asi(Rasgo.autoconfianza, 6);
        _sigueTrasPelear(h, {'fue': 0});
        return 'Al otro lado del teléfono se hace un silencio. «¿Seguro?» Firmado.\n${_deja(this, promotora: 14, seguidores: 6000)}';
      },
      (_) {
        gestoAnte(Mirada.promotores, -8);
        asi(Rasgo.prudencia, 6);
        enfriarLasOfertas(22);
        _sigue(h, 90, 40, {'fue': 1});
        return 'Lo entienden, dicen. Tardarán en volver a llamarte.\n${_deja(this, promotora: -11, moral: -3)}';
      },
    );
  }

  _Escena _invictoDespues(Historia h, Fighter f, int via) {
    final String el = f.name;
    if (via == 0) {
      return _trasPelear(h, (gano, r) {
        if (r.opponentName != el) {
          return RandomEvent('La pelea que no fue', 'Al final no hubo pelea con $el. Otro se llevó el golpe.', 'Volver a pedirla', 'Olvidarse', (_) {
            prometerPelea(el);
            acabarHistoria(h, Desenlace.pasado);
            return 'La promotora toma nota.\n${_deja(this, promotora: 4)}';
          }, (_) {
            acabarHistoria(h, Desenlace.pasado);
            return 'Habrá más invictos.\n${_deja(this, moral: 2)}';
          });
        }
        return gano
            ? RandomEvent(
                'Le quitaste el cero',
                'Nadie había ganado a $el. Está sentado en el vestuario, mirando sus manos.\nTodo el deporte habla de ti.',
                'Entrar a decirle algo',
                'Subir al escenario',
                (_) {
                  _gesto(h, TipoDeHecho.respeto);
                  gestoAnte(Mirada.aficion, 7);
                  acabarHistoria(h, Desenlace.respeto);
                  return '«Mañana duele menos.» Asiente sin levantar la cabeza.\n${_deja(this, moral: 8, seguidores: _fans(0.08), techo: 1, porque: 'Ganar a quien nadie ganaba')}';
                },
                (_) {
                  calentar(el, 18);
                  acabarHistoria(h, Desenlace.reavivada);
                  return 'Gritas tu nombre. $el lo oye desde el vestuario.\n${_deja(this, moral: 12, seguidores: _fans(0.2))}';
                },
              )
            : RandomEvent(
                'Nadie te lo echa en cara',
                'Eres uno más en la lista de $el. Pero fuiste tú quien dijo que sí.\nLa promotora te invita a cenar.',
                'Pedir otra igual de dura',
                'Pedir algo más tranquilo',
                (_) {
                  gestoAnte(Mirada.promotores, 6);
                  acabarHistoria(h, Desenlace.respeto);
                  return 'Se ríen. Luego ven que va en serio.\n${_deja(this, promotora: 12, moral: 3)}';
                },
                (_) {
                  acabarHistoria(h, Desenlace.pasado);
                  return 'Te la buscarán. Te la has ganado.\n${_deja(this, moral: 6, ritmo: 9, meses: 5, porque: 'Aprender del invicto')}';
                },
              );
      });
    }
    final bool puede = _puedesPelear && f.rank != 0 && _ligaDe(f)?.acronym == currentLeague?.acronym && f.weightClass == currentFighter.weightClass;
    return RandomEvent(
      '$el sigue ganando',
      'Los que dijeron que no salen en un vídeo, uno detrás de otro.\nTú eres el quinto. Sales comiendo.',
      puede ? 'Decir que ahora sí' : 'Subir tu propio vídeo',
      'Reírte con el vídeo',
      (_) {
        if (puede) firmarPelea(f, avances: 22, por: 1.1);
        gestoAnte(Mirada.aficion, 5);
        acabarHistoria(h, Desenlace.reavivada);
        return _y([puede ? 'Firmado. Esta vez sin el 40 %.' : 'Cinco segundos: tú, un saco y su foto.', _deja(this, seguidores: 5000, moral: 4)]);
      },
      (_) {
        asi(Rasgo.humildad, 5);
        acabarHistoria(h, Desenlace.pasado);
        return 'Lo compartes tú antes que nadie. Se les quitan las ganas.\n${_deja(this, seguidores: 2000)}';
      },
    );
  }

  // ── EL RIVAL FÁCIL ────────────────────────────────────────────────────────

  /// Vale menos que tú en todo menos en lo que peor llevas.
  bool _teContrarresta(Fighter x) {
    final f = currentFighter;
    return x.grappling >= f.takedownDefense + 5 || x.submissions >= f.grappling + 5 || (x.striking >= f.striking + 3 && x.power >= f.chin);
  }

  _Escena _facil(Historia h, Fighter f) {
    if (!_puedesPelear) return _cerrar(h);
    return RandomEvent(
      'Dinero fácil',
      'Te ofrecen a ${f.name}: ${f.wins}-${f.losses} y pocas luces en los vídeos que te mandan.\n'
          'Son tres vídeos. Los tres los ha elegido su equipo.',
      'Firmar ya',
      'Pedir más vídeos',
      (_) {
        firmarPelea(f, avances: 18, por: 1.15);
        asi(Rasgo.autoconfianza, 4);
        _sigue(h, 8, 3, {'fue': 0, 'p': currentFighter.history.length});
        return 'Ni lo consultas. La pelea está firmada.\n${_deja(this, moral: 6, promotora: 7)}';
      },
      (_) {
        asi(Rasgo.prudencia, 5);
        _sigue(h, 6, 3, {'fue': 1, 'p': currentFighter.history.length});
        return 'Tardan en mandarlos. Eso ya es una respuesta.\n${_deja(this, promotora: -3)}';
      },
    );
  }

  _Escena _facilDespues(Historia h, String el, int via) {
    final Fighter? f = persona(h.quien);
    if (f == null) return _cerrar(h);
    final yo = currentFighter;
    final String que = f.grappling >= yo.takedownDefense + 5
        ? 'derribar a quien no espera que le derriben'
        : f.submissions >= yo.grappling + 5
            ? 'acabar las peleas en el suelo'
            : 'contragolpear a los que van hacia delante';
    if (via == 0) {
      if (scheduledFight?.opponent.name != el) return _cerrar(h);
      return RandomEvent(
        'El cuarto vídeo',
        'Alguien te manda otro vídeo de $el. Uno que no te habían enseñado.\nEs muy bueno en una sola cosa: $que. Justo lo que peor llevas.',
        'Cambiar todo el plan',
        'Seguir con lo tuyo',
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return 'Tiras el plan a la papelera. Quedan pocas semanas y muchas horas.\n${_deja(this, iq: 1, fatiga: 16, moral: -4)}';
        },
        (_) {
          asi(Rasgo.ego, 4);
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Que se preocupe quien pelea contigo.', pelearPeor(2, 2, 'No haberte preparado para él'), _deja(this, moral: 5)]);
        },
      );
    }
    final bool puede = _puedesPelear && f.rank != 0 && f.weightClass == yo.weightClass && _ligaDe(f)?.acronym == currentLeague?.acronym;
    if (!puede) return _cerrar(h);
    return RandomEvent(
      'Los otros seis vídeos',
      'Han llegado. $el parece poca cosa hasta que hace lo suyo: $que.\nEs justo lo que peor llevas. La oferta sigue en la mesa.',
      'Firmar sabiendo lo que hay',
      'Decir que no',
      (_) {
        firmarPelea(f, avances: 24);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Firmado, y con seis vídeos en la mochila.', cambiarElRitmo(18, 4, 'Prepararte para un solo rival', area: 'defense'), _deja(this, promotora: 5)]);
      },
      (_) {
        enfriarLasOfertas(16);
        gestoAnte(Mirada.promotores, -4);
        acabarHistoria(h, Desenlace.pasado);
        return 'Dicen que le tienes miedo a uno que no conoce nadie.\n${_deja(this, promotora: -7)}';
      },
    );
  }

  // ── EL PESO ───────────────────────────────────────────────────────────────

  static const String _kSecarte = 'Secarte antes de cada pelea';

  _Escena _peso(Historia h, String el) {
    if (motivoParaNoCambiar(1) != null) return _cerrar(h);
    final bool baja = motivoParaNoCambiar(-1) == null && cuerpoEn(categoriaVecina(currentFighter.weightClass, -1)!).grado.index < 4;
    return RandomEvent(
      'La báscula te está ganando',
      'Llevas días sin beber y aún sobran dos kilos.\n$el te sujeta en la sauna para que no te caigas.\n«Esto no puede seguir así.»',
      'Subir de categoría',
      'Seguir donde estás',
      (_) {
        cambiarDeCategoria(1);
        asi(Rasgo.prudencia, 5);
        _sigue(h, 70, 30, {'fue': 0});
        return 'Esa noche cenas. Desde hoy peleas una categoría por encima, contra gente más grande que tú.\n${_deja(this, moral: 10, fatiga: -10)}';
      },
      (_) {
        asi(Rasgo.perseverancia, 4);
        _sigue(h, 60, 30, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
        return _y(['Mañana, más capas y menos agua. Das el peso por cien gramos.', pelearPeor(2, 10, _kSecarte), _deja(this, disciplina: 2, fatiga: 10, moral: -4)]);
      },
      optionC: baja ? 'Bajar otra categoría' : null,
      onOptionC: !baja
          ? null
          : (_) {
              cambiarDeCategoria(-1);
              asi(Rasgo.disciplina, 7);
              _sigue(h, 70, 30, {'fue': 2});
              return _y([
                'Todos te miran raro. Desde hoy peleas una categoría por debajo, contra gente más pequeña.',
                pelearPeor(3, 8, _kSecarte),
                _deja(this, kilos: -4, moral: -9, cardio: -2, disciplina: 3),
              ]);
            },
    );
  }

  _Escena _pesoDespues(Historia h, String el, int via, bool v) {
    if (via == 0) {
      return RandomEvent(
        'Aquí pesan todos más',
        'En los agarres te mueven como a una puerta.\nEres más rápido que cualquiera de ellos. De momento.',
        'Ganar cuerpo',
        'Vivir de la velocidad',
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Cinco comidas al día. $el te prepara la sexta.', cambiarElRitmo(25, 8, 'Hacerte a tu nuevo peso', area: 'fisico'), _deja(this, kilos: 4, potencia: 1, cardio: -1)]);
        },
        (_) {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Que te cojan, si pueden.', cambiarElRitmo(18, 8, 'Vivir de la velocidad', area: 'striking'), _deja(this, cardio: 1)]);
        },
      );
    }
    if (via == 1) {
      if (!v) {
        return RandomEvent(
          'Le coges el truco',
          'Has aprendido a bajar poco a poco. Esta vez no ha hecho falta que te sujete nadie.\n$el sigue sin estar tranquilo.',
          'Escuchar a $el',
          'Decirle que está todo controlado',
          (_) {
            dejarDePelearPeor(_kSecarte);
            acabarHistoria(h, Desenlace.respeto);
            return 'Un kilo menos de músculo inútil. El corte ya no te quita la noche.\n${_deja(this, kilos: -2, disciplina: 1)}';
          },
          (_) {
            asi(Rasgo.ego, 4);
            acabarHistoria(h, Desenlace.pasado);
            return 'Eso dicen todos hasta que se caen.\n${_deja(this, moral: 5)}';
          },
        );
      }
      final bool puede = motivoParaNoCambiar(1) == null;
      return RandomEvent(
        'Te despiertas en una camilla',
        'Lo último que recuerdas es la sauna. El médico habla de riñones.\n$el ha llamado a la ambulancia.',
        puede ? 'Subir de categoría, por fin' : 'Contárselo a la promotora',
        'Que no se entere nadie',
        (_) {
          dejarDePelearPeor(_kSecarte);
          injuredWeeks = max(injuredWeeks, 12);
          final String cae = _anulaSiNoLlegas();
          if (puede && scheduledFight == null) cambiarDeCategoria(1);
          acabarHistoria(h, Desenlace.amistad);
          return _y([
            puede && scheduledFight == null ? 'Un mes de reposo y una categoría más arriba.' : 'Un mes de reposo. La promotora agradece que lo cuentes.',
            cae,
            _deja(this, moral: 4, cardio: -1),
          ]);
        },
        (_) {
          injuredWeeks = max(injuredWeeks, 5);
          acabarHistoria(h, Desenlace.pasado);
          return _y([
            '$el no te habla en dos semanas. Los riñones, tampoco.',
            _anulaSiNoLlegas(),
            _deja(this, moral: -6, techo: -2, cardio: -2, porque: 'Lo que te dejó aquella sauna'),
          ]);
        },
      );
    }
    return RandomEvent(
      'El más grande de los pequeños',
      'En esta categoría empujas y se apartan.\nEl problema es llegar: cada pesaje te quita una semana de vida.',
      'Seguir aquí',
      'Decir que no puedes más',
      (_) {
        acabarHistoria(h, Desenlace.respeto);
        return 'La dieta ya no se acaba nunca.\n${_deja(this, disciplina: 2, potencia: 1, moral: -6)}';
      },
      (_) {
        // Deshacer lo hecho: a tu categoría de antes siempre se puede volver.
        final bool sube = scheduledFight == null && motivoParaNoCambiar(1, obligada: true) == null;
        if (sube) cambiarDeCategoria(1, obligada: true);
        dejarDePelearPeor(_kSecarte);
        acabarHistoria(h, Desenlace.pasado);
        return '${sube ? 'Vuelves a tu categoría de siempre.' : 'Te lo permiten: en la próxima, con margen.'}\n${_deja(this, kilos: 3, moral: 9)}';
      },
    );
  }

  // ── EL TÍTULO, CON LA RODILLA ROTA ────────────────────────────────────────

  static const String _kRodilla = 'Pelear con la rodilla rota';

  _Escena _tituloRoto(Historia h, String el) {
    final ScheduledFight? sf = scheduledFight;
    if (sf == null || sf.opponent.rank != 0) return _cerrar(h);
    final String campeon = sf.opponent.name;
    return RandomEvent(
      'Un crujido a días del título',
      'La rodilla ha hecho un ruido que ha oído todo el gimnasio.\n'
          'Quedan ${weeksUntilFight() * 2} días para pelear por el cinturón contra $campeon.\n$el cierra la puerta. «Aquí no ha pasado nada, ¿no?»',
      'Pelear como sea',
      'Decirlo y aplazarla',
      (_) {
        asi(Rasgo.impulsividad, 5);
        final bool grave = _suerte(55);
        _sigueTrasPelear(h, {'fue': 0, 'v': grave ? 1 : 0});
        return _y(['Hielo, vendas y una mentira para la prensa.', pelearPeor(4, 3, _kRodilla), _deja(this, moral: -3, fatiga: 6)]);
      },
      (_) {
        seCaeTuPelea('Otro aspirante ocupa su sitio.');
        injuredWeeks = max(injuredWeeks, 24);
        final int? puesto = bajarPuestos(2);
        asi(Rasgo.prudencia, 6);
        _sigue(h, 34, 12, {'fue': 1});
        return _y([
          'El cinturón se lo juega otro. Tú miras la rodilla.',
          'Casi dos meses de baja.',
          if (puesto != null) 'Bajas al puesto $puesto.',
          _deja(this, moral: -10, promotora: -4),
        ]);
      },
    );
  }

  _Escena _tituloRotoDespues(Historia h, String el, int via, bool v) {
    if (via == 0) {
      return _trasPelear(h, (gano, r) {
        dejarDePelearPeor(_kRodilla);
        if (!v) {
          return RandomEvent(
            gano ? 'Campeón con una pierna' : 'Te faltó una pierna',
            gano ? 'La resonancia sale limpia. El cinturón pesa más que la rodilla.\n$el llora en el baño.' : 'La resonancia sale limpia. No hay excusa, y eso duele más.\n$el no sabe qué decir.',
            'Contar lo de la rodilla',
            'Llevártelo a la tumba',
            (_) {
              gestoAnte(Mirada.aficion, gano ? 9 : 4);
              gestoAnte(Mirada.promotores, -5);
              acabarHistoria(h, Desenlace.respeto);
              return gano
                  ? 'La historia da la vuelta al mundo. La comisión te manda una carta.\n${_deja(this, seguidores: _fans(0.12))}'
                  : 'Unos te creen. Otros dicen que siempre hay una rodilla.\n${_deja(this, seguidores: 3000, moral: -3)}';
            },
            (_) {
              asi(Rasgo.profesionalidad, 6);
              acabarHistoria(h, Desenlace.amistad);
              return 'Lo sabéis dos. Con dos basta.\n${_deja(this, moral: 6, disciplina: 1)}';
            },
          );
        }
        final int coste = _pago(0.15, 3000, 40000);
        return RandomEvent(
          'Lo que quedaba de la rodilla',
          '${gano ? 'Tienes el cinturón.' : 'Ni cinturón ni rodilla.'}\nEl médico señala la pantalla y no encuentra el ligamento.',
          'Operarte: ${enDolares(coste)} y tres meses',
          'Pelear con lo que queda',
          (_) {
            injuredWeeks = max(injuredWeeks, 45);
            acabarHistoria(h, Desenlace.pasado);
            return _y(['Vuelves a aprender a bajar escaleras.', _anulaSiNoLlegas(), _deja(this, dinero: -coste, moral: -4)]);
          },
          (_) {
            currentFighter.chronicInjuries.add(ChronicInjury(InjuryLocation.rodilla, InjurySeverity.moderada));
            acabarHistoria(h, Desenlace.pasado);
            return 'Te sostiene casi siempre. Esa lesión se queda contigo.\n${_deja(this, techo: -1, cardio: -2, porque: 'Una rodilla que no volvió')}';
          },
        );
      });
    }
    final Fighter? campeon = [
      if (currentLeague != null)
        for (final x in getLeagueRanking(currentLeague!))
          if (x.rank == 0 && x.weightClass == currentFighter.weightClass && x.name != currentFighter.name) delMundo(x.name),
    ].whereType<Fighter>().firstOrNull;
    if (campeon == null || currentFighter.rank == 0) return _cerrar(h);
    final bool puede = _puedesPelear && currentFighter.rank <= 8;
    return RandomEvent(
      'Tu sitio ya es de otro',
      'La rodilla vuelve a doblar. El cinturón lo tiene ${campeon.name}.\nEn la promotora dicen que ahora hay cola.',
      puede ? 'Exigir la pelea que era tuya' : 'Pedir que no te olviden',
      'Volver a la cola',
      (_) {
        if (puede && _suerte(45)) {
          firmarPelea(campeon, avances: 26);
          acabarHistoria(h, Desenlace.reavivada);
          return 'Tres llamadas y un portazo. Funciona: tienes tu pelea por el cinturón.\n${_deja(this, promotora: -8, moral: 14)}';
        }
        acabarHistoria(h, Desenlace.pasado);
        return 'Te dan una palmada y un café. La pelea, no.\n${_deja(this, promotora: -6, moral: -5)}';
      },
      (_) {
        asi(Rasgo.paciencia, 6);
        acabarHistoria(h, Desenlace.respeto);
        return 'Nadie te regaló el primer turno. El segundo tampoco.\n${_deja(this, promotora: 9, ritmo: 13, meses: 6, porque: 'Volver a ganarte el sitio')}';
      },
    );
  }

  // ── AL OTRO LADO DEL MUNDO ────────────────────────────────────────────────

  _Escena _continente(Historia h, String el) {
    final League? l = _ligaDeAsia();
    if (l == null || !_puedesFirmar) return _cerrar(h);
    _esDe(h, l.acronym);
    final int bolsa = redondeaOferta(max(l.basePurse, currentContractPurse) * 1.5);
    final String quien = agentContract == null ? el : currentAgent.name;
    return RandomEvent(
      'Te quieren en Asia',
      '${l.name} paga ${enDolares(bolsa)} por pelea, y son cuatro.\nEmpezarías de cero en su ranking y aquí dejarían de verte.\n'
          '$quien dice que es una oportunidad única. El contrato tiene cuarenta páginas y ninguna está en tu idioma.',
      'Firmar',
      'Quedarte cerca de los tuyos',
      (_) {
        firmarCon(l, peleas: 4, bolsa: bolsa);
        ponerHito(TipoHito.vida, 'Firmas con ${l.name}');
        gestoAnte(Mirada.aficion, -4);
        _sigue(h, 90, 40, {'fue': 0, 'v': _suerte(50) ? 1 : 0});
        return 'Firmas en cuarenta sitios. Desde hoy peleas en ${l.name}.\n${_deja(this, seguidores: -_fans(0.08), moral: 5)}';
      },
      (_) {
        cerrarseLaPuertaDe(l, 360);
        gestoAnte(Mirada.aficion, 5);
        _sigue(h, 90, 40, {'fue': 1});
        return 'Contestan con una carta muy educada. No volverán a escribir en mucho tiempo.\n${_deja(this, moral: 4, promotora: 8)}';
      },
    );
  }

  _Escena _continenteDespues(Historia h, String el, int via, bool v) {
    final League? l = _laLiga(h);
    if (l == null) return _cerrar(h);
    if (via == 1) {
      return RandomEvent(
        'Un estadio lleno, sin ti',
        'Ves la velada de ${l.name} a las seis de la mañana.\nCuarenta mil personas en silencio y luego un estallido. $el se ha dormido.',
        'Aprender de cómo pelean allí',
        'Apagar la tele',
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Rellenas media libreta. Allí nadie da un paso atrás.\n${_deja(this, iq: 1, fatiga: 3)}';
        },
        (_) {
          acabarHistoria(h, Desenlace.pasado);
          return 'Te vas a correr. Amanece por donde está ese estadio.\n${_deja(this, disciplina: 1, moral: -1)}';
        },
      );
    }
    if (currentLeague?.acronym != l.acronym) return _cerrar(h);
    if (v) {
      final int alMes = _pago(0.03, 400, 12000);
      return RandomEvent(
        'Tu cara en una máquina de refrescos',
        'En la ciudad donde peleas te paran por la calle.\nUna marca de allí quiere tu cara en todas sus máquinas: ${enDolares(alMes)} al mes.',
        _cabeOtraMarca ? 'Poner la cara' : 'Hacerte fotos con todos',
        'Decir que solo has venido a pelear',
        (_) {
          final bool firma = _cabeOtraMarca;
          if (firma) firmarMarca('Kaze Drinks', 'Refrescos japoneses.', alMes, 12);
          gestoAnte(Mirada.comercial, 5);
          acabarHistoria(h, Desenlace.respeto);
          return 'Sales con un pulgar arriba y los ojos cerrados. A ellos les encanta.\n${_deja(this, seguidores: _fans(0.15), moral: 5)}';
        },
        (_) {
          gestoAnte(Mirada.deportiva, 6);
          acabarHistoria(h, Desenlace.respeto);
          return 'Allí eso se respeta más que un cinturón. Te hacen una reverencia larga.\n${_deja(this, disciplina: 2, promotora: 10)}';
        },
      );
    }
    final int alMes = _pago(0.05, 300, 15000);
    return RandomEvent(
      'La página treinta y dos',
      'Por fin la has traducido: los viajes, el hotel y el médico los pagas tú.\nSon ${enDolares(alMes)} al mes. Nadie te lo dijo.',
      'Pagar y cumplir',
      'Negarte a pagar',
      (_) {
        pagarCadaMes('La letra pequeña de Asia', -alMes, 12);
        asi(Rasgo.responsabilidad, 5);
        acabarHistoria(h, Desenlace.pasado);
        return 'La próxima vez leerás antes. Esta se paga durante un año.\n${_deja(this, promotora: 8, moral: -6)}';
      },
      (_) {
        acabarHistoria(h, Desenlace.distancia);
        if (_suerte(50)) {
          teRompenElContrato('${l.name} rompe el contrato con ${currentFighter.name}.');
          return 'No discuten: rompen el contrato y te quedas sin promotora.\n${_deja(this, moral: -8)}';
        }
        return 'Tres semanas de correos. Al final lo borran a mano, con mucha educación.\n${_deja(this, promotora: -14, moral: 7)}';
      },
    );
  }

  // ── EL ÚLTIMO TREN ────────────────────────────────────────────────────────

  _Escena _tren(Historia h, String el) {
    final League? l = _laGrande();
    if (l == null || !_puedesFirmar) return _cerrar(h);
    _esDe(h, l.acronym);
    return RandomEvent(
      'Llama la grande',
      '${l.name} necesita a alguien en veinte días. Si dices que sí, tienes contrato.\n$el niega con la cabeza: «Ahora no. En un año, sí».\nNadie sabe si en un año volverán a llamar.',
      'Subirte al tren',
      'Hacer caso a $el',
      (_) {
        firmarCon(l, peleas: 2, bolsa: l.basePurse);
        final List<Fighter> gente = [
          for (final x in getLeagueRanking(l))
            if (x.rank != 0 && x.weightClass == currentFighter.weightClass && x.name != currentFighter.name)
              if (delMundo(x.name) case final Fighter y) y,
        ]..sort((a, b) => a.mediaGeneral.compareTo(b.mediaGeneral));
        if (gente.isNotEmpty) firmarPelea(gente[gente.length ~/ 3], avances: 10, pocoAviso: true);
        cambiarLealtad(el, -12);
        asi(Rasgo.impulsividad, 6);
        ponerHito(TipoHito.vida, 'Firmas con ${l.name}');
        _sigueTrasPelear(h, {'fue': 0});
        return _y([
          'Desde hoy peleas en ${l.name}. $el ya está haciendo la bolsa.',
          if (scheduledFight != null) 'Veinte días para preparar a ${scheduledFight!.opponent.name}.',
          _deja(this, moral: 12, fatiga: 6),
        ]);
      },
      (_) {
        final bool vuelven = _suerte(50);
        cerrarseLaPuertaDe(l, vuelven ? 200 : 540);
        cambiarLealtad(el, 14);
        asi(Rasgo.paciencia, 7);
        _sigue(h, 170, 40, {'fue': 1, 'v': vuelven ? 1 : 0});
        return 'Cuelgas. Te tiemblan las manos hasta la noche.\n${_deja(this, moral: -5, ritmo: 16, meses: 10, porque: 'Prepararte para cuando vuelvan a llamar')}';
      },
    );
  }

  _Escena _trenDespues(Historia h, String el, int via, bool v) {
    final League? l = _laLiga(h);
    if (l == null) return _cerrar(h);
    if (via == 0) {
      return _trasPelear(
        h,
        (gano, r) => gano
            ? RandomEvent(
                'El tren no ha descarrilado',
                'Veinte días de preparación y una victoria en ${l.name}.\n$el te enseña el vídeo: nueve errores en el primer asalto.',
                'Corregir los nueve',
                'Disfrutarlo una semana',
                (_) {
                  if (entrenadorPrincipal?.nombre == el) cambiarLealtad(el, 14);
                  acabarHistoria(h, Desenlace.respeto);
                  return 'El noveno os lleva un mes.\n${_deja(this, iq: 1, disciplina: 1, fatiga: 6)}';
                },
                (_) {
                  acabarHistoria(h, Desenlace.respeto);
                  return 'Siete días sin poner el despertador.\n${_deja(this, moral: 12, fatiga: -15, seguidores: 9000)}';
                },
              )
            : RandomEvent(
                'Era pronto',
                'La derrota en ${l.name} la ha visto todo el mundo.\nTe queda una pelea para que no te echen.',
                'Decirle a $el que tenía razón',
                'Pedir la siguiente ya',
                (_) {
                  if (entrenadorPrincipal?.nombre == el) cambiarLealtad(el, 18);
                  enfriarLasOfertas(50);
                  acabarHistoria(h, Desenlace.amistad);
                  return '«Tener razón no sirve de nada. Mañana a las siete.»\n${_deja(this, ritmo: 15, meses: 6, porque: 'Preparar la última oportunidad')}';
                },
                (_) {
                  acabarHistoria(h, Desenlace.pasado);
                  return _y(['Les gusta que tengas prisa.', pelearPeor(2, 4, 'Volver demasiado pronto'), _deja(this, promotora: 10)]);
                },
              ),
      );
    }
    if (v) {
      if (!_puedesFirmar || !ligaActiva(l) || currentLeague?.acronym == l.acronym) return _espera(h, 10);
      return RandomEvent(
        'El tren pasa otra vez',
        'Un año después, suena el mismo número. Ahora la pelea es dentro de dos meses.\n$el asiente antes de que preguntes.',
        'Subir a la jaula',
        'Quedarte en el andén',
        (_) {
          firmarCon(l, peleas: 3, bolsa: redondeaOferta(l.basePurse * 1.2));
          ponerHito(TipoHito.vida, 'Firmas con ${l.name}');
          acabarHistoria(h, Desenlace.amistad);
          return 'Desde hoy peleas en ${l.name}, y esta vez con tiempo.\n${_deja(this, moral: 14)}';
        },
        (_) {
          cerrarseLaPuertaDe(l, 900);
          gestoAnte(Mirada.promotores, -5);
          acabarHistoria(h, Desenlace.pasado);
          return 'No habrá un tercero. Aquí todos saben tu nombre.\n${_deja(this, moral: 3, promotora: 12)}';
        },
      );
    }
    return RandomEvent(
      'No ha vuelto a sonar',
      'Ya eres mejor que hace un año. El teléfono no lo sabe.\nEl que cogió tu sitio en ${l.name} va por su tercera victoria.',
      'Reprochárselo a $el',
      'Seguir preparado',
      (_) {
        if (entrenadorPrincipal?.nombre == el) cambiarLealtad(el, -28);
        asi(Rasgo.impulsividad, 5);
        acabarHistoria(h, Desenlace.distancia);
        return '$el no se defiende. Desde ese día habla menos.\n${_deja(this, moral: -5, pegada: 1)}';
      },
      (_) {
        asi(Rasgo.perseverancia, 6);
        acabarHistoria(h, Desenlace.respeto);
        return 'Por si acaso, la bolsa sigue hecha detrás de la puerta.\n${_deja(this, disciplina: 2, techo: 1, porque: 'Estar listo aunque no llamen')}';
      },
    );
  }
}
