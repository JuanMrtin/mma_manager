// Cinco mecánicas nuevas para cada oficio. Aviso del jugador: "añadamos más
// características y mecánicas, cinco nuevas para cada modo".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/entrenador_pro.dart';
import 'package:mma_manager/establo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/imagen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 70}) => Fighter(
      name: n, nickname: '', age: 30, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 75,
    )
      ..wins = 12
      ..losses = 2;

Manager _base({bool retirado = false}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = retirado
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'WOW')
    ..fightsLeftOnContract = 3
    ..money = 400000
    ..mercadoVivo = false;
  m.currentLeagueOffer = null;
  return m;
}

void main() {
  group('peleador: su imagen', () {
    test('canción, encuentros, apariciones, desconexión y antidopaje voluntario', () {
      final m = _base();
      expect(tironPorCancion(CancionDeEntrada.flamenco, carisma: 50, enCasa: true),
          greaterThan(tironPorCancion(CancionDeEntrada.flamenco, carisma: 50, enCasa: false)));
      expect(nerviosPorCancion(CancionDeEntrada.silencio), lessThan(1));
      final double nervios = m.nerviosDeTuNoche;
      m.ponerCancion(CancionDeEntrada.silencio);
      expect(m.nerviosDeTuNoche, lessThanOrEqualTo(nervios));

      final int seguidores = m.currentFighter.socialMediaFollowers;
      expect(m.encuentroConFans(), contains('seguidores'));
      expect(m.currentFighter.socialMediaFollowers, greaterThan(seguidores));
      expect(m.encuentroConFans(), contains('este mes'));
      final int dinero = m.money;
      expect(m.aparicionPagada(), contains('aparición'));
      expect(m.money, greaterThan(dinero));

      expect(m.desconectarDeRedes(true), contains('Sin pelea'));
      final int rep = m.bonusReputation;
      expect(m.apuntarseAlAntidopaje(), contains('Te apuntas'));
      expect(m.bonusReputation, rep + kReputacionPorApuntarse);
      expect(pagoPorAparicion(seguidores: 1000000, tiron: 90), greaterThan(pagoPorAparicion(seguidores: 1000, tiron: 10)));
    });
  });

  group('entrenador: vídeo y negocio', () {
    Manager entrenador() {
      final m = _base();
      m.retire('Se retira', voluntaria: true);
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
      m.entrenador!.victorias = 30;
      m.companeros
        ..clear()
        ..addAll([
          for (final f in m.mundo)
            if (f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) == 'WOW' && f.age <= 30) f.name,
        ].take(2));
      return m;
    }

    test('estudio del rival, pruebas, clases, cursos y entrenamiento abierto', () {
      final m = entrenador();
      final Fighter f = m.equipo.first;
      expect(m.estudiarRival(f.name), contains('Sin pelea'));
      m.agendaDelEstablo.add(PeleaDelEstablo(
          peleador: f.name, rival: m.mundo.firstWhere((x) => !m.esCompanero(x.name)).name, liga: 'WOW',
          ano: m.year, mes: m.month, semana: m.week + 5, bolsa: 1000));
      expect(m.estudiarRival(f.name), contains('vídeo'));
      expect(m.rivalesEstudiados, contains(f.name));

      expect(m.hacerPruebasDeAcceso(rng: Random(1)), anyOf(contains('chavales'), contains('Nadie')));
      expect(m.hacerPruebasDeAcceso(), contains('hace poco'));

      expect(m.hacerCurso(CursoDeEntrenador.cutman), contains('aprobado'));
      expect(m.esquinaDeLaPelea.healBonus, greaterThanOrEqualTo(m.entrenador!.esquina.healBonus + 6));
      expect(m.hacerCurso(CursoDeEntrenador.cutman), contains('Ya'));

      expect(m.entrenamientoAbierto(f.name), contains('Entrenamiento abierto'));
      expect(m.entrenamientoAbierto(f.name), contains('Ya'));

      m.cambiarClases(true);
      for (int i = 0; i < 16; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.cuentasDelAno['Clases del gimnasio'] ?? 0, greaterThan(0));
    });
  });

  group('agente: contactos y negocio', () {
    test('cena, agencia libre, community manager, exhibiciones y asesor fiscal', () {
      final m = _base(retirado: true);
      m.empezarComoManager();
      final a = m.segundaVida!.agencia!;
      final Fighter f = m.mundo.firstWhere((x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 1 && x.rank <= 5);
      a.representados[f.name] = Representado(desde: mesAbsoluto(m.year, m.month));

      expect(m.cenaConElMatchmaker('WOW'), contains('Cena'));
      expect(m.relacionCon('WOW'), kRelacionInicial + kRelacionPorCena);
      expect(m.cenaConElMatchmaker('WOW'), contains('hace poco'));

      final String libre = m.abrirAgenciaLibre(f.name, rng: Random(2));
      if (m.pujas.containsKey(f.name)) {
        final int dinero = m.money;
        expect(m.aceptarPuja(f.name, 0), contains('ficha'));
        expect(ligaDeEtiqueta(f.leagueTag), isNot('WOW'));
        expect(m.money, greaterThan(dinero), reason: 'tu comisión de la prima');
      } else {
        expect(libre, contains('Nadie'));
      }

      f.socialMediaFollowers = 300000;
      expect(m.cambiarCommunity(f.name, true), contains('community'));
      m.cambiarAsesorFiscal(true);
      m.exhibiciones.add(Exhibicion(f.name, 20000, mesAbsoluto(m.year, m.month)));
      expect(m.aceptarExhibicion(m.exhibiciones.single), contains('grappling'));
      final int seguidores = f.socialMediaFollowers;
      m.pasarElMes();
      expect(f.socialMediaFollowers, greaterThan(seguidores));
      expect(a.resumenDelAno(m.year)['Asesor fiscal'] ?? 0, lessThan(0));
    });
  });

  group('promotor: más allá del cartel', () {
    test('patrocinador principal, gala, derechos, guerra y centro', () {
      final m = _base(retirado: true);
      m.empezarComoPromotor();
      final p = m.segundaVida!.promotora!..prestigio = 60;
      m.meterEnLaCaja(300000);
      m.buscarPatrocinadorPrincipal(true);
      expect(m.patrocinadorPrincipal, isTrue);
      expect(m.venderDerechosInternacionales(), contains('tele'));
      p.tele = ContratoDeTele('Canal deportivo nacional', 15000, 8, 99999);
      expect(m.venderDerechosInternacionales(), contains('vendidos'));
      expect(m.construirCentro(), contains('Abre'));
      expect(m.celebrarGalaAnual(), m.month == 12 ? contains('Gala') : contains('diciembre'));
      m.rivalDelMes = 'XYZ';
      expect(m.contraprogramar(), contains('noche'));
      final int caja = p.caja;
      m.pasarElMes();
      expect(p.caja, lessThan(caja), reason: 'el centro se mantiene');
    });
  });

  test('todo se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _base();
    m
      ..ponerCancion(CancionDeEntrada.flamenco)
      ..antidopajeVoluntario = true
      ..clasesAbiertas = true
      ..cursos = {CursoDeEntrenador.nutricion}
      ..asesorFiscal = true
      ..centroDeAltoRendimiento = true
      ..derechosHasta = 999;
    m.pujas['X'] = [const PujaPorCliente('UFA', 5000)];
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.cancionDeEntrada, CancionDeEntrada.flamenco);
    expect(c.antidopajeVoluntario, isTrue);
    expect(c.clasesAbiertas, isTrue);
    expect(c.cursos, {CursoDeEntrenador.nutricion});
    expect(c.asesorFiscal, isTrue);
    expect(c.centroDeAltoRendimiento, isTrue);
    expect(c.derechosHasta, 999);
    expect(c.pujas['X']!.single.prima, 5000);
  });
}
