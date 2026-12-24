// Los árbitros, con nombre y carácter. Inventados. El jugador (diciembre de
// 2026): «el que para pronto, el que deja seguir, el que no perdona una falta;
// se acuerdan de ti, y tu equipo puede protestar».
//
// Lo que cambia de uno a otro lo aplica el motor (`RefereeStyle`): cuándo para,
// cuánto aguanta el suelo parado y qué hace con las faltas. Lo que recuerdan de
// ti, aquí: cuántas veces te ha llevado, los puntos que te quitó y las quejas.
// Con cuentas pendientes te mira más las manos (`FightEngine.vigilaA`).
//
// Sin interfaz (test/arbitros_test.dart); la tarjeta, en «La noche» del centro
// de prepelea.
import 'dart:math';

import 'azar.dart';
import 'fight_engine.dart';
import 'fighter.dart' show isFinishMethod;
import 'manager.dart';
import 'memoria.dart';

/// Justiciero: para pronto. Permisivo: deja seguir. Impaciente: si el suelo no
/// avanza, arriba. Estricto: las faltas se pagan.
enum RefereeStyle { justiciero, permisivo, impaciente, estricto }

class Referee {
  final String name;
  final RefereeStyle style;
  final String description;

  /// De dónde es: en una promotora de su país sale más.
  final String pais;

  /// Lleva las noches grandes: títulos y combates a cinco asaltos.
  final bool grande;

  /// Lo que te dice en el vestuario.
  final String frase;

  const Referee({
    required this.name,
    required this.style,
    required this.description,
    this.pais = 'EE.UU.',
    this.grande = false,
    this.frase = 'Protégete en todo momento.',
  });
}

const List<Referee> availableReferees = [
  Referee(name: 'Tony Brown', style: RefereeStyle.justiciero, grande: true,
      description: 'Para la pelea al primer signo de daño real.', frase: 'Si dejas de defenderte, la paro. No espero.'),
  Referee(name: 'Hank Marrero', style: RefereeStyle.permisivo, grande: true,
      description: "Deja que los peleadores 'se recuperen' bajo el fuego.", frase: 'Tú enséñame que sigues ahí y yo te dejo seguir.'),
  Referee(name: 'Mark Goddens', style: RefereeStyle.impaciente, grande: true,
      description: 'Si el suelo no avanza en 30 segundos, los levanta.', frase: 'En el suelo se trabaja. Si no, arriba.'),
  Referee(name: 'Nadine Calloway', style: RefereeStyle.estricto, grande: true,
      description: 'Avisa una vez, en el vestuario. La siguiente es un punto.', frase: 'Este es el aviso. En la jaula ya no hay otro.'),
  Referee(name: 'Aurelio Quintana', style: RefereeStyle.justiciero, pais: 'España',
      description: 'Vio una mala noche de joven y desde entonces no espera.', frase: 'Prefiero que me grites tú a que me llame tu madre.'),
  Referee(name: 'Fermín Lasarte', style: RefereeStyle.estricto, pais: 'España',
      description: 'Fue profesor de instituto. Se nota en cómo mira las manos.', frase: 'Dedos cerrados y manos fuera de la reja. No lo repito.'),
  Referee(name: 'Milton Acuña', style: RefereeStyle.permisivo, pais: 'México',
      description: 'Peleó veinte años. Cree que nadie quiere que le salven.', frase: 'Yo también estuve ahí abajo. Muévete y no te la paro.'),
  Referee(name: 'Valeria Duarte', style: RefereeStyle.impaciente, pais: 'Brasil', grande: true,
      description: 'Cinturón negro. Sabe cuándo en el suelo solo se descansa.', frase: 'Sé la diferencia entre trabajar una posición y dormir en ella.'),
  Referee(name: 'Desmond Okafor', style: RefereeStyle.justiciero, pais: 'Reino Unido', grande: true,
      description: 'Enfermero entre semana. Mira a los ojos antes que a los puños.', frase: 'Si te pregunto algo, contéstame. Si no contestas, se acabó.'),
  Referee(name: 'Piotr Zawada', style: RefereeStyle.permisivo, pais: 'Polonia',
      description: 'Habla poco y para menos. Las guerras le tocan siempre a él.', frase: 'Buena suerte.'),
  Referee(name: 'Kenji Morishita', style: RefereeStyle.permisivo, pais: 'Japón', grande: true,
      description: 'Da la última oportunidad, y a veces otra después.', frase: 'Mientras tú quieras seguir, yo miro.'),
  Referee(name: 'Samir Benhadj', style: RefereeStyle.estricto, pais: 'Francia',
      description: 'Lleva la cuenta de cada agarrón a la reja, también de los de hace años.', frase: 'He visto tus peleas. Todas.'),
  Referee(name: 'Ruslan Akimov', style: RefereeStyle.impaciente, pais: 'Kazajistán',
      description: 'Levanta a dos luchadores aunque se lo discutan en tres idiomas.', frase: 'Rápido abajo, o arriba.'),
  Referee(name: 'Walter Crane', style: RefereeStyle.estricto, grande: true,
      description: 'Treinta años de corbata. Ha quitado puntos en cinco finales.', frase: 'Me da igual cuánta gente haya venido a verte.'),
  Referee(name: 'Bruno Sartori', style: RefereeStyle.impaciente, pais: 'Brasil',
      description: 'Le gustan las peleas de pie y no lo disimula.', frase: 'La gente ha pagado. Que pasen cosas.'),
  Referee(name: 'Ivana Petrović', style: RefereeStyle.justiciero, pais: 'Serbia',
      description: 'Nadie se le ha quedado en la lona más de la cuenta.', frase: 'Tu cabeza vale más que tu récord.'),
];

Referee? arbitroPorNombre(Object? n) => availableReferees.where((r) => r.name == n).firstOrNull;

String estiloDelArbitro(RefereeStyle s) => switch (s) {
      RefereeStyle.justiciero => 'Para pronto',
      RefereeStyle.permisivo => 'Deja seguir',
      RefereeStyle.impaciente => 'Los levanta del suelo',
      RefereeStyle.estricto => 'No perdona una falta',
    };

/// Lo que uno recuerda de un peleador.
class FichaDeArbitro {
  int peleas, ganadas, puntos, paradas, quejas;
  FichaDeArbitro([this.peleas = 0, this.ganadas = 0, this.puntos = 0, this.paradas = 0, this.quejas = 0]);

  List<int> toRow() => [peleas, ganadas, puntos, paradas, quejas];
  static FichaDeArbitro fromRow(List<dynamic> r) {
    int n(int i) => i < r.length ? (r[i] as num).toInt() : 0;
    return FichaDeArbitro(n(0), n(1), n(2), n(3), n(4));
  }

  /// Os habéis cruzado y acabó mal.
  bool get cuentasPendientes => puntos > 0 || paradas > 0;

  /// Cuánto más te mira las manos: 0, como a cualquiera. Las noches limpias lo
  /// van borrando.
  double get vigila => (quejas * 0.35 + puntos * 0.25 - (peleas - puntos) * 0.05).clamp(0.0, 0.9);
}

extension LosArbitros on Manager {
  String _clave(String arbitro) => '$tuId|$arbitro';

  FichaDeArbitro? fichaConArbitro(Referee? r) => r == null ? null : arbitros[_clave(r.name)];

  /// Lo que añade a sus ojos lo que hubo entre vosotros.
  double get loQueTeVigila => fichaConArbitro(assignedReferee)?.vigila ?? 0;

  /// El de una pelea nueva. Los títulos y las estelares, para los de las noches
  /// grandes; los de casa salen más en su país.
  Referee sortearArbitro({Random? azar, String? menos}) {
    final Random r = azar ?? nuevoAzar();
    final ScheduledFight? s = scheduledFight;
    final bool grande = s != null && isProfessional && asaltosDe(s.opponent) == 5;
    final String? pais = s?.sede?.pais;
    final List<Referee> l = [
      for (final x in availableReferees)
        if (x.name != menos && (!grande || x.grande))
          for (int i = 0; i < (x.pais == pais ? 3 : 1); i++) x,
    ];
    return l[r.nextInt(l.length)];
  }

  /// Vuestra historia, en una línea; vacía si es la primera vez.
  String historiaConArbitro(Referee r) {
    final FichaDeArbitro? f = fichaConArbitro(r);
    if (f == null) return '';
    if (f.peleas == 0) return f.quejas > 0 ? 'Pediste que no te arbitrara. Lo sabe.' : '';
    final String cuantas = f.peleas == 1 ? 'Te ha arbitrado una vez.' : 'Te ha arbitrado ${f.peleas} veces.';
    if (f.quejas > 0) return '$cuantas Sabe que te has quejado.';
    if (f.puntos > 0) return '$cuantas Te quitó ${f.puntos == 1 ? 'un punto' : '${f.puntos} puntos'}.';
    if (f.paradas > 0) return '$cuantas Una te la paró a ti.';
    return f.peleas == f.ganadas ? '$cuantas Contigo no ha tenido trabajo.' : cuantas;
  }

  /// Tu equipo puede pedir otro, una vez por pelea y no el mismo día.
  bool get puedesPedirOtroArbitro {
    final ScheduledFight? s = scheduledFight;
    return s != null && isProfessional && assignedReferee != null && !s.arbitroPedido && !s.isKotsFight && !s.reality && weeksUntilFight() > 0;
  }

  /// La comisión casi nunca lo da. Con motivo, alguna vez. Y se entera.
  ({bool dado, String dice}) pedirOtroArbitro() {
    final Referee? r = assignedReferee;
    if (r == null || !puedesPedirOtroArbitro) return (dado: false, dice: '');
    final FichaDeArbitro f = arbitros.putIfAbsent(_clave(r.name), FichaDeArbitro.new);
    final bool motivo = f.cuentasPendientes;
    scheduledFight!.arbitroPedido = true;
    f.quejas++;
    if (nuevoAzar().nextInt(100) < (motivo ? 45 : 12)) {
      assignedReferee = sortearArbitro(menos: r.name);
      return (dado: true, dice: 'La comisión lo acepta: arbitrará ${assignedReferee!.name}. ${r.name} ya sabe por qué.');
    }
    return (
      dado: false,
      dice: motivo
          ? 'La comisión lo ha leído y dice que no. ${r.name} también lo ha leído.'
          : 'La comisión dice que no das ningún motivo. A ${r.name} se lo han contado.'
    );
  }

  /// Lo que le han contado de ti en el pasillo (lib/vestuario.dart).
  void seQuejaElInspector() {
    final Referee? r = assignedReferee;
    if (r != null) arbitros.putIfAbsent(_clave(r.name), FichaDeArbitro.new).quejas++;
  }

  /// Después de la pelea, se apunta. Devuelve algo que contar, si lo hay.
  String? apuntarAlArbitro(FightEngine e, {required bool gano}) {
    final Referee? r = e.assignedReferee;
    if (r == null) return null;
    final FichaDeArbitro f = arbitros.putIfAbsent(_clave(r.name), FichaDeArbitro.new);
    f
      ..peleas += 1
      ..puntos += e.puntosQuitadosA;
    if (gano) f.ganadas++;
    final bool teLaPara = !gano && !e.isDraw && e.winMethod == 'TKO' && isFinishMethod(e.winMethod);
    if (teLaPara) f.paradas++;
    if (e.puntosQuitadosA > 0) return '${r.name} te ha quitado un punto. La próxima vez que te toque se acordará.';
    return null;
  }
}
