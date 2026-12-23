// La vitrina (lib/vitrina.dart), las medidas (lib/legado.dart), los Eternos
// (lib/eternos.dart) y las épocas (lib/eras.dart), sin partida.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/eras.dart';
import 'package:mma_manager/eternos.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/legado.dart';
import 'package:mma_manager/vitrina.dart';

const String _p = 'Lightweight (155 lbs)';

void _gana(Vitrina v, {int desde = 24000, int hasta = 0, int defensas = 0, String org = 'UFA', FinDelReinado fin = FinDelReinado.sigue, String a = ''}) =>
    v.reinado(de: 7, org: org, peso: _p, nombre: 'Cinturón de $org', ambito: Ambito.mundial, desde: desde, hasta: hasta, defensas: defensas, fin: fin, aQuien: a);

Hecho _h(int id, TipoDeHecho t, int cuando, List<int> quien, {Map<String, Object> datos = const {}, String org = 'UFA'}) =>
    Hecho(id: id, tipo: t, cuando: cuando, quien: quien, org: org, peso: _p, datos: datos);

Meritos _m(Map<Criterio, int> v) => Meritos(v);

void main() {
  test('mirarla mil veces no crea otro cinturón, y perderlo no lo quita', () {
    final v = Vitrina();
    for (int i = 0; i < 5; i++) {
      _gana(v, defensas: i);
    }
    expect(v.todas.length, 1);
    expect(v.todas.single.defensas, 4);
    expect(v.todas.single.puesto, isTrue);
    _gana(v, hasta: 24030, defensas: 4, fin: FinDelReinado.perdido, a: 'Otro');
    _gana(v, hasta: 24040, fin: FinDelReinado.vacante);
    final p = v.todas.single;
    expect((p.puesto, p.reinados.single.hasta, p.reinados.single.fin, p.reinados.single.aQuien), (false, 24030, FinDelReinado.perdido, 'Otro'));
    // Recuperarlo es el mismo cinturón, otro reinado.
    _gana(v, desde: 24060);
    expect((v.todas.length, p.reinados.length, p.puesto), (1, 2, true));
    expect(p.mesesConEl(24072), 30 + 12);
  });

  test('ida y vuelta del guardado, con todo', () {
    final v = Vitrina();
    _gana(v, defensas: 2);
    v.todas.single
      ..donde = DondeEsta.enElMuseo
      ..hasta = 24100
      ..conQuien = 'UFA'
      ..reinados.single.como = const Noche(cuando: 24000, rival: 'Rival', id: 9, metodo: 'KO', asalto: 2, evento: 'UFA 300', lugar: 'Madrid, España');
    v.meter(Pieza(id: 'm|debut|7', tipo: TipoDePieza.recuerdo, nombre: 'Los guantes', de: 7, cuando: 23900, veces: [const Noche(rival: 'X', cuando: 23900)]));
    final w = Vitrina.fromJson(jsonDecode(jsonEncode(v.toJson())));
    expect(jsonEncode(w.toJson()), jsonEncode(v.toJson()));
    w.renombrar({'Rival': 'Nuevo', 'X': 'Y'});
    expect(w.pieza('m|debut|7')!.veces.single.rival, 'Y');
    expect(w.todas.first.reinados.single.como.rival, 'Nuevo');
    expect(Vitrina.fromJson(null).vacia, isTrue);
    expect(Vitrina.fromJson({'p': [3, null, ['x']]}).vacia, isTrue);
  });

  test('el orden y los filtros', () {
    final v = Vitrina();
    _gana(v, defensas: 1);
    v
      ..meter(Pieza(id: 'g', tipo: TipoDePieza.medalla, ambito: Ambito.nacional, nombre: 'Open', de: 7, cuando: 23000, disciplina: 'grappling'))
      ..meter(Pieza(id: 't', tipo: TipoDePieza.torneo, ambito: Ambito.torneo, nombre: 'GP', de: 7, cuando: 24500));
    expect([for (final p in v.enOrden(24600)) p.tipo], [TipoDePieza.cinturon, TipoDePieza.torneo, TipoDePieza.medalla]);
    expect(v.enOrden(24600, filtro: const FiltroDeVitrina(soloLoGrande: true)).length, 2);
    expect(v.enOrden(24600, filtro: const FiltroDeVitrina(disciplina: 'grappling')).single.id, 'g');
    expect(v.enOrden(24600, filtro: const FiltroDeVitrina(ano: 2030)).single.tipo, TipoDePieza.cinturon, reason: 'aún lo llevaba');
    expect(v.enOrden(24600, de: 8), isEmpty);
  });

  test('qué es cada cosa del palmarés', () {
    expect(queEsElPremio('Campeón de la temporada de la PFC').$2, Ambito.torneo);
    expect(queEsElPremio('Campeón de España').$2, Ambito.nacional);
    expect(queEsElPremio('Ganador de La Casa de la UFA').$1, TipoDePieza.torneo);
    expect(queEsElPremio('Victoria en el boxeo ante X').$3, 'boxeo');
    expect(queEsElPremio('Peleador del año').$1, TipoDePieza.premio);
  });

  test('lo ganado no baja al perder; más arriba cuesta más', () {
    final v = Vitrina();
    _gana(v, defensas: 3);
    FightRecord r(String x) => FightRecord(opponentName: 'A', result: x, method: 'KO', round: 1, leagueName: 'UFA', ano: 2030);
    final peleas = [for (int i = 0; i < 18; i++) r('W')];
    final double antes = loGanado(v.todas, peleas).puntos;
    _gana(v, hasta: 24040, defensas: 3);
    expect(loGanado(v.todas, [r('L'), r('L'), r('L'), ...peleas]).puntos, greaterThanOrEqualTo(antes));
    expect(enEscala(60) - enEscala(0), greaterThan(enEscala(120) - enEscala(60)));
    expect(enEscala(1e6), 99);
    for (final d in Dimension.values) {
      expect({for (final n in [0, 15, 40, 60, 80, 95]) Medida(d, n, const []).enPalabras}.length, 6);
    }
  });

  group('los Eternos', () {
    final grande = _m({Criterio.titulos: 78, Criterio.defensas: 74, Criterio.rivales: 66, Criterio.longevidad: 60, Criterio.publico: 60, Criterio.finales: 60, Criterio.casa: 70});
    final campeonDeUnDia = _m({Criterio.titulos: 40, Criterio.rivales: 18, Criterio.longevidad: 25, Criterio.publico: 25, Criterio.finales: 40, Criterio.casa: 30});

    test('el que lo ganó todo entra; el campeón de un día, casi nunca', () {
      int entran(Meritos x) {
        int n = 0;
        for (int s = 0; s < 60; s++) {
          final e = LosEternos(semilla: s)..muros['UFA'] = Muro('UFA', pesos: pesosDe('campeones'), espera: 1);
          e.proponer(Candidato(3, 'UFA', fin: 2030, meritos: x));
          expect(e.votacion(e.muros['UFA']!, 2030), isEmpty, reason: 'aún no ha pasado el tiempo');
          for (int a = 2031; a < 2045; a++) {
            e.votacion(e.muros['UFA']!, a);
          }
          e.laNoche();
          if (e.esta(3, 'UFA')) n++;
        }
        return n;
      }

      expect(entran(grande), 60);
      expect(entran(campeonDeUnDia), lessThan(8));
    });

    test('cada muro mira lo suyo: se puede estar en uno y no en otro', () {
      final estrella = _m({Criterio.titulos: 34, Criterio.publico: 95, Criterio.finales: 88, Criterio.rivales: 34, Criterio.casa: 60, Criterio.longevidad: 40});
      expect(notaPara(Muro('A', pesos: pesosDe('espectaculo')), estrella), greaterThan(notaPara(Muro('B', pesos: pesosDe('campeones')), estrella) + 12));
      for (final s in ['campeones', 'estrellas', 'espectaculo', 'cantera', 'deCasa', '']) {
        expect(pesosDe(s).values.reduce((a, b) => a + b), 100, reason: s);
      }
    });

    test('quien hizo campeones a otros entra sin haberlo sido', () {
      final maestro = _m({Criterio.ensenar: 86, Criterio.longevidad: 40});
      expect(notaPara(Muro(kMuroDelMma, pesos: pesosDe('')), maestro), greaterThan(50));
      expect(notaPara(Muro('UFA', pesos: pesosDe('campeones')), maestro), lessThan(35));
    });

    test('ni dos veces ni en silencio: sitios, espera, volver y cerrar', () {
      final m = Muro('UFA', pesos: pesosDe('campeones'), espera: 1, plazas: 2);
      final e = LosEternos(semilla: 4)..muros['UFA'] = m;
      for (int q = 1; q <= 4; q++) {
        e.proponer(Candidato(q, 'UFA', fin: 2030, meritos: grande));
        e.proponer(Candidato(q, 'UFA', fin: 2030, meritos: grande));
      }
      expect(e.candidatos.length, 4);
      expect(e.votacion(m, 2031).length, 2, reason: 'dos sitios al año');
      expect(e.votacion(m, 2031), isEmpty, reason: 'una votación al año');
      e.laNoche();
      final fuera = e.candidatos.first.quien;
      e.vuelveAPelear(fuera);
      expect(e.candidato(fuera, 'UFA'), isNull);
      e.proponer(Candidato(e.dentro.first.quien, 'UFA', fin: 2030, meritos: grande));
      expect(e.candidato(e.dentro.first.quien, 'UFA'), isNull);
      m.cerrado = 2033;
      expect(e.votacion(m, 2034), isEmpty);
      expect(e.deMuro('UFA').length, 2, reason: 'cierra la promotora, no el muro');
      expect(jsonEncode(LosEternos.fromJson(jsonDecode(jsonEncode(e.toJson()))).toJson()), jsonEncode(e.toJson()));
    });

    test('los que nadie vota dejan la lista', () {
      final m = Muro('UFA', pesos: pesosDe('campeones'), espera: 0);
      final e = LosEternos(semilla: 9)..muros['UFA'] = m..proponer(Candidato(5, 'UFA', fin: 2030, meritos: _m({Criterio.titulos: 5})));
      for (int a = 2031; a < 2036; a++) {
        e.votacion(m, a);
      }
      expect(e.candidatos, isEmpty);
    });
  });

  test('los reinados salen del archivo, y las épocas de ellos', () {
    int id = 0;
    final l = reinadosDelArchivo([
      _h(++id, TipoDeHecho.titulo, 24000, [1]),
      _h(++id, TipoDeHecho.titulo, 24040, [2, 1], datos: {'df': 6}),
      _h(++id, TipoDeHecho.titulo, 24046, [1, 2]),
      _h(++id, TipoDeHecho.titulo, 24052, [2, 1]),
      _h(++id, TipoDeHecho.tituloVacante, 24060, [2]),
      _h(++id, TipoDeHecho.titulo, 24062, [3]),
    ]);
    expect([for (final r in l) (r.quien, r.meses(24070))], [(1, 40), (2, 6), (1, 6), (2, 8), (3, 8)]);
    expect(l.first.defensas, 6);
    final e = erasDe(l, 24070);
    expect(e.first.tipo, TipoDeEra.dominio);
    expect(e.map((x) => x.tipo), contains(TipoDeEra.dosNombres));
    final ep = epocaDe(l, const [], 2000, 2005, grandes: {'UFA'}, hoy: 24070);
    expect(ep.nombres.first.$1, 1);
  });

  test('las escuelas no se muerden la cola', () {
    final z = Linajes();
    expect(z.unir(1, 2, 24000, donde: 'A', titulo: 'UFA'), isNotNull);
    z.unir(2, 3, 24100);
    expect(z.unir(3, 1, 24200), isNull, reason: 'nadie es maestro de su maestro');
    z.unir(1, 2, 24300, titulo: 'UFA');
    expect(z.lazos.length, 2);
    expect(z.haciaAbajo(1).length, 2);
    expect(z.haciaArriba(3).map((x) => x.maestro), [2, 1]);
    expect(jsonEncode(Linajes.fromJson(jsonDecode(jsonEncode(z.toJson()))).toJson()), jsonEncode(z.toJson()));
  });
}
