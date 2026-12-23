// Tu tiempo: las tardes que te quedan libres al mes, y a qué las dedicas. No se
// puede con todo: lo que va a las cámaras no va a casa, y al revés.
//
// Se reparte una vez y vale hasta que lo cambies; no hay que tocarlo cada mes.
// Si no quieres llevarlo, lo lleva otro, y cada uno barre para su lado. El
// reparto de siempre no cambia nada: es como estaba el juego.
//
// Sin interfaz (test/cercanos_test.dart).
import 'dart:math';

enum Tarde {
  familia('Familia', 'Los tuyos se acuerdan de quien aparece.'),
  amigos('Amigos', 'Los de antes de que nadie supiera tu nombre.'),
  medios('Cámaras y marcas', 'Más gente te conoce. A cambio, estás menos en todo lo demás.'),
  estudio('Vídeo y pizarra', 'Ver peleas con un cuaderno. Tarda en notarse.'),
  descanso('No hacer nada', 'El cuerpo lo agradece y la cabeza también.');

  const Tarde(this.titulo, this.texto);
  final String titulo, texto;
}

/// Lo de siempre: con esto no sube ni baja nada.
const Map<Tarde, int> kRepartoDeSiempre = {
  Tarde.familia: 3, Tarde.amigos: 1, Tarde.medios: 2, Tarde.estudio: 1, Tarde.descanso: 2, //
};

/// Las tardes de un mes sin nada más.
const int kTardesAlMes = 14;

enum QuienLoLleva {
  tu('Lo llevas tú', 'Decides cada tarde.'),
  representante('Tu representante', 'Buscará cámaras. Vive de un porcentaje.'),
  casa('En casa', 'Los tuyos, primero. Las marcas esperarán.');

  const QuienLoLleva(this.titulo, this.texto);
  final String titulo, texto;
}

/// Lo que ya está cogido antes de que elijas.
class Cogidas {
  final int campamento, marcas, hijos, negocios, deportes;

  /// Las que ganas por no ir en autobús (lib/economia.dart).
  final int coche;
  const Cogidas({this.campamento = 0, this.marcas = 0, this.hijos = 0, this.negocios = 0, this.coche = 0, this.deportes = 0});

  int get total => min(kTardesAlMes - 5, campamento + marcas + hijos + negocios + deportes);
  int get libres => kTardesAlMes - total + coche;
}

/// Las tardes que se lleva ir a ver a alguien.
const int kTardesPorVisita = 2;

class Reparto {
  final Map<Tarde, int> _v;
  QuienLoLleva lleva;

  /// Visitas y recados de este mes, y de qué mes son.
  int gastadas, mes;

  /// Tardes de estudio que llevas acumuladas.
  int estudiadas;

  Reparto({Map<Tarde, int>? v, this.lleva = QuienLoLleva.tu, this.gastadas = 0, this.mes = 0, this.estudiadas = 0})
      : _v = {...kRepartoDeSiempre, ...?v};

  bool get deSiempre => lleva == QuienLoLleva.tu && Tarde.values.every((t) => _v[t] == kRepartoDeSiempre[t]);

  int pedidas(Tarde t) => _v[t] ?? 0;
  void poner(Tarde t, int n) => _v[t] = n.clamp(0, 9);

  /// Cuántas se pueden repartir con [libres]: siempre queda suelta la de ir a
  /// ver a alguien, también en pleno campamento.
  static int tope(int libres) => max(0, libres - kTardesPorVisita);

  /// Lo que de verdad cabe este mes en [libres] tardes: si no llega, tú
  /// recortas de donde más hay, y quien te lo lleva, de lo que menos le importa.
  Map<Tarde, int> repartido(int libres) {
    final Map<Tarde, int> r = switch (lleva) {
      QuienLoLleva.tu => {..._v},
      QuienLoLleva.representante => {
          Tarde.familia: 2, Tarde.amigos: 0, Tarde.medios: 5, Tarde.estudio: 1, Tarde.descanso: 1, //
        },
      QuienLoLleva.casa => {
          Tarde.familia: 5, Tarde.amigos: 1, Tarde.medios: 0, Tarde.estudio: 1, Tarde.descanso: 2, //
        },
    };
    int sobran = r.values.fold(0, (a, b) => a + b) - tope(libres);
    while (sobran > 0) {
      final Tarde t = switch (lleva) {
        QuienLoLleva.tu => r.entries.reduce((a, b) => b.value > a.value ? b : a).key,
        QuienLoLleva.representante => _loPrimeroQueSale(r, const [Tarde.descanso, Tarde.estudio, Tarde.amigos, Tarde.familia, Tarde.medios]),
        QuienLoLleva.casa => _loPrimeroQueSale(r, const [Tarde.medios, Tarde.estudio, Tarde.descanso, Tarde.amigos, Tarde.familia]),
      };
      r[t] = r[t]! - 1;
      sobran--;
    }
    return r;
  }

  static Tarde _loPrimeroQueSale(Map<Tarde, int> r, List<Tarde> orden) => orden.firstWhere((t) => r[t]! > 0);

  /// Una tarde más para [t]. Si el mes está lleno, sale de donde más hay.
  void mas(Tarde t, int libres) {
    final Map<Tarde, int> r = repartido(libres);
    if (r.values.fold(0, (a, b) => a + b) >= tope(libres)) {
      final otras = r.entries.where((e) => e.key != t && e.value > 0);
      if (otras.isEmpty) return;
      final Tarde de = otras.reduce((a, b) => b.value > a.value ? b : a).key;
      r[de] = r[de]! - 1;
    }
    r[t] = r[t]! + 1;
    _v.addAll(r);
  }

  void menos(Tarde t, int libres) {
    final Map<Tarde, int> r = repartido(libres);
    r[t] = max(0, r[t]! - 1);
    _v.addAll(r);
  }

  /// Las que quedan sueltas para ir a ver a alguien.
  int sueltas(int libres, int mesDeHoy) =>
      max(0, libres - repartido(libres).values.fold<int>(0, (a, b) => a + b) - (mes == mesDeHoy ? gastadas : 0));

  void gastar(int n, int mesDeHoy) {
    if (mes != mesDeHoy) {
      mes = mesDeHoy;
      gastadas = 0;
    }
    gastadas += n;
  }

  Map<String, dynamic> toJson() => {
        'v': {for (final e in _v.entries) e.key.name: e.value},
        'l': lleva.name,
        'g': [gastadas, mes, estudiadas],
      };

  static Reparto fromJson(Object? raw) {
    if (raw is! Map) return Reparto();
    final Object? v = raw['v'], g = raw['g'];
    int n(int i) => g is List && g.length > i ? (g[i] as num).toInt() : 0;
    return Reparto(
      v: {
        if (v is Map)
          for (final t in Tarde.values)
            if (v[t.name] case final num x) t: x.toInt().clamp(0, 9),
      },
      lleva: QuienLoLleva.values.where((x) => x.name == raw['l']).firstOrNull ?? QuienLoLleva.tu,
      gastadas: n(0),
      mes: n(1),
      estudiadas: n(2),
    );
  }
}

/// A dónde tira lo cerca que estás de alguien con [tardes] al mes para los suyos.
int cercaniaQueToca(Tarde t, int tardes) => switch (t) {
      Tarde.familia => (30 + tardes * 12).clamp(20, 95),
      Tarde.amigos => (42 + tardes * 18).clamp(20, 95),
      _ => 60,
    };
