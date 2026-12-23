// Las decisiones de lib/historias_con_nombre.dart, en lo que no recorre
// historias_de_la_carrera_test: la carta del último día, que cada carrera trae
// las suyas y que quien cuelga los guantes se va de verdad.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/historias.dart';
import 'package:mma_manager/historias_escenas.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/tu_gente.dart';

import 'apoyo/decisiones.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('La carta sin leer se abre sola el día que lo dejas, y una vez', () async {
    sembrarAzar(5);
    final m = await abrir();
    m.dejarHuella('carta');
    m.consecuencias
      ..huellas['carta'] = (m.mesDeHoy - 90, 0)
      ..deQue['carta'] = 'campeon';
    m.buzon.clear();
    m.retire('Lo dejas', voluntaria: true);
    expect(m.consecuencias.deQue['carta'], 'leida');
    expect(m.buzon.where((x) => x.texto.contains('hace 7 años')), hasLength(1));
    final int n = m.buzon.length;
    m.abrirLaCartaDelFinal();
    expect(m.buzon.length, n);
  });

  test('Cada carrera trae las suyas, siempre las mismas, y la carta sale en todas', () async {
    final m = await abrir();
    final l = TipoDeHistoria.values.where((t) => t.conNombre).toList();
    final Set<String> juegos = {};
    int salen = 0;
    for (int i = 0; i < 60; i++) {
      m.idDeCarrera = 'carrera$i';
      final mias = [for (final t in l) if (m.esDeEstaCarrera(t)) t];
      expect([for (final t in l) if (m.esDeEstaCarrera(t)) t], mias);
      expect(mias, containsAll([TipoDeHistoria.laCarta, TipoDeHistoria.laCartaAbierta]));
      juegos.add(mias.join());
      salen += mias.length - 2;
    }
    expect(juegos.length, greaterThan(15));
    expect(salen / 60 / (l.length - 2), inInclusiveRange(0.4, 0.75));
    expect(m.esDeEstaCarrera(TipoDeHistoria.primerKo), isTrue);
  });

  test('Quien cuelga los guantes se va del mundo, del gimnasio y del ranking', () async {
    sembrarAzar(6);
    final m = await abrir();
    final f = m.mundo.firstWhere((x) => x.weightClass == m.currentFighter.weightClass && x.leagueTag == rivalDe(m).leagueTag && x.rank == 3 && x.name != m.currentFighter.name);
    final int id = m.idDe(f), eran = m.mundo.length;
    m.companeros.add(f.name);
    m.cuelgaLosGuantes(f);
    expect(m.delMundo(f.name), isNull);
    expect(m.companeros, isNot(contains(f.name)));
    expect(m.mundo.length, eran - 1);
    expect(m.leyendasRetiradas.first.nombre, f.name);
    // Se le sigue recordando, y su sitio lo ocupa el siguiente.
    expect(m.nombreDeId(id), f.name);
    expect(m.archivo.fichas[id]!.fin, greaterThan(0));
    final tercero = [for (final x in m.mundo) if (x.weightClass == f.weightClass && x.leagueTag == f.leagueTag && x.rank == 3) x];
    expect(tercero.length + (m.currentFighter.rank == 3 ? 1 : 0), 1);
  });
}
