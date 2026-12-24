// Decisiones de los tuyos y de tu nombre: la separación y los hijos, lo que se
// calla, lo que se firma. Siguen las reglas de lib/historias_del_oficio.dart:
// ninguna es la buena, lo que dice la frase pasa y casi todas vuelven meses
// después. Cada una, una vez por carrera; las de los hijos, solo si os habéis
// separado (lib/separacion.dart). (test/historias_de_la_vida_test.dart)
part of 'historias_escenas.dart';

typedef _Opcion = (String, String Function());

/// Una decisión de dos o tres salidas.
RandomEvent _elige(String titulo, String texto, _Opcion a, _Opcion b, [_Opcion? c]) => RandomEvent(
      titulo,
      texto.trimRight(),
      a.$1,
      b.$1,
      (_) => a.$2(),
      (_) => b.$2(),
      optionC: c?.$1,
      onOptionC: c == null ? null : (_) => c.$2(),
    );

/// La sanción por el vendaje, y lo que quita la mano cosida.
const String _kSancion = 'La sanción de la comisión';
const String _kInversor = 'La parte del inversor';

extension EscenasDeLaVida on Manager {
  // ── A quién le puede pasar ────────────────────────────────────────────────

  (Fighter?, int, Hecho?)? _candidatoDeLaVida(TipoDeHistoria t) {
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
    final fuera = {for (final i in hijosFueraDeCasa) 'hijo.$i'};

    switch (t) {
      case TipoDeHistoria.losPapeles:
        return !enGananciales || agentContract == null || patrimonioNeto < 150000 ? null : deCasa((c) => c.papel == Papel.pareja);
      case TipoDeHistoria.sinNomina:
        if (vida.estado != EstadoSentimental.casado || vida.regimen != Regimen.separacion) return null;
        return casa.estan.any((c) => c.papel == Papel.hijo && c.edad(year) >= 1 && c.edad(year) <= 10) ? deCasa((c) => c.papel == Papel.pareja) : null;
      case TipoDeHistoria.seMudaCon || TipoDeHistoria.laExEnferma:
        return vida.ex.isEmpty ? null : deCasa((c) => fuera.contains(c.clave) && c.edad(year) <= 15);
      case TipoDeHistoria.elOtro:
        return vida.ex.isEmpty ? null : deCasa((c) => fuera.contains(c.clave) && c.edad(year) >= 4 && c.edad(year) <= 12);
      case TipoDeHistoria.elEmbargo:
        return vida.manutencion == 0 || money >= vida.manutencion * 3 ? null : deCasa((c) => fuera.contains(c.clave));
      case TipoDeHistoria.vivirContigo:
        return vida.ex.isEmpty ? null : deCasa((c) => c.edad(year) >= 12 && vida.custodia[_puesto(c)] == Custodia.conSuMadre && c.edad(year) < 18);
      case TipoDeHistoria.donante:
        return deCasa((c) => c.papel.hermanos && c.edad(year) >= 15);
      case TipoDeHistoria.elSobrino:
        return deCasa((c) => c.papel.hermanos && c.edad(year) >= 28);
      case TipoDeHistoria.tuPadreEnLaEsquina:
        return !normal || semanas < 3 || semanas > 14 || entrenadorPrincipal == null ? null : deCasa((c) => c.papel == Papel.padre && c.salud >= 30);
      case TipoDeHistoria.reposo:
        return vida.bebeEnCamino < 2 ? null : deCasa((c) => c.papel == Papel.pareja);
      case TipoDeHistoria.noLlega:
        if (vida.hijos > 0 || vida.bebeEnCamino > 0 || vida.estado.index < EstadoSentimental.pareja.index || vida.meses < 10) return null;
        if (historias.abiertas.any((h) => h.tipo == TipoDeHistoria.unaCamaDeMas)) return null;
        return deCasa((c) => c.papel == Papel.pareja && c.edad(year) <= 43);
      case TipoDeHistoria.mensajes:
        return fans < 20000 || currentLeague == null ? null : deCasa((c) => c.papel == Papel.pareja);
      case TipoDeHistoria.dejaElInstituto:
        return deCasa((c) => c.papel == Papel.hijo && c.edad(year) >= 15 && c.edad(year) <= 17);
      case TipoDeHistoria.entranEnCasa:
        return money < 4000 ? null : deCasa((c) => c.papel == Papel.amigo);
      case TipoDeHistoria.elLibro:
        return fans < 50000 ? null : deCasa((c) => c.papel.hermanos || c.papel.padres || c.papel == Papel.amigo);
      case TipoDeHistoria.elPabellon:
        return fans < 40000 ? null : deCasa((c) => c.papel == Papel.amigo);
      case TipoDeHistoria.losInsultos:
        return fans < 30000 ? null : deCasa((c) => c.papel == Papel.pareja || c.papel == Papel.madre || c.papel == Papel.hermana);
      case TipoDeHistoria.tuCaraFalsa:
        return fans < 40000 ? null : deCasa((c) => c.papel.padres);
      case TipoDeHistoria.enLaOtraEsquina:
        return !normal || semanas < 4 || semanas > 14 ? null : deCasa((c) => c.papel == Papel.mentor && c.edad(year) < 72);
      case TipoDeHistoria.tocaste:
        final FightRecord? u = f.history.firstOrNull;
        if (u == null || u.result != 'W' || mesDeHoy - (u.ano * 12 + u.mes - 1) > 2 || sf != null || rivalPedido != null || currentLeague == null) return null;
        final Fighter? x = delMundo(u.opponentName);
        return x == null || x.weightClass != f.weightClass || companeros.contains(x.name) || _ligaDe(x)?.acronym != currentLeague?.acronym ? null : uno([x]);
      case TipoDeHistoria.elVendaje || TipoDeHistoria.elPanico || TipoDeHistoria.laPromesa:
        return !normal || semanas < 3 || semanas > 14 ? null : uno(equipo);
      case TipoDeHistoria.laCuneta:
        return !normal || semanas < 3 || semanas > 9 ? null : uno(equipo);
      case TipoDeHistoria.laFirma:
        return currentLeague == null || fightsLeftOnContract <= 0 || currentContractPurse <= 0 || f.wins + f.losses < 5 ? null : uno(equipo);
      case TipoDeHistoria.laRetina:
        return sf != null || injuredWeeks > 0 || f.age < 24 || f.history.length < 7 ? null : uno(equipo);
      case TipoDeHistoria.aTrozos:
        return money > 25000 || !isProfessional ? null : uno(equipo);
      case TipoDeHistoria.elQueSale:
        return mesesEnElGimnasio < 3 ? null : uno(equipo);
      case TipoDeHistoria.tuExYTuCompanero:
        return !conVida || vida.conPareja || vida.ex.isEmpty || !activo(Sistema.familia) ? null : uno([for (final x in equipo) if (x.age >= 22 && !esTuHijo(x.name)) x]);
      case TipoDeHistoria.soloUnaBeca:
        if (money < 30000 || fans < 20000) return null;
        return uno([for (final x in mundo) if (x.age <= 21 && x.pais == paisDelJugador && x.wins + x.losses <= 6 && !companeros.contains(x.name) && !esTuHijo(x.name)) x]);
      case TipoDeHistoria.laFiesta:
        return sf != null || injuredWeeks > 0 || currentLeague == null || (fans < 60000 && f.rank != 0) ? null : uno(equipo);
      default:
        return null;
    }
  }

  // ── Piezas ────────────────────────────────────────────────────────────────

  /// Su puesto entre tus hijos.
  int _puesto(Cercano c) => int.tryParse(c.clave.replaceFirst('hijo.', '')) ?? -1;

  void _todosTusHijos(int n) {
    for (final x in casa.estan) {
      if (x.papel == Papel.hijo) x.acercar(n);
    }
  }

  void _tension(int n) => vida.tension = (vida.tension + n).clamp(0, 100);

  /// Lo que puedes pagar sin quedarte a deber.
  int _alcanza(int n) => max(0, min(n, money));

  _Escena _escenaDeLaVida(Historia h, String el) {
    final bool ya = h.etapa != Etapa.encuentro;
    final int via = h.datos['fue'] ?? 0;
    final bool v = h.datos['v'] == 1;
    if (h.tipo.deCasa) {
      final Cercano? c = cercano(h.quien);
      if (c == null || !c.esta) return _cerrar(h);
      return switch (h.tipo) {
        TipoDeHistoria.laCustodia => ya ? _laSentencia(h, c) : _laCustodia(h, c),
        TipoDeHistoria.losPapeles => ya ? _losPapelesDespues(h, c, via) : _losPapeles(h, c),
        TipoDeHistoria.sinNomina => ya ? _sinNominaDespues(h, c) : _sinNomina(h, c),
        TipoDeHistoria.seMudaCon => ya ? _seMudaDespues(h, c, via) : _seMuda(h, c),
        TipoDeHistoria.elOtro => ya ? _elOtroDespues(h, c, via) : _elOtro(h, c),
        TipoDeHistoria.elEmbargo => ya ? _elEmbargoDespues(h, c) : _elEmbargo(h, c),
        TipoDeHistoria.vivirContigo => ya ? _vivirContigoDespues(h, c, via) : _vivirContigo(h, c),
        TipoDeHistoria.laExEnferma => ya ? _laExDespues(h, c, via) : _laEx(h, c),
        TipoDeHistoria.donante => ya ? _donanteDespues(h, c, via) : _donante(h, c),
        TipoDeHistoria.elSobrino => ya ? _elSobrinoDespues(h, c, via) : _elSobrino(h, c),
        TipoDeHistoria.tuPadreEnLaEsquina => ya ? _tuPadreDespues(h, c, via) : _tuPadre(h, c),
        TipoDeHistoria.reposo => ya ? _reposoDespues(h, c, via) : _reposo(h, c),
        TipoDeHistoria.noLlega => ya ? _noLlegaDespues(h, c, v) : _noLlega(h, c),
        TipoDeHistoria.mensajes => ya ? _mensajesDespues(h, c, via, v) : _mensajes(h, c),
        TipoDeHistoria.dejaElInstituto => ya ? _institutoDespues(h, c, via, v) : _instituto(h, c),
        TipoDeHistoria.entranEnCasa => ya ? _entranDespues(h, c, via, v) : _entran(h, c),
        TipoDeHistoria.elLibro => ya ? _elLibroDespues(h, c) : _elLibro(h, c),
        TipoDeHistoria.elPabellon => ya ? _elPabellonDespues(h, c, via, v) : _elPabellon(h, c),
        TipoDeHistoria.losInsultos => ya ? _losInsultosDespues(h, c, via) : _losInsultos(h, c),
        TipoDeHistoria.tuCaraFalsa => ya ? _tuCaraDespues(h, c, v) : _tuCara(h, c),
        TipoDeHistoria.enLaOtraEsquina => ya ? _laOtraEsquinaDespues(h, c, via) : _laOtraEsquina(h, c),
        _ => _cerrar(h),
      };
    }
    final Fighter? f = persona(h.quien);
    if (f == null || delMundo(f.name) == null) return _cerrar(h);
    if (h.tipo != TipoDeHistoria.tocaste && scheduledFight?.opponent.name == el) return _cerrar(h);
    return switch (h.tipo) {
      TipoDeHistoria.tocaste => ya ? _tocasteDespues(h, f, v) : _tocaste(h, f),
      TipoDeHistoria.elVendaje => ya ? _elVendajeDespues(h, f, v) : _elVendaje(h, f),
      TipoDeHistoria.elPanico => ya ? _elPanicoDespues(h, el, via) : _elPanico(h, el),
      TipoDeHistoria.laPromesa => ya ? _laPromesaDespues(h, el, via) : _laPromesa(h, el),
      TipoDeHistoria.laCuneta => ya ? _laCunetaDespues(h, el, via) : _laCuneta(h, el),
      TipoDeHistoria.laFirma => ya ? _laFirmaDespues(h, f, via, v) : _laFirma(h, f),
      TipoDeHistoria.laRetina => ya ? _laRetinaDespues(h, el, via, v) : _laRetina(h, el),
      TipoDeHistoria.aTrozos => ya ? _aTrozosDespues(h, el) : _aTrozos(h, el),
      TipoDeHistoria.elQueSale => ya ? _elQueSaleDespues(h, el, v) : _elQueSale(h, f),
      TipoDeHistoria.tuExYTuCompanero => ya ? _tuExDespues(h, f) : _tuEx(h, f),
      TipoDeHistoria.soloUnaBeca => ya ? _laBecaDespues(h, f, via, v) : _laBeca(h, f),
      TipoDeHistoria.laFiesta => ya ? _laFiestaDespues(h, el, v) : _laFiesta(h, el),
      _ => _cerrar(h),
    };
  }

  // ── CON QUIÉN VIVEN ───────────────────────────────────────────────────────

  _Escena _laCustodia(Historia h, Cercano c) {
    final suyos = hijosFueraDeCasa;
    if (vida.ex.isEmpty || suyos.isEmpty) return _cerrar(h);
    final int abogados = _pago(0.3, 2500, 60000);
    return _elige(
      '¿Con quién duermen los lunes?',
      '${vida.ex} y tú, en una mesa larga. Dos abogados y un calendario en blanco.\n${c.nombre} pregunta si su cama se va o se queda.',
      ('Una semana en cada casa', () {
        ponerCustodia(suyos, Custodia.compartida);
        _todosTusHijos(10);
        asi(Rasgo.responsabilidad, 6);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Dos casas y dos cepillos de dientes.', fraseDeLaManutencion, _deja(this, moral: 3, ritmo: -12, meses: 12, porque: 'Semanas alternas con tus hijos')]);
      }),
      ('Que vivan con ella', () {
        ponerCustodia(suyos, Custodia.conSuMadre);
        _todosTusHijos(-12);
        asi(Rasgo.ambicion, 5);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Firmas donde te señalan. Es lo más cómodo, y lo sabes.', fraseDeLaManutencion, _deja(this, moral: -7)]);
      }),
      ('Pelear por la custodia', () {
        // Cuenta lo que has estado con ellos hasta hoy.
        _sigue(h, 40, 25, {'fue': 2, 'v': _suerte((c.cerca - 12).clamp(12, 80)) ? 1 : 0});
        return _y(['Tu abogada pide una lista: médicos, tutores, cumpleaños. Tardas en rellenarla.', _deja(this, dinero: -_alcanza(abogados), moral: -5, fatiga: 6)]);
      }),
    );
  }

  _Escena _laSentencia(Historia h, Cercano c) {
    final suyos = hijosFueraDeCasa;
    if (suyos.isEmpty) return _cerrar(h);
    if (h.datos['v'] == 1) {
      return _elige(
        'La sentencia',
        'El juez te los da a ti. ${vida.ex} sale de la sala sin mirar a nadie.\n${c.nombre} espera fuera con dos mochilas.',
        ('Abrirle la puerta a su madre cuando quiera', () {
          ponerCustodia(suyos, null);
          _todosTusHijos(16);
          asi(Rasgo.generosidad, 6);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Viven contigo. Ella cena en casa los miércoles, y nadie grita.', _deja(this, moral: 8, ritmo: -20, meses: 12, porque: 'Tus hijos viven contigo')]);
        }),
        ('Cumplir la sentencia al pie de la letra', () {
          ponerCustodia(suyos, null);
          _todosTusHijos(4);
          asi(Rasgo.disciplina, 4);
          acabarHistoria(h, Desenlace.distancia);
          return _y(['Viven contigo. Fines de semana alternos, a las ocho en punto. ${c.nombre} aprende a leer relojes.', _deja(this, moral: 3, ritmo: -14, meses: 12, porque: 'Tus hijos viven contigo')]);
        }),
      );
    }
    return _elige(
      'La sentencia',
      '«No consta que el padre haya asistido.» Lo lee tres veces, con tres fechas distintas.\nViven con ${vida.ex}.',
      ('Recurrir', () {
        final bool sale = _suerte(28);
        ponerCustodia(suyos, sale ? Custodia.compartida : Custodia.conSuMadre);
        _todosTusHijos(sale ? 6 : -4);
        acabarHistoria(h, sale ? Desenlace.respeto : Desenlace.distancia);
        return _y([
          sale ? 'Otro juez, otra mesa. Esta vez te dan la mitad de las semanas.' : 'Otro juez y la misma lista vacía.',
          fraseDeLaManutencion,
          _deja(this, dinero: -_alcanza(_pago(0.2, 2000, 40000)), moral: sale ? 6 : -8),
        ]);
      }),
      ('No faltar a un solo sábado', () {
        ponerCustodia(suyos, Custodia.conSuMadre);
        _todosTusHijos(14);
        asi(Rasgo.perseverancia, 6);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Ni uno. Ni con fiebre, ni con el ojo cerrado.', fraseDeLaManutencion, _deja(this, moral: 4, ritmo: -8, meses: 10, porque: 'Los sábados, con tus hijos')]);
      }),
    );
  }

  // ── LA CARPETA ────────────────────────────────────────────────────────────

  _Escena _losPapeles(Historia h, Cercano c) {
    if (!enGananciales || agentContract == null) return _cerrar(h);
    return _elige(
      'Una carpeta sin fecha',
      '${currentAgent.name} deja unos papeles en la mesa. «Si mañana os separáis, la mitad es suya.»\nEs una separación de bienes. ${c.nombre} no sabe nada.',
      ('Pedirle que la firme', () {
        final bool firma = _suerte((c.cerca + 5 + (vida.confianza - kConfianzaDeSiempre) ~/ 2).clamp(20, 80));
        _tension(firma ? 18 : 30);
        confiar(firma ? -14 : -22);
        c.acercar(firma ? -12 : -18);
        if (firma) separarLosBienes();
        _sigue(h, 90, 50, {'fue': firma ? 1 : 0});
        return _y([
          firma ? 'Firma. Lo ganado hasta hoy sigue siendo de los dos. Lo que venga, de cada uno.' : 'Deja el bolígrafo en la mesa. «¿Ya lo tenéis pensado?» Seguís en gananciales.',
          _deja(this, moral: -4),
        ]);
      }),
      ('Romper la carpeta', () {
        _tension(-10);
        c.acercar(8);
        asi(Rasgo.lealtad, 6);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['Nunca sabrá que estuvo encima de la mesa. Esa noche llegas con flores.', _deja(this, moral: 5)]);
      }),
      ('Contárselo y decidirlo entre los dos', () {
        final bool firma = _suerte((55 + (vida.confianza - kConfianzaDeSiempre) ~/ 2).clamp(25, 85));
        _tension(6);
        // Le ha dolido, pero se lo has dicho a la cara.
        confiar(5);
        c.acercar(4);
        if (firma) separarLosBienes();
        acabarHistoria(h, Desenlace.respeto);
        return _y([
          firma ? '«Prefiero estar contigo por ti.» Firmáis los dos. Lo ganado hasta hoy sigue siendo de los dos.' : '«Yo no me casé con un contrato.» La carpeta vuelve al cajón y seguís en gananciales.',
          _deja(this, moral: 2),
        ]);
      }),
    );
  }

  _Escena _losPapelesDespues(Historia h, Cercano c, int via) {
    if (!vida.conPareja) return _cerrar(h);
    final int regalo = _pago(0.15, 1000, 30000);
    return _elige(
      'Una cuenta a su nombre',
      'Ha llegado una carta del banco. ${c.nombre} tiene una cuenta de la que nunca te habló.\nLa abrió la semana de la carpeta.',
      ('Preguntarle si está pensando en irse', () {
        final bool bien = _suerte(via == 1 ? 50 : 62);
        bien ? _bien(h, c, 14) : _mal(h, c, 14);
        return _y([bien ? '«La abrí por si te ibas tú.» Habláis hasta que se hace de día.' : '«Tú tenías tus papeles. Yo tengo los míos.»', _deja(this, moral: bien ? 6 : -8)]);
      }),
      ('Ingresarle dinero sin decir nada', () {
        _bien(h, c, 8, Desenlace.respeto);
        asi(Rasgo.generosidad, 4);
        return _y(['No lo menciona. Dos semanas después hay flores en la cocina.', _deja(this, dinero: -_alcanza(regalo), moral: 2)]);
      }),
    );
  }

  // ── LO QUE ES DE CADA UNO ─────────────────────────────────────────────────

  _Escena _sinNomina(Historia h, Cercano c) {
    if (vida.estado != EstadoSentimental.casado || vida.regimen != Regimen.separacion) return _cerrar(h);
    final Cercano? hijo = casa.estan.where((x) => x.papel == Papel.hijo && x.edad(year) <= 10).firstOrNull;
    if (hijo == null) return _cerrar(h);
    final int parte = _alcanza(_pago(0.1, 2000, 60000));
    c.oficio = Oficio.casa;
    return _elige(
      'Una nómina de hace años',
      '${c.nombre} dejó su trabajo cuando nació ${hijo.nombre}. Hoy ha ido a pedir una tarjeta y le han pedido una nómina.\n«En los papeles solo sales tú.»',
      ('Volver al notario, a gananciales', () {
        volverAGananciales();
        _bien(h, c, 18);
        confiar(12);
        return _y(['El mismo notario y la misma mesa. Lo que ganes desde hoy es de los dos.', _deja(this, dinero: -_alcanza(kCapitulaciones), moral: 5)]);
      }),
      ('Abrirle una cuenta y poner dinero', () {
        _bien(h, c, 9, Desenlace.respeto);
        return _y(['Una cuenta solo suya. La primera compra es una tontería, y te la enseña.', _deja(this, dinero: -parte, moral: 2)]);
      }),
      ('Recordarle lo que firmasteis', () {
        vida.enCasaDesde = max(1, _mesDeHoy - max(1, hijo.edad(year)) * 12);
        _tension(16);
        confiar(-20);
        c.acercar(-14);
        _sigue(h, 90, 50, {'fue': 3});
        return _y(['«Firmé para casarme contigo, no para pedirte la paga.»', _deja(this, moral: -5)]);
      }),
    );
  }

  _Escena _sinNominaDespues(Historia h, Cercano c) {
    if (vida.estado != EstadoSentimental.casado) return _cerrar(h);
    return _elige(
      'El turno de tarde',
      '${c.nombre} ha encontrado trabajo. Entra a las cuatro, justo cuando tú coges la bolsa.\nAlguien tiene que estar en casa a esa hora.',
      ('Cambiar tus horas de entreno', () {
        vuelveATrabajar();
        c.oficio = Oficio.tienda;
        _bien(h, c, 16);
        confiar(8);
        return _y(['Empieza el lunes. Tú entrenas a las siete de la mañana, medio dormido.', _deja(this, moral: 3, ritmo: -12, meses: 8, porque: 'Las tardes, en casa')]);
      }),
      ('Pagar a alguien para las tardes', () {
        vuelveATrabajar();
        c.oficio = Oficio.tienda;
        _bien(h, c, 6, Desenlace.respeto);
        pagarCadaMes('Las tardes en casa', -500, 24);
        return 'Empieza el lunes. Pagas ${enDolares(500)} al mes, dos años, por alguien que esté en casa a esa hora.';
      }),
      ('Pedirle que espere a que te retires', () {
        _mal(h, c, 18);
        return _y(['Llama y dice que no. Cuelga y pone una lavadora.', _deja(this, moral: -4)]);
      }),
    );
  }

  // ── SE LO LLEVA LEJOS ─────────────────────────────────────────────────────

  _Escena _seMuda(Historia h, Cercano c) {
    final suyos = hijosFueraDeCasa;
    if (vida.ex.isEmpty || suyos.isEmpty) return _cerrar(h);
    final Gym? otro = peleasTu && playerGym == null && currentGym != null && fuera == null && !vivesEnOtroPais && scheduledFight == null ? sitiosParaIr().firstOrNull : null;
    return _elige(
      'Cuatro horas de carretera',
      '${vida.ex} tiene un trabajo mejor en otra ciudad. Quiere llevarse a ${c.nombre}.\nSin tu firma no puede.',
      ('Firmar', () {
        ponerCustodia(suyos, Custodia.conSuMadre);
        _todosTusHijos(-14);
        asi(Rasgo.generosidad, 5);
        _sigue(h, 50, 30, {'fue': 1});
        return _y(['Cargas tú las cajas. La última pesa poco y es la que más cuesta.', fraseDeLaManutencion, _deja(this, moral: -8)]);
      }),
      ('No firmar', () {
        _todosTusHijos(-3);
        _sigue(h, 60, 30, {'fue': 0});
        return _y(['El trabajo se lo dan a otra. ${vida.ex} te manda la noticia sin una palabra.', _deja(this, dinero: -_alcanza(_pago(0.08, 600, 9000)), moral: -4)]);
      }),
      otro == null
          ? null
          : ('Mudarte tú también', () {
              final String antes = currentGym!.clave;
              irseA(otro);
              consecuencias.deQue[h.tipo.name] = antes;
              _todosTusHijos(12);
              asi(Rasgo.adaptabilidad, 6);
              _sigue(h, 60, 30, {'fue': 2});
              return _y(['Desde hoy entrenas en ${otro.name}.', _deja(this, moral: -3, fatiga: 6, ritmo: -8, meses: 5, porque: 'Una ciudad nueva')]);
            }),
    );
  }

  _Escena _seMudaDespues(Historia h, Cercano c, int via) {
    if (vida.ex.isEmpty) return _cerrar(h);
    if (via == 1) {
      return _elige(
        'La imagen se congela',
        'Cada noche, a las ocho, una pantalla. Hoy ${c.nombre} se ha quedado con la boca abierta y el sonido cortado.\nYa no sabe qué contarte.',
        ('Conducir hasta allí cada dos semanas', () {
          _bien(h, c, 18);
          asi(Rasgo.perseverancia, 5);
          return _y(['Ocho horas de coche por una merienda. Merece cada kilómetro.', _deja(this, dinero: -_alcanza(_pago(0.05, 500, 5000)), moral: 7, fatiga: 8, ritmo: -10, meses: 8, porque: 'La carretera de los sábados')]);
        }),
        ('Esperar al verano', () {
          _mal(h, c, 14);
          return _y(['El verano llega. ${c.nombre} ha crecido y pregunta dónde están los vasos.', _deja(this, moral: -6)]);
        }),
      );
    }
    if (via == 2) {
      final Gym? antes = gymPorClave(consecuencias.deQue[h.tipo.name] ?? '');
      final bool puede = antes != null && playerGym == null && sePuedeEntrenarEn(antes) && currentGym?.clave != antes.clave && scheduledFight == null;
      return _elige(
        'Aquí no te conoce nadie',
        'Ni los del bar ni los del gimnasio. ${c.nombre} sí: te espera en la puerta del colegio, a la primera.\nLos tuyos preguntan cuándo vuelves.',
        ('Quedarte', () {
          ponerCustodia(hijosFueraDeCasa, Custodia.compartida);
          _bien(h, c, 14);
          return _y(['Hay un cepillo de dientes pequeño en tu baño.', fraseDeLaManutencion, _deja(this, moral: 8)]);
        }),
        (puede ? 'Volver a tu gimnasio' : 'Pasar más noches en el gimnasio', () {
          if (puede) irseA(antes);
          _mal(h, c, 16);
          return _y([puede ? 'Vuelves a entrenar en ${antes.name}.' : 'Llegas cuando ya duerme.', _deja(this, moral: -5, ritmo: 12, meses: 6, porque: 'Volver a lo tuyo')]);
        }),
      );
    }
    final int extra = _pago(0.03, 150, 2500);
    return _elige(
      'El trabajo que no fue',
      '${vida.ex} limpia oficinas por las noches. ${c.nombre} se hace la cena.\nNadie te lo echa en cara. Te lo cuenta él.',
      ('Pasarle algo más cada mes', () {
        pagarCadaMes('Un extra para tus hijos', -extra, 18);
        _bien(h, c, 10, Desenlace.respeto);
        return _y(['Son ${enDolares(extra)} al mes, un año y medio. No arregla lo de la firma, pero ayuda.', _deja(this, moral: 3)]);
      }),
      ('Ya pagas lo que toca', () {
        _mal(h, c, 12);
        return _y(['Es verdad. Lo dices en voz alta y suena peor.', _deja(this, moral: -5, disciplina: 1)]);
      }),
    );
  }

  // ── EL OTRO ───────────────────────────────────────────────────────────────

  _Escena _elOtro(Historia h, Cercano c) {
    if (vida.ex.isEmpty) return _cerrar(h);
    return _elige(
      'Le ha enseñado a montar en bici',
      'El novio de ${vida.ex} ha estado una tarde entera corriendo detrás del sillín.\n${c.nombre} te lo cuenta con la boca llena. No sabe que duele.',
      ('Invitarle a un café', () {
        c.acercar(10);
        asi(Rasgo.humildad, 6);
        _sigue(h, 70, 40, {'fue': 1});
        return _y(['Es buena gente. Habrías preferido que no.', _deja(this, moral: 2)]);
      }),
      ('Pedir que no esté cuando vayas tú', () {
        c.acercar(-9);
        asi(Rasgo.ego, 5);
        _sigue(h, 70, 40, {'fue': 0});
        return _y(['Ya no está cuando llegas. ${c.nombre} tampoco sonríe igual.', _deja(this, moral: -3)]);
      }),
      ('Comprarle una bici mejor', () {
        c.acercar(3);
        asi(Rasgo.materialismo, 4);
        _sigue(h, 70, 40, {'fue': 0});
        return _y(['Es preciosa. Le queda grande, y la vieja ya sabe llevarla.', _deja(this, dinero: -_alcanza(_pago(0.03, 300, 2500)))]);
      }),
    );
  }

  _Escena _elOtroDespues(Historia h, Cercano c, int via) => _elige(
        'Una sola silla',
        'Función de fin de curso. ${c.nombre} tiene una entrada por familia y dos personas en la puerta.\nTe mira a ti primero.',
        ('Dársela al otro', () {
          _bien(h, c, via == 1 ? 16 : 9, Desenlace.respeto);
          asi(Rasgo.generosidad, 6);
          return _y(['Lo ves por la ventana del pasillo. ${c.nombre} te busca y te encuentra.', _deja(this, moral: via == 1 ? 4 : -3)]);
        }),
        ('Entrar tú', () {
          via == 1 ? _bien(h, c, 6) : _mal(h, c, 7);
          return _y([via == 1 ? 'Él se queda fuera y te guarda el abrigo.' : 'Aplaudes el que más. ${c.nombre} mira a la puerta toda la obra.', _deja(this, moral: via == 1 ? 6 : -2)]);
        }),
      );

  // ── NO LLEGA PARA TODO ────────────────────────────────────────────────────

  _Escena _elEmbargo(Historia h, Cercano c) {
    final int cuota = vida.manutencion;
    if (cuota == 0) return _cerrar(h);
    return _elige(
      'No llega para todo',
      'Quedan ${enDolares(max(0, money))} en la cuenta y la manutención son ${enDolares(cuota)}.\n${vida.ex} no ha llamado todavía.',
      ('Pagar y quitarte de lo demás', () {
        _bien(h, c, 6, Desenlace.respeto);
        asi(Rasgo.responsabilidad, 6);
        return _y(['Arroz, autobús y las vendas lavadas tres veces.', _deja(this, moral: -4, ritmo: -12, meses: 4, porque: 'Entrenar con lo justo')]);
      }),
      ('Dejar de pagar unos meses', () {
        vida.manutencion = 0;
        c.acercar(-10);
        _sigue(h, 45, 20, {'d': cuota});
        return _y(['El primer mes no pasa nada. Eso es lo peor.', _deja(this, moral: -5)]);
      }),
      ('Pedir que la revisen', () {
        final int nueva = max(100, min((cuota * 0.65 / 50).round() * 50, max(manutencionDeHoy, (cuota * 0.5 / 50).round() * 50)));
        vida
          ..manutencion = nueva
          ..revisada = mesDeHoy;
        _mal(h, c, 4, Desenlace.respeto);
        return _y(['El juez mira tus cuentas y suspira. Se queda en ${enDolares(nueva)} al mes.', _deja(this, dinero: -_alcanza(400), moral: -3)]);
      }),
    );
  }

  _Escena _elEmbargoDespues(Historia h, Cercano c) {
    final suyos = hijosFueraDeCasa;
    final int debes = (max(200, h.datos['d'] ?? 0) * 3 * 1.3 / 50).round() * 50;
    void vuelveAPagar() {
      for (final modo in Custodia.values) {
        ponerCustodia([for (final i in suyos) if (vida.custodia[i] == modo) i], modo);
      }
    }

    return _elige(
      'Un sobre del juzgado',
      'Debes ${enDolares(debes)}, con recargo. Y desde hoy la manutención vuelve a contar.\nEl nombre de ${c.nombre} sale tres veces en la carta.',
      ('Pagarlo entero', () {
        vuelveAPagar();
        _bien(h, c, 4, Desenlace.respeto);
        return _y(['Lo ingresas y guardas el recibo. No sabes a quién quieres enseñárselo.', _deja(this, dinero: -debes, moral: -3)]);
      }),
      ('Pagarlo en un año', () {
        vuelveAPagar();
        final int alMes = (debes * 1.15 / 12 / 10).ceil() * 10;
        pagarCadaMes('La manutención que debías', -alMes, 12);
        _mal(h, c, 5);
        return _y(['Son ${enDolares(alMes)} al mes, además de lo de siempre.', _deja(this, moral: -4)]);
      }),
    );
  }

  // ── «QUIERO VIVIR CONTIGO» ────────────────────────────────────────────────

  _Escena _vivirContigo(Historia h, Cercano c) {
    final int i = _puesto(c);
    if (!vida.custodia.containsKey(i)) return _cerrar(h);
    return _elige(
      'Una mochila demasiado llena',
      '${c.nombre} está en tu puerta a las once de la noche. «Quiero vivir contigo.»\nSu madre todavía no lo sabe.',
      ('Que se quede', () {
        ponerCustodia([i], null);
        c.acercar(18);
        asi(Rasgo.responsabilidad, 6);
        _sigue(h, 70, 40, {'fue': 1});
        return _y(['Duerme en el sofá hasta que llegue la cama. Su madre llora al teléfono, y luego dice que sí.', fraseDeLaManutencion, _deja(this, moral: 7, ritmo: -15, meses: 10, porque: 'Un adolescente en casa')]);
      }),
      ('Llevarle de vuelta esta noche', () {
        c.acercar(-20);
        _sigue(h, 70, 40, {'fue': 0});
        return _y(['No habla en todo el camino. Cierra la puerta del coche sin ruido.', _deja(this, moral: -8)]);
      }),
      ('Una semana con cada uno', () {
        ponerCustodia([i], Custodia.compartida);
        _bien(h, c, 5, Desenlace.respeto);
        return _y(['Nadie tiene lo que quería, y a los tres os vale.', fraseDeLaManutencion, _deja(this, moral: 2, ritmo: -8, meses: 10, porque: 'Semanas alternas con tus hijos')]);
      }),
    );
  }

  _Escena _vivirContigoDespues(Historia h, Cercano c, int via) {
    final int i = _puesto(c);
    if (c.edad(year) >= 18) return _cerrar(h);
    if (via == 0) {
      return _elige(
        'Salta el contestador',
        '${c.nombre} no te coge el teléfono desde aquella noche.\nHoy ha subido una foto en otra casa, con otra familia.',
        ('Esperarle a la salida del instituto', () {
          _bien(h, c, 18);
          asi(Rasgo.humildad, 5);
          return _y(['Te ve y sigue andando. A los diez metros, frena.', _deja(this, moral: 6)]);
        }),
        ('Darle tiempo', () {
          _mal(h, c, 8);
          return _y(['El tiempo pasa igual para los dos. Solo uno mira el teléfono.', _deja(this, moral: -4)]);
        }),
      );
    }
    return _elige(
      'Cinco suspensos',
      'El tutor de ${c.nombre} te ha citado a la hora de tu entrenamiento. «En casa no hay nadie por las tardes, ¿verdad?»',
      ('Estar en casa por las tardes', () {
        _bien(h, c, 12);
        return _y(['Hacéis juntos los problemas de matemáticas. Los haces mal tú.', _deja(this, moral: 4, ritmo: -12, meses: 6, porque: 'Las tardes, en casa')]);
      }),
      ('Que vuelva con su madre', () {
        ponerCustodia([i], Custodia.conSuMadre);
        _mal(h, c, 18);
        return _y(['Mete la ropa en la misma mochila.', fraseDeLaManutencion, _deja(this, moral: -8)]);
      }),
      ('Que se organice solo', () {
        final bool sale = _suerte(40);
        sale ? _bien(h, c, 6) : _mal(h, c, 9);
        c.cosas.add(sale ? 'hablando' : 'defenderse');
        return _y([sale ? 'En junio trae todo aprobado y no dice ni una palabra.' : 'Repite curso. Y ha empezado a meterse en peleas.', _deja(this, moral: sale ? 5 : -6)]);
      }),
    );
  }

  // ── ELLA, EN EL HOSPITAL ──────────────────────────────────────────────────

  _Escena _laEx(Historia h, Cercano c) {
    final suyos = hijosFueraDeCasa;
    if (vida.ex.isEmpty || suyos.isEmpty) return _cerrar(h);
    final Cercano? otro = _otroDeCasa(c);
    return _elige(
      'Quién les peina ahora',
      '${vida.ex} está ingresada. Serán un par de meses.\n${c.nombre} pregunta con quién se queda, y mira al suelo por si acaso.',
      ('Llevártelos a casa', () {
        ponerCustodia(suyos, null);
        _todosTusHijos(16);
        asi(Rasgo.lealtad, 6);
        _sigue(h, 30, 10, {'fue': 1});
        return _y(['Aprendes a hacer una trenza con un vídeo. Mientras estén contigo, no pagas manutención.', _deja(this, moral: 5, fatiga: 6, ritmo: -22, meses: 3, porque: 'Solo con tus hijos')]);
      }),
      ('Pagar a alguien que les cuide', () {
        _todosTusHijos(-7);
        _sigue(h, 30, 10, {'fue': 0});
        return _y(['Es puntual y muy amable. ${c.nombre} la llama por su apellido.', _deja(this, dinero: -_alcanza(_pago(0.12, 1200, 14000)), moral: -3)]);
      }),
      otro == null
          ? null
          : ('Pedírselo a ${otro.nombre}', () {
              otro.acercar(-7);
              _todosTusHijos(-2);
              _sigue(h, 30, 10, {'fue': 0});
              return _y(['Dice que sí antes de que acabes la frase. Cuelga, y oyes el suspiro.', _deja(this, moral: -2)]);
            }),
    );
  }

  _Escena _laExDespues(Historia h, Cercano c, int via) {
    if (via == 1) {
      final suyos = [for (final x in casa.estan) if (x.papel == Papel.hijo && x.edad(year) < 18) _puesto(x)];
      return _elige(
        'Un cepillo que se queda',
        '${vida.ex} vuelve a casa y viene a por ellos.\n${c.nombre} ha dejado su cepillo de dientes en tu baño. A propósito.',
        ('Que vuelvan con ella', () {
          ponerCustodia(suyos, Custodia.conSuMadre);
          _bien(h, c, 4, Desenlace.respeto);
          return _y(['${vida.ex} te da las gracias mirándote a los ojos. Hacía años.', fraseDeLaManutencion, _deja(this, moral: -3, disciplina: 1)]);
        }),
        ('Proponerle semanas alternas', () {
          ponerCustodia(suyos, Custodia.compartida);
          _bien(h, c, 12);
          return _y(['Lo piensa en el portal, con una mano en la pared. Dice que sí.', fraseDeLaManutencion, _deja(this, moral: 6, ritmo: -8, meses: 12, porque: 'Semanas alternas con tus hijos')]);
        }),
      );
    }
    return _elige(
      'La butaca de la habitación 312',
      '${c.nombre} te pide que le lleves a ver a su madre. No quiere ir solo.\nEs a la hora del entrenamiento.',
      ('Ir con él', () {
        _bien(h, c, 14);
        return _y(['No habláis de nada importante. Al salir te coge la mano.', _deja(this, moral: 5, fatiga: -3, ritmo: -5, meses: 2, porque: 'Las tardes del hospital')]);
      }),
      ('Pagarle el taxi', () {
        _mal(h, c, 13);
        return _y(['Llega, sube y baja solo. El recibo sigue en tu chaqueta.', _deja(this, dinero: -_alcanza(60), moral: -6)]);
      }),
    );
  }

  // ── COMPATIBLE ────────────────────────────────────────────────────────────

  _Escena _donante(Historia h, Cercano c) => _elige(
        'Compatible',
        '${c.nombre} necesita un trasplante de médula. De toda la familia, solo vales tú.\nEs un mes sin entrenar. $_yHayPelea',
        ('Donar ya', () {
          final String pelea = parar(15, 'La donación');
          c
            ..acercar(25)
            ..salud = max(c.salud, 70);
          asi(Rasgo.generosidad, 8);
          _sigue(h, 60, 30, {'fue': 1});
          return _y(['Os despertáis en camas de al lado. «¿Y ahora pego como tú?»', pelea.trimRight(), _deja(this, moral: 8, cardio: -2)]);
        }),
        (scheduledFight == null ? 'Pedir unos meses' : 'Después de la pelea', () {
          c
            ..acercar(-14)
            ..salud = max(8, c.salud - 28);
          _sigue(h, 30, 15, {'fue': 0});
          return _y(['«Claro. Tú tranquilo.» Lo dice con la mascarilla puesta.', _deja(this, moral: -9)]);
        }),
        ('Pagar para que busquen a otro', () {
          c.acercar(-22);
          _sigue(h, 60, 30, {'fue': 2});
          return _y(['La clínica encuentra a alguien. ${c.nombre} no pregunta por qué no has sido tú.', _deja(this, dinero: -_alcanza(_pago(0.4, 5000, 60000)), moral: -5)]);
        }),
      );

  _Escena _donanteDespues(Historia h, Cercano c, int via) {
    if (via == 1) {
      return _elige(
        'El mismo tipo de sangre',
        'Los análisis de ${c.nombre} salen limpios. Un periodista se ha enterado y quiere contarlo.',
        ('Que lo cuente', () {
          _bien(h, c, 3);
          gestoAnte(Mirada.aficion, 9);
          return _y(['Mil personas se apuntan de donantes esa semana.', _deja(this, moral: 6, seguidores: _fans(0.06))]);
        }),
        ('Que se quede en casa', () {
          _bien(h, c, 9);
          asi(Rasgo.humildad, 6);
          return _y(['${c.nombre} te lo agradece dos veces: por esto y por lo otro.', _deja(this, moral: 8)]);
        }),
      );
    }
    if (via == 0) {
      return _elige(
        'Todavía estás a tiempo',
        '${c.nombre} pesa doce kilos menos y sigue haciendo los mismos chistes.\nEl médico no te mira cuando dice «cuanto antes».',
        ('Donar', () {
          final String pelea = parar(15, 'La donación');
          _bien(h, c, 16, Desenlace.respeto);
          c.salud = max(c.salud, 55);
          return _y(['Llega justo. Llega.', pelea.trimRight(), _deja(this, moral: 4, cardio: -2)]);
        }),
        ('Decir que no puedes', () {
          _mal(h, c, 30);
          c.salud = max(c.salud, 45);
          asi(Rasgo.ambicion, 8);
          return _y(['Aparece un donante en otro país, a última hora. No eres tú, y los dos lo sabréis siempre.', _deja(this, moral: -14)]);
        }),
      );
    }
    return _elige(
      'Cartas de una desconocida',
      '${c.nombre} se escribe con quien le donó la médula. Tiene su foto en la nevera.\nLa tuya ya no está.',
      ('Pedirle perdón', () {
        _bien(h, c, 18);
        asi(Rasgo.humildad, 7);
        return _y(['«Tuviste miedo. Yo también.»', _deja(this, moral: 6)]);
      }),
      ('No sacar el tema', () {
        _mal(h, c, 8);
        return _y(['Habláis del tiempo. Se os da muy bien.', _deja(this, moral: -5)]);
      }),
    );
  }

  // ── UNA LITERA ────────────────────────────────────────────────────────────

  _Escena _elSobrino(Historia h, Cercano c) {
    final int internado = _pago(0.04, 300, 2600);
    return _elige(
      'Una litera en el salón',
      '${c.nombre} se va un año a trabajar fuera. Tiene un hijo de nueve años y nadie con quien dejarlo.\n«Solo me fío de ti.»',
      ('Que se venga contigo', () {
        c.acercar(20);
        if (vida.conPareja) _tension(8);
        asi(Rasgo.responsabilidad, 6);
        _sigue(h, 170, 20, {'fue': 1});
        return _y(['Trae un pez y una lista de cosas que no come.', _deja(this, moral: 5, ritmo: -12, meses: 12, porque: 'Tu sobrino, en casa')]);
      }),
      ('Decirle que no puedes', () {
        _mal(h, c, 20);
        return _y(['No se va. Pierde el trabajo y no te lo dice hasta mucho después.', _deja(this, moral: -6)]);
      }),
      ('Pagarle un internado', () {
        pagarCadaMes('El colegio de tu sobrino', -internado, 12);
        c.acercar(-4);
        _sigue(h, 170, 20, {'fue': 2});
        return _y(['Buen colegio y buenas vistas. Pagarás ${enDolares(internado)} al mes, un año.', _deja(this, moral: -1)]);
      }),
    );
  }

  _Escena _elSobrinoDespues(Historia h, Cercano c, int via) => via == 1
      ? _elige(
          'El pez se queda',
          '${c.nombre} ha vuelto a por él. El crío ha crecido cuatro dedos y ya no pide permiso para abrir la nevera.\nNo quiere soltar la litera.',
          ('Que venga los veranos', () {
            _bien(h, c, 8);
            return _y(['Deja el pez de garantía.', _deja(this, moral: 9)]);
          }),
          ('Despedirte en el portal', () {
            _bien(h, c, 2, Desenlace.respeto);
            dejarDeNotar('Tu sobrino, en casa');
            return _y(['La casa vuelve a ser grande. Demasiado.', _deja(this, moral: -5, disciplina: 2)]);
          }),
        )
      : _elige(
          'Habla de usted',
          'Un año de internado. El hijo de ${c.nombre} te da la mano y dice «gracias por todo, señor».',
          ('Llevártelo a entrenar un sábado', () {
            _bien(h, c, 10);
            return _y(['Al tercer saco se ríe. Al quinto te tutea.', _deja(this, moral: 6)]);
          }),
          ('Darle la mano', () {
            _mal(h, c, 5, Desenlace.respeto);
            return _y(['Aprieta bien. Se lo han enseñado allí.', _deja(this, moral: -3)]);
          }),
        );

  // ── TU PADRE ──────────────────────────────────────────────────────────────

  _Escena _tuPadre(Historia h, Cercano c) {
    final String? jefe = entrenadorPrincipal?.nombre;
    if (scheduledFight == null || jefe == null) return _cerrar(h);
    return _elige(
      'Una toalla al hombro',
      'Tu padre quiere estar en tu esquina. No ha pisado un gimnasio en su vida.\n$jefe resopla. «En la esquina se trabaja.»',
      ('Que esté', () {
        c.acercar(18);
        estadoDe(jefe).lealtad = (estadoDe(jefe).lealtad - 8).clamp(0, 100);
        _sigueTrasPelear(h, {'fue': 1});
        return _y(['Ensaya en casa con un cubo y una esponja.', _deja(this, moral: 9), pelearPeor(2, 3, 'Tu padre, en la esquina')]);
      }),
      ('En primera fila, no en la esquina', () {
        c.acercar(3);
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['Dice que lo entiende. Pregunta si desde ahí se oye lo que te dicen.', _deja(this, moral: 1)]);
      }),
      ('Que lo vea en casa', () {
        _mal(h, c, 15);
        return _y(['Ya había planchado la camiseta.', _deja(this, moral: -5, disciplina: 1)]);
      }),
    );
  }

  _Escena _tuPadreDespues(Historia h, Cercano c, int via) => _trasPelear(h, (gano, r) => via == 1
      ? _elige(
          gano ? 'Gritó más que nadie' : 'Tenía la toalla en la mano',
          gano ? 'No dijo nada útil en toda la noche. Y ganaste.\nTu padre no se quita el pase del cuello.' : 'Tu padre quiso tirarla en el segundo asalto. Le sujetaron el brazo.\nDesde entonces no duerme.',
          ('Que vuelva la próxima', () {
            _bien(h, c, 10);
            return _y([gano ? 'Ya tiene sitio en la furgoneta.' : '«¿Y si la tiro?» «Pues la tiras, papá.»', _deja(this, moral: 6)]);
          }),
          ('Con una vez basta', () {
            _bien(h, c, gano ? 1 : 7, Desenlace.respeto);
            dejarDePelearPeor('Tu padre, en la esquina');
            return _y([gano ? 'Devuelve la esponja, seca y doblada.' : 'Respira por primera vez en una semana.', _deja(this, moral: gano ? -2 : 3, disciplina: 1)]);
          }),
        )
      : _elige(
          'Fila uno, asiento siete',
          gano ? 'Tu padre se quedó de pie toda la pelea. Le llamaron la atención cuatro veces.' : 'Cuando caíste, tu padre se levantó y nadie le dijo que se sentara.',
          ('Subirle a la jaula contigo', () {
            _bien(h, c, 12);
            gestoAnte(Mirada.aficion, 3);
            return _y(['No sabe dónde poner las manos. Las pone en tu cara.', _deja(this, moral: 7)]);
          }),
          ('Buscarle en el pasillo', () {
            _bien(h, c, 8);
            return _y(['«Ahora ya sé qué te dicen.»', _deja(this, moral: 5)]);
          }),
        ));

  // ── REPOSO ────────────────────────────────────────────────────────────────

  _Escena _reposo(Historia h, Cercano c) {
    final int faltan = vida.bebeEnCamino;
    if (!vida.conPareja || faltan == 0) return _cerrar(h);
    final int ayuda = _pago(0.05, 350, 3500);
    final Cercano? madre = casa.estan.where((x) => x.papel == Papel.madre).firstOrNull;
    final int nace = faltan * 15 + 4;
    return _elige(
      'Reposo absoluto',
      '${c.nombre} no puede levantarse de la cama hasta que nazca. ${faltan == 1 ? 'Queda un mes.' : 'Quedan $faltan meses.'}\n$_yHayPelea',
      ('Quedarte en casa', () {
        _tension(-24);
        c.acercar(16);
        asi(Rasgo.lealtad, 6);
        final String pelea = parar(12, 'En casa, con ella');
        _sigue(h, nace, 4, {'fue': 1});
        return _y(['Aprendes a cocinar tres cosas. Las tres, sosas.', pelea.trimRight(), _deja(this, moral: 4, ritmo: -25, meses: faltan, porque: 'El reposo')]);
      }),
      ('Contratar a alguien', () {
        _tension(12);
        c.acercar(-6);
        pagarCadaMes('Ayuda en casa', -ayuda, faltan);
        _sigue(h, nace, 4, {'fue': 0});
        return _y(['Cuesta ${enDolares(ayuda)} al mes. ${c.nombre} le cuenta a ella cómo se encuentra.', _deja(this, moral: -3)]);
      }),
      madre == null
          ? null
          : ('Que venga tu madre', () {
              _tension(6);
              madre.acercar(5);
              _sigue(h, nace, 4, {'fue': 2});
              return _y(['${madre.nombre} cambia de sitio todos los platos. A la semana, las dos se han aliado contra ti.', _deja(this, ritmo: -6, meses: faltan, porque: 'El reposo')]);
            }),
    );
  }

  _Escena _reposoDespues(Historia h, Cercano c, int via) {
    if (vida.bebeEnCamino > 0) return _espera(h, 8);
    if (!vida.conPareja) return _cerrar(h);
    return _elige(
      'Las cuatro de la mañana',
      via == 1 ? 'Ya está aquí, y duerme encima de ti. No te atreves a moverte.\nEl gimnasio abre dentro de dos horas.' : 'Ya está aquí. ${c.nombre} se levanta otra vez, despacio, para no despertarte.\nNo estás dormido.',
      ('Quedarte esa hora despierto', () {
        _bien(h, c, 12);
        return _y(['Le cuentas tu última pelea. Se duerme en el primer asalto.', _deja(this, moral: 8, fatiga: 7, ritmo: -8, meses: 4, porque: 'Noches de biberón')]);
      }),
      ('Dormir, que mañana entrenas', () {
        _mal(h, c, via == 1 ? 6 : 14);
        return _y(['Entrenas bien. Vuelves y la cocina está a oscuras.', _deja(this, moral: -4, ritmo: 8, meses: 4, porque: 'El gimnasio, lo primero')]);
      }),
    );
  }

  // ── OTRO MES QUE NO ───────────────────────────────────────────────────────

  _Escena _noLlega(Historia h, Cercano c) {
    if (!vida.conPareja || vida.bebeEnCamino > 0) return _cerrar(h);
    return _elige(
      'Otro mes que no',
      'Lleváis un año intentándolo. El médico habla de un tratamiento largo y caro.\n${c.nombre} ha dejado de decirte cuándo llora.',
      ('Empezar el tratamiento', () {
        _tension(-8);
        c.acercar(8);
        _sigue(h, 45, 25, {'v': _suerte(55) ? 1 : 0});
        return _y(['Un calendario en la nevera, con más citas que entrenamientos.', _deja(this, dinero: -_alcanza(_pago(0.25, 4000, 18000)), fatiga: 5, ritmo: -8, meses: 4, porque: 'El tratamiento')]);
      }),
      ('Esperar un poco más', () {
        _tension(9);
        _sigue(h, 70, 30, {'v': _suerte(25) ? 1 : 0});
        return _y(['«Un poco más.» Lo repite muy bajito, como si contara.', _deja(this, moral: -3)]);
      }),
      ('Decirle que con vosotros dos basta', () {
        final bool bien = _suerte(c.cerca.clamp(25, 75));
        bien ? _bien(h, c, 12) : _mal(h, c, 16);
        return _y([bien ? 'Tarda mucho en contestar. Luego quita el calendario de la nevera.' : '«A ti te basta.»', _deja(this, moral: bien ? 5 : -6)]);
      }),
    );
  }

  _Escena _noLlegaDespues(Historia h, Cercano c, bool v) {
    if (!vida.conPareja || vida.bebeEnCamino > 0 || vida.hijos > 0) return _cerrar(h);
    if (v) {
      return _elige(
        'Dos rayas',
        '${c.nombre} ha dejado la prueba encima de tus guantes.\nVais a ser padres.',
        ('Llamar a todo el mundo', () {
          vida.bebeEnCamino = 7;
          _bien(h, c, 14);
          return _y(['Son las seis de la mañana. Nadie se enfada.', _deja(this, moral: 14, seguidores: _fans(0.02))]);
        }),
        ('No decir nada todavía', () {
          vida.bebeEnCamino = 7;
          _bien(h, c, 18);
          return _y(['Un secreto entre dos. Entrenas sonriendo y nadie sabe por qué.', _deja(this, moral: 12)]);
        }),
      );
    }
    return _elige(
      'La llamada fue corta',
      '«Lo sentimos.» ${c.nombre} deja el teléfono en la mesa y se pone a fregar un plato limpio.',
      ('Volver a intentarlo', () {
        final bool sale = _suerte(42);
        if (sale) vida.bebeEnCamino = 7;
        sale ? _bien(h, c, 14) : _mal(h, c, 6, Desenlace.respeto);
        return _y([sale ? 'La segunda vez la llamada es larga. Vais a ser padres.' : 'La segunda duele menos. O eso decís.', _deja(this, dinero: -_alcanza(_pago(0.25, 4000, 18000)), moral: sale ? 14 : -9)]);
      }),
      ('Parar aquí', () {
        _tension(6);
        c.acercar(5);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Guardáis la cuna en casa de sus padres, por si alguien la necesita.', _deja(this, moral: -7)]);
      }),
    );
  }

  // ── A LA UNA Y MEDIA ──────────────────────────────────────────────────────

  _Escena _mensajes(Historia h, Cercano c) {
    if (!vida.conPareja) return _cerrar(h);
    return _elige(
      'Un mensaje a la una y media',
      'Alguien de la promotora te escribe cada noche. Al principio era por trabajo.\n${c.nombre} duerme a tu lado.',
      ('Enseñárselo', () {
        _tension(10);
        c.acercar(5);
        asi(Rasgo.lealtad, 6);
        _sigue(h, 50, 30, {'fue': 1, 'v': 0});
        return _y(['Lo lee entero. Te devuelve el teléfono y te da la espalda, pero no se levanta.', _deja(this, moral: -2)]);
      }),
      ('Borrarlo y no contestar', () {
        _sigue(h, 50, 30, {'fue': 0, 'v': _suerte(30) ? 1 : 0});
        return _y(['Dejan de llegar a la semana. Tú sigues mirando la pantalla.', _deja(this, moral: -2, disciplina: 1)]);
      }),
      ('Contestar', () {
        _tension(6);
        asi(Rasgo.impulsividad, 6);
        _sigue(h, 50, 30, {'fue': 2, 'v': _suerte(68) ? 1 : 0});
        return _y(['Os reís mucho. Cada vez más tarde.', _deja(this, moral: 6, fatiga: 4)]);
      }),
    );
  }

  _Escena _mensajesDespues(Historia h, Cercano c, int via, bool v) {
    if (!vida.conPareja) return _cerrar(h);
    String seAcaba(String frase) {
      acabarHistoria(h, Desenlace.distancia);
      final String reparto = separarse();
      return _y([frase, 'Lo dejáis.', reparto, _deja(this, moral: -16, ritmo: -12, meses: 4, porque: 'Una casa vacía')]);
    }

    if (v) {
      return _elige(
        'La pantalla encendida',
        '${c.nombre} ha leído en diez minutos lo de los últimos meses.\n${via == 2 ? 'Está sentada en la cama, con el abrigo puesto.' : '«No contestaste. Pero tampoco me lo dijiste.»'}',
        ('Contarlo todo', () {
          if (_suerte(via == 2 ? 38 : 82)) {
            vida.tension = max(vida.tension, 55);
            c.acercar(-8);
            asi(Rasgo.humildad, 6);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['No te perdona. Se queda, que es otra cosa.', _deja(this, moral: -6)]);
          }
          return seAcaba('Escucha hasta el final. Luego coge las llaves.');
        }),
        ('Decir que no es nada', () {
          if (_suerte(via == 2 ? 15 : 55)) {
            vida.tension = max(vida.tension, 72);
            c.acercar(-18);
            acabarHistoria(h, Desenlace.distancia);
            return _y(['Dice que te cree. Duerme en el sofá.', _deja(this, moral: -5)]);
          }
          return seAcaba('«Nada son cuatrocientos mensajes.»');
        }),
      );
    }
    if (via == 1) {
      return _elige(
        'La mesa de al lado',
        'Cena de la promotora. Quien te escribía está dos mesas más allá.\n${c.nombre} te coge la mano por debajo del mantel, un poco fuerte.',
        ('Ir juntos a saludar', () {
          _bien(h, c, 14);
          return _y(['Dos besos, cuatro frases y ni un mensaje más.', _deja(this, moral: 6)]);
        }),
        ('Iros antes del postre', () {
          _bien(h, c, 9);
          return _y(['Acabáis comiendo en un puesto de la calle, muy bien vestidos.', _deja(this, moral: 4, promotora: -3)]);
        }),
      );
    }
    return _elige(
      'Nadie más lo sabe',
      'Ya no escribe. Se ha ido a otra empresa y se ha llevado la historia.\n${c.nombre} te pregunta por qué estás tan callado.',
      ('Contárselo ahora', () {
        _tension(14);
        c.acercar(6);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Duele igual que si hubiera sido ayer. Pero ya no pesa.', _deja(this, moral: 3)]);
      }),
      ('Decirle que es cansancio', () {
        acabarHistoria(h, Desenlace.pasado);
        pesarCadaMes(-2, 12, 'Lo que no le contaste');
        return _y(['Te prepara un baño caliente. Es lo peor que podía hacer.', _deja(this, moral: -5)]);
      }),
    );
  }

  // ── DEJAR EL INSTITUTO ────────────────────────────────────────────────────

  _Escena _instituto(Historia h, Cercano c) => _elige(
        'Igual que tú',
        '${c.nombre} quiere dejar el instituto y entrenar todo el día.\nLe ha enseñado a su tutor una entrevista tuya. «Mi padre dijo que las clases no le sirvieron.»',
        ('Que acabe, y no hay más que hablar', () {
          c.acercar(-13);
          c.cosas
            ..add('hablando')
            ..remove('defenderse');
          _sigue(h, 90, 40, {'fue': 0, 'v': 1});
          return _y(['Da un portazo que ha aprendido de ti.', _deja(this, moral: -3)]);
        }),
        ('Que entrene contigo', () {
          c.acercar(17);
          c.cosas
            ..add('defenderse')
            ..remove('hablando');
          _sigue(h, 60, 30, {'fue': 1, 'v': _suerte(60) ? 1 : 0});
          return _y(['A las siete ya está en la puerta. Eso no se enseña.', _deja(this, moral: 7, ritmo: -6, meses: 8, porque: 'Entrenar con tu hijo')]);
        }),
        ('Un trato: aprobar y entrenar', () {
          c.acercar(4);
          c.cosas.add('defenderse');
          _sigue(h, 90, 40, {'fue': 2, 'v': _suerte(52) ? 1 : 0});
          return _y(['Lo escribís en una venda y firmáis los dos.', _deja(this, moral: 3)]);
        }),
      );

  _Escena _institutoDespues(Historia h, Cercano c, int via, bool v) {
    if (via == 0) {
      return _elige(
        'Una foto con birrete',
        '${c.nombre} ha acabado. En la foto no sonríe.\n«Ya está. ¿Contento?»',
        ('Preguntarle qué quiere hacer él', () {
          _bien(h, c, 16);
          return _y(['Nadie se lo había preguntado. Habláis hasta la hora de cenar.', _deja(this, moral: 7)]);
        }),
        ('Decirle que algún día te lo agradecerá', () {
          _mal(h, c, 7, Desenlace.respeto);
          return _y(['Puede que sí. Hoy no es ese día.', _deja(this, moral: -3)]);
        }),
      );
    }
    if (via == 1) {
      return _elige(
        v ? 'La primera ceja abierta' : 'No es lo suyo',
        v ? 'Sparring de verdad. ${c.nombre} vuelve con seis puntos y sonriendo.\n«¿Lo has visto, papá?»' : '${c.nombre} se tapa los ojos cuando vienen los golpes. Lo ha visto todo el gimnasio.\nÉl todavía no.',
        ('Que siga', () {
          v ? _bien(h, c, 9) : _mal(h, c, 11);
          return _y([v ? 'Lo has visto. No vas a olvidarlo, y no sabes si es bueno.' : 'Le noquea un chico más pequeño. Tarda un mes en volver a mirarte.', _deja(this, moral: v ? 6 : -9)]);
        }),
        ('Pararlo hoy', () {
          c.cosas
            ..remove('defenderse')
            ..add('hablando');
          v ? _mal(h, c, 14) : _bien(h, c, 3, Desenlace.respeto);
          dejarDeNotar('Entrenar con tu hijo');
          return _y([v ? 'Se queda con los puntos y sin la explicación.' : 'Llora de rabia. O de alivio.', _deja(this, moral: v ? -4 : 2)]);
        }),
      );
    }
    return _elige(
      'Las notas de junio',
      v ? '${c.nombre} deja las notas encima de tus guantes. Todo aprobado.\nY un papel más: la venda que firmasteis.' : 'Tres suspensos. ${c.nombre} lleva la venda firmada en la mano.\n«Tú también has perdido y sigues.»',
      ('Cumplir el trato', () {
        if (v) {
          _bien(h, c, 14);
          return _y(['Le regalas tus primeras guantillas. Le quedan bien.', _deja(this, moral: 9)]);
        }
        c.cosas.remove('defenderse');
        _mal(h, c, 9, Desenlace.respeto);
        return _y(['Sin aprobar no se entrena. Lo dice la venda.', _deja(this, moral: -3, disciplina: 1)]);
      }),
      (v ? 'Pedirle un curso más' : 'Hacer la vista gorda', () {
        v ? _mal(h, c, 15) : _bien(h, c, 9);
        if (v) c.cosas.remove('defenderse');
        return _y([v ? 'Rompe la venda en dos. Te deja tu mitad.' : 'Entrena como un loco. Los libros, debajo de la cama.', _deja(this, moral: v ? -7 : 4)]);
      }),
    );
  }

  // ── LA PUERTA NO ESTABA FORZADA ───────────────────────────────────────────

  _Escena _entran(Historia h, Cercano c) {
    final int falta = max(500, min(_pago(0.25, 1000, 25000), (money * 0.2 / 100).round() * 100));
    return _elige(
      'La puerta no estaba forzada',
      'Te han vaciado la casa. Faltan ${enDolares(falta)}, y quien entró sabía dónde estaba la llave.\n${c.nombre} tiene un primo que debe dinero.',
      ('Denunciar al primo', () {
        c.acercar(-20);
        _sigue(h, 35, 20, {'fue': 1, 'd': falta, 'v': _suerte(52) ? 1 : 0});
        return _y(['Se lo llevan delante de su madre.', _deja(this, dinero: -falta, moral: -4)]);
      }),
      ('Hablarlo antes con ${c.nombre}', () {
        c.acercar(-5);
        _sigue(h, 35, 20, {'fue': 0, 'd': falta, 'v': 1});
        return _y(['Se queda blanco. «Dame unos días.»', _deja(this, dinero: -falta, moral: -2)]);
      }),
      ('Cambiar la cerradura y callarte', () {
        _mal(h, c, 6, Desenlace.pasado);
        return _y(['Le miras las manos cada vez que viene. Él se da cuenta.', _deja(this, dinero: -falta, moral: -6)]);
      }),
    );
  }

  _Escena _entranDespues(Historia h, Cercano c, int via, bool v) {
    final int falta = h.datos['d'] ?? 1000;
    if (via == 0) {
      return _elige(
        'Un sobre debajo de la puerta',
        'Dentro está casi todo. ${c.nombre} no dice de dónde lo ha sacado.\nHa vendido la moto.',
        ('Cogerlo', () {
          _mal(h, c, 4, Desenlace.respeto);
          return _y(['Es tuyo. Eso te repites.', _deja(this, dinero: (falta * 0.8 / 100).round() * 100, moral: -2)]);
        }),
        ('Devolverle la mitad', () {
          _bien(h, c, 18);
          return _y(['No quiere cogerlo. Se lo metes en el bolsillo, como cuando erais críos.', _deja(this, dinero: (falta * 0.4 / 100).round() * 100, moral: 7)]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Era él',
        'Encuentran tus cosas en su garaje. ${c.nombre} no ha vuelto a llamar.\nHabía dado la cara por su primo.',
        ('Ir a buscarle', () {
          _bien(h, c, 20, Desenlace.respeto);
          return _y(['«Tenías razón, y ojalá no.»', _deja(this, dinero: (falta * 0.7 / 100).round() * 100, moral: 4)]);
        }),
        ('Esperar a que llame él', () {
          _mal(h, c, 9);
          return _y(['No llama. Tenías razón, y no sirve de nada.', _deja(this, dinero: (falta * 0.7 / 100).round() * 100, moral: -4)]);
        }),
      );
    }
    return _elige(
      'No fue él',
      'Fue el del seguro de la caldera. El primo de ${c.nombre} perdió el trabajo por aquella tarde.',
      ('Pedirles perdón y ayudarle', () {
        _bien(h, c, 17, Desenlace.respeto);
        asi(Rasgo.humildad, 6);
        return _y(['Te abre la madre. No te deja entrar, pero coge el sobre.', _deja(this, dinero: -_alcanza(_pago(0.08, 500, 8000)), moral: 2)]);
      }),
      ('Cualquiera habría pensado lo mismo', () {
        _mal(h, c, 22);
        return _y(['«Cualquiera no. Tú.»', _deja(this, moral: -8)]);
      }),
    );
  }

  // ── TRESCIENTAS PÁGINAS ───────────────────────────────────────────────────

  _Escena _elLibro(Historia h, Cercano c) {
    final int todo = _pago(0.7, 9000, 180000), poco = _pago(0.2, 3000, 40000);
    return _elige(
      'El capítulo cuatro',
      'Una editorial quiere tu vida entera. Por el capítulo cuatro pagan el triple.\n${c.nombre} sale en él, y no sale bien.',
      ('Contarlo todo', () {
        c.acercar(-20);
        asi(Rasgo.ambicion, 4);
        _sigue(h, 50, 30, {'fue': 1});
        return _y(['Número uno en ventas la primera semana.', _deja(this, dinero: todo, seguidores: _fans(0.08), moral: -2)]);
      }),
      ('Quitar ese capítulo', () {
        _bien(h, c, 10);
        return _y(['Del tres se pasa al cinco. Los lectores preguntan.', _deja(this, dinero: poco, seguidores: _fans(0.02))]);
      }),
      ('Enseñárselo antes', () {
        final bool bien = _suerte(c.cerca.clamp(20, 70));
        c.acercar(bien ? 9 : -9);
        acabarHistoria(h, Desenlace.respeto);
        return _y([bien ? '«Es verdad. Ponlo.» Solo cambia una palabra.' : 'Lo lee dos veces y lo rompe. El libro sale sin él.', _deja(this, dinero: bien ? todo : poco, moral: bien ? 5 : -3)]);
      }),
    );
  }

  _Escena _elLibroDespues(Historia h, Cercano c) => _elige(
        'Lo ha leído en el autobús',
        '${c.nombre} se bajó cuatro paradas antes. Una señora le reconoció por el libro.\nVan a imprimir más.',
        ('Quitarlo de la segunda edición', () {
          _bien(h, c, 17, Desenlace.respeto);
          return _y(['Cuesta dinero y no borra lo leído. Pero lo has hecho.', _deja(this, dinero: -_alcanza(_pago(0.15, 2000, 30000)), moral: 4)]);
        }),
        ('Dejarlo como está', () {
          _mal(h, c, 14);
          gestoAnte(Mirada.historia, 5);
          return _y(['Los críticos dicen que es valiente. Tu gente no dice nada.', _deja(this, moral: -5, seguidores: _fans(0.03))]);
        }),
      );

  // ── LETRAS DE DOS METROS ──────────────────────────────────────────────────

  _Escena _elPabellon(Historia h, Cercano c) {
    final int pagan = _pago(0.9, 12000, 250000);
    return _elige(
      'Tu nombre, en letras de dos metros',
      'Quieren que seas la imagen de un centro deportivo. Lo levantan donde jugabais de críos.\nLa familia de ${c.nombre} vive ahí, y tiene que irse.',
      ('Firmar', () {
        c.acercar(-22);
        gestoAnte(Mirada.aficion, -7);
        gestoAnte(Mirada.comercial, 5);
        _sigue(h, 80, 40, {'fue': 1, 'd': pagan});
        return _y(['Las letras son preciosas. Se ven desde la ventana de los que se van.', _deja(this, dinero: pagan, moral: -5)]);
      }),
      ('No poner tu nombre', () {
        _bien(h, c, 12);
        gestoAnte(Mirada.comercial, -4);
        return _y(['Lo construyen igual, con el nombre de otro.', _deja(this, moral: 3)]);
      }),
      ('Firmar solo si les dan otra casa', () {
        c.acercar(4);
        _sigue(h, 80, 40, {'fue': 2, 'd': pagan ~/ 2, 'v': _suerte(55) ? 1 : 0});
        return _y(['Aceptan demasiado rápido. Te pagan la mitad.', _deja(this, dinero: pagan ~/ 2)]);
      }),
    );
  }

  _Escena _elPabellonDespues(Historia h, Cercano c, int via, bool v) {
    final int cobraste = h.datos['d'] ?? 0;
    if (via == 1) {
      return _elige(
        'La inauguración',
        'Hay una cinta, un alcalde y doscientas personas con pancartas.\n${c.nombre} sostiene una. Lleva tu nombre, y no es un halago.',
        ('Dar la cara', () {
          _bien(h, c, 9, Desenlace.respeto);
          gestoAnte(Mirada.aficion, 4);
          return _y(['Te gritan veinte minutos. Contestas a los que preguntan.', _deja(this, moral: -6)]);
        }),
        ('Entrar por detrás', () {
          _mal(h, c, 14);
          return _y(['En la foto sales cortando la cinta. Al fondo se leen las pancartas.', _deja(this, moral: -3, seguidores: -_fans(0.03))]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Las llaves nuevas',
        'Cumplieron. ${c.nombre} te enseña el piso: dos habitaciones y un balcón.\nSu madre ha puesto la mesa.',
        ('Quedarte a comer', () {
          _bien(h, c, 14);
          return _y(['Repites tres veces. No te dejan levantarte.', _deja(this, moral: 9)]);
        }),
        ('Comprarles los muebles', () {
          _bien(h, c, 10);
          return _y(['Protestan. Eligen el sofá más feo de la tienda.', _deja(this, dinero: -_alcanza(_pago(0.05, 800, 9000)), moral: 6)]);
        }),
      );
    }
    return _elige(
      'La letra que no leíste',
      '«Se estudiará la recolocación.» La han estudiado, y es que no.\n${c.nombre} duerme en casa de una tía. Las letras ya están puestas.',
      ('Romper el acuerdo', () {
        _bien(h, c, 15, Desenlace.respeto);
        gestoAnte(Mirada.aficion, 8);
        gestoAnte(Mirada.comercial, -8);
        return _y(['Devuelves el dinero y descuelgan tu nombre letra a letra.', _deja(this, dinero: -cobraste, moral: 5)]);
      }),
      ('Callarte', () {
        _mal(h, c, 24);
        return _y(['Hiciste lo que pudiste. Suena bien hasta que lo oyes.', _deja(this, moral: -9)]);
      }),
    );
  }

  // ── DOSCIENTOS MENSAJES ───────────────────────────────────────────────────

  _Escena _losInsultos(Historia h, Cercano c) {
    final int pierdes = _fans(0.18);
    return _elige(
      'Una foto de su portal',
      '${c.nombre} ha recibido doscientos mensajes por algo que dijiste tú. Tres llevan una foto de su portal.\nTe lo enseña sin decir nada.',
      ('Cerrar tus cuentas', () {
        c.acercar(14);
        gestoAnte(Mirada.comercial, -6);
        _sigue(h, 50, 25, {'fue': 1, 'd': pierdes});
        return _y(['Silencio. El teléfono deja de vibrar encima de la mesa.', _deja(this, seguidores: -pierdes, moral: 5)]);
      }),
      ('Contestar uno por uno', () {
        c.acercar(-10);
        asi(Rasgo.impulsividad, 5);
        _sigue(h, 25, 15, {'fue': 0});
        return _y(['Trescientas respuestas en una noche. La gente aplaude. Los otros, también.', _deja(this, seguidores: _fans(0.04), moral: -5, fatiga: 7)]);
      }),
      ('Denunciar y buscarle otra casa', () {
        _bien(h, c, 9, Desenlace.respeto);
        return _y(['Se muda en una semana, con la mitad de sus cosas.', _deja(this, dinero: -_alcanza(_pago(0.12, 1500, 20000)), moral: -2)]);
      }),
    );
  }

  _Escena _losInsultosDespues(Historia h, Cercano c, int via) {
    if (via == 1) {
      final int vuelven = ((h.datos['d'] ?? 0) * 0.6 / 100).round() * 100;
      return _elige(
        'Tres meses de silencio',
        'Duermes mejor. Tu representante, no: dos marcas han preguntado si sigues vivo.\n${c.nombre} dice que hagas lo que quieras.',
        ('Volver a abrirlas', () {
          _mal(h, c, 5, Desenlace.respeto);
          gestoAnte(Mirada.comercial, 5);
          return _y(['Vuelven casi todos. Los de antes, también.', _deja(this, seguidores: vuelven, moral: -4)]);
        }),
        ('Dejarlas cerradas', () {
          _bien(h, c, 9);
          return _y(['Lees un libro entero. No recordabas cómo era.', _deja(this, moral: 7, disciplina: 2)]);
        }),
      );
    }
    return _elige(
      'Uno ha llamado al timbre',
      'Un chico de veinte años, con gorra. ${c.nombre} no abrió. Él se quedó una hora.\nSabes dónde vive.',
      ('Ir tú', () {
        _mal(h, c, 9);
        gestoAnte(Mirada.promotores, -9);
        gestoAnte(Mirada.medios, -6);
        return _y(['Abre su madre. Te grabó un vecino, y lo que se ve es a un luchador en la puerta de una señora.', _deja(this, promotora: -12, moral: -7)]);
      }),
      ('Ir a la policía', () {
        _bien(h, c, 11, Desenlace.respeto);
        return _y(['Tres horas de sala de espera, los dos, compartiendo una bolsa de patatas.', _deja(this, moral: 2, fatiga: 3)]);
      }),
    );
  }

  // ── TU CARA, SIN TI ───────────────────────────────────────────────────────

  _Escena _tuCara(Historia h, Cercano c) => _elige(
        'Eres tú, y no eres tú',
        'Un anuncio usa tu cara y tu voz para vender un curso que no existe.\n${c.nombre} lo ha comprado. «Es que lo decías tan convencido…»',
        ('Llevarles a juicio', () {
          _sigue(h, 80, 40, {'v': _suerte(52) ? 1 : 0});
          return _y(['Tu abogado pregunta cómo se demuestra que uno no ha dicho algo.', _deja(this, dinero: -_alcanza(_pago(0.15, 2000, 25000)))]);
        }),
        ('Reírte de ello en las redes', () {
          _mal(h, c, 9, Desenlace.respeto);
          return _y(['Cuatro millones de reproducciones. ${c.nombre} no se ríe.', _deja(this, seguidores: _fans(0.07), moral: 3)]);
        }),
        ('Devolver el dinero a los que picaron', () {
          _bien(h, c, 12);
          gestoAnte(Mirada.aficion, 11);
          asi(Rasgo.generosidad, 6);
          return _y(['Son más de los que creías. Te escriben todos.', _deja(this, dinero: -_alcanza(_pago(0.4, 5000, 70000)), moral: 5)]);
        }),
      );

  _Escena _tuCaraDespues(Historia h, Cercano c, bool v) => v
      ? _elige(
          'Les han encontrado',
          'Dos hermanos, en un piso de estudiantes. Uno llevaba tu camiseta.\nEl juez te pregunta qué quieres pedir.',
          ('Todo lo que marque la ley', () {
            _bien(h, c, 4, Desenlace.respeto);
            return _y(['Pagan, y uno deja la carrera.', _deja(this, dinero: _pago(0.4, 6000, 80000), moral: -2)]);
          }),
          ('Que devuelvan lo que quitaron', () {
            _bien(h, c, 9);
            gestoAnte(Mirada.aficion, 6);
            return _y(['${c.nombre} recibe su dinero y una carta de disculpa con faltas.', _deja(this, moral: 6)]);
          }),
        )
      : _elige(
          'Archivado',
          'La empresa está en un país que no contesta cartas. Hay un anuncio nuevo.\nEsta vez vendes colchones.',
          ('Grabar tu propio vídeo, sin guion', () {
            _bien(h, c, 6);
            return _y(['Se nota que eres tú: te equivocas dos veces.', _deja(this, seguidores: _fans(0.05), moral: 4)]);
          }),
          ('Dejarlo', () {
            _mal(h, c, 5, Desenlace.pasado);
            gestoAnte(Mirada.comercial, -5);
            return _y(['Un señor te para por la calle para reclamarte un colchón.', _deja(this, moral: -6)]);
          }),
        );

  // ── UNA CARA CONOCIDA ENFRENTE ────────────────────────────────────────────

  _Escena _laOtraEsquina(Historia h, Cercano c) {
    final sf = scheduledFight;
    if (sf == null) return _cerrar(h);
    final String rival = sf.opponent.name;
    void leConoce() => consecuencias.teConocen[idDe(sf.opponent)] = mesDeHoy + 6;
    return _elige(
      'Una cara conocida enfrente',
      '$rival ha fichado a ${c.nombre} para su esquina.\nTe enseñó a dar el primer puñetazo. Sabe lo que haces cuando te cansas.',
      ('Pedirle que no vaya', () {
        final bool cede = _suerte((c.cerca - 5).clamp(15, 80));
        c.acercar(cede ? -8 : -14);
        if (!cede) leConoce();
        _sigueTrasPelear(h, {'fue': cede ? 1 : 0});
        return _y([cede ? '«Me hacía falta ese dinero.» Lo rechaza igual.' : '«Me hace falta ese dinero.» Estará allí, y ya les ha contado cómo te mueves.', _deja(this, moral: -3)]);
      }),
      ('Cambiar lo que él conoce', () {
        c.acercar(-3);
        _sigueTrasPelear(h, {'fue': 2});
        return _y(['Seis semanas aprendiendo a no ser tú.', _deja(this, fatiga: 12, iq: 1, moral: -2)]);
      }),
      ('Desearle suerte', () {
        c.acercar(9);
        leConoce();
        asi(Rasgo.generosidad, 5);
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['«Voy a hacer bien mi trabajo.» «Ya lo sé.» $rival ya sabe cómo te mueves.', _deja(this, moral: 4)]);
      }),
    );
  }

  _Escena _laOtraEsquinaDespues(Historia h, Cercano c, int via) => _trasPelear(
        h,
        (gano, r) => _elige(
          via == 1 ? 'El trabajo que no cogió' : 'El pasillo de los vestuarios',
          via == 1
              ? '${c.nombre} vio tu pelea contra ${r.opponentName} en un bar. Le han cortado la luz.\nNo te lo cuenta él.'
              : gano ? '${c.nombre} ha perdido contra ti. Te espera apoyado en la pared, con la toalla de otro.' : '${c.nombre} te ha ganado con lo que te enseñó. No sabe si acercarse.',
          (via == 1 ? 'Pagarle lo que perdió' : 'Darle un abrazo', () {
            _bien(h, c, 16);
            return _y([via == 1 ? 'Protesta, cuenta los billetes y se le mojan los ojos.' : '«Has bajado la derecha en el segundo.»', _deja(this, dinero: via == 1 ? -_alcanza(_pago(0.08, 600, 9000)) : 0, moral: 7)]);
          }),
          (via == 1 ? 'Darle las gracias' : 'Pasar de largo', () {
            _mal(h, c, via == 1 ? 5 : 20, via == 1 ? Desenlace.respeto : Desenlace.distancia);
            return _y([via == 1 ? '«De nada, chaval.» Cambia de tema deprisa.' : 'Oyes su voz detrás. No te giras.', _deja(this, moral: via == 1 ? -2 : -7)]);
          }),
        ),
      );

  // ── DOS GOLPECITOS ────────────────────────────────────────────────────────

  _Escena _tocaste(Historia h, Fighter f) {
    final String el = f.name;
    if (scheduledFight != null || rivalPedido != null) return _cerrar(h);
    return _elige(
      'Dos golpecitos',
      'Repasas tu victoria contra $el. En un plano se te ve tocar dos veces en su brazo.\nEl árbitro no lo vio. $el, tampoco.',
      ('Contarlo tú', () {
        prometerPelea(el);
        gestoAnte(Mirada.aficion, 10);
        gestoAnte(Mirada.deportiva, 5);
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['La victoria sigue siendo tuya. La próxima es contra $el, y esta vez con todo el mundo mirando tus manos.', _deja(this, promotora: -10, moral: 6)]);
      }),
      ('No decir nada', () {
        _sigue(h, 50, 40, {'v': _suerte(50) ? 1 : 0});
        return _y(['Borras el vídeo. Como si fuera el único.', _deja(this, moral: -5)]);
      }),
      ('Ofrecerle otra pelea sin decir por qué', () {
        prometerPelea(el);
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Nadie entiende que quieras repetir. Será tu próxima pelea.', _deja(this, moral: -1, promotora: 3)]);
      }),
    );
  }

  _Escena _tocasteDespues(Historia h, Fighter f, bool v) {
    final String el = f.name;
    if (v) {
      final bool puede = scheduledFight == null && rivalPedido == null && f.weightClass == currentFighter.weightClass && _ligaDe(f)?.acronym == currentLeague?.acronym;
      return _elige(
        'Treinta segundos de vídeo',
        'Un aficionado lo ha encontrado. Va a cámara lenta, con un círculo alrededor de tu mano.\n$el lo ha compartido sin escribir nada.',
        ('Reconocerlo', () {
          if (puede) prometerPelea(el);
          gestoAnte(Mirada.aficion, -4);
          calentar(el, 10);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['«Toqué. Lo sé desde esa noche.»${puede ? ' Será tu próxima pelea.' : ''}', _deja(this, seguidores: -_fans(0.02), moral: 2)]);
        }),
        ('Decir que te colocabas la mano', () {
          gestoAnte(Mirada.aficion, -14);
          calentar(el, 30);
          acabarHistoria(h, Desenlace.reavivada);
          return _y(['Le ponen música a tu explicación.', _deja(this, seguidores: -_fans(0.06), moral: -8)]);
        }),
      );
    }
    return _elige(
      'Te da la enhorabuena',
      'Te cruzas con $el en un aeropuerto. «Aquella noche fuiste mejor.»\nTe da la mano. La misma del vídeo.',
      ('Contárselo a él', () {
        _gesto(h, TipoDeHecho.respeto);
        acabarHistoria(h, Desenlace.respeto);
        calentar(el, -15);
        return _y(['Se queda callado un rato. «Gracias. Ya puedo dormir.»', _deja(this, moral: 8)]);
      }),
      ('Darle las gracias', () {
        acabarHistoria(h, Desenlace.pasado);
        pesarCadaMes(-2, 12, 'Dos golpecitos');
        return _y(['Embarcas el último.', _deja(this, moral: -6)]);
      }),
    );
  }

  // ── UN VENDAJE DE MÁS ─────────────────────────────────────────────────────

  _Escena _elVendaje(Historia h, Fighter f) {
    final sf = scheduledFight;
    if (sf == null) return _cerrar(h);
    final String el = f.name;
    return _elige(
      'Seco, pesa como una piedra',
      '$el te enseña cómo se vendaba él. Una capa de más, y al secarse la mano es otra.\n«Contra ${sf.opponent.name} te va a hacer falta.»',
      ('Llevarlo así', () {
        asi(Rasgo.ambicion, 6);
        _sigueTrasPelear(h, {'v': _suerte(42) ? 1 : 0});
        return _y(['Golpeas la pared del vestuario. Se queda la marca.', _deja(this, potencia: 3, moral: -3)]);
      }),
      ('Decirle que no', () {
        asi(Rasgo.lealtad, 3);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Se encoge de hombros y tira la venda al cubo.', _deja(this, moral: 3, disciplina: 1)]);
      }),
      ('Contárselo a la comisión', () {
        seVaDelGimnasio(f, 24);
        gestoAnte(Mirada.promotores, 7);
        gestoAnte(Mirada.gimnasio, -12);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['$el ya no entrena aquí. En el vestuario se callan cuando entras.', _deja(this, moral: -4, promotora: 5)]);
      }),
    );
  }

  _Escena _elVendajeDespues(Historia h, Fighter f, bool v) => _trasPelear(h, (gano, r) {
        final String el = f.name, rival = r.opponentName;
        if (v) {
          return _elige(
            'La comisión abre tus guantes',
            'Un inspector corta la venda despacio y pesa lo que cae. Nadie habla.\n$rival está en el hospital.',
            ('Reconocerlo', () {
              gestoAnte(Mirada.aficion, -12);
              acabarHistoria(h, Desenlace.respeto);
              final String pelea = parar(75, _kSancion);
              return _y(['Cinco meses de sanción. Tu nombre, al lado de una palabra que no se borra.', pelea.trimRight(), _deja(this, potencia: -3, promotora: -15, moral: -8)]);
            }),
            ('Decir que te vendó $el', () {
              gestoAnte(Mirada.gimnasio, -15);
              final bool cuela = _suerte(50);
              final String pelea = cuela ? '' : parar(110, _kSancion);
              if (companeros.contains(el)) seVaDelGimnasio(f, 36);
              acabarHistoria(h, Desenlace.distancia);
              return _y([
                cuela ? 'Le sancionan a él. $el ya no entrena aquí, y no te devuelve la mirada.' : 'No cuela. Siete meses de sanción, y $el ya no entrena aquí.',
                pelea.trimRight(),
                _deja(this, potencia: -3, promotora: cuela ? -6 : -20, moral: -10),
              ]);
            }),
          );
        }
        return _elige(
          'Nadie miró',
          gano ? '$rival tiene el pómulo roto por tres sitios. Dice que nunca le habían pegado así.' : 'Ni con una piedra en cada mano. $rival te ganó igual.',
          ('No volver a hacerlo', () {
            acabarHistoria(h, Desenlace.pasado);
            return _y(['Vuelves a vendarte tú, como el primer día.', _deja(this, potencia: -3, moral: 2, disciplina: 1)]);
          }),
          ('Guardar la receta', () {
            acabarHistoria(h, Desenlace.distancia);
            asi(Rasgo.lealtad, -6);
            pesarCadaMes(-2, 18, 'Lo que llevabas en las manos');
            return _y(['Pegas más que nunca. Ya no te gusta oírlo.', _deja(this, moral: -6)]);
          }),
        );
      });

  // ── CONTAR HASTA CUATRO ───────────────────────────────────────────────────

  _Escena _elPanico(Historia h, String el) {
    if (scheduledFight == null) return _cerrar(h);
    return _elige(
      'Contar hasta cuatro',
      'En el pasillo del gimnasio no te entra el aire. $el te sienta en el suelo y cuenta contigo.\n$_yHayPelea',
      ('Contarlo en público', () {
        gestoAnte(Mirada.aficion, 7);
        gestoAnte(Mirada.medios, 5);
        asi(Rasgo.humildad, 5);
        _sigueTrasPelear(h, {'fue': 1});
        return _y(['Te escribe gente que nunca ha visto una pelea. Tu rival también lo ha leído.', _deja(this, moral: 5, seguidores: _fans(0.03))]);
      }),
      ('Que no salga de aquí', () {
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['$el asiente. Desde ese día se sienta más cerca.', pelearPeor(3, 4, 'Lo que te quita el aire'), _deja(this, moral: -4)]);
      }),
      ('Aplazar la pelea y tratarlo', () {
        final String pelea = parar(max(8, weeksUntilFight()), 'Aprender a respirar');
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Una consulta con dos sillas y una planta. Vuelves la semana siguiente.', pelea.trimRight(), _deja(this, dinero: -_alcanza(_pago(0.04, 400, 5000)), promotora: -10, moral: 11)]);
      }),
    );
  }

  _Escena _elPanicoDespues(Historia h, String el, int via) => _trasPelear(
        h,
        (gano, r) => _elige(
          via == 1 ? 'Una fila en la puerta' : 'Otra vez el pasillo',
          via == 1
              ? 'Tres chavales esperan a que salgas. No quieren una foto.\n«¿Cómo se hace para seguir?»'
              : gano ? 'Has ganado, y en la ducha no te entra el aire. $el cuenta desde el otro lado de la puerta.' : 'En el segundo asalto dejaste de respirar. No fue un golpe.\n$el es el único que lo sabe.',
          (via == 1 ? 'Quedarte con ellos' : 'Pedir ayuda', () {
            acabarHistoria(h, Desenlace.amistad);
            if (via != 1) dejarDePelearPeor('Lo que te quita el aire');
            return _y([via == 1 ? 'Contáis hasta cuatro, los cuatro, sentados en la acera.' : 'La primera sesión la pasas mirando la planta. En la tercera, hablas.', _deja(this, dinero: via == 1 ? 0 : -_alcanza(_pago(0.04, 400, 5000)), moral: 9)]);
          }),
          (via == 1 ? 'Decirles que no lo sabes' : 'Seguir contando', () {
            acabarHistoria(h, Desenlace.respeto);
            return _y([via == 1 ? 'Asienten. Es la primera vez que alguien no les miente.' : 'Uno, dos, tres, cuatro.', via == 1 ? '' : pelearPeor(3, 8, 'Lo que te quita el aire'), _deja(this, moral: via == 1 ? 3 : -5, disciplina: 1)]);
          }),
        ),
      );

  // ── «¿VAS A GANAR?» ───────────────────────────────────────────────────────

  _Escena _laPromesa(Historia h, String el) {
    if (scheduledFight == null) return _cerrar(h);
    return _elige(
      '«¿Vas a ganar?»',
      '$el te lleva a la planta de niños del hospital. Uno tiene tu foto pegada en el gotero.\nTe hace una sola pregunta.',
      ('Prometérselo', () {
        asi(Rasgo.autoconfianza, 5);
        _sigueTrasPelear(h, {'fue': 1});
        return _y(['Se lo cuenta a las enfermeras, una por una.', _deja(this, moral: 7)]);
      }),
      ('Decirle que no lo sabes', () {
        asi(Rasgo.humildad, 4);
        _sigueTrasPelear(h, {'fue': 0});
        return _y(['«Yo tampoco lo sé», dice, y te hace sitio en la cama.', _deja(this, moral: 3)]);
      }),
      ('Quedarte toda la tarde', () {
        _sigueTrasPelear(h, {'fue': 2});
        return _y(['Pierdes al parchís contra seis niños. $el tiene que sacarte de allí.', _deja(this, moral: 6, ritmo: -5, meses: 2, porque: 'Las tardes del hospital')]);
      }),
    );
  }

  _Escena _laPromesaDespues(Historia h, String el, int via) => _trasPelear(
        h,
        (gano, r) => _elige(
          gano ? 'La foto del gotero' : 'La misma cama',
          gano
              ? 'La planta entera vio la pelea con el sonido quitado. El crío ha escrito «¡TOMA!» en tu foto.'
              : via == 1 ? 'Volver al hospital después de perder cuesta más que la pelea.\nEl crío te mira la ceja. «Me lo prometiste.»' : 'El crío te hace sitio otra vez. «Al final no lo sabías.»',
          (gano ? 'Llevarle los guantes' : 'Sentarte y contárselo', () {
            acabarHistoria(h, Desenlace.amistad);
            gestoAnte(Mirada.aficion, 5);
            return _y([gano ? 'Le llegan al codo. No se los quita ni para dormir.' : 'Le cuentas cómo se pierde. Te escucha como quien toma notas.', _deja(this, moral: gano ? 10 : 7)]);
          }),
          (gano ? 'Mandarle un vídeo' : 'Prometerle la próxima', () {
            acabarHistoria(h, Desenlace.respeto);
            if (!gano) pesarCadaMes(-1, 8, 'Una promesa a un crío');
            return _y([gano ? 'Lo ve cuarenta veces. Pregunta cuándo vas.' : '«Vale», dice, y mira a la ventana.', _deja(this, moral: gano ? 3 : -5)]);
          }),
        ),
      );

  // ── LAS LUCES ENCENDIDAS ──────────────────────────────────────────────────

  _Escena _laCuneta(Historia h, String el) {
    if (scheduledFight == null) return _cerrar(h);
    return _elige(
      'Las luces siguen encendidas',
      'De madrugada, camino de entrenar. Hay un coche en la cuneta y alguien da golpes desde dentro. Huele a gasolina.\n$el frena. $_yHayPelea',
      ('Romper el cristal', () {
        final bool corte = _suerte(45);
        gestoAnte(Mirada.aficion, 11);
        asi(Rasgo.generosidad, 7);
        _sigue(h, 60, 30, {'fue': 1});
        return _y(['Sale tosiendo, agarrada a tu cuello.', corte ? 'Te cosen la mano en urgencias.' : '', corte ? pelearPeor(4, 2, 'La mano cosida') : '', _deja(this, moral: 10, fatiga: 8)]);
      }),
      ('Llamar y seguir', () {
        asi(Rasgo.prudencia, 5);
        _sigue(h, 60, 30, {'fue': 0});
        return _y(['Das la dirección exacta y cuelgas. $el no dice nada en todo el camino.', _deja(this, moral: -9)]);
      }),
      ('Llamar y quedarte hablándole', () {
        _sigue(h, 60, 30, {'fue': 2});
        return _y(['Doce minutos contándole tu vida por una rendija. Llegan a tiempo.', _deja(this, moral: 4, fatiga: 5)]);
      }),
    );
  }

  _Escena _laCunetaDespues(Historia h, String el, int via) => via == 0
      ? _elige(
          'Alguien apuntó la matrícula',
          'La conductora está bien. Dice que vio a dos hombres parar y marcharse.\nEl periódico publica la matrícula.',
          ('Decir que eras tú', () {
            gestoAnte(Mirada.aficion, -6);
            acabarHistoria(h, Desenlace.respeto);
            return _y(['«Tuve miedo de romperme la mano.» Es verdad, y no ayuda.', _deja(this, moral: 3, seguidores: -_fans(0.04))]);
          }),
          ('Dejar que lo diga $el', () {
            gestoAnte(Mirada.aficion, -10);
            gestoAnte(Mirada.gimnasio, -8);
            acabarHistoria(h, Desenlace.distancia);
            return _y(['Lo cuenta él, y lo cuenta todo.', _deja(this, moral: -8, seguidores: -_fans(0.06))]);
          }),
        )
      : _elige(
          'La del coche',
          'Te espera en el gimnasio con una tarta. Se le ha hundido por un lado.\n«Es la segunda. La primera la hice llorando.»',
          ('Invitarla a la próxima pelea', () {
            acabarHistoria(h, Desenlace.amistad);
            gestoAnte(Mirada.aficion, 3);
            return _y(['Lleva una pancarta que no se entiende.', _deja(this, moral: 8)]);
          }),
          ('Comeros la tarta', () {
            acabarHistoria(h, Desenlace.amistad);
            return _y(['Todo el gimnasio, con cucharas de plástico. $el repite.', _deja(this, moral: 9, fatiga: -4)]);
          }),
        );

  // ── CUARENTA NOMBRES ──────────────────────────────────────────────────────

  _Escena _laFirma(Historia h, Fighter f) {
    final String el = f.name;
    if (currentLeague == null) return _cerrar(h);
    return _elige(
      'Cuarenta nombres en una hoja',
      '$el recoge firmas para pedir bolsas más altas. La promotora ya sabe quién lleva la hoja.\nTu nombre pesa más que los otros cuarenta.',
      ('Firmar el primero', () {
        gestoAnte(Mirada.gimnasio, 9);
        gestoAnte(Mirada.promotores, -9);
        asi(Rasgo.cooperacion, 6);
        _sigue(h, 40, 25, {'fue': 1, 'v': _suerte(50) ? 1 : 0});
        return _y(['Firmas grande. Detrás de ti firman los que dudaban.', _deja(this, promotora: -15, moral: 5)]);
      }),
      ('No firmar', () {
        gestoAnte(Mirada.gimnasio, -7);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['«Lo entiendo», dice $el. Dobla la hoja con cuidado.', _deja(this, promotora: 4, moral: -4)]);
      }),
      ('Avisar a la promotora', () {
        asi(Rasgo.ambicion, 6);
        gestoAnte(Mirada.promotores, 6);
        _sigue(h, 40, 25, {'fue': 2, 'v': _suerte(45) ? 1 : 0});
        return _y(['Te dan las gracias en un despacho con moqueta.', _deja(this, promotora: 14, moral: -7)]);
      }),
    );
  }

  _Escena _laFirmaDespues(Historia h, Fighter f, int via, bool v) {
    final String el = f.name;
    if (via == 2 && v) {
      return _elige(
        'Alguien dio los nombres',
        'Hay un correo con la lista, y al final está tu dirección.\n$el lo ha pegado en la puerta del vestuario.',
        ('Dar la cara', () {
          if (companeros.contains(el)) seVaDelGimnasio(f, 12);
          gestoAnte(Mirada.gimnasio, -12);
          acabarHistoria(h, Desenlace.distancia);
          return _y(['Nadie te pega. Lo habrías preferido. $el ya no entrena aquí.', _deja(this, moral: -7)]);
        }),
        ('Decir que es falso', () {
          if (companeros.contains(el)) seVaDelGimnasio(f, 30);
          gestoAnte(Mirada.gimnasio, -20);
          acabarHistoria(h, Desenlace.distancia);
          return _y(['No te cree ni quien quiere creerte. $el ya no entrena aquí.', _deja(this, moral: -10)]);
        }),
      );
    }
    if (via == 2) {
      return _elige(
        'Un hueco en el cartel',
        'La promotora no renueva a $el. «Decisión deportiva», dice el correo.\nTú sabes cuál.',
        ('Ayudarle a buscar otra cosa', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Le pagas tres meses de gimnasio y no le dices por qué.', _deja(this, dinero: -_alcanza(_pago(0.06, 500, 6000)), moral: -2)]);
        }),
        ('Callarte', () {
          acabarHistoria(h, Desenlace.pasado);
          pesarCadaMes(-2, 10, 'La lista que diste');
          return _y(['Te cuenta sus planes mientras te sujeta las manoplas.', _deja(this, moral: -7)]);
        }),
      );
    }
    if (v) {
      final int nueva = ((currentContractPurse * 1.15) / 50).round() * 50;
      return _elige(
        'Han cedido',
        'Quince por ciento más para los que firmaron primero. Los que empiezan se quedan como estaban.\n$el te mira.',
        ('Cogerlo', () {
          currentContractPurse = nueva;
          gestoAnte(Mirada.gimnasio, -4);
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Te suben la bolsa. En el vestuario, unos se abrazan y otros recogen.', _deja(this, moral: 3)]);
        }),
        ('No hasta que suban a todos', () {
          final bool sale = _suerte(45);
          if (sale) currentContractPurse = nueva;
          gestoAnte(Mirada.gimnasio, 12);
          gestoAnte(Mirada.historia, 6);
          if (!sale) enfriarLasOfertas(12);
          acabarHistoria(h, Desenlace.amistad);
          return _y([sale ? 'Dos semanas de pulso. Te suben la bolsa, a ti y a todos.' : 'Retiran la oferta. Tardarán en volver a llamarte.', _deja(this, promotora: -8, moral: 6)]);
        }),
      );
    }
    return _elige(
      'Los del cartel ya no están',
      'De los cuarenta que firmasteis, doce no tienen fecha. Nadie dice que sea por eso.\nA ti te ofrecen borrar tu nombre.',
      ('Borrarlo', () {
        gestoAnte(Mirada.gimnasio, -13);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Usan un corrector blanco. Se transparenta.', _deja(this, promotora: 14, moral: -8)]);
      }),
      ('Dejarlo donde está', () {
        gestoAnte(Mirada.gimnasio, 9);
        gestoAnte(Mirada.historia, 5);
        enfriarLasOfertas(15);
        acabarHistoria(h, Desenlace.amistad);
        return _y(['La próxima llamada tardará. $el te guarda sitio en la mesa.', _deja(this, promotora: -6, moral: 6)]);
      }),
    );
  }

  // ── UNA SOMBRA EN EL OJO ──────────────────────────────────────────────────

  _Escena _laRetina(Historia h, String el) => _elige(
        'Una sombra por la izquierda',
        '$el te ha dado tres veces con la misma mano. No la has visto ninguna.\nEl médico mira tu ojo y quiere operar ya.',
        ('Operarte', () {
          final String pelea = parar(55, 'La operación del ojo');
          _sigue(h, 57, 8, {'fue': 1});
          return _y(['Casi cuatro meses sin que nadie te toque la cara.', pelea.trimRight(), _deja(this, dinero: -_alcanza(_pago(0.2, 2500, 25000)), moral: -4)]);
        }),
        ('No decir nada', () {
          asi(Rasgo.prudencia, -6);
          _sigue(h, 70, 40, {'fue': 0, 'v': _suerte(52) ? 1 : 0});
          return _y(['Aprendes a girar la cabeza. $el cree que es una guardia nueva.', pelearPeor(4, 8, 'La sombra del ojo')]);
        }),
        ('Pedir otra opinión', () {
          final bool leve = _suerte(40);
          if (leve) {
            acabarHistoria(h, Desenlace.respeto);
            return _y(['«Un desgarro pequeño. Láser y tres semanas.»', parar(10, 'El láser').trimRight(), _deja(this, dinero: -_alcanza(_pago(0.08, 900, 9000)), moral: 4)]);
          }
          _sigue(h, 25, 15, {'fue': 0, 'v': 1});
          return _y(['Tres médicos, tres respuestas. Te quedas con la que te gusta.', _deja(this, dinero: -_alcanza(_pago(0.08, 900, 9000))), pelearPeor(4, 6, 'La sombra del ojo')]);
        }),
      );

  _Escena _laRetinaDespues(Historia h, String el, int via, bool v) {
    if (via == 1) {
      return _elige(
        'La mano que ves venir',
        '$el tira la misma de siempre. Esta vez la ves entera, y te ríes antes de esquivarla.',
        ('Volver poco a poco', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Un mes de sombra y espejo. Te mueves mejor que antes.', _deja(this, iq: 1, moral: 6, disciplina: 1)]);
        }),
        ('Volver a lo de antes ya', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Cinco asaltos el primer día. Nadie te aguanta la mirada.', _deja(this, moral: 7, fatiga: 14, ritmo: 8, meses: 3, porque: 'Con ganas de volver')]);
        }),
      );
    }
    if (v) {
      return _elige(
        'Se ha soltado',
        'Un martes, sin un solo golpe, baja una cortina. Con ese ojo no ves.\n«Si hubiera venido antes…» El médico no acaba la frase.',
        ('Operar esta noche', () {
          dejarDePelearPeor('La sombra del ojo');
          final String pelea = parar(80, 'La operación del ojo');
          acabarHistoria(h, Desenlace.pasado);
          return _y(['Vuelve casi toda la luz. Casi.', pelea.trimRight(), _deja(this, dinero: -_alcanza(_pago(0.3, 4000, 35000)), moral: -9, techo: -2, porque: 'El ojo')]);
        }),
        ('Seguir con uno', () {
          acabarHistoria(h, Desenlace.distancia);
          return _y(['Te aprendes de memoria la carta del oculista.', pelearPeor(5, 24, 'La sombra del ojo'), _deja(this, moral: -6, techo: -4, porque: 'El ojo')]);
        }),
      );
    }
    return _elige(
      'La sombra no ha crecido',
      'Sigue ahí, en la esquina. $el te ha visto girar la cabeza y ha entendido por qué.\n«¿Desde cuándo?»',
      ('Operarte ahora', () {
        dejarDePelearPeor('La sombra del ojo');
        final String pelea = parar(45, 'La operación del ojo');
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Tres meses. Podían haber sido estos mismos, hace medio año.', pelea.trimRight(), _deja(this, dinero: -_alcanza(_pago(0.2, 2500, 25000)), moral: 3)]);
      }),
      ('Pedirle que se calle', () {
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Se calla. Y deja de tirarte por ese lado, que es peor.', pelearPeor(4, 18, 'La sombra del ojo'), _deja(this, moral: -5, ritmo: -8, meses: 6, porque: 'Sparrings que no pegan')]);
      }),
    );
  }

  // ── UNA PARTE DE TI ───────────────────────────────────────────────────────

  _Escena _aTrozos(Historia h, String el) {
    final int x = _pago(1.6, 8000, 90000);
    int alMes(int n) => (n * 1.7 / 48 / 10).ceil() * 10;
    String firma(int n) {
      pagarCadaMes(_kInversor, -alMes(n), 48);
      _sigue(h, 190, 60, {'d': n});
      return 'Pagarás ${enDolares(alMes(n))} al mes durante cuatro años.';
    }

    return _elige(
      'El diez por ciento de ti',
      'Un inversor te da ${enDolares(x)} hoy a cambio de una parte de lo que ganes.\n$el firmó con él hace años. «Me salvó. Y todavía lo pago.»',
      ('Firmar', () {
        final String frase = firma(x);
        return _y(['El dinero entra antes de que llegues a casa.', frase, _deja(this, dinero: x, moral: 4)]);
      }),
      ('No firmar', () {
        acabarHistoria(h, Desenlace.respeto);
        asi(Rasgo.perseverancia, 5);
        return _y(['Cenas arroz. Pero el plato es tuyo entero.', _deja(this, moral: -4, disciplina: 2)]);
      }),
      ('Pedir solo la mitad', () {
        final String frase = firma(x ~/ 2);
        return _y(['Sonríe. Los que piden la mitad suelen volver.', frase, _deja(this, dinero: x ~/ 2, moral: 1)]);
      }),
    );
  }

  _Escena _aTrozosDespues(Historia h, String el) {
    final PagoAlMes? p = consecuencias.pagos.where((p) => p.concepto == _kInversor).firstOrNull;
    if (p == null) return _cerrar(h);
    final int salir = ((-p.alMes * p.meses * 0.75) / 100).round() * 100;
    return _elige(
      'Quiere comprar más',
      'El inversor ha visto que te va mejor. Ofrece otra vez dinero por otra parte.\n$el te enseña su nómina: queda la mitad.',
      ('Recomprar lo tuyo', () {
        if (money < salir) {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Pide ${enDolares(salir)} por soltarte, y no los tienes. Sigues pagando.', _deja(this, moral: -5)]);
        }
        dejarDePagar(_kInversor);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Rompe el papel delante de ti. Ya no le pagas nada.', _deja(this, dinero: -salir, moral: 9)]);
      }),
      ('Venderle otro trozo', () {
        final int otro = ((h.datos['d'] ?? 8000) * 0.6 / 100).round() * 100, mas = (otro * 1.9 / 48 / 10).ceil() * 10;
        pagarCadaMes('La otra parte del inversor', -mas, 48);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Ya te presenta como «uno de los míos». Son ${enDolares(mas)} al mes más, cuatro años.', _deja(this, dinero: otro, moral: -3)]);
      }),
      ('Seguir como estás', () {
        acabarHistoria(h, Desenlace.pasado);
        return _y(['Le cuelgas. Te manda una cesta en Navidad.', _deja(this, moral: 1, disciplina: 1)]);
      }),
    );
  }

  // ── OCHO AÑOS DENTRO ──────────────────────────────────────────────────────

  _Escena _elQueSale(Historia h, Fighter f) {
    final String el = f.name;
    return _elige(
      'Ocho años dentro',
      'Un hombre pregunta si puede entrenar. Acaba de salir de la cárcel, y lo dice él.\n$el recoge sus cosas. «O él o yo.»',
      ('Dar la cara por él', () {
        final bool seVa = _suerte(55) && companeros.contains(el);
        if (seVa) seVaDelGimnasio(f, 8);
        gestoAnte(Mirada.gimnasio, -4);
        asi(Rasgo.generosidad, 6);
        _sigue(h, 45, 30, {'v': _suerte(70) ? 1 : 0});
        return _y([seVa ? '$el ya no entrena aquí. El nuevo friega el tatami sin que nadie se lo pida.' : '$el se queda, sin hablarte. El nuevo friega el tatami sin que nadie se lo pida.', _deja(this, moral: 2)]);
      }),
      ('Que busque otro sitio', () {
        acabarHistoria(h, Desenlace.respeto);
        gestoAnte(Mirada.gimnasio, 4);
        return _y(['Da las gracias. Se nota que ha practicado esa frase.', _deja(this, moral: -5)]);
      }),
      ('Solo por las mañanas, contigo', () {
        asi(Rasgo.responsabilidad, 5);
        _sigue(h, 45, 30, {'v': _suerte(75) ? 1 : 0});
        return _y(['A las seis, los dos solos. Pega como quien lleva ocho años pensándolo.', _deja(this, moral: 3, fatiga: 5, ritmo: 6, meses: 4, porque: 'Las mañanas con el nuevo')]);
      }),
    );
  }

  _Escena _elQueSaleDespues(Historia h, String el, bool inocente) => _elige(
        'Falta dinero en una taquilla',
        'Todos miran al mismo. Él no se defiende: se quita los guantes y los deja en el banco.\nLa taquilla es la de $el.',
        ('Poner la mano en el fuego', () {
          acabarHistoria(h, inocente ? Desenlace.amistad : Desenlace.distancia);
          gestoAnte(Mirada.gimnasio, inocente ? 11 : -12);
          return _y([
            inocente ? 'El sobre estaba detrás del banco. $el tarda dos días en pedir perdón, pero lo pide.' : 'Había sido él. Lo devuelve todo menos la confianza.',
            _deja(this, moral: inocente ? 9 : -8, dinero: inocente ? 0 : -_alcanza(600)),
          ]);
        }),
        ('Pedirle que se vaya', () {
          acabarHistoria(h, inocente ? Desenlace.distancia : Desenlace.respeto);
          gestoAnte(Mirada.gimnasio, inocente ? -7 : 5);
          dejarDeNotar('Las mañanas con el nuevo');
          return _y([inocente ? 'El sobre aparece tres días después, detrás del banco. Él ya no contesta al teléfono.' : 'Se lleva la bolsa y, dentro, el sobre. Nadie te da la razón en voz alta.', _deja(this, moral: inocente ? -10 : -3)]);
        }),
      );

  // ── EL COCHE EN SU PUERTA ─────────────────────────────────────────────────

  _Escena _tuEx(Historia h, Fighter f) {
    final String el = f.name;
    if (vida.ex.isEmpty) return _cerrar(h);
    final Gym? otro = playerGym == null && currentGym != null && fuera == null && !vivesEnOtroPais ? sitiosParaIr().firstOrNull : null;
    return _elige(
      'Tercera noche seguida',
      'El coche de $el está aparcado en la puerta de ${vida.ex}.\nMañana os toca sparring.',
      ('Hablarlo antes de entrenar', () {
        asi(Rasgo.tolerancia, 6);
        _sigue(h, 40, 25, {});
        return _y(['«Iba a decírtelo.» Es lo que se dice siempre. Esta vez parece verdad.', _deja(this, moral: -3)]);
      }),
      ('Hablarlo entrenando', () {
        quedaDeBaja(f, 3);
        calentar(el, 20);
        gestoAnte(Mirada.gimnasio, -12);
        asi(Rasgo.impulsividad, 7);
        acabarHistoria(h, Desenlace.distancia);
        return _y(['Dos costillas. Nadie os separó a tiempo, y $el estará tres meses sin venir.', _deja(this, moral: -4)]);
      }),
      otro == null
          ? null
          : ('Cambiar de gimnasio', () {
              irseA(otro);
              acabarHistoria(h, Desenlace.distancia);
              return _y(['Desde hoy entrenas en ${otro.name}.', _deja(this, moral: -5, ritmo: -6, meses: 4, porque: 'Empezar en otro sitio')]);
            }),
    );
  }

  _Escena _tuExDespues(Historia h, Fighter f) => _elige(
        'Un sobre color crema',
        '${f.name} y ${vida.ex} se casan. Te lo da él, en mano, con las vendas a medio quitar.\n«No tienes que venir.»',
        ('Ir', () {
          acabarHistoria(h, Desenlace.respeto);
          _todosTusHijos(8);
          gestoAnte(Mirada.gimnasio, 7);
          return _y(['Bailas una. Mal, con una tía suya.', _deja(this, moral: 5)]);
        }),
        ('Mandar un regalo y pedir otro compañero', () {
          acabarHistoria(h, Desenlace.distancia);
          if (companeros.contains(f.name)) seVaDelGimnasio(f, 18);
          return _y(['Una vajilla. ${f.name} ya no entrena aquí, y nadie pregunta por qué.', _deja(this, dinero: -_alcanza(300), moral: -4)]);
        }),
      );

  // ── UNA BECA ──────────────────────────────────────────────────────────────

  _Escena _laBeca(Historia h, Fighter f) {
    final String el = f.name;
    final int cuesta = _pago(0.12, 3000, 15000);
    return _elige(
      'Una beca y dos chavales',
      'Vas a pagarle un año de entrenamiento a alguien. $el tiene un talento que asusta, y llega tarde.\nEl otro no ha faltado nunca, y no tiene nada.',
      ('Dársela a $el', () {
        _gesto(h, TipoDeHecho.ayuda);
        _aprende(f, techo: 3, habilidades: 4);
        _sigue(h, 150, 60, {'fue': 1, 'v': _suerte(55) ? 1 : 0});
        return _y(['El otro te da la mano. Al día siguiente está allí a la hora de siempre.', _deja(this, dinero: -_alcanza(cuesta), moral: 1)]);
      }),
      ('Dársela al que no falta nunca', () {
        gestoAnte(Mirada.gimnasio, 6);
        asi(Rasgo.lealtad, 4);
        _sigue(h, 150, 60, {'fue': 0});
        return _y(['Pregunta tres veces si no os habéis equivocado de nombre.', _deja(this, dinero: -_alcanza(cuesta), moral: 5)]);
      }),
      ('Medio año a cada uno', () {
        _aprende(f, techo: 1, habilidades: 2);
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Ninguno llega a donde podía, y ninguno te lo reprocha.', _deja(this, dinero: -_alcanza(cuesta), moral: 1)]);
      }),
    );
  }

  _Escena _laBecaDespues(Historia h, Fighter f, int via, bool v) {
    final String el = f.name;
    if (via == 0) {
      return _elige(
        'Abre a las seis',
        'No será campeón de nada. Lleva las llaves del gimnasio y conoce por su nombre a todos los críos.\nDice que fue por aquella beca.',
        ('Darle un grupo propio', () {
          acabarHistoria(h, Desenlace.amistad);
          gestoAnte(Mirada.gimnasio, 9);
          return _y(['Los martes y los jueves, quince niños le llaman «profe».', _deja(this, moral: 9)]);
        }),
        ('Pedirle que te sujete las manoplas', () {
          acabarHistoria(h, Desenlace.amistad);
          return _y(['Nunca llega tarde. Ni él ni las manoplas.', _deja(this, moral: 4, ritmo: 8, meses: 6, porque: 'Quien te sujeta las manoplas')]);
        }),
      );
    }
    return _elige(
      v ? 'Ha dicho tu nombre' : 'Dejó de venir en marzo',
      v ? '$el ha ganado y ha cogido el micrófono. «Sin él, yo estaría en un almacén.»\nEl otro chaval lo ve a tu lado.' : '$el tiene la beca pagada y la taquilla vacía. Le han visto en otra parte, de noche.',
      (v ? 'Dar la beca otra vez, al otro' : 'Ir a buscarle', () {
        acabarHistoria(h, Desenlace.amistad);
        if (!v) _aprende(f, techo: 0, habilidades: 2);
        gestoAnte(Mirada.gimnasio, 6);
        return _y([v ? 'No dice nada. Se ata las zapatillas dos veces.' : 'Le sacas de allí sin decir una palabra. A las seis está en la puerta.', _deja(this, dinero: v ? -_alcanza(_pago(0.12, 3000, 15000)) : 0, moral: 7, fatiga: v ? 0 : 4)]);
      }),
      (v ? 'Disfrutar la noche' : 'Dejarle ir', () {
        acabarHistoria(h, v ? Desenlace.amistad : Desenlace.distancia);
        gestoAnte(Mirada.gimnasio, v ? 2 : -3);
        return _y([v ? 'Te emocionas en un pasillo, donde no hay nadie.' : 'Se le dio la mejor carta. No siempre se juega.', _deja(this, moral: v ? 8 : -6)]);
      }),
    );
  }

  // ── UN RING EN UN JARDÍN ──────────────────────────────────────────────────

  _Escena _laFiesta(Historia h, String el) {
    if (currentLeague == null || scheduledFight != null) return _cerrar(h);
    final int pagan = _pago(0.7, 7000, 140000);
    return _elige(
      'Un ring en un jardín',
      'Un millonario cumple cincuenta años. Quiere veros a ti y a $el tres asaltos, en su casa y sin cámaras. Paga ${enDolares(pagan)}.\nTu contrato lo prohíbe.',
      ('Ir', () {
        asi(Rasgo.materialismo, 6);
        _sigue(h, 30, 25, {'d': pagan, 'v': _suerte(42) ? 1 : 0});
        return _y(['Cuarenta personas vestidas de blanco. Una pregunta si duele.', _deja(this, dinero: pagan, fatiga: 12, moral: -3)]);
      }),
      ('Pedir permiso a la promotora', () {
        final bool dejan = _suerte(35 + promoterSatisfaction ~/ 3);
        acabarHistoria(h, Desenlace.respeto);
        return _y([dejan ? 'Te dejan, y se quedan la mitad.' : 'Dicen que no. Y apuntan que has preguntado.', _deja(this, dinero: dejan ? pagan ~/ 2 : 0, fatiga: dejan ? 10 : 0, promotora: dejan ? 3 : -3, moral: dejan ? 1 : -2)]);
      }),
      ('No ir', () {
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Va otro en tu lugar. $el dice que la tarta tenía tres pisos.', _deja(this, disciplina: 2, moral: 1)]);
      }),
    );
  }

  _Escena _laFiestaDespues(Historia h, String el, bool v) {
    final int pagaron = h.datos['d'] ?? 7000;
    if (v) {
      return _elige(
        'Sí había una cámara',
        'Era de una niña, desde una ventana. Se te ve sangrar entre las mesas.\nLa promotora te ha citado a las nueve.',
        ('Pagar la multa', () {
          acabarHistoria(h, Desenlace.respeto);
          return _y(['Más de lo que cobraste. Te hacen firmar el recibo por duplicado.', _deja(this, dinero: -(pagaron * 1.2 / 100).round() * 100, promotora: -10, moral: -4)]);
        }),
        ('Decir que era un entrenamiento', () {
          acabarHistoria(h, Desenlace.distancia);
          gestoAnte(Mirada.promotores, -12);
          enfriarLasOfertas(20);
          return _y(['Ponen el vídeo. Lo ponen otra vez. Tardarán en volver a llamarte.', _deja(this, promotora: -22, moral: -6)]);
        }),
      );
    }
    return _elige(
      'Quiere repetir',
      'El del jardín cuenta por ahí que sois amigos. Esta vez es la boda de su hija, y paga igual.\n$el ya ha dicho que sí.',
      ('Ir otra vez', () {
        final bool rota = _suerte(45);
        acabarHistoria(h, Desenlace.pasado);
        return _y([rota ? 'Resbalas en el césped mojado. Te ríes, y a la mañana siguiente no puedes cerrar la mano.' : 'La novia te pide un autógrafo en el vestido.', rota ? pelearPeor(3, 4, 'La mano del jardín') : '', _deja(this, dinero: pagaron, fatiga: 14, moral: -5)]);
      }),
      ('Con una basta', () {
        acabarHistoria(h, Desenlace.respeto);
        return _y(['Insiste. Luego se le olvida quién eras.', _deja(this, moral: 5, disciplina: 1)]);
      }),
    );
  }
}
