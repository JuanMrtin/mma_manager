// Quieren llevarse a alguien de tu equipo. Nadie se va porque sí: hay una causa
// que se puede consultar (el dinero, un cinturón que no llega, su familia, un
// gimnasio propio...), y cada una se arregla de una manera. Subirle el sueldo
// ayuda siempre, pero solo resuelve del todo la del dinero: quien quiere volver
// a casa se va igual, aunque le pagues el doble.
//
// Aquí, las reglas: qué le mueve, qué le ofrecen, qué puedes poner tú sobre la
// mesa, cómo lo va viendo y cómo decide. Lo que se dice va en
// lib/oferta_frases.dart; lo que pasa en la partida, en
// lib/tecnicos_de_la_partida.dart. Sin interfaz (test/oferta_al_tecnico_test.dart).
import 'dart:math';

import 'caracter.dart';
import 'tecnico.dart' show redondea;

/// Por qué se iría.
enum Motivo {
  dinero, techo, reconocimiento, local, familia, cansancio, choque, impagos,

  /// Te ha visto caer demasiadas veces y no quiere estar en la próxima.
  miedo,

  /// A otra persona del equipo la tratas mejor.
  celos,

  /// Su pareja ha encontrado trabajo en otra ciudad.
  amor,

  /// Un susto con la salud.
  salud,

  /// Tiene entre manos a alguien joven que promete.
  pupilo,

  /// Le quieren para comentar peleas.
  television,

  /// Le llama una selección.
  seleccion,

  /// Quiere irse a aprender por ahí.
  mundo,
}

/// Lo que le puede pasar en la vida, sin que tú tengas nada que ver.
const Set<Motivo> kCosasDeLaVida = {
  Motivo.amor, Motivo.salud, Motivo.pupilo, Motivo.television, Motivo.seleccion, Motivo.mundo, //
};

/// Algo que le hiciste (o no hiciste) y no se le ha olvidado.
enum Queja { subidaNegada, choque, impago, promesaRota }

class Causa {
  final Motivo motivo;

  /// De 0 a 1.
  final double fuerza;
  const Causa(this.motivo, this.fuerza);
}

/// Cómo está hoy: todo sale de la partida.
class SituacionDelTecnico {
  final int lealtad, meses, sueldo, mercado, edad;
  final Personalidad p;

  /// Lo que quiere en la vida (lib/caracter.dart).
  final Meta? meta;

  /// Tu promotora, de 0 a 100, y cómo te va.
  final int prestigio;
  final int derrotasSeguidas, victoriasJuntos, titulosJuntos;

  /// Meses desde que lo reconociste en público (los que llevéis, si nunca).
  final int sinReconocer;
  final bool lejosDeCasa;

  /// Lo que lleva encima (de los entrenadores principales).
  final bool conDeudas, conLosSuyosLejos, quiereLocal, sinCinturon, conElCuerpoRoto;
  final int ensena;

  /// Meses desde cada queja.
  final Map<Queja, int> quejas;

  /// Lo que le está pasando este año (de [kCosasDeLaVida]).
  final Set<Motivo> vida;

  /// Las veces que te han noqueado en los dos últimos años, a su lado.
  final int caidas;

  /// A otra persona del equipo le has dado lo que no le has dado aquí.
  final bool otroTieneMas;

  const SituacionDelTecnico({
    this.lealtad = 60,
    this.meses = 12,
    this.sueldo = 1000,
    this.mercado = 1000,
    this.edad = 45,
    this.p = const Personalidad({}),
    this.meta,
    this.prestigio = 50,
    this.derrotasSeguidas = 0,
    this.victoriasJuntos = 0,
    this.titulosJuntos = 0,
    this.sinReconocer = 0,
    this.lejosDeCasa = false,
    this.conDeudas = false,
    this.conLosSuyosLejos = false,
    this.quiereLocal = false,
    this.sinCinturon = false,
    this.conElCuerpoRoto = false,
    this.ensena = 50,
    this.quejas = const {},
    this.vida = const {},
    this.caidas = 0,
    this.otroTieneMas = false,
  });
}

/// Lo que se recuerda una queja, en meses.
const int kMesesDeQueja = 14;

/// Las causas que tiene hoy, la que más pesa primero. Vacía: no se quiere ir.
List<Causa> causasDe(SituacionDelTecnico s) {
  double queja(Queja q) {
    final int? hace = s.quejas[q];
    return hace == null || hace >= kMesesDeQueja ? 0 : 1 - hace / kMesesDeQueja;
  }

  final Map<Motivo, double> f = {};
  void mas(Motivo m, double x) {
    if (x > 0) f[m] = (f[m] ?? 0) + x;
  }

  final double falta = s.mercado <= 0 ? 0 : 1 - s.sueldo / s.mercado;
  if (falta > 0.15) mas(Motivo.dinero, falta * 1.1 * s.p.factor(Rasgo.materialismo, 0.7));
  mas(Motivo.dinero, 0.35 * queja(Queja.subidaNegada));
  if (falta > 0 && s.conDeudas) mas(Motivo.dinero, 0.25);
  if (s.meta == Meta.ganarDinero && falta > 0) mas(Motivo.dinero, 0.1);

  if (s.derrotasSeguidas >= 2) {
    mas(Motivo.techo, (s.derrotasSeguidas >= 3 ? 0.42 : 0.28) * s.p.factor(Rasgo.ambicion, 0.8));
  }
  // En una grande, y el cinturón que no llega.
  if (s.meses >= 40 && s.prestigio >= 60 && s.titulosJuntos == 0) {
    mas(Motivo.techo, (s.sinCinturon ? 0.36 : 0.24) * s.p.factor(Rasgo.ambicion, 0.8));
  }
  if (s.meses >= 18 && s.prestigio < 60 && s.titulosJuntos == 0) {
    if (s.ensena >= 62) mas(Motivo.techo, 0.3 * s.p.factor(Rasgo.ambicion, 0.9));
    if (s.sinCinturon) mas(Motivo.techo, 0.25);
    if (s.meta == Meta.gimnasioDePrestigio) mas(Motivo.techo, 0.2);
  }

  if (s.sinReconocer >= 20 && s.victoriasJuntos >= 3) {
    mas(Motivo.reconocimiento,
        (0.17 + 0.03 * min(5, s.victoriasJuntos) + 0.08 * min(2, s.titulosJuntos)) * s.p.factor(Rasgo.reconocimiento, 0.9));
    if (s.meta == Meta.reconocimiento) mas(Motivo.reconocimiento, 0.12);
  }

  if (s.meses >= 15 && (s.quiereLocal || s.meta == Meta.gimnasioPropio)) {
    mas(Motivo.local, (s.quiereLocal ? 0.42 : 0.28) * s.p.factor(Rasgo.ambicion, 0.5));
  }

  if (s.meses >= 10 && s.conLosSuyosLejos) mas(Motivo.familia, 0.42);
  if (s.meses >= 24 && s.lejosDeCasa) mas(Motivo.familia, 0.22);

  if (s.edad >= 60) mas(Motivo.cansancio, 0.22 + (s.edad - 60) * 0.04);
  if (s.conElCuerpoRoto && s.meses >= 10) mas(Motivo.cansancio, 0.3);

  mas(Motivo.choque, 0.5 * queja(Queja.choque) * s.p.factor(Rasgo.ego, 0.5));
  mas(Motivo.impagos, 0.6 * queja(Queja.impago));
  mas(Motivo.choque, 0.45 * queja(Queja.promesaRota));

  // Quien más te quiere es quien peor lo pasa viéndote caer.
  if (s.caidas >= 2) mas(Motivo.miedo, (0.12 + 0.13 * s.caidas) * (s.lealtad >= 50 ? 1.15 : 0.6));
  if (s.otroTieneMas) mas(Motivo.celos, 0.3 * s.p.factor(Rasgo.ego, 0.9));
  if (s.meses >= 8) {
    for (final Motivo m in s.vida) {
      mas(m, 0.46);
    }
  }

  return [
    for (final e in f.entries)
      if (e.value >= kCausaMinima) Causa(e.key, min(1, e.value)),
  ]..sort((a, b) => b.fuerza.compareTo(a.fuerza));
}

/// Las mismas causas, con la que esta vez pesa más delante: suele ser la más
/// fuerte, pero no siempre, y la que ya ha salido en esta carrera ([salidas])
/// da paso a otra.
List<Causa> cualPesaHoy(List<Causa> causas, Set<Motivo> salidas, Random r) {
  double peso(Causa c) => c.fuerza * c.fuerza * (salidas.contains(c.motivo) ? 0.15 : 1);
  double x = r.nextDouble() * causas.fold(0.0, (s, c) => s + peso(c));
  for (final Causa c in causas) {
    x -= peso(c);
    if (x <= 0) return [c, for (final y in causas) if (y != c) y];
  }
  return causas;
}

/// Por debajo de esto no es motivo para irse.
const double kCausaMinima = 0.25;

/// La probabilidad de que este mes le llamen. [suena]: de 0 a 1, lo que se
/// habla de ti.
double probDeOferta(SituacionDelTecnico s, List<Causa> causas, {double suena = 0.3}) {
  if (causas.isEmpty || s.meses < 6) return 0;
  final double descontento = ((115 - s.lealtad) / 60).clamp(0.4, 1.7);
  return (0.16 * causas.first.fuerza * descontento * (0.6 + suena)).clamp(0.0, 0.25);
}

/// Meses entre dos con la misma persona, y entre dos cualesquiera.
const int kMesesEntreOfertasIguales = 16;
const int kMesesEntreOfertas = 7;

/// Adónde se iría.
enum Destino {
  otroGimnasio, suLocal, conLosSuyos, dejarlo,

  /// Con su pupilo, por su cuenta.
  conSuPupilo,
  television,
  seleccion,

  /// A ver mundo.
  viajar,
}

/// Quién le llama, cuando es otro gimnasio.
enum Gancho {
  unGimnasio,

  /// El de tu rival, el de quien te ganó la última vez y el de alguien con quien
  /// ya trabajaste.
  elDeTuRival, elDeQuienTeGano, unViejoConocido,

  /// Dinero nuevo: alguien muy rico que está montando un equipo.
  unMillonario,
}

Destino destinoDe(Motivo m) => switch (m) {
      Motivo.local => Destino.suLocal,
      Motivo.familia || Motivo.amor => Destino.conLosSuyos,
      Motivo.cansancio || Motivo.miedo || Motivo.salud => Destino.dejarlo,
      Motivo.pupilo => Destino.conSuPupilo,
      Motivo.television => Destino.television,
      Motivo.seleccion => Destino.seleccion,
      Motivo.mundo => Destino.viajar,
      _ => Destino.otroGimnasio,
    };

/// Lo que puedes poner sobre la mesa, además del dinero.
enum Gesto {
  /// Que mande en el campamento.
  mando,

  /// Menos horas, y alguien que haga lo pesado.
  menosHoras,

  /// Le pagas los viajes a casa.
  viajes,

  /// Pones dinero para su gimnasio, y sigue contigo.
  socio,

  /// Le pides perdón.
  perdon,

  /// Le pagas medio año por adelantado.
  adelanto,

  /// Le prometes una promotora más grande en un año.
  promesaPromotora,

  /// Le prometes que la próxima victoria llevará su nombre.
  promesaNombre,

  /// Pruebas médicas y menos golpes en los entrenamientos.
  cuidarte,

  /// Que se traiga a su pupilo.
  traerPupilo,

  /// Que haga las dos cosas.
  compartir,

  /// Un mes fuera los dos, a aprender.
  escapada,

  /// Le buscáis trabajo aquí a su pareja.
  traerPareja,

  /// Le pagas los médicos.
  medicos,
}

/// Lo que solo tiene sentido ofrecer si sabes lo que le pasa.
const Map<Gesto, Set<Motivo>> kSoloSiLoSabes = {
  Gesto.cuidarte: {Motivo.miedo},
  Gesto.traerPupilo: {Motivo.pupilo},
  Gesto.compartir: {Motivo.television, Motivo.seleccion, Motivo.pupilo, Motivo.local},
  Gesto.escapada: {Motivo.mundo, Motivo.cansancio},
  Gesto.traerPareja: {Motivo.amor},
  Gesto.medicos: {Motivo.salud},
};

/// Lo que cuesta de una vez.
int costeDelGesto(Gesto g, {required int sueldo, required int mercado}) => switch (g) {
      Gesto.socio => costeDeSocio(mercado),
      Gesto.adelanto => sueldo * 6,
      Gesto.cuidarte => 2500,
      Gesto.escapada => 4000,
      Gesto.traerPareja => 2000,
      Gesto.medicos => 5000,
      _ => 0,
    };

/// Cuánto arregla cada gesto cada causa.
double arregla(Gesto g, Motivo m) => switch ((g, m)) {
      (Gesto.mando, Motivo.reconocimiento) => 0.45,
      (Gesto.mando, Motivo.choque) => 0.4,
      (Gesto.mando, Motivo.techo) => 0.2,
      (Gesto.menosHoras, Motivo.cansancio) => 0.75,
      (Gesto.menosHoras, Motivo.familia) => 0.4,
      (Gesto.viajes, Motivo.familia) => 0.5,
      (Gesto.socio, Motivo.local) => 0.85,
      (Gesto.perdon, Motivo.choque) => 0.5,
      (Gesto.perdon, Motivo.impagos) => 0.2,
      (Gesto.adelanto, Motivo.impagos) => 0.75,
      (Gesto.adelanto, Motivo.dinero) => 0.15,
      (Gesto.promesaPromotora, Motivo.techo) => 0.6,
      (Gesto.promesaNombre, Motivo.reconocimiento) => 0.5,
      (Gesto.mando, Motivo.celos) => 0.45,
      (Gesto.perdon, Motivo.celos) => 0.35,
      (Gesto.promesaNombre, Motivo.celos) => 0.3,
      (Gesto.cuidarte, Motivo.miedo) => 0.8,
      (Gesto.menosHoras, Motivo.salud) => 0.45,
      (Gesto.medicos, Motivo.salud) => 0.6,
      (Gesto.viajes, Motivo.amor) => 0.35,
      (Gesto.menosHoras, Motivo.amor) => 0.25,
      (Gesto.traerPareja, Motivo.amor) => 0.75,
      (Gesto.traerPupilo, Motivo.pupilo) => 0.85,
      (Gesto.compartir, Motivo.pupilo) => 0.4,
      (Gesto.compartir, Motivo.local) => 0.45,
      (Gesto.compartir, Motivo.television) => 0.8,
      (Gesto.compartir, Motivo.seleccion) => 0.7,
      (Gesto.mando, Motivo.seleccion) => 0.2,
      (Gesto.promesaNombre, Motivo.television) => 0.25,
      (Gesto.escapada, Motivo.mundo) => 0.8,
      (Gesto.escapada, Motivo.cansancio) => 0.25,
      _ => 0,
    };

/// Los viajes, al mes.
const int kViajesACasa = 350;

/// Lo que pones para su gimnasio.
int costeDeSocio(int mercado) => (redondea(mercado * 9) / 500).round() * 500;

/// Lo que ofreces.
class Trato {
  /// Lo que le pones tú al mes, en total (no lo que sube).
  int plus;

  /// Lo que se lleva de tu bolsa, en %.
  int porcentaje;
  final Set<Gesto> gestos;

  Trato({this.plus = 0, this.porcentaje = 0, Set<Gesto>? gestos}) : gestos = gestos ?? {};

  Trato copia() => Trato(plus: plus, porcentaje: porcentaje, gestos: {...gestos});

  bool igualQue(Trato o) =>
      plus == o.plus && porcentaje == o.porcentaje && gestos.length == o.gestos.length && gestos.containsAll(o.gestos);

  List<Object> toRow() => [plus, porcentaje, [for (final g in gestos) g.name]];

  static Trato fromRow(Object? r) {
    if (r is! List || r.length < 3) return Trato();
    return Trato(plus: (r[0] as num?)?.toInt() ?? 0, porcentaje: (r[1] as num?)?.toInt() ?? 0, gestos: {
      if (r[2] is List)
        for (final g in Gesto.values)
          if ((r[2] as List).contains(g.name)) g,
    });
  }
}

/// Dónde está la cosa.
enum Fase {
  /// Le han llamado y aún no te lo ha dicho.
  rumor,

  /// Lo sabes: puedes hablar.
  sobreLaMesa,

  /// Se lo está pensando.
  pensando,

  /// Ha dicho que sí y ya sabe que se va.
  fingiendo,

  /// Se va, pero antes te lleva a la pelea.
  hastaLaPelea,
}

/// Cómo acaba.
enum Final {
  rechaza, seQueda, seQuedaAvisando, seVaBien, seVaMal, traicion, eraUnFarol,

  /// Sigue contigo y hace también lo otro.
  aMedias,

  /// Los otros se echan atrás.
  seCae,

  /// Te vas tú con él.
  osVaisJuntos,

  /// Le echas tú.
  leEchas,
}

class OfertaAlTecnico {
  /// Su nombre y lo que hace contigo.
  final String quien;
  final String papel;
  final bool principal;
  final List<Causa> causas;
  final Destino destino;

  /// El gimnasio que le llama (clave, o su nombre si es el suyo).
  final String sitio;

  /// Lo que cobra contigo sin contar lo que pones tú, y lo que le ofrecen.
  final int base;
  int ofrecen;

  /// A quién entrenaría (lib/persona.dart). 0: a nadie que se sepa.
  final int peleador;

  final Gancho gancho;

  /// Lo que te dice que le pasa, cuando no es la verdad. Null: ya lo sabes.
  Motivo? fachada;

  /// Los giros que ya han pasado (lib/oferta_giros.dart).
  final List<String> giros;

  /// Le has pedido que espere a la pelea; has llamado a los otros; has hablado
  /// con un compañero; le has preguntado qué le pasa de verdad.
  bool espera, llamaste, mediaron, preguntado;

  /// No hay tal oferta: quiere que le subas.
  final bool farol;

  /// Te has enterado por otros.
  final bool porOtros;

  /// Lo que decide la suerte, ya echado: volver a cargar no lo cambia.
  final double dado, dado2;

  /// Para elegir lo que se dice, y el sitio donde habláis.
  final int voz;

  /// El hecho de tu archivo que lo explica (0: ninguno).
  final int hecho;

  Fase fase;

  /// El avance en que toca lo siguiente.
  int toca;
  int rondas;

  /// Lo que has puesto encima de la mesa.
  Trato trato;

  /// Lo que tenía antes de sentaros.
  final Trato antes;

  /// Lo que pesan tus palabras.
  double palabras;
  bool recordado, plantado, bendicion;

  /// Has preguntado por ahí: sabes si la oferta es de verdad.
  bool comprobado;

  /// Lo que os habéis dicho: quién (0 narra, 1 el otro, 2 tú) y qué.
  final List<(int, String)> dicho;

  /// Ya has visto lo último que ha pasado.
  bool visto;

  OfertaAlTecnico({
    required this.quien,
    required this.papel,
    required this.principal,
    required this.causas,
    required this.destino,
    required this.sitio,
    required this.base,
    required this.ofrecen,
    this.peleador = 0,
    this.gancho = Gancho.unGimnasio,
    this.fachada,
    List<String>? giros,
    this.espera = false,
    this.llamaste = false,
    this.mediaron = false,
    this.preguntado = false,
    this.farol = false,
    this.porOtros = false,
    required this.dado,
    required this.dado2,
    this.voz = 0,
    this.hecho = 0,
    this.fase = Fase.rumor,
    required this.toca,
    this.rondas = 0,
    Trato? trato,
    Trato? antes,
    this.palabras = 0,
    this.recordado = false,
    this.plantado = false,
    this.bendicion = false,
    this.comprobado = false,
    List<(int, String)>? dicho,
    this.visto = false,
  })  : trato = trato ?? Trato(),
        antes = antes ?? Trato(),
        giros = giros ?? [],
        dicho = dicho ?? [];

  Motivo get motivo => causas.first.motivo;

  /// Lo que tú crees que le pasa.
  Motivo get loQueDice => fachada ?? motivo;

  /// Se puede hablar con esta persona.
  bool get sePuedeHablar => fase == Fase.sobreLaMesa && rondas < kRondas;

  int get cobraAhora => base + antes.plus;
  int get cobraria => base + trato.plus;

  Map<String, dynamic> toJson() => {
        'q': quien,
        'pa': papel,
        'pr': principal,
        'c': [for (final c in causas) [c.motivo.name, c.fuerza]],
        'd': destino.name,
        's': sitio,
        'b': base,
        'o': ofrecen,
        'pe': peleador,
        'ga': gancho.name,
        if (fachada != null) 'fc': fachada!.name,
        if (giros.isNotEmpty) 'gi': giros,
        'fa': farol,
        'po': porOtros,
        'd1': dado,
        'd2': dado2,
        'v': voz,
        'h': hecho,
        'f': fase.name,
        't': toca,
        'r': rondas,
        'tr': trato.toRow(),
        'an': antes.toRow(),
        'w': palabras,
        'x': [recordado, plantado, bendicion, comprobado, visto, espera, llamaste, mediaron, preguntado],
        'di': [for (final (a, b) in dicho) [a, b]],
      };

  static OfertaAlTecnico? fromJson(Object? d) {
    if (d is! Map || d['q'] is! String || d['c'] is! List) return null;
    T? de<T extends Enum>(List<T> v, Object? x) => v.where((e) => e.name == x).firstOrNull;
    int n(String k) => (d[k] as num?)?.toInt() ?? 0;
    final List<Causa> causas = [
      for (final c in d['c'] as List)
        if (c is List && c.length == 2)
          if (de(Motivo.values, c[0]) case final Motivo m) Causa(m, (c[1] as num).toDouble()),
    ];
    final Fase? fase = de(Fase.values, d['f']);
    final Destino? destino = de(Destino.values, d['d']);
    if (causas.isEmpty || fase == null || destino == null) return null;
    final List x = d['x'] is List ? d['x'] as List : const [];
    bool b(int i) => i < x.length && x[i] == true;
    return OfertaAlTecnico(
      quien: d['q'] as String,
      papel: '${d['pa']}',
      principal: d['pr'] == true,
      causas: causas,
      destino: destino,
      sitio: '${d['s']}',
      base: n('b'),
      ofrecen: n('o'),
      peleador: n('pe'),
      gancho: de(Gancho.values, d['ga']) ?? Gancho.unGimnasio,
      fachada: de(Motivo.values, d['fc']),
      giros: [if (d['gi'] is List) for (final g in d['gi'] as List) '$g'],
      farol: d['fa'] == true,
      porOtros: d['po'] == true,
      dado: (d['d1'] as num?)?.toDouble() ?? 0.5,
      dado2: (d['d2'] as num?)?.toDouble() ?? 0.5,
      voz: n('v'),
      hecho: n('h'),
      fase: fase,
      toca: n('t'),
      rondas: n('r'),
      trato: Trato.fromRow(d['tr']),
      antes: Trato.fromRow(d['an']),
      palabras: (d['w'] as num?)?.toDouble() ?? 0,
      recordado: b(0),
      plantado: b(1),
      bendicion: b(2),
      comprobado: b(3),
      visto: b(4),
      espera: b(5),
      llamaste: b(6),
      mediaron: b(7),
      preguntado: b(8),
      dicho: [
        if (d['di'] is List)
          for (final l in d['di'] as List)
            if (l is List && l.length == 2 && l[0] is num) ((l[0] as num).toInt(), '${l[1]}'),
      ],
    );
  }
}

/// Las veces que puedes poner algo sobre la mesa.
const int kRondas = 3;

/// Lo que arregla el trato de una causa, de 0 a 1. [bolsa]: lo que ganas por
/// pelea, repartido al mes.
double resuelto(Motivo m, Trato t, {required int base, required int ofrecen, required int bolsaAlMes}) {
  double r = 0;
  for (final g in t.gestos) {
    r += arregla(g, m);
  }
  if (m == Motivo.dinero) {
    final double tiene = base + t.plus + bolsaAlMes * t.porcentaje / 100;
    // Igualar lo arregla; quedarse corto, solo en parte.
    r += ((tiene / max(1, ofrecen) - 0.55) / 0.42).clamp(0.0, 1.0);
  }
  return r.clamp(0.0, 1.0);
}

/// Cuánto se inclina por quedarse. Por encima de 0, más sí que no.
double inclinacion(OfertaAlTecnico o, SituacionDelTecnico s, {int bolsaAlMes = 0}) {
  double x = -0.05;
  x += (s.lealtad - 55) / 17;
  x += min(s.meses / 24, 2) * 0.35;
  x += (s.p[Rasgo.lealtad] - 50) / 40;
  for (int i = 0; i < o.causas.length; i++) {
    final Causa c = o.causas[i];
    final double queda = 1 - resuelto(c.motivo, o.trato, base: o.base, ofrecen: o.ofrecen, bolsaAlMes: bolsaAlMes);
    x -= c.fuerza * queda * (i == 0 ? 2.7 : 1.0);
  }
  // El dinero ayuda aunque no sea la causa, pero poco.
  final double tiene = o.base + o.trato.plus + bolsaAlMes * o.trato.porcentaje / 100;
  final double diferencia = ((tiene - o.ofrecen) / max(1, o.ofrecen)).clamp(-0.8, 0.7);
  x += diferencia * s.p.factor(Rasgo.materialismo, 0.8) * (o.motivo == Motivo.dinero ? 1.8 : 0.9);
  if (o.trato.plus > o.antes.plus) x += 0.6;
  x += o.palabras;
  if (o.farol) x += 1.6;
  return x;
}

double probDeQuedarse(OfertaAlTecnico o, SituacionDelTecnico s, {int bolsaAlMes = 0}) =>
    (1 / (1 + exp(-inclinacion(o, s, bolsaAlMes: bolsaAlMes)))).clamp(0.03, 0.96);

/// Lo que se le nota.
enum Animo { cerrado, dudando, cerca }

Animo animoDe(double p) => p >= 0.62 ? Animo.cerca : (p >= 0.33 ? Animo.dudando : Animo.cerrado);

/// Cómo acaba, con la suerte ya echada.
Final decide(OfertaAlTecnico o, SituacionDelTecnico s, {int bolsaAlMes = 0}) {
  final double p = probDeQuedarse(o, s, bolsaAlMes: bolsaAlMes);
  if (o.bendicion) {
    // Le abres la puerta: casi siempre la cruza, pero hay quien no puede.
    return s.lealtad >= 78 && o.dado < 0.22 ? Final.seQueda : Final.seVaBien;
  }
  if (o.farol) return o.dado < p ? Final.eraUnFarol : Final.seQuedaAvisando;
  if (o.dado < p && o.trato.gestos.contains(Gesto.compartir)) return Final.aMedias;
  if (o.dado < p) return o.dado < p * 0.68 ? Final.seQueda : Final.seQuedaAvisando;
  // Cobra la subida y se calla que ya ha firmado.
  final bool pagaste = o.trato.plus > o.antes.plus || o.trato.gestos.contains(Gesto.adelanto);
  final double doblez = 0.45 + (45 - s.p[Rasgo.lealtad]) / 120 + (s.p[Rasgo.materialismo] - 50) / 200 + (55 - s.lealtad) / 200;
  if (pagaste && o.destino == Destino.otroGimnasio && o.dado2 < doblez) return Final.traicion;
  final double limpio = 0.3 + (s.lealtad - 45) / 60 + (o.destino == Destino.otroGimnasio ? 0 : 0.35) - (o.plantado ? 0.35 : 0);
  return o.dado2 < limpio ? Final.seVaBien : Final.seVaMal;
}

/// Lo que has prometido y hasta cuándo.
class Promesa {
  final Gesto que;
  final int hasta;

  /// El prestigio de tu promotora cuando lo dijiste.
  final int desde;
  const Promesa(this.que, this.hasta, this.desde);

  List<Object> toRow() => [que.name, hasta, desde];

  static Promesa? fromRow(Object? r) {
    if (r is! List || r.length < 3) return null;
    final Gesto? g = Gesto.values.where((x) => x.name == r[0]).firstOrNull;
    return g == null || r[1] is! num || r[2] is! num ? null : Promesa(g, (r[1] as num).toInt(), (r[2] as num).toInt());
  }
}

/// Dónde está ahora quien trabajó contigo.
class SitioNuevo {
  final String nombre;
  final Destino destino;
  final String sitio;

  /// A quién entrena (0: a nadie que se sepa) y desde qué mes.
  int peleador;
  final int desde;
  final Final fin;
  final Motivo motivo;
  final bool principal;

  /// Meses que estuvo contigo: lo que te conoce.
  final int juntos;

  /// La última pelea contra su peleador que ya se ha contado, y el último
  /// cinturón (para no repetirlo).
  String contada;
  bool campeon;

  /// Lo que ya ha pasado entre vosotros desde que se fue, y el mes de lo último.
  final Set<String> ecos;
  int ultimoEco;

  SitioNuevo({
    required this.nombre,
    required this.destino,
    required this.sitio,
    this.peleador = 0,
    required this.desde,
    required this.fin,
    required this.motivo,
    required this.principal,
    required this.juntos,
    this.contada = '',
    this.campeon = false,
    Set<String>? ecos,
    this.ultimoEco = 0,
  }) : ecos = ecos ?? {};

  List<Object> toRow() => [
        nombre, destino.name, sitio, peleador, desde, fin.name, motivo.name, principal, juntos, contada, campeon,
        [...ecos], ultimoEco, //
      ];

  static SitioNuevo? fromRow(Object? r) {
    if (r is! List || r.length < 11) return null;
    T? de<T extends Enum>(List<T> v, Object? x) => v.where((e) => e.name == x).firstOrNull;
    final Destino? d = de(Destino.values, r[1]);
    final Final? f = de(Final.values, r[5]);
    final Motivo? m = de(Motivo.values, r[6]);
    if (d == null || f == null || m == null) return null;
    return SitioNuevo(
      nombre: '${r[0]}',
      destino: d,
      sitio: '${r[2]}',
      peleador: (r[3] as num).toInt(),
      desde: (r[4] as num).toInt(),
      fin: f,
      motivo: m,
      principal: r[7] == true,
      juntos: (r[8] as num).toInt(),
      contada: '${r[9]}',
      campeon: r[10] == true,
      ecos: {if (r.length > 12 && r[11] is List) for (final e in r[11] as List) '$e'},
      ultimoEco: r.length > 12 && r[12] is num ? (r[12] as num).toInt() : 0,
    );
  }
}

/// Cuánto te conoce quien estuvo [juntos] meses contigo y se fue hace [hace]:
/// lo que ayuda a tu rival tenerle en la esquina.
double loQueTeConoce({required int juntos, required int hace}) =>
    0.03 * min(1, juntos / 24) * (1 - hace / 72).clamp(0.0, 1.0);

/// Cómo ha acabado, para enseñarlo hasta que lo leas.
class ComoAcabo {
  final String quien;
  final String papel;
  final bool principal;
  final Final fin;
  final Motivo motivo;
  final int cobraba, cobra;

  /// Lo que dice al dártelo, y lo que cambia (una frase por línea).
  final String frase;
  final List<String> cambia;

  /// Dónde pasa (para la foto y la primera línea).
  final int voz;
  const ComoAcabo({
    required this.quien,
    required this.papel,
    required this.principal,
    required this.fin,
    required this.motivo,
    required this.cobraba,
    required this.cobra,
    required this.frase,
    required this.cambia,
    required this.voz,
  });

  bool get seVa => fin == Final.seVaBien || fin == Final.seVaMal || fin == Final.traicion || fin == Final.leEchas;

  List<Object> toRow() =>
      [quien, papel, principal, fin.name, motivo.name, cobraba, cobra, frase, cambia, voz];

  static ComoAcabo? fromRow(Object? r) {
    if (r is! List || r.length < 10) return null;
    final Final? f = Final.values.where((x) => x.name == r[3]).firstOrNull;
    final Motivo? m = Motivo.values.where((x) => x.name == r[4]).firstOrNull;
    if (f == null || m == null) return null;
    return ComoAcabo(
      quien: '${r[0]}',
      papel: '${r[1]}',
      principal: r[2] == true,
      fin: f,
      motivo: m,
      cobraba: (r[5] as num).toInt(),
      cobra: (r[6] as num).toInt(),
      frase: '${r[7]}',
      cambia: [if (r[8] is List) for (final x in r[8] as List) '$x'],
      voz: (r[9] as num).toInt(),
    );
  }
}
