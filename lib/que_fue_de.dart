// Qué fue de cada uno: la gente que pasó por tu carrera y dónde está hoy. Si
// lleva un gimnasio, una oficina o sigue peleando, lo dice la partida; si se
// apartó, la vida que tiene sale de cómo es (siempre la misma para la misma
// persona) y puede cambiar con los años.
//
// También las fechas: lo que hiciste tal mes como este, hace cinco o diez años.
// Sin interfaz (test/reportajes_test.dart).
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'fighter.dart';
import 'gimnasios_de_la_partida.dart';
import 'historia_de_la_partida.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'realismo_config.dart';
import 'tecnico.dart';
import 'tu_gente.dart';
import 'world_sim.dart' show ligaDeEtiqueta;

/// A lo que se dedica quien se aparta.
enum VidaDeDespues {
  descansa, comenta, ninos, taller, panaderia, camion, bomberos, obra, fisio, juez, vive, campo, libro, seleccion, tienda, estudia,
}

const Map<VidaDeDespues, String> kVidaDeDespues = {
  VidaDeDespues.descansa: 'Dice que no quiere ver unos guantes en un año.',
  VidaDeDespues.comenta: 'Comenta veladas en la tele de su país.',
  VidaDeDespues.ninos: 'Enseña lucha a los pequeños en un polideportivo.',
  VidaDeDespues.taller: 'Tiene un taller de coches con su hermano.',
  VidaDeDespues.panaderia: 'Abrió una panadería. Se levanta a la hora a la que antes corría.',
  VidaDeDespues.camion: 'Conduce un camión. Dice que le gusta el silencio.',
  VidaDeDespues.bomberos: 'Es bombero. Aprobó a la segunda.',
  VidaDeDespues.obra: 'Trabaja en la construcción, con las manos como las tiene.',
  VidaDeDespues.fisio: 'Es fisioterapeuta. Se sabe las lesiones de memoria.',
  VidaDeDespues.juez: 'Es juez de peleas. Ahora le protestan a él.',
  VidaDeDespues.vive: 'Vive de lo que ganó y casi no sale en ninguna foto.',
  VidaDeDespues.campo: 'Se fue a vivir al campo. Tiene caballos y mala cobertura.',
  VidaDeDespues.libro: 'Escribió un libro. Cuenta cosas que nadie le había preguntado.',
  VidaDeDespues.seleccion: 'Entrena a la selección juvenil de su país.',
  VidaDeDespues.tienda: 'Vende material deportivo en su ciudad.',
  VidaDeDespues.estudia: 'Volvió a estudiar. Es el mayor de la clase.',
};

/// La vida que le pega a alguien así, [anos] después de dejarlo.
VidaDeDespues vidaDeDespues(int id, Personalidad p, int anos, {bool campeon = false}) {
  if (anos < 1) return VidaDeDespues.descansa;
  double w(Rasgo r) => 0.3 + p[r] / 50;
  final Map<VidaDeDespues, double> l = {
    VidaDeDespues.comenta: w(Rasgo.sociabilidad) * w(Rasgo.reconocimiento) * (campeon ? 2.4 : 0.7),
    VidaDeDespues.ninos: w(Rasgo.generosidad) * w(Rasgo.paciencia),
    VidaDeDespues.taller: w(Rasgo.lealtad),
    VidaDeDespues.panaderia: w(Rasgo.disciplina) * 0.8,
    VidaDeDespues.camion: 2.4 - w(Rasgo.sociabilidad),
    VidaDeDespues.bomberos: w(Rasgo.responsabilidad) * 0.8,
    VidaDeDespues.obra: campeon ? 0.2 : 1.4,
    VidaDeDespues.fisio: w(Rasgo.perseverancia) * 0.7,
    VidaDeDespues.juez: w(Rasgo.profesionalidad) * 0.6,
    VidaDeDespues.vive: campeon ? w(Rasgo.prudencia) * 1.4 : 0.1,
    VidaDeDespues.campo: w(Rasgo.paciencia) * 0.7,
    VidaDeDespues.libro: w(Rasgo.ego) * (campeon ? 0.9 : 0.3),
    VidaDeDespues.seleccion: w(Rasgo.cooperacion) * (campeon ? 1.2 : 0.4),
    VidaDeDespues.tienda: w(Rasgo.materialismo) * 0.7,
    VidaDeDespues.estudia: w(Rasgo.adaptabilidad) * 0.7,
  };
  VidaDeDespues una(int asunto) {
    double t = suerteFija(id, asunto) * l.values.fold(0.0, (a, b) => a + max(0.05, b));
    for (final e in l.entries) {
      t -= max(0.05, e.value);
      if (t < 0) return e.key;
    }
    return VidaDeDespues.taller;
  }

  // A los ocho años, quien se cansa pronto ya está en otra cosa.
  return anos >= 8 && p[Rasgo.paciencia] < 50 ? una(9107) : una(9103);
}

class QueFue {
  final int id;

  /// Dónde está hoy, y lo que tuvo contigo (vacío si no hay nada que contar).
  final String que, contigo;
  final bool pelea;
  const QueFue(this.id, this.que, {this.contigo = '', this.pelea = false});
}

extension QueFueDeCadaUno on Manager {
  /// Dónde está hoy [id], o null si no se sabe nada.
  QueFue? queFueDe(int id) {
    if (id <= 0 || id == tuId) return null;
    final String contigo = _loVuestro(id);
    QueFue x(String que, {bool pelea = false}) => QueFue(id, que, contigo: contigo, pelea: pelea);
    final Fighter? f = persona(id);
    if (f != null) {
      final League? l = availableLeagues.where((l) => l.acronym == ligaDeEtiqueta(f.leagueTag)).firstOrNull;
      if (l == null) return x('Sigue peleando, sin promotora fija.', pelea: true);
      return x(
          f.rank == 0
              ? 'Es el campeón de ${l.siglas}.'
              : f.rank <= 15
                  ? 'Sigue peleando. Es el número ${f.rank} de ${l.siglas}.'
                  : 'Sigue peleando en ${l.siglas}, lejos de los puestos de arriba.',
          pelea: true);
    }
    final String nombre = nombreDeId(id);
    if (nombre.isEmpty) return null;
    if (tecnicos.porNombre(nombre) case final Tecnico t) {
      final String? clave = tecnicos.enGimnasio.entries.where((e) => e.value == t.clave).firstOrNull?.key;
      final g = gimnasiosDelMundo.casas[clave];
      if (g != null && g.abierto) return x(g.nombreDelDueno == nombre ? 'Lleva su propio gimnasio: ${g.nombre}.' : 'Entrena a otros en ${g.nombre}.');
    }
    for (final g in gimnasiosDelMundo.casas.values) {
      if (g.nombreDelDueno == nombre && g.abierto) return x('Lleva su propio gimnasio: ${g.nombre}.');
      if (g.fundador == nombre && !g.abierto) return x('Abrió un gimnasio y tuvo que cerrarlo en ${g.cerrado ~/ 12}.');
    }
    if (representantes.oficinas.values.any((o) => o.nombre == nombre)) return x('Cambió los guantes por el teléfono: representa a otros.');
    final Ficha? s = archivo.fichas[id];
    if (s == null || s.fin == 0) return null;
    final bool campeon = reinadosDelMundo.any((r) => r.quien == id);
    return x(kVidaDeDespues[vidaDeDespues(id, personalidad(id), mesDeHoy ~/ 12 - s.fin, campeon: campeon)]!);
  }

  String _loVuestro(int id) {
    final Hecho? h = archivo.entre(tuId, id).where((h) => contarlo(h, id).isNotEmpty).lastOrNull;
    return h == null ? '' : contarlo(h, id);
  }

  /// La gente que pasó por tu carrera, de quien más te marcó a quien menos.
  List<QueFue> get losQuePasaron {
    final Map<int, int> peso = {};
    for (final h in archivo.de(tuId)) {
      for (final id in h.quien) {
        if (id != tuId) peso[id] = (peso[id] ?? 0) + h.importancia * (h.tipo == TipoDeHecho.pelea ? 2 : 1);
      }
    }
    final l = peso.keys.toList()..sort((a, b) => peso[b]!.compareTo(peso[a]!));
    final List<QueFue> r = [];
    for (final id in l.take(120)) {
      if (casa.todos.any((c) => c.clave == personas.claveDelCatalogo(id))) continue;
      if (queFueDe(id) case final QueFue q) r.add(q);
      if (r.length >= 40) break;
    }
    return r;
  }

  /// De vez en cuando te llega algo de alguien de entonces, o de una fecha.
  void mesDeLosRecuerdos() {
    if (!opciones.realismo.activo(Sistema.cronologia)) return;
    final Random r = Random((mesDeHoy * 7907) ^ archivo.siguiente ^ 5);
    final String fecha = talMesComoEste();
    if (fecha.isNotEmpty) {
      alBuzon('Hemeroteca', fecha, tipo: 'prensa');
      return;
    }
    if (r.nextInt(100) >= 7) return;
    final l = [
      for (final q in losQuePasaron)
        if (!q.pelea && (archivo.fichas[q.id]?.fin ?? 9999) < year) q,
    ];
    if (l.isEmpty) return;
    final QueFue q = l[r.nextInt(l.length)];
    alBuzon(nombreDeId(q.id), '¿Te acuerdas de ${nombreDeId(q.id)}?\n${q.que}', tipo: 'gente');
  }

  /// Lo grande que hiciste este mismo mes hace cinco años, o diez... Vacío si
  /// no toca nada.
  String talMesComoEste() {
    for (final h in archivo.de(tuId).reversed) {
      final int hace = mesDeHoy - h.cuando;
      if (hace < 60 || hace % 60 != 0) continue;
      final int n = hace ~/ 12;
      final String otro = nombreDeId(h.quien.where((q) => q != tuId).firstOrNull ?? 0);
      final bool tuyo = h.quien.firstOrNull == tuId;
      switch (h.tipo) {
        case TipoDeHecho.titulo when tuyo && otro.isNotEmpty:
          return 'Este mes hace $n años que le quitaste el cinturón a $otro.';
        case TipoDeHecho.titulo when tuyo:
          return 'Este mes hace $n años de tu cinturón de ${siglasDeOrg(h.org)}.';
        case TipoDeHecho.titulo when otro.isNotEmpty:
          return 'Este mes hace $n años que $otro te quitó el cinturón. Alguien ha vuelto a colgar el vídeo.';
        case TipoDeHecho.retirada when tuyo:
          return 'Este mes hace $n años que lo dejaste.';
        case TipoDeHecho.honor when tuyo && h.datos['que'] == 'honor':
          return h.datos['no'] == 1 ? 'Este mes hace $n años que dijiste que no a una medalla.' : 'Este mes hace $n años de un reconocimiento: ${h.datos['t']}.';
        case TipoDeHecho.honor when tuyo:
          return 'Este mes hace $n años que entraste en los Eternos.';
        default:
          break;
      }
    }
    return '';
  }
}
