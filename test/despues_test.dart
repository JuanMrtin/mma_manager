// La vida después de la jaula (lib/despues.dart): comentarista, promotor y
// mánager, a la vez. Las peleas que narras o montas se disputan de verdad con
// el motor entre peleadores del mundo y quedan en su récord; la credibilidad
// y la renovación; la caja de la promotora y sus cuentas, el cartel que montas
// tú o tu equipo, tu sueldo; las comisiones, los viajes de ojeo; el mes del
// gimnasio; el guardado y las partidas de la primera versión.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/metas_de_negocio.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 34, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _retirado({int dinero = 100000}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo Retirado'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..money = dinero
    ..mercadoVivo = false;
  m.currentFighter
    ..wins = 22
    ..titleWins = 2;
  return m;
}

int _peleasDelMundo(Manager m) => m.mundo.fold(0, (a, f) => a + f.wins + f.losses);

/// Ficha a los que firman del peso con más candidatos, hasta [n].
void _llenarPlantilla(Manager m, int n) {
  final Map<String, List<Fighter>> porPeso = {};
  for (final f in m.mundo) {
    final String? liga = ligaDeEtiqueta(f.leagueTag);
    final int p = availableLeagues.where((x) => x.acronym == liga).map((x) => x.prestige).firstOrNull ?? 0;
    if (p < 45 && m.porQueNoFirma(f) == null && f.age <= 37 && puedePelear(f, m.year, m.month)) {
      porPeso.putIfAbsent(f.weightClass, () => []).add(f);
    }
  }
  final List<Fighter> elegidos = (porPeso.values.toList()..sort((a, b) => b.length.compareTo(a.length))).first;
  for (final f in elegidos.take(n)) {
    m.fichar(f);
  }
}

void main() {
  test('la fama al retirarte y lo que mueve cada pronóstico', () {
    expect(famaAlRetirarte(legado: 0, titulos: 0, seguidores: 0), greaterThanOrEqualTo(3));
    expect(famaAlRetirarte(legado: 400, titulos: 5, seguidores: 5000000), lessThanOrEqualTo(95));
    final int tapado = credibilidadPorPronostico(acierto: true, metodo: false, probDelElegido: 0.3, teMojas: false);
    final int favorito = credibilidadPorPronostico(acierto: true, metodo: false, probDelElegido: 0.8, teMojas: false);
    expect(tapado, greaterThan(favorito));
    expect(credibilidadPorPronostico(acierto: false, metodo: false, probDelElegido: 0.8, teMojas: false),
        lessThan(credibilidadPorPronostico(acierto: false, metodo: false, probDelElegido: 0.5, teMojas: false)));
    expect(credibilidadPorPronostico(acierto: true, metodo: true, probDelElegido: 0.5, teMojas: true),
        2 * credibilidadPorPronostico(acierto: true, metodo: true, probDelElegido: 0.5, teMojas: false));
    expect(renovacionDeComentarista(credibilidad: 80, relacion: 60), Renovacion.teSuben);
    expect(renovacionDeComentarista(credibilidad: 50, relacion: 50), Renovacion.renuevas);
    expect(renovacionDeComentarista(credibilidad: 30, relacion: 80), Renovacion.fuera);
  });

  test('los tres oficios a la vez', () {
    final m = _retirado(dinero: 200000);
    m.empezarComoComentarista();
    m.empezarComoPromotor();
    m.empezarComoManager();
    final v = m.segundaVida!;
    expect(v.mesa!.activa && v.promotora!.activa && v.agencia!.activa, isTrue);
    expect(v.algoEnMarcha, isTrue);
    final int mes = m.month;
    m.pasarElMes(rng: Random(1));
    expect(m.month == mes + 1 || m.month == 1, isTrue);
    expect(v.mesa!.aciertos + v.mesa!.fallos, 0, reason: 'sin pronóstico no hay acierto ni fallo');
    expect(v.mesa!.eventosQueQuedan, kEventosPorContrato - 1, reason: 'la narró sin mojarse');
    expect(v.promotora!.cuentas.any((c) => c.concepto == 'Oficina'), isTrue);
  });

  test('narrar: se pelea de verdad, cobras, una al mes', () {
    final m = _retirado();
    m.empezarComoComentarista();
    final mesa = m.segundaVida!.mesa!;
    final p = mesa.proxima!;
    expect(ligaDeEtiqueta(m.delMundo(p.a)!.leagueTag), mesa.cadena);
    expect(m.delMundo(p.a)!.weightClass, m.delMundo(p.b)!.weightClass);
    final int peleas = _peleasDelMundo(m);
    final int dinero = m.money, credito = mesa.credibilidad;
    final r = m.narrarPelea(ganaA: true, metodo: MetodoPronosticado.decision, teMojas: false, rng: Random(3))!;
    expect(_peleasDelMundo(m), peleas + 2);
    expect(m.money, dinero + mesa.sueldo);
    expect(mesa.credibilidad, credito + r.credibilidad);
    expect(m.delMundo(r.ganador)!.history.first.result, 'W');
    expect(m.narrarPelea(ganaA: true, metodo: MetodoPronosticado.ko, teMojas: false), isNull, reason: 'una al mes');
    m.pasarElMes(rng: Random(4));
    expect(mesa.narradaEsteMes, isFalse);
    expect(mesa.proxima, isNotNull);
  });

  test('a los doce meses, te renuevan, te suben o te echan; y el año pasa', () {
    final m = _retirado();
    m.empezarComoComentarista();
    final mesa = m.segundaVida!.mesa!;
    final int ano = m.year;
    final int edad = m.currentFighter.age;
    final Random r = Random(7);
    PeleaNarrada? ultima;
    for (int i = 0; i < kEventosPorContrato && mesa.activa; i++) {
      final p = mesa.proxima ?? m.proximaPeleaComentada(rng: r)!;
      ultima = m.narrarPelea(ganaA: p.pA >= 0.5, metodo: MetodoPronosticado.decision, teMojas: false, rng: r) ?? ultima;
      m.pasarElMes(rng: r);
    }
    expect(ultima!.renovacion ?? mesa.fin, isNotNull);
    expect(m.year, ano + 1);
    expect(m.currentFighter.age, edad + 1);
  });

  test('si te echan, una cadena menor te da otra oportunidad', () {
    final m = _retirado();
    m.empezarComoComentarista();
    final mesa = m.segundaVida!.mesa!;
    mesa
      ..credibilidad = 10
      ..eventosQueQuedan = 1;
    final p = mesa.proxima!;
    m.narrarPelea(ganaA: p.pA < 0.5, metodo: MetodoPronosticado.ko, teMojas: true, rng: Random(1));
    expect(mesa.activa, isFalse);
    final String antes = mesa.cadena;
    if (m.buscarOtraCadena() != null) {
      expect(mesa.activa, isTrue);
      expect(mesa.cadena, isNot(antes));
    }
  });

  test('la promotora: dinero para arrancar y una caja propia', () {
    expect(_retirado(dinero: 50000).motivoParaNoPromotor, isNotNull);
    final m = _retirado(dinero: 200000);
    m.empezarComoPromotor();
    final pr = m.segundaVida!.promotora!;
    expect(m.money, 200000 - kParaMontarPromotora);
    expect(pr.caja, kCapitalInicial);
    expect(m.meterEnLaCaja(10000), contains('10'));
    expect(pr.caja, kCapitalInicial + 10000);
    expect(m.money, 200000 - kParaMontarPromotora - 10000);
    m.sacarDeLaCaja(5000);
    expect(pr.caja, kCapitalInicial + 5000);
    expect(pr.balance, 0, reason: 'poner y sacar capital no es negocio');
  });

  test('fichar: los de fuera, de promotoras no mucho mayores; los tuyos firman si quieren', () {
    final m = _retirado(dinero: 300000);
    m.empezarComoPromotor();
    m.empezarComoManager();
    final pr = m.segundaVida!.promotora!;
    for (final f in m.fichables().where((f) => !m.esDeTuGente(f))) {
      final int p = availableLeagues
              .where((x) => x.acronym == ligaDeEtiqueta(f.leagueTag))
              .map((x) => x.prestige)
              .firstOrNull ??
          0;
      expect(p, lessThanOrEqualTo(pr.prestigio + 15), reason: f.name);
    }
    // Uno de los buenos de una liga media firma si es tu representado.
    final Fighter bueno = m.mundo.firstWhere((f) {
      final int p = availableLeagues.where((x) => x.acronym == ligaDeEtiqueta(f.leagueTag)).map((x) => x.prestige).firstOrNull ?? 0;
      return p >= 45 && p < 60 && m.interesDe(f) < kInteresParaFirmar - 25 && f.age <= 34;
    });
    expect(m.porQueNoFirma(bueno), isNotNull);
    m.segundaVida!.agencia!.representados[bueno.name] = Representado(desde: 0);
    expect(m.porQueNoFirma(bueno), isNull);
    expect(m.fichar(bueno), contains('acepta'));
  });

  test('el cartel lo montas tú: mismo peso, cinturón con reglas, y se puede quitar', () {
    final m = _retirado(dinero: 300000);
    m.empezarComoPromotor();
    _llenarPlantilla(m, 6);
    final pr = m.segundaVida!.promotora!;
    final a = m.libresParaElCartel().first;
    final b = m.rivalesPosibles(a.name).first;
    expect(b.weightClass, a.weightClass);
    expect(m.ponerPelea(a.name, b.name, titulo: true), isNull);
    expect(pr.cartel.single.titulo, isTrue, reason: 'sin campeón, se estrena el cinturón');
    expect(m.ponerPelea(a.name, b.name), isNotNull, reason: 'no repiten en el mismo cartel');
    m.quitarPelea(0);
    expect(pr.cartel, isEmpty);
    m.usarLaPropuesta();
    expect(pr.cartel.length, greaterThanOrEqualTo(2));
  });

  test('un evento: sale de la caja, queda en las cuentas y en el récord; uno al mes', () {
    final m = _retirado(dinero: 300000);
    m.empezarComoPromotor();
    _llenarPlantilla(m, 6);
    final pr = m.segundaVida!.promotora!;
    m.usarLaPropuesta();
    expect(m.motivoParaNoEvento(kTiposDeRecinto[2], m.sedeDeCasa), isNotNull, reason: 'la arena no se la alquilan a una recién nacida');
    final int peleas = _peleasDelMundo(m);
    // Las metas del promotor (la primera noche) pagan aparte: aquí, ya cobradas.
    m.segundaVida!.logros.addAll(kMetasDeNegocio.map((x) => x.id));
    final int dinero = m.money;
    final int caja = pr.caja;
    final c = m.celebrarEvento(kTiposDeRecinto[0], m.sedeDeCasa, kPromocion[1], rng: Random(5))!;
    expect(m.money, dinero, reason: 'el evento es de la empresa, no de tu bolsillo');
    expect(pr.caja, caja + c.resultado);
    expect(pr.resultadoDelAno(m.year), c.resultado);
    expect(_peleasDelMundo(m), peleas + 2 * c.peleas.length);
    expect(pr.cartel, isEmpty);
    m.usarLaPropuesta();
    expect(m.motivoParaNoEvento(kTiposDeRecinto[0], m.sedeDeCasa), contains('este mes'));
  });

  test('cada mes: oficina, equipo y tu sueldo; el equipo organiza el evento solo', () {
    final m = _retirado(dinero: 300000);
    m.empezarComoPromotor();
    _llenarPlantilla(m, 6);
    final pr = m.segundaVida!.promotora!;
    m.meterEnLaCaja(50000);
    m.contratarEquipo(EquipoDePromotora.matchmaker);
    m.dejarQueOrganiceElEquipo(true);
    m.ponerSueldoPropio(2000);
    final int dinero = m.money, vivir = m.costeDeVida;
    m.pasarElMes(rng: Random(2));
    expect(pr.eventos, 1, reason: 'lo organizó el matchmaker');
    expect(m.money, dinero + 2000 - vivir, reason: 'tu sueldo pasa a tu cuenta, y de ella vives');
    final resumen = pr.resumenDelAno(pr.cuentas.last.ano);
    expect(resumen['Oficina'], -kGastosDeOficina);
    expect(resumen['Equipo'], -costeDelEquipo(EquipoDePromotora.matchmaker));
    expect(resumen['Tu sueldo'], -2000);
  });

  test('si la caja cierra el mes muy en rojo, la promotora quiebra', () {
    final m = _retirado(dinero: 200000);
    m.empezarComoPromotor();
    final pr = m.segundaVida!.promotora!;
    pr.apuntar(m.year, m.month, 'Bolsas', -60000);
    m.pasarElMes();
    expect(pr.activa, isFalse);
    expect(pr.fin, contains('cierra'));
  });

  test('mánager: firmar, cobrar comisión cuando pelean y perderlos si no pelean', () {
    final m = _retirado();
    m.empezarComoManager();
    final ag = m.segundaVida!.agencia!;
    m.segundaVida!.fama = 20;
    final Fighter f = m.mundo.firstWhere((x) => famaQuePide(x) <= 20 && x.age <= 30);
    expect(m.representar(f), contains('firma'));
    final Fighter caro = m.mundo.firstWhere((x) => famaQuePide(x) > 45 && x.age <= 30);
    expect(m.representar(caro), contains('no firma'));
    // Pelea este mes: comisión.
    anotarPelea(f, FightRecord(opponentName: 'X', result: 'W', method: 'DEC', round: 3, leagueName: '', ano: m.year, mes: m.month));
    final int dinero = m.money;
    m.pasarElMes();
    // Vivir cuesta también sin pelear: se mira lo que deja la agencia.
    expect(m.money, greaterThan(dinero + (m.cuentasDelAno['Coste de vida'] ?? 0)));
    expect(ag.ganado, greaterThan(0));
    for (int i = 0; i < kMesesSinPelearParaIrse + 1; i++) {
      m.pasarElMes();
    }
    expect(ag.representados.containsKey(f.name), isFalse, reason: 'ocho meses sin pelear y se va');
  });

  test('los viajes de ojeo: promesas del destino, cuesta dinero y hay que esperar', () {
    final m = _retirado();
    m.empezarComoManager();
    const d = DestinoDeOjeo('Brasil', ['Brasil'], 5000);
    final int dinero = m.money;
    final vistos = m.viajarAOjear(d, rng: Random(1));
    expect(m.money, dinero - 5000);
    for (final f in vistos) {
      expect(m.paisDe(f), 'Brasil');
      expect(f.age, lessThanOrEqualTo(25));
      expect(m.segundaVida!.agencia!.ojeados, contains(f.name));
    }
    expect(m.mesesParaViajar, greaterThan(0));
    expect(m.viajarAOjear(d), isEmpty, reason: 'uno cada tres meses');
  });

  test('buscarle una promotora mejor: a veces sí', () {
    int subidas = 0;
    for (int s = 0; s < 12; s++) {
      final m = _retirado();
      m.empezarComoManager();
      final Fighter f = m.mundo.firstWhere((x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 1 && x.rank <= 3);
      m.segundaVida!.agencia!.representados[f.name] = Representado(desde: 0);
      final String antes = f.leagueTag;
      m.buscarleUnaPromotoraMejor(f.name, rng: Random(s));
      if (f.leagueTag != antes) subidas++;
      expect(m.buscarleUnaPromotoraMejor(f.name), contains('hace poco'));
    }
    expect(subidas, inInclusiveRange(1, 11));
  });

  test('mientras entrenas, el mes del gimnasio mueve la segunda vida', () {
    final m = _retirado();
    m.isRetired = false;
    m.empezarComoComentarista();
    final mesa = m.segundaVida!.mesa!;
    final int dinero = m.money;
    final int mes = m.month;
    for (int i = 0; i < 40 && m.month == mes; i++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(mesa.eventosQueQuedan, kEventosPorContrato - 1, reason: 'la estelar se narró con el mes');
    expect(m.money, greaterThanOrEqualTo(dinero + mesa.sueldo - 20000));
  });

  test('se guarda, y las partidas de la primera versión se entienden', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _retirado(dinero: 300000);
    m.empezarComoComentarista();
    m.empezarComoPromotor();
    m.empezarComoManager();
    m.contratarEquipo(EquipoDePromotora.completo);
    m.ponerSueldoPropio(5000);
    _llenarPlantilla(m, 4);
    m.usarLaPropuesta();
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final v = c.segundaVida!;
    expect(v.mesa!.cadena, m.segundaVida!.mesa!.cadena);
    expect(v.promotora!.caja, m.segundaVida!.promotora!.caja);
    expect(v.promotora!.equipo, EquipoDePromotora.completo);
    expect(v.promotora!.sueldoPropio, 5000);
    expect(v.promotora!.cartel.length, m.segundaVida!.promotora!.cartel.length);
    expect(v.promotora!.cuentas.length, m.segundaVida!.promotora!.cuentas.length);
    expect(v.agencia, isNotNull);

    final vieja = SegundaVida.fromJson({
      'o': 'comentarista',
      'd': 2028,
      'f': 30,
      'c': 'WOW',
      'cr': 61,
      's': 2500,
      'q': 7,
      'di': ['algo'],
    });
    expect(vieja.mesa!.cadena, 'WOW');
    expect(vieja.mesa!.credibilidad, 61);
    expect(vieja.mesa!.activa, isTrue);
  });

  // Aviso del jugador: "que sea sencillo y se entienda, intuitivo". La página
  // de hoy dice qué necesita atención.
  test('los avisos de la promotora y de la agencia', () {
    final m = _retirado();
    m.empezarComoPromotor();
    final p = m.segundaVida!.promotora!;
    expect(m.avisosDeLaPromotora.any((a) => a.$2.contains('cartel')), isTrue, reason: 'sin cartel');
    p.caja = -5000;
    expect(m.avisosDeLaPromotora.first.$1, isTrue, reason: 'caja en rojo, lo primero y urgente');
    final f = m.fichables(cuantos: 30).firstWhere((f) => m.porQueNoFirma(f) == null);
    m.fichar(f);
    p.contratos[f.name]!.peleas = 0;
    expect(m.avisosDeLaPromotora.any((a) => a.$2.contains(f.name)), isTrue, reason: 'contrato que acaba');

    m.empezarComoManager();
    expect(m.avisosDeLaAgencia.single.$2, contains('Fichajes'), reason: 'sin representados');
    final a = m.segundaVida!.agencia!;
    final cliente = m.mundo.firstWhere((x) => x.rank >= 1 && x.rank <= 5);
    a.representados[cliente.name] = Representado(desde: mesAbsoluto(m.year, m.month))
      ..satisfaccion = 30
      ..mesesSinPelear = 7;
    final avisos = m.avisosDeLaAgencia;
    expect(avisos.where((x) => x.$1).length, greaterThanOrEqualTo(2), reason: 'descontento y siete meses parado');
  });
}
