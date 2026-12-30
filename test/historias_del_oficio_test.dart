// Las decisiones que te hacen mejor o peor (lib/historias_del_oficio.dart) y lo
// que dejan (lib/consecuencias.dart): que todas nazcan de algo que encaja, que
// sigan y se cierren, que se lean en los tres idiomas y que lo que cambian,
// cambie de verdad y se guarde.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fuera_de_casa.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/separacion.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'apoyo/decisiones.dart';

final List<TipoDeHistoria> _nuevas = [for (final t in TipoDeHistoria.values) if (t.nueva && !t.deLaCarrera) t];

void main() {
  tearDown(() {
    sembrarAzar(null);
    setLang('es');
  });

  test('todas nacen, siguen, se cierran y se leen en los tres idiomas', () async {
    sembrarAzar(4);
    final m = await abrir();
    expect(_nuevas.length, 54);
    final Map<TipoDeHistoria, Set<String>> titulos = {for (final t in _nuevas) t: {}};
    final Set<String> sin = {}, sinEfecto = {};
    void leer(RandomEvent ev, String resultado) {
      for (final parte in [ev.title, ev.description, ev.optionA, ev.optionB, ?ev.optionC, resultado]) {
        for (final frase in parte.split('\n')) {
          if (RegExp(r'^[+-]').hasMatch(frase)) continue;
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

    for (final t in _nuevas) {
      for (int n = 0; n < 36; n++) {
        preparar(m, t, n);
        bool sale = false;
        for (int i = 0; i < 20 && !sale; i++) {
          sale = m.empezarHistoria(t);
        }
        expect(sale, isTrue, reason: '${t.name} no encuentra con quién ($n)');
        final Historia h = m.historias.abiertas.single;
        for (int paso = 0; paso < 7 && m.historias.abiertas.contains(h); paso++) {
          final RandomEvent? ev = m.pendingEvent;
          if (ev == null) {
            pasaElTiempo(m, h, n);
            m.contarHistoria(h);
            continue;
          }
          expect(ev.optionA == ev.optionB, isFalse);
          titulos[t]!.add(ev.title.replaceAll(m.nombreDeId(h.quien), 'X'));
          final String antes = fotoDe(m);
          final String dice = m.decidir((n ~/ const [1, 3, 9, 27, 1, 3, 9][paso]) % (ev.optionC == null ? 2 : 3));
          if (fotoDe(m) == antes) sinEfecto.add('${t.name}: ${ev.title} · $dice');
          leer(ev, dice);
          expect(loQueNoSeCumple(m, dice, antes), isEmpty, reason: '${t.name}: ${ev.title}\n$dice');
          // En las montañas, medio año; y a la vuelta, lo tuyo.
          if (m.fuera != null) m.volverACasa();
          // Pase lo que pase, hay dónde entrenar.
          expect(m.playerGym != null || (m.currentGym != null && m.sePuedeEntrenarEn(m.currentGym!)), isTrue, reason: ev.title);
        }
        // Si os habéis separado, queda por decidir con quién viven tus hijos.
        expect(m.historias.abiertas.where((x) => x.tipo != TipoDeHistoria.laCustodia), isEmpty, reason: '${t.name} se queda a medias ($n)');
      }
    }
    for (final t in _nuevas) {
      // Estas dos se resuelven peleando: lo de después es la propia pelea.
      final bool deUna = t == TipoDeHistoria.victoriaFacil || t == TipoDeHistoria.puertaCerrada;
      expect(titulos[t]!.length, greaterThanOrEqualTo(deUna ? 1 : 2), reason: '${t.name} ${titulos[t]}');
    }
    // Ninguna decisión se queda en palabras.
    expect(sinEfecto, isEmpty, reason: sinEfecto.join('\n'));
    if (Platform.environment['VER'] != null) File('build/sin_traducir.txt').writeAsStringSync(sin.join('\n'));
    expect(sin, isEmpty, reason: '${sin.length}\n${sin.take(20).join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('si tu gimnasio cierra te vas a otro, y no vuelves; si lo salvas, sin cuota', () async {
    sembrarAzar(2);
    final m = await abrir();
    preparar(m, TipoDeHistoria.cierraTuGimnasio, 1);
    final Gym g = m.currentGym!;
    expect(m.empezarHistoria(TipoDeHistoria.cierraTuGimnasio), isTrue);
    m.resolveEvent(optionA: false);
    expect(m.estaCerrado(g), isTrue);
    expect(m.currentGym!.clave, isNot(g.clave));
    expect(m.isRetired, isFalse);
    expect(m.gimnasiosAbiertos.map((x) => x.clave), isNot(contains(g.clave)));
    // Y se guarda.
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.estaCerrado(g), isTrue);
    expect(otra.currentGym!.clave, m.currentGym!.clave);

    preparar(m, TipoDeHistoria.cierraTuGimnasio, 1);
    m.empezarHistoria(TipoDeHistoria.cierraTuGimnasio);
    m.resolveEvent(optionA: true);
    expect(m.currentGym!.clave, g.clave);
    expect(m.cuotaDe(g), 0);
  });

  test('lo que pasa una vez en la vida no se repite, ni se olvida al guardar', () async {
    sembrarAzar(3);
    final m = await abrir();
    preparar(m, TipoDeHistoria.cierraTuGimnasio, 1);
    // El de tu barrio no cierra por aquí: tiene su historia.
    m.currentGym = gimnasio('gimnasio.barrio');
    m.mesesEnElGimnasio;
    m.consecuencias.gimnasioDesde = m.mesDeHoy - 30;
    expect(m.empezarHistoria(TipoDeHistoria.cierraTuGimnasio), isFalse);
    expect(m.empezarHistoria(TipoDeHistoria.nuevoDueno), isFalse);
    // Y si ya cerró, la suya tampoco vuelve.
    m.cerrarGimnasio(gimnasio('gimnasio.barrio'));
    for (int i = 0; i < 30; i++) {
      expect(m.empezarHistoria(TipoDeHistoria.elPrimerGimnasio), isFalse);
    }
    for (final t in [TipoDeHistoria.elPrimerGimnasio, TipoDeHistoria.cierraTuGimnasio, TipoDeHistoria.rehacerse, TipoDeHistoria.pelicula]) {
      expect(t.unaVez, isTrue, reason: t.name);
    }
    final Historias h = Historias()..empezar(Historia(TipoDeHistoria.laBoda, 7, 0, toca: 0), 100);
    h.empezar(Historia(TipoDeHistoria.accidente, 8, 0, toca: 0), 110);
    final Historias otra = Historias.fromJson(jsonDecode(jsonEncode(h.toJson())))..abiertas.clear();
    expect(otra.puedeEmpezar(7, 900, tipo: TipoDeHistoria.laBoda), isFalse, reason: 'nadie se casa dos veces contigo delante');
    expect(otra.puedeEmpezar(9, 900, tipo: TipoDeHistoria.laBoda), isTrue);
    expect(otra.puedeEmpezar(9, 900, tipo: TipoDeHistoria.accidente), isFalse);
  });

  test('medio año fuera es medio año fuera: ni peleas ni gimnasio de siempre', () async {
    sembrarAzar(3);
    final m = await abrir();
    preparar(m, TipoDeHistoria.lejos, 1);
    expect(m.empezarHistoria(TipoDeHistoria.lejos), isTrue);
    m.resolveEvent(optionA: true);
    expect(m.mesesLejos, inInclusiveRange(5, 7));
    for (int i = 0; i < 80; i++) {
      m
        ..pendingEvent = null
        ..tecnicos.oferta = null
        ..tecnicos.acabo = null
        ..advanceWeek();
      expect(m.currentOffer, isNull, reason: 'avance $i');
      expect(m.puedesLlamarAlAgente, isFalse);
    }
  });

  test('si cierra tu gimnasio, primero te buscan sitio cerca', () async {
    final m = await abrir();
    preparar(m, TipoDeHistoria.cierraTuGimnasio, 1);
    final Gym antes = m.currentGym!;
    m.cerrarGimnasio(antes);
    expect(m.currentGym!.region, antes.region);
  });

  test('nunca te quedas en la calle', () async {
    final m = await abrir();
    preparar(m, TipoDeHistoria.estancado, 0);
    for (final g in availableGyms) {
      m.cerrarGimnasio(g);
    }
    expect(m.gimnasiosAbiertos, isNotEmpty);
    expect(m.sePuedeEntrenarEn(m.currentGym!), isTrue);
  });

  test('irte cuando te estancas sube tu techo; quedarte frena lo que mejoras', () async {
    sembrarAzar(6);
    final m = await abrir();
    preparar(m, TipoDeHistoria.estancado, 1);
    final f = m.currentFighter;
    final Gym antes = m.currentGym!;
    m.empezarHistoria(TipoDeHistoria.estancado);
    final String dice = m.resolveEvent(optionA: true);
    expect(f.potentialCap, 87);
    expect(m.ritmoDeMejora, greaterThan(1.1));
    expect(m.currentGym!.tier.index, greaterThan(antes.tier.index));
    expect(dice, contains('sube tu techo'));

    preparar(m, TipoDeHistoria.estancado, 1);
    m.empezarHistoria(TipoDeHistoria.estancado);
    m.resolveEvent(optionA: false);
    expect(f.potentialCap, 85);
    expect(m.currentGym!.clave, antes.clave);
    expect(m.ritmoDeMejora, lessThan(0.9));
    // Pasados los meses, todo vuelve a su sitio.
    m.year += 1;
    expect(m.ritmoDeMejora, 1);
  });

  test('lo que decides se nota en lo que mejoras', () async {
    // Cada medida, en su partida recién abierta y con el mismo azar: si no, lo
    // que pasó en la anterior (la gente, el técnico) también cuenta.
    Future<int> mejora(int ritmo) async {
      sembrarAzar(8);
      final m = await abrir();
      preparar(m, TipoDeHistoria.estancado, 1);
      m.olvidarSparrings();
      if (ritmo != 0) m.cambiarElRitmo(ritmo, 12, 'x');
      final f = m.currentFighter;
      final Map<String, int> suyas = {for (final k in f.subSkills.keys) k: 62};
      final int mes = m.month, ano = m.year;
      final List<String> gente = [...m.companeros];
      int puntos = 0;
      for (int i = 0; i < 1500; i++) {
        f.subSkills = {...suyas};
        // Siempre el mismo mes: si no, son años y la racha se acaba.
        m
          ..month = mes
          ..year = ano
          ..fatigue = 10
          ..injuredWeeks = 0
          ..companeros = [...gente]
          ..trainSubSkills([kJab, kDerribo])
          ..pendingEvent = null;
        for (final e in f.subSkills.entries) {
          puntos += e.value - (suyas[e.key] ?? e.value);
        }
      }
      return puntos;
    }

    final int normal = await mejora(0), bien = await mejora(20), mal = await mejora(-18);
    // ignore: avoid_print
    print('puntos en 1.500 sesiones: a buen ritmo $bien, normal $normal, estancado $mal');
    expect(bien, greaterThan(normal * 1.08));
    expect(mal, lessThan(normal * 0.93));
  });

  test('el techo tiene tope al año y en la carrera', () async {
    final m = await abrir();
    preparar(m, TipoDeHistoria.estancado, 0);
    final f = m.currentFighter;
    for (int i = 0; i < 10; i++) {
      m.moverTecho(2, 'a');
    }
    expect(f.potentialCap, 85 + kTechoSubeAlAno);
    for (int i = 0; i < 20; i++) {
      m
        ..year += 1
        ..moverTecho(2, 'b');
    }
    expect(f.potentialCap, 85 + kTechoSubeEnTotal);
    for (int i = 0; i < 20; i++) {
      m
        ..year += 1
        ..moverTecho(-3, 'c');
    }
    expect(f.potentialCap, 85 - kTechoBajaEnTotal);
  });

  test('si no estás, en casa se rompe: divorcio, pensión y ánimo por los suelos', () async {
    sembrarAzar(5);
    final m = await abrir();
    preparar(m, TipoDeHistoria.crisis, 2);
    m.empezarHistoria(TipoDeHistoria.crisis);
    m.resolveEvent(optionA: false);
    final Historia h = m.historias.abiertas.single..toca = 0;
    m.vida.tension = 90;
    m.contarHistoria(h);
    expect(m.pendingEvent!.title, 'Los papeles del divorcio');
    final int dinero = m.money;
    m.resolveEvent(optionA: false);
    expect(m.vida.conPareja, isFalse);
    expect(m.money, lessThan(dinero * 0.75));
    expect(m.vida.manutencion, greaterThan(0));
    expect(m.hijosFueraDeCasa, [0]);
    expect(m.historias.abiertas.single.tipo, TipoDeHistoria.laCustodia);
    expect(m.ritmoDeMejora, lessThan(1));
    // Si has estado, no llega a eso.
    preparar(m, TipoDeHistoria.crisis, 2);
    m.empezarHistoria(TipoDeHistoria.crisis);
    m.resolveEvent(optionA: true);
    expect(m.vida.tension, lessThan(45));
  });

  test('los pagos se pagan cada mes hasta que se acaban, y el plan filtrado pesa', () async {
    final m = await abrir();
    preparar(m, TipoDeHistoria.seVaConTuPlan, 1);
    m.pagarCadaMes('Deuda familiar', -500, 2);
    final int antes = m.money;
    m
      ..mesDeLasConsecuencias()
      ..mesDeLasConsecuencias()
      ..mesDeLasConsecuencias();
    expect(m.money, antes - 1000);
    final double limpio = m.castigoFormaJugador;
    expect(m.empezarHistoria(TipoDeHistoria.seVaConTuPlan), isTrue);
    final String quien = m.nombreDeId(m.historias.abiertas.single.quien);
    m.resolveEvent(optionA: false);
    expect(m.companeros, isNot(contains(quien)));
    expect(m.castigoFormaJugador, closeTo(limpio + kCastigoPorPlanFiltrado, 0.0001));
  });

  test('si al elegir entre dos rivales aceptas uno, la pelea queda firmada', () async {
    for (final bool facil in [true, false]) {
      final m = await abrir();
      bool sale = false;
      for (int n = 1; n < 30 && !sale; n++) {
        preparar(m, TipoDeHistoria.victoriaFacil, n);
        m
          ..consecuencias.pausa = null
          ..revanchaPorElTitulo = null
          ..vaPorElDobleCinturon = false;
        // Ni el mejor de la liga ni el peor: tiene que haber uno más flojo y
        // otro más duro entre los que elegir.
        m.currentFighter
          ..striking = 80
          ..grappling = 80
          ..submissions = 80
          ..takedownDefense = 80
          ..power = 80
          ..cardio = 80
          ..chin = 80
          ..fightIq = 80;
        sale = m.empezarHistoria(TipoDeHistoria.victoriaFacil);
      }
      expect(sale, isTrue,
          reason: 'firmar hoy: ${m.puedesFirmarPeleaHoy}; liga ${m.currentLeague?.acronym}; baja ${m.injuredWeeks}; torneo ${m.enGrandPrix}; '
              'kots ${m.isInKots}; otro ${m.viveDeOtroDeporte}; nacional ${m.nacional != null}; reality ${m.reality != null}; racha ${m.currentFighter.winStreak}');
      final ev = m.pendingEvent!;
      final String boton = facil ? ev.optionA : ev.optionB;
      final String frase = m.resolveEvent(optionA: facil);
      expect(m.scheduledFight, isNotNull, reason: 'se eligió «$boton» y no hay pelea');
      expect(boton, 'Pelear contra ${m.scheduledFight!.opponent.name}');
      expect(frase, contains('La pelea está firmada.'));
    }
  });

  test('con una baja no se firma: queda para la próxima oferta, y se dice', () async {
    final m = await abrir();
    preparar(m, TipoDeHistoria.victoriaFacil, 1);
    final String el = rivalDe(m, 3).name;
    m.injuredWeeks = 4;
    expect(m.pactarPelea(el), 'Será tu próxima pelea.');
    expect(m.scheduledFight, isNull);
    expect(m.rivalPedido, el);
    expect(m.peleaHablada(el), isTrue);
  });

  test('los sueldos y las consecuencias aguantan un guardado raro', () {
    expect(Consecuencias.fromJson(null).pagos, isEmpty);
    expect(Consecuencias.fromJson({'pagos': [1, 'x'], 'vetado': 3, 'gimnasio': 'x', 'techo': [[1, 2]]}).techo, isEmpty);
  });
}
