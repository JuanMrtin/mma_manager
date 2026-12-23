// Tus configuraciones de realismo, con el nombre que les pongas: están en el
// móvil, aparte de las partidas, y valen para cualquiera
// (test/realismo_pantalla_test.dart).
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'realismo_config.dart';

const String _clave = 'mma_realismo_v1';

/// Cuántas se pueden guardar.
const int kConfiguracionesGuardadas = 12;

/// Las que vienen hechas, para coger una y tocarla.
List<ConfiguracionDeRealismo> get kEjemplosDeRealismo {
  ConfiguracionDeRealismo una(String nombre, Set<Apartado> fuera, {Set<Apartado> solas = const {}, Frecuencia f = Frecuencia.normal}) {
    final c = ConfiguracionDeRealismo(nombre: nombre, frecuencia: f);
    for (final e in kOpciones.entries) {
      final OpcionDeRealismo o = e.value;
      if (fuera.contains(o.apartado)) {
        c.poner(e.key, o.apagado != null ? const Ajuste(activo: false) : const Ajuste(profundidad: Profundidad.simple));
      } else if (solas.contains(o.apartado)) {
        c.poner(e.key, o.solo != null ? const Ajuste(gestion: Gestion.automatica) : const Ajuste(profundidad: Profundidad.simple));
      }
    }
    c.cuadrar();
    return c;
  }

  return [
    una('Solo gestión deportiva', {Apartado.vida, Apartado.economia, Apartado.medios}, f: Frecuencia.baja),
    una('Vida completa', const {}, solas: {Apartado.carrera}, f: Frecuencia.alta),
    una('Economía y negocios', {Apartado.vida}, solas: {Apartado.relaciones, Apartado.historia}),
    una('Ver pasar el mundo', {Apartado.vida, Apartado.economia}, solas: {Apartado.carrera, Apartado.relaciones}, f: Frecuencia.muyBaja),
  ];
}

class RealismoGuardado {
  static Future<List<ConfiguracionDeRealismo>> leer() async {
    final p = await SharedPreferences.getInstance();
    try {
      final Object? l = jsonDecode(p.getString(_clave) ?? '[]');
      return l is List ? [for (final x in l) if (x is Map) ConfiguracionDeRealismo.fromJson(x)].where((c) => c.nombre.isNotEmpty).toList() : [];
    } on FormatException {
      return [];
    }
  }

  static Future<void> _escribir(List<ConfiguracionDeRealismo> l) async =>
      (await SharedPreferences.getInstance()).setString(_clave, jsonEncode([for (final c in l) c.toJson()]));

  /// Guarda [c] como [nombre]. Con uno que ya estaba, lo cambia.
  static Future<List<ConfiguracionDeRealismo>> guardar(ConfiguracionDeRealismo c, String nombre) async {
    final String n = nombre.trim();
    final l = await leer();
    if (n.isEmpty) return l;
    final suya = c.copia()
      ..nombre = n
      ..cambios.clear();
    l
      ..removeWhere((x) => x.nombre.toLowerCase() == n.toLowerCase())
      ..insert(0, suya);
    if (l.length > kConfiguracionesGuardadas) l.removeRange(kConfiguracionesGuardadas, l.length);
    await _escribir(l);
    return l;
  }

  static Future<List<ConfiguracionDeRealismo>> borrar(String nombre) async {
    final l = await leer()
      ..removeWhere((x) => x.nombre == nombre);
    await _escribir(l);
    return l;
  }
}
