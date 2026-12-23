// Lo que cada uno cree que puede llegar a ser un peleador. Nadie lo sabe: se
// equivocan, no se ponen de acuerdo y cambian de opinión.
//
//   · Quien le entrena le ve cada día: acierta más cuanto más sabe y más tiempo
//     llevan, pero también le quiere.
//   · Un ojeador le ha visto dos veces. Se fía de lo que se mide.
//   · La prensa escribe sobre la última pelea.
//
// Nunca dicen un número (lib/techo.dart da el rango, y el informe el de verdad).
// Sin interfaz (test/gimnasios_mundo_test.dart).
import 'fighter.dart';

enum QuienOpina { entrenador, ojeador, prensa }

/// Hasta dónde le ven, de menos a más.
enum HastaDonde { local, nacional, grande, ranking, aspirante, campeon }

class Opinion {
  final QuienOpina de;
  final HastaDonde ve;
  const Opinion(this.de, this.ve);
}

HastaDonde _hasta(double techo) => techo < 64
    ? HastaDonde.local
    : techo < 72
        ? HastaDonde.nacional
        : techo < 79
            ? HastaDonde.grande
            : techo < 85
                ? HastaDonde.ranking
                : techo < 91
                    ? HastaDonde.aspirante
                    : HastaDonde.campeon;

/// Entre -1 y 1: lo que se equivoca cada uno con alguien este año.
double _error(String quien, String con, int ano) {
  int h = '$quien|$con|$ano'.codeUnits.fold(23, (a, c) => (a * 131 + c) & 0x7fffffff);
  // Que un año después no salga casi lo mismo.
  h = ((h ^ (h >> 15)) * 0x45d9f3b) & 0x7fffffff;
  h ^= h >> 13;
  return (h % 2001) / 1000 - 1;
}

/// Las derrotas o victorias seguidas, con signo.
int _racha(Fighter f) => f.winStreak > 0 ? f.winStreak : -f.history.takeWhile((h) => h.result == 'L').length;

/// Lo que se dice hoy de [f]. [ensena] y [meses], los de su entrenador; sin
/// [entrenador], no opina.
List<Opinion> opinionesSobre(Fighter f, {String entrenador = '', int ensena = 50, int meses = 0, required int ano, int seguidos = 0}) {
  final double real = f.potentialCap.toDouble();
  final int racha = _racha(f);
  // La gente crece a trompicones: un año se fijan en una cosa y otro en otra.
  final double suyo = _error(entrenador, f.name, 0) * 0.6 + _error(entrenador, f.name, ano) * 0.4;
  final double margen = (9 - (ensena - 40) * 0.09 - meses.clamp(0, 48) * 0.06).clamp(2, 10);
  final double deLejos = _error('ojeador', f.name, ano ~/ 2) * 7 + (f.age >= 31 ? -3 : 0);
  final double loUltimo = racha.clamp(-3, 6) * 2.2 + _error('prensa', f.name, ano) * 4;
  double suelo(double x) => x < f.mediaGeneral ? f.mediaGeneral.toDouble() : x;
  return [
    if (entrenador.isNotEmpty)
      Opinion(QuienOpina.entrenador, _hasta(suelo(real + suyo * margen + (meses >= 24 ? 1.5 : 0)))),
    Opinion(QuienOpina.ojeador, _hasta(suelo(real + deLejos))),
    // Se quedan entre lo que es y lo que podría ser, y lo mueve la última noche.
    Opinion(QuienOpina.prensa, _hasta(suelo((real + f.mediaGeneral) / 2 + 2 + loUltimo))),
  ];
}

String quienLoDice(QuienOpina q) => switch (q) {
      QuienOpina.entrenador => 'Tu entrenador',
      QuienOpina.ojeador => 'Un ojeador',
      QuienOpina.prensa => 'La prensa',
    };

String loQueDice(Opinion o) => switch ((o.de, o.ve)) {
      (QuienOpina.entrenador, HastaDonde.local) => 'Le digo la verdad: esto le gusta más de lo que se le da.',
      (QuienOpina.entrenador, HastaDonde.nacional) => 'Va a ganar peleas aquí. Fuera, ya veríamos.',
      (QuienOpina.entrenador, HastaDonde.grande) => 'Puede pelear en una grande. Quedarse allí es otra cosa.',
      (QuienOpina.entrenador, HastaDonde.ranking) => 'Hay ranking ahí dentro. Hay que sacarlo.',
      (QuienOpina.entrenador, HastaDonde.aspirante) => 'Un día va a pelear por un cinturón. Que no se lo crea todavía.',
      (QuienOpina.entrenador, HastaDonde.campeon) => 'He visto a tres así en mi vida. Los otros dos fueron campeones.',
      (QuienOpina.ojeador, HastaDonde.local) => 'No lo apunto. Hay cincuenta iguales.',
      (QuienOpina.ojeador, HastaDonde.nacional) => 'Correcto en todo. No me llevo nada.',
      (QuienOpina.ojeador, HastaDonde.grande) => 'Le daría una pelea en una grande y miraría qué pasa.',
      (QuienOpina.ojeador, HastaDonde.ranking) => 'Tiene físico de ranking. Le falta oficio.',
      (QuienOpina.ojeador, HastaDonde.aspirante) => 'Si lo coge alguien bueno, llega arriba.',
      (QuienOpina.ojeador, HastaDonde.campeon) => 'Que nadie más lea este informe.',
      (QuienOpina.prensa, HastaDonde.local) => 'Uno más del cartel.',
      (QuienOpina.prensa, HastaDonde.nacional) => 'Entretenido. Poco más, de momento.',
      (QuienOpina.prensa, HastaDonde.grande) => 'Empieza a sonar para las grandes.',
      (QuienOpina.prensa, HastaDonde.ranking) => 'Nombre a seguir este año.',
      (QuienOpina.prensa, HastaDonde.aspirante) => 'Ya se habla de cinturón.',
      (QuienOpina.prensa, HastaDonde.campeon) => 'Lo que viene después de los que mandan hoy.',
    };

/// Si se ponen de acuerdo, en una línea.
String cuantoCoinciden(List<Opinion> l) {
  final List<int> v = [for (final o in l) o.ve.index]..sort();
  final int hueco = v.last - v.first;
  return hueco == 0
      ? 'Por una vez, todos dicen lo mismo.'
      : hueco == 1
          ? 'Más o menos coinciden.'
          : 'No se ponen de acuerdo. Alguien se equivoca.';
}
