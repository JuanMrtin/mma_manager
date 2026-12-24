// Los tuyos: quien estaba antes de la primera pelea. Tus padres, un hermano o
// dos, el amigo de siempre, quien te abrió la puerta del primer gimnasio y, si
// los hay, tu pareja y tus hijos. No dan nivel ni dinero: están.
//
//   · Cada carrera tiene los suyos (nombres, edades, oficios y cuántos son).
//     Cómo es cada uno sale de su número y de su semilla (lib/caracter.dart).
//   · Cumplen años, enferman y algún día faltan. Lo cerca que estáis sube si
//     hay tiempo para ellos y baja si no.
//   · Tu manera de ser son tus decisiones: empieza en el medio y se mueve con
//     lo que haces ([TuGente.manera]).
//
// El reparto del mes, en lib/tu_tiempo.dart; cómo te ven, en
// lib/reputaciones.dart; en Manager, lib/tu_gente.dart. Sin interfaz
// (test/cercanos_test.dart).
import 'dart:math';

import 'cercanos_nombres.dart';
import 'caracter.dart';
import 'reputaciones.dart';
import 'tu_tiempo.dart';

enum Papel {
  madre('tu madre'), padre('tu padre'), hermano('tu hermano'), hermana('tu hermana'), amigo('tu amigo de siempre'),
  mentor('quien te enseñó a dar el primer puñetazo'), pareja('tu pareja'), hijo('tu hijo');

  const Papel(this.texto);
  final String texto;

  bool get padres => this == madre || this == padre;
  bool get hermanos => this == hermano || this == hermana;

  /// De casa: se llevan el tiempo de la familia.
  bool get familia => this != amigo && this != mentor;
}

/// A qué se dedica cada uno: nada que ver con las peleas.
enum Oficio {
  taxi('Conduce un taxi'), hospital('Trabaja en un hospital'), escuela('Da clases en un colegio'),
  obra('Trabaja en la obra'), tienda('Lleva una tienda pequeña'), taller('Tiene las manos de un taller'),
  oficina('Trabaja en una oficina'), cocina('Trabaja en una cocina'), reparto('Reparte paquetes'),
  jubilado('Ya no trabaja'), buscando('Busca trabajo'), estudia('Estudia'), gimnasio('Lleva un gimnasio de barrio'),
  casa('Lleva la casa');

  const Oficio(this.texto);
  final String texto;
}

class Cercano {
  final String clave;
  String nombre;
  final Papel papel;

  /// El año en que nació.
  final int nacio;
  Oficio oficio;

  /// Su suerte: con ella, dos partidas no tienen la misma madre.
  final int semilla;

  /// Lo cerca que estáis, de 0 a 100.
  int cerca;
  int salud;

  /// El mes en que faltó (0: está).
  int murio;

  /// Ya no es de los tuyos (una pareja que se acabó).
  bool ex;

  /// Lo que queda de lo que hicisteis: «trabaja contigo», «le echaste»...
  final Set<String> cosas;

  /// El mes de la última vez que fuiste a verle.
  int visita;

  Cercano({
    required this.clave,
    required this.nombre,
    required this.papel,
    required this.nacio,
    required this.oficio,
    required this.semilla,
    this.cerca = 65,
    this.salud = 90,
    this.murio = 0,
    this.ex = false,
    Set<String>? cosas,
    this.visita = 0,
  }) : cosas = cosas ?? {};

  bool get esta => murio == 0 && !ex;

  /// Su edad, o la que tenía.
  int edad(int ano) => (murio > 0 ? murio ~/ 12 : ano) - nacio;

  void acercar(int n) => cerca = (cerca + n).clamp(0, 100);

  List<Object> toRow() => [
        clave, nombre, papel.name, nacio, oficio.name, semilla, cerca, salud, murio, ex ? 1 : 0, visita, //
        cosas.toList(),
      ];

  static Cercano? fromRow(Object? r) {
    if (r is! List || r.length < 12) return null;
    final Papel? p = Papel.values.where((x) => x.name == r[2]).firstOrNull;
    if (p == null) return null;
    int n(int i) => (r[i] as num).toInt();
    return Cercano(
      clave: '${r[0]}',
      nombre: '${r[1]}',
      papel: p,
      nacio: n(3),
      oficio: Oficio.values.where((x) => x.name == r[4]).firstOrNull ?? Oficio.oficina,
      semilla: n(5),
      cerca: n(6),
      salud: n(7),
      murio: n(8),
      ex: n(9) == 1,
      visita: n(10),
      cosas: {for (final x in r[11] as List) '$x'},
    );
  }
}

/// Cómo estáis, en palabras: no se enseña la cifra.
String comoEstais(Cercano c) => c.murio > 0
    ? 'Ya no está'
    : c.ex
        ? 'Aquello se acabó'
        : c.cerca >= 80
            ? 'Uña y carne'
            : c.cerca >= 60
                ? 'Estáis bien'
                : c.cerca >= 40
                    ? 'Os veis menos de lo que deberíais'
                    : c.cerca >= 20
                        ? 'Os habéis distanciado'
                        : 'Casi no os habláis';

String comoEstaDeSalud(Cercano c) => c.salud >= 65
    ? ''
    : c.salud >= 40
        ? 'Últimamente se cansa'
        : 'Su salud preocupa a todos';

/// Los tuyos al empezar una carrera. [edad] es la tuya. No a todo el mundo le
/// viven los dos padres ni tiene hermanos.
List<Cercano> crearLosTuyos(Random r, {required String pais, required int ano, required int edad}) {
  final NombresDeCasa n = nombresDeCasa(pais);
  final List<String> ellas = [...n.ellas]..shuffle(r), ellos = [...n.ellos]..shuffle(r);
  final int nacido = ano - edad;
  final List<Cercano> l = [];
  void uno(String clave, Papel p, int nacio, List<Oficio> puede, int cerca) {
    final int suya = ano - nacio;
    l.add(Cercano(
      clave: 'cerca.$clave',
      nombre: (p == Papel.madre || p == Papel.hermana ? ellas : ellos).removeLast(),
      papel: p,
      nacio: nacio,
      oficio: suya >= 66 && p != Papel.mentor ? Oficio.jubilado : puede[r.nextInt(puede.length)],
      semilla: 1 + r.nextInt(1 << 30),
      cerca: (cerca + r.nextInt(25) - 12).clamp(20, 95),
      salud: (100 - max(0, suya - 45) * 1.1 - r.nextInt(14)).round().clamp(35, 99),
    ));
  }

  const trabajos = [
    Oficio.taxi, Oficio.hospital, Oficio.escuela, Oficio.obra, Oficio.tienda, Oficio.taller, Oficio.oficina, //
    Oficio.cocina, Oficio.reparto,
  ];
  // Uno de cada seis se crió solo con uno de los dos.
  final int falta = r.nextInt(12);
  if (falta != 0) uno('madre', Papel.madre, nacido - 21 - r.nextInt(16), trabajos, 76);
  if (falta != 1) uno('padre', Papel.padre, nacido - 23 - r.nextInt(18), trabajos, falta == 0 ? 78 : 66);
  final int hermanos = const [0, 1, 1, 1, 2, 2][r.nextInt(6)];
  for (int i = 0; i < hermanos; i++) {
    final Papel p = r.nextBool() ? Papel.hermano : Papel.hermana;
    final int suyo = min(ano - 16, nacido + (r.nextInt(13) - 6));
    uno('hermano$i', p, suyo, [...trabajos, Oficio.buscando, if (ano - suyo < 24) ...[Oficio.estudia, Oficio.estudia]], 68);
  }
  uno('amigo', Papel.amigo, min(ano - 17, nacido + r.nextInt(5) - 2), [...trabajos, Oficio.buscando], 72);
  uno('mentor', Papel.mentor, ano - 52 - r.nextInt(16), const [Oficio.gimnasio], 64);
  return l;
}

/// Lo que se guarda de todo esto.
class TuGente {
  final List<Cercano> todos;

  /// Lo que tus decisiones dicen de ti: cuánto se ha movido cada rasgo.
  final Map<Rasgo, int> manera;

  /// Lo que tus gestos han dejado en cada sitio donde se te mira
  /// (lib/reputaciones.dart). Se va enfriando.
  final Map<Mirada, int> gestos;

  /// Cómo repartes el mes (lib/tu_tiempo.dart).
  final Reparto reparto;

  /// Una promesa pendiente: qué, a quién, y el avance en que la hiciste.
  final Map<String, List<int>> promesas;

  /// Lo que persigues, si lo has elegido, y desde qué mes.
  Meta? meta;
  int metaDesde;

  /// Decisiones de este mes (el tope de avisos) y de cuál.
  int decisiones, mesDeDecisiones;

  TuGente({
    List<Cercano>? todos,
    Map<Rasgo, int>? manera,
    Map<Mirada, int>? gestos,
    Reparto? reparto,
    Map<String, List<int>>? promesas,
    this.meta,
    this.metaDesde = 0,
    this.decisiones = 0,
    this.mesDeDecisiones = 0,
  })  : todos = todos ?? [],
        manera = manera ?? {},
        gestos = gestos ?? {},
        reparto = reparto ?? Reparto(),
        promesas = promesas ?? {};

  Iterable<Cercano> get estan => todos.where((c) => c.esta);
  Cercano? porClave(String? clave) => todos.where((c) => c.clave == clave).firstOrNull;
  Cercano? deNombre(String nombre) => todos.where((c) => c.nombre == nombre).firstOrNull;
  Iterable<Cercano> de(bool Function(Papel) p) => estan.where((c) => p(c.papel));

  Map<String, dynamic> toJson() => {
        'todos': [for (final c in todos) c.toRow()],
        'manera': {for (final e in manera.entries) e.key.name: e.value},
        'gestos': {for (final e in gestos.entries) e.key.name: e.value},
        'reparto': reparto.toJson(),
        'promesas': promesas,
        if (meta != null) 'meta': [meta!.name, metaDesde],
        'dec': [decisiones, mesDeDecisiones],
      };

  static TuGente fromJson(Object? raw) {
    if (raw is! Map) return TuGente();
    Map<T, int> mapa<T extends Enum>(List<T> valores, Object? m) => {
          if (m is Map)
            for (final v in valores)
              if (m[v.name] case final num n) v: n.toInt(),
        };
    final Object? d = raw['dec'], p = raw['promesas'];
    return TuGente(
      todos: [
        if (raw['todos'] is List)
          for (final r in raw['todos'] as List) ?Cercano.fromRow(r),
      ],
      manera: mapa(Rasgo.values, raw['manera']),
      gestos: mapa(Mirada.values, raw['gestos']),
      reparto: Reparto.fromJson(raw['reparto']),
      promesas: {
        if (p is Map)
          for (final e in p.entries) '${e.key}': [for (final x in e.value as List) (x as num).toInt()],
      },
      meta: raw['meta'] is List ? Meta.values.where((x) => x.name == (raw['meta'] as List)[0]).firstOrNull : null,
      metaDesde: raw['meta'] is List ? ((raw['meta'] as List)[1] as num).toInt() : 0,
      decisiones: d is List && d.length > 1 ? (d[0] as num).toInt() : 0,
      mesDeDecisiones: d is List && d.length > 1 ? (d[1] as num).toInt() : 0,
    );
  }
}

/// Lo que cambia la salud de alguien en un mes. A partir de los sesenta, pesa.
int saludDelMes(int edad, Random r) {
  if (edad < 45) return r.nextInt(100) < 8 ? 1 : 0;
  final double p = ((edad - 45) * 0.9 + 3).clamp(3, 45).toDouble();
  if (r.nextDouble() * 100 >= p) return r.nextInt(100) < 10 ? 1 : 0;
  return -1 - (r.nextInt(100) < 6 ? 4 + r.nextInt(9) : 0);
}

/// Si sale adelante de un ingreso serio, con esta salud y a esta edad.
double riesgoDeNoSalir(int salud, int edad) => edad < 58 ? 0.04 : ((70 - salud) / 90 + (edad - 68) / 60).clamp(0.05, 0.7).toDouble();

/// Las etapas de una vida en la jaula. Cada uno pasa por ellas a su ritmo.
enum EtapaDeVida {
  empezando('Dando los primeros pasos', 'Todavía no vives de esto. Nadie te espera, y eso también es una ventaja.'),
  abriendoseCamino('Abriéndote camino', 'Ya cobras por pelear. Ahora hay que quedarse.'),
  consolidado('Con un nombre', 'La gente del oficio sabe quién eres. Cada pelea cuenta para algo.'),
  plenitud('En tu mejor momento', 'El cuerpo y la cabeza van a la vez. No suele durar tanto como parece.'),
  madurez('Con años de oficio', 'Lo que ya no da el cuerpo lo pones con lo que sabes.'),
  cuestaAbajo('Contra el reloj', 'Cada campamento cuesta más que el anterior. Toca elegir bien las que quedan.'),
  segundaCarrera('La segunda carrera', 'Ya no peleas, pero sigues dentro.'),
  legado('Lo que queda', 'Otros pelean ahora. Algunos, porque te vieron a ti.');

  const EtapaDeVida(this.titulo, this.texto);
  final String titulo, texto;
}

EtapaDeVida etapaDeVida({
  required int edad,
  required bool pelea,
  required bool profesional,
  required int peleas,
  required int prestigio,
  required int puesto,
  required int declive,
}) {
  if (!pelea) return edad >= 60 ? EtapaDeVida.legado : EtapaDeVida.segundaCarrera;
  if (!profesional || peleas < 3) return edad >= declive ? EtapaDeVida.madurez : EtapaDeVida.empezando;
  if (edad >= declive + 3) return EtapaDeVida.cuestaAbajo;
  if (edad >= declive) return EtapaDeVida.madurez;
  if (puesto <= 10 && prestigio >= 60) return EtapaDeVida.plenitud;
  return peleas >= 12 || prestigio >= 60 ? EtapaDeVida.consolidado : EtapaDeVida.abriendoseCamino;
}

/// Cómo se dice lo que haces una y otra vez. Primero, si tiras a más; luego, a
/// menos. Los que no salen de ti (el materialismo de otros) no están.
const Map<Rasgo, (String, String)> kTuManera = {
  Rasgo.lealtad: ('Cumples con los tuyos', 'Primero tú, luego los demás'),
  Rasgo.ambicion: ('La carrera va por delante de todo', 'Hay cosas que valen más que un cinturón'),
  Rasgo.generosidad: ('Das sin llevar la cuenta', 'Cuesta sacarte algo'),
  Rasgo.humildad: ('Sabes pedir perdón', 'Pedir perdón no es lo tuyo'),
  Rasgo.impulsividad: ('Contestas antes de pensar', 'Piensas antes de contestar'),
  Rasgo.prudencia: ('Miras dos veces antes de saltar', 'Te tiras sin mirar'),
  Rasgo.responsabilidad: ('Das la cara', 'Dejas que otros apaguen los fuegos'),
  Rasgo.profesionalidad: ('Vas de frente', 'Te saltas alguna línea si hace falta'),
};

/// Lo que se dice de ti hoy: lo que más se ha movido, si se ha movido bastante.
List<(Rasgo, String)> comoEres(Map<Rasgo, int> manera, {int cuantos = 3}) {
  final l = [for (final e in manera.entries) if (e.value.abs() >= 6 && kTuManera.containsKey(e.key)) e]
    ..sort((a, b) => b.value.abs().compareTo(a.value.abs()));
  return [for (final e in l.take(cuantos)) (e.key, e.value > 0 ? kTuManera[e.key]!.$1 : kTuManera[e.key]!.$2)];
}
