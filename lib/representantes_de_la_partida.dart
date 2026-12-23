// Los representantes en la partida: a quién lleva cada oficina, cómo cambian de
// manos los peleadores, las que abren y las que cierran, y lo tuyo con el tuyo:
// elegirle, sentarte a negociar, lo que te promete, el caso que te hace y lo
// que se tuerce. Las reglas, en lib/representantes.dart. Sin interfaz
// (test/representantes_test.dart).
//
// Peleando nunca llevas tú la oficina: eliges, decides y, si hace falta, te vas.
import 'dart:math';

import 'agencia_pro.dart';
import 'agent.dart';
import 'archivo.dart';
import 'azar.dart';
import 'caracter.dart';
import 'cercanos_nombres.dart';
import 'despues.dart';
import 'fighter.dart';
import 'fuera_de_casa.dart';
import 'gimnasios_de_la_partida.dart';
import 'manager.dart';
import 'memoria.dart';
import 'random_events.dart' show enDolares;
import 'realismo_config.dart';
import 'representantes.dart';
import 'reputaciones.dart';
import 'tu_gente.dart';

/// Las que puede haber abiertas a la vez, y las que nunca faltan.
const int kOficinasAbiertas = 18;
const int kOficinasMinimas = 9;

/// Entre una cosa que decidir con tu representante y la siguiente.
const int kMesesEntreLiosDeAgente = 7;

/// Lo que tarda en volver a sentarse contigo quien se levantó de la mesa.
const int kMesesSinHablar = 8;

int _hash(String s) => s.codeUnits.fold(7, (a, c) => (a * 33 + c) & 0x7fffffff);

const List<String> _apellidos = [
  'Belmonte', 'Tarrega', 'Osorno', 'Lindqvist', 'Marchetti', 'Okonedo', 'Falcone', 'Drummond', 'Villalta', 'Kowalczyk',
  'Barreiro', 'Hennessy', 'Sakamoto', 'Durán', 'Abbasov', 'Moreira', 'Whitlock', 'Arrieta', 'Lombardi', 'Petrov',
];

extension RepresentantesDeLaPartida on Manager {
  Modo get modoDeRepresentantes => opciones.realismo.modoDe(Sistema.representantes);
  bool get conRepresentantes => modoDeRepresentantes != Modo.apagado;

  /// Los de esta partida. La primera vez que hacen falta, se llenan.
  Representantes get representantesDelMundo {
    if (representantes.vacio) _llenarLasOficinas();
    return representantes;
  }

  Oficina? oficinaPorClave(String? clave) => representantesDelMundo.oficinas[clave];
  Oficina? get tuOficina => agentContract == null ? null : oficinaPorClave(agentContract!.agent.clave);

  /// Quien lleva a [f]: el nombre de su oficina, o vacío si va por libre.
  String agenciaDe(Fighter f) => representantesDelMundo.deQuien(idDe(f))?.nombre ?? '';

  /// Los que lleva [o] y siguen peleando, de más a menos nombre.
  List<Fighter> clientesDe(Oficina o) => [for (final id in o.clientes.keys) ?persona(id)]
    ..sort((a, b) => valorDeMercado(b).compareTo(valorDeMercado(a)));

  Random _azarDeOficinas(int asunto) => Random(representantes.semilla ^ (mesDeHoy * 6271) ^ asunto);

  // ── AL EMPEZAR ────────────────────────────────────────────────────────────

  void _llenarLasOficinas() {
    representantes.semilla = 1 + nuevoAzar().nextInt(1 << 30);
    for (final o in oficinasDeSiempre()) {
      representantes.oficinas[o.clave] = o;
    }
    if (mundo.isEmpty) return;
    final Random r = _azarDeOficinas(1);
    final int mes = mesDeHoy;
    // De más a menos nombre, cada uno con quien más le convence y tiene sitio.
    for (final f in _losQueInteresan().take(330)) {
      final Oficina? o = _laQueMasLeGusta(f, r);
      if (o != null) representantes.llevar(idDe(f), o, mes - 3 - r.nextInt(48));
    }
  }

  /// Los de los rankings de las promotoras que cuentan, de más a menos nombre.
  List<Fighter> _losQueInteresan({bool libres = false}) {
    final l = <(int, Fighter)>[
      for (final f in mundo)
        if (f.rank <= 15 && f.name != currentFighter.name && prestigioDe(f) >= 40)
          if (!libres || representantes.deQuien(idDe(f)) == null) (valorDeMercado(f), f),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    return [for (final x in l) x.$2];
  }

  bool _esEstrella(Fighter f) => f.rank <= 5 && prestigioDe(f) >= 70;

  Oficina? _laQueMasLeGusta(Fighter f, Random r, {Oficina? menos}) {
    final bool estrella = _esEstrella(f);
    Oficina? mejor;
    double tope = -1e9;
    for (final o in representantes.abiertas) {
      if (o == menos || o.clientes.length >= o.plazas) continue;
      // Quien está empezando no llega a las de arriba.
      if (!estrella && o.fama >= 70 && f.rank > 10) continue;
      final double v = loQueLeConvence(o, f, estrella: estrella) + r.nextInt(26);
      if (v > tope) {
        tope = v;
        mejor = o;
      }
    }
    return mejor;
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  void mesDeLosRepresentantes() {
    if (!conRepresentantes || mundo.isEmpty) return;
    representantesDelMundo;
    final Random r = _azarDeOficinas(2);
    for (final o in representantes.oficinas.values.toList()) {
      if (!o.abierta) continue;
      _mesDeLaOficina(o, r);
      if (o.abierta && (mesDeHoy + _hash(o.clave)) % 12 == 0) _anoDeLaOficina(o, r);
    }
    // Los que van por libre y ya tienen nombre: alguien les llama.
    int fichados = 0;
    for (final f in _losQueInteresan(libres: true).take(40)) {
      if (fichados >= 4) break;
      if (segundaVida?.agencia?.representados.containsKey(f.name) ?? false) continue;
      if (r.nextInt(100) >= 22) continue;
      final Oficina? o = _laQueMasLeGusta(f, r);
      if (o == null) break;
      representantes.llevar(idDe(f), o, mesDeHoy);
      fichados++;
    }
    if (representantes.abiertas.length < kOficinasAbiertas && r.nextInt(100) < 2) _abreUnaNueva(r);
    ponerseAlDiaConTuAgente();
    _mesConTuAgente(r);
  }

  void _mesDeLaOficina(Oficina o, Random r) {
    for (final e in o.clientes.entries.toList()) {
      final Fighter? f = persona(e.key);
      if (f == null) {
        representantes.llevar(e.key, null, mesDeHoy);
        continue;
      }
      if (mesDeHoy - e.value < 12) continue;
      final int perdiendo = f.winStreak < 0 ? -f.winStreak : 0;
      if (r.nextInt(1000) >= 10 + perdiendo * 8 + (o.clientes.length > o.plazas ? 25 : 0)) continue;
      final Oficina? otra = _laQueMasLeGusta(f, r, menos: o);
      if (otra == null) continue;
      final bool estrella = _esEstrella(f);
      if (loQueLeConvence(otra, f, estrella: estrella) < loQueLeConvence(o, f, estrella: estrella) + 4) continue;
      representantes.llevar(e.key, otra, mesDeHoy);
      if (f.rank == 0 && prestigioDe(f) >= 80) {
        _apuntarDe(otra, 'fichaDe', quien: [f], datos: {'con': o.clave});
        noticia('${f.name} cambia de representante: deja ${o.nombre} por ${otra.nombre}.');
      }
    }
    // Lo que entra: la parte de las bolsas de los suyos. Lo que sale: la gente.
    int entra = 0;
    for (final id in o.clientes.keys) {
      if (persona(id) case final Fighter f) entra += 1 + prestigioDe(f) ~/ 25 + (f.rank <= 5 ? 2 : 0);
    }
    o.ahorro = (o.ahorro + (entra > 4 + o.empleados * 6 ? 1 : -1)).clamp(-1, 30);
    if (o.ahorro >= 0) return;
    if (o.empleados > 0) {
      o
        ..empleados -= 1
        ..ahorro = 6;
      _apuntarDe(o, 'despide', importancia: 1);
    } else {
      _cierra(o, 'dinero', r);
    }
  }

  void _anoDeLaOficina(Oficina o, Random r) {
    double puntos = 0;
    for (final id in o.clientes.keys) {
      final Fighter? f = persona(id);
      if (f != null) puntos += (f.rank == 0 ? 9 : f.rank <= 5 ? 5 : 2.2) * prestigioDe(f) / 90;
    }
    final double merece = min(96, 8 + 25 * log(1 + puntos / 8));
    o.fama = (o.fama + (merece - o.fama) * 0.2 + (o.famaDeSalida - o.fama) * 0.05).round().clamp(5, 97);
    if (o.clientes.length >= o.plazas - 1 && o.ahorro >= 18 && o.empleados < 14) {
      o
        ..empleados += 1
        ..ahorro -= 8;
      _apuntarDe(o, 'contrata', importancia: 1);
    }
    final int edad = year - o.nacio;
    if (edad >= 66 && r.nextInt(100) < 18 + (edad - 66) * 9) {
      if (o.sola && _pocas == false) {
        _cierra(o, 'jubila', r);
      } else {
        final String antes = o.lleva;
        _hereda(o, r);
        _apuntarDe(o, 'hereda', datos: {'antes': antes, 'ahora': o.lleva});
      }
    }
  }

  bool get _pocas => representantes.abiertas.length <= kOficinasMinimas;

  /// Otra persona se sienta en su silla.
  void _hereda(Oficina o, Random r) {
    final int antes = o.nacio;
    o
      ..lleva = _nombreNuevo(o.mercado, r)
      ..quien = 0
      ..nacio = max(antes + 20, year - 45)
      ..caracter = CaracterDeAgente.values[r.nextInt(CaracterDeAgente.values.length)];
  }

  String _nombreNuevo(MercadoDeAgente m, Random r) {
    final n = nombresDeCasa(switch (m) {
      MercadoDeAgente.europa || MercadoDeAgente.promesas => r.nextBool() ? 'España' : 'Alemania',
      MercadoDeAgente.asia => 'Japón',
      _ => 'Estados Unidos',
    });
    for (int i = 0; i < 40; i++) {
      final l = r.nextBool() ? n.ellas : n.ellos;
      final String x = '${l[r.nextInt(l.length)]} ${_apellidos[r.nextInt(_apellidos.length)]}';
      if (delMundo(x) == null && !representantes.oficinas.values.any((o) => o.lleva == x)) return x;
    }
    return '${n.ellos.first} ${_apellidos.first}';
  }

  /// Alguien se lanza. [f]: quien acaba de colgar los guantes.
  Oficina _abreUnaNueva(Random r, {Fighter? f}) {
    final String clave = 'agencia.n${++representantes.creadas}';
    final MercadoDeAgente m = MercadoDeAgente.values[r.nextInt(MercadoDeAgente.values.length)];
    final String lleva = f?.name ?? _nombreNuevo(m, r);
    final String apellido = lleva.split(' ').last;
    String nombre = '$apellido ${const ['Management', 'Sports', 'Fight Agency', 'Partners'][r.nextInt(4)]}';
    if (representantes.oficinas.values.any((o) => o.nombre == nombre)) nombre = '$lleva Management';
    final Oficina o = oficinaNueva(clave, nombre, lleva, year - (f?.age ?? 32 + r.nextInt(14)), year, r,
        quien: f == null ? 0 : idDe(f), fama: f == null ? 12 + r.nextInt(12) : f.titleWins > 0 || f.rank == 0 ? 38 : 24);
    o.mercado = m;
    representantes.oficinas[clave] = o;
    _apuntarDe(o, 'abre', quien: [?f]);
    return o;
  }

  /// Cierra. Lo que lleva pasa a otras manos; lo que fue, se queda escrito.
  void _cierra(Oficina o, String por, Random r) {
    if (!o.abierta) return;
    if (_pocas) {
      // Siempre queda a quién llamar.
      o.ahorro = 8;
      return;
    }
    final bool tuyo = agentContract?.agent.clave == o.clave;
    final Hecho? h = _apuntarDe(o, 'cierra', importancia: tuyo ? 4 : 2, datos: {'por': por});
    o.cerrada = mesDeHoy;
    for (final id in o.clientes.keys.toList()) {
      final Fighter? f = persona(id);
      final Oficina? otra = f == null || r.nextInt(100) < 25 ? null : _laQueMasLeGusta(f, r, menos: o);
      representantes.llevar(id, otra, mesDeHoy);
    }
    if (!tuyo) return;
    _seQuedaSinOficina(o, por, h);
  }

  void _seQuedaSinOficina(Oficina o, String por, Hecho? h) {
    agentContract = null;
    pendingAgentRenewalOffer = null;
    ponerseAlDiaConTuAgente();
    mensajeDe(
        o.lleva,
        por == 'jubila'
            ? 'Lo dejo. Treinta años colgado al teléfono y quiero saber qué suena cuando no suena. Busca a alguien bueno.'
            : 'Cierro la oficina. No llego a fin de mes, y contigo no voy a hacer trampas. Eres libre.');
    noticia('${currentFighter.name} se queda sin representante: ${o.nombre} cierra.');
  }

  Hecho? _apuntarDe(Oficina o, String que, {List<Object> quien = const [], int importancia = 2, Map<String, Object> datos = const {}}) =>
      recordar(TipoDeHecho.institucion, quien: quien, importancia: importancia, datos: {'que': que, 'ofi': o.clave, ...datos});

  /// Los que han colgado los guantes: alguno se queda en el negocio.
  void seRetiranYRepresentan(List<Fighter> retirados) {
    if (!conRepresentantes || representantes.vacio) return;
    final Random r = _azarDeOficinas(5);
    bool una = false;
    for (final f in retirados) {
      representantes.llevar(idDe(f), null, mesDeHoy);
      if (una || representantes.abiertas.length >= kOficinasAbiertas) continue;
      if (f.rank > 10 || prestigioDe(f) < 70 || f.charisma < 60 || r.nextInt(100) >= 7) continue;
      if (representantes.oficinas.values.any((o) => o.quien == idDe(f))) continue;
      una = true;
      final Oficina o = _abreUnaNueva(r, f: f);
      noticia('${f.name} no se va del todo: abre ${o.nombre} y ya busca a quién representar.');
    }
  }

  // ── ELEGIR ────────────────────────────────────────────────────────────────

  MercadoDeAgente? get _tuZona => switch (currentLeague?.region) {
        'España' || 'Europa' || 'Reino Unido' => MercadoDeAgente.europa,
        'Asia' || 'Japón' => MercadoDeAgente.asia,
        'EE.UU.' || 'Latam' || 'Brasil' || 'México' => MercadoDeAgente.america,
        _ => null,
      };

  /// Lo que le interesas a [o] y por qué.
  (int, List<String>) loQueInteresasA(Oficina o) {
    if (consecuencias.agentesFuera.contains(o.clave)) return (0, const ['No olvida cómo acabó lo vuestro']);
    final f = currentFighter;
    final ConTuAgente? pasado = representantes.antes[o.clave];
    final (int v, List<String> porque) = loQueLeInteresas(
      o,
      reputacion: f.reputation,
      edad: f.age,
      puestoEnLaLiga: currentLeague == null ? 99 : f.rank,
      seguidores: f.socialMediaFollowers,
      tuZona: _tuZona,
      otroDeTuPeso: _rivalesEnCasa(o).isNotEmpty,
      gestos: casa.gestos[Mirada.representantes] ?? 0,
      racha: f.winStreak,
    );
    if (pasado == null) return (v, porque);
    final int extra = ((pasado.confianza - 50) * 0.4).round();
    return ((v + extra).clamp(0, 100).toInt(), [extra >= 0 ? 'Ya trabajasteis juntos, y salió bien' : 'Ya trabajasteis juntos, y no acabó bien', ...porque]);
  }

  /// Los suyos de tu peso y tu promotora que van a por lo mismo que tú.
  List<Fighter> _rivalesEnCasa(Oficina o) {
    final f = currentFighter;
    final int p = currentLeague?.prestige ?? 0;
    return [
      for (final id in o.clientes.keys)
        if (persona(id) case final Fighter x when x.weightClass == f.weightClass && prestigioDe(x) == p && x.rank <= 15) x,
    ];
  }

  /// Null si puedes llamarle; si no, por qué no.
  String? porQueNoLeLlamas(Oficina o) {
    if (!o.abierta) return 'Ya no tiene oficina.';
    if (!isProfessional) return 'Hasta que no cobres por pelear, no hay nada que representar.';
    if (agentContract?.agent.clave == o.clave) return 'Ya te lleva.';
    final int hace = mesDeHoy - (representantes.hablado[o.clave] ?? -999);
    if (hace < kMesesSinHablar) return 'Hablasteis hace poco. Espera unos meses.';
    if (interesDe(loQueInteresasA(o).$1) == Interes.no) return 'Hoy no se sentaría contigo.';
    return null;
  }

  MesaDeAgente? sentarteCon(Oficina o) => porQueNoLeLlamas(o) != null ? null : MesaDeAgente(o, loQueInteresasA(o).$1);

  /// Se acabó la charla: si hay trato, firmas; si no, no te coge el teléfono en
  /// unos meses. Romper con el que tienes, si lo hay, va antes.
  String cerrarLaMesaCon(MesaDeAgente mesa) {
    final Oficina o = mesa.oficina;
    if (mesa.estado == EstadoDeLaMesa.abierta) mesa.estado = EstadoDeLaMesa.rota;
    representantes.hablado[o.clave] = mesDeHoy;
    if (mesa.estado == EstadoDeLaMesa.rota) return 'No hay trato con ${o.lleva}.';
    if (agentContract != null) fireAgent();
    firmarRepresentante(o, mesa.pide);
    return '${o.lleva} te representa desde hoy.';
  }

  void firmarRepresentante(Oficina o, TratoDeAgente t, {int confianza = 50}) {
    agentContract = AgentContract(agent: o.comoAgente(cobra: t.comision), monthsRemaining: t.meses, monthsTotal: t.meses);
    pendingAgentOffer = null;
    pendingAgentRenewalOffer = null;
    agentRenewalRejected = false;
    ponerseAlDiaConTuAgente();
    representantes.tuya!
      ..confianza = max<int>(confianza, representantes.antes[o.clave]?.confianza ?? 0)
      ..alcance = t.alcance
      ..multa = t.multa;
    if (t.promesa != PromesaDeAgente.ninguna) _promete(representantes.tuya!, t.promesa);
    noticia('${currentFighter.name} ficha por la agencia ${o.nombre}.');
  }

  void _promete(ConTuAgente c, PromesaDeAgente p) => c
    ..promesa = p
    ..promesaHasta = mesDeHoy + plazoDe(p)
    ..marcasEntonces = activeSponsors.length
    ..prestigioEntonces = currentLeague?.prestige ?? 0
    ..peleasEntonces = currentFighter.wins + currentFighter.losses + currentFighter.draws;

  // ── LO VUESTRO ────────────────────────────────────────────────────────────

  ConTuAgente? get conTuAgente {
    ponerseAlDiaConTuAgente();
    return representantes.tuya;
  }

  /// Tu contrato puede empezar y acabar en muchos sitios: aquí se mira.
  void ponerseAlDiaConTuAgente() {
    final String? clave = agentContract?.agent.clave;
    final ConTuAgente? c = representantes.tuya;
    if (c != null && c.oficina != clave) {
      representantes.antes[c.oficina] = c;
      representantes.tuya = null;
    }
    if (clave == null || isRetired) return;
    representantes.tuya ??= ConTuAgente(clave, desde: mesDeHoy);
    final Oficina? o = oficinaPorClave(clave);
    if (o == null || !conRepresentantes) return;
    // Lo que tira de ti depende de cómo le va y del caso que te hace.
    agentContract!.agent = o.comoAgente(cobra: agentContract!.agent.feePercentage, atencion: empujeDeLaAtencion(tuAtencion));
  }

  /// Cuántos de los suyos van antes que tú.
  int get tuPuestoConEl {
    final Oficina? o = tuOficina;
    if (o == null) return 0;
    final int yo = valorDeMercado(currentFighter);
    return clientesDe(o).where((f) => f.name != currentFighter.name && valorDeMercado(f) > yo).length;
  }

  int get tuAtencion {
    final Oficina? o = tuOficina;
    return o == null ? 0 : atencionDe(o, puesto: tuPuestoConEl, confianza: representantes.tuya?.confianza ?? 50);
  }

  void confiarEnElAgente(int cuanto) {
    final ConTuAgente? c = representantes.tuya;
    if (c != null) c.confianza = (c.confianza + cuanto).clamp(0, 100);
  }

  /// Lo que se lleva de una bolsa, y lo apunta.
  int cobraTuAgente(int bolsa, {required bool gano}) {
    if (agentContract == null) return 0;
    final ConTuAgente? c = conTuAgente;
    final int suyo = c != null && c.sinCobrar ? 0 : bolsa * currentAgent.feePercentage ~/ 100;
    c
      ?..sinCobrar = false
      ..cobrado += suyo
      ..peleas += 1
      ..victorias += gano ? 1 : 0;
    // Ganar arregla casi todo; perder, según con quién estés.
    if (gano) {
      confiarEnElAgente(2);
    } else {
      confiarEnElAgente(tuOficina?.caracter == CaracterDeAgente.leal ? 2 : -3);
    }
    return suyo;
  }

  /// La parte de una prima, y lo que ha sacado de la mesa.
  void apuntarLaMesaDelAgente({required int comision, required int deMas}) {
    final ConTuAgente? c = conTuAgente;
    if (c == null) return;
    c.cobrado += comision;
    if (deMas <= 0) return;
    c.traido += deMas;
    confiarEnElAgente(4);
  }

  /// Abres tu agencia: quien te llevó, si acabasteis bien, te deja su agenda.
  void heredarDeTuAgente(Agencia a) {
    if (!conRepresentantes) return;
    final List<ConTuAgente> buenos = [?representantes.tuya, ...representantes.antes.values]
        .where((c) => c.confianza >= 60 && c.peleas >= 3)
        .toList()
      ..sort((x, y) => y.confianza.compareTo(x.confianza));
    if (buenos.isEmpty) return;
    final Oficina? o = oficinaPorClave(buenos.first.oficina);
    if (o == null) return;
    a.fama = (a.fama + (buenos.first.confianza - 45) ~/ 5).clamp(0, 100);
    // Los suyos más nuevos: ya les ha hablado de ti.
    final List<Fighter> pasa = clientesDe(o).where((f) => f.age <= 27).toList()..sort((x, y) => x.age.compareTo(y.age));
    for (final f in pasa.take(3)) {
      if (!a.ojeados.contains(f.name)) a.ojeados.add(f.name);
    }
    mensajeDe(o.lleva, 'Me han dicho que abres oficina. Te paso unos teléfonos. No me los quites todos.');
  }

  // ── EN LO QUE TRABAJA ─────────────────────────────────────────────────────

  /// Cuánto empuja en [e] (1: lo normal). Depende del caso que te hace; lo que
  /// tiene prometido también cuenta.
  double empujeDelAgente(Encargo e) {
    final ConTuAgente? c = agentContract == null || !conRepresentantes ? null : representantes.tuya;
    if (c == null) return 1;
    final double caso = tuAtencion / 100;
    double v = 1;
    if (c.encargo == e) v += 0.7 * caso;
    if (c.encargo != e && c.encargo != Encargo.equilibrado) v -= 0.15;
    if (e == Encargo.marcas) v += c.alcance == Alcance.peleasYMarcas ? 0.35 * caso + 0.1 : 0;
    final bool prometido = switch (c.promesa) {
      PromesaDeAgente.marcas => e == Encargo.marcas,
      PromesaDeAgente.masPeleas => e == Encargo.peleas,
      PromesaDeAgente.ligaMayor => e == Encargo.ligaMayor,
      _ => false,
    };
    // Quien promete por prometer no hace más llamadas por eso.
    if (prometido && tuOficina?.caracter != CaracterDeAgente.oportunista) v += 0.4;
    return v;
  }

  /// Una marca que trae él paga algo más.
  double get tarifaDelAgente =>
      agentContract != null && conRepresentantes && representantes.tuya?.alcance == Alcance.peleasYMarcas ? 1.12 : 1;

  /// Null si puedes pedírselo ahora.
  String? porQueNoLeEncargas(Encargo e) {
    final ConTuAgente? c = conTuAgente;
    if (c == null) return 'No tienes representante.';
    if (c.encargo == e) return 'Ya está en ello.';
    if (mesDeHoy - c.cambioDeEncargo < 3) return 'Le cambiaste el encargo hace poco. Dale tiempo.';
    return null;
  }

  void encargarle(Encargo e) {
    if (porQueNoLeEncargas(e) != null) return;
    conTuAgente!
      ..encargo = e
      ..cambioDeEncargo = mesDeHoy;
  }

  bool get puedesPedirleRebaja {
    final ConTuAgente? c = conTuAgente;
    return c != null && mesDeHoy - (representantes.hablado['rebaja'] ?? -99) >= 12 && currentAgent.feePercentage > 3;
  }

  /// Le pides que cobre menos. Con confianza y nombre, puede; si no, molesta.
  String pedirleRebaja() {
    if (!puedesPedirleRebaja) return '';
    representantes.hablado['rebaja'] = mesDeHoy;
    final Oficina o = tuOficina!;
    final ConTuAgente c = representantes.tuya!;
    final int mano = c.confianza + (tuPuestoConEl == 0 ? 25 : tuPuestoConEl <= 3 ? 12 : -5) + c.victorias * 2 -
        (o.caracter == CaracterDeAgente.duro ? 20 : 0) - max(0, o.comision - currentAgent.feePercentage) * 9;
    if (mano < 78) {
      confiarEnElAgente(-6);
      return '«Cobro lo que valgo. Cuando valgas más, hablamos.» La reunión dura lo que el café.';
    }
    _cobraMenos(2);
    return '«Dos puntos. Y no se lo digas a los otros.» Desde hoy se lleva el ${currentAgent.feePercentage}%.';
  }

  void _cobraMenos(int puntos) {
    final Oficina? o = tuOficina;
    if (o == null) return;
    agentContract!.agent = o.comoAgente(cobra: max(2, currentAgent.feePercentage - puntos), atencion: empujeDeLaAtencion(tuAtencion));
  }

  /// Lo que cuesta irte hoy.
  int get multaDelAgente {
    final ConTuAgente? c = representantes.tuya;
    if (c == null || agentContract == null || c.oficina != agentContract!.agent.clave) return 0;
    return multaPorIrte(c,
        mesesQueQuedan: agentContract!.monthsRemaining,
        bolsa: max(currentContractPurse, currentLeague?.basePurse ?? 0),
        comision: currentAgent.feePercentage);
  }

  /// Te vas. Se paga lo firmado, y en el gremio se sabe.
  int irteDelAgente() {
    final int paga = multaDelAgente;
    apuntar('Romper con tu representante', -paga);
    if ((agentContract?.monthsRemaining ?? 0) > 3) gestoAnte(Mirada.representantes, -3);
    confiarEnElAgente(-15);
    return paga;
  }

  // ── EL MES CON EL TUYO ────────────────────────────────────────────────────

  void _mesConTuAgente(Random r) {
    if (entrenando || isRetired || !isProfessional) return;
    final ConTuAgente? c = representantes.tuya;
    final Oficina? o = tuOficina;
    if (c == null || o == null) return;
    if (c.alcance == Alcance.peleasYMarcas) {
      final int suyo = activeSponsors.fold(0, (a, x) => a + x.sponsor.monthlyIncome) * currentAgent.feePercentage ~/ 100;
      if (suyo > 0) {
        apuntar('Tu representante, por las marcas', -suyo);
        c.cobrado += suyo;
      }
    }
    // El roce del día a día: a quien no te hace caso se le va perdiendo la fe.
    final int a = tuAtencion;
    if (a < 30 && r.nextInt(100) < 45) confiarEnElAgente(-1);
    if (a >= 70 && c.confianza < 75 && r.nextInt(100) < 30) confiarEnElAgente(1);
    if (c.promesa != PromesaDeAgente.ninguna) _mirarLaPromesa(c, o);
    if (fuera != null || pendingEvent != null || mesDeHoy - max(c.ultimaDecision, c.desde) < kMesesEntreLiosDeAgente) return;
    final RandomEvent? e = _loQueSeTuerce(c, o, r);
    if (e == null) return;
    c.ultimaDecision = mesDeHoy;
    traer(e);
  }

  bool _haCumplido(ConTuAgente c) => switch (c.promesa) {
        PromesaDeAgente.titulo => currentFighter.rank == 0 ||
            (scheduledFight != null && esPeleaPorTitulo(scheduledFight!.opponent)) ||
            (currentOffer != null && esPeleaPorTitulo(currentOffer!.opponent)),
        PromesaDeAgente.ligaMayor => (currentLeague?.prestige ?? 0) > c.prestigioEntonces || (currentLeagueOffer?.league.prestige ?? 0) > c.prestigioEntonces,
        PromesaDeAgente.marcas => activeSponsors.length > c.marcasEntonces,
        PromesaDeAgente.masPeleas => currentFighter.wins + currentFighter.losses + currentFighter.draws >= c.peleasEntonces + 3,
        PromesaDeAgente.ninguna => false,
      };

  void _mirarLaPromesa(ConTuAgente c, Oficina o) {
    if (_haCumplido(c)) {
      final PromesaDeAgente p = c.promesa;
      c
        ..promesa = PromesaDeAgente.ninguna
        ..cumplidas += 1;
      confiarEnElAgente(14);
      _apuntarDe(o, 'cumple', quien: [tuId], importancia: 3, datos: {'p': p.name});
      mensajeDe(o.lleva, 'Te lo dije y aquí está. La próxima la firmamos antes de pedir el café.');
      return;
    }
    if (mesDeHoy < c.promesaHasta || pendingEvent != null || fuera != null) return;
    c
      ..falladas += 1
      ..ultimaDecision = mesDeHoy;
    final PromesaDeAgente p = c.promesa;
    c.promesa = PromesaDeAgente.ninguna;
    _apuntarDe(o, 'falla', quien: [tuId], importancia: 3, datos: {'p': p.name});
    pendingEvent = _noHaCumplido(c, o, p);
  }

  RandomEvent _noHaCumplido(ConTuAgente c, Oficina o, PromesaDeAgente p) => RandomEvent(
        'Se acabó el plazo',
        '${o.lleva} te juró esto al firmar: ${_enFrase(p)}.\n'
            'Hoy se cumple el plazo y no ha llegado. ${o.caracter == CaracterDeAgente.oportunista ? '«Está a punto. A punto.»' : '«He llamado a todas las puertas. No ha salido.»'}',
        'Irte sin pagar nada',
        'Que cobre menos',
        (m) {
          m.representantes.tuya?.multa = false;
          final String quien = o.lleva;
          m.fireAgent();
          m.gestoAnte(Mirada.representantes, 2);
          return 'Lo tenía por escrito y tú también. $quien rompe el contrato delante de ti.\nDesde hoy no tienes representante.';
        },
        (m) {
          m._cobraMenos(4);
          m.confiarEnElAgente(-8);
          return 'No discute. Baja la cabeza y cambia el número a mano.\nDesde hoy se lleva el ${m.currentAgent.feePercentage}%.';
        },
        optionC: 'Darle otros seis meses',
        onOptionC: (m) {
          final ConTuAgente? t = m.representantes.tuya;
          if (t != null) {
            t
              ..promesa = p
              ..promesaHasta = m.mesDeHoy + 6;
          }
          m.asi(Rasgo.paciencia, 4);
          return 'Te da la mano con las dos suyas.\nSeis meses. Los dos lo apuntáis en el mismo papel.';
        },
      );

  String _enFrase(PromesaDeAgente p) => switch (p) {
        PromesaDeAgente.titulo => 'una pelea por el título',
        PromesaDeAgente.ligaMayor => 'una promotora más grande',
        PromesaDeAgente.marcas => 'una marca nueva',
        PromesaDeAgente.masPeleas => 'tres peleas en un año',
        PromesaDeAgente.ninguna => '',
      };

  RandomEvent? _loQueSeTuerce(ConTuAgente c, Oficina o, Random r) {
    // Quien está enfrente esta vez también es suyo: no puede esperar.
    final Fighter? rival = scheduledFight?.opponent;
    if (rival != null && !c.sinCobrar && o.clientes.containsKey(idDe(rival))) return _losDosSonSuyos(c, o, rival, r);
    if (r.nextInt(100) >= 14) return null;
    for (final cual in [...LioDeAgente.values]..shuffle(r)) {
      final RandomEvent? e = lioConTuAgente(cual, r);
      if (e != null) return e;
    }
    return null;
  }

  /// Uno de los líos con el tuyo, o null si hoy no pega.
  RandomEvent? lioConTuAgente(LioDeAgente cual, Random r) {
    final ConTuAgente? c = conTuAgente;
    final Oficina? o = tuOficina;
    if (c == null || o == null) return null;
    return switch (cual) {
      LioDeAgente.unHueco => _unHuecoParaDos(c, o, r),
      LioDeAgente.teTientan => _teTientan(c, o, r),
      LioDeAgente.seLoMonta => _seLoMontaSolo(c, o, r),
      LioDeAgente.leCompran => _leCompran(c, o, r),
    };
  }

  RandomEvent _losDosSonSuyos(ConTuAgente c, Oficina o, Fighter rival, Random r) => RandomEvent(
        'Cobra de los dos lados de la jaula',
        '${rival.name}, tu próximo rival, también es cliente de ${o.nombre}.\n'
            '${o.lleva} lo sabía al firmar la pelea. «Gane quien gane, gana la casa», dice. No le hace gracia ni a él.',
        'Que elija: él o tú',
        'Que no cobre de esta',
        (m) {
          final bool teElige = m.tuPuestoConEl <= 1 || m.valorDeAlguien(rival) < m.valorDeAlguien(m.currentFighter) || c.confianza >= 72;
          m.asi(Rasgo.autoconfianza, 3);
          if (teElige) {
            m.representantes.llevar(m.idDe(rival), m._laQueMasLeGusta(rival, r, menos: o), m.mesDeHoy);
            m.confiarEnElAgente(8);
            m.recordar(TipoDeHecho.desplante, quien: [m.idDe(rival), m.tuId], importancia: 2);
            return 'Se quita las gafas y tarda. Luego marca un número delante de ti.\n${rival.name} se busca otra oficina, y ya sabe por culpa de quién.';
          }
          m.representantes.tuya?.multa = false;
          m.fireAgent();
          return '«No me hagas esto», dice. Y elige.\nTe quedas sin representante a las puertas de la pelea.';
        },
        (m) {
          m.representantes.tuya?.sinCobrar = true;
          m.confiarEnElAgente(-4);
          return 'Firma un papel: de esta bolsa no toca nada.\nLa pelea la cierran dos abogados que no conoces.';
        },
        optionC: 'Te da igual, que siga',
        onOptionC: (m) {
          final int riesgo = o.caracter == CaracterDeAgente.oportunista ? 60 : o.caracter == CaracterDeAgente.leal ? 6 : 24;
          if (r.nextInt(100) < riesgo) {
            m.consecuencias.sabeTuPlan = m.idDe(rival);
            m.confiarEnElAgente(-3);
            return 'Sigue con los dos. En la oficina las paredes son finas.\nA ${rival.name} le llega en qué estás trabajando.';
          }
          m.confiarEnElAgente(5);
          return 'Sigue con los dos, y no cuenta nada del uno al otro.\nTe lo agradece con una llamada que no esperabas.';
        },
      );

  RandomEvent? _unHuecoParaDos(ConTuAgente c, Oficina o, Random r) {
    if (currentLeague == null || currentFighter.rank > 12 || !puedesPelearYa) return null;
    final List<Fighter> l = _rivalesEnCasa(o).where((f) => (f.rank - currentFighter.rank).abs() <= 6).toList();
    if (l.isEmpty) return null;
    final Fighter otro = l[r.nextInt(l.length)];
    return RandomEvent(
      'Un hueco y dos de los suyos',
      'La promotora le da a ${o.lleva} un sitio en la próxima gran noche. Uno.\n'
          '${otro.name} es de tu peso y de su misma oficina. Los dos lo queréis.',
      'Que vaya el tuyo delante',
      'Cedérselo, a cambio de algo',
      (m) {
        final int mano = 34 + c.confianza ~/ 3 - m.tuPuestoConEl * 4 + (m.currentFighter.rank < otro.rank ? 14 : -4);
        if (r.nextInt(100) < mano.clamp(12, 85)) {
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId, m.idDe(otro)], importancia: 2);
          m.confiarEnElAgente(4);
          return 'Te llama a medianoche: «Es tuyo». ${otro.name} se entera antes que nadie.\n${m._llegaLaOferta()}';
        }
        m.confiarEnElAgente(-10);
        m.enfriarLasOfertas(10);
        return 'Se lo da a ${otro.name}. Te enteras por el cartel.\nA ti te toca esperar unas semanas más.';
      },
      (m) {
        m._cobraMenos(3);
        m.enfriarLasOfertas(10);
        m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(otro)], importancia: 3);
        m.confiarEnElAgente(6);
        return '${otro.name} pelea; tú miras. ${o.lleva} te debe una y lo pone por escrito.\nDesde hoy se lleva el ${m.currentAgent.feePercentage}%.';
      },
      optionC: 'Hablarlo con el otro',
      onOptionC: (m) {
        final Personalidad p = m.personalidad(m.idDe(otro));
        m.asi(Rasgo.cooperacion, 4);
        if (p[Rasgo.ego] < 55 || p[Rasgo.cooperacion] >= 60) {
          m.recordar(TipoDeHecho.respeto, quien: [m.idDe(otro), m.tuId], importancia: 3);
          return 'Os tomáis algo sin representantes delante. «Ve tú. La siguiente es mía.»\n${m._llegaLaOferta()}';
        }
        m.enfriarLasOfertas(8);
        return '«Lo siento, no te conozco de nada.» Cuelga.\nPelea él. Tú, dentro de unas semanas.';
      },
    );
  }

  /// Lo que dice la frase, pasa: si la oferta no sale, se dice.
  String _llegaLaOferta() => adelantarLaOferta() ? 'La oferta ya está en tu mesa.' : 'El papel llegará en unos días.';

  RandomEvent? _teTientan(ConTuAgente c, Oficina o, Random r) {
    final List<Oficina> l = [
      for (final x in representantes.abiertas)
        if (x.clave != o.clave && !consecuencias.agentesFuera.contains(x.clave) && x.fama > o.fama - 10 && loQueInteresasA(x).$1 >= 58) x,
    ];
    if (l.isEmpty) return null;
    final Oficina x = l[r.nextInt(l.length)];
    final int cobra = max(3, min(x.comision, currentAgent.feePercentage) - 1);
    final int multa = multaDelAgente;
    return RandomEvent(
      'Alguien te invita a comer',
      '${x.lleva}, de ${x.nombre}, ha pagado antes de que te sentaras.\n'
          '«Conmigo, el $cobra%. ¿Cuándo te llamó el tuyo por última vez?»'
          '${multa > 0 ? '\nIrte ahora te cuesta ${enDolares(multa)}.' : ''}',
      'Cambiar de oficina',
      'Contárselo al tuyo',
      (m) {
        m.fireAgent();
        m.firmarRepresentante(x, TratoDeAgente(comision: cobra, meses: x.meses));
        m.gestoAnte(Mirada.representantes, -3);
        m.asi(Rasgo.ambicion, 4);
        return 'Firmas en la servilleta y luego en el papel bueno.\n${o.lleva} se entera por una foto.';
      },
      (m) {
        if (c.confianza + r.nextInt(40) >= 62) {
          m._cobraMenos(2);
          m.confiarEnElAgente(9);
          return '«Gracias por decírmelo a la cara.» Coge el bolígrafo.\nDesde hoy se lleva el ${m.currentAgent.feePercentage}%, y contesta antes.';
        }
        m.confiarEnElAgente(-7);
        return '«¿Es una amenaza?» No lo era. Ahora los dos pensáis en ello.\nNo cambia nada, y eso es lo que cambia.';
      },
      optionC: 'Dar las gracias y volver a entrenar',
      onOptionC: (m) {
        m.asi(Rasgo.lealtad, 4);
        m.gestoAnte(Mirada.representantes, 4);
        m.confiarEnElAgente(5);
        return 'Te llevas el postre en una caja.\nA la semana, ${o.lleva} ya lo sabe. No dice nada, pero lo sabe.';
      },
    );
  }

  RandomEvent? _seLoMontaSolo(ConTuAgente c, Oficina o, Random r) {
    if (o.sola || c.confianza < 40 || representantes.abiertas.length >= kOficinasAbiertas) return null;
    if (o.caracter == CaracterDeAgente.leal) return null;
    final String quien = _nombreNuevo(o.mercado, r);
    return RandomEvent(
      'Quien te llevaba de verdad se va',
      '$quien contesta tus llamadas desde el primer día. Hoy deja ${o.nombre}.\n'
          'Va a abrir su oficina: una mesa, un teléfono y, si quieres, tú.',
      'Irte con $quien',
      'Quedarte en la agencia',
      (m) {
        m.representantes.tuya?.multa = false;
        m.fireAgent();
        final Oficina nueva = m._abreUnaNueva(r)
          ..lleva = quien
          ..caracter = CaracterDeAgente.leal
          ..nombre = '${quien.split(' ').last} Management';
        m.firmarRepresentante(nueva, TratoDeAgente(comision: max(4, nueva.comision - 2), meses: 24), confianza: 74);
        m.asi(Rasgo.lealtad, 5);
        m.gestoAnte(Mirada.representantes, -2);
        return 'La oficina huele a pintura y solo hay una silla. Es para ti.\nMenos puertas abiertas, y el ${m.currentAgent.feePercentage}% en vez de lo de antes.';
      },
      (m) {
        m.confiarEnElAgente(-9);
        m.asi(Rasgo.adaptabilidad, 4);
        return 'Te pasan con otra extensión. Te preguntan cómo se escribe tu nombre.\nLas puertas siguen abiertas. Quien las abría, no está.';
      },
    );
  }

  RandomEvent? _leCompran(ConTuAgente c, Oficina o, Random r) {
    if (o.fama >= 60 || o.clientes.length < 4) return null;
    final List<Oficina> grandes = [
      for (final x in representantes.abiertas) if (x.fama >= o.fama + 18 && !x.sola) x,
    ];
    if (grandes.isEmpty || _pocas) return null;
    final Oficina x = grandes[r.nextInt(grandes.length)];
    final int cobra = max(currentAgent.feePercentage, x.comision - 1);
    void compra(Manager m) {
      m._apuntarDe(o, 'cierra', importancia: 3, datos: {'por': 'compra', 'con': x.clave});
      o.cerrada = m.mesDeHoy;
      x.empleados += 1;
      for (final id in o.clientes.keys.toList()) {
        m.representantes.llevar(id, x.clientes.length < x.plazas ? x : null, m.mesDeHoy);
      }
      m.noticia('${x.nombre} compra ${o.nombre}, con sus clientes dentro.');
    }

    return RandomEvent(
      'Han vendido la oficina, contigo dentro',
      '${x.nombre} compra ${o.nombre}. Tu contrato va en la caja, entre la cafetera y las sillas.\n'
          'Más nombre y más puertas. Y el $cobra%.',
      'Seguir con los nuevos',
      'Irte: tú no firmaste con ellos',
      (m) {
        final int quedan = max(12, m.agentContract?.monthsRemaining ?? 12);
        compra(m);
        m.agentContract = null;
        m.firmarRepresentante(x, TratoDeAgente(comision: cobra, meses: quedan), confianza: 42);
        return 'Te dan una tarjeta para el ascensor y un número de cliente.\nAhora te lleva ${x.lleva}, y se queda el $cobra%.';
      },
      (m) {
        m.representantes.tuya?.multa = false;
        m.fireAgent();
        compra(m);
        m.asi(Rasgo.autoconfianza, 4);
        return 'El abogado de ellos lo mira y asiente: puedes irte.\nDesde hoy no tienes representante.';
      },
    );
  }

  int valorDeAlguien(Fighter f) => valorDeMercado(f);

  // ── LO QUE SE LEE ─────────────────────────────────────────────────────────

  List<(Hecho, String)> historiaDeLaOficina(Oficina o) => [
        for (final h in archivo.hechos.reversed)
          if (h.tipo == TipoDeHecho.institucion && h.datos['ofi'] == o.clave)
            if (contarDeLaOficina(h) case final String t when t.isNotEmpty) (h, t),
      ];

  String contarDeLaOficina(Hecho h) {
    final String quien = h.quien.isEmpty ? '' : nombreDeId(h.quien.first);
    final String otra = representantes.oficinas['${h.datos['con']}']?.nombre ?? '';
    final Oficina? o = representantes.oficinas['${h.datos['ofi']}'];
    return switch (h.datos['que']) {
      'abre' => quien.isEmpty ? 'Abre la oficina' : '$quien abre la oficina al dejar de pelear',
      'fichaDe' => '$quien, que era de $otra, firma con ellos',
      'despide' => 'Recorta: una mesa menos',
      'contrata' => 'Crece: una mesa más',
      'hereda' => '${h.datos['antes']} lo deja y sigue ${h.datos['ahora']}',
      'cumple' => 'Cumplió lo que te prometió',
      'falla' => 'No cumplió lo que te prometió',
      'cierra' => switch (h.datos['por']) {
          'jubila' => 'Cierra: ${o?.lleva ?? ''} se retira',
          'compra' => 'La compra $otra',
          _ => 'Cierra: no salían las cuentas',
        },
      _ => '',
    };
  }

  /// Lo que ha sido vuestro, en una frase.
  String resumenDe(ConTuAgente c) => c.peleas == 0
      ? 'Aún no habéis hecho ninguna pelea juntos.'
      : '${c.peleas} ${c.peleas == 1 ? 'pelea' : 'peleas'} juntos, ${c.victorias} ${c.victorias == 1 ? 'ganada' : 'ganadas'}.';
}
