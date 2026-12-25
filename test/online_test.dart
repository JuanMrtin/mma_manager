import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/online/guion_pelea.dart';
import 'package:mma_manager/online/pelea_online.dart';
import 'package:mma_manager/online/reglas_online.dart';

const List<int> _base = [60, 60, 60, 60, 60, 60, 60, 60];
const FichaOnline _a = FichaOnline('A', EstiloOnline.striker, _base);
const FichaOnline _b = FichaOnline('B', EstiloOnline.bjj, _base);

String _huella(ResultadoOnline r) => [
      r.ganador,
      r.metodo,
      r.asalto,
      for (final f in r.fotogramas) '${f.despues}${f.golpes}${f.zonas}${f.posicion.index}',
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
    // Cada marca del camino desbloquea una mejora.
    expect(mejorasAbiertas(1, 0), 1);
    expect(mejorasAbiertas(2, 0), mejorasAbiertas(1, kMarcas));
    expect(marcaDe(1, 199), 0);
    expect(marcaDe(1, 200), 1);
    expect(marcaDe(1, 800), kMarcas);
    expect(costeDeLaMejora(0), 400);
    expect([for (int i = 0; i < 24; i++) costeDeLaMejora(i)].fold(0, (s, v) => s + v), 42720);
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

  List<Suceso> guion(int s, {int hasta = 3}) => guionDe(
      pelearOnline(_a, _b,
          semilla: s,
          ladoA: const LadoOnline([], 1),
          ladoB: const LadoOnline([], 1),
          hastaAsalto: hasta),
      _a,
      _b,
      s);

  test('en el guion las acciones no se pisan y caben en el asalto', () {
    for (int s = 0; s < 300; s++) {
      int asalto = 0, libre = 0;
      for (final Suceso x in guion(s)) {
        if (x.asalto != asalto) {
          asalto = x.asalto;
          libre = 0;
        }
        expect(x.ms >= libre, isTrue, reason: 'semilla $s');
        expect(x.ms <= kMsPorAsalto + 3000, isTrue, reason: 'semilla $s');
        libre = x.fin;
      }
    }
  });

  test('el final es lo último y lo da quien gana', () {
    for (int s = 0; s < 300; s++) {
      final ResultadoOnline r = pelearOnline(_a, _b,
          semilla: s, ladoA: const LadoOnline([], 1), ladoB: const LadoOnline([], 1));
      final List<Suceso> g = guion(s);
      final int finales = g.where((x) => x.accion == Accion.finDeLaPelea).length;
      expect(finales, r.metodo.startsWith('DEC') ? 0 : 1, reason: 'semilla $s ${r.metodo}');
      if (finales == 1) expect(g.last.accion, Accion.finDeLaPelea);
      if (r.metodo == 'KO') {
        expect(g[g.length - 2].quien, r.ganador == 'a' ? 0 : 1, reason: 'semilla $s');
      }
    }
  });

  test('el guion de un asalto no cambia y viaja entero', () {
    for (int s = 0; s < 100; s++) {
      final List<Suceso> uno = guion(s, hasta: 1), tres = guion(s);
      final String t = uno.map((x) => x.aLista()).toString();
      expect(tres.take(uno.length).map((x) => x.aLista()).toString(), t, reason: 'semilla $s');
      expect(uno.map((x) => Suceso.deLista(x.aLista()).aLista()).toString(), t);
    }
  });

  test('las barras no suben dentro de un asalto', () {
    for (int s = 0; s < 60; s++) {
      final ResultadoOnline r = pelearOnline(_a, _b, semilla: s);
      final List<Suceso> g = guionDe(r, _a, _b, s);
      double antes = 101;
      for (int ms = 0; ms <= kMsPorAsalto; ms += 250) {
        final Barras b = barrasEn(r, g, 1, ms, 0);
        expect(b.cabeza <= antes + 0.001, isTrue, reason: 'semilla $s ms $ms');
        antes = b.cabeza;
      }
    }
  });

  test('el reloj de la jaula', () {
    expect(relojDeCombate(0), '5:00');
    expect(relojDeCombate(12000), '4:00');
    expect(relojDeCombate(60000), '0:00');
  });
}
