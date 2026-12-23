// Los gimnasios, esquinas, técnicos y agentes del juego, por su clave. Hasta la
// versión 9 la partida guardaba en qué puesto de la lista estaba cada uno: con
// insertar un gimnasio, quien tenía uno pasaba a entrenar en otro.
//
// Una clave no cambia nunca: se puede renombrar, mover o añadir lo que sea a
// las listas. Sin interfaz (test/identidad_test.dart).
import 'agent.dart';
import 'fighter.dart';
import 'gym.dart';
import 'shop.dart';

/// El orden que tenían las listas en la versión 9: solo para leer partidas de
/// entonces. No se toca aunque cambien las listas.
const List<String> kGimnasiosV9 = [
  'gimnasio.barrio', 'gimnasio.rincon', 'gimnasio.zen', 'gimnasio.iberia', 'gimnasio.tiger', 'gimnasio.guardia',
  'gimnasio.sanda', 'gimnasio.coloso', 'gimnasio.atlantic', 'gimnasio.masters', 'gimnasio.northstar', 'gimnasio.akc',
  'gimnasio.desert', 'gimnasio.apex',
];
const List<String> kEsquinasV9 = ['esquina.hermano', 'esquina.cutman', 'esquina.elite', 'esquina.legendaria'];
const List<String> kPersonalV9 = ['personal.ninguno', 'personal.mendoza', 'personal.kimura', 'personal.antonov'];

String? _deV9(List<String> orden, Object? i) => i is int && i >= 0 && i < orden.length ? orden[i] : null;

/// El gimnasio guardado: por su clave o, en las de antes, por su puesto. Null
/// si no tenía o ya no existe.
Gym? gimnasioGuardado(Object? clave, Object? puestoV9) {
  final Object? c = clave ?? _deV9(kGimnasiosV9, puestoV9);
  return c == kEscuelaDeLasMontanas.clave ? kEscuelaDeLasMontanas : availableGyms.where((g) => g.clave == c).firstOrNull;
}

Cornerman esquinaGuardada(Object? clave, Object? puestoV9) {
  final Object? c = clave ?? _deV9(kEsquinasV9, puestoV9);
  return availableCorners.where((x) => x.clave == c).firstOrNull ?? availableCorners.first;
}

GymStaff personalGuardado(Object? clave, Object? puestoV9) {
  final Object? c = clave ?? _deV9(kPersonalV9, puestoV9);
  return availableStaff.where((x) => x.clave == c).firstOrNull ?? availableStaff.first;
}

/// Un técnico o un agente, por su clave o por su nombre (las de antes).
Coach? tecnicoGuardado(Object? x) => availableCoaches.where((c) => c.clave == x || c.name == x).firstOrNull;
Agent? agenteGuardado(Object? x) => availableAgents.where((a) => a.clave == x || a.name == x).firstOrNull;

final Map<String, String> _claves = {
  for (final x in availableStaff) x.name: x.clave,
  for (final x in availableCorners) x.name: x.clave,
  for (final x in availableCoaches) x.name: x.clave,
  for (final x in availableAgents) x.name: x.clave,
};
final Map<String, String> _nombres = {for (final e in _claves.entries) e.value: e.key};

/// La clave de alguien de tu equipo por su nombre, y al revés. Quien no es del
/// catálogo (un peleador que ahora te ayuda) se queda como está.
String claveDelNombre(String nombre) => _claves[nombre] ?? nombre;
String nombreDeLaClave(String clave) => _nombres[clave] ?? clave;
