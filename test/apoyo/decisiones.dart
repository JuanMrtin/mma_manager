// Lo que comparten las pruebas de las decisiones: abrir una partida, dejarla
// lista para cada historia y mirar qué ha cambiado.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/archivo.dart' show TipoDeHecho;
import 'package:mma_manager/caracter.dart';
import 'package:mma_manager/idas_y_vueltas.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/peso.dart' show categoriaVecina;
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/reputaciones.dart';
import 'package:mma_manager/reportajes.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/separacion.dart';
import 'package:mma_manager/shop.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> abrir() async {
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  return (await SaveGame.load())!;
}

Gym gimnasio(String clave) => availableGyms.firstWhere((g) => g.clave == clave);

Fighter rivalDe(Manager m, [int i = 0]) {
  final l = [
    for (final x in m.getLeagueRanking(m.currentLeague!))
      if (x.name != m.currentFighter.name && !m.companeros.contains(x.name)) ?m.delMundo(x.name),
  ];
  return l[min(i, l.length - 1)];
}

/// Deja la partida lista para que [t] pueda empezar.
void preparar(Manager m, TipoDeHistoria t, int n) {
  final f = m.currentFighter;
  m
    ..pendingEvent = null
    ..week = 5
    ..currentOffer = null
    ..scheduledFight = null
    ..rivalPedido = null
    ..fatigue = 10
    ..injuredWeeks = 0
    ..money = t == TipoDeHistoria.contratoFijo || t == TipoDeHistoria.clasesDeNoche || n % 4 == 0 ? 20000 : 900000
    ..isRetired = false
    ..isProfessional = true
    ..playerGym = null
    ..fightsLeftOnContract = 4
    ..promoterSatisfaction = 60
    ..deSparring = null
    ..currentStaff = availableStaff.first
    ..mejorasDeSucesos = (0, 0);
  m.patrimonio.casaDeTusPadres = false;
  m.historias = Historias();
  m.consecuencias = Consecuencias();
  // Los que cerraron en la de antes, abiertos otra vez.
  for (final g in m.gimnasios.casas.values) {
    g.cerrado = 0;
  }
  m.calorDeRivalidad.clear();
  // Otro mes: el archivo no apunta dos veces el mismo hecho en el mismo mes.
  if (++m.month > 12) {
    m
      ..month = 1
      ..year += 1;
  }
  f
    ..age = 27
    ..morale = 60
    ..discipline = 70
    ..winStreak = 3
    ..potentialCap = 85
    ..chronicInjuries.clear()
    ..weightClass = _peso ??= f.weightClass
    ..socialMediaFollowers = t == TipoDeHistoria.contratoFijo ? 9000 : 200000;
  m.casa = TuGente()..gestos[Mirada.gimnasio] = t == TipoDeHistoria.teEchan ? -9 : 0;
  m.vida = Vida(estado: n.isEven ? EstadoSentimental.casado : EstadoSentimental.pareja, pareja: 'Laura', hijos: 1, nacimientos: [m.year - 8], tension: 60);
  if (t == TipoDeHistoria.trasLaRuptura) {
    m.asegurarLosTuyos();
    m.acabarConTuPareja();
  }
  m.asegurarLosTuyos();
  for (final c in m.casa.todos) {
    if (c.papel != Papel.hijo) c.cerca = 60;
  }
  if (!m.casa.todos.any((c) => c.papel.hermanos && c.edad(m.year) >= 24 && c.edad(m.year) <= 33)) {
    m.casa.todos.removeWhere((c) => c.papel.hermanos);
    m.casa.todos.add(Cercano(clave: 'cerca.hermano', nombre: 'Pablo', papel: Papel.hermano, nacio: m.year - 26, oficio: Oficio.obra, semilla: 5, salud: 80, cerca: 60));
  }
  // El del barrio tiene su propia historia (elPrimerGimnasio).
  final bool barrio = n % 3 == 0 && t != TipoDeHistoria.cierraTuGimnasio && t != TipoDeHistoria.nuevoDueno;
  m.currentGym = gimnasio(barrio ? 'gimnasio.barrio' : 'gimnasio.iberia');
  m.rehacerElEquipo(const []);
  m.mesesEnElGimnasio;
  m.consecuencias.gimnasioDesde = m.mesDeHoy - 30;
  final Fighter c = m.equipo.first;
  switch (t) {
    case TipoDeHistoria.elProdigio:
      c.age = 20;
    case TipoDeHistoria.ultimoCampamento:
      c.age = 36;
    case TipoDeHistoria.nueveHoras:
      m.month = const [12, 1, 2, 3][n % 4];
      final Fighter x = rivalDe(m, n % 6);
      if (!m.rivals.contains(x.name)) m.rivals.add(x.name);
    case TipoDeHistoria.seLeOlvida:
      m.casa.todos
        ..removeWhere((c) => c.papel == Papel.mentor)
        ..add(Cercano(clave: 'cerca.mentor', nombre: 'Ramón', papel: Papel.mentor, nacio: m.year - 70, oficio: Oficio.gimnasio, semilla: 9, salud: 80, cerca: 60));
    case TipoDeHistoria.contratoFijo:
      m.activeSponsors.clear();
    case TipoDeHistoria.seVaConTuPlan || TipoDeHistoria.laBoda || TipoDeHistoria.noMira:
      final int mes = m.month == 12 ? 1 : m.month + 1;
      m.scheduledFight = ScheduledFight(rivalDe(m, n % 5), 1, mes, m.month == 12 ? m.year + 1 : m.year, 10000);
      for (int i = 0; i < 12; i++) {
        final Fighter x = rivalDe(m, 6 + i)..weightClass = f.weightClass;
        if (!m.companeros.contains(x.name)) m.companeros.add(x.name);
      }
    case TipoDeHistoria.duermeEnElGimnasio:
      c.age = 21;
    case TipoDeHistoria.marcaYAmigo:
      m.activeSponsors
        ..clear()
        ..add(ActiveSponsorContract(Sponsor('Marca Prueba', '', 1500, 0), 12, 12, m.month, m.year));
    case TipoDeHistoria.noLePagan:
      c.leagueTag = rivalDe(m).leagueTag;
    case TipoDeHistoria.rivalEnCasa:
      final Fighter x = rivalDe(m, n % 6);
      if (!m.rivals.contains(x.name)) m.rivals.add(x.name);
      if (n % 5 == 0) m.playerGym = PlayerGym(name: 'La Forja');
    case TipoDeHistoria.victoriaDiscutida:
      f.history.insert(0, FightRecord(opponentName: rivalDe(m, n % 6).name, result: 'W', method: 'Decisión Dividida', round: 3, leagueName: '', ano: m.year, mes: m.month));
    case TipoDeHistoria.seInunda:
      m.playerGym = PlayerGym(name: 'La Forja', facilities: [availableFacilities[4], availableFacilities[0]]);
    case TipoDeHistoria.agenteDosLados:
      m.agentContract = AgentContract(agent: availableAgents[1 + n % 3], monthsRemaining: 10, monthsTotal: 12);
    default:
      break;
  }
}

/// Tu peso: alguna decisión te lo cambia.
String? _peso;

void pasaElTiempo(Manager m, Historia h, int n) {
  h.toca = 0;
  switch (h.tipo) {
    case TipoDeHistoria.seVaConTuPlan || TipoDeHistoria.noMira:
      final String riv = m.scheduledFight?.opponent.name ?? rivalDe(m).name;
      m.scheduledFight = null;
      m.currentFighter.history.insert(0, FightRecord(opponentName: riv, result: n % 3 == 0 ? 'L' : 'W', method: 'KO', round: 1, leagueName: '', ano: m.year, mes: m.month));
    case TipoDeHistoria.teEchan:
      m.consecuencias.vetado.clear();
    case TipoDeHistoria.crisis:
      m.vida.tension = n % 3 == 0 ? 20 : 80;
    default:
      break;
  }
}

/// Lo que puede cambiar una decisión, con su nombre.
Map<String, Object?> estadoDe(Manager m) {
  final f = m.currentFighter;
  final c = m.consecuencias;
  return {
    'dinero': m.money, 'fatiga': m.fatigue, 'baja': m.injuredWeeks, 'moral': f.morale, 'disciplina': f.discipline,
    'cardio': f.cardio, 'mandíbula': f.chin, 'iq': f.fightIq, 'techo': f.potentialCap, 'habilidades': f.subSkills, 'fans': f.socialMediaFollowers, //
    for (final e in c.toJson().entries) 'c.${e.key}': e.value,
    'equipo': m.companeros, 'gimnasio': m.currentGym?.clave, 'calor': m.calorDeRivalidad, 'rivales': m.rivals, 'pide': m.rivalPedido,
    'tensión': m.vida.tension, 'pareja': m.vida.pareja, 'casa': m.vida.toJson(),
    'los tuyos': [for (final x in m.casa.todos) [x.nombre, x.cerca, x.salud]], 'gestos': {for (final g in m.casa.gestos.entries) g.key.name: g.value},
    'carácter': m.casa.manera.toString(),
    'kilos': f.currentWeightKg, 'parado': m.avancesParado, 'pelea en': m.scheduledFight == null ? 0 : m.weeksUntilFight(),
    'rival': m.scheduledFight?.opponent.name, 'bolsa': m.scheduledFight?.basePurse, 'agente': m.agentContract?.agent.name,
    'marcas': [for (final s in m.activeSponsors) s.sponsor.name], 'promotora': m.promoterSatisfaction, 'crónicas': [for (final x in f.chronicInjuries) '${x.location.name} ${x.severity.name}'],
    'entrenador': m.entrenadorPrincipal?.nombre, 'sin entrenador': m.sinEntrenador, 'liga': m.currentLeague?.acronym, 'peso': f.weightClass,
    'retirado': m.isRetired, 'puesto': f.rank, 'país': f.pais, 'peleas de contrato': m.fightsLeftOnContract, 'revancha': m.revanchaPorElTitulo, 'sin ofertas': m.avancesSinOfertas,
    'no llaman': [for (final l in availableLeagues) if (m.noTeLlama(l)) l.acronym], 'local': m.playerGym?.name,
    'apodo': f.nickname, 'carta': m.consecuencias.deQue['carta'], 'nunca': [...m.consecuencias.nuncaContra], 'reportajes': m.reportajes.length,
    'contrato': m.currentContractPurse, 'oferta': m.currentLeagueOffer?.league.name,
  };
}

String fotoDe(Manager m) => jsonEncode(estadoDe(m));

/// Lo que ha cambiado de [a] a [b], en una línea.
String diferencia(Map<String, Object?> a, Map<String, Object?> b) {
  String corto(Object? x) {
    final String t = x is String ? x : jsonEncode(x);
    return t.length > 110 ? '${t.substring(0, 110)}…' : t;
  }

  return [
    for (final k in {...a.keys, ...b.keys})
      if (jsonEncode(a[k]) != jsonEncode(b[k]))
        if (a[k] is num && b[k] is num)
          '$k ${(b[k]! as num) - (a[k]! as num) > 0 ? '+' : ''}${((b[k]! as num) - (a[k]! as num)).toStringAsFixed(0)}'
        else if (const {'habilidades', 'los tuyos'}.contains(k))
          k
        else
          '$k: ${corto(b[k])}',
  ].join(' | ');
}

/// Lo que la frase dice que ha pasado y en la partida no ha pasado. [antes]: la
/// foto de antes de decidir (`fotoDe`).
List<String> loQueNoSeCumple(Manager m, String dice, String antes) {
  final f = m.currentFighter;
  final List<String> mal = [];
  void pide(Pattern frase, bool cumple, String que) {
    if (dice.contains(frase) && !cumple) mal.add(que);
  }

  String? tras(String re) => RegExp(re).firstMatch(dice)?.group(1);
  // El entrenador se va de verdad, y te toca elegir a otro.
  pide('Tu esquina se queda vacía', m.sinEntrenador && m.entrenadorPrincipal == null, 'sigue habiendo entrenador');
  pide('Tu esquina se queda vacía', m.tecnicos.aspirantes.length >= 2, 'no hay entre quién elegir');
  if (tras(r'Desde hoy te entrena ([^\n]+)\.') case final String x) {
    if (m.entrenadorPrincipal?.nombre != x) mal.add('no te entrena $x');
  }
  if (tras(r'Desde hoy peleas en ([^\n]+?)[.,]') case final String x) {
    if (m.currentLeague?.name != x) mal.add('no peleas en $x sino en ${m.currentLeague?.name}');
  }
  if (tras(r'(?:Desde hoy entrenas en|Vuelves a entrenar en) ([^\n]+?)[.,]') case final String x) {
    if (m.currentGym?.name != x) mal.add('no entrenas en $x sino en ${m.currentGym?.name}');
  }
  if (tras(r'Bajas al puesto (\d+)') case final String x) {
    if (f.rank != int.parse(x)) mal.add('tu puesto es ${f.rank}, no $x');
  }
  pide(RegExp(r'categoría por (encima|debajo)|categoría más arriba|tu categoría de siempre'), !antes.contains('"${f.weightClass}"'), 'la categoría es la misma');
  pide(RegExp('sin promotora|Dejas la acreditación|romper tu contrato, y lo hace'), m.currentLeague == null, 'sigues teniendo promotora');
  pide(RegExp('Te quedas sin agente|sin agente\\.'), m.agentContract == null, 'sigues teniendo agente');
  pide('Lo dejáis', !m.vida.conPareja, 'seguís juntos');
  // Las de lib/historias_de_la_vida.dart.
  pide('Vais a ser padres', m.vida.bebeEnCamino > 0, 'no viene nadie');
  pide(RegExp('de manutención hasta que'), m.vida.manutencion > 0 && m.hijosFueraDeCasa.isNotEmpty, 'no pagas nada por tus hijos');
  pide(RegExp('Viven contigo|no pagas manutención'), m.hijosFueraDeCasa.isEmpty && m.vida.manutencion == 0, 'siguen fuera de casa');
  pide(RegExp('Lo ganado hasta hoy sigue siendo de los dos'), m.vida.regimen == Regimen.separacion && m.vida.deElla >= 0, 'seguís en gananciales');
  pide(RegExp('Lo que ganes desde hoy es de los dos'), m.vida.regimen == Regimen.gananciales && m.vida.deElla == 0, 'no habéis vuelto a gananciales');
  pide(RegExp('por alguien que esté en casa a esa hora'), m.consecuencias.pagos.any((p) => p.concepto == 'Las tardes en casa'), 'no pagas a nadie');
  pide(RegExp('[Ss]eguís en gananciales'), m.vida.regimen == Regimen.gananciales, 'tenéis separación');
  pide('Ya no le pagas nada', !m.consecuencias.pagos.any((p) => p.concepto.contains('inversor')), 'sigues pagando');
  if (tras(r'Se queda en \$([\d.,]+) al mes') != null && m.vida.manutencion == 0) mal.add('no pagas manutención');
  pide(RegExp(r'^\S* ?Firmad|pelea está firmada|pelea ya está firmada|tienes tu pelea por el cinturón', multiLine: true), m.scheduledFight != null, 'no hay pelea firmada');
  pide(RegExp(r'llegarás algo peor a las peleas'), m.castigoPorLoQueArrastras > 0, 'no llegas peor');
  pide('Esa lesión se queda contigo', f.chronicInjuries.isNotEmpty, 'no hay lesión');
  pide(RegExp(r'días de baja|de baja y|de baja\.|Tres semanas sin entrenar|de reposo'), m.injuredWeeks > 0, 'no hay baja');
  pide(RegExp('Medio año sin entrenar|de sanción|Tres meses\\. Deberían'), m.parado != null, 'no estás parado');
  pide(RegExp('mejora más (deprisa|despacio)'), m.consecuencias.rachas.any((r) => r.area.isNotEmpty), 'nada mejora distinto');
  pide(RegExp('[Tt]ardarán en volver a llamarte|próxima llamada tardará|cinco meses sin pelea|Pasarán meses sin llamarte|Cinco meses sin una llamada'), m.avancesSinOfertas > 0, 'siguen llamando');
  pide(RegExp('No volverán a escribir|No habrá tercera|No habrá un tercero|llaman al siguiente de la lista'), availableLeagues.any(m.noTeLlama), 'esa puerta sigue abierta');
  if (tras(r'^([^\n]+?) firma con tu promotora') case final String x) {
    if (m.delMundo(x)?.leagueTag != rivalDe(m).leagueTag) mal.add('$x no ha firmado');
  }
  pide('ya sabe cómo te mueves', m.consecuencias.teConocen.isNotEmpty, 'no sabe nada de ti');
  pide(RegExp('^[A-Z]\\S+ \\S+( \\S+)? no vuelve\\.\$|ya no entrena aquí|Se lleva la chaqueta|Su percha se queda vacía', multiLine: true), m.consecuencias.seFueron.isNotEmpty, 'sigue en el gimnasio');
  pide('una categoría más arriba', f.rank != 0, 'sigues de campeón');
  pide(RegExp('kilos más en la báscula|kilos menos en la báscula'), !antes.contains('"kilos":${f.currentWeightKg},'), 'pesas lo mismo');
  pide(RegExp('Será tu próxima pelea|la próxima es contra'), m.rivalPedido != null && m.peleaHablada(m.rivalPedido!), 'esa pelea no está hablada');
  pide('no volverá a abrir', m.consecuencias.cerrados.isNotEmpty, 'el gimnasio sigue abierto');
  if (tras(r'ya puedes volver a ([^\n]+)\.') case final String x) {
    if (!m.sePuedeEntrenarEn(availableGyms.firstWhere((g) => g.name == x))) mal.add('no te dejan entrar en $x');
  }
  if (tras(r'\. (?!El lunes)([^\n.]+) vuelve a entrenar contigo') case final String x) {
    if (!m.companeros.contains(x)) mal.add('$x no está en el gimnasio');
  }
  // Las de lo que quiere cada uno (lib/historias_de_metas.dart).
  if (tras(r'^(?:La promotora escribe tu nombre|La promotora no se lo piensa): ([^\n]+?), por el cintur') case final String x) {
    if (!m.peleaHablada(x)) mal.add('la pelea con $x no está hablada');
  }
  pide('Será vuestra próxima pelea', m.rivalPedido != null && m.peleaHablada(m.rivalPedido!), 'esa pelea no está hablada');
  pide(RegExp('vacía la taquilla|no vuelve por el gimnasio'), m.consecuencias.seFueron.isNotEmpty, 'sigue en el gimnasio');
  if (tras(r'([^\n]+?) es el siguiente en la lista') case final String x) {
    final String quien = x.split('. ').last;
    if (m.delMundo(quien)!.rank > 1) mal.add('$quien no es el siguiente');
  }
  if (RegExp(r'^([^\n]+?) ya es de ([^\n]+)\.$', multiLine: true).firstMatch(dice) case final Match x) {
    if (m.delMundo(x.group(1)!)?.leagueTag == 'CFF') mal.add('${x.group(1)} sigue donde estaba');
  }
  if (tras(r'tienes un contrato de ([^\n]+) en la mesa') case final String x) {
    if (m.currentLeagueOffer?.league.name != x) mal.add('no hay contrato de $x');
  }
  // Las de tu nombre (lib/historias_con_nombre.dart).
  if (tras(r'(?:en los carteles eres|vuelves a ser|alguien dice) «([^»]+)»') case final String x) {
    if (f.nickname != x) mal.add('no te llaman $x sino ${f.nickname}');
  }
  if (tras(r'([^\n.]+) ya es de tu peso') case final String x) {
    if (m.delMundo(x.trim())?.weightClass != f.weightClass) mal.add('$x no es de tu peso');
  }
  if (tras(r'([^\n.]+) lo deja para siempre') case final String x) {
    if (m.delMundo(x) != null || m.reserva.any((e) => e.f.name == x)) mal.add('$x sigue peleando');
  }
  if (RegExp(r'^([^\n]+?) firma con ([^\n]+?)\. Será', multiLine: true).firstMatch(dice) case final Match x) {
    if (m.delMundo(x.group(1)!) == null) mal.add('${x.group(1)} no ha vuelto');
    if (!m.peleaHablada(x.group(1)!)) mal.add('la pelea con ${x.group(1)} no está hablada');
  }
  pide('nunca entre vosotros', m.consecuencias.nuncaContra.isNotEmpty, 'os pueden poner juntos');
  pide('Te suben la bolsa', !antes.contains('"contrato":${m.currentContractPurse},'), 'cobras lo mismo');
  // Las de lib/historias_a_la_larga.dart.
  pide('ya es tu hijo', m.vida.hijos == 1 && m.casa.porClave('hijo.0') != null, 'no tienes ningún hijo');
  pide(RegExp('estará meses sin entrenar'), m.consecuencias.deBaja.isNotEmpty, 'sigue entrenando');
  pide('entrena contigo desde hoy', dice.split('\n').any((l) => m.companeros.any(l.contains)), 'no está en el gimnasio');
  pide('Ahora sabes lo que', m.scheduledFight?.videoDelRival ?? false, 'no sabes nada de él');
  if (tras(r'se retrasa (un mes|hasta que puedas)') != null) {
    final int de = int.parse(RegExp(r'"pelea en":(-?\d+)').firstMatch(antes)!.group(1)!);
    if (m.weeksUntilFight() <= de) mal.add('la pelea sigue en su fecha');
  }
  if (tras(r'Tienes (tres|dos) peleas más por cumplir') ?? tras(r'tienes (tres|dos) peleas más por cumplir') case final String x) {
    final int de = int.parse(RegExp(r'"peleas de contrato":(\d+)').firstMatch(antes)!.group(1)!);
    if (m.fightsLeftOnContract != de + (x == 'tres' ? 3 : 2)) mal.add('debes ${m.fightsLeftOnContract} peleas y debías $de');
  }
  if (tras(r'Vuelves (\d+) días antes') case final String x) {
    final int de = int.parse(RegExp(r'"baja":(\d+)').firstMatch(antes)!.group(1)!);
    if (de * 2 - m.injuredWeeks * 2 != int.parse(x)) mal.add('la baja no baja $x días');
  }
  pide('lesiones viejas deja de molestar', '"crónicas":${jsonEncode([for (final x in f.chronicInjuries) '${x.location.name} ${x.severity.name}'])}'.length < RegExp(r'"crónicas":\[[^\]]*\]').firstMatch(antes)!.group(0)!.length, 'sigues con las mismas lesiones');
  pide(RegExp('[Pp]agas \\S+ al mes|Le pagas \\S+ al mes|Cobra \\S+ al mes|Son \\S+ al mes|Cobras \\S+ al mes'), m.consecuencias.pagos.isNotEmpty || m.vida.manutencion > 0 || m.activeSponsors.isNotEmpty, 'no hay ningún pago al mes');
  pide('se queda sin trabajo', m.casa.estan.any((c) => c.oficio == Oficio.buscando), 'sigue trabajando');
  pide(RegExp('Un mes sin entrenar|Medio año sin entrenar|Doce días|Dieciséis días|Diez días sin|Cuarenta días sin'), m.parado != null, 'sigues entrenando');
  pide(RegExp('al mes'), m.consecuencias.toJson().isNotEmpty || m.activeSponsors.isNotEmpty, 'no se paga nada');
  return mal;
}

League? _liga;
String? _pesoDeSiempre;
String? _pais;

/// A quién se le cambió el peso y la promotora para una prueba, y qué tenía: se
/// le devuelve en la siguiente, o el gimnasio se queda sin gente.
final Map<Fighter, (String, String)> _comoEstaban = {};

/// Pone la partida en la situación que pide [t].
void situar(Manager m, TipoDeHistoria t, int n) {
  for (final MapEntry(key: c, value: (peso, liga)) in _comoEstaban.entries) {
    c
      ..weightClass = peso
      ..leagueTag = liga;
  }
  _comoEstaban.clear();
  final f = m.currentFighter;
  _liga ??= m.currentLeague;
  _pesoDeSiempre ??= f.weightClass;
  _pais ??= f.pais;
  m
    ..scheduledFight = null
    ..currentLeagueOffer = null
    ..revanchaPorElTitulo = null
    ..retirementReason = ''
    ..suspensionMedica = 0
    ..vaPorElDobleCinturon = false
    ..ultimoCambioDeCategoria = 0
    ..currentLeague = _liga
    ..currentContractPurse = 20000
    ..rachaParaVolver.clear();
  m.rangosEnOtrosPesos.clear();
  m.leagueChampions.removeWhere((_, c) => c.fighterName == f.name);
  m.activeSponsors.clear();
  m.rivals.removeWhere((x) => x.isNotEmpty);
  m.cambiarDePais(_pais ?? 'España');
  m.isRetired = false;
  f
    ..weightClass = _pesoDeSiempre!
    ..rank = 6
    ..wins = 14
    ..losses = 2
    ..currentWeightKg = 0
    ..masaMagraKg = 0;
  preparar(m, t, n);
  f.weightClass = _pesoDeSiempre!;
  m.tecnicos
    ..enGimnasio.clear()
    ..aspirantes.clear()
    ..oferta = null
    ..acabo = null;
  m.fightsLeftOnContract = 4;
  if (m.entrenadorPrincipal case final e?) m.estadoDe(e.nombre).meses = 20;
  void pelea(Fighter x, int avances) {
    final int d = m.currentAbsWeek + avances;
    m.scheduledFight = ScheduledFight(x, 1, 1, m.year, 20000);
    // La fecha, contando avances.
    int s = m.week + avances, mes = m.month, ano = m.year;
    while (s > 15) {
      s -= 15;
      if (++mes > 12) {
        mes = 1;
        ano++;
      }
    }
    m.scheduledFight = ScheduledFight(x, s, mes, ano, 20000);
    expect(m.weeksUntilFight(), greaterThan(0), reason: '$d');
  }

  FightRecord ayer(String r, String como) =>
      FightRecord(opponentName: rivalDe(m, 3).name, result: r, method: como, round: 1, leagueName: '', ano: m.year, mes: m.month);
  switch (t) {
    case TipoDeHistoria.teSupera:
      f.setAll(66);
      for (final c in m.equipo) {
        c.setAll(74);
      }
    case TipoDeHistoria.luchaFloja:
      f.setAll(70);
      for (final k in kSubSkillsByCategory['grappling']!) {
        f.subSkills[k] = 55;
      }
      f.syncStatsFromSubSkills();
    case TipoDeHistoria.elGrecorromano:
      f.setAll(70);
    case TipoDeHistoria.seJubila:
      final e = m.entrenadorPrincipal!;
      m.year = e.nacio + 62;
    case TipoDeHistoria.acapara:
      for (final c in m.equipo) {
        c.age = 20;
      }
    case TipoDeHistoria.contratoDeTuVida || TipoDeHistoria.otroContinente || TipoDeHistoria.ultimoTren:
      m
        ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == (t == TipoDeHistoria.contratoDeTuVida ? 'CFF' : 'KSV'))
        ..fightsLeftOnContract = n.isEven ? 1 : 0;
    case TipoDeHistoria.elInvicto:
      for (int i = 0; i < 5; i++) {
        rivalDe(m, 2 + i)
          ..wins = 11
          ..losses = 0
          ..weightClass = f.weightClass
          ..setAll(f.mediaGeneral + 2);
      }
    case TipoDeHistoria.rivalFacil:
      f.setAll(78);
      f.takedownDefense = 60;
      for (int i = 0; i < 5; i++) {
        rivalDe(m, 2 + i)
          ..setAll(66)
          ..grappling = 72;
      }
    case TipoDeHistoria.elPesoPuede:
      f
        ..currentWeightKg = 90
        ..masaMagraKg = 80;
    case TipoDeHistoria.tituloRoto:
      f.rank = 1;
      pelea(rivalDe(m)..rank = 0, 10);
    case TipoDeHistoria.justoAntes:
      pelea(rivalDe(m, 5), 6);
    case TipoDeHistoria.alLimite:
      pelea(rivalDe(m, 5), 18);
    case TipoDeHistoria.conTuFamilia || TipoDeHistoria.noGanes:
      f.rank = 9;
      pelea(rivalDe(m, 4)..socialMediaFollowers = 900000, 9);
    case TipoDeHistoria.primerKo:
      f
        ..losses = 1
        ..history.insert(0, ayer('L', 'KO'));
    case TipoDeHistoria.teHacesViral:
      f.history.insert(0, ayer('W', 'KO'));
    case TipoDeHistoria.sinGanas:
      f.morale = 30;
    case TipoDeHistoria.elAmigoPeleador:
      m.casa.todos
        ..removeWhere((c) => c.papel == Papel.amigo)
        ..add(Cercano(clave: 'cerca.amigo', nombre: 'Lolo', papel: Papel.amigo, nacio: m.year - 27, oficio: Oficio.obra, semilla: 3, salud: 80, cerca: 60));
    case TipoDeHistoria.elJovenAspira:
      // El cinturón es tuyo: quien lo tenía pasa a primero.
      rivalDe(m).rank = 1;
      final String clave = '${m.currentLeague!.acronym}_${f.weightClass}';
      m.leagueChampions[clave] = LeagueChampion(m.currentLeague!.acronym, f.weightClass, f.name, monthWon: 1, yearWon: m.year - 2);
      f
        ..rank = 0
        ..age = 35;
      for (int i = 0; i < 4; i++) {
        rivalDe(m, 2 + i)
          ..age = 23
          ..wins = 9
          ..losses = 0;
      }
    case TipoDeHistoria.loCronico:
      f.chronicInjuries.add(ChronicInjury(InjuryLocation.rodilla, InjurySeverity.values[n % 3]));
    case TipoDeHistoria.demasiadosGolpes:
      f.age = 31;
    case TipoDeHistoria.soloUnaMarca:
      m
        ..firmarMarca('Una', '', 400, 12)
        ..firmarMarca('Dos', '', 500, 12);
    case TipoDeHistoria.talentoDeOtro:
      m.mundo.where((x) => x.weightClass == f.weightClass && !m.companeros.contains(x.name)).take(30).forEach((x) => x
        ..age = 19
        ..wins = 4
        ..losses = 1
        ..pais = m.paisDelJugador);
    case TipoDeHistoria.lejosDeCasa:
      f.setAll(75);
      for (int i = 0; i < 5; i++) {
        rivalDe(m, 2 + i).setAll(75);
      }
    case TipoDeHistoria.antiguoRival:
      final Fighter x = m.mundo.firstWhere((x) => x.weightClass == f.weightClass && !m.companeros.contains(x.name) && x.rank != 0 && x.name != f.name && x.history.isNotEmpty);
      x
        ..age = 34
        ..history.insert(0, ayer('L', 'KO'));
      f.history.insert(0, FightRecord(opponentName: x.name, result: 'W', method: 'KO', round: 1, leagueName: '', ano: m.year - 5, mes: 2));
    case TipoDeHistoria.laDeTuVida:
      f.age = 36;
    case TipoDeHistoria.masMusculo || TipoDeHistoria.elDeLaVelocidad:
      f.setAll(70);
    case TipoDeHistoria.cambiarDeEstilo || TipoDeHistoria.noSubeMas:
      f.setAll(74);
      f.potentialCap = 80;
      for (final k in kSubSkillsByCategory['grappling']!) {
        f.subSkills[k] = 60;
      }
      f.syncStatsFromSubSkills();
    case TipoDeHistoria.letraPequena:
      f.winStreak = 4;
    case TipoDeHistoria.elVideoDelPasillo || TipoDeHistoria.otroSobre || TipoDeHistoria.elQueEchaste || TipoDeHistoria.hijoDelRival ||
          TipoDeHistoria.seleccionDeLucha || TipoDeHistoria.sinSuelo || TipoDeHistoria.laPuertaVetada || TipoDeHistoria.dosHimnos ||
          TipoDeHistoria.laMemoria || TipoDeHistoria.alumnoDeAlli || TipoDeHistoria.laCartaAbierta:
      hazloHaceAnos(m, t);
      switch (t) {
        case TipoDeHistoria.seleccionDeLucha:
          f.setAll(72);
        case TipoDeHistoria.sinSuelo:
          f.setAll(72);
          for (final k in kSubSkillsByCategory['grappling']!) {
            f.subSkills[k] = 58;
          }
          f.syncStatsFromSubSkills();
          f.history.insert(0, ayer('L', 'Decisión'));
        case TipoDeHistoria.dosHimnos:
          f.setAll(75);
          for (int i = 0; i < 5; i++) {
            rivalDe(m, 2 + i).setAll(75);
          }
        case TipoDeHistoria.laMemoria:
          f.age = 34;
        default:
          break;
      }
    case TipoDeHistoria.soloUnHueco:
      // Por el cinturón solo se habla de quien está arriba del todo.
      f
        ..rank = 4
        ..setAll(74);
      rivalDe(m).rank = 0;
      for (final c in m.equipo) {
        c
          ..leagueTag = rivalDe(m).leagueTag
          ..weightClass = f.weightClass
          ..rank = 7
          ..setAll(73);
        m.metas[m.idDe(c)] = MetaDePersona(Meta.serCampeon, m.mesDeHoy);
      }
    case TipoDeHistoria.elCuaderno:
      f.setAll(74);
      for (final c in m.equipo) {
        c
          ..age = 22
          ..potentialCap = 88
          ..setAll(n % 3 == 0 ? 73 : 66);
      }
    case TipoDeHistoria.elGuion:
      f.setAll(rivalDe(m, 4).mediaGeneral);
    case TipoDeHistoria.seMarcha:
      m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'CFF');
      for (final c in m.equipo) {
        c
          ..leagueTag = 'CFF'
          ..rank = 9
          ..age = 27
          ..wins = 15
          ..losses = 1
          ..setAll(80);
      }
    case TipoDeHistoria.laCarta:
      f
        ..wins = 1
        ..losses = 0;
    case TipoDeHistoria.elMote:
      f.history.insertAll(0, [for (int i = 0; i < 4; i++) ayer('W', const ['KO', 'SUB', 'Decisión'][n % 3])]);
    case TipoDeHistoria.laMania:
      f.winStreak = 5;
      pelea(rivalDe(m, 5), 6);
    case TipoDeHistoria.hablaDeEl:
      m.reportajes.clear();
      deEntonces(m, rivalDe(m, n % 9), 'KO', gano: n.isEven);
    case TipoDeHistoria.vuelvePorTi || TipoDeHistoria.loQueLeHiciste:
      final Fighter x = m.mundo.firstWhere((x) => x.weightClass == f.weightClass && !m.companeros.contains(x.name) && x.rank != 0 && x.name != f.name && m.archivo.entre(m.tuId, m.idDe(x)).isEmpty);
      deEntonces(m, x, 'KO');
      f.setAll(70);
      x
        ..setAll(70)
        ..age = 34;
      m.recordarRetirada(x);
      m.mundo.remove(x);
      m.reserva
        ..clear()
        ..add(EnReserva(x, m.mesDeHoy - 24));
      m.entraEnElMundo(rivalDe(m, 7));
    case TipoDeHistoria.subeATuPeso:
      for (final c in m.equipo) {
        _comoEstaban[c] = (c.weightClass, c.leagueTag);
        c
          ..weightClass = categoriaVecina(f.weightClass, n.isEven ? 1 : -1)!
          ..leagueTag = rivalDe(m).leagueTag
          ..wins = 9
          ..rank = 20;
      }
    case TipoDeHistoria.medioHermano:
      _conLosTuyos(m, Papel.padre, 60);
    case TipoDeHistoria.laCasaDelPueblo:
      m.money = 900000;
    case TipoDeHistoria.unaCamaDeMas:
      m.vida
        ..hijos = 0
        ..nacimientos.clear()
        ..meses = 24;
      m.casa.todos.removeWhere((c) => c.papel == Papel.hijo);
    case TipoDeHistoria.tuMadreYEl || TipoDeHistoria.elQueSeFue:
      _conLosTuyos(m, Papel.madre, 55);
      m.casa.todos.removeWhere((c) => c.papel == Papel.padre);
    case TipoDeHistoria.elCorazon || TipoDeHistoria.cierraLaFabrica:
      _conLosTuyos(m, Papel.madre, 55, oficio: Oficio.tienda);
    case TipoDeHistoria.novecientosKm:
      _conLosTuyos(m, Papel.amigo, 27);
      if (n.isEven) pelea(rivalDe(m, 5), 20);
    case TipoDeHistoria.suPaciente:
      _conLosTuyos(m, Papel.madre, 52, oficio: Oficio.hospital);
      pelea(rivalDe(m, 5), 9);
    case TipoDeHistoria.unPlatoMas:
      f.age = 27;
      for (int i = 0; i < 6; i++) {
        final Fighter x = rivalDe(m, 2 + i);
        x
          ..age = 27
          ..weightClass = f.weightClass;
        if (x.rank == 0) x.rank = 5;
      }
    case TipoDeHistoria.seQuemaSuGimnasio:
      for (int i = 0; i < 6; i++) {
        rivalDe(m, 2 + i).weightClass = f.weightClass;
      }
    case TipoDeHistoria.deLuto || TipoDeHistoria.laLibreta:
      pelea(rivalDe(m, 4 + n % 3), 9);
    case TipoDeHistoria.quinceDias:
      m.money = 200000;
      for (final c in m.equipo) {
        c.pais = 'Brasil';
      }
    case TipoDeHistoria.suHijoNoSirve:
      m.year = max(m.year, m.entrenadorPrincipal!.nacio + 50);
    case TipoDeHistoria.desdeUnaCama:
      m.agentContract = AgentContract(agent: availableAgents[1 + n % 3], monthsRemaining: 20, monthsTotal: 24);
    case TipoDeHistoria.loVioEnTuVideo:
      f.history.insert(0, ayer('W', 'SUB'));
    case TipoDeHistoria.elAdelanto:
      m.fightsLeftOnContract = 2;
    case TipoDeHistoria.diezCentimetros:
      m.money = 20000;
    case TipoDeHistoria.elDesmayo || TipoDeHistoria.laCicatriz || TipoDeHistoria.tuDoble || TipoDeHistoria.laFactura ||
          TipoDeHistoria.videoSiete || TipoDeHistoria.laEspalda || TipoDeHistoria.laPlaza:
      hazloHaceAnos(m, t, meses: 96, quien: t == TipoDeHistoria.tuDoble ? 1 + n % 2 : 1 + n % 3);
      if (n.isEven) f.chronicInjuries.add(ChronicInjury(InjuryLocation.rodilla, InjurySeverity.values[n % 3]));
      if (t == TipoDeHistoria.elDesmayo && n % 3 == 0) pelea(rivalDe(m, 5), 20);
      if (t == TipoDeHistoria.laFactura) {
        m.injuredWeeks = 12;
        if (n % 3 != 2) m.pagarCadaMes(kSeguroMedico, -300, 100);
      }
      for (int i = 0; i < 8; i++) {
        rivalDe(m, 1 + i)
          ..age = 24
          ..winStreak = 2
          ..weightClass = f.weightClass
          ..setAll(f.mediaGeneral);
      }
    case TipoDeHistoria.seInunda:
      break;
    default:
      if (t == TipoDeHistoria.otraBandera) f.age = 28;
  }
}

/// Uno de los tuyos de [papel] y de [edad] años, en lugar del que hubiera.
void _conLosTuyos(Manager m, Papel papel, int edad, {Oficio oficio = Oficio.obra}) => m.casa.todos
  ..removeWhere((c) => c.papel == papel)
  ..add(Cercano(clave: 'cerca.${papel.name}', nombre: papel == Papel.madre ? 'Rosa' : 'Julián', papel: papel, nacio: m.year - edad, oficio: oficio, semilla: 7, salud: 80, cerca: 60));

/// Una pelea vuestra de hace cinco años.
void deEntonces(Manager m, Fighter x, String como, {bool gano = true}) => m.recordar(TipoDeHecho.pelea,
    quien: gano ? [m.tuId, x] : [x, m.tuId], org: m.currentLeague?.acronym ?? '', peso: x.weightClass, ano: m.year - 5, mes: m.month, importancia: 4, datos: {'m': como});

/// Como si años atrás hubieras decidido lo que abre [t].
void hazloHaceAnos(Manager m, TipoDeHistoria t, {int meses = 60, int quien = 0}) {
  final (String que, int deQuien) = switch (t) {
    TipoDeHistoria.elDesmayo => ('corazon', 0),
    TipoDeHistoria.laCicatriz => ('brazo', 0),
    TipoDeHistoria.tuDoble => ('escaneado', quien),
    TipoDeHistoria.laFactura => ('seguro', quien),
    TipoDeHistoria.videoSiete => ('curso', 0),
    TipoDeHistoria.laEspalda => ('tatuaje', 0),
    TipoDeHistoria.laPlaza => ('riada', 0),
    TipoDeHistoria.elVideoDelPasillo => ('sobre', 0),
    TipoDeHistoria.otroSobre => ('denuncia', 0),
    TipoDeHistoria.elQueEchaste => ('echado', m.idDe(rivalDe(m, 4))),
    TipoDeHistoria.hijoDelRival => ('ayudaste', m.idDe(rivalDe(m, 5))),
    TipoDeHistoria.seleccionDeLucha => ('lucha', 0),
    TipoDeHistoria.sinSuelo => ('soloManos', 0),
    TipoDeHistoria.laPuertaVetada => ('portazo', m.idDe(rivalDe(m, 6))),
    TipoDeHistoria.dosHimnos => ('bandera', 0),
    TipoDeHistoria.laMemoria => ('golpes', 0),
    TipoDeHistoria.laCartaAbierta => ('carta', 0),
    _ => ('fuera', 0),
  };
  m.consecuencias.huellas[que] = (m.mesDeHoy - meses, deQuien);
  if (que == 'portazo') {
    final g = availableGyms.firstWhere((g) => g.clave != m.currentGym?.clave && m.puedeCerrar(g) && !m.consecuencias.cerrados.contains(g.clave));
    m.consecuencias.deQue['portazo'] = g.clave;
    m.consecuencias.vetado[g.clave] = m.mesDeHoy + 500;
  }
  if (que == 'carta') m.consecuencias.deQue['carta'] = const ['campeon', 'igual', 'nombre>cerca.amigo', 'nombre>nadie'][m.month % 4];
  if (que == 'fuera') m.consecuencias.deQue['fuera'] = 'EE.UU.';
  if (que == 'bandera') {
    m.consecuencias.deQue['otraBandera'] = '${m.paisDelJugador}>Francia';
    m.cambiarDePais('Francia');
  }
}

extension on Fighter {
  void setAll(int v) {
    initSubSkills();
    for (final k in subSkills.keys.toList()) {
      subSkills[k] = v;
    }
    syncStatsFromSubSkills();
    striking = grappling = submissions = takedownDefense = power = cardio = chin = fightIq = v;
  }
}
