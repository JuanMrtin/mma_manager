// Una cuenta con de todo para las pruebas de Mi perfil: carreras, logros,
// racha, amigos y nombres largos.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/cuenta.dart';

/// Una cuenta con de todo: carreras, logros, racha, amigos y ventajas.
Future<EstadoDeCuenta> cuentaLlena(WidgetTester t) async {
  Cuenta.olvidar();
  final EstadoDeCuenta e = (await t.runAsync(Cuenta.cargar))!;
  e.ponerAlias('Maximiliano Fernán');
  for (int i = 0; i < 6; i++) {
    e.anotar(FotoDeCarrera(
      id: 'c$i',
      nombre: 'Maximiliano Fernández de la Vega $i',
      peleador: true,
      victorias: 28 + i,
      derrotas: 3,
      kos: 15,
      subs: 6,
      cinturones: 2,
      defensas: 4,
      legado: 420 + i * 30,
      meses: 140,
      retirada: i < 4,
      dineroGanado: 4500000,
      ligasConCinturon: {'UFA', 'LFA'},
      enLaUfa: true,
      logros: {'first_blood', 'first_ko', 'first_belt', 'trece_segundos'},
    ));
  }
  e.anotar(const FotoDeCarrera(id: 'ent', nombre: 'Míster', entrenador: true, victoriasEntrenador: 40, campeonesEntrenador: 2));
  for (int d = 1; d <= 9; d++) {
    e.marcarDia(20261200 + d);
  }
  final rng = Random(5);
  for (int i = 0; i < 4; i++) {
    final a = EstadoDeCuenta.nueva(20261209, rng)
      ..ponerAlias('Amigo con un nombre $i')
      ..invitadoPor = i.isEven ? e.codigo : '';
    a.anotar(FotoDeCarrera(id: 'a$i', nombre: 'Rival $i', peleador: true, victorias: 10 * i, derrotas: 2));
    e.anotarAmigo(a.perfilPublico(20261209), 20261209);
  }
  e.actualizar(Cuenta.hoy);
  return e;
}
