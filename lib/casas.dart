// Quién organiza más de un deporte y qué le puede pedir quien ya pelea para ella.
// Solo las reglas y los datos; lo que pasa en la partida, en lib/tu_casa.dart
// (test/casas_test.dart).
//
//   · Una casa es una promotora con varias modalidades: la jaula por un lado y el
//     grappling, el boxeo o el muay thai por otro, cada una con su cartel, su
//     gente y su cinturón. Estar en una abre la puerta de la otra; no la cruza.
//   · Las federaciones que llevan dos deportes no fichan a nadie: a esas se va
//     compitiendo. Aquí salen para saber de quién es cada cosa.
import 'disciplinas.dart';

class CasaDeDeportes {
  /// Para guardar: las siglas de la liga, si la tiene.
  final String clave;

  /// La liga de la jaula (`League.acronym`); '' si no organiza MMA.
  final String liga;
  final List<String> orgs;

  /// Con quién comparte peleadores: se presta gente, no se cambia de casa.
  final List<String> aliadas;
  const CasaDeDeportes(this.clave, {this.liga = '', required this.orgs, this.aliadas = const []});
}

const List<CasaDeDeportes> kCasasDeDeportes = [
  CasaDeDeportes('UFA', liga: 'UFA', orgs: ['gr.ufa', 'bx.zufa']),
  CasaDeDeportes('ONI', liga: 'ONI', orgs: ['mt.loto', 'kb.oni', 'gr.oni']),
  CasaDeDeportes('GLORYA', orgs: ['kb.vertigo'], aliadas: ['kb.alba']),
];

/// Las federaciones que llevan más de un deporte.
const List<List<String>> kFederacionesDeVarios = [
  ['jj.mundial', 'jj.kimono', 'jj.pan', 'gr.sinkimono'],
  ['lb.mundial', 'gc.mundial', 'gr.lucha'],
  ['sb.mundial', 'cs.mundial'],
  ['bx.consejo', 'mt.wbk'],
];

CasaDeDeportes? casaDeLaLiga(String? liga) => liga == null || liga.isEmpty ? null : kCasasDeDeportes.where((c) => c.liga == liga).firstOrNull;
CasaDeDeportes? casaDeLaOrg(String org) => kCasasDeDeportes.where((c) => c.orgs.contains(org)).firstOrNull;

/// Lo demás que lleva la misma federación que [org].
List<OrgDeporte> hermanasDe(String org) => [
      for (final l in kFederacionesDeVarios)
        if (l.contains(org))
          for (final x in l)
            if (x != org && orgDeDeporte(x)?.deporte != orgDeDeporte(org)?.deporte) ?orgDeDeporte(x),
    ];

/// Lo que se le puede pedir a tu promotora sobre otra de sus disciplinas.
enum PideALaCasa {
  perfil('Que te estudien', 'Te miran y te dicen qué verían bien y qué te falta. No compromete a nada.'),
  especial('Una noche suelta', 'Un combate y vuelves a lo tuyo. Tu contrato no cambia.'),
  dos('Las dos cosas con ellos', 'Un papel que cubre las dos: menos combates en la segunda y con condiciones de fechas.'),
  aparte('Un contrato aparte', 'Otro contrato, con su bolsa y sus combates. El de ahora sigue igual.'),
  cambio('Cambiar de disciplina', 'Dejas la de ahora y te quedas en la casa. Contrato nuevo.');

  const PideALaCasa(this.titulo, this.texto);
  final String titulo, texto;
}

/// Qué clase de contrato es el de otro deporte.
enum TipoDeContrato {
  serie('Varios combates', 'Solo ata en este deporte.'),
  dos('Las dos disciplinas', 'Los combates de aquí no se ponen a menos de seis semanas de una pelea tuya.'),
  aparte('Contrato aparte', 'Va por su cuenta: su bolsa, sus fechas y su duración.'),
  prueba('De prueba', 'Dos combates y se decide. Lo de antes queda en pausa.'),
  propio('El principal', 'Es lo tuyo ahora.');

  const TipoDeContrato(this.titulo, this.texto);
  final String titulo, texto;

  /// Dejas lo de antes para esto.
  bool get esDeCambio => this == prueba || this == propio;
}

/// Lo que contestan. Cada una lleva a un sitio distinto.
enum DicenEnLaCasa {
  si('Adelante'),
  vacante('Hay un hueco arriba'),
  conCondiciones('Sí, con condiciones'),
  menosDinero('Sí, cobrando menos'),
  prueba('Un contrato de prueba'),
  primeroUna('Primero, una noche'),
  verte('Quieren verte antes'),
  demuestra('Gana algo fuera y habláis'),
  teNecesitan('Te necesitan donde estás'),
  alAcabar('Cuando acabes tu contrato'),
  puerta('Ahora no, más adelante sí'),
  no('No'),
  perfil('Te han estudiado');

  const DicenEnLaCasa(this.titulo);
  final String titulo;

  /// Sale con un papel encima de la mesa.
  bool get propone => const {si, vacante, conCondiciones, menosDinero, prueba, primeroUna}.contains(this);
}

/// Si hay sitio en un peso.
enum SitioEnElPeso {
  vacante('El cinturón de tu peso está vacante.'),
  hueco('Hay sitio en tu peso.'),
  lleno('Tu peso está lleno.');

  const SitioEnElPeso(this.texto);
  final String texto;
}

/// Lo que mira la casa antes de contestar. Con esto, y nada más, decide.
class Situacion {
  /// Lo que te sobra o te falta para competir ahí (0, justo).
  final double nivel;

  /// Combates en ese deporte, y cuántos en esta casa.
  final int combates, enLaCasa;

  /// Lo hecho que estás a sus reglas (0-100) y lo que vendes (0-100).
  final double hecho;
  final int nombre;

  /// Cómo os lleváis, de -2 a 2.
  final double trato;

  /// Tu puesto en lo tuyo (0, campeón) y lo que te queda de contrato. Sin
  /// contrato en la jaula, 99 y 0.
  final int puesto, quedan;

  /// Años que pasas de la edad a la que se baja en ese deporte.
  final int pasado;
  final SitioEnElPeso sitio;

  /// De baja para largo, o con el título en juego en la próxima.
  final bool roto, porElTitulo;

  /// A golpes, y con entradas por vender.
  final bool golpes, deTaquilla;

  /// Los seguidores que piden para llenar, y si los tienes.
  final bool llena;
  const Situacion({required this.nivel, this.combates = 0, this.enLaCasa = 0, this.hecho = 0, this.nombre = 0, this.trato = 0, this.puesto = 99, this.quedan = 0, this.pasado = -5,
      this.sitio = SitioEnElPeso.hueco, this.roto = false, this.porElTitulo = false, this.golpes = false, this.deTaquilla = false, this.llena = true});
}

/// Lo que dice la casa. La misma situación, la misma respuesta.
DicenEnLaCasa loQueDiceLaCasa(PideALaCasa q, Situacion s) {
  if (q == PideALaCasa.perfil) return DicenEnLaCasa.perfil;
  final bool enLaJaula = s.puesto < 99 || s.quedan > 0;
  if (s.trato < -0.9) return DicenEnLaCasa.no;
  if (s.pasado > (q == PideALaCasa.especial ? 6 : 3)) return DicenEnLaCasa.no;
  if (s.roto) return DicenEnLaCasa.puerta;
  // Quien vende puede ir verde a una noche; a vivir de ello, no.
  final double falta = s.nivel + (q == PideALaCasa.especial ? s.nombre / 14 : 0);
  if (falta < -12) return DicenEnLaCasa.demuestra;
  switch (q) {
    case PideALaCasa.perfil:
      return DicenEnLaCasa.perfil;
    case PideALaCasa.especial:
      if (s.porElTitulo) return DicenEnLaCasa.teNecesitan;
      if (s.puesto == 0 && s.trato < (s.golpes ? 1.2 : 0.35)) return DicenEnLaCasa.teNecesitan;
      if (s.golpes && s.puesto <= 5 && s.trato < 0.4) return DicenEnLaCasa.teNecesitan;
      if (s.deTaquilla && !s.llena) return DicenEnLaCasa.puerta;
      if (falta < -5 || (s.combates == 0 && s.hecho < 12 && s.nombre < 40)) return DicenEnLaCasa.verte;
      if (s.sitio == SitioEnElPeso.vacante && s.nivel >= 1 && s.combates >= 2) return DicenEnLaCasa.vacante;
      if (s.sitio == SitioEnElPeso.lleno && s.nombre < 45 && s.nivel < 5) return DicenEnLaCasa.puerta;
      return DicenEnLaCasa.si;
    case PideALaCasa.dos || PideALaCasa.aparte:
      if (s.puesto == 0 && s.trato < 0.6) return DicenEnLaCasa.teNecesitan;
      if (s.enLaCasa == 0 || s.nivel < -4) return DicenEnLaCasa.primeroUna;
      if (enLaJaula && s.quedan <= 1) return DicenEnLaCasa.alAcabar;
      if (s.sitio == SitioEnElPeso.lleno && s.nombre < 45 && s.nivel < 5) return DicenEnLaCasa.puerta;
      return q == PideALaCasa.dos || s.trato < 0.3 ? DicenEnLaCasa.conCondiciones : DicenEnLaCasa.si;
    case PideALaCasa.cambio:
      if (s.porElTitulo || s.puesto == 0) return DicenEnLaCasa.teNecesitan;
      if (s.puesto <= 5) return s.trato < 0.5 ? DicenEnLaCasa.teNecesitan : s.quedan > 1 ? DicenEnLaCasa.alAcabar : _alCambiar(s);
      return _alCambiar(s);
  }
}

DicenEnLaCasa _alCambiar(Situacion s) {
  if (s.sitio == SitioEnElPeso.lleno && s.nombre < 60 && s.nivel < 6) return DicenEnLaCasa.puerta;
  // Nadie firma a ciegas a quien no ha pisado eso nunca.
  if (s.combates < 2) return s.nivel >= 4 ? DicenEnLaCasa.prueba : DicenEnLaCasa.primeroUna;
  if (s.nivel < -3) return DicenEnLaCasa.prueba;
  return s.combates >= 4 && s.nivel >= 4 ? DicenEnLaCasa.si : DicenEnLaCasa.menosDinero;
}

// ── LAS FECHAS ──────────────────────────────────────────────────────────────

/// Los avances (de dos días) que hacen falta después de una noche a golpes y
/// después de una sin ellos.
const int kTrasLosGolpes = 18, kTrasElSuelo = 5;

/// Por debajo de esto, a la segunda se llega sin campamento entero.
const int kCampamentoEntero = 23;

/// Lo que se separan las dos en un contrato de las dos disciplinas.
const int kLejosDeTuPelea = 21;

enum Encaje { bien, justo, noCabe }

/// Si caben dos noches: [antes] es la primera en llegar, a golpes o no.
Encaje encajan(int avancesEntreMedias, {required bool antesAGolpes}) => avancesEntreMedias < (antesAGolpes ? kTrasLosGolpes : kTrasElSuelo)
    ? Encaje.noCabe
    : avancesEntreMedias < kCampamentoEntero
        ? Encaje.justo
        : Encaje.bien;

/// El contrato de la jaula que dejaste en pausa al cambiar dentro de la casa.
class EnPausa {
  final String liga;
  final int peleas, bolsa, puesto, desde;
  const EnPausa(this.liga, {required this.peleas, required this.bolsa, required this.puesto, required this.desde});
  List<Object> toRow() => [liga, peleas, bolsa, puesto, desde];
  static EnPausa? fromRow(Object? r) {
    if (r is! List || r.length < 5 || r.skip(1).any((x) => x is! num)) return null;
    int n(int i) => (r[i] as num).toInt();
    return EnPausa('${r[0]}', peleas: n(1), bolsa: n(2), puesto: n(3), desde: n(4));
  }
}

/// Los meses que te guardan el sitio.
const int kMesesEnPausa = 24;
