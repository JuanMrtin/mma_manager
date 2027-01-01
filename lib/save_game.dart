import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show compute, debugPrint, kIsWeb;
import 'de_sparring.dart';
import 'name_overrides.dart';
import 'compresion_web.dart' if (dart.library.io) 'compresion_io.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'crash_log.dart';
import 'cuenta.dart';
import 'catalogo.dart';
import 'cicatrices.dart';
import 'clausulas.dart';
import 'equipo_tecnico.dart';
import 'tecnicos_de_la_partida.dart';
import 'escenario.dart';
import 'mercado.dart';
import 'opciones_partida.dart';
import 'aspecto.dart';
import 'fighter.dart';
import 'fighter_database.dart' show generateDatabase;
import 'buzon.dart';
import 'arbitros.dart';
import 'cartas.dart';
import 'tu_casa.dart';
import 'ultima_pelea.dart';
import 'citas.dart';
import 'consecuencias.dart';
import 'manager.dart';
import 'titulos.dart';
import 'participaciones.dart';
import 'recurso.dart';
import 'carrera_deportes.dart';
import 'deportistas.dart';
import 'representantes.dart';
import 'establo.dart';
import 'entrenador_pro.dart';
import 'imagen.dart';
import 'en_casa.dart';
import 'mi_canal.dart';
import 'rehabilitacion.dart';
import 'realismo.dart';
import 'despues.dart';
import 'sede.dart';
import 'estadisticas.dart';
import 'grand_prix.dart';
import 'reality.dart';
import 'entrenador.dart';
import 'objetivos.dart';
import 'deberes.dart';
import 'desarrollo.dart';
import 'actuacion.dart';
import 'mensajes.dart';
import 'variador.dart';
import 'videos.dart';
import 'noche.dart';
import 'hitos.dart';
import 'portadas.dart';
import 'cercanos.dart';
import 'vida.dart';
import 'campamento.dart';
import 'nacional.dart';
import 'negociacion.dart';
import 'peso.dart';
import 'premios.dart';
import 'prensa.dart';
import 'league.dart';
import 'agent.dart';
import 'shop.dart';
import 'cuerpo.dart';
import 'gym.dart';
import 'world_sim.dart';
import 'patrimonio.dart';
import 'persona.dart';
import 'archivo.dart';
import 'memoria.dart';
import 'caracter.dart';
import 'historias.dart';
import 'idas_y_vueltas.dart';
import 'gimnasios_de_la_partida.dart';
import 'gimnasios_del_mundo.dart';
import 'aficion.dart';
import 'economia.dart';
import 'oficios.dart';
import 'historia_de_la_partida.dart';
import 'promotoras_del_mundo.dart';
import 'vivir_del_deporte.dart';

class SaveSummary {
  final String fighterName;
  final String nickname;
  final String weightClass;
  final String record;
  final String leagueName;
  final String date;
  final int money;

  SaveSummary({
    required this.fighterName,
    required this.nickname,
    required this.weightClass,
    required this.record,
    required this.leagueName,
    required this.date,
    required this.money,
  });
}

/// El mundo, en texto comprimido. De nivel superior para poder hacerlo en
/// segundo plano con `compute`.
String codificarMundo(Map<String, dynamic> mundo) => comprimirTexto(jsonEncode(mundo));

/// [codificarMundo] fuera del hilo de la pantalla. En la web `compute` va en el
/// mismo hilo: ahí comprime el navegador, que es lo que tardaba. En los tests, a
/// mano: ver [enTestDeFlutter].
Future<String> _codificarMundoFuera(Map<String, dynamic> mundo) => enTestDeFlutter
    ? Future<String>.value(codificarMundo(mundo))
    : kIsWeb
        ? _codificarEnLaWeb(mundo)
        : compute(codificarMundo, mundo);

Future<String> _codificarEnLaWeb(Map<String, dynamic> mundo) async {
  // Un respiro antes, para que la pantalla pinte lo que tenga pendiente.
  await Future<void>.delayed(const Duration(milliseconds: 20));
  return comprimirFuera(jsonEncode(mundo));
}

/// Al revés: el texto guardado del mundo, descomprimido y leído.
Map<String, dynamic> decodificarMundo(String raw) => jsonDecode(descomprimirTexto(raw)) as Map<String, dynamic>;

Future<MundoLeido> _leerEnLaWeb(String raw) async {
  final String texto = await descomprimirFuera(raw);
  return SaveGame._montarMundo(jsonDecode(texto) as Map<String, dynamic>);
}

/// El mundo leído: los peleadores ya montados y el resto de lo guardado.
class MundoLeido {
  /// Lo guardado, sin las filas de los peleadores.
  final Map<String, dynamic> datos;
  final List<Fighter> mundo;

  /// Las promotoras del historial como se guardaron (sin la capa de nombres).
  final List<String> ligas;

  /// Una partida de antes, que no sabía quién era de la base.
  final bool sinMarca;

  /// Los que lo dejaron hace poco y pueden volver.
  final List<EnReserva> reserva;
  const MundoLeido(this.datos, this.mundo, this.ligas, this.sinMarca, [this.reserva = const []]);
}

/// El texto guardado del mundo, hasta los peleadores montados. Sin nada que
/// dependa del estado del juego (la capa de nombres, la base): así se puede
/// hacer en segundo plano con `compute`.
MundoLeido leerMundo(String raw) => SaveGame._montarMundo(decodificarMundo(raw));

/// [leerMundo] fuera del hilo de la pantalla: al continuar la partida, la
/// pantalla se quedaba parada casi un segundo mientras se montaban los once mil
/// peleadores del mundo.
Future<MundoLeido> _leerMundoFuera(String raw) =>
    enTestDeFlutter
        ? Future<MundoLeido>.value(leerMundo(raw))
        : kIsWeb
            ? _leerEnLaWeb(raw)
            : compute(leerMundo, raw);

class SaveGame {
  /// Versión del formato. La partida la lleva escrita para poder migrar.
  /// 3: economía de noviembre de 2026 (los patrocinios se recalculan al cargar).
  /// 4: peso real (el peso corporal de antes no tenía sentido y se reinicia).
  /// 6: patrocinios a escala real (se recalculan a la baja al cargar).
  /// 7: la mesa de negociación (un contrato de antes recibe los términos de su
  /// liga al cargar).
  /// 8: patrocinios de la élite por estatus (se recalculan a la baja al cargar).
  /// 9: los reinados van en lista (`_reinado` lee también los de antes) y las
  /// opciones llevan la configuración de realismo.
  /// 10: cada persona lleva su número (lib/persona.dart); el gimnasio, la
  /// esquina y el técnico van por su clave y no por su sitio en la lista.
  static const int version = 10;

  /// Las ranuras: la de siempre y dos más (compra "Tres partidas a la vez").
  static const int kRanuras = 3;
  static const String _kRanura = 'mma_ranura';
  static int _ranura = 0;
  static int get ranura => _ranura;

  static String _de(String clave, int r) => r == 0 ? clave : '${clave}_r${r + 1}';
  static String get _key => _de('mma_manager_save_v1', _ranura);

  /// El guardado anterior, por si el último queda ilegible.
  static String get _backupKey => _de('mma_manager_save_backup_v1', _ranura);

  /// Marca de "hay una pelea en marcha", para que cerrar la app a mitad de un
  /// combate que se va perdiendo no sirva para repetirlo.
  static String get _peleaKey => _de('mma_manager_fight_running_v1', _ranura);

  /// Cómo acabó esa pelea, si llegó a terminar antes de cerrarse la app.
  static String get _desenlaceKey => _de('mma_manager_fight_result_v1', _ranura);

  /// La partida y el mundo antes de la última derrota (compra "Segunda
  /// oportunidad").
  static String get _segundaKey => _de('mma_manager_segunda_v1', _ranura);
  static String get _segundaMundoKey => _de('mma_manager_segunda_mundo_v1', _ranura);

  /// La última carga tuvo que tirar de la copia de seguridad.
  static bool cargoLaCopia = false;

  /// El mundo va en su propia clave: pesa mucho más que la partida, se escribe
  /// menos a menudo, y si se corrompe la carrera del jugador sigue intacta.
  static String get _worldKey => _de('mma_manager_world_v1', _ranura);

  /// La memoria del mundo (lib/archivo.dart). La partida apunta hasta qué hecho llega: si se vuelve atrás,
  /// lo de después se quita.
  static String get _archivoKey => _de('mma_manager_archivo_v1', _ranura);

  /// La ranura activa, al arrancar.
  static Future<void> cargarRanura() async {
    try {
      final p = await SharedPreferences.getInstance();
      _ranura = (p.getInt(_kRanura) ?? 0).clamp(0, kRanuras - 1);
    } catch (_) {
      _ranura = 0;
    }
  }

  static Future<void> ponerRanura(int r) async {
    _ranura = r.clamp(0, kRanuras - 1);
    _nocheDeLaSegunda = null;
    _antes = null;
    _vigente = null;
    final p = await SharedPreferences.getInstance();
    await p.setInt(_kRanura, _ranura);
  }

  /// Lo que hay en una ranura, sin cambiar la activa.
  static Future<SaveSummary?> resumenDe(int r) async {
    final p = await SharedPreferences.getInstance();
    return _resumen(p.getString(_de('mma_manager_save_v1', r))) ??
        _resumen(p.getString(_de('mma_manager_save_backup_v1', r)));
  }

  // ── SEGUNDA OPORTUNIDAD ──────────────────────────────────────────────────

  static (String, Future<String?>)? _antes;

  /// Cuánto dura la oferta: las tres semanas siguientes a la pelea (cada avance
  /// son dos días).
  static const int kAvancesDeLaSegunda = 11;

  /// La noche de la derrota que se puede repetir, contada como `currentAbsWeek`.
  static int? _nocheDeLaSegunda;

  static int? _nocheDe(String? partida) {
    if (partida == null) return null;
    try {
      final d = jsonDecode(partida) as Map<String, dynamic>;
      return _i(d['week'], 0) + _i(d['month'], 0) * 15 + _i(d['year'], 0) * 180;
    } catch (_) {
      return null;
    }
  }

  /// Si todavía se está a tiempo de repetir esa noche.
  static bool aTiempoDeRepetir(Manager m) {
    final int? noche = _nocheDeLaSegunda;
    return noche == null || m.currentAbsWeek - noche <= kAvancesDeLaSegunda;
  }

  /// Lo de antes que ya está escrito, y la escritura en marcha: al sonar la
  /// campana se guarda ya. Si se queda solo en memoria y la app se cierra a mitad
  /// de la pelea, la derrota cuenta y no hay noche a la que volver.
  static (String, Future<String?>)? _escrito;
  static Future<void> _escribiendo = Future<void>.value();

  /// La partida que manda desde que se usó una segunda oportunidad: las pantallas
  /// de la de antes, al cerrarse, guardaban la suya encima.
  static Manager? _vigente;
  static bool _descartada(Manager m) => _vigente != null && !identical(m, _vigente) && m.idDeCarrera == _vigente!.idDeCarrera;

  /// Justo antes de pelear: cómo estaba todo. Se queda en memoria; solo se
  /// escribe si se pierde. El mundo se pasa a texto en segundo plano: en el
  /// hilo de la pantalla, el salto a la pelea se quedaba trabado.
  ///
  /// La foto del mundo (miles de peleadores) se hace un momento después, con el
  /// cartel ya en pantalla, o al sonar la campana si llega antes: hecha al tocar
  /// "¡A pelear!", el botón tardaba lo que ella. Hasta la pelea nada del mundo
  /// cambia (el rival firmado es una copia y el jugador no está en el mundo; si
  /// lo estuviera, se hace en el acto, antes de los retoques de estilo).
  static void recordarAntesDeLaPelea(Manager m) {
    _antes = null;
    _fotoPendiente = null;
    final String? pelea = m.peleaFirmada;
    if (pelea == null || pelea == m.peleaRepetida) return;
    try {
      final String principal = jsonEncode(_toJson(m));
      if (!m.tieneMundo) {
        _antes = (principal, Future<String?>.value());
        return;
      }
      final Completer<String?> mundo = Completer<String?>();
      bool hecha = false;
      void foto() {
        if (hecha) return;
        hecha = true;
        if (identical(_fotoPendiente, foto)) _fotoPendiente = null;
        try {
          _codificarMundoFuera(_worldToJson(m)).then(mundo.complete, onError: (Object e, StackTrace st) {
            CrashLog.record(e, st, source: 'segunda');
            mundo.complete(''); // no hay foto: esa noche no se ofrece
          });
        } catch (e, st) {
          CrashLog.record(e, st, source: 'segunda');
          mundo.complete('');
        }
      }

      _antes = (principal, mundo.future);
      if (enTestDeFlutter || m.mundo.any((f) => identical(f, m.currentFighter))) {
        foto();
      } else {
        _fotoPendiente = foto;
        Timer(const Duration(milliseconds: 450), foto);
      }
    } catch (e, st) {
      CrashLog.record(e, st, source: 'segunda');
    }
  }

  static void Function()? _fotoPendiente;

  /// Si la foto del mundo de antes de la pelea sigue pendiente, ahora: suena
  /// la campana y desde ahí la pelea ya cuenta.
  static void tomarLaFotoYa() => _fotoPendiente?.call();

  /// Tras la pelea: si se ha perdido, se queda lo de antes; si no, se olvida.
  /// Dice si hay noche a la que volver. Sin nada en memoria (la app se cerró a
  /// mitad), vale lo que se escribió al sonar la campana.
  static Future<bool> cerrarLaPelea({required bool perdida}) async {
    tomarLaFotoYa();
    final antes = _antes;
    _antes = null;
    try {
      await _escribiendo;
      final p = await SharedPreferences.getInstance();
      if (!perdida) {
        await p.remove(_segundaKey);
        await p.remove(_segundaMundoKey);
      } else if (antes != null && !identical(antes, _escrito)) {
        await _escribirLoDeAntes(antes);
      }
      _escrito = null;
      return p.containsKey(_segundaKey);
    } catch (e, st) {
      CrashLog.record(e, st, source: 'segunda');
      return false;
    }
  }

  static Future<void> _escribirLoDeAntes((String, Future<String?>) antes) async {
    final String partida = _segundaKey, suMundo = _segundaMundoKey;
    try {
      final p = await SharedPreferences.getInstance();
      final String? mundo = await antes.$2;
      if (mundo == '') {
        await p.remove(partida);
        await p.remove(suMundo);
        return;
      }
      // El mundo delante: con la partida ya escrita, la noche está entera.
      if (mundo == null) {
        await p.remove(suMundo);
      } else {
        await p.setString(suMundo, mundo);
      }
      await p.setString(partida, antes.$1);
      _nocheDeLaSegunda = _nocheDe(antes.$1);
      _escrito = antes;
    } catch (e, st) {
      CrashLog.record(e, st, source: 'segunda');
    }
  }

  /// Si hay una derrota a la que volver. Con una pelea en marcha, todavía no.
  static Future<bool> haySegundaOportunidad() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (!p.containsKey(_segundaKey) || (p.getBool(_peleaKey) ?? false)) return false;
      _nocheDeLaSegunda = _nocheDe(p.getString(_segundaKey));
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Vuelve a la noche de la última derrota. null si no se puede leer, y
  /// entonces no se ha tocado nada.
  static Future<Manager?> usarSegundaOportunidad() async {
    final p = await SharedPreferences.getInstance();
    final String? partida = p.getString(_segundaKey);
    final String? mundo = p.getString(_segundaMundoKey);
    final Manager? m;
    try {
      final MundoLeido? leido = mundo == null ? null : await _leerMundoFuera(mundo);
      final Archivo? archivo = _leerArchivo(p);
      m = _leer(partida, _cambiosDeNombre(leido, archivo));
      if (m == null) return null;
      if (leido != null) _restaurarMundo(m, leido);
      _ponerArchivo(m, archivo);
    } catch (e, st) {
      CrashLog.record(e, st, source: 'segunda');
      return null;
    }
    m
      ..sincronizarDefensas()
      ..ponerNacionalidades()
      ..peleaRepetida = m.peleaFirmada ?? ''
      ..pedirGuardadoDelMundo();
    _vigente = m;
    await p.remove(_segundaKey);
    await p.remove(_segundaMundoKey);
    await marcarPelea(false);
    await save(m);
    return m;
  }

  static Future<bool> exists() async {
    final p = await SharedPreferences.getInstance();
    return p.containsKey(_key);
  }

  static Future<SaveSummary?> getSummary() async {
    final p = await SharedPreferences.getInstance();
    return _resumen(p.getString(_key)) ?? _resumen(p.getString(_backupKey));
  }

  static SaveSummary? _resumen(String? raw) {
    if (raw == null) return null;
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      final f = d['fighter'] as Map<String, dynamic>;
      final int nulos = _i(f['draws'], 0);
      return SaveSummary(
        fighterName: f['name'] ?? '',
        nickname: f['nickname'] ?? '',
        weightClass: f['weightClass'] ?? '',
        record: '${f['wins']}-${f['losses']}-$nulos (${f['kos']} KO, ${f['subs']} SUB)',
        // Entrenando, la tarjeta del menú dice quién eres tú y a quién llevas.
        leagueName: d['entrenador'] is Map
            ? 'Entrenado por ${(d['entrenador'] as Map)['nombre'] ?? 'ti'}'
            : (d['leagueAcronym'] ?? 'Sin liga'),
        date: 'Semana ${d['week']}, Mes ${d['month']} / ${d['year']}',
        money: d['money'] ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  static bool _legible(String raw) {
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).containsKey('fighter');
    } catch (_) {
      return false;
    }
  }

  /// Lo último que se escribió en la partida. Si lo que hay sigue siendo eso,
  /// ya se sabe que se lee bien: no hace falta descifrarlo entero en cada
  /// guardado para pasarlo a la copia.
  static String? _ultimoEscrito;

  /// Solo en las compilaciones para medir (`--dart-define=MEDIR_FOTOGRAMAS=true`).
  static const bool _medir = bool.fromEnvironment('MEDIR_FOTOGRAMAS');

  /// El mundo que se va leyendo con el menú a la vista, y de qué texto sale.
  static (String, Future<MundoLeido>)? _adelantado;

  /// Con el menú a la vista, el mundo de la partida guardada se va leyendo en
  /// segundo plano: al tocar "Continuar" ya está, en vez de casi un segundo de
  /// espera. Si la partida cambia antes, no se usa.
  static Future<void> adelantarLaCarga() async {
    if (enTestDeFlutter) return;
    try {
      final p = await SharedPreferences.getInstance();
      final String? raw = p.getString(_worldKey);
      if (raw == null || p.getString(_key) == null) return;
      // Sin oyente hasta "Continuar": que un fallo no salte antes como error suelto.
      final Future<MundoLeido> leyendo = _leerMundoFuera(raw)..ignore();
      _adelantado = (raw, leyendo);
    } catch (_) {
      // Sin adelanto, "Continuar" lee el mundo como siempre.
    }
  }

  /// [raw] leído: el adelantado si es de este mismo texto, o se lee ahora.
  static Future<MundoLeido> _mundoDe(String raw) {
    final adelantado = _adelantado;
    _adelantado = null;
    if (adelantado != null && adelantado.$1 == raw) return adelantado.$2;
    return _leerMundoFuera(raw);
  }

  /// La última partida que se guardó (ninguna si se borró).
  static Manager? _ultimaPartida;

  /// Con [conCalma] (el guardado de cada acción), el mundo espera a que la
  /// pantalla esté quieta: juntarlo son unas centésimas de su hilo, y al cambiar
  /// de mes se notaban en plena animación. La partida se escribe siempre ya. Si
  /// mientras llega otro guardado sin calma (salir al menú, la app al fondo), lo
  /// escribe ese.
  static Future<void> save(Manager m, {bool conCalma = false}) async {
    if (_descartada(m)) return;
    _ultimaPartida = m;
    final int ranura = _ranura;
    _adelantado = null;
    // Una partida de antes de la cuenta del móvil recibe aquí su id.
    final bool sinId = m.idDeCarrera.isEmpty;
    if (sinId) m.idDeCarrera = nuevoIdDeCarrera();
    final p = await SharedPreferences.getInstance();
    final Stopwatch? reloj = _medir ? (Stopwatch()..start()) : null;
    // Antes de escribir nada: la partida lleva la cuenta de los números y el
    // mundo, los números. Si los diera el mundo, la cuenta se quedaría atrás.
    m.repartirIds();
    m.mirarTuGente();
    final anterior = p.getString(_key);
    final nuevo = jsonEncode(_toJson(m));
    if (reloj != null) debugPrint('mma_MEDIDA guardar: ${reloj.elapsedMilliseconds} ms (${nuevo.length ~/ 1024} KB)');
    if (anterior != null && (anterior == _ultimoEscrito || _legible(anterior))) {
      await p.setString(_backupKey, anterior);
    }
    await p.setString(_key, nuevo);
    _ultimoEscrito = nuevo;
    if (conCalma && m.tocaGuardarMundo && !enTestDeFlutter) {
      await Future<void>.delayed(const Duration(milliseconds: 700));
      // Mientras tanto se ha borrado, o se está con otra: el sitio ya no es suyo.
      if (_descartada(m) || !identical(_ultimaPartida, m) || _ranura != ranura) return;
    }
    if (m.tocaGuardarMundo) {
      // Medio mega de texto comprimido: fuera del hilo de la pantalla, que si
      // no el juego se para un momento cada vez que toca guardar el mundo.
      final String mundo = await _codificarMundoFuera(_worldToJson(m));
      if (_descartada(m)) return;
      await p.setString(_worldKey, mundo);
      m.marcarMundoGuardado();
    }
    // Después de la partida, que es lo primero que no se puede perder: si el
    // móvil mata la app aquí, faltarían los últimos recuerdos, nada más.
    if (m.archivo.sucio) {
      m.archivo.sucio = false;
      final String archivo = await _codificarMundoFuera(m.archivo.toJson());
      if (_descartada(m)) return;
      await p.setString(_archivoKey, archivo);
    }
    // La carrera en Mi perfil (lib/cuenta.dart). Nunca falla.
    await Cuenta.anotarPartida(m, ranuraSinId: sinId ? _ranura : null);
  }

  /// La partida de una ranura, sin el mundo y sin cambiar la activa: para
  /// sembrar la cuenta del móvil con las carreras que ya hay.
  static Future<Manager?> partidaDeRanura(int r) async {
    final p = await SharedPreferences.getInstance();
    return _leer(p.getString(_de('mma_manager_save_v1', r))) ?? _leer(p.getString(_de('mma_manager_save_backup_v1', r)));
  }

  /// El mundo se guarda comprimido, con "gz:" delante y en base64: con los
  /// ocho pesos peinados enteros (noviembre de 2026) pasaba de 2 MB en texto,
  /// y comprimido queda en unos pocos cientos de KB. Las partidas de antes,
  /// con el JSON a pelo, se siguen leyendo (ver [decodificarMundo]).

  static Manager? _leer(String? raw, [Map<String, String> cambios = const {}]) {
    if (raw == null) return null;
    try {
      final d = jsonDecode(raw) as Map<String, dynamic>;
      return _fromJson(_conNombresAlDia(d, cambios));
    } catch (e, st) {
      // El error se queda en el registro de Ajustes: una partida que no carga
      // es justo lo que hay que poder diagnosticar.
      CrashLog.record(e, st, source: 'save');
      return null;
    }
  }

  /// Los cambios de nombre (editor y paquetes de la comunidad) que hay que
  /// llevar a la partida: los del mundo, que se renombra aquí, y los de quien ya
  /// no está en él pero se recuerda.
  ///
  /// Hasta la versión 9 la partida se renombraba campo a campo, y faltaban
  /// muchos: con un paquete puesto a media partida, tus compañeros, tu establo y
  /// tu agenda se quedaban con el nombre de antes y el juego no los reconocía.
  static Map<String, String> _cambiosDeNombre(MundoLeido? leido, Archivo? archivo) {
    if (leido == null) return {};
    final Map<String, String> cambios = NameOverrides.aplicarAPeleadores([...leido.mundo, for (final e in leido.reserva) e.f]);
    final Map<String, String> puestos = NameOverrides.peleadoresPuestos;
    if (puestos.isNotEmpty) {
      final Set<String> estan = {for (final f in leido.mundo) f.name};
      puestos.forEach((base, visible) {
        if (base != visible && !estan.contains(base)) cambios.putIfAbsent(base, () => visible);
      });
    }
    // Los que ya se fueron, que tienen ficha: también de vuelta, si se quita el
    // paquete.
    for (final f in archivo?.fichas.values ?? const <Ficha>[]) {
      if (f.base == '') continue;
      final String suyo = NameOverrides.de(f.base ?? f.nombre);
      if (suyo != f.nombre) cambios.putIfAbsent(f.nombre, () => suyo);
    }
    if (cambios.isEmpty) return cambios;
    archivo?.renombrar(cambios);
    for (final f in [...leido.mundo, for (final e in leido.reserva) e.f]) {
      for (final h in f.history) {
        h.opponentName = cambios[h.opponentName] ?? h.opponentName;
      }
    }
    for (final k in const ['leyendas', 'contender']) {
      if (leido.datos[k] != null) leido.datos[k] = renombrarTodo(leido.datos[k], cambios);
    }
    return cambios;
  }

  /// La partida con los nombres de ahora. El tuyo no se toca: lo elegiste tú.
  static Map<String, dynamic> _conNombresAlDia(Map<String, dynamic> d, Map<String, String> cambios) {
    final Object? yo = d['fighter'], coach = d['entrenador'];
    if (yo is! Map) return d;
    final Map<String, String> c = {...cambios};
    if (coach is Map) {
      c.remove(coach['nombre']);
      // Tu pupilo no está en el mundo, pero es uno más.
      final Object? base = yo['base'], ahora = yo['name'];
      if (ahora is String) {
        final String suyo = NameOverrides.de(base is String ? base : ahora);
        if (suyo != ahora) {
          c[ahora] = suyo;
          yo['base'] = base is String ? base : ahora;
        } else {
          c.remove(ahora);
        }
        if (yo['base'] == suyo) yo.remove('base');
      }
    } else {
      c.remove(yo['name']);
    }
    if (c.isEmpty) return d;
    final Object? deLaBase = yo['base'];
    final r = renombrarTodo(d, c) as Map<String, dynamic>;
    if (deLaBase is String) (r['fighter'] as Map)['base'] = deLaBase;
    return r;
  }

  static Archivo? _leerArchivo(SharedPreferences p) {
    final String? raw = p.getString(_archivoKey);
    if (raw == null) return null;
    try {
      return Archivo.fromJson(decodificarMundo(raw));
    } catch (e, st) {
      CrashLog.record(e, st, source: 'archivo');
      return null;
    }
  }

  /// El archivo en su partida. Una de antes (o si se perdió) empieza con lo que
  /// la partida ya recordaba.
  static void _ponerArchivo(Manager m, Archivo? a) {
    if (a != null && m.archivoHasta > 0) {
      m.archivo = a..volverA(m.archivoHasta);
      return;
    }
    try {
      m.importarHistoria();
    } catch (e, st) {
      CrashLog.record(e, st, source: 'archivo');
    }
  }

  static Future<Manager?> load() async {
    final p = await SharedPreferences.getInstance();
    final Stopwatch? reloj = _medir ? (Stopwatch()..start()) : null;
    _ultimaPartida = null;
    cargoLaCopia = false;
    _vigente = null;
    final String? raw = p.getString(_key), copia = p.getString(_backupKey);
    if (raw == null && copia == null) return null;
    MundoLeido? leido;
    final rawMundo = p.getString(_worldKey);
    if (rawMundo != null) {
      try {
        leido = await _mundoDe(rawMundo);
      } catch (e, st) {
        // Sin mundo se regenera al entrar. Se pierde la historia de los NPCs,
        // nunca la carrera del jugador.
        CrashLog.record(e, st, source: 'save');
      }
    }
    final Archivo? archivo = _leerArchivo(p);
    final Map<String, String> cambios = _cambiosDeNombre(leido, archivo);
    Manager? m = _leer(raw, cambios);
    if (m == null) {
      m = _leer(copia, cambios);
      cargoLaCopia = m != null;
    }
    if (m == null) return null;
    if (leido != null) {
      try {
        _restaurarMundo(m, leido);
      } catch (e, st) {
        CrashLog.record(e, st, source: 'save');
      }
    }
    _ponerArchivo(m, archivo);
    m.sincronizarDefensas();
    // Las partidas de antes no traían país, o lo traían con otras reglas.
    m.ponerNacionalidades();
    if (reloj != null) debugPrint('mma_MEDIDA cargar: ${reloj.elapsedMilliseconds} ms');
    return m;
  }

  static Future<void> marcarPelea(bool enMarcha) async {
    try {
      final p = await SharedPreferences.getInstance();
      if (enMarcha) {
        await p.setBool(_peleaKey, true);
        // La pelea ya ha empezado: la anterior no se repite.
        await p.remove(_segundaKey);
        await p.remove(_segundaMundoKey);
        // Y lo de antes de esta se guarda ya, por si la app se cierra a mitad.
        if (_antes case final antes?) _escribiendo = _escribirLoDeAntes(antes);
      } else {
        await p.remove(_peleaKey);
        await p.remove(_desenlaceKey);
      }
    } catch (_) {
      // Sin la marca, lo peor que pasa es poder repetir una pelea.
    }
  }

  static Future<void> guardarDesenlace(Map<String, dynamic> desenlace) async {
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString(_desenlaceKey, jsonEncode(desenlace));
    } catch (_) {
      // Sin él, la pelea se resuelve de nuevo al volver.
    }
  }

  static Future<Map<String, dynamic>?> desenlaceGuardado() async {
    try {
      final p = await SharedPreferences.getInstance();
      final raw = p.getString(_desenlaceKey);
      return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<bool> hayPeleaInterrumpida() async {
    try {
      final p = await SharedPreferences.getInstance();
      return p.getBool(_peleaKey) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> delete() async {
    _ultimaPartida = null;
    _adelantado = null;
    final p = await SharedPreferences.getInstance();
    await p.remove(_key);
    await p.remove(_backupKey);
    await p.remove(_worldKey);
    await p.remove(_archivoKey);
    await p.remove(_peleaKey);
    await p.remove(_desenlaceKey);
    await p.remove(_segundaKey);
    await p.remove(_segundaMundoKey);
    _antes = null;
    _vigente = null;
  }

  // ── El mundo ─────────────────────────────────────────────────────────────

  static Map<String, dynamic> _worldToJson(Manager m) {
    m.repartirIds();
    final pesos = <String>[];
    final tags = <String>[];
    // El historial de cada peleador va en un número por pelea, con rivales,
    // ligas y métodos en tablas aparte: son unas 15.000 peleas y en listas el
    // mundo guardado pasaba de 320 KB a 720.
    final rivales = <String>[];
    final ligas = <String>[];
    final metodos = <String>[];
    // El país de cada uno, para que no se vuelva a deducir al cargar: tardaba
    // y, si había cambiado de liga, le salía otro.
    final paises = <String>[];
    // Dónde está ya cada texto en su tabla. Con indexOf, cada pelea buscaba a
    // su rival entre miles de nombres.
    final Map<List<String>, Map<String, int>> sitios = Map.identity();
    int indice(List<String> lista, String v) =>
        (sitios[lista] ??= {})[v] ??= (lista..add(v)).length - 1;

    List<Object> fila(Fighter f) => [
        f.name, f.nickname, f.age,
        indice(pesos, f.weightClass), indice(tags, f.leagueTag),
        f.rank, f.wins, f.losses, f.draws, f.kos, f.subs, f.winStreak,
        f.striking, f.grappling, f.submissions, f.takedownDefense,
        f.power, f.cardio, f.chin, f.discipline, f.injuryProneness,
        f.fightIq, f.charisma, f.talent, f.potentialCap, f.finisherGene,
        f.fightingStyle.index, f.nombreOriginal ?? 0,
        [
          for (final r in f.history)
            _empaquetar(r, indice(rivales, r.opponentName),
                indice(metodos, r.method), indice(ligas, r.leagueName)),
        ],
        // El apodo de la base si un paquete se lo cambió.
        f.apodoOriginal ?? 0,
        // Creado por el juego (no de la base).
        (f.creado ? 1 : 0) + (f.pasoPorLaUfa ? 2 : 0),
        indice(paises, f.pais),
        f.id,
        if (f.cinturonPorUnificar.isNotEmpty) f.cinturonPorUnificar,
        ];

    return {
      'v': 1,
      'filas': [for (final f in m.mundo) fila(f)],
      if (m.reserva.isNotEmpty) 'reserva': [for (final e in m.reserva) [e.desde, e.veces, fila(e.f)]],
      'pesos': pesos,
      'tags': tags,
      'rivales': rivales,
      // Las ligas con su nombre de fábrica: la partida no depende de los
      // paquetes de la comunidad que haya puestos al guardarla.
      'ligas': [for (final l in ligas) NameOverrides.ligaCanonica(l)],
      'metodos': metodos,
      'paises': paises,
      'objetivos': m.objetivosMundo,
      'niveles': m.nivelesMundo,
      'leyendas': m.leyendasRetiradas.map((l) => l.toRow()).toList(),
      'contender': [for (final c in m.contenderDelMundo) c.toRow()],
      if (!m.losDeportes.mundo.vacio) 'deportes': m.losDeportes.mundo.toJson(),
    };
  }

  /// Las filas del mundo, en peleadores. Ver [leerMundo]: aquí nada de estado
  /// del juego, que puede correr en otro hilo.
  static MundoLeido _montarMundo(Map<String, dynamic> d) {
    final pesos = (d['pesos'] as List).cast<String>();
    final tags = (d['tags'] as List).cast<String>();
    final rivales = ((d['rivales'] as List?) ?? const []).cast<String>();
    final ligas = ((d['ligas'] as List?) ?? const []).cast<String>();
    final metodos = ((d['metodos'] as List?) ?? const []).cast<String>();
    final paises = ((d['paises'] as List?) ?? const []).cast<String>();
    final filas = d.remove('filas') as List;
    bool sinMarca = false;
    Fighter leer(List r) {
      final f = Fighter(
        name: r[0] as String, nickname: r[1] as String, age: r[2] as int,
        weightClass: pesos[r[3] as int],
        striking: r[12] as int, grappling: r[13] as int,
        submissions: r[14] as int, takedownDefense: r[15] as int,
        power: r[16] as int, cardio: r[17] as int, chin: r[18] as int,
        discipline: r[19] as int, injuryProneness: r[20] as int,
        fightIq: r[21] as int, charisma: r[22] as int,
      )
        ..leagueTag = tags[r[4] as int]
        ..rank = r[5] as int
        ..wins = r[6] as int
        ..losses = r[7] as int
        ..draws = r[8] as int
        ..kos = r[9] as int
        ..subs = r[10] as int
        ..winStreak = r[11] as int
        ..talent = r[23] as int
        ..potentialCap = r[24] as int
        ..finisherGene = r[25] as int
        ..fightingStyle = FightingStyle.values[r[26] as int]
        ..nombreOriginal = r[27] is String ? r[27] as String : null;
      // Las partidas de antes no guardaban el historial del mundo.
      if (r.length > 28) {
        for (final v in r[28] as List) {
          f.history.add(_desempaquetar(v as int, rivales, metodos, ligas));
        }
      }
      if (r.length > 29 && r[29] is String) f.apodoOriginal = r[29] as String;
      if (r.length > 30) {
        final int marcas = (r[30] as num).toInt();
        f.creado = marcas & 1 == 1;
        if (marcas & 2 == 2) f.pasoPorLaUfa = true;
      } else {
        sinMarca = true;
      }
      // Las de antes no lo guardaban: se deduce al cargar (ponerNacionalidades).
      if (r.length > 31 && r[31] is int && (r[31] as int) < paises.length) f.pais = paises[r[31] as int];
      if (r.length > 32) f.id = _i(r[32]);
      if (r.length > 33 && r[33] is String) f.cinturonPorUnificar = r[33] as String;
      return f;
    }

    final mundo = <Fighter>[for (final r in filas) leer(r as List)];
    final reserva = <EnReserva>[
      for (final r in (d.remove('reserva') as List?) ?? const [])
        if (r is List && r.length >= 3 && r[2] is List) EnReserva(leer(r[2] as List), _i(r[0]), veces: _i(r[1], 0)),
    ];
    return MundoLeido(d, mundo, ligas, sinMarca, reserva);
  }

  static void _restaurarMundo(Manager m, MundoLeido leido) {
    final Map<String, dynamic> d = leido.datos;
    final List<Fighter> mundo = leido.mundo;
    // Las promotoras con el nombre que se ve (editor y paquetes).
    final Map<String, String> renombradas = {
      for (final l in leido.ligas)
        if (NameOverrides.ligaVisible(l) != l) l: NameOverrides.ligaVisible(l),
    };
    if (renombradas.isNotEmpty) {
      for (final f in [...mundo, for (final e in leido.reserva) e.f]) {
        for (final h in f.history) {
          h.leagueName = renombradas[h.leagueName] ?? h.leagueName;
        }
      }
    }
    // Las partidas de antes no sabían quién era de la base: quien no está en
    // ella lo creó el juego.
    if (leido.sinMarca) {
      final Set<String> deLaBase = {for (final f in generateDatabase(conNombresVisibles: false)) f.name};
      for (final f in mundo) {
        f.creado = !deLaBase.contains(f.nombreOriginal ?? f.name);
      }
    }

    m.objetivosMundo =
        (d['objetivos'] as Map).map((k, v) => MapEntry(k as String, v as int));
    // Las partidas anteriores no lo guardaban: se toma el nivel de su mundo actual.
    m.nivelesMundo = ((d['niveles'] as Map?) ?? const {})
        .map((k, v) => MapEntry(k as String, (v as num).toDouble()));
    m.losDeportes.mundo = MundoDeDeportes.fromJson(d['deportes'])..paisDeCasa = m.paisDelJugador;
    m.leyendasRetiradas
      ..clear()
      ..addAll(((d['leyendas'] as List?) ?? const [])
          .map((r) => LeyendaRetirada.fromRow(r as List)));
    m.reserva
      ..clear()
      ..addAll(leido.reserva);
    m.contenderDelMundo
      ..clear()
      ..addAll([for (final r in (d['contender'] as List? ?? const [])) ?CombateDeContender.fromRow(r)]);
    // Una partida de antes de los números: se guarda con ellos en cuanto se
    // pueda, o en la próxima carga serían otros.
    final bool sinNumeros = mundo.any((f) => f.id <= 0);
    m.initGlobalFighters(mundo);
    m.marcarMundoGuardado();
    if (sinNumeros) m.pedirGuardadoDelMundo();
    // Un mundo guardado sin los países (antes de diciembre de 2026) los deduce
    // en cada carga: casi medio segundo en un móvil. Se guarda con ellos en el
    // próximo guardado y desde entonces se leen.
    if (!d.containsKey('paises')) m.pedirGuardadoDelMundo();
  }

  static const List<String> _resultados = ['W', 'L', 'D', 'NC'];

  /// Una pelea en un número: de arriba abajo, rival, resultado (2 bits), método
  /// (6), asalto (3), liga (7), año desde 2000 (7), mes (4) y título (1).
  static int _empaquetar(FightRecord r, int rival, int metodo, int liga) {
    int v = rival;
    v = v * 4 + _resultados.indexOf(r.result).clamp(0, 3);
    v = v * 64 + metodo.clamp(0, 63);
    v = v * 8 + r.round.clamp(0, 7);
    v = v * 128 + liga.clamp(0, 127);
    v = v * 128 + (r.ano - 2000).clamp(0, 127);
    v = v * 16 + r.mes.clamp(0, 15);
    return v * 2 + (r.porTitulo ? 1 : 0);
  }

  static FightRecord _desempaquetar(
      int v, List<String> rivales, List<String> metodos, List<String> ligas) {
    int sacar(int base) {
      final int x = v % base;
      v ~/= base;
      return x;
    }

    final bool titulo = sacar(2) == 1;
    final int mes = sacar(16);
    final int ano = sacar(128);
    final int liga = sacar(128);
    final int asalto = sacar(8);
    final int metodo = sacar(64);
    final int resultado = sacar(4);
    return FightRecord(
      opponentName: rivales[v],
      result: _resultados[resultado],
      method: metodos[metodo],
      round: asalto,
      leagueName: ligas[liga],
      ano: ano == 0 ? 0 : 2000 + ano,
      mes: mes,
      porTitulo: titulo,
    );
  }

  // ── Serialización ────────────────────────────────────────────────────────

  static Map<String, dynamic> _toJson(Manager m) {
    // El rival firmado y el de la oferta son copias: con el número del suyo.
    m.idDe(m.currentFighter);
    if (m.scheduledFight != null) m.idDe(m.scheduledFight!.opponent);
    if (m.currentOffer != null) m.idDe(m.currentOffer!.opponent);
    return _partidaToJson(m);
  }

  static Map<String, dynamic> _partidaToJson(Manager m) => {
    'v': version,
    'personas': m.personas.toJson(),
    'archivoHasta': m.archivo.siguiente,
    if (m.idTuyo > 0) 'idTuyo': m.idTuyo,
    if (m.tuGente != null) 'tuGente': [...m.tuGente!],
    'historias': m.historias.toJson(),
    'sparring': m.deSparring?.toJson(),
    'mejorasDeSucesos': [m.mejorasDeSucesos.$1, m.mejorasDeSucesos.$2],
    if (m.metas.isNotEmpty) 'metas': {for (final e in m.metas.entries) '${e.key}': e.value.toRow()},
    'money': m.money,
    'week': m.week,
    'month': m.month,
    'year': m.year,
    'fightsLeft': m.fightsLeftOnContract,
    'contractSize': m.contractSize,
    'purse': m.currentContractPurse,
    'rejected': m.rejectedFights,
    'fatigue': m.fatigue,
    'injured': m.injuredWeeks,
    'weeksSince': m.weeksSinceLastFight,
    'isPro': m.isProfessional,
    'amateurDone': m.amateurFightsCompleted,
    'firstOfferSent': m.firstLeagueOfferSent,
    'promoterSat': m.promoterSatisfaction,
    'dwcsDone': m.dwcsCompleted,           // ← NUEVO
    // Fin de carrera: sin esto, cargar una partida retirada devolvía al
    // jugador al dashboard como si nada hubiera pasado.
    'cuentas': m.cuentasDelAno,
    'anunciosMes': m.anunciosEsteMes,
    'cuentasPasado': m.cuentasAnoPasado,
    'cuentasCarrera': m.cuentasDeLaCarrera,
    'cuentasDesde': m.cuentasDesde,
    'isRetired': m.isRetired,
    'retirementReason': m.retirementReason,
    'retirementAge': m.retirementAge,
    'retirementYear': m.retirementYear,
    'leagueAcronym': m.currentLeague?.acronym,
    'agentContractAgent': m.agentContract?.agent.clave,
    'agentContractMonthsLeft': m.agentContract?.monthsRemaining,
    if (m.agentContract != null) 'agentContractCobra': m.agentContract!.agent.feePercentage,
    'agentContractMonthsTotal': m.agentContract?.monthsTotal,
    'esquina': m.currentCorner.clave,
    if (m.currentGym != null) 'gimnasioDe': m.currentGym!.clave,
    'playerGymName': m.playerGym?.name,
    'playerGymLevel': m.playerGym?.level,
    'playerGymMaintCost': m.playerGym?.baseMonthlyMaintenanceCost,
    'playerGymCoaches': m.playerGym?.coaches.map((c) => c.clave).toList(),
    'playerGymFacilities': m.playerGym?.facilities.map((f) => f.name).toList(),
    'personal': [for (final s in m.personal) s.clave],
    'huecosDeMarca': m.huecosComprados,
    'activeSponsors': m.activeSponsors.map((c) => {
      'name': c.sponsor.name,
      'description': c.sponsor.description,
      'monthlyIncome': c.sponsor.monthlyIncome,
      'minReputation': c.sponsor.minReputation,
      'monthsTotal': c.monthsTotal,
      'monthsRemaining': c.monthsRemaining,
      'monthSigned': c.monthSigned,
      'yearSigned': c.yearSigned,
      if (c.clausulas.isNotEmpty) 'clausulas': [for (final x in c.clausulas) x.toJson()],
    }).toList(),
    // La pelea firmada NO se guardaba. Reproducido en emulador: firmas el
    // combate, entrenas medio camp, cierras la app y al volver el panel dice
    // "Esperando la llamada de los promotores" — el rival, la fecha y la
    // bolsa habían desaparecido, y con ellos todo el camp invertido.
    'scheduledFight': m.scheduledFight == null ? null : _fechaToJson(m.scheduledFight!),
    if (m.segundaFecha != null) 'segundaFecha': {..._fechaToJson(m.segundaFecha!), 'liga': m.ligaDeLaSegunda},
    // Ofertas pendientes. Menos grave que perder la pelea firmada —se acaban
    // regenerando al avanzar—, pero ver desaparecer el contrato que ibas a
    // firmar por cerrar la app no tiene ninguna explicación para el jugador.
    'currentOffer': m.currentOffer == null
        ? null
        : {
            ..._ofertaToJson(m.currentOffer!),
            'otras': [for (final o in m.currentOffer!.otras) _ofertaToJson(o)],
          },
    'leagueOffer': m.currentLeagueOffer == null
        ? null
        : {
            'acronym': m.currentLeagueOffer!.league.acronym,
            'fights': m.currentLeagueOffer!.fights,
            'purse': m.currentLeagueOffer!.purse,
            'isRenewal': m.currentLeagueOffer!.isRenewal,
            'isFirstPro': m.currentLeagueOffer!.isFirstPro,
            'anticipada': m.currentLeagueOffer!.anticipada,
            if (m.currentLeagueOffer!.rival != null) 'rival': _fighterToJson(m.currentLeagueOffer!.rival!),
            if (m.currentLeagueOffer!.mesa != null) 'mesa': m.currentLeagueOffer!.mesa!.toJson(),
            'otras': [
              for (final o in m.currentLeagueOffer!.otras)
                {'acronym': o.league.acronym, 'fights': o.fights, 'purse': o.purse},
            ],
          },
    'contrato': m.contrato?.toJson(),
    'exclusivaDe': m.exclusivaDe,
    'exclusivaHasta': m.exclusivaHasta,
    if (m.avancesSinNadie > 0) 'sinNadie': m.avancesSinNadie,
    'fightingStyle': m.currentFighter.fightingStyle.index,
    'fighter': _jugadorToJson(m),
    'amateurHistory': m.amateurHistory.map(_recordToJson).toList(),
    'diffGrowthMult': m.difficultyGrowthMult,
    'selectedTrainSkills': m.selectedTrainSkills.toList(),
    'campTrainSkills': m.campTrainSkills.toList(),
    'agentRenewalRejected': m.agentRenewalRejected,
    'bonusReputation': m.bonusReputation,
    if (m.usuarioDeRedes.isNotEmpty) 'usuarioDeRedes': m.usuarioDeRedes,
    'terribleAflRuns': m.terribleAflRuns,
    'anticipadoOfrecido': m.anticipadoOfrecido,
    'victoriasEnElContrato': m.victoriasEnElContrato,
    'creditoDeLlegada': m.creditoDeLlegada,
    'ultimaEleccionDeRival': m.ultimaEleccionDeRival,
    'alarguesPorCinturon': m.alarguesPorCinturon,
    'clausulaPendiente': m.clausulaPendiente,
    'tamanoParaRenovar': m.tamanoParaRenovar,
    'novedadesAplicadas': m.novedadesAplicadas.toList(),
    'currentDiet': m.currentDiet.index,
    'ritmoCorte': m.ritmoDeCorte.index,
    'pesoReciente': m.pesoReciente,
    'fallosDePeso': m.fallosDePeso,
    'cargaDePeso': [m.cargaDePeso, m.medicoRecomendoSubir ? 1 : 0],
    'anoHacienda': m.anoDeHacienda,
    'subidaObligada': m.subidaObligada,
    'rangosEnOtrosPesos': m.rangosEnOtrosPesos,
    'caducaRangoEnOtroPeso': m.caducaRangoEnOtroPeso,
    'ultimoCambioDeCategoria': m.ultimoCambioDeCategoria,
    'pesajesTrasBajar': m.pesajesTrasBajar,
    'vaPorElDobleCinturon': m.vaPorElDobleCinturon,
    'revanchaPorElTitulo': m.revanchaPorElTitulo,
    if (m.interinosDeLiga.isNotEmpty) 'interinosDeLiga': {for (final e in m.interinosDeLiga.entries) e.key: e.value.toJson()},
    if (m.tiroPorElTitulo case final t?) 'tiroPorElTitulo': [t.$1, t.$2],
    if (m.recurso case final r?) 'recurso': r.toJson(),
    if (m.duenoDelPueblo.isNotEmpty) 'duenoDelPueblo': m.duenoDelPueblo,
    if (m.defensasDelPueblo > 0) 'defensasDelPueblo': m.defensasDelPueblo,
    if (m.anoDelPueblo > 0) 'anoDelPueblo': m.anoDelPueblo,
    if (m.participaciones.isNotEmpty) 'participaciones': [for (final p in m.participaciones) p.toRow()],
    'recuperacionDelCorte': m.recuperacionDelCorte,
    'pesaje': m.pesaje == null
        ? null
        : {
            ...m.pesaje!.toJson(),
            'mods': m.modsDeCorte,
            'multa': m.activePursePenalty,
          },
    'lifestyle': m.lifestyle.index,
    'rivals': m.rivals,
    'academyLevel': m.academyLevel,
    'patrimonio': m.patrimonio.toJson(),
    'hasPersonalBrand': m.hasPersonalBrand,
    'medicalClearance': m.suspensionMedica,
    'suspensionHastaAlta': m.suspensionHastaAlta,
    'motivoSuspension': m.motivoSuspension,
    'paisDelJugador': m.paisDelJugador,
    'versionPaises': m.versionPaises,
    'mejorPuestoP4P': m.mejorPuestoP4P,
    'entrenador': m.entrenador?.toJson(),
    'objetivos': [for (final o in m.objetivos) o.toJson()],
    'objetivosAno': m.objetivosAno,
    'objetivosBase': m.objetivosBaseHistorial,
    'temporadasRedondas': m.temporadasRedondas,
    'deberesHechos': m.deberesHechos,
    'deberes': m.deberes?.toJson(),
    'records': m.poseedoresDeRecords,
    'recordsBatidos': m.recordsBatidos,
    'ahijado': m.ahijado,
    'tiron': m.tiron,
    'nochesGrandes': m.nochesGrandes,
    'medallasGrappling': m.medallasDeGrappling,
    if (m.ciudadBase != null) 'ciudadBase': m.ciudadBase,
    if (nombresCambiados.isNotEmpty) 'gimnasiosRenombrados': {...nombresCambiados},
    'mesesEnLaBase': m.mesesEnLaBase,
    'calorDeRivalidad': m.calorDeRivalidad,
    if (m.segundaVida != null) 'segundaVida': m.segundaVida!.toJson(),
    'equipoTecnico': {for (final e in m.equipoTecnico.entries) claveDelNombre(e.key): e.value.toJson()},
    'tecnicos': m.tecnicos.toJson(),
    if (!m.gimnasios.vacio) 'gimnasios': m.gimnasios.toJson(),
    if (!m.promotoras.vacio) 'promotorasMundo': m.promotoras.toJson(),
    if (!m.aficion.vacia) 'aficion': m.aficion.toJson(),
    'bolsillo': m.bolsillo.toJson(),
    'oficios': m.oficios.toJson(),
    'historia': m.laHistoria.toJson(),
    'deportes': m.losDeportes.toJson(),
    if (!m.representantes.vacio) 'representantes': m.representantes.toJson(),
    'opciones': m.opciones.toJson(),
    'estadoDeLigas': {for (final e in m.estadoDeLigas.entries) e.key: e.value.toJson()},
    'movimientosMercado': [for (final x in m.movimientosDelMercado) x.toJson()],
    'ultimoTorneoGrappling': m.ultimoTorneoDeGrappling,
    'nochesEnormes': m.nochesEnormes,
    'ultimoOjeo': m.ultimoOjeo,
    'ojeados': m.ojeados,
    'rejuvenecimientos': m.rejuvenecimientos,
    'recompensasDelMes': m.recompensasDelMes,
    'pausasVividas': m.pausasVividas,
    'peleaRepetida': m.peleaRepetida,
    'recompensasVip': m.recompensasVip,
    'conocimientoTecho': m.conocimientoTecho,
    'mensajes': [for (final x in m.mensajes) x.toJson()],
    'buzon': [for (final x in m.buzon) x.toJson()],
    'frasesRecientes': m.variador.toJson(),
    if (m.eventoProgramado != null) 'eventoProgramado': m.eventoProgramado!.toJson(),
    if (m.nocheEnCurso != null) 'nocheEnCurso': m.nocheEnCurso!.toJson(),
    if (m.ultimaNoche != null) 'ultimaNoche': m.ultimaNoche!.toJson(),
    'chatsBloqueados': [...m.chatsBloqueados],
    'citas': [for (final c in m.citas) c.toRow()],
    'chatsSilenciados': [...m.chatsSilenciados],
    'amigoDeSiempre': m.amigoDeSiempre,
    'charlasRecientes': m.charlasRecientes,
    'semanaDePeleaAvisada': m.semanaDePeleaAvisada,
    'hitos': [for (final h in m.hitos) h.toJson()],
    'portadas': [for (final p in m.portadas) p.toJson()],
    'fotosDelMes': [for (final f in m.fotosDelMes) f.toJson()],
    'vida': m.vida.toJson(),
    'casa': m.casa.toJson(),
    if (m.primerosPasos case final p?) 'primerosPasos': [...p],
    'consecuencias': m.consecuencias.toJson(),
    'techoVivo': 1,
    if (!m.cartas.vacia) 'cartas': m.cartas.toJson(),
    if (m.assignedReferee != null && m.scheduledFight != null) 'arbitro': m.assignedReferee!.name,
    if (m.arbitros.isNotEmpty) 'arbitros': {for (final e in m.arbitros.entries) e.key: e.value.toRow()},
    if (m.ultimaPelea != null) 'ultimaPelea': m.ultimaPelea!.toRow(),
    'rivalPedido': m.rivalPedido,
    'rivalMotivado': m.rivalMotivado,
    'cabezaEnCasa': m.cabezaEnCasa,
    'campamentoFuera': m.campamentoFuera?.index,
    'servicioMedico': m.servicioMedico.name,
    'mesesConElServicio': m.mesesConElServicio,
    'tratamientosHechos': m.tratamientosHechos,
    'declivePendiente': m.declivePendiente,
    'duelos': m.duelosDeEntrenador,
    'guiaEntrenador': m.guiaEntrenadorVista,
    'peleadorDelMes': m.ultimoPeleadorDelMes,
    'seminario': m.ultimoSeminario,
    'nacional': m.nacional?.toJson(),
    'anoDelNacional': m.anoDelNacional,
    'granPrix': m.granPrix?.toJson(),
    'reality': m.reality?.toJson(),
    'realityGanado': m.realityGanado,
    'esperasDeVuelta': m.esperasDeVuelta,
    'vueltas': m.vueltas,
    'boxeo': [m.victoriasBoxeo, m.derrotasBoxeo, m.empatesBoxeo, m.ultimaLlamadaBoxeo, m.boxeadorFirmado],
    'kickboxing': [m.victoriasKick, m.derrotasKick, m.empatesKick, m.ultimaLlamadaKick],
    'anoDelCasting': m.anoDelCasting,
    if (m.temporadaEnLaCasa case final t?) 'temporadaEnLaCasa': t.toJson(),
    if (m.anoDeEntrenadorEnLaCasa > 0) 'anoDeEntrenadorEnLaCasa': m.anoDeEntrenadorEnLaCasa,
    'companeros': m.companeros,
    'hijosPeleadores': m.hijosPeleadores,
    if (m.hijoPorEntrenar != null) 'hijoPorEntrenar': m.hijoPorEntrenar,
    'agendaDelEstablo': [for (final p in m.agendaDelEstablo) p.toJson()],
    'gimnasio': {for (final e in m.gimnasio.entries) e.key: e.value.toJson()},
    'parteDelGimnasio': m.parteDelGimnasio,
    'especialistas': [for (final e in m.especialistas) e.name],
    'normasDelGimnasio': m.normasDelGimnasio.name,
    'quimica': m.quimica,
    'sparringDeEquipoHasta': m.sparringDeEquipoHasta,
    'planesDelEstablo': {for (final e in m.planesDelEstablo.entries) e.key: e.value.name},
    'campamentoFueraDelEstablo': {for (final e in m.campamentoFueraDelEstablo.entries) e.key: e.value.name},
    'sparringInvitado': [...m.sparringInvitado],
    'cinturonesDeBjj': m.cinturonesDeBjj,
    'planesDeCarrera': {for (final e in m.planesDeCarrera.entries) e.key: e.value.name},
    'relacionConPromotoras': m.relacionConPromotoras,
    'lineasDeRopa': m.lineasDeRopa,
    'adelantos': m.adelantos,
    'ultimaProvocacion': m.ultimaProvocacion,
    'ultimoCambioDePeso': m.ultimoCambioDePeso,
    'crisisDeClientes': [for (final c in m.crisisDeClientes) c.toJson()],
    'precioDeLasEntradas': m.precioDeLasEntradas.name,
    'politicaDePeso': m.politicaDePeso.name,
    'ruedaDePrensa': m.ruedaDePrensa,
    'caraACara': m.caraACara,
    'programaDeSalud': m.programaDeSalud,
    'plataformaPropia': m.plataformaPropia,
    'suscriptores': m.suscriptores,
    'contenidoActivo': m.contenidoActivo,
    'ultimoFanFest': m.ultimoFanFest,
    'coPromocionCon': m.coPromocionCon,
    'peleasInterinas': [...m.peleasInterinas],
    'interinos': m.interinos,
    'revanchasPedidas': [...m.revanchasPedidas],
    'cancionDeEntrada': m.cancionDeEntrada.name,
    'desconectadoDeRedes': m.desconectadoDeRedes,
    'ultimoEncuentro': m.ultimoEncuentro,
    'ultimaAparicion': m.ultimaAparicion,
    'cambioDeImagen': m.ultimoCambioDeImagen,
    'estilo': m.estilo.toJson(),
    'rehab': m.rehab?.toJson(),
    'perro': m.perro?.toJson(),
    'vacaciones': m.ultimasVacaciones,
    'miCanal': m.miCanal?.toJson(),
    'rivalesEstudiados': [...m.rivalesEstudiados],
    'candidatosDePrueba': m.candidatosDePrueba,
    'ultimasPruebas': m.ultimasPruebas,
    'clasesAbiertas': m.clasesAbiertas,
    'cursos': [for (final c in m.cursos) c.name],
    'entrenamientosAbiertos': [...m.entrenamientosAbiertos],
    'ultimaCenaCon': m.ultimaCenaCon,
    'pujas': {for (final e in m.pujas.entries) e.key: [for (final p in e.value) p.toJson()]},
    'ultimaAgenciaLibre': m.ultimaAgenciaLibre,
    'communityManagers': [...m.communityManagers],
    'exhibiciones': [for (final e in m.exhibiciones) e.toJson()],
    'asesorFiscal': m.asesorFiscal,
    'patrocinadorPrincipal': m.patrocinadorPrincipal,
    'galaDelAno': m.galaDelAno,
    'derechosHasta': m.derechosHasta,
    'centroDeAltoRendimiento': m.centroDeAltoRendimiento,
    'rivalDelMes': m.rivalDelMes,
    'mesDelRival': m.mesDelRival,
    'paisDelRival': m.paisDelRival,
    'contraprogramado': m.contraprogramado,
    'gimnasioDeLosCompaneros': m.gimnasioDeLosCompaneros,
    'ultimaSesionPsicologo': m.ultimaSesionPsicologo,
    // Veinte más de realismo (lib/realismo.dart).
    'realismo': {
      'lesionPorDecidir': m.lesionPorDecidir,
      'peleaTocado': m.peleaTocado,
      'fallosConLaPromotora': m.fallosConLaPromotora,
      'pesosBuenosSeguidos': m.pesosBuenosSeguidos,
      'sinTituloPorPeso': m.sinTituloPorPeso,
      'rescisionPendiente': m.rescisionPendiente,
      'idiomas': m.idiomas,
      'claseDeIdioma': m.claseDeIdioma,
      'cruceDelEstablo': m.cruceDelEstablo?.toJson(),
      'amateur': {for (final e in m.amateur.entries) e.key: e.value.toJson()},
      'ultimoTorneoAmateur': m.ultimoTorneoAmateur,
      'becados': [...m.becados],
      'becadosQueTriunfan': [...m.becadosQueTriunfan],
      'sociosPorBecas': m.sociosPorBecas,
      'marcaDelGimnasio': m.marcaDelGimnasio,
      'ofertaDeMarcaDelGimnasio': m.ofertaDeMarcaDelGimnasio,
      'contentoDeLaMarca': m.contentoDeLaMarca,
      'visadoHasta': m.visadoHasta,
      'asociacionFormada': m.asociacionFormada,
      'peticionDeLaAsociacion': m.peticionDeLaAsociacion,
      'subidaPorLaAsociacion': m.subidaPorLaAsociacion,
      'huelgaHasta': m.huelgaHasta,
      'ultimaPeticion': m.ultimaPeticion,
      'antipirateria': m.antipirateria,
      'credibilidadDelRanking': m.credibilidadDelRanking,
      'estelarCaida': m.estelarCaida,
      'marcaDeRopa': m.marcaDeRopa,
      'ofertaDeRopa': m.ofertaDeRopa,
      'tentaciones': [for (final t in m.tentaciones) t.toJson()],
      'ultimaTentacionTuya': m.ultimaTentacionTuya,
      'licenciasDeAgente': [...m.licenciasDeAgente],
      'acompanadas': [...m.acompanadas],
      'planesDeRetirada': [...m.planesDeRetirada],
    },
    'kotsTrophies': m.kotsTrophies,
    'kotsRound': m.kotsRound,
    'kotsNextOffer': m.kotsNextOffer,
    'trainingSessions': m.trainingSessions,
    // Huevos de Pascua (huevos.dart).
    'pesosFalladosCarrera': m.pesosFalladosCarrera,
    'avancesDeMontaje': m.avancesDeMontaje,
    'cumpleMes': m.cumpleMes,
    'cumpleSemana': m.cumpleSemana,
    'anoDelTurron': m.anoDelTurron,
    'seRetiroCampeon': m.seRetiroCampeon,
    'ligaDelAdios': m.ligaDelAdios,
    'golpesDados': m.golpesDados,
    'golpesRecibidos': m.golpesRecibidos,
    'segundosEnLaJaula': m.segundosEnLaJaula,
    'kilosCortados': m.kilosCortados,
    'kmCorridos': m.kmCorridos,
    'kotsUFARisk': m.kotsUFARisk,
    'pressRating': m.pressRating,
    'unlockedAchievements': m.unlockedAchievements.toList(),
    'idCarrera': m.idDeCarrera,
    'rivalryFights': m.rivalryFights,
    'rachaParaVolver': m.rachaParaVolver,
    'palmares': [for (final p in m.palmares) {'ano': p.ano, 'titulo': p.titulo}],
    'noticias': [for (final n in m.noticias) n.toJson()],
    'contadorNoticias': m.contadorNoticias,
    // Las redes y lo último que se ha dicho: sin guardarlas, cada vez que se
    // abría la partida volvía la invitación al mundial amateur de la creación.
    'dicho': m.socialNewsFeed,
    'muro': [for (final p in m.socialFeed) p.toRow()],
    'ultimaNoticiaVista': m.ultimaNoticiaVista,
    'tubo': m.tubo.toJson(),
    'reinados': {
      for (final e in m.historiaTitulos.entries)
        e.key: [
          // En lista y no en mapa: son los reinados de todos los pesos de todas
          // las ligas, y con las claves escritas pesaban el triple.
          for (final r in e.value) [r.nombre, r.desdeMes, r.desdeAno, r.hastaMes, r.hastaAno, r.defensas],
        ],
    },
    // Quién lleva cada cinturón. Sin esto, recargar devolvía todos los títulos
    // a los campeones de la base y te quitaba el tuyo.
    'champions': m.leagueChampions.entries
        .map((e) => {
              'key': e.key,
              'acronym': e.value.leagueAcronym,
              'weightClass': e.value.weightClass,
              'name': e.value.fighterName,
              'month': e.value.monthWon,
              'year': e.value.yearWon,
              'defenses': e.value.defenses,
            })
        .toList(),
    'titleClock': m.relojTitulos,
    'investments': m.activeInvestments.map((inv) => {
      'name': inv.name,
      'amount': inv.amountInvested,
      // Las claves son las de antes: las partidas guardadas las siguen leyendo.
      'weeklyReturn': inv.monthlyReturn,
      'weeksLeft': inv.monthsLeft,
      'risk': inv.risk.index,
      'hasLost': inv.hasLost,
    }).toList(),
  };

  /// El jugador tal como es, sin los efectos del pesaje: esos duran un combate,
  /// y guardarlos los volvería permanentes.
  static Map<String, dynamic> _jugadorToJson(Manager m) {
    final j = _fighterToJson(m.currentFighter);
    m.modsDeCorte.forEach((stat, delta) => j[stat] = (j[stat] as int) - delta);
    return j;
  }

  static Map<String, dynamic> _fighterToJson(Fighter f) => {
    if (f.id > 0) 'id': f.id,
    'name': f.name,
    if (f.nombreOriginal != null) 'base': f.nombreOriginal,
    'nickname': f.nickname,
    'age': f.age,
    'weightClass': f.weightClass,
    'wins': f.wins,
    'losses': f.losses,
    'draws': f.draws,
    'kos': f.kos,
    'subs': f.subs,
    'winStreak': f.winStreak,
    'rank': f.rank,
    if (f.cinturonPorUnificar.isNotEmpty) 'porUnificar': f.cinturonPorUnificar,
    'striking': f.striking,
    'grappling': f.grappling,
    'submissions': f.submissions,
    'takedownDefense': f.takedownDefense,
    'power': f.power,
    'cardio': f.cardio,
    'chin': f.chin,
    'discipline': f.discipline,
    'injuryProneness': f.injuryProneness,
    'fightIq': f.fightIq,
    'charisma': f.charisma,
    'maxChin': f.maxChin,
    'maxCardio': f.maxCardio,
    'maxPower': f.maxPower,
    'talent': f.talent,
    'potentialCap': f.potentialCap,
    'finisherGene': f.finisherGene,
    'morale': f.morale,
    if (f.dudas > 0) 'dudas': f.dudas,
    if (f.golpeDeFirma != null) 'firma': f.golpeDeFirma,
    if (f.finalesPorArma.isNotEmpty) 'finalesPorArma': f.finalesPorArma,
    if (f.firmaSeguida) 'firmaSeguida': true,
    if (f.pais.isNotEmpty) 'pais': f.pais,
    if (f.aspecto != null) 'aspecto': f.aspecto!.toJson(),
    if (f.cicatrices != null) 'cicatrices': [for (final c in f.cicatrices!) c.toRow()],
    'perkPoints': f.perkPoints,
    'followers': f.socialMediaFollowers,
    'perks': f.unlockedPerks.map((p) => p.index).toList(),
    'subSkills': f.subSkills,
    'trashTalkPending': f.trashTalkPending,
    'wasRespectfulPending': f.wasRespectfulPending,
    'history': f.history.map(_recordToJson).toList(),
    'titleWins': f.titleWins,
    'titleDefenses': f.titleDefenses,
    'bodyWeight': f.currentWeightKg,
    'magra': f.masaMagraKg,
    'techoMagra': f.techoMagraKg,
    if (f.estaturaCm != null) 'estatura': f.estaturaCm,
    'cortesExtremos': f.cortesExtremos,
    'chronicInjuries': f.chronicInjuries.map((ci) => {
      'location': ci.location.index,
      'severity': ci.severity.index,
    }).toList(),
  };

  static Map<String, dynamic> _fechaToJson(ScheduledFight s) => {
      'opponent': _fighterToJson(s.opponent),
      'week': s.targetWeek,
      'month': s.targetMonth,
      'year': s.targetYear,
      'purse': s.basePurse,
      'isKots': s.isKotsFight,
      'peso': s.peso,
      'pactados': s.kilosPactados,
      'sede': s.sede?.toJson(),
      'pocoAviso': s.pocoAviso,
      'rivalSinCampamento': s.rivalSinCampamento,
      'llegadaPronto': s.llegadaPronto,
      'superpelea': s.superpelea,
      if (s.interino) 'interino': 1,
      if (s.eliminatoria) 'eliminatoria': 1,
      if (s.sinCinturon) 'sinCinturon': 1,
      if (s.sparringDe.isNotEmpty) 'sparringDe': s.sparringDe,
      if (s.entrenadores) 'entrenadores': 1,
      if (s.pueblo) 'pueblo': 1,
      'granPrix': s.granPrix,
      'reality': s.reality,
      'boxeo': s.boxeo,
      'kick': s.kick,
      if (s.boxeo)
        'otro': [
          s.deporte, s.orgDeporte, s.atleta,
          s.tituloDeporte ? 1 : 0, s.primaDeporte,
        ],
      'caraACara': s.caraACara,
      'nacional': s.nacional,
      'plan': s.plan,
      'avancesConPlan': s.avancesConPlan,
      if (s.planFiltrado >= 0) 'filtrado': [s.planFiltrado, s.senuelo ? 1 : 0],
      'videoDelRival': s.videoDelRival,
      'ruedaCaliente': s.ruedaCaliente,
      'campamento': s.campamento,
      'avancesConCampamento': s.avancesConCampamento,
      'rivalLiga': s.rivalLiga,
      if (s.despedida) 'despedida': s.fueraDeLiga ? 2 : 1,
      if (s.vestuario.isNotEmpty) 'vestuario': s.vestuario,
      if (s.arbitroPedido) 'arbitroPedido': 1,
    };

  static ScheduledFight _fechaFromJson(Map<String, dynamic> sf, Manager m) {
    return ScheduledFight(
      _fighterFromJson(sf['opponent'] as Map<String, dynamic>),
      _i(sf['week'], m.week),
      _i(sf['month'], m.month),
      _i(sf['year'], m.year),
      _i(sf['purse'], 0),
      isKotsFight: sf['isKots'] == true,
      peso: sf['peso'] as String?,
      sede: Sede.fromJson(sf['sede']),
      pocoAviso: sf['pocoAviso'] == true,
    )
      ..kilosPactados = (sf['pactados'] as num?)?.toDouble() ?? 0
      ..rivalSinCampamento = sf['rivalSinCampamento'] == true
      ..llegadaPronto = sf['llegadaPronto'] as bool?
      ..superpelea = sf['superpelea'] == true
      ..interino = sf['interino'] == 1
      ..eliminatoria = sf['eliminatoria'] == 1
      ..sinCinturon = sf['sinCinturon'] == 1
      ..sparringDe = sf['sparringDe'] as String? ?? ''
      ..entrenadores = sf['entrenadores'] == 1
      ..pueblo = sf['pueblo'] == 1
      ..granPrix = sf['granPrix'] == true
      ..reality = sf['reality'] == true
      ..boxeo = sf['boxeo'] == true
      ..kick = sf['kick'] == true
      ..deporte = '${(sf['otro'] as List?)?.elementAtOrNull(0) ?? ''}'
      ..orgDeporte = '${(sf['otro'] as List?)?.elementAtOrNull(1) ?? ''}'
      ..atleta = _i((sf['otro'] as List?)?.elementAtOrNull(2), 0)
      ..tituloDeporte = (sf['otro'] as List?)?.elementAtOrNull(3) == 1
      ..primaDeporte = _i((sf['otro'] as List?)?.elementAtOrNull(4), 0)
      ..caraACara = sf['caraACara'] == true
      ..nacional = sf['nacional'] == true
      ..plan = _i(sf['plan'], -1)
      ..avancesConPlan = _i(sf['avancesConPlan'], 0)
      ..planFiltrado = _i((sf['filtrado'] as List?)?.elementAtOrNull(0), -1)
      ..senuelo = (sf['filtrado'] as List?)?.elementAtOrNull(1) == 1
      ..videoDelRival = sf['videoDelRival'] == true
      ..ruedaCaliente = sf['ruedaCaliente'] == true
      ..campamento = _i(sf['campamento'], 0)
      ..avancesConCampamento = _i(sf['avancesConCampamento'], 0)
      ..rivalLiga = sf['rivalLiga'] as String? ?? ''
      ..despedida = _i(sf['despedida'], 0) > 0
      ..fueraDeLiga = _i(sf['despedida'], 0) == 2
      ..vestuario = sf['vestuario'] as String? ?? ''
      ..arbitroPedido = sf['arbitroPedido'] == 1;
  }

  static Map<String, dynamic> _ofertaToJson(FightOffer o) => {
    'opponent': _fighterToJson(o.opponent),
    'week': o.targetWeek,
    'month': o.targetMonth,
    'year': o.targetYear,
    'purse': o.purse,
    'peso': o.peso,
    'sede': o.sede?.toJson(),
    'pocoAviso': o.pocoAviso,
    'etiqueta': o.etiqueta,
    'superpelea': o.superpelea,
    if (o.interino) 'interino': 1,
    if (o.eliminatoria) 'eliminatoria': 1,
    if (o.sinCinturon) 'sinCinturon': 1,
    'granPrix': o.granPrix,
    'rivalLiga': o.rivalLiga,
  };

  static Map<String, dynamic> _recordToJson(FightRecord r) => {
    'opponent': r.opponentName,
    'result': r.result,
    'method': r.method,
    'round': r.round,
    'league': NameOverrides.ligaCanonica(r.leagueName),
    'detalle': r.detalle,
    'ano': r.ano,
    'mes': r.mes,
    'media': r.media,
    'porTitulo': r.porTitulo,
    'bono': r.bono,
    if (r.stats != null) 'stats': r.stats!.toJson(),
    if (r.segundos > 0) 'seg': r.segundos,
    if (r.nota > 0) 'nota': r.nota,
    if (r.evento.isNotEmpty) 'ev': r.evento,
    if (r.lugar.isNotEmpty) 'lu': r.lugar,
  };

  // ── Deserialización ──────────────────────────────────────────────────────

  /// Un número del guardado. Si falta o viene mal, el valor por defecto: una
  /// partida no se pierde entera por un campo.
  static int _i(dynamic v, [int porDefecto = 0]) => v is num ? v.toInt() : porDefecto;

  static Manager _fromJson(Map<String, dynamic> d) {
    final fighter = _fighterFromJson(d['fighter'] as Map<String, dynamic>);

    final m = Manager(
      name: 'Player',
      money: _i(d['money']),
      currentFighter: fighter,
    );

    m.personas = Personas.fromJson(d['personas']);
    m.idTuyo = _i(d['idTuyo']);
    if (d['tuGente'] is List) m.tuGente = {for (final x in d['tuGente'] as List) '$x'};
    m.archivoHasta = _i(d['archivoHasta']);
    m.historias = Historias.fromJson(d['historias']);
    m.deSparring = DiasDeSparring.fromJson(d['sparring']);
    if (d['mejorasDeSucesos'] case [final num a, final num n]) m.mejorasDeSucesos = (a.toInt(), n.toInt());
    if (d['metas'] is Map) {
      for (final e in (d['metas'] as Map).entries) {
        final int? id = int.tryParse('${e.key}');
        final MetaDePersona? meta = MetaDePersona.fromRow(e.value);
        if (id != null && meta != null) m.metas[id] = meta;
      }
    }
    m.week = _i(d['week']);
    m.month = _i(d['month']);
    m.year = _i(d['year']);
    m.fightsLeftOnContract = _i(d['fightsLeft']);
    m.contractSize = _i(d['contractSize']);
    m.currentContractPurse = _i(d['purse']);
    m.rejectedFights = _i(d['rejected']);
    m.fatigue = (d['fatigue'] as num).toDouble();
    m.injuredWeeks = _i(d['injured']);
    m.weeksSinceLastFight = _i(d['weeksSince']);
    m.isProfessional = (d['isPro'] == true);
    m.amateurFightsCompleted = _i(d['amateurDone']);
    m.firstLeagueOfferSent = d['firstOfferSent'] as bool? ?? false;
    m.promoterSatisfaction = _i(d['promoterSat'], 50);
    m.dwcsCompleted = d['dwcsDone'] as bool? ?? false;    // ← NUEVO
    m.isRetired = d['isRetired'] as bool? ?? false;
    Map<String, int> cuentas(dynamic x) => x is Map
        ? x.map((k, v) => MapEntry(k.toString(), _i(v)))
        : <String, int>{};
    m.cuentasDelAno = cuentas(d['cuentas']);
    m.cuentasAnoPasado = cuentas(d['cuentasPasado']);
    // Las partidas de antes no llevaban las cuentas de la carrera: desde hoy.
    m.cuentasDeLaCarrera = cuentas(d['cuentasCarrera']);
    m.cuentasDesde = d.containsKey('cuentasCarrera') ? _i(d['cuentasDesde'], 0) : m.year;
    m.anunciosEsteMes = _i(d['anunciosMes']);
    m.retirementReason = d['retirementReason'] as String? ?? '';
    m.retirementAge = _i(d['retirementAge'], 0);
    m.retirementYear = _i(d['retirementYear'], 0);

    for (final raw in (d['champions'] as List?) ?? const []) {
      final c = raw as Map<String, dynamic>;
      m.leagueChampions[c['key'] as String] = LeagueChampion(
        c['acronym'] as String, c['weightClass'] as String, c['name'] as String,
        monthWon: _i(c['month'], 1), yearWon: _i(c['year'], m.year),
      )..defenses = _i(c['defenses'], 0);
    }
    final Map? relojTitulos = d['titleClock'] as Map?;
    relojTitulos?.forEach((k, v) => m.relojTitulos[k as String] = v as int);

    // Hombres de Honor se quitó en noviembre de 2026: quien estaba allí sigue
    // en la AFL, la otra liga española de entrada.
    String? deAntes(String? acr) => acr == 'HDH' ? 'AFL' : acr;
    final acronym = deAntes(d['leagueAcronym'] as String?);
    if (acronym != null) {
      try {
        m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == acronym);
      } catch (_) {}
    }

    if (m.currentLeague != null || m.isProfessional || m.firstLeagueOfferSent) {
      m.currentLeagueOffer = null;
    }

    final agentName = d['agentContractAgent'] as String?;
    final agentMonthsLeft = d['agentContractMonthsLeft'] as int?;
    final agentMonthsTotal = d['agentContractMonthsTotal'] as int?;
    m.representantes = Representantes.fromJson(d['representantes']);
    final int? cobra = d['agentContractCobra'] as int?;
    final Agent? agent = m.representantes.oficinas[agentName]?.comoAgente(cobra: cobra) ?? agenteGuardado(agentName);
    if (agent != null && agentMonthsLeft != null && agentMonthsTotal != null) {
      m.agentContract = AgentContract(agent: agent, monthsRemaining: agentMonthsLeft, monthsTotal: agentMonthsTotal);
    }

    m.currentCorner = esquinaGuardada(d['esquina'], d['cornerIdx']);
    m.gimnasios = GimnasiosDelMundo.fromJson(d['gimnasios']);
    m.promotoras = PromotorasDelMundo.fromJson(d['promotorasMundo']);
    m.aficion = LaAficion.fromJson(d['aficion']);
    m.bolsillo = Bolsillo.fromJson(d['bolsillo']);
    m.oficios = LosOficios.fromJson(d['oficios']);
    m.laHistoria = LaHistoria.fromJson(d['historia']);
    // La gente llega con el mundo, antes o después: se respeta la que haya.
    m.losDeportes = LosDeportes.fromJson(d['deportes'])..mundo = m.losDeportes.mundo;
    m.currentGym = gimnasioGuardado(d['gimnasioDe'], d['gymIdx']) ?? m.gymPorClave('${d['gimnasioDe']}') ?? m.currentGym;
    final pgName = d['playerGymName'] as String?;
    if (pgName != null) {
      final pg = PlayerGym(name: pgName);
      pg.level = _i(d['playerGymLevel'], 1);
      pg.baseMonthlyMaintenanceCost = _i(d['playerGymMaintCost'], 2000);
      final coachNames = List<String>.from(d['playerGymCoaches'] as List? ?? []);
      pg.coaches.addAll(availableCoaches.where((c) => coachNames.contains(c.clave) || coachNames.contains(c.name)));
      final facilNames = List<String>.from(d['playerGymFacilities'] as List? ?? []);
      pg.facilities.addAll(availableFacilities.where((f) => facilNames.contains(f.name)));
      m.playerGym = pg;
      m.currentGym = null;
    }

    // Antes solo se podía tener a uno.
    final Object? suPersonal = d['personal'];
    m.personal.clear();
    if (suPersonal is List) {
      for (final Object? c in suPersonal) {
        m.contratarPersonal(personalGuardado(c, null));
      }
    } else {
      m.contratarPersonal(personalGuardado(suPersonal, d['staffIdx']));
    }

    m.difficultyGrowthMult = (d['diffGrowthMult'] as num?)?.toDouble() ?? 0.85;
    m.selectedTrainSkills = Set<String>.from((d['selectedTrainSkills'] as List?) ?? []);
    m.campTrainSkills = Set<String>.from((d['campTrainSkills'] as List?) ?? []);
    m.agentRenewalRejected = d['agentRenewalRejected'] as bool? ?? false;
    m.bonusReputation = _i(d['bonusReputation'], 0);
    m.usuarioDeRedes = (d['usuarioDeRedes'] as String?) ?? '';
    m.terribleAflRuns = _i(d['terribleAflRuns'], 0);
    m.anticipadoOfrecido = d['anticipadoOfrecido'] as bool? ?? false;
    m.victoriasEnElContrato = _i(d['victoriasEnElContrato'], 0);
    m.creditoDeLlegada = _i(d['creditoDeLlegada'], 0);
    m.ultimaEleccionDeRival = _i(d['ultimaEleccionDeRival'], -9999);
    m.alarguesPorCinturon = _i(d['alarguesPorCinturon'], 0);
    m.clausulaPendiente = d['clausulaPendiente'] == true;
    m.tamanoParaRenovar = _i(d['tamanoParaRenovar'], 0);
    m.novedadesAplicadas = {for (final x in (d['novedadesAplicadas'] as List? ?? const [])) '$x'};

    final dietIdx = _i(d['currentDiet'], 0);
    m.currentDiet = DietPlan.values[dietIdx.clamp(0, DietPlan.values.length - 1)];
    final lifestyleIdx = _i(d['lifestyle'], 0);
    m.lifestyle = LifestyleChoice.values[lifestyleIdx.clamp(0, LifestyleChoice.values.length - 1)];
    m.rivals = List<String>.from((d['rivals'] as List?) ?? []);
    m.kotsTrophies = _i(d['kotsTrophies'], 0);
    m.kotsRound = _i(d['kotsRound'], -1);
    m.kotsNextOffer = _i(d['kotsNextOffer'], 0);
    m.trainingSessions = _i(d['trainingSessions'], 0);
    m.pesosFalladosCarrera = _i(d['pesosFalladosCarrera'], 0);
    m.avancesDeMontaje = _i(d['avancesDeMontaje'], 0);
    // Una partida de antes se queda con el cumpleaños que sorteó el constructor.
    m.cumpleMes = _i(d['cumpleMes'], m.cumpleMes);
    m.cumpleSemana = _i(d['cumpleSemana'], m.cumpleSemana);
    m.anoDelTurron = _i(d['anoDelTurron'], 0);
    m.seRetiroCampeon = d['seRetiroCampeon'] as bool? ?? false;
    m.ligaDelAdios = d['ligaDelAdios'] as String? ?? '';
    m.golpesDados = _i(d['golpesDados'], 0);
    m.golpesRecibidos = _i(d['golpesRecibidos'], 0);
    m.segundosEnLaJaula = _i(d['segundosEnLaJaula'], 0);
    m.kilosCortados = (d['kilosCortados'] as num?)?.toDouble() ?? 0;
    m.kmCorridos = (d['kmCorridos'] as num?)?.toDouble() ?? 0;
    m.kotsUFARisk = d['kotsUFARisk'] as bool? ?? false;
    m.pressRating = _i(d['pressRating'], 30);
    m.unlockedAchievements = Set<String>.from((d['unlockedAchievements'] as List?) ?? []);
    // Las partidas de antes de la cuenta no lo tienen: se les da al guardar.
    m.idDeCarrera = d['idCarrera'] as String? ?? '';
    m.rivalryFights = Map<String, int>.from((d['rivalryFights'] as Map?) ?? {});
    m.rachaParaVolver = Map<String, int>.from((d['rachaParaVolver'] as Map?) ?? {});
    m.palmares = [
      for (final raw in (d['palmares'] as List?) ?? const [])
        PremioGanado(_i((raw as Map)['ano'], 0), raw['titulo'] as String? ?? ''),
    ];
    // La prensa (noviembre de 2026). Una partida de antes empieza sin archivo.
    try {
      m.noticias = [
        for (final raw in (d['noticias'] as List?) ?? const [])
          Noticia.fromJson(Map<String, dynamic>.from(raw as Map)),
      ];
    } catch (_) {
      m.noticias = [];
    }
    m.contadorNoticias = _i(d['contadorNoticias'], m.noticias.isEmpty ? 0 : m.noticias.first.numero);
    m.socialNewsFeed = [for (final x in (d['dicho'] as List?) ?? const []) '$x'];
    m.socialFeed = [for (final x in (d['muro'] as List?) ?? const []) ?SocialPost.fromRow(x)];
    m.ultimaNoticiaVista = _i(d['ultimaNoticiaVista'], m.contadorNoticias);
    // La app de vídeos (diciembre de 2026). Una partida de antes la siembra al
    // abrirla por primera vez.
    try {
      m.tubo = Tubo.fromJson(d['tubo']);
    } catch (_) {
      m.tubo = Tubo();
    }
    (d['reinados'] as Map?)?.forEach((clave, lista) {
      m.historiaTitulos[clave as String] = [
        for (final raw in lista as List) ?_reinado(raw, m.year),
      ];
    });

    // Restaurar estilo de pelea
    final styleIdx = _i(d['fightingStyle'], 0);
    m.currentFighter.fightingStyle = FightingStyle.values[styleIdx.clamp(0, FightingStyle.values.length - 1)];
    m.academyLevel = _i(d['academyLevel'], 0);
    m.patrimonio = Patrimonio.fromJson(d['patrimonio']);
    m.hasPersonalBrand = d['hasPersonalBrand'] as bool? ?? false;
    m.suspensionMedica = _i(d['medicalClearance'], 0);
    m.suspensionHastaAlta = d['suspensionHastaAlta'] == true;
    m.motivoSuspension = d['motivoSuspension'] as String? ?? '';
    m.paisDelJugador = d['paisDelJugador'] as String? ?? 'España';
    m.versionPaises = _i(d['versionPaises'], 0);
    m.mejorPuestoP4P = _i(d['mejorPuestoP4P'], 99);
    m.entrenador = CarreraDeEntrenador.fromJson(d['entrenador']);
    m.objetivos = [
      for (final o in (d['objetivos'] as List? ?? const [])) ?Objetivo.fromJson(o),
    ];
    m.objetivosAno = (d['objetivosAno'] as num?)?.toInt() ?? 0;
    m.objetivosBaseHistorial = (d['objetivosBase'] as num?)?.toInt() ?? 0;
    m.temporadasRedondas = (d['temporadasRedondas'] as num?)?.toInt() ?? 0;
    m.deberesHechos = (d['deberesHechos'] as num?)?.toInt() ?? 0;
    m.deberes = Deberes.fromJson(d['deberes']);
    m.poseedoresDeRecords = {
      for (final e in ((d['records'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}',
    };
    m.recordsBatidos = (d['recordsBatidos'] as num?)?.toInt() ?? 0;
    m.ahijado = d['ahijado'] as String?;
    m.tiron = (d['tiron'] as num?)?.toInt() ?? tironInicial(m.currentFighter);
    // Las partidas de antes: el rodaje se estima por la carrera.
    final rodaje = rodajeEstimado(m.currentFighter);
    m.nochesGrandes = (d['nochesGrandes'] as num?)?.toInt() ?? rodaje.grandes;
    m.nochesEnormes = (d['nochesEnormes'] as num?)?.toInt() ?? rodaje.enormes;
    m.medallasDeGrappling = [for (final x in (d['medallasGrappling'] as List?) ?? const []) '$x'];
    m.ciudadBase = d['ciudadBase'] as String?;
    nombresCambiados.addAll({
      for (final e in ((d['gimnasiosRenombrados'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}',
    });
    m.mesesEnLaBase = (d['mesesEnLaBase'] as num?)?.toInt() ?? 0;
    m.segundaVida = d['segundaVida'] is Map ? SegundaVida.fromJson(d['segundaVida'] as Map) : null;
    m.calorDeRivalidad = {
      for (final e in ((d['calorDeRivalidad'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
    };
    m.equipoTecnico = {
      for (final e in ((d['equipoTecnico'] as Map?) ?? const {}).entries)
        if (e.value is Map) nombreDeLaClave('${e.key}'): EstadoDelMiembro.fromJson(e.value as Map),
    };
    m.tecnicos = TecnicosDePartida.fromJson(d['tecnicos']);
    m.ultimoTorneoDeGrappling = (d['ultimoTorneoGrappling'] as num?)?.toInt() ?? -99;
    // Las opciones: las partidas de antes, las de siempre (mercado encendido).
    m.opciones = OpcionesDePartida.fromJson(d['opciones']);
    m.estadoDeLigas = {
      for (final e in ((d['estadoDeLigas'] as Map?) ?? const {}).entries)
        if (e.value is Map) '${e.key}': EstadoDeLiga.fromJson(e.value as Map),
    };
    m.movimientosDelMercado = [
      for (final x in (d['movimientosMercado'] as List?) ?? const [])
        if (MovimientoDelMercado.fromJson(x) != null) MovimientoDelMercado.fromJson(x)!,
    ];
    m.aplicarLigas();
    m.ultimoOjeo = (d['ultimoOjeo'] as num?)?.toInt() ?? 0;
    m.ojeados = [for (final x in (d['ojeados'] as List? ?? const [])) '$x'];
    m.mensajes = [for (final x in (d['mensajes'] as List? ?? const [])) ?Mensaje.fromJson(x)];
    m.buzon = [for (final x in (d['buzon'] as List? ?? const [])) ?Correo.fromJson(x)];
    m.rejuvenecimientos = _i(d['rejuvenecimientos'], 0);
    // Las partidas de antes ya llevan las suyas.
    m.pausasVividas = _i(d['pausasVividas'], m.currentFighter.wins + m.currentFighter.losses + m.amateurHistory.length);
    m.recompensasDelMes = {
      for (final e in ((d['recompensasDelMes'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
    };
    m.peleaRepetida = '${d['peleaRepetida'] ?? ''}';
    m.recompensasVip = {
      for (final e in ((d['recompensasVip'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
    };
    m.frasesRecientes = Variador.leer(d['frasesRecientes']);
    m.eventoProgramado = EventoProgramado.fromJson(d['eventoProgramado']);
    m.nocheEnCurso = NocheEnCurso.fromJson(d['nocheEnCurso']);
    m.ultimaNoche = NocheDelEvento.fromJson(d['ultimaNoche']);
    m.chatsBloqueados = {for (final x in (d['chatsBloqueados'] as List? ?? const [])) '$x'};
    m.citas = [for (final x in (d['citas'] as List? ?? const [])) ?Cita.fromRow(x)];
    m.chatsSilenciados = {for (final x in (d['chatsSilenciados'] as List? ?? const [])) '$x'};
    m.amigoDeSiempre = d['amigoDeSiempre'] as String? ?? '';
    m.charlasRecientes = [for (final x in (d['charlasRecientes'] as List? ?? const [])) '$x'];
    m.semanaDePeleaAvisada = d['semanaDePeleaAvisada'] as String? ?? '';
    m.hitos = [for (final h in (d['hitos'] as List? ?? const [])) ?Hito.fromJson(h)];
    m.portadas = [for (final p in (d['portadas'] as List? ?? const [])) ?Portada.fromJson(p)];
    m.fotosDelMes = [for (final f in (d['fotosDelMes'] as List? ?? const [])) ?FotoDelMes.fromJson(f)];
    m.vida = Vida.fromJson(d['vida']);
    m.casa = TuGente.fromJson(d['casa']);
    m.primerosPasos = d['primerosPasos'] is List ? {for (final x in d['primerosPasos'] as List) '$x'} : null;
    m.consecuencias = Consecuencias.fromJson(d['consecuencias']);
    // Una partida de antes: quien ya sabía su techo lo sigue sabiendo.
    if (d['techoVivo'] == null && _i(d['trainingSessions'], 0) >= 55) m.consecuencias.formacion = 0;
    m.ultimaPelea = UltimaPelea.fromRow(d['ultimaPelea']);
    m.cartas = Cartas.fromJson(d['cartas']);
    if (d['arbitros'] case final Map a) {
      m.arbitros.addAll({
        for (final e in a.entries)
          if (e.value case final List r) '${e.key}': FichaDeArbitro.fromRow(r),
      });
    }
    m.rivalPedido = d['rivalPedido'] as String?;
    m.rivalMotivado = d['rivalMotivado'] == true;
    m.cabezaEnCasa = d['cabezaEnCasa'] == true;
    m.ultimoPeleadorDelMes = (d['peleadorDelMes'] as num?)?.toInt() ?? 0;
    m.ultimoSeminario = (d['seminario'] as num?)?.toInt() ?? 0;
    m.guiaEntrenadorVista = d['guiaEntrenador'] == true;
    m.duelosDeEntrenador = {
      for (final e in ((d['duelos'] as Map?) ?? const {}).entries)
        // En diciembre de 2026 este entrenador cambió de nombre.
        e.key == 'Carmen Ortega' ? 'Ramiro Ortega' : '${e.key}': [for (final x in (e.value as List)) (x as num).toInt()],
    };
    final int? campFuera = (d['campamentoFuera'] as num?)?.toInt();
    m.campamentoFuera = campFuera == null || campFuera < 0 || campFuera >= DestinoDeCampamento.values.length
        ? null
        : DestinoDeCampamento.values[campFuera];
    m.servicioMedico =
        ServicioMedico.values.where((x) => x.name == d['servicioMedico']).firstOrNull ?? ServicioMedico.ninguno;
    m.mesesConElServicio = (d['mesesConElServicio'] as num?)?.toInt() ?? 0;
    m.tratamientosHechos = {
      for (final e in ((d['tratamientosHechos'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
    };
    m.declivePendiente = (d['declivePendiente'] as num?)?.toDouble() ?? 0;
    m.conocimientoTecho = {
      for (final e in ((d['conocimientoTecho'] as Map?) ?? const {}).entries)
        '${e.key}': (e.value as num).toInt(),
    };
    m.nacional = CampeonatoNacional.fromJson(d['nacional']);
    m.anoDelNacional = _i(d['anoDelNacional'], 0);
    m.granPrix = GrandPrix.fromJson(d['granPrix']);
    m.reality = Reality.fromJson(d['reality']);
    m.realityGanado = d['realityGanado'] == true;
    m.esperasDeVuelta = _i(d['esperasDeVuelta'], 0);
    m.vueltas = _i(d['vueltas'], 0);
    final List bx = d['boxeo'] as List? ?? const [0, 0, 0, -9999, -1];
    if (bx.length >= 5) {
      m.victoriasBoxeo = _i(bx[0]);
      m.derrotasBoxeo = _i(bx[1]);
      m.empatesBoxeo = _i(bx[2]);
      m.ultimaLlamadaBoxeo = _i(bx[3], -9999);
      m.boxeadorFirmado = _i(bx[4], -1);
    }
    final List kb = d['kickboxing'] as List? ?? const [0, 0, 0, -9999];
    if (kb.length >= 4) {
      m.victoriasKick = _i(kb[0]);
      m.derrotasKick = _i(kb[1]);
      m.empatesKick = _i(kb[2]);
      m.ultimaLlamadaKick = _i(kb[3], -9999);
    }
    m.anoDelCasting = _i(d['anoDelCasting'], 0);
    m.temporadaEnLaCasa = TemporadaDeEntrenador.fromJson(d['temporadaEnLaCasa']);
    m.anoDeEntrenadorEnLaCasa = _i(d['anoDeEntrenadorEnLaCasa'], 0);
    m.companeros = [for (final n in (d['companeros'] as List? ?? const [])) '$n'];
    m.hijosPeleadores = [for (final n in (d['hijosPeleadores'] as List? ?? const [])) '$n'];
    m.hijoPorEntrenar = d['hijoPorEntrenar'] as String?;
    m.agendaDelEstablo = [
      for (final x in (d['agendaDelEstablo'] as List? ?? const []))
        if (PeleaDelEstablo.fromJson(x) case final PeleaDelEstablo p) p,
    ];
    m.gimnasio = {
      for (final e in ((d['gimnasio'] as Map?) ?? const {}).entries) '${e.key}': EstadoEnElGimnasio.fromJson(e.value),
    };
    m.parteDelGimnasio = [for (final x in (d['parteDelGimnasio'] as List? ?? const [])) '$x'];
    m.especialistas = {
      for (final x in (d['especialistas'] as List? ?? const []))
        if (Especialista.values.where((e) => e.name == x).firstOrNull case final Especialista e) e,
    };
    m.normasDelGimnasio = NormasDelGimnasio.values.where((n) => n.name == d['normasDelGimnasio']).firstOrNull ??
        NormasDelGimnasio.equilibrado;
    m.quimica = _i(d['quimica'], kQuimicaInicial);
    m.sparringDeEquipoHasta = _i(d['sparringDeEquipoHasta'], -1);
    m.planesDelEstablo = {
      for (final e in ((d['planesDelEstablo'] as Map?) ?? const {}).entries)
        if (PlanDeEstablo.values.where((p) => p.name == e.value).firstOrNull case final PlanDeEstablo p) '${e.key}': p,
    };
    m.campamentoFueraDelEstablo = {
      for (final e in ((d['campamentoFueraDelEstablo'] as Map?) ?? const {}).entries)
        if (DestinoDeCampamento.values.where((x) => x.name == e.value).firstOrNull case final DestinoDeCampamento x)
          '${e.key}': x,
    };
    m.sparringInvitado = {for (final x in (d['sparringInvitado'] as List? ?? const [])) '$x'};
    m.cinturonesDeBjj = {
      for (final e in ((d['cinturonesDeBjj'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}',
    };
    Map<String, int> enteros(String k) => {
          for (final e in ((d[k] as Map?) ?? const {}).entries) '${e.key}': (e.value as num?)?.toInt() ?? 0,
        };
    m.planesDeCarrera = {
      for (final e in ((d['planesDeCarrera'] as Map?) ?? const {}).entries)
        if (PlanDeCarrera.values.where((p) => p.name == e.value).firstOrNull case final PlanDeCarrera p) '${e.key}': p,
    };
    m.relacionConPromotoras = enteros('relacionConPromotoras');
    m.lineasDeRopa = enteros('lineasDeRopa');
    m.adelantos = enteros('adelantos');
    m.ultimaProvocacion = enteros('ultimaProvocacion');
    m.ultimoCambioDePeso = enteros('ultimoCambioDePeso');
    m.precioDeLasEntradas =
        PrecioDeEntradas.values.where((x) => x.name == d['precioDeLasEntradas']).firstOrNull ?? PrecioDeEntradas.normal;
    m.politicaDePeso = PoliticaDePeso.values.where((x) => x.name == d['politicaDePeso']).firstOrNull ?? PoliticaDePeso.multa;
    m.ruedaDePrensa = d['ruedaDePrensa'] == true;
    m.caraACara = d['caraACara'] == true;
    m.programaDeSalud = d['programaDeSalud'] == true;
    m.plataformaPropia = d['plataformaPropia'] == true;
    m.suscriptores = _i(d['suscriptores'], 0);
    m.contenidoActivo = d['contenidoActivo'] == true;
    m.ultimoFanFest = _i(d['ultimoFanFest'], -99);
    m.coPromocionCon = d['coPromocionCon'] as String?;
    m.peleasInterinas = {for (final x in (d['peleasInterinas'] as List? ?? const [])) '$x'};
    m.interinos = {for (final e in ((d['interinos'] as Map?) ?? const {}).entries) '${e.key}': '${e.value}'};
    m.revanchasPedidas = {for (final x in (d['revanchasPedidas'] as List? ?? const [])) '$x'};
    m.cancionDeEntrada =
        CancionDeEntrada.values.where((x) => x.name == d['cancionDeEntrada']).firstOrNull ?? CancionDeEntrada.rock;
    m.desconectadoDeRedes = d['desconectadoDeRedes'] == true;
    m.ultimoEncuentro = _i(d['ultimoEncuentro'], -99);
    m.ultimaAparicion = _i(d['ultimaAparicion'], -99);
    m.ultimoCambioDeImagen = _i(d['cambioDeImagen'], -99);
    m.estilo = TuEstilo.fromJson(d['estilo']);
    m.rehab = Rehabilitacion.fromJson(d['rehab']);
    m.perro = Perro.fromJson(d['perro']);
    m.ultimasVacaciones = d['vacaciones'] as int? ?? -999;
    m.miCanal = MiCanal.fromJson(d['miCanal']);
    m.rivalesEstudiados = {for (final x in (d['rivalesEstudiados'] as List? ?? const [])) '$x'};
    m.candidatosDePrueba = [for (final x in (d['candidatosDePrueba'] as List? ?? const [])) '$x'];
    m.ultimasPruebas = _i(d['ultimasPruebas'], -99);
    m.clasesAbiertas = d['clasesAbiertas'] == true;
    m.cursos = {
      for (final x in (d['cursos'] as List? ?? const []))
        if (CursoDeEntrenador.values.where((c) => c.name == x).firstOrNull case final CursoDeEntrenador c) c,
    };
    m.entrenamientosAbiertos = {for (final x in (d['entrenamientosAbiertos'] as List? ?? const [])) '$x'};
    m.ultimaCenaCon = enteros('ultimaCenaCon');
    m.pujas = {
      for (final e in ((d['pujas'] as Map?) ?? const {}).entries)
        '${e.key}': [for (final p in (e.value as List? ?? const [])) if (p is Map) PujaPorCliente.fromJson(p)],
    };
    m.ultimaAgenciaLibre = enteros('ultimaAgenciaLibre');
    m.communityManagers = {for (final x in (d['communityManagers'] as List? ?? const [])) '$x'};
    m.exhibiciones = [for (final x in (d['exhibiciones'] as List? ?? const [])) if (x is Map) Exhibicion.fromJson(x)];
    m.asesorFiscal = d['asesorFiscal'] == true;
    m.patrocinadorPrincipal = d['patrocinadorPrincipal'] == true;
    m.galaDelAno = _i(d['galaDelAno'], 0);
    m.derechosHasta = _i(d['derechosHasta'], -1);
    m.centroDeAltoRendimiento = d['centroDeAltoRendimiento'] == true;
    m.rivalDelMes = d['rivalDelMes'] as String?;
    m.mesDelRival = _i(d['mesDelRival'], -1);
    m.paisDelRival = d['paisDelRival'] as String? ?? '';
    m.contraprogramado = d['contraprogramado'] == true;
    m.crisisDeClientes = [
      for (final x in (d['crisisDeClientes'] as List? ?? const []))
        if (CrisisDeCliente.fromJson(x) case final CrisisDeCliente c) c,
    ];
    m.gimnasioDeLosCompaneros = d['gimnasioDeLosCompaneros'] as String? ?? '';
    m.ultimaSesionPsicologo = _i(d['ultimaSesionPsicologo'], -99);
    _cargarRealismo(m, d['realismo']);

    final co = d['currentOffer'];
    if (co is Map<String, dynamic>) {
      FightOffer oferta(Map<String, dynamic> o) => FightOffer(
            _fighterFromJson(o['opponent'] as Map<String, dynamic>),
            _i(o['week'], m.week),
            _i(o['month'], m.month),
            _i(o['year'], m.year),
            _i(o['purse'], 0),
            peso: o['peso'] as String?,
            sede: Sede.fromJson(o['sede']),
            pocoAviso: o['pocoAviso'] == true,
            etiqueta: o['etiqueta'] as String?,
          )
            ..superpelea = o['superpelea'] == true
            ..interino = o['interino'] == 1
            ..eliminatoria = o['eliminatoria'] == 1
            ..sinCinturon = o['sinCinturon'] == 1
            ..granPrix = o['granPrix'] == true
            ..rivalLiga = o['rivalLiga'] as String? ?? '';
      m.currentOffer = oferta(co)
        ..otras = [
          for (final x in (co['otras'] as List? ?? const []))
            if (x is Map<String, dynamic>) oferta(x),
        ];
    }

    final lo = d['leagueOffer'];
    if (lo is Map<String, dynamic>) {
      final acr = deAntes(lo['acronym'] as String?);
      // Si la liga ya no existiera en una versión futura, se descarta la
      // oferta en vez de reventar la carga entera.
      final liga = availableLeagues.where((l) => l.acronym == acr).firstOrNull;
      if (liga != null) {
        m.currentLeagueOffer = LeagueOffer(
          liga,
          _i(lo['fights'], 1),
          _i(lo['purse'], liga.basePurse),
          isRenewal: lo['isRenewal'] == true,
          isFirstPro: lo['isFirstPro'] == true,
          anticipada: lo['anticipada'] == true,
          rival: lo['rival'] is Map<String, dynamic>
              ? _fighterFromJson(lo['rival'] as Map<String, dynamic>)
              : null,
          mesa: lo['mesa'] is Map ? Mesa.fromJson(Map<String, dynamic>.from(lo['mesa'] as Map)) : null,
          otras: [
            for (final x in (lo['otras'] as List? ?? const []))
              if (x is Map && availableLeagues.any((l) => l.acronym == deAntes(x['acronym'] as String?)))
                LeagueOffer(availableLeagues.firstWhere((l) => l.acronym == deAntes(x['acronym'] as String?)),
                    _i(x['fights'], 1), _i(x['purse'], 0)),
          ],
        );
      }
    }

    // Recuperar la pelea firmada. En partidas guardadas antes de esto la
    // clave no existe y simplemente se queda sin pelea, como hasta ahora.
    final sf = d['scheduledFight'];
    if (sf is Map<String, dynamic>) {
      m.scheduledFight = _fechaFromJson(sf, m);
      // Antes no se guardaba: al volver, la pelea se quedaba sin árbitro.
      m.assignedReferee = arbitroPorNombre(d['arbitro']);
    }
    final otra = d['segundaFecha'];
    if (otra is Map<String, dynamic>) {
      m
        ..segundaFecha = _fechaFromJson(otra, m)
        ..ligaDeLaSegunda = '${otra['liga'] ?? ''}';
      // Una partida de antes puede traer las dos el mismo día.
      m.ordenarLasFechas();
    }

    final investList = (d['investments'] as List?) ?? [];
    for (final raw in investList) {
      final s = raw as Map<String, dynamic>;
      final riskIdx = (_i(s['risk'], 0)).clamp(0, InvestmentRisk.values.length - 1);
      m.activeInvestments.add(Investment(
        s['name'] as String,
        _i(s['amount']),
        _i(s['weeklyReturn']),
        _i(s['weeksLeft']),
        InvestmentRisk.values[riskIdx],
        hasLost: s['hasLost'] as bool? ?? false,
      ));
    }

    // Restaurar contratos de patrocinio activos
    m.huecosComprados = _i(d['huecosDeMarca'], 0).clamp(0, Manager.kPrecioDelHueco.length);
    final sponsorList = (d['activeSponsors'] as List?) ?? [];
    for (final raw in sponsorList) {
      final s = raw as Map<String, dynamic>;
      final sponsor = Sponsor(
        s['name'] as String,
        s['description'] as String? ?? '',
        _i(s['monthlyIncome']),
        _i(s['minReputation'], 0),
      );
      m.activeSponsors.add(ActiveSponsorContract(
        sponsor,
        _i(s['monthsTotal']),
        _i(s['monthsRemaining']),
        _i(s['monthSigned'], 1),
        _i(s['yearSigned'], 2026),
        clausulas: [
          for (final x in (s['clausulas'] as List?) ?? const [])
            if (Clausula.fromJson(x) != null) Clausula.fromJson(x)!,
        ],
      ));
    }
    // Los contratos firmados con la economía de antes pagaban la tarifa entera
    // en cualquier liga: en la AFL, 48.000 al mes. Y hasta la 6, 2.000 al mes
    // a un 5-1 de una liga de primera fila.
    if (_i(d['v'], 1) < 8) m.reajustarPatrocinios();
    // El peso corporal de antes no medía nada (77 para todos, o 120 con la
    // dieta de definición): se empieza por el típico de la categoría.
    if (_i(d['v'], 1) < 4) m.currentFighter.currentWeightKg = 0;
    m.ritmoDeCorte = RitmoDeCorte.values[_i(d['ritmoCorte'], 1).clamp(0, RitmoDeCorte.values.length - 1)];
    m.pesoReciente = [for (final x in (d['pesoReciente'] as List?) ?? const []) (x as num).toDouble()];
    m.fallosDePeso = _i(d['fallosDePeso'], 0);
    if (d['cargaDePeso'] case [final num c, final num r]) {
      m.cargaDePeso = c.toInt();
      m.medicoRecomendoSubir = r == 1;
    }
    m.anoDeHacienda = _i(d['anoHacienda'], 0);
    m.subidaObligada = d['subidaObligada'] as bool? ?? false;
    m.rangosEnOtrosPesos
      ..clear()
      ..addAll({
        for (final e in ((d['rangosEnOtrosPesos'] as Map?) ?? const {}).entries) e.key as String: _i(e.value, 99),
      });
    m.caducaRangoEnOtroPeso
      ..clear()
      ..addAll({
        for (final e in ((d['caducaRangoEnOtroPeso'] as Map?) ?? const {}).entries) e.key as String: _i(e.value, 0),
      });
    m.ultimoCambioDeCategoria = _i(d['ultimoCambioDeCategoria'], 0);
    m.pesajesTrasBajar = _i(d['pesajesTrasBajar'], 99);
    m.vaPorElDobleCinturon = d['vaPorElDobleCinturon'] as bool? ?? false;
    m.revanchaPorElTitulo = d['revanchaPorElTitulo'] as String?;
    m.interinosDeLiga.clear();
    for (final e in (d['interinosDeLiga'] as Map? ?? const {}).entries) {
      final Interino? i = Interino.fromJson(e.value);
      if (i != null) m.interinosDeLiga['${e.key}'] = i;
    }
    final Object? tiro = d['tiroPorElTitulo'];
    m.tiroPorElTitulo = tiro is List && tiro.length == 2 && tiro[0] is String && tiro[1] is num
        ? (tiro[0] as String, (tiro[1] as num).toInt())
        : null;
    m.recurso = Recurso.fromJson(d['recurso']);
    m.duenoDelPueblo = d['duenoDelPueblo'] as String? ?? '';
    m.defensasDelPueblo = _i(d['defensasDelPueblo'], 0);
    m.anoDelPueblo = _i(d['anoDelPueblo'], 0);
    m.participaciones = [
      if (d['participaciones'] case final List l)
        for (final x in l) ?Participacion.fromRow(x),
    ];
    m.recuperacionDelCorte = _i(d['recuperacionDelCorte'], 0);
    m.contrato = d['contrato'] is Map ? Contrato.fromJson(Map<String, dynamic>.from(d['contrato'] as Map)) : null;
    m.exclusivaDe = d['exclusivaDe'] as String?;
    m.exclusivaHasta = _i(d['exclusivaHasta'], 0);
    m.avancesSinNadie = _i(d['sinNadie'], 0);
    // Un contrato firmado antes de la mesa recibe lo que pone su liga: su
    // bolsa, repartida, y sus cláusulas.
    final League? ligaActual = m.currentLeague;
    if (m.contrato == null && ligaActual != null && m.fightsLeftOnContract > 0 && !m.entrenando && !m.isRetired) {
      m.contrato = aperturaDeContrato(
        liga: ligaActual.acronym,
        prestigio: ligaActual.prestige,
        peleas: m.fightsLeftOnContract,
        total: m.currentContractPurse,
        tieneTitulo: Manager.ligaTieneTitulo(ligaActual),
        campeon: m.currentFighter.rank == 0,
      )..prima = 0;
    }
    // Un pesaje hecho no se repite al volver: sus efectos y su multa siguen.
    final pesajeGuardado = d['pesaje'];
    if (pesajeGuardado is Map<String, dynamic>) {
      m.restaurarPesaje(
        Pesaje.fromJson(pesajeGuardado),
        {for (final e in ((pesajeGuardado['mods'] as Map?) ?? const {}).entries) e.key as String: (e.value as num).toInt()},
        _i(pesajeGuardado['multa'], 0),
      );
    }
    if (m.activeSponsors.isNotEmpty) {
      m.currentSponsor = m.activeSponsors.first.sponsor;
    }

    m.amateurHistory = ((d['amateurHistory'] as List?) ?? [])
        .map((r) => _recordFromJson(r as Map<String, dynamic>))
        .toList();

    // Partidas de antes con una estatura extrema (se podían ±14 cm y luego no
    // se daba el peso nunca): al nuevo tope, y el músculo con ella.
    final Fighter yo = m.currentFighter;
    final int? cm = yo.estaturaCm;
    if (cm != null) {
      final int media = estaturaMediaDe(yo.weightClass);
      final int bueno = cm.clamp(media - kEstaturaExtrema, media + kEstaturaExtrema);
      if (bueno != cm) yo.estaturaCm = bueno;
      final double tope = masaMagraTipica(yo.weightClass) * factorDeEstatura(bueno, yo.weightClass) * 1.03;
      if (yo.masaMagraKg > tope) yo.masaMagraKg = tope;
    }

    // Una partida de antes: quien te entrena ya estaba, no acaba de llegar.
    if (d['tecnicos'] == null && m.tuGente != null) {
      final String? clave = m.entrenadorPrincipal?.clave;
      if (clave != null) m.tuGente!.add(clave);
    }
    // Una partida de antes de las cartas.
    if (d['cartas'] == null) m.cartasDeAntes();
    // Con la oferta ya decidida, la del Mundial Amateur que trae el constructor
    // no vuelve: reaparecía al abrir la partida, y más a quien vive de otro deporte.
    if (d.containsKey('leagueOffer') && d['leagueOffer'] == null) m.currentLeagueOffer = null;
    // El primer contrato obligatorio es solo para quien no ha debutado. Las
    // partidas de antes pueden traerlo guardado con peleas ya hechas.
    final ahora = m.currentFighter;
    if ((m.currentLeagueOffer?.isFirstPro ?? false) && ahora.wins + ahora.losses + ahora.draws > 0) m.currentLeagueOffer = null;
    if ((m.currentLeague != null && m.isProfessional) || ahora.wins + ahora.losses + ahora.draws > 0) m.firstLeagueOfferSent = true;
    m.sinLaJaula();
    m.sinElMundialAmateur();
    // Una partida de antes podía tenerte viviendo en una punta del mundo y
    // entrenando en la otra: la casa va donde está el gimnasio.
    m.vivirDondeEntrenas();
    return m;
  }

  static Fighter _fighterFromJson(Map<String, dynamic> d) {
    final f = Fighter(
      name: d['name'] as String,
      nickname: d['nickname'] as String? ?? '',
      age: _i(d['age']),
      weightClass: d['weightClass'] as String,
      striking: _i(d['striking']),
      grappling: _i(d['grappling']),
      submissions: _i(d['submissions']),
      takedownDefense: _i(d['takedownDefense']),
      power: _i(d['power']),
      cardio: _i(d['cardio']),
      chin: _i(d['chin']),
      discipline: _i(d['discipline']),
      injuryProneness: _i(d['injuryProneness']),
      fightIq: _i(d['fightIq']),
      charisma: _i(d['charisma']),
    );

    f.id = _i(d['id']);
    f.nombreOriginal = d['base'] as String?;
    f.wins = _i(d['wins']);
    f.losses = _i(d['losses']);
    f.draws = _i(d['draws'], 0);
    f.kos = _i(d['kos']);
    f.subs = _i(d['subs']);
    f.winStreak = _i(d['winStreak'], 0);
    f.rank = _i(d['rank']);
    f.cinturonPorUnificar = d['porUnificar'] as String? ?? '';
    f.maxChin = _i(d['maxChin'], 100);
    f.maxCardio = _i(d['maxCardio'], 100);
    f.maxPower = _i(d['maxPower'], 100);
    // Partidas anteriores al sistema de talento: valores neutros para que no
    // cambie de golpe el ritmo de una carrera ya empezada.
    f.talent = _i(d['talent'], 50);
    f.potentialCap = _i(d['potentialCap'], 84);
    // -1 en partidas viejas: el motor lo deduce del historial
    f.finisherGene = _i(d['finisherGene'], -1);
    f.morale = _i(d['morale'], 100);
    f.dudas = _i(d['dudas'], 0);
    f.golpeDeFirma = d['firma'] as String?;
    f.finalesPorArma = {
      for (final e in ((d['finalesPorArma'] as Map?) ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
    };
    f.firmaSeguida = d['firmaSeguida'] == true;
    f.pais = d['pais'] as String? ?? '';
    f.aspecto = AspectoElegido.fromJson(d['aspecto']);
    if (d['cicatrices'] is List) {
      f.cicatrices = [
        for (final r in d['cicatrices'] as List)
          if (Cicatriz.fromRow(r) case final Cicatriz c) c,
      ];
    }
    f.perkPoints = _i(d['perkPoints'], 0);
    f.socialMediaFollowers = _i(d['followers'], 1000);

    f.unlockedPerks = Set.from(
      ((d['perks'] as List?) ?? []).map(
        (i) => Perk.values[(i as int).clamp(0, Perk.values.length - 1)],
      ),
    );

    f.subSkills = Map<String, int>.from((d['subSkills'] as Map?) ?? {});
    f.trashTalkPending = d['trashTalkPending'] as bool? ?? false;
    f.wasRespectfulPending = d['wasRespectfulPending'] as bool? ?? false;

    f.history = ((d['history'] as List?) ?? [])
        .map((r) => _recordFromJson(r as Map<String, dynamic>))
        .toList();

    f.titleWins = _i(d['titleWins'], 0);
    f.titleDefenses = _i(d['titleDefenses'], 0);
    f.currentWeightKg = (d['bodyWeight'] as num?)?.toDouble() ?? 0.0;
    // Antes de la versión 5 no había músculo: se calcula de lo que pesaba.
    f.masaMagraKg = (d['magra'] as num?)?.toDouble() ?? 0.0;
    f.techoMagraKg = (d['techoMagra'] as num?)?.toDouble() ?? 0.0;
    f.estaturaCm = (d['estatura'] as num?)?.toInt();
    f.cortesExtremos = _i(d['cortesExtremos'], 0);

    final chronicList = (d['chronicInjuries'] as List?) ?? [];
    for (final raw in chronicList) {
      final s = raw as Map<String, dynamic>;
      final locIdx = (_i(s['location'], 0)).clamp(0, InjuryLocation.values.length - 1);
      final sevIdx = (_i(s['severity'], 0)).clamp(0, InjurySeverity.values.length - 1);
      f.chronicInjuries.add(ChronicInjury(
        InjuryLocation.values[locIdx],
        InjurySeverity.values[sevIdx],
      ));
    }

    return f;
  }

  static FightRecord _recordFromJson(Map<String, dynamic> d) => FightRecord(
    opponentName: d['opponent'] as String,
    result: d['result'] as String,
    method: d['method'] as String,
    round: _i(d['round']),
    leagueName: NameOverrides.ligaVisible(d['league'] as String),
    detalle: d['detalle'] as String? ?? '',
    ano: _i(d['ano'], 0),
    mes: _i(d['mes'], 0),
    media: _i(d['media'], 0),
    porTitulo: d['porTitulo'] as bool? ?? false,
    bono: d['bono'] as String? ?? '',
    stats: EstadisticasPelea.fromJson(d['stats']),
    segundos: _i(d['seg'], 0),
    nota: (d['nota'] as num?)?.toDouble() ?? 0,
    evento: d['ev'] as String? ?? '',
    lugar: d['lu'] as String? ?? '',
  );
}

/// Lo de lib/realismo.dart: el peleador, el entrenador, el promotor y el
/// agente. Una partida de antes no lo trae y empieza de cero.
void _cargarRealismo(Manager m, Object? raw) {
  final Map d = raw is Map ? raw : const {};
  int i(String k, int def) => (d[k] as num?)?.toInt() ?? def;
  Map<String, int> enteros(String k) => {
        for (final e in ((d[k] as Map?) ?? const {}).entries)
          if (e.value is num) '${e.key}': (e.value as num).toInt(),
      };
  Set<String> textos(String k) => {for (final x in (d[k] as List? ?? const [])) '$x'};
  m.lesionPorDecidir = i('lesionPorDecidir', 0);
  m.peleaTocado = i('peleaTocado', 0);
  m.fallosConLaPromotora = enteros('fallosConLaPromotora');
  m.pesosBuenosSeguidos = i('pesosBuenosSeguidos', 0);
  m.sinTituloPorPeso = d['sinTituloPorPeso'] == true;
  m.rescisionPendiente = d['rescisionPendiente'] == true;
  m.idiomas = enteros('idiomas');
  m.claseDeIdioma = d['claseDeIdioma'] as String?;
  m.cruceDelEstablo = CruceEnElEstablo.fromJson(d['cruceDelEstablo']);
  m.amateur = {
    for (final e in ((d['amateur'] as Map?) ?? const {}).entries) '${e.key}': PalmaresAmateur.fromJson(e.value),
  };
  m.ultimoTorneoAmateur = enteros('ultimoTorneoAmateur');
  m.becados = textos('becados');
  m.becadosQueTriunfan = textos('becadosQueTriunfan');
  m.sociosPorBecas = i('sociosPorBecas', 0);
  m.marcaDelGimnasio = d['marcaDelGimnasio'] as String?;
  m.ofertaDeMarcaDelGimnasio = d['ofertaDeMarcaDelGimnasio'] as String?;
  m.contentoDeLaMarca = i('contentoDeLaMarca', 60);
  m.visadoHasta = enteros('visadoHasta');
  m.asociacionFormada = d['asociacionFormada'] == true;
  m.peticionDeLaAsociacion = d['peticionDeLaAsociacion'] == true;
  m.subidaPorLaAsociacion = i('subidaPorLaAsociacion', 0);
  m.huelgaHasta = i('huelgaHasta', -1);
  m.ultimaPeticion = i('ultimaPeticion', -99);
  m.antipirateria = d['antipirateria'] == true;
  m.credibilidadDelRanking = i('credibilidadDelRanking', kCredibilidadInicial);
  m.estelarCaida = d['estelarCaida'] == true;
  m.marcaDeRopa = d['marcaDeRopa'] as String?;
  m.ofertaDeRopa = d['ofertaDeRopa'] as String?;
  m.tentaciones = [
    for (final x in (d['tentaciones'] as List? ?? const []))
      if (Tentacion.fromJson(x) case final Tentacion t) t,
  ];
  m.ultimaTentacionTuya = i('ultimaTentacionTuya', -99);
  m.licenciasDeAgente = textos('licenciasDeAgente');
  m.acompanadas = textos('acompanadas');
  m.planesDeRetirada = textos('planesDeRetirada');
  // La lesión por decidir no se guarda como evento: se vuelve a preguntar.
  if (m.lesionPorDecidir > 0 && m.pendingEvent == null) m.pendingEvent = m.eventoDeLesionOculta();
}

/// Un reinado guardado: en lista, o en mapa en las partidas hasta la versión 8.
Reinado? _reinado(Object? raw, int ano) {
  if (raw is List && raw.length >= 6) {
    return Reinado(
      nombre: raw[0] as String? ?? '',
      desdeMes: SaveGame._i(raw[1], 1),
      desdeAno: SaveGame._i(raw[2], ano),
      hastaMes: SaveGame._i(raw[3], 0),
      hastaAno: SaveGame._i(raw[4], 0),
      defensas: SaveGame._i(raw[5], 0),
    );
  }
  if (raw is! Map) return null;
  return Reinado(
    nombre: raw['nombre'] as String? ?? '',
    desdeMes: SaveGame._i(raw['desdeMes'], 1),
    desdeAno: SaveGame._i(raw['desdeAno'], ano),
    hastaMes: SaveGame._i(raw['hastaMes'], 0),
    hastaAno: SaveGame._i(raw['hastaAno'], 0),
    defensas: SaveGame._i(raw['defensas'], 0),
  );
}
