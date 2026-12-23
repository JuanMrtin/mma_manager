// La agenda (lib/agenda.dart): lo que tiene fecha sale con la suya, en orden, y
// lo que ya pasó no sale.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agenda.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/economia.dart';
import 'package:mma_manager/tu_gente.dart';

import 'apoyo/decisiones.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Cuotas, contratos, bajas y vueltas salen con su fecha', () async {
    sembrarAzar(2);
    final m = await abrir();
    final int hoy = m.mesDeHoy;
    m.bolsillo.deudas
      ..clear()
      ..add(Deuda(Acreedor.banco, 5000, 1000, desde: hoy - 2));
    m.agentContract = AgentContract(agent: availableAgents.last, monthsRemaining: 5, monthsTotal: 12);
    m.injuredWeeks = 20;
    m.consecuencias
      ..pagos.add(PagoAlMes('Pensión', -800, 3))
      ..pausa = Pausa('Un rodaje', m.currentAbsWeek + 4)
      ..prometida = (rivalDe(m, 2).id, hoy + 6)
      ..vetado['ninguno'] = hoy - 3;
    final l = m.loQueTieneFecha;
    CosaDeLaAgenda uno(String t) => l.singleWhere((c) => c.titulo.startsWith(t), orElse: () => fail('Falta «$t» en ${[for (final c in l) c.titulo]}'));
    expect(uno('Cuota').cuando, hoy);
    expect(uno('Última cuota').cuando, hoy + 4);
    expect(uno('Acaba el contrato').cuando, hoy + 5);
    expect(uno('Último pago').cuando, hoy + 2);
    expect(uno('La pelea que está hablada').cuando, hoy + 6);
    // Veinte avances son cuarenta días.
    final baja = uno('Fin de la baja');
    expect((baja.cuando * 30 + baja.dia) - (hoy * 30 + m.week * 2), 40);
    expect(l.where((c) => c.titulo.contains('dejar entrar')), isEmpty);
    for (int i = 1; i < l.length; i++) {
      expect(l[i].cuando * 31 + l[i].dia, greaterThanOrEqualTo(l[i - 1].cuando * 31 + l[i - 1].dia));
    }
    for (final c in l) {
      expect(c.dia, inInclusiveRange(1, 30));
      expect(c.mes, inInclusiveRange(1, 12));
    }
  });
}
