// La app Tubo (lib/videos.dart): que haya muchos títulos distintos, que MMARC
// salga y suba más que nadie, que las cifras crezcan como en una app de
// verdad, que se guarde, que se traduzca y que no hable de apuestas ni de
// sustancias.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/medios.dart';
import 'package:mma_manager/mensajes.dart';
import 'package:mma_manager/prensa.dart';
import 'package:mma_manager/pronostico.dart';
import 'package:mma_manager/rueda_prensa.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/variador.dart';
import 'package:mma_manager/videos.dart';
import 'package:mma_manager/videos_banco.dart';

final RegExp _prohibido = RegExp(
    r'(?<![a-záéíóúñãç])(apuest|apost(ar|as|é|ó|ado|ou|ei|avam)|aposta|casino|cassino|amañ|bookmak|betting|gambl)|\b(bet|bets|odds)\b'
    r'|(?<![a-záéíóúñãç])(dopa[jdr]|doping|antidop|cerveza|cerveja|vodka|whisk|alcohol|álcool|borrach|bêbad|drunk|beer|cripto(moned|moed)|crypto|droga|steroid|esteroid|tabaco|tobacco|cigarr|cigarett)|\bCBD\b',
    caseSensitive: false);

MundoDeVideos _mundo(int hoy, {String? yo = 'Pedro Salinas', bool goat = false}) => MundoDeVideos(
      hoy: hoy,
      ligaGrande: 'UFA',
      peso: 'peso ligero',
      yo: yo,
      yoLiga: 'UFA',
      yoPrestigio: 100,
      yoPuesto: goat ? 0 : 4,
      yoDefensas: goat ? 3 : 0,
      yoTitulos: goat ? 3 : 0,
      yoRacha: goat ? 9 : 3,
      yoSeguidores: goat ? 2400000 : 180000,
      yoVictorias: goat ? 22 : 12,
      cinturones: const [
        ('Darko Ivanov', 'Rui Matos', 'UFA', 2, 100),
        ('Kenji Arai', 'Tomás Rivero', 'PFC', 1, 88),
      ],
    );

/// Un año de vídeos: cada mes, peleas del mundo y una tuya.
Tubo _unAno({bool goat = true, int semilla = 7}) {
  final Random r = Random(semilla);
  final Variador v = Variador({}, r);
  final Tubo t = Tubo();
  int hoy = 2026 * 360;
  t.sembrar(_mundo(hoy, goat: goat), v, r);
  for (int mes = 0; mes < 12; mes++) {
    for (int k = 0; k < 5; k++) {
      t.alPasar(
          TemaDeVideo(
              tipo: 'pelea',
              a: 'Ganador $mes-$k',
              b: 'Perdedor $mes-$k',
              liga: k.isEven ? 'UFA' : 'PFC',
              metodo: ['KO', 'SUB', 'UD', 'SD'][k % 4],
              interes: interesDePelea(k.isEven ? 100 : 88, sorpresa: k == 3),
              sorpresa: k == 3,
              dia: hoy + 3 + k * 5),
          v,
          r);
    }
    t.alPasar(
        TemaDeVideo(
            tipo: 'tuPelea',
            a: 'Pedro Salinas',
            b: 'Rival $mes',
            liga: 'UFA',
            metodo: mes.isEven ? 'KO' : 'UD',
            gana: mes % 5 != 4,
            titulo: mes % 4 == 0,
            defensa: mes % 4 == 0 && mes > 0,
            interes: interesDeSeguidores(goat ? 2400000 : 180000, 100),
            dia: hoy + 12),
        v,
        r);
    t.alPasar(
        TemaDeVideo(
            tipo: 'titulo', a: mes < 6 ? 'Darko Ivanov' : 'Kenji Arai', b: 'Aspirante $mes', liga: 'UFA', metodo: 'KO',
            titulo: true, defensa: mes != 6,
            interes: interesDePelea(100, titulo: true), dia: hoy + 20),
        v,
        r);
    hoy += 30;
    t.mes(_mundo(hoy, goat: goat), v, r);
  }
  return t;
}

void main() {
  test('muchos títulos distintos y casi ninguno repetido', () {
    final Tubo t = _unAno();
    final List<String> titulos = [for (final x in t.videos) x.titulo];
    expect(titulos.length, greaterThan(100));
    final double distintos = titulos.toSet().length / titulos.length;
    expect(distintos, greaterThan(0.95), reason: 'se repiten demasiado: $distintos');
    // De todo: análisis, reacciones, previas, polémicas, rankings, listas.
    final Set<String> tipos = {for (final x in t.videos) x.tipo};
    expect(tipos, containsAll(['analisis', 'reaccion', 'previa', 'ranking', 'lista', 'noticias']));
    // Ningún hueco sin rellenar.
    for (final x in t.videos) {
      expect(x.titulo.contains('{'), isFalse, reason: x.titulo);
      expect(x.descripcion.contains('{'), isFalse, reason: x.descripcion);
    }
  });

  test('MMARC sale y sube más que nadie', () {
    final Tubo t = _unAno();
    final Map<String, int> porCanal = {};
    for (final x in t.videos) {
      porCanal[x.canal] = (porCanal[x.canal] ?? 0) + 1;
    }
    expect(porCanal[kIdMmarc], isNotNull);
    final int mmarc = porCanal[kIdMmarc]!;
    for (final e in porCanal.entries) {
      if (e.key != kIdMmarc) expect(mmarc, greaterThanOrEqualTo(e.value), reason: '${e.key} sube más que MMARC');
    }
    // Con sus cifras de verdad al empezar.
    final Canal c = canalDe(kIdMmarc);
    expect(c.real, isTrue);
    expect(c.nombre, 'MMARC');
    expect(c.suscriptores, 165000);
    expect(c.videos, 283);
    expect(c.visitas, 24781972);
    // Firma en la prensa y opina en los pronósticos.
    expect(kMedios.any((m) => m.id == kIdMmarc && m.firmas.contains('MMARC')), isTrue);
  });

  test('los creadores reales: su canal con sus cifras, títulos a su manera y su foto', () {
    // Las cifras de sus canales el 11 de diciembre de 2026 (lib/creadores.dart).
    const Map<String, (int, int)> cifras = {
      'sinlimites': (28800, 81),
      'diegoortiz': (39500, 732),
      'cesaralonso': (211000, 441),
      'luisrodriguez': (161, 50),
      'doberdan': (17600, 598),
    };
    for (final e in cifras.entries) {
      final Canal c = canalDe(e.key);
      expect(c.id, e.key);
      expect(c.real, isTrue);
      expect((c.suscriptores, c.videos), e.value);
      expect(creadorDelCanal(c.id), isNotNull);
    }
    final Tubo t = _unAno();
    final Set<String> conVideos = {for (final x in t.videos) x.canal};
    expect(conVideos, containsAll([...cifras.keys, 'platano']), reason: 'algún creador no sube nada');
    // Con títulos suyos: alguno de los de su banco sale en su canal.
    for (final id in ['sinlimites', 'diegoortiz', 'cesaralonso', 'doberdan', 'platano']) {
      final List<String> suyos = [for (final x in t.videos) if (x.canal == id) x.titulo];
      final bool propio = suyos.any((s) => kBancoVideos.entries
          .where((e) => e.key.startsWith('v.$id.'))
          .expand((e) => e.value)
          .any((plantilla) => RegExp('^${RegExp.escape(plantilla).replaceAll(RegExp(r'\\\{\d+\\\}|\{\d+\}'), '.+')}\$').hasMatch(s)));
      expect(propio, isTrue, reason: '$id no tiene títulos a su manera: $suyos');
    }
    // El canal pequeño no se hincha a mil suscriptores de golpe.
    expect(t.subsDe('luisrodriguez'), lessThan(1000));
    // Los medios de la prensa y las cuentas de antes llevan a ellos.
    expect(medioDe('lajaula').id, 'luisrodriguez');
    expect(creadorDeCuenta('Álex Herrera', '@alexherrera_mma')?.id, 'luisrodriguez');
    expect(creadorDeCuenta('Alexandre Zurawski', '@alexandrezurawski42')?.handleX, '@eldiammante');
  });

  test('el GOAT: «X ya es el GOAT» sale cuando lo eres, y no antes', () {
    bool hayGoat(Tubo t) => t.videos.any((x) => x.sobreTi && x.miniatura == 'GOAT' || x.titulo == 'Pedro Salinas ya es el GOAT');
    expect(hayGoat(_unAno(goat: true)) || hayGoat(_unAno(goat: true, semilla: 9)), isTrue);
    final Tubo normal = _unAno(goat: false);
    expect(normal.videos.any((x) => x.titulo.contains('GOAT') && x.sobreTi && x.canal != kIdMmarc), isFalse);
  });

  test('al sembrar, ningún canal se abre vacío', () {
    final Random r = Random(3);
    final Tubo t = Tubo()..sembrar(_mundo(2026 * 360), Variador({}, r), r);
    for (final c in kCanales) {
      expect(t.videos.where((x) => x.canal == c.id), isNotEmpty, reason: c.id);
    }
    expect(t.nuevosSobreTi(), 0, reason: 'lo sembrado no avisa');
  });

    test('las visitas crecen con el tiempo, más deprisa al principio', () {
    final Tubo t = _unAno();
    final Video x = t.videos.firstWhere((v) => v.canal == kIdMmarc);
    final int d0 = x.visitasA(x.dia), d7 = x.visitasA(x.dia + 7), d30 = x.visitasA(x.dia + 30), d300 = x.visitasA(x.dia + 300);
    expect(d0, lessThan(d7));
    expect(d7, lessThan(d30));
    expect(d30, lessThan(d300));
    expect(d7, greaterThan(d300 * 0.5), reason: 'casi todo la primera semana');
    expect(x.meGustaA(x.dia + 30), lessThan(d30 ~/ 10));
    // Las de MMARC, del orden de las suyas: de unos miles a algunos cientos de miles.
    final List<int> suyas = [for (final v in t.videos) if (v.canal == kIdMmarc) v.visitasA(v.dia + 60)];
    suyas.sort();
    final int mediana = suyas[suyas.length ~/ 2];
    expect(mediana, inInclusiveRange(15000, 250000));
  });

  test('los canales crecen: suscriptores, vídeos y visitas', () {
    final Tubo t = _unAno();
    final Canal c = canalDe(kIdMmarc);
    expect(t.subsDe(kIdMmarc), greaterThan(c.suscriptores));
    expect(t.subsDe(kIdMmarc), lessThan(c.suscriptores * 2), reason: 'un año no lo duplica');
    expect(t.videosDe(kIdMmarc), greaterThan(c.videos + 30));
    expect(t.visitasDe(kIdMmarc), greaterThan(c.visitas));
  });

  test('se guarda y se lee igual; una partida de antes empieza vacía', () {
    final Tubo t = _unAno()..suscripciones.add(kIdMmarc);
    t.ver(t.videos.first);
    final Tubo l = Tubo.fromJson(t.toJson());
    expect(l.videos.length, t.videos.length);
    expect(l.videos.first.titulo, t.videos.first.titulo);
    expect(l.videos.first.visitasA(5000000), t.videos.first.visitasA(5000000));
    expect(l.subsDe(kIdMmarc), t.subsDe(kIdMmarc));
    expect(l.suscripciones, contains(kIdMmarc));
    expect(l.vistoDe(t.videos.first), greaterThan(0));
    expect(l.sembrado, isTrue);
    final Tubo vieja = Tubo.fromJson(null);
    expect(vieja.videos, isEmpty);
    expect(vieja.sembrado, isFalse);
  });

  test('ni apuestas ni sustancias: títulos, descripciones, comentarios y banco', () {
    for (final l in kBancoVideos.values) {
      for (final s in l) {
        expect(_prohibido.hasMatch(s), isFalse, reason: s);
      }
    }
    final Tubo t = _unAno();
    for (final x in t.videos) {
      expect(_prohibido.hasMatch(x.titulo), isFalse, reason: x.titulo);
      expect(_prohibido.hasMatch(x.descripcion), isFalse, reason: x.descripcion);
      for (final c in comentariosDe(x, x.dia + 10)) {
        expect(_prohibido.hasMatch(c.texto), isFalse, reason: c.texto);
      }
    }
  });

  test('los títulos se traducen al inglés y al portugués', () {
    final Tubo t = _unAno();
    int traducidos = 0;
    for (final x in t.videos.take(80)) {
      final String en = traducirA('en', x.titulo), pt = traducirA('pt', x.titulo);
      if (en != x.titulo && pt != x.titulo) traducidos++;
    }
    expect(traducidos, greaterThan(76));
    expect(traducirA('en', '52 K visualizaciones'), '52 K views');
    expect(traducirA('en', 'hace 3 días'), '3 days ago');
  });

  test('en la partida: tu pelea, el mes y MMARC en las redes', () {
    final Fighter f = Fighter(
      name: 'Pedro Salinas', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 70,
      injuryProneness: 75, fightIq: 80, charisma: 60,
    )..socialMediaFollowers = 900000;
    final m = Manager(name: 'P', currentFighter: f)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
      ..fightsLeftOnContract = 5
      ..money = 50000;
    m.currentLeagueOffer = null;
    m.asegurarVideos();
    expect(m.tubo.videos, isNotEmpty);
    expect(m.tubo.videos.where((x) => x.canal == kIdMmarc).length, greaterThanOrEqualTo(5));
    final int antes = m.tubo.videos.length;
    m.resolveProfessionalFight(
        opponent: Fighter(
          name: 'Iker Ramos', nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
          striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
          power: 70, cardio: 70, chin: 70, discipline: 70,
          injuryProneness: 75, fightIq: 70, charisma: 60,
        )..rank = 6,
        playerWon: true,
        isDraw: false,
        winMethod: 'KO/TKO',
        round: 1,
        finalPurse: 1000,
        originalContractSize: 5,
        saludCabeza: 95);
    final List<Video> tuyos = [for (final x in m.tubo.videos) if (x.sobreTi && x.protagonista == 'Pedro Salinas') x];
    expect(tuyos, isNotEmpty, reason: 'nadie ha hecho un vídeo de tu KO');
    expect(tuyos.any((x) => x.titulo.contains('Iker Ramos')), isTrue);
    expect(m.tubo.nuevosSobreTi(), greaterThan(0));
    // Pasa un mes: más vídeos y las cuentas de los canales.
    for (int i = 0; i < 16; i++) {
      m.advanceWeek();
      m.pendingEvent = null;
    }
    expect(m.tubo.videos.length, greaterThan(antes + 10));
    expect(m.tubo.subsDe(kIdMmarc), isNot(165000));
    expect(m.socialFeed.any((p) => p.handle == kMmarcX), isTrue, reason: 'MMARC no ha publicado nada');
  });

  test('Gonzalo es el periodista: noticias, rueda de prensa, expertos y mensajes; UFACombis, solo redes', () {
    final r = Random(3);
    final Set<String> firman = {
      for (int i = 0; i < 90; i++) breve('Pedro Salinas gana a Juan Ruiz.', r, numero: i, dia: 3, mes: 4, ano: 2027, prensa: i).medio,
    };
    expect(firman, contains('gonzalocampos'));
    expect(firman, isNot(contains('ufacombis')));
    final Set<String> preguntan = {
      for (int i = 0; i < 200; i++) preguntaPara(SituacionPrensa.tituloGanado, r).periodista,
    };
    expect(preguntan, contains('Gonzalo Campos'));
    expect(preguntan, isNot(contains('UFACombis')));
    expect(preguntan.every((p) => creadorDeFirma(p) != null), isTrue, reason: '$preguntan');
    final List<String> dicen = [for (final e in expertos) e.$1];
    expect(dicen, contains('Gonzalo Campos'));
    expect(dicen, isNot(contains('UFACombis')));
    // Una partida de antes: el chat del periodista inventado sigue, con Gonzalo.
    final Mensaje viejo = Mensaje.fromJson({'de': 'Álex Herrera', 't': 'Hola, Pedro. Soy Álex Herrera.', 'a': 2027, 'm': 2, 'd': 3})!;
    expect(viejo.chat, kPeriodista);
    expect(viejo.texto, contains('Gonzalo Campos'));
  });

  test('están todos los creadores que mandó el jugador y tuitean de lo suyo', () {
    // Los que mandó (diciembre de 2026), con su @ de X.
    const Map<String, String> todos = {
      'mmarc': '@marcmma_',
      'sinlimites': '@MMASINLIMITES',
      'diegoortiz': '@MatadorDeMMA',
      'cesaralonso': '@CesarAlonsoM',
      'luisrodriguez': '@luisrguez_mma',
      'doberdan': '@eldoberdanMMA',
      'platano': '@Platano',
      'spanishmma': '@spanish_mma',
      'ufacombis': '@UFACombis',
      'gonzalocampos': '@campos_gon',
      'asobrelimpio': '@asobrelimpio',
      'desdelajaula': '@desdelajaulamma',
      'elrookie': '@RageCageBossMMA',
      'zurawski': '@eldiammante',
    };
    expect({for (final c in kCreadores) c.id: c.handleX}, todos);
    // Canal en Tubo y firma en la prensa todos menos Zurawski, que es
    // aficionado, y estos, que solo salen en Redes y Tubo (con canal). El Rookie, solo en Redes.
    const Set<String> sinFirma = {'ufacombis', 'asobrelimpio', 'desdelajaula', 'elrookie'};
    for (final c in kCreadores.where((c) => c.id != 'zurawski' && c.id != 'elrookie')) {
      expect(kCanales.any((k) => k.id == c.canal && k.real), isTrue, reason: '${c.id} sin canal');
      if (sinFirma.contains(c.id)) continue;
      expect(kMedios.any((m) => m.id == c.id), isTrue, reason: '${c.id} sin medio');
    }
    expect(kCanales.any((k) => k.id == 'zurawski' || k.id == 'elrookie'), isFalse, reason: 'solo en Redes');
    for (final id in sinFirma) {
      expect(kMedios.any((m) => m.id == id), isFalse, reason: '$id no firma en la prensa');
    }
    // Todos con sus palabras de miniatura, y las de UFACombis, solo opinión.
    for (final c in kCreadores.where((c) => c.canal != null)) {
      expect(kBancoVideos['m.${c.id}'], isNotEmpty, reason: '${c.id} sin miniaturas propias');
    }
    for (final e in kBancoVideos.entries.where((e) => e.key.contains('ufacombis'))) {
      for (final t in e.value) {
        expect(RegExp(r'\b(PICKS?|LOTTOS?|CUOTAS?|PREDIS|STAKE)\b', caseSensitive: false).hasMatch(t), isFalse, reason: t);
      }
    }
    // Un año: cada uno tuitea, y no solo para anunciar vídeos.
    final f = Fighter(
      name: 'Pedro Salinas', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
      power: 80, cardio: 80, chin: 80, discipline: 70,
      injuryProneness: 75, fightIq: 80, charisma: 60,
    )..socialMediaFollowers = 900000;
    final m = Manager(name: 'P', currentFighter: f)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
      ..fightsLeftOnContract = 5
      ..money = 50000;
    m.currentLeagueOffer = null;
    m.asegurarVideos();
    final Map<String, Set<String>> dichos = {};
    for (int i = 0; i < 52; i++) {
      m.advanceWeek();
      m.pendingEvent = null;
      for (final p in m.socialFeed) {
        final Creador? c = creadorDeCuenta(p.author, p.handle);
        if (c != null) (dichos[c.id] ??= {}).add(p.content);
      }
    }
    for (final id in todos.keys) {
      final Set<String> suyos = dichos[id] ?? {};
      final Iterable<String> normales = suyos.where((t) => !t.contains('vídeo') && !t.contains('canal:'));
      expect(normales, isNotEmpty, reason: '$id no ha tuiteado nada suyo: $suyos');
    }
    // A Sobre Limpio solo sube cartas y openings (en Redes opina de todo).
    final RegExp deCartas = RegExp(r'carta|sobre|opening|cromo|álbum|colecci', caseSensitive: false);
    final List<Video> suyos = [for (final x in m.tubo.videos) if (x.canal == 'asobrelimpio') x];
    expect(suyos, isNotEmpty, reason: 'A Sobre Limpio no ha subido nada');
    for (final x in suyos) {
      expect(deCartas.hasMatch(x.titulo), isTrue, reason: x.titulo);
      expect(x.miniatura == 'VS' || x.miniatura.startsWith('TOP ') || kBancoVideos['m.asobrelimpio']!.contains(x.miniatura), isTrue,
          reason: '${x.titulo}: ${x.miniatura}');
    }
    for (final t in dichos.values.expand((x) => x)) {
      expect(t.contains('{'), isFalse, reason: t);
      expect(_prohibido.hasMatch(t), isFalse, reason: t);
    }
  });

  test('una partida de antes pierde los vídeos de los canales inventados', () {
    Video de(String canal, int n) => Video(
        numero: n, canal: canal, tipo: 'lista', titulo: 'T', miniatura: 'M', descripcion: 'D',
        protagonista: '', segundos: 600, dia: 10, objetivo: 1000, sobreTi: false, semilla: n);
    final Tubo viejo = Tubo()
      ..videos = [de('kiko', 1), de('sinlimites', 2), de('lab', 3)]
      ..suscripciones = {'kiko', 'sinlimites'};
    viejo.suscriptores.addAll({'kiko': 744000, 'sinlimites': 28800});
    final Tubo t = Tubo.fromJson(viejo.toJson());
    expect(t.videos.map((v) => v.canal), ['sinlimites']);
    expect(t.suscripciones, {'sinlimites'});
    expect(t.suscriptores.keys, ['sinlimites']);
  });
}
