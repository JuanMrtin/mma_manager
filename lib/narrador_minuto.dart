// El narrador del minuto: lo que pasa dentro de cada minuto de la pelea, en
// varias líneas con su segundo, además de la acción principal que cuenta el
// motor.
//
// Aviso del jugador (diciembre de 2026): "que cada minuto de la pelea puedan
// pasar varias cosas: MINUTO 1, jab y patada, intento de derribo exitoso, se
// intenta kimura, se levanta... y muchas más acciones comentadas en texto,
// incluso aunque sea que estén manteniendo la distancia, midiendo".
//
// Solo cuenta: lee cómo cambiaron los contadores del motor en el minuto
// (golpes limpios por zona, lanzados, derribos, posición, aguante) y elige
// frases del banco (`tool/bancos/narrador.py`). Tiene su propio azar: no toca
// el del motor, así que los resultados de las peleas no cambian. Sin UI.
import 'dart:math';

import 'azar.dart';
import 'fight_engine.dart';
import 'fighter.dart';
import 'narrador_banco.dart';
import 'variador.dart';
import 'voz_de_deporte.dart';

/// De qué va una línea: la pantalla le pone icono y color.
enum TipoDeLinea {
  /// Se estudian, fintas, nadie conecta.
  estudio,

  /// Golpes de pie o en el clinch.
  golpe,

  /// Derribos, posiciones y golpes en el suelo.
  suelo,

  /// Lo que cuenta el motor: la acción principal, las faltas, el final.
  motor,

  /// La grada, la esquina, el cansancio, la sangre, el reloj.
  ambiente,
}

class LineaDelMinuto {
  final String texto;
  final TipoDeLinea tipo;

  /// A favor de quién: 1 del lado A (tú), -1 del B, 0 de nadie.
  final int lado;

  /// El segundo del minuto (0-59) en que pasa.
  final int segundo;

  const LineaDelMinuto(this.texto, this.tipo, this.lado, this.segundo);
}

/// Cómo estaban los contadores del motor antes del minuto.
class FotoDelMinuto {
  final int golpesA, golpesB, lanzadosA, lanzadosB;
  final int derribosA, derribosB, intentosA, intentosB;
  final List<int> zonasA, zonasB;
  final FightState estado;
  final bool iniciativaA;
  final int asalto, minuto;

  FotoDelMinuto.de(FightEngine e)
    : golpesA = e.sigStrikesA,
      golpesB = e.sigStrikesB,
      lanzadosA = e.sigLanzadosA,
      lanzadosB = e.sigLanzadosB,
      derribosA = e.takedownsA,
      derribosB = e.takedownsB,
      intentosA = e.derribosIntentadosA,
      intentosB = e.derribosIntentadosB,
      zonasA = List<int>.of(e.zonasA),
      zonasB = List<int>.of(e.zonasB),
      estado = e.currentState,
      iniciativaA = e.aHasInitiative,
      asalto = e.currentRound,
      minuto = e.currentMinute;
}

class NarradorDelMinuto {
  final Variador _v;
  final Random _r;

  NarradorDelMinuto([Random? r]) : _r = r ?? nuevoAzar(), _v = Variador.suelto(r);

  /// Lo que ya se ha dicho del daño ("a-cabeza", "b-piernas"...): una vez.
  final Set<String> _danoDicho = {};

  /// Golpes limpios de A menos los de B en los minutos anteriores, el último
  /// al final: para ver cuándo cambia la pelea.
  final List<int> _ventajas = [];

  /// Cómo estaba todo al empezar el asalto: para su resumen.
  FotoDelMinuto? _alEmpezarElAsalto;

  /// Lo que ya se ha recordado (cada cosa, una vez) y en qué asalto cayó
  /// por primera vez cada uno (0, tú; 1, el otro).
  final Set<String> _recordado = {};
  final List<int> _primeraCaida = [0, 0];

  /// Las palabras con las que el motor cuenta un derribo o que alguien se
  /// levanta: si ya lo dice, no se repite. La narración del motor sale
  /// siempre en español (se traduce al pintarla).
  static final RegExp _diceDerribo = RegExp(r'derrib|sprawl|pierna|defiende|lona|suelo', caseSensitive: false);
  static final RegExp _diceQueSeLevanta = RegExp(r'de\spie|levant|separa|vuelven\sal\scentro', caseSensitive: false);

  /// La etiqueta de tiempo del motor, "[R1 | 03:00] ", que ahora dice la
  /// cabecera del minuto.
  static final RegExp _etiqueta = RegExp(r'^\[R\d+\s\|\s\d+:\d+\]\s*');

  /// Quien cuenta la noche si no es de MMA (`FightEngine.voz`).
  VozDeDeporte? _voz;
  String _na = '', _nb = '';

  /// Cómo se llama en cada deporte lo que en MMA es [clave].
  static const Map<String, String> _enSuDeporte = {
    'n.estudio': 'estudio',
    'n.estudio.patadas': 'estudio',
    'n.cabeza.poco': 'cabeza',
    'n.patada.cabeza': 'cabeza',
    'n.cabeza.mucho': 'combo',
    'n.cuerpo.poco': 'cuerpo',
    'n.cuerpo.mucho': 'cuerpo',
    'n.patada.cuerpo': 'cuerpo',
    'n.piernas.poco': 'piernas',
    'n.piernas.mucho': 'piernas',
    'n.paliza': 'paliza',
    'n.cruce': 'cruce',
    'n.falla': 'falla',
    'n.sangre': 'sangre',
    'n.final.asalto': 'final.asalto',
    'n.grada': 'grada',
  };

  /// Una frase para [clave]: la de su deporte y, si no la tiene, una de las de
  /// todos que no hable de otro.
  String _frase(String clave, [List<String> args = const []]) {
    final VozDeDeporte? voz = _voz;
    if (voz == null) return fraseDeBanco(_v, kBancoNarrador, kBancoNarradorHuecos, clave, args);
    // Las de su deporte pueden nombrar siempre a los dos.
    final List<String> dos = switch (args) { [] => [_na, _nb], [final x] => [x, x == _na ? _nb : _na], _ => args };
    if (voz.di(_enSuDeporte[clave] ?? '', dos) case final String f) return f;
    final List<String> l = kBancoNarrador[clave]!;
    String f = '';
    for (int k = 0; k < l.length * 2; k++) {
      final int i = _v.indice(clave, l.length);
      f = rellenarHuecos(l[i], kBancoNarradorHuecos['$clave#$i'], args);
      if (ajenaA(voz.deporte, l[i]) == null) return f;
    }
    return f;
  }

  bool _p(double prob) => _r.nextDouble() < prob;

  /// Las líneas del minuto que acaba de jugar [e], con [antes] la foto de
  /// antes de jugarlo y [textoDelMotor] lo que devolvió `playNextMinute`.
  List<LineaDelMinuto> narrar({
    required FotoDelMinuto antes,
    required FightEngine e,
    required Fighter a,
    required Fighter b,
    required String textoDelMotor,
    bool boxeo = false,
    bool kick = false,
    Tactic tacticaA = Tactic.balanced,
    Tactic tacticaB = Tactic.balanced,
  }) {
    final bool mma = !boxeo && !kick;
    _voz = mma ? null : e.voz;
    if (antes.minuto == 1 || _alEmpezarElAsalto?.asalto != antes.asalto) _alEmpezarElAsalto = antes;
    final String na = _na = a.name, nb = _nb = b.name;
    final List<String> lineasDelMotor = [
      for (final String l in textoDelMotor.split('\n'))
        if (l.replaceFirst(_etiqueta, '').trim().isNotEmpty) l.replaceFirst(_etiqueta, '').trim(),
    ];
    final String motor = textoDelMotor.toLowerCase();
    final bool acabada = e.isFinished;

    final int dA = e.sigStrikesA - antes.golpesA, dB = e.sigStrikesB - antes.golpesB;
    final int fallaA = (e.sigLanzadosA - antes.lanzadosA) - dA, fallaB = (e.sigLanzadosB - antes.lanzadosB) - dB;
    final int tdA = e.takedownsA - antes.derribosA, tdB = e.takedownsB - antes.derribosB;
    final int intA = e.derribosIntentadosA - antes.intentosA, intB = e.derribosIntentadosB - antes.intentosB;
    final List<int> zA = [for (int i = 0; i < 3; i++) e.zonasA[i] - antes.zonasA[i]];
    final List<int> zB = [for (int i = 0; i < 3; i++) e.zonasB[i] - antes.zonasB[i]];

    final FightState e0 = antes.estado, e1 = e.currentState;
    final bool suelo0 = _esSuelo(e0), suelo1 = _esSuelo(e1);

    final List<(String, TipoDeLinea, int)> previo = [], despues = [];

    // Cómo empieza el minuto: de pie, midiéndose; en el clinch; en el suelo.
    (String, TipoDeLinea, int)? relleno() {
      if (e0 == FightState.standing) {
        final List<String> args = _r.nextBool() ? [na, nb] : [nb, na];
        final String clave = mma && _p(0.2)
            ? 'n.estudio.mma'
            : !boxeo && _p(0.2)
            ? 'n.estudio.patadas'
            : 'n.estudio';
        return (_frase(clave, args), TipoDeLinea.estudio, 0);
      }
      if (e0 == FightState.clinch) {
        return (_frase('n.clinch', antes.iniciativaA ? [na, nb] : [nb, na]), TipoDeLinea.golpe, 0);
      }
      final bool arribaA = antes.iniciativaA;
      return (_frase('n.suelo', arribaA ? [na, nb] : [nb, na]), TipoDeLinea.suelo, arribaA ? 1 : -1);
    }

    final bool tranquilo = dA + dB == 0 && tdA + tdB == 0 && intA + intB == 0;
    if (tranquilo || _p(0.5)) previo.add(relleno()!);

    // Los intentos de derribo que se defienden, si la acción principal fue
    // otra. Un derribo que entra siempre lo cuenta el motor.
    if (mma && !_diceDerribo.hasMatch(motor)) {
      if (intA > tdA && _p(0.75)) previo.add((_frase('n.derribo.defendido', [na, nb]), TipoDeLinea.suelo, -1));
      if (intB > tdB && _p(0.75)) previo.add((_frase('n.derribo.defendido', [nb, na]), TipoDeLinea.suelo, 1));
    }

    // Los golpes de cada uno: en el suelo (desde arriba o desde abajo), en el
    // clinch (cortos) o de pie (por zonas). Todos antes de la acción
    // principal, que es la que cambia la posición. Si los dos pegan mucho,
    // solo el que más se lo lleva; el otro, lo justo.
    final bool enSuelo = suelo0;
    final bool enClinch = e0 == FightState.clinch;
    final bool arribaA = antes.iniciativaA;
    final bool mandaA = dA >= dB;
    final List<(String, TipoDeLinea, int)> golpes = [
      if (dA > 0)
        _golpes(
          na,
          nb,
          mandaA ? dA : min(dA, 3),
          zA,
          recibe: dB,
          enSuelo: enSuelo,
          arriba: arribaA,
          clinch: enClinch,
          boxeo: boxeo,
          lado: 1,
        ),
      if (dB > 0)
        _golpes(
          nb,
          na,
          mandaA ? min(dB, 3) : dB,
          zB,
          recibe: dA,
          enSuelo: enSuelo,
          arriba: !arribaA,
          clinch: enClinch,
          boxeo: boxeo,
          lado: -1,
        ),
    ];
    // Se agarran: el árbitro los separa, o en su deporte se pelea ahí.
    if (_voz case final VozDeDeporte v when !acabada && _p(0.22)) {
      final List<String> args = _r.nextBool() ? [na, nb] : [nb, na];
      if (v.di(v.tiene('clinch') && _p(0.7) ? 'clinch' : 'arbitro', args) case final String f) {
        previo.add((f, TipoDeLinea.golpe, 0));
      }
    }
    if (dA >= 2 && dB >= 2 && !enSuelo && !enClinch && (dA - dB).abs() <= 3 && _p(0.6)) {
      golpes
        ..clear()
        ..add((_frase('n.cruce', _r.nextBool() ? [na, nb] : [nb, na]), TipoDeLinea.golpe, 0));
    }
    if (!enSuelo && !enClinch && golpes.length < 2) {
      if (fallaA >= 4 && _p(0.4)) golpes.add((_frase('n.falla', [na, nb]), TipoDeLinea.golpe, -1));
      if (fallaB >= 4 && _p(0.4)) golpes.add((_frase('n.falla', [nb, na]), TipoDeLinea.golpe, 1));
    }
    // Una paliza no deja hablar al otro.
    if (max(dA, dB) >= 10 && min(dA, dB) <= max(dA, dB) ~/ 4 && golpes.length == 2) golpes.removeAt(mandaA ? 1 : 0);
    golpes.shuffle(_r);
    previo.addAll(golpes);

    // Lo que pidió la esquina, de vez en cuando, si se pelea de pie.
    if (e0 == FightState.standing && previo.length < 3 && _p(0.3)) {
      final List<(String, TipoDeLinea, int)> planes = [
        if (_plan(tacticaA, mma) case final String c) (_frase(c, [na, nb]), TipoDeLinea.estudio, 1),
        if (_plan(tacticaB, mma) case final String c) (_frase(c, [nb, na]), TipoDeLinea.estudio, -1),
      ];
      if (planes.isNotEmpty) previo.insert(0, planes[_r.nextInt(planes.length)]);
    }

    // Cambia la pelea: quien llevaba dos minutos recibiendo da la vuelta.
    final int ventaja = dA - dB;
    if (_ventajas.length >= 2 && !acabada && !enSuelo && !suelo1) {
      final int antesDos = _ventajas[_ventajas.length - 1] + _ventajas[_ventajas.length - 2];
      final bool reaccionaA = antesDos <= -6 && ventaja >= 4;
      final bool reaccionaB = antesDos >= 6 && ventaja <= -4;
      if ((reaccionaA || reaccionaB) && _p(0.8)) {
        // Antes de sus golpes, que son los que lo cuentan.
        previo.insert(previo.length - golpes.length,
            (_frase('n.remonta', reaccionaA ? [na, nb] : [nb, na]), TipoDeLinea.golpe, reaccionaA ? 1 : -1));
      }
    }
    _ventajas.add(ventaja);

    // Se levanta sin que el motor lo diga.
    // (Al acabar el asalto se vuelve de pie sin que nadie se levante.)
    final bool otroAsalto = e.currentRound != antes.asalto;
    if (suelo0 && !suelo1 && !acabada && !otroAsalto && !_diceQueSeLevanta.hasMatch(motor)) {
      final bool abajoA = !antes.iniciativaA;
      despues.add((_frase('n.arriba', [abajoA ? na : nb]), TipoDeLinea.suelo, abajoA ? 1 : -1));
    }

    // El daño que se acumula: cuando una barra baja de su raya (la cabeza,
    // de la mitad; el cuerpo y las piernas, que bajan menos, del 70), se dice
    // una vez. Solo uno por minuto, el de quien más lo sufre.
    if (!acabada) {
      final List<(String, double, String, String, int)> zonas = [
        ('a-cabeza', a.currentHeadHealth / 50, 'n.dano.cabeza', na, -1),
        ('a-cuerpo', a.currentBodyHealth / 70, 'n.dano.cuerpo', na, -1),
        if (!boxeo) ('a-piernas', a.currentLegHealth / 70, 'n.dano.piernas', na, -1),
        ('b-cabeza', b.currentHeadHealth / 50, 'n.dano.cabeza', nb, 1),
        ('b-cuerpo', b.currentBodyHealth / 70, 'n.dano.cuerpo', nb, 1),
        if (!boxeo) ('b-piernas', b.currentLegHealth / 70, 'n.dano.piernas', nb, 1),
      ]..sort((x, y) => x.$2.compareTo(y.$2));
      for (final (String id, double salud, String clave, String quien, int lado) in zonas) {
        if (salud >= 1 || _danoDicho.contains(id)) continue;
        _danoDicho.add(id);
        despues.add((_frase(clave, [quien, quien == na ? nb : na]), TipoDeLinea.ambiente, lado));
        break;
      }
    }

    // El ambiente, si la pelea sigue: uno como mucho.
    if (!acabada) {
      final List<(String, TipoDeLinea, int)> ambiente = [];
      final bool ultimo = antes.minuto >= e.minutosPorAsalto;
      if (ultimo && _p(0.7)) {
        final bool deA = e.sigStrikesA >= e.sigStrikesB ? _p(0.35) : _p(0.65);
        ambiente.add((_frase('n.final.asalto', [deA ? na : nb]), TipoDeLinea.ambiente, 0));
      }
      if (a.currentStamina < 30 && _p(0.5)) ambiente.add((_frase('n.cansado', [na]), TipoDeLinea.ambiente, -1));
      if (b.currentStamina < 30 && _p(0.5)) ambiente.add((_frase('n.cansado', [nb]), TipoDeLinea.ambiente, 1));
      if (e.isBleedingA && _p(0.3)) ambiente.add((_frase('n.sangre', [na]), TipoDeLinea.ambiente, -1));
      if (e.isBleedingB && _p(0.3)) ambiente.add((_frase('n.sangre', [nb]), TipoDeLinea.ambiente, 1));
      if (dA + dB >= 12 && _p(0.5)) ambiente.add((_frase('n.grada'), TipoDeLinea.ambiente, 0));
      if (ambiente.isEmpty && _p(0.12)) {
        ambiente.add((_frase('n.esquina', [_r.nextBool() ? na : nb]), TipoDeLinea.ambiente, 0));
      }
      if (ambiente.isNotEmpty) despues.add(ambiente[_r.nextInt(ambiente.length)]);
    }

    // Lo que se recuerda: una cosa como mucho por minuto. Lo de antes de la
    // pelea, al empezar; lo de esta noche, cuando vuelve a pasar.
    if (e.knockdownsA > 0 && _primeraCaida[1] == 0) _primeraCaida[1] = antes.asalto;
    if (e.knockdownsB > 0 && _primeraCaida[0] == 0) _primeraCaida[0] = antes.asalto;
    final (String, TipoDeLinea, int)? deAntes = acabada ? null : _recuerdoDeAntes(antes, e, a, b, mma);
    final (String, TipoDeLinea, int)? deHoy = acabada || deAntes != null ? null : _recuerdoDeHoy(e, na, nb, mma);
    final int sitioDelRecuerdo = deAntes != null || deHoy != null ? 1 : 0;

    // Tres líneas al menos: si el minuto ha dado poco, se mide (o se trabaja
    // en el clinch o en el suelo). El banco no repite la frase.
    for (int k = 0; k < 2 && !acabada && previo.length + despues.length + lineasDelMotor.length < 3; k++) {
      previo.insert(0, relleno()!);
    }

    // Seis líneas como mucho, contando las del motor (y el recuerdo).
    while (previo.length + despues.length + lineasDelMotor.length > 6 - sitioDelRecuerdo && previo.length + despues.length > 1) {
      if (despues.length > 1) {
        despues.removeAt(0);
      } else if (previo.length > 1) {
        previo.removeAt(0);
      } else {
        break;
      }
    }

    if (deAntes != null) previo.insert(0, deAntes);
    if (deHoy != null) despues.add(deHoy);

    // Se acaba el asalto (y la pelea sigue): sus números, al final.
    final FotoDelMinuto? inicio = _alEmpezarElAsalto;
    final (String, TipoDeLinea, int)? resumen = otroAsalto && !acabada && inicio != null
        ? _resumen(antes.asalto, inicio, e, na, nb, mma)
        : null;

    final List<(String, TipoDeLinea, int)> todas = [
      ...previo,
      for (final String l in lineasDelMotor) (l, TipoDeLinea.motor, 0),
      ...despues,
      ?resumen,
    ];

    // Los segundos, en orden. Si la pelea acabó en este minuto, lo último
    // pasa en el segundo del final.
    final int tope = acabada && e.segundoFinal > 0 ? ((e.segundoFinal - 1) % 60).clamp(4, 59) : 58;
    final List<int> segundos = [for (int i = 0; i < todas.length; i++) 2 + _r.nextInt(max(1, tope - 2))]..sort();
    if (acabada && e.segundoFinal > 0 && segundos.isNotEmpty) segundos[segundos.length - 1] = tope;
    if (resumen != null) segundos[segundos.length - 1] = 59;
    for (int i = 1; i < segundos.length; i++) {
      if (segundos[i] <= segundos[i - 1]) segundos[i] = min(59, segundos[i - 1] + 1);
    }
    return [for (int i = 0; i < todas.length; i++) LineaDelMinuto(todas[i].$1, todas[i].$2, todas[i].$3, segundos[i])];
  }

  /// Lo que se sabe al sonar la campana (en la jaula: el récord y los cruces
  /// son los de MMA) y, al empezar un asalto, la caída del anterior.
  (String, TipoDeLinea, int)? _recuerdoDeAntes(FotoDelMinuto antes, FightEngine e, Fighter a, Fighter b, bool mma) {
    final String na = a.name, nb = b.name;
    (String, TipoDeLinea, int)? di(String id, String clave, List<String> args, int lado) {
      if (!_recordado.add(id)) return null;
      return (_frase(clave, args), TipoDeLinea.ambiente, lado);
    }

    if (antes.asalto > 1 && antes.minuto == 1) {
      for (final int caido in const [1, 0]) {
        if (_primeraCaida[caido] != antes.asalto - 1) continue;
        final (String, TipoDeLinea, int)? l = di('cayo-$caido', 'n.memoria.cayo',
            caido == 1 ? [na, nb, '${antes.asalto - 1}'] : [nb, na, '${antes.asalto - 1}'], caido == 1 ? 1 : -1);
        if (l != null) return l;
      }
    }
    if (!mma || e.deporte != null || antes.asalto != 1 || antes.minuto > 2) return null;

    // Los cruces anteriores, del más reciente al más antiguo.
    final List<FightRecord> cruces = [for (final r in a.history) if (r.opponentName == nb && r.result != 'NC') r];
    if (cruces.length >= 2) {
      final (String, TipoDeLinea, int)? l = di('cruces', 'n.memoria.saga', [na, nb, '${cruces.length}'], 0);
      if (l != null) return l;
    } else if (cruces.length == 1) {
      final (String clave, int lado) = switch (cruces.first.result) {
        'L' => ('n.memoria.revancha.perdio', -1),
        'W' => ('n.memoria.revancha.gano', 1),
        _ => ('n.memoria.revancha.empate', 0),
      };
      final (String, TipoDeLinea, int)? l = di('cruces', clave, [na, nb], lado);
      if (l != null) return l;
    }
    for (final (Fighter x, Fighter y, int lado) in [(a, b, 1), (b, a, -1)]) {
      if (x.losses == 0 && x.wins >= 5) {
        final (String, TipoDeLinea, int)? l = di('invicto-$lado', 'n.memoria.invicto', [x.name, y.name], lado);
        if (l != null) return l;
      }
      final FightRecord? ultima = x.history.isEmpty ? null : x.history.first;
      if (ultima != null && ultima.result == 'L' && isFinishMethod(ultima.method)) {
        final (String, TipoDeLinea, int)? l = di('parado-$lado', 'n.memoria.vieneko', [x.name, y.name], lado);
        if (l != null) return l;
      }
      if (x.winStreak >= 4 && !_recordado.contains('invicto-$lado')) {
        final (String, TipoDeLinea, int)? l = di('racha-$lado', 'n.memoria.racha', [x.name, y.name, '${x.winStreak}'], lado);
        if (l != null) return l;
      }
    }
    return null;
  }

  /// Lo de esta noche que ya es costumbre: con los contadores del motor.
  (String, TipoDeLinea, int)? _recuerdoDeHoy(FightEngine e, String na, String nb, bool mma) {
    for (final (int lado, String quien, String otro, int caidas, int derribos, List<int> zonas) in [
      (1, na, nb, e.knockdownsA, e.takedownsA, e.zonasA),
      (-1, nb, na, e.knockdownsB, e.takedownsB, e.zonasB),
    ]) {
      final List<(bool, String, String, int)> cosas = [
        (caidas >= 2, 'otravez', 'n.memoria.otravez', caidas),
        (mma && derribos >= 3, 'derribos', 'n.memoria.derribos', derribos),
        (mma && zonas[2] >= 12, 'piernas', 'n.memoria.piernas', zonas[2]),
        (zonas[1] >= 14, 'cuerpo', 'n.memoria.cuerpo', zonas[1]),
      ];
      for (final (bool pasa, String id, String clave, int cuantos) in cosas) {
        if (!pasa || !_recordado.add('$id-$lado')) continue;
        return (_frase(clave, [quien, otro, '$cuantos']), TipoDeLinea.ambiente, lado);
      }
    }
    return null;
  }

  (String, TipoDeLinea, int) _golpes(
    String quien,
    String otro,
    int n,
    List<int> zonas, {
    required int recibe,
    required bool enSuelo,
    required bool arriba,
    required bool clinch,
    required bool boxeo,
    required int lado,
  }) {
    final List<String> args = [quien, otro];
    if (enSuelo) {
      return (_frase(arriba ? 'n.suelo.golpes' : 'n.suelo.abajo', args), TipoDeLinea.suelo, lado);
    }
    if (clinch && !boxeo) return (_frase('n.clinch.golpes', args), TipoDeLinea.golpe, lado);
    if (n >= 10 && recibe <= n ~/ 4) return (_frase('n.paliza', args), TipoDeLinea.golpe, lado);
    // La zona en la que más pegó.
    int zona = 0;
    for (int i = 1; i < 3; i++) {
      if (zonas[i] > zonas[zona]) zona = i;
    }
    final bool mucho = n >= 4;
    final String clave = switch (zona) {
      2 when !boxeo => mucho ? 'n.piernas.mucho' : 'n.piernas.poco',
      1 when !boxeo && !mucho && _p(0.45) => 'n.patada.cuerpo',
      1 => mucho ? 'n.cuerpo.mucho' : 'n.cuerpo.poco',
      _ when !boxeo && !mucho && _p(0.15) => 'n.patada.cabeza',
      _ => mucho ? 'n.cabeza.mucho' : 'n.cabeza.poco',
    };
    return (_frase(clave, args), TipoDeLinea.golpe, lado);
  }

  /// La clave de lo que pidió la esquina con [t], si pide algo.
  static String? _plan(Tactic t, bool mma) => switch (t) {
    Tactic.seekKnockout => 'n.plan.presion',
    Tactic.takedownHeavy when mma => 'n.plan.derribo',
    Tactic.keepDistance => 'n.plan.distancia',
    _ => null,
  };

  /// Los números del asalto [asalto], de [inicio] a ahora.
  (String, TipoDeLinea, int) _resumen(int asalto, FotoDelMinuto inicio, FightEngine e, String na, String nb, bool mma) {
    final int gA = e.sigStrikesA - inicio.golpesA, gB = e.sigStrikesB - inicio.golpesB;
    final int tA = e.takedownsA - inicio.derribosA, tB = e.takedownsB - inicio.derribosB;
    final List<String> args = ['$asalto', na, '$gA', nb, '$gB'];
    final String texto = mma && tA + tB > 0
        ? _frase('n.resumen.derribos', [...args, '$tA', '$tB'])
        : _frase('n.resumen', args);
    return (texto, TipoDeLinea.ambiente, gA > gB ? 1 : (gB > gA ? -1 : 0));
  }

  static bool _esSuelo(FightState s) => s != FightState.standing && s != FightState.clinch;
}
