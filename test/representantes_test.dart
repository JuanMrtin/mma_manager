// Los representantes del mundo (lib/representantes.dart): oficinas que abren,
// crecen y cierran, una mesa donde se negocia de verdad, promesas con fecha y
// las decisiones con el tuyo, que hacen lo que dicen.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/representantes.dart';
import 'package:mma_manager/representantes_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir({int semilla = 5}) async {
  sembrarAzar(semilla);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  return (await SaveGame.load())!..pendingEvent = null;
}

void _pasaElMes(Manager m) {
  m.mesDeLosRepresentantes();
  m.month++;
  if (m.month > 12) {
    m.month = 1;
    m.year++;
  }
}

/// Firma con [o] sin mesa de por medio.
void _con(Manager m, Oficina o, {int confianza = 50, bool multa = false, PromesaDeAgente promesa = PromesaDeAgente.ninguna, int comision = 10}) {
  m.agentContract = null;
  m.representantes.antes.remove(o.clave);
  m.firmarRepresentante(o, TratoDeAgente(comision: comision, meses: 24, multa: multa, promesa: promesa), confianza: confianza);
  m.representantes.tuya!.confianza = confianza;
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('los de siempre conservan sus condiciones, y a quien ya tenías lo sigues teniendo', () async {
    final m = await _abrir();
    final Map<String, Oficina> l = m.representantesDelMundo.oficinas;
    expect(l.length, greaterThanOrEqualTo(12));
    for (final a in availableAgents.where((a) => a.tier != 'libre')) {
      final Agent igual = l[a.clave]!.comoAgente();
      expect(igual.feePercentage, a.feePercentage, reason: a.name);
      expect(igual.name, a.name);
      expect(igual.tier, a.tier);
      expect(igual.minReputation, a.minReputation);
    }
    // Un contrato de antes de que esto existiera.
    final Agent mio = availableAgents[2];
    m.agentContract = AgentContract(agent: mio, monthsRemaining: 9, monthsTotal: 12);
    m.ponerseAlDiaConTuAgente();
    expect(m.currentAgent.clave, mio.clave);
    expect(m.currentAgent.feePercentage, mio.feePercentage);
    expect(m.agentContract!.monthsRemaining, 9);
    expect(m.tuOficina!.clave, mio.clave);
    expect(m.multaDelAgente, 0, reason: 'nadie firmó una multa');
  });

  test('veinte años: abren, cierran, crecen y cada peleador está solo en una', () async {
    final m = await _abrir();
    m.agentContract = null;
    final int al = m.representantesDelMundo.abiertas.length;
    for (int i = 0; i < 240; i++) {
      _pasaElMes(m);
      m.pendingEvent = null;
    }
    final Representantes r = m.representantes;
    expect(r.abiertas.length, inInclusiveRange(kOficinasMinimas, kOficinasAbiertas));
    expect(r.oficinas.values.where((o) => !o.abierta), isNotEmpty, reason: 'en 20 años alguna cierra');
    expect(r.oficinas.length, greaterThan(12), reason: 'y alguna abre (empezaban $al)');
    final Set<int> vistos = {};
    for (final o in r.oficinas.values) {
      if (!o.abierta) expect(o.clientes, isEmpty, reason: o.nombre);
      for (final id in o.clientes.keys) {
        expect(vistos.add(id), isTrue, reason: 'nadie tiene dos representantes');
        expect(m.persona(id), isNotNull);
        expect(r.deQuien(id), same(o));
      }
      // Quien la abrió al dejarlo, no sigue peleando.
      if (o.quien case final int id when id > 0) expect(m.persona(id), isNull, reason: '${o.nombre}: un peleador en activo no abre agencia');
    }
    // Lo que pasó se cuenta con su motivo.
    final cerradas = r.oficinas.values.where((o) => !o.abierta);
    expect(cerradas.every((o) => m.historiaDeLaOficina(o).isNotEmpty), isTrue);
    // Y todo cabe en la partida.
    final Object? j = jsonDecode(jsonEncode(r.toJson()));
    expect(jsonEncode(Representantes.fromJson(j).toJson()), jsonEncode(j));
    expect(jsonEncode(j).length, lessThan(40000));
  });

  test('Q: un peleador en activo no abre agencia; el que se retira, a veces, y con su nombre', () async {
    final m = await _abrir();
    final List<Fighter> campeones = m.mundo.where((f) => f.rank <= 3).take(200).toList();
    m.representantesDelMundo;
    for (int i = 0; i < 40 && m.representantes.oficinas.values.every((o) => o.quien <= 0); i++) {
      for (final o in m.representantes.abiertas.toList()) {
        if (m.representantes.abiertas.length >= kOficinasAbiertas - 1) o.cerrada = m.mesDeHoy;
      }
      m.seRetiranYRepresentan(campeones);
    }
    final Oficina? suya = m.representantes.oficinas.values.where((o) => o.quien > 0).firstOrNull;
    expect(suya, isNotNull);
    expect(campeones.map((f) => f.name), contains(suya!.lleva));
    // Tú tampoco, peleando: tu agencia se abre al dejarlo.
    expect(m.isRetired, isFalse);
    expect(m.segundaVida?.agencia?.activa ?? false, isFalse);
  });

  test('la mesa: se cede hasta su mínimo, tres vueltas, y levantarse también cuenta', () async {
    final m = await _abrir();
    m.isProfessional = true;
    m.agentContract = null;
    final Oficina o = m.representantesDelMundo.abiertas.firstWhere((x) => m.porQueNoLeLlamas(x) == null);
    final MesaDeAgente mesa = m.sentarteCon(o)!;
    expect(mesa.pide.comision, inInclusiveRange(mesa.comisionMinima, mesa.comisionMaxima));
    int vueltas = 0;
    while (mesa.estado == EstadoDeLaMesa.abierta && vueltas++ < 9) {
      mesa.proponer(TratoDeAgente(comision: mesa.comisionMinima, meses: 6));
    }
    expect(vueltas, lessThanOrEqualTo(3));
    expect(mesa.dicho, isNotEmpty);
    final String que = m.cerrarLaMesaCon(mesa);
    if (mesa.estado == EstadoDeLaMesa.firmada) {
      expect(m.currentAgent.clave, o.clave);
      expect(m.currentAgent.feePercentage, mesa.pide.comision);
      expect(m.agentContract!.monthsRemaining, mesa.pide.meses);
    } else {
      expect(que, contains('No hay trato'));
      expect(m.agentContract, isNull);
      expect(m.porQueNoLeLlamas(o), contains('hace poco'));
    }
    // Aceptar lo que pide, siempre es trato.
    final Oficina otra = m.representantes.abiertas.firstWhere((x) => m.porQueNoLeLlamas(x) == null);
    final MesaDeAgente dos = m.sentarteCon(otra)!;
    dos.proponer(dos.pide.copia());
    expect(dos.estado, EstadoDeLaMesa.firmada);
    m.cerrarLaMesaCon(dos);
    expect(m.currentAgent.clave, otra.clave);
  });

  test('irte antes se paga si lo firmaste, y se paga una vez', () async {
    final m = await _abrir();
    final Oficina o = m.representantesDelMundo.abiertas.first;
    _con(m, o, multa: true);
    final int multa = m.multaDelAgente;
    expect(multa, greaterThan(0));
    final int habia = m.money;
    final String que = m.fireAgent();
    expect(m.money, habia - multa);
    expect(que, contains(enDolares(multa)));
    expect(m.agentContract, isNull);
    expect(m.multaDelAgente, 0);
    // Sin multa, gratis.
    _con(m, o);
    final int ahora = m.money;
    m.fireAgent();
    expect(m.money, ahora);
  });

  test('una promesa cumplida se agradece; una fallada te deja irte gratis, pagar menos o esperar', () async {
    final m = await _abrir();
    m.scheduledFight = null;
    final Oficina o = m.representantesDelMundo.abiertas.first;
    for (int op = 0; op < 3; op++) {
      _con(m, o, multa: true, promesa: PromesaDeAgente.masPeleas, comision: 12);
      m.pendingEvent = null;
      m.representantes.tuya!.promesaHasta = m.mesDeHoy;
      m.mesDeLosRepresentantes();
      final RandomEvent ev = m.pendingEvent!;
      expect(ev.title, 'Se acabó el plazo');
      final int habia = m.money, comision = m.currentAgent.feePercentage;
      m.pendingEvent = null;
      final String dice = [ev.onOptionA, ev.onOptionB, ev.onOptionC!][op](m);
      switch (op) {
        case 0:
          expect(m.agentContract, isNull);
          expect(m.money, habia, reason: 'sin pagar nada');
        case 1:
          expect(m.currentAgent.feePercentage, comision - 4);
          expect(dice, contains('${comision - 4}%'));
        case 2:
          expect(m.representantes.tuya!.promesa, PromesaDeAgente.masPeleas);
          expect(m.representantes.tuya!.promesaHasta, m.mesDeHoy + 6);
      }
    }
    _con(m, o, promesa: PromesaDeAgente.masPeleas);
    final int fe = m.representantes.tuya!.confianza;
    m.currentFighter.wins += 3;
    m.mesDeLosRepresentantes();
    expect(m.representantes.tuya!.promesa, PromesaDeAgente.ninguna);
    expect(m.representantes.tuya!.cumplidas, 1);
    expect(m.representantes.tuya!.confianza, greaterThan(fe));
  });

  test('lo que cobra sale de donde dice, y si no cobra de una, no cobra', () async {
    final m = await _abrir();
    final Oficina o = m.representantesDelMundo.abiertas.first;
    _con(m, o, comision: 10);
    expect(m.cobraTuAgente(10000, gano: true), 1000);
    expect(m.representantes.tuya!.cobrado, 1000);
    m.representantes.tuya!.sinCobrar = true;
    expect(m.cobraTuAgente(10000, gano: true), 0);
    expect(m.cobraTuAgente(10000, gano: false), 1000, reason: 'solo era esa');
    expect(m.representantes.tuya!.peleas, 3);
    expect(m.representantes.tuya!.victorias, 2);
  });

  test('en lo que trabaja se nota, y no cambia cada semana', () async {
    final m = await _abrir();
    final Oficina o = m.representantesDelMundo.abiertas.first;
    _con(m, o, confianza: 70);
    final double antes = m.empujeDelAgente(Encargo.marcas);
    m.encargarle(Encargo.marcas);
    expect(m.empujeDelAgente(Encargo.marcas), greaterThan(antes));
    expect(m.empujeDelAgente(Encargo.peleas), lessThan(1));
    expect(m.porQueNoLeEncargas(Encargo.peleas), isNotNull);
    m.agentContract = null;
    m.ponerseAlDiaConTuAgente();
    expect(m.empujeDelAgente(Encargo.marcas), 1, reason: 'sin él, nadie empuja');
  });

  test('los líos con el tuyo hacen lo que dicen, por todas las opciones', () async {
    final Map<LioDeAgente, int> salen = {};
    for (int s = 0; s < 6; s++) {
      final m = await _abrir(semilla: s);
      m
        ..scheduledFight = null
        ..currentOffer = null;
      m.representantesDelMundo;
      for (final cual in LioDeAgente.values) {
        for (int op = 0; op < 3; op++) {
          RandomEvent? ev;
          for (final o in m.representantes.abiertas.toList()) {
            _con(m, o, confianza: 60 + op * 10, multa: s.isEven);
            ev = m.lioConTuAgente(cual, Random(s * 31 + op));
            if (ev != null) break;
          }
          if (ev == null) continue;
          if (op == 2 && ev.optionC == null) continue;
          salen[cual] = (salen[cual] ?? 0) + 1;
          final String antes = m.currentAgent.clave;
          final int cobraba = m.currentAgent.feePercentage, habia = m.money, multa = m.multaDelAgente;
          final int fe = m.representantes.tuya!.confianza;
          final String dice = [ev.onOptionA, ev.onOptionB, ev.onOptionC ?? ev.onOptionA][op](m);
          m.ponerseAlDiaConTuAgente();
          if (RegExp(r'se lleva el (\d+)%').firstMatch(dice) case final Match x) {
            expect(m.currentAgent.feePercentage, int.parse(x[1]!), reason: dice);
            expect(m.currentAgent.feePercentage, lessThan(cobraba), reason: dice);
          }
          if (dice.contains('Desde hoy no tienes representante')) expect(m.agentContract, isNull, reason: dice);
          if (dice.contains('Ahora te lleva')) {
            expect(m.currentAgent.clave, isNot(antes));
            expect(m.representantes.oficinas[antes]!.abierta, isFalse);
            expect(dice, contains('${m.currentAgent.feePercentage}%'));
          }
          if (dice.contains('servilleta')) {
            expect(m.currentAgent.clave, isNot(antes));
            expect(m.money, habia - multa, reason: 'lo que avisó que costaba');
          }
          if (dice.contains('una silla')) {
            expect(m.tuOficina!.clientes.length, lessThan(3));
            expect(m.money, habia, reason: 'se va gratis');
          }
          if (dice.contains('ya está en tu mesa')) {
            expect(m.currentOffer, isNotNull, reason: dice);
            m.currentOffer = null;
          }
          if (dice.contains('No cambia nada')) {
            expect(m.currentAgent.feePercentage, cobraba);
            expect(m.representantes.tuya!.confianza, lessThan(fe));
          }
          expect(jsonEncode(Representantes.fromJson(jsonDecode(jsonEncode(m.representantes.toJson()))).toJson()), jsonEncode(m.representantes.toJson()));
        }
      }
    }
    expect(salen.keys, containsAll(LioDeAgente.values), reason: '$salen');
  });

  test('si el rival también es suyo, lo eliges tú, y se cumple', () async {
    for (int op = 0; op < 3; op++) {
      final m = await _abrir(semilla: op);
      m.representantesDelMundo;
      m.isProfessional = true;
      final Oficina o = m.representantes.abiertas.firstWhere((x) => x.clientes.isNotEmpty);
      final Fighter rival = m.clientesDe(o).first;
      _con(m, o, confianza: 90);
      m.representantes.tuya!.ultimaDecision = -999;
      m.year += 3; // Lleváis tres años juntos.
      m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 5000);
      m.pendingEvent = null;
      m.mesDeLosRepresentantes();
      final RandomEvent? ev = m.pendingEvent;
      expect(ev?.title, 'Cobra de los dos lados de la jaula');
      m.pendingEvent = null;
      [ev!.onOptionA, ev.onOptionB, ev.onOptionC!][op](m);
      if (op == 0) expect(o.clientes.containsKey(m.idDe(rival)), isFalse, reason: 'con esa confianza te elige a ti');
      if (op == 1) expect(m.cobraTuAgente(8000, gano: true), 0);
      if (op == 2) expect(o.clientes.containsKey(m.idDe(rival)), isTrue);
    }
  });

  test('se guarda entero, y apagado no hace nada', () async {
    final m = await _abrir();
    final Oficina o = m.representantesDelMundo.abiertas.last;
    _con(m, o, confianza: 66, multa: true, promesa: PromesaDeAgente.marcas, comision: 9);
    m.encargarle(Encargo.marcas);
    for (int i = 0; i < 8; i++) {
      m.mesDeLosRepresentantes();
      m.pendingEvent = null;
    }
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.currentAgent.clave, m.currentAgent.clave);
    expect(otra.currentAgent.feePercentage, m.currentAgent.feePercentage);
    expect(jsonEncode(otra.representantes.toJson()), jsonEncode(m.representantes.toJson()));

    final n = await _abrir();
    n.opciones.realismo.poner(Sistema.representantes, const Ajuste(activo: false));
    final String antes = jsonEncode(n.representantes.toJson());
    final Agent mio = n.currentAgent;
    for (int i = 0; i < 24; i++) {
      _pasaElMes(n);
    }
    expect(jsonEncode(n.representantes.toJson()), antes);
    expect(n.currentAgent.feePercentage, mio.feePercentage);
    expect(n.empujeDelAgente(Encargo.peleas), 1);
  });

  test('al abrir tu agencia, quien te llevó y acabó bien te deja su agenda', () async {
    final m = await _abrir();
    final Oficina o = m.representantesDelMundo.abiertas.firstWhere((x) => m.clientesDe(x).any((f) => f.age <= 27));
    _con(m, o, confianza: 95);
    m.representantes.tuya!.peleas = 9;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoManager();
    final Agencia a = m.segundaVida!.agencia!;
    expect(a.ojeados, isNotEmpty);
    expect(m.clientesDe(o).map((f) => f.name), contains(a.ojeados.first));

    final n = await _abrir();
    n.agentContract = null;
    n.representantes.tuya = null;
    n.retire('Se retira', voluntaria: true);
    n.empezarComoManager();
    expect(a.fama, greaterThan(n.segundaVida!.agencia!.fama));
    expect(n.segundaVida!.agencia!.ojeados, isEmpty);
  });
}
