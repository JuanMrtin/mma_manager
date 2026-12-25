// La práctica hace las mismas cuentas sociales que el servidor.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/esquina.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/online/red.dart';
import 'package:mma_manager/online/reglas_online.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late DateTime ahora;
  late ServicioPractica s;

  Future<VistaPelea> pelear(String id) async {
    VistaPelea v = await s.ver(id);
    for (int i = 0; !v.resuelta; i++) {
      expect(i, lessThan(3));
      await s.elegir(id, (tactica: Tactic.seekKnockout, consejo: ConsejoDeEsquina.presion));
      v = await s.ver(id);
    }
    return v;
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(3);
    ahora = DateTime(2026, 3, 2);
    s = ServicioPractica(reloj: () => ahora);
    await s.crear('Ana Ruiz', EstiloOnline.striker, List.filled(8, 60));
  });

  test('misiones, reto y repetición', () async {
    expect((await s.estado())!.misiones.length, 3);
    final String codigo = await s.miCodigo();
    await expectLater(s.retar(codigo), throwsA(isA<ErrorOnline>()));
    final EstadoOnline antes = (await s.estado())!;
    final String id = await s.retar('ABCDEF');
    final VistaPelea v = await pelear(id);
    expect(v.tipo, 'reto');
    expect((await s.estado())!.monedas, antes.monedas);
    final String r = await s.compartir(id);
    final VistaPelea rep = await s.repeticion(r);
    expect(rep.resuelta, isTrue);
    expect(rep.metodo, v.metodo);
  });

  test('personalizar solo con lo ganado', () async {
    await s.personalizar('La Roca', 'novato', 2, 1);
    expect((await s.estado())!.apodo, 'La Roca');
    await expectLater(s.personalizar('x', 'campeon', 0, 0), throwsA(isA<ErrorOnline>()));
    await expectLater(s.personalizar('x', 'novato', 7, 0), throwsA(isA<ErrorOnline>()));
  });

  test('gimnasio y guerra de principio a fin', () async {
    expect(await s.gimnasio(), isNull);
    await s.crearGimnasio('Lobos', 3);
    await s.declararGuerra(10);
    expect((await s.gimnasio())!.guerra!.buscando, isTrue);
    ahora = ahora.add(const Duration(seconds: 5));
    Guerra g = (await s.gimnasio())!.guerra!;
    expect(g.enCurso, isTrue);
    expect(g.rivales.length, 10);
    expect(g.mios.length, 10);
    await pelear(await s.atacar(1));
    await expectLater(s.atacar(1), throwsA(isA<ErrorOnline>()));
    await pelear(await s.atacar(2));
    await expectLater(s.atacar(3), throwsA(isA<ErrorOnline>()));
    final int monedas = (await s.estado())!.monedas;
    ahora = ahora.add(const Duration(hours: 25));
    g = (await s.gimnasio())!.guerra!;
    expect(g.acabada, isTrue);
    expect(g.resultado, isNotNull);
    expect(g.suyas, greaterThan(0));
    expect((await s.estado())!.monedas, greaterThan(monedas));
    await s.declararGuerra(30);
    ahora = ahora.add(const Duration(seconds: 5));
    expect((await s.gimnasio())!.guerra!.rivales.length, 30);
  });

  test('unirse a un gimnasio y salir', () async {
    final List<FilaGimnasio> lista = await s.buscarGimnasios('cobra');
    await s.unirse(lista.single.id);
    expect((await s.gimnasio())!.miembros.length, lista.single.miembros + 1);
    await s.salirDelGimnasio();
    expect(await s.gimnasio(), isNull);
  });
}
