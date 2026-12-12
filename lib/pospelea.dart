// El centro de pospelea, sin interfaz: lo bueno y lo malo de una pelea,
// sacado de lo que pasó, como lo resume un entrenador al bajar de la jaula.
// Solo lee lo que ya ha ocurrido: no cambia la pelea ni la carrera.
//
// (test/pospelea_test.dart)
import 'dart:math';

import 'estadisticas.dart';
import 'judges.dart';

/// De qué parte de la pelea habla un punto: decide su icono.
enum TemaDePunto { golpeo, lucha, suelo, dano, final_, cardio, disciplina }

class PuntoDePelea {
  final String texto;
  final TemaDePunto tema;

  /// Cuánto pesa: se enseñan los tres que más.
  final double peso;

  const PuntoDePelea(this.texto, this.tema, this.peso);
}

class AnalisisDePelea {
  final List<PuntoDePelea> positivos;
  final List<PuntoDePelea> negativos;

  const AnalisisDePelea(this.positivos, this.negativos);
}

/// Lo que hizo cada uno en un asalto, ya visto desde el jugador.
typedef AsaltoVisto = ({LadoAsalto yo, LadoAsalto rival});

String _veces(int n) => n == 1 ? 'una vez' : '$n veces';

/// Lo bueno y lo malo de la pelea, como mucho [cuantos] de cada.
///
/// [s] son las estadísticas desde el jugador: `caidas` son las que él
/// provocó y `caidasRival`, las que sufrió. [zonas] y [zonasRecibidas]:
/// golpes limpios en cabeza, cuerpo y piernas.
AnalisisDePelea analizarPelea({
  required EstadisticasPelea s,
  required List<AsaltoVisto> asaltos,
  required bool gane,
  required bool perdi,
  required bool antesDelLimite,
  required int asaltoFinal,
  List<int> zonas = const [0, 0, 0],
  List<int> zonasRecibidas = const [0, 0, 0],
  int cortesSuyos = 0,
  int cortesMios = 0,
  int puntosQuitados = 0,
  int avisos = 0,
  int cuantos = 3,
}) {
  final List<PuntoDePelea> mas = [], menos = [];
  void bien(String t, TemaDePunto tema, double peso) => mas.add(PuntoDePelea(t, tema, peso));
  void mal(String t, TemaDePunto tema, double peso) => menos.add(PuntoDePelea(t, tema, peso));

  // El final, lo primero: nada pesa más que cómo acabó.
  if (antesDelLimite && gane) bien('Terminaste la pelea en el asalto $asaltoFinal', TemaDePunto.final_, 5);
  if (antesDelLimite && perdi) mal('La pelea se te acabó en el asalto $asaltoFinal', TemaDePunto.final_, 5);

  // Las caídas.
  if (s.caidas > 0) bien('Lo mandaste a la lona ${_veces(s.caidas)}', TemaDePunto.dano, 3.5 + s.caidas * 0.3);
  if (s.caidasRival > 0) mal('Te tumbó ${_veces(s.caidasRival)}', TemaDePunto.dano, 3.5 + s.caidasRival * 0.3);

  // De pie.
  final int total = s.golpes + s.golpesRival;
  if (total >= 10) {
    final double cuota = s.golpes / total;
    if (cuota >= 0.6) {
      bien('Ganaste el intercambio de pie: ${s.golpes} golpes limpios por ${s.golpesRival}', TemaDePunto.golpeo,
          min(4.8, 3 + (cuota - 0.6) * 10));
    } else if (cuota <= 0.4) {
      mal('Perdiste el intercambio de pie: ${s.golpes} golpes limpios por ${s.golpesRival}', TemaDePunto.golpeo,
          min(4.8, 3 + (0.4 - cuota) * 10));
    }
  }
  final int? precision = s.golpesLanzados >= 15 ? porcentaje(s.golpes, s.golpesLanzados) : null;
  if (precision != null && precision >= 55) bien('Golpeo preciso: conectaste el $precision%', TemaDePunto.golpeo, 2);
  if (precision != null && precision <= 35) mal('Fallaste mucho: solo conectaste el $precision%', TemaDePunto.golpeo, 2);

  // Dónde.
  final int dados = zonas.fold(0, (a, b) => a + b);
  final int recibidos = zonasRecibidas.fold(0, (a, b) => a + b);
  if (dados >= 15 && zonas[2] >= 8 && zonas[2] / dados >= 0.25) {
    bien('Trabajaste sus piernas: ${zonas[2]} patadas bajas', TemaDePunto.golpeo, 1.6);
  }
  if (dados >= 15 && zonas[1] >= 8 && zonas[1] / dados >= 0.3) {
    bien('Castigaste el cuerpo: ${zonas[1]} golpes', TemaDePunto.golpeo, 1.5);
  }
  if (recibidos >= 15 && zonasRecibidas[2] >= 10 && zonasRecibidas[2] / recibidos >= 0.3) {
    mal('Te castigó las piernas: ${zonasRecibidas[2]} patadas bajas', TemaDePunto.golpeo, 1.8);
  }

  // La lucha.
  if (s.derribos >= 2) bien('Lo llevaste al suelo ${s.derribos} veces', TemaDePunto.lucha, 2 + s.derribos * 0.3);
  if (s.derribosIntentadosRival >= 3 && s.derribosRival == 0) {
    bien('Paraste sus ${s.derribosIntentadosRival} intentos de derribo', TemaDePunto.lucha, 2.5);
  }
  if (s.derribosRival >= 2) mal('Te derribó ${s.derribosRival} veces', TemaDePunto.lucha, 2 + s.derribosRival * 0.3);
  if (s.derribosIntentados >= 4 && s.derribos == 0) {
    mal('Ningún derribo en ${s.derribosIntentados} intentos', TemaDePunto.lucha, 2);
  }

  // El suelo.
  final int control = s.controlSeg - s.controlSegRival;
  if (control >= 120) bien('Mandaste en el suelo: ${textoControl(s.controlSeg)} de control', TemaDePunto.suelo, 2.5);
  if (control <= -120) mal('Pasaste ${textoControl(s.controlSegRival)} debajo de él', TemaDePunto.suelo, 2.5);
  if (s.sumisiones >= 2) bien('Buscaste la sumisión ${s.sumisiones} veces', TemaDePunto.suelo, 1.5);
  if (s.sumisionesRival >= 2) mal('Te buscó la sumisión ${s.sumisionesRival} veces', TemaDePunto.suelo, 1.7);

  // La sangre.
  if (cortesSuyos > 0) bien(cortesSuyos == 1 ? 'Le abriste un corte' : 'Le abriste $cortesSuyos cortes', TemaDePunto.dano, 1.2);
  if (cortesMios > 0) mal(cortesMios == 1 ? 'Acabaste con un corte' : 'Acabaste con $cortesMios cortes', TemaDePunto.dano, 1.3);

  // El gas: el primer asalto contra el último que se peleó entero.
  // Un último asalto que se cortó no cuenta: no dio tiempo a vaciarse.
  final List<AsaltoVisto> enteros =
      antesDelLimite && asaltos.length > 2 ? asaltos.sublist(0, asaltos.length - 1) : asaltos;
  if (enteros.length >= 2) {
    final int primero = enteros.first.yo.golpes;
    final int ultimo = enteros.last.yo.golpes;
    if (ultimo >= 8 && ultimo >= primero * 1.25) {
      bien('Acabaste más fuerte que empezaste', TemaDePunto.cardio, 1.6);
    } else if (primero >= 8 && ultimo <= primero * 0.6) {
      mal('Te vaciaste: el ritmo cayó al final', TemaDePunto.cardio, 1.8);
    }
  }

  // Las faltas.
  if (puntosQuitados > 0) {
    mal(puntosQuitados == 1 ? 'Te quitaron un punto por faltas' : 'Te quitaron $puntosQuitados puntos por faltas',
        TemaDePunto.disciplina, 3);
  } else if (avisos > 0) {
    mal(avisos == 1 ? 'El árbitro te avisó por una falta' : 'El árbitro te avisó $avisos veces',
        TemaDePunto.disciplina, 1);
  }

  int orden(PuntoDePelea a, PuntoDePelea b) => b.peso.compareTo(a.peso);
  mas.sort(orden);
  menos.sort(orden);
  return AnalisisDePelea(mas.take(cuantos).toList(), menos.take(cuantos).toList());
}
