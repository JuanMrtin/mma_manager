// Lo que la partida apunta en el archivo (lib/archivo.dart) y cómo lo lee. Las
// reglas del archivo están allí; aquí, qué merece recordarse de lo que pasa en
// el juego. Sin interfaz (test/archivo_test.dart).
import 'dart:math';

import 'archivo.dart';
import 'caracter.dart';
import 'cartas.dart';
import 'catalogo.dart';
import 'tu_gente.dart';
import 'equipo_tecnico.dart';
import 'fighter.dart';
import 'league.dart';
import 'fuera_de_casa.dart';
import 'manager.dart';
import 'premios.dart';
import 'realismo_config.dart';
import 'relaciones.dart';
import 'shop.dart';
import 'tecnicos_de_la_partida.dart';
import 'world_sim.dart';

/// Desde este prestigio, un cinturón es historia del deporte.
const int kPrestigioHistorico = 60;

/// Por debajo de este, el cinturón se recuerda unos años; el reinado queda
/// siempre en `Manager.historiaTitulos`.
const int kPrestigioConocido = 35;

int importanciaDelTitulo(League? l) => l == null
    ? 2
    : l.prestige >= 80
        ? 5
        : l.prestige >= kPrestigioHistorico
            ? 4
            : l.prestige >= kPrestigioConocido
                ? 3
                : 2;

League? _liga(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull;

extension MemoriaDelMundo on Manager {
  Detalle get detalleDelArchivo => switch (opciones.realismo.modoDe(Sistema.archivo)) {
        Modo.apagado => Detalle.soloLoTuyo,
        Modo.simplificado || Modo.automatico => Detalle.loImportante,
        Modo.completo => Detalle.todo,
      };

  /// Tu número. Entrenando sigues siendo tú, no tu pupilo.
  int get tuId {
    if (entrenador == null) return idTuyo = idDe(currentFighter);
    if (idTuyo == 0) idTuyo = personas.delCatalogo('tu');
    return idTuyo;
  }

  /// Cómo se llama hoy, esté en activo o no.
  String nombreDeId(int id) {
    if (id <= 0) return '';
    if (id == tuId) return tuNombreDeSiempre;
    final String? enActivo = persona(id)?.name ?? archivo.fichas[id]?.nombre ?? losDeportes.mundo.porId(id)?.nombre;
    if (enActivo != null) return enActivo;
    final String? clave = personas.claveDelCatalogo(id);
    return clave == null
        ? ''
        : tecnicos.fichas[clave]?.nombre ?? casa.porClave(clave)?.nombre ?? representantes.oficinas[clave]?.nombre ?? nombreDeLaClave(clave);
  }

  /// El número de alguien por su nombre: del mundo, de los que se recuerdan o de
  /// tu equipo. 0 si no se sabe quién es.
  int idPorNombre(String nombre) {
    if (nombre.isEmpty) return 0;
    if (nombre == tuNombreDeSiempre) return tuId;
    if (nombre == currentFighter.name) return idDe(currentFighter);
    final Fighter? f = delMundo(nombre);
    if (f != null) return idDe(f);
    for (final e in archivo.fichas.entries) {
      if (e.value.nombre == nombre) return e.key;
    }
    final String clave = tecnicos.porNombre(nombre)?.clave ??
        representantes.oficinas.values.where((o) => o.nombre == nombre).firstOrNull?.clave ??
        claveDelNombre(nombre);
    return clave == nombre ? 0 : personas.delCatalogo(clave);
  }

  void _ficharle(Fighter f) {
    final int id = idDe(f);
    if (id == tuId) return;
    final Ficha x = archivo.fichas[id] ??= Ficha(f.name);
    x
      ..nombre = f.name
      ..base = f.nombreOriginal ?? (f.creado ? '' : null)
      ..peso = f.weightClass
      ..pais = f.pais;
  }

  /// Apunta algo. En [quien], peleadores o números; el protagonista, primero.
  Hecho? recordar(
    TipoDeHecho tipo, {
    List<Object> quien = const [],
    String org = '',
    String peso = '',
    Hecho? causa,
    int importancia = 2,
    Map<String, Object> datos = const {},
    int? ano,
    int? mes,
  }) {
    final int tu = tuId;
    final List<int> ids = [for (final q in quien) q is Fighter ? idDe(q) : q as int]..removeWhere((i) => i <= 0);
    final int m = mes ?? month, a = ano ?? year;
    final Hecho? h = archivo.apuntar(
      tipo,
      // Al cerrar el año, enero todavía es el mes 13.
      ano: m > 12 ? a + 1 : a,
      mes: m > 12 ? m - 12 : max(1, m),
      quien: ids,
      org: org,
      peso: peso,
      causa: causa?.id ?? 0,
      importancia: importancia,
      datos: datos,
      tu: tu,
      detalle: detalleDelArchivo,
    );
    if (h == null) return null;
    cartaDelHecho(h);
    for (final q in quien) {
      if (q is Fighter) _ficharle(q);
      if (q is int && q > 0 && !archivo.fichas.containsKey(q)) {
        final Fighter? f = persona(q);
        if (f != null) _ficharle(f);
      }
    }
    return h;
  }

  // ── Lo que se apunta ──────────────────────────────────────────────────────

  /// Una pelea tuya (o de los tuyos: entonces vas en la esquina).
  Hecho? recordarPelea(Fighter suyo, Fighter rival, {
    required String resultado,
    required String metodo,
    required int asalto,
    required bool titulo,
    String org = '',
  }) {
    final bool deTuGente = idDe(suyo) != tuId;
    return recordar(
      TipoDeHecho.pelea,
      quien: [if (resultado == 'L') ...[rival, suyo] else ...[suyo, rival], if (deTuGente) tuId],
      org: org,
      peso: suyo.weightClass,
      importancia: titulo ? 4 : 3,
      datos: {
        'm': metodo,
        'a': asalto,
        if (titulo) 't': 1,
        // Cuál de los dos es el tuyo.
        if (deTuGente) 's': idDe(suyo),
        if (resultado == 'D' || resultado == 'NC') 'r': resultado,
      },
    );
  }

  /// Hay campeón nuevo. Si lo ganó peleando, con quién y cómo.
  Hecho? recordarTitulo(String org, String peso, String campeon, {String? anterior, int defensas = 0}) {
    final Fighter? c = campeon == currentFighter.name ? currentFighter : delMundo(campeon);
    if (c == null) return null;
    final FightRecord? ultima = c.history.firstOrNull;
    final bool peleando = ultima != null &&
        ultima.porTitulo && ultima.result == 'W' && ultima.ano == year && ultima.mes == month;
    final int otro = peleando ? idPorNombre(ultima.opponentName) : 0;
    final int antes = anterior == null ? 0 : idPorNombre(anterior);
    return recordar(
      TipoDeHecho.titulo,
      quien: [c, if (otro > 0) otro],
      org: org,
      peso: peso,
      importancia: importanciaDelTitulo(_liga(org)),
      datos: {
        if (peleando) ...{'m': ultima.method, 'a': ultima.round} else 'sin': 1,
        if (antes > 0 && antes == otro) 'df': defensas else 'vacante': 1,
      },
    );
  }

  void recordarVacante(String org, String peso, String deja, int defensas) => recordar(
        TipoDeHecho.tituloVacante,
        quien: [idPorNombre(deja)],
        org: org,
        peso: peso,
        importancia: importanciaDelTitulo(_liga(org)) - 1,
        datos: {'df': defensas},
      );

  /// Cuelga los guantes. Se recuerda a quien fue alguien y a quien ya sale en la
  /// historia de la partida.
  Hecho? recordarRetirada(Fighter f, {bool contigo = false}) {
    final int id = idDe(f);
    final List<Hecho> suyo = archivo.de(id);
    final bool campeon = f.rank == 0 ||
        f.titleWins > 0 ||
        suyo.any((h) => h.tipo == TipoDeHecho.titulo && h.quien.first == id);
    final bool notable = f.rank <= 15 && f.wins >= 8;
    if (!campeon && !notable && suyo.isEmpty && !contigo) return null;
    final Hecho? h = recordar(
      TipoDeHecho.retirada,
      quien: [f, if (contigo) tuId],
      org: ligaDeEtiqueta(f.leagueTag) ?? '',
      peso: f.weightClass,
      importancia: contigo
          ? 4
          : [importanciaDelTitulo(_liga(ligaDeEtiqueta(f.leagueTag) ?? '')) - (campeon ? 0 : 1), 1].reduce(max),
      datos: {'rec': '${f.wins}-${f.losses}-${f.draws}', 'e': f.age},
    );
    if (h != null && id != tuId) {
      _ficharle(f);
      archivo.fichas[id]!
        ..fin = h.ano
        ..record = '${f.wins}-${f.losses}-${f.draws}';
    }
    return h;
  }

  /// Ficha por una de las grandes, o es alguien de quien ya hay historia.
  void recordarFichaje(Fighter f, League liga) {
    final bool conocido = archivo.de(idDe(f)).isNotEmpty;
    if (liga.acronym != 'UFA' && !conocido) return;
    recordar(TipoDeHecho.fichaje, quien: [f], org: liga.acronym, peso: f.weightClass, importancia: conocido && liga.acronym == 'UFA' ? 2 : 1);
  }

  /// Quién trabaja contigo, dónde entrenas y para quién peleas, en claves.
  Set<String> get _tuGenteAhora {
    final r = <String>{
      if (!isRetired && currentStaff != availableStaff.first) currentStaff.clave,
      if (!isRetired && currentCorner != availableCorners.first) currentCorner.clave,
      for (final c in playerGym?.coaches ?? const []) c.clave as String,
      if (agentContract != null) agentContract!.agent.clave,
      if (!isRetired && currentGym != null) currentGym!.clave,
      ?entrenadorPrincipal?.clave,
      if (!isRetired && currentLeague != null) 'liga.${currentLeague!.acronym}',
      if (entrenando) 'pupilo.${idDe(currentFighter)}',
    };
    void gente(String que, Iterable<String> nombres) {
      for (final n in nombres) {
        final int id = idPorNombre(n);
        if (id > 0) r.add('$que.$id');
      }
    }

    if (entrenando) gente('pupilo', companeros);
    gente('cliente', segundaVida?.agencia?.representados.keys ?? const []);
    gente('contrato', segundaVida?.promotora?.contratos.keys ?? const []);
    return r;
  }

  /// Compara con la última vez y apunta quién llega y quién se va. Hay más de
  /// cuarenta sitios donde cambia tu equipo: mirándolo aquí no se escapa
  /// ninguno.
  void mirarTuGente() {
    // Medio año fuera no es dejar a nadie: te esperan.
    if (fuera != null) return;
    final Set<String> ahora = _tuGenteAhora;
    final Set<String>? antes = tuGente;
    tuGente = ahora;
    // La primera vez solo se mira: no se inventa desde cuándo.
    if (antes == null) return;
    for (final x in ahora.difference(antes)) {
      _cambioEnTuGente(x, true);
    }
    // Al colgar los guantes se deja todo a la vez: ya lo cuenta la retirada.
    const alRetirarte = {'entrenador', 'tecnico', 'personal', 'esquina', 'agente', 'gimnasio', 'liga'};
    for (final x in antes.difference(ahora)) {
      if (isRetired && alRetirarte.contains(x.split('.').first)) continue;
      _cambioEnTuGente(x, false);
    }
  }

  void _cambioEnTuGente(String x, bool llega) {
    final int p = x.indexOf('.');
    final String que = x.substring(0, p), cual = x.substring(p + 1);
    // «entrenador.3» es su clave, no la persona número 3.
    final int? id = que == 'entrenador' ? null : int.tryParse(cual);
    if (que == 'gimnasio') {
      if (llega) recordar(TipoDeHecho.gimnasio, quien: [tuId], importancia: 3, datos: {'que': x});
      return;
    }
    if (que == 'liga') {
      if (llega) {
        recordar(TipoDeHecho.fichaje,
            quien: [entrenando ? idDe(currentFighter) : tuId, if (entrenando) tuId], org: cual, importancia: 3);
      }
      return;
    }
    if (que == 'entrenador' && !llega) leDejasteAtras(x);
    recordar(llega ? TipoDeHecho.juntos : TipoDeHecho.separados,
        quien: [tuId, id ?? personas.delCatalogo(x)], importancia: 3, datos: {'que': que});
  }

  // ── Lo que se lee ─────────────────────────────────────────────────────────

  /// Lo que has vivido con [f], en orden.
  List<Hecho> vuestraHistoria(Fighter f) => archivo.entre(tuId, idDe(f));

  int get _ahora => year * 12 + min<int>(month, 12) - 1;

  bool get _conRelaciones => opciones.realismo.activo(Sistema.relaciones);

  /// Cómo es alguien hoy (lib/caracter.dart). Con las relaciones apagadas, como
  /// nació: nadie cambia.
  Personalidad personalidad(int id) {
    final Fighter? f = persona(id);
    // Los tuyos nacen de su propia semilla (lib/cercanos.dart).
    final suyo = f == null ? cercano(id) : null;
    if (suyo != null) {
      return personalidadDe(personalidadBase(suyo.semilla), id: id, edad: suyo.edad(year), vivido: _conRelaciones ? archivo.de(id) : const []);
    }
    final String nombre = nombreDeId(id);
    final bool delEquipo = f == null && personas.claveDelCatalogo(id) != null && id != tuId;
    final Personalidad base = personalidadBase(id,
        disciplina: f?.discipline, carisma: f?.charisma, caracter: delEquipo ? caracterDelMiembro(nombre) : null);
    final Personalidad hoy = _conRelaciones ? personalidadDe(base, id: id, edad: f?.age ?? 0, vivido: archivo.de(id)) : base;
    // Tú eres, además, lo que decides.
    return id != tuId || casa.manera.isEmpty
        ? hoy
        : Personalidad({for (final r in Rasgo.values) r: (hoy[r] + (casa.manera[r] ?? 0)).clamp(1, 99)});
  }

  /// Lo que [de] siente por [a]. Donde el juego ya llevaba una cifra (la lealtad
  /// de tu equipo, el calor de una rivalidad), manda ella: no hay dos verdades.
  Relacion relacion(int de, int a) {
    final Relacion r = _conRelaciones
        ? relacionPor(archivo.entre(de, a), de: de, a: a, ahora: _ahora, de0: personalidad(de))
        : Relacion.ninguna;
    final int tu = tuId;
    if (de != tu && a != tu) return r;
    final String otro = nombreDeId(de == tu ? a : de);
    final int? lealtad = de == tu ? null : equipoTecnico[otro]?.lealtad;
    final int? cerca = cercano(de == tu ? a : de)?.cerca;
    if (cerca != null) return r.con(afecto: cerca, confianza: cerca);
    final int calor = calorDeRivalidad[otro] ?? 0;
    return r.con(confianza: lealtad, rivalidad: max(calor, r.rivalidad));
  }

  Set<TipoDeRelacion> comoSeLlevan(int de, int a) => tiposDe(relacion(de, a), de: de, a: a);

  /// La gente que cuenta en tu vida ahora mismo: a estos se les sigue de cerca,
  /// mes a mes. Los demás viven igual, pero su meta se calcula cuando hace falta.
  Set<int> get tuCirculo {
    final r = <int>{};
    for (final x in tuGente ?? const <String>{}) {
      final int p = x.indexOf('.');
      final String que = x.substring(0, p);
      if (que == 'gimnasio' || que == 'liga') continue;
      r.add((que == 'entrenador' ? null : int.tryParse(x.substring(p + 1))) ?? personas.delCatalogo(x));
    }
    for (final n in {
      ...companeros,
      ...rivals,
      ...calorDeRivalidad.keys,
      ...rivalesFirmados,
    }) {
      final int id = idPorNombre(n);
      if (id > 0) r.add(id);
    }
    return r..remove(tuId);
  }

  Situacion situacionDe(int id) {
    final Fighter? f = persona(id);
    if (f == null) return const Situacion(pelea: false, edad: 45);
    int seguidas = 0;
    for (final h in f.history) {
      if (h.result != 'L') break;
      seguidas++;
    }
    return Situacion(
      edad: f.age,
      puesto: f.rank,
      prestigio: _liga(ligaDeEtiqueta(f.leagueTag) ?? '')?.prestige ?? 40,
      derrotasSeguidas: seguidas,
      victorias: f.wins,
      derrotas: f.losses,
      rival: _cuentaPendiente(id),
    );
  }

  /// Quien le ganó la última vez que perdió algo importante y sigue peleando.
  int _cuentaPendiente(int id) {
    for (final h in archivo.de(id).reversed) {
      if ((h.tipo == TipoDeHecho.titulo || h.tipo == TipoDeHecho.pelea) &&
          h.quien.length > 1 && h.quien[1] == id && persona(h.quien.first) != null) {
        return h.quien.first;
      }
    }
    return 0;
  }

  /// Lo que quiere ahora mismo.
  Meta metaDe(int id) => (id == tuId ? casa.meta : null) ?? metas[id]?.meta ?? elegirMeta(situacionDe(id), personalidad(id), id: id);

  /// El mes de la gente: quién cambia de meta. Queda apuntado con lo último que
  /// le pasó, que es por lo que suele cambiar.
  void mesDeLaGente() {
    if (!_conRelaciones) return;
    final Set<int> circulo = tuCirculo;
    metas.removeWhere((id, _) => !circulo.contains(id));
    for (final id in circulo) {
      final Situacion s = situacionDe(id);
      final Personalidad p = personalidad(id);
      final MetaDePersona? m = metas[id];
      if (m == null) {
        metas[id] = MetaDePersona(elegirMeta(s, p, id: id), _ahora);
        continue;
      }
      if (!tocaOtraMeta(m, s, p, _ahora)) continue;
      final Meta nueva = elegirMeta(s, p, id: id, ronda: m.ronda + 1);
      m.ronda++;
      m.desde = _ahora;
      if (nueva == m.meta) continue;
      recordar(TipoDeHecho.cambio,
          quien: [id], importancia: 1, causa: archivo.de(id).lastOrNull, datos: {'que': nueva.name, 'de': m.meta.name});
      m.meta = nueva;
    }
  }

  /// Quiénes de tu círculo quieren lo mismo, y solo cabe uno.
  List<Choque> get choquesEnTuCirculo => choquesDeMetas(
        {for (final id in {...tuCirculo, if (!isRetired) idDe(currentFighter)}) id: metaDe(id)},
        donde: (id) {
          final Fighter? f = persona(id);
          final String? l = f == null
              ? null
              : identical(f, currentFighter)
                  ? currentLeague?.acronym
                  : ligaDeEtiqueta(f.leagueTag);
          return l == null ? '' : '$l|${f!.weightClass}';
        },
        contra: _cuentaPendiente,
      );

  /// Un hecho entre tú y [el], contado en una línea. Vacío si no se cuenta.
  String contarlo(Hecho h, int el) {
    final int tu = tuId;
    final Object? mio = h.datos['s'];
    switch (h.tipo) {
      case TipoDeHecho.pelea:
        // Con un pupilo tuyo delante, quien gana eres tú con él.
        final bool conPupilo = mio != null && mio != el;
        final String como = metodoEnPalabras('${h.datos['m'] ?? ''}'.trim());
        if (mio == el) return h.quien.first == el ? 'Ganó contigo en la esquina' : 'Perdió contigo en la esquina';
        if (h.datos.containsKey('r')) return 'Peleasteis y nadie ganó';
        final bool tuya = conPupilo ? h.quien.first == mio : h.quien.first == tu;
        if (h.datos.containsKey('t')) {
          return tuya ? 'Le ganaste por el título: $como' : 'Te ganó por el título: $como';
        }
        return tuya ? 'Le ganaste: $como' : 'Te ganó: $como';
      case TipoDeHecho.titulo:
        return h.quien.first == tu ? 'Le quitaste el cinturón' : 'Te quitó el cinturón';
      case TipoDeHecho.retirada:
        return h.quien.first == el ? 'Se retiró tras pelear contigo' : 'Te retiraste';
      case TipoDeHecho.juntos:
        return 'Empezasteis a trabajar juntos';
      case TipoDeHecho.separados:
        return switch (h.datos['fin']) {
          'seVaBien' => 'Se fue, y os despedisteis bien',
          'seVaMal' => 'Se fue dando un portazo',
          'traicion' => 'Se fue después de decirte que se quedaba',
          'leEchas' => 'Le pediste que se fuera',
          _ => 'Cada uno siguió por su lado',
        };
      case TipoDeHecho.ayuda:
        if (h.datos['que'] == 'seQuedo') return 'Le llamaron de otro sitio y se quedó contigo';
        return h.quien.first == el ? 'Te echó una mano' : 'Le echaste una mano';
      case TipoDeHecho.desplante:
        if (h.datos['que'] == 'companero') return 'Dejasteis de ser compañeros para pelear';
        if (h.datos['que'] == 'promesa') return 'No cumpliste lo que le prometiste';
        return h.quien.first == el ? 'Te dejó de lado' : 'Le dejaste de lado';
      case TipoDeHecho.provocacion:
        return h.quien.first == el ? 'Habló mal de ti' : 'Le provocaste en público';
      case TipoDeHecho.respeto:
        return h.quien.first == el ? 'Te mostró respeto' : 'Le mostraste respeto';
      case TipoDeHecho.reencuentro:
        return 'Os volvisteis a encontrar';
      case TipoDeHecho.vida:
        return h.datos['que'] == 'adios' ? 'Se fue' : '';
      default:
        return '';
    }
  }

  /// Lo vuestro, para enseñarlo: lo más reciente primero y sin repetir el
  /// cinturón que ya cuenta la pelea.
  List<(Hecho, String)> lineasDeVuestraHistoria(Fighter f) {
    final int el = idDe(f);
    final List<Hecho> todo = archivo.entre(tuId, el);
    return [
      for (final h in todo.reversed)
        if (!(h.tipo == TipoDeHecho.titulo && todo.any((x) => x.tipo == TipoDeHecho.pelea && x.cuando == h.cuando)))
          if (contarlo(h, el) case final String t when t.isNotEmpty) (h, t),
    ];
  }

  /// En una palabra, lo que hay entre vosotros.
  String comoEstais(Fighter f) {
    final int el = idDe(f);
    final Relacion r = relacion(tuId, el);
    final Set<TipoDeRelacion> t = tiposDe(r, de: tuId, a: el);
    if (t.contains(TipoDeRelacion.antagonismo) || r.rivalidad >= 65) return 'Es personal';
    if (t.contains(TipoDeRelacion.rivalidad)) return 'Rivales';
    if (t.contains(TipoDeRelacion.amistad)) return 'Amigos';
    if (t.contains(TipoDeRelacion.deteriorada)) return 'Lo vuestro se torció';
    if (t.contains(TipoDeRelacion.respeto)) return 'Os respetáis';
    return 'Os conocéis';
  }

  // ── Partidas de antes ─────────────────────────────────────────────────────

  /// Una partida sin archivo empieza con lo que ya tenía guardado: tus peleas,
  /// los campeones y los retirados. Nada más, y nada inventado.
  void importarHistoria() {
    final int tu = tuId;
    final Map<String, int> deAntes = {};
    int quienEs(String nombre) {
      final int id = idPorNombre(nombre);
      if (id > 0) return id;
      return deAntes[nombre] ??= () {
        final int nuevo = personas.nuevo();
        archivo.fichas[nuevo] = Ficha(nombre);
        return nuevo;
      }();
    }

    final List<(int, void Function())> cosas = [];
    void en(int ano, int mes, void Function(int a, int m) f) {
      if (ano <= 0 || ano * 12 + mes > year * 12 + min(month, 12)) return;
      final int m = mes.clamp(1, 12);
      cosas.add((ano * 12 + m, () => f(ano, m)));
    }

    void pelea(FightRecord h, int suyo, bool esTuya) => en(h.ano, h.mes, (a, m) {
          final int rival = quienEs(h.opponentName);
          archivo.apuntar(TipoDeHecho.pelea,
              ano: a, mes: m, tu: tu, importancia: h.porTitulo ? 4 : 3,
              quien: [if (h.result == 'L') ...[rival, suyo] else ...[suyo, rival], if (!esTuya) tu],
              org: availableLeagues.where((l) => l.name == h.leagueName).firstOrNull?.acronym ?? '',
              datos: {
                'm': h.method,
                'a': h.round,
                if (h.porTitulo) 't': 1,
                if (h.result == 'D' || h.result == 'NC') 'r': h.result,
              });
        });

    // Entrenando, las peleas guardadas son de tu pupilo: tuyas, las que
    // dirigiste. No se sabe cuáles, así que van solo las suyas de este año.
    if (entrenador == null) {
      for (final h in currentFighter.history) {
        pelea(h, tu, true);
      }
    }
    historiaTitulos.forEach((clave, lista) {
      final int corte = clave.indexOf('_');
      final String org = clave.substring(0, corte), peso = clave.substring(corte + 1);
      final int imp = importanciaDelTitulo(_liga(org));
      for (final Reinado r in lista) {
        en(r.desdeAno, r.desdeMes, (a, m) => archivo.apuntar(TipoDeHecho.titulo,
            ano: a, mes: m, tu: tu, quien: [quienEs(r.nombre)], org: org, peso: peso, importancia: imp,
            datos: const {'sin': 1}));
      }
    });
    for (final l in leyendasRetiradas) {
      // Se apuntaban al cerrar el año, sin mes.
      en(l.ano, 1, (a, m) {
        final int id = quienEs(l.nombre);
        archivo.fichas[id]
          ?..fin = a
          ..record = l.record;
        archivo.apuntar(TipoDeHecho.retirada,
            ano: a, mes: m, tu: tu, quien: [id], importancia: l.fueCampeon ? 4 : 3,
            org: availableLeagues.where((x) => x.name == l.liga).firstOrNull?.acronym ?? '',
            datos: {'rec': l.record, 'e': l.edad});
      });
    }
    // Por fecha: una causa siempre va delante. El orden se conserva en empates.
    final orden = [for (int i = 0; i < cosas.length; i++) i]
      ..sort((a, b) => cosas[a].$1 != cosas[b].$1 ? cosas[a].$1.compareTo(cosas[b].$1) : a.compareTo(b));
    for (final i in orden) {
      cosas[i].$2();
    }
    for (final h in archivo.hechos) {
      for (final q in h.quien) {
        final Fighter? f = q == tu ? null : persona(q);
        if (f != null) _ficharle(f);
      }
    }
    mirarTuGente();
    archivo.sucio = true;
  }
}
