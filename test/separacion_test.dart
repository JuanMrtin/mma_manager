// Lo que cuesta separarse (lib/separacion.dart): gananciales, separación de
// bienes y manutención, en cuentas que cuadran.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cercanos.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/patrimonio.dart';
import 'package:mma_manager/separacion.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vida.dart';

import 'apoyo/decisiones.dart';

Future<Manager> _casa({List<int> edades = const [6], int dinero = 100000}) async {
  sembrarAzar(3);
  final m = await abrir();
  m
    ..pendingEvent = null
    ..money = dinero
    ..historias = Historias()
    ..consecuencias = Consecuencias()
    ..month = 6;
  m.casa.todos.removeWhere((c) => c.papel == Papel.hijo);
  m.vida = Vida(estado: EstadoSentimental.pareja, pareja: 'Laura', hijos: edades.length, nacimientos: [for (final e in edades) m.year - e]);
  m.asegurarLosTuyos();
  m.cuentasAnoPasado = {'Bolsas': 120000, 'Gimnasio': -9000};
  m.cuentasDelAno = {'Bolsas': 60000};
  return m;
}

void main() {
  tearDown(() => sembrarAzar(null));

  test('en gananciales se lleva la mitad de lo ganado desde la boda, y lo de antes es tuyo', () async {
    final m = await _casa(edades: const []);
    m.casarse(Regimen.gananciales);
    final int antes = m.patrimonioNeto;
    m.money += 80000;
    expect(m.patrimonioNeto, antes + 80000);
    final String dice = m.separarse();
    expect(dice, contains('mitad'));
    expect(m.money, 100000 + 40000);
    expect(m.vida.conPareja, isFalse);
    expect(m.vida.ex, 'Laura');
  });

  test('con separación de bienes, cada uno lo suyo', () async {
    final m = await _casa(edades: const []);
    m.casarse(Regimen.separacion);
    m.money += 80000;
    expect(m.separarse(), contains('cada uno se va con lo suyo'));
    expect(m.money, 180000);
  });

  group('pedir separación de bienes', () {
    /// Una pareja a la que los papeles le parecen normales (0), regular (1) o mal (2).
    Future<Manager> con(int como, int confianza) async {
      final m = await _casa(edades: const []);
      m.casa.todos.removeWhere((c) => c.papel == Papel.pareja);
      m.casa.todos.add(Cercano(clave: 'pareja.Laura', nombre: 'Laura', papel: Papel.pareja, nacio: m.year - 27, oficio: Oficio.escuela, semilla: 3 + como));
      m.vida
        ..confianza = confianza
        ..tension = 20;
      return m;
    }

    Future<(int, int, int)> cuenta(int como, int confianza) async {
      int firman = 0, baja = 0, solos = 0;
      for (int n = 0; n < 60; n++) {
        final m = await con(como, confianza);
        // El azar de la partida nace con ella: cada vuelta empieza en otro punto.
        for (int i = 0; i < n * 3; i++) {
          m.azarDeHistorias.nextInt(100);
        }
        final r = m.pedirSeparacionDeBienes();
        if (r.firma) firman++;
        if (r.firma) expect(m.vida.conPareja, isTrue);
        if (!m.vida.conPareja) solos++;
        if (m.vida.confianza < confianza) baja++;
      }
      return (firman, baja, solos);
    }

    test('a quien le parece normal no le duele; a quien no, baja la confianza, y puede no haber boda', () async {
      final (f0, b0, s0) = await cuenta(0, 60);
      expect((f0 > 52, b0 <= 8, s0), (true, true, 0));
      final (f1, b1, _) = await cuenta(1, 60);
      final (f2, b2, _) = await cuenta(2, 60);
      expect(b1, 60);
      expect(b2, 60);
      expect(f1, greaterThan(f2));
      expect(f2, inExclusiveRange(5, 40));
      // Con la confianza por los suelos, alguna se va.
      final (f3, _, s3) = await cuenta(2, 30);
      expect(f3, lessThan(f2));
      expect(s3, greaterThan(0));
    });

    test('si dice que no, no hay boda, y se puede volver a hablar', () async {
      final m = await con(2, 60);
      for (int n = 0; m.pedirSeparacionDeBienes().firma && n < 50; n++) {
        m.vida.confianza = 60;
      }
      expect(m.vida.estado, EstadoSentimental.pareja);
      expect(m.vida.meses, 0);
      expect(m.vida.regimen, Regimen.gananciales);
      expect(m.vida.confianza, lessThan(60));
    });
  });

  test('si dejó el trabajo por la casa, el juez se lo reconoce, con tope', () async {
    final m = await _casa(edades: const []);
    m.casarse(Regimen.separacion);
    m.vida.enCasaDesde = m.year * 12 + m.month - 1 - 10;
    expect(m.loDeLaCasa, 7000);
    m.vuelveATrabajar();
    m.year += 3;
    expect(m.loDeLaCasa, 7000, reason: 'con su sueldo ya no sube');
    m.vida.enCasaDesde = 1;
    expect(m.loDeLaCasa, lessThanOrEqualTo(m.patrimonioNeto ~/ 4 + 100));
    m.vida
      ..enCasaDesde = 0
      ..porLaCasa = 7000;
    final int antes = m.money;
    expect(m.separarse(), contains('El juez le reconoce'));
    expect(m.money, antes - 7000);
  });

  test('sin confianza, con abogados; con ella, en una tarde', () async {
    for (final (int cf, String dice, bool cuesta) in [(20, 'abogados', true), (90, 'una tarde', false)]) {
      final m = await _casa(edades: const []);
      m.casarse(Regimen.separacion);
      m.vida.confianza = cf;
      final int antes = m.money;
      expect(m.separarse(), contains(dice));
      expect(m.money < antes, cuesta);
    }
  });

  test('el segundo hijo se decide: montar la cuna o darla', () async {
    for (final bool si in const [true, false]) {
      final m = await _casa();
      m.casarse(Regimen.gananciales);
      m.vida.meses = 30;
      final e = m.siguienteEtapaDeLaVida()!;
      expect(e.title, 'La cuna, en el trastero');
      final String dice = (si ? e.onOptionA : e.onOptionB)(m);
      expect(m.vida.bebeEnCamino, si ? 9 : 0);
      expect(dice.contains('nueve meses'), si);
      expect(m.vida.meses, 0);
    }
  });

  test('la confianza y lo de la casa se guardan', () {
    final v = Vida.fromJson(Vida(estado: EstadoSentimental.casado, pareja: 'Laura', confianza: 31, enCasaDesde: 24000, porLaCasa: 1400).toJson());
    expect((v.confianza, v.enCasaDesde, v.porLaCasa), (31, 24000, 1400));
    expect(Vida.fromJson({'e': 3, 'p': 'Laura'}).confianza, kConfianzaDeSiempre);
    expect(confianzaDelMes(tension: 80, confianza: 60, mes: 2), lessThan(0));
    expect(tensionPorConfianza(20), greaterThan(tensionPorConfianza(60)));
  });

  test('firmarla ya casados reparte lo de antes, no lo de después', () async {
    final m = await _casa(edades: const []);
    m.casarse(Regimen.gananciales);
    m.money += 40000;
    m.separarLosBienes();
    m.money += 500000;
    m.separarse();
    expect(m.money, 100000 + 40000 + 500000 - 20000);
  });

  test('si no llega el dinero se vende la casa y el resto va a plazos, sin deberle a nadie', () async {
    final m = await _casa(edades: const [], dinero: 1000);
    m.casarse(Regimen.gananciales);
    m.vida.alCasarse = -2000000;
    m.patrimonio.casa = 2;
    final String dice = m.separarse();
    expect(dice, contains('hay que vender'));
    expect(m.patrimonio.casa, 0);
    expect(m.money, greaterThanOrEqualTo(0));
    expect(m.consecuencias.pagos.any((p) => p.concepto == kPlazosDeDivorcio && p.alMes < 0), isTrue);
    expect(kCasas.length, greaterThan(2));
  });

  test('con hijos hay manutención aunque no estuvierais casados, y más con más hijos', () async {
    final Map<int, int> paga = {};
    for (int n = 1; n <= 3; n++) {
      final m = await _casa(edades: [for (int i = 0; i < n; i++) 5 + i]);
      final int gana = m.loQueGanasAlMes;
      expect(gana, 180000 ~/ 18);
      m.separarse();
      paga[n] = m.vida.manutencion;
      expect(m.vida.manutencion, closeTo(gana * kParteDeManutencion[n], 50));
      // Y te toca decidir con quién viven.
      expect(m.historias.abiertas.single.tipo, TipoDeHistoria.laCustodia);
    }
    expect(paga[1]! < paga[2]! && paga[2]! < paga[3]!, isTrue);
  });

  test('se paga cada mes, baja con la custodia compartida y se acaba a los dieciocho', () async {
    final m = await _casa(edades: const [16]);
    m.separarse();
    final int cuota = m.vida.manutencion, antes = m.money;
    m.mesDeLaManutencion();
    expect(m.money, antes - cuota);
    expect(m.cuentasDelAno[kConceptoManutencion], -cuota);
    expect(m.ponerCustodia([0], Custodia.compartida), closeTo(cuota / 2, 50));
    m.ponerCustodia([0], Custodia.conSuMadre);
    m.year += 2;
    final int luego = m.money;
    m.mesDeLaManutencion();
    expect(m.vida.manutencion, 0);
    expect(m.money, luego);
    expect(m.hijosFueraDeCasa, isEmpty);
  });

  test('en enero se revisa con lo que ganas, y si te hundes no hace falta esperar', () async {
    final m = await _casa();
    m.separarse();
    final int cuota = m.vida.manutencion;
    m
      ..year += 1
      ..month = 1
      ..cuentasAnoPasado = {'Bolsas': 900000}
      ..cuentasDelAno = {};
    m.mesDeLaManutencion();
    expect(m.vida.manutencion, greaterThan(cuota * 3));
    m
      ..month = 9
      ..cuentasAnoPasado = {'Bolsas': 6000}
      ..cuentasDelAno = {};
    m.mesDeLaManutencion();
    expect(m.vida.manutencion, kManutencionMinima);
  });

  test('la que venía de una partida de antes pasa a la de ahora', () async {
    final m = await _casa();
    m.acabarConTuPareja();
    m.pagarCadaMes('Pensión de tus hijos', -700, 20);
    m.mesDeLaManutencion();
    expect(m.consecuencias.pagos, isEmpty);
    expect(m.vida.manutencion, greaterThan(0));
  });

  test('el bebé que venía en camino nace igual, y cuenta', () async {
    final m = await _casa(edades: const []);
    m.vida.bebeEnCamino = 3;
    m.separarse();
    expect(m.vida.bebeEnCamino, 3);
  });
}
