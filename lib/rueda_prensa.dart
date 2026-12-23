// La rueda de prensa de después de una gran pelea, traída de Draft to Glory. Solo
// sale cuando hay algo que contar: un título, una rivalidad, unas tarjetas
// polémicas o una gran victoria. Cada respuesta enseña lo que va a costar antes de
// elegirla, y lo que dices se publica.
import 'dart:math';

import 'medios.dart';

enum SituacionPrensa { robo, regalo, tituloGanado, tituloPerdido, rivalidad, granVictoria, defensa }

class RespuestaPrensa {
  final String texto;
  final int prensa;
  final int moral;
  final int seguidores;

  /// Lo que publican al día siguiente. `{yo}` y `{rival}` se rellenan.
  final String titular;

  const RespuestaPrensa({
    required this.texto,
    required this.titular,
    this.prensa = 0,
    this.moral = 0,
    this.seguidores = 0,
  });

  /// Las respuestas que encienden al rival lo dejan pendiente.
  bool get calienta => seguidores > 0 && prensa < 0;
}

class PreguntaPrensa {
  final String periodista;
  final String medio;
  final String pregunta;
  final List<RespuestaPrensa> respuestas;

  const PreguntaPrensa({
    required this.periodista,
    required this.medio,
    required this.pregunta,
    required this.respuestas,
  });
}

/// ¿Hay rueda de prensa? `null` si la pelea no da para tanto.
SituacionPrensa? situacionTrasPelea({
  required bool polemica,
  required bool gano,
  required bool empate,
  required bool ganoTitulo,
  required bool perdioTitulo,
  required bool esRival,
  required bool finalizo,
  required int rangoRival,
  bool retuvoTitulo = false,
  bool eresCampeon = false,
}) {
  if (polemica) return gano ? SituacionPrensa.regalo : SituacionPrensa.robo;
  if (ganoTitulo) return SituacionPrensa.tituloGanado;
  if (perdioTitulo) return SituacionPrensa.tituloPerdido;
  // Aviso del jugador: "muchas veces me sale para pedir la pelea por el
  // cinturón y ya lo tengo". Al campeón se le pregunta por el siguiente.
  if (retuvoTitulo) return SituacionPrensa.defensa;
  if (esRival && !empate) return SituacionPrensa.rivalidad;
  if (gano && eresCampeon) return finalizo ? SituacionPrensa.defensa : null;
  if (gano && finalizo && rangoRival <= 5) return SituacionPrensa.granVictoria;
  return null;
}

/// Quién pregunta: quienes firman en la prensa (lib/medios.dart), menos los que
/// solo hacen vídeos o humor.
final List<(String, String)> _periodistas = [
  for (final m in kMedios)
    if (m.id != kCreadorMmarc && m.id != 'platano') (m.firmas.first, m.nombre),
];

PreguntaPrensa preguntaPara(SituacionPrensa s, Random rng) {
  final List<(String, List<RespuestaPrensa>)> banco = _banco[s]!;
  final (String pregunta, List<RespuestaPrensa> respuestas) = banco[rng.nextInt(banco.length)];
  final (String periodista, String medio) = _periodistas[rng.nextInt(_periodistas.length)];
  return PreguntaPrensa(periodista: periodista, medio: medio, pregunta: pregunta, respuestas: respuestas);
}

const Map<SituacionPrensa, List<(String, List<RespuestaPrensa>)>> _banco = {
  SituacionPrensa.robo: [
    (
      'Casi toda la prensa te daba ganador. ¿Te han robado la pelea?',
      [
        RespuestaPrensa(
          texto: 'Sí. Que los jueces expliquen esas tarjetas.',
          prensa: -2, moral: 2, seguidores: 18000,
          titular: '{yo} carga contra los jueces tras la decisión ante {rival}',
        ),
        RespuestaPrensa(
          texto: 'No debo dejarlo en manos de los jueces. Me lo apunto.',
          prensa: 4, moral: 1,
          titular: '{yo} no pone excusas: "No debí dejarlo en manos de los jueces"',
        ),
        RespuestaPrensa(
          texto: 'Quiero la revancha, y la quiero ya.',
          prensa: 1, moral: 3, seguidores: 9000,
          titular: '{yo} exige la revancha contra {rival}',
        ),
      ],
    ),
  ],
  SituacionPrensa.regalo: [
    (
      'Muchos creen que perdiste esa pelea. ¿Qué les dices?',
      [
        RespuestaPrensa(
          texto: 'Los jueces han hablado. Mi mano levantada es lo que cuenta.',
          prensa: -4, moral: 1, seguidores: 12000,
          titular: '{yo}, sin complejos: "Mi mano levantada es lo que cuenta"',
        ),
        RespuestaPrensa(
          texto: 'Fue muy igualada. Si {rival} quiere revancha, se la doy.',
          prensa: 4,
          titular: '{yo} ofrece la revancha a {rival} tras las tarjetas polémicas',
        ),
        RespuestaPrensa(
          texto: 'No fue mi mejor noche, tengo mucho que mejorar.',
          prensa: 2, moral: -1,
          titular: '{yo} reconoce que no estuvo a su nivel',
        ),
      ],
    ),
  ],
  SituacionPrensa.tituloGanado: [
    (
      'Nuevo campeón. ¿A quién le dedicas el cinturón?',
      [
        RespuestaPrensa(
          texto: 'A mi equipo y a los que vinieron desde el primer día.',
          prensa: 3, moral: 2,
          titular: '{yo} dedica el cinturón a su equipo',
        ),
        RespuestaPrensa(
          texto: 'A mí. Nadie me regaló nada y ahora todos vienen a por mí.',
          prensa: -2, moral: 3, seguidores: 20000,
          titular: '{yo}, campeón y sin filtro: "Nadie me regaló nada"',
        ),
        RespuestaPrensa(
          texto: 'Esto no ha hecho más que empezar. Quiero defenderlo cuanto antes.',
          prensa: 2, moral: 2, seguidores: 8000,
          titular: '{yo} quiere ser un campeón activo',
        ),
      ],
    ),
  ],
  SituacionPrensa.tituloPerdido: [
    (
      'Has perdido el cinturón. ¿Y ahora qué?',
      [
        RespuestaPrensa(
          texto: '{rival} fue mejor esta noche. Vuelvo al gimnasio.',
          prensa: 4, moral: 1,
          titular: '{yo} felicita a {rival} y promete volver',
        ),
        RespuestaPrensa(
          texto: 'Ese cinturón es mío. Voy a recuperarlo.',
          prensa: 1, moral: 3, seguidores: 9000,
          titular: '{yo} ya piensa en recuperar el cinturón',
        ),
        RespuestaPrensa(
          texto: 'No estaba al cien por cien. No quiero hablar más.',
          prensa: -4, moral: -1,
          titular: '{yo} pone excusas tras perder el título',
        ),
      ],
    ),
  ],
  SituacionPrensa.rivalidad: [
    (
      '¿Ha quedado zanjada la rivalidad con {rival}?',
      [
        RespuestaPrensa(
          texto: 'Hay respeto. Esto termina aquí.',
          prensa: 3, moral: 1,
          titular: '{yo} entierra el hacha con {rival}',
        ),
        RespuestaPrensa(
          texto: 'Ni de lejos. Que se prepare para la siguiente.',
          prensa: -2, moral: 2, seguidores: 16000,
          titular: '{yo} calienta la siguiente pelea con {rival}',
        ),
        RespuestaPrensa(
          texto: 'Ya no pienso en {rival}. Miro más arriba.',
          prensa: 1, moral: 1, seguidores: 5000,
          titular: '{yo} pasa página y mira hacia el título',
        ),
      ],
    ),
  ],
  SituacionPrensa.defensa: [
    (
      'Otra defensa con éxito. ¿Quién es el siguiente?',
      [
        RespuestaPrensa(
          texto: 'El que me pongan. Este cinturón no se esconde de nadie.',
          prensa: 3, moral: 2, seguidores: 8000,
          titular: '{yo} retiene el cinturón y espera al siguiente',
        ),
        RespuestaPrensa(
          texto: 'Quiero una superpelea. Aquí ya no queda nadie para mí.',
          prensa: -2, moral: 2, seguidores: 20000,
          titular: '{yo} pide una superpelea tras retener el cinturón',
        ),
        RespuestaPrensa(
          texto: '{rival} me lo puso difícil. Vuelvo al gimnasio a mejorar.',
          prensa: 4, moral: 1,
          titular: '{yo} reconoce el mérito de {rival}',
        ),
      ],
    ),
  ],
  SituacionPrensa.granVictoria: [
    (
      'Vaya final. ¿Estás listo para pelear por el título?',
      [
        RespuestaPrensa(
          texto: 'Sí. Que me den la oportunidad y lo demuestro.',
          prensa: 2, moral: 2, seguidores: 9000,
          titular: '{yo} pide su oportunidad por el título',
        ),
        RespuestaPrensa(
          texto: 'Paso a paso. Aún tengo mucho que mejorar.',
          prensa: 3, moral: 1,
          titular: '{yo}, con los pies en el suelo tras ganar a {rival}',
        ),
        RespuestaPrensa(
          texto: 'El campeón sabe que voy a por él. No va a poder esconderse.',
          prensa: -2, moral: 2, seguidores: 18000,
          titular: '{yo} llama al campeón tras acabar con {rival}',
        ),
      ],
    ),
    (
      '{rival} llegaba como favorito. ¿Lo veías tan claro?',
      [
        RespuestaPrensa(
          texto: 'Trabajamos ese plan durante semanas. Salió como estaba previsto.',
          prensa: 3, moral: 1,
          titular: '{yo} desvela el plan con el que ganó a {rival}',
        ),
        RespuestaPrensa(
          texto: 'Lo tenía claro desde el pesaje. Se notaba quién quería estar aquí.',
          prensa: -1, moral: 2, seguidores: 12000,
          titular: '{yo} no tiene piedad con {rival}',
        ),
      ],
    ),
  ],
};
