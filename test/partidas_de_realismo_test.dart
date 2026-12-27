// Las siete carreras que pide ESPECIFICACION_UNIVERSO.md (apartado 18), jugadas de
// verdad: el judoka que se pasa a la jaula, el boxeador al que llaman por su fama, el
// campeón de jiu-jitsu, los dos campeones que piden permiso, la carrera con honores y
// quien empieza perdiendo en un deporte que nadie ve.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cambio_de_deporte.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/honores.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/permisos.dart';
import 'package:mma_manager/universo.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'apoyo/vida_de_deporte.dart';

final bool _cuenta = Platform.environment['CUENTA'] != null;
void _di(String s) {
  // ignore: avoid_print
  if (_cuenta) print(s);
}

String _como(Manager m) {
  final f = m.currentFighter;
  return '${f.age} años, ${f.wins}-${f.losses} en la jaula, medias ${f.striking}/${f.grappling}/${f.submissions}/${f.takedownDefense}, ${f.socialMediaFollowers} seguidores, ${m.comoTeConocen}; '
      '${[for (final d in m.deportesTocados) '${d.deporte.name} ${d.record} ${m.nivelEn(d.deporte).round()} [${[for (final t in d.titulos) '${orgDeDeporte(t.org)!.nivel.name}${t.puesto}'].join(' ')}]'].join('; ')}';
}

bool _noSeVa(Manager m, RandomEvent e) {
  if (e.title != 'Una llamada de la jaula') return false;
  m.decidir(1);
  return true;
}

/// Una carrera que llega a [hasta], probando con otra suerte si no sale.
Manager _hasta(int semilla, Manager Function() nueva, int anos, bool Function(Manager m) hasta, {int intentos = 4}) {
  final List<String> vistas = [];
  for (int s = semilla; s < semilla + intentos; s++) {
    sembrarAzar(s);
    final m = nueva();
    final j = JuegaSolo(m, s);
    final solo = JuegaSolo(m, s, alSuceso: (e) => _noSeVa(m, e));
    for (int a = 0; a < anos && !m.isRetired; a++) {
      solo.anos(1);
      if (hasta(m)) {
        _di('semilla $s, año ${a + 1}: ${_como(m)}');
        return m;
      }
    }
    vistas.add('semilla $s: ${_como(m)}');
    _di('semilla $s: no. ${_como(m)} ${j.parados}');
  }
  fail('en $intentos carreras, ninguna llega: ${vistas.join(' || ')}');
}

/// Cumple lo que tiene firmado antes de cambiar de vida.
void _cumple(Manager m, int semilla) {
  final j = JuegaSolo(m, semilla, alSuceso: (e) => _noSeVa(m, e), busca: false);
  for (int k = 0; k < 400 && (m.scheduledFight != null || m.trabaParaDejarTuDeporte != null || m.pendingEvent != null); k++) {
    j.paso();
  }
}

bool _oro(Manager m, Deporte d, NivelDeOrg n, [int puesto = 1]) => m.fichaDe(d).titulos.any((t) => t.puesto <= puesto && orgDeDeporte(t.org)!.nivel.index >= n.index);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  tearDown(() => sembrarAzar(null));

  test('A: judoka desde los 16, medalla internacional y a la jaula', () {
    final m = _hasta(11, () => vidaEn(Deporte.judo, edad: 16, base: 58, talento: 93), 10, (m) => m.currentFighter.age >= 20 && _oro(m, Deporte.judo, NivelDeOrg.nacional) && _oro(m, Deporte.judo, NivelDeOrg.internacional, 3));
    final f = m.currentFighter;
    final int derribo = f.subSkills[kDerribo]!, jab = f.subSkills[kJab]!;
    expect(derribo, greaterThan(jab + 8), reason: 'llega sabiendo tirar y no pegar');
    _cumple(m, 4);
    final puertas = m.puertasDeLaJaula;
    expect(puertas, isNotEmpty);
    final String record = m.fichaDe(Deporte.judo).record;
    m.entrarPor(puertas.first);
    expect(m.viveDeOtroDeporte, isFalse);
    expect(m.fichaDe(Deporte.judo).record, record, reason: 'el historial se queda');
    expect(m.universo.jaula, lessThan(60), reason: 'le falta oficio en la jaula');
    JuegaSolo(m, 5).anos(3);
    _di('tres años después: ${_como(m)} jaula ${m.universo.jaula.round()}');
    expect(f.wins + f.losses, greaterThan(2));
    expect(f.subSkills[kDerribo]!, greaterThan(derribo - 8), reason: 'lo del judo no se le olvida de golpe');
    expect(f.subSkills[kJab]!, greaterThanOrEqualTo(jab), reason: 'de pie, aprende');
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('B: de amateur a campeón de boxeo, y le llama la UFA', () {
    final m = _hasta(21, () {
      final m = vidaEn(Deporte.boxeoAmateur, edad: 17, base: 66, talento: 95);
      return m;
    }, 3, (m) => m.currentFighter.age >= 19 && m.fichaDe(Deporte.boxeoAmateur).v >= 5);
    _cumple(m, 6);
    m.vivirDe(Deporte.boxeo);
    expect(m.deportePrincipal, Deporte.boxeo);
    final solo = JuegaSolo(m, 3, alSuceso: (e) => _noSeVa(m, e));
    for (int a = 0; a < 11 && !_oro(m, Deporte.boxeo, NivelDeOrg.internacional); a++) {
      solo.anos(1);
    }
    _di(_como(m));
    expect(_oro(m, Deporte.boxeo, NivelDeOrg.internacional), isTrue);
    m.currentFighter.socialMediaFollowers = 6000000;
    m
      ..universo.oferta = null
      ..universo.ultimaOferta = 0;
    final ufa = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    m.laJaulaTeLlama(ufa, Random(1));
    final o = m.universo.oferta!;
    _di('UFA: deportivo ${o.deportivo}, comercial ${o.comercial}, ${o.peleas} a ${o.bolsa}, prima ${o.prima}');
    expect(o.comercial, greaterThan(o.deportivo), reason: 'le quieren por lo que vende');
    expect(o.deportivo, lessThan(60), reason: 'y saben que no sabe luchar');
    expect(m.currentFighter.takedownDefense, lessThan(62));
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('C: campeón mundial de jiu-jitsu, grappling y a la jaula', () {
    final m = _hasta(31, () => vidaEn(Deporte.jiujitsu, edad: 18, base: 70, talento: 98), 10, (m) => _oro(m, Deporte.jiujitsu, NivelDeOrg.mundial), intentos: 12);
    m.dedicarA(Deporte.sinGi, 1);
    JuegaSolo(m, 2, alSuceso: (e) => _noSeVa(m, e)).anos(1);
    expect(m.fichaDe(Deporte.sinGi).hecho, greaterThan(20), reason: 'viniendo del gi no empieza de cero');
    _cumple(m, 7);
    final f = m.currentFighter;
    final puertas = m.puertasDeLaJaula;
    expect(puertas, isNotEmpty);
    m.entrarPor(puertas.first);
    // Quien debuta donde debuta él, según la base del juego.
    final otros = [for (final x in m.mundo) if (x.age <= 25 && x.wins + x.losses <= 10 && x.rank > 5) x];
    double media(int Function(Fighter) que) => otros.map(que).fold(0, (a, b) => a + b) / max(1, otros.length);
    _di('${_como(m)}; los demás ${media((x) => x.striking).round()}/${media((x) => x.grappling).round()}/${media((x) => x.submissions).round()}');
    expect(f.submissions, greaterThan(media((x) => x.submissions) + 6));
    expect(f.striking, lessThan(f.submissions - 12), reason: 'no es un peleador completo');
    expect(m.universo.jaula, lessThan(60));
  }, timeout: const Timeout(Duration(minutes: 3)));

  Manager campeon({int semilla = 1}) {
    sembrarAzar(semilla);
    final m = vidaEn(Deporte.sinGi, edad: 27, base: 86);
    m.fichaDe(Deporte.sinGi)
      ..hecho = 90
      ..cima = 90;
    m
      ..pasarAVivirDe(null)
      ..firmarCon(availableLeagues.firstWhere((l) => l.acronym == 'UFA'), peleas: 5, bolsa: 400000)
      ..scheduledFight = null
      ..currentOffer = null;
    m.currentFighter
      ..rank = 0
      ..wins = 19
      ..titleWins = 1;
    return m;
  }

  test('D: campeón con contrato exclusivo que quiere pelear sin guantes', () {
    final m = campeon();
    final o = orgsDe(Deporte.sinGuantes).last;
    final a = m.analizarPermiso(o);
    _di('${a.veredicto.titulo} ${a.motivo} ${[for (final l in a.lineas) '${l.que}: ${l.hay} (${l.va})'].join(' | ')}');
    expect(a.veredicto, Veredicto.no);
    expect(a.motivo, isNotEmpty);
    m.pedirPermiso(o);
    expect(m.permisoPara(o), isNull);
    // Aunque llame por su cuenta y le quieran: sin el papel, no hay combate.
    m.buscarEn(o, Via.tu, rng: Random(1));
    for (int k = 0; k < 20 && m.losDeportes.abiertas.isNotEmpty; k++) {
      m
        ..pendingEvent = null
        ..currentOffer = null
        ..advanceWeek();
    }
    expect(m.losDeportes.solicitudes.first.estado, EstadoDeSolicitud.rechazada);
    expect(m.losDeportes.solicitudes.first.porque, PorQueNo.permiso);
    expect(m.fichaDe(Deporte.sinGuantes).contrato, isNull);
  });

  test('E: el mismo campeón quiere un torneo de grappling', () {
    final o = orgsDe(Deporte.sinGi).firstWhere((o) => o.nivel == NivelDeOrg.internacional);
    final libre = campeon();
    final a = libre.analizarPermiso(o);
    final ocupado = campeon();
    ocupado.scheduledFight = ScheduledFight(ocupado.mundo.first, ocupado.week + 12, ocupado.month, ocupado.year, 400000);
    final b = ocupado.analizarPermiso(o);
    _di('libre: ${a.veredicto.titulo} ${a.condiciones}; con pelea: ${b.veredicto.titulo} ${b.motivo}');
    expect(a.lineas, hasLength(6));
    expect(a.veredicto, isNot(Veredicto.no));
    expect(a.veredicto, isNot(Veredicto.libre), reason: 'hay que pedirlo');
    expect(b.veredicto, Veredicto.no, reason: 'con una defensa firmada, no');
    libre.pedirPermiso(o);
    expect(libre.permisoPara(o), isNotNull);
    expect(ocupado.permisoPara(o), isNull);
  });

  test('F: una carrera histórica, con sus honores para siempre', () {
    final m = _hasta(41, () => vidaEn(Deporte.judo, edad: 17, base: 76, talento: 99), 19, (m) => m.currentFighter.age >= 32 && {for (final h in m.honores) if (!h.finalista) h.tipo}.length >= 3, intentos: 4);
    final dados = [for (final h in m.honores) if (!h.finalista) h];
    _di([for (final h in m.honores) '${h.cuando ~/ 12}: ${h.titulo} (${h.tipo.name}${h.finalista ? ', finalista' : ''}) ${h.motivo}'].join('\n'));
    expect({for (final h in dados) h.tipo}.length, greaterThanOrEqualTo(3), reason: 'del deporte, de la prensa, del país...');
    // Cuando toca: ninguno antes de su primer título, y los del país, tarde.
    final int primero = [for (final d in m.deportesTocados) for (final t in d.titulos) t.desde].reduce(min);
    for (final h in dados) {
      expect(h.cuando, greaterThanOrEqualTo(primero), reason: h.titulo);
      if (h.tipo == TipoDeHonor.pais) expect(h.cuando - (2026 * 12), greaterThan(48), reason: '${h.titulo}: demasiado pronto');
    }
    // Para siempre: al guardar, al cambiar de vida y al retirarse.
    final int n = m.honores.length;
    final otra = Universo.fromJson(jsonDecode(jsonEncode(m.universo.toJson())));
    expect(otra.honores, hasLength(n));
    m
      ..scheduledFight = null
      ..isRetired = true;
    expect(m.honores.length, greaterThanOrEqualTo(n));
  }, timeout: const Timeout(Duration(minutes: 4)));

  test('G: empieza perdiendo donde nadie mira y acaba siendo una estrella', () {
    Manager? m;
    for (int s = 51; s < 90; s++) {
      sembrarAzar(s);
      final x = vidaEn(Deporte.lethwei, edad: 19, base: 46, talento: 92);
      x.fichaDe(Deporte.lethwei);
      final j = JuegaSolo(x, s, alSuceso: (e) => _noSeVa(x, e))..anos(2);
      _di('semilla $s, lethwei: ${_como(x)}');
      if (x.fichaDe(Deporte.lethwei).d < 2) continue;
      _cumple(x, s);
      final int perdidas = x.fichaDe(Deporte.lethwei).d;
      expect(x.trabaParaDejarTuDeporte, isNull);
      x.vivirDe(Deporte.kickboxing);
      expect(x.fichaDe(Deporte.lethwei).d, perdidas, reason: 'lo perdido no se borra');
      x.elegirMaestro(Deporte.kickboxing, 2);
      for (int a = 0; a < 12 && !_oro(x, Deporte.kickboxing, NivelDeOrg.internacional); a++) {
        if (x.isRetired) break;
        j.anos(1);
      }
      _di('  y después: ${_como(x)}');
      if (!_oro(x, Deporte.kickboxing, NivelDeOrg.internacional)) continue;
      m = x;
      break;
    }
    expect(m, isNotNull, reason: 'se puede empezar mal y acabar arriba');
    expect(m!.nivelEn(Deporte.kickboxing), greaterThan(76));
    expect(m.currentFighter.socialMediaFollowers, greaterThan(20000));
  }, timeout: const Timeout(Duration(minutes: 4)));
}
