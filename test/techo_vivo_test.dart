// El techo tarda en verse y se mueve con las primeras peleas, las grandes
// noches y cómo se trabaja cada año.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/consecuencias.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/techo_vivo.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vivir_del_deporte.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo', nickname: '', age: 23, weightClass: 'Lightweight (155 lbs)',
        striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
        power: 60, cardio: 60, chin: 60, discipline: 60,
        injuryProneness: 75, fightIq: 60, charisma: 60,
      )..potentialCap = 85,
    );

FightRecord _r(String result, [String method = 'Decision']) =>
    FightRecord(opponentName: 'X', result: result, method: method, round: 1, leagueName: '', ano: 1, mes: 1, media: 60);

void main() {
  test('no se sabe hasta juntar peleas y trabajo, y ganarlas lo sube', () {
    final m = _mgr()..trainingSessions = 300;
    m.formarElTecho();
    expect(m.techoConocido, isFalse);
    final (int a, int b) = m.techoEnRango!;
    expect(m.techoPorMeritos, inInclusiveRange(a, b));
    m.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r('W', 'KO')]);
    final int sale = m.techoPorMeritos;
    m.formarElTecho();
    expect(m.techoConocido, isTrue);
    expect(m.currentFighter.potentialCap, sale);
    expect(sale, greaterThan(86));
    expect(m.currentFighter.talent, greaterThan(kTalentoDeSalida));
    expect(m.techoEnRango, isNull);
  });

  test('estrenarse perdiendo lo deja corto', () {
    final m = _mgr()..trainingSessions = 100;
    m.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r('L', 'KO')]);
    m.formarElTecho();
    expect(m.currentFighter.potentialCap, lessThan(80));
    expect(m.currentFighter.talent, lessThan(kTalentoDeSalida));
  });

  test('se puede acabar muy alto y muy bajo', () {
    final bien = _mgr()..trainingSessions = 320;
    bien.currentFighter
      ..age = 19
      ..discipline = 95
      ..striking = 80
      ..grappling = 80
      ..submissions = 80
      ..takedownDefense = 80
      ..power = 80
      ..cardio = 80
      ..chin = 80
      ..fightIq = 80;
    bien.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r('W', 'KO')]);
    final mal = _mgr()..trainingSessions = 80;
    mal.currentFighter
      ..age = 30
      ..discipline = 45
      ..striking = 75;
    mal.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r(i < 2 ? 'W' : 'L')]);
    expect(bien.techoPorMeritos, greaterThanOrEqualTo(93));
    expect(mal.techoPorMeritos, lessThanOrEqualTo(72));
  });

  test('sin azar: con lo mismo sale lo mismo, y cada cosa cuenta', () {
    Manager uno({int edad = 23, int disciplina = 60, int sesiones = 100}) {
      final m = _mgr()..trainingSessions = sesiones;
      m.currentFighter
        ..age = edad
        ..discipline = disciplina;
      m.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r(i < 5 ? 'W' : 'L')]);
      return m..formarElTecho();
    }

    final int base = uno().currentFighter.potentialCap;
    expect(uno().currentFighter.potentialCap, base);
    expect(uno(disciplina: 90).currentFighter.potentialCap, greaterThan(base));
    expect(uno(edad: 31).currentFighter.potentialCap, lessThan(base));
    expect(uno(sesiones: 150).currentFighter.potentialCap, greaterThan(base));
  });

  test('viviendo de otro deporte se mira lo de ese deporte', () {
    int puntos(Manager m, String que) => m.cuentasDelTecho.firstWhere((c) => c.$1 == que).$2;
    Manager uno({required bool boxeando}) {
      final m = _mgr()..trainingSessions = 100;
      final f = m.currentFighter
        ..striking = 90
        ..grappling = 40
        ..submissions = 40
        ..takedownDefense = 40
        ..initSubSkills();
      for (final k in disciplina(Deporte.boxeo).cuenta.keys) {
        if (f.subSkills.containsKey(k)) f.subSkills[k] = 82;
      }
      if (boxeando) {
        m.universo
          ..principal = Deporte.boxeo
          ..principalDe = m.idDe(f);
        m.fichaDe(Deporte.boxeo).hecho = 90;
      }
      return m;
    }

    final jaula = uno(boxeando: false), boxeo = uno(boxeando: true);
    // En la jaula es un peleador de una sola arma; boxeando, está completo.
    expect(puntos(jaula, 'Un juego completo'), -1);
    expect(puntos(boxeo, 'Un juego completo'), 2);
    expect(boxeo.nivelEn(Deporte.boxeo), greaterThan(jaula.currentFighter.mediaGeneral.toDouble()));
    expect(puntos(boxeo, 'Tu nivel ahora'), greaterThan(puntos(jaula, 'Tu nivel ahora')));

    // Un cinturón ganado fuera de la jaula también es un cinturón.
    expect(puntos(boxeo, 'Torneos y cinturones'), 0);
    boxeo.apuntarCombate(
        Deporte.boxeo,
        CombateDeporte(cuando: boxeo.mesDeHoy, org: 'bx.consejo', cat: 0, rivalId: 1, rival: 'X', salio: Salio.gana, como: 'KO', asalto: 1, antes: true, titulo: true));
    expect(puntos(boxeo, 'Torneos y cinturones'), 1);
  });

  test('acabar antes en cualquier deporte acerca a romper el techo', () {
    final m = _mgr();
    m.currentFighter.age = 21;
    String? aviso;
    for (int i = 0; i < 8 && aviso == null; i++) {
      aviso = m.romperElTecho(quality: 1.3, finishRate: 1);
    }
    expect(aviso, isNotNull);
    expect(m.currentFighter.potentialCap, 87);
  });

  test('lo que hayan movido las decisiones por el camino se respeta', () {
    Manager uno(int mas) {
      final m = _mgr()..trainingSessions = 100;
      m.consecuencias.salida = kTechoDePartida;
      m.currentFighter.potentialCap = kTechoDePartida + mas;
      m.amateurHistory.addAll([for (int i = 0; i < 8; i++) _r(i < 4 ? 'W' : 'L')]);
      return m..formarElTecho();
    }

    expect(uno(3).currentFighter.potentialCap, uno(0).currentFighter.potentialCap + 3);
  });

  test('las grandes noches suben con tope al año', () {
    final m = _mgr();
    for (int i = 0; i < 6; i++) {
      m.granNoche(gano: true, titulo: true, rivalMedia: 80, tuMedia: 60, metodo: 'KO', asalto: 1, tresSeguidas: false);
    }
    expect(m.currentFighter.potentialCap, 85 + kTechoSubeAlAno);
  });

  test('un año de trabajo serio sube y uno sin entrenar baja', () {
    final m = _mgr()..trainingSessions = 10;
    m.mesDelTecho();
    m
      ..trainingSessions = 100
      ..year += 1
      ..mesDelTecho();
    expect(m.currentFighter.potentialCap, 86);
    m
      ..year += 1
      ..mesDelTecho();
    expect(m.currentFighter.potentialCap, 85);
  });

  test('se guarda, y una partida de antes que ya lo sabía lo sigue sabiendo', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr();
    m.consecuencias
      ..formacion = 2
      ..salida = 84
      ..rotura = 40;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!.consecuencias;
    expect((c.formacion, c.salida, c.rotura), (2, 84, 40));
  });
}
