// Las transiciones esperan a que la pantalla nueva esté pintada, y siempre
// acaban donde tienen que acabar (lib/theme/sin_tiron.dart).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/creadores.dart';
import 'package:mma_manager/theme/sin_tiron.dart';

void main() {
  testWidgets('el primer fotograma, por largo que sea, no se come la animación', (t) async {
    final c = AnimationController(vsync: t, duration: const Duration(milliseconds: 300));
    addTearDown(c.dispose);
    late Animation<double> a;
    final vistos = <double>[];
    c.forward();
    await t.pumpWidget(SinTiron(
      entra: c,
      builder: (_, entra, _) {
        a = entra;
        return AnimatedBuilder(animation: entra, builder: (_, _) {
          vistos.add(entra.value);
          return const SizedBox();
        });
      },
    ));
    expect(a.value, 0);
    // El fotograma siguiente llega 120 ms después: construir costó eso.
    await t.pump(const Duration(milliseconds: 120));
    expect(a.value, 0, reason: 'sale desde el principio, no por la mitad');
    await t.pump(const Duration(milliseconds: 90));
    expect(a.value, closeTo(0.5, 0.05));
    await t.pump(const Duration(milliseconds: 200));
    expect(a.value, 1);
    // Y al volver, igual.
    c.reverse();
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(a.value, 1);
    await t.pump(const Duration(milliseconds: 100));
    expect(a.value, closeTo(0.5, 0.05));
    await t.pump(const Duration(milliseconds: 200));
    expect(a.value, 0);
    expect(vistos.every((x) => x >= 0 && x <= 1), isTrue);
  });

  testWidgets('dar la vuelta a mitad no da saltos, y un salto de golpe acaba', (t) async {
    final c = AnimationController(vsync: t, duration: const Duration(milliseconds: 300));
    addTearDown(c.dispose);
    final a = AnimacionSinTiron(c);
    addTearDown(a.soltar);
    await t.pumpWidget(AnimatedBuilder(animation: a, builder: (_, _) => SizedBox(width: a.value)));
    c.forward();
    await t.pump();
    await t.pump(const Duration(milliseconds: 16));
    await t.pump(const Duration(milliseconds: 140));
    final double antes = a.value;
    expect(antes, inInclusiveRange(0.4, 0.6));
    c.reverse();
    await t.pump();
    expect(a.value, closeTo(antes, 0.001));
    await t.pump(const Duration(milliseconds: 16));
    expect(a.value, closeTo(antes, 0.12));
    await t.pumpAndSettle();
    expect(a.value, 0);
    c.forward();
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(a.value, 1);
  });

  testWidgets('se guarda al acabar de cerrar, una vez, y nunca se pierde', (t) async {
    int veces = 0;
    final k = GlobalKey<_PantallaState>();
    await t.pumpWidget(_Pantalla(key: k));
    k.currentState!
      ..guardarAlAcabarDeCerrar(() => veces++)
      ..guardarAlAcabarDeCerrar(() => veces++);
    await t.pump(const Duration(milliseconds: 300));
    expect(veces, 0, reason: 'la animación sigue');
    await t.pump(const Duration(milliseconds: 200));
    expect(veces, 1);
    // Se va la pantalla con algo por guardar: al momento.
    k.currentState!.guardarAlAcabarDeCerrar(() => veces++);
    await t.pumpWidget(const SizedBox());
    expect(veces, 2);
  });

  test('cada cuenta sigue llevando a su creador', () {
    for (final c in kCreadores) {
      expect(creadorDeCuenta('', c.handleX.toUpperCase())?.id, c.id);
      expect(creadorDeCuenta(c.nombreX, '@nadie')?.nombreX, c.nombreX);
    }
    expect(creadorDeCuenta('Nadie', '@nadie'), isNull);
  });
}

class _Pantalla extends StatefulWidget {
  const _Pantalla({super.key});
  @override
  State<_Pantalla> createState() => _PantallaState();
}

class _PantallaState extends State<_Pantalla> with GuardaAlCerrar {
  @override
  Widget build(BuildContext context) => const SizedBox();
}
