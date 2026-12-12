// El ritmo de los anuncios, sin interfaz: cuándo toca uno a pantalla completa,
// cuándo caduca uno cargado y cuánto se espera para volver a pedirlo. Quien los
// enseña es `AdService` (lib/main.dart).
import 'dart:math';

/// Lo que se descansa entre dos anuncios: también tras uno con recompensa.
const Duration kDescansoEntreAnuncios = Duration(minutes: 4);

/// Los de Google valen una hora; se renuevan antes.
const Duration kVidaDeUnAnuncio = Duration(minutes: 55);

/// Las primeras pausas de una partida (peleas, eventos, meses), sin ninguno a
/// pantalla completa.
const int kPausasSinAnuncios = 2;

/// Probabilidad, de cada cien, del de pantalla completa.
const int kAnuncioTrasGanar = 45;
const int kAnuncioTrasTuEvento = 45;
const int kAnuncioAlPasarElMes = 35;

bool tocaIntersticial({required DateTime ahora, DateTime? ultimo, required int tirada, required int probabilidad}) =>
    (ultimo == null || ahora.difference(ultimo) >= kDescansoEntreAnuncios) && tirada < probabilidad;

bool anuncioCaducado(DateTime? cargado, DateTime ahora) =>
    cargado != null && ahora.difference(cargado) >= kVidaDeUnAnuncio;

/// Tras fallar [veces] seguidas: 15 s, 30 s, 1 min... hasta 5.
Duration esperaParaReintentar(int veces) => Duration(seconds: min(300, 15 * (1 << (veces - 1).clamp(0, 5))));

/// Lo que sube la bolsa con un anuncio tras cada pelea, ganes o pierdas. Antes
/// solo al ganar; el jugador lo quiso "tras cada pelea" (diciembre de 2026).
int pctDeLaBolsa({required bool ganaste}) => ganaste ? 25 : 20;

/// La bolsa con anuncio: [pctDeLaBolsa] de lo cobrado en la pelea.
int bonusDeLaNoche(int cobrado, {bool ganaste = true}) =>
    cobrado < 400 ? 0 : (cobrado * pctDeLaBolsa(ganaste: ganaste) / 100 / 50).round() * 50;

/// El final que se hace viral: otra vez los seguidores que ha dado la pelea,
/// con un suelo para quien empieza y un techo para quien ya es una estrella.
int seguidoresDelViral(int ganados) => max(300, ganados).clamp(300, 120000);

/// Lo que sube la bolsa la rueda de prensa caliente.
const double kBolsaPorRuedaCaliente = 1.05;

/// Lo que rinde de más el plan de pelea tras estudiar el vídeo del rival.
const double kPlanConVideo = 1.3;

/// Los seguidores de una campaña en redes.
int seguidoresDeCampana(int tienes) => (tienes * 0.03).round().clamp(150, 40000);

/// El público de más de una campaña del promotor.
const double kPublicoPorCampana = 1.10;
