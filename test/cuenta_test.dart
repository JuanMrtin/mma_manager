// Mi perfil: la cuenta del móvil, aparte de cada partida (lib/cuenta.dart).
//
// Lo que se vigila: que cada carrera cuente una vez y se quede aunque la
// partida se borre, que los logros de cuenta sumen carreras, que la racha
// perdone un día a la semana, que el código de invitación se canjee una sola
// vez y que el perfil compartido no se lea si se ha tocado.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/career_legacy.dart';
import 'package:mma_manager/cuenta.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';

Manager _mgr(String nombre) => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: nombre, nickname: 'El Test', age: 30,
        weightClass: 'Lightweight (155 lbs)',
        striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
        power: 80, cardio: 80, chin: 80, discipline: 70,
        injuryProneness: 70, fightIq: 80, charisma: 70,
      ),
    )..isProfessional = true;

/// Una carrera de peleador ya hecha, en foto.
FotoDeCarrera _foto(String id,
        {int v = 10, int d = 2, int ko = 4, int sub = 2, int cin = 0, bool retirada = false, int legado = 100,
        Set<String> ligas = const {}}) =>
    FotoDeCarrera(
      id: id,
      nombre: 'Peleador $id',
      peleador: true,
      victorias: v,
      derrotas: d,
      kos: ko,
      subs: sub,
      cinturones: cin,
      retirada: retirada,
      legado: legado,
      ligasConCinturon: ligas,
      meses: 24,
    );

EstadoDeCuenta _cuenta() => EstadoDeCuenta.nueva(20261218, Random(7));

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    Cuenta.olvidar();
  });

  group('el código de invitación', () {
    test('se genera válido y se lee escrito de cualquier manera', () {
      final rng = Random(3);
      for (int i = 0; i < 200; i++) {
        final String c = nuevoCodigoDeInvitacion(rng);
        expect(c, hasLength(7));
        expect(codigoValido(c), isTrue, reason: c);
        expect(leerCodigoDeInvitacion(codigoFormateado(c).toLowerCase()), c);
        expect(leerCodigoDeInvitacion(' ${codigoFormateado(c)} '), c);
        // Un enlace de los de antes, de un mensaje viejo, aún se entiende.
        expect(leerCodigoDeInvitacion('https://play.google.com/store/apps/details?id=com.bestar.mma&referrer=inv%3D$c'), c);
      }
    });

    test('una letra cambiada no vale', () {
      final String c = nuevoCodigoDeInvitacion(Random(1));
      final String otra = c.substring(0, 2) + (c[2] == 'A' ? 'B' : 'A') + c.substring(3);
      expect(codigoValido(otra), isFalse);
      expect(leerCodigoDeInvitacion('hola'), isNull);
      expect(leerCodigoDeInvitacion(''), isNull);
    });
  });

  group('el perfil compartido', () {
    test('va y vuelve por el texto y por el QR', () {
      final e = _cuenta()..alias = 'Juanito';
      e.anotar(_foto('a', cin: 1, legado: 320));
      e.actualizar(20261218);
      final PerfilPublico p = e.perfilPublico(20261218);
      for (final String texto in [codificarPerfil(p), qrDelPerfil(p), 'Mira: ${codificarPerfil(p)} ¡a ver!']) {
        final PerfilPublico? l = leerPerfil(texto);
        expect(l, isNotNull, reason: texto);
        expect(l!.codigo, e.codigo);
        expect(l.alias, 'Juanito');
        expect(l.cifra(CifraDePerfil.victorias), 10);
        expect(l.cifra(CifraDePerfil.cinturones), 1);
        expect(l.cifra(CifraDePerfil.mejorLegado), 320);
        expect(l.mejorNombre, 'Peleador a');
        expect(l.mejorRecord, '10-2');
      }
      // El QR es solo para comparar: ni enlaces ni tiendas.
      expect(qrDelPerfil(p), isNot(contains('http')));
      expect(qrDelPerfil(p), startsWith(kPrefijoDePerfil));
      // Y del perfil sale su código de invitación.
      expect(leerCodigoDeInvitacion(qrDelPerfil(p)), e.codigo);
    });

    test('retocado o mal copiado no se lee', () {
      final e = _cuenta();
      e.anotar(_foto('a'));
      final String c = codificarPerfil(e.perfilPublico(20261218));
      final int i = c.indexOf('.') + 5;
      final String tocado = c.substring(0, i) + (c[i] == 'A' ? 'B' : 'A') + c.substring(i + 1);
      expect(leerPerfil(tocado), isNull);
      expect(leerPerfil(c.substring(0, c.length - 3)), isNull);
      expect(leerPerfil('BSM1.esto.noesnada'), isNull);
      expect(leerPerfil(''), isNull);
    });

    test('el alias no se pasa de largo ni trae saltos de línea', () {
      final e = _cuenta()..ponerAlias('  Un nombre larguísimo\nque no cabe  ');
      expect(e.alias.length, lessThanOrEqualTo(kLargoDelAlias));
      expect(e.alias.contains('\n'), isFalse);
    });
  });

  group('la racha de días', () {
    test('sube cada día, perdona un día a la semana y se corta con dos', () {
      final e = _cuenta();
      expect(e.marcarDia(20261201), isTrue);
      expect(e.marcarDia(20261201), isFalse, reason: 'el mismo día no cuenta dos veces');
      e.marcarDia(20261202);
      e.marcarDia(20261203);
      expect(e.racha, 3);
      // Un día sin jugar: perdonado.
      e.marcarDia(20261205);
      expect(e.racha, 4);
      // Otro hueco en la misma semana: se corta.
      e.marcarDia(20261207);
      expect(e.racha, 1);
      expect(e.mejorRacha, 4);
      // Dos días seguidos sin jugar: se corta siempre.
      e.marcarDia(20261208);
      e.marcarDia(20261211);
      expect(e.racha, 1);
      expect(e.diasJugados, 7);
    });

    test('cruza meses y años, y el reloj hacia atrás no cuenta', () {
      final e = _cuenta();
      e.marcarDia(20261231);
      e.marcarDia(20270101);
      expect(e.racha, 2);
      expect(e.marcarDia(20261230), isFalse);
      expect(e.racha, 2);
      expect(e.rachaDeHoy(20270102), 2);
      expect(e.rachaDeHoy(20270110), 0);
    });

    test('siete días seguidos dan logro, título y una ventaja', () {
      final e = _cuenta();
      for (int d = 1; d <= 7; d++) {
        e.marcarDia(20261200 + d);
      }
      final nuevos = e.actualizar(20261207);
      expect(nuevos.map((l) => l.id), containsAll(['racha_3', 'racha_7']));
      expect(e.ventajasDisponibles, 1);
      expect(e.titulosGanados.map((t) => t.id), contains('constante'));
    });
  });

  group('las carreras', () {
    test('la foto de una partida trae lo que importa', () {
      final m = _mgr('Ana Ruiz');
      m.currentFighter
        ..wins = 12
        ..losses = 1
        ..kos = 7
        ..subs = 3
        ..titleWins = 2
        ..titleDefenses = 1;
      m.unlockedAchievements.addAll({'first_blood', 'first_ko', 'trece_segundos'});
      m.cuentasDeLaCarrera = {'Bolsas': 90000, 'Gimnasio': -20000};
      final f = FotoDeCarrera.de(m);
      expect(f.id, m.idDeCarrera);
      expect(f.id, isNotEmpty);
      expect(f.record, '12-1');
      expect(f.cinturones, 2);
      expect(f.dineroGanado, 90000);
      expect(f.logros, hasLength(3));
      final copia = FotoDeCarrera.fromJson(f.toJson())!;
      expect(copia.toJson(), f.toJson());
    });

    test('cada carrera nueva trae su id, distinto', () {
      final ids = {for (int i = 0; i < 50; i++) _mgr('X$i').idDeCarrera};
      expect(ids, hasLength(50));
    });

    test('al hacerte entrenador no se borra lo que hiciste peleando', () {
      final e = _cuenta();
      e.anotar(_foto('a', v: 20, cin: 2));
      e.anotar(const FotoDeCarrera(id: 'a', nombre: 'Coach', entrenador: true, victoriasEntrenador: 5));
      final s = e.estadisticas;
      expect(s.carreras, 1);
      expect(s.victorias, 20);
      expect(s.cinturones, 2);
      expect(s.victoriasEntrenador, 5);
      expect(s.oficios, 2);
    });

    test('la misma carrera guardada muchas veces cuenta una', () {
      final e = _cuenta();
      for (int v = 1; v <= 15; v++) {
        e.anotar(_foto('a', v: v));
      }
      expect(e.estadisticas.carreras, 1);
      expect(e.estadisticas.victorias, 15);
    });

    test('juega 10 carreras, cinturón con tres distintas y retírate invicto', () {
      final e = _cuenta();
      for (int i = 0; i < 9; i++) {
        e.anotar(_foto('c$i', v: 5, d: 3));
      }
      expect(e.actualizar(20261218).map((l) => l.id), isNot(contains('carreras_10')));
      e.anotar(_foto('c9', v: 12, d: 0, retirada: true));
      expect(e.actualizar(20261218).map((l) => l.id), containsAll(['carreras_10', 'invicto_retirado', 'retiradas_1']));
      for (final id in ['c1', 'c2']) {
        e.anotar(_foto(id, v: 8, d: 1, cin: 1, ligas: {'UFA'}));
      }
      expect(e.actualizar(20261218).map((l) => l.id), isNot(contains('cinturon_3')));
      e.anotar(_foto('c3', v: 8, d: 1, cin: 1, ligas: {'LFA'}));
      final nuevos = e.actualizar(20261218).map((l) => l.id);
      expect(nuevos, contains('cinturon_3'));
      expect(e.logros.keys, containsAll(['cinturon_1', 'ufa_campeon', 'carreras_10']));
      // Diez carreras, invicto y tres con cinturón: tres ventajas.
      expect(e.ventajasConcedidas, containsAll(['logro:carreras_10', 'logro:invicto_retirado', 'logro:cinturon_3']));
      // Los logros no se repiten.
      expect(e.actualizar(20261218), isEmpty);
    });

    test('un logro conseguido se queda aunque la carrera cambie', () {
      final e = _cuenta();
      e.anotar(_foto('a', v: 20, d: 0));
      e.actualizar(20261218);
      expect(e.logros.keys, contains('invicto_20'));
      e.anotar(_foto('a', v: 20, d: 1));
      e.actualizar(20261219);
      expect(e.logros.keys, contains('invicto_20'));
    });

    test('el nivel sube con lo hecho y da sus ventajas', () {
      final e = _cuenta();
      expect(e.nivel, 1);
      expect(nivelDeXp(xpParaNivel(10)), 10);
      expect(nivelDeXp(xpParaNivel(10) - 1), 9);
      for (int i = 0; i < 12; i++) {
        e.anotar(_foto('n$i', v: 25, d: 5, cin: 2));
      }
      e.actualizar(20261218);
      expect(e.nivel, greaterThanOrEqualTo(10));
      expect(e.ventajasConcedidas, contains('nivel:10'));
      expect(e.marcosGanados.map((m) => m.id), contains('bronce'));
    });

    test('un título que no tienes no se luce', () {
      final e = _cuenta()..titulo = 'eterno';
      expect(e.tituloPuesto.id, 'novato');
      e.marco = 'diamante';
      expect(e.marcoPuesto.id, 'tinta');
    });
  });

  group('invitar y comparar', () {
    test('el código de un amigo se canjea una sola vez', () {
      final yo = _cuenta();
      final amigo = EstadoDeCuenta.nueva(20261218, Random(99));
      expect(yo.canjear('nada', 20261218), ResultadoDelCanje.noValido);
      expect(yo.canjear(yo.codigo, 20261218), ResultadoDelCanje.esElTuyo);
      expect(yo.canjear(codigoFormateado(amigo.codigo), 20261218), ResultadoDelCanje.hecho);
      expect(yo.invitadoPor, amigo.codigo);
      expect(yo.ventajasDisponibles, 1);
      expect(yo.logros.keys, contains('canje'));
      expect(yo.titulosGanados.map((t) => t.id), contains('recomendado'));
      final otro = EstadoDeCuenta.nueva(20261218, Random(5));
      expect(yo.canjear(otro.codigo, 20261218), ResultadoDelCanje.yaCanjeaste);
      expect(yo.invitadoPor, amigo.codigo);
      expect(yo.ventajasDisponibles, 1);
    });

    test('quien canjeó tu código cuenta como invitado al compararos', () {
      final yo = _cuenta();
      final amigo = EstadoDeCuenta.nueva(20261218, Random(11));
      amigo.canjear(yo.codigo, 20261218);
      expect(yo.anotarAmigo(amigo.perfilPublico(20261218), 20261218), ResultadoDelAmigo.nuevo);
      expect(yo.amigosInvitados, 1);
      expect(yo.ventajasDisponibles, 1);
      expect(yo.logros.keys, containsAll(['comparar_1', 'invita_1']));
      // Compararse otra vez no da más.
      expect(yo.anotarAmigo(amigo.perfilPublico(20261219), 20261219), ResultadoDelAmigo.puestoAlDia);
      expect(yo.ventajasDisponibles, 1);
      // Y no puedo canjear el código de quien invité yo.
      expect(yo.canjear(amigo.codigo, 20261219), ResultadoDelCanje.loInvitasteTu);
      // Ni compararme conmigo.
      expect(yo.anotarAmigo(yo.perfilPublico(20261219), 20261219), ResultadoDelAmigo.esElTuyo);
    });

    test('las ventajas por invitar tienen tope', () {
      final yo = _cuenta();
      final rng = Random(21);
      for (int i = 0; i < 14; i++) {
        final a = EstadoDeCuenta.nueva(20261218, rng)..invitadoPor = yo.codigo;
        yo.anotarAmigo(a.perfilPublico(20261218), 20261218);
      }
      expect(yo.amigosInvitados, 14);
      expect(yo.ventajasConcedidas.where((v) => v.startsWith('amigo:')), hasLength(kAmigosConVentaja));
      expect(yo.logros.keys, contains('invita_10'));
      expect(yo.usarVentaja(), isTrue);
      expect(yo.ventajasDisponibles, yo.ventajasConcedidas.length - 1);
    });

    test('la cuenta va y vuelve entera', () {
      final yo = _cuenta()..alias = 'Yo';
      yo.anotar(_foto('a', cin: 1));
      yo.marcarDia(20261218);
      final amigo = EstadoDeCuenta.nueva(20261218, Random(4))..invitadoPor = yo.codigo;
      yo.anotarAmigo(amigo.perfilPublico(20261218), 20261218);
      yo.usarVentaja();
      final copia = EstadoDeCuenta.fromJson(yo.toJson())!;
      expect(copia.toJson(), yo.toJson());
      expect(EstadoDeCuenta.fromJson({'c': 'MAL'}), isNull);
    });
  });

  group('guardada en el móvil', () {
    test('cada guardado pone la carrera en Mi perfil, y borrar la partida no la borra', () async {
      Cuenta.reloj = () => DateTime(2026, 12, 18);
      final m = _mgr('Leo Marín');
      m.currentFighter
        ..wins = 6
        ..kos = 4;
      await SaveGame.save(m);
      var e = await Cuenta.cargar();
      expect(e.fotos.keys, [m.idDeCarrera]);
      expect(e.estadisticas.victorias, 6);
      expect(e.diasJugados, 1);
      m.currentFighter.wins = 7;
      await SaveGame.save(m);
      expect(e.estadisticas.victorias, 7);
      await SaveGame.delete();
      Cuenta.olvidar();
      e = await Cuenta.cargar();
      expect(e.estadisticas.victorias, 7, reason: 'la cuenta sobrevive a la partida');
      expect(e.estadisticas.carreras, 1);
    });

    test('la primera vez se siembra con el salón y las ranuras, sin contar nada dos veces', () async {
      // Una carrera retirada en el salón y otra a medias en la ranura, de antes
      // de la cuenta (sin id).
      final viejo = _mgr('Viejo Rockero');
      viejo.currentFighter
        ..wins = 30
        ..losses = 4
        ..titleWins = 3;
      viejo.retire('Fin', voluntaria: true);
      await CareerLegacy.registrar(viejo.buildCareerSummary());
      final enCurso = _mgr('Nuevo Talento');
      enCurso.currentFighter.wins = 5;
      await SaveGame.save(enCurso);
      final p = await SharedPreferences.getInstance();
      // Se le quita el id, como a una partida de antes, y se olvida la cuenta.
      final String raw = p.getString('mma_manager_save_v1')!.replaceFirst('"idCarrera":"${enCurso.idDeCarrera}"', '"x":0');
      await p.setString('mma_manager_save_v1', raw);
      await p.remove('mma_cuenta_v1');
      Cuenta.olvidar();

      var e = await Cuenta.cargar();
      expect(e.sembrada, isTrue);
      expect(e.estadisticas.carreras, 2);
      expect(e.estadisticas.victorias, 35);
      expect(e.estadisticas.cinturones, 3);

      // Al cargar y guardar esa partida, recibe su id y no se duplica.
      final cargada = (await SaveGame.load())!;
      expect(cargada.idDeCarrera, isEmpty);
      cargada.currentFighter.wins = 6;
      await SaveGame.save(cargada);
      expect(cargada.idDeCarrera, isNotEmpty);
      e = await Cuenta.cargar();
      expect(e.estadisticas.carreras, 2);
      expect(e.estadisticas.victorias, 36);
    });

    test('la carrera de entrenador cuenta sus victorias aparte', () async {
      final m = _mgr('Míster');
      m.entrenador = entrenadorLibre(nombre: 'Míster', apodo: '', edad: 45, pasado: PasadoDeEntrenador.veterano, especialidad: 'golpeo', ano: 2026);
      m.entrenador!.victorias = 4;
      await SaveGame.save(m);
      final e = await Cuenta.cargar();
      expect(e.estadisticas.victoriasEntrenador, 4);
      expect(e.estadisticas.victorias, 0);
      expect(e.logros.keys, contains('entrenador_1'));
    });

    test('las ventajas se gastan de una en una', () async {
      final e = await Cuenta.cargar();
      expect(await Cuenta.usarVentaja(), isFalse);
      e.ventajasConcedidas.add('logro:carreras_10');
      expect(await Cuenta.usarVentaja(), isTrue);
      expect(await Cuenta.usarVentaja(), isFalse);
    });

    test('la ventaja de salida da dinero y seguidores a la carrera nueva, una vez', () async {
      final e = await Cuenta.cargar();
      e.ventajasConcedidas.add('canje');
      final m = _mgr('Novata');
      final int dinero = m.money, seguidores = m.currentFighter.socialMediaFollowers;
      expect(aplicarVentajaDeSalida(m), isTrue);
      expect(m.money, dinero + kVentajaDinero);
      expect(m.currentFighter.socialMediaFollowers, seguidores + kVentajaSeguidores);
      expect(m.cuentasDeLaCarrera['Ventaja de salida'], kVentajaDinero);
      expect(aplicarVentajaDeSalida(_mgr('Otra')), isFalse);
      // Y se ha guardado gastada.
      await Future<void>.delayed(Duration.zero);
      Cuenta.olvidar();
      expect((await Cuenta.cargar()).ventajasDisponibles, 0);
    });
  });
}
