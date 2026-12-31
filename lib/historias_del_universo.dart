// Lo que solo le pasa a quien ha llegado hasta ahí: el centro de alto rendimiento,
// otro himno, un contrato con fecha antes de Los Juegos, la superpelea, el médico
// que cuenta los golpes, el chaval del fondo que un día será campeón. Cada una
// pide una situación de la partida, sale una vez por carrera y casi todas vuelven
// meses o años después según lo que hiciste.
//
// Ninguna es la buena evidente y en el botón no se dice lo que se gana o se
// pierde. Lo que dice la frase, pasa (test/historias_del_universo_test.dart).
import 'dart:math';

import 'archivo.dart';
import 'cambio_de_deporte.dart';
import 'caracter.dart';
import 'carrera_deportes.dart';
import 'cercanos.dart';
import 'consecuencias.dart';
import 'deportes_de_la_partida.dart';
import 'deportistas.dart';
import 'disciplinas.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'historia_de_la_partida.dart';
import 'honores.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'mentores.dart' show puedeApadrinar;
import 'promotoras_de_la_partida.dart';
import 'random_events.dart' show Efecto, enDolares;
import 'realismo_config.dart';
import 'realismo_de_la_partida.dart';
import 'reputaciones.dart';
import 'seleccion.dart';
import 'tu_gente.dart';
import 'universo.dart';
import 'vivir_del_deporte.dart';
import 'world_sim.dart' show ligaDeEtiqueta;

enum Extraordinaria {
  laResidencia, laMatricula, otroHimno, contratoConFecha, otroEscudo, elSparringDelOtro, noBajarse, elMesDespues, cuatroAnosMas, superpelea, unaSemanaCon,
  sinGolpes, elGimnasioDeAntes, dosVecesElMejor, laCamisetaDelReves, cinturonSinDueno, noCogeElTelefono, seHaCaidoUno, elMismoOtraVez, yaNoLlegas, enLaPercha, unaMasDeBlanco,
  elDelFondo, unDeporteQueNadieVe, loHaDichoEl, cobrarLaMitad, dondeNacio, plazaFija, campeonDeQue, elHombro,
}

/// Entre una y otra, por lo menos.
const int kMesesEntreSituaciones = 5;

typedef Opcion = (String, String Function(Manager));

/// Dónde se aprende cada cosa de verdad.
const Map<Deporte, (String, String)> kDondeNacio = {
  Deporte.judo: ('Tokio', 'Japón'), Deporte.karate: ('Okinawa', 'Japón'), Deporte.muayThai: ('Bangkok', 'Tailandia'), Deporte.muayAmateur: ('Bangkok', 'Tailandia'),
  Deporte.kickboxing: ('Ámsterdam', 'Países Bajos'), Deporte.jiujitsu: ('Río de Janeiro', 'Brasil'), Deporte.sinGi: ('Austin', 'EE.UU.'), Deporte.soloSumision: ('Austin', 'EE.UU.'),
  Deporte.libre: ('Majachkalá', 'Rusia'), Deporte.greco: ('Teherán', 'Irán'), Deporte.sambo: ('Moscú', 'Rusia'), Deporte.combatSambo: ('Moscú', 'Rusia'), Deporte.taekwondo: ('Seúl', 'Corea del Sur'),
  Deporte.boxeo: ('Ciudad de México', 'México'), Deporte.boxeoAmateur: ('La Habana', 'Cuba'), Deporte.lethwei: ('Rangún', 'Birmania'), Deporte.sanda: ('Pekín', 'China'), Deporte.callejera: ('Gotemburgo', 'Suecia'),
};

extension HistoriasDelUniverso on Manager {
  Map<String, int> get _p => universo.pasado;
  bool yaPaso(Extraordinaria x) => _p.containsKey('x.${x.name}');
  int viaDe(Extraordinaria x) => _p['via.${x.name}'] ?? 0;
  int _quien(Extraordinaria x) => _p['quien.${x.name}'] ?? 0;
  void _con(Extraordinaria x, int id) => _p['quien.${x.name}'] = id;

  FichaDeporte? get _mio => deportePrincipal == null ? null : fichaDe(deportePrincipal!);
  bool _suerte(int porCien) => azarDeHistorias.nextInt(100) < porCien;
  String _que(Deporte d) => disciplina(d).nombre.toLowerCase();
  int _cifra(num n) => n >= 100000 ? (n / 5000).round() * 5000 : n >= 5000 ? (n / 500).round() * 500 : max(50, (n / 50).round() * 50);
  int _segun(int minimo, double porSeguidor) => _cifra(max(minimo, currentFighter.socialMediaFollowers * porSeguidor));

  /// Todos los tuyos, un poco más cerca o más lejos.
  void _losMios(int n) {
    for (final c in casa.estan) {
      c.cerca = (c.cerca + n).clamp(0, 100);
    }
  }

  Cercano? get _deCasa => conVida ? losQueLlaman.where((c) => c.papel != Papel.hijo).firstOrNull : null;
  void _sinLista(Deporte d, int meses) => _p['sinLista|${d.name}'] = max(_p['sinLista|${d.name}'] ?? 0, mesDeHoy + meses);

  /// Lo que haces por alguien, y se recuerda.
  void _ayudas(int a, String que) => recordar(TipoDeHecho.ayuda, quien: [tuId, a], importancia: 3, datos: {'que': que});

  /// Monta la decisión: queda hecha, y [eco] meses después vuelve.
  RandomEvent _una(Extraordinaria x, String titulo, String texto, Opcion a, Opcion b, {Opcion? c, List<int> eco = const [0, 0, 0]}) {
    String Function(Manager) hace(int i, String Function(Manager) que) => (m) {
          m._p['via.${x.name}'] = i;
          m._p['x.${x.name}'] = m.mesDeHoy;
          if (eco[i] > 0) m._p['eco.${x.name}'] = m.mesDeHoy + eco[i];
          return que(m);
        };
    return RandomEvent(titulo, texto, a.$1, b.$1, hace(0, a.$2), hace(1, b.$2), optionC: c?.$1, onOptionC: c == null ? null : hace(2, c.$2));
  }

  /// Lo que vuelve: ya no deja nada pendiente (o lo que diga [otra]).
  RandomEvent _vuelve(String titulo, String texto, Opcion a, Opcion b, {Opcion? c}) =>
      RandomEvent(titulo, texto, a.$1, b.$1, a.$2, b.$2, optionC: c?.$1, onOptionC: c?.$2);

  String _con2(String frase, Efecto e) => e.deHoy.isEmpty ? frase : '$frase\n${e.deHoy}';

  // ── CUÁNDO ────────────────────────────────────────────────────────────────

  /// Una vez al mes, en los cuatro oficios.
  void mesDelUniverso(Random r) {
    if (modoDeDeportes == Modo.apagado || modoDeDeportes == Modo.automatico || pendingEvent != null || !cabeOtraDecision || fuera != null) return;
    final e = ecoDeHoy(r) ?? situacionDeHoy(r);
    if (e == null) return;
    contarDecision();
    traer(e);
  }

  RandomEvent? ecoDeHoy(Random r) {
    for (final x in Extraordinaria.values) {
      final int? toca = _p['eco.${x.name}'];
      if (toca == null || toca > mesDeHoy) continue;
      _p.remove('eco.${x.name}');
      final e = ecoDe(x, viaDe(x), r);
      if (e != null) return e;
    }
    return null;
  }

  /// Las que se pierden si no salen este mes.
  static const _deAhora = {Extraordinaria.noBajarse, Extraordinaria.elMesDespues, Extraordinaria.contratoConFecha, Extraordinaria.cuatroAnosMas, Extraordinaria.elHombro};

  RandomEvent? situacionDeHoy(Random r) {
    final bool toca = mesDeHoy - (_p['ultimaSituacion'] ?? -100) >= kMesesEntreSituaciones && r.nextInt(100) < (30 * opciones.realismo.factorDeFrecuencia).round();
    for (final x in [...Extraordinaria.values]..shuffle(r)) {
      if (!toca && !_deAhora.contains(x)) continue;
      final e = situacion(x, r);
      if (e == null) continue;
      _p['ultimaSituacion'] = mesDeHoy;
      return e;
    }
    return null;
  }

  /// [x], si hoy la partida da para ella.
  RandomEvent? situacion(Extraordinaria x, Random r) {
    final f = currentFighter;
    final Deporte? d = deportePrincipal;
    final bool deUnDeporte = viveDeOtroDeporte && peleasTu && d != null, sano = injuredWeeks == 0, libre = scheduledFight == null;
    if (yaPaso(x)) return null;
    if (x == Extraordinaria.elDelFondo) return _elDelFondo(r);
    if (!peleasTu || (!sano && x != Extraordinaria.elHombro)) return null;
    final FichaDeporte? y = _mio;
    switch (x) {
      case Extraordinaria.laResidencia:
        if (!deUnDeporte || !conVida || f.age > 20 || grupoDe(d) != Grupo.federado || d == Deporte.universitaria || !y!.titulos.any((t) => orgDeDeporte(t.org)!.nivel.index >= NivelDeOrg.regional.index)) return null;
        return _laResidencia(d);
      case Extraordinaria.laMatricula:
        return !deUnDeporte || !conVida || f.age < 18 || f.age > 20 || d == Deporte.universitaria ? null : _laMatricula(d);
      case Extraordinaria.otroHimno:
        if (!deUnDeporte || !haySeleccion(d) || f.age < 19 || f.age > 30 || nivelEn(d) < 68 || puestoEnTuPais(d) <= kVanPorPais || plazaPara(d) != null) return null;
        final String? pais = _dondeSeriasElPrimero(d, r);
        return pais == null ? null : _otroHimno(d, pais);
      case Extraordinaria.contratoConFecha:
        if (!deUnDeporte || !disciplina(d).olimpico || !hayJuegos(year) || month > 5 || plazaPara(d, year) == null || f.age < 19 || !libre) return null;
        return _contratoConFecha(d);
      case Extraordinaria.otroEscudo:
        return !deUnDeporte || esMenor || y!.total < 8 || (f.socialMediaFollowers < 15000 && nivelEn(d) < 72) ? null : _otroEscudo(d);
      case Extraordinaria.elSparringDelOtro:
        if (!deUnDeporte || !libre || !haySeleccion(d) || esMenor || nivelEn(d) < 66 || y!.total < 10 || plazaPara(d) != null) return null;
        final a = compatriotas(d).firstOrNull;
        return a == null || a.nivel <= nivelEn(d) ? null : _elSparringDelOtro(d, a);
      case Extraordinaria.noBajarse:
        final t = y?.titulos.lastOrNull;
        return !deUnDeporte || t == null || t.puesto != 2 || mesDeHoy - t.desde > 1 || t.juegos || orgDeDeporte(t.org)!.nivel.index < NivelDeOrg.nacional.index ? null : _noBajarse(d, t);
      case Extraordinaria.elMesDespues:
        final t = [for (final z in deportesTocados) for (final t in z.titulos) if (t.juegos && mesDeHoy - t.desde <= 3) t].firstOrNull;
        return t == null || !deUnDeporte ? null : _elMesDespues(d, t);
      case Extraordinaria.cuatroAnosMas:
        if (!deUnDeporte || !hayJuegos(year) || month <= kMesDeLosJuegos || f.age < 25 || !disciplina(d).olimpico || y!.total < 20 || y.titulos.any((t) => t.juegos && mesDeHoy - t.desde <= 12)) return null;
        return _cuatroAnosMas(d);
      case Extraordinaria.superpelea:
        final s = losDeportes.siHay(idDe(f), Deporte.sinGi), g = losDeportes.siHay(idDe(f), Deporte.jiujitsu);
        final z = s != null && s.total > 0 ? s : g;
        if (z == null || !libre || z.hecho < 45 || !z.titulos.any((t) => orgDeDeporte(t.org)!.nivel.index >= NivelDeOrg.internacional.index) || (isProfessional && tuExclusividadTotal)) return null;
        final OrgDeporte o = orgDeDeporte('ss.sotano')!;
        if (losDeportes.abiertas.any((s) => s.org == o.clave)) return null;
        final l = mundoDeDeportes.ranking(o.clave, disciplina(o.deporte).categoriaPara(f.weightClass)).where((a) => a.id != idDe(f)).toList();
        return l.isEmpty ? null : _superpelea(o, l.first);
      case Extraordinaria.unaSemanaCon:
        if (!isProfessional || viveDeOtroDeporte || !libre || fatigue > 60 || f.reputation < 25) return null;
        final de = [Deporte.boxeo, Deporte.libre, Deporte.judo, Deporte.sinGi, Deporte.kickboxing, Deporte.muayThai][r.nextInt(6)];
        abrirLosDeportes();
        final l = [for (final a in mundoDeDeportes.gente[de] ?? const <Atleta>[]) if (a.nivel >= 86 && !a.enLaJaula && a.id != idDe(f)) a];
        return l.isEmpty ? null : _unaSemanaCon(de, l[r.nextInt(l.length)]);
      case Extraordinaria.sinGolpes:
        final int apagones = f.history.where((p) => p.result == 'L' && isKoMethod(p.method)).length;
        return !isProfessional || viveDeOtroDeporte || !libre || currentOffer != null || f.age < 35 || (apagones < 3 && f.chronicInjuries.isEmpty) || trabaDeMomento ? null : _sinGolpes();
      case Extraordinaria.elGimnasioDeAntes:
        if (!isProfessional || viveDeOtroDeporte || !libre || f.rank > 5 || currentLeague == null || trabaDeMomento) return null;
        final z = deportesTocados.where((z) => disciplina(z.deporte).formato == Formato.velada && z.v >= 3 && z.dedicas < 3 && f.age <= disciplina(z.deporte).declive + 2).firstOrNull;
        return z == null || mesDeHoy - (z.combates.lastOrNull?.cuando ?? 0) < 18 ? null : _elGimnasioDeAntes(z);
      case Extraordinaria.dosVecesElMejor:
        final int cuantos = {
          for (final z in deportesTocados) if (z.titulos.any((t) => t.puesto == 1 && orgDeDeporte(t.org)!.nivel == NivelDeOrg.mundial)) z.deporte.name,
          if (f.titleWins > 0 && (currentLeague?.prestige ?? 0) >= 60) 'jaula',
        }.length;
        return cuantos < 2 ? null : _dosVecesElMejor();
      case Extraordinaria.laCamisetaDelReves:
        return !deUnDeporte || !haySeleccion(d) || (_p['veces|${d.name}'] ?? 0) < 1 || esMenor ? null : _laCamisetaDelReves(d);
      case Extraordinaria.cinturonSinDueno:
      case Extraordinaria.noCogeElTelefono:
        if (!deUnDeporte || !libre || disciplina(d).formato != Formato.velada || y!.v < 6 || y.racha < 1) return null;
        final int cat = disciplina(d).categoriaPara(f.weightClass);
        for (final o in orgsDe(d)..shuffle(r)) {
          if (o.nivel.index < NivelDeOrg.nacional.index || o.criterio != Acceso.deportiva || nivelEn(d) < o.liston - 5 || (y.contrato != null && y.contrato!.org != o.clave) || vienesDeCaer(o)) continue;
          if (!tienesCartel(o) || losDeportes.abiertas.any((s) => s.org == o.clave)) continue;
          final l = [for (final a in mundoDeDeportes.ranking(o.clave, cat)) if (a.id != idDe(f)) a];
          if (l.length < 4) continue;
          final int campeon = mundoDeDeportes.trono(o.clave, cat)?.id ?? 0;
          if (campeon == idDe(f)) continue;
          if (x == Extraordinaria.noCogeElTelefono) return _noCogeElTelefono(o, l[1 + r.nextInt(2)]);
          final a = mundoDeDeportes.porId(campeon);
          if (a != null && a.org == o.clave && l.last.id != a.id) return _cinturonSinDueno(o, a, l.last);
        }
        return null;
      case Extraordinaria.seHaCaidoUno:
        if (!deUnDeporte || !libre || disciplina(d).formato != Formato.velada || y!.v < 3 || fatigue > 45 || losDeportes.abiertas.isNotEmpty) return null;
        final o = [for (final o in orgsDe(d)) if (o.nivel.index >= NivelDeOrg.nacional.index && o.criterio == Acceso.deportiva && trabaPara(o) == null && tienesCartel(o) && nivelEn(d) >= o.liston - 9 && y.contrato == null) o].lastOrNull;
        return o == null ? null : _seHaCaidoUno(o);
      case Extraordinaria.elMismoOtraVez:
        if (!deUnDeporte || !libre) return null;
        final cuantas = <int, int>{};
        for (final c in y!.combates) {
          if (c.rivalId > 0) cuantas[c.rivalId] = (cuantas[c.rivalId] ?? 0) + 1;
        }
        final a = [for (final e in cuantas.entries) if (e.value >= 3) ?mundoDeDeportes.porId(e.key)].firstOrNull;
        return a == null ? null : _elMismoOtraVez(d, a, y);
      case Extraordinaria.yaNoLlegas:
        return f.age < (d == null ? 33 : disciplina(d).declive) || f.history.length + (y?.total ?? 0) < 15 ? null : _yaNoLlegas();
      case Extraordinaria.enLaPercha:
        final Etapa? antes = universo.etapas.where((e) => e.deporte != null && e.hasta > 0).lastOrNull;
        return !isProfessional || viveDeOtroDeporte || antes == null || mesDeHoy - antes.hasta < 6 || mesDeHoy - antes.hasta > 30 ? null : _enLaPercha(antes.deporte!);
      case Extraordinaria.unaMasDeBlanco:
        if (!isProfessional || viveDeOtroDeporte || !libre || currentOffer != null || f.age < 30) return null;
        final z = deportesTocados.where((z) => disciplina(z.deporte).formato == Formato.torneo && z.titulos.isNotEmpty && mesDeHoy - (z.combates.lastOrNull?.cuando ?? 0) >= 36).firstOrNull;
        final o = z == null ? null : orgsDe(z.deporte).where((o) => o.deCasa && !pidePermisoPara(o)).firstOrNull;
        return o == null ? null : _unaMasDeBlanco(z!.deporte, o);
      case Extraordinaria.unDeporteQueNadieVe:
        return !deUnDeporte || esMenor || f.socialMediaFollowers > 150000 || d == Deporte.boxeo || !y!.titulos.any((t) => t.puesto == 1 && orgDeDeporte(t.org)!.nivel.index >= NivelDeOrg.internacional.index)
            ? null
            : _unDeporteQueNadieVe(d);
      case Extraordinaria.loHaDichoEl:
        final Deporte? de = d ?? deportesTocados.where((z) => z.titulos.isNotEmpty).firstOrNull?.deporte;
        if (de == null || (tusPilares[Pilar.mundo] ?? 0) < 45) return null;
        final l = [for (final a in mundoDeDeportes.gente[de] ?? const <Atleta>[]) if ((a.titulos >= 3 || a.nivel >= 85) && a.edad(year) >= 31 && a.id != idDe(f)) a];
        return l.isEmpty ? null : _loHaDichoEl(de, l[r.nextInt(l.length)]);
      case Extraordinaria.cobrarLaMitad:
        final c = y?.contrato;
        final o = c == null ? null : orgDeDeporte(c.org);
        return !deUnDeporte || o == null || c!.quedan < 2 || o.nivel == NivelDeOrg.mundial || c.bolsa < 400 ? null : _cobrarLaMitad(y!, o);
      case Extraordinaria.dondeNacio:
        if (!deUnDeporte || esMenor || !libre || y!.total < 6 || f.age > 31 || money < 6000) return null;
        final sitio = kDondeNacio[d];
        return sitio == null || sitio.$2 == paisDelJugador ? null : _dondeNacio(d, sitio);
      case Extraordinaria.plazaFija:
        return !deUnDeporte || grupoDe(d) != Grupo.federado || d == Deporte.universitaria || f.age < 23 || f.age > 33 || money > 60000 ? null : _plazaFija(d);
      case Extraordinaria.campeonDeQue:
        return f.socialMediaFollowers < 600000 || (tusPilares[Pilar.mundo] ?? 0) > 22 || f.titleWins > 0 || f.age < 21 ? null : _campeonDeQue();
      case Extraordinaria.elHombro:
        return injuredWeeks < 25 || f.history.length + (y?.total ?? 0) < 4 || estasFuera ? null : _elHombro();
      case Extraordinaria.elDelFondo:
        return null;
    }
  }

  bool get tuExclusividadTotal => currentLeague != null && currentLeague!.prestige >= 90;

  /// Ahora mismo estás metido en otra cosa.
  bool get trabaDeMomento => reality != null || isInKots || enGrandPrix || fuera != null || parado != null;

  // ── CUANDO SE EMPIEZA ─────────────────────────────────────────────────────

  RandomEvent _laResidencia(Deporte d) => _una(
        Extraordinaria.laResidencia,
        'Una cama libre',
        'El centro de alto rendimiento tiene una cama libre. Mañana y tarde con los mejores de tu país; a casa, un fin de semana de cada tres.\nLa carta la han abierto en casa. La han vuelto a cerrar.',
        ('Hacer la maleta', (m) {
          m._losMios(-7);
          m.asi(Rasgo.ambicion, 5);
          m.pesarCadaMes(-1, 8, 'La residencia');
          final String t = m.cambiarElRitmo(12, 18, 'El centro de alto rendimiento');
          return 'En la habitación hay dos literas y un armario para cuatro. El primer día te ganan todos.\n$t';
        }),
        ('Seguir en tu club', (m) {
          m._losMios(4);
          m.asi(Rasgo.lealtad, 5);
          m.fichaDe(d).aprende(2);
          return m._con2('Tu maestro no dice nada. Al día siguiente ha cambiado las bombillas fundidas de la sala.', Efecto(m).moral(6));
        }),
        c: ('Ir solo los veranos', (m) {
          m.asi(Rasgo.prudencia, 3);
          final String t = m.cambiarElRitmo(6, 6, 'Veranos en el centro');
          return m._con2('Tres semanas con ellos y el resto con los tuyos. En los dos sitios te preguntan de dónde vienes.\n$t', Efecto(m).fatiga(8));
        }),
        eco: const [18, 16, 0],
      );

  RandomEvent _laMatricula(Deporte d) => _una(
        Extraordinaria.laMatricula,
        'La matrícula',
        'La carta de la universidad lleva tres días en la mesa de la cocina. Las prácticas caen a la misma hora que el entrenamiento.\nNadie saca el tema. Todos la miran al pasar.',
        ('Matricularte', (m) {
          m.asi(Rasgo.responsabilidad, 5);
          m._losMios(4);
          final String t = m.cambiarElRitmo(-8, 40, 'La carrera');
          return 'Apuntes en el autobús, siestas en la biblioteca. Hay días en los que llegas tarde a los dos sitios.\n$t';
        }),
        ('Solo competir', (m) {
          m.asi(Rasgo.ambicion, 5);
          m._losMios(-3);
          final String t = m.cambiarElRitmo(5, 14, 'Todo el día para esto');
          return 'La carta acaba en un cajón. En casa dicen que te apoyan, mirando la tele.\n$t';
        }),
        c: ('Hacerlo a distancia', (m) {
          m.asi(Rasgo.perseverancia, 4);
          final String t = m.cambiarElRitmo(-4, 58, 'La carrera, a distancia');
          return m._con2('Una asignatura detrás de otra, de noche. Vas a tardar el doble.\n$t', Efecto(m).fatiga(5));
        }),
        eco: const [42, 30, 60],
      );

  RandomEvent _plazaFija(Deporte d) {
    final Cercano? c = _deCasa;
    return _una(
      Extraordinaria.plazaFija,
      'Plazas para deportistas',
      'Han salido plazas en el cuerpo de bomberos, con cupo para deportistas. Sueldo todos los meses y turnos de noche el primer año.\n${c == null ? 'El plazo acaba el viernes.' : '${c.nombre} ha imprimido las bases y las ha subrayado.'}',
      ('Presentarte', (m) {
        m.asi(Rasgo.prudencia, 5);
        m._losMios(4);
        m.pagarCadaMes('Los bomberos', 1300, 36);
        final String t = m.cambiarElRitmo(-9, 14, 'Los turnos de noche');
        return 'Subes la cuerda más rápido que nadie y te dan el casco. Durante tres años cobras ${enDolares(1300)} al mes.\n$t';
      }),
      ('Dejar pasar el plazo', (m) {
        m.asi(Rasgo.ambicion, 5);
        c?.cerca = max(0, c.cerca - 4);
        return m._con2('El viernes estás entrenando. A las dos y un minuto miras el reloj.', Efecto(m).moral(3).disciplina(1));
      }),
      c: ('Pedir una beca a cambio de resultados', (m) {
        m.asi(Rasgo.autoconfianza, 4);
        if (!m._suerte(45)) return m._con2('La federación te escucha con mucha atención. No te vuelve a llamar.', Efecto(m).moral(-4));
        m.pagarCadaMes('La beca', 700, 14);
        m.pesarCadaMes(-1, 14, 'La beca por resultados');
        return 'Te dan ${enDolares(700)} al mes durante catorce meses, y una hoja con los puestos que tienes que hacer.\nLa pegas en la nevera y ya no la despegas.';
      }),
      eco: const [16, 0, 0],
    );
  }

  // ── CON TU PAÍS ───────────────────────────────────────────────────────────

  /// Un país donde nadie de tu peso está por encima de ti.
  String? _dondeSeriasElPrimero(Deporte d, Random r) {
    final int cat = disciplina(d).categoriaPara(currentFighter.weightClass);
    final mejores = <String, double>{};
    for (final a in mundoDeDeportes.gente[d] ?? const <Atleta>[]) {
      mejores.putIfAbsent(a.pais, () => 0);
      if (a.cat == cat) mejores[a.pais] = max(mejores[a.pais]!, a.nivel);
    }
    final l = [for (final e in mejores.entries) if (e.key != paisDelJugador && e.key.isNotEmpty && e.value < nivelEn(d) - 1) e.key]..sort();
    return l.isEmpty ? null : l[r.nextInt(l.length)];
  }

  RandomEvent _otroHimno(Deporte d, String pais) {
    final int delante = puestoEnTuPais(d) - 1;
    final String antes = paisDelJugador;
    return _una(
      Extraordinaria.otroHimno,
      'Otro himno',
      'La federación de $pais te ofrece papeles, piso y un sitio en la selección. Allí serías el primero de tu peso. Aquí tienes $delante por delante.\nEl que te lo cuenta ha traído una camiseta de tu talla.',
      ('Firmar los papeles', (m) {
        m._p['pais.antes'] = 1;
        // Con su casa: si vivías en la tuya y entrenas fuera, vives allí.
        m.cambiarDePais(pais);
        m.universo.plazas.removeWhere((k, _) => k.startsWith(d.name));
        m._sinLista(d, 12);
        m._losMios(-6);
        m.gestoAnte(Mirada.aficion, -6);
        m.asi(Rasgo.ambicion, 6);
        m.pagarCadaMes('La otra federación', 900, 24);
        m.noticia('${m.currentFighter.name} deja de competir por $antes y lo hará por $pais.');
        return 'El papel tarda un año, y en ese año no puedes ir con nadie. Cobras ${enDolares(900)} al mes durante dos.\nEn el control de pasaportes te preguntan de dónde eres. Tardas en contestar.';
      }),
      ('Quedarte y esperar tu turno', (m) {
        m.asi(Rasgo.lealtad, 6);
        m.gestoAnte(Mirada.aficion, 4);
        final String t = m.cambiarElRitmo(6, 12, 'Esperar turno');
        return 'Le devuelves la camiseta doblada. En el entrenamiento, esa tarde, nadie quiere ponerse contigo.\n$t';
      }),
      c: ('Que se enteren en tu federación', (m) {
        m.asi(Rasgo.ego, 4);
        m.gestoAnte(Mirada.profesional, -3);
        if (m._suerte(50)) {
          m.pagarCadaMes('La federación', 500, 12);
          return m._con2('En dos días te llama el presidente. Encuentran ${enDolares(500)} al mes que antes no existían.\nDel puesto en la lista no dicen nada.', Efecto(m).moral(4));
        }
        m._sinLista(d, 7);
        return 'En dos días te llama el presidente. Es para decirte que las puertas están abiertas, las dos.\nDurante unos meses no cuentan contigo.';
      }),
      eco: const [26, 0, 0],
    );
  }

  League? _quienTeQuiere() {
    final double v = max(valorDeportivo.toDouble(), 40);
    final l = [for (final x in availableLeagues) if (x.prestige > 0 && x.acronym != 'DWC' && ligaActiva(x) && x.prestige <= v + 25) x]..sort((a, b) => b.prestige.compareTo(a.prestige));
    return l.firstOrNull;
  }

  RandomEvent? _contratoConFecha(Deporte d) {
    final bool alRing = d == Deporte.boxeoAmateur;
    final League? l = alRing ? null : _quienTeQuiere();
    final o = alRing ? orgsDe(Deporte.boxeo).where((o) => o.nivel == NivelDeOrg.nacional).firstOrNull : null;
    if (l == null && o == null) return null;
    if (trabaParaDejarTuDeporte != null) return null;
    final String quien = l?.name ?? o!.nombre;
    final int prima = _cifra(max(6000, (l?.basePurse ?? 4000) * 1.5));
    return _una(
      Extraordinaria.contratoConFecha,
      'Un contrato con fecha',
      '$quien pone ${enDolares(prima)} encima de la mesa solo por firmar. La oferta vale hasta el 1 de junio.\n$kLosJuegos son en verano, y quien firma como profesional se queda sin plaza.',
      ('Firmar ahora', (m) {
        final String plaza = '${d.name}|${m.year}';
        m.universo.plazas.remove(plaza);
        m.apuntar('Bolsas', prima);
        m.asi(Rasgo.materialismo, 5);
        m.gestoAnte(Mirada.aficion, -4);
        m._sinLista(d, 12);
        if (l != null) {
          m.pasarAVivirDe(null);
          m.firmarCon(l, peleas: 3, bolsa: max(1000, l.basePurse));
          m.universo.sinPeleaHasta = m.currentAbsWeek + 45;
        } else {
          m.pasarAVivirDe(Deporte.boxeo);
          m.queTeLlamen(o!);
        }
        return 'Cobras ${enDolares(prima)} y entregas la acreditación en un sobre. Desde hoy eres de $quien.\nLa inauguración la ves en el sofá, con el sonido quitado.';
      }),
      ('Ir a Los Juegos', (m) {
        m.asi(Rasgo.paciencia, 4);
        m.gestoAnte(Mirada.aficion, 5);
        return m._con2('«Dentro de cuatro meses esto vale la mitad», dice. O el doble, piensas tú.', Efecto(m).moral(6).disciplina(1));
      }),
      c: ('Pedirles que esperen a septiembre', (m) {
        m.asi(Rasgo.autoconfianza, 3);
        if (m._suerte(50)) {
          m._p['esperan'] = 1;
          return 'Se levantan, hablan en el pasillo y vuelven. Esperarán.\nEl que guarda el papel no sonríe.';
        }
        m._p['esperan'] = 0;
        return m._con2('«El tren no espera en la estación». Recogen hasta el bolígrafo.', Efecto(m).moral(-3));
      }),
      eco: [0, 12 - month, 12 - month],
    )..viviendoDe = d.name;
  }

  RandomEvent _elSparringDelOtro(Deporte d, Atleta a) => _una(
        Extraordinaria.elSparringDelOtro,
        'Alguien con quien entrenar',
        '${a.nombre} va por delante de ti en la selección. Necesita a alguien que pelee como su primer rival, y el que mejor lo hace eres tú.\nSon cuatro semanas. Lo pide por favor, y se nota que le cuesta.',
        ('Ir a ayudarle', (m) {
          m._con(Extraordinaria.elSparringDelOtro, a.id);
          a.nivel = min(99, a.nivel + 1);
          m.fichaDe(d).aprende(3);
          m.asi(Rasgo.cooperacion, 6);
          m.gestoAnte(Mirada.entrenadores, 6);
          m._ayudas(a.id, 'sparring');
          return m._con2('Haces de otro durante cuatro semanas. Aprendes a perder como pierde él.\n${m.parar(14, 'Ayudar a ${a.nombre}')}', Efecto(m).fatiga(12).iq(1));
        }),
        ('Que se busque a otro', (m) {
          m.asi(Rasgo.competitividad, 5);
          m.gestoAnte(Mirada.entrenadores, -4);
          return m._con2('Contesta «lo entiendo». Es verdad que lo entiende.', Efecto(m).moral(2).disciplina(1));
        }),
        c: ('Ir, y no ponérselo fácil', (m) {
          m._con(Extraordinaria.elSparringDelOtro, a.id);
          m.asi(Rasgo.competitividad, 6);
          final String fuera = m.parar(14, 'Entrenar con ${a.nombre}');
          if (m._suerte(35)) {
            a.nivel = max(30, a.nivel - 6);
            m._p['lesionado'] = 1;
            m.gestoAnte(Mirada.entrenadores, -6);
            return m._con2('El tercer día cae debajo de ti y se oye. La rodilla. No ha sido adrede, y lo repites a todo el que te mira.\nDe tu peso, ahora, el primero de la lista eres tú.\n$fuera', Efecto(m).moral(-10));
          }
          m._p['lesionado'] = 0;
          m.fichaDe(d).aprende(4);
          return m._con2('Se va al suelo más veces de las que cuenta su entrenador. Al despedirse te da la mano sin apretar.\n$fuera', Efecto(m).fatiga(14).moral(5));
        }),
        eco: const [6, 0, 8],
      );

  RandomEvent _noBajarse(Deporte d, TituloDeporte t) => _una(
        Extraordinaria.noBajarse,
        'El brazo del otro',
        'La final de ${orgDeDeporte(t.org)!.nombre} se va en el último segundo, por una acción que la mesa no ha visto. El árbitro levanta el brazo del otro.\nTu esquina grita que no te bajes.',
        ('Quedarte ahí de pie', (m) {
          m.universo.sanciones[d] = m.mesDeHoy + 3;
          m.gestoAnte(Mirada.aficion, 8);
          m.gestoAnte(Mirada.profesional, -6);
          m.asi(Rasgo.ego, 4);
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId], importancia: 3, datos: {'que': 'noBajarse'});
          return m._con2('Cuarenta y un minutos de pie, solo, con el pabellón cantando tu nombre. Te bajan entre dos.\nLa plata sigue siendo plata, y la federación te suspende tres meses.', Efecto(m).seguidores(9000));
        }),
        ('Saludar y bajarte', (m) {
          m.gestoAnte(Mirada.profesional, 7);
          m.gestoAnte(Mirada.entrenadores, 4);
          m.asi(Rasgo.humildad, 5);
          return m._con2('Le das la mano al otro y a los tres jueces. El tercero no te aguanta la mirada.\nEn el vestuario le das una patada a una papelera y luego la recoges.', Efecto(m).moral(-7).disciplina(1));
        }),
        c: ('Reclamar por escrito', (m) {
          final int coste = min(400, max(0, m.money));
          m.apuntar('Gastos', -coste);
          m.asi(Rasgo.perseverancia, 4);
          return 'Hay que pagar ${enDolares(coste)} para que miren el vídeo. Rellenas tres hojas.\n«Contestaremos en el plazo previsto.» No pone cuál es el plazo.';
        }),
        eco: const [0, 0, 5],
      );

  RandomEvent _elMesDespues(Deporte d, TituloDeporte t) {
    final int dinero = _segun(9000, 0.03) * (t.puesto == 1 ? 2 : 1);
    return _una(
      Extraordinaria.elMesDespues,
      'El mes después',
      'Dos recepciones, tres platós y un alcalde que te llama por otro nombre. La medalla de $kLosJuegos va en el bolsillo, dentro de un calcetín.\nHace once días que no entrenas.',
      ('Decir que sí a todo', (m) {
        m.apuntar('Marcas', dinero);
        m.gestoAnte(Mirada.comercial, 8);
        m.asi(Rasgo.reconocimiento, 5);
        final String t = m.cambiarElRitmo(-10, 7, 'Los platós');
        return m._con2('Cobras ${enDolares(dinero)} en cuatro semanas. En ninguna has sudado.\n${m.parar(15, 'De plató en plató')}$t', Efecto(m).seguidores(30000));
      }),
      ('Volver el lunes', (m) {
        m.asi(Rasgo.disciplina, 6);
        m.gestoAnte(Mirada.entrenadores, 6);
        final String t = m.cambiarElRitmo(6, 8, 'Volver el lunes');
        return 'El lunes, a las ocho, tu maestro está abriendo. «Pensé que vendrías el miércoles.»\n$t';
      }),
      c: ('Ir solo a lo que pagan bien', (m) {
        m.apuntar('Marcas', dinero ~/ 2);
        m.gestoAnte(Mirada.aficion, -3);
        m.asi(Rasgo.materialismo, 4);
        return m._con2('Tres actos, ${enDolares(dinero ~/ 2)}. Al colegio de tu barrio le dices que otro día.', Efecto(m).fatiga(6));
      }),
      eco: const [9, 0, 7],
    );
  }

  RandomEvent _cuatroAnosMas(Deporte d) {
    final int edad = currentFighter.age + 4;
    return _una(
      Extraordinaria.cuatroAnosMas,
      'Cuatro años más',
      '$kLosJuegos se han acabado y no has traído nada. En el avión de vuelta hay uno con una medalla dormido con la boca abierta.\nEn los próximos tendrás $edad años.',
      ('Otros cuatro años', (m) {
        m.asi(Rasgo.perseverancia, 7);
        m.gestoAnte(Mirada.entrenadores, 4);
        final String t = m.cambiarElRitmo(7, 20, 'Otro ciclo');
        return m._con2('Compras un calendario y arrancas la primera hoja. Quedan mil cuatrocientas.\n$t', Efecto(m).moral(-3));
      }),
      ('Dejar la selección', (m) {
        m._sinLista(d, 48);
        m._losMios(8);
        m.asi(Rasgo.prudencia, 4);
        return m._con2('Lo cuentas en la cena y nadie sabe si dar la enhorabuena. Seguirás compitiendo, pero con tu nombre, no con el de tu país.', Efecto(m).moral(5).fatiga(-15));
      }),
      c: ('Un año, y ya se verá', (m) {
        m.asi(Rasgo.prudencia, 3);
        m._losMios(3);
        return m._con2('No lo decides, y eso también es decidir algo. Te dejan la taquilla.', Efecto(m).fatiga(-8));
      }),
    );
  }

  RandomEvent _laCamisetaDelReves(Deporte d) {
    final int deuda = _cifra(max(1200, 500 + currentFighter.socialMediaFollowers * 0.004));
    return _una(
      Extraordinaria.laCamisetaDelReves,
      'La camiseta del revés',
      'La federación debe las primas del año pasado; a ti, ${enDolares(deuda)}. El equipo quiere salir a la foto oficial con la camiseta del revés.\nTe piden que te pongas en el centro, que eres a quien más conocen.',
      ('Ponértela del revés', (m) {
        m.asi(Rasgo.cooperacion, 6);
        m.gestoAnte(Mirada.aficion, 5);
        if (m._suerte(45)) {
          m.apuntar('Otros deportes', deuda);
          return 'La foto sale en todas partes. El martes pagan a todo el mundo; a ti, ${enDolares(deuda)}.\nEl presidente te felicita al oído, y no parece una felicitación.';
        }
        m._sinLista(d, 9);
        return m._con2('La foto sale en todas partes. En la siguiente lista faltan tres nombres, y uno es el tuyo.\nDurante nueve meses no vas con la selección.', Efecto(m).seguidores(4000));
      }),
      ('Ponértela del derecho', (m) {
        m.asi(Rasgo.prudencia, 4);
        m.gestoAnte(Mirada.gimnasio, -6);
        m.gestoAnte(Mirada.profesional, 3);
        return m._con2('En la foto hay once escudos del revés y uno del derecho. La cena, después, es larga.', Efecto(m).moral(-6));
      }),
      c: ('Ir a hablar tú primero', (m) {
        m.asi(Rasgo.responsabilidad, 5);
        if (m._suerte(55)) {
          m.apuntar('Otros deportes', deuda ~/ 2);
          return m._con2('Sales del despacho con la mitad para todos y una firma para el resto. Tu parte hoy: ${enDolares(deuda ~/ 2)}.\nUnos te dan las gracias. Otros querían la foto.', Efecto(m).fatiga(4));
        }
        return m._con2('Dos horas en una sala con un retrato. Prometen que «se está mirando».\nEl equipo te espera fuera, con las camisetas ya puestas.', Efecto(m).moral(-5));
      }),
    );
  }

  // ── DONDE SE COBRA ────────────────────────────────────────────────────────

  RandomEvent _otroEscudo(Deporte d) {
    final int paga = _segun(500, 0.006).clamp(500, 20000);
    return _una(
      Extraordinaria.otroEscudo,
      'Otro escudo en el pecho',
      'Una academia grande te paga ${enDolares(paga)} al mes si compites con su escudo. El que llevas te lo cosió tu maestro a mano, el primer año.\nSe ve desde aquí que está torcido.',
      ('Coserte el nuevo', (m) {
        m.pagarCadaMes('El escudo de la academia', paga, 24);
        m.elegirMaestro(d, 2);
        m.gestoAnte(Mirada.gimnasio, -7);
        m.gestoAnte(Mirada.comercial, 5);
        m.asi(Rasgo.materialismo, 4);
        return 'Desde hoy te entrena el suyo y cobras ${enDolares(paga)} al mes durante dos años.\nEl escudo viejo no lo tiras. Tampoco sabes dónde ponerlo.';
      }),
      ('Seguir con el torcido', (m) {
        m.asi(Rasgo.lealtad, 6);
        m.gestoAnte(Mirada.gimnasio, 7);
        m.fichaDe(d).aprende(2);
        return m._con2('Tu maestro se entera por otro. No lo menciona, pero ese mes no te cobra las clases sueltas.', Efecto(m).moral(6));
      }),
      c: ('Llevar los dos', (m) {
        m.pagarCadaMes('El escudo de la academia', paga ~/ 2, 18);
        m.gestoAnte(Mirada.gimnasio, -2);
        m.asi(Rasgo.adaptabilidad, 4);
        return 'La mitad del dinero y la mitad del pecho: ${enDolares(paga ~/ 2)} al mes durante año y medio.\nEn la foto del club te ponen en una esquina.';
      }),
      eco: const [22, 0, 0],
    );
  }

  RandomEvent _superpelea(OrgDeporte o, Atleta a) => _una(
        Extraordinaria.superpelea,
        'Una sola pelea',
        '${o.nombre} no quiere que entres en un cuadro. Quiere una noche, un foco en el centro y dos nombres: ${a.nombre} y el tuyo.\nSin puntos. Se acaba cuando uno de los dos dé la mano.',
        ('Que te manden el papel', (m) {
          m.asi(Rasgo.competitividad, 4);
          m.queTeLlamen(o, contra: a.id);
          return m._con2('Llega esa misma tarde. Está en la app Deportes, con la bolsa y la fecha.', Efecto(m).moral(5));
        }),
        ('Decir que lo tuyo son los torneos', (m) {
          m.asi(Rasgo.humildad, 4);
          m.gestoAnte(Mirada.entrenadores, 3);
          for (final f in m.deportesTocados.where((f) => grupoDe(f.deporte) == Grupo.suelo)) {
            f.aprende(2);
          }
          return 'Ponen a otro. Esa noche, en vez de verlo, repites la misma entrada doscientas veces.';
        }),
        c: ('Pedir más, y esperar', (m) {
          m.asi(Rasgo.autoconfianza, 4);
          if (!m._suerte(50)) return m._con2('A las dos semanas anuncian el cartel. Hay dos nombres, y ninguno es el tuyo.', Efecto(m).moral(-5));
          final s = m.queTeLlamen(o, contra: a.id);
          final p = s.propuesta!;
          p.bolsa = m._cifra(p.bolsa * 1.4);
          return 'Tardan nueve días en contestar. ${enDolares(p.bolsa)}, y ni uno más.\nLo tienes en la app Deportes.';
        }),
      );

  /// Has elegido con quién: se firma en el acto y, si hoy no se puede, la
  /// propuesta se queda en la app.
  String _firmaOQueda(Solicitud s) {
    if (trabaParaFirmar(s) == null) {
      final String r = firmarPropuesta(s);
      if (s.estado == EstadoDeSolicitud.firmada) return r;
    }
    return 'La propuesta está en la app Deportes.';
  }

  RandomEvent _cinturonSinDueno(OrgDeporte o, Atleta campeon, Atleta flojo) => _una(
        Extraordinaria.cinturonSinDueno,
        'Un cinturón sin dueño',
        '${campeon.nombre} no puede defender y ${o.nombre} va a poner en juego un título interino. Te ofrecen a ${flojo.nombre}, a quien ganarías hasta en un mal día.\nEl campeón sigue siendo el campeón. Eso no lo dice nadie en voz alta.',
        ('Pelear por él', (m) {
          final String queda = m._firmaOQueda(m.queTeLlamen(o, contra: flojo.id));
          m.gestoAnte(Mirada.deportiva, -4);
          m.asi(Rasgo.ambicion, 4);
          return '$queda\nEn las redes ya le han puesto comillas a la palabra campeón.';
        }),
        ('Esperar al de verdad', (m) {
          m._con(Extraordinaria.cinturonSinDueno, campeon.id);
          m.gestoAnte(Mirada.deportiva, 6);
          m.asi(Rasgo.paciencia, 6);
          final String t = m.cambiarElRitmo(5, 7, 'Esperar al campeón');
          return 'Lo coge otro, y gana, y sale en la foto. Tú sigues yendo al gimnasio a la misma hora.\n$t';
        }),
        c: ('Pedir que te pongan a alguien mejor', (m) {
          final int cat = disciplina(o.deporte).categoriaPara(m.currentFighter.weightClass);
          final l = [for (final a in m.mundoDeDeportes.ranking(o.clave, cat)) if (a.id != m.idDe(m.currentFighter) && a.id != campeon.id) a];
          m.gestoAnte(Mirada.deportiva, 3);
          final String queda = m._firmaOQueda(m.queTeLlamen(o, contra: l.first.id));
          return '«¿Seguro?», preguntan. Te ponen a ${l.first.nombre}, el primero de la lista.\n$queda';
        }),
        eco: const [0, 9, 0],
      );

  RandomEvent _noCogeElTelefono(OrgDeporte o, Atleta a) {
    final int cuesta = _cifra(max(500, o.paga * 0.25));
    return _una(
      Extraordinaria.noCogeElTelefono,
      'No coge el teléfono',
      '${a.nombre} lleva tres meses diciendo que sí en las entrevistas y que no en los despachos.\nTu entrenador ha dejado de apuntar fechas a boli.',
      ('Decir su nombre en cada entrevista', (m) {
        m.asi(Rasgo.ego, 4);
        m.gestoAnte(Mirada.medios, 4);
        m.recordar(TipoDeHecho.provocacion, quien: [m.tuId, a.id], importancia: 2, datos: {'que': 'nombre'});
        if (m._suerte(55)) {
          m.queTeLlamen(o, contra: a.id);
          return m._con2('A la quinta le preguntan a él, y ya no puede reírse. Hay propuesta en la app Deportes.', Efecto(m).seguidores(3000));
        }
        return m._con2('Lo dices tantas veces que la gente cree que eres tú el que no quiere.', Efecto(m).moral(-4));
      }),
      ('Ofrecerle parte de lo tuyo (${enDolares(cuesta)})', (m) {
        final int pago = min(cuesta, max(0, m.money));
        m.apuntar('Gastos', -pago);
        m.queTeLlamen(o, contra: a.id);
        m.gestoAnte(Mirada.promotores, 3);
        return 'Con ${enDolares(pago)} de por medio encuentra el bolígrafo. La propuesta está en la app Deportes.';
      }),
      c: ('Olvidarte de él', (m) {
        m.asi(Rasgo.prudencia, 4);
        final String t = m.cambiarElRitmo(4, 6, 'A lo tuyo');
        return 'Le quitas de la pared del gimnasio. Debajo hay otro nombre, de antes.\n$t';
      }),
    );
  }

  RandomEvent _seHaCaidoUno(OrgDeporte o) => _una(
        Extraordinaria.seHaCaidoUno,
        'Diez días',
        'Se ha caído uno del cartel de ${o.nombre} y buscan a alguien que dé el peso en diez días. Pagan el doble.\nHabría que coger el avión mañana, y no has hecho ni un asalto esta semana.',
        ('Coger el avión', (m) {
          final s = m.queTeLlamen(o);
          final p = s.propuesta!;
          s.propuesta = PropuestaDeporte(rivalId: p.rivalId, rival: p.rival, bolsa: m._cifra(p.bolsa * 2), prima: p.prima, dentroDe: 5);
          final String firma = m.firmarPropuesta(s);
          m.asi(Rasgo.impulsividad, 5);
          m.gestoAnte(Mirada.promotores, 7);
          return m._con2('Haces la maleta con la ropa húmeda. $firma\n${m.pelearPeor(4, 1, 'Diez días para prepararte')}', Efecto(m).fatiga(10));
        }),
        ('Decir que así no', (m) {
          m.asi(Rasgo.prudencia, 5);
          m.gestoAnte(Mirada.profesional, 4);
          m.gestoAnte(Mirada.promotores, -4);
          return m._con2('Lo coge otro, y lo ves perder desde el sofá. Podría haber sido al revés.', Efecto(m).disciplina(1));
        }),
        c: ('Decir que sí, pero dentro de un mes', (m) {
          m.asi(Rasgo.paciencia, 3);
          if (!m._suerte(40)) return m._con2('«El hueco es ahora». Y cuelgan.', Efecto(m).moral(-3));
          m.queTeLlamen(o);
          return 'Tachan algo y escriben algo encima. Tienes su propuesta en la app Deportes, con el dinero de siempre.';
        }),
      );

  RandomEvent _cobrarLaMitad(FichaDeporte y, OrgDeporte o) {
    final c = y.contrato!;
    final int antes = c.bolsa, mitad = _cifra(antes / 2);
    return _una(
      Extraordinaria.cobrarLaMitad,
      'Las sillas de atrás',
      '${o.nombre} no llega a fin de mes. En la última noche taparon las sillas de atrás con una lona.\nEl jefe te pide que lo que queda de contrato lo pelees a ${enDolares(mitad)}, en vez de a ${enDolares(antes)}.',
      ('Pelear por la mitad', (m) {
        c.bolsa = mitad;
        m.asi(Rasgo.lealtad, 6);
        m.gestoAnte(Mirada.promotores, 7);
        return 'Te da un abrazo que huele a tabique recién pintado. Te quedan ${c.quedan}, a ${enDolares(mitad)} cada uno.';
      }),
      ('Irte ahora', (m) {
        y.contrato = null;
        m.gestoAnte(Mirada.promotores, -5);
        m.asi(Rasgo.materialismo, 4);
        return m._con2('No os vais a demandar: ninguno de los dos podría pagarlo. Quedas libre.\nAl salir, el de la puerta te pide una foto.', Efecto(m).moral(-2));
      }),
      c: ('Quedarte con una parte de la casa', (m) {
        c.bolsa = m._cifra(antes * 0.35);
        m.asi(Rasgo.ambicion, 5);
        return 'Cobrarás ${enDolares(c.bolsa)} por noche y un diez por ciento de lo que valga esto algún día.\nHoy, un diez por ciento de esto son dos focos y una lona.';
      }),
      eco: const [10, 0, 24],
    );
  }

  // ── LOS QUE TE CRUZAS ─────────────────────────────────────────────────────

  Efecto _loSuyo(Efecto e, Deporte d, int n) => switch (d) {
        Deporte.libre || Deporte.judo => e.lucha(n),
        Deporte.sinGi || Deporte.jiujitsu => e.sumisiones(n),
        _ => e.pegada(n),
      };

  RandomEvent _unaSemanaCon(Deporte d, Atleta a) => _una(
        Extraordinaria.unaSemanaCon,
        'Una semana con ${a.nombre}',
        '${a.nombre} está de paso en tu ciudad. Es de los mejores del mundo en ${_que(d)}, y pregunta si puede entrenar aquí una semana.\nLlega con una bolsa de deporte y sin nadie detrás.',
        ('Pedirle que te enseñe lo suyo', (m) {
          m.asi(Rasgo.humildad, 5);
          m.gestoAnte(Mirada.entrenadores, 4);
          final x = m.fichaDe(d);
          if (x.desde == 0) x.desde = m.mesDeHoy;
          x.aprende(5);
          return m._con2('Te corrige una cosa que llevas haciendo mal desde el primer día. Tardas la semana entera en hacerla bien una vez.', m._loSuyo(Efecto(m).fatiga(8), d, 2));
        }),
        ('Medirte con él', (m) {
          m.asi(Rasgo.competitividad, 6);
          if (m._suerte(35)) return m._con2('Al segundo día ya no es una prueba, es una pelea. Se oye un crujido y el crujido es tuyo.', Efecto(m).lesion(9).moral(-3));
          return m._con2('Con sus reglas te gana siempre. Con las tuyas, el viernes, le ganas una. La cuentan todos menos tú.', Efecto(m).moral(8).fatiga(12).seguidores(3000));
        }),
        c: ('Enseñarle tú la jaula', (m) {
          m._con(Extraordinaria.unaSemanaCon, a.id);
          m._ayudas(a.id, 'jaula');
          m.asi(Rasgo.generosidad, 5);
          return m._con2('Le enseñas a levantarse contra la reja. Apunta cosas en un papel y se lo guarda en la zapatilla.', Efecto(m).fatiga(5).moral(3));
        }),
        eco: const [0, 0, 15],
      );

  RandomEvent _elMismoOtraVez(Deporte d, Atleta a, FichaDeporte y) {
    final con = [for (final c in y.combates) if (c.rivalId == a.id) c];
    final int g = con.where((c) => c.salio == Salio.gana).length, p = con.where((c) => c.salio == Salio.pierde).length;
    return _una(
      Extraordinaria.elMismoOtraVez,
      'Otra vez ${a.nombre}',
      '${con.length} veces os habéis cruzado: $g para ti, $p para él. Ya os sabéis hasta la manera de atar el cinturón.\nEscribe un mensaje corto: «¿Y si este verano entrenamos juntos?»',
      ('Ir a su casa', (m) {
        m._con(Extraordinaria.elMismoOtraVez, a.id);
        a.nivel = min(99, a.nivel + 1.5);
        y.aprende(5);
        m.asi(Rasgo.sociabilidad, 5);
        return m._con2('Su madre te pone el plato más grande. Os contáis todos los trucos, menos uno cada uno.\n${m.parar(10, 'En casa de ${a.nombre}')}', Efecto(m).moral(6).iq(1));
      }),
      ('Contestar que os veis en la siguiente', (m) {
        m.asi(Rasgo.competitividad, 5);
        return m._con2('Pone un puño y nada más. Los dos entrenáis ese verano como si el otro estuviera mirando.', Efecto(m).cardio(1).fatiga(7).disciplina(1));
      }),
      c: ('Colgar el mensaje', (m) {
        m.asi(Rasgo.ego, 5);
        m.gestoAnte(Mirada.aficion, 2);
        m.gestoAnte(Mirada.entrenadores, -5);
        m.recordar(TipoDeHecho.desplante, quien: [m.tuId, a.id], importancia: 2, datos: {'que': 'mensaje'});
        a.nivel = min(99, a.nivel + 1);
        return m._con2('A la gente le hace gracia. A él, no: borra tu número y no falta ni un día al gimnasio.', Efecto(m).seguidores(4000));
      }),
      eco: const [13, 0, 0],
    );
  }

  RandomEvent _loHaDichoEl(Deporte d, Atleta a) => _una(
        Extraordinaria.loHaDichoEl,
        'Lo ha dicho ${a.nombre}',
        '«He peleado con todos los buenos. Con este no habría querido.» Lo dice ${a.nombre}, en un programa de madrugada, y se refiere a ti.\nTe lo mandan cuarenta personas.',
        ('Creértelo', (m) {
          m.asi(Rasgo.autoconfianza, 7);
          m.asi(Rasgo.humildad, -4);
          final String t = m.pelearPeor(1, 4, 'Creértelo');
          return m._con2('Lo ves once veces. Esa semana entrenas como si te estuvieran grabando.\n$t', Efecto(m).moral(12).seguidores(5000));
        }),
        ('Llamarle para darle las gracias', (m) {
          m.asi(Rasgo.humildad, 5);
          m.gestoAnte(Mirada.entrenadores, 5);
          m.fichaDe(d).aprende(3);
          return m._con2('Hablas tú dos minutos y él cincuenta. Al final te dice lo que haces mal, sin que se lo preguntes.', Efecto(m).iq(1).moral(3));
        }),
        c: ('Decir que no es para tanto', (m) {
          m.asi(Rasgo.humildad, 6);
          m.gestoAnte(Mirada.aficion, 5);
          m.gestoAnte(Mirada.comercial, -3);
          return m._con2('Lo dices en serio y sale en los titulares como si fuera un gesto.', Efecto(m).disciplina(1));
        }),
      );

  RandomEvent _unDeporteQueNadieVe(Deporte d) => _una(
        Extraordinaria.unDeporteQueNadieVe,
        'Veinte segundos',
        'Tu final sale en la tele. Veinte segundos, entre el tiempo y un anuncio de colchones.\n«Campeón de… de ${_que(d)}», dice el presentador, y mira a su compañera.',
        ('Invitarle a una clase', (m) {
          m.asi(Rasgo.sociabilidad, 5);
          if (m._suerte(50)) {
            m.gestoAnte(Mirada.medios, 6);
            return m._con2('Viene, y se pone el equipo del revés. Dura cuarenta segundos y lo cuenta en antena una semana entera.', Efecto(m).seguidores(12000).fatiga(3));
          }
          return m._con2('Contesta su secretaria. Que muchas gracias y que qué interesante.', Efecto(m).moral(-3));
        }),
        ('Contestarle en un vídeo', (m) {
          m.asi(Rasgo.ego, 4);
          m.gestoAnte(Mirada.medios, -5);
          m.gestoAnte(Mirada.aficion, 3);
          return m._con2('Dos minutos, sin gritar, con las orejas rotas en primer plano. Los tuyos lo comparten todos. En la tele no lo ponen.', Efecto(m).seguidores(7000));
        }),
        c: ('Apagar la tele', (m) {
          m.asi(Rasgo.profesionalidad, 5);
          final String t = m.cambiarElRitmo(4, 5, 'Veinte segundos');
          return 'Al día siguiente, en el gimnasio, sois once. Los once saben quién eres.\n$t';
        }),
      );

  RandomEvent _campeonDeQue() {
    final int dinero = _segun(6000, 0.012);
    return _una(
      Extraordinaria.campeonDeQue,
      'El campeón de la mesa cinco',
      'Cena de una marca. El presentador te hace levantar: «¡Un campeón del mundo!» La gente aplaude.\nNo lo eres. Nunca lo has sido.',
      ('Coger el micrófono y corregirle', (m) {
        m.asi(Rasgo.humildad, 7);
        m.gestoAnte(Mirada.deportiva, 6);
        m.gestoAnte(Mirada.profesional, 5);
        m.gestoAnte(Mirada.comercial, -5);
        return m._con2('«Todavía no», dices. Se ríen, creen que es una broma. En una mesa del fondo, alguien que sabe aplaude de verdad.', Efecto(m).disciplina(1));
      }),
      ('Saludar y sentarte', (m) {
        m.apuntar('Marcas', dinero);
        m.gestoAnte(Mirada.comercial, 6);
        m.asi(Rasgo.reconocimiento, 5);
        return m._con2('A los postres te ofrecen ${enDolares(dinero)} por una foto con la palabra campeón debajo. Ya está hecha.', Efecto(m).seguidores(5000));
      }),
      c: ('Irte antes del postre', (m) {
        m.asi(Rasgo.prudencia, 3);
        m.gestoAnte(Mirada.comercial, -3);
        return m._con2('En el taxi buscas tu propio nombre. Tres millones de resultados y ni un título.', Efecto(m).moral(-6).cardio(1));
      }),
      eco: const [0, 12, 0],
    );
  }

  // ── EL CUERPO Y LOS AÑOS ──────────────────────────────────────────────────

  RandomEvent _elHombro() => _una(
        Extraordinaria.elHombro,
        'Lo que sí puedes hacer',
        'Te quedan ${injuredWeeks * 2} días sin que te dejen tocar a nadie. El gimnasio sigue sonando igual sin ti.\nHay una silla junto a la pared. Alguien le ha puesto un cojín.',
        ('Sentarte en la silla', (m) {
          m.asi(Rasgo.paciencia, 6);
          m.gestoAnte(Mirada.gimnasio, 4);
          return m._con2('Ves entrenar a los demás todos los días, con un cuaderno. Empiezas a ver los golpes antes de que salgan.', Efecto(m).iq(2).moral(-3));
        }),
        ('Volver antes de tiempo', (m) {
          final int antes = m.injuredWeeks;
          m.injuredWeeks = (antes * 0.55).round();
          m.asi(Rasgo.impulsividad, 5);
          return m._con2('Te quitas la venda tú, en el baño. Vuelves ${(antes - m.injuredWeeks) * 2} días antes de lo que te dijeron.\n${m.pelearPeor(4, 9, 'Volver antes de tiempo')}', Efecto(m).propension(-3).moral(5));
        }),
        c: ('Desaparecer con los tuyos', (m) {
          m._losMios(9);
          m.asi(Rasgo.sociabilidad, 3);
          return m._con2('Llevas a alguien al colegio. Aprendes a hacer un arroz. Nadie te pregunta por el peso.', Efecto(m).moral(8).fatiga(-20).cardio(-2));
        }),
      );

  RandomEvent _yaNoLlegas() => _una(
        Extraordinaria.yaNoLlegas,
        'Medio segundo',
        'Ves venir el golpe. Sabes cuál es la respuesta. Y llegas tarde.\nEs medio segundo. El chico con el que entrenas tiene veintiún años y pide perdón.',
        ('Aprender a pelear de otra manera', (m) {
          m.asi(Rasgo.adaptabilidad, 7);
          final String t = m.cambiarElRitmo(-6, 8, 'Empezar de nuevo');
          return 'Menos pies y más paciencia. Durante meses te ganan hasta los que no te ganaban.\n$t\n${m.pelearPeor(2, 8, 'Cambiar de manera de pelear')}';
        }),
        ('Entrenar más fuerte que él', (m) {
          m.asi(Rasgo.perseverancia, 5);
          final e = Efecto(m).cardio(2).potencia(1).fatiga(15).propension(-4);
          return m._con2('Llegas una hora antes y te vas una hora después. El medio segundo sigue ahí, pero ahora está más cansado.', e);
        }),
        c: ('Elegir mejor las noches', (m) {
          m.asi(Rasgo.prudencia, 6);
          m.gestoAnte(Mirada.promotores, -3);
          return m._con2('Menos sesiones y mejor escogidas. Hay días en los que ayudas a calentar y te vas a casa.', Efecto(m).fatiga(-20).propension(3).cardio(-1));
        }),
        eco: const [9, 14, 0],
      );

  RandomEvent _sinGolpes() {
    final League l = currentLeague ?? availableLeagues.first;
    return _una(
      Extraordinaria.sinGolpes,
      'La cuenta del médico',
      'El neurólogo no te riñe. Pone tres imágenes en fila y espera a que las mires.\n«Puede seguir compitiendo. Pero que no le peguen más en la cabeza.» En el gimnasio de al lado solo hacen suelo.',
      ('Pasarte al suelo', (m) {
        m.asi(Rasgo.prudencia, 6);
        m._losMios(8);
        m.salirDeTuContrato('${m.currentFighter.name} deja la jaula por recomendación médica y competirá en grappling.');
        final String t = m.vivirDe(Deporte.sinGi);
        return 'Llevas el informe a ${l.siglas} y te sueltan el mismo día. $t';
      }),
      ('Seguir hasta que tú digas', (m) {
        m.asi(Rasgo.perseverancia, 5);
        m._losMios(-6);
        m.gestoAnte(Mirada.aficion, 3);
        m.currentFighter.chin = max(20, m.currentFighter.chin - 3);
        return m._con2('Guardas las imágenes en la guantera del coche. Tu mandíbula ya no aguanta lo que aguantaba.', Efecto(m).moral(4));
      }),
      c: ('Una última pelea, y el suelo después', (m) {
        final x = m.fichaDe(Deporte.sinGi);
        if (x.dedicas == 0) m.dedicarA(Deporte.sinGi, 1);
        m.fightsLeftOnContract = min(m.fightsLeftOnContract, 1);
        m.asi(Rasgo.responsabilidad, 4);
        return 'Lo hablas con ${l.siglas}: te queda una, y nadie pide más. Los jueves, al suelo.\nEl médico lo apunta. No dice que le parezca bien.';
      }),
      eco: const [10, 12, 0],
    );
  }

  // ── VOLVER ────────────────────────────────────────────────────────────────

  RandomEvent _elGimnasioDeAntes(FichaDeporte z) {
    final Deporte d = z.deporte;
    final League l = currentLeague!;
    final int cuesta = loQueCuestaIrte;
    final bool llega = money >= cuesta;
    return _una(
      Extraordinaria.elGimnasioDeAntes,
      'El gimnasio de antes',
      'Pasas por delante del sitio donde hacías ${_que(d)}. Las cuerdas son las mismas. Tu foto sigue en la pared, con ${z.record} escrito a mano.\nUno que no te conoce te pregunta si quieres probar un día gratis.',
      (llega ? 'Volver, y comprar tu salida (${enDolares(cuesta)})' : 'Pedir que te suelten', (m) {
        m.asi(Rasgo.ambicion, 5);
        if (!llega && !m._suerte(35)) {
          m.loTuyoCon(l.acronym).mover(-8);
          return '${l.siglas} no suelta a nadie gratis. Lo único que sacas es que ya saben que te quieres ir.';
        }
        final String sale = llega ? m.comprarTuSalida() : 'No les gusta, pero te dejan marchar.';
        if (!llega) m.salirDeTuContrato('${m.currentFighter.name} deja ${l.name}.');
        return '$sale\n${m.vivirDe(d)}';
      }),
      ('Entrenar allí los martes', (m) {
        if (m.fichaDe(d).dedicas == 0) m.dedicarA(d, 1);
        m.fichaDe(d).aprende(3);
        m.asi(Rasgo.adaptabilidad, 3);
        return m._con2('El primer martes se te cansan músculos que habías olvidado. El segundo, ya no.', Efecto(m).moral(5));
      }),
      c: ('Seguir andando', (m) {
        m.asi(Rasgo.disciplina, 4);
        m.promoterSatisfaction = min(100, m.promoterSatisfaction + 2);
        return m._con2('Dos calles más allá te das cuenta de que vas moviendo los hombros.', Efecto(m).disciplina(1));
      }),
    );
  }

  RandomEvent _enLaPercha(Deporte d) {
    final int regalo = min(3000, max(500, currentContractPurse ~/ 5));
    return _una(
      Extraordinaria.enLaPercha,
      'El hueco de la foto',
      'En la foto del club, la de ${_que(d)}, hay un hueco donde estabas tú. Alguien ha dicho que te fuiste por dinero.\nTu sitio en el vestuario lo usa un chaval que no sabe de quién era.',
      ('Ir un martes, sin avisar', (m) {
        m.fichaDe(d).aprende(3);
        m.asi(Rasgo.lealtad, 5);
        m.gestoAnte(Mirada.gimnasio, 4);
        return m._con2('Media hora de silencio y luego uno te agarra, y otro, y otro. Al irte, la foto sigue teniendo el hueco. La puerta te la aguantan.', Efecto(m).fatiga(8).moral(5));
      }),
      ('Dejar que hablen', (m) {
        m.asi(Rasgo.autoconfianza, 4);
        m.pesarCadaMes(-1, 5, 'El hueco de la foto');
        return m._con2('No contestas a nadie. Durante unos meses te acuerdas de vez en cuando, y siempre de noche.', Efecto(m).disciplina(1));
      }),
      c: ('Pagarles una sala nueva (${enDolares(regalo)})', (m) {
        final int pago = min(regalo, max(0, m.money));
        m.apuntar('Gastos', -pago);
        m.asi(Rasgo.generosidad, 6);
        m._ayudas(m.tuId, 'tatami');
        return m._con2('Mandas ${enDolares(pago)} sin poner tu nombre. Se sabe el mismo día.\nUnos dicen que qué detalle. Otros, que claro, que ahora puedes.', Efecto(m).moral(4));
      }),
    );
  }

  RandomEvent _unaMasDeBlanco(Deporte d, OrgDeporte o) => _una(
        Extraordinaria.unaMasDeBlanco,
        'Una más',
        'Quien te enseñó ${_que(d)} está enfermo. No lo dice así: dice que este año no va a abrir en septiembre.\n«Me gustaría verte competir una vez más. Donde sea. En el pueblo.»',
        ('Prometérselo', (m) {
          final x = m.fichaDe(d);
          if (x.dedicas == 0) m.dedicarA(d, 1);
          m.queTeLlamen(o);
          m.asi(Rasgo.lealtad, 7);
          return 'Sacas la bolsa del altillo. Huele a otra vida, y te queda pequeño.\nEl ${o.nombre} te guarda un sitio: está en la app Deportes.';
        }),
        ('Decirle que ya no eres ese', (m) {
          m.asi(Rasgo.profesionalidad, 3);
          m.pesarCadaMes(-1, 8, 'Lo que le dijiste');
          return m._con2('«Ya lo sé», dice. «Por eso te lo pedía.»', Efecto(m).moral(-6));
        }),
        c: ('Llevarle a tu próxima pelea', (m) {
          m.asi(Rasgo.generosidad, 4);
          m._ayudas(m.tuId, 'maestro');
          return m._con2('Le guardas la primera silla. No entiende bien las reglas, pero te mira los pies.', Efecto(m).moral(7).disciplina(1));
        }),
        eco: const [7, 6, 0],
      );

  RandomEvent _dondeNacio(Deporte d, (String, String) sitio) {
    final int cuesta = min(9000, _cifra(money * 0.4));
    return _una(
      Extraordinaria.dondeNacio,
      'Donde nació',
      'Hay una sala en ${sitio.$1} donde empezó casi todo lo que sabes de ${_que(d)}. No tiene web. Se va, se saluda y se espera a que alguien te mire.\nTres meses. ${enDolares(cuesta)}, durmiendo en el suelo.',
      ('Ir a ${sitio.$1}', (m) {
        m.apuntar('Viajes', -cuesta);
        m.fichaDe(d).aprende(9);
        m._losMios(-5);
        m.asi(Rasgo.humildad, 6);
        return m._con2('Las dos primeras semanas nadie te habla. La tercera, uno te corrige el pie con el suyo.\n${m.parar(45, 'En ${sitio.$1}', lejos: true)}', Efecto(m).iq(2).fatiga(10));
      }),
      ('Quedarte y seguir compitiendo', (m) {
        m.asi(Rasgo.ambicion, 3);
        return m._con2('Guardas el dinero y la curiosidad. En el gimnasio cuelgas una foto de aquella sala.', Efecto(m).moral(2).cardio(1));
      }),
      c: ('Pagar para que venga uno de allí (${enDolares(cuesta ~/ 2)})', (m) {
        m.apuntar('Viajes', -(cuesta ~/ 2));
        m.fichaDe(d).aprende(4);
        m.gestoAnte(Mirada.gimnasio, 4);
        return m._con2('Viene un hombre pequeño que no habla tu idioma. Le ganas en fuerza y no le mueves del sitio.\nSe queda dos semanas, y el gimnasio entero aprende algo.', Efecto(m).fatiga(6));
      }),
      eco: const [11, 0, 0],
    );
  }

  // ── LO MÁS ALTO ───────────────────────────────────────────────────────────

  RandomEvent _dosVecesElMejor() {
    final int dinero = _segun(40000, 0.05);
    return _una(
      Extraordinaria.dosVecesElMejor,
      'La palabra que empieza por hache',
      'Has mandado en dos deportes distintos y ya no hay con quién compararte. Una productora quiere un documental. Un programa abre con tu cara y una pregunta: ¿el mejor de la historia?\nTe piden una frase para la portada.',
      ('«Sí. Yo.»', (m) {
        m.apuntar('Marcas', dinero);
        m.asi(Rasgo.ego, 7);
        m.gestoAnte(Mirada.comercial, 9);
        m.gestoAnte(Mirada.historia, -3);
        m.pesarCadaMes(-1, 10, 'La portada');
        return m._con2('Dos palabras. ${enDolares(dinero)}. Medio mundo te da la razón y el otro medio quiere verte perder.', Efecto(m).seguidores(60000));
      }),
      ('Dar los nombres de quienes te enseñaron', (m) {
        m.asi(Rasgo.humildad, 7);
        m.gestoAnte(Mirada.entrenadores, 9);
        m.gestoAnte(Mirada.historia, 7);
        m.gestoAnte(Mirada.gimnasio, 5);
        return m._con2('Son nueve nombres y ocupan toda la portada. A uno de ellos no le habías visto en quince años; llama esa noche.', Efecto(m).moral(8));
      }),
      c: ('Contestar que te falta un tercero', (m) {
        final libres = [for (final d in Deporte.values) if (d != Deporte.universitaria && m.fichaDe(d).total == 0 && d != m.deportePrincipal) d]..sort((a, b) => m.aptitudPara(b).compareTo(m.aptitudPara(a)));
        m.asi(Rasgo.ambicion, 7);
        if (libres.isEmpty) return m._con2('Lo dices en broma. Luego te das cuenta de que ya no queda ninguno.', Efecto(m).moral(6));
        final d = libres.first;
        if (m.viveDeOtroDeporte || m.cuantoDedicas < 3) m.dedicarA(d, 1);
        return m._con2('Se ríen todos menos tú. El lunes te apuntas a ${m._que(d)}, con los que empiezan.', Efecto(m).moral(6).seguidores(15000));
      }),
      eco: const [14, 0, 0],
    );
  }

  // ── EL CHAVAL DEL FONDO ───────────────────────────────────────────────────

  Fighter? _unChaval(Random r) {
    final usados = {currentFighter.name, ...companeros, ?ahijado};
    bool vale(Fighter f, bool deCasa) => f.age <= 21 && f.wins + f.losses <= 8 && f.potentialCap >= 74 && f.rank > 8 && !usados.contains(f.name) && (!deCasa || paisDe(f) == paisDelJugador);
    for (final deCasa in [true, false]) {
      final l = [for (final f in mundo) if (vale(f, deCasa)) f];
      if (l.isNotEmpty) return l[r.nextInt(l.length)];
    }
    return null;
  }

  RandomEvent? _elDelFondo(Random r) {
    if (ahijado != null || fuera != null) return null;
    if (!isRetired && !entrenando && !puedeApadrinar(currentFighter) && currentFighter.age < 29) return null;
    if (sumaDeTusPilares < 22) return null;
    final Fighter? f = _unChaval(r);
    if (f == null) return null;
    final int id = idDe(f);
    // Quien mucho ha hecho abre más puertas.
    final int peso = (sumaDeTusPilares / 22).round().clamp(1, 4);
    return _una(
      Extraordinaria.elDelFondo,
      'El del fondo',
      'Un torneo pequeño, un sábado por la mañana. Al fondo hay uno que pierde los dos combates y no da un paso atrás en ninguno.\nSe llama ${f.name}, tiene ${f.age} años y ha venido en autobús.',
      ('Dejarle tu número', (m) {
        m._con(Extraordinaria.elDelFondo, id);
        m.asi(Rasgo.generosidad, 6);
        m._ayudas(id, 'descubrir');
        f.potentialCap = min(94, f.potentialCap + peso * 2);
        for (int i = 0; i < peso + 1; i++) {
          f.moverUnaHabilidad(f.subSkills.keys.toList(), 1, m.azarDeHistorias);
        }
        m.ahijado = f.name;
        final String entra = m.entrenando ? '\n${m.ficharParaElEstablo(f)}' : '';
        return 'Lo mira como si fuera un billete. Llama el lunes a las siete de la mañana.\nDesde hoy va contigo: es tu ahijado.$entra';
      }),
      ('Hablar con su entrenador', (m) {
        m._con(Extraordinaria.elDelFondo, id);
        m._ayudas(id, 'descubrir');
        m.gestoAnte(Mirada.entrenadores, 5);
        f.potentialCap = min(94, f.potentialCap + peso);
        return 'Le dices las dos cosas que has visto. El hombre las apunta en la mano.\nEl chico no se entera de quién eras hasta que ya te has ido.';
      }),
      c: ('Aplaudirle y marcharte', (m) {
        m._con(Extraordinaria.elDelFondo, id);
        f.morale = min(100, f.morale + 15);
        m.gestoAnte(Mirada.aficion, 2);
        return 'Aplaudes tú y media grada se gira. Él también.\nEn el coche te preguntas cuántos como él has visto sin mirarlos.';
      }),
      eco: [15, 30, 34],
    );
  }

  // ── LO QUE VUELVE ─────────────────────────────────────────────────────────

  RandomEvent? ecoDe(Extraordinaria x, int via, Random r) {
    final Deporte? d = deportePrincipal;
    final f = currentFighter;
    void otra(int meses) => _p['eco.${x.name}'] = mesDeHoy + meses;
    if (x == Extraordinaria.elDelFondo) return _ecoDelChaval(via, otra);
    if (!peleasTu) return null;
    if (injuredWeeks > 0 || estasFuera) {
      otra(2);
      return null;
    }
    switch (x) {
      case Extraordinaria.laResidencia:
        if (d == null) return null;
        return via == 0
            ? _vuelve(
                'La cama de al lado',
                'Tu compañero de habitación ha hecho la maleta esta mañana. Lo deja. Ha doblado el chándal y lo ha puesto encima de tu cama, por si te vale.\nEse chico era mejor que tú.',
                ('Quedarte otro año', (m) {
                  m._losMios(-4);
                  m.asi(Rasgo.perseverancia, 5);
                  return 'Por la noche hay un silencio nuevo en la habitación. Te levantas antes que el despertador.\n${m.cambiarElRitmo(9, 12, 'Otro año en el centro')}';
                }),
                ('Volver a casa', (m) {
                  m.dejarDeNotar('El centro de alto rendimiento');
                  m._losMios(12);
                  return m._con2('En el autobús os sentáis juntos. Tu cama de siempre se te ha quedado corta.\nLo que aprendías de más allí, se acabó.', Efecto(m).moral(10).fatiga(-10));
                }))
            : _vuelve(
                'Quien durmió en tu cama',
                'El que se quedó con tu cama en el centro acaba de ganar el nacional júnior. En la entrevista da las gracias «al que dijo que no».\nLo ves en el bar del club, con tu maestro al lado.',
                ('Pedirle a tu maestro el doble de horas', (m) {
                  m.asi(Rasgo.competitividad, 5);
                  return m._con2('Apaga la tele y coge las llaves. Esa misma noche.\n${m.cambiarElRitmo(8, 7, 'El doble de horas')}', Efecto(m).fatiga(12));
                }),
                ('Mandarle la enhorabuena', (m) {
                  m.asi(Rasgo.humildad, 4);
                  return m._con2('Contesta al minuto: «El colchón es malísimo».', Efecto(m).moral(6));
                }));
      case Extraordinaria.laMatricula:
        return via == 1
            ? _vuelve(
                'La pregunta de la cena',
                'Alguien lo pregunta con la boca llena, sin mala intención: «¿Y cuando esto se acabe, qué?»\nTodo el mundo mira su plato.',
                ('Decir que no se va a acabar', (m) {
                  m.asi(Rasgo.autoconfianza, 5);
                  return m._con2('Se ríen. Tú también, un segundo más tarde que ellos.', Efecto(m).moral(4).disciplina(1));
                }),
                ('Apuntarte a un curso', (m) {
                  m._losMios(5);
                  m.asi(Rasgo.prudencia, 5);
                  return 'Los jueves, de siete a nueve. Es de contabilidad y te gusta más de lo que vas a reconocer.\n${m.cambiarElRitmo(-3, 9, 'Los jueves de contabilidad')}';
                }))
            : _vuelve(
                'Un papel enmarcado',
                'Has aprobado la última. El título llega por correo, en un tubo, con tu nombre mal escrito y luego corregido.\nTe ofrecen media jornada en algo que no tiene nada que ver con pegar a nadie.',
                ('Coger la media jornada', (m) {
                  m.pagarCadaMes('La media jornada', 950, 24);
                  m.asi(Rasgo.responsabilidad, 5);
                  return '${enDolares(950)} al mes durante dos años. Llegas al gimnasio con los zapatos puestos.\n${m.cambiarElRitmo(-6, 24, 'La media jornada')}';
                }),
                ('Colgarlo en el gimnasio', (m) {
                  m._losMios(6);
                  m.gestoAnte(Mirada.comercial, 3);
                  return m._con2('Entre el cartel de una velada y el extintor. En casa piden una foto de la pared entera.', Efecto(m).moral(9));
                }));
      case Extraordinaria.plazaFija:
        return _vuelve(
            'Turno de noche',
            'Tu jefe de turno te lo dice bajito: hay un puesto fijo de día, para toda la vida, si dejas de faltar por los torneos.\nEn la pared del parque hay una foto tuya con una medalla.',
            ('Coger el puesto de día', (m) {
              m.dejarDePagar('Los bomberos');
              m.pagarCadaMes('Los bomberos', 1900, 48);
              m._losMios(6);
              return 'Cuatro años a ${enDolares(1900)} al mes. Entrenas cuando puedes, y puedes menos.\n${m.cambiarElRitmo(-14, 24, 'El puesto de día')}';
            }),
            ('Seguir de noche', (m) {
              m.asi(Rasgo.perseverancia, 4);
              return m._con2('Se encoge de hombros. En la siguiente salida te guarda el sitio de la ventanilla.', Efecto(m).fatiga(8).moral(4));
            }),
            c: ('Devolver el casco', (m) {
              m.dejarDePagar('Los bomberos');
              m.dejarDeNotar('Los turnos de noche');
              return m._con2('Lo dejas encima de la mesa. Ya no cobras, y ya duermes.\n${m.cambiarElRitmo(8, 10, 'Otra vez a tiempo completo')}', Efecto(m).fatiga(-15));
            }));
      case Extraordinaria.otroHimno:
        return _vuelve(
            'Los dos himnos',
            'Primera vez que compites con ${paisDelJugador} en el pecho. Suena el himno nuevo, y en la grada hay gente de antes, con la bandera de antes.\nUno grita tu nombre. No sabes si es bueno o malo.',
            ('Cantarlo', (m) {
              m.gestoAnte(Mirada.aficion, 2);
              m.asi(Rasgo.adaptabilidad, 6);
              m._losMios(-2);
              return m._con2('Te lo has aprendido en el autobús. Se nota en la tercera línea.', Efecto(m).moral(6).seguidores(2000));
            }),
            ('Mirar al suelo', (m) {
              m.asi(Rasgo.humildad, 3);
              m.gestoAnte(Mirada.comercial, -3);
              return m._con2('Te quedas con la vista en las zapatillas hasta que se acaba. Los unos y los otros te lo van a preguntar.', Efecto(m).disciplina(1).moral(-3));
            }),
            c: ('Ir a la grada después', (m) {
              m._losMios(6);
              m.gestoAnte(Mirada.aficion, 5);
              return m._con2('El que gritaba es el de la panadería de tu calle. Ha venido en coche, once horas.', Efecto(m).moral(9).fatiga(4));
            }));
      case Extraordinaria.contratoConFecha:
        final bool medalla = [for (final y in deportesTocados) ...y.titulos].any((t) => t.juegos && mesDeHoy - t.desde <= 6);
        if (d == null || trabaParaDejarTuDeporte != null || (via == 2 && _p['esperan'] == 0 && !medalla)) return null;
        final League? l = _quienTeQuiere();
        if (l == null) return null;
        final int prima = _cifra(max(5000, l.basePurse * (medalla ? 3.2 : 0.8)));
        return _vuelve(
            medalla ? 'El precio de una medalla' : 'Otra vez el del bolígrafo',
            medalla
                ? 'El que te dijo que valdrías la mitad llama el mismo lunes. ${l.name}: ${enDolares(prima)} por firmar.\nTienes la medalla en la mesilla. Pesa más de noche.'
                : 'Los Juegos se acabaron y no trajiste nada. ${l.name} vuelve a llamar: ${enDolares(prima)} por firmar.\nNo menciona la otra cifra. Los dos os acordáis.',
            ('Firmar', (m) {
              m.apuntar('Bolsas', prima);
              m.pasarAVivirDe(null);
              m.firmarCon(l, peleas: 3, bolsa: max(1000, l.basePurse * (medalla ? 2 : 1)));
              m.universo.sinPeleaHasta = m.currentAbsWeek + 45;
              return 'Cobras ${enDolares(prima)}. Te dan unas guantillas de tu talla y una fecha que todavía no es fecha.\nTienes tres meses para aprender a que te peguen.';
            }),
            ('Seguir en lo tuyo', (m) {
              m.asi(Rasgo.lealtad, 6);
              m.gestoAnte(Mirada.entrenadores, 5);
              return m._con2('Le das las gracias y cuelgas tú primero. Es la primera vez que cuelgas tú primero.', Efecto(m).moral(6).disciplina(1));
            }));
      case Extraordinaria.elSparringDelOtro:
        final Atleta? a = mundoDeDeportes.porId(_quien(x));
        if (a == null || d == null) return null;
        if (via == 2 && _p['lesionado'] == 1) {
          return _vuelve(
              'La rodilla de ${a.nombre}',
              'Ha vuelto a entrenar, con una rodillera que se oye al andar. Te ha visto en la puerta y no se ha dado la vuelta.\nEn la lista de este año, el que va eres tú.',
              ('Ir a hablar con él', (m) {
                m.asi(Rasgo.responsabilidad, 6);
                m.gestoAnte(Mirada.entrenadores, 6);
                return m._con2('«Ya sé que no fue queriendo», dice. «Lo que no sé es si tú lo sabes.»', Efecto(m).moral(4));
              }),
              ('Entrar por la otra puerta', (m) {
                m.pesarCadaMes(-1, 9, 'La rodilla del otro');
                return m._con2('Hay otra puerta, la del almacén. La usas una semana, y luego un mes.', Efecto(m).disciplina(-1));
              }));
        }
        return _vuelve(
            'Una llamada desde el pabellón',
            via == 0
                ? '${a.nombre} acaba de ganar el combate para el que le preparaste. Lo primero que hace es llamarte: se oye la megafonía.\n«Ha hecho justo lo que hacías tú.»'
                : '${a.nombre} cuenta en una entrevista quién le tiró más veces este año. No dice tu nombre, dice «un compañero».\nTodo el mundo sabe quién es.',
            ('Pedirle el mismo favor', (m) {
              m.fichaDe(d).aprende(5);
              return m._con2('Viene quince días. Hace de tu próximo rival, y lo hace demasiado bien.', Efecto(m).fatiga(10).iq(1));
            }),
            ('Decirle que el año que viene vas tú', (m) {
              m.asi(Rasgo.competitividad, 5);
              return m._con2('Se ríe. Luego deja de reírse.', Efecto(m).moral(7).disciplina(1));
            }));
      case Extraordinaria.noBajarse:
        return _vuelve(
            'El plazo previsto',
            'Llega un sobre de la federación. Han mirado el vídeo: el punto era tuyo.\n«No obstante, el resultado es definitivo.» Adjuntan un cheque con lo que pagaste.',
            ('Enmarcar la carta', (m) {
              m.apuntar('Otros', 400);
              m.gestoAnte(Mirada.deportiva, 4);
              return m._con2('La cuelgas al lado de la plata. El que viene a casa lee primero la carta.', Efecto(m).moral(7));
            }),
            ('Mandársela al que ganó', (m) {
              m.apuntar('Otros', 400);
              m.asi(Rasgo.ego, 4);
              m.gestoAnte(Mirada.profesional, -3);
              return m._con2('No contesta. En la siguiente concentración se sienta en tu mesa, en silencio, y te pasa el pan.', Efecto(m).disciplina(1).moral(3));
            }));
      case Extraordinaria.elMesDespues:
        return via == 0
            ? _vuelve(
                'Ya no llaman',
                'El teléfono ha dejado de sonar un martes. No hubo ningún aviso.\nEn el gimnasio hay un chico nuevo que te pregunta a qué te dedicas.',
                ('Empezar de cero esa tarde', (m) {
                  m.dejarDeNotar('Los platós');
                  m.asi(Rasgo.disciplina, 6);
                  return m._con2('Te pones al final de la fila y nadie te adelanta. A la media hora ya no te acuerdas de los focos.\n${m.cambiarElRitmo(6, 6, 'Al final de la fila')}', Efecto(m).fatiga(10));
                }),
                ('Llamar tú a los de la tele', (m) {
                  final int d = m._segun(3000, 0.006);
                  m.apuntar('Marcas', d);
                  m.asi(Rasgo.reconocimiento, 4);
                  return m._con2('Te hacen un hueco en un concurso. ${enDolares(d)} por caerte a una piscina.', Efecto(m).seguidores(8000).moral(-4));
                }))
            : _vuelve(
                'El colegio de tu barrio',
                'La directora no se ha olvidado. Te manda un dibujo de una clase entera: sales tú, con una medalla más grande que la cabeza.\n«El otro día nos dijo que otro día.»',
                ('Ir mañana', (m) {
                  m._ayudas(m.tuId, 'colegio');
                  m.asi(Rasgo.generosidad, 5);
                  return m._con2('Pasa por cuarenta y dos manos pequeñas. Vuelve pegajosa.', Efecto(m).moral(9));
                }),
                ('Mandarles una foto firmada', (m) {
                  m.gestoAnte(Mirada.aficion, -3);
                  return m._con2('La clavan en el corcho. Se cae a la semana.', Efecto(m).disciplina(1));
                }));
      case Extraordinaria.otroEscudo:
        if (d == null) return null;
        return _vuelve(
            'El escudo viejo',
            'Tu antiguo maestro está en la grada, en la esquina contraria. Ha venido con el que te toca en la primera ronda del próximo torneo.\nLleva la misma chaqueta que el día en que te cosió el escudo.',
            ('Ir a saludarle', (m) {
              m.gestoAnte(Mirada.gimnasio, 5);
              m.asi(Rasgo.lealtad, 4);
              return m._con2('«Llevas las manos bajas», dice. Es lo único que dice. Tenía razón.', Efecto(m).iq(1).moral(3));
            }),
            ('No mirar a esa esquina', (m) {
              m.asi(Rasgo.competitividad, 4);
              return m._con2('No miras. Le oyes igual: conoce tu nombre mejor que nadie.', Efecto(m).moral(-5).disciplina(1));
            }),
            c: ('Descoserte el nuevo', (m) {
              m.dejarDePagar('El escudo de la academia');
              m.elegirMaestro(d, 1);
              m.gestoAnte(Mirada.gimnasio, 9);
              m.gestoAnte(Mirada.comercial, -6);
              return m._con2('Llamas a la academia y renuncias a lo que quedaba. Al día siguiente, en el club, hay aguja e hilo encima de la mesa.', Efecto(m).moral(9));
            }));
      case Extraordinaria.cinturonSinDueno:
        if (d == null || scheduledFight != null) return null;
        final Atleta? a = mundoDeDeportes.porId(_quien(x));
        final OrgDeporte? o = a == null ? null : orgDeDeporte(a.org);
        if (a == null || o == null || o.deporte != d || losDeportes.abiertas.any((s) => s.org == o.clave) || trabaPara(o) != null) return null;
        return _vuelve(
            'El de verdad',
            '${a.nombre} ha vuelto. Le han preguntado con quién quiere pelear y ha dicho: «Con el que no quiso el cinturón de plástico».\nEres tú.',
            ('Que manden el contrato', (m) {
              m.queTeLlamen(o, contra: a.id);
              return m._con2('Está en la app Deportes. Esta vez nadie le pone comillas a nada.', Efecto(m).moral(8));
            }),
            ('Decirle que ahora no estás listo', (m) {
              m.asi(Rasgo.prudencia, 5);
              m.gestoAnte(Mirada.deportiva, -5);
              return m._con2('Es verdad, y nadie se lo cree. Pelea con otro.', Efecto(m).moral(-6).fatiga(-8));
            }));
      case Extraordinaria.cobrarLaMitad:
        if (via == 2) {
          final bool vale = _suerte(50);
          final int dinero = vale ? _segun(18000, 0.02) : 300;
          return _vuelve(
              vale ? 'El diez por ciento' : 'Dos focos y una lona',
              vale
                  ? 'Alguien ha comprado aquella organización que no llegaba a fin de mes. Tu diez por ciento vale ${enDolares(dinero)}.\nEl antiguo jefe llora en la firma. Tú también, un poco.'
                  : 'Han cerrado. Tu diez por ciento llega en una furgoneta: dos focos y una lona.\nPor los focos te dan ${enDolares(dinero)}.',
              ('Cobrarlo', (m) {
                m.apuntar('Otros', dinero);
                return m._con2('Firmas donde te dicen. ${enDolares(dinero)}.', Efecto(m).moral(vale ? 10 : 2));
              }),
              ('Dárselo a los que trabajaban allí', (m) {
                m.asi(Rasgo.generosidad, 7);
                m.gestoAnte(Mirada.promotores, 6);
                m._ayudas(m.tuId, 'trabajadores');
                return m._con2('El de la puerta te devuelve la foto que le hiciste, enmarcada.', Efecto(m).moral(8));
              }));
        }
        final bool bien = _suerte(60);
        final c = _mio?.contrato;
        final int extra = _cifra((c?.bolsa ?? 1500) * 1.6);
        return _vuelve(
            bien ? 'Sin lona en las sillas' : 'Un cartel en la puerta',
            bien
                ? 'Han quitado la lona de las sillas de atrás: hay gente. El jefe te llama al despacho y pone un sobre encima de la mesa. ${enDolares(extra)}.\n«Lo que te debía. Y un poco más.»'
                : 'En la puerta hay un cartel escrito a mano. Han cerrado, y lo que quedaba de tu contrato vale lo mismo que el cartel.\nEl jefe está dentro, a oscuras, doblando camisetas.',
            (bien ? 'Coger el sobre' : 'Ayudarle a doblar', (m) {
              if (bien) {
                m.apuntar('Bolsas', extra);
                return m._con2('Son ${enDolares(extra)}, en billetes pequeños.', Efecto(m).moral(6));
              }
              m._mio?.contrato = null;
              m.asi(Rasgo.lealtad, 5);
              m.gestoAnte(Mirada.promotores, 6);
              return m._con2('Ciento cuarenta camisetas con tu cara. Quedas libre.', Efecto(m).moral(2));
            }),
            (bien ? 'Decirle que lo meta en el cartel' : 'Coger lo tuyo e irte', (m) {
              if (bien) {
                m.asi(Rasgo.generosidad, 5);
                m.gestoAnte(Mirada.promotores, 9);
                return m._con2('Con eso ponen luces nuevas. La noche siguiente sales el último, y te presentan el primero.', Efecto(m).seguidores(4000).moral(5));
              }
              m._mio?.contrato = null;
              return m._con2('Unas vendas y un póster. No se despide. Quedas libre.', Efecto(m).disciplina(1).moral(-3));
            }));
      case Extraordinaria.unaSemanaCon:
        final Atleta? a = mundoDeDeportes.porId(_quien(x));
        if (a == null) return null;
        a.enLaJaula = true;
        return _vuelve(
            'El papel de la zapatilla',
            '${a.nombre} ha debutado en la jaula. Le llevaron contra la reja y se levantó. Le preguntan dónde aprendió eso.\nSaca un papel de la zapatilla. Es tu letra.',
            ('Invitarle otra semana', (m) {
              m.gestoAnte(Mirada.entrenadores, 6);
              m.fichaDe(a.deporte).aprende(4);
              return m._con2('Esta vez viene con libreta. Y esta vez también te enseña él.', Efecto(m).fatiga(7).moral(5));
            }),
            ('Guardar el recorte', (m) {
              m.gestoAnte(Mirada.historia, 3);
              return m._con2('Lo pegas por dentro de la taquilla, donde solo lo ves tú.', Efecto(m).moral(7));
            }));
      case Extraordinaria.elMismoOtraVez:
        final Atleta? a = mundoDeDeportes.porId(_quien(x));
        if (a == null) return null;
        return _vuelve(
            'El truco que faltaba',
            '${a.nombre} te gana en un entrenamiento abierto con algo que no te enseñó aquel verano. Se queda mirándote, esperando a que te rías.\nTú también tenías uno guardado.',
            ('Enseñarle el tuyo', (m) {
              a.nivel = min(99, a.nivel + 1);
              m.asi(Rasgo.generosidad, 5);
              m.gestoAnte(Mirada.entrenadores, 4);
              return m._con2('«Lo sabía», dice. Y te enseña el suyo dos veces, despacio.', Efecto(m).iq(1).moral(6));
            }),
            ('Guardártelo para el día que cuente', (m) {
              m.asi(Rasgo.competitividad, 6);
              if (d != null) m.fichaDe(d).aprende(2);
              return m._con2('Os reís los dos. Los dos sabéis de qué.', Efecto(m).disciplina(1));
            }));
      case Extraordinaria.yaNoLlegas:
        if (via == 0) {
          return _vuelve(
              'Un paso antes',
              'El chico de veintiún años tira la mano y tú ya no estás ahí. No has ido más rápido: has salido antes.\nPide que se lo repitas.',
              ('Repetírselo', (m) {
                m.gestoAnte(Mirada.gimnasio, 6);
                m._ayudas(m.tuId, 'joven');
                return m._con2('Se lo enseñas diez veces. A la undécima te da él, y te alegras de verdad.', Efecto(m).iq(3).moral(6));
              }),
              ('Decirle que lo descubra', (m) {
                m.asi(Rasgo.competitividad, 4);
                return m._con2('Tardará doce años, como tú. ${m.moverTecho(1, 'Aprendiste a pelear de otra manera')}', Efecto(m).iq(3));
              }));
        }
        return _vuelve(
            'La hora de más',
            'La rodilla, el codo y algo en la espalda que no tiene nombre. La hora de antes y la hora de después han hecho su trabajo.\nTu entrenador ha escondido las llaves del gimnasio.',
            ('Pedírselas', (m) {
              return m._con2('Te las da sin mirarte. Esa noche oyes la espalda.', Efecto(m).cardio(1).lesion(6));
            }),
            ('Irte a casa a tu hora', (m) {
              m.asi(Rasgo.prudencia, 6);
              m._losMios(4);
              return m._con2('Llegas y todavía están cenando. Habían dejado de poner tu plato.', Efecto(m).fatiga(-18).propension(2));
            }));
      case Extraordinaria.sinGolpes:
        if (via == 0) {
          if (d == null) return null;
          return _vuelve(
              '${f.age} años',
              'En el suelo te ganan críos que no habían nacido cuando debutaste. Pero te duele la cabeza la mitad que antes, y duermes.\nLa jaula sigue saliendo en la tele del vestuario.',
              ('Cambiar de canal', (m) {
                m.fichaDe(d).aprende(6);
                return m._con2('Ponen un documental de pulpos. Todos los del vestuario se quedan a verlo.', Efecto(m).moral(8));
              }),
              ('Verla hasta el final', (m) {
                m.pesarCadaMes(-1, 6, 'La tele del vestuario');
                return m._con2('Sabes lo que tenía que haber hecho el que ha perdido. Lo dices en alto y nadie contesta.', Efecto(m).iq(1));
              }));
        }
        return _vuelve(
            'Las llaves en el congelador',
            'Has encontrado las llaves de casa en el congelador. Lo cuentas riéndote.\nEn casa nadie se ríe.',
            ('Volver al neurólogo', (m) {
              m._losMios(8);
              m.asi(Rasgo.prudencia, 5);
              return m._con2('Pone cuatro imágenes en fila. Antes eran tres.\n${m.parar(30, 'Pruebas médicas')}', Efecto(m).moral(-6).fatiga(-20));
            }),
            ('Decir que fue el cansancio', (m) {
              m._losMios(-7);
              m.currentFighter.chin = max(20, m.currentFighter.chin - 2);
              return m._con2('Alguien ha puesto un cuenco para las llaves en la entrada. Grande.', Efecto(m).disciplina(1));
            }));
      case Extraordinaria.unaMasDeBlanco:
        final y = deportesTocados.where((z) => z.combates.isNotEmpty && disciplina(z.deporte).formato == Formato.torneo && mesDeHoy - z.combates.last.cuando <= 8).firstOrNull;
        if (via == 0 && y != null) {
          return _vuelve(
              'La silla plegable',
              'Vino a verte, con una silla plegable y una manta. No dijo nada de los combates. Dijo que habías saludado bien.\nHoy su hija te ha traído la silla.',
              ('Llevarla al club', (m) {
                m.gestoAnte(Mirada.gimnasio, 7);
                m.recordar(TipoDeHecho.respeto, quien: [m.tuId], importancia: 4, datos: {'que': 'maestro'});
                return m._con2('La ponen junto a la puerta. Nadie se sienta en ella, y nadie lo ha prohibido.', Efecto(m).moral(4));
              }),
              ('Ponerla en tu esquina', (m) {
                m.asi(Rasgo.lealtad, 6);
                return m._con2('Vacía, al lado del cubo. El árbitro pregunta si sobra. Dices que no.', Efecto(m).moral(6).disciplina(1));
              }));
        }
        return _vuelve(
            'Septiembre',
            'Es septiembre y la persiana sigue bajada. Hay flores en el suelo, y un cinturón blanco atado al pomo.\n${via == 0 ? 'Le habías dicho que sí, y no hubo un sábado.' : 'Tú habías dicho que ya no eras ese.'}',
            ('Atar el tuyo al lado', (m) {
              m.gestoAnte(Mirada.gimnasio, 5);
              m.dejarDePesar('Lo que le dijiste');
              return m._con2('Por la noche hay treinta. Parecen una cortina.', Efecto(m).moral(-4));
            }),
            ('Subir la persiana y dar tú la clase', (m) {
              m._ayudas(m.tuId, 'maestro');
              m.asi(Rasgo.generosidad, 7);
              m.dejarDePesar('Lo que le dijiste');
              return m._con2('Vienen todos. No sabes por dónde empezar, y empiezas por donde empezaba él.', Efecto(m).fatiga(8).moral(5));
            }));
      case Extraordinaria.dondeNacio:
        if (d == null) return null;
        return _vuelve(
            'Un sobre con sellos raros',
            'Te escriben de aquella sala. Dentro hay una foto: tú, de espaldas, en la tercera fila. Detrás pone algo que no sabes leer.\nEn la tienda de la esquina te lo traducen: «Mejora».',
            ('Colgarla donde entrenas', (m) {
              m.fichaDe(d).aprende(3);
              return m._con2('Es la mejor crítica que te han hecho nunca.', Efecto(m).moral(8).disciplina(1));
            }),
            ('Mandarles dinero para el tejado', (m) {
              final int n = min(1500, max(0, m.money));
              m.apuntar('Gastos', -n);
              m._ayudas(m.tuId, 'sala');
              m.asi(Rasgo.generosidad, 5);
              return m._con2('Mandas ${enDolares(n)}. A los dos meses llega otra foto, del tejado. Sales en ella: han puesto tu nombre en una teja.', Efecto(m).moral(6));
            }));
      case Extraordinaria.campeonDeQue:
        if (f.titleWins > 0) return null;
        return _vuelve(
            'La palabra pequeña',
            'Un periodista ha encontrado aquella foto con la palabra campeón debajo, y ha escrito a tres federaciones para preguntar de qué.\nLas tres han contestado lo mismo.',
            ('Reconocerlo', (m) {
              m.gestoAnte(Mirada.medios, 5);
              m.gestoAnte(Mirada.comercial, -6);
              m.asi(Rasgo.humildad, 6);
              return m._con2('«No lo soy. Y no lo dije.» Es verdad, y a la vez no lo es.', Efecto(m).seguidores(-6000).disciplina(1));
            }),
            ('Echarle la culpa a la marca', (m) {
              m.gestoAnte(Mirada.comercial, -9);
              m.gestoAnte(Mirada.profesional, -5);
              return m._con2('La marca contesta con el recibo, y en el recibo está tu firma.', Efecto(m).moral(-6));
            }));
      case Extraordinaria.dosVecesElMejor:
        return _vuelve(
            'Dos palabras',
            'La portada con «Sí. Yo.» ha vuelto: la usan cada vez que haces un mal entrenamiento. Hay camisetas. Hay una que está bien hecha.\nUn chaval te pide que se la firmes.',
            ('Firmársela', (m) {
              m.gestoAnte(Mirada.aficion, 7);
              m.dejarDePesar('La portada');
              return m._con2('Escribes debajo: «Eso dicen». Al día siguiente hay una camiseta nueva.', Efecto(m).moral(7).seguidores(9000));
            }),
            ('Decir que fue otra época', (m) {
              m.gestoAnte(Mirada.historia, 5);
              m.dejarDePesar('La portada');
              m.asi(Rasgo.humildad, 5);
              return m._con2('El chaval se la guarda sin firma. En casa cuenta que eras más bajo.', Efecto(m).disciplina(1));
            }));
      default:
        return null;
    }
  }

  RandomEvent? _ecoDelChaval(int via, void Function(int) otra) {
    final int id = _quien(Extraordinaria.elDelFondo);
    final Fighter? f = persona(id);
    if (f == null) return null;
    final String n = f.name;
    final bool campeon = f.rank == 0;
    final int fase = _p['fase.chaval'] ?? 0;
    final bool tuyo = via == 0 && ahijado == n;
    if (campeon && fase < 2) {
      _p['fase.chaval'] = 2;
      final League? l = ligaPorClave(ligaDeEtiqueta(f.leagueTag) ?? '');
      if (tuyo) linajes.unir(tuId, id, mesDeHoy, titulo: '${l?.acronym ?? ''}|${f.weightClass}|$year');
      return _vuelve(
          tuyo ? 'Te busca entre el público' : 'El del autobús',
          tuyo
              ? '$n acaba de ganar el cinturón${l == null ? '' : ' de ${l.siglas}'}. Le ponen el micrófono delante y no lo coge: mira hacia la grada, fila por fila.\nHasta que te encuentra.'
              : '$n acaba de ganar el cinturón${l == null ? '' : ' de ${l.siglas}'}. Es el que perdió dos combates aquel sábado y había venido en autobús.\n${via == 1 ? 'Su entrenador cuenta que un día vino alguien y le dijo dos cosas.' : 'Tú estabas allí. Aplaudiste.'}',
          (tuyo ? 'Subir con él' : 'Escribirle', (m) {
            m.gestoAnte(Mirada.historia, tuyo ? 8 : 3);
            m.gestoAnte(Mirada.entrenadores, tuyo ? 8 : 3);
            return m._con2(tuyo ? 'Te cuelga el cinturón a ti para la foto. Se lo devuelves. Te lo vuelve a poner.' : 'Contesta en un minuto, en plena fiesta: «Sabía que era usted».', Efecto(m).moral(12));
          }),
          (tuyo ? 'Señalarle que es su noche' : 'No decir nada', (m) {
            m.asi(Rasgo.humildad, 7);
            m.gestoAnte(Mirada.historia, tuyo ? 6 : 2);
            return m._con2(tuyo ? 'Le señalas a él, y él te señala a ti. Así un rato, delante de todos.' : 'Se lo cuentas solo a quien tienes al lado en el sofá. No te cree.', Efecto(m).moral(9));
          }));
    }
    if (tuyo && fase == 0) {
      _p['fase.chaval'] = 1;
      otra(14);
      return _vuelve(
          'Su primera maleta',
          'Un gimnasio grande quiere a $n. Buenos compañeros, buena comida, un fisio.\nTe lo cuenta mirando al suelo, con la bolsa del autobús al hombro.',
          ('Decirle que se vaya', (m) {
            f.potentialCap = min(96, f.potentialCap + 2);
            f.moverUnaHabilidad(f.subSkills.keys.toList(), 3, m.azarDeHistorias);
            if (m.entrenando) m.dejarIrDelEstablo(n);
            m._ayudas(id, 'soltar');
            m.asi(Rasgo.generosidad, 6);
            return 'Aprende más en un mes que contigo en un año. Llama los domingos.\nSigue diciendo que su maestro eres tú.';
          }),
          ('Pedirle que se quede', (m) {
            f.morale = max(20, f.morale - 12);
            f.moverUnaHabilidad(f.subSkills.keys.toList(), 1, m.azarDeHistorias);
            m.asi(Rasgo.lealtad, 4);
            return 'Se queda. Entrena igual, pero ha dejado de hablar de lo que hará de mayor.\nTe toca a ti demostrarle que no se ha equivocado.';
          }),
          c: ('Ir con él la primera semana', (m) {
            f.potentialCap = min(96, f.potentialCap + 1);
            f.moverUnaHabilidad(f.subSkills.keys.toList(), 2, m.azarDeHistorias);
            if (m.entrenando) m.dejarIrDelEstablo(n);
            m.gestoAnte(Mirada.entrenadores, 4);
            m._ayudas(id, 'acompanar');
            return m._con2('Hablas con su entrenador nuevo y le das tu cuaderno. Le dejas en la puerta, como a los niños.', m.peleasTu ? Efecto(m).fatiga(5).moral(4) : Efecto(m).moral(4));
          }));
    }
    // Sigue subiendo: se vuelve a mirar dentro de unos meses.
    if (f.age <= 38) otra(5);
    return null;
  }
}
