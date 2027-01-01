// Medida, no test: vidas enteras jugadas al azar, desde todos los comienzos y
// cambiando de deporte y de oficio, y en cada paso se mira que nada se
// contradiga: ofertas de donde no toca, textos de otro deporte, fechas pasadas,
// gente sin poder pelear y cosas que se pierden al guardar y cargar.
// COMIENZO (mma, existente, jaula, entrenador, promotor, manager o un deporte),
// SEMILLA, CUANTAS, ANOS y SALIDA por variables de entorno.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/aspecto.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/casas.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/cuerpo_de_la_partida.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/fuera_de_casa.dart';
import 'package:mma_manager/gimnasios_de_la_partida.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/oficios_de_la_partida.dart';
import 'package:mma_manager/opciones_partida.dart';
import 'package:mma_manager/realismo_de_la_partida.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'package:mma_manager/tu_casa.dart';
import 'package:mma_manager/vestuario.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:mma_manager/voz_de_deporte.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';


/// Lo que se ha encontrado: cada cosa una vez, con las veces y un ejemplo.
final Map<String, (int, String)> casos = {};

final RegExp kRaro = RegExp(
    r'(?<![\p{L}\p{N}_])(de de|el el|la la|en en|del el|con con|un un|por por|de el|a el)(?![\p{L}\p{N}_])|\bnull\b|Instance of|#99\b|#0\b|(?<![\d.,])1 (años|peleas|victorias|derrotas|meses|semanas|puestos|combates|días|seguidores|cinturones|defensas)\b|\bNaN\b|Infinity|\{[a-zA-Z0-9]+\}|\$\{|--|(?<![\w\d])-\d+ (años|peleas|combates|meses|días|semanas)|(?<![·\s])  (?!vs )[a-záéíóú]|\( *\)|«»| ,|(?<!\.)\.\.(?!\.)', unicode: true);

/// Palabras que solo tienen sentido en la jaula.
final RegExp kJaula = RegExp(r'\bUFA\b|\bAFL\b|\bIMAF\b|Ansgard|Contender|K\.O\.T\.S|\bMMA\b|jaula|octógono|artes marciales mixtas');

/// Trozos de frases que están bien aunque suenen a otra cosa.
const List<String> kDeLasMias = [
  'sillas de atrás', 'en las sillas', 'Dos focos y una lona', 'dos focos y una lona', 'Subes la cuerda', //
  'patada a una papelera', 'deja la jaula por', 'compra su salida', 'del récord de la jaula', '«Turista»', 'en los Eternos', 'focos y una lona', 'Tu contrato de la jaula queda en pausa', //
  'ha debutado en la jaula', 'Relojes y sensores', 'lo han visto todos', 'ya preguntan si merece', 'quitan tu foto', //
  'deja jiu-jitsu con kimono', 'competirá en', 'no hace la misma gracia', 'pelea en la AFL', 'ahijado', 'preguntan si te está quitando', //
  'La jaula sigue saliendo', 'te traes algo', 'te siguen guardando una pelea', '(jiu-jitsu con kimono)',
];

/// La clave de un caso: sin números ni nombres propios.
String clave(String t, String yo) => t
    .replaceAll(yo, 'YO')
    .replaceAll(RegExp(r'\d+([.,]\d+)*'), '#')
    .replaceAll(RegExp(r'\p{Lu}\p{Ll}+( (de |del |la )?\p{Lu}[\p{L}.\-]+)+', unicode: true), 'X');

class Vida {
  final Manager m0;
  final String comienzo;
  final int semilla;
  final Random r;
  Manager m;
  final Set<int> _vistos = {};
  final List<String> diario = [];
  int _peleas = 0, _sinPelear = 0, _guardados = 0;
  int _ultimaSemana = 0;
  Deporte? _antes;
  int _cambioEn = -1000;
  bool _segundaSola = false;
  int _pasos = 0;
  Object? _ofertaVista;
  Object? _firmaVista;
  /// Las transiciones forzadas (transiciones_test.dart) deciden ellas cuándo
  /// se cambia de deporte.
  bool quieto = false;
  bool _firmadaPorTitulo = false;
  String _rivalVisto = '', _alFirmar = '';
  ScheduledFight? _nueva;
  bool _quejado = false;
  final Map<String, int> hechos = {};

  Vida(this.m0, this.comienzo, this.semilla)
      : m = m0,
        r = Random(semilla);

  Fighter get f => m.currentFighter;

  void apunta(String que) {
    hechos[que] = (hechos[que] ?? 0) + 1;
    diario.add('${m.year}/${m.month} $que');
    if (diario.length > 12) diario.removeAt(0);
  }

  void mal(String que, Object ej) {
    final (int n, String e) = casos[que] ??
        (0, '[$comienzo $semilla ${m.year}/${m.month} ${m.deportePrincipal?.name ?? 'jaula'}${m.isRetired ? ' retirado' : ''}${m.entrenando ? ' entrena' : ''}] $ej\n       antes: ${diario.join(' · ')}');
    casos[que] = (n + 1, e);
  }

  T? intenta<T>(String que, T Function() hacer) {
    apunta(que);
    try {
      final T hecho = hacer();
      // Como la pantalla: pasada una noche, la otra fecha es la próxima.
      m.pasaLaSegundaFecha();
      return hecho;
    } catch (e, st) {
      mal('EXCEPCIÓN en $que: ${'$e'.split('\n').first}', '$e\n${st.toString().split('\n').take(6).join('\n')}');
      return null;
    }
  }

  // ── LO QUE SE LEE ─────────────────────────────────────────────────────────

  void texto(String donde, String crudo, {bool mio = true}) {
    if (crudo.trim().isEmpty) return;
    final String t = traducir(crudo);
    final String yo = m.currentFighter.name;
    final x = kRaro.firstMatch(t);
    if (x != null) mal('raro en $donde: «${x[0]}» · ${clave(t, yo).substring(0, min(90, clave(t, yo).length))}', t.replaceAll('\n', ' / '));
    if (!mio && !t.contains(yo)) return;
    final Deporte? d = m.deportePrincipal;
    // Recién cambiado, todavía se habla de lo que dejas.
    if (m.currentAbsWeek - _cambioEn < 8) return;
    // Una promotora de la jaula habla de la jaula: es lo suyo.
    if (donde.startsWith('buzón de ') && availableLeagues.any((l) => donde == 'buzón de ${l.siglas}')) return;
    if (d != null && !m.entrenando && !m.isRetired) {
      // Frases que hablan de otra cosa con derecho a hacerlo (la mudanza de
      // deporte, la guía, un rival de lo que has tocado) o con una palabra que
      // aquí no es la del deporte (la lona de unas sillas, trepar la cuerda).
      if (donde == 'al cambiar' || donde == 'buzón de Guía' || kDeLasMias.any(t.contains)) return;
      // Los nombres propios no cuentan: hay gimnasios «MMA» y la UFA BJJ.
      String limpio = t;
      final List<String> propios = [
        for (final g in availableGyms) g.name,
        for (final g in m.gimnasiosDelMundo.casas.values) ...[g.nombre, g.nombre.split(' (').first],
        for (final x in m.pendingRenewalOffers) ...[x.sponsor.name, x.sponsor.description],
        for (final o in kOrgsDeDeporte) o.nombre,
        for (final a in availableAgents) a.name,
        for (final Sponsor x in [for (final c in m.activeSponsors) c.sponsor, if (m.pendingSponsorOffer != null) m.pendingSponsorOffer!.sponsor]) ...[x.name, x.description],
        'Plataforma global',
      ]..sort((a, b) => b.length.compareTo(a.length));
      for (final n in propios) {
        if (n.isNotEmpty) limpio = limpio.replaceAll(n, '').replaceAll(traducir(n), '');
      }
      for (final a in [...kSubSkillNames.values]) {
        limpio = limpio.replaceAll(a, '');
      }
      // Y la gente: hay quien se llama Shido, Ring o Chaimongkol.
      limpio = limpio.replaceAll(RegExp(r'\p{Lu}\p{Ll}+([ \-]\p{Lu}\p{Ll}+)+', unicode: true), '');
      final String? a = ajenaA(d, limpio);
      if (a != null) mal('ajeno a ${d.name} en $donde: «$a» · ${clave(t, yo).substring(0, min(80, clave(t, yo).length))}', t.replaceAll('\n', ' / '));
      final j = kJaula.firstMatch(limpio);
      if (j != null) mal('de la jaula viviendo de ${d.name} en $donde: «${j[0]}» · ${clave(t, yo).substring(0, min(80, clave(t, yo).length))}', t.replaceAll('\n', ' / '));
    }
  }

  void leer() {
    // Por lo que dice, no por el objeto: tras recargar son otros objetos y lo
    // viejo de la etapa anterior se volvía a mirar como si fuera de hoy.
    bool frase(String s) => _vistos.add(Object.hash('s', s));
    for (final s in m.socialNewsFeed.take(15)) {
      if (frase('$s')) texto('noticia', '$s', mio: false);
    }
    for (final x in m.buzon.take(12)) {
      if (frase('b${x.de}${x.texto}')) texto('buzón de ${x.de}', x.texto);
    }
    for (final x in m.mensajes) {
      if (!x.mio && frase('j${x.partes.join()}')) texto('mensaje', '${x.partes.join(' ')} ${[for (final o in x.opciones) '<${o.texto}>'].join(' ')}');
    }
    for (final x in m.noticias.take(6)) {
      if (frase('p${x.titular}${x.entradilla}')) texto('prensa', '${x.antetitulo} · ${x.titular} · ${x.entradilla} · ${x.cuerpo} · ${x.cifras}', mio: false);
    }
    for (final x in m.socialFeed.take(12)) {
      if (frase('r${x.content}')) texto('red', x.content, mio: false);
    }
    for (final x in m.tubo.videos.take(8)) {
      if (frase('v${x.titulo}')) texto('vídeo', x.titulo, mio: false);
    }
    for (final x in m.hitos) {
      if (frase('h${x.titulo}${x.detalle}')) texto('hito', '${x.titulo}: ${x.detalle}', mio: false);
    }
    for (final x in m.recentMoments) {
      if (frase('m$x')) texto('momento', x);
    }
    for (final x in m.avisosDeTemporada) {
      if (frase('a$x')) texto('aviso de temporada', x);
    }
    for (final x in m.unlockedAchievements) {
      if (frase('l$x')) apunta('logro $x');
    }
    if (m.segundaVida case final v?) {
      for (final s in v.diario.take(15)) {
        if (frase('d$s')) texto('negocio', '$s', mio: false);
      }
    }
    if (m.lastEventOutcome.isNotEmpty && frase('o${m.lastEventTitle}${m.lastEventOutcome}')) {
      texto('resultado de suceso', '${m.lastEventTitle} → ${m.lastEventOutcome}');
    }
  }

  // ── LO QUE NO PUEDE PASAR ─────────────────────────────────────────────────

  void revisar() {
    final Deporte? d = m.deportePrincipal;
    if (d != _antes) {
      _antes = d;
      _cambioEn = m.currentAbsWeek;
    }
    final ScheduledFight? sf = m.scheduledFight;
    if (!m.money.abs().isFinite) mal('dinero que no es un número', m.money);
    if (m.entrenando) return;
    if (m.isRetired) {
      if (m.currentOffer != null) mal('retirado y con oferta de pelea', m.currentOffer!.opponent.name);
      if (m.currentLeagueOffer != null) mal('retirado y con oferta de promotora', m.currentLeagueOffer!.league.acronym);
      if (sf != null) mal('retirado y con pelea firmada', '${sf.opponent.name} ${sf.deporte}');
      // Un año entero retirado y sigue siendo campeón de algo.
      if (m.year > m.retirementYear + 1) {
        final int yo = m.idDe(m.currentFighter);
        for (final e in m.mundoDeDeportes.tronos.entries) {
          if (e.value.id == yo) mal('retirado hace más de un año y campeón de otro deporte', '${e.key} retirado en ${m.retirementYear}, hoy ${m.year}');
        }
        for (final e in m.leagueChampions.entries) {
          if (e.value.fighterName == m.currentFighter.name) mal('retirado hace más de un año y campeón en la jaula', '${e.key} retirado en ${m.retirementYear}, hoy ${m.year}');
        }
      }
      return;
    }
    // Cifras que no pueden salirse de su sitio.
    if (m.fatigue < 0 || m.fatigue > 100) mal('fatiga fuera de 0-100', m.fatigue);
    if (m.injuredWeeks < 0) mal('lesión en negativo', m.injuredWeeks);
    if (m.suspensionMedica < 0) mal('suspensión en negativo', m.suspensionMedica);
    if (m.currentFighter.morale < 0 || m.currentFighter.morale > 100) mal('moral fuera de 0-100', m.currentFighter.morale);
    if (m.currentFighter.socialMediaFollowers < 0) mal('seguidores en negativo', m.currentFighter.socialMediaFollowers);
    if (m.playerGym == null && m.currentGym != null && m.estaCerrado(m.currentGym!)) mal('entrenas en un gimnasio cerrado', m.currentGym!.name);
    if (d == null && m.currentLeague == null && m.fightsLeftOnContract > 0) {
      mal('contrato de la jaula sin promotora', 'quedan ${m.fightsLeftOnContract}');
    }
    // El rival firmado u ofrecido sigue existiendo.
    if (sf != null && sf.deporte.isEmpty && !sf.boxeo && !sf.kick && !sf.isKotsFight && !sf.reality && !m.enGrandPrix && m.currentLeague?.acronym != 'IMAF' && m.delMundo(sf.opponent.name) == null) {
      mal('pelea firmada contra alguien que no está en el mundo', '${sf.opponent.name} ${sf.opponent.leagueTag} ${m.currentLeague?.acronym}');
    }
    if (m.currentOffer case final FightOffer o when m.currentLeague?.acronym != 'IMAF' && m.delMundo(o.opponent.name) == null) {
      mal('oferta contra alguien que no está en el mundo', '${o.opponent.name} ${o.opponent.leagueTag} ${m.currentLeague?.acronym}');
    }
    // Con fecha en otro deporte, el rival sigue ahí, compite en lo mismo y en tu peso.
    for (final p in [sf, m.segundaFecha]) {
      if (p == null || p.atleta <= 0) continue;
      final a = m.mundoDeDeportes.porId(p.atleta);
      if (a == null) {
        mal('combate firmado contra un deportista que ya no está', '${p.deporte} ${p.opponent.name}');
        continue;
      }
      if (p.deporte.isNotEmpty && a.deporte.name != p.deporte) mal('el rival firmado compite en otro deporte', '${p.deporte} ${a.deporte.name} ${a.nombre}');
      final int tuyo = disciplina(a.deporte).categoriaPara(m.currentFighter.weightClass);
      if (a.cat != tuyo) mal('el rival firmado es de otro peso en otro deporte', '${p.deporte} ${a.nombre} ${a.cat} y tú $tuyo');
      if (a.id == m.idDe(m.currentFighter)) mal('combate firmado contra ti mismo', p.deporte);
    }
    if (sf != null && m.segundaFecha != null && sf.deporte.isEmpty && !sf.boxeo && m.segundaFecha!.deporte.isEmpty && !m.segundaFecha!.boxeo) {
      mal('dos peleas en la jaula firmadas a la vez', '${sf.opponent.name} y ${m.segundaFecha!.opponent.name}');
    }
    // Lo que dice la ficha de otro deporte y quién está sentado en el trono.
    final int yo = m.idDe(m.currentFighter);
    for (final x in m.deportesTocados) {
      for (final t in x.titulos) {
        if (t.torneo || t.hasta > 0) continue;
        final int? quien = m.mundoDeDeportes.trono(t.org, t.cat)?.id;
        if (quien != yo) mal('la ficha dice que tienes un cinturón que tiene otro', '${t.org} ${t.cat} trono $quien');
      }
    }
    for (final e in m.mundoDeDeportes.tronos.entries) {
      if (e.value.id != yo) continue;
      final List<String> k = e.key.split('|');
      if (!m.deportesTocados.any((x) => x.titulos.any((t) => (t.torneo || t.hasta == 0) && t.org == k[0] && '${t.cat}' == k[1]))) {
        mal('tienes un trono que tu ficha no apunta', e.key);
      }
    }
    if (d != null) {
      if (m.currentOffer != null) mal('viviendo de otro deporte, oferta de pelea de la jaula', '${d.name}: ${m.currentOffer!.opponent.name} ${m.currentOffer!.opponent.leagueTag}');
      if (m.currentLeagueOffer != null) mal('viviendo de otro deporte, oferta de promotora de la jaula', '${d.name}: ${m.currentLeagueOffer!.league.acronym}');
      if (m.currentLeague != null) mal('viviendo de otro deporte, con promotora de la jaula puesta', '${d.name}: ${m.currentLeague!.acronym} quedan ${m.fightsLeftOnContract}');
      if (m.pendingSponsorOffer != null && kJaula.hasMatch(m.pendingSponsorOffer!.sponsor.name)) mal('marca de la jaula viviendo de otro deporte', m.pendingSponsorOffer!.sponsor.name);
      if (sf != null && sf.deporte.isEmpty && !sf.boxeo && !sf.kick) mal('viviendo de otro deporte, pelea firmada en la jaula', '${d.name}: ${sf.opponent.name}');
      if (m.clausulaPendiente) mal('cláusula de campeón de la jaula viviendo de otro deporte', d.name);
    } else {
      final League? l = m.currentLeague;
      if (m.currentLeagueOffer case final o?) {
        for (final x in [o, ...o.otras]) {
          final String a = x.league.acronym;
          if (a == 'DWC' && m.estuvisteEnLaUfa) mal('la Contender llama a quien ya estuvo en la UFA', f.recordString);
          if (a == 'IMAF' && m.isProfessional) mal('el amateur llama a un profesional', f.recordString);
          if (a == 'AFL' && m.isProfessional && f.wins + f.losses >= 8 && x.fights > 0 && !o.isRenewal && f.wins > f.losses + 3 && m.promotoras.palabra?.$1 != 'AFL' && (f.history.isEmpty || f.history.first.leagueName != x.league.name)) mal('la AFL llama a un veterano ganador', '${f.recordString} desde ${l?.acronym ?? 'libre'}; vino de: ${f.history.isEmpty ? '-' : f.history.first.leagueName}; la principal ${o.league.acronym} primera ${o.isFirstPro}, palabra ${m.promotoras.palabra}; ${m.socialNewsFeed.take(4).join(' | ')}');
          if (!m.ligaActiva(x.league)) mal('oferta de una promotora cerrada', a);
          if (x.fights <= 0 && a != 'IMAF') mal('oferta de cero peleas', a);
        }
      }
      if (l != null && !m.ligaActiva(l)) mal('tienes contrato con una promotora cerrada', l.acronym);
      if (l != null && m.isProfessional && l.acronym == 'IMAF' && m.currentLeagueOffer == null && sf == null) mal('profesional en el amateur', f.recordString);
      if (!m.isProfessional && l != null && l.acronym != 'IMAF') mal('amateur en una promotora profesional', l.acronym);
      // Solo al llegar: después el rival puede haber ganado el cinturón.
      if (m.currentOffer case final FightOffer o when !identical(o, _ofertaVista)) {
        _ofertaVista = o;
        final x = o.opponent;
        if (x.name == f.name) mal('pelea contra ti mismo', '');
        if (l != null && m.isProfessional && !o.superpelea && !o.granPrix && o.peso == null && l.acronym != 'DWC' && l.acronym != 'IMAF') {
          final y = m.mundo.where((y) => y.name == x.name).firstOrNull;
          if (y != null && ligaDeEtiqueta(y.leagueTag) != l.acronym) {
            final suyos = m.mundo.where((z) => ligaDeEtiqueta(z.leagueTag) == l.acronym && z.weightClass == f.weightClass).length;
            mal('te ofrecen a alguien de otra promotora', '${x.name} #${x.rank} ${x.leagueTag}/${y.leagueTag} mismo objeto ${identical(x, y)} · ${l.acronym} tiene $suyos en ${f.weightClass} · ${m.socialNewsFeed.take(4).join(' | ')}');
          }
        }
        if (l != null && m.isProfessional && !o.superpelea && !o.granPrix) {
          if (o.peso == null && x.weightClass != f.weightClass) mal('rival de otro peso', '${x.name} ${x.weightClass} y tú ${f.weightClass}');
          // La revancha que pides tú vale hasta el #10.
          final bool revancha = f.rank <= 10 && f.history.any((h) => h.opponentName == x.name);
          if (x.rank == 0 && f.rank > 5 && !revancha && Manager.ligaTieneTitulo(l)) {
              mal('por el cinturón sin estar arriba',
                  '#${f.rank} en ${l.acronym}, campeón apuntado ${m.leagueChampions['${l.acronym}_${f.weightClass}']?.fighterName}, él #${x.rank} ${x.leagueTag}, revancha ${m.revanchaPorElTitulo}, poco aviso ${o.pocoAviso}, ${o.etiqueta}, veces ${[for (final h in f.history) if (h.opponentName == x.name) h.result]}, ${m.socialNewsFeed.take(2).join(' | ')}');
            }
        }
      }
      if (l != null && m.isProfessional && Manager.ligaTieneTitulo(l)) {
        final c = m.getChampion(l.acronym, f.weightClass);
        if (f.rank == 0 && c?.fighterName != f.name) mal('eres campeón y el cinturón no está apuntado a ti', '${l.acronym} ${c?.fighterName}');
        if (f.rank != 0 && c?.fighterName == f.name) mal('cinturón apuntado a ti sin ser campeón', '${l.acronym} #${f.rank}');
      }
    }
    if (m.fightsLeftOnContract < 0) mal('peleas de contrato en negativo', m.fightsLeftOnContract);
    if (sf != null && sf.deporte.isEmpty && !sf.boxeo && !sf.kick && d == null && m.isProfessional) {
      final Fighter x = sf.opponent;
      final y = m.mundo.where((y) => y.name == x.name).firstOrNull;
      String foto() => '${x.name} #${x.rank} ${y?.leagueTag} ${y?.weightClass} · tú #${f.rank} ${m.currentLeague?.acronym} ${f.weightClass} · faltan ${m.weeksUntilFight()} · ${m.year}/${m.month}';
      if (!identical(sf, _firmaVista) || x.name != _rivalVisto) {
        final bool sustituto = identical(sf, _firmaVista);
        _firmaVista = sf;
        _rivalVisto = x.name;
        if (x.age < 18) mal('rival menor de edad', '${x.name} ${x.age}');
        _firmadaPorTitulo = m.esPeleaPorTitulo(x);
        _alFirmar = '${sustituto ? 'sustituto ' : ''}${_firmadaPorTitulo ? 'por el título ' : ''}${sf.granPrix ? 'torneo ' : ''}${foto()} · ${diario.length > 3 ? diario.sublist(diario.length - 3).join(', ') : diario.join(', ')}';
        _quejado = false;
      }
      if (!_quejado) {
        String? que;
        // Una fusión puede quitar el cinturón de en medio, y lo dice.
        final bool loDijoLaFusion = _firmadaPorTitulo && m.socialNewsFeed.any((n) => n.contains('ya no es por ningún cinturón'));
        if (m.esPeleaPorTitulo(x) != _firmadaPorTitulo && !loDijoLaFusion) {
          que = 'lo que firmaste cambia: ${_firmadaPorTitulo ? 'era por el título y ya no' : 'no era por el título y ahora sí'}';
        } else if (!sf.isKotsFight && !sf.nacional && !sf.reality && !sf.superpelea && m.currentLeague?.acronym != 'DWC') {
          if (y == null && x.leagueTag.isNotEmpty) {
            que = 'el rival firmado ya no está en el mundo';
          } else if (y != null && y.weightClass != (sf.peso ?? f.weightClass)) {
            que = 'el rival firmado es de otro peso';
          } else if (y != null && m.currentLeague != null && ligaDeEtiqueta(y.leagueTag) != m.currentLeague!.acronym) {
            que = 'el rival firmado es de otra promotora';
          }
        }
        if (que != null) {
          _quejado = true;
          final titulos = m.socialNewsFeed.where((n) => n.contains(x.name) || n.contains('interino')).take(8);
          mal(que, 'al firmar: $_alFirmar\n       ahora: ${foto()}\n       ${titulos.join(' | ')}\n       ${m.socialNewsFeed.take(6).join(' | ')}');
        }
      }
    }
    final g = m.currentGym;
    if (!m.entrenando && !m.isRetired && m.playerGym == null && g != null && m.teMudasPor(g)) {
      mal('vives en una ciudad y entrenas en otra', '${m.base.ciudad} / ${g.name}');
    }
    // Cualquier pelea, de cualquier deporte, nada más firmarse.
    if (sf != null && !identical(sf, _nueva)) {
      _nueva = sf;
      final int faltan = m.weeksUntilFight();
      if (!sf.isKotsFight && (m.injuredWeeks > faltan + 2 || m.suspensionMedica > faltan + 1)) {
        mal('firmas una pelea de ${sf.deporte.isEmpty ? 'la jaula' : 'otro deporte'} antes de estar recuperado',
            '${sf.deporte} lesión ${m.injuredWeeks}, suspensión ${m.suspensionMedica}, faltan $faltan');
      }
    }
    final ScheduledFight? otra = m.segundaFecha;
    if (sf != null && otra != null && sf.targetWeek == otra.targetWeek && sf.targetMonth == otra.targetMonth && sf.targetYear == otra.targetYear) {
      mal('dos peleas el mismo día', '${sf.deporte} ${sf.opponent.name} y ${otra.deporte} ${otra.opponent.name}');
    }
    if (_pasos % 60 == 0) {
      revisarElMundo();
      revisarLosRankings();
    }
    if (sf != null) {
      final int faltan = m.weeksUntilFight();
      if (faltan < -2) mal('pelea firmada con la fecha pasada', '${sf.opponent.name} $faltan, ${sf.deporte}');
      if (faltan > 270) mal('pelea firmada para dentro de más de un año y pico', '${sf.opponent.name} $faltan');
    }
    final bool sola = m.segundaFecha != null && sf == null;
    if (sola && _segundaSola) mal('segunda fecha sin primera', m.segundaFecha!.opponent.name);
    _segundaSola = sola;
    for (final x in m.deportesTocados) {
      final c = x.contrato;
      if (c != null && c.quedan < 0) mal('contrato de otro deporte sin combates', '${x.deporte.name} ${c.org}');
    }
  }

  /// Lo que se ve al abrir el ranking: la tuya y una al azar.
  void revisarLosRankings() {
    if (m.entrenando || m.deportePrincipal != null) return;
    final List<League> otras = availableLeagues;
    for (final l in [if (m.currentLeague != null) m.currentLeague!, if (otras.isNotEmpty) otras[(_pasos ~/ 60) % otras.length]]) {
      final List<Fighter> r = m.getLeagueRanking(l);
      if (r.where((x) => x.rank == 0).length > 1) mal('ranking con dos campeones', '${l.acronym}: ${r.where((x) => x.rank == 0).map((x) => x.name).join(', ')}');
      final Set<String> vistos = {};
      final bool hay = m.mundo.any((z) => ligaDeEtiqueta(z.leagueTag) == l.acronym && z.weightClass == f.weightClass);
      int puesto = 0;
      for (final x in r) {
        if (!vistos.add(x.name)) mal('repetido en el ranking', '${l.acronym}: ${x.name}');
        if (x.weightClass != f.weightClass) mal('en el ranking alguien de otro peso', '${l.acronym}: ${x.name} ${x.weightClass}');
        if (hay && x.name != f.name && ligaDeEtiqueta(x.leagueTag) != l.acronym) mal('en el ranking alguien de otra promotora', '${l.acronym}: ${x.name} ${x.leagueTag} #${x.rank}');
        if (x.name == f.name && m.isRetired) mal('retirado y en el ranking', l.acronym);
        if (x.rank >= 1 && x.rank <= 15) {
          if (x.rank <= puesto) mal('dos con el mismo puesto en el ranking', '${l.acronym}: #${x.rank} ${x.name}');
          puesto = x.rank;
        }
      }
    }
  }

  void revisarElMundo() {
    final Set<String> vistos = {};
    for (final x in m.mundo) {
      if (!vistos.add(x.name)) mal('dos peleadores con el mismo nombre en el mundo', x.name);
    }
    if (vistos.contains(f.name) && !m.entrenando) {
      for (final x in m.mundo) {
        if (x.name == f.name && !identical(x, f)) mal('otro en el mundo con tu nombre', '${x.name} ${x.leagueTag} ${x.recordString}');
      }
    }
  }

  // ── GUARDAR Y CARGAR ──────────────────────────────────────────────────────

  static String _ruta(Object? k) => '$k'.replaceAll(RegExp(r'^\d+$'), '*');

  void _difiere(Object? a, Object? b, String ruta, List<String> out) {
    if (out.length > 30) return;
    if (a is Map && b is Map) {
      for (final k in {...a.keys, ...b.keys}) {
        _difiere(a[k], b[k], '$ruta.${_ruta(k)}', out);
      }
      return;
    }
    if (a is List && b is List) {
      if (a.length != b.length) {
        final Set<String> x = {for (final e in a) jsonEncode(e)}, y = {for (final e in b) jsonEncode(e)};
        out.add('$ruta: ${a.length} elementos → ${b.length}; de menos ${[for (final s in x.difference(y).take(2)) _corta(s)]}, de más ${[for (final s in y.difference(x).take(2)) _corta(s)]}');
        return;
      }
      for (int i = 0; i < a.length; i++) {
        _difiere(a[i], b[i], '$ruta[]', out);
      }
      return;
    }
    if (a != b) out.add('$ruta: ${_corto(a)} → ${_corto(b)}');
  }

  String _corta(String s) => s.length > 220 ? '${s.substring(0, 220)}…' : s;

  String _corto(Object? o) {
    final String s = '$o';
    return s.length > 60 ? '${s.substring(0, 60)}…' : s;
  }

  Map<String, Object?> _foto(SharedPreferences p) => {
        for (final k in p.getKeys())
          if (k.startsWith('mma_manager_save_v1') || k.startsWith('mma_manager_archivo'))
            k: _json(p.getString(k)!),
      };

  Object? _json(String s) {
    try {
      return jsonDecode(s);
    } catch (_) {
      return decodificarMundo(s);
    }
  }

  /// Cada peleador del mundo, escrito entero: comparar las tablas guardadas
  /// no vale, los índices se mueven solos.
  Map<String, String> _gente(Manager x) => {
        for (final f in x.mundo)
          '${f.id} ${f.name}': '${f.age} ${f.weightClass} ${f.leagueTag} #${f.rank} ${f.recordString} ${f.kos}/${f.subs} '
              '${f.striking},${f.grappling},${f.submissions},${f.cardio},${f.chin},${f.potentialCap} ${f.pais} '
              '${[for (final h in f.history) '${h.opponentName}|${h.result}|${h.method}|${h.round}|${h.leagueName}'].join(';')}',
      };

  Future<void> guardarYCargar() async {
    _guardados++;
    try {
      SharedPreferences.setMockInitialValues({});
      // Con las preferencias en blanco, la memoria hay que volver a escribirla.
      m.archivo.sucio = true;
      await SaveGame.save(m..pedirGuardadoDelMundo());
      final p = await SharedPreferences.getInstance();
      final uno = _foto(p);
      // El país que falte se rellena al cargar: ponerlo antes no es cambiar.
      for (final f in m.mundo) {
        if (f.pais.isEmpty) m.paisDe(f);
      }
      final Map<String, String> antesMundo = _gente(m);
      final Manager? otro = await SaveGame.load();
      if (otro != null && antesMundo.isNotEmpty) {
        final Map<String, String> ahora = _gente(otro);
        for (final k in antesMundo.keys) {
          if (ahora[k] == null) {
            final int corte = k.indexOf(' ');
            final String id = k.substring(0, corte), nombre = k.substring(corte + 1);
            final mismos = [for (final f in m.mundo) if ('${f.id}' == id || f.name == nombre) '${f.id} ${f.name} ${f.leagueTag} ${f.age}'];
            final despues = [for (final x in ahora.keys) if (x.startsWith('$id ') || x.substring(x.indexOf(' ') + 1) == nombre) x];
            mal('al guardar y cargar desaparece alguien del mundo', '$k\nantes: $mismos\ndespués: $despues\n${antesMundo[k]}');
          } else if (ahora[k] != antesMundo[k]) {
            mal('al guardar y cargar cambia alguien del mundo', '$k\n${antesMundo[k]}\n${ahora[k]}');
          }
        }
      }
      if (otro == null) {
        mal('la partida guardada no se puede cargar', '');
        return;
      }
      if (otro.tieneMundo) otro.mundoRecienPuestoAlDia = false;
      await SaveGame.save(otro..pedirGuardadoDelMundo());
      final dos = _foto(p);
      final List<String> d = [];
      _difiere(uno, dos, '', d);
      for (final x in d) {
        // Las cartas las reparte la pantalla de la pelea, que aquí no se abre.
        if (x.startsWith('.mma_manager_save_v1.cartas: null')) continue;
        mal('al guardar y cargar cambia ${x.split(':').first}', x);
      }
      // Se sigue con la cargada, como quien cierra la app y vuelve.
      ponerAlDia(otro);
      m = otro;
      apunta('(guardar y cargar)');
      // Lo ya dicho no se vuelve a mirar.
      final viejos = casos.length;
      leer();
      if (casos.length > viejos) apunta('(textos releídos)');
    } catch (e, st) {
      mal('EXCEPCIÓN al guardar o cargar: ${'$e'.split('\n').first}', '$e\n${st.toString().split('\n').take(8).join('\n')}');
    }
  }

  // ── PELEAR ────────────────────────────────────────────────────────────────

  void pelea() {
    final ScheduledFight sf = m.scheduledFight!;
    _peleas++;
    _sinPelear = 0;
    if (sf.boxeo) {
      final Deporte? otro = sf.deporte.isEmpty ? null : Deporte.values.where((x) => x.name == sf.deporte).firstOrNull;
      final int combates = otro == null ? 0 : m.fichaDe(otro).combates.length;
      final String deLaJaula = f.recordString;
      intenta('noche de ${sf.deporte.isEmpty ? (sf.kick ? 'kickboxing' : 'boxeo') : sf.deporte}', () {
        final String t = m.resolverBoxeo(m.pelearBoxeo(rng: r));
        texto('resultado de la noche', t);
        if (identical(m.scheduledFight, sf)) mal('la noche se cierra y la pelea sigue firmada', '${sf.deporte} ${sf.opponent.name}');
      });
      if (otro != null && m.pendingEvent == null && m.fichaDe(otro).combates.length <= combates) mal('la noche no queda en el historial de su deporte', '${otro.name} $combates');
      if (f.recordString != deLaJaula) mal('una noche de otro deporte cambia el récord de la jaula', '${sf.deporte} $deLaJaula → ${f.recordString}');
      return;
    }
    final Fighter yo = f, rival = sf.opponent;
    final bool cuenta = !sf.isKotsFight && m.isProfessional && !sf.nacional && !sf.reality;
    final int antes = yo.wins + yo.losses + yo.draws, historia = yo.history.length;
    final int edadRival = rival.age;
    if (edadRival > 46) mal('rival en la jaula con ${edadRival > 50 ? 'más de cincuenta' : 'más de cuarenta y seis'} años', '${rival.name} $edadRival ${rival.recordString}');
    intenta('pelea en la jaula', () {
      yo.resetFightStatus();
      rival.resetFightStatus();
      m.prepararRival();
      final e = FightEngine()..maxRounds = m.asaltosDe(rival);
      while (!e.isFinished) {
        e.playNextMinute(yo, e.decidirTactica(yo, rival, esLadoA: true), rival, e.decidirTactica(rival, yo, esLadoA: false), cornerA: m.currentCorner, referee: m.assignedReferee);
      }
      final bool gano = e.wonBy(yo);
      for (final t in m.dejarCicatrices(e, yo, rival)) {
        texto('marca', t);
      }
      if (sf.isKotsFight) {
        m.resolveKotsFight(gano, e.winMethod);
        if (!m.isInKots) m.scheduledFight = null;
        m.advanceWeek();
      } else if (sf.nacional) {
        texto('nacional', m.resolverPeleaNacional(gano: gano && !e.isDraw, empate: e.isDraw, metodo: e.winMethod, asalto: e.asaltoFinal, rival: rival, estadisticas: e.estadisticasDe(yo), segundos: e.segundosDePelea));
      } else if (sf.reality) {
        texto('reality', m.resolverPeleaDelReality(gano: gano && !e.isDraw, metodo: e.winMethod, asalto: e.asaltoFinal, rival: rival, estadisticas: e.estadisticasDe(yo), segundos: e.segundosDePelea));
      } else if (!m.isProfessional) {
        m.resolveAmateurFight(gano, FightRecord(opponentName: rival.name, result: gano ? 'W' : 'L', method: e.winMethod, round: e.asaltoFinal, leagueName: m.currentLeague?.name ?? 'Amateur'));
        m.scheduledFight = null;
        m.advanceWeek();
      } else {
        m.resolveProfessionalFight(opponent: rival, playerWon: gano, isDraw: e.isDraw, winMethod: e.winMethod, round: e.asaltoFinal, finalPurse: sf.basePurse, originalContractSize: m.contractSize, detalle: e.resumenOficial, decisionPolemica: e.decisionPolemica, bono: e.bonoDeLaNoche(yo), estadisticas: e.estadisticasDe(yo));
      }
      final lesion = e.lesionDe(yo);
      if (lesion != null) texto('lesión', m.lesionarseEnLaPelea(lesion));
    });
    if (cuenta && m.pendingEvent == null) {
      final bool nula = yo.history.isNotEmpty && yo.history.first.result == 'NC';
      if (yo.wins + yo.losses + yo.draws != antes + (nula ? 0 : 1)) mal('la pelea no suma una al récord', '$antes → ${yo.recordString}');
      if (yo.history.length != historia + 1) mal('la pelea no queda una vez en el historial', '$historia → ${yo.history.length}');
    }
    if (identical(m.scheduledFight, sf) && !sf.isKotsFight) {
      if (sf.reality || sf.nacional) {
        m.scheduledFight = null;
      }
    }
  }

  // ── UN PASO ───────────────────────────────────────────────────────────────

  bool si(int tanto) => r.nextInt(1000) < tanto;
  T alguno<T>(List<T> l) => l[r.nextInt(l.length)];

  void deportes() {
    final Deporte? d = m.deportePrincipal;
    // Cambiar de lo que vives.
    if (!quieto && si(d == null ? 6 : 4)) {
      final libres = [for (final x in Deporte.values) if (m.trabaParaVivirDe(x) == null) x];
      if (libres.isNotEmpty) {
        final x = alguno(libres);
        intenta('vivir de ${x.name}', () => texto('al cambiar', m.vivirDe(x)));
      }
    }
    if (!quieto && m.universo.oferta != null && si(120)) {
      if (m.trabaParaDejarTuDeporte == null) {
        intenta('aceptar el salto a la jaula', () => texto('al cambiar', m.aceptarElCambio()));
      }
    }
    if (!quieto && d != null && si(5)) {
      final p = m.puertasDeLaJaula;
      if (p.isNotEmpty && m.trabaParaDejarTuDeporte == null) {
        final x = alguno(p);
        intenta('entrar por ${x.liga.acronym}', () => texto('al cambiar', m.entrarPor(x)));
      }
    }
    if (!quieto && d == null && m.isProfessional && m.currentLeague != null && m.scheduledFight == null && si(3)) {
      intenta('comprar tu salida', () => texto('al salir', m.comprarTuSalida()));
    }
    // Llamar a puertas de cualquier deporte.
    if (si(d == null ? 8 : 25) && m.injuredWeeks == 0) {
      final Deporte x = d != null && r.nextInt(3) > 0 ? d : alguno(Deporte.values);
      final orgs = [for (final o in orgsDe(x)) if (m.trabaPara(o) == null) o];
      if (orgs.isNotEmpty) {
        final o = alguno(orgs);
        final v = alguno([Via.tu, Via.contacto, Via.tu]);
        intenta('escribir a ${o.clave}', () => m.buscarEn(o, v, rng: r));
      }
    }
    for (final x in [...m.losDeportes.abiertas]) {
      if (x.estado == EstadoDeSolicitud.prueba && m.injuredWeeks == 0 && si(300)) intenta('prueba en ${x.org}', () => texto('prueba', m.hacerLaPrueba(x, rng: r)));
      if (x.propuesta != null) {
        if (si(100) && m.loQuePuedesPedir(x).isNotEmpty) {
          final q = alguno(m.loQuePuedesPedir(x));
          intenta('pedir ${q.name} en ${x.org}', () => texto('respuesta a lo que pides', m.pedir(x, q, rng: r)));
        } else if (si(450)) {
          if (m.trabaParaFirmar(x) == null) intenta('firmar ${x.org}', () => texto('al firmar', m.firmarPropuesta(x)));
        } else if (si(40)) {
          intenta('dejar de hablar con ${x.org}', () => m.dejarDeHablar(x));
        }
      }
    }
    if (m.laCasa != null && si(12)) {
      final orgs = [for (final c in Deporte.values) ...orgsDe(c)].where((o) => m.esDeTuCasa(o) || m.esAliada(o)).toList();
      if (orgs.isNotEmpty) {
        final o = alguno(orgs);
        final q = [for (final q in m.loQueSePuedePedir(o)) if (m.trabaParaPedir(o, q) == null) q];
        if (q.isNotEmpty) {
          final x = alguno(q);
          intenta('pedir a la casa ${x.name} ${o.clave}', () => m.pedirALaCasa(o, x, rng: r));
        }
      }
    }
    if (si(2)) {
      for (final x in m.deportesTocados) {
        if (x.contrato != null) {
          intenta('romper el contrato de ${x.deporte.name}', () => texto('al romper', m.romperElContrato(x.deporte)));
          break;
        }
      }
    }
  }

  void vidaYNegocios() {
    if (si(3) && m.playerGym == null && !m.entrenando) {
      if (m.gimnasiosAbiertos.isEmpty) {
        mal('no queda ningún gimnasio abierto', '');
      } else {
        // Como en el juego: con la mudanza que lleve (o sin irse si no puede).
        intenta('cambiar de gimnasio', () => texto('al cambiar de gimnasio', m.entrenarEn(alguno(m.gimnasiosAbiertos))));
      }
    }
    if (si(2)) intenta('comprar casa', () => texto('casa', m.comprarCasa(r.nextInt(4))));
    if (si(2) && m.deportePrincipal == null) intenta('cambiar de categoría', () => texto('categoría', m.cambiarDeCategoria(r.nextBool() ? 1 : -1)));
    if (m.agentContract != null && si(3)) intenta('despedir al agente', () => texto('agente', m.fireAgent()));
    if (si(3) && !m.isRetired) {
      final a = m.tuAspecto.con(pelo: r.nextInt(kColoresDePelo.length), peinado: r.nextInt(kNombresDePeinado.length), barba: r.nextInt(kNombresDeBarba.length), tatuajes: r.nextInt(kNombresDeTatuajes.length));
      intenta('cambiar de imagen', () => texto('imagen', m.cambiarDeImagen(a)));
    }
    if (m.playerGym case final g? when g.coaches.isNotEmpty && si(3)) intenta('despedir a un técnico', () => texto('técnico', m.fireCoach(alguno(g.coaches).name)));
  }

  /// Colgar los guantes y lo que viene después.
  Future<bool> retirada() async {
    final int tope = 34 + (semilla % 8);
    if (!m.isRetired && !m.entrenando && (f.age >= tope || si(1)) && m.scheduledFight == null) {
      intenta('retirarse', () => m.retire('Se acabó.', voluntaria: true));
      texto('resumen de la carrera', '${m.retirementReason}', mio: false);
      intenta('resumen', () => m.buildCareerSummary());
    }
    // Con carrera de entrenador, la pantalla no deja volver a la jaula.
    if (!m.isRetired || m.entrenador != null) return false;
    if (m.segundaVida?.agencia?.activa != true && m.segundaVida?.promotora?.activa != true && m.segundaVida?.mesa?.activa != true) {
      final int que = r.nextInt(6);
      if (que == 0 && m.motivoParaNoVolver == null) {
        final o = intenta('esperar la llamada', () => m.esperarLaVuelta(rng: r));
        if (o != null) intenta('volver a pelear', () => m.volverDeLaRetirada(o));
        return false;
      }
      if (que <= 1) {
        final l = intenta('mirar pupilos', () => m.candidatosAPupiloAhora(rng: r)) ?? const <Fighter>[];
        if (l.isNotEmpty) intenta('hacerse entrenador', () => m.empezarComoEntrenador(alguno(l)));
        return false;
      }
      if (que == 2) intenta('comentarista', () => m.empezarComoComentarista());
      if (que == 3 && m.motivoParaNoPromotor == null) intenta('montar promotora', () => m.empezarComoPromotor());
      if (que >= 4) intenta('abrir agencia', () => m.empezarComoManager());
    }
    return true;
  }

  void negocios() {
    m.money = max(m.money, 150000);
    if (m.segundaVida?.agencia case final a? when a.activa) {
      for (final x in m.representables().take(2)) {
        intenta('representar', () => m.representar(x));
      }
      for (final n in a.representados.keys.toList()) {
        if (si(400)) intenta('buscar pelea a un cliente', () => texto('agencia', m.buscarPelea(n, rng: r)));
        if (si(60)) intenta('patrocinio a un cliente', () => texto('agencia', m.buscarPatrocinioParaCliente(n, rng: r)));
        if (si(20)) intenta('cambiar de peso a un cliente', () => texto('agencia', m.cambiarDeCategoriaAlCliente(n, subir: r.nextBool())));
      }
      for (final o in a.ofertas.toList()) {
        intenta('oferta de un cliente', () => si(700) ? texto('agencia', m.aceptarOferta(o)) : m.rechazarOferta(o));
      }
    }
    if (m.segundaVida?.promotora case final p? when p.activa && p.equipo == EquipoDePromotora.ninguno) {
      intenta('equipo de la promotora', () => m
        ..contratarEquipo(EquipoDePromotora.values[1 + r.nextInt(EquipoDePromotora.values.length - 1)])
        ..dejarQueOrganiceElEquipo(true));
    }
    if (si(5) && m.motivoParaNoPromotor == null) intenta('montar promotora además', () => m.empezarComoPromotor());
    if (si(5)) intenta('abrir agencia además', () => m.empezarComoManager());
    if (si(3)) intenta('dejar la segunda vida', () => m.dejarLaSegundaVida());
    intenta('pasar el mes', () => m.pasarElMes(rng: r));
  }

  Future<void> paso() async {
    if (m.pendingEvent case final RandomEvent e) {
      texto('suceso', '${e.title}. ${e.description} [${e.optionA}] [${e.optionB}] [${e.optionC ?? ''}]');
      intenta('decidir «${e.title}»', () => texto('respuesta a «${e.title}»', m.decidir(e.orden[r.nextInt(e.orden.length)])));
      return;
    }
    if (await retirada()) {
      negocios();
      return;
    }
    if (m.isRetired && !m.entrenando) return;
    if (m.clausulaPendiente) {
      intenta('cláusula de campeón', () => r.nextBool() ? m.aceptarClausulaDeCampeon() : m.dejarElCinturonEIrte());
    }
    if (m.currentLeagueOffer case final LeagueOffer o) {
      if (o.otras.isNotEmpty && si(250)) intenta('mirar otra oferta', () => m.elegirOfertaDeLiga(r.nextInt(o.otras.length)));
      if (si(700)) {
        intenta('firmar con ${m.currentLeagueOffer!.league.acronym}', () => m.acceptLeagueOffer());
      } else if (si(500)) {
        intenta('rechazar la promotora', () => m.declineLeagueOffer());
      }
    }
    if (m.currentOffer case final FightOffer o) {
      texto('oferta de pelea', o.opponent.name);
      if (o.otras.isNotEmpty && si(250)) intenta('mirar otra pelea', () => m.elegirOpcion(r.nextInt(o.otras.length)));
      si(850) ? intenta('aceptar la pelea', () => m.acceptOffer()) : intenta('rechazar la pelea', () => m.declineOffer());
    }
    if (m.pendingSponsorOffer != null) {
      intenta('marca', () => texto('marca', si(600) ? m.acceptSponsorOffer() : m.declineSponsorOffer()));
    }
    if (m.pendingAgentRenewalOffer case final o?) {
      intenta('renovar representante', () {
        if (si(600)) {
          m.agentContract = AgentContract(agent: o.agent, monthsRemaining: o.proposedMonths, monthsTotal: o.proposedMonths);
        } else {
          m.agentRenewalRejected = true;
        }
        m.pendingAgentRenewalOffer = null;
      });
    }
    if (m.pendingAgentOffer != null) {
      intenta('representante', () => texto('representante', si(600) ? m.acceptAgentOffer() : m.declineAgentOffer()));
    }
    deportes();
    vidaYNegocios();
    if (m.scheduledFight != null && m.weeksUntilFight() <= 0) {
      pelea();
      return;
    }
    final int hoy = m.currentAbsWeek;
    final Deporte? d = m.deportePrincipal;
    final claves = d == null
        ? (m.selectedTrainSkills.isNotEmpty ? m.selectedTrainSkills.take(2).toList() : [kJab, kDerribo])
        : ([for (final k in disciplina(d).cuenta.keys) if (f.subSkills.containsKey(k)) k]..shuffle(r)).take(2).toList();
    if (m.injuredWeeks > 0) {
      intenta('descansar lesionado', () => m.descansarLesionado());
    } else if (m.fatigue > 55 || si(60)) {
      intenta('descansar', () => m.restFighter());
    } else if (si(80)) {
      intenta('entrenar en casa', () => m.trainFromHome(claves));
    } else {
      intenta('entrenar', () => m.trainSubSkills(claves));
    }
    if (m.currentAbsWeek == hoy && m.pendingEvent == null) intenta('pasar la semana', () => m.advanceWeek());
    if (m.money < -4000) m.money = 500;
  }

  String _porQueNada() {
    final Deporte? d = m.deportePrincipal;
    final String base = ' suspendido ${m.suspendido} kots ${m.isInKots} gp ${m.enGrandPrix} reality ${m.reality != null}';
    if (d == null) return base;
    final donde = m.dondePuedesHoy(d);
    return '$base contrato ${m.fichaDe(d).contrato?.org} donde ${donde.length} '
        'pronto ${donde.where((o) => m.cuantoFaltaPara(o) <= kPronto).length} nivel ${m.nivelEn(d).round()} '
        'trabas ${{for (final o in orgsDe(d)) m.trabaPara(o)}.take(4).join(' / ')} '
        'pide ${{for (final o in orgsDe(d)) for (final q in m.loQuePide(o)) if (!q.tienes) q.que}.take(4).join(' / ')} '
        'abiertas ${m.losDeportes.solicitudes.length}';
  }

  Future<void> jugar(int anos) async {
    final int fin = m.currentAbsWeek + anos * 180;
    final int finAno = m.year + anos;
    int igual = 0, pasos = 0;
    while (m.currentAbsWeek < fin && m.year < finAno && pasos < anos * 260) {
      pasos++;
      _pasos = pasos;
      await paso();
      revisar();
      leer();
      // Atascado: nada avanza.
      igual = m.currentAbsWeek == _ultimaSemana ? igual + 1 : 0;
      _ultimaSemana = m.currentAbsWeek;
      if (igual > 40 && !(m.isRetired && !m.entrenando)) {
        mal('el calendario no avanza: ${m.pendingEvent?.title ?? (m.scheduledFight != null ? 'pelea sin resolver' : 'sin motivo')}', '${m.scheduledFight?.opponent.name} injured ${m.injuredWeeks}');
        break;
      }
      // Sin pelear: activo, sano y año y medio sin nada.
      final bool activo = !m.isRetired && !m.entrenando && m.injuredWeeks == 0 && f.age < 38;
      if (activo && m.scheduledFight == null && m.currentOffer == null && m.currentLeagueOffer == null && m.losDeportes.abiertas.isEmpty) {
        _sinPelear++;
      } else {
        _sinPelear = 0;
      }
      if (_sinPelear == 260) {
        mal('año y medio sin que nadie te ofrezca nada (${m.deportePrincipal?.name ?? 'jaula'}, ${m.isProfessional ? 'pro' : 'amateur'})',
            'liga ${m.currentLeague?.acronym} #${f.rank} ${f.recordString} edad ${f.age} fuera ${m.fuera != null} parado ${m.parado != null}${_porQueNada()}');
      }
      if (pasos % 170 == 0) await guardarYCargar();
    }
  }
}

void ponerAlDia(Manager m) {
  m
    ..aplicarNovedadesDeLaBase()
    ..rellenarPlantillas();
}

const List<String> kPaises = ['España', 'Brasil', 'EE.UU.', 'Japón', 'Rusia', 'México', 'Francia', 'Tailandia'];

OpcionesDePartida opciones(Random r) {
  final o = OpcionesDePartida(
    realismo: ConfiguracionDeRealismo(origen: const [Perfil.equilibrada, Perfil.equilibrada, Perfil.rapida, Perfil.avanzada, Perfil.hiperrealista][r.nextInt(5)]),
    lesiones: Grado.values[r.nextInt(3)],
    economia: Grado.values[r.nextInt(3)],
    carreraLarga: r.nextInt(6) == 0,
  );
  // A veces, con sistemas sueltos apagados.
  if (r.nextInt(4) == 0) {
    for (final s in Sistema.values) {
      if (r.nextInt(5) == 0) o.realismo.poner(s, o.realismo.ajuste(s).copia(activo: false));
    }
  }
  return o;
}

Manager crear(String comienzo, int s) {
  final r = Random(s * 7919 + 13);
  final String peso = weightClasses[1 + r.nextInt(weightClasses.length - 2)];
  final String pais = kPaises[r.nextInt(kPaises.length)];
  final Deporte? d = Deporte.values.where((x) => x.name == comienzo).firstOrNull;
  final int base = 48 + r.nextInt(22);
  Fighter nuevo(int edad) => Fighter(
      name: 'Juan Prueba',
      nickname: r.nextBool() ? '' : 'El Probador',
      age: edad,
      weightClass: peso,
      striking: base,
      grappling: base,
      submissions: base,
      takedownDefense: base,
      power: base + 4,
      cardio: base + 8,
      chin: 72,
      discipline: 75,
      injuryProneness: 60,
      fightIq: base,
      charisma: 60);

  if (comienzo == 'entrenador' || comienzo == 'promotor' || comienzo == 'manager') {
    final Fighter yo0 = nuevo(36 + r.nextInt(12))..pais = pais;
    final Manager m = Manager(name: 'Tú (Mánager)', currentFighter: yo0)
      ..opciones = opciones(r)
      ..aplicarLigas();
    m.initGlobalFighters(generateDatabase()..removeWhere((f) => f.name == yo0.name));
    m
      ..rellenarPlantillas()
      ..ponerMundoAlDia();
    if (comienzo == 'entrenador') {
      final e = entrenadorLibre(
          nombre: 'Juan Prueba',
          edad: yo0.age,
          pasado: PasadoDeEntrenador.values[r.nextInt(PasadoDeEntrenador.values.length)],
          especialidad: kEspecialidadesDeEntrenador.keys.elementAt(r.nextInt(kEspecialidadesDeEntrenador.length)),
          ano: m.year);
      m.empezarComoEntrenadorLibre(e, pais: pais);
      final l = m.candidatosAPupiloAhora(rng: r);
      m.empezarComoEntrenador(l[r.nextInt(l.length)]);
    } else {
      m
        ..marcarNovedadesAlDia()
        ..isRetired = true
        ..money = 150000
        ..paisDelJugador = pais
        ..segundaVida = SegundaVida(desde: m.year, fama: 10 + r.nextInt(40));
      comienzo == 'promotor' ? m.empezarComoPromotor(plantillaInicial: r.nextInt(3)) : m.empezarComoManager(clientesIniciales: r.nextInt(3));
    }
    return m;
  }

  if (comienzo == 'existente') {
    final base = generateDatabase().where((f) => f.weightClass == peso && f.age >= 20 && f.age <= 30 && f.wins > 3).toList();
    final Fighter yo0 = base[r.nextInt(base.length)];
    final Manager m = Manager(name: 'Tú (Mánager)', currentFighter: yo0)
      ..opciones = opciones(r)
      ..aplicarLigas()
      ..empezarConPeleadorExistente();
    _iniciar(m, peso);
    return m;
  }

  final int edad = d == null ? 18 + r.nextInt(8) : max(edadMinimaEn(d), 14 + r.nextInt(14));
  final Fighter yo0 = nuevo(edad)..empezarCarrera();
  yo0.socialMediaFollowers = 300 + r.nextInt(400);
  final Manager m = Manager(name: 'Tú (Mánager)', currentFighter: yo0)
    ..opciones = opciones(r)
    ..aplicarLigas()
    ..paisDelJugador = pais
    ..deporteInicial = d
    ..carreraNueva = d == null;
  _iniciar(m, peso);
  return m;
}

/// Lo que hace la pantalla principal al abrir una partida nueva.
void _iniciar(Manager m, String peso) {
  if (m.currentGym == null && m.playerGym == null) m.currentGym = m.estaCerrado(starterGym) ? m.gimnasiosAbiertos.first : starterGym;
  // El mundo entero, como en el juego: con un solo peso, cambiar de categoría
  // dejaba las promotoras vacías y salían fallos que no existen.
  m.initGlobalFighters(generateDatabase()..removeWhere((f) => f.name == m.currentFighter.name));
  m
    ..marcarNovedadesAlDia()
    ..rellenarPlantillas()
    ..ponerMundoAlDia()
    ..respetarPuestoDelJugador();
  if (m.deporteInicial case final d?) {
    m
      ..deporteInicial = null
      ..empezarEn(d);
  }
  m.asegurarPlanDelPrincipal();
  if (m.campTrainSkills.isEmpty) m.campTrainSkills.add(m.seEntrena(kJab) ? kJab : m.loQueTocaEntrenar(cuantas: 1).first);
  m.currentFighter.initSubSkills();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final e = Platform.environment;
  final List<String> comienzos = (e['COMIENZO'] ?? 'mma').split(',');
  final int semilla = int.parse(e['SEMILLA'] ?? '1'), cuantas = int.parse(e['CUANTAS'] ?? '1'), anos = int.parse(e['ANOS'] ?? '12');
  final int minutos = int.parse(e['MINUTOS'] ?? '20');
  test('vidas', () async {
    final reloj = Stopwatch()..start();
    final File salida = File(e['SALIDA'] ?? 'build/vidas.txt')..createSync(recursive: true);
    final List<String> resumen = [];
    void volcar() {
      final l = casos.entries.toList()..sort((a, b) => b.value.$1.compareTo(a.value.$1));
      salida.writeAsStringSync('${resumen.join('\n')}\n\n${[for (final x in l) '!! x${x.value.$1} ${x.key}\n     ${x.value.$2}'].join('\n')}\n');
    }

    int hechas = 0;
    for (int s = semilla; s < semilla + cuantas; s++) {
      for (final c in comienzos) {
        if (reloj.elapsed.inMinutes >= minutos) break;
        sembrarAzar(s * 101 + c.hashCode % 977);
        SharedPreferences.setMockInitialValues({});
        Vida? v;
        try {
          v = Vida(crear(c, s), c, s);
          await v.jugar(anos);
          await v.guardarYCargar();
        } catch (x, st) {
          final k = 'EXCEPCIÓN en la vida $c: ${'$x'.split('\n').first}';
          casos[k] = ((casos[k]?.$1 ?? 0) + 1, casos[k]?.$2 ?? '[$c $s] $x\n${st.toString().split('\n').take(10).join('\n')}\n       antes: ${v?.diario.join(' · ')}');
        }
        hechas++;
        if (v != null) {
          final m = v.m;
          resumen.add('== $c $s: ${m.year} edad ${m.currentFighter.age} ${m.currentFighter.recordString} peleas jugadas ${v._peleas} vive de ${m.deportePrincipal?.name ?? 'jaula'}'
              '${m.isRetired ? ' retirado' : ''}${m.entrenando ? ' entrenando' : ''} cargas ${v._guardados} cambios ${[for (final h in v.hechos.entries) if (h.key.startsWith('vivir de') || h.key.startsWith('entrar por') || h.key.startsWith('aceptar el salto') || h.key == 'retirarse' || h.key == 'volver a pelear' || h.key == 'hacerse entrenador') '${h.key}×${h.value}'].join(', ')}');
        }
        volcar();
      }
    }
    sembrarAzar(null);
    volcar();
    print('$hechas vidas, ${casos.length} cosas distintas');
  }, timeout: const Timeout(Duration(minutes: 50)));
}
