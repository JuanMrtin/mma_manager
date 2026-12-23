// Los representantes y sus oficinas: quiénes son, cómo negocian, a quién
// llevan, cuánto caso te hacen y qué prometen. Hay quien trabaja solo desde un
// bar y agencias con veinte empleados. Sin interfaz ni Manager: lo que pasa en
// la partida está en lib/representantes_de_la_partida.dart
// (test/representantes_test.dart).
import 'dart:math';

import 'agent.dart';
import 'fighter.dart';

enum CaracterDeAgente { ambicioso, prudente, leal, duro, oportunista, deContactos }

/// Lo que mejor conoce: a quién llama primero y quién le escucha.
enum MercadoDeAgente { promesas, campeones, europa, america, asia, marcas }

/// Lo que lleva. Las marcas, solo si se firma: entonces también cobra de ellas.
enum Alcance { peleas, peleasYMarcas }

/// Lo que te jura al firmar, con fecha.
enum PromesaDeAgente { ninguna, titulo, ligaMayor, marcas, masPeleas }

/// En lo que le pides que se centre.
enum Encargo { equilibrado, peleas, marcas, ligaMayor }

/// Cuánto le interesas.
enum Interes { no, escucha, leGustas, teQuiere }

String comoSeLeConoce(CaracterDeAgente c) => switch (c) {
      CaracterDeAgente.ambicioso => 'Ambición',
      CaracterDeAgente.prudente => 'Prudencia',
      CaracterDeAgente.leal => 'Lealtad',
      CaracterDeAgente.duro => 'Mano dura',
      CaracterDeAgente.oportunista => 'Olfato',
      CaracterDeAgente.deContactos => 'Agenda',
    };

String comoTrabaja(CaracterDeAgente c) => switch (c) {
      CaracterDeAgente.ambicioso => 'Quiere ser la oficina más grande. Llama antes a quien más brilla.',
      CaracterDeAgente.prudente => 'No promete lo que no tiene firmado. Tampoco se arriesga por ti.',
      CaracterDeAgente.leal => 'Coge el teléfono igual cuando pierdes. No todos ganan dinero así.',
      CaracterDeAgente.duro => 'Hace esperar a las promotoras. Alguna se cansa de esperar.',
      CaracterDeAgente.oportunista => 'Siempre tiene algo a punto de cerrarse. Siempre a punto.',
      CaracterDeAgente.deContactos => 'Conoce al que abre la puerta, y a su hermano.',
    };

String nombreDelMercado(MercadoDeAgente m) => switch (m) {
      MercadoDeAgente.promesas => 'Promesas',
      MercadoDeAgente.campeones => 'Campeones',
      MercadoDeAgente.europa => 'Europa',
      MercadoDeAgente.america => 'América',
      MercadoDeAgente.asia => 'Asia',
      MercadoDeAgente.marcas => 'Marcas',
    };

String nombreDeLaPromesa(PromesaDeAgente p) => switch (p) {
      PromesaDeAgente.ninguna => 'Sin promesas',
      PromesaDeAgente.titulo => 'Una pelea por el título',
      PromesaDeAgente.ligaMayor => 'Una promotora más grande',
      PromesaDeAgente.marcas => 'Una marca nueva',
      PromesaDeAgente.masPeleas => 'Tres peleas en un año',
    };

String nombreDelEncargo(Encargo e) => switch (e) {
      Encargo.equilibrado => 'Un poco de todo',
      Encargo.peleas => 'Que no pare de pelear',
      Encargo.marcas => 'Que me busque marcas',
      Encargo.ligaMayor => 'Que me suba de promotora',
    };

/// Meses que se da para cumplir.
int plazoDe(PromesaDeAgente p) => switch (p) {
      PromesaDeAgente.titulo => 24,
      PromesaDeAgente.ligaMayor => 18,
      PromesaDeAgente.marcas => 9,
      PromesaDeAgente.masPeleas => 12,
      PromesaDeAgente.ninguna => 0,
    };

// ── LA OFICINA ──────────────────────────────────────────────────────────────

class Oficina {
  Oficina({
    required this.clave,
    required this.nombre,
    required this.lleva,
    required this.nacio,
    required this.sola,
    required this.caracter,
    required this.mercado,
    required this.desde,
    required this.fama,
    required this.comision,
    required this.tiron,
    required this.pide,
    required this.meses,
    required this.nivel,
    this.empleados = 0,
    this.quien = 0,
    this.cerrada = 0,
    this.ahorro = 12,
    int? famaDeSalida,
    Map<int, int>? clientes,
  })  : famaDeSalida = famaDeSalida ?? fama,
        clientes = clientes ?? {};

  final String clave;
  String nombre;

  /// La persona con la que hablas, y si antes peleó, su número.
  String lleva;
  int quien;
  int nacio;

  /// Trabaja solo: si se retira, se acaba la oficina.
  bool sola;
  CaracterDeAgente caracter;
  MercadoDeAgente mercado;
  final int desde;

  /// 0-100: a quién le cogen el teléfono.
  int fama;
  final int famaDeSalida;

  /// Lo que cobra, lo que tira de ti y lo que pide para escucharte, de salida.
  final int comision, tiron, pide, meses;
  final String nivel;
  int empleados;

  /// Meses que aguanta sin que entre dinero.
  int ahorro;

  /// A quién lleva (número de persona) y desde cuándo (mes absoluto).
  final Map<int, int> clientes;
  int cerrada;

  bool get abierta => cerrada == 0;

  /// A cuántos puede atender de verdad.
  int get plazas => 6 + empleados * 5;

  /// Lo que tira de ti hoy: si ha ido a más, más; si ha caído, menos.
  double get empuje => famaDeSalida <= 0 ? 1 : (fama / famaDeSalida).clamp(0.6, 1.25);
  int get pideHoy => (pide * empuje).round();
  int get tironHoy => (tiron * empuje).round();

  /// Como representante, con lo que se haya firmado.
  Agent comoAgente({int? cobra, double atencion = 1}) {
    final Agent? fijo = availableAgents.where((a) => a.clave == clave).firstOrNull;
    final int bonus = (tironHoy * atencion).round();
    if (fijo != null && (cobra ?? comision) == fijo.feePercentage && bonus == fijo.reputationBonus && nombre == fijo.name) return fijo;
    return Agent(
      clave: clave,
      name: nombre,
      description: fijo?.description ?? comoTrabaja(caracter),
      feePercentage: cobra ?? comision,
      reputationBonus: bonus,
      minReputation: max(1, pideHoy),
      contractMonths: meses,
      tier: nivel,
    );
  }

  List<Object> toRow() => [
        clave, nombre, lleva, quien, nacio, sola ? 1 : 0, caracter.name, mercado.name, desde, fama, famaDeSalida, comision,
        tiron, pide, meses, nivel, empleados, ahorro, cerrada,
        [for (final e in clientes.entries) ...[e.key, e.value]], //
      ];

  static Oficina? fromRow(Object? raw) {
    if (raw is! List || raw.length < 20 || raw[0] is! String) return null;
    int n(int i) => raw[i] is num ? (raw[i] as num).toInt() : 0;
    final Object? c = raw[19];
    return Oficina(
      clave: '${raw[0]}',
      nombre: '${raw[1]}',
      lleva: '${raw[2]}',
      quien: n(3),
      nacio: n(4),
      sola: n(5) == 1,
      caracter: CaracterDeAgente.values.where((x) => x.name == raw[6]).firstOrNull ?? CaracterDeAgente.prudente,
      mercado: MercadoDeAgente.values.where((x) => x.name == raw[7]).firstOrNull ?? MercadoDeAgente.europa,
      desde: n(8),
      fama: n(9),
      famaDeSalida: n(10),
      comision: n(11),
      tiron: n(12),
      pide: n(13),
      meses: n(14),
      nivel: '${raw[15]}',
      empleados: n(16),
      ahorro: n(17),
      cerrada: n(18),
      clientes: {
        if (c is List)
          for (int i = 0; i + 1 < c.length; i += 2)
            if (c[i] is int && c[i + 1] is int) c[i] as int: c[i + 1] as int,
      },
    );
  }
}

/// Las de siempre: los siete representantes de la agenda y las cinco agencias
/// que tientan a los clientes. Personas inventadas.
List<Oficina> oficinasDeSiempre() {
  Oficina de(String clave, String lleva, int nacio, bool sola, CaracterDeAgente c, MercadoDeAgente m, int desde, int fama,
      int empleados) {
    final Agent a = availableAgents.firstWhere((a) => a.clave == clave);
    return Oficina(
        clave: clave, nombre: a.name, lleva: lleva, nacio: nacio, sola: sola, caracter: c, mercado: m, desde: desde, fama: fama,
        comision: a.feePercentage, tiron: a.reputationBonus, pide: a.minReputation, meses: a.contractMonths, nivel: a.tier,
        empleados: empleados);
  }

  Oficina otra(String clave, String nombre, String lleva, int nacio, CaracterDeAgente c, MercadoDeAgente m, int desde, int fama,
          int empleados, String nivel, int comision, int tiron, int pide, int meses) =>
      Oficina(
          clave: clave, nombre: nombre, lleva: lleva, nacio: nacio, sola: false, caracter: c, mercado: m, desde: desde, fama: fama,
          comision: comision, tiron: tiron, pide: pide, meses: meses, nivel: nivel, empleados: empleados);

  return [
    de('agente.ruiz', 'Paco Ruiz', 1964, true, CaracterDeAgente.deContactos, MercadoDeAgente.europa, 1998, 22, 0),
    de('agente.vidal', 'Sandra Vidal', 1985, false, CaracterDeAgente.ambicioso, MercadoDeAgente.promesas, 2016, 28, 1),
    de('agente.lopez', 'Anselmo López', 1970, true, CaracterDeAgente.prudente, MercadoDeAgente.europa, 2005, 38, 1),
    de('agente.eurofight', 'Anke Reuter', 1977, false, CaracterDeAgente.leal, MercadoDeAgente.europa, 2009, 46, 3),
    de('agente.global', 'Kenji Arisawa', 1969, false, CaracterDeAgente.duro, MercadoDeAgente.asia, 2003, 64, 6),
    de('agente.apex', 'Douglas Keane', 1974, false, CaracterDeAgente.oportunista, MercadoDeAgente.marcas, 2008, 72, 8),
    de('agente.hassan', 'Amir Hassan', 1981, true, CaracterDeAgente.duro, MercadoDeAgente.campeones, 2011, 88, 3),
    otra('agencia.apexfight', 'Apex Fight Group', 'Lena Ostrow', 1978, CaracterDeAgente.ambicioso, MercadoDeAgente.campeones,
        2010, 68, 7, 'internacional', 16, 40, 62, 18),
    otra('agencia.vertice', 'Vértice Management', 'Nuria Cabral', 1983, CaracterDeAgente.leal, MercadoDeAgente.promesas, 2015, 42,
        2, 'regional', 11, 21, 28, 12),
    otra('agencia.ironmind', 'Iron Mind Agency', 'Craig Dunmore', 1972, CaracterDeAgente.oportunista, MercadoDeAgente.america,
        2006, 52, 4, 'regional', 14, 28, 40, 12),
    otra('agencia.norte', 'Norte Fight Management', 'Iker Zabala', 1988, CaracterDeAgente.prudente, MercadoDeAgente.promesas, 2019,
        24, 1, 'local', 7, 9, 8, 6),
    otra('agencia.cumbre', 'Cumbre Sports', 'Mauricio Ledesma', 1979, CaracterDeAgente.deContactos, MercadoDeAgente.america, 2012,
        40, 3, 'regional', 12, 22, 26, 12),
  ];
}

/// Una nueva: empieza pequeña, cobra poco y tiene hambre.
Oficina oficinaNueva(String clave, String nombre, String lleva, int nacio, int ano, Random r, {int quien = 0, int fama = 18}) =>
    Oficina(
      clave: clave,
      nombre: nombre,
      lleva: lleva,
      quien: quien,
      nacio: nacio,
      sola: true,
      caracter: CaracterDeAgente.values[r.nextInt(CaracterDeAgente.values.length)],
      mercado: MercadoDeAgente.values[r.nextInt(MercadoDeAgente.values.length)],
      desde: ano,
      fama: fama,
      comision: 6 + fama ~/ 9,
      tiron: 5 + fama * 2 ~/ 5,
      pide: 3 + fama ~/ 3,
      meses: 12,
      nivel: fama >= 50 ? 'internacional' : fama >= 34 ? 'regional' : 'local',
    );

// ── CUÁNTO CASO HACE ────────────────────────────────────────────────────────

/// 0-100: el tiempo que te dedica. [puesto]: por cuántos clientes suyos va
/// antes que tú (0: eres el primero).
int atencionDe(Oficina o, {required int puesto, required int confianza}) {
  final double lleno = o.clientes.length / max(1, o.plazas);
  double a = 78 - max(0, lleno - 0.6) * 70;
  // Quien reparte, reparte; quien vive de sus estrellas, no.
  final double porPuesto = switch (o.caracter) {
    CaracterDeAgente.leal => 0.8,
    CaracterDeAgente.prudente => 1.4,
    CaracterDeAgente.deContactos => 1.5,
    CaracterDeAgente.duro => 2.0,
    CaracterDeAgente.ambicioso => 2.8,
    CaracterDeAgente.oportunista => 3.0,
  };
  a -= min(puesto, 14) * porPuesto;
  if (puesto == 0) a += 10;
  a += (confianza - 50) * 0.25;
  return a.round().clamp(5, 100);
}

String textoDeLaAtencion(int a) => a >= 80
    ? 'Le llamas y descuelga al segundo tono.'
    : a >= 60
        ? 'Contesta el mismo día.'
        : a >= 40
            ? 'Contesta. Con prisa, pero contesta.'
            : a >= 22
                ? 'Te devuelve la llamada su ayudante.'
                : 'Tu número le suena.';

String textoDeLaConfianza(int c) => c >= 80
    ? 'Le darías las llaves de casa.'
    : c >= 60
        ? 'Os entendéis.'
        : c >= 40
            ? 'Cada uno hace su trabajo.'
            : c >= 20
                ? 'Lees dos veces todo lo que te pasa a firmar.'
                : 'Ya no os miráis al hablar.';

/// Lo que multiplica su tirón según el caso que te hace: con lo normal, uno.
double empujeDeLaAtencion(int a) => (0.72 + a * 0.0045).clamp(0.72, 1.15);

// ── SENTARSE CON ÉL ─────────────────────────────────────────────────────────

/// Lo que le interesas, de 0 a 100, y por qué.
(int, List<String>) loQueLeInteresas(
  Oficina o, {
  required int reputacion,
  required int edad,
  required int puestoEnLaLiga,
  required int seguidores,
  required MercadoDeAgente? tuZona,
  required bool otroDeTuPeso,
  required int gestos,
  required int racha,
}) {
  final porque = <String>[];
  final int falta = reputacion - o.pideHoy;
  double v = 50 + (falta * 1.6).clamp(-60, 34);
  if (falta < -6) porque.add('Tu nombre aún no llega a su agenda');
  if (falta > 15) porque.add('Tener tu nombre en la pared le viene bien');
  if (o.mercado == MercadoDeAgente.promesas && edad <= 25) {
    v += 12;
    porque.add('Busca gente joven');
  }
  if (o.mercado == MercadoDeAgente.promesas && edad >= 33) {
    v -= 10;
    porque.add('Busca gente más joven');
  }
  if (o.mercado == MercadoDeAgente.campeones) {
    if (puestoEnLaLiga <= 5) {
      v += 12;
      porque.add('Solo lleva a gente de arriba, y estás arriba');
    } else {
      v -= 8;
    }
  }
  if (o.mercado == MercadoDeAgente.marcas) v += seguidores >= 200000 ? 10 : -4;
  if (tuZona != null && o.mercado == tuZona) {
    v += 7;
    porque.add('Es su terreno');
  }
  if (otroDeTuPeso) {
    final int pesa = switch (o.caracter) {
      CaracterDeAgente.leal || CaracterDeAgente.prudente => 14,
      CaracterDeAgente.oportunista => 0,
      _ => 6,
    };
    v -= pesa;
    porque.add('Ya lleva a alguien de tu peso');
  }
  if (racha >= 3) v += 6;
  if (gestos <= -8) porque.add('En el gremio se habla de ti, y no bien');
  if (gestos >= 8) porque.add('En el gremio hablan bien de ti');
  v += gestos * 0.6;
  if (o.clientes.length >= o.plazas) {
    v -= 12;
    porque.add('No le cabe nadie más');
  }
  return (v.round().clamp(0, 100), porque);
}

Interes interesDe(int v) => v < 28 ? Interes.no : v < 48 ? Interes.escucha : v < 72 ? Interes.leGustas : Interes.teQuiere;

String textoDelInteres(Interes i) => switch (i) {
      Interes.no => 'No se sentaría contigo',
      Interes.escucha => 'Te escucharía',
      Interes.leGustas => 'Le gustas',
      Interes.teQuiere => 'Te quiere',
    };

/// Lo que se pone encima de la mesa.
class TratoDeAgente {
  int comision;
  int meses;
  Alcance alcance;

  /// Irte antes de tiempo se paga.
  bool multa;
  PromesaDeAgente promesa;
  TratoDeAgente({required this.comision, required this.meses, this.alcance = Alcance.peleas, this.multa = false, this.promesa = PromesaDeAgente.ninguna});

  TratoDeAgente copia() => TratoDeAgente(comision: comision, meses: meses, alcance: alcance, multa: multa, promesa: promesa);
}

/// Lo que se puede torcer con el tuyo sin que nadie lo busque.
enum LioDeAgente { unHueco, teTientan, seLoMonta, leCompran }

enum EstadoDeLaMesa { abierta, firmada, rota }

/// La charla: tres vueltas como mucho.
class MesaDeAgente {
  MesaDeAgente(this.oficina, this.interes) : pide = _loQuePide(oficina, interes);

  final Oficina oficina;
  final int interes;

  /// Lo que pide él ahora mismo.
  TratoDeAgente pide;
  int vueltas = 0;
  EstadoDeLaMesa estado = EstadoDeLaMesa.abierta;
  final List<String> dicho = [];

  static const int kVueltas = 3;
  int get quedan => kVueltas - vueltas;

  int get comisionMinima => max(3, oficina.comision - 5);
  int get comisionMaxima => oficina.comision + 4;

  static TratoDeAgente _loQuePide(Oficina o, int interes) {
    final int extra = interes < 48 ? 3 : interes < 60 ? 1 : 0;
    return TratoDeAgente(
      comision: o.comision + extra,
      meses: o.meses,
      multa: o.caracter == CaracterDeAgente.duro || o.caracter == CaracterDeAgente.ambicioso,
      alcance: o.mercado == MercadoDeAgente.marcas ? Alcance.peleasYMarcas : Alcance.peleas,
    );
  }

  /// Lo que vale para él [t]: de cero para arriba, firma.
  double valor(TratoDeAgente t) {
    double v = (interes - 50) * 0.35;
    v += (t.comision - oficina.comision) * 5;
    v += t.alcance == Alcance.peleasYMarcas ? 5 : -1;
    v += t.multa ? 5 : (oficina.caracter == CaracterDeAgente.duro ? -5 : -1);
    v += ((t.meses - oficina.meses) / 6) * (interes >= 60 ? 3 : 1);
    v -= _loQuePesaLaPromesa(t.promesa);
    return v;
  }

  double _loQuePesaLaPromesa(PromesaDeAgente p) {
    if (p == PromesaDeAgente.ninguna) return 0;
    final double base = switch (p) { PromesaDeAgente.titulo => 11, PromesaDeAgente.ligaMayor => 9, PromesaDeAgente.marcas => 5, _ => 6 };
    return base *
        switch (oficina.caracter) {
          CaracterDeAgente.oportunista => 0.1,
          CaracterDeAgente.ambicioso => 0.7,
          CaracterDeAgente.prudente => 2.2,
          CaracterDeAgente.leal => 1.3,
          _ => 1,
        };
  }

  void proponer(TratoDeAgente t) {
    if (estado != EstadoDeLaMesa.abierta) return;
    vueltas++;
    final double v = valor(t);
    if (v >= 0) {
      pide = t.copia();
      estado = EstadoDeLaMesa.firmada;
      dicho.add(t.promesa != PromesaDeAgente.ninguna && oficina.caracter == CaracterDeAgente.oportunista
          ? '«Eso está hecho.» Lo dice antes de que acabes la frase.'
          : v >= 12
              ? '«Trato.» Ya tenía el bolígrafo en la mano.'
              : '«Me estás sacando los ojos. Trato.»');
      return;
    }
    if (v < -26 || vueltas >= kVueltas) {
      estado = EstadoDeLaMesa.rota;
      dicho.add(v < -26 ? '«Creo que no buscas un representante. Buscas un secretario.» Paga los cafés y se va.'
          : '«Llevamos tres cafés y seguimos igual. Suerte.»');
      return;
    }
    // Se acerca a lo tuyo, pero no regala nada.
    final TratoDeAgente c = t.copia();
    if (c.promesa != PromesaDeAgente.ninguna && _loQuePesaLaPromesa(c.promesa) > 8) {
      c.promesa = PromesaDeAgente.ninguna;
      dicho.add('«No te voy a prometer lo que no depende de mí.»');
    } else if (t.comision < oficina.comision) {
      dicho.add('«Por menos de eso no levanto el teléfono.»');
    } else {
      dicho.add('«Casi. Pero casi no paga el alquiler.»');
    }
    while (valor(c) < 0 && c.comision < comisionMaxima) {
      c.comision++;
    }
    if (valor(c) < 0) c.multa = true;
    if (valor(c) < 0) c.alcance = Alcance.peleasYMarcas;
    pide = c;
  }
}

// ── LO QUE TENÉIS FIRMADO ───────────────────────────────────────────────────

class ConTuAgente {
  ConTuAgente(this.oficina, {required this.desde, this.confianza = 50});

  /// Clave de la oficina.
  final String oficina;
  final int desde;
  int confianza;
  Alcance alcance = Alcance.peleas;
  bool multa = false;
  Encargo encargo = Encargo.equilibrado;
  int cambioDeEncargo = -99;
  PromesaDeAgente promesa = PromesaDeAgente.ninguna;
  int promesaHasta = 0;

  /// Cómo estabas al firmar, para saber si cumple.
  int marcasEntonces = 0, prestigioEntonces = 0, peleasEntonces = 0;
  int cumplidas = 0, falladas = 0;

  /// Lo que se ha llevado de ti, y lo que has cobrado de más por sus mesas.
  int cobrado = 0, traido = 0;
  int peleas = 0, victorias = 0;

  /// No cobra de la próxima pelea.
  bool sinCobrar = false;

  /// El último mes en que hubo algo que decidir entre los dos.
  int ultimaDecision = 0;

  List<Object> toRow() => [
        oficina, desde, confianza, alcance.name, multa ? 1 : 0, encargo.name, cambioDeEncargo, promesa.name, promesaHasta,
        marcasEntonces, prestigioEntonces, peleasEntonces, cumplidas, falladas, cobrado, traido, peleas, victorias,
        sinCobrar ? 1 : 0, ultimaDecision, //
      ];

  static ConTuAgente? fromRow(Object? raw) {
    if (raw is! List || raw.length < 20 || raw[0] is! String) return null;
    int n(int i) => raw[i] is num ? (raw[i] as num).toInt() : 0;
    return ConTuAgente('${raw[0]}', desde: n(1), confianza: n(2).clamp(0, 100))
      ..alcance = Alcance.values.where((x) => x.name == raw[3]).firstOrNull ?? Alcance.peleas
      ..multa = n(4) == 1
      ..encargo = Encargo.values.where((x) => x.name == raw[5]).firstOrNull ?? Encargo.equilibrado
      ..cambioDeEncargo = n(6)
      ..promesa = PromesaDeAgente.values.where((x) => x.name == raw[7]).firstOrNull ?? PromesaDeAgente.ninguna
      ..promesaHasta = n(8)
      ..marcasEntonces = n(9)
      ..prestigioEntonces = n(10)
      ..peleasEntonces = n(11)
      ..cumplidas = n(12)
      ..falladas = n(13)
      ..cobrado = n(14)
      ..traido = n(15)
      ..peleas = n(16)
      ..victorias = n(17)
      ..sinCobrar = n(18) == 1
      ..ultimaDecision = n(19);
  }
}

/// Lo que cuesta irse antes: dos meses de los que quedan, y algo más si quedan
/// muchos.
int multaPorIrte(ConTuAgente r, {required int mesesQueQuedan, required int bolsa, required int comision}) =>
    !r.multa || mesesQueQuedan <= 0 ? 0 : ((bolsa * comision / 100) * (1 + mesesQueQuedan / 12) / 50).round() * 50;

// ── EL MUNDO DE LOS REPRESENTANTES ──────────────────────────────────────────

class Representantes {
  final Map<String, Oficina> oficinas = {};

  /// Con quién estás, y con quién estuviste (la última vez con cada uno).
  ConTuAgente? tuya;
  final Map<String, ConTuAgente> antes = {};

  /// Con quién ya hablaste, y cuándo: no se llama dos veces seguidas.
  final Map<String, int> hablado = {};
  int semilla = 0;
  int creadas = 0;

  /// Lo que ha sacado de más en la mesa que hay abierta, hasta que se firme.
  int enLaMesa = 0;

  bool get vacio => oficinas.isEmpty;
  Iterable<Oficina> get abiertas => oficinas.values.where((o) => o.abierta);

  final Map<int, String> _de = {};

  Oficina? deQuien(int id) => oficinas[_de[id] ?? ''];

  void llevar(int id, Oficina? o, int mes) {
    if (_de.remove(id) case final String antes) oficinas[antes]?.clientes.remove(id);
    if (o == null) return;
    o.clientes[id] = mes;
    _de[id] = o.clave;
  }

  Map<String, dynamic> toJson() => {
        'o': [for (final o in oficinas.values) o.toRow()],
        if (tuya != null) 't': tuya!.toRow(),
        if (antes.isNotEmpty) 'a': [for (final r in antes.values) r.toRow()],
        if (hablado.isNotEmpty) 'h': hablado,
        if (enLaMesa > 0) 'm': enLaMesa,
        's': semilla,
        'n': creadas,
      };

  static Representantes fromJson(Object? raw) {
    final r = Representantes();
    if (raw is! Map) return r;
    if (raw['o'] is List) {
      for (final x in raw['o'] as List) {
        final Oficina? o = Oficina.fromRow(x);
        if (o == null) continue;
        r.oficinas[o.clave] = o;
        for (final id in o.clientes.keys) {
          r._de[id] = o.clave;
        }
      }
    }
    r.tuya = ConTuAgente.fromRow(raw['t']);
    if (raw['a'] is List) {
      for (final x in raw['a'] as List) {
        if (ConTuAgente.fromRow(x) case final ConTuAgente y) r.antes[y.oficina] = y;
      }
    }
    if (raw['h'] is Map) {
      (raw['h'] as Map).forEach((k, v) {
        if (v is int) r.hablado['$k'] = v;
      });
    }
    r.enLaMesa = raw['m'] is int ? raw['m'] as int : 0;
    r.semilla = raw['s'] is int ? raw['s'] as int : 0;
    r.creadas = raw['n'] is int ? raw['n'] as int : 0;
    return r;
  }
}

/// Lo que valora un peleador en quien le lleva: el nombre de la oficina y que
/// le hagan caso.
double loQueLeConvence(Oficina o, Fighter f, {required bool estrella}) {
  final double lleno = o.clientes.length / max(1, o.plazas);
  double v = o.fama * (estrella ? 1.0 : 0.35) - max(0, lleno - 0.7) * 60 - o.comision;
  if (o.mercado == MercadoDeAgente.promesas && f.age <= 25) v += 14;
  if (o.mercado == MercadoDeAgente.campeones && estrella) v += 10;
  return v;
}
