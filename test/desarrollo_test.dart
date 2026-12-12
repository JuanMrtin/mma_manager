// El centro de desarrollo (lib/desarrollo.dart): las fotos de cada mes, lo que
// se cuenta con ellas, que se guarden y la etapa de la carrera.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/desarrollo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

Fighter _f(String nombre, {int resistencia = 70}) => Fighter(
      name: nombre, nickname: '', age: 25,
      weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 68, takedownDefense: 70,
      power: 69, cardio: 71, chin: 70, discipline: 70,
      injuryProneness: resistencia, fightIq: 70, charisma: 65,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('una foto por mes y peleador, con tope', () {
    final List<FotoDelMes> fotos = [];
    final Fighter yo = _f('Yo');
    apuntarFoto(fotos, yo, ano: 2026, mes: 3);
    yo.striking = 74;
    apuntarFoto(fotos, yo, ano: 2026, mes: 3);
    expect(fotos, hasLength(1), reason: 'el mismo mes se cambia, no se repite');
    expect(fotos.single.valores['striking'], 74);
    apuntarFoto(fotos, _f('Otro'), ano: 2026, mes: 3);
    expect(fotosDe(fotos, yo), hasLength(1), reason: 'cada peleador tiene sus fotos');
    for (int i = 0; i < kFotosQueSeGuardan + 10; i++) {
      apuntarFoto(fotos, yo, ano: 2027 + i ~/ 12, mes: 1 + i % 12);
    }
    expect(fotos.length, kFotosQueSeGuardan);
  });

  test('lo que ha cambiado desde hace un mes y desde hace un año', () {
    final List<FotoDelMes> fotos = [];
    final Fighter yo = _f('Yo');
    apuntarFoto(fotos, yo, ano: 2025, mes: 4);
    yo.cardio = 75;
    apuntarFoto(fotos, yo, ano: 2026, mes: 3);
    yo
      ..cardio = 77
      ..chin = 66;
    final FotoDelMes? mes = fotoDeHace(fotos, ano: 2026, mes: 4, meses: 1);
    expect(mes?.mes, 3);
    expect(cambiosDesde(mes!, yo)['cardio'], 2);
    expect(cambiosDesde(mes, yo)['chin'], -4);
    final FotoDelMes? ano = fotoDeHace(fotos, ano: 2026, mes: 4, meses: 12);
    expect(ano?.ano, 2025);
    expect(cambiosDesde(ano!, yo)['cardio'], 6);
    expect(fotoDeHace(fotos, ano: 2025, mes: 4, meses: 1), isNull, reason: 'no hay nada de antes');
  });

  test('al empezar el mes se apunta la foto, y se guarda con la partida', () async {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..fightsLeftOnContract = 3;
    m.currentLeagueOffer = null;
    expect(m.fotosDelPeleador, isEmpty);
    final int mesAntes = m.month;
    for (int i = 0; i < 16 && m.month == mesAntes; i++) {
      m.advanceWeek();
      m.pendingEvent = null;
    }
    expect(m.month, isNot(mesAntes));
    expect(m.fotosDelPeleador, hasLength(1));
    expect(m.fotosDelPeleador.single.mes, m.month);

    await SaveGame.save(m);
    final cargado = await SaveGame.load();
    expect(cargado!.fotosDelPeleador, hasLength(1));
    expect(cargado.fotosDelPeleador.single.valores['media'], m.fotosDelPeleador.single.valores['media']);
  });

  test('la etapa sale de cuándo empieza el declive de cada cuerpo', () {
    final Fighter fragil = _f('Frágil', resistencia: 45);
    final Fighter roca = _f('Roca', resistencia: 80);
    expect(fragil.edadDelDeclive(), 31);
    expect(roca.edadDelDeclive(), 36);
    expect(etapaDe(33, fragil.edadDelDeclive()), EtapaDeCarrera.veterano);
    expect(etapaDe(33, roca.edadDelDeclive()), EtapaDeCarrera.plenitud);
    expect(etapaDe(22, 34), EtapaDeCarrera.creciendo);
    expect(etapaDe(40, 34), EtapaDeCarrera.ultimosAnos);
    // El declive de verdad empieza justo ahí.
    roca.age = 35;
    final int antes = roca.cardio;
    roca.applyAgeDecline();
    expect(roca.cardio, antes);
    roca.age = 36;
    roca.applyAgeDecline();
    expect(roca.cardio, lessThan(antes));
  });
}
