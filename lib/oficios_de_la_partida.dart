// Tus oficios después de pelear, en la partida: lo que te llevas de la carrera,
// lo que se te da, trabajar para otro, rescatar una promotora y las decisiones
// de cada trabajo. Las reglas, en lib/oficios.dart. (test/oficios_test.dart)
import 'dart:math';

import 'aficion_de_la_partida.dart';
import 'agencia_pro.dart';
import 'archivo.dart';
import 'caracter.dart';
import 'consecuencias.dart';
import 'despues.dart';
import 'fighter.dart';
import 'fighter_database.dart' show weightClasses;
import 'gimnasios_del_mundo.dart' show redondeaCien;
import 'hitos.dart';
import 'league.dart';
import 'manager.dart';
import 'memoria.dart';
import 'mercado.dart';
import 'metas_de_negocio.dart';
import 'oficios.dart';
import 'promotora_pro.dart';
import 'promotoras_de_la_partida.dart';
import 'random_events.dart';
import 'representantes.dart';
import 'representantes_de_la_partida.dart';
import 'realismo_config.dart';
import 'reputaciones.dart';
import 'tu_gente.dart';
import 'world_sim.dart' show ligaDeEtiqueta, nivelDe;

/// Lo que se decide en cada trabajo.
enum CasoDeOficio {
  // La mesa.
  amigoEnLaJaula(Camino.mesa), pinganillo(Camino.mesa), nombreCambiado(Camino.mesa), queLoParen(Camino.mesa), otraCadena(Camino.mesa),
  tuFrase(Camino.mesa), elSobrino(Camino.mesa), elHomenaje(Camino.mesa),
  // La agencia.
  dosParaUnSitio(Camino.agencia), elPadre(Camino.agencia), elSobre(Camino.agencia), unaMas(Camino.agencia), laPuerta(Camino.agencia),
  cuatroDeLaManana(Camino.agencia), elCocheNuevo(Camino.agencia), elAmigoMalo(Camino.agencia),
  // La promotora.
  elDoble(Camino.promotora), campeonAburrido(Camino.promotora), porLosViejosTiempos(Camino.promotora), cajaVacia(Camino.promotora),
  antiguoDueno(Camino.promotora), seVaLaLuz(Camino.promotora), elAdelanto(Camino.promotora),
  // Entrenar.
  noEscucha(Camino.entrenador), laToalla(Camino.entrenador), clasesCaras(Camino.entrenador), vuelveElDeAntes(Camino.entrenador),
  loMismoQueTu(Camino.entrenador), suHermano(Camino.entrenador), elCuaderno(Camino.entrenador);

  const CasoDeOficio(this.camino);
  final Camino camino;
}

/// Meses, como poco, entre dos decisiones del mismo oficio.
const int kMesesEntreCasos = 9;

extension OficiosDeLaPartida on Manager {
  Agencia? get _ag => segundaVida?.agencia?.activa ?? false ? segundaVida!.agencia : null;
  Promotora? get _pr => segundaVida?.promotora?.activa ?? false ? segundaVida!.promotora : null;
  MesaDeComentarista? get _me => segundaVida?.mesa?.activa ?? false ? segundaVida!.mesa : null;

  bool estasEn(Camino c) => switch (c) {
        Camino.entrenador => entrenando,
        Camino.mesa => _me != null,
        Camino.promotora => _pr != null,
        Camino.agencia => _ag != null,
      };

  // ── LO QUE SE TE DA ───────────────────────────────────────────────────────

  /// Lo que eras se apunta una vez, el día que cuelgas los guantes.
  void _mirarLoQueEras() {
    if (!oficios.vacio) return;
    final e = entrenador;
    final f = currentFighter;
    oficios
      ..semilla = 1 + azarDeHistorias.nextInt(1 << 30)
      ..eras = e == null ? [f.fightIq, f.charisma, f.discipline] : [e.vision, e.carisma, 70];
  }

  int aptitudPara(Camino c) {
    _mirarLoQueEras();
    final l = oficios.eras.length == 3 ? oficios.eras : const [65, 65, 65];
    return aptitudDe(c, vision: l[0], carisma: l[1], disciplina: l[2], suerte: suerteFija(oficios.semilla, 70 + c.index));
  }

  int oficioEn(Camino c) => oficioDeHoy(aptitudPara(c), oficios.meses[c] ?? 0);

  /// Lo que aportas al enseñar, al firmar o al llenar: de -0,1 a 0,1.
  double empujeDelOficio(Camino c) => ((oficioEn(c) - 50) / 500).clamp(-0.1, 0.1);

  /// Tus metas cumplidas en ese camino y cómo te llaman.
  (String, int?) escalonEn(Camino c) {
    final OficioDeMeta o = OficioDeMeta.values.byName(c.name);
    final int n = kMetasDeNegocio.where((x) => x.oficio == o && metaDeOficioCumplida(x)).length;
    return escalonDe(c, n);
  }

  // ── LO QUE TE LLEVAS ──────────────────────────────────────────────────────

  /// La gente y las casas que te cogen el teléfono, y por qué. Sale de lo que
  /// pasó: a quién ayudaste, con quién compartiste gimnasio, a quién ganaste.
  List<Contacto> get loQueTeLlevas {
    final List<Contacto> r = [];
    final Set<String> ya = {};
    void pon(Contacto c) {
      if (ya.add(c.nombre)) r.add(c);
    }

    for (final l in todasLasPromotoras) {
      final v = promotorasDelMundo.contigo[l.acronym];
      if (v == null || v.saldo < 18) continue;
      pon(Contacto(l.name, v.saldo >= 45 ? 'Te despidieron con una cena.' : 'Acabasteis bien.', const {Camino.mesa, Camino.agencia, Camino.promotora}, org: l.acronym));
    }
    for (final h in archivo.de(tuId).reversed) {
      if (h.tipo != TipoDeHecho.ayuda || h.quien.length < 2 || h.quien.first != tuId) continue;
      final Fighter? f = persona(h.quien[1]);
      if (f != null) pon(Contacto(f.name, 'Le ayudaste cuando hacía falta.', const {Camino.agencia, Camino.promotora, Camino.entrenador}, persona: h.quien[1]));
    }
    for (final n in companeros) {
      final Fighter? f = delMundo(n);
      if (f != null) pon(Contacto(f.name, 'Habéis sudado en el mismo tatami.', const {Camino.agencia, Camino.entrenador, Camino.promotora}, persona: idDe(f)));
    }
    if (!entrenando) {
      for (final p in currentFighter.history) {
        if (p.result != 'W') continue;
        final Fighter? f = delMundo(p.opponentName);
        if (f == null || calorCon(f.name) > 30 || r.length > 14) continue;
        pon(Contacto(f.name, 'Le ganaste, y te dio la mano.', const {Camino.promotora, Camino.entrenador}, persona: idDe(f)));
      }
    }
    final Oficina? o = tuOficina;
    if (o != null) pon(Contacto(o.nombre, 'Llevó tus contratos.', const {Camino.agencia}));
    return r;
  }

  int puertasPara(Camino c) => loQueTeLlevas.where((x) => x.sirve.contains(c)).length;

  /// Si esa persona te haría caso por lo que hay entre vosotros.
  bool teDebeUna(Fighter f) {
    final int id = idDe(f);
    return archivo.de(tuId).any((h) => h.tipo == TipoDeHecho.ayuda && h.quien.length > 1 && h.quien.first == tuId && h.quien[1] == id);
  }

  // ── EMPEZAR ───────────────────────────────────────────────────────────────

  /// Al sentarte en la mesa, tu carrera pesa; lo que vales delante de un micro,
  /// también.
  void alEmpezarLaMesa(MesaDeComentarista m) =>
      mesaDeEntrada(m, aptitud: aptitudPara(Camino.mesa), saldo: (promotorasDelMundo.contigo[m.cadena]?.saldo ?? 0).round());

  void alEmpezarLaPromotora(Promotora p) {
    aptitudPara(Camino.promotora);
    oficios.hechas.remove(kConSocio);
    final int mas = (opciones.realismo.activo(Sistema.aficionados) ? p.fans * (tuAficion.fidelidad - 40).clamp(0, 50) / 100 : 0).round();
    p.fans += mas;
    p.fansPorPais[p.paisDeCasa] = (p.fansPorPais[p.paisDeCasa] ?? 0) + mas;
  }

  void alEmpezarLaAgencia(Agencia a) {
    aptitudPara(Camino.agencia);
    for (final c in loQueTeLlevas.where((c) => c.org.isNotEmpty)) {
      relacionConPromotoras[c.org] = (relacionCon(c.org) + 12).clamp(0, 100);
    }
  }

  void alEmpezarAEntrenar() => aptitudPara(Camino.entrenador);

  // ── TRABAJAR PARA OTRO ────────────────────────────────────────────────────

  Oficina? get tuCasaDeAgentes => oficios.casa.isEmpty ? null : oficinaPorClave(oficios.casa);

  /// Las que te harían un sitio: la que te llevó y las que buscan una cara.
  List<Oficina> get agenciasQueTeCogen {
    if (!conRepresentantes || estasEn(Camino.agencia)) return const [];
    final int nombre = famaDeRetirado + puertasPara(Camino.agencia);
    final l = [for (final o in representantesDelMundo.abiertas) if (o.fama <= nombre + 25 || o == tuOficina) o]
      ..sort((a, b) => b.fama.compareTo(a.fama));
    return [?tuOficina, ...l.where((o) => o != tuOficina)].take(4).toList();
  }

  String entrarEnUnaAgencia(Oficina o) {
    if (estasEn(Camino.agencia)) return 'Ya tienes tu agencia.';
    empezarComoManager();
    final Agencia? a = _ag;
    if (a == null) return '';
    a.fama = max(a.fama, (o.fama * 0.7).round());
    oficios
      ..casa = o.clave
      ..casaDesde = mesDeHoy
      ..parte = kParteDeLaCasa
      ..repartido = a.ganado
      ..sinClientes = 0;
    segundaVida!.apunta('Entras en ${o.nombre}: ${enDolares(kSueldoEnLaAgencia)} al mes, y de cada comisión tuya la casa se queda $kParteDeLaCasa de cada 100.');
    recordar(TipoDeHecho.vida, quien: [tuId], importancia: 3, datos: {'que': 'entraEnAgencia', 'o': o.nombre});
    return 'Tienes una mesa junto a la fotocopiadora y una tarjeta con el apellido de otro.';
  }

  void _elRepartoConLaCasa(Random r) {
    final Agencia? a = _ag;
    if (oficios.casa.isEmpty || a == null) return;
    final Oficina? o = tuCasaDeAgentes;
    final SegundaVida v = segundaVida!;
    if (o == null || !o.abierta) {
      oficios.casa = '';
      v.apunta('La agencia para la que trabajabas cierra. Tus clientes se quedan contigo; el alquiler, también.');
      return;
    }
    // La oficina la paga la casa; y un sueldo, corto.
    const int fijo = kSueldoEnLaAgencia + kOficinaDeAgencia;
    apuntar('Agencia', fijo);
    a.apuntar(year, month, 'Sueldo de la casa', fijo);
    final int nuevo = a.ganado - oficios.repartido;
    if (nuevo > 0) {
      final int suyo = (nuevo * oficios.parte / 100).round();
      apuntar('Agencia', -suyo);
      a.apuntar(year, month, 'La parte de la casa', -suyo);
      a.ganado -= suyo;
    }
    oficios.repartido = a.ganado;
    oficios.sinClientes = a.representados.isEmpty ? oficios.sinClientes + 1 : 0;
    if (oficios.sinClientes >= kMesesSinClientes) {
      oficios.casa = '';
      a.fama = max(3, a.fama - 6);
      v.apunta('${o.nombre} necesita tu mesa para otro. Sales con una caja y la agenda vacía. Desde hoy trabajas para ti.');
    }
  }

  /// Te vas a tu cuenta. Cada cliente decide.
  String irtePorTuCuenta() {
    final Agencia? a = _ag;
    final Oficina? o = tuCasaDeAgentes;
    if (a == null || oficios.casa.isEmpty) return '';
    final List<String> vienen = [], quedan = [];
    for (final e in a.representados.entries) {
      (seVaContigo(e.value.satisfaccion, mesDeHoy - e.value.desde, oficioEn(Camino.agencia)) ? vienen : quedan).add(e.key);
    }
    for (final n in quedan) {
      dejarDeRepresentar(n);
      final Fighter? f = delMundo(n);
      if (f != null && o != null) o.clientes[idDe(f)] = mesDeHoy;
    }
    oficios
      ..casa = ''
      ..parte = kParteDeLaCasa;
    a.fama = max(3, a.fama - 4);
    gestoAnte(Mirada.representantes, -3);
    ponerHito(TipoHito.vida, 'Abres tu propia agencia');
    segundaVida!.apunta('Te vas de ${o?.nombre ?? 'la casa'} con ${vienen.length} de ${vienen.length + quedan.length} clientes.');
    if (vienen.isEmpty && quedan.isEmpty) return 'Te llevas la planta. Nadie más tenía que decidir nada.';
    if (quedan.isEmpty) return 'Se vienen todos.\nEn el portal, el conserje te pide un número de teléfono nuevo.';
    if (vienen.isEmpty) return 'No se viene nadie. Todos te desean suerte, por mensaje.';
    return 'Se vienen contigo ${_lista(vienen)}.\nSe quedan ${_lista(quedan)}. Eran tuyos hasta ayer.';
  }

  String _lista(List<String> l) => l.length == 1 ? l.first : '${l.take(l.length - 1).join(', ')} y ${l.last}';

  // ── RESCATAR UNA PROMOTORA ────────────────────────────────────────────────

  /// Las que cerraron y todavía tienen un nombre que vale algo.
  List<League> get promotorasQueSeRescatan => estasEn(Camino.promotora)
      ? const []
      : [
          for (final l in availableLeagues)
            if (estadoDeLigas[l.acronym] case final EstadoDeLiga e when !e.activa && e.absorbidaPor == null && l.prestige < 80 && l.acronym != 'IMAF' && l.acronym != 'DWC') l,
        ];

  String rescatarPromotora(League l) {
    if (!promotorasQueSeRescatan.contains(l)) return 'Ese nombre ya tiene dueño.';
    final int precio = precioDelRescate(l.prestige);
    if (money < precio) return 'Te faltan ${enDolares(precio - money)}.';
    apuntar('Promotora', -precio);
    final SegundaVida v = segundaVida ??= SegundaVida(desde: year, fama: famaDeRetirado);
    v.ganado -= precio;
    final String casa = kCiudades.any((s) => s.pais == paisDelJugador) ? paisDelJugador : kPaisDeCasaPorDefecto;
    final int fans = 1200 + l.prestige * 90;
    final Promotora p = Promotora(
      nombre: l.name,
      siglas: l.siglas,
      prestigio: (l.prestige * 0.4).round().clamp(8, 32),
      paisDeCasa: casa,
      fans: fans,
      fansPorPais: {casa: fans},
      anoDeLosEventos: year,
      deuda: deudaDelRescate(l.prestige),
    );
    p.apuntar(year, month, 'Capital', precio ~/ 2);
    v.promotora = p;
    // Ese nombre ya no vuelve por su cuenta: ahora es tuyo.
    estadoDeLigas[l.acronym]!.absorbidaPor = l.acronym;
    oficios.rescatada = l.acronym;
    alEmpezarLaPromotora(p);
    // Los que pelearon allí hace poco descuelgan los primeros.
    int vuelven = 0;
    final viejos = mundo
        .where((f) => f.age < 37 && f.name != currentFighter.name && f.history.take(8).any((h) => h.leagueName == l.name && year - h.ano <= 4) && nivelDe(f) <= 62 + l.prestige ~/ 5)
        .toList()
      ..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
    for (final f in viejos) {
      if (vuelven >= 8) break;
      if (p.contratos.containsKey(f.name) || tienePeleaPendiente(f.name)) continue;
      p.contratos[f.name] = ContratoDePeleador(peleas: 3, bolsa: redondeaCien(max(500, l.basePurse * 0.8)), desde: mesDeHoy);
      if (!p.pesos.contains(f.weightClass)) p.pesos.add(f.weightClass);
      vuelven++;
    }
    p.pesos.sort((a, b) => weightClasses.indexOf(a).compareTo(weightClasses.indexOf(b)));
    if (vuelven == 0) p.pesos = [currentFighter.weightClass];
    v.apunta('Compras lo que queda de ${l.name}: el nombre, ${enDolares(p.deuda)} de deudas y una lona con manchas.');
    recordar(TipoDeHecho.vida, quien: [tuId], org: l.acronym, importancia: 5, datos: {'que': 'rescata', 'o': l.name});
    ponerHito(TipoHito.vida, 'Rescatas ${l.name}');
    addSocialNews('$tuNombreDeSiempre levanta la persiana de ${l.name}.');
    return vuelven == 0
        ? 'El nombre es tuyo. Dentro no queda nadie.'
        : vuelven == 1
            ? 'El nombre es tuyo. Ha vuelto uno, con la camiseta antigua puesta.'
            : 'El nombre es tuyo. Han vuelto $vuelven, con la camiseta antigua puesta.';
  }

  // ── EL MES ────────────────────────────────────────────────────────────────

  void mesDeLosOficios() {
    final caminos = [for (final c in Camino.values) if (estasEn(c)) c];
    if (caminos.isEmpty) return;
    _mirarLoQueEras();
    for (final c in caminos) {
      oficios.meses[c] = (oficios.meses[c] ?? 0) + 1;
    }
    final Random r = Random(oficios.semilla ^ (mesDeHoy * 7331));
    _elRepartoConLaCasa(r);
    elSobreSeSabe();
    if (pendingEvent != null || !cabeOtraDecision || mesDeHoy - oficios.ultima < 4) return;
    if (r.nextInt(100) >= (38 * opciones.realismo.factorDeFrecuencia).round()) return;
    for (final x in [...CasoDeOficio.values]..shuffle(r)) {
      if (!estasEn(x.camino) || mesDeHoy - (oficios.ultimaDe[x.camino] ?? -99) < kMesesEntreCasos) continue;
      final RandomEvent? e = casoDeOficio(x, r);
      if (e == null) continue;
      oficios
        ..ultima = mesDeHoy
        ..ultimaDe[x.camino] = mesDeHoy;
      contarDecision();
      traer(e);
      return;
    }
  }

  bool _nuevo(CasoDeOficio x) => !oficios.hechas.contains(x.name);
  void _ya(CasoDeOficio x) => oficios.hechas.add(x.name);

  void _fama(int n) => segundaVida?.fama = ((segundaVida?.fama ?? 0) + n).clamp(0, 100);
  void _agencia(int n) => _ag?.fama = ((_ag?.fama ?? 0) + n).clamp(0, 100);
  void _cliente(String nombre, int n) {
    final Representado? rep = _ag?.representados[nombre];
    if (rep != null) rep.satisfaccion = (rep.satisfaccion + n).clamp(0, 100);
  }

  void _loCree(int n) => _me?.credibilidad = ((_me?.credibilidad ?? 0) + n).clamp(0, 100);
  void _laCadena(int n) => _me?.relacion = ((_me?.relacion ?? 0) + n).clamp(0, 100);
  void _prestigio(int n) => _pr?.prestigio = ((_pr?.prestigio ?? 0) + n).clamp(0, kPrestigioMaximo);
  void _confia(int n) => entrenador?.confianza = ((entrenador?.confianza ?? 0) + n).clamp(0, 100);

  /// Baja menos las manos: una habilidad, nunca el atributo entero.
  void _defiendeMejor(Fighter f, int n) => f.moverUnaHabilidad(const [kMovimiento, kDefClinch], n, azarDeHistorias);

  RandomEvent? casoDeOficio(CasoDeOficio x, Random r) {
    if (!_nuevo(x) || !estasEn(x.camino)) return null;
    final PeleaComentada? noche = _me?.proxima;
    final clientes = _ag == null ? <Fighter>[] : [for (final n in _ag!.representados.keys) ?delMundo(n)];
    final suyos = _pr == null ? <Fighter>[] : [for (final n in _pr!.contratos.keys) ?delMundo(n)];
    switch (x) {
      case CasoDeOficio.amigoEnLaJaula:
        if (noche == null) return null;
        final Fighter? f = [delMundo(noche.a), delMundo(noche.b)].nonNulls.where((f) => currentFighter.history.any((h) => h.opponentName == f.name) || esCompanero(f.name)).firstOrNull;
        return f == null ? null : _amigoEnLaJaula(f);
      case CasoDeOficio.pinganillo:
        return noche == null || (noche.pA - 0.5).abs() < 0.12 ? null : _pinganillo(noche);
      case CasoDeOficio.nombreCambiado:
        return noche == null ? null : _nombreCambiado(noche);
      case CasoDeOficio.queLoParen:
        return noche == null ? null : _queLoParen(noche);
      case CasoDeOficio.otraCadena:
        final League? suya = availableLeagues.where((l) => l.acronym == _me!.cadena).firstOrNull;
        final l = [
          for (final l in todasLasPromotoras)
            if (suya != null && l.acronym != suya.acronym && l.acronym != 'IMAF' && l.acronym != 'DWC' && ligaActiva(l) && (l.prestige - suya.prestige).abs() <= 14) l,
        ];
        return l.isEmpty || _me!.credibilidad < 55 ? null : _otraCadena(suya!, l[r.nextInt(l.length)]);
      case CasoDeOficio.dosParaUnSitio:
        for (final a in clientes) {
          final b = clientes.where((b) => b != a && b.weightClass == a.weightClass).firstOrNull;
          final oa = b == null ? null : huecoPara(a), ob = b == null ? null : huecoPara(b);
          if (b != null && oa != null && ob != null) return _dosParaUnSitio(a, b, oa, ob);
        }
        return null;
      case CasoDeOficio.elPadre:
        final f = clientes.where((f) => f.age <= 24).firstOrNull;
        return f == null ? null : _elPadre(f);
      case CasoDeOficio.elSobre:
        final f = clientes.where((f) => f.rank <= 15 || f.wins >= 8).firstOrNull;
        final League? l = f == null ? null : ligaDe(f);
        return f == null || l == null ? null : _elSobre(f, l);
      case CasoDeOficio.unaMas:
        final f = clientes.where((f) => f.age >= 36 && f.history.take(2).any((h) => h.result == 'L')).firstOrNull;
        final o = f == null ? null : huecoPara(f);
        return f == null || o == null ? null : _unaMas(f, o);
      case CasoDeOficio.laPuerta:
        final Oficina? o = tuCasaDeAgentes;
        return o == null || mesDeHoy - oficios.casaDesde < 24 || clientes.length < 3 ? null : _laPuerta(o);
      case CasoDeOficio.elDoble:
        final l = suyos.where((f) => _pr!.campeones.containsValue(f.name) || (_pr!.rachas[f.name] ?? 0) >= 3).toList();
        return l.isEmpty ? null : _elDoble(l[r.nextInt(l.length)]);
      case CasoDeOficio.campeonAburrido:
        final f = suyos.where((f) => _pr!.campeones.containsValue(f.name) && f.wins >= 5 && (f.kos + f.subs) * 2 < f.wins).firstOrNull;
        return f == null || _pr!.eventos < 4 ? null : _campeonAburrido(f);
      case CasoDeOficio.porLosViejosTiempos:
        final f = [for (final c in loQueTeLlevas) if (c.persona != null) ?persona(c.persona!)]
            .where((f) => f.age >= 35 && !_pr!.contratos.containsKey(f.name) && !tienePeleaPendiente(f.name))
            .firstOrNull;
        return f == null ? null : _porLosViejosTiempos(f);
      case CasoDeOficio.cajaVacia:
        return _pr!.caja > 6000 || _pr!.eventos == 0 || _pr!.contratos.length < 3 ? null : _cajaVacia();
      case CasoDeOficio.antiguoDueno:
        return oficios.rescatada.isEmpty || _pr!.eventos < 6 ? null : _antiguoDueno();
      case CasoDeOficio.noEscucha:
        return entrenador!.sinPupilo || currentFighter.age > 25 || currentFighter.winStreak < 3 ? null : _noEscucha();
      case CasoDeOficio.laToalla:
        return entrenador!.sinPupilo || scheduledFight == null ? null : _laToalla();
      case CasoDeOficio.clasesCaras:
        return entrenador!.sinPupilo || scheduledFight != null ? null : _clasesCaras();
      case CasoDeOficio.vuelveElDeAntes:
        final f = [for (final h in entrenador!.historial) ?delMundo(h.nombre)].firstOrNull;
        return f == null || entrenador!.sinPupilo ? null : _vuelveElDeAntes(f);
      case CasoDeOficio.loMismoQueTu:
        return entrenador!.sinPupilo || entrenador!.confianza < 55 || currentFighter.losses == 0 ? null : _loMismoQueTu();
      case CasoDeOficio.tuFrase:
        return _me!.aciertos + _me!.fallos < 6 ? null : _tuFrase();
      case CasoDeOficio.elSobrino:
        return _me!.relacion < 45 ? null : _elSobrino();
      case CasoDeOficio.elHomenaje:
        if (entrenando) return null;
        final f = [for (final h in currentFighter.history) ?delMundo(h.opponentName)].where((f) => f.age >= 33).firstOrNull;
        return f == null ? null : _elHomenaje(f);
      case CasoDeOficio.cuatroDeLaManana:
        final f = clientes.where((f) => f.age < 30).firstOrNull;
        return f == null ? null : _cuatroDeLaManana(f);
      case CasoDeOficio.elCocheNuevo:
        final l = [...clientes]..sort((a, b) => nivelDe(b).compareTo(nivelDe(a)));
        final o = representantesDelMundo.abiertas.where((o) => o != tuCasaDeAgentes).toList();
        return l.length < 2 || o.isEmpty ? null : _elCocheNuevo(l.first, o[r.nextInt(o.length)]);
      case CasoDeOficio.elAmigoMalo:
        final f = [for (final c in loQueTeLlevas) if (c.persona != null) ?persona(c.persona!)]
            .where((f) => !_ag!.representados.containsKey(f.name) && f.losses >= f.wins - 2 && f.age < 36)
            .firstOrNull;
        return f == null || _ag!.representados.length >= representadosMaximosAhora ? null : _elAmigoMalo(f);
      case CasoDeOficio.seVaLaLuz:
        return _pr!.eventos < 3 ? null : _seVaLaLuz();
      case CasoDeOficio.elAdelanto:
        final f = suyos.where((f) => !_pr!.campeones.containsValue(f.name)).firstOrNull;
        return f == null || _pr!.caja < 6000 ? null : _elAdelanto(f);
      case CasoDeOficio.suHermano:
        return entrenador!.sinPupilo || scheduledFight == null ? null : _suHermano();
      case CasoDeOficio.elCuaderno:
        return entrenador!.sinPupilo || scheduledFight == null ? null : _elCuaderno(scheduledFight!.opponent);
    }
  }

  League? ligaDe(Fighter f) => availableLeagues.where((l) => l.acronym == ligaDeEtiqueta(f.leagueTag)).firstOrNull;

  // La mesa ─────────────────────────────────────────────────────────────────

  RandomEvent _amigoEnLaJaula(Fighter f) {
    oficios.hechas.add('tocado.${idDe(f)}');
    return RandomEvent(
        'A micrófono abierto',
        '${f.name} pelea esta noche y le conoces de sobra. Ayer te dijo, en el ascensor, que no puede apoyar la pierna izquierda.\nEn cinco minutos te van a preguntar cómo lo ves.',
        'Contarlo',
        'Decir que le ves bien',
        (m) {
          m._ya(CasoDeOficio.amigoEnLaJaula);
          m._loCree(9);
          m._fama(2);
          m.calentar(f.name, 30);
          m.recordar(TipoDeHecho.desplante, quien: [m.tuId, m.idDe(f)], importancia: 3, datos: {'que': 'microfono'});
          return 'El otro lado de la jaula también tiene televisor.\nTe creen más que nunca. ${f.name} no te vuelve a coger el teléfono.';
        },
        (m) {
          m._ya(CasoDeOficio.amigoEnLaJaula);
          m._loCree(-6);
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 3, datos: {'que': 'microfono'});
          return 'Lo dices mirando a otro lado. En casa, alguien rebobina.\nA la salida, ${f.name} te aprieta el brazo.';
        },
        optionC: 'Cambiar de tema',
        onOptionC: (m) {
          m._ya(CasoDeOficio.amigoEnLaJaula);
          m._laCadena(-5);
          m._loCree(-1);
          return 'Hablas del otro durante dos minutos enteros.\nEl realizador pregunta por el pinganillo qué ha sido eso.';
        },
      );
  }

  RandomEvent _pinganillo(PeleaComentada p) => RandomEvent(
        'La voz del pinganillo',
        '«Va floja la venta. Di que esto está al cincuenta por ciento.»\nNo lo está. ${p.pA >= 0.5 ? p.a : p.b} es mucho mejor y lo sabe hasta el árbitro.',
        'Decirlo como te piden',
        'Decir lo que ves',
        (m) {
          m._ya(CasoDeOficio.pinganillo);
          m._laCadena(12);
          m._loCree(-8);
          m.apuntar('Comentarista', m._me!.sueldo ~/ 2);
          return 'Suben las compras de última hora y te cae medio sueldo de más: ${enDolares(m._me!.sueldo ~/ 2)}.\nHay quien ya no sube el volumen cuando hablas.';
        },
        (m) {
          m._ya(CasoDeOficio.pinganillo);
          m._laCadena(-14);
          m._loCree(8);
          return 'Silencio en el pinganillo. Luego, un clic.\nEse corte lo comparte más gente que la pelea.';
        },
        optionC: 'Quitarte el pinganillo',
        onOptionC: (m) {
          m._ya(CasoDeOficio.pinganillo);
          m._laCadena(-24);
          m._loCree(6);
          m._fama(5);
          m.asi(Rasgo.impulsividad, 3);
          return 'Lo dejas en la mesa, a la vista de todos, y sigues hablando.\nMedio país sabe quién eres. El que firma tu contrato, también.';
        },
      );

  RandomEvent _nombreCambiado(PeleaComentada p) => RandomEvent(
        'Doce segundos',
        'Has llamado ${p.b} a ${p.a} durante un asalto entero. Dura doce segundos, lleva música y lo han visto dos millones.\nTu madre también te lo ha mandado.',
        'Reírte de ti',
        'Pedirle perdón en persona',
        (m) {
          m._ya(CasoDeOficio.nombreCambiado);
          m._fama(4);
          m._loCree(-3);
          return 'Sales al día siguiente con un cartel de tu propio nombre en la solapa.\nTe quieren más. Te escuchan un poco menos.';
        },
        (m) {
          m._ya(CasoDeOficio.nombreCambiado);
          m._loCree(3);
          m._laCadena(3);
          m.asi(Rasgo.humildad, 3);
          return 'Conduces dos horas hasta su gimnasio. No hay cámaras.\nLo cuenta ${p.a}, meses después.';
        },
        optionC: 'Culpar al papel que te dieron',
        onOptionC: (m) {
          m._ya(CasoDeOficio.nombreCambiado);
          m._laCadena(-9);
          m._loCree(-2);
          return 'Era verdad: el papel estaba mal.\nQuien lo escribió recoge su mesa el viernes.';
        },
      );

  RandomEvent _queLoParen(PeleaComentada p) => RandomEvent(
        'El árbitro no te oye',
        'Tercer asalto. ${p.pA >= 0.5 ? p.b : p.a} ya no levanta las manos y nadie lo para.\nTú sabes lo que se ve desde ahí abajo.',
        'Pedir que lo paren',
        'Seguir narrando',
        (m) {
          m._ya(CasoDeOficio.queLoParen);
          m._loCree(5);
          m._laCadena(-8);
          m.gestoAnte(Mirada.gimnasio, 3);
          return '«Que lo paren. Que lo paren ya.» Se oye en todos los bares.\nLo paran un minuto después. La promotora te llama antes de que llegues al coche.';
        },
        (m) {
          m._ya(CasoDeOficio.queLoParen);
          m._laCadena(5);
          m._loCree(-4);
          return 'Cuentas los golpes uno a uno, con buena voz.\nEsa noche no cenas.';
        },
        optionC: 'Callarte',
        onOptionC: (m) {
          m._ya(CasoDeOficio.queLoParen);
          m._loCree(2);
          m._fama(1);
          m._laCadena(-3);
          return 'Cuarenta segundos sin una palabra. Solo se oye la lona.\nHay quien dice que es lo mejor que has narrado.';
        },
      );

  RandomEvent _otraCadena(League suya, League otra) {
    final int paga = redondeaCien(_me!.sueldo * 1.45);
    return RandomEvent(
      'Una servilleta con un número',
      '${otra.name} te quiere en su mesa: ${enDolares(paga)} por evento. Tienes que decirlo hoy.\nTu contrato con ${suya.name} no ha acabado.',
      'Cruzar la calle',
      'Quedarte',
      (m) {
        m._ya(CasoDeOficio.otraCadena);
        m.loTuyoCon(suya.acronym).mover(-25);
        m._me!
          ..cadena = otra.acronym
          ..sueldo = paga
          ..relacion = 58
          ..eventosQueQuedan = kEventosPorContrato
          ..proxima = null;
        m.proximaPeleaComentada();
        m._loCree(-3);
        return 'Cambias de micrófono y de corbata.\nEn ${suya.name} ya han quitado tu foto del pasillo.';
      },
      (m) {
        m._ya(CasoDeOficio.otraCadena);
        m._laCadena(12);
        m.asi(Rasgo.lealtad, 4);
        return 'Le das la vuelta a la servilleta y la usas.\nAlguien se lo cuenta a tu jefe, palabra por palabra.';
      },
      optionC: 'Enseñarle la servilleta a tu jefe',
      onOptionC: (m) {
        m._ya(CasoDeOficio.otraCadena);
        if (m._me!.relacion + m.oficioEn(Camino.mesa) ~/ 3 >= 72) {
          m._me!.sueldo = redondeaCien(m._me!.sueldo * 1.3);
          m._laCadena(-6);
          return 'La lee dos veces y suspira. ${enDolares(m._me!.sueldo)} por evento, desde ya.';
        }
        m._laCadena(-15);
        return '«Pues vete.» No te vas.\nNadie vuelve a hablar de la servilleta, y todos se acuerdan.';
      },
    );
  }

  // La agencia ──────────────────────────────────────────────────────────────

  RandomEvent _dosParaUnSitio(Fighter a, Fighter b, OfertaDePelea oa, OfertaDePelea ob) => RandomEvent(
        'Dos de los tuyos, un hueco',
        'Hay un sitio en un cartel bueno. ${a.name} y ${b.name} pelean en el mismo peso, y los dos te llaman a ti.\nLos dos han visto la noticia.',
        'Dárselo a ${a.name}',
        'Dárselo a ${b.name}',
        (m) => m._elHueco(a, b, oa),
        (m) => m._elHueco(b, a, ob),
        optionC: 'Contárselo a los dos a la vez',
        onOptionC: (m) {
          m._ya(CasoDeOficio.dosParaUnSitio);
          m._cliente(a.name, 4);
          m._cliente(b.name, 4);
          m._agencia(-3);
          return 'Los sientas en la misma mesa. Tardan una hora en decidir que no lo quiere ninguno si el otro se queda fuera.\nEl hueco se lo lleva una agencia que contestó antes.';
        },
      );

  String _elHueco(Fighter si, Fighter no, OfertaDePelea o) {
    _ya(CasoDeOficio.dosParaUnSitio);
    _cliente(si.name, 16);
    _cliente(no.name, -20);
    si.gainFollowers(4000);
    o.bolsa = redondeaCien(o.bolsa * 1.3);
    pactar(o);
    return '${si.name} firma contra ${o.rival}, por ${enDolares(o.bolsa)}.\n${no.name} contesta a tu mensaje con un pulgar.';
  }

  RandomEvent _elPadre(Fighter f) => RandomEvent(
        'El padre',
        'El padre de ${f.name} ha venido con una carpeta. Ha hecho números: si te quita del medio, el tanto por ciento se queda en casa.\n${f.name} mira el suelo.',
        'Bajar tu parte',
        'Dejar que decida ${f.name}',
        (m) {
          m._ya(CasoDeOficio.elPadre);
          final rep = m._ag!.representados[f.name];
          if (rep != null) rep.comision = max(3, rep.comision ~/ 2);
          m._cliente(f.name, 12);
          return 'La mitad. El padre cierra la carpeta y te da la mano.\nVuelve el mes que viene, por si acaso.';
        },
        (m) {
          m._ya(CasoDeOficio.elPadre);
          if ((m._ag!.representados[f.name]?.satisfaccion ?? 0) + m.oficioEn(Camino.agencia) ~/ 4 >= 72) {
            m._cliente(f.name, 14);
            return '«Papá. Ya está.»\nEs lo más largo que le has oído decir.';
          }
          m.dejarDeRepresentar(f.name);
          return 'Tarda en contestar. Luego se levanta y se va detrás de su padre.\nTe ha dejado la carpeta.';
        },
        optionC: 'Dar trabajo al padre',
        onOptionC: (m) {
          m._ya(CasoDeOficio.elPadre);
          m._cliente(f.name, 18);
          m.pagarCadaMes('El padre de ${f.name}', -600, 24);
          return '${enDolares(600)} al mes, dos años, por llevarle a los entrenamientos.\nYa lo hacía antes.';
        },
      );

  RandomEvent _elSobre(Fighter f, League l) {
    final int n = redondeaCien(max(4000, l.basePurse * 0.6));
    return RandomEvent(
      'Entre nosotros',
      '${l.name} quiere renovar a ${f.name} por menos de lo que vale. Te lo dicen con una sonrisa y una cifra aparte: ${enDolares(n)}, para ti, si no le explicas demasiado.\nÉl firma lo que tú le digas.',
      'Cogerlo',
      'Contárselo a ${f.name}',
      (m) {
        m._ya(CasoDeOficio.elSobre);
        m.apuntar('Agencia', n);
        m.relacionConPromotoras[l.acronym] = (m.relacionCon(l.acronym) + 14).clamp(0, 100);
        m._cliente(f.name, -6);
        // Estas cosas se saben: meses después, y por otro.
        m.oficios.hechas.add('sobre.${m.idDe(f)}.${m.mesDeHoy + 9}');
        m.asi(Rasgo.materialismo, 5);
        return 'Firma en el capó de un coche y te da un abrazo.\nEl sobre pesa muy poco.';
      },
      (m) {
        m._ya(CasoDeOficio.elSobre);
        m._cliente(f.name, 26);
        m.relacionConPromotoras[l.acronym] = (m.relacionCon(l.acronym) - 18).clamp(0, 100);
        m._agencia(4);
        m.asi(Rasgo.lealtad, 5);
        return 'No dice nada en un buen rato. Luego llama a su mujer y le lee la cifra.\nEn ${l.name} dejan de invitarte a café.';
      },
      optionC: 'Pedirles esa cifra, pero para él',
      onOptionC: (m) {
        m._ya(CasoDeOficio.elSobre);
        if (m.relacionCon(l.acronym) + m.oficioEn(Camino.agencia) ~/ 3 >= 68) {
          m._cliente(f.name, 20);
          final int tuyo = redondeaCien(n * 0.1);
          m.apuntar('Agencia', tuyo);
          return 'Se ríen. Tú no. La ponen en el contrato, con tu diez por ciento a la vista: ${enDolares(tuyo)}.';
        }
        m.relacionConPromotoras[l.acronym] = (m.relacionCon(l.acronym) - 8).clamp(0, 100);
        return 'Se ríen y cambian de tema.\nLa oferta sigue siendo mala, y ahora saben que lo sabes.';
      },
    );
  }

  RandomEvent _unaMas(Fighter f, OfertaDePelea o) => RandomEvent(
        'Una más',
        '${f.name} tiene ${f.age} años y repite las preguntas. Quiere otra pelea. Dice que es la última; ya lo dijo de la anterior.\nHay quien se la da mañana si no se la das tú.',
        'Buscársela',
        'Negarte',
        (m) {
          m._ya(CasoDeOficio.unaMas);
          m._cliente(f.name, 14);
          f.chin = max(20, f.chin - 4);
          m.pactar(o);
          m.gestoAnte(Mirada.gimnasio, -3);
          return 'Te abraza en el aparcamiento. ${o.rival}, por ${enDolares(o.bolsa)}.\nHa vuelto a preguntarte dónde había dejado el coche.';
        },
        (m) {
          m._ya(CasoDeOficio.unaMas);
          m.dejarDeRepresentar(f.name);
          m.asi(Rasgo.responsabilidad, 5);
          m._agencia(2);
          return '«Entonces me busco a otro.» Y lo busca.\nSu mujer te escribe esa noche. Una palabra.';
        },
        optionC: 'Pagarle el médico y que decida él',
        onOptionC: (m) {
          m._ya(CasoDeOficio.unaMas);
          m.apuntar('Agencia', -2200);
          m._cliente(f.name, 6);
          m.gestoAnte(Mirada.gimnasio, 3);
          return '${enDolares(2200)} y tres horas de pruebas. El médico gira la pantalla para que él la vea.\nNo dice que no. Pero deja de pedírtela.';
        },
      );

  RandomEvent _laPuerta(Oficina o) => RandomEvent(
        'El nombre de la puerta',
        'En ${o.nombre} hay una reunión sin ti y luego una contigo. Traes más de lo que cuestas y se han dado cuenta.\nTe ofrecen poner tu nombre debajo del suyo, en la puerta.',
        'Aceptar',
        'Irte por tu cuenta',
        (m) {
          m._ya(CasoDeOficio.laPuerta);
          m.oficios.parte = kParteDeSocio;
          m._agencia(5);
          m.gestoAnte(Mirada.representantes, 4);
          return 'Desde hoy, la casa se queda $kParteDeSocio de cada 100, no $kParteDeLaCasa.\nEl rótulo llega con una falta de ortografía.';
        },
        (m) {
          m._ya(CasoDeOficio.laPuerta);
          return m.irtePorTuCuenta();
        },
      );

  // La promotora ────────────────────────────────────────────────────────────

  RandomEvent _elDoble(Fighter f) {
    final c = _pr!.contratos[f.name]!;
    return RandomEvent(
      'Se sienta sin que se lo digas',
      '${f.name} ha contado las camisetas con su cara que había en la última grada. Cobra ${enDolares(c.bolsa)}. Quiere el doble.\nLos demás esperan en el pasillo, y la puerta es de cristal.',
      'Dárselo',
      'Ni un céntimo',
      (m) {
        m._ya(CasoDeOficio.elDoble);
        c
          ..bolsa *= 2
          ..animo = min(100, c.animo + 25);
        for (final o in m._pr!.contratos.values.where((o) => o != c)) {
          o.animo = max(0, o.animo - 7);
        }
        return 'Le das la mano. Al salir, no necesita decir nada.\nEsa semana todos encuentran un motivo para pasar por tu despacho.';
      },
      (m) {
        m._ya(CasoDeOficio.elDoble);
        c.animo = max(0, c.animo - 30);
        for (final o in m._pr!.contratos.values.where((o) => o != c)) {
          o.animo = min(100, o.animo + 4);
        }
        return 'Se levanta igual que se sentó.\nPeleará lo que firmó. Ni una foto más.';
      },
      optionC: 'La mitad ahora, el resto si llena',
      onOptionC: (m) {
        m._ya(CasoDeOficio.elDoble);
        c
          ..bolsa = (c.bolsa * 1.5).round()
          ..animo = min(100, c.animo + 8);
        m._pr!.fans += 150;
        return 'Lo piensa mirando a la puerta de cristal. «Vale. Pero la grada la cuento yo.»\nEsa semana reparte entradas por su barrio: +150 aficionados.';
      },
    );
  }

  RandomEvent _campeonAburrido(Fighter f) => RandomEvent(
        'Gana y se vacía',
        '${f.name}, tu campeón, vuelve a ganar abrazado a la reja. La gente aprovecha para salir a por agua.\nEs el mejor que tienes. La tele pregunta si hay otro.',
        'Defenderle',
        'Bajarle del cartel grande',
        (m) {
          m._ya(CasoDeOficio.campeonAburrido);
          final p = m._pr!;
          p.contratos[f.name]?.animo = 95;
          p.fans = max(100, (p.fans * 0.94).round());
          m._prestigio(1);
          return '«Aquí manda quien gana.» Lo dices en la rueda de prensa y se queda dicho.\nSe van algunos de la grada. Los que pelean para ti, no.';
        },
        (m) {
          m._ya(CasoDeOficio.campeonAburrido);
          final p = m._pr!;
          p.contratos[f.name]?.animo = 20;
          p.fans = (p.fans * 1.05).round();
          m._prestigio(-1);
          for (final c in p.contratos.entries.where((e) => e.key != f.name)) {
            c.value.animo = max(0, c.value.animo - 4);
          }
          return 'Defenderá el cinturón antes de que abran las puertas.\nEn el vestuario toman nota de lo que vale ganar.';
        },
        optionC: 'Hablar con su entrenador',
        onOptionC: (m) {
          m._ya(CasoDeOficio.campeonAburrido);
          m._pr!.apuntar(m.year, m.month, 'Bonos', -3000);
          m._pr!.contratos[f.name]?.animo = min(100, (m._pr!.contratos[f.name]?.animo ?? 60) + 5);
          f.moverUnaHabilidad(const [kJab, kCruzado, kGancho], 3, azarDeHistorias);
          return '${enDolares(3000)} de tu caja si suelta las manos.\nEn el gimnasio, ese mes, no se agarra nadie.';
        },
      );

  RandomEvent _porLosViejosTiempos(Fighter f) => RandomEvent(
        'Por los viejos tiempos',
        '${f.name} tiene ${f.age} años y quiere pelear en tu casa. Se ha comprado un traje para pedírtelo.\nVende entradas. No ha entrenado desde el verano.',
        'Hacerle un hueco',
        'Decirle que no',
        (m) {
          m._ya(CasoDeOficio.porLosViejosTiempos);
          final p = m._pr!;
          p.contratos[f.name] = ContratoDePeleador(peleas: 1, bolsa: 3000, desde: m.mesDeHoy, animo: 95);
          if (!p.pesos.contains(f.weightClass)) p.pesos.add(f.weightClass);
          p.fans += 400;
          m._prestigio(-1);
          return 'Firma por una pelea, ${enDolares(3000)}, sin leerla. Te toca buscarle rival.\nSe corre la voz: +400 aficionados, casi todos con canas.';
        },
        (m) {
          m._ya(CasoDeOficio.porLosViejosTiempos);
          m.calentar(f.name, 12);
          m._prestigio(1);
          return '«Eres el primero que me lo dice a la cara.»\nEl traje le quedaba bien.';
        },
        optionC: 'Ofrecerle una mesa, no una pelea',
        onOptionC: (m) {
          m._ya(CasoDeOficio.porLosViejosTiempos);
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 3, datos: {'que': 'mesa'});
          m.pagarCadaMes('${f.name}, en tu promotora', -900, 18);
          for (final c in m._pr!.contratos.values) {
            c.animo = min(100, c.animo + 6);
          }
          return '${enDolares(900)} al mes por estar en el vestuario la noche de cada evento.\nLos jóvenes le preguntan a él lo que no te preguntan a ti.';
        },
      );

  RandomEvent _cajaVacia() {
    final p = _pr!;
    final int falta = redondeaCien(p.contratos.values.fold<int>(0, (a, c) => a + c.bolsa) * 0.5 + 2000);
    return RandomEvent(
      'Viernes',
      'Es viernes, tu gente quiere cobrar y en la caja hay lo justo para la luz. Faltan ${enDolares(falta)}.\nHan peleado ya. Lo suyo está hecho.',
      'Ponerlo tú',
      'Pedirles un mes',
      (m) {
        m._ya(CasoDeOficio.cajaVacia);
        m.apuntar('Promotora', -falta);
        p.apuntar(m.year, m.month, 'Capital', falta);
        p.apuntar(m.year, m.month, 'Bolsas', -falta);
        for (final c in p.contratos.values) {
          c.animo = min(100, c.animo + 12);
        }
        return '${enDolares(falta)} de tu cuenta, en sobres, uno por uno.\nNadie te lo va a agradecer en público. En privado, todos.';
      },
      (m) {
        m._ya(CasoDeOficio.cajaVacia);
        for (final c in p.contratos.values) {
          c.animo = max(0, c.animo - 22);
        }
        m._prestigio(-2);
        p.deuda += falta;
        return 'Lo dices de pie, delante de todos. Alguien aplaude, y no es un aplauso.\nLo debes, y ahora está escrito: ${enDolares(falta)} más de deuda.';
      },
      optionC: 'Pagar solo a los que menos cobran',
      onOptionC: (m) {
        m._ya(CasoDeOficio.cajaVacia);
        final int va = redondeaCien(falta * 0.35);
        m.apuntar('Promotora', -va);
        final l = p.contratos.values.toList()..sort((a, b) => a.bolsa.compareTo(b.bolsa));
        for (int i = 0; i < l.length; i++) {
          l[i].animo = (l[i].animo + (i < l.length ~/ 2 ? 14 : -16)).clamp(0, 100);
        }
        p.deuda += falta - va;
        return '${enDolares(va)} de tu cuenta para los que tienen que pagar el alquiler.\nLos otros lo entienden. Entenderlo no es cobrar.';
      },
    );
  }

  RandomEvent _antiguoDueno() {
    final League? l = availableLeagues.where((x) => x.acronym == oficios.rescatada).firstOrNull;
    final int ofrece = redondeaCien(valorDeLaPromotora * 1.25 + 20000);
    return RandomEvent(
      'El que apagó la luz',
      'El antiguo dueño de ${l?.name ?? _pr!.nombre} ha estado en tu última velada, de pie, al fondo. Quiere recuperarla.\nTrae ${enDolares(ofrece)} y no pregunta por las deudas.',
      'Vendérsela',
      'Enseñarle la salida',
      (m) {
        m._ya(CasoDeOficio.antiguoDueno);
        final int normal = m.valorDeLaPromotora;
        final String no = m.motivoParaNoVender ?? '';
        if (no.isNotEmpty) return no;
        m.venderPromotora();
        m.apuntar('Venta de la promotora', ofrece - normal);
        return '${enDolares(ofrece)}. Le das las llaves y no le explicas cuál es la de la caldera.';
      },
      (m) {
        m._ya(CasoDeOficio.antiguoDueno);
        m._prestigio(2);
        for (final c in m._pr!.contratos.values) {
          c.animo = min(100, c.animo + 8);
        }
        return 'Los que habían vuelto con la camiseta antigua lo ven salir.\nUno de ellos le abre la puerta.';
      },
      optionC: 'Venderle una parte',
      onOptionC: (m) {
        m._ya(CasoDeOficio.antiguoDueno);
        final int va = redondeaCien(ofrece * 0.3);
        m._pr!.apuntar(m.year, m.month, 'Capital', va);
        m._prestigio(-1);
        m.oficios.hechas.add(kConSocio);
        return '${enDolares(va)} entran en la caja. Tres de cada diez son suyos desde hoy, también el día que la vendas.\nSe sienta en su silla de antes.';
      },
    );
  }

  // Entrenar ────────────────────────────────────────────────────────────────

  RandomEvent _noEscucha() {
    final Fighter f = currentFighter;
    return RandomEvent(
      'Llega cuando quiere',
      '${f.name} lleva ${f.winStreak} seguidas y ha llegado cuarenta minutos tarde, con gafas de sol. El resto del gimnasio ya suda.\n«Pero gano, ¿no?»',
      'Cerrarle la puerta hoy',
      'Dejarle entrar',
      (m) {
        m._ya(CasoDeOficio.noEscucha);
        f.discipline = min(99, f.discipline + 3);
        m._confia(-7);
        m.gestoAnte(Mirada.gimnasio, 3);
        return 'Se queda fuera, mirando por el cristal. Aguanta diez minutos.\nAl día siguiente está antes que tú.';
      },
      (m) {
        m._ya(CasoDeOficio.noEscucha);
        f.discipline = max(20, f.discipline - 3);
        m._confia(6);
        return 'Choca la mano con todos y se pone a saltar.\nA la semana siguiente llegan tarde tres.';
      },
      optionC: 'Ponerle a dar la clase de los niños',
      onOptionC: (m) {
        m._ya(CasoDeOficio.noEscucha);
        f.discipline = min(99, f.discipline + 1);
        f.charisma = min(99, f.charisma + 2);
        m.fatigue = min(100, m.fatigue + 6);
        return 'Doce críos de siete años. Todos puntuales.\nUno le pregunta por qué lleva gafas si no hay sol.';
      },
    );
  }

  RandomEvent _laToalla() {
    final Fighter f = currentFighter;
    return RandomEvent(
      'Prométemelo',
      '«Pase lo que pase, no la tires.» ${f.name} lo dice vendándose, sin mirarte.\nLa toalla está doblada en tu hombro.',
      'Prometérselo',
      'No prometer nada',
      (m) {
        m._ya(CasoDeOficio.laToalla);
        m._confia(12);
        f.morale = min(100, f.morale + 8);
        f.chin = max(20, f.chin - 1);
        return 'Asientes. Se pone los guantes como si pesaran menos.\nTú vuelves a doblar la toalla, más pequeña.';
      },
      (m) {
        m._ya(CasoDeOficio.laToalla);
        m._confia(-6);
        m.asi(Rasgo.responsabilidad, 5);
        m.gestoAnte(Mirada.entrenadores, 3);
        return '«Esa decisión no es tuya.»\nTarda en dolerle. Y en entenderlo, más.';
      },
      optionC: 'Decirle cuándo la tirarías',
      onOptionC: (m) {
        m._ya(CasoDeOficio.laToalla);
        f.fightIq = min(99, f.fightIq + 1);
        m._confia(2);
        f.morale = max(5, f.morale - 3);
        return 'Se lo explicas con las manos: si no ves esto, si no haces esto otro.\nNo es lo que quería oír. Lo repite para acordarse.';
      },
    );
  }

  RandomEvent _clasesCaras() {
    final Fighter f = currentFighter;
    final int n = 2400 + entrenador!.nivel * 700;
    return RandomEvent(
      'Dinero fácil',
      'Un señor con reloj quiere que su hijo sea campeón. ${enDolares(n)} al mes por tres tardes a la semana.\nEl chaval te ha preguntado, bajito, si puede hacer dibujos mientras.',
      'Coger al chaval',
      'Decirle la verdad al padre',
      (m) {
        m._ya(CasoDeOficio.clasesCaras);
        m.pagarCadaMes('Las clases del hijo', n, 8);
        m._confia(-10);
        f.morale = max(5, f.morale - 4);
        return 'Ocho meses pagados. ${f.name} hace esas tardes solo, contra el saco.\nLos dibujos son buenos.';
      },
      (m) {
        m._ya(CasoDeOficio.clasesCaras);
        m._confia(6);
        m.asi(Rasgo.profesionalidad, 5);
        return '«A su hijo no le gusta esto.» El señor mira el reloj.\nEl chaval te deja un dibujo en recepción. Eres tú, más alto.';
      },
      optionC: 'Que lo lleve ${f.name}',
      onOptionC: (m) {
        m._ya(CasoDeOficio.clasesCaras);
        final int va = redondeaCien(n * 0.4);
        m.pagarCadaMes('Las clases del hijo', va, 8);
        m._confia(8);
        m.fatigue = min(100, m.fatigue + 8);
        f.fightIq = min(99, f.fightIq + 1);
        return 'Cobra él y te deja ${enDolares(va)} al mes para el gimnasio.\nExplicar un golpe le hace entender por qué falla el suyo.';
      },
    );
  }

  RandomEvent _vuelveElDeAntes(Fighter f) => RandomEvent(
        'El que se fue',
        '${f.name}, a quien entrenaste, está en la puerta con la bolsa. Mira las fotos de la pared: la suya sigue.\nQuiere volver a entrenar aquí. ${currentFighter.name} ha dejado de golpear el saco.',
        'Que pase',
        'Que siga su camino',
        (m) {
          m._ya(CasoDeOficio.vuelveElDeAntes);
          if (!m.companeros.contains(f.name)) m.companeros.add(f.name);
          m._confia(-8);
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 3, datos: {'que': 'vuelve'});
          return 'Se cambia en su taquilla de siempre.\n${m.currentFighter.name} entrena el doble. No te ha preguntado nada.';
        },
        (m) {
          m._ya(CasoDeOficio.vuelveElDeAntes);
          m._confia(9);
          m.calentar(f.name, 14);
          return 'Lo entiende. Pide llevarse la foto.\nEl hueco en la pared se nota más que la foto.';
        },
      );

  RandomEvent _loMismoQueTu() {
    final Fighter f = currentFighter;
    return RandomEvent(
      'Tu misma derrota',
      'Repasas la última que perdió ${f.name}. Baja la mano derecha al salir. Tú también la bajabas.\nSe lo has enseñado tú.',
      'Contárselo',
      'Corregirlo sin decir de quién era',
      (m) {
        m._ya(CasoDeOficio.loMismoQueTu);
        m._defiendeMejor(f, 2);
        m._confia(7);
        m.asi(Rasgo.humildad, 4);
        return 'Le pones tu pelea al lado de la suya. Se ríe. Luego deja de reírse.\nEmpezáis esa misma tarde.';
      },
      (m) {
        m._ya(CasoDeOficio.loMismoQueTu);
        m._defiendeMejor(f, 1);
        return 'Tres semanas con una cuerda atada a la muñeca.\nPregunta de dónde sale el ejercicio. «De un amigo.»';
      },
      optionC: 'Pedir ayuda a otro entrenador',
      onOptionC: (m) {
        m._ya(CasoDeOficio.loMismoQueTu);
        m.apuntar('Entrenamiento', -1500);
        m._defiendeMejor(f, 3);
        m._confia(-4);
        m.gestoAnte(Mirada.entrenadores, 3);
        return '${enDolares(1500)} por una semana de otro. Lo arregla en dos días.\n${f.name} pregunta cuándo vuelve.';
      },
    );
  }

  // Diez más, para que un oficio dé para una vida ───────────────────────────

  RandomEvent _tuFrase() => RandomEvent(
        'Tu frase, en una camiseta',
        'Lo que gritas en cada nocaut está en una camiseta. La vende tu compañero de mesa, a la salida, y se le acaban.\nNo te ha dicho nada.',
        'Pedirle la mitad',
        'Comprarte una',
        (m) {
          m._ya(CasoDeOficio.tuFrase);
          m.apuntar('Comentarista', 3200);
          m._laCadena(-5);
          return 'Te da ${enDolares(3200)} y deja de reírse de tus chistes en directo.\nSe nota.';
        },
        (m) {
          m._ya(CasoDeOficio.tuFrase);
          m.apuntar('Comentarista', -25);
          m._laCadena(7);
          m._fama(2);
          return 'Sales en antena con ella puesta, sin decir nada. Se pone colorado.\nEsa noche narráis mejor que nunca.';
        },
        optionC: 'Registrarla antes que él',
        onOptionC: (m) {
          m._ya(CasoDeOficio.tuFrase);
          m.apuntar('Comentarista', -900);
          m.pagarCadaMes('Tu frase', 260, 24);
          m._laCadena(-8);
          return 'Un papel, ${enDolares(900)} y es tuya: ${enDolares(260)} al mes durante dos años.\nEl puesto de camisetas desaparece. Los cafés juntos, también.';
        },
      );

  RandomEvent _elSobrino() => RandomEvent(
        'La tercera silla',
        'Han puesto una tercera silla en la mesa. Es para el sobrino de alguien.\nHa visto una pelea en su vida, y le pareció larga.',
        'Enseñarle',
        'Pedir que la quiten',
        (m) {
          m._ya(CasoDeOficio.elSobrino);
          m._laCadena(12);
          m._loCree(-3);
          return 'Le pasas notas por debajo de la mesa. Las lee en voz alta, con tu letra y tus erratas.\nArriba están encantados contigo.';
        },
        (m) {
          m._ya(CasoDeOficio.elSobrino);
          m._laCadena(-11);
          m._loCree(4);
          return 'La quitan. Al día siguiente, tu plaza de aparcamiento tiene otro nombre.\nQuien os escucha lo agradece.';
        },
        optionC: 'Dejarle hablar',
        onOptionC: (m) {
          m._ya(CasoDeOficio.elSobrino);
          m._laCadena(-3);
          m._fama(3);
          return 'Pregunta en directo por qué nadie usa las piernas. Hay un silencio.\nEs la mejor pregunta de la noche, y el vídeo lo comparte todo el mundo.';
        },
      );

  RandomEvent _elHomenaje(Fighter f) => RandomEvent(
        'Dos minutos para él',
        'Van a homenajear a ${f.name} antes de la estelar y quieren que lo leas tú. Os pegasteis.\nEl texto que te han dado dice que erais amigos.',
        'Leer lo que pone',
        'Contar cómo fue',
        (m) {
          m._ya(CasoDeOficio.elHomenaje);
          m._laCadena(6);
          m._loCree(-3);
          return 'Lo lees con buena voz. ${f.name} te mira desde la jaula y levanta una ceja.\nLa organización, satisfecha.';
        },
        (m) {
          m._ya(CasoDeOficio.elHomenaje);
          m._loCree(5);
          m._laCadena(-3);
          m.calentar(f.name, -15);
          return '«No nos aguantábamos. Y nadie me ha hecho mejor.»\n${f.name} se ríe. Luego deja de poder reírse.';
        },
        optionC: 'Darle el micrófono',
        onOptionC: (m) {
          m._ya(CasoDeOficio.elHomenaje);
          m._fama(3);
          m._laCadena(-5);
          m.calentar(f.name, -8);
          return 'Iban a ser dos minutos y son once. La estelar empieza tarde.\nNadie se ha movido de su sitio.';
        },
      );

  RandomEvent _cuatroDeLaManana(Fighter f) => RandomEvent(
        'Las cuatro y diez',
        'Las cuatro y diez de la mañana. ${f.name}, desde un número que no conoces. Ha tenido una discusión en un aparcamiento y le han llevado a comisaría.\n«No llames a mi madre.»',
        'Ir tú',
        'Mandar un abogado',
        (m) {
          m._ya(CasoDeOficio.cuatroDeLaManana);
          m._cliente(f.name, 18);
          m.apuntar('Agencia', -400);
          if (!m.entrenando) m.asi(Rasgo.lealtad, 4);
          return 'Llegas con el abrigo encima del pijama. ${enDolares(400)} de fianza.\nOs tomáis un café de máquina sin hablar. No se le va a olvidar.';
        },
        (m) {
          m._ya(CasoDeOficio.cuatroDeLaManana);
          m.apuntar('Agencia', -2600);
          m._cliente(f.name, 5);
          m._agencia(2);
          return '${enDolares(2600)} y a las siete está en la calle, sin una línea en los periódicos.\nTe da las gracias por mensaje.';
        },
        optionC: 'Dejarle hasta mañana',
        onOptionC: (m) {
          m._ya(CasoDeOficio.cuatroDeLaManana);
          m._cliente(f.name, -14);
          f.discipline = min(99, f.discipline + 5);
          m.addSocialNews('${f.name} pasa la noche en comisaría por una discusión en un aparcamiento.');
          return 'Apagas la luz. No duermes.\nSale a mediodía, más callado. Lo cuentan todos los medios.';
        },
      );

  RandomEvent _elCocheNuevo(Fighter f, Oficina o) => RandomEvent(
        'Un coche nuevo',
        '${f.name}, tu mejor cliente, ha llegado en un coche que no te suena. Se lo presta ${o.nombre}, «sin compromiso».\nHa aparcado donde lo vieras.',
        'Bajarle la comisión',
        'Preguntarle qué quiere',
        (m) {
          m._ya(CasoDeOficio.elCocheNuevo);
          final rep = m._ag!.representados[f.name];
          if (rep != null) rep.comision = max(3, rep.comision - 4);
          m._cliente(f.name, 14);
          return 'Cuatro puntos menos. Devuelve el coche esa tarde, con el depósito lleno.\nAhora sabe lo que cuesta un coche prestado.';
        },
        (m) {
          m._ya(CasoDeOficio.elCocheNuevo);
          if ((m._ag!.representados[f.name]?.satisfaccion ?? 0) + m.oficioEn(Camino.agencia) ~/ 5 >= 74) {
            m._cliente(f.name, 12);
            return '«Que me llamaras tú alguna vez, y no solo cuando hay pelea.»\nLe llamas el domingo. Habláis de su hija.';
          }
          m.dejarDeRepresentar(f.name);
          o.clientes[m.idDe(f)] = m.mesDeHoy;
          return '«Esto.» Y señala el coche.\nSe va en él.';
        },
        optionC: 'Llamar a ${o.nombre}',
        onOptionC: (m) {
          m._ya(CasoDeOficio.elCocheNuevo);
          m.gestoAnte(Mirada.representantes, -5);
          m._cliente(f.name, -4);
          m._agencia(3);
          return 'Les dices lo que piensas, y les dices también a quién más han prestado coches.\nLo recogen con una grúa. A ${f.name} no le hace gracia volver en autobús.';
        },
      );

  RandomEvent _elAmigoMalo(Fighter f) => RandomEvent(
        'Un favor',
        '${f.name} te conoce de antes de todo esto. Quiere que le lleves. Tiene ${f.wins} ganadas y ${f.losses} perdidas, y las cuenta con ilusión.\nCon él no vas a ganar dinero.',
        'Firmarle',
        'Decirle la verdad',
        (m) {
          m._ya(CasoDeOficio.elAmigoMalo);
          m._ag!.representados[f.name] = Representado(desde: m.mesDeHoy, comision: 5, satisfaccion: 92);
          m._agencia(-2);
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 3, datos: {'que': 'favor'});
          return 'Firma despacio, para que dure. Enmarca la copia.\nUn director deportivo te pregunta si vas en serio.';
        },
        (m) {
          m._ya(CasoDeOficio.elAmigoMalo);
          m.calentar(f.name, 10);
          m.asi(Rasgo.profesionalidad, 4);
          m._agencia(1);
          return '«No llegas.» Se lo dices tú, que le has visto entrenar.\nTe pregunta si quieres algo más. Paga él los cafés.';
        },
        optionC: 'Conseguirle una pelea, sin contrato',
        onOptionC: (m) {
          m._ya(CasoDeOficio.elAmigoMalo);
          final OfertaDePelea? o = m.huecoPara(f);
          m.recordar(TipoDeHecho.ayuda, quien: [m.tuId, m.idDe(f)], importancia: 2, datos: {'que': 'favor'});
          m.apuntar('Agencia', -300);
          if (o == null) return 'Haces nueve llamadas. Nadie tiene sitio.\nTe da las gracias por las nueve.';
          final String donde = 'Dos llamadas y una cena, ${enDolares(300)}: pelea en ${m.nombreDeLiga(o.liga)} contra ${o.rival}.';
          return m.peleaDeFavor(o)
              ? '$donde\nGana. Te llama gritando desde el vestuario y no se le entiende nada.'
              : '$donde\nPierde. Te manda una foto del cartel, con su nombre bien escrito.';
        },
      );

  RandomEvent _seVaLaLuz() {
    final p = _pr!;
    final int va = redondeaCien(p.mejorEntrada * 12 + 1500);
    return RandomEvent(
      'A oscuras',
      'Segundo combate de la última velada y se va la luz. Todo. Se oyen dos respiraciones en la jaula y a un niño reírse.\nEl electricista dice que veinte minutos. Lo dijo hace veinte minutos.',
      'Devolver las entradas',
      'Encender los móviles',
      (m) {
        m._ya(CasoDeOficio.seVaLaLuz);
        p.apuntar(m.year, m.month, 'Entradas', -va);
        p.fans = (p.fans * 1.06).round();
        return '${enDolares(va)} de vuelta, en mano, a la puerta.\nMás de uno dice que se la quede la casa.';
      },
      (m) {
        m._ya(CasoDeOficio.seVaLaLuz);
        m._prestigio(3);
        for (final c in p.contratos.values) {
          c.animo = max(0, c.animo - 6);
        }
        return 'Mil teléfonos en alto y dos sombras pegándose. La foto da la vuelta al mundo.\nLos que pelearon así no lo recuerdan tan bonito.';
      },
      optionC: 'Salir tú a la jaula a contar algo',
      onOptionC: (m) {
        m._ya(CasoDeOficio.seVaLaLuz);
        final bool bien = m.oficioEn(Camino.mesa) >= 45;
        m._prestigio(bien ? 2 : -1);
        p.fans = (p.fans * (bien ? 1.05 : 0.98)).round();
        return bien
            ? 'Veinticinco minutos sin micrófono, sobre la noche en que perdiste. Cuando vuelve la luz, protestan.'
            : 'A los tres minutos no sabes qué hacer con las manos.\nVuelve la luz. Es peor.';
      },
    );
  }

  RandomEvent _elAdelanto(Fighter f) {
    final c = _pr!.contratos[f.name]!;
    return RandomEvent(
      'Antes de pelear',
      '${f.name} te espera junto a tu coche, bajo la lluvia. Operan a su madre el lunes. Necesita ${enDolares(3500)} antes de pelear, no después.\nLos demás no saben que ha venido.',
      'Dárselos',
      'Decirle que no puedes',
      (m) {
        m._ya(CasoDeOficio.elAdelanto);
        m._pr!.apuntar(m.year, m.month, 'Bolsas', -3500);
        c
          ..animo = 100
          ..peleas += 1;
        return 'Los cuentas dentro del coche, con la luz del techo. Añade una pelea a su contrato sin que se la pidas.\nEl martes te llama una señora con la voz tomada.';
      },
      (m) {
        m._ya(CasoDeOficio.elAdelanto);
        c.animo = max(0, c.animo - 28);
        m.asi(Rasgo.prudencia, 3);
        return '«Ya.» Se queda ahí, mojándose, mientras arrancas.\nLos demás lo saben al día siguiente. No dicen nada.';
      },
      optionC: 'Pasar la gorra en el próximo evento',
      onOptionC: (m) {
        m._ya(CasoDeOficio.elAdelanto);
        c.animo = min(100, c.animo + 8);
        m._pr!.fans += 220;
        for (final o in m._pr!.contratos.values) {
          o.animo = min(100, o.animo + 4);
        }
        return 'Se llena la gorra y otra más. ${f.name} no levanta la vista del suelo.\nHubiera preferido que no se enterara nadie.';
      },
    );
  }

  RandomEvent _suHermano() {
    final Fighter f = currentFighter;
    return RandomEvent(
      'Otro en la esquina',
      '${f.name} quiere a su hermano en la esquina. El hermano grita mucho y no ha entrenado nunca.\n«Es que con él no me da miedo.»',
      'Que venga',
      'En la esquina, solo los que saben',
      (m) {
        m._ya(CasoDeOficio.suHermano);
        f.morale = min(100, f.morale + 12);
        m._confia(7);
        m.gestoAnte(Mirada.entrenadores, -2);
        return 'El hermano se compra un chándal del equipo. Le queda grande.\n${f.name} duerme mejor esa semana.';
      },
      (m) {
        m._ya(CasoDeOficio.suHermano);
        f.morale = max(5, f.morale - 7);
        f.fightIq = min(99, f.fightIq + 1);
        m._confia(-4);
        return 'Lo sientan en la grada, en primera fila. Se le oye igual.\nEn el descanso, ${f.name} solo te mira a ti.';
      },
      optionC: 'Que venga, y que lleve el cubo',
      onOptionC: (m) {
        m._ya(CasoDeOficio.suHermano);
        f.morale = min(100, f.morale + 5);
        m._confia(2);
        return 'Una sola norma: no puede hablar. Aprieta el cubo como si se lo fueran a quitar.\n${f.name} lo ve ahí, y ya está.';
      },
    );
  }

  RandomEvent _elCuaderno(Fighter rival) {
    final Fighter f = currentFighter;
    return RandomEvent(
      'El cuaderno',
      'Alguien ha dejado un cuaderno en tu recepción. Es del entrenador de ${rival.name}: el plan entero, con flechas.\nNo hay remite. Hay una mancha de café.',
      'Leerlo',
      'Devolverlo sin abrir',
      (m) {
        m._ya(CasoDeOficio.elCuaderno);
        f.fightIq = min(99, f.fightIq + 2);
        f.morale = min(100, f.morale + 4);
        m.gestoAnte(Mirada.entrenadores, -9);
        m.calentar(rival.name, 18);
        return 'Lo lees dos veces y no duermes. ${f.name} pregunta cómo sabes todo eso.\nEn este oficio hay cuatro gatos. El jueves lo saben los cuatro.';
      },
      (m) {
        m._ya(CasoDeOficio.elCuaderno);
        m.gestoAnte(Mirada.entrenadores, 7);
        m.calentar(rival.name, -10);
        m.asi(Rasgo.profesionalidad, 4);
        return 'Lo mandas con un mensajero y una nota: «Esto es suyo».\nTe contesta con otra: «Lo sé. Quería ver qué hacía».';
      },
      optionC: 'Dárselo a ${f.name} cerrado',
      onOptionC: (m) {
        m._ya(CasoDeOficio.elCuaderno);
        if (f.discipline >= 65) {
          m._confia(12);
          f.morale = min(100, f.morale + 6);
          return 'Lo tira a la basura delante de ti. «No me hace falta.»\nNunca le habías visto tan seguro.';
        }
        f.fightIq = min(99, f.fightIq + 1);
        m._confia(-5);
        return 'Lo abre antes de que salgas. No entiende las flechas.\nTe mira raro el resto del día.';
      },
    );
  }

  String nombreDeLiga(String acr) => availableLeagues.where((l) => l.acronym == acr).firstOrNull?.name ?? acr;

  /// Lo del sobre se acaba sabiendo.
  void elSobreSeSabe() {
    for (final s in oficios.hechas.where((s) => s.startsWith('sobre.')).toList()) {
      final l = s.split('.');
      if ((int.tryParse(l[2]) ?? 0) > mesDeHoy) continue;
      oficios.hechas.remove(s);
      final Fighter? f = persona(int.parse(l[1]));
      final Agencia? a = _ag;
      if (f == null || a == null || !a.representados.containsKey(f.name)) continue;
      dejarDeRepresentar(f.name);
      a.fama = max(2, a.fama - 14);
      for (final r in a.representados.values) {
        r.satisfaccion = max(0, r.satisfaccion - 12);
      }
      recordar(TipoDeHecho.desplante, quien: [tuId, idDe(f)], importancia: 4, datos: {'que': 'sobre'});
      alBuzon(f.name, 'Un compañero me ha enseñado lo que cobra él por lo mismo. Y me ha contado lo del sobre.\nNo me llames.', tipo: 'mercado');
      addSocialNews('${f.name} rompe con $tuNombreDeSiempre y cuenta por qué.');
    }
  }
}
