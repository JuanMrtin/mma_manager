// El realismo que has elegido, dentro de la partida: quién decide cuando tú no
// quieres, qué te dice alguien de los tuyos y qué te llega al buzón. Las
// reglas, en realismo_config.dart; la pantalla, en realismo_screen.dart.
// (test/realismo_partida_test.dart).
import 'dart:math';

import 'aficion_de_la_partida.dart';
import 'archivo.dart';
import 'cercanos.dart';
import 'establo.dart';
import 'fighter.dart';
import 'vivir_del_deporte.dart';
import 'historias.dart';
import 'manager.dart';
import 'memoria.dart';
import 'plan_de_pelea.dart';
import 'realismo_config.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';

/// Con este cansancio, el equipo de quien no quiere mirarlo le manda a casa.
const double kTuEquipoTePara = 72;

/// Quién te aconseja y qué le tira a cada uno.
enum Consejero { casa, dinero, esquina }

/// Raíces de palabra, sin tildes.
const Map<Consejero, List<String>> _leTira = {
  Consejero.casa: ['casa', 'quedarte', 'acompan', 'hablar', 'perdon', 'escuch', 'estar', 'ayud', 'verdad', 'descans', 'aplaz', 'medico', 'parar'],
  Consejero.dinero: ['cobr', 'firmar', 'acept', 'negoci', 'vender', 'contrato', 'dinero', 'pedir', 'subir', 'guardar', 'pagar', 'grab', 'camara', 'prensa'],
  Consejero.esquina: ['entren', 'pelear', 'gimnasio', 'sparring', 'seguir', 'trabaj', 'campamento', 'centr', 'rechaz', 'descans'],
};

String _sinTildes(String s) =>
    s.toLowerCase().replaceAll('á', 'a').replaceAll('é', 'e').replaceAll('í', 'i').replaceAll('ó', 'o').replaceAll('ú', 'u').replaceAll('ñ', 'n');

extension RealismoDeLaPartida on Manager {
  ConfiguracionDeRealismo get realismo => opciones.realismo;
  Modo modoDe(Sistema s) => realismo.modoDe(s);
  bool activo(Sistema s) => realismo.activo(s);

  /// Los tuyos que hoy pueden traerte algo: la pareja y los hijos, si llevas la
  /// familia; los amigos, si llevas las amistades.
  Iterable<Cercano> get losQueLlaman => casa.estan.where((c) => switch (c.papel) {
        Papel.pareja || Papel.hijo => activo(Sistema.familia),
        Papel.amigo || Papel.mentor => activo(Sistema.amistades),
        _ => true,
      });

  /// Si una historia de [t] puede empezar con lo que has elegido.
  bool puedeEmpezarUna(TipoDeHistoria t) {
    final Modo m = modoDe(Sistema.historias);
    if (m == Modo.apagado || (m == Modo.simplificado && !t.deAhora)) return false;
    if (!activo(Sistema.companeros) && (t.enElTatami || t.entreCompaneros) && !t.conTuEntrenador && t != TipoDeHistoria.cierraTuGimnasio) return false;
    return true;
  }

  // ── Cuando decide otro ────────────────────────────────────────────────────

  /// Alguien de los tuyos lo resuelve y te lo cuenta. Escoge como escogería él:
  /// puede salir mal, igual que a ti.
  void loResuelveTuGente(RandomEvent e) {
    final int cual = consejoPara(e)?.$2 ?? azarDeHistorias.nextInt(e.optionC == null ? 2 : 3);
    final String que = (switch (cual) { 0 => e.onOptionA(this), 2 when e.onOptionC != null => e.onOptionC!(this), _ => e.onOptionB(this) }).trimRight();
    alBuzon(e.title, '${e.description.trimRight()}${que.isEmpty ? '' : '\n$que'}', importante: true);
  }

  /// Lo que haría alguien de los tuyos: quién y qué opción. Mira solo lo que le
  /// importa a él, así que puede equivocarse; si nada le toca, no hay consejo.
  (String, int)? consejoPara(RandomEvent e) {
    final int n = e.title.codeUnits.fold(year, (a, c) => (a * 31 + c) & 0xFFFFFF);
    final quienes = [
      for (final c in Consejero.values)
        if (_nombreDe(c) case final String s) (c, s),
    ];
    for (int i = 0; i < quienes.length; i++) {
      final (Consejero c, String quien) = quienes[(n + i) % quienes.length];
      final List<int> puntos = [for (final o in e.opciones) _leTira[c]!.where(_sinTildes(o).contains).length];
      final int mejor = puntos.reduce(max);
      if (mejor == 0 || puntos.where((p) => p == mejor).length > 1) continue;
      final String dice = e.opciones[puntos.indexOf(mejor)];
      return (quien, dice == e.optionA ? 0 : dice == e.optionB ? 1 : 2);
    }
    return null;
  }

  String? _nombreDe(Consejero c) => switch (c) {
        Consejero.casa => conVida ? casa.estan.where((x) => x.papel != Papel.hijo).fold<Cercano?>(null, (a, x) => a == null || x.cerca > a.cerca ? x : a)?.nombre : null,
        Consejero.dinero => currentAgent.name.isEmpty ? null : currentAgent.name,
        Consejero.esquina => entrenadorPrincipal?.nombre,
      };

  /// Lo que te dice alguien ante lo que tienes delante, si has pedido que te
  /// digan lo que harían.
  String get consejoDeHoy {
    final RandomEvent? e = pendingEvent;
    if (e == null || e.opciones.length < 2 || realismo.ajuste(e.de).gestion != Gestion.asistida || !activo(e.de)) return '';
    final c = consejoPara(e);
    return c == null ? '' : '${c.$1} lo tiene claro: «${e.opcion(c.$2)}».';
  }

  // ── Entrenar y preparar la pelea ──────────────────────────────────────────

  bool get entrenaTuEntrenador => !entrenando && modoDe(Sistema.entrenamiento) == Modo.automatico;

  /// Lo que se trabaja hoy: lo que pide el plan de la pelea o lo más flojo,
  /// cambiando cada semana.
  List<String> loQueTocaEntrenar({int cuantas = 2}) {
    final Fighter f = currentFighter..initSubSkills();
    // Solo lo que se hace en tu deporte.
    final Map<String, List<String>> hay = {
      for (final e in kSubSkillsByCategory.entries)
        if (e.value.any(seEntrena)) e.key: [for (final k in e.value) if (seEntrena(k)) k],
    };
    final List<String> cats = hay.keys.toList();
    double media(String c) {
      final l = hay[c]!;
      return l.fold<int>(0, (a, k) => a + (f.subSkills[k] ?? 60)) / l.length;
    }

    cats.sort((a, b) => media(a).compareTo(media(b)));
    final String cat = cats[(currentAbsWeek ~/ 3) % min(3, cats.length)];
    return masFlojasDe(cat, f.subSkills, hay).take(cuantas).toList();
  }

  /// Si vas tan cargado que hoy no se entrena, porque así lo lleva tu equipo.
  bool get tuEquipoTePara => !entrenando && modoDe(Sistema.recuperacion) == Modo.automatico && fatigue >= kTuEquipoTePara;

  /// El plan que propone tu esquina. Un buen entrenador acierta más.
  PlanDePelea? get planDeTuEsquina {
    final sf = scheduledFight;
    if (sf == null || sf.isKotsFight || (sf.deOtroDeporte ? sf.atleta == 0 : sf.boxeo || sf.kick)) return null;
    final bool dePie = sf.deOtroDeporte;
    final List<PlanDePelea> orden = [...dePie ? kPlanesDePie : kPlanesDeJaula]
      ..sort((a, b) => acierto(b, sf.opponent, dePie: dePie).compareTo(acierto(a, sf.opponent, dePie: dePie)));
    final double sabe = entrenadorPrincipal?.ensena.toDouble() ?? 45;
    final int tirada = (idDe(sf.opponent) * 7919 + sf.targetYear * 12 + sf.targetMonth) % 100;
    return tirada < sabe ? orden.first : orden[1 + tirada % (orden.length - 1)];
  }

  /// Con la preparación en manos de tu equipo, el plan llega solo.
  void tuEsquinaPrepara() {
    if (entrenando || modoDe(Sistema.preparacion) != Modo.automatico || planActual != null) return;
    if (planDeTuEsquina case final PlanDePelea p) elegirPlan(p);
  }

  // ── Lo que te llega ───────────────────────────────────────────────────────

  /// Si un correo de [tipo] pasa el filtro que has puesto.
  bool teInteresa(String tipo, String texto) {
    final Sistema? s = switch (tipo) {
      'aficion' => Sistema.aficionados,
      'mercado' => Sistema.organizaciones,
      'prensa' || 'medios' || 'expertos' => Sistema.prensa,
      'record' => Sistema.records,
      'premio' => Sistema.premios,
      _ => null,
    };
    if (s == null || realismo.ajuste(s).avisos != Avisos.importante) return true;
    if (tipo == 'aficion') return false;
    final String? mia = currentLeague?.siglas;
    return tipo == 'premio' || tipo == 'record' || texto.contains(currentFighter.name) || (mia != null && texto.contains(mia));
  }

  /// El correo de cada mes de quien lo quiere saber todo: lo más gordo que ha
  /// pasado por el mundo, sin ti.
  void elResumenDelMes() {
    // Quien vive de otro deporte no quiere el parte de la jaula.
    if (viveDeOtroDeporte) return;
    if (!activo(Sistema.acontecimientos) || realismo.ajuste(Sistema.acontecimientos).avisos != Avisos.todo) return;
    final int yo = tuId, mes = mesDeHoy;
    final List<Hecho> l = [];
    for (int i = archivo.hechos.length - 1; i >= 0; i--) {
      final Hecho h = archivo.hechos[i];
      if (h.cuando < mes - 1) break;
      if (h.importancia >= 3 && !h.quien.contains(yo)) l.add(h);
    }
    l.sort((a, b) => b.importancia.compareTo(a.importancia));
    final lineas = {for (final h in l.take(12)) loQueSeCuenta(h)}.where((x) => x.isNotEmpty).take(4);
    if (lineas.isNotEmpty) alBuzon('El mes, en el mundo', lineas.join('\n'), tipo: 'resumen');
  }
}
