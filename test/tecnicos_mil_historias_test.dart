// Mil historias con semilla: a quien trabaja contigo le llaman, habláis (o no) y
// pasa lo que pasa. Tienen que salir todos los motivos y todos los finales, y
// ninguno puede comerse a los demás. Con VER=1 se imprime el reparto.
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/oferta_al_tecnico.dart';
import 'package:mma_manager/tecnicos_de_la_partida.dart';
import 'package:mma_manager/tecnicos_despues.dart';

const String _peso = 'Lightweight (155 lbs)';

Manager carrera() {
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: 27, weightClass: _peso,
    striking: 78, grappling: 78, submissions: 76, takedownDefense: 78,
    power: 78, cardio: 80, chin: 80, discipline: 80,
    injuryProneness: 75, fightIq: 78, charisma: 75,
  );
  return Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia')
    ..currentLeagueOffer = null
    ..money = 200000;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  test('salen todos los motivos y todos los finales, y ninguno domina', () {
    sembrarAzar(11);
    final m = carrera();
    final r = Random(11);
    final Map<Final, int> finales = {for (final f in Final.values) f: 0};
    final Map<Motivo, int> motivos = {for (final f in Motivo.values) f: 0};
    final Set<String> giros = {}, charlas = {}, ecos = {};
    int total = 0, subidas = 0, subidasYSeVa = 0, fachadas = 0, primera = 0;
    for (int i = 1; total < 1000 && i < 20000; i++) {
      m
        ..tecnicos = TecnicosDePartida(semilla: i)
        ..equipoTecnico = {}
        ..pendingEvent = null
        ..scheduledFight = null
        ..currentGym = availableGyms.firstWhere((g) => g.clave == 'gimnasio.iberia')
        ..money = 200000
        ..rivals = [if (r.nextBool()) m.getLeagueRanking(m.currentLeague!)[3].name];
      m.currentFighter.history
        ..clear()
        ..addAll([
          for (int k = r.nextInt(9); k > 0; k--)
            FightRecord(
                opponentName: 'Rival $k', result: r.nextInt(100) < 62 ? 'W' : 'L',
                method: r.nextInt(3) == 0 ? 'KO' : 'Decisión', round: 2, leagueName: 'AFL',
                ano: m.year - k ~/ 4, mes: 1 + k % 12, porTitulo: r.nextInt(4) == 0),
        ]);
      final String n = m.entrenadorPrincipal!.nombre;
      final e = m.estadoDe(n)
        ..lealtad = 30 + r.nextInt(66)
        ..meses = 8 + r.nextInt(60);
      m.currentStaff = availableStaff[1 + i % (availableStaff.length - 1)];
      if (r.nextInt(4) == 0) m.estadoDe(m.currentStaff.name).subida = 700;
      final int mes = m.year * 12 + m.month - 1;
      for (final q in Queja.values) {
        if (r.nextInt(12) == 0) e.quejas[q] = mes - r.nextInt(8);
      }
      final s = m.situacionDelTecnico(n);
      final causas = causasDe(s);
      if (causas.isEmpty || r.nextDouble() > probDeOferta(s, causas) * 6) continue;
      m.empezarOferta(n, kEntrenadorPrincipal, s, causas, r);
      final OfertaAlTecnico? o = m.tecnicos.oferta;
      bool subio = false;
      if (o != null) {
        if (o.fachada != null) fachadas++;
        final int que = r.nextInt(14);
        for (int k = 0; k < 90 && m.tecnicos.acabo == null; k++) {
          m
            ..week += 1
            ..pendingEvent = null
            ..avanceDeLosTecnicos();
          giros.addAll(o.giros);
          if (m.tecnicos.oferta != o || !o.sePuedeHablar) continue;
          if (que == 0) {
            m.darleTuBendicion();
          } else if (que == 1) {
            m.irteTambien();
          } else if (que == 2 && r.nextBool()) {
            m.echarle();
          } else if (que > 3) {
            if (r.nextInt(3) == 0) m.preguntarQuePasa();
            if (r.nextInt(6) == 0) m.llamarALosOtros();
            if (r.nextInt(5) == 0) m.recordarleLoVuestro();
            if (r.nextInt(8) == 0) m.plantarse();
            if (m.tecnicos.oferta != o) continue;
            final t = o.trato.copia();
            if (r.nextInt(3) > 0) t.plus = max(t.plus, ((o.ofrecen - o.base) * (0.5 + r.nextDouble() * 0.7)).round());
            final g = m.gestosPara(o);
            final sabe = [for (final x in g) if (kSoloSiLoSabes.containsKey(x)) x];
            if (sabe.isNotEmpty && r.nextBool()) t.gestos.add(sabe[r.nextInt(sabe.length)]);
            if (g.isNotEmpty && r.nextBool()) t.gestos.add(g[r.nextInt(g.length)]);
            subio = subio || t.plus > o.antes.plus;
            m.ponerSobreLaMesa(t);
            if (r.nextBool()) m.dejarQueLoPiense();
          }
        }
        charlas.add(o.dicho.map((x) => x.$2).join('|'));
      }
      final a = m.tecnicos.acabo;
      if (a == null) continue;
      // A quien te dice que se queda, a veces hay que verle dentro de un año.
      Final fin = a.fin;
      if (m.tecnicos.oferta?.fase == Fase.fingiendo) fin = Final.traicion;
      total++;
      if (o == null) primera++;
      finales[fin] = finales[fin]! + 1;
      motivos[a.motivo] = motivos[a.motivo]! + 1;
      if (subio && a.motivo != Motivo.dinero || subio && fin != Final.eraUnFarol) {
        subidas++;
        if (const {Final.seVaBien, Final.seVaMal, Final.traicion}.contains(fin)) subidasYSeVa++;
      }
      for (final f in m.tecnicos.fuera) {
        ecos.addAll([for (final x in m.ecosDe(f)) x.$1]);
      }
    }
    if (Platform.environment['VER'] != null) {
      // ignore: avoid_print
      print('$total historias, ${charlas.length} conversaciones distintas, $fachadas con otra razón detrás\n'
          '${finales.map((k, v) => MapEntry(k.name, v))}\n${motivos.map((k, v) => MapEntry(k.name, v))}\n'
          'con subida se van igual $subidasYSeVa de $subidas\ngiros ${giros.length}: $giros\necos nada más irse: $ecos ($primera sin hablar)');
    }
    expect(total, 1000);
    for (final f in Final.values) {
      // El más raro (os vais juntos) sale en tres de cada mil.
      expect(finales[f], greaterThan(0), reason: f.name);
      expect(finales[f], lessThan(400), reason: f.name);
    }
    for (final x in Motivo.values) {
      expect(motivos[x], greaterThan(5), reason: x.name);
      expect(motivos[x], lessThan(300), reason: x.name);
    }
    // Subirle el sueldo ayuda, pero no compra a nadie del todo.
    expect(subidasYSeVa / subidas, inInclusiveRange(0.2, 0.55));
    // De diecinueve, los dos más raros pueden no salir en una tanda.
    expect(giros.length, greaterThan(16));
    expect(charlas.length, greaterThan(880));
  });

  test('acertar con lo que le pasa vale más que el dinero, y nada lo garantiza', () {
    final r = Random(5);
    double media(Motivo m, Trato Function() trato) {
      double x = 0;
      const int n = 400;
      for (int i = 0; i < n; i++) {
        final s = SituacionDelTecnico(lealtad: 45 + r.nextInt(35), meses: 10 + r.nextInt(40));
        final o = OfertaAlTecnico(
          quien: 'X', papel: 'Y', principal: true, causas: [Causa(m, 0.45)], destino: destinoDe(m), sitio: '', //
          base: 1500, ofrecen: 2200, dado: 0, dado2: 0, toca: 0, trato: trato(),
        );
        x += probDeQuedarse(o, s, bolsaAlMes: 4000);
      }
      return x / n;
    }

    for (final (Motivo m, Gesto g) in const [
      (Motivo.familia, Gesto.viajes), (Motivo.cansancio, Gesto.menosHoras), (Motivo.local, Gesto.socio),
      (Motivo.miedo, Gesto.cuidarte), (Motivo.pupilo, Gesto.traerPupilo), (Motivo.amor, Gesto.traerPareja), //
    ]) {
      final double nada = media(m, Trato.new);
      final double dinero = media(m, () => Trato(plus: 700));
      final double loSuyo = media(m, () => Trato(plus: 200, gestos: {g}));
      expect(dinero, greaterThan(nada), reason: m.name);
      expect(loSuyo, greaterThan(dinero), reason: m.name);
      expect(loSuyo, lessThan(0.95), reason: m.name);
    }
    // Si es el dinero, igualar es lo que cuenta.
    expect(media(Motivo.dinero, () => Trato(plus: 700)), greaterThan(media(Motivo.dinero, () => Trato(gestos: {Gesto.mando}))));
  });
}
