// La nota de la actuación (del 1 al 10, con un decimal) y el tirón con el
// público que se gana con ellas.
//
// La nota mira cuatro cosas, como un analista: ataque (golpes conectados
// frente a los suyos, caídas), defensa (lo que te conectaron y te tumbaron),
// control (derribos y tiempo encima) y el final (cómo y cuándo acabó). Una
// victoria por KO en el primer asalto sin recibir nada es un 10; una derrota
// a los puntos peleando bien puede ser un 6.
//
// El tirón (0 a 100) es lo que el público quiere verte: sube con las notas
// altas, los finales y los cinturones; baja con las derrotas y con el tiempo
// parado. Por encima de 50, en una liga con nombre, se cobra en taquilla.
//
// Sin interfaz (test/tanda6_test.dart).
import 'estadisticas.dart';
import 'fighter.dart';

class NotaDeActuacion {
  final double nota;
  final double ataque, defensa, control, cierre;

  const NotaDeActuacion(this.nota, this.ataque, this.defensa, this.control, this.cierre);

  String get etiqueta {
    if (nota >= 9) return 'Actuación de época';
    if (nota >= 8) return 'Exhibición';
    if (nota >= 7) return 'Muy buena';
    if (nota >= 6) return 'Sólida';
    if (nota >= 5) return 'Justa';
    if (nota >= 4) return 'Gris';
    return 'Para olvidar';
  }
}

double _r(double x) => (x.clamp(0.0, 10.0) * 10).round() / 10;

/// La nota de una pelea. [resultado]: 'W', 'L', 'D'; [asalto] el final y
/// [maxAsaltos] los programados.
NotaDeActuacion notaDeActuacion({
  required String resultado,
  required String metodo,
  required int asalto,
  required int maxAsaltos,
  EstadisticasPelea? stats,
}) {
  final bool gano = resultado == 'W';
  final bool perdio = resultado == 'L';
  final bool finalizo = isKoMethod(metodo) || metodo.toUpperCase().contains('SUB');

  final double cierre = gano
      ? (finalizo ? 10 - (asalto - 1) * (4 / maxAsaltos.clamp(3, 5)) : 6.5)
      : (perdio ? (finalizo ? 1.5 + (asalto - 1) * 0.6 : 4.0) : 5.0);

  double ataque = 5, defensa = 5, control = 5;
  final s = stats;
  if (s != null) {
    final int total = s.golpes + s.golpesRival;
    final double cuota = total == 0 ? 0.5 : s.golpes / total;
    ataque = 2 + cuota * 7 + (s.caidasRival * 0.8).clamp(0, 2) + (s.sumisiones * 0.3).clamp(0, 1);
    defensa = 10 - (1 - cuota) * 6 - s.caidas * 1.5;
    control = 5 + ((s.controlSeg - s.controlSegRival) / 75).clamp(-4.0, 4.0) +
        ((s.derribos - s.derribosRival) * 0.5).clamp(-1.5, 1.5);
  }
  if (perdio && finalizo) defensa = defensa.clamp(0, 3);
  if (gano && finalizo && asalto == 1) defensa = defensa < 7 ? 7 : defensa;
  // Quien termina la pelea no necesita controlarla: el control no le resta.
  if (gano && finalizo) control = control < 7 ? 7 : control;

  double nota = ataque * 0.28 + defensa * 0.2 + control * 0.14 + cierre * 0.38;
  if (gano) nota = nota < 5.5 ? 5.5 : nota;
  if (perdio) nota = nota > 6.8 ? 6.8 : nota;
  return NotaDeActuacion(_r(nota < 1 ? 1 : nota), _r(ataque), _r(defensa), _r(control), _r(cierre));
}

/// Lo que se mueve el tirón tras una pelea.
int cambioDeTiron({required double nota, required String resultado, required bool finalizo, required bool tituloGanado}) {
  double c = (nota - 5.5) * 2.4;
  if (resultado == 'W' && finalizo) c += 3;
  if (resultado == 'L') c -= 4;
  if (tituloGanado) c += 12;
  return c.round().clamp(-15, 25);
}

/// El tirón con el que empieza alguien, por sus seguidores y su récord.
int tironInicial(Fighter f) {
  final double porSeguidores = (f.socialMediaFollowers / 20000).clamp(0, 40);
  final double porRecord = ((f.wins - f.losses) * 1.5).clamp(0, 25);
  return (10 + porSeguidores + porRecord + (f.rank == 0 ? 15 : 0)).round().clamp(5, 90);
}

/// Lo que se cobra en taquilla por el tirón: solo por encima de 50 y en una
/// liga con nombre (prestigio 48 o más).
int taquillaPorTiron({required int bolsa, required int tiron, required int prestigio}) {
  if (tiron <= 50 || prestigio < 48) return 0;
  return ((bolsa * (tiron - 50) / 200) / 50).round() * 50;
}

String nombreDelTiron(int t) {
  if (t >= 85) return 'Estrella';
  if (t >= 70) return 'Vende entradas';
  if (t >= 50) return 'Tiene público';
  if (t >= 30) return 'Se le conoce';
  return 'Desconocido';
}
