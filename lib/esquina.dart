// El minuto de descanso: lo que se dice en la esquina entre asalto y asalto.
//
// Hay cuatro mensajes y cada uno sirve para una situación:
//   respira  — recuperar aire; el asalto siguiente, más medido.
//   presión  — ir a por él: rinde más, pero gasta gasolina cada minuto.
//   cuidado  — vas por delante: cerrar la guardia, que no te pille.
//   ajuste   — la lectura táctica de la esquina: poco, sin coste.
//
// Lo que rinde cada uno depende de la calidad de la esquina (lo que cura y
// recupera, de 0 a 35 cada cosa, como en `Cornerman`). El rival hace lo mismo
// con la suya, que sale de su ranking: nadie juega con ventaja por tener
// esquina, solo por tenerla mejor o por elegir mejor.
//
// Solo lo usa la pantalla de la pelea: el motor, solo, no habla en la esquina,
// así que las medias calibradas contra la UFC (DATABASE_AUDIT.md) no se mueven.
//
// Medido en 1.500 peleas entre dos 72 iguales, aplicando el mismo consejo en
// cada descanso: con la mejor esquina, respira 56%, presión 52%, sin riesgos
// 52% y ajuste 53%; sin esquina, entre 50% y 51%. El aguante pesa mucho en el
// motor: por eso respira da poco aire y cuesta forma.
//
// Sin interfaz (test/esquina_test.dart).
import 'dart:math';

import 'disciplinas.dart';
import 'voz_de_deporte.dart';

enum ConsejoDeEsquina { respira, presion, cuidado, ajuste }

String nombreDelConsejo(ConsejoDeEsquina c) => switch (c) {
      ConsejoDeEsquina.respira => 'Respira',
      ConsejoDeEsquina.presion => 'A por él',
      ConsejoDeEsquina.cuidado => 'Sin riesgos',
      ConsejoDeEsquina.ajuste => 'Ajuste',
    };

String descripcionDelConsejo(ConsejoDeEsquina c) => switch (c) {
      ConsejoDeEsquina.respira => 'Recupera aire, pero el asalto lo pelea más medido.',
      ConsejoDeEsquina.presion => 'Rinde más este asalto, pero gasta gasolina cada minuto.',
      ConsejoDeEsquina.cuidado => 'Guardia cerrada: él acierta menos, tú arriesgas menos.',
      ConsejoDeEsquina.ajuste => 'Lo que la esquina ha leído del rival. Poco, y gratis.',
    };

/// Lo que se oye en la esquina, para la narración. [distintaDe]: la que
/// acaba de decir la otra esquina, para no repetirla. [deporte]: el de la noche,
/// si no es MMA, que habla de lo suyo. [aFavor]: los asaltos que se llevan de
/// ventaja (negativo, de menos); null antes de empezar, que nadie va ganando.
String fraseDelConsejo(ConsejoDeEsquina c, Random rng, {String? distintaDe, Deporte? deporte, int? aFavor}) {
  // Un deporte que se cuenta como la jaula no trae frases suyas.
  final List<String> suyas = deporte == null ? const [] : VozDeDeporte.frases(deporte, 'esq.${c.name}');
  final List<String> todas = suyas.isNotEmpty ? suyas : switch (c) {
    ConsejoDeEsquina.respira => const [
        'Respira. Por la nariz. Vuelve a tu distancia.',
        'Tranquilo, recupera. Este asalto, con cabeza.',
        'Aire. Hielo en la nuca. Ahora sales y trabajas el jab.',
      ],
    ConsejoDeEsquina.presion => const [
        '¡Las tarjetas no te favorecen! ¡Ve a buscarla!',
        '¡Ahora! ¡Ponle contra la reja y no le dejes respirar!',
        '¡Necesitas el final! ¡Todo lo que tengas!',
      ],
    ConsejoDeEsquina.cuidado => const [
        'Vas por delante. Manos arriba y no regales nada.',
        'Lo tienes. No te expongas: entra, golpea y sal.',
        'Ni un error. Que sea él quien tenga que arriesgar.',
      ],
    ConsejoDeEsquina.ajuste => const [
        'Baja la mano izquierda cuando lanza la derecha. Ahí está.',
        'Cambia de nivel: está esperando arriba.',
        'Su patada viene siempre después del jab. Cuéntalo.',
      ],
  };
  // Nadie va por delante antes de empezar, ni por detrás quien va ganando.
  final List<String> ciertas = [
    for (final f in todas)
      if (!(_vaGanando.hasMatch(f) && (aFavor ?? 0) <= 0) && !(_vaPerdiendo.hasMatch(f) && (aFavor ?? 0) >= 0)) f,
  ];
  final List<String> frases = ciertas.isEmpty ? todas : ciertas;
  final int i = rng.nextInt(frases.length);
  return frases[i] == distintaDe ? frases[(i + 1) % frases.length] : frases[i];
}

final RegExp _vaGanando = RegExp(r'por delante|Lo tienes|Lo llevas|Vas ganando|Ya está ganada');
final RegExp _vaPerdiendo = RegExp(r'por detrás|no te favorecen|Necesitas el final|Solo queda esto');

/// La calidad de una esquina, de 0 a 1, por lo que cura y recupera.
double calidadDeEsquina(int cura, int aguante) => ((cura + aguante) / 60).clamp(0.0, 1.0);

/// La esquina del rival sale de su ranking, con la misma escala que usa el
/// motor en el taburete.
double calidadDeEsquinaPorRango(int rango) {
  final int cura = rango == 0 ? 18 : rango <= 3 ? 14 : rango <= 8 ? 10 : rango <= 15 ? 5 : 0;
  final int aguante = rango == 0 ? 25 : rango <= 3 ? 20 : rango <= 8 ? 14 : rango <= 15 ? 7 : 0;
  return calidadDeEsquina(cura, aguante);
}

/// Lo que haría una esquina sensata: [asaltosAFavor] es asaltos tuyos menos
/// suyos, [aguante] de 0 a 100 y [quedan] los asaltos que faltan.
ConsejoDeEsquina consejoRecomendado({required int asaltosAFavor, required double aguante, required int quedan}) {
  if (aguante < 45) return ConsejoDeEsquina.respira;
  if (asaltosAFavor < 0) return ConsejoDeEsquina.presion;
  if (asaltosAFavor > 0 && quedan <= 1) return ConsejoDeEsquina.cuidado;
  if (asaltosAFavor >= 2) return ConsejoDeEsquina.cuidado;
  return ConsejoDeEsquina.ajuste;
}

/// Lo que hace el consejo durante el asalto siguiente.
class EfectoDelConsejo {
  /// Aguante que se recupera al momento.
  final int aguante;

  /// Salud que se recupera al momento, en cabeza, cuerpo y piernas.
  final int cura;

  /// Multiplica la forma propia durante el asalto.
  final double formaPropia;

  /// Multiplica la forma del rival durante el asalto.
  final double formaRival;

  /// Aguante que se gasta de más en cada minuto del asalto.
  final double desgaste;

  const EfectoDelConsejo({
    this.aguante = 0,
    this.cura = 0,
    this.formaPropia = 1.0,
    this.formaRival = 1.0,
    this.desgaste = 0,
  });
}

/// El efecto de [c] con una esquina de calidad [calidad] (0 a 1). La visión de
/// pelea [vision] decide cuánto aprovecha el peleador un ajuste táctico.
EfectoDelConsejo efectoDelConsejo(ConsejoDeEsquina c, double calidad, {int vision = 70}) {
  final double q = calidad.clamp(0.0, 1.0);
  return switch (c) {
    ConsejoDeEsquina.respira =>
      EfectoDelConsejo(aguante: (1 + 2 * q).round(), formaPropia: 0.975),
    ConsejoDeEsquina.presion => EfectoDelConsejo(formaPropia: 1.04 + 0.04 * q, desgaste: 0.5),
    ConsejoDeEsquina.cuidado => EfectoDelConsejo(formaPropia: 0.99, formaRival: 0.975 - 0.025 * q),
    ConsejoDeEsquina.ajuste =>
      EfectoDelConsejo(formaPropia: 1.0 + (0.01 + 0.03 * q) * (vision / 100).clamp(0.4, 1.0)),
  };
}
