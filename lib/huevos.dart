// ============================================================================
// HUEVOS DE PASCUA
//
// El jugador (noviembre de 2026): "quiero poner algunos easter eggs; uno que me
// gustaría es que si te pones de apodo «The Great» salgas como generacional".
// Se le propusieron veintiuno y los quiso todos.
//
// Aquí está lo que los reconoce (apodos, nombre, gimnasio), lo que hacen al
// crear la carrera, las bromas del calendario y los logros secretos. Lo que
// pasa en la jaula, en la báscula y en el calendario se engancha en
// `manager.dart` y `fight_engine.dart`, siempre con el comentario "Huevo de
// Pascua" para encontrarlo. Ninguno se anuncia en la creación: se descubren.
//
// Sin datos de Flutter: los usan el motor, el Manager y los tests.
// ============================================================================
import 'dart:math';

import 'fighter.dart';

/// Los apodos con premio.
enum Apodo {
  /// Generacional seguro (el de Volkanovski). Ver `aplicarHuevosDeCreacion`.
  theGreat,

  /// Más pegada, y la prensa te compara con el otro Matador.
  matador,

  /// Carisma al máximo, muchos seguidores, poca disciplina y más polémica.
  notorious,

  /// Sales peor, pero con más techo; tras perder, la moral no baja de 50.
  rocky,

  /// Más barbilla y pegada, y los KO se cantan "fríos como el hielo".
  iceman,
}

String _limpio(String s) => s
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('["“”«»\']'), '')
    .replaceAll(RegExp(r'\s+'), ' ');

/// El apodo con premio que lleva [apodo], o null. No distingue mayúsculas ni
/// comillas, y acepta el apodo con y sin artículo.
Apodo? apodoEspecial(String apodo) => switch (_limpio(apodo)) {
      'the great' => Apodo.theGreat,
      'el matador' || 'matador' => Apodo.matador,
      'the notorious' || 'notorious' => Apodo.notorious,
      'rocky' => Apodo.rocky,
      'the iceman' || 'iceman' => Apodo.iceman,
      _ => null,
    };

/// Quien se llama Ansgar es de la casa en la Ansgar Fighting League.
bool esDeLaFamilia(String nombre) => _limpio(nombre).split(' ').contains('ansgar');

/// Un gimnasio propio llamado Cobra Kai.
bool esCobraKai(String? gimnasio) => gimnasio != null && _limpio(gimnasio) == 'cobra kai';

/// El lema que se ve en la ficha del gimnasio Cobra Kai.
const String kLemaCobraKai = 'Golpea primero.';

/// Lo que cambia al crear la carrera, después de `empezarCarrera`.
void aplicarHuevosDeCreacion(Fighter f) {
  int sube(int v, int d) => (v + d).clamp(1, 99);
  switch (apodoEspecial(f.nickname)) {
    case Apodo.matador:
      f.power = sube(f.power, 6);
    case Apodo.notorious:
      f.charisma = 99;
      // Llega ya con nombre: unos 20.000 seguidores, los de un profesional
      // conocido del circuito, no los de una estrella.
      f.socialMediaFollowers += 20000;
      f.discipline = max(20, f.discipline - 15);
    case Apodo.rocky:
      // Empieza por debajo de lo que ha repartido y llega más lejos.
      f.striking = sube(f.striking, -5);
      f.grappling = sube(f.grappling, -5);
      f.submissions = sube(f.submissions, -5);
      f.takedownDefense = sube(f.takedownDefense, -5);
      f.power = sube(f.power, -5);
      f.cardio = sube(f.cardio, -5);
      f.chin = sube(f.chin, -5);
      f.fightIq = sube(f.fightIq, -5);
      for (final k in f.subSkills.keys.toList()) {
        f.subSkills[k] = sube(f.subSkills[k] ?? 60, -5);
      }
      f.potentialCap = (f.potentialCap + 6).clamp(0, 97);
    case Apodo.iceman:
      f.chin = sube(f.chin, 6);
      f.power = sube(f.power, 3);
    case Apodo.theGreat:
      // Generacional de salida: más base, más talento y más techo.
      f.talent = 90;
      f.subirLaBase(6);
      f.potentialCap = (f.potentialCap + 6).clamp(0, 97);
    case null:
      break;
  }
}

// ── LA JAULA ────────────────────────────────────────────────────────────────

/// Un KO en estos segundos o menos es el de los 13 segundos.
const int kSegundosRelampago = 13;

/// Un final a partir de este segundo del último asalto es sobre la bocina.
const int kSegundoBocina = 296;

/// Escrito a la manera del reloj de la jaula: 13 → "0:13".
String reloj(int segundos) => '${segundos ~/ 60}:${(segundos % 60).toString().padLeft(2, '0')}';

// ── EL CALENDARIO ───────────────────────────────────────────────────────────

/// Las bromas del 1 de abril y del 28 de diciembre, el día de los Inocentes
/// en España. `{yo}` es el jugador.
const List<String> kInocentadas = [
  'La UFA anuncia que los asaltos pasarán a durar siete minutos «para que quepan más anuncios».',
  '{yo} deja las MMA para dedicarse al boxeo de canguros. Su equipo lo niega entre risas.',
  'Un estudio concluye que quien come turrón fuera de temporada pega un 40% más fuerte.',
  'La AFL celebrará su próxima velada en un ascensor: «un formato más íntimo».',
  'Hacienda confirma que los golpes recibidos desgravan a partir del tercer asalto.',
  'Los jueces podrán puntuar desde casa por videollamada a partir del mes que viene.',
  '{yo} pide que su próxima pelea se decida a piedra, papel o tijera.',
  'La comisión atlética prohíbe sudar en la báscula: «enturbia el pesaje».',
];

/// Las de quien vive de otro deporte: ni jaula, ni sus promotoras.
const List<String> kInocentadasDeOtroDeporte = [
  '{yo} lo deja todo para dedicarse al boxeo de canguros. Su equipo lo niega entre risas.',
  'Un estudio concluye que quien come turrón fuera de temporada rinde un 40% más.',
  'Los jueces podrán puntuar desde casa por videollamada a partir del mes que viene.',
  '{yo} pide que su próximo combate se decida a piedra, papel o tijera.',
  'La federación prohíbe sudar en la báscula: «enturbia el pesaje».',
  'El próximo campeonato se celebrará en un ascensor: «un formato más íntimo».',
];

/// Dos inocentadas distintas para hoy.
List<String> inocentadasDeHoy(String yo, Random rng, {bool deOtroDeporte = false}) {
  final lista = List<String>.from(deOtroDeporte ? kInocentadasDeOtroDeporte : kInocentadas)..shuffle(rng);
  return [for (final t in lista.take(2)) t.replaceAll('{yo}', yo)];
}

// ── LOS LOGROS SECRETOS ─────────────────────────────────────────────────────

/// Los logros que no se ven hasta que se consiguen: en la app de logros salen
/// como "???" mientras tanto.
const List<Map<String, dynamic>> kLogrosSecretos = [
  {'id': 'trece_segundos', 'name': '13 segundos', 'desc': 'Gana por KO en 13 segundos o menos.', 'icon': '⚡', 'secreto': true},
  {'id': 'bocina', 'name': 'Sobre la bocina', 'desc': 'Acaba la pelea en los últimos segundos del último asalto.', 'icon': '🔔', 'secreto': true},
  {'id': 'venganza', 'name': 'Venganza servida fría', 'desc': 'Noquea a quien te había ganado.', 'icon': '🧊', 'secreto': true},
  {'id': 'invicto_10', 'name': '10-0', 'desc': 'Diez victorias profesionales sin una sola derrota.', 'icon': '🛡️', 'secreto': true},
  {'id': 'invicto_20', 'name': '20-0', 'desc': 'Veinte victorias profesionales sin una sola derrota.', 'icon': '💎', 'secreto': true},
  {'id': 'al_gramo', 'name': 'Al gramo', 'desc': 'Da el peso clavado, sin un gramo de margen.', 'icon': '⚖️', 'secreto': true},
  {'id': 'panadero', 'name': 'El Panadero', 'desc': 'Falla el peso tres veces en tu carrera.', 'icon': '🥖', 'secreto': true},
  {'id': 'cumple', 'name': 'Feliz cumpleaños', 'desc': 'Gana una pelea la semana de tu cumpleaños.', 'icon': '🎂', 'secreto': true},
  {'id': 'triple_corona', 'name': 'Triple corona', 'desc': 'Campeón de la AFL, de WOW y de la UFA.', 'icon': '👑', 'secreto': true},
  {'id': 'montaje', 'name': 'Montaje de entrenamiento', 'desc': 'Cinco derrotas seguidas, y te levantas a las cinco a correr.', 'icon': '🎺', 'secreto': true},
  {'id': 'rey_calle', 'name': 'Dueño de la calle', 'desc': 'Gana el K.O.T.S. dos veces.', 'icon': '🔥', 'secreto': true},
  {'id': 'despedida', 'name': 'Con el cinturón puesto', 'desc': 'Retírate campeón pasados los 40.', 'icon': '🌅', 'secreto': true},
  {'id': 'vestuario', 'name': 'Curioso', 'desc': 'Encuentra el vestuario escondido en el móvil.', 'icon': '🔍', 'secreto': true},
  {'id': 'medico', 'name': 'Yo veo perfectamente', 'desc': 'Insiste al médico con un corte feo y gana la pelea.', 'icon': '🩹', 'secreto': true},
  {'id': 'trotamundos', 'name': 'Trotamundos', 'desc': 'Compite en diez ciudades distintas.', 'icon': '🌍', 'secreto': true},
  {'id': 'maratoniano', 'name': 'Piernas de maratón', 'desc': 'Suma 2.000 kilómetros corridos.', 'icon': '🏃', 'secreto': true},
  {'id': 'martillo', 'name': 'Martillo pilón', 'desc': 'Lanza 3.000 golpes en peleas profesionales.', 'icon': '🔨', 'secreto': true},
  {'id': 'casi_vives', 'name': 'Casi vives ahí', 'desc': 'Pasa tres horas de pelea dentro de la jaula.', 'icon': '⏱️', 'secreto': true},
  {'id': 'paciencia', 'name': 'Paciencia de santo', 'desc': 'Cierra una rehabilitación sin apretar ni una vez.', 'icon': '🧘', 'secreto': true},
  {'id': 'mejor_amigo', 'name': 'Mejor amigo', 'desc': 'Saca a pasear a tu perro doce veces.', 'icon': '🐶', 'secreto': true},
  {'id': 'desconectar', 'name': 'Desconectar del todo', 'desc': 'Vete de viaje grande de vacaciones.', 'icon': '🏝️', 'secreto': true},
  {'id': 'creador', 'name': 'Creador de contenido', 'desc': 'Junta 10.000 suscriptores en tu canal.', 'icon': '🎬', 'secreto': true},
  {'id': 'viral', 'name': 'Viral', 'desc': 'Un vídeo tuyo llega a medio millón de visitas.', 'icon': '📈', 'secreto': true},
];

/// Los secretos que valen viviendo de cualquier deporte.
const Set<String> kSecretosDeCualquierDeporte = {
  'vestuario', 'trotamundos', 'paciencia', 'mejor_amigo', 'desconectar', 'creador', 'viral',
};

/// Las cifras de los secretos que se cuentan.
const int kCiudadesDeTrotamundos = 10,
    kKmDeMaraton = 2000,
    kGolpesDeMartillo = 3000,
    kSegundosDeCasiVivir = 3 * 3600,
    kPaseosDeMejorAmigo = 12,
    kSuscriptoresDeCreador = 10000,
    kVisitasDeViral = 500000;

/// Los meses, para escribir el cumpleaños.
const List<String> kMeses = [
  'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
  'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
];
