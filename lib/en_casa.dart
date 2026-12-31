// El perro de casa y las vacaciones: lo de Mi vida que no es gente. Sin sorteo.
import 'consecuencias.dart';
import 'fuera_de_casa.dart';
import 'huevos.dart';
import 'manager.dart';
import 'tu_gente.dart';

/// Los nombres que se le pueden poner.
const List<String> kNombresDePerro = ['Rocky', 'Luna', 'Coco', 'Toby', 'Nala', 'Thor', 'Kira', 'Max'];

/// Lo que cuesta traerlo a casa (vacunas, cama, collar).
const int kCosteDelPerro = 300;

class Perro {
  final String nombre;

  /// El color del pelo (0-2).
  final int color;

  /// Mes en que llegó y último mes en que lo sacaste.
  final int llegada;
  int paseo;

  Perro({required this.nombre, required this.color, required this.llegada, this.paseo = -999, this.paseos = 0});

  /// Las veces que le has sacado.
  int paseos;

  /// Llega de cachorro.
  int anos(int mes) => (mes - llegada) ~/ 12;

  /// Lo que vive, según quién es.
  int get vive => 12 + nombre.length % 3;

  Map<String, dynamic> toJson() => {'n': nombre, 'c': color, 'l': llegada, 'p': paseo, 'v': paseos};

  static Perro? fromJson(Object? d) {
    if (d is! Map || d['n'] is! String) return null;
    return Perro(
      nombre: d['n'] as String,
      color: (d['c'] as int? ?? 0).clamp(0, 2),
      llegada: d['l'] as int? ?? 0,
      paseo: d['p'] as int? ?? -999,
      paseos: d['v'] as int? ?? 0,
    );
  }
}

enum Vacaciones { escapada, playa, viaje }

class DatosDeVacaciones {
  final String nombre;
  final int avances, coste, moral, tension;

  /// Lo que se llega peor después: porcentaje y meses.
  final int porCiento, meses;
  const DatosDeVacaciones(this.nombre, this.avances, this.coste, this.moral, this.tension, this.porCiento, this.meses);
}

const Map<Vacaciones, DatosDeVacaciones> kVacaciones = {
  Vacaciones.escapada: DatosDeVacaciones('Escapada', 3, 1500, 6, 8, 0, 0),
  Vacaciones.playa: DatosDeVacaciones('Playa', 7, 6000, 10, 15, 1, 1),
  Vacaciones.viaje: DatosDeVacaciones('Viaje largo', 12, 20000, 14, 25, 2, 2),
};

const int kMesesEntreVacaciones = 6;

extension EnCasa on Manager {
  String adoptarPerro(int cual) {
    if (perro != null) return '';
    if (money < kCosteDelPerro) return 'No te llega.';
    apuntar('Casa', -kCosteDelPerro);
    perro = Perro(nombre: kNombresDePerro[cual % kNombresDePerro.length], color: cual % 3, llegada: mesDeHoy);
    currentFighter.morale = (currentFighter.morale + 3).clamp(0, 100);
    return '${perro!.nombre} ya está en casa.';
  }

  bool get puedesPasearlo => perro != null && perro!.paseo != mesDeHoy;

  String pasearPerro() {
    if (!puedesPasearlo) return '';
    perro!.paseo = mesDeHoy;
    if (++perro!.paseos >= kPaseosDeMejorAmigo) secretoConseguido('mejor_amigo');
    fatigue = (fatigue - 3).clamp(0.0, 100.0);
    currentFighter.morale = (currentFighter.morale + 2).clamp(0, 100);
    return 'Un paseo largo con ${perro!.nombre}. Vuelves con la cabeza despejada.';
  }

  /// Cada mes: está en casa, y los años pasan para él también.
  void mesDelPerro() {
    final Perro? p = perro;
    if (p == null) return;
    if (p.anos(mesDeHoy) >= p.vive) {
      perro = null;
      currentFighter.morale = (currentFighter.morale - 6).clamp(0, 100);
      alBuzon('Casa', '${p.nombre} ha muerto de viejo, a los ${p.vive} años. La casa está muy callada.');
      return;
    }
    currentFighter.morale = (currentFighter.morale + 1).clamp(0, 100);
  }

  /// Por qué no puedes irte ahora de vacaciones, o null.
  String? get porQueNoHayVacaciones {
    if (isRetired || entrenando) return 'Las vacaciones son para quien pelea.';
    if (scheduledFight != null) return 'Con una pelea firmada, no.';
    if (injuredWeeks > 0) return 'De baja no te vas a ningún sitio.';
    if (fuera != null) return 'Estás en las montañas.';
    if (mesDeHoy - ultimasVacaciones < kMesesEntreVacaciones) return 'Ya has tenido vacaciones hace poco.';
    return null;
  }

  /// Te vas: pasan los días descansando; se para si llega algo que decidir.
  String irseDeVacaciones(Vacaciones v) {
    final DatosDeVacaciones d = kVacaciones[v]!;
    if (porQueNoHayVacaciones != null) return '';
    if (money < d.coste) return 'No te llega.';
    apuntar('Vacaciones', -d.coste);
    ultimasVacaciones = mesDeHoy;
    if (v == Vacaciones.viaje) secretoConseguido('desconectar');
    final int antes = currentAbsWeek;
    for (int i = 0; i < d.avances; i++) {
      descansarLesionado();
      if (pendingEvent != null || algoDeHoy != null || currentOffer != null || currentLeagueOffer != null || isRetired) {
        break;
      }
    }
    final int dias = (currentAbsWeek - antes) * 2;
    fatigue = 0;
    currentFighter.morale = (currentFighter.morale + d.moral).clamp(0, 100);
    if (vida.conPareja) vida.tension = (vida.tension - d.tension).clamp(0, 100);
    final String forma = d.porCiento > 0 ? ' ${pelearPeor(d.porCiento, d.meses, 'Vacaciones')}' : '';
    return 'Vuelves de vacaciones tras $dias días, descansado y con la cabeza limpia.$forma';
  }
}
