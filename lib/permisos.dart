// A quién hay que pedirle permiso para competir en otro sitio, qué mira antes de
// contestar y con qué condiciones dice que sí. La jaula manda mientras haya
// contrato; la federación de judo, mientras se esté en su ranking
// (test/universo_test.dart).
//
//   · No todos los contratos atan igual. Los de las promotoras más grandes son
//     exclusivos: sin un papel firmado no se compite en nada. Otras solo miran que
//     no te rompan, y hay quien organiza de todo y te presta a los suyos.
//   · La respuesta tiene motivos y se dicen. La misma pregunta el mismo mes tiene
//     la misma respuesta.
//   · Se puede hablar antes: soltar algo del contrato a cambio de libertad.
import 'dart:math';

import 'caracter.dart' show suerteFija;
import 'deportes_de_la_partida.dart';
import 'disciplinas.dart';
import 'league.dart';
import 'manager.dart';
import 'promotoras_de_la_partida.dart';
import 'random_events.dart' show enDolares;
import 'reputaciones.dart';
import 'tu_gente.dart';
import 'universo.dart';
import 'vivir_del_deporte.dart';

/// Cuánto ata un contrato de la jaula.
enum Exclusividad {
  total('Exclusivo', 'Nada fuera sin su permiso por escrito: ni golpes ni suelo.'),
  parcial('Exclusivo a medias', 'Lo que no lleva golpes, a tu aire. Para lo demás, permiso.'),
  abierta('No exclusivo', 'Mientras cumplas tus fechas, lo demás es cosa tuya.');

  const Exclusividad(this.titulo, this.texto);
  final String titulo, texto;
}

Exclusividad exclusividadDe(League l) => l.prestige >= 90
    ? Exclusividad.total
    : l.prestige >= 55 && l.acronym != 'ONI'
        ? Exclusividad.parcial
        : Exclusividad.abierta;

/// Lo que hace falta permiso para hacer.
bool haceFaltaPermiso(Exclusividad e, Grupo g) => switch (e) {
      Exclusividad.total => true,
      Exclusividad.parcial => g == Grupo.golpeo || g == Grupo.duro,
      Exclusividad.abierta => g == Grupo.duro,
    };

/// Una línea del análisis: qué se mira, qué hay y si juega a tu favor.
typedef LineaDeAnalisis = ({String que, String hay, int va});

enum Veredicto {
  libre('No tienes que pedir nada'),
  si('Lo normal es que te dejen'),
  conCondiciones('Te dejarían, a cambio de algo'),
  no('Lo normal es que digan que no');

  const Veredicto(this.titulo);
  final String titulo;
}

class Analisis {
  final List<LineaDeAnalisis> lineas;
  final Veredicto veredicto;

  /// Lo que dirían si dicen que no.
  final String motivo;
  final Set<Condicion> condiciones;
  const Analisis(this.lineas, this.veredicto, {this.motivo = '', this.condiciones = const {}});
}

/// La parte de tu bolsa que se quedan cuando te prestan.
const double kParteDelPermiso = 0.25;

/// Los meses que se está en el ranking de la federación después de competir.
const int kMesesEnElRanking = 14;

extension Permisos on Manager {
  /// El papel que te vale hoy para [o], si lo tienes.
  Permiso? permisoPara(OrgDeporte o) {
    final League? l = currentLeague;
    if (l == null) return null;
    return universo.permisos
        .where((p) => p.liga == l.acronym && (p.hasta == 0 || p.hasta >= mesDeHoy) && (p.org == o.clave || (p.org.isEmpty && p.grupo == grupoDe(o.deporte))))
        .firstOrNull;
  }

  /// Lo que ata tu contrato de la jaula; null, no tienes.
  Exclusividad? get tuExclusividad => isProfessional && currentLeague != null ? exclusividadDe(currentLeague!) : null;

  /// Los seis porqués antes de preguntar.
  Analisis analizarPermiso(OrgDeporte o) {
    final League? l = currentLeague;
    final Exclusividad? e = tuExclusividad;
    if (l == null || e == null || !pidePermisoPara(o)) return const Analisis([], Veredicto.libre);
    final Grupo g = grupoDe(o.deporte);
    final f = currentFighter;
    final lineas = <LineaDeAnalisis>[(que: 'Tu contrato', hay: '${e.titulo}. ${e.texto}', va: -1)];
    lineas.add((que: 'Lo que quieres hacer', hay: '${g.titulo}: hace falta su firma.', va: -1));
    double p = 0;
    String motivo = '';
    void peso(double cuanto, String porque) {
      p += cuanto;
      if (cuanto < -0.4 && motivo.isEmpty) motivo = porque;
    }

    // Si puede y si le conviene.
    final bool figura = f.rank <= 3;
    final double trato = loTuyoCon(l.acronym).saldo / 40 + (promoterSatisfaction - 50) / 60;
    peso(trato, 'No es el mejor momento entre vosotros. Primero hay que arreglar eso.');
    peso(figura ? -0.7 : 0.35, f.rank == 0 ? 'Eres su campeón. Una mala noche fuera y se quedan sin cartel.' : 'Estás a una del cinturón. No te van a prestar ahora.');
    if (o.criterio == Acceso.taquilla) peso(-0.6, 'No van a regalarle una estrella a otro que vende entradas.');
    if (tienesRepresentante) p += 0.25;
    lineas.add((que: 'Quien tiene que firmar', hay: trato < -0.5 ? '${l.siglas}. Ahora mismo, no te deben ningún favor.' : trato > 0.5 ? '${l.siglas}. Os lleváis bien, y eso ayuda.' : '${l.siglas}. Puede decir que sí. No está obligada.', va: trato < -0.5 ? -1 : trato > 0.5 ? 1 : 0));

    final double golpe = switch (g) { Grupo.suelo => 0.75, Grupo.federado => 0.35, Grupo.golpeo => -0.55, Grupo.duro => -1.35 };
    peso(golpe, g == Grupo.duro ? 'Sin guantes se rompen manos y se abren cejas. Seis meses parado los pagan ellos.' : 'Te pueden noquear en una noche que no es suya.');
    lineas.add((que: 'El riesgo', hay: switch (g) {
      Grupo.suelo => 'Bajo: sin golpes. Una rodilla, como mucho.',
      Grupo.federado => 'Medio: varios combates en un día.',
      Grupo.golpeo => 'Alto: un nocaut son meses parado.',
      Grupo.duro => 'Muy alto: manos y cortes.',
    }, va: golpe.sign.toInt()));

    final sf = scheduledFight;
    final bool conPelea = sf != null && !sf.boxeo;
    if (conPelea || currentOffer != null) peso(-2.2, 'Tienes una pelea por medio con ellos. Después se habla.');
    final int parado = weeksSinceLastFight;
    lineas.add((que: 'El calendario', hay: conPelea ? 'Tienes una pelea firmada con ellos.' : currentOffer != null ? 'Hay una oferta suya sobre la mesa.' : parado > 90 ? 'Llevas medio año sin que te den fecha.' : 'No hay nada firmado.', va: conPelea || currentOffer != null ? -1 : parado > 90 ? 1 : 0));
    if (parado > 90 && !conPelea) p += 0.6;

    final double listo = losDeportes.siHay(idDe(f), o.deporte)?.hecho ?? 0;
    if (listo < 15 && g != Grupo.suelo) peso(-0.45, 'No te ven preparado para eso, y no quieren ver cómo se nota.');
    lineas.add((que: 'Cómo llegarías', hay: listo < 15 ? 'Sin haber competido a esas reglas.' : listo < 45 ? 'Con algo de rodaje.' : 'Con oficio.', va: listo < 15 ? -1 : listo < 45 ? 0 : 1));

    // Cada uno tiene su día, y dura el mes.
    p += suerteFija(idDe(f) * 31 + mesDeHoy + losDeportes.semilla, 4100 + o.deporte.index) * 0.9 - 0.45;
    if (p < -0.35) return Analisis(lineas, Veredicto.no, motivo: motivo.isEmpty ? 'Ahora no. Y no dan más explicaciones.' : motivo);
    final condiciones = <Condicion>{
      if (g == Grupo.golpeo || g == Grupo.duro) Condicion.parte,
      if (p < 0.35) Condicion.otraPelea,
      if (g == Grupo.suelo && figura) Condicion.sinPiernas,
      Condicion.unaVez,
    };
    return Analisis(lineas, p < 0.35 || condiciones.length > 1 ? Veredicto.conCondiciones : Veredicto.si, condiciones: condiciones);
  }

  /// Se pregunta y se contesta: lo que sale del análisis, con sus condiciones.
  String pedirPermiso(OrgDeporte o) {
    final League? l = currentLeague;
    if (l == null || permisoPara(o) != null) return 'No hace falta.';
    final a = analizarPermiso(o);
    if (a.veredicto == Veredicto.libre) return 'No hace falta: tu contrato no dice nada de eso.';
    universo.pasado['permiso.${o.clave}'] = mesDeHoy;
    if (a.veredicto == Veredicto.no) return '${l.siglas} dice que no.\n«${a.motivo}»';
    _firmaElPermiso(l, o, a.condiciones);
    return [
      '${l.siglas} te firma el papel para ${o.nombre}. Vale medio año.',
      for (final c in a.condiciones) '· ${c.titulo}.',
    ].join('\n');
  }

  void _firmaElPermiso(League l, OrgDeporte o, Set<Condicion> condiciones) {
    universo.permisos.add(Permiso(l.acronym, org: o.clave, hasta: mesDeHoy + 6, condiciones: condiciones));
    if (condiciones.contains(Condicion.otraPelea)) fightsLeftOnContract++;
  }

  /// Ya preguntaste este trimestre: no van a cambiar de idea por insistir.
  bool acabasDePreguntar(OrgDeporte o) => mesDeHoy - (universo.pasado['permiso.${o.clave}'] ?? -100) < 3;

  /// Alguien ha preguntado por ti y hay que resolverlo ya: con el papel, sí; sin
  /// él, lo que digan. Devuelve por qué no, o null.
  String? loQueDiceTuPromotora(OrgDeporte o) {
    if (!pidePermisoPara(o) || permisoPara(o) != null) return null;
    final a = analizarPermiso(o);
    if (a.veredicto == Veredicto.no) {
      universo.pasado['permiso.${o.clave}'] = mesDeHoy;
      return a.motivo;
    }
    _firmaElPermiso(currentLeague!, o, a.condiciones);
    return null;
  }

  /// Te lo dan hablándolo, sin más vueltas (una decisión que ya lo contó).
  void concederPermiso(OrgDeporte o) {
    if (pidePermisoPara(o) && permisoPara(o) == null) _firmaElPermiso(currentLeague!, o, {Condicion.unaVez, if (grupoDe(o.deporte).index >= Grupo.golpeo.index) Condicion.parte});
  }

  /// Quien se queda parte de tu bolsa por dejarte ir.
  bool sePagaPorIr(OrgDeporte o) => permisoPara(o)?.condiciones.contains(Condicion.parte) ?? false;

  /// El permiso de una vez, gastado.
  void gastarPermiso(OrgDeporte o) {
    final p = permisoPara(o);
    if (p != null && p.condiciones.contains(Condicion.unaVez)) universo.permisos.remove(p);
  }

  /// Lo que se quedó de otra promotora o caducó no pinta nada.
  void limpiarPermisos() {
    final String liga = currentLeague?.acronym ?? '';
    universo.permisos.removeWhere((p) => p.liga != liga || (p.hasta > 0 && p.hasta < mesDeHoy));
  }

  // ── LIBERTAD EN EL CONTRATO ───────────────────────────────────────────────

  /// Lo que costaría que [g] sea cosa tuya hasta que acabe el contrato; null, ni
  /// lo hablan.
  ({int menosBolsa, bool otraPelea})? loQueCuestaLaLibertad(Grupo g) {
    final e = tuExclusividad;
    if (e == null || !haceFaltaPermiso(e, g) || universo.permisos.any((p) => p.liga == currentLeague!.acronym && p.org.isEmpty && p.grupo == g)) return null;
    if (g == Grupo.duro && e == Exclusividad.total) return null;
    final double parte = switch (g) { Grupo.suelo => 0.06, Grupo.federado => 0.08, Grupo.golpeo => 0.18, Grupo.duro => 0.25 };
    return (menosBolsa: (currentContractPurse * parte / 50).round() * 50, otraPelea: g == Grupo.golpeo || g == Grupo.duro);
  }

  /// Se pone sobre la mesa. Quien vende entradas consigue cosas; quien no, no.
  String negociarLibertad(Grupo g) {
    final cuesta = loQueCuestaLaLibertad(g);
    final League? l = currentLeague;
    if (cuesta == null || l == null) return 'De eso no van a hablar.';
    final String clave = 'libertad.${g.name}';
    if (mesDeHoy - (universo.pasado[clave] ?? -100) < 9) return 'Ya lo hablasteis hace poco. No lo van a volver a abrir ahora.';
    universo.pasado[clave] = mesDeHoy;
    final double p = (promoterSatisfaction - 45) / 50 + min(0.6, currentFighter.socialMediaFollowers / 900000) + (tienesRepresentante ? 0.2 : 0) + (currentFighter.rank <= 5 ? 0.25 : 0) -
        switch (g) { Grupo.suelo => 0.1, Grupo.federado => 0.15, Grupo.golpeo => 0.55, Grupo.duro => 0.85 };
    if (p + suerteFija(idDe(currentFighter) + mesDeHoy * 7, 4200 + g.index) * 0.5 - 0.25 < 0.1) {
      promoterSatisfaction = (promoterSatisfaction - 2).clamp(0, 100);
      return '«El contrato que firmaste es este». Y lo cierran.\nHas perdido la mañana, y algo más.';
    }
    currentContractPurse = max(100, currentContractPurse - cuesta.menosBolsa);
    if (cuesta.otraPelea) fightsLeftOnContract++;
    universo.permisos.add(Permiso(l.acronym, grupo: g));
    return 'Añaden una línea a mano y la firmáis los dos.\n${g.titulo}: cosa tuya mientras dure el contrato. Cobras ${enDolares(cuesta.menosBolsa)} menos por pelea${cuesta.otraPelea ? ' y les debes una más' : ''}.';
  }

  // ── LA FEDERACIÓN DE JUDO ─────────────────────────────────────────────────

  /// Sigues en el ranking del judo: compites con ellos y dependes de ellos.
  bool get enElRankingDeJudo {
    final f = losDeportes.siHay(idDe(currentFighter), Deporte.judo);
    return f != null && f.dejado == 0 && f.combates.any((c) => mesDeHoy - c.cuando < kMesesEnElRanking && (orgDeDeporte(c.org)?.nivel.index ?? 0) >= NivelDeOrg.internacional.index);
  }

  /// Fuera del judo, y donde lo ve todo el mundo, la federación tiene que decir
  /// que sí.
  bool laFederacionTieneQueVer(OrgDeporte o) => o.deporte != Deporte.judo && o.nivel.index >= NivelDeOrg.internacional.index && enElRankingDeJudo;

  /// null, no ponen pegas; si no, por qué.
  String? loQueDiceLaFederacion(OrgDeporte o) {
    if (!laFederacionTieneQueVer(o)) return null;
    final Grupo g = grupoDe(o.deporte);
    if (g == Grupo.golpeo || g == Grupo.duro) return 'Quien está en el ranking de judo no compite a golpes. Es la norma.';
    if (hayJuegos(year) && month < kMesDeLosJuegos) return 'En año de Juegos no se presta a nadie.';
    if (month == 5 || month == 6) return 'A un mes del mundial, no.';
    return null;
  }

  /// Fuiste sin su permiso: fuera del judo una temporada.
  String sancionarEnJudo({int meses = 8}) {
    universo.sanciones[Deporte.judo] = mesDeHoy + meses;
    universo.pasado['sancionado'] = (universo.pasado['sancionado'] ?? 0) + 1;
    gestoAnte(Mirada.promotores, -2);
    return 'La federación de judo te suspende $meses meses por competir en otro deporte sin permiso.';
  }

  /// Hasta cuándo estás fuera de [d]; 0, no lo estás.
  int suspendidoEn(Deporte d) => (universo.sanciones[d] ?? 0) > mesDeHoy ? universo.sanciones[d]! : 0;
}
