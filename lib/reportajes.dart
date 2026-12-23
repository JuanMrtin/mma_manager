// Los reportajes: alguien se pone a mirar el archivo de este mundo y cuenta un
// reinado, una rivalidad, un gimnasio, una época, un adiós o lo que recuerda un
// antiguo rival tuyo. Se guarda de qué va; lo que dice se escribe al abrirlo,
// así que siempre es lo que pasó y con los nombres de hoy.
//
//   · Nada inventado: si el archivo no lo sabe, no sale.
//   · Puede ir de cualquiera: de ti, de quien te ganó o de un sitio que cerró.
//   · El que va de ti trae gente; el que va de otro, a los suyos.
//
// Sin interfaz (test/reportajes_test.dart). La pantalla, en
// lib/phone/reportaje_ui.dart.
import 'dart:math';

import 'aficion.dart';
import 'archivo.dart';
import 'caracter.dart';
import 'eras.dart';
import 'fighter.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_del_mundo.dart';
import 'historia_de_la_partida.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'peso.dart' show nombrePeso;
import 'que_fue_de.dart';
import 'realismo_config.dart';
import 'tu_gente.dart';

enum TipoDeReportaje { reinado, rivalidad, gimnasio, epoca, adios, entrevista, dondeEstan, promotora, escuela }

/// Lo que dijiste cuando te llamaron para hablar de otro.
enum TuVoz { ninguna, bien, verdad, callas }

class Reportaje {
  final TipoDeReportaje tipo;
  final int a, b;
  final String org, peso, donde;
  final int desde, hasta, cuando;
  TuVoz voz;
  bool leido;

  Reportaje(this.tipo, {this.a = 0, this.b = 0, this.org = '', this.peso = '', this.donde = '', this.desde = 0, this.hasta = 0, required this.cuando, this.voz = TuVoz.ninguna, this.leido = false});

  String get huella => switch (tipo) {
        TipoDeReportaje.dondeEstan => '${tipo.name}|${cuando ~/ 60}',
        TipoDeReportaje.epoca => '${tipo.name}|$desde',
        _ => '${tipo.name}|$a|$b|$org|$peso|$donde',
      };

  List<Object> toRow() => [tipo.name, a, b, org, peso, donde, desde, hasta, cuando, voz.index, leido ? 1 : 0];

  static Reportaje? fromRow(Object? r) {
    if (r is! List || r.length < 11) return null;
    final t = TipoDeReportaje.values.where((x) => x.name == r[0]).firstOrNull;
    int n(int i) => (r[i] as num?)?.toInt() ?? 0;
    return t == null
        ? null
        : Reportaje(t,
            a: n(1), b: n(2), org: '${r[3]}', peso: '${r[4]}', donde: '${r[5]}', desde: n(6), hasta: n(7), cuando: n(8),
            voz: TuVoz.values[n(9).clamp(0, TuVoz.values.length - 1)], leido: n(10) == 1);
  }
}

/// Un trozo del reportaje. Lo que va entre comillas lo dice alguien.
class Trozo {
  final String titulo;
  final List<String> lineas;
  const Trozo(this.titulo, this.lineas);
}

const int kReportajes = 40;

League? _liga(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull;

/// Cómo acabó, para ir dentro de una frase: las siglas se quedan como son.
String _enFrase(String metodo) {
  final String s = metodoEnPalabras(metodo);
  return s.length < 2 || s.substring(0, 2) == s.substring(0, 2).toUpperCase() ? s : s[0].toLowerCase() + s.substring(1);
}

extension ReportajesDeLaPartida on Manager {
  List<Reportaje> get reportajes => laHistoria.reportajes;
  bool get conReportajes => opciones.realismo.activo(Sistema.documentales) && opciones.realismo.activo(Sistema.archivo);

  // ── DE QUÉ SE HABLA ───────────────────────────────────────────────────────

  /// Todo lo que hoy daría para un reportaje y aún no se ha contado, con lo que
  /// interesa cada cosa.
  List<(Reportaje, double)> get temas {
    final Set<String> ya = {for (final r in reportajes) r.huella};
    final List<(Reportaje, double)> l = [];
    void pon(Reportaje r, double peso) {
      if (!ya.contains(r.huella)) l.add((r, peso));
    }

    final int hoy = mesDeHoy;
    double fama(String org) => (_liga(org)?.prestige ?? 0) / 40;
    bool tuyo(int id) => id == tuId || esDeLosTuyos(id);

    for (final r in reinadosDelMundo) {
      if ((_liga(r.org)?.prestige ?? 0) < 55 || (r.defensas < 3 && r.meses(hoy) < 30)) continue;
      pon(Reportaje(TipoDeReportaje.reinado, a: r.quien, org: r.org, peso: r.peso, desde: r.desde, hasta: r.hasta, cuando: hoy),
          fama(r.org) + r.defensas / 4 + (tuyo(r.quien) ? 2 : 0));
    }
    // Dos que se han visto con un cinturón delante dos veces o más.
    final Map<(int, int), List<Hecho>> parejas = {};
    for (final h in archivo.hechos) {
      if (h.quien.length < 2 || !_hayPelea(h)) continue;
      final int a = h.quien[0], b = h.quien[1];
      (parejas[a < b ? (a, b) : (b, a)] ??= []).add(h);
    }
    for (final e in parejas.entries) {
      final noches = _nochesDe(e.value);
      final (int a, int b) = e.key;
      final bool mia = a == tuId || b == tuId;
      if (noches.length < 2 || noches.last.cuando - noches.first.cuando < 4) continue;
      pon(Reportaje(TipoDeReportaje.rivalidad, a: mia ? tuId : a, b: mia ? (a == tuId ? b : a) : b, desde: noches.first.cuando, hasta: noches.last.cuando, cuando: hoy),
          noches.length + (mia ? 3 : fama(noches.last.org)));
    }
    for (final g in gimnasiosDelMundo.casas.values) {
      if (g.campeones.length >= 2) {
        pon(Reportaje(TipoDeReportaje.gimnasio, donde: g.clave, cuando: hoy), g.campeones.length / 2 + (tuCasa?.clave == g.clave ? 2 : 0) + (g.abierto ? 0 : 1.5));
      }
    }
    for (final h in archivo.hechos) {
      if (h.tipo == TipoDeHecho.retirada && h.importancia >= 3 && hoy - h.cuando <= 8 && h.quien.first != tuId) {
        pon(Reportaje(TipoDeReportaje.adios, a: h.quien.first, org: h.org, peso: h.peso, cuando: hoy), 3 + (tuyo(h.quien.first) ? 3 : 0));
      }
      if (h.tipo == TipoDeHecho.organizacion && h.datos['que'] == 'quiebra' && hoy - h.cuando >= 12) {
        pon(Reportaje(TipoDeReportaje.promotora, org: h.org, desde: h.cuando, cuando: hoy), 1.5 + fama(h.org));
      }
    }
    if (archivo.hechos.isNotEmpty) {
      final int primero = archivo.hechos.map((h) => h.ano).reduce(min);
      for (int a = primero; a + 5 <= hoy ~/ 12; a += 5) {
        pon(Reportaje(TipoDeReportaje.epoca, desde: a, hasta: a + 4, cuando: hoy), 1.5);
      }
    }
    for (final id in {for (final z in linajes.lazos) if (z.titulos.isNotEmpty) z.maestro}) {
      if (linajes.alumnosDe(id).where((z) => z.titulos.isNotEmpty).length >= 2) {
        pon(Reportaje(TipoDeReportaje.escuela, a: id, cuando: hoy), 2 + (id == tuId ? 3 : 0));
      }
    }
    // Quien te ganó o a quien ganaste, cuando ya se puede hablar de ello.
    for (final h in archivo.de(tuId)) {
      if (h.tipo != TipoDeHecho.pelea || hoy - h.cuando < 36 || h.quien.length < 2 || !h.quien.take(2).contains(tuId)) continue;
      final int el = h.quien.first == tuId ? h.quien[1] : h.quien.first;
      if (nombreDeId(el).isNotEmpty) pon(Reportaje(TipoDeReportaje.entrevista, a: el, b: tuId, desde: h.cuando, cuando: hoy), 1.2 + h.importancia / 4);
    }
    if (losQuePasaron.where((q) => !q.pelea).length >= 4) pon(Reportaje(TipoDeReportaje.dondeEstan, cuando: hoy), 3);
    return l;
  }

  static bool _hayPelea(Hecho h) => h.tipo == TipoDeHecho.pelea || h.tipo == TipoDeHecho.titulo || h.tipo == TipoDeHecho.defensa;

  /// Una por noche: el cinturón y la pelea de ese día son la misma.
  static List<Hecho> _nochesDe(Iterable<Hecho> l) {
    final Map<int, Hecho> por = {};
    for (final h in l) {
      if (_hayPelea(h)) por[h.cuando] = por[h.cuando]?.tipo == TipoDeHecho.pelea ? por[h.cuando]! : h;
    }
    return por.values.toList()..sort((a, b) => a.cuando.compareTo(b.cuando));
  }

  void mesDeLosReportajes() {
    if (!conReportajes) return;
    final Random r = Random((mesDeHoy * 9973) ^ (archivo.siguiente * 31) ^ 11);
    final int cada = opciones.realismo.modoDe(Sistema.documentales) == Modo.simplificado ? 9 : 20;
    if (r.nextInt(100) >= cada) return;
    final l = temas;
    if (l.isEmpty) return;
    double t = r.nextDouble() * l.fold(0.0, (a, x) => a + x.$2);
    Reportaje elegido = l.last.$1;
    for (final (x, w) in l) {
      if ((t -= w) < 0) {
        elegido = x;
        break;
      }
    }
    publicarReportaje(elegido);
  }

  /// Sale, y se nota: quien sale gana gente.
  void publicarReportaje(Reportaje x) {
    if (trozosDe(x).length < 2) return;
    reportajes.insert(0, x);
    if (reportajes.length > kReportajes) reportajes.removeLast();
    for (final id in {x.a, x.b}) {
      final Pena? p = id <= 0 ? null : aficion.de(TipoDePena.persona, '$id');
      if (p != null) p.fiel = min(97, p.fiel + 3);
    }
    final bool deTi = x.a == tuId || x.b == tuId || (x.tipo == TipoDeReportaje.gimnasio && x.donde == tuCasa?.clave);
    if (!deTi && !esDeLosTuyos(x.a) && !esDeLosTuyos(x.b)) return;
    if (deTi && peleasTu) currentFighter.gainFollowers(1500 + currentFighter.socialMediaFollowers ~/ 200);
    alBuzon('A fondo', '${tituloDe(x)}\nEstá en Prensa, en la sección A fondo.', tipo: 'prensa');
  }

  // ── CÓMO SE TITULA ────────────────────────────────────────────────────────

  String tituloDe(Reportaje x) {
    final String a = nombreDeId(x.a), b = nombreDeId(x.b);
    final bool par = (x.a + x.cuando).isEven;
    return switch (x.tipo) {
      TipoDeReportaje.reinado => par ? 'Los años de $a' : 'El cinturón que no cambiaba de manos',
      TipoDeReportaje.rivalidad => par ? '$a y $b no han terminado' : 'Lo de $a con $b',
      TipoDeReportaje.gimnasio => 'Lo que salió de ${gimnasiosDelMundo.casas[x.donde]?.nombre ?? ''}',
      TipoDeReportaje.epoca => 'Cinco años: de ${x.desde} a ${x.hasta}',
      TipoDeReportaje.adios => par ? 'La última vez de $a' : 'Lo que deja $a',
      TipoDeReportaje.entrevista => par ? '$a se acuerda de aquella noche' : 'Una tarde hablando con $a',
      TipoDeReportaje.dondeEstan => '¿Dónde están ahora?',
      TipoDeReportaje.promotora => 'El día que cerró ${siglasDeOrg(x.org)}',
      TipoDeReportaje.escuela => 'La mano de $a',
    };
  }

  /// La línea de debajo.
  String pieDe(Reportaje x) => switch (x.tipo) {
        TipoDeReportaje.reinado => 'El ${nombrePeso(x.peso).toLowerCase()} de ${siglasDeOrg(x.org)}, contado por los que lo intentaron.',
        TipoDeReportaje.rivalidad => 'Dos nombres que ya no se pueden decir por separado.',
        TipoDeReportaje.gimnasio => 'Un local, mucha gente y unos cuantos cinturones.',
        TipoDeReportaje.epoca => 'Quién mandó, qué cerró y cómo se ganaba entonces.',
        TipoDeReportaje.adios => 'Una carrera entera, de la primera noche a la última.',
        TipoDeReportaje.entrevista => 'Ha pasado tiempo suficiente para contarlo.',
        TipoDeReportaje.dondeEstan => 'Los que se cruzaron con ${nombreDeId(tuId)}, años después.',
        TipoDeReportaje.promotora => 'Un almacén, unas cajas y un cinturón que nadie fue a buscar.',
        TipoDeReportaje.escuela => 'Los campeones pasan. Quien los hizo sigue en la esquina.',
      };

  // ── LO QUE CUENTA ─────────────────────────────────────────────────────────

  /// El reportaje entero, sacado hoy del archivo.
  List<Trozo> trozosDe(Reportaje x) {
    final l = switch (x.tipo) {
      TipoDeReportaje.reinado => _elReinado(x),
      TipoDeReportaje.rivalidad => _laRivalidad(x),
      TipoDeReportaje.gimnasio => _elGimnasio(x),
      TipoDeReportaje.epoca => _laEpoca(x),
      TipoDeReportaje.adios => _elAdios(x),
      TipoDeReportaje.entrevista => _laEntrevista(x),
      TipoDeReportaje.dondeEstan => _dondeEstan(),
      TipoDeReportaje.promotora => _laPromotora(x),
      TipoDeReportaje.escuela => _laEscuela(x),
    };
    final voz = _tuVoz(x);
    return [for (final t in l) if (t.lineas.any((s) => s.isNotEmpty)) Trozo(t.titulo, [for (final s in t.lineas) if (s.isNotEmpty) s]), ?voz];
  }

  Trozo? _tuVoz(Reportaje x) {
    final String tu = nombreDeId(tuId), el = nombreDeId(x.a == tuId ? x.b : x.a);
    if (el.isEmpty) return null;
    return switch (x.voz) {
      TuVoz.ninguna => null,
      TuVoz.bien => Trozo('Habla $tu', ['«Con $el nunca supe si iba ganando hasta que levantaban la mano.»', 'Lo dice despacio, y se queda mirando el suelo.']),
      TuVoz.verdad => Trozo('Habla $tu', ['«Era bueno. Y era insoportable. Las dos cosas, el mismo día.»', 'A $el no le han dejado ver esta parte antes de publicarla.']),
      TuVoz.callas => Trozo('Una silla vacía', ['$tu no quiso hablar para este reportaje.']),
    };
  }

  String _ahora(int id) {
    if (id == tuId) return '';
    final q = queFueDe(id);
    return q == null ? '' : q.que;
  }

  ReinadoDelMundo? _suReinado(Reportaje x) => reinadosDelMundo.where((r) => r.quien == x.a && r.org == x.org && r.peso == x.peso && r.desde == x.desde).firstOrNull;

  List<Trozo> _elReinado(Reportaje x) {
    final ReinadoDelMundo? r = _suReinado(x);
    if (r == null) return const [];
    final String a = nombreDeId(x.a), org = siglasDeOrg(x.org), antes = nombreDeId(r.a);
    final retos = [
      for (final h in archivo.de(x.a))
        if (h.tipo == TipoDeHecho.defensa && h.org == x.org && h.peso == x.peso && h.quien.first == x.a && h.cuando >= r.desde && (r.hasta == 0 || h.cuando <= r.hasta) && h.quien.length > 1) h,
    ];
    final int anos = r.meses(mesDeHoy) ~/ 12;
    return [
      Trozo('Cómo empezó', [
        antes.isEmpty ? 'En ${r.desde ~/ 12} el cinturón no tenía dueño. $a se lo quedó.' : 'En ${r.desde ~/ 12}, $a le quitó el cinturón a $antes.',
        r.metodo.isEmpty ? '' : 'Acabó así: ${_enFrase(r.metodo)}.',
        'Nadie pensó que fuera a durar.',
      ]),
      Trozo('Los que lo intentaron', [
        for (final h in retos.take(6)) '${nombreDeId(h.quien[1])} lo intentó en ${h.ano}.',
        retos.isEmpty && r.defensas > 0 ? 'Lo defendió ${r.defensas} veces.' : '',
        retos.length > 6 ? 'Y hubo más.' : '',
      ]),
      Trozo(r.hasta == 0 ? 'Todavía' : 'La noche que se acabó', [
        r.hasta == 0
            ? 'Sigue siendo suyo. Lleva ${anos < 1 ? 'menos de un año' : anos == 1 ? 'un año' : '$anos años'} con él.'
            : r.quienSeLoQuita > 0
                ? '${nombreDeId(r.quienSeLoQuita)} se lo quitó en ${r.hasta ~/ 12}.'
                : 'Lo dejó en ${r.hasta ~/ 12} sin que nadie se lo quitara.',
        eternos.esta(x.a, x.org) ? 'Su nombre está en el muro de los Eternos de $org.' : '',
        r.hasta == 0 ? '' : _ahora(x.a),
      ]),
    ];
  }

  List<Trozo> _laRivalidad(Reportaje x) {
    final String a = nombreDeId(x.a), b = nombreDeId(x.b);
    final todo = archivo.entre(x.a, x.b);
    final noches = _nochesDe(todo);
    int ga = 0, gb = 0;
    final List<String> l = [];
    for (final h in noches) {
      if (h.datos.containsKey('r')) {
        l.add('En ${h.ano} no ganó nadie.');
        continue;
      }
      h.quien.first == x.a ? ga++ : gb++;
      l.add('En ${h.ano} ganó ${nombreDeId(h.quien.first)}.');
    }
    if (l.length < 2) return const [];
    final bocas = [for (final h in todo) if (h.tipo == TipoDeHecho.provocacion || h.tipo == TipoDeHecho.respeto || h.tipo == TipoDeHecho.desplante) h];
    return [
      Trozo('Las noches', [...l.take(6), ga == gb ? 'Van iguales. Por eso no se acaba.' : ga > gb ? 'En la cuenta gana $a.' : 'En la cuenta gana $b.']),
      Trozo('Fuera de la jaula', [
        for (final h in bocas.reversed.take(3))
          switch (h.tipo) {
            TipoDeHecho.provocacion => 'En ${h.ano}, ${nombreDeId(h.quien.first)} habló de más.',
            TipoDeHecho.respeto => 'En ${h.ano}, ${nombreDeId(h.quien.first)} tendió la mano.',
            _ => 'En ${h.ano}, ${nombreDeId(h.quien.first)} dejó al otro esperando.',
          },
        bocas.isEmpty ? 'Nunca se han dicho una palabra más alta que otra. Eso da más miedo.' : '',
      ]),
      for (final id in [x.a, x.b]) Trozo('${nombreDeId(id)}, ahora', [_ahora(id)]),
    ];
  }

  List<Trozo> _elGimnasio(Reportaje x) {
    final GimnasioVivo? g = gimnasiosDelMundo.casas[x.donde];
    if (g == null || g.campeones.isEmpty) return const [];
    return [
      Trozo('El local', [
        'Abrió en ${g.fundado}, en ${g.ciudad}. Lo puso en pie ${g.fundador}.',
        g.nombreDelDueno == g.fundador ? 'Sigue siendo suyo.' : 'Hoy lo lleva ${g.nombreDelDueno}.',
      ]),
      Trozo('Los que salieron de allí', [
        for (final c in g.campeones.reversed.take(6)) '${nombreDeId(c.$1)} ganó el cinturón de ${siglasDeOrg(c.$3)} en ${c.$2 ~/ 12}.',
      ]),
      Trozo(g.abierto ? 'Hoy' : 'La persiana', [
        g.abierto ? 'Entrenan allí ${g.gente.length}. A las siete de la mañana ya hay alguien esperando a que abran.' : 'Cerró en ${g.cerrado ~/ 12}. En la puerta queda la marca del cartel.',
      ]),
    ];
  }

  List<Trozo> _laEpoca(Reportaje x) {
    final Epoca e = epocaDe(reinadosDelMundo, archivo.hechos, x.desde, x.hasta, grandes: {for (final l in availableLeagues) if (l.prestige >= 55) l.acronym}, hoy: mesDeHoy);
    return [
      Trozo('Los que mandaron', [
        for (final n in e.nombres.take(4))
          if (nombreDeId(n.$1).isNotEmpty) n.$3 == 0 ? '${nombreDeId(n.$1)}: sin defensas.' : n.$3 == 1 ? '${nombreDeId(n.$1)}: una defensa.' : '${nombreDeId(n.$1)}: ${n.$3} defensas.',
      ]),
      Trozo('Cómo se ganaba', [
        if (e.cambios > 0) 'Hubo ${e.cambios} cambios de campeón en las grandes.',
        if (e.cambios > 0) 'De cada cien cinturones, ${e.ko} se ganaron por KO y ${e.sumision} por sumisión.',
      ]),
      Trozo('Lo que ya no está', [for (final o in e.cayeron.take(5)) 'Cerró ${siglasDeOrg(o)}.']),
    ];
  }

  List<Trozo> _elAdios(Reportaje x) {
    final String a = nombreDeId(x.a);
    final Hecho? adios = archivo.de(x.a).where((h) => h.tipo == TipoDeHecho.retirada).lastOrNull;
    if (adios == null) return const [];
    final Object edad = adios.datos['e'] ?? '?', record = adios.datos['rec'] ?? '?';
    final suyos = [for (final r in reinadosDelMundo) if (r.quien == x.a) r];
    final Hecho? contigo = archivo.entre(tuId, x.a).where((h) => contarlo(h, x.a).isNotEmpty).lastOrNull;
    return [
      Trozo('Los números', [
        'Lo deja a los $edad años, con $record.',
        for (final r in suyos.take(4))
          r.defensas == 0
              ? 'Fue campeón de ${siglasDeOrg(r.org)} en ${r.desde ~/ 12}.'
              : r.defensas == 1
                  ? 'Fue campeón de ${siglasDeOrg(r.org)} en ${r.desde ~/ 12}. Lo defendió una vez.'
                  : 'Fue campeón de ${siglasDeOrg(r.org)} en ${r.desde ~/ 12}. Lo defendió ${r.defensas} veces.',
        suyos.isEmpty ? 'Nunca tuvo un cinturón de los grandes. Tampoco le hizo falta para que le conocieran.' : '',
      ]),
      Trozo('Los que estuvieron', [
        for (final z in linajes.maestrosDe(x.a).take(2)) 'Le enseñó ${nombreDeId(z.maestro)}.',
        for (final z in linajes.alumnosDe(x.a).take(3)) 'Enseñó a ${nombreDeId(z.alumno)}.',
        contigo == null ? '' : 'Se cruzó con ${nombreDeId(tuId)} en ${contigo.ano}.',
      ]),
      Trozo('Y ahora qué', [
        personalidad(x.a)[Rasgo.humildad] >= 55 ? '«No quiero un homenaje. Quiero dormir.»' : '«Me vais a echar de menos. Y con razón.»',
        persona(x.a) != null ? 'No aguantó mucho en casa: ha vuelto a pelear.' : '$a apagó la luz del vestuario al salir.',
      ]),
    ];
  }

  List<Trozo> _laEntrevista(Reportaje x) {
    final Hecho? h = archivo.entre(tuId, x.a).where((h) => h.tipo == TipoDeHecho.pelea && h.cuando == x.desde).lastOrNull;
    if (h == null) return const [];
    final String tu = nombreDeId(tuId), el = nombreDeId(x.a);
    final Personalidad p = personalidad(x.a);
    final bool nadie = h.datos.containsKey('r'), gano = !nadie && h.quien.first == x.a;
    final bool titulo = h.datos.containsKey('t'), rencor = relacion(x.a, tuId).rivalidad >= 55;
    final String como = _enFrase('${h.datos['m'] ?? ''}');
    return [
      Trozo('Aquella noche', [
        nadie ? 'En ${h.ano}, $el y $tu pelearon y no ganó nadie.' : gano ? 'En ${h.ano}, $el le ganó a $tu.' : 'En ${h.ano}, $el perdió con $tu.',
        nadie || como.isEmpty ? '' : 'Acabó así: $como.',
        titulo ? 'Había un cinturón en juego.' : '',
      ]),
      Trozo('Lo que recuerda', [
        nadie
            ? '«Los dos levantamos la mano. Los dos sabíamos que no.»'
            : gano
                ? (p[Rasgo.ego] >= 60 ? '«Lo vi en su cara en el primer minuto. Ya estaba hecho.»' : '«Gané, y al día siguiente no podía ni abrir una botella. Nadie cuenta eso.»')
                : (p[Rasgo.ego] >= 60 ? '«Me resbalé. Mirad el vídeo. Me resbalé.»' : '«Entrené cuatro meses para que me sobrara el último asalto. No hubo último asalto que me sobrara.»'),
        rencor ? 'Cuando sale el nombre de $tu, mira hacia la ventana.' : 'Dice el nombre de $tu sin levantar la voz.',
      ]),
      Trozo('Hoy', [
        _ahora(x.a),
        rencor
            ? '«¿Si le daría la mano? Pregúntame otra cosa.»'
            : p[Rasgo.competitividad] >= 62
                ? '«Otra más. Aunque fuera en un garaje.»'
                : '«Le mandé un mensaje en Navidad. No lo cuentes.»',
      ]),
    ];
  }

  List<Trozo> _dondeEstan() => [
        for (final q in losQuePasaron.where((q) => !q.pelea).take(5))
          Trozo(nombreDeId(q.id), [q.que, q.contigo]),
      ];

  List<Trozo> _laPromotora(Reportaje x) {
    final ultimos = [
      for (final r in reinadosDelMundo)
        if (r.org == x.org && r.desde <= x.desde && (r.hasta == 0 || r.hasta >= x.desde - 1)) r,
    ];
    final String org = siglasDeOrg(x.org);
    return [
      Trozo('El final', ['$org cerró en ${x.desde ~/ 12}.', 'La última velada se montó con la mitad de las luces.']),
      Trozo('Los últimos campeones', [for (final r in ultimos.take(6)) '${nombreDeId(r.quien)} · ${nombrePeso(r.peso)}']),
      for (final id in {for (final r in ultimos.take(4)) r.quien}) Trozo('${nombreDeId(id)}, ahora', [_ahora(id)]),
    ];
  }

  List<Trozo> _laEscuela(Reportaje x) {
    final suyos = [for (final z in linajes.alumnosDe(x.a)) if (z.titulos.isNotEmpty) z];
    if (suyos.length < 2) return const [];
    final de = linajes.maestrosDe(x.a);
    return [
      Trozo('Los suyos', [
        for (final z in suyos.take(6)) z.titulos.length == 1 ? '${nombreDeId(z.alumno)}: un cinturón.' : '${nombreDeId(z.alumno)}: ${z.titulos.length} cinturones.',
      ]),
      Trozo('De quién aprendió', [
        for (final z in de.take(2)) z.donde.isEmpty ? 'A él le enseñó ${nombreDeId(z.maestro)}.' : 'A él le enseñó ${nombreDeId(z.maestro)}, en ${z.donde}.',
        de.isEmpty ? 'Dice que a él no le enseñó nadie. En su gimnasio se ríen.' : '',
      ]),
      Trozo('Lo que dicen', [personalidad(x.a)[Rasgo.paciencia] >= 50 ? '«No te grita nunca. Es peor.»' : '«Te grita hasta cuando lo haces bien.»']),
    ];
  }
}
