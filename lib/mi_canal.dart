// Tu canal de Tubo: subes vídeos, ganas suscriptores y algo de dinero, y te
// comentan. Sin sorteo: lo que se ve depende de tu fama, del momento y de no
// repetirte.
import 'dart:math';

import 'fighter.dart';
import 'huevos.dart';
import 'manager.dart';
import 'tu_gente.dart';

enum TipoDeVideoTuyo { entreno, campamento, reaccion, preguntas }

const Map<TipoDeVideoTuyo, String> kNombreDelVideoTuyo = {
  TipoDeVideoTuyo.entreno: 'Entrenamiento',
  TipoDeVideoTuyo.campamento: 'Diario del campamento',
  TipoDeVideoTuyo.reaccion: 'Reacciono a mi pelea',
  TipoDeVideoTuyo.preguntas: 'Preguntas y respuestas',
};

const Map<TipoDeVideoTuyo, List<String>> kTitulosTuyos = {
  TipoDeVideoTuyo.entreno: ['Un día de entrenamiento conmigo', 'Lo que nadie ve de mi preparación', 'Así trabajo en el gimnasio'],
  TipoDeVideoTuyo.campamento: ['Empieza el campamento', 'La dieta, el peso y lo demás', 'Cuenta atrás para la pelea'],
  TipoDeVideoTuyo.reaccion: ['Reacciono a mi última pelea', 'Lo que pasó de verdad en esa pelea', 'Mi pelea, asalto por asalto'],
  TipoDeVideoTuyo.preguntas: ['Os contesto a todo', 'Vuestras preguntas, sin filtro', 'Me preguntáis, yo respondo'],
};

/// Los comentarios, según cómo vengas: ganando, perdiendo o en campamento.
const Map<String, List<String>> kComentariosTuyos = {
  'ganas': ['Qué pelea, crack. A por el siguiente.', 'Desde el primer asalto se te veía enchufado.', 'Este canal es oro.', 'Mi favorito, sin discusión.'],
  'pierdes': ['De las derrotas también se sale. Ánimo.', 'La próxima es tuya.', 'Valoro que lo cuentes sin excusas.', 'Cambia algo en la defensa, hermano.'],
  'camp': ['Que no decaiga, se te ve fuerte.', 'Ese saco no sabe lo que le espera.', 'Cuenta los días, nosotros también.', 'Más vídeos así, por favor.'],
  'normal': ['Se agradece ver la otra cara.', 'Sube más a menudo.', 'Lo he visto dos veces.', 'El gimnasio donde entrenas es una pasada.'],
};

const int kVideosAlMes = 4;
const int kSuscriptoresParaPatrocinio = 10000;

class VideoTuyo {
  final TipoDeVideoTuyo tipo;
  final String titulo, ambiente;

  /// Día en que se subió y visitas a las que llega.
  final int dia, objetivo, numero;

  /// Las visitas ya cobradas.
  int cobradas;

  VideoTuyo({
    required this.tipo,
    required this.titulo,
    required this.ambiente,
    required this.dia,
    required this.objetivo,
    required this.numero,
    this.cobradas = 0,
  });

  int visitasA(int hoy) {
    final int d = max(0, hoy - dia);
    final double f = 0.78 * (1 - exp(-(d + 0.5) / 3.5)) + 0.22 * (1 - exp(-d / 120));
    return max(1, (objetivo * f).round());
  }

  List<String> get comentarios {
    final List<String> l = kComentariosTuyos[ambiente] ?? kComentariosTuyos['normal']!;
    return [for (int i = 0; i < 3; i++) l[(numero + i) % l.length]];
  }

  Map<String, dynamic> toJson() => {
        't': tipo.name, 'h': titulo, 'a': ambiente, 'd': dia, 'o': objetivo, 'n': numero, 'c': cobradas,
      };

  static VideoTuyo? fromJson(Object? d) {
    if (d is! Map) return null;
    final TipoDeVideoTuyo? t = TipoDeVideoTuyo.values.asNameMap()[d['t']];
    if (t == null) return null;
    return VideoTuyo(
      tipo: t,
      titulo: d['h'] as String? ?? '',
      ambiente: d['a'] as String? ?? 'normal',
      dia: d['d'] as int? ?? 0,
      objetivo: d['o'] as int? ?? 100,
      numero: d['n'] as int? ?? 0,
      cobradas: d['c'] as int? ?? 0,
    );
  }
}

class MiCanal {
  int suscriptores, contador, mes, subidosEsteMes, ganado;

  /// Los últimos vídeos, el más reciente primero.
  List<VideoTuyo> videos;

  MiCanal({this.suscriptores = 0, this.contador = 0, this.mes = 0, this.subidosEsteMes = 0, this.ganado = 0, List<VideoTuyo>? videos})
      : videos = videos ?? [];

  static const int kGuardados = 30;

  Map<String, dynamic> toJson() => {
        's': suscriptores, 'k': contador, 'm': mes, 'u': subidosEsteMes, 'g': ganado,
        'v': [for (final x in videos) x.toJson()],
      };

  static MiCanal? fromJson(Object? d) {
    if (d is! Map) return null;
    return MiCanal(
      suscriptores: d['s'] as int? ?? 0,
      contador: d['k'] as int? ?? 0,
      mes: d['m'] as int? ?? 0,
      subidosEsteMes: d['u'] as int? ?? 0,
      ganado: d['g'] as int? ?? 0,
      videos: [for (final v in (d['v'] as List? ?? const [])) if (VideoTuyo.fromJson(v) case final VideoTuyo x) x],
    );
  }
}

extension ElCanalTuyo on Manager {
  void crearMiCanal() {
    miCanal ??= MiCanal(suscriptores: currentFighter.socialMediaFollowers ~/ 50, mes: mesDeHoy);
  }

  /// La última pelea, si fue hace poco.
  FightRecord? get _peleaReciente {
    if (currentFighter.history.isEmpty) return null;
    final FightRecord r = currentFighter.history.first;
    return mesDeHoy - (r.ano * 12 + r.mes - 1) <= 1 ? r : null;
  }

  int get videosQuedanEsteMes {
    final MiCanal? c = miCanal;
    if (c == null) return 0;
    return c.mes == mesDeHoy ? kVideosAlMes - c.subidosEsteMes : kVideosAlMes;
  }

  /// Por qué no puedes subir ese tipo ahora, o null.
  String? porQueNoSubir(TipoDeVideoTuyo t) {
    if (miCanal == null) return 'Primero abre el canal.';
    if (videosQuedanEsteMes <= 0) return 'Ya has subido bastante este mes.';
    if (t == TipoDeVideoTuyo.campamento && scheduledFight == null) return 'Sin pelea firmada no hay campamento.';
    if (t == TipoDeVideoTuyo.reaccion && _peleaReciente == null) return 'No has peleado hace poco.';
    if ((t == TipoDeVideoTuyo.entreno || t == TipoDeVideoTuyo.campamento) && injuredWeeks > 0) return 'De baja no entrenas.';
    return null;
  }

  /// Las visitas a las que llegará un vídeo de [t] si lo subes hoy.
  int visitasQueHara(TipoDeVideoTuyo t) {
    final MiCanal? c = miCanal;
    if (c == null) return 0;
    final double base = 400 + c.suscriptores * 0.25 + currentFighter.socialMediaFollowers * 0.06;
    final FightRecord? r = _peleaReciente;
    double m = switch (t) {
      TipoDeVideoTuyo.entreno => scheduledFight != null ? 1.3 : 1.0,
      TipoDeVideoTuyo.campamento => 1.6,
      TipoDeVideoTuyo.reaccion => r == null ? 1.0 : (r.result == 'W' ? (isFinishMethod(r.method) ? 2.2 : 1.8) : 1.2),
      TipoDeVideoTuyo.preguntas => currentFighter.rank == 0 ? 1.5 : 0.9,
    };
    if (c.videos.isNotEmpty && c.videos.first.tipo == t) m *= 0.6;
    return (base * m).round();
  }

  String subirVideo(TipoDeVideoTuyo t) {
    if (porQueNoSubir(t) != null) return '';
    final MiCanal c = miCanal!;
    if (c.mes != mesDeHoy) {
      c.mes = mesDeHoy;
      c.subidosEsteMes = 0;
    }
    final FightRecord? r = _peleaReciente;
    final String ambiente = scheduledFight != null
        ? 'camp'
        : (r == null ? 'normal' : (r.result == 'W' ? 'ganas' : (r.result == 'L' ? 'pierdes' : 'normal')));
    final List<String> titulos = kTitulosTuyos[t]!;
    final VideoTuyo v = VideoTuyo(
      tipo: t,
      titulo: titulos[c.contador % titulos.length],
      ambiente: ambiente,
      dia: diaAbsoluto,
      objetivo: visitasQueHara(t),
      numero: ++c.contador,
    );
    c.videos.insert(0, v);
    if (c.videos.length > MiCanal.kGuardados) c.videos.removeLast();
    c.subidosEsteMes++;
    fatigue = (fatigue + 3).clamp(0.0, 100.0);
    return 'Subido: en unos días verás cómo le va.';
  }

  /// Cada mes se cobra lo visto, llegan suscriptores y, si el canal es grande,
  /// un patrocinio.
  void mesDeMiCanal() {
    final MiCanal? c = miCanal;
    if (c == null) return;
    int nuevas = 0;
    for (final v in c.videos) {
      final int ahora = v.visitasA(diaAbsoluto);
      if (ahora > v.cobradas) {
        nuevas += ahora - v.cobradas;
        v.cobradas = ahora;
      }
    }
    int paga = nuevas * 3 ~/ 1000;
    if (c.suscriptores >= kSuscriptoresParaPatrocinio && c.videos.any((v) => diaAbsoluto - v.dia <= 45)) {
      paga += c.suscriptores ~/ 50;
    }
    c.suscriptores += nuevas ~/ 60;
    if (c.suscriptores >= kSuscriptoresDeCreador) secretoConseguido('creador');
    if (c.videos.any((v) => v.visitasA(diaAbsoluto) >= kVisitasDeViral)) secretoConseguido('viral');
    currentFighter.socialMediaFollowers += nuevas ~/ 300;
    if (paga > 0) {
      c.ganado += paga;
      apuntar('Canal de Tubo', paga);
    }
  }
}
