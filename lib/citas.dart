// Lo que quedas por el móvil pasa de verdad: la entrevista y el pódcast salen
// en la prensa, la charla del colegio se da, el que te provoca puede
// presentarse y, si vas con un compañero, esos días no entrenas lo tuyo. Sin
// interfaz (test/citas_test.dart).
import 'fighter.dart';
import 'manager.dart';
import 'tu_gente.dart';
import 'consecuencias.dart';

/// Algo que tienes quedado.
class Cita {
  /// entrevista, podcast, sparring, viaje, vuelta, colegio, hater o escapada.
  final String que;

  /// Con quién.
  final String con;

  /// El avance a partir del que toca.
  int cuando;

  /// Cuántas peleas llevabas al quedar (la escapada es después de la próxima).
  final int peleas;

  Cita(this.que, this.con, this.cuando, {this.peleas = 0});

  List<Object> toRow() => [que, con, cuando, peleas];

  static Cita? fromRow(Object? r) => switch (r) {
        [final String q, final String c, final num d, final num p] => Cita(q, c, d.toInt(), peleas: p.toInt()),
        _ => null,
      };
}

extension LoQueQuedas on Manager {
  int get _peleasHechas => currentFighter.wins + currentFighter.losses + currentFighter.draws + amateurHistory.length;

  void quedar(String que, String con) {
    if (citas.any((c) => c.que == que)) return;
    citas.add(Cita(que, con, currentAbsWeek + 2, peleas: _peleasHechas));
  }

  /// Lo que toca hoy. Como mucho una cosa cada vez; lo que no cabe, espera.
  void citasDeHoy() {
    for (final c in citas.toList()) {
      if (currentAbsWeek < c.cuando) continue;
      // Pasado mucho tiempo, ya no.
      if (currentAbsWeek - c.cuando > 45) {
        citas.remove(c);
        continue;
      }
      if (_hacer(c)) {
        citas.remove(c);
        return;
      }
    }
  }

  /// Hace la cita si hoy se puede; false si hay que esperar.
  bool _hacer(Cita c) {
    final Fighter yo = currentFighter;
    switch (c.que) {
      case 'entrevista':
      case 'podcast':
        if (pendingEvent != null) return false;
        final bool podcast = c.que == 'podcast';
        pendingEvent = RandomEvent(
          podcast ? 'El pódcast' : 'La entrevista',
          podcast
              ? 'Una hora con ${c.con}, sin prisas. Al final pregunta lo que pregunta siempre. ¿Qué quieres que se lleve la gente?'
              : '${c.con} enciende la grabadora. ¿Qué quieres que se lleve la gente?',
          'Hablar con calma',
          'Soltarlo sin filtro',
          (m) => m._contar('calma', podcast),
          (m) => m._contar('fuerte', podcast),
          optionC: 'Contar algo tuyo',
          onOptionC: (m) => m._contar('personal', podcast),
        );
        return true;
      case 'sparring':
        final Fighter? el = equipo.where((f) => f.name == c.con).firstOrNull;
        if (el == null || entrenando || isRetired || injuredWeeks > 0 || parado != null || deSparring != null) {
          alBuzon(c.con, 'Al final no puedes ir a hacer de sparring. Otra vez será.');
          return true;
        }
        irDeSparring(idDe(el), sesiones: 1);
        estadoEnElGimnasio(el.name).animo = (estadoEnElGimnasio(el.name).animo + 8).clamp(0, 100);
        alBuzon(c.con, 'Hoy toca el sparring que quedasteis: en Inicio decides cómo te lo tomas. No es un día de entrenar lo tuyo.', importante: true);
        return true;
      case 'viaje':
        final bool cabe = peleasTu && injuredWeeks <= 0 && parado == null && (scheduledFight == null || weeksUntilFight() > 12);
        if (!cabe) {
          alBuzon(c.con, 'Al final no puedes viajar. Se lo dices y lo entiende.');
          return true;
        }
        parar(3, 'De viaje con ${c.con} para su pelea', lejos: true);
        citas.add(Cita('vuelta', c.con, currentAbsWeek + 3, peleas: c.peleas));
        alBuzon(c.con, 'Os vais a su pelea. Seis días sin entrenar lo tuyo.', importante: true);
        return true;
      case 'vuelta':
        final Fighter? el = equipo.where((f) => f.name == c.con).firstOrNull;
        final bool gana = azarDeHistorias.nextInt(100) < 55;
        if (el != null) {
          gana ? el.wins++ : el.losses++;
          final e = estadoEnElGimnasio(el.name);
          e.animo = (e.animo + (gana ? 14 : 4)).clamp(0, 100);
        }
        yo.morale = (yo.morale + (gana ? 6 : -2)).clamp(0, 100);
        bonusReputation += 2;
        alBuzon(c.con, gana
            ? 'Ha ganado. Lo primero que hace al bajar es abrazarte.'
            : 'Ha perdido. Volvéis callados, pero no se le olvidará que estabas.', importante: true);
        return true;
      case 'colegio':
        yo.gainFollowers((yo.socialMediaFollowers * 0.02).round() + 200);
        bonusReputation += 2;
        pressRating = (pressRating + 2).clamp(0, 100);
        fatigue = (fatigue + 3).clamp(0.0, 100.0);
        publicarSobreTi('cita.colegio', antetitulo: 'BARRIO');
        alBuzon(c.con, 'Das la charla en el colegio. Los críos no querían que te fueras.');
        return true;
      case 'hater':
        if (azarDeHistorias.nextInt(100) >= 35) {
          alBuzon('Tu gimnasio', 'El del mensaje no aparece. Mucho teclado y poco más.');
          return true;
        }
        if (pendingEvent != null) return false;
        pendingEvent = RandomEvent(
          'El del móvil, en la puerta',
          'El que te escribía está en la puerta del gimnasio, con el móvil grabando.',
          'Invitarle a entrenar',
          'Pasar de largo',
          (m) {
            m.currentFighter.gainFollowers((m.currentFighter.socialMediaFollowers * 0.04).round() + 500);
            m.bonusReputation += 2;
            return 'Acaba la clase sin aliento y pidiendo una foto. El vídeo se comparte solo.';
          },
          (m) {
            m.currentFighter.morale = (m.currentFighter.morale - 2).clamp(0, 100);
            return 'Le oyes gritar hasta que cierras la puerta.';
          },
          optionC: 'Encararte',
          onOptionC: (m) {
            m.tiron = (m.tiron + 4).clamp(0, 100);
            m.pressRating = (m.pressRating - 6).clamp(0, 100);
            m.publicarSobreTi('cita.bronca', antetitulo: 'POLÉMICA');
            return 'Os separan los compañeros. Por la tarde ya está en todas partes.';
          },
        );
        return true;
      case 'escapada':
        if (_peleasHechas <= c.peleas && scheduledFight != null) return false;
        if (!vida.conPareja) return true;
        if (scheduledFight != null && weeksUntilFight() <= 6) return false;
        vida.tension = (vida.tension - 14).clamp(0, 100);
        vida.confianza = (vida.confianza + 3).clamp(0, 100);
        fatigue = (fatigue - 8).clamp(0.0, 100.0);
        alBuzon(vida.pareja, 'La escapada que quedasteis. Tres días sin mirar el móvil y ni una discusión.', importante: true);
        return true;
    }
    return true;
  }

  /// Lo que dices en la entrevista o en el pódcast.
  String _contar(String tono, bool podcast) {
    final Fighter yo = currentFighter;
    final double mas = podcast ? 1.5 : 1.0;
    int gente(double parte, int base) => ((yo.socialMediaFollowers * parte + base) * mas).round();
    fatigue = (fatigue + 2).clamp(0.0, 100.0);
    publicarSobreTi('cita.$tono', antetitulo: podcast ? 'PÓDCAST' : 'ENTREVISTA');
    switch (tono) {
      case 'fuerte':
        yo.gainFollowers(gente(0.06, 600));
        tiron = (tiron + 6).clamp(0, 100);
        pressRating = (pressRating - 2).clamp(0, 100);
        if (scheduledFight != null) yo.trashTalkPending = true;
        return 'Lo que has dicho ya circula recortado. Unos te adoran y otros te esperan.';
      case 'personal':
        yo.gainFollowers(gente(0.03, 400));
        yo.morale = (yo.morale + 4).clamp(0, 100);
        bonusReputation += 2;
        return 'Te escriben padres, críos y un antiguo profesor. Sale en prensa esta misma semana.';
      default:
        yo.gainFollowers(gente(0.015, 200));
        pressRating = (pressRating + 4).clamp(0, 100);
        return 'Queda una pieza seria, de las que la prensa recuerda cuando te toca elegir bando.';
    }
  }
}
