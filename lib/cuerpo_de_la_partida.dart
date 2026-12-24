// Lo que las peleas te dejan en el cuerpo, dentro de la partida: cuándo se
// apunta, de quién fue, lo que ven los demás y pasar por el quirófano. Las
// reglas, en lib/cicatrices.dart (test/cicatrices_test.dart).
import 'dart:math';

import 'azar.dart';
import 'cicatrices.dart';
import 'fight_engine.dart';
import 'fighter.dart';
import 'manager.dart';
import 'memoria.dart';
import 'tu_gente.dart';

extension CuerpoDeLaPartida on Manager {
  /// Las tuyas (o las de quien entrenas). Quien llega con peleas hechas trae lo
  /// suyo: lo mismo que ya se le veía.
  List<Cicatriz> get misCicatrices {
    final Fighter f = currentFighter;
    if (f.cicatrices case final List<Cicatriz> l) return l;
    final Senales s = senalesDe(f);
    List<Cicatriz> de(ZonaMarcada z, int n) => List.filled(n, Cicatriz(z, 0));
    return f.cicatrices = [
      ...de(ZonaMarcada.cejaIzquierda, s.cejaIzquierda),
      ...de(ZonaMarcada.cejaDerecha, s.cejaDerecha),
      ...de(ZonaMarcada.nariz, s.nariz),
      ...de(ZonaMarcada.oreja, s.oreja),
      ...de(ZonaMarcada.mano, s.rotos),
    ];
  }

  /// Apunta lo que te deja la pelea que acaba de terminar. Devuelve los avisos.
  /// Antes de resolverla: la sede sale de la pelea firmada.
  List<String> dejarCicatrices(FightEngine e, Fighter tu, Fighter rival) {
    final List<Cicatriz> mias = misCicatrices;
    final int antes = senalesDe(tu).ceja;
    final List<ZonaMarcada> nuevas = loQueDejaLaPelea(
      nuevoAzar(),
      cortes: e.todosLosCortesA,
      minutosEnElSuelo: e.minutosEnElSuelo,
      lesion: e.lesionA?.zona,
      leNoquearon: !e.wonBy(tu) && !e.isDraw && isKoMethod(e.winMethod),
      tieneOreja: mias.any((c) => c.zona == ZonaMarcada.oreja),
    );
    if (nuevas.isEmpty) return const [];
    final int quien = idPorNombre(rival.name);
    for (final z in nuevas) {
      mias.add(Cicatriz(z, mesDeHoy, quien: quien, lugar: scheduledFight?.sede?.ciudad ?? ''));
    }
    while (mias.length > kCicatricesQueSeRecuerdan) {
      // Antes se olvida la que ya no se nota.
      final int operada = mias.indexWhere((c) => c.operada);
      mias.removeAt(max(0, operada));
    }
    return [
      for (final z in nuevas.take(2)) loQueDicenDeLaMarca(z),
      if (antes < 2 && senalesDe(tu).ceja >= 2) 'Tu ceja ya se abre con poco. Los próximos rivales van a ir a por ella.',
    ];
  }

  /// Quién te la hizo, dónde y cuándo.
  String historiaDeLaMarca(Cicatriz c) {
    if (c.cuando == 0) return 'De tus primeros años.';
    final String el = nombreDeId(c.quien);
    if (el.isEmpty) return 'De ${c.ano}.';
    return c.lugar.isEmpty ? 'Te la hizo $el en ${c.ano}.' : 'Te la hizo $el en ${c.lugar}, en ${c.ano}.';
  }

  int gradoDe(ZonaMarcada z) => min(kGradoMaximo, misCicatrices.where((c) => c.zona == z && !c.operada).length);

  /// Pasar por el quirófano por la ceja o la nariz: deja de notarse, y cuesta
  /// dinero y días.
  String operarLaCara(ZonaMarcada z) {
    final int grado = gradoDe(z);
    if (grado == 0 || !seOpera(z)) return '';
    final int baja = bajaDeOperar(z), coste = costeDeOperar(z, grado);
    if (scheduledFight != null && weeksUntilFight() <= baja + injuredWeeks) {
      final String t = torneoDe(scheduledFight!);
      return t.isEmpty ? 'Con la pelea contra ${scheduledFight!.opponent.name} firmada no llegarías: opérate después.' : 'No llegarías al torneo, $t: opérate después.';
    }
    if (money < coste) return 'La operación cuesta \$$coste y no te llega.';
    apuntar('Médico', -coste);
    final List<Cicatriz> l = misCicatrices;
    for (int i = 0; i < l.length; i++) {
      if (l[i].zona == z) l[i] = l[i].yaOperada();
    }
    injuredWeeks = max(injuredWeeks, baja);
    return 'Operado. ${baja * 2} días de baja, y esa zona vuelve a aguantar como al principio.';
  }

  /// Lo que se le ve a [f] de lejos, para quien se lo va a encontrar.
  List<String> loQueSeLeVe(Fighter f) {
    final Senales s = senalesDe(f);
    return [
      if (s.ceja >= 2)
        'Tiene la ceja castigada: se le abre con poco.'
      else if (s.ceja == 1)
        'Una ceja se le ha abierto ya alguna vez.',
      if (s.nariz >= 2) 'La nariz rota varias veces: respira mal en los asaltos largos.',
      if (s.rotos > 0) 'Arrastra una rotura de hace tiempo.',
    ];
  }
}

String loQueDicenDeLaMarca(ZonaMarcada z) => switch (z) {
      ZonaMarcada.cejaIzquierda || ZonaMarcada.cejaDerecha => 'Te cosen la ceja en el vestuario. Esa cicatriz se queda.',
      ZonaMarcada.nariz => 'Te han roto la nariz. No va a volver a estar recta.',
      ZonaMarcada.pomulo => 'Te queda una cicatriz en el pómulo.',
      ZonaMarcada.frente => 'Te queda una cicatriz en la frente.',
      ZonaMarcada.oreja => 'Tanto suelo te ha dejado la oreja de coliflor.',
      ZonaMarcada.diente => 'Has perdido un diente en la lona.',
      ZonaMarcada.mano => 'La mano que te has roto no vuelve a ser la misma.',
      ZonaMarcada.pie => 'El pie que te has roto no vuelve a ser el mismo.',
      ZonaMarcada.rodilla => 'La rodilla ya no vuelve a ser la misma.',
      ZonaMarcada.hombro => 'El hombro ya no vuelve a ser el mismo.',
    };
