// Lo firmado se cumple hasta el final y para tener más marcas a la vez se abre
// otro hueco pagando.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo', nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
        striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
        power: 75, cardio: 75, chin: 75, discipline: 70,
        injuryProneness: 75, fightIq: 75, charisma: 70,
      ),
    )..money = 400000;

ActiveSponsorContract _contrato(String nombre) =>
    ActiveSponsorContract(Sponsor(nombre, 'Bebida isotónica local.', 500, 0), 12, 12, 1, 2026);

void main() {
  test('con los huecos llenos no entra otra marca ni se va ninguna', () {
    final m = _mgr();
    m.activeSponsors = [_contrato('A'), _contrato('B'), _contrato('C')];
    m.pendingSponsorOffer = SponsorOffer(Sponsor('D', 'Ropa.', 90000, 0), 'Ven con nosotros.');
    m.acceptSponsorOffer();
    expect(m.activeSponsors.map((c) => c.sponsor.name), ['A', 'B', 'C']);
  });

  test('un hueco más se paga y deja firmar la cuarta', () {
    final m = _mgr();
    m.activeSponsors = [_contrato('A'), _contrato('B'), _contrato('C')];
    expect(m.marcasLlenas, isTrue);
    m.comprarHuecoDeMarca();
    expect(m.huecosDeMarca, 4);
    expect(m.money, 400000 - Manager.kPrecioDelHueco.first);
    m.pendingSponsorOffer = SponsorOffer(Sponsor('D', 'Ropa.', 900, 0), 'Ven con nosotros.');
    m.acceptSponsorOffer();
    expect(m.activeSponsors.length, 4);
    expect(m.marcasLlenas, isTrue);
  });

  test('sin dinero no se abre, y no hay más de tres de pago', () {
    final m = _mgr()..money = 100;
    m.comprarHuecoDeMarca();
    expect(m.huecosDeMarca, Manager.maxSponsorSlots);
    m.money = 10000000;
    for (int i = 0; i < 6; i++) {
      m.comprarHuecoDeMarca();
    }
    expect(m.huecosDeMarca, Manager.maxSponsorSlots + Manager.kPrecioDelHueco.length);
    expect(m.precioDelHueco, isNull);
  });

  test('los huecos abiertos se guardan con la partida', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr()..comprarHuecoDeMarca();
    await SaveGame.save(m);
    final otro = await SaveGame.load();
    expect(otro?.huecosDeMarca, 4);
  });
}
