// Los días de quien vive de un deporte que no es la jaula: lo que pasa sin tener
// que decidir nada. Los de la jaula, en lib/random_events.dart. Pasa lo que dice.
import 'dart:math';

import 'deportes_de_la_partida.dart';
import 'disciplinas.dart';
import 'manager.dart';
import 'random_events.dart' show Efecto;
import 'universo.dart';
import 'vivir_del_deporte.dart';

typedef _Momento = String? Function(Manager m, Deporte d);

Efecto _e(Manager m) => Efecto(m);

bool _de(Deporte d, List<Deporte> l) => l.contains(d);
const _kimono = [Deporte.judo, Deporte.jiujitsu, Deporte.sambo, Deporte.combatSambo];
const _lucha = [Deporte.libre, Deporte.greco, Deporte.universitaria];
const _punos = [Deporte.boxeo, Deporte.boxeoAmateur, Deporte.sinGuantes];
const _piernas = [Deporte.kickboxing, Deporte.muayThai, Deporte.muayAmateur, Deporte.fullContact, Deporte.lethwei, Deporte.sanda, Deporte.taekwondo, Deporte.karate, Deporte.callejera];

final List<_Momento> _momentos = [
  // ── De todos ────────────────────────────────────────────────────────────
  (m, d) => _e(m).fatiga(5).nota('Doble sesión. Cenas de pie, mirando la nevera.').texto,
  (m, d) => _e(m).fatiga(-7).nota('Hoy solo estirar y a casa. El cuerpo lo agradece.').texto,
  (m, d) => _e(m).cardio(1).fatiga(6).nota('Series en la pista hasta que se va la luz.').texto,
  (m, d) => _e(m).disciplina(1).nota('Llegas el primero toda la semana. Ya tienes llave.').texto,
  (m, d) => _e(m).moral(4).nota('Tu maestro te pone de ejemplo. Te arde la cara.').texto,
  (m, d) => _e(m).moral(-3).nota('Uno que empezó después que tú te gana en el entrenamiento.').texto,
  (m, d) => _e(m).fatiga(6).moral(-2).nota('Cuatro horas de furgoneta para entrenar una.').texto,
  (m, d) => _e(m).fatiga(-5).moral(3).nota('El fisio del club te hace un hueco y no te cobra.').texto,
  (m, d) => _e(m).moral(3).fatiga(-3).nota('Cena del equipo. Nadie habla de pesos en toda la noche.').texto,
  (m, d) => _e(m).seguidores(700).nota('Un vídeo tuyo de once segundos le gusta a gente que no conoces.').texto,
  (m, d) => _e(m).fatiga(4).nota('Ayudas con los pequeños. Uno te gana y lo celebra en serio.').texto,
  (m, d) => m.esMenor ? _e(m).fatiga(4).nota('Examen a las ocho y entrenamiento a las seis. Lo primero, regular.').texto : null,
  (m, d) => m.esMenor ? _e(m).moral(3).nota('Tu padre espera en el coche con la calefacción puesta. Siempre.').texto : null,
  (m, d) => m.esMenor ? _e(m).moral(-2).disciplina(1).nota('Tus amigos van a la playa. Tú tienes entrenamiento.').texto : null,
  (m, d) => m.esMenor ? null : _e(m).dinero(120).nota('Das una clase a una empresa. Vienen con zapatillas de correr.').texto,
  (m, d) => m.esMenor ? null : _e(m).dinero(-70).nota('Licencia federativa y seguro. Todos los años sube un poco.').texto,
  (m, d) => m.currentFighter.age >= 32 ? _e(m).fatiga(4).nota('Calientas el doble que los demás. Nadie dice nada.').texto : null,
  (m, d) => m.universo.jaulaDedicas > 0 ? _e(m).fatiga(5).nota('Primera sesión con guantillas de la semana. Sales con el labio partido y contento.').texto : null,
  (m, d) => m.fichaDe(d).racha <= -2 ? _e(m).moral(-3).disciplina(1).nota('Ves tu último combate sin sonido. Tres veces.').texto : null,
  (m, d) => m.fichaDe(d).racha >= 3 ? _e(m).moral(3).nota('En el vestuario han colgado una foto tuya. Está torcida.').texto : null,
  (m, d) => m.tienesFechaDeDeporte ? _e(m).fatiga(3).disciplina(1).nota('Pechuga, arroz y báscula. Mañana, lo mismo.').texto : null,
  // ── De cada uno ─────────────────────────────────────────────────────────
  (m, d) => _de(d, _kimono) ? _e(m).fatiga(4).nota('Los dedos no cierran de tanto agarrar. Te atas el cinturón con los dientes.').texto : null,
  (m, d) => d == Deporte.jiujitsu ? _e(m).dinero(-90).nota('El kimono se abre por la espalda. Iba siendo hora.').texto : null,
  (m, d) => d == Deporte.judo ? _e(m).dinero(-90).nota('El judogi se abre por la espalda. Iba siendo hora.').texto : null,
  (m, d) => _de(d, const [Deporte.sambo, Deporte.combatSambo]) ? _e(m).dinero(-90).nota('La chaqueta se abre por la espalda. Iba siendo hora.').texto : null,
  (m, d) => d == Deporte.judo ? _e(m).iq(1).fatiga(3).nota('Un maestro mayor te corrige el agarre con dos dedos. Cambia todo.').texto : null,
  (m, d) => _de(d, _kimono) || _de(d, _lucha) ? _e(m).lucha(1).fatiga(6).nota('Rondas con uno de la categoría de arriba. Pesa como un armario.').texto : null,
  (m, d) => _de(d, _lucha) ? _e(m).fatiga(5).nota('Te sangra la oreja y nadie para. Es un martes.').texto : null,
  (m, d) => _de(d, _lucha) ? _e(m).cardio(1).fatiga(7).nota('Veinte minutos de tapiz con la sudadera puesta.').texto : null,
  (m, d) => _de(d, _lucha) ? _e(m).defensaDerribo(1).fatiga(4).nota('Cien defensas de derribo. La última sale igual que la primera.').texto : null,
  (m, d) => _de(d, _punos) ? _e(m).pegada(1).fatiga(5).nota('Doce asaltos de manoplas con tu entrenador contando en voz baja.').texto : null,
  (m, d) => _de(d, _punos) ? _e(m).iq(1).fatiga(3).nota('Toda la tarde trabajando solo la izquierda. La derecha, atada al cinturón.').texto : null,
  (m, d) => _de(d, _punos) ? _e(m).fatiga(4).moral(2).nota('Comba hasta que el suelo suena solo.').texto : null,
  (m, d) => _de(d, _piernas) ? _e(m).patada(1).fatiga(5).nota('Doscientas patadas por lado. El saco se mueve; tú también.').texto : null,
  (m, d) => _de(d, _piernas) ? _e(m).fatiga(4).nota('La espinilla ya no duele al dar. Duele al dormir.').texto : null,
  (m, d) => _de(d, const [Deporte.muayThai, Deporte.muayAmateur, Deporte.lethwei]) ? _e(m).fatiga(6).nota('Media hora de agarre sin soltar. Te llevas la frente roja.').texto : null,
  (m, d) => _de(d, const [Deporte.karate, Deporte.taekwondo]) ? _e(m).iq(1).nota('Hora y media de distancias. Ni un golpe, y sales roto.').texto : null,
  (m, d) => grupoDe(d) == Grupo.suelo ? _e(m).sumisiones(1).fatiga(4).nota('Seis rondas en el suelo sin levantarte. Ves el techo más que tu casa.').texto : null,
  (m, d) => grupoDe(d) == Grupo.suelo ? _e(m).moral(2).nota('Por fin te sale la llave que llevabas meses buscando. Y con el que nunca se deja.').texto : null,
  (m, d) => grupoDe(d) == Grupo.duro ? _e(m).fatiga(5).nota('Las manos en hielo mientras cenas. Coges el tenedor como puedes.').texto : null,
  (m, d) => d == Deporte.universitaria ? _e(m).fatiga(4).nota('Clase a las ocho, tapiz a las diez, biblioteca a las seis. Te duermes a las seis y diez.').texto : null,
];

extension MomentosDeDeporte on Manager {
  bool get tienesFechaDeDeporte => scheduledFight != null && deporteDeLaNoche != null;

  /// Algo pequeño de hoy, o null si nada encaja.
  String? momentoDeTuDeporte(Random r) {
    final Deporte? d = deportePrincipal;
    if (d == null) return null;
    for (int i = 0; i < 6; i++) {
      final String? t = _momentos[r.nextInt(_momentos.length)](this, d);
      if (t != null) return t;
    }
    return null;
  }
}
