// Lo que cuesta separarse: con qué papeles os casasteis, qué se lleva cada uno y
// lo que se paga al mes por los hijos. Todas las rupturas pasan por aquí
// ([Separacion.separarse]), vengan de donde vengan.
//
//   · Gananciales: lo ganado desde la boda es de los dos, y se parte. Lo de
//     antes es tuyo. Si no hay dinero en mano, se vende la casa; y si tampoco
//     llega, el resto se paga a plazos.
//   · Separación de bienes: cada uno se lleva lo suyo. Pero pedirla dice algo, y
//     cómo lo tome depende de quién es y de lo que se fíe de ti (`vida.confianza`).
//     Si dejó de trabajar por la casa, un juez se lo reconoce.
//   · Manutención: por cada hijo menor, según lo que ganas. Se revisa cada enero,
//     y antes si tus ingresos se hunden. Se acaba cuando cumple los dieciocho.
//     Da igual si estabais casados.
//
// Sin interfaz (test/separacion_test.dart).
import 'dart:math';

import 'archivo.dart';
import 'consecuencias.dart';
import 'historias.dart';
import 'manager.dart';
import 'memoria.dart';
import 'patrimonio.dart';
import 'random_events.dart' show enDolares;
import 'tu_gente.dart';
import 'vida.dart';

/// La parte de lo que ganas que se va por uno, dos y tres hijos o más.
const List<double> kParteDeManutencion = [0, 0.14, 0.21, 0.26];

/// Lo mínimo y lo máximo por hijo, al mes.
const int kManutencionMinima = 200, kManutencionMaxima = 9000;

/// Los plazos de lo que no se puede pagar de golpe.
const int kPlazosDelDivorcio = 36;

const String kConceptoManutencion = 'Manutención', kPlazosDeDivorcio = 'Tu divorcio, a plazos';

/// Lo que se le reconoce por cada mes que llevó la casa sin sueldo.
const int kPorMesEnCasa = 700;

/// Por debajo, una separación acaba en abogados; por encima, se firma en una tarde.
const int kSinFiarse = 35, kDeAcuerdo = 75;

/// Lo que cuesta firmar la separación de bienes ante notario.
const int kCapitulaciones = 600;

/// Lo que no es ganar dinero: vender lo tuyo, lo que te prestan.
const Set<String> _noEsGanar = {'Tienda', 'Tu casa', 'Coche', 'Préstamo', 'Deudas', 'Divorcio', 'Vender'};

int _aCientos(num n) => (n / 100).round() * 100;

extension Separacion on Manager {
  int get _hoy => year * 12 + min<int>(month, 12) - 1;

  // ── LO QUE GANAS ──────────────────────────────────────────────────────────

  /// Lo que has ganado al mes, de media, este año y el pasado.
  int get loQueGanasAlMes {
    int entra(Map<String, int> c) => c.entries.where((e) => e.value > 0 && !_noEsGanar.contains(e.key)).fold(0, (a, e) => a + e.value);
    final int antes = entra(cuentasAnoPasado), ahora = entra(cuentasDelAno);
    final int meses = (antes > 0 ? 12 : 0) + max(antes > 0 ? 1 : 3, min(month, 12));
    return (antes + ahora) ~/ meses;
  }

  // ── LOS HIJOS ─────────────────────────────────────────────────────────────

  bool _esMenor(int i) => i < vida.nacimientos.length && year - vida.nacimientos[i] < 18;

  /// Los hijos menores que no viven contigo toda la semana, por su puesto.
  List<int> get hijosFueraDeCasa => [for (final i in vida.custodia.keys) if (_esMenor(i)) i]..sort();

  /// Lo que pondría un juez hoy, al mes.
  int get manutencionDeHoy {
    final l = hijosFueraDeCasa;
    if (l.isEmpty) return 0;
    double peso = 0;
    int suelo = 0;
    for (final i in l) {
      final bool media = vida.custodia[i] == Custodia.compartida;
      peso += media ? 0.5 : 1;
      suelo += media ? kManutencionMinima ~/ 2 : kManutencionMinima;
    }
    final double parte = kParteDeManutencion[min(l.length, 3)] * peso / l.length;
    return ((loQueGanasAlMes * parte).clamp(suelo, l.length * kManutencionMaxima) / 50).round() * 50;
  }

  /// Cambia dónde viven y se echa la cuenta de nuevo. Devuelve lo que pagas.
  int ponerCustodia(Iterable<int> hijos, Custodia? como) {
    for (final i in hijos) {
      como == null ? vida.custodia.remove(i) : vida.custodia[i] = como;
    }
    vida
      ..manutencion = manutencionDeHoy
      ..revisada = _hoy;
    return vida.manutencion;
  }

  String get fraseDeLaManutencion => vida.manutencion == 0 ? '' : 'Pagarás ${enDolares(vida.manutencion)} al mes de manutención hasta que cumplan los dieciocho.';

  /// Cada mes, en todos los oficios.
  void mesDeLaManutencion() {
    final v = vida;
    _laPensionDeAntes();
    if (v.custodia.isEmpty) return;
    final mayores = [for (final i in v.custodia.keys) if (!_esMenor(i)) i];
    if (mayores.isNotEmpty) {
      mayores.forEach(v.custodia.remove);
      final int queda = manutencionDeHoy;
      final String quien = casa.porClave('hijo.${mayores.first}')?.nombre ?? 'Tu hijo';
      alBuzon('El juzgado', queda == 0 ? '$quien cumple dieciocho años. Ya no pagas manutención.' : '$quien cumple dieciocho años. La manutención baja a ${enDolares(queda)} al mes.', tipo: 'dinero');
      v
        ..manutencion = queda
        ..revisada = _hoy;
    } else {
      final int toca = manutencionDeHoy;
      final bool enero = month == 1 && _hoy - v.revisada >= 6;
      // Si te hundes, no hace falta esperar a enero.
      final bool aprieta = toca < v.manutencion * 0.6 && _hoy - v.revisada >= 6;
      if (enero || aprieta) {
        if (v.manutencion > 0 && (toca - v.manutencion).abs() > v.manutencion * 0.1) {
          alBuzon('El juzgado', toca > v.manutencion ? 'Ganas más que hace un año. La manutención sube a ${enDolares(toca)} al mes.' : 'Ganas menos. El juez baja la manutención a ${enDolares(toca)} al mes.', tipo: 'dinero');
          v.manutencion = toca;
        }
        v.revisada = _hoy;
      }
    }
    if (v.manutencion > 0) apuntar(kConceptoManutencion, -v.manutencion);
  }

  /// En las partidas de antes era una pensión fija de tres años.
  void _laPensionDeAntes() {
    const String antes = 'Pensión de tus hijos';
    if (vida.conPareja || !consecuencias.pagos.any((p) => p.concepto == antes)) return;
    dejarDePagar(antes);
    ponerCustodia([for (int i = 0; i < vida.nacimientos.length; i++) if (_esMenor(i)) i], Custodia.compartida);
  }

  // ── LO QUE SE REPARTE ─────────────────────────────────────────────────────

  bool get enGananciales => vida.estado == EstadoSentimental.casado && vida.regimen == Regimen.gananciales;

  void confiar(int n) => vida.confianza = (vida.confianza + n).clamp(0, 100);

  /// Lo que un juez le reconocería por los años que ha llevado la casa sin
  /// sueldo. Como mucho, una cuarta parte de lo que tienes.
  int get loDeLaCasa {
    if (vida.estado != EstadoSentimental.casado || vida.regimen != Regimen.separacion) return 0;
    final int n = vida.porLaCasa + (vida.enCasaDesde > 0 ? max(0, _hoy - vida.enCasaDesde) * kPorMesEnCasa : 0);
    return _aCientos(min(n, max(0, patrimonioNeto) / 4));
  }

  /// Cómo se toma tu pareja que haya papeles: 0, lo ve normal; 1, según; 2, le
  /// duele. Sale de quién es, y siempre es la misma.
  int get _comoEsConLosPapeles {
    asegurarLosTuyos();
    return (casa.porClave('pareja.${vida.pareja}')?.semilla ?? 1) % 3;
  }

  /// Lo que se le nota antes de preguntar.
  String get loQueSeLeNota => switch (_comoEsConLosPapeles) {
        0 => '${vida.pareja} tenía nueve años cuando sus padres se repartieron hasta los cubiertos.',
        2 => '${vida.pareja} ya ha pensado hasta la canción.',
        _ => '${vida.pareja} dice que lo importante es la gente.',
      };

  /// Le pides casaros con separación de bienes. Si dice que no, no hay boda.
  ({bool firma, String frase}) pedirSeparacionDeBienes() {
    final String ella = vida.pareja;
    final int como = _comoEsConLosPapeles;
    final int si = switch (como) { 0 => 96, 1 => 60, _ => 34 } + (vida.confianza - kConfianzaDeSiempre);
    final bool firma = azarDeHistorias.nextInt(100) < si.clamp(12, 97);
    void tension(int n) => vida.tension = (vida.tension + n).clamp(0, 100);
    if (firma && como == 0) {
      confiar(3);
      tension(-8);
      return (firma: true, frase: '«Te lo iba a pedir yo.» Firmáis un martes y os casáis el sábado.');
    }
    if (firma) {
      confiar(como == 2 ? -16 : -9);
      tension(como == 2 ? 12 : 6);
      return (firma: true, frase: '$ella firma en la notaría sin leer. Os casáis el sábado.\nEn la foto sale muy guapa y un poco lejos.');
    }
    confiar(-20);
    tension(18);
    vida.meses = 0;
    if (vida.confianza < 25 && azarDeHistorias.nextInt(100) < 45) {
      final String reparto = separarse();
      return (firma: false, frase: '«Si ya sabes cómo acaba, para qué empezar.»\nNo hay boda. $ella se lleva sus cosas en dos viajes.\n$reparto'.trimRight());
    }
    return (firma: false, frase: '«Si ya sabes cómo acaba, para qué empezar.»\nNo hay boda. Esa noche $ella duerme en casa de su hermana.');
  }

  /// Volvéis a gananciales: desde hoy, y sin tocar lo que ya era suyo.
  void volverAGananciales() {
    vida
      ..alCasarse = patrimonioNeto - 2 * (vida.deElla + loDeLaCasa)
      ..regimen = Regimen.gananciales
      ..deElla = 0
      ..enCasaDesde = 0
      ..porLaCasa = 0;
  }

  /// Vuelve a tener su sueldo: lo de estos años queda apuntado.
  void vuelveATrabajar() {
    vida
      ..porLaCasa = loDeLaCasa
      ..enCasaDesde = 0;
  }

  /// La mitad de lo ganado desde la boda. Cero con separación de bienes.
  int get loQueSeLlevaria {
    if (!enGananciales) return vida.estado == EstadoSentimental.casado ? vida.deElla + loDeLaCasa : 0;
    final int tienes = patrimonioNeto;
    // Quien se casó antes de que se apuntara: más de la mitad de lo que hay.
    final int ganado = vida.alCasarse == null ? (tienes * 0.6).round() : tienes - vida.alCasarse!;
    return max(0, _aCientos(ganado / 2));
  }

  /// Os casáis hoy.
  void casarse(Regimen r) {
    vida
      ..estado = EstadoSentimental.casado
      ..meses = 0
      ..regimen = r
      ..deElla = 0
      ..enCasaDesde = 0
      ..porLaCasa = 0
      ..alCasarse = patrimonioNeto;
  }

  /// Firmáis la separación de bienes ya casados: la mitad de lo ganado hasta
  /// hoy es suya, y lo que venga, de cada uno.
  void separarLosBienes() {
    vida
      ..deElla = loQueSeLlevaria
      ..regimen = Regimen.separacion;
  }

  /// Cómo estáis, en una frase: para la ficha y Mi vida.
  String get comoEstaisCasados => switch (vida.regimen) {
        _ when vida.estado != EstadoSentimental.casado => '',
        Regimen.gananciales => 'En gananciales: lo que ganas desde la boda es de los dos.',
        Regimen.separacion => 'Con separación de bienes: cada uno tiene lo suyo.',
      };

  /// Lo que hay firmado en casa, para la ficha y Mi vida: el régimen, con quién
  /// viven los hijos y lo que pagas por ellos.
  List<String> get loFirmadoEnCasa {
    asegurarLosTuyos();
    String los(Custodia modo) => [
          for (final i in hijosFueraDeCasa)
            if (vida.custodia[i] == modo) ?casa.porClave('hijo.$i')?.nombre,
        ].join(', ');
    final String mitad = los(Custodia.compartida), fuera = los(Custodia.conSuMadre);
    return [
      if (comoEstaisCasados.isNotEmpty) comoEstaisCasados,
      if (mitad.isNotEmpty) '$mitad, una semana en cada casa.',
      if (fuera.isNotEmpty) '$fuera, con su madre.',
      if (vida.manutencion > 0) 'Pagas ${enDolares(vida.manutencion)} al mes de manutención.',
    ];
  }

  /// Se acaba. Reparte lo que toque, deja a los hijos con su madre mientras no
  /// decidas otra cosa y cuenta lo que ha pasado, una frase por línea.
  String separarse() {
    if (!vida.conPareja) return '';
    final List<String> dice = [];
    final bool casados = vida.estado == EstadoSentimental.casado;
    if (casados) dice.addAll([..._repartir(), ..._abogados()]);
    final suyos = [for (int i = 0; i < vida.nacimientos.length; i++) if (i >= vida.hijosDeAntes && _esMenor(i) && !vida.custodia.containsKey(i)) i];
    vida.ex = vida.pareja;
    acabarConTuPareja();
    if (suyos.isNotEmpty) {
      ponerCustodia(suyos, Custodia.conSuMadre);
      dice.add('${suyos.length == 1 ? 'Tu hijo se va' : 'Tus hijos se van'} con ella, de momento.');
      dice.add(fraseDeLaManutencion);
      _quedaLaCustodia(suyos.first);
    }
    return dice.join('\n');
  }

  /// Quien se fía lo firma en una tarde. Quien no, manda a su abogada.
  List<String> _abogados() {
    if (vida.confianza >= kDeAcuerdo) return ['Lo firmáis en una tarde, en la misma mesa.'];
    if (vida.confianza >= kSinFiarse) return const [];
    final int n = min(max(0, money), _aCientos((patrimonioNeto * 0.02).clamp(1500, 25000)));
    if (n <= 0) return const [];
    apuntar('Divorcio', -n);
    return ['No se fía de ti: todo pasa por los abogados. Te cuestan ${enDolares(n)}.'];
  }

  List<String> _repartir() {
    final int parte = loQueSeLlevaria;
    final bool separados = vida.regimen == Regimen.separacion;
    if (separados && parte <= 0) return ['Teníais separación de bienes: cada uno se va con lo suyo.'];
    if (parte <= 0) return ['Estabais en gananciales, pero no hay nada que repartir.'];
    final int porCasa = separados ? loDeLaCasa : 0;
    final List<String> dice = [
      if (porCasa > 0) 'Teníais separación de bienes, pero ella dejó su trabajo por la casa. El juez le reconoce ${enDolares(porCasa)}.',
      if (porCasa < parte) separados
          ? 'Teníais separación de bienes. Le toca lo que ya era suyo antes de firmarla: ${enDolares(parte - porCasa)}.'
          : 'Estabais en gananciales. Le toca la mitad de lo ganado desde la boda: ${enDolares(parte)}.',
    ];
    if (money < parte && patrimonio.casa > 0) {
      dice.add('No te llega: hay que vender ${kCasas[patrimonio.casa].nombre.toLowerCase()}. Vuelves al alquiler.');
      venderCasa();
    }
    final int ahora = min(parte, max(0, money));
    if (ahora > 0) apuntar('Divorcio', -ahora);
    final int falta = parte - ahora;
    if (falta > 0) {
      final int alMes = max(50, (falta / kPlazosDelDivorcio / 50).ceil() * 50);
      pagarCadaMes(kPlazosDeDivorcio, -alMes, (falta / alMes).ceil());
      dice.add('Lo que falta lo pagarás a plazos: ${enDolares(alMes)} al mes.');
    }
    return dice;
  }

  /// Con quién viven se decide después, con calma (lib/historias_de_la_vida.dart).
  void _quedaLaCustodia(int hijo) {
    if (!conVida || historias.abiertas.any((h) => h.tipo == TipoDeHistoria.laCustodia)) return;
    asegurarLosTuyos();
    final c = casa.porClave('hijo.$hijo');
    if (c == null) return;
    final int id = idDeCercano(c);
    final Hecho? de = recordar(TipoDeHecho.contacto, quien: [id, tuId], importancia: 3, datos: {'que': TipoDeHistoria.laCustodia.name}) ?? archivo.entre(tuId, id).lastOrNull;
    if (de == null) return;
    // Lo que tuvierais a medias con él, ahora es esto.
    historias.abiertas.removeWhere((h) => h.quien == id);
    historias.empezar(Historia(TipoDeHistoria.laCustodia, id, de.id, toca: currentAbsWeek + 2), _hoy);
  }
}
