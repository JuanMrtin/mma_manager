// La configuración de realismo: lo que cada sistema pregunta para saber cómo
// funcionar.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/opciones_partida.dart';
import 'package:mma_manager/realismo_config.dart';

ConfiguracionDeRealismo _vuelta(ConfiguracionDeRealismo c) =>
    ConfiguracionDeRealismo.fromJson(jsonDecode(jsonEncode(c.toJson())) as Map);

void main() {
  test('la equilibrada es el juego de siempre', () {
    final c = ConfiguracionDeRealismo();
    expect(c.perfil, Perfil.equilibrada);
    expect(c.factorDeFrecuencia, 1.0);
    for (final s in Sistema.values) {
      expect(c.modoDe(s), Modo.completo, reason: s.name);
    }
    expect(OpcionesDePartida().porDefecto, isTrue);
  });

  test('apagado, automático, simplificado y completo no son lo mismo', () {
    final c = ConfiguracionDeRealismo();
    Modo con(Ajuste a) => (c..poner(Sistema.economia, a)).modoDe(Sistema.economia);
    expect(con(const Ajuste(activo: false, gestion: Gestion.automatica)), Modo.apagado);
    expect(con(const Ajuste(gestion: Gestion.automatica)), Modo.automatico);
    expect(con(const Ajuste(profundidad: Profundidad.simple)), Modo.simplificado);
    expect(con(const Ajuste(gestion: Gestion.asistida)), Modo.completo);
  });

  test('tocar un perfil lo hace tuyo, y deshacerlo te lo devuelve', () {
    for (final p in Perfil.values.where((p) => p != Perfil.personalizada)) {
      final c = ConfiguracionDeRealismo(origen: p);
      expect(c.perfil, p);
      final Ajuste antes = c.ajuste(Sistema.prensa);
      c.poner(Sistema.prensa, antes.copia(activo: !antes.activo));
      expect(c.perfil, Perfil.personalizada, reason: p.name);
      c.poner(Sistema.prensa, antes);
      expect(c.perfil, p);
    }
  });

  test('ningún perfil empieza con una dependencia rota', () {
    for (final p in Perfil.values) {
      final c = ConfiguracionDeRealismo(origen: p);
      for (final s in Sistema.values) {
        expect(c.loQueArrastra(s, c.ajuste(s)), isEmpty, reason: '${p.name} ${s.name}');
      }
    }
  });

  test('lo que arrastra un cambio se sabe antes, y se aplica entero', () {
    final c = ConfiguracionDeRealismo();
    const apagado = Ajuste(activo: false);
    // Sin economía, los que la necesitan pasan a su versión sencilla.
    final arrastra = c.loQueArrastra(Sistema.economia, apagado);
    expect(arrastra.keys, containsAll([Sistema.promotoras, Sistema.patrimonio, Sistema.representantes]));
    // El que no tiene versión sencilla se apaga con él.
    for (final e in arrastra.entries) {
      expect(e.value.activo ? e.value.profundidad == Profundidad.simple : kOpciones[e.key]!.simple == null, isTrue, reason: e.key.name);
    }
    expect(arrastra[Sistema.inversiones]?.activo, isFalse);
    expect(c.activo(Sistema.economia), isTrue, reason: 'preguntar no cambia nada');
    c.cambiar(Sistema.economia, apagado, ano: 2027, mes: 3);
    expect(c.modoDe(Sistema.promotoras), Modo.simplificado);
    // Y volver a querer las promotoras a fondo pide encender la economía.
    expect(c.loQueArrastra(Sistema.promotoras, const Ajuste())[Sistema.economia]?.activo, isTrue);
    c.cambiar(Sistema.promotoras, const Ajuste(), ano: 2027, mes: 4);
    expect(c.activo(Sistema.economia), isTrue);
    expect(c.cambios.first.sistema, isNotNull);
    expect(c.cambios.any((x) => x.sistema == Sistema.economia && x.mes == 4), isTrue);
  });

  test('mil cambios al azar nunca dejan una dependencia rota', () {
    int n = 12345;
    int sig(int tope) => (n = (n * 1103515245 + 12345) & 0x7fffffff) ~/ 65536 % tope;
    final c = ConfiguracionDeRealismo();
    for (int i = 0; i < 1000; i++) {
      c.cambiar(
          Sistema.values[sig(Sistema.values.length)],
          Ajuste(activo: sig(2) == 0, profundidad: Profundidad.values[sig(2)], gestion: Gestion.values[sig(3)]),
          ano: 2027,
          mes: 1);
      for (final e in kDependencias.entries) {
        final a = c.ajuste(e.key);
        if (!a.activo || a.profundidad == Profundidad.simple) continue;
        for (final s in e.value) {
          expect(c.activo(s), isTrue, reason: '${e.key.name} sin ${s.name}');
        }
      }
    }
    expect(c.cambios.length, lessThanOrEqualTo(ConfiguracionDeRealismo.kCambiosGuardados));
  });

  test('se guarda y se recupera, y lo desconocido no rompe nada', () {
    final c = ConfiguracionDeRealismo(origen: Perfil.hiperrealista, nombre: 'Vida completa', creada: '2026-12-22', frecuencia: Frecuencia.alta)
      ..cambiar(Sistema.vida, const Ajuste(activo: false), ano: 2028, mes: 9);
    final d = _vuelta(c);
    expect((d.origen, d.nombre, d.creada, d.frecuencia), (c.origen, c.nombre, '2026-12-22', c.frecuencia));
    for (final s in Sistema.values) {
      expect(d.ajuste(s), c.ajuste(s));
    }
    // Con la vida se van los que viven de ella, y todo queda apuntado.
    expect({for (final x in d.cambios) x.sistema}, {Sistema.vida, Sistema.familia, Sistema.amistades, Sistema.agenda});
    final raro = ConfiguracionDeRealismo.fromJson({
      'origen': 'de otra versión', 'ajustes': {'vida': 7, 'inventado': [1]}, 'cambios': [3, null],
    });
    expect(raro.perfil, Perfil.equilibrada);
    expect(raro.cambios, isEmpty);
  });

  test('las opciones de siempre leen y escriben en la misma configuración', () {
    final vieja = OpcionesDePartida.fromJson(
        {'mercado': false, 'eventos': 'alto', 'tentaciones': false, 'lesiones': 'bajo', 'carreraLarga': true});
    expect(vieja.realismo.activo(Sistema.organizaciones), isFalse);
    expect(vieja.realismo.activo(Sistema.escandalos), isFalse);
    expect(vieja.factorEventos, 1.6);
    final nueva = OpcionesDePartida.fromJson(jsonDecode(jsonEncode(vieja.toJson())));
    expect((nueva.mercadoVivo, nueva.eventos, nueva.tentaciones, nueva.lesiones, nueva.carreraLarga),
        (false, Grado.alto, false, Grado.bajo, true));
  });

  test('ningún perfil toca la dificultad', () {
    for (final p in Perfil.values) {
      final o = OpcionesDePartida(realismo: ConfiguracionDeRealismo(origen: p));
      expect((o.factorLesiones, o.factorBolsas, o.anosDeGracia), (1.0, 1.0, 0), reason: p.name);
    }
  });
}
