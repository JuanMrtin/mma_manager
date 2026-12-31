// Tu promotora y sus otras disciplinas, en la partida: hablar con ella, lo que
// contesta y por qué, competir en dos cosas a la vez, cambiarse sin dejar la
// casa, y lo que piensan de ti por lo que haces en la otra. Las reglas, en
// lib/casas.dart. Usa las solicitudes, las propuestas y los contratos de siempre
// (lib/carrera_deportes.dart): aquí no hay otra mesa (test/casas_test.dart).
//
//   · Nadie contesta al momento, y cada respuesta lleva a algo: un papel, una
//     prueba, un sitio donde demostrarlo o una fecha para volver a preguntar.
//   · Con dos fechas, la primera se pelea y la segunda espera. Si te rompes en la
//     primera, la segunda se cae.
//   · Quien cambia dentro de la casa deja lo de antes en pausa. Se puede volver.
import 'dart:math';

import 'archivo.dart';
import 'cambio_de_deporte.dart';
import 'caracter.dart' show suerteFija;
import 'carrera_deportes.dart';
import 'casas.dart';
import 'consecuencias.dart';
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'familias.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'hitos.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'permisos.dart';
import 'promotoras_de_la_partida.dart';
import 'promotoras_del_mundo.dart';
import 'random_events.dart';
import 'realismo_config.dart';
import 'tu_gente.dart';
import 'universo.dart';
import 'vivir_del_deporte.dart';
import 'world_sim.dart';

extension TuCasa on Manager {
  // ── QUIÉN ES TU CASA ──────────────────────────────────────────────────────

  /// La promotora de varias disciplinas para la que peleas; null, no tienes.
  CasaDeDeportes? get laCasa {
    if (isRetired && !entrenando) return null;
    if (isProfessional && currentLeague != null) {
      // Peleas en una liga de una sola cosa, y tienes papel en otra casa.
      if (casaDeLaLiga(currentLeague!.acronym) case final CasaDeDeportes c) return c;
    }
    final l = [for (final f in deportesTocados) if (f.contrato != null) f]..sort((a, b) => a.deporte == deportePrincipal ? -1 : b.deporte == deportePrincipal ? 1 : 0);
    for (final f in l) {
      if (casaDeLaOrg(f.contrato!.org) case final CasaDeDeportes c) return c;
    }
    return null;
  }

  /// Si peleas en la jaula para tu casa (y no en otra disciplina suya).
  bool get enLaJaulaDeTuCasa => isProfessional && currentLeague != null && laCasa?.liga == currentLeague!.acronym;

  String nombreDeLaCasa(CasaDeDeportes c) => ligaPorClave(c.liga)?.siglas ?? orgDeDeporte(c.orgs.first)?.nombre ?? c.clave;

  bool esDeTuCasa(OrgDeporte o) => laCasa != null && (laCasa!.orgs.contains(o.clave) || laCasa!.aliadas.contains(o.clave));

  /// Se prestan gente: también en tu mismo deporte, y aunque tengas exclusiva.
  bool esAliada(OrgDeporte o) => laCasa?.aliadas.contains(o.clave) ?? false;

  /// Se pide a los tuyos, no a la puerta: es otra disciplina de tu casa y ahí
  /// todavía no tienes papel.
  bool loLlevaTuCasa(OrgDeporte o) => esAliada(o) || esDeTuCasa(o) && o.deporte != deportePrincipal && losDeportes.siHay(idDe(currentFighter), o.deporte)?.contrato == null;

  /// Las disciplinas de tu casa en las que no estás de lleno.
  List<OrgDeporte> get lasOtrasDeTuCasa => [
        for (final c in [...?laCasa?.orgs, ...?laCasa?.aliadas])
          if (orgDeDeporte(c) case final OrgDeporte o when o.deporte != deportePrincipal || esAliada(o)) o,
      ];

  /// Lo que se le puede pedir sobre [o]: a una aliada solo se va de visita.
  List<PideALaCasa> loQueSePuedePedir(OrgDeporte o) => [
        for (final q in PideALaCasa.values)
          if (!esAliada(o) || q.index <= PideALaCasa.especial.index) q,
      ];

  // ── LO QUE MIRAN ──────────────────────────────────────────────────────────

  int _mesDe(String clave) => universo.pasado['casa.$clave'] ?? -1000;
  void _apunta(String clave, [int? mes]) => universo.pasado['casa.$clave'] = mes ?? mesDeHoy;
  void _olvida(String clave) => universo.pasado.remove('casa.$clave');

  /// Cómo os lleváis, de -2 a 2.
  double get tratoConTuCasa {
    final CasaDeDeportes? c = laCasa;
    if (c == null) return 0;
    final double saldo = (promotoras.contigo[c.liga]?.saldo ?? 0) / 40;
    final double hoy = enLaJaulaDeTuCasa ? (promoterSatisfaction - 50) / 60 : 0;
    final double apuros = switch (_vivaDeTuCasa == null ? SaludDeLiga.bien : saludDe(_vivaDeTuCasa!)) { SaludDeLiga.enApuros => -0.25, SaludDeLiga.enLasUltimas => -0.6, _ => 0 };
    return (saldo + hoy + apuros + (tienesRepresentante ? 0.15 : 0)).clamp(-2, 2);
  }

  PromotoraViva? get _vivaDeTuCasa {
    final League? l = ligaPorClave(laCasa?.liga ?? '');
    return l == null ? null : promotoraDe(l);
  }

  /// Si hay sitio en tu peso: cambia por temporadas, no por preguntar dos veces.
  SitioEnElPeso sitioEn(OrgDeporte o) {
    final int cat = disciplina(o.deporte).categoriaPara(currentFighter.weightClass);
    if (mundoDeDeportes.trono(o.clave, cat) == null) return SitioEnElPeso.vacante;
    final int dijeron = _mesDe('puerta.${o.clave}');
    if (mesDeHoy >= dijeron && mesDeHoy - dijeron < 12) return SitioEnElPeso.hueco;
    return suerteFija(losDeportes.semilla + kOrgsDeDeporte.indexOf(o) * 97 + cat, 5200 + mesDeHoy ~/ 4) < 0.3 ? SitioEnElPeso.lleno : SitioEnElPeso.hueco;
  }

  bool get _porElTitulo {
    final sf = scheduledFight;
    return sf != null && !sf.boxeo && (currentFighter.rank == 0 || esPeleaPorTitulo(sf.opponent));
  }

  Situacion situacionPara(OrgDeporte o) {
    final x = disciplina(o.deporte);
    final f = losDeportes.siHay(idDe(currentFighter), o.deporte);
    final CasaDeDeportes? c = laCasa;
    double nivel = nivelEn(o.deporte) - (o.liston - 7);
    // Te tienen visto; o hiciste lo que te pidieron.
    if (mesDeHoy - _mesDe('perfil.${o.clave}') < 9) nivel += 1;
    if (_cumpliste(o)) nivel += 4;
    // Cómo vienes: una buena racha tapa huecos, y una mala los enseña.
    nivel += (_rachaDeHoy(f == null || f.combates.isEmpty ? 0 : f.racha) * 0.8).clamp(-5, 2);
    int nombre = valorComercial;
    switch (_vivaDeTuCasa?.estrategia) {
      case Estrategia.cantera:
        if (currentFighter.age <= 25) nivel += 1.5;
      case Estrategia.espectaculo || Estrategia.estrellas:
        nombre += 6;
      case Estrategia.campeones:
        if (enLaJaulaDeTuCasa && currentFighter.rank <= 10) nivel += 1;
      default:
        break;
    }
    return Situacion(
      nivel: nivel, combates: f?.total ?? 0, hecho: f?.hecho ?? 0, nombre: nombre.clamp(0, 100), trato: tratoConTuCasa,
      enLaCasa: f?.combates.where((k) => c != null && (c.orgs.contains(k.org) || c.aliadas.contains(k.org))).length ?? 0,
      puesto: enLaJaulaDeTuCasa ? currentFighter.rank : 99, quedan: enLaJaulaDeTuCasa ? fightsLeftOnContract : 0,
      pasado: currentFighter.age - x.declive, sitio: sitioEn(o), roto: injuredWeeks > 12, porElTitulo: enLaJaulaDeTuCasa && _porElTitulo,
      golpes: grupoDe(o.deporte).index >= Grupo.golpeo.index, deTaquilla: o.criterio == Acceso.taquilla, llena: currentFighter.socialMediaFollowers >= seguidoresPara(o),
    );
  }

  /// Lo que van a mirar, dicho antes de preguntar. Sin números.
  List<LineaDeAnalisis> loQueMiraLaCasa(OrgDeporte o) {
    final s = situacionPara(o);
    final f = losDeportes.siHay(idDe(currentFighter), o.deporte);
    final int racha = f == null || f.combates.isEmpty ? 0 : f.racha;
    final sf = scheduledFight;
    return [
      (que: 'Tu nivel ahí', hay: '${comoTeQueda(o)}.', va: s.nivel >= 2 ? 1 : s.nivel < -5 ? -1 : 0),
      (que: 'Lo que has hecho en esto', hay: s.combates == 0 ? 'Nunca has competido a esas reglas.' : s.enLaCasa > 0 ? 'Llevas ${f!.record}, y ya te han visto aquí.' : 'Llevas ${f!.record}.', va: s.combates == 0 ? -1 : s.enLaCasa > 0 || s.combates >= 4 ? 1 : 0),
      (que: 'Cómo vienes', hay: _comoVienes(racha), va: _rachaDeHoy(racha).sign),
      (que: 'Lo que vendes', hay: s.nombre >= 60 ? 'Tu nombre llena un cartel.' : s.nombre >= 35 ? 'Te conoce bastante gente.' : 'Fuera de aquí te conoce poca gente.', va: s.nombre >= 60 ? 1 : s.nombre >= 35 ? 0 : -1),
      (que: 'Sitio en tu peso', hay: s.sitio.texto, va: switch (s.sitio) { SitioEnElPeso.vacante => 1, SitioEnElPeso.hueco => 0, SitioEnElPeso.lleno => -1 }),
      if (s.puesto < 99 || s.quedan > 0)
        (que: 'Cuánto te necesitan donde estás', hay: s.puesto == 0 ? 'Eres su campeón.' : s.puesto <= 5 ? 'Estás cerca del cinturón. No les sobras.' : s.quedan == 1 ? 'Te queda una pelea. Pueden pasar sin ti una temporada.' : 'Te quedan ${s.quedan} peleas. Pueden pasar sin ti una temporada.',
            va: s.puesto <= 5 ? -1 : 1),
      (que: 'Cómo os lleváis', hay: s.trato > 0.5 ? 'Bien, y eso pesa.' : s.trato < -0.5 ? 'Mal. Ahora no te deben ningún favor.' : 'Ni bien ni mal.', va: s.trato > 0.5 ? 1 : s.trato < -0.5 ? -1 : 0),
      (que: 'Los años', hay: s.pasado > 3 ? 'En esto, a tu edad, ya se está de salida.' : s.pasado > 0 ? 'Ya no te ven de aquí a diez años.' : 'Tienes tiempo por delante.', va: s.pasado > 3 ? -1 : s.pasado > 0 ? 0 : 1),
      (que: 'El calendario', hay: injuredWeeks > 0 ? 'Estás de baja.' : sf == null ? 'No tienes nada firmado.' : 'Tienes una fecha dentro de ${weeksUntilFight() * 2} días.', va: injuredWeeks > 0 || sf != null ? -1 : 1),
    ];
  }

  /// Lo último que has hecho, en lo tuyo si en esto no hay nada.
  int _rachaDeHoy(int alli) {
    if (alli != 0) return alli;
    int n = 0;
    for (final h in currentFighter.history.take(4)) {
      final int x = h.result == 'W' ? 1 : h.result == 'L' ? -1 : 0;
      if (x == 0 || (n != 0 && n.sign != x)) break;
      n += x;
    }
    return n;
  }

  String _comoVienes(int alli) {
    final int n = _rachaDeHoy(alli);
    if (n >= 2) return 'Vienes de ganar $n seguidas.';
    if (n <= -2) return 'Vienes de perder ${-n} seguidas.';
    return n > 0 ? 'Vienes de ganar.' : n < 0 ? 'Vienes de perder.' : 'No hay nada reciente que mirar.';
  }

  // ── PEDIR ─────────────────────────────────────────────────────────────────

  /// Por qué hoy no se puede ni preguntar; null, se puede.
  String? trabaParaPedir(OrgDeporte o, PideALaCasa q) {
    if (!esDeTuCasa(o)) return 'No es de tu promotora.';
    if (o.deporte == deportePrincipal && !esAliada(o)) return 'Ya vives de esto.';
    final String? t = trabaDeSiempre(o);
    if (t != null) return t;
    if (losDeportes.siHay(idDe(currentFighter), o.deporte)?.contrato != null && q != PideALaCasa.cambio && !esAliada(o)) return 'Ahí ya tienes contrato.';
    if (q == PideALaCasa.cambio && currentFighter.age > disciplina(o.deporte).declive + 5) return 'A tu edad, de esto no se vive. Una noche suelta, sí.';
    final Solicitud? ya = losDeportes.solicitudes.where((s) => s.org == o.clave && s.pide == q && s.dice != null && !s.dice!.propone && !s.estado.abierta).firstOrNull;
    if (ya != null && currentAbsWeek - ya.responde < 45 && !_cumpliste(o) && _mesDe('puerta.${o.clave}') != mesDeHoy) return 'Eso ya se lo preguntaste. No van a cambiar de idea por insistir.';
    return null;
  }

  Solicitud pedirALaCasa(OrgDeporte o, PideALaCasa q, {Random? rng}) {
    abrirLosDeportes();
    final Random r = rng ?? azarDeHistorias;
    final int espera = max(1, 3 + r.nextInt(4) + (q == PideALaCasa.perfil ? 2 : 0) - (tienesRepresentante ? 2 : 0));
    final s = Solicitud(losDeportes.siguiente++, o.clave, Via.casa, currentAbsWeek, responde: currentAbsWeek + espera, pide: q);
    losDeportes.apuntarSolicitud(s);
    return s;
  }

  /// La respuesta. Lo llama el paso de los días (lib/deportes_de_la_partida.dart).
  void contestaLaCasa(Solicitud s, Random r) {
    final o = orgDeDeporte(s.org)!;
    final CasaDeDeportes? c = laCasa;
    final PideALaCasa q = s.pide ?? PideALaCasa.especial;
    if (c == null || !esDeTuCasa(o)) {
      s
        ..estado = EstadoDeSolicitud.caducada
        ..responde = currentAbsWeek
        ..dicen = 'Ya no peleas para ellos. Nadie contesta.';
      return;
    }
    final Situacion x = situacionPara(o);
    final DicenEnLaCasa d = loQueDiceLaCasa(q, x);
    s
      ..dice = d
      ..interes = (52 + x.nivel * 2 + x.nombre / 5 + x.trato * 8).round().clamp(20, 95);
    final String casa = nombreDeLaCasa(c);
    if (d.propone) {
      _ofrece(s, o, q, d, r);
      s.dicen = _loQueDicen(o, q, d, x);
      alBuzon(casa, '${s.dicen}\nEl papel está en la app Deportes, en «Conversaciones».', importante: true);
      if (modoDeDeportes == Modo.automatico && !s.propuesta!.tipo.esDeCambio && s.interes >= 45 && trabaParaFirmar(s) == null) firmarPropuesta(s);
      return;
    }
    if (d == DicenEnLaCasa.verte) {
      s
        ..estado = EstadoDeSolicitud.prueba
        ..responde = currentAbsWeek + 12
        ..dicen = '«Ven un día y que te vean los de allí. Si les gustas, hay sitio».';
      alBuzon(casa, s.dicen, importante: true);
      return;
    }
    s
      ..estado = d == DicenEnLaCasa.perfil ? EstadoDeSolicitud.firmada : EstadoDeSolicitud.rechazada
      ..responde = currentAbsWeek
      ..dicen = _loQueDicen(o, q, d, x);
    switch (d) {
      case DicenEnLaCasa.perfil:
        _apunta('perfil.${o.clave}');
      case DicenEnLaCasa.puerta:
        _apunta('puerta.${o.clave}', mesDeHoy + 5);
      case DicenEnLaCasa.demuestra:
        _apunta('demuestra.${o.clave}');
      case DicenEnLaCasa.alAcabar:
        _apunta('alAcabar.${o.clave}.${q.name}');
      default:
        break;
    }
    alBuzon(casa, s.dicen, importante: true);
  }

  /// Dónde se demuestra: lo más alto a lo que puedes ir hoy por debajo de [o].
  OrgDeporte dondeDemostrarlo(OrgDeporte o) =>
      dondePuedesHoy(o.deporte).where((y) => y.nivel.index < o.nivel.index && !esDeTuCasa(y)).firstOrNull ?? orgsDe(o.deporte).firstWhere((y) => y.nivel.index < o.nivel.index);

  /// Hiciste lo que te pidieron: una medalla o dos victorias fuera, desde entonces.
  bool _cumpliste(OrgDeporte o) {
    final int desde = _mesDe('demuestra.${o.clave}');
    if (desde < 0 || mesDeHoy - desde > 24) return false;
    final f = losDeportes.siHay(idDe(currentFighter), o.deporte);
    if (f == null) return false;
    return f.titulos.any((t) => t.desde >= desde && t.puesto <= 3) || f.combates.where((c) => c.cuando >= desde && c.salio == Salio.gana && c.ronda.isEmpty).length >= 2;
  }

  String _loQueDicen(OrgDeporte o, PideALaCasa q, DicenEnLaCasa d, Situacion s) => switch (d) {
        DicenEnLaCasa.si => switch (q) {
            PideALaCasa.especial => '«Una noche y vuelves. Me gusta».',
            PideALaCasa.cambio => '«Allí vas a estar mejor que aquí, y los dos lo sabemos». Te pasa el contrato.',
            _ => '«Dos contratos y dos carpetas. No me mezcles las fechas».',
          },
        DicenEnLaCasa.vacante => '«El cinturón de tu peso no tiene dueño y necesito a alguien que lo pelee. ¿Te atreves?».',
        DicenEnLaCasa.conCondiciones => '«Las dos cosas, sí. A mi manera: lejos de tus peleas y solo con nosotros».',
        DicenEnLaCasa.menosDinero => '«Te cojo. Pero ahí empiezas de nuevo, y lo que cobras también».',
        DicenEnLaCasa.prueba => '«Dos combates. Si va bien, te quedas. Si no, vuelves a lo tuyo y aquí no ha pasado nada».',
        DicenEnLaCasa.primeroUna => '«Antes de hablar de contratos quiero verte una noche. Tengo un hueco».',
        DicenEnLaCasa.verte => '',
        DicenEnLaCasa.demuestra => '«Todavía no. Ve a ${dondeDemostrarlo(o).nombre}, gana algo y te llamo yo».',
        DicenEnLaCasa.teNecesitan => s.porElTitulo
            ? '«Tienes un cinturón en juego y me hablas de otra cosa. Cuando pase, hablamos».'
            : s.puesto == 0
                ? '«Eres mi campeón. El cartel lo hago contigo, no sin ti».'
                : '«Estás muy cerca del cinturón. No te voy a mover ahora».',
        DicenEnLaCasa.alAcabar => q == PideALaCasa.cambio
            ? '«Me debes ${s.quedan} peleas. Cúmplelas y el papel lo pongo yo encima de la mesa».'
            : '«Se te acaba el contrato. Primero renovamos ese; lo otro va detrás».',
        DicenEnLaCasa.puerta => s.roto
            ? '«Cúrate primero. En unos meses me llamas y lo miramos».'
            : s.deTaquilla && !s.llena
                ? '«Esas noches se llenan con nombres. Cuando te conozca más gente, te pongo yo en el cartel».'
                : '«En tu peso tengo más gente que fechas. Pregúntame dentro de cinco meses».',
        DicenEnLaCasa.no => s.trato < -0.9 ? '«Primero arreglamos lo nuestro. Luego, si acaso, hablamos de otras cosas».' : '«A tu edad no te voy a construir ahí una carrera». Lo dice con cariño.',
        DicenEnLaCasa.perfil => _elInforme(o, s),
      };

  /// Lo que verían bien hoy, una por una.
  String _elInforme(OrgDeporte o, Situacion s) => [
        'Te han estado mirando para ${o.nombre}. ${comoTeQueda(o)}.',
        for (final q in loQueSePuedePedir(o))
          if (q != PideALaCasa.perfil) '· ${q.titulo}: ${loQueDiceLaCasa(q, s).titulo.toLowerCase()}.',
      ].join('\n');

  /// El papel, según lo que hayan dicho.
  void _ofrece(Solicitud s, OrgDeporte o, PideALaCasa q, DicenEnLaCasa d, Random r) {
    ponerPropuesta(s, o, r);
    final p = s.propuesta!;
    final TipoDeContrato tipo = switch ((q, d)) {
      (_, DicenEnLaCasa.primeroUna) || (PideALaCasa.especial, _) || (PideALaCasa.perfil, _) => TipoDeContrato.serie,
      (PideALaCasa.dos, _) || (PideALaCasa.aparte, DicenEnLaCasa.conCondiciones) => TipoDeContrato.dos,
      (PideALaCasa.aparte, _) => TipoDeContrato.aparte,
      (PideALaCasa.cambio, DicenEnLaCasa.prueba) => TipoDeContrato.prueba,
      (PideALaCasa.cambio, _) => TipoDeContrato.propio,
    };
    ponerCondiciones(p, o, tipo, por: d == DicenEnLaCasa.menosDinero ? 0.7 : 1);
    if (d == DicenEnLaCasa.vacante) {
      final l = [for (final a in mundoDeDeportes.ranking(o.clave, disciplina(o.deporte).categoriaPara(currentFighter.weightClass))) if (a.id != idDe(currentFighter)) a];
      if (l.isNotEmpty) {
        p
          ..rivalId = l.first.id
          ..rival = l.first.nombre
          ..titulo = true
          ..bolsa = aMano((p.bolsa * 1.4).round());
      }
    }
  }

  /// Los combates, la bolsa y la exclusiva de cada clase de contrato.
  void ponerCondiciones(PropuestaDeporte p, OrgDeporte o, TipoDeContrato tipo, {double por = 1}) {
    final double paga = por * switch (tipo) { TipoDeContrato.serie || TipoDeContrato.aparte => 1, TipoDeContrato.dos => 0.9, TipoDeContrato.prueba => 0.6, TipoDeContrato.propio => 1.05 };
    p
      ..tipo = tipo
      ..combates = switch (tipo) { TipoDeContrato.serie => 1, TipoDeContrato.dos || TipoDeContrato.prueba => 2, TipoDeContrato.aparte => 3, TipoDeContrato.propio => 4 }
      ..exclusiva = tipo != TipoDeContrato.serie
      ..bolsa = aMano((p.bolsa * paga).round())
      ..prima = aMano((p.prima * paga).round());
  }

  // ── CAMBIAR SIN DEJAR LA CASA ─────────────────────────────────────────────

  /// Por qué no puedes cambiarte hoy aunque te lo hayan firmado; null, puedes.
  String? get trabaParaCambiarte {
    final sf = scheduledFight;
    if (sf != null) return 'Tienes una fecha dentro de ${weeksUntilFight() * 2} días. Primero, esa.';
    return null;
  }

  /// Has firmado: lo de antes queda en pausa y desde hoy vives de esto.
  String cambiarteDentroDeLaCasa(OrgDeporte o) {
    final Deporte? de = deportePrincipal;
    final League? l = isProfessional ? currentLeague : null;
    String texto = '';
    if (l != null) {
      universo.pausa = EnPausa(l.acronym, peleas: max(1, fightsLeftOnContract), bolsa: currentContractPurse, puesto: currentFighter.rank, desde: mesDeHoy);
      salirDeTuContrato('${currentFighter.name} deja la jaula de ${l.siglas} y se queda en la casa: ${disciplina(o.deporte).nombre.toLowerCase()}.');
      loTuyoCon(l.acronym).mover(2);
      texto = universo.pausa!.peleas == 1 ? 'Tu contrato de la jaula queda en pausa: te guardan la pelea dos años. El puesto, no.' : 'Tu contrato de la jaula queda en pausa: te guardan las ${universo.pausa!.peleas} peleas dos años. El puesto, no.';
    } else if (de != null) {
      fichaDe(de).contrato = null;
      texto = 'El contrato de ${disciplina(de).nombre.toLowerCase()} se cambia por este.';
    }
    pasarAVivirDe(o.deporte);
    dejarHuellaDelCambio(de, o.deporte);
    return texto;
  }

  /// Si te guardan el sitio en la jaula, y por qué no puedes volver hoy.
  EnPausa? get loQueTeGuardan {
    final p = universo.pausa;
    if (p == null || !viveDeOtroDeporte || mesDeHoy - p.desde > kMesesEnPausa) return null;
    final League? l = ligaPorClave(p.liga);
    return l == null || !ligaActiva(l) ? null : p;
  }

  String volverALaJaulaDeTuCasa() {
    final p = loQueTeGuardan;
    if (p == null) return 'Ya no te guardan el sitio.';
    if (trabaParaCambiarte case final String t) return t;
    if (injuredWeeks > 0) return 'Primero, cúrate.';
    final Deporte? d = deportePrincipal;
    final League l = ligaPorClave(p.liga)!;
    // Fuera de la jaula se pierde sitio, y con el tiempo también dinero.
    final int bolsa = aMano((p.bolsa * (mesDeHoy - p.desde > 12 ? 0.85 : 1)).round());
    if (d != null) fichaDe(d).contrato = null;
    universo
      ..pausa = null
      ..oferta = null;
    pasarAVivirDe(null);
    firmarCon(l, peleas: p.peleas, bolsa: bolsa);
    universo.sinPeleaHasta = currentAbsWeek + 15;
    dejarHuellaDelCambio(d, null);
    return '${p.peleas == 1 ? 'Vuelves a la jaula de ${l.siglas}: una pelea a ${enDolares(currentContractPurse)}.' : 'Vuelves a la jaula de ${l.siglas}: ${p.peleas} peleas a ${enDolares(currentContractPurse)}.'}\n${currentFighter.rank <= 15 ? 'Vuelves al ranking, en el #${currentFighter.rank}.' : 'Tu puesto lo tiene otro. Se recupera como se ganó.'}';
  }

  /// La puerta de la jaula de tu casa, viniendo de otra de sus disciplinas.
  League? get laJaulaDeTuCasa => enLaJaulaDeTuCasa ? null : ligaPorClave(laCasa?.liga ?? '');

  /// Pides pasar a la jaula sin salir de la casa. La oferta, si la hay, es la de
  /// siempre (lib/cambio_de_deporte.dart).
  String pedirLaJaulaDeTuCasa() {
    final League? l = laJaulaDeTuCasa;
    if (l == null) return '';
    if (loQueTeGuardan != null) return volverALaJaulaDeTuCasa();
    if (universo.oferta != null) return 'Ya tienes una oferta encima de la mesa.';
    if (mesDeHoy - _mesDe('jaula') < 6) return 'Se lo preguntaste hace poco. Dales medio año.';
    if (currentFighter.age < 18) return 'Hasta los 18 no se puede firmar para la jaula.';
    _apunta('jaula');
    // La casa ya te conoce: pide algo menos que a uno de fuera.
    final double vale = max(valorDeportivo * 1.0, (valorDeportivo + valorComercial) / 2) + tratoConTuCasa * 8 + (universo.jaula > 40 ? 8 : 0);
    if (vale < l.prestige * 0.62) {
      return '${l.siglas} dice que todavía no.\n«Lo tuyo lo haces muy bien. Esto es otra cosa».\n${universo.jaula < 30 ? '«Aprende a moverte en una jaula y vuelve».' : '«Haz un par de peleas en una más pequeña y vuelve».'}';
    }
    ponerOfertaDeLaJaula(l, azarDeHistorias);
    return '${l.siglas} quiere verte en la jaula. La oferta está en la app Deportes: se puede discutir punto por punto.';
  }

  // ── DOS FECHAS ────────────────────────────────────────────────────────────

  bool _aGolpes(ScheduledFight s) => !s.boxeo || grupoDe(Deporte.de(s.deporte) ?? Deporte.boxeo).index >= Grupo.golpeo.index;

  int faltanPara(ScheduledFight s) => avancesHasta(s.targetWeek, s.targetMonth, s.targetYear);

  /// Se puede tener otra fecha además de la firmada: una de las dos, de lo tuyo.
  bool cabeOtraFecha(OrgDeporte o) {
    final sf = scheduledFight;
    if (sf == null) return true;
    if (segundaFecha != null || sf.isKotsFight || sf.granPrix || sf.reality || sf.nacional || sf.superpelea) return false;
    // Dos modalidades de lo mismo (con kimono y sin él) se llevan a la vez.
    final Deporte? otro = sf.boxeo ? Deporte.de(sf.deporte) : null;
    if (otro != null && otro != o.deporte && sonFamilia(otro, o.deporte)) return true;
    final bool suya = sf.boxeo ? deportePrincipal != null && deporteDeLaNoche == deportePrincipal : deportePrincipal == null && isProfessional;
    return suya != (o.deporte == deportePrincipal);
  }

  /// Cómo queda una noche en [o] dentro de [d] avances con lo ya firmado.
  ({Encaje encaje, int entreMedias, bool antes}) comoCae(OrgDeporte o, int d) {
    final sf = scheduledFight;
    if (sf == null) return (encaje: Encaje.bien, entreMedias: 0, antes: true);
    final int otra = weeksUntilFight();
    final bool antes = d < otra;
    final bool golpes = antes ? grupoDe(o.deporte).index >= Grupo.golpeo.index : _aGolpes(sf);
    final int dias = (otra - d).abs();
    // El sábado con kimono y el lunes sin él: en el tapiz se hace.
    if (!golpes && dias > 0 && sf.boxeo && sonFamilia(Deporte.de(sf.deporte) ?? o.deporte, o.deporte)) {
      return (encaje: dias < kCampamentoEntero ? Encaje.justo : Encaje.bien, entreMedias: dias, antes: antes);
    }
    return (encaje: encajan(dias, antesAGolpes: golpes), entreMedias: dias, antes: antes);
  }

  /// La fecha que mejor cae: entera, justa o, si no hay otra, la primera.
  int fechaQueCabe(OrgDeporte o, int primera) {
    if (scheduledFight == null || !cabeOtraFecha(o)) return primera;
    // Ni al año que viene: un campeonato de cada dos años no es «un hueco».
    final l = o.meses.isEmpty ? [for (int i = 0; i < 6; i++) primera + i * 12] : [for (final d in proximasFechas(o, 4)) if (d - primera <= kAlOtroAno) d];
    return l.where((d) => comoCae(o, d).encaje == Encaje.bien).firstOrNull ?? l.where((d) => comoCae(o, d).encaje == Encaje.justo).firstOrNull ?? primera;
  }

  /// Lo que hay que pensar antes de firmar una segunda fecha.
  List<LineaDeAnalisis> analizarLasFechas(OrgDeporte o, int d) {
    final sf = scheduledFight;
    if (sf == null) return const [];
    final c = comoCae(o, d);
    final x = losDeportes.siHay(idDe(currentFighter), o.deporte);
    final bool golpes = c.antes ? grupoDe(o.deporte).index >= Grupo.golpeo.index : _aGolpes(sf);
    final int dias = c.entreMedias * 2;
    return [
      (que: 'Entre una y otra', hay: switch (c.encaje) {
        Encaje.noCabe => golpes ? '$dias días. Después de una noche a golpes hacen falta ${kTrasLosGolpes * 2}.' : '$dias días. Después de un día de tapiz hacen falta ${kTrasElSuelo * 2}.',
        Encaje.justo => '$dias días. A la segunda llegarás sin campamento entero.',
        Encaje.bien => '$dias días. Da tiempo a preparar las dos.',
      }, va: c.encaje == Encaje.bien ? 1 : -1),
      (que: 'Si te rompes', hay: golpes ? 'Un nocaut en la primera te quita la segunda.' : 'Una rodilla en la primera te quita la segunda.', va: -1),
      (que: 'El peso', hay: c.encaje == Encaje.bien ? 'Hay margen para subir y volver a bajar.' : 'Son dos básculas casi seguidas.', va: c.encaje == Encaje.bien ? 0 : -1),
      (que: 'Quién te prepara', hay: (x?.dedicas ?? 0) == 0 ? 'Nadie: a ese deporte no le das ni una tarde.' : '${kMaestros[x!.maestro]}. ${kDedicaciones[x.dedicas]}.', va: (x?.dedicas ?? 0) == 0 ? -1 : 1),
      (que: 'Cómo llegas', hay: fatigue >= 60 ? 'Vas cansado.' : fatigue >= 35 ? 'Con carga encima.' : 'Fresco.', va: fatigue >= 60 ? -1 : fatigue >= 35 ? 0 : 1),
    ];
  }

  /// Deja [nueva] en su sitio: la que llega antes, delante.
  void ponerLaFecha(ScheduledFight nueva) {
    final sf = scheduledFight;
    if (sf == null) {
      scheduledFight = nueva;
      return;
    }
    if (faltanPara(nueva) < faltanPara(sf)) {
      segundaFecha = sf;
      scheduledFight = nueva;
      assignedReferee = null;
    } else {
      segundaFecha = nueva;
    }
    ligaDeLaSegunda = segundaFecha!.boxeo ? '' : currentLeague?.acronym ?? '';
  }

  /// La fecha de la primera se ha movido: las dos noches no pueden caer el
  /// mismo día, y la que llega antes va delante.
  void ordenarLasFechas() {
    final s = segundaFecha, sf = scheduledFight;
    if (s == null || sf == null) return;
    final int dif = faltanPara(s) - faltanPara(sf);
    if (dif > 0) return;
    if (dif < 0) {
      segundaFecha = sf;
      scheduledFight = s;
      assignedReferee = null;
      ligaDeLaSegunda = sf.boxeo ? '' : currentLeague?.acronym ?? '';
      return;
    }
    final String org = orgDeDeporte(s.orgDeporte)?.nombre ?? '';
    final Deporte? d = s.boxeo ? Deporte.de(s.deporte) : null;
    // Un torneo no se mueve por nadie: esa noche se pierde.
    if (d != null && s.atleta == 0 && disciplina(d).formato == Formato.torneo) {
      segundaFecha = null;
      ligaDeLaSegunda = '';
      alBuzon('Tu equipo', 'Se cae lo de $org: te coincide con la otra fecha.', importante: true);
      return;
    }
    final f = fechaDentroDe(faltanPara(sf) + (_aGolpes(sf) ? kTrasLosGolpes : kTrasElSuelo));
    s
      ..targetWeek = f.$1
      ..targetMonth = f.$2
      ..targetYear = f.$3;
    alBuzon('Tu equipo', s.boxeo ? 'Dos noches te caían el mismo día: se retrasa la de $org.' : 'Dos noches te caían el mismo día: se retrasa la pelea contra ${s.opponent.name}.', importante: true);
  }

  /// Pasó la primera (o se cayó): la otra pasa delante, si llegas.
  void pasaLaSegundaFecha() {
    if (isRetired) segundaFecha = null;
    final s = segundaFecha;
    if (s == null || scheduledFight != null) return;
    final String liga = ligaDeLaSegunda;
    segundaFecha = null;
    ligaDeLaSegunda = '';
    final int faltan = faltanPara(s);
    final String org = orgDeDeporte(s.orgDeporte)?.nombre ?? '';
    void seCae(String porque) {
      alBuzon('Tu equipo', '${s.boxeo ? 'Se cae lo de $org.' : 'Se cae la pelea contra ${s.opponent.name}.'}\n$porque', importante: true);
      noticia(s.boxeo ? '${currentFighter.name} no estará en $org.' : '${currentFighter.name} se cae de su pelea contra ${s.opponent.name}.');
    }

    if (!s.boxeo && (currentLeague?.acronym != liga || currentLeague == null)) return;
    if (faltan < 1) return seCae('Se ha pasado la fecha.');
    if (injuredWeeks >= faltan) {
      if (!s.boxeo) promoterSatisfaction = (promoterSatisfaction - 6).clamp(0, 100);
      return seCae(s.boxeo ? 'Con esta baja no llegas.' : 'Con esta baja no llegas, y a tu promotora no le ha hecho gracia.');
    }
    if (suspensionMedica >= faltan) return seCae('La comisión no te deja competir ese día.');
    if (!s.boxeo && delMundo(s.opponent.name) == null) return seCae('Tu rival ya no pelea. Te buscan a otro.');
    if (faltan < 15) s.pocoAviso = true;
    scheduledFight = s;
  }

  /// Las noches que has competido en medio año, en lo que sea.
  int get nochesEnMedioAno {
    final int hoy = mesDeHoy;
    return currentFighter.history.where((h) => h.ano > 0 && hoy - (h.ano * 12 + h.mes - 1) < 6).length +
        {for (final f in deportesTocados) for (final c in f.combates) if (hoy - c.cuando < 6) '${c.org}|${c.cuando}'}.length;
  }

  // ── LO QUE PIENSAN DE TI ──────────────────────────────────────────────────

  /// Lo que hiciste en una disciplina cuenta en la otra. Devuelve lo que se dice.
  String loQueDejaEnTuCasa(OrgDeporte o, Salio s, {bool titulo = false}) {
    final CasaDeDeportes? c = laCasa;
    if (c == null || !esDeTuCasa(o) || s == Salio.nulo) return '';
    final String casa = nombreDeLaCasa(c);
    if (c.liga.isNotEmpty) loTuyoCon(c.liga).mover(s == Salio.gana ? (titulo ? 8 : 3) : s == Salio.pierde ? -1 : 1);
    if (s == Salio.gana) _apunta('gana.${o.clave}');
    if (o.deporte == deportePrincipal) return s == Salio.gana && titulo && _estrellaDeLaCasa(c) ? '\nCampeón en dos disciplinas de la misma casa. Desde hoy, el cartel empieza por tu nombre.' : '';
    // «Los que llevan lo tuyo», solo si la casa organiza lo tuyo.
    final bool llevanLoTuyo = deportePrincipal == null ? enLaJaulaDeTuCasa : [...c.orgs, ...c.aliadas].any((x) => orgDeDeporte(x)?.deporte == deportePrincipal);
    if (enLaJaulaDeTuCasa) promoterSatisfaction = (promoterSatisfaction + (s == Salio.gana ? (titulo ? 10 : 5) : s == Salio.pierde ? -3 : 1)).clamp(0, 100);
    if (s == Salio.gana) {
      if (_estrellaDeLaCasa(c)) return '\nCampeón en dos disciplinas de la misma casa. Desde hoy, el cartel empieza por tu nombre.';
      return llevanLoTuyo ? '\nEn $casa lo han visto todos, también los que llevan lo tuyo.' : '\nEn $casa lo han visto todos.';
    }
    final f = fichaDe(o.deporte);
    if (s == Salio.pierde && f.racha <= -2) {
      currentFighter.gainFollowers(-(currentFighter.socialMediaFollowers * 0.01).round());
      return llevanLoTuyo
          ? '\nSon ${-f.racha} seguidas aquí. En $casa ya preguntan si te está quitando sitio en lo tuyo.'
          : '\nSon ${-f.racha} seguidas aquí. En $casa ya preguntan si merece la pena.';
    }
    return '';
  }

  /// Dos cinturones de la misma casa a la vez: una vez, y se nota en la bolsa.
  bool _estrellaDeLaCasa(CasaDeDeportes c) {
    final int cinturones = (enLaJaulaDeTuCasa && currentFighter.rank == 0 ? 1 : 0) + deportesTocados.where((f) => f.titulos.any((t) => !t.torneo && t.hasta == 0 && c.orgs.contains(t.org))).length;
    if (cinturones < 2 || universo.pasado.containsKey('casa.estrella.${c.clave}')) return false;
    _apunta('estrella.${c.clave}');
    if (enLaJaulaDeTuCasa) currentContractPurse = aMano((currentContractPurse * 1.25).round());
    for (final f in deportesTocados) {
      final k = f.contrato;
      if (k != null && c.orgs.contains(k.org)) k.bolsa = aMano((k.bolsa * 1.25).round());
    }
    currentFighter.gainFollowers(120000);
    bonusReputation += 8;
    ponerHito(TipoHito.titulo, 'Campeón en dos disciplinas', detalle: nombreDeLaCasa(c));
    recordar(TipoDeHecho.vida, quien: [idDe(currentFighter)], importancia: 5, datos: {'que': 'dosDisciplinas', 'o': c.orgs.first});
    noticia('${currentFighter.name}, campeón en dos disciplinas de ${nombreDeLaCasa(c)}.');
    return true;
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  void mesDeTuCasa(Random r) {
    _pasanLasPausas();
    _dosFrentes(r);
    if (modoDeDeportes == Modo.simplificado || isRetired && !entrenando) return;
    if (_loQueQuedoPendiente(r)) return;
    if (_laCasaPiensaEnTi(r)) return;
    _teTientanDeFuera(r);
  }

  void _pasanLasPausas() {
    final p = universo.pausa;
    if (p == null) return;
    if (deportePrincipal == null) {
      universo.pausa = null;
      return;
    }
    final League? l = ligaPorClave(p.liga);
    if (mesDeHoy - p.desde == kMesesEnPausa - 2 && l != null) alBuzon(l.siglas, 'Dentro de dos meses dejamos de guardarte el sitio en la jaula. Si quieres volver, es ahora.', importante: true);
    if (mesDeHoy - p.desde > kMesesEnPausa || l == null || !ligaActiva(l)) universo.pausa = null;
  }

  /// Dos deportes a la vez se pagan si no se para nunca.
  void _dosFrentes(Random r) {
    final bool dos = deportesTocados.where((f) => f.combates.isNotEmpty && mesDeHoy - f.combates.last.cuando < 6).length + (currentFighter.history.any((h) => h.ano > 0 && mesDeHoy - (h.ano * 12 + h.mes - 1) < 6) ? 1 : 0) >= 2;
    final int n = nochesEnMedioAno;
    if (!dos || n < 4 || mesDeHoy - _mesDe('cansado') < 5) return;
    _apunta('cansado');
    fatigue = (fatigue + 12 + n * 2).clamp(0, 100);
    final String forma = pelearPeor(min(4, n - 1), 3, 'dos deportes a la vez');
    String t = 'Llevas $n noches en medio año, entre unas reglas y otras. Vas a menos en las dos. $forma';
    if (n >= 5 && injuredWeeks == 0 && r.nextInt(100) < 35) t += '\nY el cuerpo ya ha avisado: ${bajaPorEvento(4 + r.nextInt(4))}.';
    alBuzon('Tu equipo', t.trim(), importante: true);
  }

  bool get _puedenLlamar => losDeportes.abiertas.isEmpty && injuredWeeks == 0 && !suspendido && segundaFecha == null && reality == null && !isInKots && !enGrandPrix && fuera == null && parado == null;

  /// Lo que se quedó en «cuando ganes algo», «dentro de cinco meses» o «cuando
  /// acabes el contrato»: cumplen su palabra.
  bool _loQueQuedoPendiente(Random r) {
    if (laCasa == null || !_puedenLlamar) return false;
    for (final o in lasOtrasDeTuCasa) {
      if (_cumpliste(o) && losDeportes.siHay(idDe(currentFighter), o.deporte)?.contrato == null) {
        final d = loQueDiceLaCasa(PideALaCasa.especial, situacionPara(o));
        if (d.propone) {
          _olvida('demuestra.${o.clave}');
          _teLlamaLaCasa(o, PideALaCasa.especial, d, '«Me dijiste que ganarías algo y lo has ganado. Lo prometido».', r);
          return true;
        }
      }
      if (_mesDe('puerta.${o.clave}') == mesDeHoy && losDeportes.siHay(idDe(currentFighter), o.deporte)?.contrato == null) {
        alBuzon(nombreDeLaCasa(laCasa!), 'Quedamos en hablar por estas fechas de ${o.nombre}. Si sigues queriendo, dínoslo.', importante: true);
        return false;
      }
      for (final q in const [PideALaCasa.cambio, PideALaCasa.dos, PideALaCasa.aparte]) {
        final String k = 'alAcabar.${o.clave}.${q.name}';
        final int cuando = _mesDe(k);
        if (cuando < 0) continue;
        if (mesDeHoy - cuando > 30) {
          _olvida(k);
          continue;
        }
        // Para cambiar, las peleas cumplidas; para lo otro, el papel renovado.
        final bool toca = q == PideALaCasa.cambio ? fightsLeftOnContract <= 1 : fightsLeftOnContract >= 2;
        if (!toca || scheduledFight != null) continue;
        final d = loQueDiceLaCasa(q, situacionPara(o));
        if (!d.propone) continue;
        _olvida(k);
        _teLlamaLaCasa(o, q, d, q == PideALaCasa.cambio ? '«Has cumplido. Yo también: aquí tienes el papel».' : '«Renovado lo primero, vamos con lo segundo».', r);
        return true;
      }
    }
    return false;
  }

  void _teLlamaLaCasa(OrgDeporte o, PideALaCasa q, DicenEnLaCasa d, String dicen, Random r) {
    final s = Solicitud(losDeportes.siguiente++, o.clave, Via.casa, currentAbsWeek, responde: currentAbsWeek + 12, pide: q)
      ..dice = d
      ..interes = 70;
    losDeportes.apuntarSolicitud(s);
    _ofrece(s, o, q, d, r);
    s.dicen = dicen;
    alBuzon(nombreDeLaCasa(laCasa!), '$dicen\n${o.nombre}. El papel está en la app Deportes, en «Conversaciones».', importante: true);
  }

  /// La casa también tiene carteles que llenar: a veces se acuerda ella de ti.
  bool _laCasaPiensaEnTi(Random r) {
    if (laCasa == null || !_puedenLlamar || scheduledFight != null || currentOffer != null || mesDeHoy - _mesDe('llama') < 10) return false;
    final l = <(OrgDeporte, DicenEnLaCasa, int)>[];
    for (final o in lasOtrasDeTuCasa) {
      if (losDeportes.siHay(idDe(currentFighter), o.deporte)?.contrato != null || trabaDeSiempre(o) != null) continue;
      final d = loQueDiceLaCasa(PideALaCasa.especial, situacionPara(o));
      if (d != DicenEnLaCasa.si && d != DicenEnLaCasa.vacante) continue;
      final bool cerca = lasOtrasDeTuCasa.any((y) => mesDeHoy - _mesDe('gana.${y.clave}') < 7) || [...?laCasa?.orgs].any((y) => mesDeHoy - _mesDe('gana.$y') < 4);
      l.add((o, d, 6 + (cerca ? 9 : 0) + (d == DicenEnLaCasa.vacante ? 8 : 0)));
    }
    if (l.isEmpty) return false;
    l.shuffle(r);
    l.sort((a, b) => b.$3.compareTo(a.$3));
    if (r.nextInt(100) >= l.first.$3) return false;
    _apunta('llama');
    final (o, d, _) = l.first;
    _teLlamaLaCasa(o, PideALaCasa.especial, d, d == DicenEnLaCasa.vacante ? _loQueDicen(o, PideALaCasa.especial, d, situacionPara(o)) : '«Se me ha caído uno del cartel y he pensado en ti. Una noche, otras reglas, y vuelves a lo tuyo».', r);
    return true;
  }

  /// Lo que haces en otra disciplina lo ven también los de enfrente.
  void _teTientanDeFuera(Random r) {
    final League? l = currentLeague;
    if (l == null || !isProfessional || deportePrincipal != null || pendingEvent != null || !_puedenLlamar || scheduledFight != null || mesDeHoy - _mesDe('tientan') < 18) return;
    final casas = <OrgDeporte>[];
    for (final f in deportesTocados) {
      final int buenas = f.combates.where((c) => mesDeHoy - c.cuando < 15 && c.salio == Salio.gana && (orgDeDeporte(c.org)?.nivel.index ?? 0) >= NivelDeOrg.internacional.index).length;
      if (buenas < 2 || f.contrato != null) continue;
      casas.addAll([
        for (final o in orgsDe(f.deporte))
          if (o.nivel == NivelDeOrg.mundial && o.tipo == TipoDeOrg.promotora && o.porVeladas && !esDeTuCasa(o) && trabaPara(o) == null && nivelEn(f.deporte) >= o.liston - 12) o,
      ]);
    }
    if (casas.isEmpty || r.nextInt(100) >= 12) return;
    _apunta('tientan');
    final o = casas[r.nextInt(casas.length)];
    final String casa = l.siglas;
    final Deporte d = o.deporte;
    traer(RandomEvent(
      'Una llamada que no esperabas',
      'Llaman de ${o.nombre}. Te han visto en ${disciplina(d).nombre.toLowerCase()} y te quieren en su cartel.\nTienes contrato con $casa, y ellos lo saben.',
      'Contárselo a $casa y pedir permiso',
      'Decirles que no, y que $casa lo sepa',
      (m) {
        final String? no = m.loQueDiceTuPromotora(o);
        if (no != null) {
          m.loTuyoCon(l.acronym).mover(-1);
          return '$casa no te deja.\n«$no»\nLos de ${o.nombre} dicen que volverán a llamar.';
        }
        m.queTeLlamen(o);
        return '$casa firma el permiso.\nLa propuesta de ${o.nombre} está en la app Deportes, en «Conversaciones».';
      },
      (m) {
        m.loTuyoCon(l.acronym).mover(6);
        m.promoterSatisfaction = (m.promoterSatisfaction + 6).clamp(0, 100);
        return 'En $casa se enteran esa misma tarde.\nNo dicen gracias. Al mes siguiente te cogen el teléfono a la primera.';
      },
      optionC: 'Irte con ellos',
      onOptionC: (m) => m.irteALaCasaDeEnfrente(o),
    )..de = Sistema.disciplinas);
  }

  /// Cambiar de promotora y de deporte el mismo día: alguien paga tu salida.
  String irteALaCasaDeEnfrente(OrgDeporte o) {
    final League? l = currentLeague;
    if (l == null) return '';
    final int cuesta = loQueCuestaIrte;
    final bool pagasTu = money >= cuesta * 2;
    if (pagasTu) apuntar('Multas', -cuesta);
    loTuyoCon(l.acronym).mover(-14);
    salirDeTuContrato('${currentFighter.name} deja ${l.siglas} y firma con ${o.nombre}.');
    pasarAVivirDe(o.deporte);
    dejarHuellaDelCambio(null, o.deporte);
    final int bolsa = aMano((o.paga * (pagasTu ? 0.8 : 0.5)).round());
    fichaDe(o.deporte).contrato = ContratoDeporte(o.clave, quedan: 4, bolsa: bolsa, prima: aMano(bolsa ~/ 3), exclusiva: true, hasta: mesDeHoy + 26, tipo: TipoDeContrato.propio, desde: mesDeHoy);
    return '${pagasTu ? 'Pagas ${enDolares(cuesta)} por salir.' : 'Tu salida la pagan ellos, y te la descuentan de la bolsa.'}\n'
        'Firmas cuatro combates con ${o.nombre}, a ${enDolares(bolsa)} cada uno. Desde hoy vives de ${disciplina(o.deporte).nombre.toLowerCase()}.\nEn ${l.siglas} quitan tu foto del pasillo.';
  }

  // ── EL CONTRATO SE ACABA ──────────────────────────────────────────────────

  /// El papel se ha cumplido (o ha vencido). true, si la casa se encarga.
  bool acabaElDeLaCasa(FichaDeporte f, ContratoDeporte c, Random r, {bool vencido = false}) {
    if (c.tipo == TipoDeContrato.serie) return false;
    final o = orgDeDeporte(c.org);
    if (o == null) return false;
    // Si no hubo fecha, no fue por ti: se alarga.
    if (vencido && c.quedan > 0) {
      c.hasta = mesDeHoy + 6;
      return true;
    }
    final suyas = [for (final k in f.combates) if (k.org == c.org && k.cuando >= c.desde) k];
    final int ganadas = suyas.where((k) => k.salio == Salio.gana).length;
    final bool bien = ganadas * 2 >= suyas.length;
    f.contrato = null;
    if (bien) {
      final s = _queVuelvanAFirmar(o, c, r);
      alBuzon(o.nombre, c.tipo == TipoDeContrato.prueba ? 'La prueba ha salido bien. Te quedas: el contrato nuevo está en la app Deportes, en «Conversaciones».' : 'Has cumplido el contrato y queremos seguir. El nuevo está en la app Deportes, en «Conversaciones».', importante: true);
      s.dicen = c.tipo == TipoDeContrato.prueba ? '«Dos combates y no me has dado un disgusto. Este es el de verdad».' : '«Otra vez los mismos, y contentos».';
      return true;
    }
    if (c.tipo == TipoDeContrato.prueba && loQueTeGuardan != null && pendingEvent == null) {
      traer(_seAcaboLaPrueba(o));
    } else {
      alBuzon(o.nombre, 'Se acabó el contrato y no lo renuevan. $ganadas de ${suyas.length}: no les salen las cuentas.', importante: true);
    }
    return true;
  }

  Solicitud _queVuelvanAFirmar(OrgDeporte o, ContratoDeporte c, Random r) {
    final s = queTeLlamen(o);
    final p = s.propuesta;
    if (p != null) {
      final TipoDeContrato tipo = c.tipo == TipoDeContrato.prueba ? TipoDeContrato.propio : c.tipo;
      ponerCondiciones(p, o, tipo);
      if (!p.titulo) p.bolsa = max(p.bolsa, aMano((c.bolsa * (c.tipo == TipoDeContrato.prueba ? 1.4 : 1.1)).round()));
    }
    return s;
  }

  RandomEvent _seAcaboLaPrueba(OrgDeporte o) {
    final p = universo.pausa!;
    final String liga = ligaPorClave(p.liga)?.siglas ?? p.liga;
    return RandomEvent(
      'Se acabó la prueba',
      'El de ${o.nombre} apaga el proyector. «No ha salido», dice.\n${p.peleas == 1 ? 'En la jaula de $liga te siguen guardando una pelea.' : 'En la jaula de $liga te siguen guardando ${p.peleas} peleas.'}',
      'Volver a la jaula',
      'Seguir en esto por tu cuenta',
      (m) => m.volverALaJaulaDeTuCasa(),
      (m) {
        m.universo.pausa = null;
        m.currentFighter.morale = (m.currentFighter.morale + 3).clamp(5, 100);
        return 'Recoges tus cosas y das las gracias.\nDesde mañana buscas tú las fechas. En $liga dejan de guardarte el sitio.';
      },
    )..de = Sistema.disciplinas;
  }

  // ── LOS DEMÁS TAMBIÉN ─────────────────────────────────────────────────────

  /// Cada año, alguno de la jaula de una casa prueba en otra de sus disciplinas.
  void losQueCruzanDentroDeSuCasa(Random r, int ano) {
    for (final c in kCasasDeDeportes) {
      final League? l = ligaPorClave(c.liga);
      if (l == null || !ligaActiva(l) || r.nextInt(100) >= 75) continue;
      final o = orgDeDeporte(c.orgs[r.nextInt(c.orgs.length)])!;
      final x = disciplina(o.deporte);
      final gente = [
        for (final f in mundo)
          if (f.leagueTag == etiquetaPrincipal(l.acronym) && f.id > 0 && f.id != idDe(currentFighter) && f.rank >= 4 && f.age <= x.declive + 2 && !companeros.contains(f.name) && !rivalesFirmados.contains(f.name) && mundoDeDeportes.porId(f.id) == null) f,
      ]..sort((a, b) => x.baseDe(b).compareTo(x.baseDe(a)));
      if (gente.isEmpty) continue;
      final Fighter f = gente[r.nextInt(min(8, gente.length))];
      final double nivel = x.baseDe(f) * x.traslado + 5;
      if (nivel < o.liston - 16) continue;
      mundoDeDeportes
        ..entra(Atleta(id: f.id, nombre: f.name, pais: paisDe(f), deporte: o.deporte, cat: x.categoriaPara(f.weightClass), nivel: nivel, techo: 90, nacio: ano - f.age, org: o.clave, enLaJaula: true))
        ..contar(SucesoDeDeporte(mesDeHoy, QuePaso.alRing, o.deporte, o.clave, x.categoriaPara(f.weightClass), f.id, f.name));
      noticia('${f.name} pelea en la jaula de ${l.siglas} y ahora también en ${o.nombre}.');
    }
  }
}
