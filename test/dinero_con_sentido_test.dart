// En qué se gasta el dinero quien ya lo tiene (lib/cuerpo.dart y
// lib/campamento_de_elite.dart), y las bolsas de las promotoras pequeñas
// según lo que pagan las de verdad.
//
// Aviso del jugador: "al final, cuando ya tienes bolsas muy grandes, el dinero
// no sirve para nada y lo tienes ahí acumulando" y "algunas bolsas de algunas
// promotoras pequeñas pagan demasiado".
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/campamento_de_elite.dart';
import 'package:mma_manager/cuerpo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int edad = 30}) => Fighter(
      name: n, nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 70,
      injuryProneness: 75, fightIq: 80, charisma: 70,
    )
      ..wins = 18
      ..losses = 2;

Manager _mgr({String liga = 'UFA', int dinero = 5000000, int edad = 30}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _f('Yo', edad: edad))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 3
    ..currentContractPurse = l.basePurse
    ..money = dinero;
  m.currentLeagueOffer = null;
  return m;
}

/// Un mes entero de avances, sin eventos de por medio.
void _unMes(Manager m) {
  for (int i = 0; i < 15; i++) {
    m.advanceWeek();
    m.pendingEvent = null;
  }
}

/// Firma una pelea dentro de [avances] avances.
void _firmar(Manager m, Fighter rival, {int avances = 10, int bolsa = 400000}) {
  int w = m.week + avances, mo = m.month, y = m.year;
  while (w > 15) {
    w -= 15;
    mo++;
    if (mo > 12) {
      mo = 1;
      y++;
    }
  }
  m.scheduledFight = ScheduledFight(rival, w, mo, y, bolsa);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('las bolsas', () {
    int bolsa(String s) => availableLeagues.firstWhere((l) => l.acronym == s).basePurse;

    test('las pequeñas pagan lo que pagan las de verdad', () {
      // Un debutante en una regional de Brasil o de Japón cobra poco más de
      // mil dólares; en la LFA o la Brave, unos miles; en la Cage Warriors o
      // la Oktagon, de cinco a diez.
      expect(bolsa('SLV'), lessThanOrEqualTo(1200));
      expect(bolsa('SHO'), lessThanOrEqualTo(1600));
      expect(bolsa('LGA'), inInclusiveRange(3000, 6000));
      expect(bolsa('BCF'), inInclusiveRange(3000, 6000));
      expect(bolsa('CWL'), inInclusiveRange(5000, 9000));
      expect(bolsa('OKT'), inInclusiveRange(5000, 9000));
    });

    test('la élite no cambia y sigue muy por encima', () {
      expect(bolsa('UFA'), 50000);
      expect(bolsa('PFC'), 40000);
      for (final l in availableLeagues.where((l) => l.prestige < 75 && l.basePurse > 0)) {
        expect(l.basePurse, lessThan(bolsa('ACL')), reason: l.acronym);
      }
    });
  });

  group('el servicio médico', () {
    test('se paga cada mes y rinde con la continuidad', () {
      final m = _mgr();
      expect(m.contratarServicio(ServicioMedico.altoRendimiento), contains('al mes'));
      expect(m.rendimientoDelServicio, 0);
      _unMes(m);
      expect(m.cuentasDelAno['Servicio médico'], -costeDelServicio(ServicioMedico.altoRendimiento));
      expect(m.mesesConElServicio, 1);
      for (int i = 0; i < kMesesParaConocerte; i++) {
        _unMes(m);
      }
      expect(m.rendimientoDelServicio, 1.0);
      expect(m.frenoDelDecliveActual, frenoDelDeclive(ServicioMedico.altoRendimiento));
    });

    test('cambiar de servicio pierde la mitad de lo construido', () {
      final m = _mgr();
      m.contratarServicio(ServicioMedico.equipoMedico);
      m.mesesConElServicio = 6;
      m.contratarServicio(ServicioMedico.altoRendimiento);
      expect(m.mesesConElServicio, 3);
      m.contratarServicio(ServicioMedico.ninguno);
      expect(m.mesesConElServicio, 0);
    });

    test('sin dinero para pagarlo, se va', () {
      // Con el azar suelto, algún mes entraba dinero suficiente para pagarlo.
      sembrarAzar(3);
      addTearDown(() => sembrarAzar(null));
      final m = _mgr(dinero: -4000);
      m.servicioMedico = ServicioMedico.equipoMedico;
      m.mesesConElServicio = 4;
      _unMes(m);
      expect(m.servicioMedico, ServicioMedico.ninguno);
      expect(m.mesesConElServicio, 0);
    });

    test('frena el declive de la edad', () {
      int cardioTras(ServicioMedico s) {
        final m = _mgr(edad: 37);
        m.servicioMedico = s;
        m.mesesConElServicio = 12;
        final int antes = m.currentFighter.maxCardio;
        for (int i = 0; i < 10; i++) {
          m.debugDeclinarConLosAnos();
        }
        return antes - m.currentFighter.maxCardio;
      }

      final int sin = cardioTras(ServicioMedico.ninguno);
      final int con = cardioTras(ServicioMedico.altoRendimiento);
      expect(sin, greaterThan(0));
      expect(con, lessThan(sin));
      expect(con, closeTo(sin * 0.55, 2), reason: 'frena el 45%');
    });

    test('amortigua lo que deja un nocaut', () {
      int barbillaTras(ServicioMedico s) {
        final m = _mgr();
        m.servicioMedico = s;
        m.mesesConElServicio = 12;
        final int antes = m.currentFighter.maxChin;
        m.debugSecuelas('KO');
        return antes - m.currentFighter.maxChin;
      }

      expect(barbillaTras(ServicioMedico.ninguno), 5);
      expect(barbillaTras(ServicioMedico.altoRendimiento), 3);
    });
  });

  group('los tratamientos', () {
    test('cuestan cada vez más y tienen tope', () {
      final m = _mgr(dinero: 10000000);
      m.currentFighter.maxChin = 80; // la barbilla de alguien que ya ha recibido
      final int primero = m.precioDe(Tratamiento.cuello);
      final int antes = m.currentFighter.maxChin;
      m.hacerTratamiento(Tratamiento.cuello);
      expect(m.currentFighter.maxChin, antes + 3);
      expect(m.precioDe(Tratamiento.cuello), greaterThan(primero));
      expect(m.injuredWeeks, bajaDelTratamiento(Tratamiento.cuello));
      m.injuredWeeks = 0;
      m.hacerTratamiento(Tratamiento.cuello);
      m.injuredWeeks = 0;
      expect(m.tratamientoAgotado(Tratamiento.cuello), isTrue);
      expect(m.hacerTratamiento(Tratamiento.cuello), contains('no da más'));
      expect(m.currentFighter.maxChin, antes + 6);
    });

    test('no se hacen con una pelea firmada que no da tiempo', () {
      final m = _mgr();
      _firmar(m, _f('Rival'), avances: 4);
      expect(m.motivoParaNoTratamiento(Tratamiento.fisico), contains('no llegarías'));
      expect(m.motivoParaNoTratamiento(Tratamiento.imagen), isNull, reason: 'sin baja, se puede');
    });
  });

  group('el campamento', () {
    test('sale de la bolsa de la pelea y solo se sube', () {
      final m = _mgr();
      _firmar(m, _f('Rival'), avances: 10, bolsa: 400000);
      final int dinero = m.money;
      expect(m.costeDeSubirCampamento(NivelDeCampamento.elite), 80000);
      m.elegirCampamento(NivelDeCampamento.elite);
      expect(m.money, dinero - 80000);
      expect(m.costeDeSubirCampamento(NivelDeCampamento.total), 140000 - 80000);
      expect(m.elegirCampamento(NivelDeCampamento.profesional), contains('solo se puede subir'));
      expect(m.money, dinero - 80000);
    });

    test('abajo es poco dinero, pero no gratis', () {
      expect(costeDelNivel(NivelDeCampamento.profesional, 800), minimoDelNivel(NivelDeCampamento.profesional));
      expect(costeDelNivel(NivelDeCampamento.casa, 800), 0);
    });

    test('rinde con los días de trabajo y mejora la forma de la noche', () {
      final m = _mgr();
      _firmar(m, _f('Rival'), avances: 10, bolsa: 400000);
      final double sin = m.castigoFormaJugador;
      m.elegirCampamento(NivelDeCampamento.total);
      expect(m.castigoFormaJugador, sin, reason: 'recién pagado aún no ha empezado');
      for (int i = 0; i < kAvancesParaElCampamento; i++) {
        m.advanceWeek();
        m.pendingEvent = null;
      }
      expect(m.scheduledFight!.avancesConCampamento, kAvancesParaElCampamento);
      expect(m.castigoFormaJugador, lessThanOrEqualTo(sin - formaDelNivel(NivelDeCampamento.total) + 1e-9));
    });

    test('no se prepara para un pupilo ni en el K.O.T.S.', () {
      final m = _mgr();
      _firmar(m, _f('Rival'), avances: 10, bolsa: 400000);
      m.scheduledFight!.isKotsFight = true;
      expect(m.puedePrepararElCampamento, isFalse);
      expect(m.elegirCampamento(NivelDeCampamento.elite), isEmpty);
    });
  });

  test('todo se guarda', () async {
    final m = _mgr();
    m.contratarServicio(ServicioMedico.equipoMedico);
    m.mesesConElServicio = 4;
    m.declivePendiente = 0.6;
    m.hacerTratamiento(Tratamiento.imagen);
    _firmar(m, _f('Rival'), avances: 10, bolsa: 400000);
    m.elegirCampamento(NivelDeCampamento.elite);
    m.scheduledFight!.avancesConCampamento = 3;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.servicioMedico, ServicioMedico.equipoMedico);
    expect(c.mesesConElServicio, 4);
    expect(c.declivePendiente, closeTo(0.6, 1e-9));
    expect(c.vecesDe(Tratamiento.imagen), 1);
    expect(c.nivelDelCampamento, NivelDeCampamento.elite);
    expect(c.scheduledFight!.avancesConCampamento, 3);
  });
}
