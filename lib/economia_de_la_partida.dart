// El dinero de tu carrera: lo que pasa cada mes con tu bolsillo, lo que puedes
// hacer con él y las decisiones que trae. Las reglas, en lib/economia.dart.
// (test/economia_personal_test.dart)
import 'dart:math';

import 'aficion_de_la_partida.dart';
import 'archivo.dart';
import 'caracter.dart';
import 'consecuencias.dart';
import 'cercanos.dart';
import 'economia.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_del_mundo.dart' show GimnasioVivo, redondeaCien;
import 'hitos.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'promotoras_de_la_partida.dart';
import 'promotoras_del_mundo.dart';
import 'random_events.dart';
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'tecnicos_de_la_partida.dart';
import 'tu_gente.dart';
import 'tu_tiempo.dart';

enum LoDelDinero {
  cena, bar, aval, carta, impago, cinturon, vitrina, pideMas, doceSueldos, capricho, faltaDinero, nomina, pruebas, autobus;

  /// Las que no son consecuencia de nada tuyo: a cada carrera le tocan unas.
  bool get deCadaCarrera => const {cena, bar, aval, capricho, faltaDinero, nomina, pruebas, autobus}.contains(this);
}

extension EconomiaDeLaPartida on Manager {
  Modo get modoDeEconomia => opciones.realismo.modoDe(Sistema.economia);
  bool get _conEconomia => modoDeEconomia != Modo.apagado;
  bool get conPatrimonio => _conEconomia && opciones.realismo.activo(Sistema.patrimonio);

  int _parte(double parte, int minimo, int maximo) => redondeaCien((money * parte).clamp(minimo, maximo));

  // ── EL TREN DE VIDA ───────────────────────────────────────────────────────

  /// Hasta el cuarto, el que toca por lo que tienes. De ahí para arriba, el que
  /// se te ha pegado.
  int get trenDeHoy {
    final int pega = trenQuePega(money);
    if (!_conEconomia) return min(pega, kTrenQueNoSePega);
    return max(bolsillo.tren, min(pega, kTrenQueNoSePega)).clamp(0, max(bolsillo.tope, 0));
  }

  int get costeDelTren => kTrenes[trenDeHoy].coste;

  void _elTren() {
    final Bolsillo b = bolsillo;
    final int pega = min(trenQuePega(money), b.tope);
    if (b.tren <= kTrenQueNoSePega) b.tren = min(pega, kTrenQueNoSePega);
    if (b.tren >= kTrenQueNoSePega && pega > b.tren && mesDeHoy - b.trenDesde >= kMesesPorEscalon) {
      b
        ..tren += 1
        ..trenDesde = mesDeHoy;
    } else if (b.tren < kTrenQueNoSePega) {
      b.trenDesde = mesDeHoy;
    }
    final int gusto = gustoDelTren(b.tren, mesDeHoy - b.trenDesde);
    if (gusto > 0 && currentFighter.morale < 85) currentFighter.morale += gusto;
    // Vivir muy por debajo de lo que ganas: en casa lo respetan un tiempo.
    if (trenQuePega(money) - b.tren >= 3 && vida.conPareja) vida.tension = min(100, vida.tension + 1);
    // Sin dinero no hay tren que valga: lo bajan ellos.
    if (money < 0 && b.tren > kTrenQueNoSePega) {
      b
        ..tren = kTrenQueNoSePega
        ..trenDesde = mesDeHoy;
      currentFighter.morale = max(5, currentFighter.morale - 12);
      if (vida.conPareja) vida.tension = min(100, vida.tension + 12);
      alBuzon('Tu casa', 'Hoy han devuelto las llaves del coche de alquiler, el chef y dos tarjetas. Nadie ha discutido.', tipo: 'dinero');
    }
  }

  int get mesesParaRecortar => max(0, bolsillo.ultimoRecorte + kMesesEntreRecortes - mesDeHoy);

  String apretarse() {
    final Bolsillo b = bolsillo;
    if (b.tren <= kTrenQueNoSePega) return 'Ya vives con lo que toca.';
    if (mesesParaRecortar > 0) return 'El último recorte está reciente. Dales un respiro.';
    b
      ..tren -= 1
      ..tope = b.tren
      ..trenDesde = mesDeHoy
      ..ultimoRecorte = mesDeHoy;
    currentFighter.morale = max(5, currentFighter.morale - 5);
    if (vida.conPareja) vida.tension = min(100, vida.tension + 7);
    asi(Rasgo.prudencia, 3);
    return 'Ahora: ${kTrenes[b.tren].nombre}.\nEn casa hay una cena muy callada.';
  }

  void dejarQueSuba(int hasta) => bolsillo.tope = max(bolsillo.tren, hasta.clamp(0, kTrenes.length - 1));

  // ── LO QUE SE DEBE ────────────────────────────────────────────────────────

  void _deber(Acreedor con, int cuanto, {int? meses}) {
    if (cuanto <= 0) return;
    final Deuda? ya = bolsillo.deudas.where((d) => d.con == con).firstOrNull;
    final int total = cuanto + (ya?.queda ?? 0), cuota = cuotaPara(total, con, meses ?? plazoPara(total));
    if (ya == null) {
      bolsillo.deudas.add(Deuda(con, total, cuota, desde: mesDeHoy));
    } else {
      ya
        ..queda = total
        ..cuota = cuota;
    }
  }

  /// Al cerrar el mes: lo que no cabe en el descubierto no se perdona, pasa al
  /// banco. Con la economía apagada, como antes.
  void cerrarElMesEnRojo() {
    if (money >= -5000) return;
    if (_conEconomia) {
      final int falta = -5000 - money;
      _deber(Acreedor.banco, falta);
      if (bolsillo.hechas.add('rojo')) {
        alBuzon('El banco', 'Lo que falta (${enDolares(falta)}) pasa a ser un préstamo. La primera cuota, el mes que viene.', tipo: 'dinero');
      }
    }
    money = -5000;
  }

  void _lasDeudas() {
    for (final d in bolsillo.deudas.toList()) {
      if (d.con == Acreedor.promotora) continue;
      final int toca = min(d.cuota, d.queda);
      if (money < toca && money < 1500) {
        // Lo que no se paga, crece.
        d
          ..impagos += 1
          ..queda = (d.queda * (1 + d.con.interes * 2)).round();
        continue;
      }
      apuntar('Deudas', -toca);
      d
        ..impagos = 0
        ..queda = ((d.queda - toca) * (1 + d.con.interes)).round();
      if (d.queda < 60) _saldada(d);
    }
  }

  void _saldada(Deuda d) {
    bolsillo.deudas.remove(d);
    if (bolsillo.deudas.every((x) => x.con == Acreedor.promotora) && bolsillo.embargo) bolsillo.embargo = false;
    if (peleasTu) currentFighter.morale = min(100, currentFighter.morale + 6);
    alBuzon(d.con.nombre, 'Última cuota. No debes nada.', tipo: 'dinero');
  }

  /// Lo que se quedan de una bolsa antes de que la veas.
  void cobranDeTuBolsa(int bolsa) {
    if (!_conEconomia || bolsa <= 0) return;
    final Deuda? adelanto = bolsillo.deudas.where((d) => d.con == Acreedor.promotora).firstOrNull;
    if (adelanto != null) {
      final int n = min(adelanto.queda, bolsa);
      apuntar('Deudas', -n);
      adelanto.queda -= n;
      if (adelanto.queda <= 0) bolsillo.deudas.remove(adelanto);
    }
    if (bolsillo.embargo) {
      int parte = (bolsa * kParteEmbargada).round();
      for (final d in bolsillo.deudas.toList()) {
        if (d.con == Acreedor.promotora || parte <= 0) continue;
        final int n = min(parte, d.queda);
        apuntar('Deudas', -n);
        parte -= n;
        d
          ..queda -= n
          ..impagos = 0;
        if (d.queda < 60) _saldada(d);
      }
    }
  }

  int get _entraAlAno {
    final Map<String, int> c = cuentasAnoPasado.isEmpty ? cuentasDelAno : cuentasAnoPasado;
    return c.entries.where((e) => e.value > 0 && !const {null, Fuente.otros}.contains(fuenteDe(e.key))).fold(0, (a, e) => a + e.value);
  }

  /// Lo que te prestaría hoy el banco, o por qué no.
  (int, String) get loQuePrestaElBanco {
    final Bolsillo b = bolsillo;
    if (b.embargo) return (0, 'Con un embargo encima, ni te hacen pasar.');
    if (b.deudas.any((d) => d.impagos > 0)) return (0, 'Primero, ponte al día.');
    if (tuEdad >= 60) return (0, 'A tu edad, el ordenador dice que no.');
    final int n = (_entraAlAno * 0.45 + patrimonio.valorDeLaCasa * 0.5 - b.loQueDebes).round();
    final int cabe = (n / 1000).floor() * 1000;
    if (cabe < 2000) return (0, 'Miran lo que entra y cierran la carpeta.');
    return (min(cabe, 2000000), 'Te lo dan si firmas tú.');
  }

  String pedirPrestado(int cuanto) {
    final (int tope, String dice) = loQuePrestaElBanco;
    if (cuanto > tope || cuanto <= 0) return dice;
    _deber(Acreedor.banco, cuanto);
    apuntar('Préstamo', cuanto);
    final Deuda d = bolsillo.deudas.firstWhere((x) => x.con == Acreedor.banco);
    return 'Firmas nueve hojas. ${enDolares(cuanto)} hoy y ${enDolares(d.cuota)} cada mes.';
  }

  String pagarDeuda(Deuda d) {
    if (d.con == Acreedor.promotora) return 'Eso se lo cobran solos de la próxima bolsa.';
    if (money < d.queda) return 'Te faltan ${enDolares(d.queda - money)}.';
    apuntar('Deudas', -d.queda);
    d.queda = 0;
    _saldada(d);
    return 'Pagado. Te devuelven el papel y no sabes dónde guardarlo.';
  }

  String renegociar(Deuda d) {
    if (d.con == Acreedor.promotora || d.rebajada) return 'Eso ya se habló una vez.';
    d
      ..rebajada = true
      ..impagos = 0
      ..queda = (d.queda * 1.08).round();
    d.cuota = cuotaPara(d.queda, d.con, plazoPara(d.queda) * 2);
    return 'Ahora son ${enDolares(d.cuota)} al mes, el doble de tiempo.\nAl final pagarás más. Este mes, menos.';
  }

  bool get puedesPedirAdelanto =>
      _conEconomia && peleasTu && currentLeague != null && scheduledFight == null && fightsLeftOnContract > 0 && currentContractPurse >= 1000 &&
      !bolsillo.deudas.any((d) => d.con == Acreedor.promotora);

  String pedirAdelanto() {
    if (!puedesPedirAdelanto) return 'Ahora mismo no te adelantan nada.';
    if (promoterSatisfaction < 35) return 'Leen el mensaje y no contestan.';
    final int n = redondeaCien(currentContractPurse * 0.6);
    bolsillo.deudas.add(Deuda(Acreedor.promotora, n, n, desde: mesDeHoy));
    apuntar('Préstamo', n);
    promoterSatisfaction = max(0, promoterSatisfaction - 6);
    gestoAnte(Mirada.promotores, -2);
    return '${enDolares(n)} a cuenta de la próxima pelea.\nAhora saben que te hacía falta.';
  }

  // ── EN QUÉ TE MUEVES ──────────────────────────────────────────────────────

  int get valorDelCoche => bolsillo.coche == null ? 0 : valorDelVehiculo(bolsillo.coche!, mesDeHoy - bolsillo.cocheDesde);

  String comprarCoche(Vehiculo v, {bool aPlazos = false}) {
    final int coste = v.precio - valorDelCoche;
    if (bolsillo.coche == v) return 'Ese ya lo tienes.';
    if (!aPlazos && money < coste) return 'Te faltan ${enDolares(coste - money)}.';
    if (aPlazos && (money < coste * 0.2 || loQuePrestaElBanco.$1 < coste * 0.8)) return 'A plazos tampoco sale: miran lo que entra.';
    if (coste < 0) {
      apuntar('Coche', -coste);
    } else if (aPlazos) {
      apuntar('Coche', -(coste * 0.2).round());
      _deber(Acreedor.taller, (coste * 0.8).round());
    } else {
      apuntar('Coche', -coste);
    }
    bolsillo
      ..coche = v
      ..cocheDesde = mesDeHoy;
    if (v == Vehiculo.deportivo) {
      ponerHito(TipoHito.vida, 'El coche de los carteles');
      gestoAnte(Mirada.gimnasio, -2);
      asi(Rasgo.materialismo, 4);
    }
    return v.texto;
  }

  String venderCoche() {
    final int n = valorDelCoche;
    if (bolsillo.coche == null) return 'No tienes coche.';
    apuntar('Venta', n);
    bolsillo.coche = null;
    return '${enDolares(n)}. Vuelves en autobús, con las llaves de casa sueltas en el bolsillo.';
  }

  void _elCoche(Random r) {
    final Vehiculo? v = bolsillo.coche;
    if (v == null) return;
    apuntar('Coche', -v.alMes);
    if (v.seguidores > 0) currentFighter.gainFollowers(v.seguidores);
    if (v.riesgo > 0 && r.nextDouble() < v.riesgo) {
      // El suelo no mira si peleas en tres semanas.
      final int dias = 12 + r.nextInt(20);
      if (peleasTu) injuredWeeks = max(injuredWeeks, dias ~/ 2);
      final int n = valorDelCoche ~/ 2;
      apuntar('Coche', n);
      bolsillo.coche = null;
      alBuzon('Urgencias', 'Una rotonda mojada. La moto se ha quedado allí. Tú, $dias días sin entrenar.', tipo: 'dinero');
      asi(Rasgo.prudencia, 5);
    }
  }

  // ── A MEDIAS ──────────────────────────────────────────────────────────────

  /// Lo que se le da llevar algo a uno de los tuyos. No se dice: se nota.
  int manoDe(Cercano c) => (22 + suerteFija(c.semilla, 611) * 68).round();

  /// Lo que se sabe de cómo es con el dinero.
  String loQueSeSabeDe(Cercano c) => switch (manoDe(c)) {
        >= 70 => 'Lleva una libreta con lo que ha gastado en gasolina desde 2009.',
        >= 48 => 'Nunca ha llevado nada. Tampoco ha roto nada.',
        >= 34 => 'Ya empezó una cosa con un primo. No habla del primo.',
        _ => 'Es la tercera idea este año. Las otras dos también eran la buena.',
      };

  String nombreDeAMedias(AMedias a) => switch (a.que) {
        NegocioAMedias.gimnasio => gimnasiosDelMundo.casas[a.con]?.nombre.split(' (').first ?? 'El gimnasio',
        NegocioAMedias.promotora => availableLeagues.where((l) => l.acronym == a.con).firstOrNull?.name ?? a.con,
        NegocioAMedias.bar => _socio(a) == null ? 'El bar de siempre' : 'El bar de ${_socio(a)!.nombre}',
        _ => a.que.titulo,
      };

  Cercano? _socio(AMedias a) => casa.todos.where((c) => c.clave == a.con).firstOrNull;

  /// En qué se puede entrar hoy: qué, con quién y cuánto.
  List<(NegocioAMedias, String, int)> get dondePonerDinero {
    if (!conPatrimonio || bolsillo.aMedias.length >= kCosasAMedias) return const [];
    bool ya(NegocioAMedias n) => bolsillo.aMedias.any((a) => a.que == n);
    return [
      if (!ya(NegocioAMedias.piso)) (NegocioAMedias.piso, '', loQuePide(NegocioAMedias.piso).entrada),
      if (!ya(NegocioAMedias.escuela)) (NegocioAMedias.escuela, '', loQuePide(NegocioAMedias.escuela).entrada),
      if (!ya(NegocioAMedias.marca) && currentFighter.socialMediaFollowers >= 80000)
        (NegocioAMedias.marca, '', loQuePide(NegocioAMedias.marca).entrada),
      if (!ya(NegocioAMedias.gimnasio) && playerGym == null && tuCasa != null && tuCasa!.clave != 'tuyo')
        (NegocioAMedias.gimnasio, tuCasa!.clave, loQuePide(NegocioAMedias.gimnasio).entrada * max(1, tuCasa!.nivel)),
      if (!ya(NegocioAMedias.promotora))
        for (final l in _promotorasQueVenden.take(2))
          (NegocioAMedias.promotora, l.acronym, loQuePide(NegocioAMedias.promotora).entrada * max(1, l.prestige ~/ 25)),
    ];
  }

  /// Las que buscan quien ponga dinero: no la de arriba, ni la que va sobrada.
  Iterable<League> get _promotorasQueVenden => modoDePromotoras == Modo.apagado
      ? const []
      : todasLasPromotoras.where((l) =>
          l.prestige < 75 && ligaActiva(l) && l.acronym != currentLeague?.acronym && promotoraDe(l) != null && saludDe(promotoraDe(l)!) != SaludDeLiga.sobrada);

  String entrarEn(NegocioAMedias n, String con, int cuanto, {int mano = 55}) {
    if (bolsillo.aMedias.length >= kCosasAMedias) return 'Con tres cosas a medias ya no sabes en cuál estás.';
    if (money < cuanto) return 'Te faltan ${enDolares(cuanto - money)}.';
    apuntar('A medias', -cuanto);
    bolsillo.aMedias.add(AMedias(n, con, cuanto, desde: mesDeHoy, mano: mano));
    if (n == NegocioAMedias.gimnasio) gimnasiosDelMundo.casas[con]?.caja += cuanto ~/ 1000;
    if (n == NegocioAMedias.escuela) gestoAnte(Mirada.aficion, 3);
    asi(Rasgo.ambicion, 2);
    return 'Una firma, un apretón de manos y ${enDolares(cuanto)} menos.\nDesde hoy también es cosa tuya.';
  }

  String salirDe(AMedias a) {
    final int n = a.valor;
    bolsillo.aMedias.remove(a);
    apuntar('A medias', n);
    if (a.que == NegocioAMedias.bar) _socio(a)?.acercar(-10);
    return n >= a.puesto ? 'Te dan ${enDolares(n)}. Pusiste menos.' : 'Te dan ${enDolares(n)}. Habías puesto ${enDolares(a.puesto)}.';
  }

  bool get _apareces {
    if (fuera != null) return false;
    final p = repartoDeHoy;
    return (p[Tarde.amigos] ?? 0) + (p[Tarde.familia] ?? 0) >= 4;
  }

  (double, PorQueVa) _haciaDonde(AMedias a, Random r) {
    switch (a.que) {
      case NegocioAMedias.gimnasio:
        final GimnasioVivo? g = gimnasiosDelMundo.casas[a.con];
        if (g == null || g.enApuros) return (g == null ? 0 : 18, PorQueVa.casaEnferma);
        return (56 + (g.gestion - 100) * 0.8 + min(12, g.campeones.length * 2), g.gestion >= 97 ? PorQueVa.casaSana : PorQueVa.flojo);
      case NegocioAMedias.promotora:
        final League? l = availableLeagues.where((x) => x.acronym == a.con).firstOrNull;
        final PromotoraViva? p = l == null ? null : promotoraDe(l);
        if (l == null || p == null || !ligaActiva(l)) return (0, PorQueVa.casaEnferma);
        return switch (saludDe(p)) {
          SaludDeLiga.sobrada => (82, PorQueVa.casaSana),
          SaludDeLiga.bien => (66, PorQueVa.casaSana),
          SaludDeLiga.justa => (48, PorQueVa.normal),
          SaludDeLiga.enApuros => (26, PorQueVa.casaEnferma),
          SaludDeLiga.enLasUltimas => (8, PorQueVa.casaEnferma),
        };
      case NegocioAMedias.bar:
        final bool estas = _apareces;
        final double h = 2 + a.mano * 0.88 + (estas ? 8 : -12);
        return (h, a.mano < 42 ? PorQueVa.malSocio : !estas ? PorQueVa.ausente : a.mano >= 68 ? PorQueVa.buenSocio : h >= 60 ? PorQueVa.lleno : PorQueVa.normal);
      case NegocioAMedias.escuela:
        final double h = 44 + min(18, tuAficion.fidelidad * 0.22) + (_apareces ? 6 : -14);
        return (h, _apareces ? (h >= 60 ? PorQueVa.lleno : PorQueVa.normal) : PorQueVa.ausente);
      case NegocioAMedias.piso:
        // El inquilino dura; y cuando falla, falla tres o cuatro meses.
        final int suerte = (suerteFija(bolsillo.semilla ^ a.desde, mesDeHoy ~/ 4) * 100).floor();
        return suerte < 9 ? (12, PorQueVa.sinPagar) : suerte < 16 ? (22, PorQueVa.vacio) : (66, PorQueVa.inquilino);
      case NegocioAMedias.marca:
        final f = currentFighter.history.firstOrNull;
        final int sinPelear = f == null ? 99 : mesDeHoy - (f.ano * 12 + f.mes - 1);
        final double h = 18 + tuAficion.fidelidad * 0.45 + min(24, log(1 + currentFighter.socialMediaFollowers / 20000) * 9) - (sinPelear > 10 ? 30 : 0);
        return (h, sinPelear > 10 || h < 40 ? PorQueVa.sinTi : PorQueVa.tuNombre);
    }
  }

  void _loDeAMedias(Random r) {
    for (final a in bolsillo.aMedias.toList()) {
      final (double hacia, PorQueVa porque) = _haciaDonde(a, r);
      a
        ..salud = (a.salud + (hacia - a.salud) * 0.18 + (r.nextDouble() - 0.5) * 5).clamp(0, 100)
        ..porque = mesDeHoy - a.desde < 3 ? PorQueVa.nuevo : porque;
      final int n = a.deEsteMes;
      // Lo que falta no se pide sin avisar cuando no hay: se come lo de dentro.
      if (n < 0 && money < -n + 500) {
        a.salud = max(0, a.salud - 3);
      } else {
        apuntar('A medias', n);
        a.cobrado += n;
      }
      a.malos = a.salud < kSeHunde ? a.malos + 1 : 0;
      if (a.malos >= kMesesHundido || (hacia == 0 && a.salud < 40)) _cierra(a);
    }
  }

  void _cierra(AMedias a) {
    final String nombre = nombreDeAMedias(a);
    final int queda = redondeaCien(a.puesto * (a.que == NegocioAMedias.piso ? 0.6 : 0.12));
    bolsillo.aMedias.remove(a);
    apuntar('A medias', queda);
    if (a.que == NegocioAMedias.bar) _socio(a)?.acercar(-6);
    recordar(TipoDeHecho.vida, quien: [tuId], importancia: 2, datos: {'que': 'cierra', 'm': a.que.name});
    alBuzon(nombre, 'Se acabó. Bajan la persiana y te llegan ${enDolares(queda)}.\nHabías puesto ${enDolares(a.puesto)}.', tipo: 'dinero');
  }

  // ── LOS PAPELES ───────────────────────────────────────────────────────────

  Cercano? get quienLlevaTusPapeles => bolsillo.papeles != LosPapeles.familiar
      ? null
      : casa.estan.where((c) => c.papel.hermanos || c.papel == Papel.pareja || c.papel == Papel.madre).firstOrNull;

  bool get hayFamiliarParaLosPapeles =>
      casa.estan.any((c) => c.papel.hermanos || c.papel == Papel.pareja || c.papel == Papel.madre);

  String ponerPapeles(LosPapeles p) {
    if (p == LosPapeles.familiar && !hayFamiliarParaLosPapeles) return 'En casa no hay quien pueda llevarlo.';
    final Cercano? antes = quienLlevaTusPapeles;
    bolsillo.papeles = p;
    if (antes != null && p != LosPapeles.familiar) {
      antes.acercar(-8);
      return '${antes.nombre} te devuelve la carpeta ordenada por colores. No dice nada.';
    }
    if (p == LosPapeles.familiar) quienLlevaTusPapeles?.acercar(4);
    return p.texto;
  }

  void _losPapeles(Random r) {
    if (bolsillo.papeles.alMes > 0) apuntar('Papeles', -bolsillo.papeles.alMes);
    // La carta llega una vez al año, por lo del año pasado.
    if (month != 6 || bolsillo.carta > 0 || year - bolsillo.ultimaCarta < 3) return;
    final int entro = _entraAlAno;
    if (entro < 30000) return;
    final Cercano? c = quienLlevaTusPapeles;
    if (r.nextDouble() < probabilidadDeCarta(bolsillo.papeles, mano: c == null ? 40 : manoDe(c), muchoDinero: entro > 250000)) {
      bolsillo.ultimaCarta = year;
      bolsillo.carta = redondeaCien((entro * (0.02 + r.nextDouble() * 0.035)).clamp(900, 220000));
    }
  }

  int impuestoConDespacho(int impuesto) =>
      _conEconomia && bolsillo.papeles == LosPapeles.despacho ? (impuesto * (1 - kAhorroDelDespacho)).round() : impuesto;

  // ── CÓMO ESTÁS ────────────────────────────────────────────────────────────

  /// Lo que sale cada mes pase lo que pase.
  int get loQueSaleAlMes {
    int n = costeDeVida + vida.manutencion + mantenimientoDeLaCasa + bolsillo.cuotas + bolsillo.papeles.alMes + (bolsillo.coche?.alMes ?? 0);
    for (final d in bolsillo.deudas.where((d) => d.con == Acreedor.promotora)) {
      n -= d.cuota;
    }
    if (currentGym != null) n += cuotaDe(currentGym!);
    return n + costeDeTuEquipo;
  }

  /// Lo que entra sin pelear.
  int get loQueEntraAlMes => (totalSponsorIncome * 0.9).round() + bolsillo.aMedias.fold(0, (a, x) => a + max(0, x.deEsteMes));

  /// Meses que aguantas sin cobrar una bolsa; null si no hace falta.
  int? get mesesQueAguantas {
    final int neto = loQueSaleAlMes - loQueEntraAlMes;
    return neto <= 0 ? null : max(0, money) ~/ neto;
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  void mesDelBolsillo() {
    if (!_conEconomia) return;
    if (bolsillo.semilla == 0) {
      // Quien ya tenía dinero ya vivía de alguna manera.
      bolsillo
        ..semilla = 1 + azarDeHistorias.nextInt(1 << 30)
        ..tren = trenQuePega(money)
        ..trenDesde = mesDeHoy - 12;
    }
    final Random r = Random(bolsillo.semilla ^ (mesDeHoy * 6151));
    bolsillo.techo = max(bolsillo.techo, money);
    _elTren();
    _lasDeudas();
    _losPapeles(r);
    if (conPatrimonio) {
      _elCoche(r);
      _loDeAMedias(r);
    }
    _elAval();
    if (modoDeEconomia != Modo.completo) {
      _soloLasUrgencias();
    } else {
      _loQueTraeElDinero(r);
    }
  }

  /// Sin gestionarlo tú: lo que no puede esperar se resuelve por lo sano.
  void _soloLasUrgencias() {
    if (bolsillo.carta > 0) {
      _deber(Acreedor.hacienda, bolsillo.carta, meses: 12);
      bolsillo.carta = 0;
    }
    final Deuda? d = bolsillo.deudas.where((d) => d.impagos >= kImpagosQueAguantan).firstOrNull;
    if (d != null) _vanAPorLoTuyo(d);
  }

  /// Por orden: el coche, lo que tengas a medias, la casa y, si no queda nada,
  /// un trozo de cada bolsa. Nunca la carrera.
  String _vanAPorLoTuyo(Deuda d) {
    d.impagos = 0;
    void abona(int n) {
      final int va = min(n, d.queda);
      apuntar('Venta', n);
      apuntar('Deudas', -va);
      d.queda -= va;
      if (d.queda < 60) _saldada(d);
    }

    if (bolsillo.coche != null) {
      final int n = (valorDelCoche * 0.8).round();
      bolsillo.coche = null;
      abona(n);
      return 'Se llevan el coche una mañana, con tu bolsa de deporte dentro.';
    }
    if (bolsillo.aMedias.isNotEmpty) {
      final AMedias a = bolsillo.aMedias.first;
      bolsillo.aMedias.remove(a);
      abona((a.valor * 0.8).round());
      return 'Tu parte de «${nombreDeAMedias(a)}» cambia de manos.';
    }
    if (patrimonio.casa > 0 && d.queda > 12000) {
      final int n = (patrimonio.valorDeLaCasa * kVentaForzada).round();
      patrimonio
        ..casa = 0
        ..extras.clear();
      abona(n);
      if (vida.conPareja) vida.tension = min(100, vida.tension + 25);
      currentFighter.morale = max(5, currentFighter.morale - 15);
      ponerHito(TipoHito.vida, 'El banco se queda con tu casa');
      return 'Tenéis dos semanas para sacar las cosas. La casa ya no es tuya.';
    }
    bolsillo.embargo = true;
    return 'De cada bolsa, tres de cada diez van para ellos hasta que acabe.';
  }

  // ── EL AVAL ───────────────────────────────────────────────────────────────

  void _elAval() {
    final Bolsillo b = bolsillo;
    if (b.aval <= 0 || mesDeHoy < b.avalHasta) return;
    final Cercano? c = casa.todos.where((x) => x.clave == b.avalDe).firstOrNull;
    final int n = b.aval;
    b.aval = 0;
    if (c == null || !c.esta || manoDe(c) >= 45) {
      c?.acercar(10);
      if (c != null && c.esta) {
        mensajeDe(c.nombre, 'Última cuota pagada. Te debo una cena desde hace un año. Hoy.');
        currentFighter.morale = min(100, currentFighter.morale + 5);
      }
      return;
    }
    final int falta = redondeaCien(n * 0.7);
    _deber(Acreedor.amigo, falta);
    c.acercar(-22);
    recordar(TipoDeHecho.desplante, quien: [idDeCercano(c), tuId], importancia: 3, datos: {'que': 'aval'});
    alBuzon('El banco', '${c.nombre} ha dejado de pagar. Donde ponía avalista, pone tu nombre: ${enDolares(falta)}.', tipo: 'dinero');
  }

  // ── LAS DECISIONES ────────────────────────────────────────────────────────

  void _loQueTraeElDinero(Random r) {
    if (pendingEvent != null || fuera != null || !cabeOtraDecision) {
      // La carta y el impago esperan un mes; no se pierden.
      return;
    }
    final bool urge = bolsillo.carta > 0 || bolsillo.deudas.any((d) => d.impagos >= kImpagosQueAguantan);
    if (!urge && (mesDeHoy - bolsillo.ultimaDecision < 5 || r.nextInt(100) >= (34 * opciones.realismo.factorDeFrecuencia).round())) return;
    for (final q in [LoDelDinero.impago, LoDelDinero.carta, ...[...LoDelDinero.values]..shuffle(r)]) {
      final RandomEvent? e = esDeEstaCarrera(q) ? loQueTraeElDinero(q, r) : null;
      if (e == null) continue;
      bolsillo.ultimaDecision = mesDeHoy;
      contarDecision();
      traer(e);
      return;
    }
  }

  bool _nueva(LoDelDinero q) => !bolsillo.hechas.contains(q.name);

  /// Las que le tocan a esta carrera: algo más de la mitad.
  bool esDeEstaCarrera(LoDelDinero q) => !q.deCadaCarrera || suerteFija(bolsillo.semilla, 40 + q.index) < 0.58;
  void _hecha(LoDelDinero q) => bolsillo.hechas.add(q.name);

  RandomEvent? loQueTraeElDinero(LoDelDinero q, Random r) {
    final Bolsillo b = bolsillo;
    Cercano? uno(bool Function(Cercano) va) {
      final l = casa.estan.where((c) => c.edad(year) >= 20 && c.edad(year) < 64 && va(c)).toList();
      return l.isEmpty ? null : l[r.nextInt(l.length)];
    }

    switch (q) {
      case LoDelDinero.impago:
        final Deuda? d = b.deudas.where((d) => d.impagos >= kImpagosQueAguantan).firstOrNull;
        return d == null ? null : _elImpago(d);
      case LoDelDinero.carta:
        return b.carta > 0 ? _laCarta(b.carta) : null;
      case LoDelDinero.cena:
        final f = currentFighter.history.firstOrNull;
        final bool ayer = f != null && f.result == 'W' && mesDeHoy - (f.ano * 12 + f.mes - 1) <= 1;
        return _nueva(q) && peleasTu && ayer && currentContractPurse >= 15000 && money >= 25000 ? _laCena() : null;
      case LoDelDinero.bar:
        final Cercano? c = uno((c) => !c.papel.padres && c.papel != Papel.pareja && c.papel != Papel.mentor && c.papel != Papel.hijo && c.cerca >= 35);
        return _nueva(q) && conPatrimonio && c != null && money >= 45000 && b.aMedias.length < kCosasAMedias ? _elBar(c) : null;
      case LoDelDinero.aval:
        final Cercano? c = uno((c) => (c.papel == Papel.amigo || c.papel.hermanos) && c.cerca >= 30);
        return _nueva(q) && c != null && money >= 20000 && b.aval == 0 ? _elAvalSePide(c) : null;
      case LoDelDinero.pideMas:
        final AMedias? a = b.aMedias.where((a) => !a.pidio && a.salud < 32 && mesDeHoy - a.desde >= 6).firstOrNull;
        return a == null || money < a.puesto * 0.4 ? null : _pideMas(a);
      case LoDelDinero.doceSueldos:
        return b.tren > kTrenQueNoSePega && money < kTrenes[b.tren].coste * 9 && money > 0 ? _doceSueldos() : null;
      case LoDelDinero.capricho:
        return _nueva(q) && conPatrimonio && peleasTu && b.coche != Vehiculo.deportivo && money >= 230000 ? _elCapricho() : null;
      case LoDelDinero.cinturon:
        final Hecho? h = archivo.de(tuId).where((h) => h.tipo == TipoDeHecho.titulo && h.quien.first == tuId).lastOrNull;
        return _nueva(q) && !entrenando && h != null && (money < 4000 || b.loQueDebes > max(8000, money)) ? _elCinturon(h.org) : null;
      case LoDelDinero.vitrina:
        return _nueva(q) && b.vendido.isNotEmpty && money >= b.vendidoPor * 5 ? _laVitrina() : null;
      case LoDelDinero.faltaDinero:
        final bool lleva = b.papeles == LosPapeles.gestoria || b.papeles == LosPapeles.despacho;
        return _nueva(q) && lleva && money >= 120000 ? _faltaDinero() : null;
      case LoDelDinero.nomina:
        final Cercano? c = uno((c) => c.papel.hermanos && c.cerca >= 30);
        return _nueva(q) && peleasTu && c != null && money >= 60000 ? _laNomina(c) : null;
      case LoDelDinero.pruebas:
        final l = [for (final c in companeros) if (delMundo(c) != null) c];
        return _nueva(q) && peleasTu && money >= 6000 && l.isNotEmpty ? _lasPruebas(l[r.nextInt(l.length)]) : null;
      case LoDelDinero.autobus:
        return _nueva(q) && conPatrimonio && peleasTu && b.coche == null && currentFighter.socialMediaFollowers >= 40000 ? _elAutobus() : null;
    }
  }

  RandomEvent _faltaDinero() {
    final int falta = _parte(0.07, 6000, 400000);
    return RandomEvent(
      'No cuadra',
      'Has sumado los recibos tú, una noche que no podías dormir. Faltan ${enDolares(falta)}, de poco en poco, siempre a final de mes.\nQuien te lleva los papeles estrenó casa en marzo.',
      'Denunciar',
      'Hablarlo a solas',
      (m) {
        m._hecha(LoDelDinero.faltaDinero);
        final int ab = redondeaCien((falta * 0.1).clamp(1500, 20000));
        m
          ..apuntar('Tu dinero', -falta)
          ..apuntar('Papeles', -ab)
          ..pagarCadaMes('Lo que te devuelve el juez', redondeaCien(falta * 0.75 / 12), 12);
        m.bolsillo.papeles = LosPapeles.tu;
        m.gestoAnte(Mirada.medios, 1);
        m.asi(Rasgo.responsabilidad, 3);
        return 'Pagas ${enDolares(ab)} de abogado y sales en las noticias por algo que no es pelear.\nEl juez manda devolver casi todo, en doce plazos. Los papeles vuelven a la caja de zapatos.';
      },
      (m) {
        m._hecha(LoDelDinero.faltaDinero);
        m.apuntar('Tu dinero', -redondeaCien(falta * 0.5));
        m.bolsillo.papeles = LosPapeles.tu;
        return 'Llora. Te transfiere la mitad allí mismo y vacía la mesa en una caja.\nNadie más lo sabrá. La otra mitad, tampoco.';
      },
      optionC: 'Pedir las claves y no decir nada',
      onOptionC: (m) {
        m._hecha(LoDelDinero.faltaDinero);
        m.apuntar('Tu dinero', -falta);
        m.currentFighter.morale = max(5, m.currentFighter.morale - 4);
        m.asi(Rasgo.prudencia, 4);
        return 'Desde mañana firmas tú cada pago. ${enDolares(falta)} que no vuelven.\nOs seguís dando los buenos días.';
      },
    );
  }

  RandomEvent _laNomina(Cercano c) {
    final int alMes = redondeaCien((money * 0.012).clamp(900, 4000));
    return RandomEvent(
      'Ya he avisado en el trabajo',
      '${c.nombre} ha dejado su empleo. Lo cuenta sonriendo, con la mochila todavía puesta: quiere trabajar contigo.\n${loQueSeSabeDe(c)}\nNo te lo ha preguntado antes.',
      'Hacerle un contrato',
      'Decirle que lo recupere',
      (m) {
        m._hecha(LoDelDinero.nomina);
        m.pagarCadaMes('La nómina de ${c.nombre}', -alMes, 24);
        c.acercar(15);
        if (m.manoDe(c) >= 48) {
          m.bolsillo.papeles = LosPapeles.familiar;
          return '${enDolares(alMes)} al mes, dos años. A la semana ha encontrado tres facturas pagadas dos veces.\nTus papeles pasan a sus manos.';
        }
        return '${enDolares(alMes)} al mes, dos años. Contesta a tu teléfono y te lleva la bolsa.\nTu entrenador pregunta qué hace exactamente.';
      },
      (m) {
        m._hecha(LoDelDinero.nomina);
        c.acercar(-20);
        m.asi(Rasgo.prudencia, 3);
        return 'Se quita la mochila despacio.\nSu puesto ya lo tiene otro.';
      },
      optionC: 'Pagarle unos meses mientras busca',
      onOptionC: (m) {
        m._hecha(LoDelDinero.nomina);
        m.pagarCadaMes('Lo que le pasas a ${c.nombre}', -redondeaCien(alMes * 0.7), 5);
        c.acercar(3);
        return 'Cinco meses. «Vale. Pero yo quería estar contigo.»';
      },
    );
  }

  RandomEvent _lasPruebas(String quien) {
    const int n = 1400;
    return RandomEvent(
      'Un papel doblado en cuatro',
      '$quien pelea en tres semanas y no va a poder: le faltan ${enDolares(n)} para las pruebas médicas.\nNo te lo ha pedido. Lo has visto contando billetes en el banco del vestuario.',
      'Pagárselas sin que se entere',
      'Pagárselas en persona',
      (m) {
        m._hecha(LoDelDinero.pruebas);
        m.apuntar('Tu gente', -n);
        m.currentFighter.morale = min(100, m.currentFighter.morale + 4);
        m.asi(Rasgo.humildad, 4);
        m.gestoAnte(Mirada.gimnasio, 4);
        return 'En recepción le dicen que ha habido un error a su favor.\nPelea. Todo el gimnasio sabe quién fue el error.';
      },
      (m) {
        m._hecha(LoDelDinero.pruebas);
        m.apuntar('Tu gente', -n);
        final Fighter? f = m.delMundo(quien);
        if (f != null) m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 3, datos: {'que': 'pruebas'});
        m.gestoAnte(Mirada.gimnasio, 1);
        return 'Tarda en cogerlo. «Te lo devuelvo.»\nNo se le va a olvidar.';
      },
      optionC: 'No decir que lo has visto',
      onOptionC: (m) {
        m._hecha(LoDelDinero.pruebas);
        m.gestoAnte(Mirada.gimnasio, -2);
        m.currentFighter.morale = max(5, m.currentFighter.morale - 2);
        return 'Guarda los billetes al verte entrar.\nEsa noche se cae una pelea del cartel.';
      },
    );
  }

  RandomEvent _elAutobus() {
    return RandomEvent(
      'Línea 14, asiento de atrás',
      'Alguien te ha hecho una foto dormido en el autobús, con la bolsa entre las piernas y un ojo morado.\nLa ha visto medio país. Una marca de coches pregunta si te apetece dejar de ir en autobús.',
      'Que manden el coche',
      'Decir que vas bien así',
      (m) {
        m._hecha(LoDelDinero.autobus);
        m.bolsillo
          ..coche = Vehiculo.berlina
          ..cocheDesde = m.mesDeHoy;
        final int n = m.currentFighter.gainFollowers(1500);
        m.tuAficion.fidelidad = max(3, m.tuAficion.fidelidad - 4);
        return 'Llega con un lazo y tres cámaras: +$n seguidores. Es tuyo; el seguro, también.\nEn la línea 14 han pegado la foto detrás del conductor.';
      },
      (m) {
        m._hecha(LoDelDinero.autobus);
        m.tuAficion.fidelidad = min(97, m.tuAficion.fidelidad + 7);
        m.gestoAnte(Mirada.aficion, 5);
        m.asi(Rasgo.humildad, 5);
        return 'Al día siguiente, la mitad del autobús te guarda el asiento.\nLa otra mitad te despierta en tu parada.';
      },
    );
  }

  RandomEvent _elImpago(Deuda d) => RandomEvent(
        'Un número que no conoces',
        'Llaman a la hora de comer. ${d.con.nombre}: tres cuotas sin pagar y ${enDolares(d.queda)} por delante.\nLa voz es amable. Tiene delante una lista de lo que es tuyo.',
        'Que se lleven lo que sea',
        d.rebajada ? 'Un trozo de cada bolsa' : 'Pedir otra cuota',
        (m) => m._vanAPorLoTuyo(d),
        (m) {
          if (!d.rebajada) return m.renegociar(d);
          d.impagos = 0;
          m.bolsillo.embargo = true;
          return 'De cada bolsa, tres de cada diez van para ellos hasta que acabe.';
        },
      );

  RandomEvent _laCarta(int n) {
    final Cercano? c = quienLlevaTusPapeles;
    final bool serio = bolsillo.papeles == LosPapeles.gestoria || bolsillo.papeles == LosPapeles.despacho;
    final String por = serio
        ? 'Tu gestor ya la había visto venir.'
        : c != null
            ? '${c.nombre} la lee dos veces y se pone la mano en la frente.'
            : 'Buscas los recibos en la caja de zapatos. Hay dos de una pizzería.';
    return RandomEvent(
      'Un sobre con ventanita',
      'Hacienda ha mirado tu año pasado. Faltan ${enDolares(n)}.\n$por',
      'Pagarlo y cerrar la carpeta',
      'Pagarlo a plazos',
      (m) {
        m.bolsillo.carta = 0;
        m.apuntar('Impuestos', -n);
        m.cerrarElMesEnRojo();
        return '${enDolares(n)}. Duermes.';
      },
      (m) {
        m.bolsillo.carta = 0;
        m._deber(Acreedor.hacienda, n, meses: 18);
        return 'Dieciocho cuotas. Cada mes te acuerdas del sobre.';
      },
      optionC: 'Recurrir',
      onOptionC: (m) {
        m.bolsillo.carta = 0;
        final int ab = redondeaCien((n * 0.12).clamp(400, 9000));
        m.apuntar('Papeles', -ab);
        if (serio) {
          final int baja = redondeaCien(n * 0.45);
          m.apuntar('Impuestos', -baja);
          m.cerrarElMesEnRojo();
          return 'Tu gente tenía los papeles. Se queda en ${enDolares(baja)}, más ${enDolares(ab)} de abogado.';
        }
        m._deber(Acreedor.hacienda, redondeaCien(n * 1.15), meses: 18);
        return 'Sin papeles no hay recurso. Ahora es un quince por ciento más, a plazos, y ${enDolares(ab)} de abogado.';
      },
    );
  }

  RandomEvent _laCena() {
    final int cuenta = _parte(0.05, 1800, 24000);
    return RandomEvent(
      'La cuenta',
      'Ibais a ser cuatro. Sois veintitrés, y a la mitad no les habías visto nunca.\nEl camarero deja el platillo delante de ti sin preguntar: ${enDolares(cuenta)}.',
      'Pagar',
      'Pagar lo de los cuatro',
      (m) {
        m._hecha(LoDelDinero.cena);
        m.apuntar('Tu gente', -cuenta);
        m.currentFighter.morale = min(100, m.currentFighter.morale + 6);
        final int n = m.currentFighter.gainFollowers(900);
        m.asi(Rasgo.generosidad, 4);
        return 'Te aplauden. Alguien grita tu nombre y otro lo graba: +$n seguidores.\nLa semana que viene quieren repetir.';
      },
      (m) {
        m._hecha(LoDelDinero.cena);
        m.apuntar('Tu gente', -redondeaCien(cuenta / 5));
        for (final c in m.casa.estan.where((c) => c.papel == Papel.amigo || c.papel.hermanos)) {
          c.acercar(5);
        }
        m.asi(Rasgo.prudencia, 3);
        return 'Hay un silencio, y luego diecinueve personas buscando la cartera.\nLos cuatro de siempre se ríen hasta el coche.';
      },
      optionC: 'Irte por la cocina',
      onOptionC: (m) {
        m._hecha(LoDelDinero.cena);
        m.gestoAnte(Mirada.aficion, -4);
        m.gestoAnte(Mirada.medios, -3);
        m.asi(Rasgo.impulsividad, 2);
        return 'El cocinero te abre la puerta de atrás y te pide una foto.\nAl día siguiente hay un vídeo del platillo, solo, en mitad de la mesa.';
      },
    );
  }

  RandomEvent _elBar(Cercano c) {
    final int n = loQuePide(NegocioAMedias.bar).entrada;
    return RandomEvent(
      'Un local en la esquina',
      '${c.nombre} ha visto un local. Ha medido las mesas con pasos y ha dibujado la barra en una servilleta.\n${loQueSeSabeDe(c)}\nHacen falta ${enDolares(n)}, y nadie ha dicho todavía de dónde van a salir.',
      'Entrar a medias',
      'Decirle que no',
      (m) {
        m._hecha(LoDelDinero.bar);
        c.acercar(14);
        return m.entrarEn(NegocioAMedias.bar, c.clave, n, mano: m.manoDe(c));
      },
      (m) {
        m._hecha(LoDelDinero.bar);
        c.acercar(-14);
        m.asi(Rasgo.prudencia, 3);
        return 'Dobla la servilleta y se la guarda. «Tranquilo.»\nTarda meses en volver a llamarte.';
      },
      optionC: 'Darle algo y no querer saber más',
      onOptionC: (m) {
        m._hecha(LoDelDinero.bar);
        final int da = redondeaCien(n * 0.3);
        m.apuntar('Tu gente', -da);
        c.acercar(6);
        m.asi(Rasgo.generosidad, 3);
        return '${enDolares(da)}. No te lo va a devolver y los dos lo sabéis.';
      },
    );
  }

  RandomEvent _elAvalSePide(Cercano c) {
    final int n = redondeaCien((money * 0.35).clamp(12000, 90000));
    return RandomEvent(
      'Solo es una firma',
      '${c.nombre} necesita ${enDolares(n)} y el banco le ha pedido un nombre que valga algo.\n${loQueSeSabeDe(c)}\n«No tienes que poner nada. Solo firmar.»',
      'Firmar',
      'No firmar',
      (m) {
        m._hecha(LoDelDinero.aval);
        m.bolsillo
          ..avalDe = c.clave
          ..aval = n
          ..avalHasta = m.mesDeHoy + 14;
        c.acercar(12);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDeCercano(c)], importancia: 3, datos: {'que': 'aval'});
        return 'Tu nombre va debajo del suyo, en letra más pequeña.\nEl director te pide un autógrafo aparte.';
      },
      (m) {
        m._hecha(LoDelDinero.aval);
        c.acercar(-16);
        return '«Ya. Lo entiendo.» No lo entiende.';
      },
      optionC: 'Prestárselo tú',
      onOptionC: (m) {
        m._hecha(LoDelDinero.aval);
        final int va = redondeaCien(n * 0.5);
        m.apuntar('Tu gente', -va);
        c.acercar(9);
        if (m.manoDe(c) >= 45) m.pagarCadaMes('Lo que te debe ${c.nombre}', (va / 20).round(), 20);
        return 'La mitad, de tu cuenta a la suya: ${enDolares(va)}.\nDice que empieza a devolvértelo el mes que viene.';
      },
    );
  }

  RandomEvent _pideMas(AMedias a) {
    final int mas = redondeaCien(a.puesto * 0.4);
    return RandomEvent(
      nombreDeAMedias(a),
      '${a.porque.texto}\nCon ${enDolares(mas)} más, dicen, se le da la vuelta. Sin eso no llega a Navidad.',
      'Poner lo que falta',
      'Ni un billete más',
      (m) {
        a
          ..pidio = true
          ..puesto += mas
          ..salud = min(70, a.salud + 24);
        m.apuntar('A medias', -mas);
        return 'Pagas a dos proveedores y a un electricista.\nLa causa de que fuera mal sigue donde estaba.';
      },
      (m) {
        a
          ..pidio = true
          ..salud = max(0, a.salud - 9);
        if (a.que == NegocioAMedias.bar) m._socio(a)?.acercar(-8);
        return 'Cuelgas. Lo que tenga que ser, será.';
      },
      optionC: 'Vender tu parte hoy',
      onOptionC: (m) {
        a.pidio = true;
        return m.salirDe(a);
      },
    );
  }

  RandomEvent _doceSueldos() {
    final int meses = max(1, money ~/ costeDelTren);
    return RandomEvent(
      'Quién se queda',
      'Alguien ha hecho la cuenta en una hoja: a este ritmo hay para $meses meses.\nEn la cocina están el chófer, los dos primos y el que te lleva las redes. Se han callado al entrar tú.',
      'Decírselo hoy',
      'Que nadie note nada',
      (m) {
        m.bolsillo
          ..tren -= 1
          ..tope = m.bolsillo.tren
          ..trenDesde = m.mesDeHoy
          ..ultimoRecorte = m.mesDeHoy;
        m.currentFighter.morale = max(5, m.currentFighter.morale - 9);
        m.asi(Rasgo.responsabilidad, 4);
        return 'Uno te abraza. Otro te pregunta si el coche se lo puede quedar.\nDesde hoy: ${kTrenes[m.bolsillo.tren].nombre}.';
      },
      (m) {
        final int fiesta = redondeaCien(m.costeDelTren * 0.5);
        m.apuntar('Coste de vida', -fiesta);
        m.currentFighter.morale = min(100, m.currentFighter.morale + 3);
        m.asi(Rasgo.materialismo, 4);
        return 'Subes la música. ${enDolares(fiesta)} más, y nadie ha preguntado.\nLa hoja sigue en la mesa.';
      },
    );
  }

  RandomEvent _elCapricho() {
    final Vehiculo v = Vehiculo.deportivo;
    final bool hayPadres = casa.estan.any((c) => c.papel.padres);
    return RandomEvent(
      'El que tenías en la pared',
      'Está en el escaparate, del mismo color que en el póster de tu cuarto. ${enDolares(v.precio)}.\nEl vendedor ya ha dicho tu nombre dos veces.',
      'Darse el gusto',
      'Hacerle una foto y seguir andando',
      (m) {
        m._hecha(LoDelDinero.capricho);
        final String t = m.comprarCoche(v);
        m.currentFighter.morale = min(100, m.currentFighter.morale + 10);
        return '$t\nEl primer día das tres vueltas a la manzana de tus padres.';
      },
      (m) {
        m._hecha(LoDelDinero.capricho);
        m.asi(Rasgo.prudencia, 5);
        m.gestoAnte(Mirada.gimnasio, 2);
        return 'La pones de fondo de pantalla.\nEn el gimnasio dejas de oír chistes sobre estrellas.';
      },
      optionC: !hayPadres ? null : 'Comprárselo a tus padres',
      onOptionC: !hayPadres ? null : (m) {
        m._hecha(LoDelDinero.capricho);
        final int n = Vehiculo.berlina.precio;
        m.apuntar('Tu gente', -n);
        for (final c in m.casa.estan.where((c) => c.papel.padres)) {
          c.acercar(12);
        }
        m.asi(Rasgo.generosidad, 4);
        return 'Ese no: uno con maletero grande, de ${enDolares(n)}.\nNo lo llevan por la autopista. Lo lavan los domingos.';
      },
    );
  }

  RandomEvent _elCinturon(String org) {
    final League? l = availableLeagues.where((x) => x.acronym == org).firstOrNull;
    final int n = redondeaCien((4000 + (l?.prestige ?? 20) * (l?.prestige ?? 20) * 7).clamp(5000, 90000));
    final String siglas = l?.siglas ?? org;
    return RandomEvent(
      'Un hombre con guantes blancos',
      'Colecciona cinturones. Tiene once, en vitrinas con humedad controlada, y sabe que andas justo.\nPor el tuyo de $siglas, ${enDolares(n)}. Ha traído la caja.',
      'Dárselo',
      'Enseñarle la puerta',
      (m) {
        m._hecha(LoDelDinero.cinturon);
        m.bolsillo
          ..vendido = org
          ..vendidoPor = n;
        m.apuntar('Venta', n);
        m.currentFighter.morale = max(5, m.currentFighter.morale - 14);
        m.recordar(TipoDeHecho.vida, quien: [m.tuId], org: org, importancia: 3, datos: {'que': 'vendeElCinturon'});
        m.ponerHito(TipoHito.vida, 'Vendes tu cinturón de $siglas');
        return 'Lo envuelve en una tela. Pesa menos de lo que recordabas.\nEn la pared queda el clavo.';
      },
      (m) {
        m._hecha(LoDelDinero.cinturon);
        m.currentFighter.morale = min(100, m.currentFighter.morale + 4);
        m.asi(Rasgo.perseverancia, 4);
        return 'Se va con la caja vacía.\nSigues igual de justo. Esa noche lo limpias con un paño.';
      },
      optionC: 'Dejárselo a tu gente',
      onOptionC: (m) {
        m._hecha(LoDelDinero.cinturon);
        final int va = redondeaCien(n * 0.3);
        m.bolsillo
          ..vendido = org
          ..vendidoPor = va;
        m.apuntar('Venta', va);
        m.tuAficion.fidelidad = min(97, m.tuAficion.fidelidad + 6);
        return 'Los tuyos juntan ${enDolares(va)} en dos días y lo cuelgan en su bar.\nTe han dicho que vayas a verlo cuando quieras.';
      },
    );
  }

  RandomEvent _laVitrina() {
    final int pide = bolsillo.vendidoPor * 2;
    final String siglas = availableLeagues.where((x) => x.acronym == bolsillo.vendido).firstOrNull?.siglas ?? bolsillo.vendido;
    return RandomEvent(
      'El clavo sigue ahí',
      'Tu cinturón de $siglas está a la venta. Lo has visto en una foto, detrás de una lámpara.\nPiden ${enDolares(pide)}: el doble de lo que te dieron.',
      'Traerlo a casa',
      'Dejarlo donde está',
      (m) {
        m._hecha(LoDelDinero.vitrina);
        m.apuntar('Tu casa', -pide);
        final String org = m.bolsillo.vendido;
        m.bolsillo
          ..vendido = ''
          ..vendidoPor = 0;
        m.currentFighter.morale = min(100, m.currentFighter.morale + 12);
        m.recordar(TipoDeHecho.vida, quien: [m.tuId], org: org, importancia: 3, datos: {'que': 'recuperaElCinturon'});
        m.ponerHito(TipoHito.vida, 'Recuperas tu cinturón de $siglas');
        return 'Entra por la puerta en una caja de mensajería.\nNo has tenido que hacer otro agujero.';
      },
      (m) {
        m._hecha(LoDelDinero.vitrina);
        m.asi(Rasgo.humildad, 3);
        return 'Lo que hiciste lo hiciste con las manos, no con eso.\nQuitas el clavo.';
      },
    );
  }
}
