/// Lo que viaja entre el móvil y el servidor: una pelea calculada hasta un
/// asalto. Lo usan los dos (y la práctica), así que no puede haber dos cuentas
/// distintas. Sin interfaz.
library;

import '../esquina.dart';
import '../fight_engine.dart';
import '../firma.dart';
import 'guion_pelea.dart';
import 'pelea_online.dart';
import 'reglas_online.dart';

/// Los nombres que guarda la base de datos, en el orden de [Tactic].
const List<String> kTacticas = ['equilibrado', 'ko', 'derribo', 'distancia'];

Map<String, dynamic> fichaAJson(FichaOnline f) =>
    {'nombre': f.nombre, 'estilo': f.estilo.name, 'atributos': f.atributos};

FichaOnline fichaDeJson(Map<String, dynamic> j) => FichaOnline(
      j['nombre'] as String,
      EstiloOnline.values.byName(j['estilo'] as String),
      [for (final v in j['atributos'] as List) (v as num).toInt()],
    );

Map<String, String> eleccionAJson(Eleccion e) =>
    {'tactica': kTacticas[e.tactica.index], 'consejo': e.consejo.name};

LadoOnline _ladoDeJson(Map<String, dynamic>? j) {
  if (j == null) return const LadoOnline();
  return LadoOnline([
    for (final e in (j['elecciones'] as List? ?? const []))
      e == null
          ? null
          : (
              tactica: Tactic.values[kTacticas.indexOf(e['tactica'] as String)],
              consejo: ConsejoDeEsquina.values.byName(e['consejo'] as String),
            ),
  ], (j['maquinaDesde'] as num?)?.toInt());
}

List<double> _b(Barras b) => [b.cabeza, b.cuerpo, b.piernas, b.aire];
Barras _bDe(dynamic l) => (
      cabeza: (l[0] as num).toDouble(),
      cuerpo: (l[1] as num).toDouble(),
      piernas: (l[2] as num).toDouble(),
      aire: (l[3] as num).toDouble(),
    );
List<int> _enteros(dynamic l) => [for (final v in l as List) (v as num).toInt()];

Map<String, dynamic> resultadoAJson(ResultadoOnline r) => {
      'terminada': r.terminada,
      'ganador': r.ganador,
      'metodo': r.metodo,
      'asalto': r.asalto,
      'segundoFinal': r.segundoFinal,
      'arma': r.arma?.name,
      'fotogramas': [
        for (final f in r.fotogramas)
          [
            f.asalto, f.minuto, [_b(f.antes[0]), _b(f.antes[1])], [_b(f.despues[0]), _b(f.despues[1])],
            f.golpes, f.fallados, f.zonas, f.intentosDeDerribo, f.derribos, f.sumisiones, f.caidas,
            f.posicion.index, f.mandaA ? 1 : 0,
          ],
      ],
    };

ResultadoOnline resultadoDeJson(Map<String, dynamic> j) => ResultadoOnline(
      [
        for (final f in j['fotogramas'] as List)
          (
            asalto: (f[0] as num).toInt(),
            minuto: (f[1] as num).toInt(),
            antes: [_bDe(f[2][0]), _bDe(f[2][1])],
            despues: [_bDe(f[3][0]), _bDe(f[3][1])],
            golpes: _enteros(f[4]),
            fallados: _enteros(f[5]),
            zonas: [_enteros(f[6][0]), _enteros(f[6][1])],
            intentosDeDerribo: _enteros(f[7]),
            derribos: _enteros(f[8]),
            sumisiones: _enteros(f[9]),
            caidas: _enteros(f[10]),
            posicion: FightState.values[(f[11] as num).toInt()],
            mandaA: f[12] == 1,
          ),
      ],
      j['terminada'] as bool,
      j['ganador'] as String?,
      j['metodo'] as String? ?? '',
      (j['asalto'] as num).toInt(),
      segundoFinal: (j['segundoFinal'] as num?)?.toInt() ?? 0,
      arma: j['arma'] == null ? null : ArmaDeFinal.values.byName(j['arma'] as String),
    );

/// Calcula la pelea hasta un asalto. Entra {a, b, semilla, ladoA, ladoB,
/// hasta} y sale {resultado, guion}.
Map<String, dynamic> calcularPelea(Map<String, dynamic> p) {
  final FichaOnline a = fichaDeJson(p['a'] as Map<String, dynamic>);
  final FichaOnline b = fichaDeJson(p['b'] as Map<String, dynamic>);
  final int semilla = (p['semilla'] as num).toInt();
  final ResultadoOnline r = pelearOnline(a, b,
      semilla: semilla,
      ladoA: _ladoDeJson(p['ladoA'] as Map<String, dynamic>?),
      ladoB: _ladoDeJson(p['ladoB'] as Map<String, dynamic>?),
      hastaAsalto: (p['hasta'] as num).toInt());
  return {
    'resultado': resultadoAJson(r),
    'guion': [for (final s in guionDe(r, a, b, semilla)) s.aLista()],
  };
}
