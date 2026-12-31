// Las decisiones que trae competir en otra cosa: tu entrenador de siempre, la
// selección, dos cinturones a la vez, una plaza que era de otro. Salen de la
// situación, una vez por carrera cada una, y ninguna es la buena evidente.
//
// Lo que dicen, pasa: si le dejas la plaza al chaval, tú no vas; si te
// concentras tres semanas, no entrenas lo tuyo.
//
// (test/deportes_partida_test.dart)
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'carrera_deportes.dart';
import 'cercanos.dart';
import 'consecuencias.dart';
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'manager.dart';
import 'permisos.dart';
import 'memoria.dart';
import 'promotoras_de_la_partida.dart';
import 'random_events.dart' show enDolares;
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'vivir_del_deporte.dart';

enum EscenaDeDeporte {
  tuEntrenador, seleccion, exhibicion, elCampeonTeNombra, elClubDeSiempre, deLleno, laRodilla, dosCinturones, elMaestro,
  tuHijo, elCompanero, sinPermiso, laPlazaDelChaval, turista, elJuez,
}

const int kMesesEntreEscenasDeDeporte = 6;

extension HistoriasDeDeportes on Manager {
  void _ya(EscenaDeDeporte x) => losDeportes.hechas.add(x.name);
  void _animo(int n) => currentFighter.morale = (currentFighter.morale + n).clamp(5, 100);
  void _cansa(int n) => fatigue = (fatigue + n).clamp(0, 100).toDouble();
  void _conElEntrenador(String quien, int n) {
    final e = estadoDe(quien);
    e.lealtad = (e.lealtad + n).clamp(0, 100);
  }

  /// Las que tienen fecha no esperan a que toque.
  static const _conPrisa = {EscenaDeDeporte.laRodilla, EscenaDeDeporte.elCompanero, EscenaDeDeporte.sinPermiso, EscenaDeDeporte.laPlazaDelChaval};

  RandomEvent? escenaDeDeporteDeHoy(Random r) {
    if (modoDeDeportes != Modo.completo || !peleasTu || fuera != null || pendingEvent != null || injuredWeeks > 0 || !cabeOtraDecision) return null;
    final bool toca = mesDeHoy - losDeportes.ultimaDecision >= kMesesEntreEscenasDeDeporte && r.nextInt(100) < (38 * opciones.realismo.factorDeFrecuencia).round();
    for (final x in [...EscenaDeDeporte.values]..shuffle(r)) {
      if (!toca && !_conPrisa.contains(x)) continue;
      final e = escenaDeDeporte(x, r);
      if (e == null) continue;
      losDeportes.ultimaDecision = mesDeHoy;
      contarDecision();
      return e;
    }
    return null;
  }

  FichaDeporte? get _elTuyo => deportesTocados.where((f) => f.total > 0 || f.dedicas > 0).firstOrNull;

  /// Una de ellas, o null si hoy no pega.
  RandomEvent? escenaDeDeporte(EscenaDeDeporte x, Random r) {
    if (losDeportes.hechas.contains(x.name)) return null;
    final FichaDeporte? f = _elTuyo;
    final String? t = entrenadorPrincipal?.nombre;
    final sf = scheduledFight;
    switch (x) {
      case EscenaDeDeporte.tuEntrenador:
        final y = deportesTocados.where((f) => f.dedicas >= 2).firstOrNull;
        return y == null || t == null || currentLeague == null ? null : _tuEntrenador(y, t);
      case EscenaDeDeporte.seleccion:
        // La selección solo llama por lo que sigues haciendo: viviendo de otro
        // deporte, por el tuyo; desde la jaula, por uno al que aún le dedicas.
        final y = deportesTocados
            .where((f) => disciplina(f.deporte).formato == Formato.torneo && f.v >= 6 && f.titulos.any((t) => t.puesto == 1))
            .where((f) => f.dejado == 0 && f.dedicas > 0 && (!viveDeOtroDeporte || f.deporte == deportePrincipal))
            .firstOrNull;
        return y == null || (sf != null && weeksUntilFight() < 20) ? null : _seleccion(y);
      case EscenaDeDeporte.exhibicion:
        final o = kOrgsDeDeporte.where((o) => o.criterio == Acceso.taquilla && currentFighter.socialMediaFollowers >= seguidoresPara(o) && !losDeportes.abiertas.any((s) => s.org == o.clave)).toList();
        return o.isEmpty || sf != null || suspendido ? null : _exhibicion(o[r.nextInt(o.length)]);
      case EscenaDeDeporte.elCampeonTeNombra:
        for (final y in deportesTocados) {
          if (y.v < 5 || y.racha < 3 || disciplina(y.deporte).formato != Formato.velada || sf != null) continue;
          final int cat = disciplina(y.deporte).categoriaPara(currentFighter.weightClass);
          for (final o in orgsDe(y.deporte)) {
            if (o.nivel.index < NivelDeOrg.nacional.index || o.criterio != Acceso.deportiva || !tienesCartel(o) || nivelEn(y.deporte) < o.liston - 6) continue;
            if (y.contrato != null && y.contrato!.org != o.clave) continue;
            final Atleta? a = mundoDeDeportes.porId(mundoDeDeportes.trono(o.clave, cat)?.id ?? 0);
            if (a != null && a.org == o.clave && !losDeportes.abiertas.any((s) => s.org == o.clave)) return _elCampeon(y, o, a);
          }
        }
        return null;
      case EscenaDeDeporte.elClubDeSiempre:
        final y = deportesTocados.where((f) => f.total >= 6 && f.titulos.isNotEmpty && orgsDe(f.deporte).any((o) => o.deCasa)).firstOrNull;
        return y == null || money < 12000 ? null : _elClub(y, orgsDe(y.deporte).firstWhere((o) => o.deCasa));
      case EscenaDeDeporte.deLleno:
        // Es dejar la jaula: quien ya vive de otra cosa no tiene que dejarla.
        return viveDeOtroDeporte || f == null || f.total < 5 || f.dedicas >= 3 || currentFighter.age > 32 || comoSeTeVe(f.deporte) == 'Acabas de llegar' || aptitudPara(f.deporte) < 1 ? null : _deLleno(f);
      case EscenaDeDeporte.laRodilla:
        final o = orgDeLaNoche;
        return sf == null || o == null || !esDiaDeTorneo || o.nivel.index < NivelDeOrg.internacional.index || weeksUntilFight() > 14 || weeksUntilFight() < 2 ? null : _laRodilla(o);
      case EscenaDeDeporte.dosCinturones:
        final y = deportesTocados.where((f) => f.campeon).firstOrNull;
        return y == null || currentLeague == null || currentFighter.rank != 0 || !isProfessional ? null : _dosCinturones(y);
      case EscenaDeDeporte.elMaestro:
        final y = deportesTocados.where((f) => f.dedicas > 0 && f.maestro < 2 && f.hecho >= 20).firstOrNull;
        return y == null || money < 15000 ? null : _elMaestro(y);
      case EscenaDeDeporte.tuHijo:
        final h = casa.estan.where((c) => c.papel == Papel.hijo && c.edad(year) >= 8 && c.edad(year) <= 16).firstOrNull;
        return f == null || h == null ? null : _tuHijo(h, f);
      case EscenaDeDeporte.elCompanero:
        if (sf == null || !esDiaDeTorneo || companeros.isEmpty || weeksUntilFight() > 14 || weeksUntilFight() < 2 || !(orgDeLaNoche?.deCasa ?? false)) return null;
        final c = [for (final n in companeros) if (delMundo(n) case final Fighter x? when x.weightClass == currentFighter.weightClass) x];
        return c.isEmpty ? null : _elCompanero(c[r.nextInt(c.length)], orgDeLaNoche!);
      case EscenaDeDeporte.sinPermiso:
        final s = losDeportes.solicitudes.where((s) => s.estado == EstadoDeSolicitud.rechazada && s.porque == PorQueNo.permiso && currentAbsWeek - s.responde < 20).firstOrNull;
        return s == null || currentLeague == null || sf != null ? null : _sinPermiso(s, orgDeDeporte(s.org)!);
      case EscenaDeDeporte.laPlazaDelChaval:
        for (final y in deportesTocados) {
          final o = orgsDe(y.deporte).where((o) => o.criterio == Acceso.seleccion && escalonDeAbajo(o)?.nivel == NivelDeOrg.nacional && podioEn(escalonDeAbajo(o)!)).firstOrNull;
          if (o == null || y.titulos.where((t) => t.org == escalonDeAbajo(o)!.clave).length > 2) continue;
          final l = [for (final a in mundoDeDeportes.gente[y.deporte] ?? const <Atleta>[]) if (orgDeDeporte(a.org)?.deCasa ?? false) if (a.edad(year) <= 22 && a.nombre != sf?.opponent.name) a];
          if (l.isNotEmpty) return _laPlaza(y, o, l[r.nextInt(l.length)]);
        }
        return null;
      case EscenaDeDeporte.turista:
        final y = deportesTocados.where((f) => f.total >= 1 && f.total <= 6).firstOrNull;
        if (y == null) return null;
        final l = mundoDeDeportes.gente[y.deporte]!.where((a) => a.nivel >= 84 && !a.enLaJaula).toList();
        return l.isEmpty ? null : _turista(y, l[r.nextInt(l.length)]);
      case EscenaDeDeporte.elJuez:
        for (final y in deportesTocados) {
          final c = y.combates.lastOrNull;
          if (c != null && c.salio == Salio.gana && c.rivalId > 0 && mesDeHoy - c.cuando <= 1 && c.como.contains('dividida')) return _elJuez(y, c);
        }
        return null;
    }
  }

  RandomEvent _tuEntrenador(FichaDeporte f, String t) {
    final d = f.deporte;
    final String que = disciplina(d).nombre.toLowerCase();
    return RandomEvent(
      'El cuaderno de $t',
      '$t lleva un cuaderno con tus sesiones. Desde que haces $que hay páginas en blanco.\nTe lo enseña sin decir nada.',
      'Seguir con las dos cosas',
      'Dejar lo otro una temporada',
      (m) {
        m._ya(EscenaDeDeporte.tuEntrenador);
        m._conElEntrenador(t, -12);
        m.fichaDe(d).aprende(4);
        m.asi(Rasgo.ambicion, 4);
        return 'Cierra el cuaderno. «Es tu carrera».\nAl día siguiente llegas y ya ha empezado con otro. $t confía algo menos en ti.';
      },
      (m) {
        m._ya(EscenaDeDeporte.tuEntrenador);
        m.dedicarA(d, 0);
        m._conElEntrenador(t, 10);
        m.asi(Rasgo.lealtad, 4);
        m._animo(-4);
        return 'Llamas para decir que no vas a ir en un tiempo. Te guardan la taquilla.\nEl cuaderno se vuelve a llenar.';
      },
      optionC: 'Llevarle un día a verlo',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.tuEntrenador);
        final x = m.fichaDe(d);
        if (x.dedicas > 1) m.dedicarA(d, x.dedicas - 1);
        m._conElEntrenador(t, 4);
        m.asi(Rasgo.cooperacion, 4);
        return 'Se pasa la hora de pie, con los brazos cruzados. A la salida pide un número de teléfono.\nOs quedáis en menos tardes, y las elige él.';
      },
    );
  }

  RandomEvent _seleccion(FichaDeporte f) {
    final x = disciplina(f.deporte);
    return RandomEvent(
      'La lista del seleccionador',
      'Tu nombre sale en la lista de la selección de ${x.nombre.toLowerCase()}. Tres semanas concentrados, sin sueldo, con literas.\nHay que contestar hoy.',
      'Ir a la concentración',
      'Decir que este año no',
      (m) {
        m._ya(EscenaDeDeporte.seleccion);
        final y = m.fichaDe(f.deporte)..aprende(9);
        final String lo = m.parar(10, 'Concentración con la selección');
        m.asi(Rasgo.disciplina, 4);
        m._animo(5);
        m.recordar(TipoDeHecho.vida, quien: [m.idDe(m.currentFighter)], importancia: 3, datos: {'que': 'seleccion', 'd': y.deporte.name});
        return '${lo}Te dan un chándal dos tallas grande con el escudo cosido.\n${m.viveDeOtroDeporte ? 'Veinte días durmiendo en litera. Vuelves sabiendo cosas que en tu gimnasio nadie te había contado.' : 'Veinte días sin pisar la jaula. Vuelves sabiendo cosas que allí nadie te había contado.'}';
      },
      (m) {
        m._ya(EscenaDeDeporte.seleccion);
        m.gestoAnte(Mirada.promotores, 3);
        m.gestoAnte(Mirada.aficion, -4);
        m._animo(-3);
        return 'Va otro. En la foto oficial hay un hueco entre dos que nadie explica.\nTú, ese día, haces lo tuyo en tu gimnasio.';
      },
      optionC: 'Ir solo los fines de semana',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.seleccion);
        m.fichaDe(f.deporte).aprende(4);
        m._cansa(24);
        return 'Cuatro trenes de madrugada. Los domingos por la noche no te acuerdas de en qué ciudad has dormido.\nAprendes algo. Y llegas al lunes reventado.';
      },
    );
  }

  RandomEvent _exhibicion(OrgDeporte o) {
    final int bolsa = max(4000, o.paga ~/ 6);
    return RandomEvent(
      'Tres asaltos y sin ganador',
      '${o.nombre} te ofrece ${enDolares(bolsa)} por una exhibición: sin jueces, sin récord y con un rapero cantando en medio.\n«O peleas de verdad, por lo que diga el público».',
      'Hacer la exhibición',
      'Pelear de verdad',
      (m) {
        m._ya(EscenaDeDeporte.exhibicion);
        final q = m.loQueQueda(o, bolsa);
        m.apuntar('Bolsas', q.neto);
        m._cansa(12);
        m.gestoAnte(Mirada.deportiva, -7);
        m.currentFighter.gainFollowers(m.currentFighter.socialMediaFollowers ~/ 40 + 2000);
        return 'Los dos os dais flojo y os abrazáis mucho. Cobras ${enDolares(q.neto)}.\nEn el vestuario de al lado, uno que pelea en serio se venda las manos y no te mira.';
      },
      (m) {
        m._ya(EscenaDeDeporte.exhibicion);
        m.gestoAnte(Mirada.deportiva, 4);
        final s = m.queTeLlamen(o);
        return s.propuesta == null ? 'Dicen que te llamarán.' : 'Tuercen el gesto y sacan otra carpeta. Dentro hay un nombre: ${s.propuesta!.rival}.\nLa propuesta está en la app Deportes. Todavía no has firmado nada.';
      },
      optionC: 'Ni una cosa ni la otra',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.exhibicion);
        m.asi(Rasgo.prudencia, 3);
        return 'El rapero lo hace con otro. Lo ves en el sofá, sin sonido.';
      },
    );
  }

  RandomEvent _elCampeon(FichaDeporte f, OrgDeporte o, Atleta a) => RandomEvent(
        'Un campeón dice tu nombre',
        '${a.nombre} tiene el cinturón de ${o.nombre}. Le preguntan a quién quiere y dice el tuyo.\nTe quieren contestando esta semana, con todo el mundo mirando.',
        'Decir que sí',
        'Pedir otro combate antes',
        (m) {
          m._ya(EscenaDeDeporte.elCampeonTeNombra);
          m.asi(Rasgo.autoconfianza, 4);
          final s = m.queTeLlamen(o, contra: a.id);
          m.gestoAnte(Mirada.aficion, 5);
          return 'Contestas con dos palabras. En una hora hay cartel.\n${s.propuesta == null ? '' : 'Quedan por hablar los números: ${enDolares(s.propuesta!.bolsa)}. Está en la app Deportes.'}';
        },
        (m) {
          m._ya(EscenaDeDeporte.elCampeonTeNombra);
          m.fichaDe(f.deporte).aprende(3);
          m.gestoAnte(Mirada.aficion, -4);
          m.asi(Rasgo.paciencia, 4);
          return '«Todavía no». Lo dices bien y suena regular.\nGanas unos meses para preparar lo que te falta. Él no promete esperar.';
        },
      );

  RandomEvent _elClub(FichaDeporte f, OrgDeporte o) {
    const int techo = 9000;
    return RandomEvent(
      'Gotea en mitad de la sala',
      '${o.nombre}: ahí te colgaste tu primera medalla. Ahora entra agua por el techo y este año no hay torneo.\nEl conserje, que sigue siendo el mismo, te ha buscado el teléfono.',
      'Pagar el arreglo (${enDolares(techo)})',
      'Dar un seminario para recaudar',
      (m) {
        m._ya(EscenaDeDeporte.elClubDeSiempre);
        m.apuntar('Otros deportes', -techo);
        m.asi(Rasgo.generosidad, 6);
        m.gestoAnte(Mirada.historia, 6);
        m._animo(6);
        m.dejarHuella('techoDelClub');
        return 'Pones ${enDolares(techo)}. El torneo se hace.\nEn la pared, junto al extintor, alguien ha escrito tu nombre a rotulador. Con una falta.';
      },
      (m) {
        m._ya(EscenaDeDeporte.elClubDeSiempre);
        m._cansa(18);
        m.fichaDe(f.deporte).aprende(2);
        m.asi(Rasgo.cooperacion, 5);
        m.gestoAnte(Mirada.aficion, 5);
        return 'Ocho horas de pie enseñando lo mismo a doscientas personas. Llega para media obra.\nEl torneo se hace en la mitad que no gotea.';
      },
      optionC: 'Decirle que ahora no puedes',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.elClubDeSiempre);
        m._animo(-7);
        m.gestoAnte(Mirada.historia, -4);
        return '«Claro, claro. Tú a lo tuyo». Lo dice sin mala intención y es peor.\nEse año no hay torneo.';
      },
    );
  }

  RandomEvent _deLleno(FichaDeporte f) {
    final d = f.deporte;
    final String que = disciplina(d).nombre.toLowerCase();
    return RandomEvent(
      'Dos maletas',
      'Quien te enseña $que te lo dice en el aparcamiento: «Con lo que traes de casa, en dos años estás arriba. Pero de lleno».\nDe lleno quiere decir sin la jaula.',
      'Dedicarte del todo',
      'Quedarte donde estás',
      (m) {
        m._ya(EscenaDeDeporte.deLleno);
        m.dedicarA(d, 3);
        m.fichaDe(d).aprende(8);
        m.enfriarLasOfertas(40);
        final String ritmo = m.cambiarElRitmo(-15, 18, 'De lleno en otro deporte');
        m.asi(Rasgo.ambicion, 5);
        if (m.currentLeague != null) m.loTuyoCon(m.currentLeague!.acronym).mover(-6);
        return 'Sacas de la bolsa las guantillas y metes lo otro. Tu promotora deja de llamar por un tiempo.\n$ritmo';
      },
      (m) {
        m._ya(EscenaDeDeporte.deLleno);
        m._animo(3);
        m.asi(Rasgo.lealtad, 3);
        m.fichaDe(d).cima *= 0.9;
        return '«Pues nada». Arranca el coche.\nSigues como hasta ahora. Esa frase te vuelve a la cabeza algunas noches.';
      },
      optionC: 'Media semana, y ya se verá',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.deLleno);
        m.dedicarA(d, 2);
        m._cansa(15);
        return 'Lunes, miércoles y viernes, una cosa. Lo demás, la otra.\nEn ninguno de los dos sitios te preguntan ya a qué hora vienes.';
      },
    );
  }

  RandomEvent _laRodilla(OrgDeporte o) => RandomEvent(
        'La rodilla, a dos semanas',
        'Un mal apoyo en el calentamiento. No está rota, pero no dobla del todo.\nQuedan ${weeksUntilFight() * 2} días para $nombreDeLaNoche.',
        'Competir igual',
        'Retirarte del cuadro',
        (m) {
          m._ya(EscenaDeDeporte.laRodilla);
          m.losDeportes.tocado = 2;
          m.asi(Rasgo.perseverancia, 5);
          return 'Te la vendas cada mañana antes de que entre nadie.\nVas a llegar por debajo de lo tuyo, y un mal giro puede acabar en meses de baja.';
        },
        (m) {
          m._ya(EscenaDeDeporte.laRodilla);
          m.seCaeTuPelea('La rodilla no le deja competir.');
          final String baja = m.bajaPorEvento(4);
          m._animo(-9);
          m.asi(Rasgo.prudencia, 5);
          return 'Tachan tu nombre y sube el primer reserva. Viste la final en el hotel, con hielo.\n$baja. La rodilla se cura entera.';
        },
        optionC: 'Ir, y parar si duele',
        onOptionC: (m) {
          m._ya(EscenaDeDeporte.laRodilla);
          m.losDeportes.tocado = 1;
          return 'Se lo prometes al fisio. Él apunta algo y no te lo enseña.\nVas con el freno puesto: es más fácil caer pronto, y más difícil romperte.';
        },
      );

  RandomEvent _dosCinturones(FichaDeporte f) {
    final tit = f.titulos.firstWhere((t) => !t.torneo && t.hasta == 0);
    final o = orgDeDeporte(tit.org)!;
    final String org = currentLeague!.acronym, siglas = currentLeague!.siglas;
    void suelta(Manager m) {
      tit.hasta = m.mesDeHoy;
      m.mundoDeDeportes.dejaElTrono(o, tit.cat, m.mesDeHoy);
      m.fichaDe(f.deporte).contrato = null;
      m.pedirGuardadoDelMundo();
    }

    return RandomEvent(
      'Dos en la misma foto',
      'Tienes el cinturón de $siglas en un hombro y el de ${o.nombre} en el otro. La foto da la vuelta al mundo.\nEn $siglas no les ha gustado nada: quieren a su campeón solo para ellos.',
      'Quedarte con los dos',
      'Dejar el de ${_corto(o.nombre)}',
      (m) {
        m._ya(EscenaDeDeporte.dosCinturones);
        m.loTuyoCon(org).mover(-16);
        m.gestoAnte(Mirada.promotores, -5);
        m.gestoAnte(Mirada.historia, 8);
        m.currentFighter.gainFollowers(20000);
        return 'Cuelgas la foto en el pasillo, a tamaño real.\nEn $siglas dejan de contestarte a la primera. Dos calendarios y un solo cuerpo.';
      },
      (m) {
        m._ya(EscenaDeDeporte.dosCinturones);
        suelta(m);
        m.loTuyoCon(org).mover(12);
        m._animo(-6);
        return 'Lo devuelves en una caja de cartón. Queda vacante, y lo que ganaste sigue contando.\n$siglas te invita a cenar y paga la cuenta sin mirarla.';
      },
      optionC: 'Pedirles un año con los dos',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.dosCinturones);
        final bool si = m.azarDeHistorias.nextInt(100) < 45;
        m.loTuyoCon(org).mover(si ? -3 : -8);
        if (!si) return '«Un año es mucho», dicen, y no dicen más.\nSigues con los dos, y ellos con la cara larga.';
        m.gestoAnte(Mirada.profesional, 5);
        return 'Hacen números en una servilleta y dicen que sí. Hasta el año que viene, nadie mira.';
      },
    );
  }

  /// Un nombre que cabe en un botón.
  String _corto(String s) => s.length <= 30 ? s : '${s.substring(0, 28)}…';

  RandomEvent _elMaestro(FichaDeporte f) {
    final d = f.deporte;
    final String que = disciplina(d).nombre.toLowerCase();
    return RandomEvent(
      'Una silla libre',
      'Uno que fue alguien en $que abre hueco para un alumno. Cobra ${enDolares(kPrecioDelMaestro[2])} por cada tarde a la semana, todos los meses.\nEl de siempre te está esperando para cerrar, con la fregona en la mano.',
      'Irte con el que estuvo arriba',
      'Quedarte con el de siempre',
      (m) {
        m._ya(EscenaDeDeporte.elMaestro);
        m.elegirMaestro(d, 2);
        m.fichaDe(d).aprende(3);
        m.gestoAnte(Mirada.entrenadores, -5);
        m.asi(Rasgo.ambicion, 3);
        return 'El primer día te corrige los pies durante dos horas. No sabías que tenías tan mal los pies.\nAl otro se lo cuentas por mensaje. Contesta con un pulgar.';
      },
      (m) {
        m._ya(EscenaDeDeporte.elMaestro);
        m.elegirMaestro(d, 1);
        m.gestoAnte(Mirada.entrenadores, 5);
        m.asi(Rasgo.lealtad, 5);
        m._animo(4);
        return 'Le coges la fregona y acabas tú el pasillo.\nIrás más despacio. Aquí nadie te va a cobrar las horas de más.';
      },
      optionC: 'Aprender por tu cuenta',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.elMaestro);
        m.elegirMaestro(d, 0);
        m.asi(Rasgo.autoconfianza, 5);
        return 'Grabas tus asaltos y los ves a cámara lenta. No le debes nada a nadie.\nTardarás más. Y habrá fallos que no vas a ver.';
      },
    );
  }

  RandomEvent _tuHijo(Cercano h, FichaDeporte f) => RandomEvent(
        'Un cinturón blanco en la lavadora',
        '${h.nombre} se ha apuntado a natación sin decírtelo. El traje que le compraste sigue doblado.\n«Es que lo tuyo lo haces tú».',
        'Llevarle a la piscina',
        'Pedirle que pruebe un año lo tuyo',
        (m) {
          m._ya(EscenaDeDeporte.tuHijo);
          h.acercar(12);
          m.pagarCadaMes('La piscina de ${h.nombre}', -70, 12);
          m._animo(5);
          m.asi(Rasgo.tolerancia, 5);
          return 'Las gradas huelen a cloro y no conoces a nadie. Llega cuarto y te busca con la mirada.\nSon ${enDolares(70)} al mes. Vas a todas las que puedes.';
        },
        (m) {
          m._ya(EscenaDeDeporte.tuHijo);
          h.acercar(-10);
          if (m.vida.conPareja) m.vida.tension = (m.vida.tension + 8).clamp(0, 100);
          m.fichaDe(f.deporte).aprende(1);
          m.asi(Rasgo.ego, 4);
          return 'Va. No falta ni un día y no se ríe ni uno.\nTiene buena mano, y no te lo cuenta: te lo cuenta el maestro.';
        },
        optionC: 'Las dos cosas, y que elija al acabar',
        onOptionC: (m) {
          m._ya(EscenaDeDeporte.tuHijo);
          h.acercar(3);
          m._cansa(10);
          m.pagarCadaMes('La piscina de ${h.nombre}', -70, 12);
          return 'Del agua al gimnasio con el pelo mojado. Merienda en el coche.\nEn junio elige la piscina. Os dais la mano, muy serios.';
        },
      );

  RandomEvent _elCompanero(Fighter c, OrgDeporte o) => RandomEvent(
        'El mismo lado del cuadro',
        '${c.name} entrena contigo cada mañana y también se ha apuntado a ${o.nombre}. El sorteo os pone juntos en la primera ronda.\nÉl necesita la plaza más que tú, y lo sabéis los dos.',
        'Ir a ganarle',
        'No presentarte y que pase',
        (m) {
          m._ya(EscenaDeDeporte.elCompanero);
          m.losDeportes.primero = m.idDe(c);
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId, c], importancia: 2, datos: {'que': 'cuadro'});
          m.asi(Rasgo.competitividad, 5);
          m.gestoAnte(Mirada.gimnasio, -4);
          return 'Esa semana entrenáis en horarios distintos.\nSerá tu primer combate del día. Pase lo que pase, el lunes os veis en el vestuario.';
        },
        (m) {
          m._ya(EscenaDeDeporte.elCompanero);
          m.seCaeTuPelea('No se presenta.');
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, c], importancia: 3, datos: {'que': 'cuadro'});
          m.calentar(c.name, -10);
          m.gestoAnte(Mirada.gimnasio, 7);
          m.asi(Rasgo.generosidad, 5);
          m._animo(-3);
          return 'Dices que tienes la espalda mal. Nadie se lo cree y nadie lo dice.\nPierdes el torneo y la inscripción. ${c.name} te deja un café en la taquilla, sin nota.';
        },
      );

  RandomEvent _sinPermiso(Solicitud s, OrgDeporte o) {
    final String org = currentLeague!.acronym, siglas = currentLeague!.siglas;
    return RandomEvent(
      'Una firma por debajo de la mesa',
      '$siglas te ha dicho que no a ${o.nombre}. Ellos te llaman igual: «Si nadie pregunta, nadie contesta».\nEl papel está en un bar, dentro de un periódico.',
      'Ir a hablar con ellos',
      'Hacer caso a $siglas',
      (m) {
        m._ya(EscenaDeDeporte.sinPermiso);
        m.losDeportes.sinPermiso = o.clave;
        final x = m.queTeLlamen(o);
        m.asi(Rasgo.impulsividad, 5);
        return '${x.propuesta == null ? 'De momento, solo hablar.' : 'Hay fecha y hay nombre. Está en la app Deportes.'}\nSi firmas, en $siglas se van a enterar por la tele.';
      },
      (m) {
        m._ya(EscenaDeDeporte.sinPermiso);
        m.loTuyoCon(org).mover(8);
        m._animo(-4);
        m.asi(Rasgo.profesionalidad, 4);
        return 'Dejas el periódico en la barra.\nEn $siglas toman nota. De estas cosas se acuerdan cuando hay que repartir.';
      },
      optionC: 'Contárselo a $siglas y pedirlo otra vez',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.sinPermiso);
        final bool si = m.azarDeHistorias.nextInt(100) < 40;
        if (!si) {
          m.loTuyoCon(org).mover(3);
          return 'Agradecen que lo cuentes. Y siguen diciendo que no.\nEn ${o.nombre} no te vuelven a llamar en un tiempo.';
        }
        m.concederPermiso(o);
        final x = m.queTeLlamen(o);
        return 'Hay un silencio largo al teléfono. «Una vez. Una».\n${x.propuesta == null ? '' : 'La propuesta está en la app Deportes, y esta con permiso.'}';
      },
    );
  }

  RandomEvent _laPlaza(FichaDeporte f, OrgDeporte o, Atleta a) => RandomEvent(
        'El segundo de la lista',
        'Solo hay una plaza para ${o.nombre} y es tuya. El siguiente es ${a.nombre}, ${a.edad(year)} años, que no ha hecho otra cosa en su vida.\nSu madre te espera a la salida. No pide nada. Solo quería verte.',
        'La plaza es tuya: vas tú',
        'Renunciar y que vaya él',
        (m) {
          m._ya(EscenaDeDeporte.laPlazaDelChaval);
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId, a.id], importancia: 2, datos: {'que': 'plaza'});
          m.asi(Rasgo.competitividad, 4);
          m.mensajeDe(a.nombre, 'Ganaste tú. El año que viene te la quito.');
          a.nivel = min(a.techo.toDouble(), a.nivel + 2);
          return 'La has ganado compitiendo y nadie dice lo contrario.\nPor la noche te escribe el chaval. Va a entrenar más que nunca.';
        },
        (m) {
          m._ya(EscenaDeDeporte.laPlazaDelChaval);
          for (final t in m.fichaDe(f.deporte).titulos) {
            if (t.org == escalonDeAbajo(o)!.clave) m.losDeportes.gastados.add('${t.org}|${t.desde}');
          }
          a.nivel = min(98, a.nivel + 5);
          m.mundoDeDeportes.pasaA(a, o, m.mesDeHoy);
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, a.id], importancia: 4, datos: {'que': 'plaza'});
          m.gestoAnte(Mirada.historia, 7);
          m.asi(Rasgo.generosidad, 7);
          m._animo(-5);
          m.pedirGuardadoDelMundo();
          return 'Firmas un papel de media página. Ya no puedes ir: tendrás que volver a ganártela.\n${a.nombre} compite con tu dorsal. Le queda grande.';
        },
      );

  RandomEvent _turista(FichaDeporte f, Atleta a) {
    final x = disciplina(f.deporte);
    return RandomEvent(
      'Turista',
      '${a.nombre} lleva toda la vida en ${x.nombre.toLowerCase()}. Le preguntan por ti y dice una palabra: «Turista».\nTe lo mandan catorce personas.',
      'Presentarte en su gimnasio',
      'Contestarle en público',
      (m) {
        m._ya(EscenaDeDeporte.turista);
        m.fichaDe(f.deporte).aprende(6);
        m._cansa(16);
        m.asi(Rasgo.humildad, 5);
        m.recordar(TipoDeHecho.respeto, quien: [a.id, m.tuId], importancia: 2, datos: {'que': 'turista'});
        return 'Te abre él. Te deja sin aire tres veces y después pone agua a hervir.\n«Mañana, a la misma hora». Sales sabiendo bastante más.';
      },
      (m) {
        m._ya(EscenaDeDeporte.turista);
        m.currentFighter.gainFollowers(4000);
        m.gestoAnte(Mirada.medios, 5);
        m.gestoAnte(Mirada.deportiva, -4);
        m.recordar(TipoDeHecho.provocacion, quien: [m.tuId, a.id], importancia: 2);
        m.asi(Rasgo.ego, 4);
        return 'Subes una foto con chanclas y una maleta. Se comparte muchísimo.\nEn los gimnasios de ${x.nombre.toLowerCase()} no hace la misma gracia.';
      },
      optionC: 'Imprimirlo y pegarlo en tu taquilla',
      onOptionC: (m) {
        m._ya(EscenaDeDeporte.turista);
        m.asi(Rasgo.perseverancia, 5);
        m._animo(3);
        m.fichaDe(f.deporte).aprende(2);
        return 'Letra grande, en negro. La lees cada vez que te atas las zapatillas.';
      },
    );
  }

  RandomEvent _elJuez(FichaDeporte f, CombateDeporte c) => RandomEvent(
        'La tarjeta del tercer juez',
        'Has ganado a ${c.rival} por una tarjeta. En la repetición se ve clara: ese asalto era suyo.\nEl periodista te pone el micrófono y la imagen a la vez.',
        'Reconocer que ganó él',
        'Defender tu victoria',
        (m) {
          m._ya(EscenaDeDeporte.elJuez);
          m.gestoAnte(Mirada.deportiva, 8);
          m.asi(Rasgo.humildad, 6);
          m._animo(-6);
          m.fichaDe(f.deporte).puntos -= 12;
          m.recordar(TipoDeHecho.respeto, quien: [m.tuId, c.rivalId], importancia: 3, datos: {'que': 'tarjeta'});
          return '«Yo se lo habría dado a él». La victoria sigue en tu récord. El ranking te baja un poco.\n${c.rival} lo cuenta en todas las entrevistas, durante años.';
        },
        (m) {
          m._ya(EscenaDeDeporte.elJuez);
          m.gestoAnte(Mirada.aficion, -5);
          m.asi(Rasgo.competitividad, 4);
          m._animo(3);
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId, c.rivalId], importancia: 2, datos: {'que': 'tarjeta'});
          return '«Para eso están los jueces». Y te vas.\nLa imagen la ponen tres veces más esa noche.';
        },
      );
}
