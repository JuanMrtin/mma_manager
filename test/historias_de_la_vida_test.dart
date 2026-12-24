// Las decisiones de lib/historias_de_la_vida.dart, jugadas enteras: que nazcan
// de algo que encaja, que sigan, que se cierren, que lo que dicen pase y que se
// lean en los tres idiomas.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/separacion.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';

import 'apoyo/decisiones.dart';

final List<TipoDeHistoria> _tipos = [for (final t in TipoDeHistoria.values) if (t.deLaVida) t];

/// Separado y con un hijo de [edad] en casa de su madre.
void _separado(Manager m, int edad) {
  m.vida = Vida(estado: EstadoSentimental.pareja, pareja: 'Laura', hijos: 1, nacimientos: [m.year - edad], tension: 40);
  m.casa.todos.removeWhere((c) => c.papel == Papel.hijo);
  m.asegurarLosTuyos();
  m.separarse();
  m.historias = Historias();
  m.asegurarLosTuyos();
}

void _situar(Manager m, TipoDeHistoria t, int n) {
  situar(m, t, n);
  final f = m.currentFighter;
  Fighter rival() => rivalDe(m, 3 + n % 4);
  void pelea(int avances) {
    int s = m.week + avances, mes = m.month, ano = m.year;
    while (s > 15) {
      s -= 15;
      if (++mes > 12) {
        mes = 1;
        ano++;
      }
    }
    m.scheduledFight = ScheduledFight(rival(), s, mes, ano, 20000);
  }

  switch (t) {
    case TipoDeHistoria.losPapeles:
      m
        ..vida.estado = EstadoSentimental.casado
        ..agentContract = AgentContract(agent: availableAgents[1], monthsRemaining: 10, monthsTotal: 12)
        ..money = 900000;
    case TipoDeHistoria.sinNomina:
      m.vida
        ..estado = EstadoSentimental.casado
        ..regimen = Regimen.separacion;
      m.money = 200000;
    case TipoDeHistoria.laCustodia || TipoDeHistoria.seMudaCon || TipoDeHistoria.elOtro || TipoDeHistoria.laExEnferma:
      _separado(m, 8);
    case TipoDeHistoria.elEmbargo:
      _separado(m, 8);
      m.money = 150;
    case TipoDeHistoria.vivirContigo:
      _separado(m, 14);
    case TipoDeHistoria.tuExYTuCompanero:
      _separado(m, 8);
      for (final c in m.equipo) {
        c.age = 27;
      }
    case TipoDeHistoria.dejaElInstituto:
      m.vida.nacimientos[0] = m.year - 16;
      m.casa.todos.removeWhere((c) => c.papel == Papel.hijo);
      m.asegurarLosTuyos();
    case TipoDeHistoria.elSobrino:
      m.casa.todos.removeWhere((c) => c.papel.hermanos);
      m.casa.todos.add(Cercano(clave: 'cerca.hermano', nombre: 'Pablo', papel: Papel.hermano, nacio: m.year - 32, oficio: Oficio.obra, semilla: 5, salud: 80, cerca: 60));
    case TipoDeHistoria.tuPadreEnLaEsquina:
      if (!m.casa.todos.any((c) => c.papel == Papel.padre && c.salud >= 30)) {
        m.casa.todos
          ..removeWhere((c) => c.papel == Papel.padre)
          ..add(Cercano(clave: 'cerca.padre', nombre: 'Julián', papel: Papel.padre, nacio: m.year - 58, oficio: Oficio.taxi, semilla: 7, salud: 80, cerca: 60));
      }
      pelea(8);
    case TipoDeHistoria.reposo:
      m.vida.bebeEnCamino = 5;
      if (n.isEven) pelea(9);
    case TipoDeHistoria.noLlega:
      m.vida
        ..hijos = 0
        ..nacimientos.clear()
        ..meses = 24;
      m.casa.todos.removeWhere((c) => c.papel == Papel.hijo);
    case TipoDeHistoria.enLaOtraEsquina:
      m.casa.todos
        ..removeWhere((c) => c.papel == Papel.mentor)
        ..add(Cercano(clave: 'cerca.mentor', nombre: 'Ramón', papel: Papel.mentor, nacio: m.year - 60, oficio: Oficio.gimnasio, semilla: 9, salud: 80, cerca: 60));
      pelea(9);
    case TipoDeHistoria.entranEnCasa || TipoDeHistoria.elPabellon:
      if (!m.casa.todos.any((c) => c.papel == Papel.amigo)) {
        m.casa.todos.add(Cercano(clave: 'cerca.amigo', nombre: 'Lolo', papel: Papel.amigo, nacio: m.year - 27, oficio: Oficio.obra, semilla: 3, salud: 80, cerca: 60));
      }
    case TipoDeHistoria.tocaste:
      f.history.insert(0, FightRecord(opponentName: rivalDe(m, n % 6).name, result: 'W', method: 'Decisión', round: 3, leagueName: '', ano: m.year, mes: m.month));
      m.rivalPedido = null;
    case TipoDeHistoria.elVendaje || TipoDeHistoria.elPanico || TipoDeHistoria.laPromesa || TipoDeHistoria.laCuneta:
      pelea(8);
    case TipoDeHistoria.aTrozos:
      m.money = 4000;
    case TipoDeHistoria.soloUnaBeca:
      m.money = 200000;
      f.socialMediaFollowers = 60000;
      m.mundo.where((x) => x.weightClass == f.weightClass && !m.companeros.contains(x.name)).take(30).forEach((x) => x
        ..age = 19
        ..wins = 3
        ..losses = 1
        ..pais = m.paisDelJugador);
    default:
      break;
  }
}

/// Pasa el tiempo: se pelea lo que hubiera, y nace quien viniera.
void _pasa(Manager m, Historia h, int n) {
  h.toca = 0;
  m.vida.bebeEnCamino = h.tipo == TipoDeHistoria.reposo ? 0 : m.vida.bebeEnCamino;
  if (h.datos.containsKey('p')) {
    final String riv = m.scheduledFight?.opponent.name ?? rivalDe(m, 4).name;
    m.scheduledFight = null;
    m.currentFighter.history.insert(0, FightRecord(opponentName: riv, result: n % 3 == 0 ? 'L' : 'W', method: 'KO', round: 1, leagueName: '', ano: m.year, mes: m.month));
  }
}

void main() {
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('todas nacen, siguen, se cierran, cumplen lo que dicen y se leen en los tres idiomas', () async {
    sembrarAzar(11);
    final m = await abrir();
    expect(_tipos.length, 33);
    final Map<TipoDeHistoria, Set<String>> titulos = {for (final t in _tipos) t: {}};
    final Set<String> sin = {};
    void leer(RandomEvent ev, String resultado) {
      for (final parte in [ev.title, ev.description, ev.optionA, ev.optionB, ?ev.optionC, resultado]) {
        for (final frase in parte.split('\n')) {
          if (RegExp(r'^[+-]').hasMatch(frase)) continue;
          expect(frase.trim(), isNotEmpty, reason: '${ev.title}\n$parte');
          expect(frase, isNot(contains('null')));
          expect(frase.contains('  '), isFalse, reason: frase);
          for (final l in ['en', 'pt']) {
            setLang(l);
            if (traducir(frase) == frase && RegExp('[a-zñáéíóú]{4}').hasMatch(frase)) sin.add(frase);
          }
          setLang('es');
        }
      }
    }

    for (final t in _tipos) {
      for (int n = 0; n < 45; n++) {
        _situar(m, t, n);
        bool sale = false;
        if (t == TipoDeHistoria.laCustodia) {
          // La abre la propia ruptura.
          m.vida
            ..estado = EstadoSentimental.casado
            ..pareja = 'Laura'
            ..custodia.clear();
          m.asegurarLosTuyos();
          m.separarse();
          m.contarHistoria(m.historias.abiertas.single);
          sale = true;
        }
        for (int i = 0; i < 20 && !sale; i++) {
          sale = m.empezarHistoria(t);
        }
        expect(sale, isTrue, reason: '${t.name} no encuentra con quién ($n)');
        final Historia h = m.historias.abiertas.single;
        for (int paso = 0; paso < 6 && m.historias.abiertas.contains(h); paso++) {
          final RandomEvent? ev = m.pendingEvent;
          if (ev == null) {
            _pasa(m, h, n);
            m.contarHistoria(h);
            continue;
          }
          titulos[t]!.add(ev.title);
          final String antes = fotoDe(m);
          final String dice = m.decidir((n ~/ const [1, 3, 3, 9, 9, 27][paso]) % (ev.optionC == null ? 2 : 3));
          expect(fotoDe(m), isNot(antes), reason: '${ev.title}: no cambia nada\n$dice');
          leer(ev, dice);
          expect(loQueNoSeCumple(m, dice, antes), isEmpty, reason: '${t.name}: ${ev.title}\n$dice');
          expect(m.playerGym != null || (m.currentGym != null && m.sePuedeEntrenarEn(m.currentGym!)), isTrue, reason: ev.title);
        }
        // Si os habéis separado, queda por decidir con quién viven tus hijos.
        expect(m.historias.abiertas.where((x) => t == TipoDeHistoria.laCustodia || x.tipo != TipoDeHistoria.laCustodia), isEmpty, reason: '${t.name} se queda a medias ($n)');
      }
    }
    for (final t in _tipos) {
      expect(titulos[t]!.length, greaterThanOrEqualTo(2), reason: '${t.name} ${titulos[t]}');
    }
    if (Platform.environment['VER'] != null) File('build/sin_traducir.txt').writeAsStringSync(sin.join('\n'));
    expect(sin, isEmpty, reason: '${sin.length}\n${sin.take(20).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('no se repiten en la misma carrera, y las de los hijos piden estar separados', () async {
    sembrarAzar(5);
    final m = await abrir();
    _situar(m, TipoDeHistoria.elSobrino, 0);
    expect(m.empezarHistoria(TipoDeHistoria.elSobrino), isTrue);
    m.decidir(1);
    m
      ..pendingEvent = null
      ..year += 5;
    m.asegurarLosTuyos();
    expect(m.candidatoPara(TipoDeHistoria.elSobrino), isNull);

    preparar(m, TipoDeHistoria.elOtro, 0);
    for (final t in [TipoDeHistoria.seMudaCon, TipoDeHistoria.elOtro, TipoDeHistoria.vivirContigo, TipoDeHistoria.laExEnferma, TipoDeHistoria.elEmbargo, TipoDeHistoria.tuExYTuCompanero]) {
      expect(m.candidatoPara(t), isNull, reason: t.name);
    }
  });

  test('guardar y abrir a mitad no pierde ni la custodia ni lo que toca', () async {
    sembrarAzar(6);
    final m = await abrir();
    _separado(m, 9);
    final v = Vida.fromJson(m.vida.toJson());
    expect(v.custodia, m.vida.custodia);
    expect(v.manutencion, m.vida.manutencion);
    expect(v.ex, 'Laura');
    expect(m.estadoDe(m.entrenadorPrincipal!.nombre).lealtad, greaterThan(0));
  });
}
