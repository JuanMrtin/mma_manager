import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/online/pelea_online.dart';
import 'package:mma_manager/online/reglas_online.dart';

const List<int> _base = [60, 60, 60, 60, 60, 60, 60, 60];
const FichaOnline _a = FichaOnline('A', EstiloOnline.striker, _base);
const FichaOnline _b = FichaOnline('B', EstiloOnline.bjj, _base);

String _huella(ResultadoOnline r) => [
      r.ganador,
      r.metodo,
      r.asalto,
      for (final f in r.fotogramas)
        '${f.cabeza.map((v) => v.round())}${f.aire.map((v) => v.round())}${f.golpes}${f.posicion.index}',
    ].join('|');

void main() {
  test('todos los estilos suman lo mismo', () {
    for (final e in EstiloOnline.values) {
      expect(e.ajustes.length, kAtributosOnline.length);
      expect(e.ajustes.fold(0, (s, v) => s + v), 5, reason: e.name);
    }
  });

  test('el reparto de salida', () {
    expect(repartoValido(_base), isTrue);
    expect(repartoValido([61, 60, 60, 60, 60, 60, 60, 60]), isFalse);
    expect(repartoValido([90, 30, 60, 60, 60, 60, 60, 60]), isFalse);
    expect(repartoValido([480]), isFalse);
  });

  test('las mejoras solo cuentan hasta el tope de la división', () {
    final List<int> diez = List.filled(10, 0);
    expect(atributosEfectivos(_base, diez, 1).first, 64);
    expect(atributosEfectivos(_base, diez, 3).first, 70);
    expect(costeDeLaMejora(0), 100);
    expect([for (int i = 0; i < 24; i++) costeDeLaMejora(i)].fold(0, (s, v) => s + v), 7920);
  });

  test('con los mismos datos sale la misma pelea', () {
    for (int s = 0; s < 40; s++) {
      expect(_huella(pelearOnline(_a, _b, semilla: s)), _huella(pelearOnline(_a, _b, semilla: s)));
    }
  });

  test('lo elegido después no cambia los asaltos ya vistos', () {
    const Eleccion ko = (tactica: Tactic.seekKnockout, consejo: ConsejoDeEsquina.presion);
    for (int s = 0; s < 40; s++) {
      final ResultadoOnline uno = pelearOnline(_a, _b, semilla: s, hastaAsalto: 1);
      final ResultadoOnline tres = pelearOnline(_a, _b,
          semilla: s, ladoA: const LadoOnline([null, ko, ko]));
      final int n = uno.fotogramas.length;
      expect(
          _huella(ResultadoOnline(tres.fotogramas.sublist(0, n), false, null, '', 0)),
          _huella(ResultadoOnline(uno.fotogramas, false, null, '', 0)));
    }
  });

  test('una pelea entera acaba y tiene resultado', () {
    for (int s = 0; s < 100; s++) {
      final ResultadoOnline r =
          pelearOnline(_a, _b, semilla: s, ladoB: const LadoOnline([], 1));
      expect(r.terminada, isTrue);
      expect(r.ganador, isNotNull);
      expect(r.fotogramas.length, lessThanOrEqualTo(15));
    }
  });
}
